-- Zentynal Hub loader (flat dark UI)
-- Usage: loadstring(game:HttpGet("https://zentynal.com/l"))()
-- Flow: key screen -> server checks key + device -> server returns the game script if the game is supported -> run it.
--
-- Game scripts: get-script re-checks the key server-side and returns the script; no script URL is ever exposed.
-- Free keys: users get them at https://zentynal.com/key. The device id is sent only in POST bodies.
--
-- No secrets live in this file. It is public: anything here can be read by anyone.

-- Functions the anti-tamper guards. Filled in below (hub, key check, game script).
local ZT_PROTECTED = setmetatable({}, { __mode = "k" })

-- ╔══════════════════════════════════════════════════════════════════╗
-- ║                     ANTI-TAMPER v3                              ║
-- ╚══════════════════════════════════════════════════════════════════╝
-- Reports go to the report-tamper edge function. It stores them and alerts
-- Discord server-side. It never bans automatically: review, then ban by hand.
do
    local REPORT_API = "https://zentynal.com/api/report-tamper"

    local rawget  = rawget
    local rawset  = rawset
    local type    = type
    local pcall   = pcall
    local tostring = tostring
    local task    = task
    local game    = game

    local function isFn(x) return type(x) == "function" end

    local function httpPost(url, body)
        local G = (isFn(getgenv) and getgenv()) or _G
        local req = (isFn(G.request) and G.request)
            or (isFn(G.http_request) and G.http_request)
            or (G.syn and isFn(G.syn.request) and G.syn.request)
            or (isFn(request) and request)
            or (isFn(http_request) and http_request)
            or (syn and isFn(syn.request) and syn.request)
        if req then
            pcall(req, { Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
        else
            pcall(function()
                game:GetService("HttpService"):PostAsync(url, body, Enum.HttpContentType.ApplicationJson)
            end)
        end
    end

    local function getIdent()
        local plr = game:GetService("Players").LocalPlayer
        local hwid = ""
        if isFn(gethwid) then
            local ok, v = pcall(gethwid) ; if ok and v then hwid = tostring(v) end
        end
        if hwid == "" then
            local ok, v = pcall(function()
                return game:GetService("RbxAnalyticsService"):GetClientId()
            end)
            if ok and v then hwid = tostring(v) end
        end
        return {
            uid = plr and tostring(plr.UserId) or "unknown",
            name = plr and plr.Name or "unknown",
            hwid = hwid,
            place = tostring(game.PlaceId),
            job = tostring(game.JobId),
        }
    end

    local reported = false
    local function report(reason)
        if reported then return end -- one report per run
        reported = true
        local ident = getIdent()
        local body = game:GetService("HttpService"):JSONEncode({
            reason = reason, hwid = ident.hwid, uid = ident.uid,
            name = ident.name, place = ident.place, job = ident.job,
        })
        task.spawn(httpPost, REPORT_API, body)
    end

    local function nuke(reason)
        report(reason)
        local lp = game:GetService("Players").LocalPlayer
        if lp then
            pcall(function() lp:Kick("[Zentynal] " .. reason) end)
        end
        error("", 0)
    end

    -- LAYER 1 — Dump function poisoning.
    -- Only fires when a dump function is pointed at Zentynal's own code
    -- (functions registered in ZT_PROTECTED). Other scripts the user runs
    -- (Dex, remote spies, other hubs) are left alone.
    local DUMP_FNS = {
        "getscriptbytecode", "dumpstring",    "decompile",
        "getproto",          "getupvalues",   "getconstants",
        "getprotos",         "getstack",
    }
    local _ENV_G = (isFn(getgenv) and getgenv()) or _G
    local WRAPPED = {}

    local function guard(fname, original)
        local wrapper = function(...)
            local arg1 = ...
            if arg1 ~= nil and ZT_PROTECTED[arg1] then
                task.defer(nuke, "Dump function called on Zentynal code: " .. fname)
                return "\x00\xFF\x00\xFF"
            end
            return original(...)
        end
        WRAPPED[fname] = wrapper
        rawset(_ENV_G, fname, wrapper)
    end

    for _, fname in ipairs(DUMP_FNS) do
        local original = rawget(_ENV_G, fname)
        if type(original) == "function" then guard(fname, original) end
    end

    -- LAYER 2 — debug.sethook trap (most executors don't expose this)
    if debug and isFn(debug.sethook) and isFn(debug.gethook) then
        local ok, existingHook = pcall(debug.gethook)
        if ok and existingHook and existingHook ~= 0 and existingHook ~= nil then
            task.defer(nuke, "Pre-existing debug hook detected")
        end
        local function sentinelHook()
            local _, h = pcall(debug.gethook)
            if h ~= sentinelHook then
                nuke("Debug hook tampered")
            end
        end
        pcall(debug.sethook, sentinelHook, "c")
    end

    -- LAYER 3 — pcall native check (report only, never kicks)
    -- loadstring is not checked: many executors implement it in Lua, and
    -- isexecutorclosure() is always true for executor-provided functions, so
    -- that check flagged every normal user. Only iscclosure is trusted here,
    -- and a hit only sends a report for manual review.
    local function checkNativeFn(fn, name)
        if not fn or not isFn(iscclosure) then return end
        local ok, isNative = pcall(iscclosure, fn)
        if ok and isNative == false then
            report(name .. " appears to be monkeypatched (report only)")
        end
    end
    checkNativeFn(pcall, "pcall")

    -- LAYER 4 — Heartbeat (every 4s)
    -- If something swaps out a guarded dump function, re-wrap the new one so
    -- the guard stays in place. No kick: other legit scripts hook these too.
    task.spawn(function()
        while task.wait(4) do
            for fname, ours in pairs(WRAPPED) do
                local f = rawget(_ENV_G, fname)
                if type(f) == "function" and f ~= ours then
                    guard(fname, f)
                end
            end
            if debug and isFn(debug.gethook) and isFn(iscclosure) then
                local ok, h = pcall(debug.gethook)
                if ok and type(h) == "function" then
                    local isCc = false
                    pcall(function() isCc = iscclosure(h) end)
                    if isCc then
                        nuke("Foreign C hook detected in heartbeat")
                    end
                end
            end
        end
    end)
end
-- ╚═══════════════════════ END ANTI-TAMPER ═══════════════════════════╝


local HttpService = game:GetService("HttpService")
local ENV = (type(getgenv) == "function" and getgenv()) or _G

-- Everything goes through zentynal.com (Cloudflare Worker proxies the rest).
local SITE     = "https://zentynal.com"
local API      = SITE                      -- free key check: POST SITE/check
local HUB_URL  = SITE .. "/hub.lua"
local DISCORD  = "https://discord.gg/mUcHv3Czkt"
local KEY_PAGE = SITE .. "/key"
local PREMIUM_API       = SITE .. "/api/premium-key-check"
local REPO     = SITE .. "/"

-- games.json "script" can be a path in the script repo or a full URL
local function scriptUrl(path)
	if path:find("^https?://") then return path end
	return REPO .. path
end

local function isFn(x) return type(x) == "function" end

-- Executor HTTP function. Looked up through getgenv() first so obfuscators
-- that sandbox the script environment can't hide it.
local function getRequestFn()
	local G = (isFn(getgenv) and getgenv()) or _G
	return (isFn(G.request) and G.request)
		or (isFn(G.http_request) and G.http_request)
		or (G.syn and isFn(G.syn.request) and G.syn.request)
		or (G.fluxus and isFn(G.fluxus.request) and G.fluxus.request)
		or (isFn(request) and request)
		or (isFn(http_request) and http_request)
		or (syn and isFn(syn.request) and syn.request)
end

local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(body) == "string" then return body end
	local req = getRequestFn()
	if req then
		local ok2, res = pcall(req, { Url = url, Method = "GET" })
		if ok2 and res and res.Body then return res.Body end
	end
	return nil
end

-- JSON POST helper, used for every call that carries a key or device id so
-- they never ride in a URL.
local function httpPostJson(url, bodyTable)
	local payload = HttpService:JSONEncode(bodyTable)
	local req = getRequestFn()
	if req then
		local ok, res = pcall(req, {
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = payload,
		})
		if ok and res and res.Body then return res.Body, (res.StatusCode or 200) end
		return nil
	end
	-- Fallback for executors without request/http_request/syn.request
	local ok2, body2 = pcall(function()
		return HttpService:PostAsync(url, payload, Enum.HttpContentType.ApplicationJson)
	end)
	if ok2 and type(body2) == "string" then return body2, 200 end
	return nil
end

local function decode(body)
	if type(body) ~= "string" then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
	if ok and type(data) == "table" then return data end
	return nil
end

-- Device id: stable per executor install
local function getHwid()
	if isFn(gethwid) then local ok, v = pcall(gethwid) if ok and v and v ~= "" then return tostring(v) end end
	local ok, v = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
	if ok and v and v ~= "" then return tostring(v) end
	-- no UserId fallback — trivially spoofable
	return nil
end

local HWID = getHwid()

-- Gated script delivery: the game script is never fetched from GitHub by the client.
-- get-script re-checks the key server-side and returns the script in its JSON body.
local GET_SCRIPT_API = SITE .. "/api/get-script"

-- path: bare path inside the (private) script repo, e.g. "Beyond"
-- premium: true for premium keys, false/nil for free keys
local function fetchGatedScript(key, path, premium)
	local body = httpPostJson(GET_SCRIPT_API, {
		key = key, hwid = HWID, place_id = tostring(game.PlaceId),
		path = path, premium = premium and true or false,
	})
	local data = decode(body)
	if data and data.ok and type(data.script) == "string" then
		return data.script
	end
	return nil, data and data.error or "unreachable"
end

-- Per-game fixups that used to live in the public scripts/*_loader.lua wrappers.
local function applyGameFixups(src, entry, tier)
	ENV.ZENTYNAL_EDITION = (tier == "premium") and "Premium" or "Free"
	if entry and entry.script == "Calamity" then
		local LOADER_URL = SITE .. "/l"
		local paid = (tier == "premium")
		src = string.gsub(src, "local PAID = false", function() return "local PAID = " .. tostring(paid) end, 1)
		src = string.gsub(src, "https://raw%.githubusercontent%.com/ZentynalStar1/Zentynal/main/Loader/loader%.lua", function() return LOADER_URL end)
		local ALERTS = '{ "Boss Spawn", "Boss Killed", "Raid Started", "Raid Finished", "Died", "Rare Drop", "Level Up", "Kicked" }'
		src = string.gsub(src,
			"Options = World%.ALERTS, Multi = true, AllowNone = true, Default = World%.ALERTS",
			function() return "Options = World.ALERTS or " .. ALERTS .. ", Multi = true, AllowNone = true, Default = World.ALERTS or " .. ALERTS end, 1)
	end
	return src
end

local UI_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ui2/LoaderUI.lua"
local uiSrc = httpGet(UI_URL .. "?t=" .. tostring(os.time()))
if not uiSrc then error("[Zentynal] Could not download the UI") end
local LoaderUI = loadstring(uiSrc, "@ZentynalLoaderUI")()
local ui = LoaderUI.Open({
	Title = "Zentynal", Subtitle = "Script Hub", Discord = DISCORD, GetKeyUrl = KEY_PAGE,
	SaveFile = "Zentynal/key.txt",
})
ui:Status("Downloading hub...", 0.15)

local hubSrc = httpGet(HUB_URL .. "?t=" .. tostring(math.floor(os.time() / 60))) or httpGet(HUB_URL)
if not hubSrc then error("[Zentynal] Could not download the hub") end
local hubFn, hubErr = loadstring(hubSrc, "@ZentynalHub")
if not hubFn then error("[Zentynal] Hub failed to compile: " .. tostring(hubErr)) end
ZT_PROTECTED[hubFn] = true
local Hub = hubFn()
-- one games.json entry may list several place ids (place_ids) or a universe_id (every place of the experience); make the hub treat the current place as the entry's place_id
pcall(function()
	for _, g in ipairs(Hub.LoadGames()) do
		local hit = false
		if type(g.place_ids) == "table" then
			for _, pid in ipairs(g.place_ids) do
				if tonumber(pid) == game.PlaceId then hit = true break end
			end
		end
		if not hit and g.universe_id and tonumber(g.universe_id) == game.GameId then hit = true end
		if hit then g.place_id = game.PlaceId end
	end
end)
ui:Status("Loading library...", 0.4)
-- flat black library (same API as ZentynalLib; game scripts are unchanged). Falls back to the normal library.
do
	local flatSrc = httpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ui2/ZentynalLibFlat.lua?t=" .. tostring(math.floor(os.time() / 60)))
	local flatFn = flatSrc and loadstring(flatSrc, "@ZentynalLibFlat")
	local okFlat, flatLib = false, nil
	if flatFn then okFlat, flatLib = pcall(flatFn) end
	if okFlat and type(flatLib) == "table" then pcall(Hub.UseLib, flatLib) end
end
local lib = Hub.LoadLib()
ui:Status("Fetching games...", 0.55)

local gameScript, info
local accepted = false
local premiumLocked = false
local premiumTransient = false
local premiumMsg

-- games.json entry for the current place (script path + premium flag)
local gameEntry
local allGames = {}
do
	local data = decode(httpGet(REPO .. "games.json?t=" .. tostring(math.floor(os.time() / 60))))
	if data and type(data.games) == "table" then
		allGames = data.games
		for _, g in ipairs(data.games) do
			local hit = tonumber(g.place_id) == game.PlaceId
			if not hit and g.universe_id and tonumber(g.universe_id) == game.GameId then hit = true end
			if not hit and type(g.place_ids) == "table" then
				for _, pid in ipairs(g.place_ids) do if tonumber(pid) == game.PlaceId then hit = true break end end
		end
			if hit then gameEntry = g break end
		end
	end
end

ui:SetGames(allGames)
ui:Status("Games loaded", 0.7)

-- Codes the free key server cannot answer for us. A premium key that hits one
-- of these must stop here instead of falling through to a generic "Invalid key".
local TERMINAL = {
	hwid_mismatch = "This key is locked to a different device.",
	expired       = "This premium key has expired.",
	rate_limited  = "Too many attempts. Try again in a minute.",
	banned        = "This device is banned.",
}

-- Premium keys skip the free key server entirely.
-- Returns: true, msg  |  false, errorCode  |  nil, errorCode (transient)
local function checkPremium(key)
	if not HWID then return nil, "no_hwid" end

	local body = httpPostJson(PREMIUM_API, { key = key, hwid = HWID, place_id = tostring(game.PlaceId) })
	if not body then return nil, "unreachable" end
	local data = decode(body)
	if not data then return nil, "bad_reply" end

	if not data.valid then
		return false, tostring(data.reason or data.error or "invalid_key")
	end

	accepted = true
	info = { ok = true, tier = "premium", expires_at = data.expires_at, game = gameEntry and gameEntry.name }

	-- Valid key: load the game script from the repo (games.json "script" path).
	-- Premium scripts live in the public repo; the key check above gates the loader.
	if gameEntry and type(gameEntry.script) == "string" then
		local src = fetchGatedScript(key, gameEntry.script, true)
		if type(src) == "string" and #src > 0 then
			gameScript = src
		elseif gameEntry.premium then
			premiumLocked = true
			premiumTransient = true
			premiumMsg = "Couldn't download the script. Re-run the loader to retry."
		end
	end

	if gameScript then return true, "Premium key valid. Loading " .. tostring(info.game or "script") .. "..." end
	return true, premiumMsg or "Premium key valid. This game isn't supported yet."
end

-- Free key check. POST keeps the key and device id out of the URL.
local function freeCheck(key)
	return decode((httpPostJson(API .. "/check", { key = key, hwid = HWID, place_id = tostring(game.PlaceId) })))
end

local usedKey -- the key that was accepted, sent to presence so it can label free/premium

local function checkKey(key)
	usedKey = key
	local pOk, pMsg = checkPremium(key)
	if pOk then return true, pMsg end
	if pMsg and TERMINAL[pMsg] then return false, TERMINAL[pMsg] end

	if not HWID then return false, "Could not get a device id for this executor." end
	local data = freeCheck(key)
	if not data then return false, "Could not reach the key server. Try again." end
	if data.ok then
		accepted, info = true, data
		if gameEntry and gameEntry.premium then
			premiumLocked = true
			gameScript = nil
			return true, "Key valid (free). " .. tostring(gameEntry.name) .. " is premium only."
		end
		if type(data.script) == "string" and #data.script > 0 then
			gameScript = data.script
			return true, "Key valid (" .. tostring(data.tier or "free") .. "). Loading " .. tostring(data.game or "script") .. "..."
		end
		-- Free game the key server doesn't know yet: load it from games.json / the repo.
		if gameEntry and not gameEntry.premium and type(gameEntry.script) == "string" then
			local src = fetchGatedScript(key, gameEntry.script, false)
			if type(src) == "string" and #src > 0 then
				gameScript = src
				return true, "Key valid (" .. tostring(data.tier or "free") .. "). Loading " .. tostring(gameEntry.name) .. "..."
			end
		end
		return true, "Key valid (" .. tostring(data.tier or "free") .. "). This game isn't supported yet."
	end
	return false, tostring(data.reason or "Invalid key.")
end

ZT_PROTECTED[checkPremium] = true
ZT_PROTECTED[freeCheck] = true
ZT_PROTECTED[checkKey] = true

local function copyKeyPage()
	if isFn(setclipboard) then pcall(setclipboard, KEY_PAGE) end
end
copyKeyPage() -- key page link is on the clipboard when the key screen opens

ui:AskKey({
	SaveFile = "Zentynal/key.txt",
	Validate = checkKey,
})

if not accepted then pcall(function() ui:Close() end) return end
local tier = info and info.tier or "free"
ENV.Zentynal = { tier = tier, expires_at = info and info.expires_at, hwid = HWID, discord = DISCORD, supported = gameScript ~= nil }

-- ╔══════════════════════════════════════════════════════════════════╗
-- ║                PRESENCE (active users board)                     ║
-- ╚══════════════════════════════════════════════════════════════════╝
-- Tells the presence edge function this script is running: who, which game,
-- which executor and for how long. Check-in every 60s in the background.
-- Never blocks or breaks the script if the server is down.
do
	local PRESENCE_API = SITE .. "/api/presence"
	local Players = game:GetService("Players")
	local lp = Players.LocalPlayer

	local function executorName()
		if isFn(identifyexecutor) then
			local ok, n, v = pcall(identifyexecutor)
			if ok and n then return v and (tostring(n) .. " " .. tostring(v)) or tostring(n) end
		end
		if isFn(getexecutorname) then
			local ok, n = pcall(getexecutorname)
			if ok and n then return tostring(n) end
		end
		return "Unknown"
	end

	local function gameName()
		if gameEntry and gameEntry.name then return gameEntry.name end
		local ok, p = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
		end)
		if ok and type(p) == "table" and p.Name then return p.Name end
		return nil
	end

	-- seconds since this client joined the server
	local function inGame() return math.floor(time()) end

	if HWID then
		task.spawn(function()
			local res = decode((httpPostJson(PRESENCE_API, {
				action = "start",
				hwid = HWID,
				key = usedKey,
				uid = lp and tostring(lp.UserId) or nil,
				name = lp and lp.Name or nil,
				place = tostring(game.PlaceId),
				job = tostring(game.JobId),
				game = gameName(),
				executor = executorName(),
				in_game = inGame(),
			})))
			if not (res and res.ok and type(res.session_id) == "string") then return end
			local sid = res.session_id
			local interval = math.max(tonumber(res.interval) or 60, 30)
			local alive = true

			pcall(function()
				Players.PlayerRemoving:Connect(function(p)
					if p == lp and alive then
						alive = false
						httpPostJson(PRESENCE_API, { action = "stop", session_id = sid, hwid = HWID, in_game = inGame() })
					end
				end)
			end)

			while alive do
				task.wait(interval)
				if not alive then break end
				local r = decode((httpPostJson(PRESENCE_API, { action = "beat", session_id = sid, hwid = HWID, in_game = inGame() })))
				if r and r.error == "session_gone" then break end
			end
		end)
	end
end
-- ╚═══════════════════════ END PRESENCE ══════════════════════════════╝

if premiumLocked then
	if premiumTransient then
		ui:Message("Load failed", premiumMsg or "Couldn't load the script. Re-run the loader to retry.", "bad")
	else
		ui:Message("Premium required", "This game needs a premium key. Buy one in the Discord (buy-premium).", "warn")
	end
	return
end

if not gameScript then
	ui:Message("Not supported yet", "Your key is saved. Pick a supported game from the list and teleport to it.", "accent")
	return
end

ui:Status("Loading script...", 1)
ui:Close()
lib.DestroyAll()
gameScript = applyGameFixups(gameScript, gameEntry, tier)
local fn, err = loadstring(gameScript, "@Zentynal-" .. tostring(info and info.game or "game"))
if not fn then error("[Zentynal] Game script failed to compile: " .. tostring(err)) end
ZT_PROTECTED[fn] = true
gameScript = nil
fn()
