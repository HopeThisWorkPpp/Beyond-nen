--[[
	Zentynal UI  v4.1
	Flat neutral-dark hub UI: icon sidebar, two-column cards, checkboxes, dark dropdown fields,
	white sliders, banners with game art, rarity tables with icons, home dashboard, toasts. Mobile + PC.

	local UI = loadstring(game:HttpGet(URL))()
	UI.SetIcons({ combat = "rbxassetid://123" })           -- name icons once
	local win = UI.CreateWindow({ Title = "Zentynal", Subtitle = "Shinobi Origins" })
	win:BuildHome({ Plan = "Free", Discord = "https://discord.gg/..." })
	win:AddGroup("Farm")
	local tab = win:AddTab("Kaitun", UI.GameIcon("quest", "K"))  -- uses the game's own icon if found
	local sec = tab:Section("Priority", { Icon = "P", Side = "Left" })
	sec:Banner({ Title = "PRIORITY", Image = "rbxassetid://0" })
	sec:Checkbox({ Text = "Priority Farming", Default = false, Callback = function(v) end })
	sec:Dropdown({ Text = "1st Farm", Options = {"Rank Ups","Raids"}, Default = "Rank Ups", Callback = function(v) end })
	sec:Dropdown({ Text = "Spin For", Options = {...}, Multi = true, Default = {"A"}, Callback = function(list) end })
	sec:Slider({ Text = "Distance", Min = 0, Max = 20, Default = 8, Callback = function(v) end })
	sec:Button({ Text = "Go There Now", Callback = function() end })
	sec:Table({ Columns = {"Jutsu","Damage"}, Widths = {2,1}, Rows = { { { Text = "Fire Breath", Icon = UI.GameIcon("fire") }, "102" } } })
	sec:Stats({ {"Ryo", 119789}, {"Ping", function() return win:GetPing() end} }, 3)
	win:Notify({ Title = "Kaitun", Content = "Going to the area" })
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local Lib = { Version = "4.1.0", Flags = {}, Windows = {}, Icons = {} }

local T = {
	bg = Color3.fromRGB(13, 13, 14),
	card = Color3.fromRGB(21, 21, 22),
	field = Color3.fromRGB(28, 28, 29),
	fieldHi = Color3.fromRGB(36, 36, 38),
	chip = Color3.fromRGB(41, 41, 43),
	line = Color3.fromRGB(33, 33, 35),
	text = Color3.fromRGB(246, 246, 247),
	dim = Color3.fromRGB(168, 168, 172),
	mute = Color3.fromRGB(104, 104, 109),
	accent = Color3.fromRGB(240, 240, 242),
	accentText = Color3.fromRGB(16, 16, 17),
	good = Color3.fromRGB(94, 214, 120),
	warn = Color3.fromRGB(246, 178, 60),
	bad = Color3.fromRGB(240, 90, 90),
}
Lib.Theme = T

local F = {
	Reg = Enum.Font.BuilderSans,
	Med = Enum.Font.BuilderSansMedium,
	Bold = Enum.Font.BuilderSansBold,
	Banner = Enum.Font.Oswald,
}

-- ───────── helpers ─────────
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function round(p, r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, p) end
local function outline(p, c, t) return new("UIStroke", { Color = c or T.line, Transparency = t or 0, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p) end
local function pad(p, t, b, l, r)
	return new("UIPadding", { PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0), PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0) }, p)
end
local function vlist(p, gap)
	return new("UIListLayout", { Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Vertical }, p)
end
local function tw(o, props, t)
	local ok, tween = pcall(function() return TweenService:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props) end)
	if ok then tween:Play() end
end
local function txt(parent, o)
	return new("TextLabel", {
		BackgroundTransparency = 1, Text = o.Text or "", Font = o.Font or F.Reg, TextSize = o.Size or 13,
		TextColor3 = o.Color or T.text, TextXAlignment = o.AlignX or Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = o.Trunc and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None, TextWrapped = o.Wrap or false, RichText = o.Rich or false,
		Size = o.Dim or UDim2.new(1, 0, 0, 16), Position = o.Pos or UDim2.new(), AnchorPoint = o.Anchor or Vector2.zero,
		AutomaticSize = o.Auto or Enum.AutomaticSize.None, LayoutOrder = o.Order or 0, ZIndex = o.Z or 1,
	}, parent)
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function color(c)
	if typeof(c) == "Color3" then return c end
	if type(c) == "string" then
		if T[c] then return T[c] end
		local ok, v = pcall(Color3.fromHex, c)
		if ok then return v end
	end
	return T.text
end
local function fmt(n)
	if type(n) ~= "number" then return tostring(n) end
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then out = out:sub(2) end
	return out
end

-- chevron (two bars) and check mark drawn from frames, so no font/icon dependency
local function chevron(parent, c)
	local box = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5) }, parent)
	local a = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = c or T.dim, Size = UDim2.fromOffset(7, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -2.2, 0.5, 0.5), Rotation = 45 }, box)
	local b = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = c or T.dim, Size = UDim2.fromOffset(7, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 2.2, 0.5, 0.5), Rotation = -45 }, box)
	round(a, 1) round(b, 1)
	return box
