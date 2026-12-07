--[[
	Zentynal UI  v3.2
	Mobile + PC friendly script hub UI library.

	Quick start:
		local lib = loadstring(game:HttpGet(URL))()
		local window = lib.CreateWindow({ Title = "Zentynal", Subtitle = "Beyond Nen", Discord = "https://discord.gg/xxxx" })
		window:BuildHome({ Discord = "...", Website = "..." })   -- Home + Info tabs (optional)
		window:AddGroup("Farm")
		local tab = window:AddTab("Raid", "Raid")
		local sec = tab:Section("Tower of Trials")            -- or tab:Section("Title", { Side = "Right", Collapsed = false })
		sec:Toggle({ Text = "Auto Raid", Default = false, Callback = function(v) end })
		sec:Slider({ Text = "Stop After Floor", Min = 0, Max = 100, Default = 0, Format = "%d", Callback = function(v) end })
		sec:Dropdown({ Text = "Target", Options = {"Nearest","Strongest"}, Default = "Nearest", Callback = function(v) end })
		sec:Button({ Text = "Go To Raids NPC", Callback = function() end })
		sec:TextBox({ Text = "Name", Placeholder = "...", Callback = function(text) end })
		sec:Keybind({ Text = "Toggle Farm", Default = Enum.KeyCode.F, Callback = function() end })
		sec:Stats({ {"Tokens", 102}, {"Floor", function() return 17 end} }, 3)
		sec:Label("Some text")
		window:Notify({ Title = "Hello", Content = "Loaded!", Duration = 4 })
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local LIB_NAME = "Zentynal"
local VERSION = "3.2.0"

-- ═══════════════════════════════════════════════════════════════════════
-- Theme (live re-paintable)
-- ═══════════════════════════════════════════════════════════════════════
local Theme = {
	-- Zentynal: layered charcoal-violet with a pink -> violet accent
	bg = Color3.fromRGB(15, 13, 19),
	sidebar = Color3.fromRGB(18, 16, 23),
	panel = Color3.fromRGB(24, 22, 30),
	panelHi = Color3.fromRGB(33, 30, 41),
	panelAlt = Color3.fromRGB(38, 35, 47),
	tile = Color3.fromRGB(29, 27, 36),
	stroke = Color3.fromRGB(44, 41, 55),
	strokeHi = Color3.fromRGB(72, 66, 90),
	text = Color3.fromRGB(250, 247, 255),
	textDim = Color3.fromRGB(164, 158, 178),
	textMute = Color3.fromRGB(112, 106, 128),
	accent = Color3.fromRGB(236, 72, 153),
	accent2 = Color3.fromRGB(150, 110, 255), -- second gradient stop
	accentText = Color3.fromRGB(255, 255, 255),
	off = Color3.fromRGB(50, 47, 61),
	good = Color3.fromRGB(74, 222, 128),
	warn = Color3.fromRGB(250, 204, 21),
	bad = Color3.fromRGB(248, 113, 113),
	discord = Color3.fromRGB(88, 101, 242),
	white = Color3.fromRGB(255, 255, 255),
}

local Presets = {
	Classic = {
		bg = Color3.fromRGB(20, 20, 20), sidebar = Color3.fromRGB(24, 23, 23), panel = Color3.fromRGB(29, 28, 28),
		panelHi = Color3.fromRGB(38, 36, 36), panelAlt = Color3.fromRGB(42, 40, 40), tile = Color3.fromRGB(34, 32, 32),
		stroke = Color3.fromRGB(50, 46, 47), strokeHi = Color3.fromRGB(78, 71, 73), text = Color3.fromRGB(255, 248, 240),
		textDim = Color3.fromRGB(155, 146, 143), textMute = Color3.fromRGB(110, 103, 102), off = Color3.fromRGB(54, 50, 51),
		accent = Color3.fromRGB(194, 50, 107), accent2 = Color3.fromRGB(255, 112, 154), accentText = Color3.fromRGB(255, 255, 255),
	},
	Midnight = { accent = Color3.fromRGB(139, 112, 255), accent2 = Color3.fromRGB(236, 72, 153), accentText = Color3.fromRGB(255, 255, 255) },
	Mint = { accent = Color3.fromRGB(52, 211, 153), accent2 = Color3.fromRGB(34, 211, 238), accentText = Color3.fromRGB(10, 20, 16) },
	Crimson = { accent = Color3.fromRGB(239, 68, 68), accent2 = Color3.fromRGB(249, 115, 22), accentText = Color3.fromRGB(255, 255, 255) },
	Ocean = { accent = Color3.fromRGB(56, 189, 248), accent2 = Color3.fromRGB(99, 102, 241), accentText = Color3.fromRGB(8, 20, 30) },
	Sunset = { accent = Color3.fromRGB(251, 146, 60), accent2 = Color3.fromRGB(244, 63, 94), accentText = Color3.fromRGB(30, 14, 4) },
	Aurora = { accent = Color3.fromRGB(45, 212, 191), accent2 = Color3.fromRGB(168, 85, 247), accentText = Color3.fromRGB(6, 22, 20) },
	Gold = { accent = Color3.fromRGB(250, 204, 21), accent2 = Color3.fromRGB(245, 158, 11), accentText = Color3.fromRGB(28, 20, 2) },
	Mono = { accent = Color3.fromRGB(232, 232, 238), accent2 = Color3.fromRGB(150, 150, 162), accentText = Color3.fromRGB(14, 14, 18) },
}

do
	local full = {}
	for k, v in pairs(Theme) do full[k] = v end
	Presets.Zentynal = full
end

local Library = {
	Theme = Theme,
	Presets = Presets,
	Version = VERSION,
	Windows = {},
	Flags = {},
}

local themed = {}       -- [Instance] = { Prop = themeKey }
local themeHooks = {}   -- functions re-run on theme change
local gradients = {}    -- [UIGradient] = { keyA, keyB }

local function accentPair(c)
	local h, sat, v = c:ToHSV()
	return Color3.fromHSV((h + 0.09) % 1, math.clamp(sat, 0, 1), v)
end

local function paint(inst, map)
	local entry = themed[inst]
	if not entry then entry = {} themed[inst] = entry end
	for prop, key in pairs(map) do
		entry[prop] = key
		inst[prop] = Theme[key]
	end
	return inst
end

local function onTheme(fn)
	table.insert(themeHooks, fn)
	fn()
	return fn
end

function Library.SetTheme(patch)
	if type(patch) == "string" then patch = Presets[patch] end
	for k, v in pairs(patch or {}) do Theme[k] = v end
	-- older presets only set accent: derive a matching second gradient stop
	if patch and patch.accent and not patch.accent2 then Theme.accent2 = accentPair(patch.accent) end
	for g, keys in pairs(gradients) do
		if g.Parent == nil then
			gradients[g] = nil
		else
			pcall(function() g.Color = ColorSequence.new(Theme[keys[1]], Theme[keys[2]]) end)
		end
	end
	for inst, map in pairs(themed) do
		if inst.Parent == nil then
			themed[inst] = nil
		else
			for prop, key in pairs(map) do
				if Theme[key] ~= nil then pcall(function() inst[prop] = Theme[key] end) end
			end
		end
	end
	for _, fn in ipairs(themeHooks) do pcall(fn) end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Helpers
-- ═══════════════════════════════════════════════════════════════════════
local function isFn(x) return type(x) == "function" end

local function mk(className, props, parent)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do inst[k] = v end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(parent, r) return mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, parent) end

local function stroke(parent, key, tr, th)
	local s = mk("UIStroke", {
		Thickness = th or 1,
		Transparency = tr or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
	paint(s, { Color = key or "stroke" })
	return s
end

local function pad(parent, t, b, l, r)
	return mk("UIPadding", {
		PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0),
		PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0),
	}, parent)
end

local function list(parent, gap, horizontal)
	return mk("UIListLayout", {
		Padding = UDim.new(0, gap or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
	}, parent)
end

-- Height from the layout's content, measured in code.
-- AutomaticSize mis-measures inside a UIScale (the window is scaled to fit,
-- most on mobile), which made cards and columns overlap. AbsoluteContentSize
-- is in screen pixels, so divide by the window scale to get layout units.
local function fitY(frame, layout, extra, window)
	local function apply()
		local s = (window and window._uiScale and window._uiScale.Scale) or 1
		if s < 0.01 then s = 1 end
		local h = math.ceil(layout.AbsoluteContentSize.Y / s) + (extra or 0)
		local cur = frame.Size
		if cur.Y.Scale ~= 0 or cur.Y.Offset ~= h then
			frame.Size = UDim2.new(cur.X.Scale, cur.X.Offset, 0, h)
		end
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(apply)
	apply()
	return apply
end

-- Theme-aware two-stop gradient (repaints with SetTheme)
local function gradient(parent, keyA, keyB, rot, transparency)
	local g = mk("UIGradient", { Rotation = rot or 0, Color = ColorSequence.new(Theme[keyA or "accent"], Theme[keyB or "accent2"]) }, parent)
	if transparency then g.Transparency = transparency end
	gradients[g] = { keyA or "accent", keyB or "accent2" }
	return g
end

-- Static shading gradient: darkens the bottom of a frame, whatever its colour
local function shadeGrad(parent, amount, rot)
	local d = 1 - (amount or 0.12)
	return mk("UIGradient", { Rotation = rot or 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(d, d, d)) }, parent)
end

local function fadeSeq(a, b, c)
	if c then
		return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(0.5, b), NumberSequenceKeypoint.new(1, c) })
	end
	return NumberSequence.new(a, b)
end

local function tween(obj, props, t, style, dir)
	if not obj then return end
	local tw = TweenService:Create(obj, TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

-- Rotating gradients (logo rings, loader orbits): one shared loop
local spinners = {}
local spinConn
local function spin(g, speed)
	spinners[g] = speed or 90
	if not spinConn then
		spinConn = RunService.RenderStepped:Connect(function(dt)
			for gg, sp in pairs(spinners) do
				if gg.Parent == nil then spinners[gg] = nil else gg.Rotation = (gg.Rotation + sp * dt) % 360 end
			end
		end)
	end
	return g
end

local function label(parent, props)
	local l = mk("TextLabel", {
		BackgroundTransparency = 1,
		Font = props.Font or Enum.Font.GothamMedium,
		Text = props.Text or "",
		TextSize = props.TextSize or 13,
		TextXAlignment = props.AlignX or Enum.TextXAlignment.Left,
		TextYAlignment = props.AlignY or Enum.TextYAlignment.Center,
		TextWrapped = props.Wrapped or false,
		TextTruncate = props.Truncate and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None,
		RichText = props.Rich or false,
		Size = props.Size or UDim2.new(1, 0, 0, 16),
		Position = props.Position or UDim2.new(),
		AnchorPoint = props.Anchor or Vector2.zero,
		AutomaticSize = props.AutoSize or Enum.AutomaticSize.None,
		LayoutOrder = props.Order or 0,
		ZIndex = props.ZIndex or 1,
	}, parent)
	paint(l, { TextColor3 = props.Color or "text" })
	return l
end

local function isCompact()
	local cam = workspace.CurrentCamera
	local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if vs.X > 0 and (vs.X < 820 or vs.Y < 500) then return true end
	return UserInputService.TouchEnabled == true and UserInputService.KeyboardEnabled ~= true
end

local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function copy(text)
	text = tostring(text or "")
	local f = (isFn(setclipboard) and setclipboard) or (isFn(toclipboard) and toclipboard) or (isFn(set_clipboard) and set_clipboard)
	if f then return pcall(f, text) end
	return false
end
Library.Copy = copy

local function executorName()
	local ok, name = pcall(function() return identifyexecutor and identifyexecutor() end)
	if ok and type(name) == "string" and name ~= "" then return name end
	ok, name = pcall(function() return getexecutorname and getexecutorname() end)
	if ok and type(name) == "string" and name ~= "" then return name end
	return "Unknown"
end
Library.ExecutorName = executorName

local function parentGui(gui)
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	pcall(function() if protectgui then protectgui(gui) end end)
	if isFn(gethui) then
		local ok, hui = pcall(gethui)
		if ok and hui then gui.Parent = hui return end
	end
	local ok = pcall(function() gui.Parent = game:GetService("CoreGui") end)
	if ok and gui.Parent then return end
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function maskName(name)
	name = tostring(name or "")
	if #name <= 2 then return name end
	return name:sub(1, 2) .. string.rep("*", math.min(#name - 2, 12))
end

-- Drag manager (mouse + touch)
local Drag = { fn = nil, init = false }
function Drag.start(fn)
	if not Drag.init then
		Drag.init = true
		UserInputService.InputChanged:Connect(function(input)
			if Drag.fn and isMove(input) then Drag.fn(input) end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if isPress(input) then Drag.fn = nil end
		end)
	end
	Drag.fn = fn
end

-- ═══════════════════════════════════════════════════════════════════════
-- Icons (drawn with frames, so no asset ids needed)
-- ═══════════════════════════════════════════════════════════════════════
local ICON_KIND = {
	home = "home", main = "home", lobby = "home",
	info = "info", game = "grid", status = "grid", stats = "list", progression = "list",
	player = "user", players = "user", welcome = "user", character = "user",
	combat = "crosshair", aim = "crosshair", weapon = "sliders", pvp = "crosshair",
	farm = "circle", mob = "circle", boss = "flame", raid = "flame", climb = "bolt",
	teleport = "pin", movement = "bolt", tp = "pin", servers = "list", npcs = "pin", locations = "pin",
	visuals = "eye", esp = "eye",
	settings = "gear", config = "gear", interface = "sliders",
	gathering = "funnel", mining = "funnel", mine = "funnel", fish = "drop",
	loot = "drop", chests = "drop", merchant = "drop", shop = "drop",
	exam = "shield", security = "shield", compatibility = "shield",
	quests = "list", quest = "list", changelog = "list",
	premium = "spark", credits = "spark", tip = "spark", talent = "spark", cards = "spark",
	meditation = "circle", node = "spark", utility = "dots", misc = "dots",
	bug = "dots", suggestions = "dots", favorites = "spark", skip = "bolt",
}

local function iconKind(name)
	local n = string.lower(tostring(name or ""))
	if ICON_KIND[n] then return ICON_KIND[n] end
	for word in n:gmatch("%a+") do
		if ICON_KIND[word] then return ICON_KIND[word] end
	end
	return "dot"
end

local function mark(parent, p)
	local f = mk("Frame", {
		Name = "IconMark", BorderSizePixel = 0,
		BackgroundTransparency = p.Stroke and 1 or 0,
		Size = p.Size, Position = p.Position or UDim2.new(),
		AnchorPoint = p.Anchor or Vector2.zero, Rotation = p.Rotation or 0,
	}, parent)
	if p.Corner then corner(f, p.Corner) end
	if p.Stroke then
		local s = mk("UIStroke", { Thickness = p.Stroke, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
		paint(s, { Color = p.Key })
	else
		paint(f, { BackgroundColor3 = p.Key })
	end
	return f
end

local function paintIcon(box, name, key)
	for _, c in ipairs(box:GetChildren()) do if c.Name == "IconMark" then c:Destroy() end end
	local k = iconKind(name)
	local function m(size, pos, extra)
		extra = extra or {}
		extra.Size = UDim2.fromOffset(size[1], size[2])
		extra.Position = UDim2.fromOffset(pos[1], pos[2])
		extra.Key = key
		return mark(box, extra)
	end
	if k == "home" then
		m({12, 8}, {6, 11}, { Corner = 2, Stroke = 1.3 })
		m({9, 9}, {7.5, 5}, { Rotation = 45, Corner = 2 })
	elseif k == "info" then
		m({14, 14}, {5, 5}, { Corner = 7, Stroke = 1.3 })
		m({2, 2}, {11, 8}, { Corner = 1 })
		m({2, 5}, {11, 11}, { Corner = 1 })
	elseif k == "user" then
		m({7, 7}, {8.5, 4}, { Corner = 4, Stroke = 1.3 })
		m({12, 6}, {6, 13}, { Corner = 3, Stroke = 1.3 })
	elseif k == "crosshair" then
		m({12, 12}, {6, 6}, { Corner = 6, Stroke = 1.3 })
		m({2, 16}, {11, 4}, { Corner = 1 })
		m({16, 2}, {4, 11}, { Corner = 1 })
	elseif k == "grid" then
		m({6, 6}, {5, 5}, { Corner = 2, Stroke = 1.2 })
		m({6, 6}, {13, 5}, { Corner = 2, Stroke = 1.2 })
		m({6, 6}, {5, 13}, { Corner = 2, Stroke = 1.2 })
		m({6, 6}, {13, 13}, { Corner = 2, Stroke = 1.2 })
	elseif k == "circle" then
		m({13, 13}, {5.5, 5.5}, { Corner = 7, Stroke = 1.3 })
		m({5, 5}, {9.5, 9.5}, { Corner = 3 })
	elseif k == "bolt" then
		m({3, 9}, {12, 4}, { Rotation = 25, Corner = 1 })
		m({8, 3}, {8, 11}, { Corner = 1 })
		m({3, 9}, {9, 11}, { Rotation = 25, Corner = 1 })
	elseif k == "flame" then
		m({10, 13}, {7, 6}, { Corner = 5 })
		m({4, 6}, {10, 12}, { Corner = 2, Key = "panel" }).BackgroundTransparency = 0
	elseif k == "sliders" then
		for i, y in ipairs({7, 12, 17}) do
			m({14, 2}, {5, y}, { Corner = 1 })
			m({4, 4}, {({8, 14, 7})[i], y - 1}, { Corner = 2 })
		end
	elseif k == "list" then
		for _, y in ipairs({7, 12, 17}) do
			m({11, 2}, {9, y}, { Corner = 1 })
			m({2, 2}, {5, y}, { Corner = 1 })
		end
	elseif k == "shield" then
		m({12, 14}, {6, 5}, { Corner = 6, Stroke = 1.3 })
		m({2, 6}, {11, 9}, { Corner = 1 })
	elseif k == "gear" then
		m({12, 12}, {6, 6}, { Corner = 6, Stroke = 1.4 })
		m({4, 4}, {10, 10}, { Corner = 2 })
		m({2, 4}, {11, 3}, { Corner = 1 })
		m({2, 4}, {11, 17}, { Corner = 1 })
		m({4, 2}, {3, 11}, { Corner = 1 })
		m({4, 2}, {17, 11}, { Corner = 1 })
	elseif k == "drop" then
		m({10, 10}, {7, 9}, { Corner = 5 })
		m({6, 6}, {9, 6}, { Rotation = 45, Corner = 1 })
	elseif k == "funnel" then
		m({14, 3}, {5, 6}, { Corner = 1 })
		m({8, 3}, {8, 11}, { Corner = 1 })
		m({3, 5}, {10.5, 14}, { Corner = 1 })
	elseif k == "spark" then
		m({2, 14}, {11, 5}, { Corner = 1 })
		m({14, 2}, {5, 11}, { Corner = 1 })
		m({2, 9}, {11, 7.5}, { Rotation = 45, Corner = 1 })
		m({2, 9}, {11, 7.5}, { Rotation = -45, Corner = 1 })
	elseif k == "eye" then
		m({16, 9}, {4, 7.5}, { Corner = 5, Stroke = 1.3 })
		m({4, 4}, {10, 10}, { Corner = 2 })
	elseif k == "pin" then
		m({10, 10}, {7, 4}, { Corner = 5, Stroke = 1.4 })
		m({2, 7}, {11, 13}, { Corner = 1 })
	elseif k == "dots" then
		m({3, 3}, {5.5, 10.5}, { Corner = 2 })
		m({3, 3}, {10.5, 10.5}, { Corner = 2 })
		m({3, 3}, {15.5, 10.5}, { Corner = 2 })
	else
		m({6, 6}, {9, 9}, { Corner = 3 })
	end
end

local function iconBox(parent, name, key, size)
	local box = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24) }, parent)
	if size and size ~= 24 then mk("UIScale", { Scale = size / 24 }, box) end
	paintIcon(box, name, key or "textDim")
	return box
end

local function chevron(parent, key)
	local c = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(12, 12) }, parent)
	local a = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(7, 2), Position = UDim2.fromOffset(4, 6), Rotation = 45 }, c)
	local b = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(7, 2), Position = UDim2.fromOffset(8, 6), Rotation = -45 }, c)
	corner(a, 1) corner(b, 1)
	paint(a, { BackgroundColor3 = key or "textDim" })
	paint(b, { BackgroundColor3 = key or "textDim" })
	return c
