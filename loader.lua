-- Zentynal Hub loader
-- Usage: loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/loader.lua"))()
-- Flow: key screen -> server checks key + device -> server returns the game script if the game is supported -> run it.

local HttpService = game:GetService("HttpService")
local ENV = (type(getgenv) == "function" and getgenv()) or _G

local API      = "https://key.robloxscriptvault.org"
local GETKEY   = "https://key.robloxscriptvault.org/getkey"
local HUB_URL  = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local DISCORD  = "https://discord.gg/8nsm67njG"
local PREMIUM_API = "https://phmyoevpgzcgbwuvvtok.supabase.co/functions/v1/premium-key-check"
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

local function urlEncode(s)
	return HttpService:UrlEncode(tostring(s or ""))
end

-- Device id: stable per executor install
local function getHwid()
	if isFn(gethwid) then local ok, v = pcall(gethwid) if ok and v and v ~= "" then return tostring(v) end end
	local ok, v = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
	if ok and v and v ~= "" then return tostring(v) end
	return tostring(game:GetService("Players").LocalPlayer.UserId)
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

-- Premium keys skip the free key server entirely
local function checkPremium(key)
	local body = httpGet(PREMIUM_API .. "?key=" .. urlEncode(key) .. "&hwid=" .. urlEncode(HWID))
	if not body then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok or type(data) ~= "table" then return nil end
	if not data.valid then return false end
	accepted = true
	info = { ok = true, tier = "premium", expires_at = data.expires_at, game = gameEntry and gameEntry.name }
	if gameEntry and gameEntry.script then
		gameScript = httpGet(REPO .. gameEntry.script .. "?t=" .. tostring(math.floor(os.time() / 60))) or httpGet(REPO .. gameEntry.script)
	end
	if gameScript then return true, "Premium key valid. Loading " .. tostring(info.game or "script") .. "..." end
	return true, "Premium key valid. This game isn't supported yet."
end

local function checkKey(key)
	local pOk, pMsg = checkPremium(key)
	if pOk then return true, pMsg end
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
	GetKeyUrl = GETKEY .. "?hwid=" .. urlEncode(HWID),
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