end
local function checkmark(parent, c)
	local box = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }, parent)
	local a = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = c, Size = UDim2.fromOffset(5, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -2.5, 0.5, 1.5), Rotation = 45 }, box)
	local b = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = c, Size = UDim2.fromOffset(9, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 1.5, 0.5, 0), Rotation = -50 }, box)
	round(a, 1) round(b, 1)
	return box
end

-- ───────── game's own art ─────────
-- Lib.GameIcon("Fire Breath") scans the game's PlayerGui for an image whose name, or nearby text, matches, and returns its Image id.
local function guiRoots()
	local roots = {}
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then roots[#roots + 1] = pg end
	return roots
end
function Lib.GameIcons()
	local out = {}
	for _, root in ipairs(guiRoots()) do
		for _, d in ipairs(root:GetDescendants()) do
			if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" and not d:IsDescendantOf(Lib._ownGui or root) then
				out[#out + 1] = { Name = d.Name, Parent = d.Parent and d.Parent.Name or "", Image = d.Image, Object = d }
			end
		end
	end
	return out
end
function Lib.GameIcon(query, fallback)
	query = string.lower(tostring(query or ""))
	for _, it in ipairs(Lib.GameIcons()) do
		if string.find(string.lower(it.Name), query, 1, true) or string.find(string.lower(it.Parent), query, 1, true) then
			return it.Image
		end
	end
	return fallback
end
-- Lib.SetIcons({ combat = "rbxassetid://123", ... }) lets you name icons once and use the name everywhere
function Lib.SetIcons(map) for k, v in pairs(map or {}) do Lib.Icons[string.lower(k)] = v end end

-- icon: rbxassetid -> image; otherwise first letter on the chip
local function iconInto(chip, icon, c)
	if type(icon) == "string" and Lib.Icons[string.lower(icon)] then icon = Lib.Icons[string.lower(icon)] end
	if type(icon) == "number" then icon = "rbxassetid://" .. icon end
	if type(icon) == "string" and (icon:find("rbxasset") or icon:find("^%d+$")) then
		if icon:find("^%d+$") then icon = "rbxassetid://" .. icon end
		return new("ImageLabel", { BackgroundTransparency = 1, Image = icon, ImageColor3 = c or T.text, Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ScaleType = Enum.ScaleType.Fit }, chip)
	end
	local l = txt(chip, { Text = string.upper(string.sub(tostring(icon or "?"), 1, 2)), Font = F.Bold, Size = 12, Color = c or T.text, AlignX = Enum.TextXAlignment.Center, Dim = UDim2.fromScale(1, 1) })
	return l
end

local function parentGui(g)
	local ok = false
	if type(gethui) == "function" then ok = pcall(function() g.Parent = gethui() end) end
	if not ok or not g.Parent then ok = pcall(function() g.Parent = game:GetService("CoreGui") end) end
	if not ok or not g.Parent then g.Parent = LocalPlayer:WaitForChild("PlayerGui") end
end

-- drag helper: calls onMove(position) while the pointer is down
local function drag(start, onMove)
	local mc, ec
	mc = UIS.InputChanged:Connect(function(i) if isMove(i) then onMove(i.Position) end end)
	ec = UIS.InputEnded:Connect(function(i) if isPress(i) then mc:Disconnect() ec:Disconnect() end end)
	onMove(start)
end

-- ───────── section (card) ─────────
local function makeSection(win, tab, title, o)
	o = o or {}
	local card = new("Frame", { BackgroundColor3 = T.card, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, nil)
	round(card, 14)
	outline(card, T.line, 0.3)
	vlist(card, 0)

	local head = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), LayoutOrder = 0 }, card)
	local chip = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.chip, Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(12, 10) }, head)
	round(chip, 8)
	iconInto(chip, o.Icon or title, T.text)
	txt(head, { Text = tostring(title), Font = F.Bold, Size = 14, Pos = UDim2.fromOffset(52, 0), Dim = UDim2.new(1, -90, 1, 0), Trunc = true })
	local chev = chevron(head, T.dim)
	chev.Position = UDim2.new(1, -22, 0.5, 0)

	local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }, card)
	pad(body, 0, 14, 12, 12)
	vlist(body, 8)

	local collapsed = o.Collapsed == true
	local function apply(anim)
		body.Visible = not collapsed
		local r = collapsed and -90 or 0
		if anim then tw(chev, { Rotation = r }, 0.15) else chev.Rotation = r end
	end
	apply(false)
	head.MouseButton1Click:Connect(function() collapsed = not collapsed apply(true) end)

	local S = { Instance = card, Body = body, Title = tostring(title), Tab = tab, _items = {} }
	local order = 0
	local function nextOrder() order += 1 return order end
	local function track(text, root) table.insert(S._items, { text = string.lower(tostring(text or "")), root = root }) end
	local function row(h)
		return new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = nextOrder() }, body)
	end
	local function flag(name, ctrl) if name then Lib.Flags[name] = ctrl end end

	function S:SetCollapsed(v) collapsed = v and true or false apply(true) end

	function S:Filter(q)
		q = string.lower(q or "")
		local hit = q == "" or string.find(string.lower(self.Title), q, 1, true) ~= nil
		local any = hit
		for _, it in ipairs(self._items) do
			local show = hit or string.find(it.text, q, 1, true) ~= nil
			it.root.Visible = show
			if show then any = true end
		end
		card.Visible = any
		return any
	end

	function S:Label(text, c)
		local l = txt(body, { Text = tostring(text), Size = 12, Color = c and color(c) or T.dim, Wrap = true, Rich = true,
			Dim = UDim2.new(1, 0, 0, 0), Auto = Enum.AutomaticSize.Y, Order = nextOrder() })
		track(text, l)
		return { Instance = l, Set = function(_, t) l.Text = tostring(t) end }
	end

	function S:Divider()
		local r = row(1)
		new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.line, Size = UDim2.fromScale(1, 1) }, r)
		return r
	end

	function S:Banner(b)
		if type(b) == "string" then b = { Title = b } end
		b = b or {}
		local H = b.Height or 78
		local r = row(H)
		local base = b.Color and color(b.Color) or Color3.fromRGB(38, 31, 26)
		local f = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = base, Size = UDim2.fromScale(1, 1), ClipsDescendants = true }, r)
		round(f, 10)
		if b.Image then
			local img = b.Image
			if type(img) == "string" and Lib.Icons[string.lower(img)] then img = Lib.Icons[string.lower(img)] end
			if type(img) == "number" then img = "rbxassetid://" .. img end
			new("ImageLabel", { BackgroundTransparency = 1, Image = tostring(img), ScaleType = Enum.ScaleType.Crop, AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0.7, 1) }, f)
		end
		local shade = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = base, Size = UDim2.fromScale(1, 1) }, f)
		new("UIGradient", { Rotation = 0, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.05), NumberSequenceKeypoint.new(0.62, 0.8), NumberSequenceKeypoint.new(1, 1) }) }, shade)
		txt(f, { Text = string.upper(tostring(b.Title or "")), Font = F.Banner, Size = 22, Pos = UDim2.fromOffset(14, 0), Dim = UDim2.new(0.6, 0, 1, 0), Trunc = true })
		return { Instance = r }
	end

	function S:Checkbox(c)
		c = c or {}
		local r = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = nextOrder() }, body)
		track(c.Text, r)
		local box = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.field, Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0) }, r)
		round(box, 6)
		local st = outline(box, T.line, 0)
		local mark = checkmark(box, T.accentText)
		txt(r, { Text = tostring(c.Text or "Option"), Size = 13, Pos = UDim2.fromOffset(32, 0), Dim = UDim2.new(1, -34, 1, 0), Trunc = true })
		local on = c.Default == true
		local ctrl = {}
		local function render(anim)
			local t = anim and 0.12 or 0
			tw(box, { BackgroundColor3 = on and T.accent or T.field }, t)
			st.Transparency = on and 1 or 0
			mark.Visible = on
		end
		render(false)
		function ctrl.Get() return on end
		function ctrl.Set(self, v, silent)
			if type(self) ~= "table" then v, silent = self, v end
			on = v and true or false
			render(true)
			if not silent and c.Callback then task.spawn(c.Callback, on) end
		end
		r.MouseButton1Click:Connect(function() ctrl:Set(not on) end)
		flag(c.Flag, ctrl)
		return ctrl
	end
	S.Toggle = S.Checkbox

	function S:Button(c)
		c = c or {}
		local r = new("TextButton", { Text = tostring(c.Text or "Button"), Font = F.Med, TextSize = 13, TextColor3 = T.text, AutoButtonColor = false,
			BorderSizePixel = 0, BackgroundColor3 = T.field, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder() }, body)
		round(r, 8)
		track(c.Text, r)
		r.MouseEnter:Connect(function() tw(r, { BackgroundColor3 = T.fieldHi }, 0.1) end)
		r.MouseLeave:Connect(function() tw(r, { BackgroundColor3 = T.field }, 0.15) end)
		r.MouseButton1Click:Connect(function() if c.Callback then task.spawn(c.Callback) end end)
		return { Instance = r, SetText = function(_, t) r.Text = tostring(t) end }
	end

	function S:Slider(c)
		c = c or {}
		local min, max = c.Min or 0, c.Max or 100
		local step = c.Step or 1
		local value = math.clamp(c.Default or min, min, max)
		local r = row(40)
		track(c.Text, r)
		txt(r, { Text = tostring(c.Text or "Slider"), Size = 13, Dim = UDim2.new(0.7, 0, 0, 18) })
		local box = new("TextBox", { BackgroundColor3 = T.field, BorderSizePixel = 0, Font = F.Med, TextSize = 12, TextColor3 = T.dim, ClearTextOnFocus = false,
			Size = UDim2.fromOffset(52, 20), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -1), Text = "" }, r)
		round(box, 6)
		local bar = new("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = T.fieldHi, Size = UDim2.new(1, 0, 0, 5), Position = UDim2.fromOffset(0, 28) }, r)
		round(bar, 3)
		local fill = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.accent, Size = UDim2.fromScale(0, 1) }, bar)
		round(fill, 3)
		local knob = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.accent, Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5) }, bar)
		round(knob, 7)
		local ctrl = {}
		local function show()
			local p = (value - min) / math.max(max - min, 1e-9)
			fill.Size = UDim2.fromScale(p, 1)
			knob.Position = UDim2.new(p, 0, 0.5, 0)
			if not box:IsFocused() then box.Text = c.Format and string.format(c.Format, value) or tostring(value) end
		end
		local function setv(v, silent)
			v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
			if step < 1 then v = math.floor(v * 1000 + 0.5) / 1000 end
			local changed = v ~= value
			value = v
			show()
			if changed and not silent and c.Callback then task.spawn(c.Callback, value) end
		end
		show()
		local function fromPos(pos) setv(min + (max - min) * math.clamp((pos.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)) end
		bar.InputBegan:Connect(function(i) if isPress(i) then win._dragging = true drag(i.Position, fromPos) end end)
		UIS.InputEnded:Connect(function(i) if isPress(i) then win._dragging = false end end)
		box.FocusLost:Connect(function() local n = tonumber(box.Text) if n then setv(n) else show() end end)
		function ctrl.Get() return value end
		function ctrl.Set(self, v, silent) if type(self) ~= "table" then v, silent = self, v end setv(v, silent) end
		flag(c.Flag, ctrl)
		return ctrl
	end

	function S:Dropdown(c)
		c = c or {}
		local multi = c.Multi == true
		local options = c.Options or {}
		local sel = {}
		if multi then for _, v in ipairs(type(c.Default) == "table" and c.Default or {}) do sel[v] = true end
		else sel = c.Default or options[1] end
		local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, body)
		vlist(holder, 4)
		track(c.Text, holder)
		if c.Text then txt(holder, { Text = tostring(c.Text), Size = 13, Order = 1 }) end
		local field = new("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = T.field, Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 2 }, holder)
		round(field, 8)
		local valueLbl = txt(field, { Text = "", Size = 13, Pos = UDim2.fromOffset(10, 0), Dim = UDim2.new(1, -40, 1, 0), Trunc = true })
		local chev2 = chevron(field, T.dim)
		chev2.Position = UDim2.new(1, -18, 0.5, 0)
		local list = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.field, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 3 }, holder)
		round(list, 8)
		pad(list, 4, 4, 4, 4)
		vlist(list, 2)
		local open = false
		local ctrl = {}
		local buttons = {}
		local function current()
			if multi then
				local out = {}
				for _, o2 in ipairs(options) do if sel[o2] then out[#out + 1] = o2 end end
				return out
			end
			return sel
		end
		local function refresh()
			if multi then
				local cur = current()
				valueLbl.Text = #cur == 0 and "None" or table.concat(cur, ", ")
			else
				valueLbl.Text = tostring(sel == nil and "None" or sel)
			end
			for name, b in pairs(buttons) do
				local on = multi and sel[name] or (not multi and sel == name)
				b.TextColor3 = on and T.text or T.dim
				b.Font = on and F.Bold or F.Med
				b.BackgroundTransparency = on and 0 or 1
			end
		end
		local function fire() if c.Callback then task.spawn(c.Callback, current()) end end
		local function build()
			for _, ch in ipairs(list:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
			buttons = {}
			for i, name in ipairs(options) do
				local b = new("TextButton", { Text = "  " .. tostring(name), Font = F.Med, TextSize = 13, TextColor3 = T.dim, AutoButtonColor = false, TextXAlignment = Enum.TextXAlignment.Left,
					BackgroundColor3 = T.fieldHi, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = i }, list)
				round(b, 6)
				buttons[name] = b
				b.MouseButton1Click:Connect(function()
					if multi then sel[name] = not sel[name] or nil
					else sel = name open = false list.Visible = false tw(chev2, { Rotation = 0 }, 0.12) end
					refresh()
					fire()
				end)
			end
			refresh()
		end
		build()
		field.MouseButton1Click:Connect(function()
			open = not open
			list.Visible = open
			tw(chev2, { Rotation = open and 180 or 0 }, 0.12)
		end)
		function ctrl.Get() return current() end
		function ctrl.Set(self, v, silent)
			if type(self) ~= "table" then v, silent = self, v end
			if multi then sel = {} for _, x in ipairs(type(v) == "table" and v or { v }) do sel[x] = true end else sel = v end
			refresh()
			if not silent then fire() end
		end
		function ctrl.SetOptions(self, list2) if type(self) ~= "table" then list2 = self end options = list2 or {} build() end
		flag(c.Flag, ctrl)
		return ctrl
	end

	function S:TextBox(c)
		c = c or {}
		local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, body)
		vlist(holder, 4)
		track(c.Text, holder)
		if c.Text then txt(holder, { Text = tostring(c.Text), Size = 13, Order = 1 }) end
		local tb = new("TextBox", { BorderSizePixel = 0, BackgroundColor3 = T.field, Size = UDim2.new(1, 0, 0, 36), Font = F.Med, TextSize = 13, TextColor3 = T.text,
			PlaceholderText = c.Placeholder or "", PlaceholderColor3 = T.mute, Text = c.Default or "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 }, holder)
		round(tb, 8)
		pad(tb, 0, 0, 10, 10)
		tb.FocusLost:Connect(function() if c.Callback then task.spawn(c.Callback, tb.Text) end end)
		local ctrl = { Instance = tb }
		function ctrl.Get() return tb.Text end
		function ctrl.Set(self, v) if type(self) ~= "table" then v = self end tb.Text = tostring(v or "") end
		flag(c.Flag, ctrl)
		return ctrl
	end

	function S:Stats(tiles, cols)
		cols = cols or 3
		local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, body)
		new("UIGridLayout", { CellPadding = UDim2.fromOffset(6, 6), CellSize = UDim2.new(1 / cols, -6 * (cols - 1) / cols, 0, 52), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
		local refs = {}
		for i, t in ipairs(tiles or {}) do
			local tile = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.field, LayoutOrder = i }, holder)
			round(tile, 10)
			local v = txt(tile, { Text = "", Font = F.Bold, Size = 15, Pos = UDim2.fromOffset(10, 8), Dim = UDim2.new(1, -14, 0, 20), Trunc = true })
			txt(tile, { Text = tostring(t[1]), Size = 11, Color = T.mute, Pos = UDim2.fromOffset(10, 29), Dim = UDim2.new(1, -14, 0, 14), Trunc = true })
			refs[i] = { lbl = v, src = t[2] }
		end
		local function refresh()
			for _, ref in ipairs(refs) do
				local val = ref.src
				if type(val) == "function" then local ok, res = pcall(val) val = ok and res or "-" end
				ref.lbl.Text = fmt(val == nil and "-" or val)
			end
		end
		refresh()
		table.insert(win._tickers, refresh)
		local names = {}
		for _, t in ipairs(tiles or {}) do names[#names + 1] = tostring(t[1]) end
		track(table.concat(names, " "), holder)
		return { Instance = holder, Set = function(_, i, v) if refs[i] then refs[i].src = v refresh() end end }
	end

	function S:Progress(c)
		c = c or {}
		local min, max = c.Min or 0, c.Max or 1
		local src = c.Value or 0
		local r = row(34)
		track(c.Text, r)
		txt(r, { Text = tostring(c.Text or "Progress"), Size = 13, Dim = UDim2.new(0.6, 0, 0, 16) })
		local val = txt(r, { Text = "", Font = F.Med, Size = 12, Color = T.dim, AlignX = Enum.TextXAlignment.Right, Pos = UDim2.fromScale(0.6, 0), Dim = UDim2.new(0.4, 0, 0, 16) })
		local bar = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.fieldHi, Size = UDim2.new(1, 0, 0, 5), Position = UDim2.fromOffset(0, 24) }, r)
		round(bar, 3)
		local fill = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.accent, Size = UDim2.fromScale(0, 1) }, bar)
		round(fill, 3)
		local function refresh()
			local v = src
			if type(v) == "function" then local ok, res = pcall(v) v = ok and tonumber(res) or 0 end
			v = tonumber(v) or 0
			local p = math.clamp((v - min) / math.max(max - min, 1e-9), 0, 1)
			tw(fill, { Size = UDim2.fromScale(p, 1) }, 0.2)
			val.Text = c.Format and string.format(c.Format, v, max) or (math.floor(p * 100 + 0.5) .. "%")
		end
		refresh()
		if type(src) == "function" then table.insert(win._tickers, refresh) end
		return { Instance = r, Set = function(_, v) src = v refresh() end }
	end

	-- Table: Columns, Widths, Rows. A cell is "text" or { "text", colorHexOrKey, icon } or { Text=, Color=, Icon= }
	function S:Table(c)
		c = c or {}
		local cols = c.Columns or {}
		local widths, total = {}, 0
		for i = 1, #cols do widths[i] = (c.Widths and c.Widths[i]) or 1 total += widths[i] end
		local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() }, body)
		vlist(holder, 2)
		track(table.concat(cols, " "), holder)
		local function place(parent, cells, header)
			local x = 0
			for i = 1, #cols do
				local w = widths[i] / total
				local cell = cells[i]
				local text, col, icon = cell, nil, nil
				if type(cell) == "table" then
					if cell.Text ~= nil or cell.Icon ~= nil then text, col, icon = cell.Text, cell.Color, cell.Icon else text, col, icon = cell[1], cell[2], cell[3] end
				end
				local inset = i == 1 and 8 or 4
				if icon and not header then
					if type(icon) == "string" and Lib.Icons[string.lower(icon)] then icon = Lib.Icons[string.lower(icon)] end
					if type(icon) == "number" then icon = "rbxassetid://" .. icon end
					new("ImageLabel", { BackgroundTransparency = 1, Image = tostring(icon), ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(18, 18),
						AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(x, inset, 0.5, 0) }, parent)
					inset = inset + 24
				end
				txt(parent, { Text = header and string.upper(tostring(text)) or tostring(text == nil and "" or text), Font = header and F.Bold or F.Med, Size = header and 10 or 13,
					Color = header and T.mute or (col and color(col) or T.text), Trunc = true, Pos = UDim2.new(x, inset, 0, 0), Dim = UDim2.new(w, -(inset + 4), 1, 0),
					AlignX = (header and i > 1 and #cols > 2 and i == #cols) and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left })
				x = x + w
			end
		end
		local hd = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0 }, holder)
		place(hd, cols, true)
		local rowsF = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }, holder)
		vlist(rowsF, 2)
		local data = c.Rows or {}
		local function render()
			for _, ch in ipairs(rowsF:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
			for i, cells in ipairs(data) do
				local rf = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.field, BackgroundTransparency = (i % 2 == 0) and 0.4 or 0.75, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = i }, rowsF)
				round(rf, 6)
				place(rf, cells, false)
			end
		end
		render()
		return {
			Instance = holder,
			SetRows = function(_, r) data = r or {} render() end,
			AddRow = function(_, r) table.insert(data, r) render() end,
			Clear = function() data = {} render() end,
		}
	end

	return S
