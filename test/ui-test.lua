-- filename: test/ui-test.lua
-- Zentynal UI fix test (ui-fixes branch). Works in any game; changes nothing in the game.
-- Downloads ZentynalLib.lua + ZentynalHub.lua from main, applies the UI fixes in memory,
-- and opens a window with lots of cards so overlap is easy to spot.
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-fixes/test/ui-test.lua"))()
-- Fixes: cards/columns/sidebar sized in code instead of AutomaticSize (broke under UIScale),
-- one column on phones, charcoal + pink default theme.
local MAIN = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"
local function get(path) return game:HttpGet(MAIN .. path .. "?t=" .. tostring(os.time()), true) end

local LIB_PATCH = {
	{ [=[
local VERSION = "3.0.0"]=], [=[
local VERSION = "3.1.0"]=] },
	{ [=[
local Theme = {
	bg = Color3.fromRGB(11, 11, 15),
	sidebar = Color3.fromRGB(15, 15, 20),
	panel = Color3.fromRGB(20, 20, 27),
	panelHi = Color3.fromRGB(28, 28, 37),
	panelAlt = Color3.fromRGB(30, 30, 40),
	tile = Color3.fromRGB(25, 25, 33),
	stroke = Color3.fromRGB(38, 38, 50),
	strokeHi = Color3.fromRGB(64, 64, 82),
	text = Color3.fromRGB(236, 236, 242),
	textDim = Color3.fromRGB(152, 152, 166),
	textMute = Color3.fromRGB(102, 102, 116),
	accent = Color3.fromRGB(139, 112, 255),
	accent2 = Color3.fromRGB(236, 72, 153), -- second gradient stop
	accentText = Color3.fromRGB(255, 255, 255),
	off = Color3.fromRGB(38, 38, 46),
	good = Color3.fromRGB(74, 222, 128),
	warn = Color3.fromRGB(250, 204, 21),
	bad = Color3.fromRGB(248, 113, 113),
	discord = Color3.fromRGB(88, 101, 242),
	white = Color3.fromRGB(255, 255, 255),
}]=], [=[
local Theme = {
	-- charcoal + pink (classic look)
	bg = Color3.fromRGB(20, 20, 20),
	sidebar = Color3.fromRGB(24, 23, 23),
	panel = Color3.fromRGB(29, 28, 28),
	panelHi = Color3.fromRGB(38, 36, 36),
	panelAlt = Color3.fromRGB(42, 40, 40),
	tile = Color3.fromRGB(34, 32, 32),
	stroke = Color3.fromRGB(50, 46, 47),
	strokeHi = Color3.fromRGB(78, 71, 73),
	text = Color3.fromRGB(255, 248, 240),
	textDim = Color3.fromRGB(155, 146, 143),
	textMute = Color3.fromRGB(110, 103, 102),
	accent = Color3.fromRGB(194, 50, 107),
	accent2 = Color3.fromRGB(255, 112, 154), -- second gradient stop
	accentText = Color3.fromRGB(255, 255, 255),
	off = Color3.fromRGB(54, 50, 51),
	good = Color3.fromRGB(74, 222, 128),
	warn = Color3.fromRGB(250, 204, 21),
	bad = Color3.fromRGB(248, 113, 113),
	discord = Color3.fromRGB(88, 101, 242),
	white = Color3.fromRGB(255, 255, 255),
}]=] },
	{ [=[
local function list(parent, gap, horizontal)
	return mk("UIListLayout", {
		Padding = UDim.new(0, gap or 0),
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
	}, parent)
end
]=], [=[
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
]=] },
	{ [=[
local card = mk("Frame", { Name = "Section_" .. tostring(title), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, nil)]=], [=[
local card = mk("Frame", { Name = "Section_" .. tostring(title), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 44) }, nil)]=] },
	{ [=[
	local cardStroke = stroke(card, "stroke", 0)
	list(card, 0)
]=], [=[
	local cardStroke = stroke(card, "stroke", 0)
	local cardList = list(card, 0)
]=] },
	{ [=[
	local body = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }, card)
	pad(body, 10, 12, 12, 12)
	list(body, 6)
]=], [=[
	local body = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 1 }, card)
	pad(body, 10, 12, 12, 12)
	fitY(body, list(body, 6), 22, window)
	fitY(card, cardList, 0, window)
]=] },
	{ [=[
	local uiScale = mk("UIScale", { Scale = 1 }, main)
	window.Main = main
]=], [=[
	local uiScale = mk("UIScale", { Scale = 1 }, main)
	window._uiScale = uiScale
	window.Main = main
]=] },
	{ [=[
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 0 }, sidebar)
	pad(nav, 0, 8, 8, 8)
	list(nav, 2)
]=], [=[
		CanvasSize = UDim2.new(), ScrollBarThickness = 0 }, sidebar)
	pad(nav, 0, 8, 8, 8)
	local navList = list(nav, 2)
	local function fitNav()
		local s = uiScale.Scale
		if s < 0.01 then s = 1 end
		nav.CanvasSize = UDim2.fromOffset(0, math.ceil(navList.AbsoluteContentSize.Y / s) + 8)
	end
	navList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fitNav)
	fitNav()
]=] },
	{ [=[
		local twoCol = (main.Size.X.Offset - sideW()) >= 540
		tab.Right.Visible = twoCol
		tab.Left.Size = twoCol and UDim2.new(0.5, -5, 0, 0) or UDim2.new(1, 0, 0, 0)]=], [=[
		-- phones get one full-width column, like the classic layout
		local twoCol = (not window.Compact) and (main.Size.X.Offset - sideW()) >= 540
		tab.Right.Visible = twoCol
		local ly = tab.Left.Size.Y.Offset
		tab.Left.Size = twoCol and UDim2.new(0.5, -5, 0, ly) or UDim2.new(1, 0, 0, ly)]=] },
	{ [=[
			local h = s.Instance.AbsoluteSize.Y / math.max(window._scale, 0.01) + 10]=], [=[
			local h = s.Instance.Size.Y.Offset + 10]=] },
	{ [=[
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y }, pages)]=], [=[
			CanvasSize = UDim2.new(), ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y }, pages)]=] },
	{ [=[
		local cols = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, page)
		local cl = list(cols, 10, true)
		cl.VerticalAlignment = Enum.VerticalAlignment.Top
		tab.Left = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }, cols)
		tab.Right = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 }, cols)
		list(tab.Left, 10) list(tab.Right, 10)
]=], [=[
		local cols = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) }, page)
		local cl = list(cols, 10, true)
		cl.VerticalAlignment = Enum.VerticalAlignment.Top
		tab.Left = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), LayoutOrder = 1 }, cols)
		tab.Right = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), LayoutOrder = 2 }, cols)
		fitY(tab.Left, list(tab.Left, 10), 0, window)
		fitY(tab.Right, list(tab.Right, 10), 0, window)
		fitY(cols, cl, 0, window)
		local function fitPage() page.CanvasSize = UDim2.fromOffset(0, cols.Size.Y.Offset + 26) end
		cols:GetPropertyChangedSignal("Size"):Connect(fitPage)
		fitPage()
]=] },
}
local HUB_PATCH = {
	{ [=[
local REPO = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"]=], [=[
-- getgenv().ZentynalRepo lets a tester point the hub at a branch; normal users never set it
local REPO = (type(ENV.ZentynalRepo) == "string" and ENV.ZentynalRepo ~= "" and ENV.ZentynalRepo)
	or "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"]=] },
	{ [=[
-- Navy + cyan palette (matches the Script Universe look)
Hub.Theme = {
	bg = Color3.fromRGB(9, 13, 21),
	sidebar = Color3.fromRGB(11, 16, 26),
	panel = Color3.fromRGB(15, 21, 33),
	panelHi = Color3.fromRGB(21, 29, 45),
	panelAlt = Color3.fromRGB(25, 34, 52),
	tile = Color3.fromRGB(19, 27, 42),
	stroke = Color3.fromRGB(32, 44, 64),
	strokeHi = Color3.fromRGB(54, 72, 100),
	text = Color3.fromRGB(236, 243, 250),
	textDim = Color3.fromRGB(150, 166, 188),
	textMute = Color3.fromRGB(94, 110, 132),
	accent = Color3.fromRGB(34, 211, 238),
	accentText = Color3.fromRGB(5, 20, 28),
	off = Color3.fromRGB(30, 41, 60),
	good = Color3.fromRGB(52, 211, 153),
	warn = Color3.fromRGB(251, 191, 36),
	bad = Color3.fromRGB(248, 113, 113),
	discord = Color3.fromRGB(88, 101, 242),
	white = Color3.fromRGB(255, 255, 255),
}]=], [=[
-- Charcoal + pink palette (classic look)
Hub.Theme = {
	bg = Color3.fromRGB(20, 20, 20),
	sidebar = Color3.fromRGB(24, 23, 23),
	panel = Color3.fromRGB(29, 28, 28),
	panelHi = Color3.fromRGB(38, 36, 36),
	panelAlt = Color3.fromRGB(42, 40, 40),
	tile = Color3.fromRGB(34, 32, 32),
	stroke = Color3.fromRGB(50, 46, 47),
	strokeHi = Color3.fromRGB(78, 71, 73),
	text = Color3.fromRGB(255, 248, 240),
	textDim = Color3.fromRGB(155, 146, 143),
	textMute = Color3.fromRGB(110, 103, 102),
	accent = Color3.fromRGB(194, 50, 107),
	accent2 = Color3.fromRGB(255, 112, 154),
	accentText = Color3.fromRGB(255, 255, 255),
	off = Color3.fromRGB(54, 50, 51),
	good = Color3.fromRGB(52, 211, 153),
	warn = Color3.fromRGB(251, 191, 36),
	bad = Color3.fromRGB(248, 113, 113),
	discord = Color3.fromRGB(88, 101, 242),
	white = Color3.fromRGB(255, 255, 255),
}]=] },
	{ [=[
		lib.Presets.Zentynal = { accent = Hub.Theme.accent, accentText = Hub.Theme.accentText }]=], [=[
		-- full palette, so picking "Zentynal" after another preset restores everything
		local full = {}
		for k, v in pairs(Hub.Theme) do full[k] = v end
		lib.Presets.Zentynal = full]=] },
	{ [=[
Color3.fromRGB(196, 210, 232)]=], [=[
Color3.fromRGB(214, 206, 208)]=] },
}

