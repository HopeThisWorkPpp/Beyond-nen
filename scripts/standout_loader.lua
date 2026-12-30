--[[
	Stand Out (Zentynal) - free + premium wrapper
	Free users get the free features. A Zentynal premium key unlocks the premium pages and cards
	(XP Farm, Bounty Hunt, Raids, World Events, Webhook, Insta Kill, Garden, Auto Roll ...).
	The tier comes from the Zentynal loader (getgenv().Zentynal.tier), same as every other game.
]]
local genv = (type(getgenv) == "function" and getgenv()) or _G
local SCRIPT = "https://raw.githubusercontent.com/zen56399-oss/Beyondnen/main/StandOut"

local z = genv.Zentynal
local tier = string.lower(tostring(type(z) == "table" and z.tier or "free"))
genv.ZENTYNAL_EDITION = (tier == "premium") and "Premium" or "Free"
warn("[StandOut wrapper] tier=" .. tier .. " edition=" .. genv.ZENTYNAL_EDITION)

local ok, src = pcall(game.HttpGet, game, SCRIPT)
if not ok or type(src) ~= "string" or #src < 1000 then
	warn("[StandOut wrapper] could not download the script: " .. tostring(src))
	return
end
local fn, err = loadstring(src)
if not fn then
	warn("[StandOut wrapper] script failed to compile: " .. tostring(err))
	return
end
return fn()