end

-- ───────── window ─────────
function Lib.CreateWindow(o)
	o = o or {}
	local win = { Tabs = {}, _tickers = {}, _groups = {}, _order = 0, _open = true, ToggleKey = o.ToggleKey or Enum.KeyCode.RightShift, _started = os.clock() }
	local W, H = 680, 450

	local gui = new("ScreenGui", { Name = "ZentynalUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999 }, nil)
	parentGui(gui)
	win.Gui = gui
	Lib._ownGui = gui

	local main = new("Frame", { Name = "Main", BorderSizePixel = 0, BackgroundColor3 = T.bg, Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ClipsDescendants = true }, gui)
	round(main, 16)
	outline(main, T.line, 0)
	local scale = new("UIScale", { Scale = 1 }, main)
	local function fitScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		scale.Scale = math.clamp(math.min((vp.X - 24) / W, (vp.Y - 24) / H), 0.55, 1.15) * (win._userScale or 1)
	end
	fitScale()
	if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale) end

	-- top bar
	local top = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, main)
	local logo = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.chip, Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(12, 8) }, top)
	round(logo, 8)
	iconInto(logo, string.sub(tostring(o.Title or "Z"), 1, 1), T.text)
	txt(top, { Text = tostring(o.Title or "Zentynal"), Font = F.Bold, Size = 14, Pos = UDim2.fromOffset(48, 6), Dim = UDim2.new(0, 160, 0, 16), Trunc = true })
	txt(top, { Text = tostring(o.Subtitle or ""), Size = 11, Color = T.mute, Pos = UDim2.fromOffset(48, 22), Dim = UDim2.new(0, 160, 0, 14), Trunc = true })
	local crumb = txt(top, { Text = "", Font = F.Med, Size = 12, Color = T.dim, AlignX = Enum.TextXAlignment.Center, Pos = UDim2.fromScale(0.5, 0), Anchor = Vector2.new(0.5, 0), Dim = UDim2.new(0, 220, 1, 0), Trunc = true })
	local live = txt(top, { Text = "", Font = F.Med, Size = 11, Color = T.mute, AlignX = Enum.TextXAlignment.Center, Pos = UDim2.new(0.5, 150, 0, 0), Anchor = Vector2.new(0.5, 0), Dim = UDim2.fromOffset(150, 44) })

	local function topBtn(xOff, label, cb)
		local b = new("TextButton", { Text = label, Font = F.Bold, TextSize = 14, TextColor3 = T.dim, AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = T.field,
			Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, xOff, 0, 9) }, top)
		round(b, 8)
		b.MouseEnter:Connect(function() tw(b, { BackgroundColor3 = T.fieldHi }, 0.1) end)
		b.MouseLeave:Connect(function() tw(b, { BackgroundColor3 = T.field }, 0.15) end)
		b.MouseButton1Click:Connect(cb)
		return b
	end
	topBtn(-10, "x", function() win:SetOpen(false) end)
	local search = new("TextBox", { BorderSizePixel = 0, BackgroundColor3 = T.field, Font = F.Med, TextSize = 12, TextColor3 = T.text, PlaceholderText = "search", PlaceholderColor3 = T.mute,
		ClearTextOnFocus = false, Text = "", Size = UDim2.fromOffset(120, 26), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -44, 0, 9), TextXAlignment = Enum.TextXAlignment.Left }, top)
	round(search, 8)
	pad(search, 0, 0, 10, 8)

	-- dragging by the top bar
	top.InputBegan:Connect(function(i)
		if isPress(i) then
			local start, origin = i.Position, main.Position
			local mc, ec
			mc = UIS.InputChanged:Connect(function(m)
				if isMove(m) then
					local d = m.Position - start
					main.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
				end
			end)
			ec = UIS.InputEnded:Connect(function(e) if isPress(e) then mc:Disconnect() ec:Disconnect() end end)
		end
	end)

	-- sidebar (icon only)
	local side = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(0, 52, 1, -100), Position = UDim2.fromOffset(4, 48), ScrollBarThickness = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, main)
	pad(side, 2, 8, 6, 6)
	vlist(side, 4)

	local me = new("ImageLabel", { BorderSizePixel = 0, BackgroundColor3 = T.field, Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 13, 1, -12), Image = "" }, main)
	round(me, 17)
	task.spawn(function()
		local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
		if ok and me.Parent then me.Image = img end
	end)
	local content = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -66, 1, -52), Position = UDim2.fromOffset(60, 48), ClipsDescendants = true }, main)

	-- floating open button
	local fab = new("TextButton", { Text = string.upper(string.sub(tostring(o.Title or "Z"), 1, 1)), Font = F.Bold, TextSize = 18, TextColor3 = T.text, AutoButtonColor = false, Visible = false,
		BorderSizePixel = 0, BackgroundColor3 = T.card, Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 14, 0.5, -22) }, gui)
	round(fab, 22)
	outline(fab, T.line, 0)
	fab.MouseButton1Click:Connect(function() win:SetOpen(true) end)

	function win:SetOpen(v)
		self._open = v and true or false
		main.Visible = self._open
		fab.Visible = not self._open
	end
	function win:Toggle() self:SetOpen(not self._open) end
	function win:SetScale(m) self._userScale = m fitScale() end
	function win:Destroy() pcall(function() gui:Destroy() end) end

	local keyConn = UIS.InputBegan:Connect(function(i, gp)
		if not gp and i.KeyCode == win.ToggleKey then win:Toggle() end
	end)
	gui.Destroying:Connect(function() keyConn:Disconnect() end)

	-- tabs
	function win:AddGroup(name)
		self._group = tostring(name)
		if not self._groups[self._group] then
			self._groups[self._group] = true
			self._order += 1
			local sep = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.line, Size = UDim2.new(1, -10, 0, 1), LayoutOrder = self._order }, side)
			sep.Position = UDim2.fromOffset(5, 0)
		end
		return self._group
	end

	function win:SelectTab(tab)
		for _, t in ipairs(self.Tabs) do
			local on = t == tab
			t.Page.Visible = on
			tw(t.Chip, { BackgroundColor3 = on and T.accent or T.field }, 0.12)
			local c2 = on and T.accentText or T.dim
			if t._iconLbl:IsA("ImageLabel") then t._iconLbl.ImageColor3 = c2 else t._iconLbl.TextColor3 = c2 end
			if t.Tint then t._iconLbl.ImageColor3 = Color3.new(1, 1, 1) end
		end
		self.Current = tab
		crumb.Text = (tab.Group or "Main") .. "  /  " .. tab.Name
		self:_filter(search.Text)
	end

	function win:_filter(q)
		local tab = self.Current
		if not tab then return end
		for _, s in ipairs(tab.Sections) do s:Filter(q) end
	end
	search:GetPropertyChangedSignal("Text"):Connect(function() win:_filter(search.Text) end)

	function win:AddTab(name, icon, o2)
		o2 = o2 or {}
		local tab = { Name = tostring(name), Group = self._group or "Main", Sections = {} }
		self._order += 1
		local b = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(38, 38), LayoutOrder = self._order }, side)
		local chip = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.field, Size = UDim2.fromScale(1, 1) }, b)
		round(chip, 10)
		tab.Chip = chip
		local lbl = iconInto(chip, icon or name, T.dim)
		tab._iconLbl = lbl
		tab.Tint = o2.FullColor == true
		b.MouseEnter:Connect(function() if win.Current ~= tab then tw(chip, { BackgroundColor3 = T.fieldHi }, 0.1) end end)
		b.MouseLeave:Connect(function() if win.Current ~= tab then tw(chip, { BackgroundColor3 = T.field }, 0.15) end end)
		b.MouseButton1Click:Connect(function() win:SelectTab(tab) end)
		if o2.Badge then
			local bd = new("TextLabel", { Text = tostring(o2.Badge), Font = F.Bold, TextSize = 9, TextColor3 = T.accentText, BackgroundColor3 = T.bad, BorderSizePixel = 0,
				Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 2, 0, -2), ZIndex = 3 }, b)
			round(bd, 7)
		end

		local page = new("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3, ScrollBarImageColor3 = T.chip, Visible = false, ScrollingDirection = Enum.ScrollingDirection.Y }, content)
		pad(page, 0, 12, 0, 6)
		local cols = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, page)
		local left = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, cols)
		local right = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(0.5, 5, 0, 0) }, cols)
		vlist(left, 10) vlist(right, 10)
		tab.Page, tab.Left, tab.Right = page, left, right

		function tab:Section(title, so)
			if type(so) == "string" then so = { Side = so } end
			so = so or {}
			local s = makeSection(win, tab, title, so)
			local target
			if so.Side == "Right" then target = right
			elseif so.Side == "Left" then target = left
			else target = (left.AbsoluteSize.Y <= right.AbsoluteSize.Y) and left or right end
			s.Instance.Parent = target
			table.insert(self.Sections, s)
			return s
		end
		tab.AddSection = tab.Section
		function tab:Select() win:SelectTab(self) end

		table.insert(self.Tabs, tab)
		if #self.Tabs == 1 then self:SelectTab(tab) end
		return tab
	end

	-- toasts (top-left under bar, like the reference "Kaitun / Going to the area" pill)
	local toasts = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(250, 400), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14), ZIndex = 50 }, gui)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom }, toasts)
	function win:Notify(n)
		n = n or {}
		local t = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.card, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 51 }, toasts)
		round(t, 12)
		local st = outline(t, T.line, 1)
		pad(t, 10, 10, 14, 14)
		vlist(t, 2)
		local a = txt(t, { Text = tostring(n.Title or "Zentynal"), Font = F.Bold, Size = 13, Order = 1, Z = 52 })
		local b = txt(t, { Text = tostring(n.Content or ""), Size = 12, Color = T.dim, Order = 2, Wrap = true, Dim = UDim2.new(1, 0, 0, 0), Auto = Enum.AutomaticSize.Y, Z = 52 })
		a.TextTransparency, b.TextTransparency = 1, 1
		tw(t, { BackgroundTransparency = 0 }, 0.2) tw(st, { Transparency = 0 }, 0.2) tw(a, { TextTransparency = 0 }, 0.2) tw(b, { TextTransparency = 0 }, 0.2)
		task.delay(n.Duration or 4, function()
			if not t.Parent then return end
			tw(t, { BackgroundTransparency = 1 }, 0.25) tw(st, { Transparency = 1 }, 0.25) tw(a, { TextTransparency = 1 }, 0.25) tw(b, { TextTransparency = 1 }, 0.25)
			task.wait(0.3)
			t:Destroy()
		end)
	end

	-- live stats
	function win:GetFPS() return self._fps or 0 end
	function win:GetPing()
		local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		return ok and math.floor(v) or 0
	end
	function win:GetSession() return math.floor(os.clock() - self._started) end
	local frames, last = 0, os.clock()
	local hb = RunService.Heartbeat:Connect(function()
		frames += 1
		local now = os.clock()
		if now - last >= 1 then
			win._fps = math.floor(frames / (now - last))
			frames, last = 0, now
			live.Text = tostring(o.Title or "Zentynal") .. "  ·  " .. win:GetPing() .. " ms"
			for _, fn in ipairs(win._tickers) do pcall(fn) end
		end
	end)
	gui.Destroying:Connect(function() hb:Disconnect() end)

	-- Home dashboard (Welcome, Status, Quick actions)
	function win:BuildHome(h)
		h = h or {}
		self:AddGroup("Main")
		local tab = self:AddTab("Home", "H")
		local w = tab:Section("Welcome", { Icon = "W", Side = "Left" })
		local r = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), LayoutOrder = 1 }, w.Body)
		local av = new("ImageLabel", { BorderSizePixel = 0, BackgroundColor3 = T.field, Size = UDim2.fromOffset(60, 60), Image = "" }, r)
		round(av, 30)
		task.spawn(function()
			local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
			if ok and av.Parent then av.Image = img end
		end)
		txt(r, { Text = "Welcome back", Font = F.Bold, Size = 16, Pos = UDim2.fromOffset(72, 6), Dim = UDim2.new(1, -72, 0, 20) })
		txt(r, { Text = LocalPlayer.DisplayName, Font = F.Med, Size = 13, Pos = UDim2.fromOffset(72, 26), Dim = UDim2.new(1, -72, 0, 16), Trunc = true })
		txt(r, { Text = "Plan: <font color=\"#f6f6f7\">" .. tostring(h.Plan or "Free") .. "</font>", Rich = true, Size = 12, Color = T.mute, Pos = UDim2.fromOffset(72, 44), Dim = UDim2.new(1, -72, 0, 16) })

		if h.Stats then
			local st = tab:Section("Stats", { Icon = "S", Side = "Left" })
			st:Stats(h.Stats, 3)
		end

		local q = tab:Section("Quick actions", { Icon = "Q", Side = "Left" })
		if h.Banner then q:Banner({ Title = h.BannerTitle or "HOME", Image = h.Banner }) end
		if h.Discord then q:Button({ Text = "Copy Discord", Callback = function() if setclipboard then setclipboard(h.Discord) end self:Notify({ Title = "Discord", Content = "Invite copied" }) end }) end
		if h.Website then q:Button({ Text = "Copy Website", Callback = function() if setclipboard then setclipboard(h.Website) end self:Notify({ Title = "Website", Content = "Link copied" }) end }) end
		for _, a in ipairs(h.Actions or {}) do q:Button(a) end

		local s = tab:Section("Status", { Icon = "St", Side = "Right" })
		s:Stats({
			{ "session", function() local t = self:GetSession() return string.format("%dm %02ds", math.floor(t / 60), t % 60) end },
			{ "fps", function() return self:GetFPS() end },
			{ "ping", function() return self:GetPing() .. " ms" end },
			{ "players", function() return #Players:GetPlayers() .. " / " .. Players.MaxPlayers end },
		}, 2)
		local fav = tab:Section("Info", { Icon = "I", Side = "Right" })
		fav:Label("Game: " .. tostring(h.Game or o.Subtitle or "-"))
		fav:Label("Press " .. tostring(win.ToggleKey.Name) .. " to hide or show this window.")
		return tab
	end

	-- Settings (always last)
	function win:BuildSettings()
		self:AddGroup("Other")
		local tab = self:AddTab("Settings", "Se")
		local s = tab:Section("Window", { Icon = "W", Side = "Left" })
		s:Slider({ Text = "UI Scale", Min = 60, Max = 130, Default = 100, Format = "%d%%", Callback = function(v) win:SetScale(v / 100) end })
		s:Button({ Text = "Hide UI", Callback = function() win:SetOpen(false) end })
		s:Button({ Text = "Destroy UI", Callback = function() win:Destroy() end })
		return tab, s
	end

	table.insert(Lib.Windows, win)
	return win
end

function Lib.DestroyAll() for _, w in ipairs(Lib.Windows) do pcall(function() w:Destroy() end) end Lib.Windows = {} end

return Lib
