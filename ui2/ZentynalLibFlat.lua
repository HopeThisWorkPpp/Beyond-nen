-- Zentynal UI: flat black style (test build)
-- Loads the current ZentynalLib.lua from main and restyles it at runtime:
-- pure black surfaces, thin borders, white accent, no gradients or glows, tighter corners.
-- Same API as ZentynalLib, so game scripts don't change.
-- Test: local lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-supra-style/ui2/ZentynalLibFlat.lua"))()

local BASE = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalLib.lua"

local THEME = [[local Theme = {
	-- Zentynal Flat: pure black surfaces, thin grey borders, white accent (no gradients)
	bg = Color3.fromRGB(0, 0, 0),
	sidebar = Color3.fromRGB(8, 8, 8),
	panel = Color3.fromRGB(12, 12, 12),
	panelHi = Color3.fromRGB(20, 20, 20),
	panelAlt = Color3.fromRGB(26, 26, 26),
	tile = Color3.fromRGB(16, 16, 16),
	stroke = Color3.fromRGB(38, 38, 38),
	strokeHi = Color3.fromRGB(70, 70, 70),
	text = Color3.fromRGB(245, 245, 245),
	textDim = Color3.fromRGB(160, 160, 160),
	textMute = Color3.fromRGB(105, 105, 105),
	accent = Color3.fromRGB(235, 235, 235),
	accent2 = Color3.fromRGB(235, 235, 235), -- same as accent: flat, no gradient
	accentText = Color3.fromRGB(0, 0, 0),
	off = Color3.fromRGB(34, 34, 34),
	good = Color3.fromRGB(74, 222, 128),
	warn = Color3.fromRGB(250, 204, 21),
	bad = Color3.fromRGB(248, 113, 113),
	discord = Color3.fromRGB(88, 101, 242),
	white = Color3.fromRGB(255, 255, 255),
}
]]

local function patch(src)
	local function rep(old, new)
		local a, b = string.find(src, old, 1, true)
		if not a then warn("[Zentynal flat] patch target not found: " .. string.sub(old, 1, 48)) return end
		src = string.sub(src, 1, a - 1) .. new .. string.sub(src, b + 1)
	end

	-- 1. theme
	local ts = string.find(src, "local Theme = {", 1, true)
	local te = ts and select(2, string.find(src, "}\n", ts, true))
	if ts and te then src = string.sub(src, 1, ts - 1) .. THEME .. string.sub(src, te + 1) else warn("[Zentynal flat] Theme block not found") end

	-- 2. tighter corners
	rep('local function corner(parent, r) return mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, parent) end',
		'-- Flat look: tighter corners everywhere\nlocal FLAT_MAX_RADIUS = 8\nlocal function corner(parent, r) return mk("UICorner", { CornerRadius = UDim.new(0, math.min(r or 8, FLAT_MAX_RADIUS)) }, parent) end')

	-- 3. no gradients: both stops use the first colour, fading gradients (glows/washes/rings) stay invisible
	rep('local g = mk("UIGradient", { Rotation = rot or 0, Color = ColorSequence.new(Theme[keyA or "accent"], Theme[keyB or "accent2"]) }, parent)',
		'local g = mk("UIGradient", { Rotation = rot or 0, Color = ColorSequence.new(Theme[keyA or "accent"], Theme[keyA or "accent"]) }, parent)')
	rep('if transparency then g.Transparency = transparency end',
		'if transparency then g.Transparency = NumberSequence.new(1) end')
	rep('gradients[g] = { keyA or "accent", keyB or "accent2" }', 'gradients[g] = { keyA or "accent", keyA or "accent" }')
	rep('pcall(function() g.Color = ColorSequence.new(Theme[keys[1]], Theme[keys[2]]) end)',
		'pcall(function() g.Color = ColorSequence.new(Theme[keys[1]], Theme[keys[1]]) end)')
	rep('local d = 1 - (amount or 0.12)', 'local d = 1 -- flat: no bottom shading')

	-- 4. splash glow off
	rep('Image = "rbxassetid://6014261993", ImageTransparency = 0.55 }, root)',
		'Image = "rbxassetid://6014261993", ImageTransparency = 0.55, Visible = false }, root) -- flat: no glow')

	return src
end

local src = game:HttpGet(BASE .. "?t=" .. tostring(os.time()))
local fn, err = loadstring(patch(src), "@ZentynalLibFlat")
if not fn then error("[Zentynal flat] " .. tostring(err)) end
local lib = fn()

-- Keep the flat palette: the hub calls lib.SetTheme(<pink preset>) after loading, which would undo it.
-- Full palettes (presets) get the flat surfaces + accent forced; partial tables (user accent picker) pass through.
local FLAT = {}
for k, v in pairs(lib.Theme) do FLAT[k] = v end
local origSetTheme = lib.SetTheme
if type(origSetTheme) == "function" then
	lib.SetTheme = function(t)
		if type(t) == "table" and t.bg ~= nil then
			local m = {}
			for k, v in pairs(t) do m[k] = v end
			for k, v in pairs(FLAT) do m[k] = v end
			return origSetTheme(m)
		end
		return origSetTheme(t)
	end
end
if lib.Presets then
	for name, p in pairs(lib.Presets) do
		if type(p) == "table" and p.bg ~= nil then
			for k, v in pairs(FLAT) do p[k] = v end
		end
	end
end
return lib
