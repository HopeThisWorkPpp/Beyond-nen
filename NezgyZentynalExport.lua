-- EXPORT helper: builds the full standalone Rob Rush (Zentynal UI) script and saves it with writefile.
-- Run once, then upload RobRush_Zentynal_full.lua from your executor workspace folder as RobRush.
local SRC_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/nezgy"
local SELF_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/NezgyZentynal.lua"
local body = game:HttpGet(SELF_URL)
assert(type(body) == "string" and #body > 1000, "[Zentynal] could not download NezgyZentynal.lua")

-- reuse the builder: stop it right before it runs the result, and capture the built source
local marker = "local fn, err = loadstring(out)"
local s, e = string.find(body, marker, 1, true)
assert(s, "[Zentynal] builder layout changed")
body = string.sub(body, 1, s - 1) .. "return out\n"
local builder = assert(loadstring(body))
local out = builder()
assert(type(out) == "string" and #out > 100000, "[Zentynal] build produced no output")

local NAME = "RobRush_Zentynal_full.lua"
if writefile then
    writefile(NAME, out)
    warn("[Zentynal] Saved " .. #out .. " chars to your executor workspace folder as " .. NAME)
else
    warn("[Zentynal] This executor has no writefile")
    if setclipboard then setclipboard(out) warn("[Zentynal] Copied the full script to your clipboard instead") end
end