end

-- The Zentynal "Z": three bars drawn with frames, so it stays sharp at any size
local function drawZ(parent, s, key, z)
	local p = math.floor(s * 0.27 + 0.5)
	local w = s - p * 2
	local t = math.max(2, math.floor(s * 0.115 + 0.5))
	local dy = w - 2 * t
	local len = math.sqrt(w * w + dy * dy) + t * 0.35
	local function bar(props)
		props.BorderSizePixel = 0
		props.ZIndex = z or 3
		local f = mk("Frame", props, parent)
		corner(f, math.max(1, math.floor(t / 2)))
		paint(f, { BackgroundColor3 = key or "accentText" })
		return f
	end
	local top = bar({ Position = UDim2.fromOffset(p, p), Size = UDim2.fromOffset(w, t) })
	local bot = bar({ Position = UDim2.fromOffset(p, s - p - t), Size = UDim2.fromOffset(w, t) })
	local diag = bar({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(s / 2, s / 2), Size = UDim2.fromOffset(len, t),
		Rotation = -math.deg(math.atan2(dy, w)) })
	return { top = top, bot = bot, diag = diag, w = w, len = len, t = t }
end

-- Logo tile: gradient square + gloss + drawn Z, optional spinning ring.
-- returns holder, tile, zParts (zParts is nil when a custom text logo is used)
local function brandMark(parent, size, text, o)
	o = o or {}
	local r = math.floor(size * 0.3)
	local holder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size) }, parent)
	local w = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 }, holder)
	corner(w, r)
	gradient(w, "accent", "accent2", 135)
	local gloss = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 0.55, 0), ZIndex = 2 }, w)
	corner(gloss, r)
	mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.8, 1) }, gloss)
	mk("UIStroke", { Thickness = 1, Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1) }, w)
	local parts
	if text == nil or text == "Z" or text == "z" then
		parts = drawZ(w, size, "accentText", 3)
	else
		label(w, { Text = text, Font = Enum.Font.GothamBlack, TextSize = math.floor(size * 0.5), Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = "accentText", ZIndex = 3 })
	end
	if o.Ring then
		local ring = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 6, 1, 6), ZIndex = 1 }, holder)
		corner(ring, r + 3)
		local rs = mk("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1) }, ring)
		spin(gradient(rs, "accent", "accent2", 0, fadeSeq(0, 1, 0)), o.RingSpeed or 110)
	end
	return holder, w, parts
end

-- Small key chip shown next to a switch. Click it, then press a key (Esc/Backspace clears).
local function bindChip(window, parent, o, onFire)
	local chip = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X, Font = Enum.Font.GothamBold, TextSize = 10, Text = "", ZIndex = 3 }, parent)
	corner(chip, 6)
	pad(chip, 0, 0, 7, 7)
	paint(chip, { BackgroundColor3 = "tile" })
	local cs = stroke(chip, "stroke", 0)
	local key = (typeof(o.Keybind) == "EnumItem") and o.Keybind or nil
	local listening = false
	local SHORT = { MouseButton2 = "M2", MouseButton3 = "M3", LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl", LeftAlt = "LAlt", RightAlt = "RAlt" }
	local function render()
		chip.Text = listening and "..." or (key and (SHORT[key.Name] or key.Name) or "none")
		paint(chip, { TextColor3 = (listening or key) and "text" or "textMute" })
		cs.Color = listening and Theme.accent or Theme.stroke
	end
	render()
	local api = {}
	function api.Get() return key end
	function api.Set(self, k)
		if type(self) ~= "table" then k = self end
		key = (typeof(k) == "EnumItem") and k or nil
		render()
	end
	chip.MouseButton1Click:Connect(function() listening = true render() end)
	table.insert(window._conns, UserInputService.InputBegan:Connect(function(input, gp)
		if listening then
			local t = input.UserInputType
			if t == Enum.UserInputType.Keyboard then
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then key = nil else key = input.KeyCode end
			elseif t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.MouseButton3 then
				key = t
			else
				return
			end
			listening = false
			render()
			if o.BindChanged then task.spawn(o.BindChanged, key) end
			return
		end
		if gp or not key then return end
		if input.KeyCode == key or input.UserInputType == key then onFire() end
	end))
	return chip, api
end

-- ═══════════════════════════════════════════════════════════════════════
-- Section (card)
-- ═══════════════════════════════════════════════════════════════════════
local function createSection(window, tab, title, opts)
	opts = opts or {}
	local RH = window.Compact and 34 or 30
	local embedded = opts.Embedded == true
	local feature = type(opts.Toggle) == "table" and opts.Toggle or nil
	local HH = embedded and 34 or 46
	local card = mk("Frame", { Name = "Section_" .. tostring(title), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, HH) }, nil)
	corner(card, embedded and 9 or 12)
	paint(card, { BackgroundColor3 = embedded and "tile" or "panel" })
	if not embedded then shadeGrad(card, 0.16) end
	local cardStroke = stroke(card, "stroke", 0)
	local cardList = list(card, 0)

	local head = mk("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HH), LayoutOrder = 0 }, card)
	local tile, tileIcon
	local titleX = 12
	if not embedded then
		-- soft accent wash + top highlight give the card depth
		local wash = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 0 }, head)
		corner(wash, 12)
		gradient(wash, "accent", "accent2", 0, fadeSeq(0.9, 1))
		local hl = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 0) }, head)
		local tileBack = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(12, 8) }, head)
		corner(tileBack, 9)
		paint(tileBack, { BackgroundColor3 = "panelAlt" })
		tile = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 }, tileBack)
		corner(tile, 9)
		gradient(tile, "accent", "accent2", 45)
		tileIcon = iconBox(tile, opts.Icon or title, "accentText", 20)
		tileIcon.Position = UDim2.fromOffset(3, 3)
		titleX = 52
	end
	local rightPad = feature and 104 or 36
	local titleLbl = label(head, { Text = tostring(title or "Section"), Font = Enum.Font.GothamBold, TextSize = embedded and 12 or 14, Color = embedded and "textDim" or "text",
		Position = UDim2.fromOffset(titleX, 0), Size = UDim2.new(1, -(titleX + rightPad), 1, 0), Truncate = true })
	local chev = chevron(head, "textDim")
	chev.AnchorPoint = Vector2.new(1, 0.5)
	chev.Position = UDim2.new(1, feature and -62 or -14, 0.5, 0)
	-- accent hairline under the header, fading out to the right
	local hair = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, 0), Size = UDim2.new(1, -24, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, head)
	gradient(hair, "accent", "accent2", 0, fadeSeq(embedded and 0.6 or 0.2, 0.85, 1))
	head.MouseEnter:Connect(function() tween(cardStroke, { Color = Theme.strokeHi }, 0.15) end)
	head.MouseLeave:Connect(function() tween(cardStroke, { Color = Theme.stroke }, 0.2) end)

	-- body sits in a holder so feature cards can dim it when switched off
	local bodyHolder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 1 }, card)
	local body = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) }, bodyHolder)
	pad(body, 10, 12, 12, 12)
	fitY(body, list(body, 6), 22, window)
	body:GetPropertyChangedSignal("Size"):Connect(function() bodyHolder.Size = UDim2.new(1, 0, 0, body.Size.Y.Offset) end)
	bodyHolder.Size = UDim2.new(1, 0, 0, body.Size.Y.Offset)
	local dim = mk("Frame", { BorderSizePixel = 0, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, bodyHolder)
	corner(dim, 12)
	paint(dim, { BackgroundColor3 = embedded and "tile" or "panel" })
	fitY(card, cardList, 0, window)

	local collapsed = opts.Collapsed == true
	local function applyCollapse(anim)
		bodyHolder.Visible = not collapsed
		hair.Visible = not collapsed
		if anim then tween(chev, { Rotation = collapsed and -90 or 0 }, 0.18) else chev.Rotation = collapsed and -90 or 0 end
	end
	applyCollapse(false)
	head.MouseButton1Click:Connect(function() collapsed = not collapsed applyCollapse(true) end)

	local order = 0
	local function nextOrder() order += 1 return order end
	local S = { Instance = card, Body = body, Title = tostring(title or ""), _items = {}, Side = opts.Side, Tab = tab }

	local function track(text, root) table.insert(S._items, { text = string.lower(tostring(text or "")), root = root }) end
	local function row(h)
		return mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = nextOrder() }, body)
	end
	local function fixSelf(self, a, b)
		-- allow both ctrl:Set(v) and ctrl.Set(v)
		if type(self) ~= "table" then return self, a end
		return a, b
	end

	function S:SetCollapsed(v) collapsed = v and true or false applyCollapse(true) end

	-- Feature card: master switch in the header, controls dim while it is off
	if feature then
		local SW, SH = 38, 22
		local sw = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(SW, SH), ZIndex = 2 }, head)
		corner(sw, SH / 2)
		local bs = stroke(sw, "strokeHi", 0)
		local fill = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, ZIndex = 2 }, sw)
		corner(fill, SH / 2)
		gradient(fill, "accent", "accent2", 0)
		local knob = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(SH - 6, SH - 6), ZIndex = 3 }, sw)
		corner(knob, (SH - 6) / 2)
		local on = feature.Default == true
		local ctrl = { Flag = feature.Flag, Type = "Toggle" }
		local function render(anim)
			local t = anim and 0.2 or 0
			sw.BackgroundColor3 = Theme.off
			tween(fill, { BackgroundTransparency = on and 0 or 1 }, t)
			tween(bs, { Color = on and Theme.accent or Theme.strokeHi, Transparency = on and 0.4 or 0 }, t)
			tween(knob, { Position = on and UDim2.new(1, -(SH - 3), 0.5, 0) or UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = on and Theme.white or Theme.textDim }, t, Enum.EasingStyle.Quint)
			tween(dim, { BackgroundTransparency = on and 1 or 0.5 }, t)
			if tile then tween(tile, { BackgroundTransparency = on and 0 or 1 }, t) paintIcon(tileIcon, opts.Icon or title, on and "accentText" or "textDim") end
			tween(cardStroke, { Transparency = on and 0.2 or 0 }, t)
			paint(titleLbl, { TextColor3 = on and "text" or "textDim" })
		end
		render(false)
		onTheme(function() if sw.Parent then render(false) end end)
		function ctrl.Get() return on end
		function ctrl.Set(self, v, silent)
			v, silent = fixSelf(self, v, silent)
			on = v and true or false
			render(true)
			window:_refreshCount()
			if not silent and feature.Callback then task.spawn(feature.Callback, on) end
		end
		sw.MouseButton1Click:Connect(function() ctrl:Set(not on) end)
		if feature.Keybind ~= nil then
			local chip, bapi = bindChip(window, head, feature, function() ctrl:Set(not on) end)
			chip.Position = UDim2.new(1, -(SW + 20), 0.5, 0)
			chev.Visible = false
			ctrl.Bind = bapi
		end
		if feature.Flag then Library.Flags[feature.Flag] = ctrl end
		table.insert(window._toggles, ctrl)
		window:_refreshCount()
		S.Switch = ctrl
		function S:Get() return on end
		function S:Set(v, silent) ctrl:Set(v, silent) end
	end
	if opts.Description and tostring(opts.Description) ~= "" then
		local d = label(body, { Text = tostring(opts.Description), Font = Enum.Font.Gotham, TextSize = 12, Wrapped = true, Rich = true, Color = "textMute",
			Size = UDim2.new(1, 0, 0, 0), AutoSize = Enum.AutomaticSize.Y, Order = nextOrder() })
		track(opts.Description, d)
	end

	-- Collapsible inset group inside the card (closed by default)
	function S:Advanced(name, ao)
		ao = ao or {}
		local inner = createSection(window, tab, tostring(name or "Advanced"), { Embedded = true, Collapsed = ao.Collapsed ~= false, Icon = ao.Icon })
		inner.Instance.LayoutOrder = nextOrder()
		inner.Instance.Parent = body
		table.insert(self._items, { text = string.lower(tostring(name or "advanced")), root = inner.Instance, sub = inner })
		return inner
	end
	S.Group = S.Advanced

	function S:Filter(q)
		local titleHit = q == "" or string.find(string.lower(self.Title), q, 1, true) ~= nil
		local any = titleHit
		for _, it in ipairs(self._items) do
			local show = titleHit or string.find(it.text, q, 1, true) ~= nil
			if it.sub then show = it.sub:Filter(titleHit and "" or q) or titleHit end
			it.root.Visible = show
			if show then any = true end
		end
		card.Visible = any
		if q ~= "" and any and collapsed then bodyHolder.Visible = true elseif q == "" then bodyHolder.Visible = not collapsed end
		return any
	end

	-- Label -------------------------------------------------------------
	function S:Label(text, color)
		local l = label(body, { Text = tostring(text or ""), Font = Enum.Font.Gotham, TextSize = 12, Wrapped = true, Rich = true,
			Size = UDim2.new(1, 0, 0, 0), AutoSize = Enum.AutomaticSize.Y, Color = color or "textDim", Order = nextOrder() })
		track(text, l)
		local api = { Instance = l }
		function api:Set(t) l.Text = tostring(t) end
		api.SetText = api.Set
		return api
	end

	function S:Paragraph(a, b)
		if b == nil then return self:Label(a) end
		local holder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, body)
		list(holder, 3)
		local t = label(holder, { Text = tostring(a), Font = Enum.Font.GothamBold, TextSize = 13, Order = 1 })
		local d = label(holder, { Text = tostring(b), Font = Enum.Font.Gotham, TextSize = 12, Wrapped = true, Rich = true, Color = "textDim",
			Size = UDim2.new(1, 0, 0, 0), AutoSize = Enum.AutomaticSize.Y, Order = 2 })
		track(tostring(a) .. " " .. tostring(b), holder)
		local api = { Instance = holder }
		function api:Set(x, y) if y == nil then d.Text = tostring(x) else t.Text = tostring(x) d.Text = tostring(y) end end
		return api
	end

	function S:Divider()
		local r = row(9)
		local line = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 4) }, r)
		paint(line, { BackgroundColor3 = "stroke" })
		return r
	end

	-- Toggle (switch) ---------------------------------------------------
	function S:Toggle(o)
		o = o or {}
		local desc = tostring(o.Description or "")
		local h = desc ~= "" and RH + 14 or RH
		local r = mk("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = nextOrder() }, body)
		track((o.Text or "") .. " " .. desc, r)
		local SW, SH = 38, 22
		local sw = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(SW, SH) }, r)
		corner(sw, SH / 2)
		local bs = stroke(sw, "strokeHi", 0)
		local fill = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1 }, sw)
		corner(fill, SH / 2)
		gradient(fill, "accent", "accent2", 0)
		local knob = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(SH - 6, SH - 6), ZIndex = 2 }, sw)
		corner(knob, (SH - 6) / 2)
		local scale = mk("UIScale", { Scale = 1 }, knob)
		local reserve = SW + 10 + (o.Keybind ~= nil and 58 or 0)
		local txt = label(r, { Text = tostring(o.Text or "Toggle"), TextSize = 13, Position = UDim2.new(0, 0, 0, desc ~= "" and 5 or 0), Size = UDim2.new(1, -reserve, 0, desc ~= "" and 16 or h), Truncate = true })
		if desc ~= "" then
			label(r, { Text = desc, Font = Enum.Font.Gotham, TextSize = 11, Color = "textMute", Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, -reserve, 0, 14), Truncate = true })
		end
		local on = o.Default == true
		local function render(anim)
			local t = anim and 0.18 or 0
			tween(sw, { BackgroundColor3 = Theme.off }, t)
			tween(fill, { BackgroundTransparency = on and 0 or 1 }, t)
			tween(bs, { Color = on and Theme.accent or Theme.strokeHi, Transparency = on and 0.4 or 0 }, t)
			tween(knob, { Position = on and UDim2.new(1, -(SH - 3), 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = on and Theme.white or Theme.textDim }, t, Enum.EasingStyle.Quint)
		end
		render(false)
		onTheme(function() if sw.Parent then render(false) end end)
		r.MouseEnter:Connect(function() if not on then tween(bs, { Color = Theme.accent }, 0.12) end end)
		r.MouseLeave:Connect(function() if not on then tween(bs, { Color = Theme.strokeHi }, 0.15) end end)
		local ctrl = { Flag = o.Flag, Type = "Toggle" }
		function ctrl.Get() return on end
		function ctrl.Set(self, v, silent)
			v, silent = fixSelf(self, v, silent)
			on = v and true or false
			render(true)
			scale.Scale = 0.75 tween(scale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
			window:_refreshCount()
			if not silent and o.Callback then task.spawn(o.Callback, on) end
		end
		r.MouseButton1Click:Connect(function() ctrl:Set(not on) end)
		if o.Keybind ~= nil then
			local chip, bapi = bindChip(window, r, o, function() ctrl:Set(not on) end)
			chip.Position = UDim2.new(1, -(SW + 8), 0.5, 0)
			ctrl.Bind = bapi
		end
		ctrl.Instance = r
		if o.Flag then Library.Flags[o.Flag] = ctrl end
		table.insert(window._toggles, ctrl)
		window:_refreshCount()
		return ctrl
	end

	-- Button ------------------------------------------------------------
	function S:Button(o)
		o = o or {}
		local b = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, RH), Text = "", LayoutOrder = nextOrder() }, body)
		corner(b, 8)
		if o.Primary then
			b.BackgroundColor3 = Color3.new(1, 1, 1)
			gradient(b, "accent", "accent2", 0)
		else
			paint(b, { BackgroundColor3 = "panelAlt" })
			shadeGrad(b, 0.1)
		end
		local st = stroke(b, "stroke", o.Primary and 1 or 0)
		local l = label(b, { Text = tostring(o.Text or "Button"), Font = Enum.Font.GothamBold, TextSize = 12, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center,
			Color = o.Danger and "bad" or (o.Primary and "accentText" or "text") })
		track(o.Text, b)
		local sc = mk("UIScale", { Scale = 1 }, b)
		b.MouseEnter:Connect(function() if not o.Primary then tween(b, { BackgroundColor3 = Theme.panelHi }, 0.12) end tween(st, { Color = o.Danger and Theme.bad or Theme.accent }, 0.12) end)
		b.MouseLeave:Connect(function() if not o.Primary then tween(b, { BackgroundColor3 = Theme.panelAlt }, 0.18) end tween(st, { Color = Theme.stroke }, 0.18) end)
		b.MouseButton1Click:Connect(function()
			sc.Scale = 0.96 tween(sc, { Scale = 1 }, 0.2, Enum.EasingStyle.Back)
			if o.Callback then task.spawn(o.Callback, b) end
		end)
		local api = { Instance = b }
		function api:SetText(t) l.Text = tostring(t) end
		return api
	end

	-- Slider ------------------------------------------------------------
	function S:Slider(o)
		o = o or {}
		local minV, maxV = tonumber(o.Min) or 0, tonumber(o.Max) or 100
		local fmt = o.Format or "%s"
		local inc = tonumber(o.Increment or o.Rounding) or ((fmt == "%d") and 1 or nil)
		local value = math.clamp(tonumber(o.Default) or minV, minV, maxV)
		local r = row(RH + 14)
		track(o.Text, r)
		label(r, { Text = tostring(o.Text or "Slider"), TextSize = 13, Size = UDim2.new(1, -64, 0, 18), Truncate = true })
		local vbox = mk("TextBox", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(52, 20),
			Font = Enum.Font.GothamBold, TextSize = 11, Text = "", ClearTextOnFocus = false }, r)
		corner(vbox, 6)
		paint(vbox, { BackgroundColor3 = "panelAlt", TextColor3 = "accent" })
		stroke(vbox, "stroke", 0)
		local hit = mk("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Position = UDim2.new(0, 0, 1, -18), Size = UDim2.new(1, 0, 0, 18) }, r)
		local bar = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 6) }, hit)
		corner(bar, 3)
		paint(bar, { BackgroundColor3 = "off" })
		local fill = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1) }, bar)
		corner(fill, 3)
		gradient(fill, "accent", "accent2", 0)
		local knob = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), ZIndex = 2 }, bar)
		corner(knob, 7)
		paint(knob, { BackgroundColor3 = "white" })
		stroke(knob, "accent", 0, 2)
		local function round(v)
			if inc and inc > 0 then v = math.floor((v - minV) / inc + 0.5) * inc + minV end
			return math.clamp(v, minV, maxV)
		end
		local function show()
			local a = (maxV > minV) and (value - minV) / (maxV - minV) or 0
			fill.Size = UDim2.new(a, 0, 1, 0)
			knob.Position = UDim2.new(a, 0, 0.5, 0)
			local ok, s = pcall(string.format, fmt, value)
			vbox.Text = ok and s or tostring(value)
		end
		local ctrl = { Flag = o.Flag, Type = "Slider" }
		function ctrl.Get() return value end
		function ctrl.Set(self, v, silent)
			v, silent = fixSelf(self, v, silent)
			v = round(tonumber(v) or value)
			local changed = v ~= value
			value = v
			show()
			if changed and not silent and o.Callback then task.spawn(o.Callback, value) end
		end
		local function fromInput(input)
			local a = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
			ctrl:Set(minV + (maxV - minV) * a)
		end
		hit.InputBegan:Connect(function(input)
			if not isPress(input) then return end
			fromInput(input)
			tween(knob, { Size = UDim2.fromOffset(18, 18) }, 0.1)
			Drag.start(function(i) fromInput(i) end)
		end)
		hit.InputEnded:Connect(function(input) if isPress(input) then tween(knob, { Size = UDim2.fromOffset(14, 14) }, 0.12) end end)
		vbox.FocusLost:Connect(function()
			local n = tonumber((vbox.Text:gsub("[^%d%.%-]", "")))
			if n then ctrl:Set(n) else show() end
		end)
		show()
		if o.Flag then Library.Flags[o.Flag] = ctrl end
		return ctrl
	end

	-- Dropdown ----------------------------------------------------------
	function S:Dropdown(o)
		o = o or {}
		local options = {}
		for _, v in ipairs(o.Options or o.Values or {}) do options[#options + 1] = v end
		local multi = o.Multi == true
		local value
		if multi then
			value = {}
			if type(o.Default) == "table" then for _, v in ipairs(o.Default) do value[v] = true end end
		else
			value = o.Default
			if value == nil then value = options[1] end
		end
		local r = row(RH + 22)
		track((o.Text or "") .. " " .. table.concat(options, " "), r)
		label(r, { Text = tostring(o.Text or "Dropdown"), TextSize = 12, Color = "textDim", Size = UDim2.new(1, 0, 0, 16) })
		local btn = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, RH) }, r)
		corner(btn, 8)
		paint(btn, { BackgroundColor3 = "panelAlt" })
		shadeGrad(btn, 0.08)
		local bst = stroke(btn, "stroke", 0)
		btn.MouseEnter:Connect(function() tween(bst, { Color = Theme.strokeHi }, 0.12) end)
		btn.MouseLeave:Connect(function() tween(bst, { Color = Theme.stroke }, 0.15) end)
		local vl = label(btn, { Text = "", TextSize = 12, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0), Truncate = true })
		local chev = chevron(btn, "textDim")
		chev.AnchorPoint = Vector2.new(1, 0.5)
		chev.Position = UDim2.new(1, -10, 0.5, 0)

		local function display()
			if multi then
				local sel = {}
				for _, v in ipairs(options) do if value[v] then sel[#sel + 1] = tostring(v) end end
				for v in pairs(value) do if not table.find(options, v) then sel[#sel + 1] = tostring(v) end end
				vl.Text = #sel > 0 and table.concat(sel, ", ") or "None"
			else
				vl.Text = value ~= nil and tostring(value) or "None"
			end
		end
		display()

		local ctrl = { Flag = o.Flag, Type = "Dropdown" }
		local function fire()
			if not o.Callback then return end
			if multi then
				local out = {}
				for _, v in ipairs(options) do if value[v] then out[#out + 1] = v end end
				task.spawn(o.Callback, out, value)
			else
				task.spawn(o.Callback, value)
			end
		end
		function ctrl.Get()
			if multi then
				local out = {}
				for _, v in ipairs(options) do if value[v] then out[#out + 1] = v end end
				return out
			end
			return value
		end
		function ctrl.Set(self, v, silent)
			v, silent = fixSelf(self, v, silent)
			if multi then
				value = {}
				if type(v) == "table" then
					for k2, v2 in pairs(v) do
						if type(k2) == "number" then value[v2] = true elseif v2 then value[k2] = true end
					end
				end
			else
				value = v
			end
			display()
			if not silent then fire() end
		end
		function ctrl.SetOptions(a, b, c)
			local newList, keep
			if a == ctrl then newList, keep = b, c else newList, keep = a, b end
			options = {}
			for _, v in ipairs(newList or {}) do options[#options + 1] = v end
			if not multi then
				if not (keep and table.find(options, value)) then value = options[1] end
			end
			display()
		end
		ctrl.Refresh = ctrl.SetOptions
		function ctrl.Add(a, b) options[#options + 1] = (a == ctrl) and b or a end

		btn.MouseButton1Click:Connect(function()
			window:_openPopup(btn, function(pop, close)
				local searchH = #options > 8 and 32 or 0
				local itemH = RH - 2
				local maxH = math.min(#options * (itemH + 2) + 8 + searchH, 240)
				pop.Size = UDim2.fromOffset(btn.AbsoluteSize.X / window._scale, math.max(maxH, 40))
				local sb
				if searchH > 0 then
					sb = mk("TextBox", { BorderSizePixel = 0, Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 26), Font = Enum.Font.Gotham,
						TextSize = 12, PlaceholderText = "Search...", Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, pop)
					corner(sb, 6)
					pad(sb, 0, 0, 8, 8)
					paint(sb, { BackgroundColor3 = "panelAlt", TextColor3 = "text", PlaceholderColor3 = "textMute" })
				end
				local sc = mk("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, searchH), Size = UDim2.new(1, 0, 1, -searchH),
					CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3 }, pop)
				paint(sc, { ScrollBarImageColor3 = "strokeHi" })
				pad(sc, 4, 4, 4, 4)
				list(sc, 2)
				local items = {}
				for i, opt in ipairs(options) do
					local sel = multi and value[opt] or (not multi and value == opt)
					local it = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, itemH), LayoutOrder = i, BackgroundTransparency = sel and 0 or 1 }, sc)
					corner(it, 6)
					paint(it, { BackgroundColor3 = "panelHi" })
					label(it, { Text = tostring(opt), TextSize = 12, Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -30, 1, 0), Truncate = true, Color = sel and "accent" or "text" })
					local dot = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(6, 6), Visible = sel and true or false }, it)
					corner(dot, 3)
					paint(dot, { BackgroundColor3 = "accent" })
					it.MouseEnter:Connect(function() tween(it, { BackgroundTransparency = 0 }, 0.1) end)
					it.MouseLeave:Connect(function()
						local s2 = multi and value[opt] or (not multi and value == opt)
						tween(it, { BackgroundTransparency = s2 and 0 or 1 }, 0.12)
					end)
					it.MouseButton1Click:Connect(function()
						if multi then
							value[opt] = not value[opt] or nil
							dot.Visible = value[opt] == true
							display()
							fire()
						else
							value = opt
							display()
							fire()
							close()
						end
					end)
					items[#items + 1] = { opt = string.lower(tostring(opt)), inst = it }
				end
				if sb then
					sb:GetPropertyChangedSignal("Text"):Connect(function()
						local q = string.lower(sb.Text)
						for _, it in ipairs(items) do it.inst.Visible = q == "" or string.find(it.opt, q, 1, true) ~= nil end
					end)
				end
				tween(chev, { Rotation = 180 }, 0.15)
				tween(bst, { Color = Theme.accent }, 0.15)
				return function()
					tween(chev, { Rotation = 0 }, 0.15)
					tween(bst, { Color = Theme.stroke }, 0.15)
				end
			end)
		end)
		if o.Flag then Library.Flags[o.Flag] = ctrl end
		return ctrl
	end

	-- TextBox -----------------------------------------------------------
	function S:TextBox(o)
		o = o or {}
		local r = row(RH + 22)
		track(o.Text, r)
		label(r, { Text = tostring(o.Text or "Input"), TextSize = 12, Color = "textDim", Size = UDim2.new(1, 0, 0, 16) })
		local tb = mk("TextBox", { BorderSizePixel = 0, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, RH), Font = Enum.Font.Gotham, TextSize = 12,
			Text = tostring(o.Default or ""), PlaceholderText = tostring(o.Placeholder or ""), ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, r)
		corner(tb, 8)
		pad(tb, 0, 0, 10, 10)
		paint(tb, { BackgroundColor3 = "panelAlt", TextColor3 = "text", PlaceholderColor3 = "textMute" })
		local st = stroke(tb, "stroke", 0)
		tb.Focused:Connect(function() tween(st, { Color = Theme.accent }, 0.12) end)
		tb.FocusLost:Connect(function(enter)
			tween(st, { Color = Theme.stroke }, 0.15)
			if o.Callback then task.spawn(o.Callback, tb.Text, enter) end
		end)
		local ctrl = { Flag = o.Flag, Type = "TextBox", Instance = tb }
		function ctrl.Get() return tb.Text end
		function ctrl.Set(self, v) if self ~= ctrl then v = self end tb.Text = tostring(v or "") end
		if o.Flag then Library.Flags[o.Flag] = ctrl end
		return ctrl
	end
	S.Input = S.TextBox

	-- Keybind -----------------------------------------------------------
	function S:Keybind(o)
		o = o or {}
		local key = o.Default
		local r = row(RH)
		track(o.Text, r)
		label(r, { Text = tostring(o.Text or "Keybind"), TextSize = 13, Size = UDim2.new(1, -90, 1, 0), Truncate = true })
		local b = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(80, RH - 6), Font = Enum.Font.GothamBold, TextSize = 11, Text = "" }, r)
		corner(b, 6)
		paint(b, { BackgroundColor3 = "panelAlt", TextColor3 = "accent" })
		local kst = stroke(b, "stroke", 0)
		local listening = false
		local function show()
			b.Text = listening and "press a key" or (key and key.Name or "None")
			tween(kst, { Color = listening and Theme.accent or Theme.stroke }, 0.12)
		end
		show()
		b.MouseButton1Click:Connect(function() listening = true show() end)
		local ctrl = { Flag = o.Flag, Type = "Keybind" }
		function ctrl.Get() return key end
		function ctrl.Set(self, v) if self ~= ctrl then v = self end key = v show() end
		table.insert(window._conns, UserInputService.InputBegan:Connect(function(input, gp)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if listening then
				listening = false
				key = (input.KeyCode == Enum.KeyCode.Backspace) and nil or input.KeyCode
				show()
				if o.Changed then task.spawn(o.Changed, key) end
				return
			end
			if not gp and key and input.KeyCode == key and o.Callback then task.spawn(o.Callback) end
		end))
		if o.Flag then Library.Flags[o.Flag] = ctrl end
		return ctrl
	end

	-- Stat tiles --------------------------------------------------------
	-- Segment (one-of-N with a sliding pill) -----------------------------
	function S:Segment(o)
		o = o or {}
		local items = o.Options or {}
		local n = math.max(#items, 1)
		local hasText = o.Text ~= nil and o.Text ~= ""
		local r = row(hasText and RH + 20 or RH)
		track((o.Text or "") .. " " .. table.concat(items, " "), r)
		if hasText then label(r, { Text = tostring(o.Text), TextSize = 13, Size = UDim2.new(1, 0, 0, 16) }) end
		local bar = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, RH - 2) }, r)
		corner(bar, 8)
		paint(bar, { BackgroundColor3 = "tile" })
		stroke(bar, "stroke", 0)
		local pill = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1 / n, -4, 1, -4), Position = UDim2.new(0, 2, 0, 2) }, bar)
		corner(pill, 6)
		gradient(pill, "accent", "accent2", 0)
		local value = o.Default or items[1]
		local btns = {}
		local ctrl = { Flag = o.Flag, Type = "Segment" }
		local function render(anim)
			local idx = table.find(items, value) or 1
			local pos = UDim2.new((idx - 1) / n, 2, 0, 2)
			if anim then tween(pill, { Position = pos }, 0.22, Enum.EasingStyle.Quint) else pill.Position = pos end
			for i, b in ipairs(btns) do paint(b, { TextColor3 = i == idx and "accentText" or "textDim" }) end
		end
		for i, name in ipairs(items) do
			local b = mk("TextButton", { AutoButtonColor = false, BackgroundTransparency = 1, Text = tostring(name), Font = Enum.Font.GothamBold, TextSize = 12,
				Size = UDim2.new(1 / n, 0, 1, 0), Position = UDim2.new((i - 1) / n, 0, 0, 0), ZIndex = 2, TextTruncate = Enum.TextTruncate.AtEnd }, bar)
			btns[i] = b
			b.MouseButton1Click:Connect(function() ctrl:Set(name) end)
		end
		function ctrl.Get() return value end
		function ctrl.Set(self, v, silent)
			v, silent = fixSelf(self, v, silent)
			if table.find(items, v) == nil then return end
			value = v
			render(true)
			if not silent and o.Callback then task.spawn(o.Callback, value) end
		end
		render(false)
		if o.Flag then Library.Flags[o.Flag] = ctrl end
		return ctrl
	end

	-- Chips (pick several tags) -------------------------------------------
	function S:Chips(o)
		o = o or {}
		local items = o.Options or {}
		local multi = o.Multi ~= false
		local holder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, body)
		list(holder, 6)
		track((o.Text or "") .. " " .. table.concat(items, " "), holder)
		if o.Text then label(holder, { Text = tostring(o.Text), TextSize = 13, Order = 0 }) end
		local wrap = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }, holder)
		local wl = mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, wrap)
		pcall(function() wl.Wraps = true end)
		local sel = {}
		if type(o.Default) == "table" then for _, v in ipairs(o.Default) do sel[v] = true end elseif o.Default ~= nil then sel[o.Default] = true end
		local ctrl = { Flag = o.Flag, Type = "Chips" }
		local views = {}
		local function render()
			for name, v in pairs(views) do
				local on = sel[name] == true
				tween(v.fill, { BackgroundTransparency = on and 0 or 1 }, 0.15)
				paint(v.lbl, { TextColor3 = on and "accentText" or "textDim" })
				v.st.Transparency = on and 1 or 0
			end
		end
		for i, name in ipairs(items) do
			local b = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, Text = "", Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i }, wrap)
			corner(b, 13)
			paint(b, { BackgroundColor3 = "tile" })
			local st = stroke(b, "stroke", 0)
			local fill = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, b)
			corner(fill, 13)
			gradient(fill, "accent", "accent2", 0)
			local lbl = mk("TextLabel", { BackgroundTransparency = 1, Text = tostring(name), Font = Enum.Font.GothamBold, TextSize = 11, Size = UDim2.fromOffset(0, 26),
				AutomaticSize = Enum.AutomaticSize.X, ZIndex = 2 }, b)
			pad(lbl, 0, 0, 11, 11)
			views[name] = { fill = fill, lbl = lbl, st = st }
			b.MouseButton1Click:Connect(function()
				if multi then sel[name] = not sel[name] or nil else sel = { [name] = true } end
				render()
				if o.Callback then task.spawn(o.Callback, ctrl.Get()) end
			end)
		end
		function ctrl.Get()
			if not multi then for _, v in ipairs(items) do if sel[v] then return v end end return nil end
			local out = {}
			for _, v in ipairs(items) do if sel[v] then out[#out + 1] = v end end
			return out
		end
		function ctrl.Set(self, v, silent)
			v, silent = fixSelf(self, v, silent)
			sel = {}
			if type(v) == "table" then for _, x in ipairs(v) do sel[x] = true end elseif v ~= nil then sel[v] = true end
			render()
			if not silent and o.Callback then task.spawn(o.Callback, ctrl.Get()) end
		end
		render()
		if o.Flag then Library.Flags[o.Flag] = ctrl end
		return ctrl
	end

	-- Color picker (saturation/value square, hue bar, hex box) -------------
	function S:ColorPicker(o)
		o = o or {}
		local r = mk("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, RH), LayoutOrder = nextOrder() }, body)
		track(o.Text, r)
		label(r, { Text = tostring(o.Text or "Color"), TextSize = 13, Size = UDim2.new(1, -60, 1, 0), Truncate = true })
		local sw = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(42, 20) }, r)
		corner(sw, 6)
		stroke(sw, "strokeHi", 0)
		local color = typeof(o.Default) == "Color3" and o.Default or Color3.new(1, 1, 1)
		local h, sat, val = color:ToHSV()
		sw.BackgroundColor3 = color
		local ctrl = { Flag = o.Flag, Type = "Color" }
		local refreshPop
		local function commit(silent)
			color = Color3.fromHSV(h, sat, val)
			sw.BackgroundColor3 = color
			if refreshPop then pcall(refreshPop) end
			if not silent and o.Callback then task.spawn(o.Callback, color) end
		end
		function ctrl.Get() return color end
		function ctrl.Set(self, c, silent)
			c, silent = fixSelf(self, c, silent)
			if typeof(c) == "Color3" then h, sat, val = c:ToHSV() commit(silent) end
		end
		r.MouseButton1Click:Connect(function()
			window:_openPopup(r, function(pop, close)
				pop.Size = UDim2.fromOffset(210, 206)
				pad(pop, 10, 10, 10, 10)
				local sq = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 130), ZIndex = 52 }, pop)
				corner(sq, 6)
				local wl = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 53 }, sq)
				corner(wl, 6)
				mk("UIGradient", { Transparency = NumberSequence.new(0, 1) }, wl)
				local bl = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 54 }, sq)
				corner(bl, 6)
				mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, bl)
				local dot = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 55 }, sq)
				corner(dot, 5)
				mk("UIStroke", { Thickness = 2, Color = Color3.new(1, 1, 1) }, dot)
				local hit = mk("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 56 }, sq)
				local hue = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 138), Size = UDim2.new(1, 0, 0, 12),
					BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 52 }, pop)
				corner(hue, 6)
				local kp = {}
				for i = 0, 6 do kp[#kp + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1)) end
				mk("UIGradient", { Color = ColorSequence.new(kp) }, hue)
				local hk = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 16), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 53 }, hue)
				corner(hk, 3)
				local hex = mk("TextBox", { BorderSizePixel = 0, Position = UDim2.fromOffset(0, 158), Size = UDim2.new(1, 0, 0, 26), Font = Enum.Font.GothamMedium, TextSize = 12,
					ClearTextOnFocus = false, ZIndex = 52, Text = "" }, pop)
				corner(hex, 6)
				paint(hex, { BackgroundColor3 = "tile", TextColor3 = "text" })
				refreshPop = function()
					if not sq.Parent then refreshPop = nil return end
					sq.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
					dot.Position = UDim2.fromScale(sat, 1 - val)
					hk.Position = UDim2.fromScale(h, 0.5)
					if not hex:IsFocused() then hex.Text = "#" .. string.upper(Color3.fromHSV(h, sat, val):ToHex()) end
				end
				refreshPop()
				local function pickSV(pos)
					local ap, as = sq.AbsolutePosition, sq.AbsoluteSize
					sat = math.clamp((pos.X - ap.X) / as.X, 0, 1)
					val = 1 - math.clamp((pos.Y - ap.Y) / as.Y, 0, 1)
					commit()
				end
				local function pickH(pos)
					local ap, as = hue.AbsolutePosition, hue.AbsoluteSize
					h = math.clamp((pos.X - ap.X) / as.X, 0, 0.999)
					commit()
				end
				hit.InputBegan:Connect(function(i) if isPress(i) then pickSV(i.Position) Drag.start(function(m) pickSV(m.Position) end) end end)
				hue.InputBegan:Connect(function(i) if isPress(i) then pickH(i.Position) Drag.start(function(m) pickH(m.Position) end) end end)
				hex.FocusLost:Connect(function()
					local ok, c = pcall(Color3.fromHex, (string.gsub(hex.Text, "#", "")))
					if ok and c then h, sat, val = c:ToHSV() commit() else refreshPop() end
				end)
				return function() refreshPop = nil end
			end)
		end)
		if o.Flag then Library.Flags[o.Flag] = ctrl end
		return ctrl
	end
	S.Color = S.ColorPicker

	function S:Stats(tiles, cols)
		cols = cols or 3
		local holder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, body)
		mk("UIGridLayout", { CellPadding = UDim2.fromOffset(6, 6), CellSize = UDim2.new(1 / cols, -6 * (cols - 1) / cols, 0, 46), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
		local refs = {}
		for i, t in ipairs(tiles or {}) do
			local tile = mk("Frame", { BorderSizePixel = 0, LayoutOrder = i }, holder)
			corner(tile, 8)
			paint(tile, { BackgroundColor3 = "tile" })
			shadeGrad(tile, 0.12)
			stroke(tile, "stroke", 0.3)
			local strip = mk("Frame", { BorderSizePixel = 0, Position = UDim2.fromOffset(0, 10), Size = UDim2.new(0, 3, 1, -20), BackgroundColor3 = Color3.new(1, 1, 1) }, tile)
			corner(strip, 2)
			gradient(strip, "accent", "accent2", 90)
			local v = label(tile, { Text = "", Font = Enum.Font.GothamBold, TextSize = 14, Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -16, 0, 18), Truncate = true })
			label(tile, { Text = string.upper(tostring(t[1])), Font = Enum.Font.GothamBold, TextSize = 9, Color = "textMute", Position = UDim2.fromOffset(12, 27), Size = UDim2.new(1, -16, 0, 12), Truncate = true })
			refs[i] = { label = v, src = t[2] }
		end
		track(table.concat((function() local o2 = {} for _, t in ipairs(tiles or {}) do o2[#o2 + 1] = tostring(t[1]) end return o2 end)(), " "), holder)
		local function refresh()
			for _, ref in ipairs(refs) do
				local val = ref.src
				if isFn(val) then local ok, res = pcall(val) val = ok and res or "-" end
				ref.label.Text = tostring(val == nil and "-" or val)
			end
		end
		refresh()
		table.insert(window._tickers, refresh)
		local api = { Instance = holder }
		function api:Set(i, v) if refs[i] then refs[i].src = v refresh() end end
		return api
	end

	return S
end

-- ═══════════════════════════════════════════════════════════════════════
-- Window
-- ═══════════════════════════════════════════════════════════════════════
function Library.CreateWindow(opts)
	opts = opts or {}
	local compact = isCompact()
	local window = {
		Title = tostring(opts.Title or LIB_NAME),
		Subtitle = tostring(opts.Subtitle or ""),
		Compact = compact,
		Tabs = {},
		Groups = {},
		_group = "Main",
		_toggles = {},
		_tickers = {},
		_conns = {},
		_open = true,
		_scale = 1,
		_userScale = 1,
		_plan = opts.Plan or "Free",
		ToggleKey = opts.ToggleKey or Enum.KeyCode.RightShift,
		Discord = opts.Discord,
	}

	for _, n in ipairs({ "ZentynalWindow", "ZentynalKey" }) do
		pcall(function()
			for _, p in ipairs({ (isFn(gethui) and gethui()) or nil, game:GetService("CoreGui"), LocalPlayer:FindFirstChildOfClass("PlayerGui") }) do
				if p then local g = p:FindFirstChild(n) if g then g:Destroy() end end
			end
		end)
	end

	local screen = mk("ScreenGui", { Name = "ZentynalWindow", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 9999 })
	parentGui(screen)
	window.Screen = screen

	local baseW = compact and 640 or (opts.Size and opts.Size.X.Offset or 780)
	local baseH = compact and 400 or (opts.Size and opts.Size.Y.Offset or 500)
	baseW = math.clamp(baseW, 520, 1100)
	baseH = math.clamp(baseH, 340, 760)

	-- Main frame
	local main = mk("Frame", { Name = "Main", BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(baseW, baseH), ClipsDescendants = true }, screen)
	corner(main, 14)
	paint(main, { BackgroundColor3 = "bg" })
	stroke(main, "stroke", 0)
	local uiScale = mk("UIScale", { Scale = 1 }, main)
	window._uiScale = uiScale
	window.Main = main

	-- soft drop shadow (sibling of main so ClipsDescendants doesn't cut it)
	local shadow = mk("ImageLabel", { Name = "Shadow", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Image = "rbxassetid://6014261993",
		ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.45, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), ZIndex = 0 }, screen)
	local function syncShadow()
		local sc = uiScale.Scale
		shadow.Position = main.Position
		shadow.Size = UDim2.fromOffset(main.Size.X.Offset * sc + 70, main.Size.Y.Offset * sc + 70)
		shadow.Visible = main.Visible
	end
	main:GetPropertyChangedSignal("Position"):Connect(syncShadow)
	main:GetPropertyChangedSignal("Size"):Connect(syncShadow)
	main:GetPropertyChangedSignal("Visible"):Connect(syncShadow)
	uiScale:GetPropertyChangedSignal("Scale"):Connect(syncShadow)

	-- accent glow line across the top edge
	local topGlow = mk("Frame", { Name = "TopGlow", BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 6 }, main)
	gradient(topGlow, "accent", "accent2", 0, fadeSeq(0.6, 0, 0.6))

	-- Sidebar ------------------------------------------------------------
	local SIDE_OPEN, SIDE_SHUT = 172, 56
	local sideExpanded = not compact
	local sidebar = mk("Frame", { Name = "Sidebar", BorderSizePixel = 0, Size = UDim2.new(0, sideExpanded and SIDE_OPEN or SIDE_SHUT, 1, 0) }, main)
	paint(sidebar, { BackgroundColor3 = "sidebar" })
	shadeGrad(sidebar, 0.18)
	local sideGlow = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 0, 160) }, sidebar)
	gradient(sideGlow, "accent", "accent2", 90, fadeSeq(0.86, 1))
	local sideLine = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0) }, sidebar)
	paint(sideLine, { BackgroundColor3 = "stroke" })

	local brandBtn = mk("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 56) }, sidebar)
	local brand = brandMark(brandBtn, 32, opts.Logo or string.sub(window.Title, 1, 1), { Ring = true })
	brand.Position = UDim2.fromOffset(12, 12)
	local brandTitle = label(brandBtn, { Text = window.Title, Font = Enum.Font.GothamBlack, TextSize = 15, Position = UDim2.fromOffset(52, 12), Size = UDim2.new(1, -60, 0, 16), Truncate = true })
	gradient(brandTitle, "text", "accent2", 0)
	local brandSub = label(brandBtn, { Text = "v" .. tostring(opts.Version or VERSION), Font = Enum.Font.Gotham, TextSize = 11, Color = "textMute", Position = UDim2.fromOffset(52, 29), Size = UDim2.new(1, -60, 0, 14), Truncate = true })

	local nav = mk("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 1, -122),
		CanvasSize = UDim2.new(), ScrollBarThickness = 0 }, sidebar)
	local navInner = mk("Frame", { Name = "Tabs", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 2 }, nav)
	pad(navInner, 0, 8, 8, 8)
	local navList = list(navInner, 2)
	-- one highlight that slides to the active tab
	local ind = mk("Frame", { Name = "Indicator", BorderSizePixel = 0, Size = UDim2.new(1, -16, 0, 36), Position = UDim2.fromOffset(8, 0), Visible = false, ZIndex = 1 }, nav)
	corner(ind, 10)
	paint(ind, { BackgroundColor3 = "panelHi" })
	local indGlow = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 1 }, ind)
	corner(indGlow, 10)
	gradient(indGlow, "accent", "accent2", 0, fadeSeq(0.68, 1))
	local indStroke = mk("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1) }, ind)
	gradient(indStroke, "accent", "accent2", 0, fadeSeq(0.3, 0.92))
	local indBar = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -8, 0.5, 0), Size = UDim2.fromOffset(3, 20),
		BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2 }, ind)
	corner(indBar, 2)
	gradient(indBar, "accent", "accent2", 90)
	local function moveIndicator(anim)
		local cur = window.Current
		if not cur or not cur.Button or not cur.Button.Visible then ind.Visible = false return end
		local sc = window._uiScale and window._uiScale.Scale or 1
		if sc < 0.01 then sc = 1 end
		local b = cur.Button
		local pos = UDim2.fromOffset((b.AbsolutePosition.X - navInner.AbsolutePosition.X) / sc, (b.AbsolutePosition.Y - navInner.AbsolutePosition.Y) / sc)
		local size = UDim2.fromOffset(b.AbsoluteSize.X / sc, b.AbsoluteSize.Y / sc)
		if anim and ind.Visible then
			tween(ind, { Position = pos, Size = size }, 0.3, Enum.EasingStyle.Quint)
		else
			ind.Position, ind.Size = pos, size
		end
		ind.Visible = true
	end
	window._moveIndicator = moveIndicator
	navList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() task.defer(moveIndicator, false) end)
	navInner:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(moveIndicator, false) end)
	local function fitNav()
		local s = uiScale.Scale
		if s < 0.01 then s = 1 end
		nav.CanvasSize = UDim2.fromOffset(0, math.ceil(navList.AbsoluteContentSize.Y / s) + 8)
	end
	navList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitNav)
	fitNav()

	-- Profile footer
	local foot = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 62) }, sidebar)
	local footLine = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 0) }, foot)
	paint(footLine, { BackgroundColor3 = "stroke" })
	local avatar = mk("ImageLabel", { BorderSizePixel = 0, Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(11, 14), Image = "" }, foot)
	corner(avatar, 17)
	paint(avatar, { BackgroundColor3 = "panelAlt" })
	local avRing = mk("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1) }, avatar)
	gradient(avRing, "accent", "accent2", 45)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and img then avatar.Image = img end
	end)
	local footName = label(foot, { Text = maskName(LocalPlayer.Name), Font = Enum.Font.GothamBold, TextSize = 12, Position = UDim2.fromOffset(52, 15), Size = UDim2.new(1, -96, 0, 15), Truncate = true })
	local footPlan = label(foot, { Text = "", Font = Enum.Font.Gotham, TextSize = 11, Color = "textDim", Position = UDim2.fromOffset(52, 31), Size = UDim2.new(1, -96, 0, 14), Rich = true })
	local discordBtn = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 16), Size = UDim2.fromOffset(30, 30) }, foot)
	corner(discordBtn, 15)
	paint(discordBtn, { BackgroundColor3 = "discord" })
	label(discordBtn, { Text = "D", Font = Enum.Font.GothamBlack, TextSize = 14, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = "white" })
	discordBtn.Visible = opts.Discord ~= nil
	discordBtn.MouseButton1Click:Connect(function()
		copy(opts.Discord)
		window:Notify({ Title = "Discord", Content = "Invite link copied. Paste it in your browser.", Duration = 4 })
	end)

	local function renderPlan()
		local premium = string.lower(tostring(window._plan)) ~= "free"
		footPlan.Text = string.format("Plan: <font color=\"#%s\">%s</font>", (premium and Theme.accent or Theme.textDim):ToHex(), tostring(window._plan))
	end
	onTheme(renderPlan)
	function window:SetPlan(p) self._plan = tostring(p or "Free") renderPlan() end

	-- Content area ---------------------------------------------------------
	local content = mk("Frame", { Name = "Content", BackgroundTransparency = 1, Position = UDim2.fromOffset(sideExpanded and SIDE_OPEN or SIDE_SHUT, 0),
		Size = UDim2.new(1, -(sideExpanded and SIDE_OPEN or SIDE_SHUT), 1, 0) }, main)

	local top = mk("Frame", { Name = "Topbar", BorderSizePixel = 0, BackgroundTransparency = 0.4, Size = UDim2.new(1, 0, 0, 48) }, content)
	paint(top, { BackgroundColor3 = "sidebar" })
	local topLine = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1) }, top)
	paint(topLine, { BackgroundColor3 = "stroke" })
	local crumb = label(top, { Text = "", Font = Enum.Font.GothamBold, TextSize = 14, Rich = true, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0.4, -16, 1, 0), Truncate = true })

	-- center pill: title + ping
	local pill = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(150, 26), Visible = not compact }, top)
	corner(pill, 13)
	paint(pill, { BackgroundColor3 = "panel" })
	stroke(pill, "stroke", 0)
	local pillDot = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(7, 7), Position = UDim2.new(0, 11, 0.5, -3) }, pill)
	corner(pillDot, 4)
	paint(pillDot, { BackgroundColor3 = "good" })
	local pillText = label(pill, { Text = window.Title, Font = Enum.Font.GothamMedium, TextSize = 11, Rich = true, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -30, 1, 0), Truncate = true })

	-- right controls
	local hideBtn = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(28, 28) }, top)
	corner(hideBtn, 7)
	paint(hideBtn, { BackgroundColor3 = "panel" })
	stroke(hideBtn, "stroke", 0)
	local hb = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 2) }, hideBtn)
	paint(hb, { BackgroundColor3 = "textDim" })

	local searchW = compact and 120 or 170
	local search = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -48, 0.5, 0), Size = UDim2.fromOffset(searchW, 28) }, top)
	corner(search, 7)
	paint(search, { BackgroundColor3 = "panel" })
	local searchStroke = stroke(search, "stroke", 0)
	local sIcon = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(10, 10), Position = UDim2.new(0, 9, 0.5, -6) }, search)
	local sRing = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(9, 9) }, sIcon)
	corner(sRing, 5)
	stroke(sRing, "textMute", 0, 1.4)
	local sHandle = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(2, 5), Position = UDim2.fromOffset(9, 7), Rotation = -45 }, sIcon)
	paint(sHandle, { BackgroundColor3 = "textMute" })
	local searchBox = mk("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -32, 1, 0), Font = Enum.Font.Gotham, TextSize = 12,
		Text = "", PlaceholderText = "search...", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left }, search)
	paint(searchBox, { TextColor3 = "text", PlaceholderColor3 = "textMute" })
	searchBox.Focused:Connect(function() tween(searchStroke, { Color = Theme.accent }, 0.12) end)
	searchBox.FocusLost:Connect(function() tween(searchStroke, { Color = Theme.stroke }, 0.15) end)

	local pages = mk("Frame", { Name = "Pages", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -48), ClipsDescendants = true }, content)

	-- Resize grip
	local grip = mk("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.fromOffset(18, 18), ZIndex = 5 }, main)
	for _, xy in ipairs({ {4, 4}, {8, 4}, {4, 8}, {12, 4}, {8, 8}, {4, 12} }) do
		local g = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -xy[1], 1, -xy[2]), Size = UDim2.fromOffset(2, 2), ZIndex = 5 }, grip)
		paint(g, { BackgroundColor3 = "textMute" })
	end

	-- Overlay layers (outside main so they're not clipped)
	local popLayer = mk("Frame", { Name = "Popups", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 50 }, screen)
	local toastLayer = mk("Frame", { Name = "Toasts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.fromOffset(compact and 240 or 290, 400), ZIndex = 60 }, screen)
	local tl = list(toastLayer, 8)
	tl.VerticalAlignment = Enum.VerticalAlignment.Bottom
	tl.HorizontalAlignment = Enum.HorizontalAlignment.Right

	-- Floating open button (vital on mobile)
	local float = mk("TextButton", { Name = "Float", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.fromOffset(46, 46),
		Position = UDim2.new(0, 16, 0.35, 0), ZIndex = 40, Visible = compact or UserInputService.TouchEnabled }, screen)
	corner(float, 23)
	paint(float, { BackgroundColor3 = "panel" })
	local floatRing = mk("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1) }, float)
	gradient(floatRing, "accent", "accent2", 45)
	if opts.Logo == nil and string.upper(string.sub(window.Title, 1, 1)) == "Z" then
		drawZ(float, 46, "accent", 41)
	else
		label(float, { Text = opts.Logo or string.sub(window.Title, 1, 1), Font = Enum.Font.GothamBlack, TextSize = 20, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = "accent", ZIndex = 41 })
	end

	-- ── Scale / layout ───────────────────────────────────────────────────
	local function sideW() return sideExpanded and SIDE_OPEN or SIDE_SHUT end
	local function applyScale()
		local vs = viewport()
		local fit = math.min((vs.X - 24) / main.Size.X.Offset, (vs.Y - 24) / main.Size.Y.Offset, 1)
		window._scale = math.clamp(fit, 0.42, 1) * window._userScale
		uiScale.Scale = window._scale
	end

	local function relayoutTab(tab)
		-- phones get one full-width column, like the classic layout
		local twoCol = (not window.Compact) and (main.Size.X.Offset - sideW()) >= 540
		tab.Right.Visible = twoCol
		local ly = tab.Left.Size.Y.Offset
		tab.Left.Size = twoCol and UDim2.new(0.5, -5, 0, ly) or UDim2.new(1, 0, 0, ly)
		local hL, hR = 0, 0
		for i, s in ipairs(tab.Sections) do
			local col
			if not twoCol then col = tab.Left
			elseif s.Side == "Left" then col = tab.Left
			elseif s.Side == "Right" then col = tab.Right
			else col = (hL <= hR) and tab.Left or tab.Right end
			s.Instance.Parent = col
			s.Instance.LayoutOrder = i
			local h = s.Instance.Size.Y.Offset + 10
			if col == tab.Left then hL += h else hR += h end
		end
	end
	local relayoutQueued = false
	function window:_relayout()
		if relayoutQueued then return end
		relayoutQueued = true
		task.delay(0.06, function()
			relayoutQueued = false
			for _, t in ipairs(self.Tabs) do relayoutTab(t) end
		end)
	end

	-- tab button shape: icon + label in a row (open), icon + caption stacked (collapsed)
	local function shapeTab(tb, expanded)
		if not tb._tileBack then return end
		tb.Button.Size = UDim2.new(1, 0, 0, expanded and (compact and 40 or 36) or 50)
		tb._tileBack.Position = expanded and UDim2.new(0, 6, 0.5, -14) or UDim2.new(0.5, -14, 0, 4)
		tb._label.Visible = expanded
		tb._mini.Visible = not expanded
	end

	-- tooltip next to a collapsed tab (full name, since captions can cut off)
	local tip = mk("Frame", { Name = "TabTip", BorderSizePixel = 0, Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, Visible = false, ZIndex = 50 }, main)
	corner(tip, 7)
	paint(tip, { BackgroundColor3 = "panelHi" })
	stroke(tip, "strokeHi", 0)
	pad(tip, 0, 0, 10, 10)
	local tipText = label(tip, { Text = "", Font = Enum.Font.GothamBold, TextSize = 12, Size = UDim2.fromOffset(0, 26), AutoSize = Enum.AutomaticSize.X, ZIndex = 51 })
	local tipOwner
	local function showTip(tb)
		if sideExpanded or not tb.Button.Visible then return end
		local sc = uiScale.Scale
		if sc < 0.01 then sc = 1 end
		local b = tb.Button
		local y = (b.AbsolutePosition.Y - main.AbsolutePosition.Y) / sc + (b.AbsoluteSize.Y / sc) / 2 - 13
		tipText.Text = tb.Name
		tip.Position = UDim2.fromOffset(SIDE_SHUT + 6, y)
		tip.Visible = true
		tipOwner = tb
	end
	local function hideTip(tb)
		if tb == nil or tipOwner == tb then tip.Visible = false tipOwner = nil end
	end
	nav:GetPropertyChangedSignal("CanvasPosition"):Connect(function() hideTip() end)

	local function setSidebar(expanded, anim)
		hideTip()
		sideExpanded = expanded
		local w = sideW()
		local t = anim and 0.22 or 0
		tween(sidebar, { Size = UDim2.new(0, w, 1, 0) }, t)
		tween(content, { Position = UDim2.fromOffset(w, 0), Size = UDim2.new(1, -w, 1, 0) }, t)
		brandTitle.Visible, brandSub.Visible = expanded, expanded
		footName.Visible, footPlan.Visible = expanded, expanded
		discordBtn.Position = expanded and UDim2.new(1, -10, 0, 16) or UDim2.new(0.5, 15, 0, -36)
		discordBtn.AnchorPoint = Vector2.new(1, 0)
		avatar.Position = expanded and UDim2.fromOffset(11, 14) or UDim2.fromOffset(11, 16)
		foot.Size = UDim2.new(1, 0, 0, expanded and 62 or 62)
		nav.Size = UDim2.new(1, 0, 1, expanded and -122 or -160)
		for _, g in pairs(window.Groups) do g.Header.Visible = expanded g.Line.Visible = not expanded end
		for _, tb in ipairs(window.Tabs) do
			shapeTab(tb, expanded)
			if tb._badge then tb._badge.Visible = expanded and tb._badge.Text ~= "" end
		end
		window:_relayout()
	end
	brandBtn.MouseButton1Click:Connect(function() setSidebar(not sideExpanded, true) end)
	function window:SetSidebar(v) setSidebar(v and true or false, true) end

	-- ── Drag (topbar) & resize ───────────────────────────────────────────
	top.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		local start = input.Position
		local startPos = main.Position
		Drag.start(function(i)
			local d = i.Position - start
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end)
	end)
	grip.InputBegan:Connect(function(input)
		if not isPress(input) then return end
		local start = input.Position
		local startSize = main.Size
		local startPos = main.Position
		Drag.start(function(i)
			local d = (i.Position - start) / window._scale
			local w = math.clamp(startSize.X.Offset + d.X, 480, 1200)
			local h = math.clamp(startSize.Y.Offset + d.Y, 320, 820)
			main.Size = UDim2.fromOffset(w, h)
			-- keep top-left fixed while resizing (anchor is centre)
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + (w - startSize.X.Offset) * window._scale / 2,
				startPos.Y.Scale, startPos.Y.Offset + (h - startSize.Y.Offset) * window._scale / 2)
			window:_relayout()
		end)
	end)
	do
		local moved, start, startPos = false, nil, nil
		float.InputBegan:Connect(function(input)
			if not isPress(input) then return end
			moved, start, startPos = false, input.Position, float.Position
			Drag.start(function(i)
				local d = i.Position - start
				if d.Magnitude > 6 then moved = true end
				float.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end)
		end)
		float.InputEnded:Connect(function(input)
			if isPress(input) and not moved then window:Toggle() end
		end)
	end

	-- ── Open / close ─────────────────────────────────────────────────────
	function window:SetOpen(v)
		self._open = v and true or false
		if self._open then
			main.Visible = true
			uiScale.Scale = self._scale * 0.92
			tween(uiScale, { Scale = self._scale }, 0.25, Enum.EasingStyle.Back)
			float.Visible = compact or UserInputService.TouchEnabled
		else
			popLayer:ClearAllChildren()
			tween(uiScale, { Scale = self._scale * 0.92 }, 0.12)
			task.delay(0.12, function() if not self._open then main.Visible = false end end)
			float.Visible = true
		end
	end
	function window:Toggle() self:SetOpen(not self._open) end
	hideBtn.MouseButton1Click:Connect(function()
		window:SetOpen(false)
		if not (compact or UserInputService.TouchEnabled) then
			window:Notify({ Title = "Hidden", Content = "Press " .. window.ToggleKey.Name .. " or tap the floating button to reopen.", Duration = 4 })
		end
	end)
	table.insert(window._conns, UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if window.ToggleKey and input.KeyCode == window.ToggleKey then window:Toggle() end
	end))

	-- ── Popups (dropdowns) ───────────────────────────────────────────────
	function window:_openPopup(anchor, build)
		popLayer:ClearAllChildren()
		local catcher = mk("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 50 }, popLayer)
		local pop = mk("Frame", { BorderSizePixel = 0, ZIndex = 51, ClipsDescendants = true }, popLayer)
		corner(pop, 10)
		paint(pop, { BackgroundColor3 = "panel" })
		stroke(pop, "strokeHi", 0)
		mk("UIScale", { Scale = self._scale }, pop)
		local closed = false
		local onClose
		local function close()
			if closed then return end
			closed = true
			if onClose then pcall(onClose) end
			catcher:Destroy()
			pop:Destroy()
		end
		catcher.MouseButton1Click:Connect(close)
		onClose = build(pop, close)
		local ap, as = anchor.AbsolutePosition, anchor.AbsoluteSize
		local ph = pop.Size.Y.Offset * self._scale
		local y = ap.Y + as.Y + 4
		if y + ph > viewport().Y - 8 then y = math.max(8, ap.Y - ph - 4) end
		pop.Position = UDim2.fromOffset(ap.X, y)
		return close
	end

	-- ── Notifications ────────────────────────────────────────────────────
	local toastN = 0
	function window:Notify(o)
		if type(o) ~= "table" then o = { Content = tostring(o) } end
		toastN += 1
		local dur = tonumber(o.Duration) or 4
		local kind = o.Type or "info"
		local key = (kind == "error" and "bad") or (kind == "success" and "good") or (kind == "warn" and "warn") or "accent"
		local holder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = toastN, ZIndex = 60 }, toastLayer)
		local t = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(320, 0), ZIndex = 60 }, holder)
		corner(t, 10)
		paint(t, { BackgroundColor3 = "panel" })
		shadeGrad(t, 0.12)
		stroke(t, key, 0.55)
		pad(t, 10, 14, 14, 12)
		list(t, 3)
		label(t, { Text = tostring(o.Title or self.Title), Font = Enum.Font.GothamBold, TextSize = 13, Order = 1, ZIndex = 61, Color = key })
		label(t, { Text = tostring(o.Content or o.Text or ""), Font = Enum.Font.Gotham, TextSize = 12, Wrapped = true, Rich = true, Color = "textDim",
			Size = UDim2.new(1, 0, 0, 0), AutoSize = Enum.AutomaticSize.Y, Order = 2, ZIndex = 61 })
		local prog = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, 0), Size = UDim2.new(1, -12, 0, 2), ZIndex = 62 }, holder)
		corner(prog, 1)
		if key == "accent" then
			prog.BackgroundColor3 = Color3.new(1, 1, 1)
			gradient(prog, "accent", "accent2", 0)
		else
			paint(prog, { BackgroundColor3 = key })
		end
		tween(t, { Position = UDim2.fromOffset(0, 0) }, 0.35, Enum.EasingStyle.Quint)
		tween(prog, { Size = UDim2.new(0, 0, 0, 2) }, dur, Enum.EasingStyle.Linear)
		task.delay(dur, function()
			tween(t, { Position = UDim2.fromOffset(340, 0) }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			task.wait(0.3)
			holder:Destroy()
		end)
	end

	-- ── Dialog ───────────────────────────────────────────────────────────
	function window:Dialog(o)
		o = o or {}
		local shade = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1), ZIndex = 70 }, screen)
		tween(shade, { BackgroundTransparency = 0.45 }, 0.2)
		local box = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 0),
			AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 71 }, shade)
		corner(box, 14)
		paint(box, { BackgroundColor3 = "panel" })
		shadeGrad(box, 0.12)
		local boxRing = mk("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1) }, box)
		gradient(boxRing, "accent", "accent2", 45, fadeSeq(0.2, 0.85, 0.2))
		pad(box, 18, 18, 18, 18)
		list(box, 10)
		local sc = mk("UIScale", { Scale = self._scale * 0.9 }, box)
		tween(sc, { Scale = self._scale }, 0.25, Enum.EasingStyle.Back)
		label(box, { Text = tostring(o.Title or "Notice"), Font = Enum.Font.GothamBold, TextSize = 16, Order = 1, ZIndex = 72, Size = UDim2.new(1, 0, 0, 20) })
		label(box, { Text = tostring(o.Content or ""), Font = Enum.Font.Gotham, TextSize = 13, Wrapped = true, Rich = true, Color = "textDim", Order = 2, ZIndex = 72,
			Size = UDim2.new(1, 0, 0, 0), AutoSize = Enum.AutomaticSize.Y })
		local function close() tween(shade, { BackgroundTransparency = 1 }, 0.15) task.delay(0.15, function() shade:Destroy() end) end
		for i, b in ipairs(o.Buttons or { { Text = "OK" } }) do
			local btn = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 34), Text = "", LayoutOrder = 10 + i, ZIndex = 72 }, box)
			corner(btn, 8)
			if i == 1 then
				btn.BackgroundColor3 = Color3.new(1, 1, 1)
				gradient(btn, "accent", "accent2", 0)
			else
				paint(btn, { BackgroundColor3 = "panelAlt" })
			end
			label(btn, { Text = tostring(b.Text), Font = Enum.Font.GothamBold, TextSize = 13, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center,
				Color = i == 1 and "accentText" or "text", ZIndex = 73 })
			btn.MouseButton1Click:Connect(function()
				if b.Callback then task.spawn(b.Callback) end
				if b.KeepOpen ~= true then close() end
			end)
		end
		return close
	end

	-- ── Groups & tabs ────────────────────────────────────────────────────
	local groupOrder, tabOrder = 0, 0
	local function ensureGroup(name)
		if window.Groups[name] then return window.Groups[name] end
		groupOrder += 1
		local g = { Name = name, Order = groupOrder * 100 }
		g.Header = label(navInner, { Text = string.upper(name), Font = Enum.Font.GothamBold, TextSize = 10, Color = "textMute", Size = UDim2.new(1, 0, 0, 26),
			AlignY = Enum.TextYAlignment.Bottom, Order = g.Order })
		pad(g.Header, 0, 4, 8, 0)
		g.Line = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 10), LayoutOrder = g.Order }, navInner)
		local ln = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 5) }, g.Line)
		paint(ln, { BackgroundColor3 = "stroke" })
		g.Header.Visible = sideExpanded
		g.Line.Visible = not sideExpanded and groupOrder > 1
		g.Count = 0
		window.Groups[name] = g
		return g
	end

	function window:AddGroup(name) self._group = tostring(name or "Main") ensureGroup(self._group) return self._group end

	function window:SelectTab(tab)
		for _, t in ipairs(self.Tabs) do
			local sel = t == tab
			t.Page.Visible = sel
			tween(t.Button, { BackgroundTransparency = 1 }, 0.15)
			tween(t._tile, { BackgroundTransparency = sel and 0 or 1 }, 0.18)
			paintIcon(t._icon, t.Icon, sel and "accentText" or "textDim")
			paint(t._label, { TextColor3 = sel and "text" or "textDim" })
			t._label.Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium
			if t._mini then
				paint(t._mini, { TextColor3 = sel and "text" or "textMute" })
				t._mini.Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium
			end
		end
		self.Current = tab
		moveIndicator(true)
		crumb.Text = string.format("<font color=\"#%s\">%s</font>  ›  %s", Theme.textDim:ToHex(), tab.Group, tab.Name)
		if tab.Page.Visible then
			tab.Page.Position = UDim2.fromOffset(0, 8)
			tween(tab.Page, { Position = UDim2.new() }, 0.2)
		end
	end

	function window:AddTab(name, icon, o)
		o = o or {}
		local gname = o.Group or self._group
		local g = ensureGroup(gname)
		g.Count += 1
		tabOrder += 1
		local tab = { Name = tostring(name), Icon = icon or name, Group = gname, Sections = {} }

		-- Tab button: icon tile that fills with the accent when selected,
		-- outline + soft glow on the active tab, hover tint, press shrink.
		local b = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, compact and 40 or 36),
			LayoutOrder = g.Order + g.Count }, navInner)
		corner(b, 10)
		paint(b, { BackgroundColor3 = "panelHi" })
		local press = mk("UIScale", { Scale = 1 }, b)
		local tileBack = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(0, 6, 0.5, -14), ZIndex = 2 }, b)
		corner(tileBack, 8)
		paint(tileBack, { BackgroundColor3 = "tile" })
		stroke(tileBack, "stroke", 0.3)
		tab._tile = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, ZIndex = 3 }, tileBack)
		corner(tab._tile, 8)
		gradient(tab._tile, "accent", "accent2", 45)
		tab._icon = iconBox(tab._tile, tab.Icon, "textDim", 20)
		tab._icon.AnchorPoint = Vector2.new(0.5, 0.5)
		tab._icon.Position = UDim2.fromScale(0.5, 0.5)
		tab._label = label(b, { Text = tab.Name, TextSize = 13, Color = "textDim", Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -48, 1, 0), Truncate = true })
		tab._label.ZIndex = 2
		tab._label.Visible = sideExpanded
		tab._tileBack = tileBack
		tab.Button = b -- set before shapeTab(), which reads tb.Button
		-- small caption under the icon when the sidebar is collapsed (phones)
		tab._mini = label(b, { Text = tab.Name, Font = Enum.Font.GothamMedium, TextSize = 9, Color = "textMute", AlignX = Enum.TextXAlignment.Center,
			Position = UDim2.new(0, -6, 0, 34), Size = UDim2.new(1, 12, 0, 11), Truncate = true, ZIndex = 2 })
		shapeTab(tab, sideExpanded)
		tab._badge = mk("TextLabel", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(0, 16),
			AutomaticSize = Enum.AutomaticSize.X, Font = Enum.Font.GothamBold, TextSize = 10, Text = o.Badge and tostring(o.Badge) or "", ZIndex = 3 }, b)
		corner(tab._badge, 8)
		pad(tab._badge, 0, 0, 6, 6)
		paint(tab._badge, { BackgroundColor3 = "accent", TextColor3 = "accentText" })
		tab._badge.Visible = sideExpanded and tab._badge.Text ~= ""
		function tab:SetBadge(v)
			self._badge.Text = (v == nil or v == false) and "" or tostring(v)
			self._badge.Visible = sideExpanded and self._badge.Text ~= ""
		end
		tab.Button = b
		b.MouseEnter:Connect(function()
			showTip(tab)
			if self.Current ~= tab then
				tween(b, { BackgroundTransparency = 0.55 }, 0.12)
				paint(tab._label, { TextColor3 = "text" })
				paint(tab._mini, { TextColor3 = "text" })
			end
		end)
		b.MouseLeave:Connect(function()
			hideTip(tab)
			if self.Current ~= tab then paint(tab._mini, { TextColor3 = "textMute" }) end
			tween(press, { Scale = 1 }, 0.12)
			if self.Current ~= tab then
				tween(b, { BackgroundTransparency = 1 }, 0.15)
				paint(tab._label, { TextColor3 = "textDim" })
			end
		end)
		b.MouseButton1Down:Connect(function() tween(press, { Scale = 0.96 }, 0.08) end)
		b.MouseButton1Up:Connect(function() tween(press, { Scale = 1 }, 0.14, Enum.EasingStyle.Back) end)
		b.MouseButton1Click:Connect(function()
			self:SelectTab(tab)
			-- touch has no hover: flash the name briefly after a tap
			if UserInputService.TouchEnabled then
				showTip(tab)
				task.delay(1.2, function() hideTip(tab) end)
			end
		end)

		local page = mk("ScrollingFrame", { Name = "Page_" .. tab.Name, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Visible = false,
			CanvasSize = UDim2.new(), ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y }, pages)
		paint(page, { ScrollBarImageColor3 = "strokeHi" })
		pad(page, 12, 14, 12, 12)
		local cols = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) }, page)
		local cl = list(cols, 10, true)
		cl.VerticalAlignment = Enum.VerticalAlignment.Top
		tab.Left = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), LayoutOrder = 1 }, cols)
		tab.Right = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), LayoutOrder = 2 }, cols)
		fitY(tab.Left, list(tab.Left, 10), 0, window)
		fitY(tab.Right, list(tab.Right, 10), 0, window)
		fitY(cols, cl, 0, window)
		-- scroll height = card columns, or anything a script stacks directly on the page (taller wins)
		local function fitPage()
			local h = cols.Size.Y.Offset
			local pl = page:FindFirstChildOfClass("UIListLayout")
			if pl then
				local s = uiScale.Scale
				if s < 0.01 then s = 1 end
				h = math.max(h, math.ceil(pl.AbsoluteContentSize.Y / s))
			end
			page.CanvasSize = UDim2.fromOffset(0, h + 26)
		end
		cols:GetPropertyChangedSignal("Size"):Connect(fitPage)
		page.ChildAdded:Connect(function(c)
			if c:IsA("UIListLayout") then
				c:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitPage)
				task.defer(fitPage)
			end
		end)
		fitPage()
		tab.Page = page

		function tab:Section(title, so)
			if type(so) == "string" then so = { Side = so } end
			local s = createSection(window, tab, title, so)
			table.insert(self.Sections, s)
			s.Instance.Parent = self.Left
			window:_relayout()
			return s
		end
		tab.AddSection = tab.Section
		function tab:Select() window:SelectTab(self) end
		function tab:Filter(q)
			local hits = 0
			for _, s in ipairs(self.Sections) do if s:Filter(q) then hits += 1 end end
			return hits
		end

		table.insert(self.Tabs, tab)
		if not self.Current then self:SelectTab(tab) end
		return tab
	end

	-- search across all tabs
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(searchBox.Text)
		local firstHit
		for _, t in ipairs(window.Tabs) do
			local hits = t:Filter(q)
			t.Button.Visible = q == "" or hits > 0
			if hits > 0 and not firstHit then firstHit = t end
		end
		if q ~= "" and window.Current and window.Current:Filter(q) == 0 and firstHit then window:SelectTab(firstHit) end
		window:_relayout()
		task.defer(moveIndicator, false)
	end)

	-- counts / tickers
	function window:_refreshCount()
		local n = 0
		for _, c in ipairs(self._toggles) do if c.Get() then n += 1 end end
		self.FeaturesOn = n
	end
	window.FeaturesOn = 0

	local fps, frames, last = 60, 0, os.clock()
	table.insert(window._conns, RunService.RenderStepped:Connect(function()
		frames += 1
		local now = os.clock()
		if now - last >= 1 then fps = math.floor(frames / (now - last) + 0.5) frames = 0 last = now end
	end))
	function window:GetFPS() return fps end
	function window:GetPing()
		local ok, p = pcall(function() return LocalPlayer:GetNetworkPing() * 1000 end)
		if ok and p and p > 0 then return math.floor(p + 0.5) end
		ok, p = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
		return ok and math.floor(p + 0.5) or 0
	end
	window.StartTime = os.clock()
	function window:GetSession()
		local s = math.floor(os.clock() - self.StartTime)
		if s < 60 then return s .. "s" end
		if s < 3600 then return math.floor(s / 60) .. "m " .. (s % 60) .. "s" end
		return math.floor(s / 3600) .. "h " .. math.floor((s % 3600) / 60) .. "m"
	end

	task.spawn(function()
		while screen.Parent do
			local ping = window:GetPing()
			pillText.Text = string.format("%s  <font color=\"#%s\">•  %d ms</font>", window.Title, Theme.textMute:ToHex(), ping)
			pillDot.BackgroundColor3 = ping < 120 and Theme.good or (ping < 250 and Theme.warn or Theme.bad)
			for _, fn in ipairs(window._tickers) do pcall(fn) end
			task.wait(1)
		end
	end)

	local cam = workspace.CurrentCamera
	if cam then table.insert(window._conns, cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)) end
	main:GetPropertyChangedSignal("Size"):Connect(applyScale)
	applyScale()
	setSidebar(sideExpanded, false)
	window:SetPlan(window._plan)

	-- intro
	uiScale.Scale = window._scale * 0.9
	tween(uiScale, { Scale = window._scale }, 0.35, Enum.EasingStyle.Back)

	function window:SetScale(mult)
		self._userScale = math.clamp(tonumber(mult) or 1, 0.5, 1.5)
		applyScale()
	end

	function window:SetToggleKey(k) self.ToggleKey = k end

	function window:Destroy()
		for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
		self._conns = {}
		for inst in pairs(themed) do if inst:IsDescendantOf(screen) then themed[inst] = nil end end
		pcall(function() screen:Destroy() end)
		local idx = table.find(Library.Windows, self)
		if idx then table.remove(Library.Windows, idx) end
	end

	-- ── Built-in pages ───────────────────────────────────────────────────
	-- Home + Info tabs, Zero Hub style dashboards.
	function window:BuildHome(h)
		h = h or {}
		local discord = h.Discord or opts.Discord
		self:AddGroup(h.Group or "Main")
		local home = self:AddTab("Home", "Home")

		local w = home:Section("Welcome", "Left")
		local wr = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), LayoutOrder = 1 }, w.Body)
		local av = mk("ImageLabel", { BorderSizePixel = 0, Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(0, 2), Image = avatar.Image }, wr)
		corner(av, 10)
		paint(av, { BackgroundColor3 = "panelAlt" })
		avatar:GetPropertyChangedSignal("Image"):Connect(function() av.Image = avatar.Image end)
		label(wr, { Text = "Welcome back", Font = Enum.Font.GothamBold, TextSize = 15, Position = UDim2.fromOffset(60, 4), Size = UDim2.new(1, -60, 0, 18) })
		label(wr, { Text = "@" .. maskName(LocalPlayer.Name), Font = Enum.Font.Gotham, TextSize = 12, Color = "textDim", Position = UDim2.fromOffset(60, 22), Size = UDim2.new(1, -60, 0, 14) })
		label(wr, { Text = executorName(), Font = Enum.Font.GothamMedium, TextSize = 12, Color = "accent", Position = UDim2.fromOffset(60, 36), Size = UDim2.new(1, -60, 0, 14) })

		local p = home:Section("Premium", "Left")
		local premium = string.lower(tostring(self._plan)) ~= "free"
		p:Label(premium and (h.PremiumText or "Premium is active. Thanks for supporting the hub!")
			or (h.FreeText or "This is the free version. Get Premium for no key system and extra features."))
		if discord then p:Button({ Text = "Copy Discord", Callback = function() copy(discord) window:Notify({ Title = "Discord", Content = "Invite copied!", Type = "success" }) end }) end
		if h.Website then p:Button({ Text = "Copy Website", Callback = function() copy(h.Website) window:Notify({ Title = "Website", Content = "Link copied!", Type = "success" }) end }) end

		if h.Changelog then
			local c = home:Section("Changelog", "Left")
			for _, line in ipairs(h.Changelog) do c:Label("• " .. tostring(line)) end
		end

		local st = home:Section("Status", "Right")
		st:Stats({
			{ "session", function() return window:GetSession() end },
			{ "features on", function() return window.FeaturesOn end },
			{ "fps", function() return window:GetFPS() end },
			{ "ping", function() return window:GetPing() .. " ms" end },
			{ "players", function() return #Players:GetPlayers() .. " / " .. Players.MaxPlayers end },
			{ "executor", executorName() },
		}, 3)

		local tips = h.Tips or {
			"Press " .. self.ToggleKey.Name .. " to hide or show the hub on PC.",
			"On mobile, drag the floating button anywhere and tap it to reopen.",
			"Use the search bar to find any feature instantly.",
			"Configs auto-save your setup. Load them from Settings.",
			"Drag the bottom-right corner to resize the window.",
		}
		local tp = home:Section("Tip", "Right")
		local tipLbl = tp:Label(tips[math.random(1, #tips)])
		local ti = 0
		table.insert(self._tickers, function()
			ti += 1
			if ti % 10 == 0 then tipLbl:Set(tips[math.random(1, #tips)]) end
		end)

		if h.InfoTab ~= false then
			local info = self:AddTab("Info", "Info")
			local g = info:Section("Game", "Left")
			local gname = g:Label("Loading...", "text")
			local gby = g:Label("")
			g:Label("Place ID: " .. tostring(game.PlaceId))
			task.spawn(function()
				local ok, inf = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
				if ok and inf then
					gname:Set("<b>" .. tostring(inf.Name) .. "</b>")
					gby:Set("By " .. tostring(inf.Creator and inf.Creator.Name or "?"))
				else
					gname:Set("Unknown game")
				end
			end)
			g:Stats({
				{ "players", function() return #Players:GetPlayers() .. " / " .. Players.MaxPlayers end },
				{ "server age", function()
					local s = math.floor(workspace.DistributedGameTime)
					return s < 3600 and (math.floor(s / 60) .. "m") or (math.floor(s / 3600) .. "h " .. math.floor((s % 3600) / 60) .. "m")
				end },
			}, 2)

			local pl = info:Section("Players", "Left")
			local plLbl = pl:Label("")
			local function refreshPlayers()
				local out = {}
				for _, pp in ipairs(Players:GetPlayers()) do
					out[#out + 1] = (pp.DisplayName ~= pp.Name) and (pp.DisplayName .. " (@" .. pp.Name .. ")") or pp.Name
				end
				table.sort(out)
				plLbl:Set(table.concat(out, "\n"))
			end
			refreshPlayers()
			table.insert(self._conns, Players.PlayerAdded:Connect(refreshPlayers))
			table.insert(self._conns, Players.PlayerRemoving:Connect(function() task.defer(refreshPlayers) end))

			local cp = info:Section("Compatibility", "Right")
			local need = h.RequiredFunctions or { "getgenv", "hookmetamethod", "getgc", "fireproximityprompt", "setclipboard", "writefile", "readfile", "isfile", "makefolder", "queue_on_teleport", "gethui", "request" }
			local have = 0
			for _, fn in ipairs(need) do
				local v = rawget(getfenv(0), fn)
				if v == nil then pcall(function() v = getgenv()[fn] end) end
				if v == nil and fn == "queue_on_teleport" then v = rawget(getfenv(0), "queueonteleport") end
				if v == nil and fn == "request" then v = rawget(getfenv(0), "http_request") or (syn and syn.request) end
				if v ~= nil then have += 1 end
			end
			local pct = math.floor(have / #need * 100 + 0.5)
			cp:Label(pct >= 90 and "Everything in the hub works on your executor." or (pct >= 60 and "Most features work on your executor." or "Some features may not work on your executor."))
			cp:Stats({ { "executor", executorName() }, { "supported", pct .. "%" } }, 2)

			if discord then
				local bg = info:Section("Bug Reports", "Right")
				bg:Label("Report bugs in the Discord server. Please don't ping staff in chat.")
				bg:Button({ Text = "Copy Discord", Callback = function() copy(discord) window:Notify({ Title = "Discord", Content = "Invite copied!", Type = "success" }) end })
				local sg = info:Section("Suggestions", "Right")
				sg:Label("Got an idea for a feature or a new game? Post it in the suggestions channel.")
				sg:Button({ Text = "Copy Discord", Callback = function() copy(discord) window:Notify({ Title = "Discord", Content = "Invite copied!", Type = "success" }) end })
			end
		end
		self:SelectTab(home)
		return home
	end

	-- Interface settings section (theme, scale, toggle key)
	function window:BuildInterface(tab)
		local s = tab:Section("Interface")
		local names = {}
		for n in pairs(Presets) do names[#names + 1] = n end
		table.sort(names)
		s:Dropdown({ Text = "Theme", Options = names, Default = Presets.Zentynal and "Zentynal" or "Midnight", Callback = function(v) Library.SetTheme(Presets[v]) end })
		s:Slider({ Text = "UI Scale", Min = 60, Max = 140, Default = 100, Format = "%d%%", Increment = 5, Callback = function(v) window:SetScale(v / 100) end })
		s:Toggle({ Text = "Compact Sidebar", Default = not sideExpanded, Callback = function(v) setSidebar(not v, true) end })
		s:Keybind({ Text = "Toggle UI Key", Default = self.ToggleKey, Changed = function(k) if k then window.ToggleKey = k end end })
		return s
	end

	table.insert(Library.Windows, window)
	return window
end

-- ═══════════════════════════════════════════════════════════════════════
-- Key system screen (call before CreateWindow). Blocks until verified.
--   Library.KeySystem({
--     Title = "Zentynal", Subtitle = "Key System",
--     GetKeyUrl = "https://...",      -- copied when user taps Get Key
--     Discord = "https://discord.gg/...",
--     SaveFile = "Zentynal/key.txt",  -- remember key between runs
--     Validate = function(key) return true/false, "message" end,
--   })
-- ═══════════════════════════════════════════════════════════════════════
function Library.KeySystem(o)
	o = o or {}
	local saveFile = o.SaveFile or "Zentynal/key.txt"
	local function saved()
		if isFn(isfile) and isFn(readfile) then
			local ok, v = pcall(function() return isfile(saveFile) and readfile(saveFile) end)
			if ok and type(v) == "string" and #v > 0 then return (v:gsub("%s+", "")) end
		end
	end
	local function save(k)
		if isFn(writefile) then
			pcall(function()
				local dir = saveFile:match("^(.*)/[^/]+$")
				if dir and isFn(makefolder) then pcall(makefolder, dir) end
				writefile(saveFile, k)
			end)
		end
	end

	local s = saved()
	if s and o.Validate then
		local ok, res = pcall(o.Validate, s)
		if ok and res == true then return true, s end
	end

	local screen = mk("ScreenGui", { Name = "ZentynalKey", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10000 })
	parentGui(screen)
	local shade = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, screen)
	tween(shade, { BackgroundTransparency = 0.4 }, 0.3)
	local card = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(380, 0),
		AutomaticSize = Enum.AutomaticSize.Y }, screen)
	corner(card, 16)
	paint(card, { BackgroundColor3 = "panel" })
	shadeGrad(card, 0.14)
	local cardRing = mk("UIStroke", { Thickness = 1.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.new(1, 1, 1) }, card)
	local ringGrad = gradient(cardRing, "accent", "accent2", 45, fadeSeq(0.1, 0.85, 0.1))
	task.spawn(function()
		while card.Parent do ringGrad.Rotation = (ringGrad.Rotation + 2) % 360 task.wait(0.03) end
	end)
	pad(card, 22, 22, 22, 22)
	list(card, 12)
	local vs = viewport()
	local sc = mk("UIScale", { Scale = math.clamp(math.min((vs.X - 24) / 380, (vs.Y - 24) / 360, 1), 0.5, 1) * 0.9 }, card)
	tween(sc, { Scale = sc.Scale / 0.9 }, 0.3, Enum.EasingStyle.Back)

	local headRow = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 1 }, card)
	brandMark(headRow, 40, o.Logo or string.sub(tostring(o.Title or LIB_NAME), 1, 1))
	label(headRow, { Text = tostring(o.Title or LIB_NAME), Font = Enum.Font.GothamBold, TextSize = 17, Position = UDim2.fromOffset(52, 2), Size = UDim2.new(1, -52, 0, 20) })
	label(headRow, { Text = tostring(o.Subtitle or "Key System"), Font = Enum.Font.Gotham, TextSize = 12, Color = "textDim", Position = UDim2.fromOffset(52, 22), Size = UDim2.new(1, -52, 0, 16) })

	label(card, { Text = tostring(o.Note or "1. Join the Discord\n2. Tap Get Key and finish the steps\n3. Paste your key below"),
		Font = Enum.Font.Gotham, TextSize = 12, Wrapped = true, Color = "textDim", Size = UDim2.new(1, 0, 0, 0), AutoSize = Enum.AutomaticSize.Y, Order = 2 })

	local input = mk("TextBox", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 38), Font = Enum.Font.GothamMedium, TextSize = 13, Text = "", PlaceholderText = "Paste your key here",
		ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 3 }, card)
	corner(input, 8)
	pad(input, 0, 0, 12, 12)
	paint(input, { BackgroundColor3 = "panelAlt", TextColor3 = "text", PlaceholderColor3 = "textMute" })
	local ist = stroke(input, "stroke", 0)
	input.Focused:Connect(function() tween(ist, { Color = Theme.accent }, 0.12) end)
	input.FocusLost:Connect(function() tween(ist, { Color = Theme.stroke }, 0.15) end)

	local status = label(card, { Text = "", Font = Enum.Font.Gotham, TextSize = 12, Color = "textMute", Order = 4, Wrapped = true, Size = UDim2.new(1, 0, 0, 0), AutoSize = Enum.AutomaticSize.Y })

	local function btn(text, keyBg, keyTx, order)
		local b = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 38), Text = "", LayoutOrder = order }, card)
		corner(b, 8)
		if keyBg == "accent" then
			b.BackgroundColor3 = Color3.new(1, 1, 1)
			gradient(b, "accent", "accent2", 0)
		else
			paint(b, { BackgroundColor3 = keyBg })
		end
		local l = label(b, { Text = text, Font = Enum.Font.GothamBold, TextSize = 13, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = keyTx })
		return b, l
	end
	local verifyBtn, verifyLbl = btn("Verify Key", "accent", "accentText", 5)
	local row = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 6 }, card)
	local getBtn = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(0.5, -5, 1, 0), Text = "" }, row)
	corner(getBtn, 8)
	paint(getBtn, { BackgroundColor3 = "panelAlt" })
	label(getBtn, { Text = "Get Key", Font = Enum.Font.GothamBold, TextSize = 13, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center })
	local dcBtn = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.5, -5, 1, 0), Text = "" }, row)
	corner(dcBtn, 8)
	paint(dcBtn, { BackgroundColor3 = "discord" })
	label(dcBtn, { Text = "Join Discord", Font = Enum.Font.GothamBold, TextSize = 13, Size = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = "white" })
	-- no GetKeyUrl: keys come from the Discord, so hide Get Key and widen the Discord button
	if o.GetKeyUrl == nil then
		getBtn.Visible = false
		dcBtn.Size = UDim2.fromScale(1, 1)
	end

	local function setStatus(t, key) status.Text = t paint(status, { TextColor3 = key or "textMute" }) end
	getBtn.MouseButton1Click:Connect(function()
		local url = o.GetKeyUrl
		if isFn(url) then local ok, r = pcall(url) url = ok and r or nil end
		if url then copy(url) setStatus("Key link copied. Paste it in your browser.", "good") else setStatus("Key link not set up yet.", "warn") end
	end)
	dcBtn.MouseButton1Click:Connect(function()
		if o.Discord then copy(o.Discord) setStatus("Discord invite copied!", "good") end
	end)

	local done = Instance.new("BindableEvent")
	local result
	local busy = false
	verifyBtn.MouseButton1Click:Connect(function()
		if busy then return end
		local k = (input.Text or ""):gsub("%s+", "")
		if k == "" then setStatus("Enter a key first.", "warn") return end
		busy = true
		verifyLbl.Text = "Checking..."
		local ok, valid, msg = pcall(o.Validate or function() return true end, k)
		busy = false
		verifyLbl.Text = "Verify Key"
		if ok and valid == true then
			setStatus(msg or "Key valid. Loading...", "good")
			tween(ist, { Color = Theme.good }, 0.15)
			save(k)
			result = k
			task.wait(0.5)
			done:Fire()
		else
			setStatus(tostring((ok and msg) or (not ok and valid) or "Invalid key."), "bad")
			tween(ist, { Color = Theme.bad }, 0.15)
			local p0 = card.Position
			for i = 1, 3 do
				tween(card, { Position = p0 + UDim2.fromOffset(i % 2 == 0 and -6 or 6, 0) }, 0.04)
				task.wait(0.045)
			end
			card.Position = p0
		end
	end)
	done.Event:Wait()
	tween(shade, { BackgroundTransparency = 1 }, 0.2)
	tween(sc, { Scale = sc.Scale * 0.9 }, 0.2)
	task.wait(0.2)
	screen:Destroy()
	return true, result
