-- Zentynal Hub loader
-- Usage: loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/loader.lua"))()
-- Flow: key screen -> server checks key + device -> server returns the game script if the game is supported -> run it.

local HttpService = game:GetService("HttpService")
local ENV = (type(getgenv) == "function" and getgenv()) or _G

local API      = "https://key.robloxscriptvault.org"
local GETKEY   = "https://key.robloxscriptvault.org/getkey"
local LIB_URL  = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalLib.lua"
local DISCORD  = "https://discord.gg/8nsm67njG"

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

local libSrc = httpGet(LIB_URL)
if not libSrc then error("[Zentynal] Could not download the UI library") end
local lib = loadstring(libSrc, "@ZentynalLib")()

local gameScript, info
local accepted = false

local function checkKey(key)
	local url = API .. "/check?key=" .. urlEncode(key) .. "&hwid=" .. urlEncode(HWID) .. "&place_id=" .. urlEncode(game.PlaceId)
	local body = httpGet(url)
	if not body then return false, "Could not reach the key server. Try again." end
	local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok or type(data) ~= "table" then return false, "Key server sent a bad reply." end
	if data.ok then
		accepted, info = true, data
		if type(data.script) == "string" and #data.script > 0 then
			gameScript = data.script
			return true, "Key valid (" .. tostring(data.tier or "free") .. "). Loading " .. tostring(data.game or "script") .. "..."
		end
		return true, "Key valid (" .. tostring(data.tier or "free") .. "). This game is not supported yet."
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

if not gameScript then
	-- Unsupported game. A saved key skips the key screen, so without this nothing would appear.
	-- Open the hub window so the player knows the key worked and the game just isn't supported yet.
	local window = lib.CreateWindow({
		Title = "Zentynal Hub",
		Subtitle = "Game not supported",
		Discord = DISCORD,
		Plan = (string.lower(tostring(tier)) == "premium") and "Premium" or "Free",
	})
	window:BuildHome({ Discord = DISCORD })

	local gamesTab = window:AddTab("Games", "Games")
	local s = gamesTab:Section("This game")
	s:Label("This game isn't supported yet.")
	s:Label("Place ID: " .. tostring(game.PlaceId))
	s:Label("Your key is saved. Supported games load right away.")
	s:Button({ Text = "Copy Place ID (to suggest this game)", Callback = function()
		if isFn(setclipboard) then pcall(setclipboard, tostring(game.PlaceId)) end
		window:Notify({ Title = "Copied", Content = "Place ID copied. Post it in the Discord suggestions channel.", Duration = 5 })
	end })

	window:BuildInterface(window:AddTab("Settings", "Settings"))
	window:Notify({ Title = "Zentynal Hub", Content = "Key accepted. This game isn't supported yet.", Duration = 6 })
	return
end

lib.DestroyAll()
local fn, err = loadstring(gameScript, "@Zentynal-" .. tostring(info and info.game or "game"))
if not fn then error("[Zentynal] Game script failed to compile: " .. tostring(err)) end
fn()
