--[[
	ZentynalLibExt  v1
	Loads ZentynalLib.lua and adds the v3.3 widgets (Section:Banner, Section:Table, Section:Progress)
	plus the "Obsidian" theme, without editing the main library file.

		local lib = loadstring(game:HttpGet(REPO .. "ZentynalLibExt.lua"))()
		-- for hub scripts: Hub.UseLib(lib) before Hub.Create(...)
]]
local ENV = (type(getgenv) == "function" and getgenv()) or _G
local REPO = (type(ENV.ZentynalRepo) == "string" and ENV.ZentynalRepo ~= "" and ENV.ZentynalRepo)
	or "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"

local base = game:HttpGet(REPO .. "ZentynalLib.lua")
local widgets = game:HttpGet(REPO .. "ZentynalWidgets.lua")

local marker = "\n\treturn S\nend\n"
local cut = string.find(base, "function Library.CreateWindow", 1, true)
local pos, i = nil, 1
while cut do
	local a = string.find(base, marker, i, true)
	if not a or a > cut then break end
	pos = a
	i = a + 1
end

local source = base
if pos then
	source = string.sub(base, 1, pos) .. widgets .. string.sub(base, pos + #marker)
else
	warn("[ZentynalLibExt] splice point not found, loading the base library without the new widgets")
end

local lib = loadstring(source)()

lib.Presets.Obsidian = {
	bg = Color3.fromRGB(12, 12, 13), sidebar = Color3.fromRGB(15, 15, 16), panel = Color3.fromRGB(20, 20, 21),
	panelHi = Color3.fromRGB(28, 28, 30), panelAlt = Color3.fromRGB(33, 33, 35), tile = Color3.fromRGB(26, 26, 28),
	stroke = Color3.fromRGB(38, 38, 41), strokeHi = Color3.fromRGB(64, 64, 69), text = Color3.fromRGB(245, 245, 247),
	textDim = Color3.fromRGB(160, 160, 166), textMute = Color3.fromRGB(106, 106, 112), off = Color3.fromRGB(46, 46, 50),
	accent = Color3.fromRGB(236, 72, 153), accent2 = Color3.fromRGB(150, 110, 255), accentText = Color3.fromRGB(255, 255, 255),
}
lib.ExtVersion = "1"
return lib