local function applyPatch(src, list, name)
	src = src:gsub("\r\n", "\n")
	for i, p in ipairs(list) do
		local a, b = p[1], p[2]
		local s, e = src:find(a, 1, true)
		if not s then error(("[UI Test] %s changed on main, patch %d no longer fits. Ask for an updated test."):format(name, i)) end
		src = src:sub(1, s - 1) .. b .. src:sub(e + 1)
	end
	return src
end

local ENV = (type(getgenv) == "function" and getgenv()) or _G
for _, g in ipairs((gethui and gethui() or game:GetService("CoreGui")):GetChildren()) do
	if g.Name == "ZentynalWindow" then pcall(function() g:Destroy() end) end
end

local lib = assert(loadstring(applyPatch(get("ZentynalLib.lua"), LIB_PATCH, "ZentynalLib.lua"), "@ZentynalLib"))()
local Hub = assert(loadstring(applyPatch(get("ZentynalHub.lua"), HUB_PATCH, "ZentynalHub.lua"), "@ZentynalHub"))()
local window = Hub.Create({ Game = "UI Test", Supported = true, Size = UDim2.fromOffset(820, 560), ToggleKey = Enum.KeyCode.RightShift, Lib = lib })

window:AddGroup("UI Test")
for t = 1, 6 do
	local tab = window:AddTab("Test Tab " .. t, t % 2 == 0 and "Combat" or "Farm")
	for s = 1, 5 do
		local sec = tab:Section("Card " .. s, { Collapsed = (s == 5) })
		sec:Paragraph("Long text", string.rep("This line wraps to check that cards grow with their text. ", s))
		for i = 1, s + 1 do
			sec:Toggle({ Text = "Toggle " .. i, Default = i % 2 == 0, Callback = function() end })
		end
		sec:Slider({ Text = "Slider", Min = 0, Max = 100, Default = 50, Callback = function() end })
		sec:Dropdown({ Text = "Dropdown", Options = { "One", "Two", "Three" }, Default = "One", Callback = function() end })
		sec:Button({ Text = "Button", Callback = function() window:Notify({ Title = "Test", Content = "Button works", Duration = 3 }) end })
	end
end
Hub.AddSettings(window)
window:Notify({ Title = "UI Test", Content = "Check tabs and cards for overlap, collapse a card, then try Settings > UI Scale.", Duration = 6 })