end

-- ═══════════════════════════════════════════════════════════════════════
-- Splash loader. Non-blocking: returns at once, the intro animates on its own.
--   local splash = Library.Splash({ Title = "Zentynal", Subtitle = "Practical Basketball" })
--   splash:Status("Loading modules...", 0.4)
--   splash:Done()            -- fills the bar, fades out (waits for MinTime)
-- ═══════════════════════════════════════════════════════════════════════
function Library.Splash(o)
	o = o or {}
	pcall(function()
		for _, p in ipairs({ (isFn(gethui) and gethui()) or nil, game:GetService("CoreGui"), LocalPlayer:FindFirstChildOfClass("PlayerGui") }) do
			if p then local g = p:FindFirstChild("ZentynalSplash") if g then g:Destroy() end end
		end
	end)
	local started = os.clock()
	local screen = mk("ScreenGui", { Name = "ZentynalSplash", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10001 })
	parentGui(screen)
	local shade = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(6, 5, 9), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, screen)
	tween(shade, { BackgroundTransparency = o.Backdrop or 0.2 }, 0.4)
	local root = mk("CanvasGroup", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 320) }, screen)
	local vs = viewport()
	local fit = math.clamp(math.min((vs.X - 20) / 360, (vs.Y - 20) / 320), 0.5, 1.15)
	local sc = mk("UIScale", { Scale = fit * 0.92 }, root)
	tween(sc, { Scale = fit }, 0.5, Enum.EasingStyle.Back)

	-- glow + two counter-rotating orbit rings
	local glow = mk("ImageLabel", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(180, 104), Size = UDim2.fromOffset(240, 240),
		Image = "rbxassetid://6014261993", ImageTransparency = 0.55 }, root)
	paint(glow, { ImageColor3 = "accent" })
	local function orbit(d, th, speed, seq)
		local f = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(180, 104), Size = UDim2.fromOffset(d, d) }, root)
		corner(f, d)
		local st = mk("UIStroke", { Thickness = th, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
		spin(gradient(st, "accent", "accent2", math.random(0, 359), seq), speed)
		return f
	end
	orbit(136, 2, 140, fadeSeq(0, 1, 0))
	orbit(164, 1, -90, fadeSeq(1, 0.2, 1))
	local dotRing = orbit(190, 1, 40, fadeSeq(0.75, 0.95, 0.75))

	-- emblem: tile pops in, then the Z draws itself bar by bar
	local holder, tile, z = brandMark(root, 84, o.Logo)
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromOffset(180, 104)
	local hs = mk("UIScale", { Scale = 0.4 }, holder)
	tween(hs, { Scale = 1 }, 0.55, Enum.EasingStyle.Back)
	if z then
		z.top.Size = UDim2.fromOffset(0, z.t)
		z.bot.Size = UDim2.fromOffset(0, z.t)
		z.diag.Size = UDim2.fromOffset(0, z.t)
	end

	-- spaced title letters
	local word = string.upper(tostring(o.Title or LIB_NAME))
	local row = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 172), Size = UDim2.new(1, 0, 0, 36) }, root)
	local rl = list(row, 7, true)
	rl.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local letters = {}
	for i = 1, #word do
		local ch = string.sub(word, i, i)
		local l = label(row, { Text = ch, Font = Enum.Font.GothamBlack, TextSize = 30, Size = UDim2.fromOffset(0, 36), AutoSize = Enum.AutomaticSize.X, Order = i, AlignX = Enum.TextXAlignment.Center })
		l.TextTransparency = 1
		gradient(l, "text", "accent2", 90)
		letters[i] = l
	end
	local sub = label(root, { Text = tostring(o.Subtitle or ""), Font = Enum.Font.GothamMedium, TextSize = 13, Color = "textDim", Position = UDim2.fromOffset(0, 210),
		Size = UDim2.new(1, 0, 0, 18), AlignX = Enum.TextXAlignment.Center })
	sub.TextTransparency = 1

	local track = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(180, 250), Size = UDim2.fromOffset(230, 4) }, root)
	corner(track, 2)
	paint(track, { BackgroundColor3 = "panelAlt" })
	local fill = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, track)
	corner(fill, 2)
	gradient(fill, "accent", "accent2", 0)
	local status = label(root, { Text = tostring(o.Status or "Starting..."), Font = Enum.Font.Gotham, TextSize = 11, Color = "textMute",
		Position = UDim2.fromOffset(65, 260), Size = UDim2.fromOffset(190, 14), Truncate = true })
	local pct = label(root, { Text = "0%", Font = Enum.Font.GothamBold, TextSize = 11, Color = "textDim", Position = UDim2.fromOffset(245, 260), Size = UDim2.fromOffset(50, 14),
		AlignX = Enum.TextXAlignment.Right })

	task.spawn(function()
		task.wait(0.25)
		if z then
			tween(z.top, { Size = UDim2.fromOffset(z.w, z.t) }, 0.18, Enum.EasingStyle.Quad) task.wait(0.16)
			tween(z.diag, { Size = UDim2.fromOffset(z.len, z.t) }, 0.2, Enum.EasingStyle.Quad) task.wait(0.18)
			tween(z.bot, { Size = UDim2.fromOffset(z.w, z.t) }, 0.18, Enum.EasingStyle.Quad) task.wait(0.1)
		end
		for _, l in ipairs(letters) do
			if not l.Parent then return end
			tween(l, { TextTransparency = 0 }, 0.25)
			task.wait(0.05)
		end
		tween(sub, { TextTransparency = 0 }, 0.3)
		-- gentle breathing glow while loading
		while glow.Parent do
			tween(glow, { ImageTransparency = 0.7 }, 1.1, Enum.EasingStyle.Sine) task.wait(1.1)
			if not glow.Parent then break end
			tween(glow, { ImageTransparency = 0.5 }, 1.1, Enum.EasingStyle.Sine) task.wait(1.1)
		end
	end)

	local api = { Screen = screen, _p = 0 }
	function api:Status(text, p)
		if text ~= nil then status.Text = tostring(text) end
		if p ~= nil then
			self._p = math.clamp(tonumber(p) or 0, 0, 1)
			tween(fill, { Size = UDim2.fromScale(self._p, 1) }, 0.35)
			pct.Text = math.floor(self._p * 100 + 0.5) .. "%"
		end
	end
	api.SetStatus = api.Status
	function api:Done(text)
		if self._done then return end
		self._done = true
		self:Status(text or "Ready", 1)
		local wait = (o.MinTime or 1.8) - (os.clock() - started)
		if wait > 0 then task.wait(wait) end
		task.wait(0.35)
		tween(root, { GroupTransparency = 1 }, 0.35)
		tween(sc, { Scale = fit * 1.06 }, 0.35)
		tween(shade, { BackgroundTransparency = 1 }, 0.4)
		task.wait(0.42)
		screen:Destroy()
	end
	function api:Destroy() pcall(function() screen:Destroy() end) end
	return api
end

function Library.DestroyAll()
	for i = #Library.Windows, 1, -1 do pcall(function() Library.Windows[i]:Destroy() end) end
end

return Library
