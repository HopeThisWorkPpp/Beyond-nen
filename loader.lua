-- Zentynal Hub loader
-- Usage: loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/loader.lua"))()
-- Flow: key screen -> server checks key + device -> server returns the game script if the game is supported -> run it.
--
-- Premium games load from the premium API (session_token -> get-premium-script).
-- Free keys: the device id is sent only in POST bodies. The Get Key link holds a
-- one-time ticket from POST /start, never the device id.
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
    local REPORT_API = "https://phmyoevpgzcgbwuvvtok.supabase.co/functions/v1/report-tamper"

    local rawget  = rawget
    local rawset  = rawset
    local type    = type
    local pcall   = pcall
    local tostring = tostring
    local task    = task
    local game    = game

    local function isFn(x) return type(x) == "function" end

    local function httpPost(url, body)
        local req = (isFn(request) and request)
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

    -- LAYER 3 — loadstring / pcall native check
    local function checkNativeFn(fn, name)
        if not fn then return end
        local isNative = false
        if isFn(iscclosure) then
            local ok, v = pcall(iscclosure, fn) ; if ok then isNative = v end
        elseif isFn(isexecutorclosure) then
            local ok, v = pcall(isexecutorclosure, fn) ; if ok then isNative = not v end
        else
            return
        end
        if not isNative then
            nuke(name .. " appears to be monkeypatched")
        end
    end
    checkNativeFn(pcall,      "pcall")
    checkNativeFn(loadstring, "loadstring")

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

local API      = "https://key.robloxscriptvault.org"
local GETKEY   = "https://key.robloxscriptvault.org/getkey"
local HUB_URL  = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local DISCORD  = "https://discord.gg/8nsm67njG"
local PREMIUM_API       = "https://phmyoevpgzcgbwuvvtok.supabase.co/functions/v1/premium-key-check"
local PREMIUM_SCRIPT_API = "https://phmyoevpgzcgbwuvvtok.supabase.co/functions/v1/get-premium-script"
local REPO     = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"

local function isFn(x) return type(x) == "function" end

local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(body) == "string" then return body end
	local req = (isFn(request) and request) or (isFn(http_request) and http_request) or (syn and isFn(syn.request) and syn.request)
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
	local req = (isFn(request) and request) or (isFn(http_request) and http_request) or (syn and isFn(syn.request) and syn.request)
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

local hubSrc = httpGet(HUB_URL .. "?t=" .. tostring(math.floor(os.time() / 60))) or httpGet(HUB_URL)
if not hubSrc then error("[Zentynal] Could not download the hub") end
local hubFn, hubErr = loadstring(hubSrc, "@ZentynalHub")
if not hubFn then error("[Zentynal] Hub failed to compile: " .. tostring(hubErr)) end
ZT_PROTECTED[hubFn] = true
local Hub = hubFn()
-- one games.json entry may list several place ids (place_ids); make the hub treat the current one as the entry's place_id
pcall(function()
	for _, g in ipairs(Hub.LoadGames()) do
		if type(g.place_ids) == "table" then
			for _, pid in ipairs(g.place_ids) do
				if tonumber(pid) == game.PlaceId then g.place_id = game.PlaceId break end
			end
		end
	end
end)
local lib = Hub.LoadLib()

local gameScript, info
local accepted = false
local premiumLocked = false
local premiumTransient = false
local premiumMsg

-- games.json entry for the current place (script path + premium flag)
local gameEntry
do
	local data = decode(httpGet(REPO .. "games.json?t=" .. tostring(math.floor(os.time() / 60))))
	if data and type(data.games) == "table" then
		for _, g in ipairs(data.games) do
			local hit = tonumber(g.place_id) == game.PlaceId
			if not hit and type(g.place_ids) == "table" then
				for _, pid in ipairs(g.place_ids) do if tonumber(pid) == game.PlaceId then hit = true break end end
			end
			if hit then gameEntry = g break end
		end
	end
