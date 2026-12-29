--[[
	Calamity (Zentynal) - free + premium wrapper
	Free users get the free features. A Zentynal premium key unlocks the premium rows
	(Instant Kill, Boss Hop, Promote, Handover, Rejoin, Auto Load/Slot, Reload, Discord hook).
	The tier comes from the Zentynal loader (getgenv().Zentynal.tier), same as every other game.
]]
local genv = (type(getgenv) == "function" and getgenv()) or _G
local RAW = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"
local SCRIPT = "https://raw.githubusercontent.com/zen56399-oss/Beyondnen/main/Calamity"

local z = genv.Zentynal
local premium = type(z) == "table" and string.lower(tostring(z.tier or "free")) == "premium"
warn("[Calamity wrapper] tier=" .. tostring(type(z) == "table" and z.tier) .. " PAID=" .. tostring(premium))

local src = game:HttpGet(SCRIPT)
src = string.gsub(src, "local PAID = false", "local PAID = " .. tostring(premium), 1)
src = string.gsub(src, "https://raw%.githubusercontent%.com/ZentynalStar1/Zentynal/main/Scripts/calamity/calamity%.lua", RAW .. "scripts/calamity_loader.lua")
src = string.gsub(src, "https://raw%.githubusercontent%.com/ZentynalStar1/Zentynal/main/Loader/loader%.lua", RAW .. "loader.lua")

local fn, err = loadstring(src)
if not fn then
	warn("[Calamity] failed to load: " .. tostring(err))
	return
end
local ok, res = xpcall(fn, function(e) return tostring(e) .. "\n" .. debug.traceback() end)
if not ok then
	warn("[Calamity wrapper] script error: " .. tostring(res))
end
return res
