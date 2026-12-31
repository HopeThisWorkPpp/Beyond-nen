--[[
	Attack on Titan Revolution (Zentynal) - free + premium wrapper
	Free users get the free hub. The tier comes from the Zentynal loader (getgenv().Zentynal.tier),
	same as every other game. The script itself only runs when game.GameId == 4658598196.
]]
local genv = (type(getgenv) == "function" and getgenv()) or _G
local SCRIPT = "https://raw.githubusercontent.com/zen56399-oss/Beyondnen/main/AttackOnTitanRevolution"

local z = genv.Zentynal
local tier = string.lower(tostring(type(z) == "table" and z.tier or "free"))
genv.ZENTYNAL_EDITION = (tier == "premium") and "Premium" or "Free"
warn("[AOTR wrapper] tier=" .. tier .. " edition=" .. genv.ZENTYNAL_EDITION)

local ok, src = pcall(game.HttpGet, game, SCRIPT)
if not ok or type(src) ~= "string" or #src < 1000 then
	warn("[AOTR wrapper] could not download the script: " .. tostring(src))
	return
end
local fn, err = loadstring(src)
if not fn then
	warn("[AOTR wrapper] script failed to compile: " .. tostring(err))
	return
end
return fn()