end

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

	if data.session_token then
		local scriptBody, scriptStatus = httpPostJson(PREMIUM_SCRIPT_API, { session_token = data.session_token })
		if scriptBody and scriptStatus == 200 then
			gameScript = scriptBody
		else
			local code = type(scriptBody) == "string" and scriptBody:match('"error"%s*:%s*"([%w_]+)"') or nil
			premiumLocked = true
			if code == "unsupported_game" then
				premiumMsg = nil
			else
				premiumTransient = true
				premiumMsg = "Couldn't load the script (" .. tostring(code or ("http_" .. tostring(scriptStatus))) .. "). Re-run the loader to retry."
			end
		end
	elseif gameEntry and gameEntry.premium then
		-- Key is valid but the server gave no session: show a retry message, not "unsupported".
		premiumLocked = true
		premiumTransient = true
		premiumMsg = "Couldn't start a premium session. Re-run the loader to retry."
	end

	-- Premium key on a FREE game: the premium server only knows premium games,
	-- so load the free game's script straight from games.json / the repo.
	if not gameScript and gameEntry and not gameEntry.premium and type(gameEntry.script) == "string" then
		local src = httpGet(REPO .. gameEntry.script .. "?t=" .. tostring(math.floor(os.time() / 60))) or httpGet(REPO .. gameEntry.script)
		if src and #src > 0 then
			gameScript = src
			premiumLocked = false
			premiumTransient = false
			premiumMsg = nil
		end
	end

	if gameScript then return true, "Premium key valid. Loading " .. tostring(info.game or "script") .. "..." end
	return true, premiumMsg or "Premium key valid. This game isn't supported yet."
end

-- Free key check. POST keeps the key and device id out of the URL.
local function freeCheck(key)
	return decode((httpPostJson(API .. "/check", { key = key, hwid = HWID, place_id = tostring(game.PlaceId) })))
end

local function checkKey(key)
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
			local src = httpGet(REPO .. gameEntry.script .. "?t=" .. tostring(math.floor(os.time() / 60))) or httpGet(REPO .. gameEntry.script)
			if type(src) == "string" and #src > 0 and not src:find("^404") then
				gameScript = src
				return true, "Key valid (" .. tostring(data.tier or "free") .. "). Loading " .. tostring(gameEntry.name) .. "..."
			end
		end
		return true, "Key valid (" .. tostring(data.tier or "free") .. "). This game isn't supported yet."
	end
	return false, tostring(data.reason or "Invalid key.")
end

-- Get Key link: asks the key server for a one-time ticket the first time the
-- user taps Get Key. The link only contains that ticket, never the device id.
local keyTicket
local function getKeyUrl()
	if not HWID then return nil end
	if not keyTicket then
		local data = decode((httpPostJson(API .. "/start", { hwid = HWID })))
		if data and data.ok and type(data.ticket) == "string" and data.ticket:match("^[a-z0-9]+$") then
			keyTicket = data.ticket
		end
	end
	if not keyTicket then return nil end
	return GETKEY .. "?t=" .. keyTicket
end

ZT_PROTECTED[checkPremium] = true
ZT_PROTECTED[freeCheck] = true
ZT_PROTECTED[checkKey] = true
ZT_PROTECTED[getKeyUrl] = true

lib.KeySystem({
	Title = "Zentynal Hub",
	Subtitle = "Key System",
	Discord = DISCORD,
	SaveFile = "Zentynal/key.txt",
	GetKeyUrl = getKeyUrl,
	Validate = checkKey,
})

if not accepted then return end
local tier = info and info.tier or "free"
ENV.Zentynal = { tier = tier, expires_at = info and info.expires_at, hwid = HWID, discord = DISCORD, supported = gameScript ~= nil }

if premiumLocked then
	local window = Hub.Unsupported({ Lib = lib })
	if premiumTransient then
		window:Notify({ Title = "Load failed", Content = premiumMsg or "Couldn't load the script. Re-run the loader to retry.", Duration = 10 })
	else
		window:Notify({ Title = "Premium required", Content = "This game needs a premium key. Buy one in the Discord (buy-premium).", Duration = 8 })
	end
	return
end

if not gameScript then
	-- Unsupported game: the key is accepted and saved. Show the hub with a "not supported yet" card.
	Hub.Unsupported({ Lib = lib })
	return
end

lib.DestroyAll()
local fn, err = loadstring(gameScript, "@Zentynal-" .. tostring(info and info.game or "game"))
if not fn then error("[Zentynal] Game script failed to compile: " .. tostring(err)) end
ZT_PROTECTED[fn] = true
gameScript = nil
fn()
