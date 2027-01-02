-- Flat black test launcher (no pink)
-- Run: loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-supra-style/ui2/ZentynalFlatTest.lua"))()

local lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-supra-style/ui2/ZentynalLibFlat.lua"))()
local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"))()

-- The hub has its own pink palette and falls back to it. Replace it with the flat one.
for k, v in pairs(lib.Theme) do
	Hub.Theme[k] = v
end

Hub.Create({ Game = "Test", Lib = lib })
