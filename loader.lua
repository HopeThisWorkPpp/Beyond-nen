-- Zentynal Hub loader
-- Usage: loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/loader.lua"))()
-- Flow: key screen -> server checks key + device -> server returns the game script if the game is supported -> run it.
--
-- CHANGED vs. original: premium games no longer load from games/*.lua on
-- GitHub. checkPremium now calls premium-key-check with POST (key/hwid off
-- the URL), and if it returns a session_token, that token is exchanged with
-- get-premium-script for the actual source. Free games are untouched.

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

-- NEW: JSON POST helper, used for the two premium calls so key/hwid don't
-- ride in a URL (and don't end up in server logs as plain query params).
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
	-- Fallback for executors without request/http_request/syn.request:
	-- HttpService:PostAsync works on stock Roblox but many executors restrict it.
	local ok2, body2 = pcall(function()
		return HttpService:PostAsync(url, payload, Enum.HttpContentType.ApplicationJson)
	end)
	if ok2 and type(body2) == "string" then return body2, 200 end
	return nil
end

local function urlEncode(s)
	return HttpService:UrlEncode(tostring(s or ""))
end

-- Device id: stable per executor install
local function getHwid()
	if isFn(gethwid) then local ok, v = pcall(gethwid) if ok and v and v ~= "" then return tostring(v) end end
	local ok, v = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
	if ok and v and v ~= "" then return tostring(v) end
	-- CHANGED: no more UserId fallback — it's trivially spoofable and means
	-- key-sharing only requires telling someone your Roblox UserId. If we
	-- can't get a real device id, refuse rather than pretend we have one.
	return nil
end

local HWID = getHwid()

local hubSrc = httpGet(HUB_URL .. "?t=" .. tostring(math.floor(os.time() / 60))) or httpGet(HUB_URL)
if not hubSrc then error("[Zentynal] Could not download the hub") end
local hubFn, hubErr = loadstring(hubSrc, "@ZentynalHub")
if not hubFn then error("[Zentynal] Hub failed to compile: " .. tostring(hubErr)) end
local Hub = hubFn()
local lib = Hub.LoadLib()

local gameScript, info
local accepted = false
local premiumLocked = false

-- games.json entry for the current place (script path + premium flag)
local gameEntry
do
	local body = httpGet(REPO .. "games.json?t=" .. tostring(math.floor(os.time() / 60)))
	local ok, data = pcall(function() return HttpService:JSONDecode(body or "") end)
	if ok and type(data) == "table" and type(data.games) == "table" then
		for _, g in ipairs(data.games) do
			if tonumber(g.place_id) == game.PlaceId then gameEntry = g break end
		end
	end
end

-- Premium keys skip the free key server entirely.
-- CHANGED: POST instead of GET, and on success exchange the session_token
-- for the actual script via get-premium-script instead of pulling it
-- straight from the public repo.
local function checkPremium(key)
	if not HWID then return nil end

	local body = httpPostJson(PREMIUM_API, { key = key, hwid = HWID, place_id = tostring(game.PlaceId) })
	if not body then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok or type(data) ~= "table" then return nil end
	if not data.valid then return false end

	accepted = true
	info = { ok = true, tier = "premium", expires_at = data.expires_at, game = gameEntry and gameEntry.name }

	if data.session_token then
		local scriptBody, status = httpPostJson(PREMIUM_SCRIPT_API, { session_token = data.session_token })
		if scriptBody and status == 200 then
			gameScript = scriptBody
		end
		-- A non-200 here (e.g. {"error":"unsupported_game"}) just means no
		-- script was returned; gameScript stays nil and we fall through to
		-- the "accepted but unsupported" message below, same as before.
	end

	if gameScript then return true, "Premium key valid. Loading " .. tostring(info.game or "script") .. "..." end
	return true, "Premium key valid. This game isn't supported yet."
end

local function checkKey(key)
	local pOk, pMsg = checkPremium(key)
	if pOk then return true, pMsg end
	if not HWID then return false, "Could not get a device id for this executor." end
	local url = API .. "/check?key=" .. urlEncode(key) .. "&hwid=" .. urlEncode(HWID) .. "&place_id=" .. urlEncode(game.PlaceId)
	local body = httpGet(url)
	if not body then return false, "Could not reach the key server. Try again." end
	local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok or type(data) ~= "table" then return false, "Key server sent a bad reply." end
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
		return true, "Key valid (" .. tostring(data.tier or "free") .. "). This game isn't supported yet."
	end
	return false, tostring(data.reason or "Invalid key.")
end

lib.KeySystem({
	Title = "Zentynal Hub",
	Subtitle = "Key System",
	Discord = DISCORD,
	SaveFile = "Zentynal/key.txt",
	GetKeyUrl = GETKEY .. "?hwid=" .. urlEncode(HWID or ""),
	Validate = checkKey,
})

if not accepted then return end
local tier = info and info.tier or "free"
ENV.Zentynal = { tier = tier, expires_at = info and info.expires_at, hwid = HWID, discord = DISCORD, supported = gameScript ~= nil }

if premiumLocked then
	local window = Hub.Unsupported({ Lib = lib })
	window:Notify({ Title = "Premium required", Content = "This game needs a premium key. Buy one in the Discord (buy-premium).", Duration = 8 })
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
fn()
