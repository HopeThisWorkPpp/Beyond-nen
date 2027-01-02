--[[
	Zentynal Loader UI  v4 (test build)
	Flat dark, sharp accent. Left: logo + loading bar + key box. Right: scrollable game list.

	local ui = LoaderUI.Open({ Title = "Zentynal", Subtitle = "Script Hub", Discord = "...", GetKeyUrl = "...", Accent = Color3.fromRGB(...), Logo = "rbxassetid://..." })
	ui:Status("Loading...", 0.3)          -- loading bar (0..1)
	ui:SetGames(gamesArray)               -- current game is pinned first
	local ok, key = ui:AskKey({ Validate = fn(key) -> ok, msg, SaveFile = "Zentynal/key.txt" })
	ui:Message("Title", "Body", "warn")   -- replaces the key box with a message
	ui:Close()
	LoaderUI.Notify({ Title = "", Content = "", Duration = 4, Kind = "good" })
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local M = {}

local C = {
	bg = Color3.fromRGB(12, 12, 14),
	panel = Color3.fromRGB(18, 18, 21),
	panel2 = Color3.fromRGB(26, 26, 30),
	panel3 = Color3.fromRGB(34, 34, 40),
	stroke = Color3.fromRGB(38, 38, 45),
	strokeHi = Color3.fromRGB(70, 70, 82),
	text = Color3.fromRGB(238, 238, 243),
	dim = Color3.fromRGB(150, 150, 162),
	mute = Color3.fromRGB(96, 96, 108),
	accent = Color3.fromRGB(124, 108, 255),
	good = Color3.fromRGB(74, 222, 128),
	warn = Color3.fromRGB(250, 204, 21),
	bad = Color3.fromRGB(248, 113, 113),
	gold = Color3.fromRGB(245, 185, 60),
	discord = Color3.fromRGB(88, 101, 242),
}

local function isFn(x) return type(x) == "function" end

local function mk(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props or {}) do i[k] = v end
	if parent then i.Parent = parent end
	return i
end

local function tween(o, props, t, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function corner(p, r) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, p) end
local function stroke(p, color, th) return mk("UIStroke", { Color = color, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p) end
local function pad(p, t, b, l, r)
	return mk("UIPadding", { PaddingTop = UDim.new(0, t), PaddingBottom = UDim.new(0, b), PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r) }, p)
end

local function text(parent, o)
	return mk("TextLabel", {
		BackgroundTransparency = 1, BorderSizePixel = 0,
		Font = o.Font or Enum.Font.Gotham, TextSize = o.Size or 12, TextColor3 = o.Color or C.text, Text = o.Text or "",
		TextXAlignment = o.AlignX or Enum.TextXAlignment.Left, TextYAlignment = o.AlignY or Enum.TextYAlignment.Center,
		TextWrapped = o.Wrapped or false, TextTruncate = o.Truncate and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None,
		Position = o.Pos or UDim2.new(), Size = o.Sz or UDim2.new(1, 0, 0, 16), AnchorPoint = o.Anchor or Vector2.new(0, 0),
		AutomaticSize = o.Auto or Enum.AutomaticSize.None, LayoutOrder = o.Order or 0, ZIndex = o.Z or 1,
	}, parent)
end

local function parentGui(g)
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(g) end end)
	local ok = false
	if isFn(gethui) then ok = pcall(function() g.Parent = gethui() end) end
	if not ok or not g.Parent then ok = pcall(function() g.Parent = CoreGui end) end
	if not ok or not g.Parent then g.Parent = LocalPlayer:WaitForChild("PlayerGui") end
end

local function killOld(name)
	pcall(function()
		for _, p in ipairs({ (isFn(gethui) and gethui()) or nil, CoreGui, LocalPlayer:FindFirstChildOfClass("PlayerGui") }) do
			if p then local g = p:FindFirstChild(name) if g then g:Destroy() end end
		end
	end)
end

local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function copy(s) if isFn(setclipboard) then pcall(setclipboard, s) end end

-- Vector "Z" mark, no image asset needed. Pass asset to use your own logo image instead.
local function logoMark(parent, size, accent, asset)
	local tile = mk("Frame", { Size = UDim2.fromOffset(size, size), BackgroundColor3 = accent, BorderSizePixel = 0 }, parent)
	corner(tile, math.floor(size * 0.22))
	if asset then
		mk("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = asset, ScaleType = Enum.ScaleType.Fit }, tile)
		return tile
	end
	local dark = Color3.fromRGB(12, 12, 14)
	local t = math.max(2, math.floor(size * 0.12))
	local w = size * 0.5
	local y1, y2 = size * 0.3, size * 0.7
	local function bar(len, x, y, rot)
		return mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(len, t),
			BackgroundColor3 = dark, BorderSizePixel = 0, Rotation = rot or 0 }, tile)
	end
	bar(w, size / 2, y1)
	bar(w, size / 2, y2)
	local dy = y2 - y1
	bar(math.sqrt(w * w + dy * dy), size / 2, size / 2, -math.deg(math.atan(dy / w)))
	return tile
end

local function matchesGame(g)
	if tonumber(g.place_id) == game.PlaceId then return true end
	if g.universe_id and tonumber(g.universe_id) == game.GameId then return true end
	if type(g.place_ids) == "table" then
		for _, pid in ipairs(g.place_ids) do if tonumber(pid) == game.PlaceId then return true end end
	end
	return false
end

local W, H = 640, 380
local LEFT = 250

function M.Open(o)
	o = o or {}
	killOld("ZentynalLoader")
	local P = setmetatable({ accent = o.Accent or C.accent }, { __index = C })
	local conns = {}
	local function track(c) conns[#conns + 1] = c return c end

	local screen = mk("ScreenGui", { Name = "ZentynalLoader", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10000 })
	parentGui(screen)
	local shade = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, screen)
	tween(shade, { BackgroundTransparency = 0.5 }, 0.35)

	local root = mk("CanvasGroup", { BorderSizePixel = 0, BackgroundColor3 = P.bg, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(W, H), GroupTransparency = 1 }, screen)
	corner(root, 10)
	stroke(root, P.stroke, 1)
	local vs = viewport()
	local fit = math.clamp(math.min((vs.X - 20) / W, (vs.Y - 20) / H), 0.5, 1)
	local sc = mk("UIScale", { Scale = fit * 0.94 }, root)
	tween(root, { GroupTransparency = 0 }, 0.3)
	tween(sc, { Scale = fit }, 0.4, Enum.EasingStyle.Quint)

	---------------------------------------------------------------- left panel
	local left = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel, Size = UDim2.fromOffset(LEFT, H) }, root)
	mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.stroke, Position = UDim2.fromOffset(LEFT, 0), Size = UDim2.fromOffset(1, H) }, root)

	local head = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(LEFT, 72) }, left)
	local mark = logoMark(head, 34, P.accent, o.Logo)
	mark.Position = UDim2.fromOffset(20, 20)
	local ms = mk("UIScale", { Scale = 0.4 }, mark)
	tween(ms, { Scale = 1 }, 0.55, Enum.EasingStyle.Back)
	text(head, { Text = string.upper(tostring(o.Title or "Zentynal")), Font = Enum.Font.GothamBlack, Size = 15, Pos = UDim2.fromOffset(64, 20), Sz = UDim2.fromOffset(170, 18) })
	text(head, { Text = tostring(o.Subtitle or "Script Hub"), Size = 11, Color = P.dim, Pos = UDim2.fromOffset(64, 38), Sz = UDim2.fromOffset(170, 14) })

	-- drag from the header
	do
		local dragging, start, startPos
		track(head.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging, start, startPos = true, i.Position, root.Position
				i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
			end
		end))
		track(UserInputService.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - start
				root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end))
	end

	-- loading block
	local statusLbl = text(left, { Text = "Starting...", Size = 11, Color = P.dim, Pos = UDim2.fromOffset(20, 80), Sz = UDim2.fromOffset(170, 14), Truncate = true })
	local pctLbl = text(left, { Text = "0%", Font = Enum.Font.GothamBold, Size = 11, Color = P.text, Pos = UDim2.fromOffset(190, 80), Sz = UDim2.fromOffset(40, 14), AlignX = Enum.TextXAlignment.Right })
	local bar = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel3, Position = UDim2.fromOffset(20, 100), Size = UDim2.fromOffset(210, 3), ClipsDescendants = true }, left)
	corner(bar, 2)
	local fill = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.accent, Size = UDim2.fromScale(0, 1) }, bar)
	corner(fill, 2)
	local shimmer = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.5, Size = UDim2.fromOffset(50, 3), Position = UDim2.fromOffset(-50, 0) }, bar)
	mk("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, shimmer)

	local progress = 0
	local loading = true
	task.spawn(function()
		while screen.Parent do
			if loading then
				shimmer.Position = UDim2.fromOffset(-50, 0)
				tween(shimmer, { Position = UDim2.fromOffset(210, 0) }, 0.9, Enum.EasingStyle.Sine)
				task.wait(1.1)
			else
				shimmer.Visible = false
				break
			end
		end
	end)

	-- key box
	local keyBox = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 128), Size = UDim2.fromOffset(210, 200) }, left)
	text(keyBox, { Text = "LICENSE KEY", Font = Enum.Font.GothamBold, Size = 10, Color = P.mute, Sz = UDim2.fromOffset(210, 12) })
	local input = mk("TextBox", { BorderSizePixel = 0, BackgroundColor3 = P.panel2, Position = UDim2.fromOffset(0, 18), Size = UDim2.fromOffset(210, 34),
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = P.text, PlaceholderColor3 = P.mute, Text = "", PlaceholderText = "Loading...",
		ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextEditable = false, ClipsDescendants = true }, keyBox)
	corner(input, 6)
	pad(input, 0, 0, 10, 10)
	local ist = stroke(input, P.stroke, 1)
	track(input.Focused:Connect(function() tween(ist, { Color = P.accent }, 0.12) end))
	track(input.FocusLost:Connect(function() tween(ist, { Color = P.stroke }, 0.15) end))

	local function button(parent, label, pos, size, bg, fg)
		local b = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = bg, Position = pos, Size = size, Text = "",
			Font = Enum.Font.GothamBold }, parent)
		corner(b, 6)
		local l = text(b, { Text = label, Font = Enum.Font.GothamBold, Size = 12, Color = fg or P.text, Sz = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center })
		local base = bg
		track(b.MouseEnter:Connect(function() tween(b, { BackgroundColor3 = base:Lerp(Color3.new(1, 1, 1), 0.1) }, 0.1) end))
		track(b.MouseLeave:Connect(function() tween(b, { BackgroundColor3 = base }, 0.15) end))
		return b, l
	end

	local verifyBtn, verifyLbl = button(keyBox, "Verify Key", UDim2.fromOffset(0, 62), UDim2.fromOffset(210, 34), P.accent, Color3.fromRGB(12, 12, 14))
	verifyBtn.Active = false
	verifyLbl.TextTransparency = 0.5
	local hasGetKey = o.GetKeyUrl ~= nil
	local getBtn = button(keyBox, "Get Key", UDim2.fromOffset(0, 104), UDim2.fromOffset(hasGetKey and 101 or 0, 30), P.panel2)
	getBtn.Visible = hasGetKey
	local dcBtn = button(keyBox, "Discord", UDim2.fromOffset(hasGetKey and 109 or 0, 104), UDim2.fromOffset(hasGetKey and 101 or 210, 30), P.panel2)
	local keyStatus = text(keyBox, { Text = "", Size = 11, Color = P.mute, Pos = UDim2.fromOffset(0, 146), Sz = UDim2.fromOffset(210, 0), Wrapped = true, Auto = Enum.AutomaticSize.Y, AlignY = Enum.TextYAlignment.Top })

	local function setStatus(t, color) keyStatus.Text = t keyStatus.TextColor3 = color or P.mute end
	track(getBtn.MouseButton1Click:Connect(function()
		local url = o.GetKeyUrl
		if isFn(url) then local ok, r = pcall(url) url = ok and r or nil end
		if url then copy(url) setStatus("Key link copied. Paste it in your browser.", P.good) else setStatus("Key link not set up yet.", P.warn) end
	end))
	track(dcBtn.MouseButton1Click:Connect(function()
		if o.Discord then copy(o.Discord) setStatus("Discord invite copied.", P.good) end
	end))

	-- message box (replaces the key box)
	local msgBox = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(20, 128), Size = UDim2.fromOffset(210, 200), Visible = false }, left)
	local msgBar = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.warn, Size = UDim2.fromOffset(3, 70) }, msgBox)
	corner(msgBar, 2)
	local msgTitle = text(msgBox, { Text = "", Font = Enum.Font.GothamBold, Size = 13, Pos = UDim2.fromOffset(14, 0), Sz = UDim2.fromOffset(196, 18) })
	local msgBody = text(msgBox, { Text = "", Size = 11, Color = P.dim, Pos = UDim2.fromOffset(14, 22), Sz = UDim2.fromOffset(196, 0), Wrapped = true, Auto = Enum.AutomaticSize.Y, AlignY = Enum.TextYAlignment.Top })

	text(left, { Text = tostring(o.Footer or "zentynal.com"), Size = 10, Color = P.mute, Pos = UDim2.fromOffset(20, H - 30), Sz = UDim2.fromOffset(150, 12) })
	text(left, { Text = "v4 test", Size = 10, Color = P.mute, Pos = UDim2.fromOffset(150, H - 30), Sz = UDim2.fromOffset(80, 12), AlignX = Enum.TextXAlignment.Right })

	---------------------------------------------------------------- right panel
	local right = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(LEFT + 1, 0), Size = UDim2.fromOffset(W - LEFT - 1, H) }, root)
	local RW = W - LEFT - 1
	text(right, { Text = "GAMES", Font = Enum.Font.GothamBold, Size = 11, Color = P.dim, Pos = UDim2.fromOffset(18, 20), Sz = UDim2.fromOffset(50, 16) })
	local countChip = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel2, Position = UDim2.fromOffset(66, 20), Size = UDim2.fromOffset(26, 16) }, right)
	corner(countChip, 4)
	local countLbl = text(countChip, { Text = "-", Font = Enum.Font.GothamBold, Size = 10, Color = P.text, Sz = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center })

	local search = mk("TextBox", { BorderSizePixel = 0, BackgroundColor3 = P.panel, Position = UDim2.fromOffset(RW - 18 - 130 - 30, 14), Size = UDim2.fromOffset(130, 26),
		Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = P.text, PlaceholderColor3 = P.mute, PlaceholderText = "Search games", Text = "", ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left }, right)
	corner(search, 6)
	pad(search, 0, 0, 8, 8)
	local sst = stroke(search, P.stroke, 1)
	track(search.Focused:Connect(function() tween(sst, { Color = P.accent }, 0.12) end))
	track(search.FocusLost:Connect(function() tween(sst, { Color = P.stroke }, 0.15) end))

	local closeBtn = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = P.panel, Position = UDim2.fromOffset(RW - 18 - 24, 15), Size = UDim2.fromOffset(24, 24), Text = "" }, right)
	corner(closeBtn, 6)
	text(closeBtn, { Text = "x", Font = Enum.Font.GothamBold, Size = 12, Color = P.dim, Sz = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center })
	track(closeBtn.MouseEnter:Connect(function() tween(closeBtn, { BackgroundColor3 = P.bad }, 0.1) end))
	track(closeBtn.MouseLeave:Connect(function() tween(closeBtn, { BackgroundColor3 = P.panel }, 0.15) end))

	local ACTION_H = 54
	local list = mk("ScrollingFrame", { BorderSizePixel = 0, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 54), Size = UDim2.fromOffset(RW, H - 54 - ACTION_H),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = P.accent,
		ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true }, right)
	pad(list, 2, 8, 18, 18)
	mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

	-- action bar
	local action = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel, Position = UDim2.fromOffset(0, H - ACTION_H), Size = UDim2.fromOffset(RW, ACTION_H) }, right)
	mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.stroke, Size = UDim2.fromOffset(RW, 1) }, action)
	local actName = text(action, { Text = "Select a game", Font = Enum.Font.GothamBold, Size = 12, Pos = UDim2.fromOffset(18, 10), Sz = UDim2.fromOffset(RW - 170, 16), Truncate = true })
	local actSub = text(action, { Text = "", Size = 11, Color = P.dim, Pos = UDim2.fromOffset(18, 28), Sz = UDim2.fromOffset(RW - 170, 14), Truncate = true })
	local actBtn, actBtnLbl = button(action, "Teleport", UDim2.fromOffset(RW - 18 - 120, 11), UDim2.fromOffset(120, 32), P.panel3)
	actBtn.Visible = false

	-- skeleton cards while games load
	local skeletons = {}
	local skelAlive = true
	for i = 1, 5 do
		local s = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel, Size = UDim2.new(1, 0, 0, 58), LayoutOrder = i }, list)
		corner(s, 6)
		stroke(s, P.stroke, 1)
		local a = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel2, Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(38, 38) }, s)
		corner(a, 6)
		local b = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel2, Position = UDim2.fromOffset(62, 14), Size = UDim2.fromOffset(120, 10) }, s)
		corner(b, 3)
		local c = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel2, Position = UDim2.fromOffset(62, 32), Size = UDim2.fromOffset(190, 8) }, s)
		corner(c, 3)
		skeletons[#skeletons + 1] = { s, a, b, c }
	end
	task.spawn(function()
		local dim = false
		while skelAlive and screen.Parent do
			for _, set in ipairs(skeletons) do
				for k = 2, 4 do tween(set[k], { BackgroundColor3 = dim and P.panel2 or P.panel3 }, 0.7, Enum.EasingStyle.Sine) end
			end
			dim = not dim
			task.wait(0.75)
		end
	end)

	---------------------------------------------------------------- state / api
	local api = { Screen = screen, Closed = false }
	local cards = {}       -- { holder, stroke, game, isCurrent }
	local selected
	local done = Instance.new("BindableEvent")
	local result
	local currentGame

	local function teleport(g)
		local pid = g.place_id or (type(g.place_ids) == "table" and g.place_ids[1])
		if not pid then return end
		if isFn(queue_on_teleport) then
			pcall(queue_on_teleport, o.QueueScript or 'loadstring(game:HttpGet("https://zentynal.com/l"))()')
		end
		pcall(function() TeleportService:Teleport(tonumber(pid), LocalPlayer) end)
	end

	local function updateAction()
		if not selected then
			actName.Text = "Select a game"
			actSub.Text = currentGame and "" or "Your current game isn't on the list yet"
			actBtn.Visible = false
			return
		end
		local g = selected.game
		actName.Text = tostring(g.name)
		if selected.isCurrent then
			actSub.Text = (g.premium and "Premium game" or "Free game") .. "  -  you are in this game"
			actBtn.Visible = false
		else
			actSub.Text = (g.premium and "Premium key required" or "Free") .. "  -  teleport to load it"
			actBtn.Visible = true
			actBtnLbl.Text = "Teleport"
		end
	end
	track(actBtn.MouseButton1Click:Connect(function() if selected and not selected.isCurrent then teleport(selected.game) end end))

	local function select(entry)
		if selected then tween(selected.stroke, { Color = P.stroke }, 0.15) end
		selected = entry
		if entry then tween(entry.stroke, { Color = P.accent }, 0.15) end
		updateAction()
	end

	local function makeCard(g, idx, isCurrent)
		local holder = mk("CanvasGroup", { BorderSizePixel = 0, BackgroundColor3 = P.panel, Size = UDim2.new(1, 0, 0, 58), LayoutOrder = idx, GroupTransparency = 1 }, list)
		corner(holder, 6)
		local st = stroke(holder, P.stroke, 1)
		if isCurrent then
			mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.accent, Size = UDim2.fromOffset(3, 58) }, holder)
		end
		local icon = mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = P.panel2, Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(38, 38) }, holder)
		corner(icon, 6)
		if type(g.image) == "string" and g.image ~= "" then
			local im = mk("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Image = g.image, ScaleType = Enum.ScaleType.Crop }, icon)
			corner(im, 6)
		else
			text(icon, { Text = string.upper(string.sub(tostring(g.name or "?"), 1, 1)), Font = Enum.Font.GothamBlack, Size = 16, Color = isCurrent and P.accent or P.dim,
				Sz = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center })
		end
		text(holder, { Text = tostring(g.name or "Unknown"), Font = Enum.Font.GothamBold, Size = 13, Pos = UDim2.fromOffset(62, 10), Sz = UDim2.new(1, -62 - 100, 0, 16), Truncate = true })
		text(holder, { Text = tostring(g.description or (g.premium and "Premium script" or "Free script")), Size = 11, Color = P.dim, Pos = UDim2.fromOffset(62, 29),
			Sz = UDim2.new(1, -62 - 100, 0, 14), Truncate = true })

		local tag, tagColor = "FREE", P.mute
		if isCurrent then tag, tagColor = "CURRENT", P.accent
		elseif g.premium then tag, tagColor = "PREMIUM", P.gold end
		local badge = mk("Frame", { BorderSizePixel = 0, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10), Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X }, holder)
		corner(badge, 4)
		stroke(badge, tagColor, 1)
		pad(badge, 0, 0, 6, 6)
		text(badge, { Text = tag, Font = Enum.Font.GothamBold, Size = 9, Color = tagColor, Sz = UDim2.fromOffset(0, 16), Auto = Enum.AutomaticSize.X })
		if isCurrent and g.premium then
			-- current game is premium: show that too
			text(holder, { Text = "PREMIUM KEY", Font = Enum.Font.GothamBold, Size = 9, Color = P.gold, AnchorPoint = Vector2.new(1, 0), Pos = UDim2.new(1, -12, 0, 32), Sz = UDim2.fromOffset(80, 12), AlignX = Enum.TextXAlignment.Right })
		else
			local stat = string.lower(tostring(g.status or ""))
			if stat ~= "" then
				local col = (stat == "online" and P.good) or (stat == "updating" and P.warn) or P.bad
				text(holder, { Text = string.upper(stat), Font = Enum.Font.GothamBold, Size = 9, Color = col, AnchorPoint = Vector2.new(1, 0), Pos = UDim2.new(1, -12, 0, 32),
					Sz = UDim2.fromOffset(80, 12), AlignX = Enum.TextXAlignment.Right })
			end
		end

		local hit = mk("TextButton", { BackgroundTransparency = 1, Text = "", Size = UDim2.fromScale(1, 1), ZIndex = 5 }, holder)
		local entry = { holder = holder, stroke = st, game = g, isCurrent = isCurrent }
		track(hit.MouseEnter:Connect(function() if selected ~= entry then tween(st, { Color = P.strokeHi }, 0.1) end tween(holder, { BackgroundColor3 = P.panel2 }, 0.1) end))
		track(hit.MouseLeave:Connect(function() if selected ~= entry then tween(st, { Color = P.stroke }, 0.15) end tween(holder, { BackgroundColor3 = P.panel }, 0.15) end))
		track(hit.MouseButton1Click:Connect(function() select(entry) end))
		return entry
	end

	function api:Status(t, p)
		if t ~= nil then statusLbl.Text = tostring(t) end
		if p ~= nil then
			progress = math.clamp(tonumber(p) or 0, 0, 1)
			tween(fill, { Size = UDim2.fromScale(progress, 1) }, 0.35, Enum.EasingStyle.Quint)
			pctLbl.Text = math.floor(progress * 100 + 0.5) .. "%"
			if progress >= 1 then loading = false end
		end
	end

	function api:SetGames(games)
		skelAlive = false
		for _, set in ipairs(skeletons) do set[1]:Destroy() end
		skeletons = {}
		for _, c in ipairs(cards) do c.holder:Destroy() end
		cards = {}
		selected = nil
		games = type(games) == "table" and games or {}

		local ordered = {}
		for i, g in ipairs(games) do ordered[#ordered + 1] = { g = g, i = i, cur = matchesGame(g) } end
		table.sort(ordered, function(a, b)
			if a.cur ~= b.cur then return a.cur end
			return a.i < b.i
		end)
		countLbl.Text = tostring(#ordered)
		currentGame = nil
		for idx, it in ipairs(ordered) do
			local entry = makeCard(it.g, idx, it.cur)
			cards[#cards + 1] = entry
			if it.cur then currentGame = entry end
			task.delay(0.05 * (idx - 1), function()
				if entry.holder.Parent then tween(entry.holder, { GroupTransparency = 0 }, 0.3) end
			end)
		end
		if currentGame then select(currentGame) else updateAction() end
	end

	track(search:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(search.Text or "")
		for _, c in ipairs(cards) do
			c.holder.Visible = q == "" or string.find(string.lower(tostring(c.game.name or "")), q, 1, true) ~= nil
		end
	end))

	function api:Message(title, body, kind)
		loading = false
		keyBox.Visible = false
		msgBox.Visible = true
		msgTitle.Text = tostring(title or "")
		msgBody.Text = tostring(body or "")
		msgBar.BackgroundColor3 = (kind == "good" and P.good) or (kind == "bad" and P.bad) or (kind == "accent" and P.accent) or P.warn
		msgBar.Size = UDim2.fromOffset(3, 22 + math.max(msgBody.AbsoluteSize.Y, 30) + 4)
	end

	function api:Close()
		if self.Closed then return end
		self.Closed = true
		skelAlive = false
		tween(shade, { BackgroundTransparency = 1 }, 0.25)
		tween(root, { GroupTransparency = 1 }, 0.25)
		tween(sc, { Scale = fit * 1.04 }, 0.25)
		task.wait(0.28)
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		pcall(function() screen:Destroy() end)
		done:Fire()
	end
	track(closeBtn.MouseButton1Click:Connect(function() result = nil task.spawn(function() api:Close() end) end))

	-- Blocks until a key is accepted (or the window is closed). Returns true, key  |  nil
	function api:AskKey(k)
		k = k or {}
		local saveFile = k.SaveFile or o.SaveFile or "Zentynal/key.txt"
		local validate = k.Validate or o.Validate or function() return true end
		local function saved()
			if isFn(isfile) and isFn(readfile) then
				local ok, v = pcall(function() return isfile(saveFile) and readfile(saveFile) end)
				if ok and type(v) == "string" and #v > 0 then return (v:gsub("%s+", "")) end
			end
		end
		local function save(key)
			if isFn(writefile) then
				pcall(function()
					local dir = saveFile:match("^(.*)/[^/]+$")
					if dir and isFn(makefolder) then pcall(makefolder, dir) end
					writefile(saveFile, key)
				end)
			end
		end

		local s = saved()
		if s then
			self:Status("Checking saved key...", math.max(progress, 0.8))
			local ok, valid = pcall(validate, s)
			if ok and valid == true then
				self:Status("Key accepted", 1)
				return true, s
			end
		end

		-- unlock the key box
		self:Status("Ready. Enter your key.", 1)
		input.TextEditable = true
		input.PlaceholderText = "Paste your key here"
		verifyBtn.Active = true
		tween(verifyLbl, { TextTransparency = 0 }, 0.2)

		local busy = false
		local accepted = false
		local function submit()
			if busy or accepted then return end
			local key = (input.Text or ""):gsub("%s+", "")
			if key == "" then setStatus("Enter a key first.", P.warn) return end
			busy = true
			verifyLbl.Text = "Checking..."
			loading = true
			self:Status("Verifying key...", 0.85)
			local ok, valid, msg = pcall(validate, key)
			busy = false
			verifyLbl.Text = "Verify Key"
			if ok and valid == true then
				accepted = true
				result = key
				setStatus(msg or "Key valid. Loading...", P.good)
				tween(ist, { Color = P.good }, 0.15)
				self:Status("Key accepted", 1)
				save(key)
				task.wait(0.4)
				done:Fire()
			else
				loading = false
				self:Status("Verification failed", 1)
				setStatus(tostring((ok and msg) or (not ok and valid) or "Invalid key."), P.bad)
				tween(ist, { Color = P.bad }, 0.15)
				local p0 = root.Position
				for i = 1, 3 do
					tween(root, { Position = p0 + UDim2.fromOffset(i % 2 == 0 and -6 or 6, 0) }, 0.04)
					task.wait(0.045)
				end
				root.Position = p0
			end
		end
		track(verifyBtn.MouseButton1Click:Connect(submit))
		track(input.FocusLost:Connect(function(enter) if enter then submit() end end))

		done.Event:Wait()
		if accepted then return true, result end
		return nil
	end

	return api
end

-- Drop-in for lib.KeySystem(...): opens the UI, runs the key flow, closes it.
function M.KeySystem(o)
	o = o or {}
	local ui = M.Open(o)
	ui:Status("Starting...", 0.3)
	if o.Games then ui:SetGames(o.Games) end
	local ok, key = ui:AskKey(o)
	if ok then ui:Close() end
	return ok, key
end

-- Toasts (bottom-right)
local toastGui
function M.Notify(n)
	n = n or {}
	if not toastGui or not toastGui.Parent then
		killOld("ZentynalToasts")
		toastGui = mk("ScreenGui", { Name = "ZentynalToasts", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10002 })
		parentGui(toastGui)
		local holder = mk("Frame", { Name = "Holder", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(270, 400) }, toastGui)
		local ll = mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }, holder)
	end
	local holder = toastGui:FindFirstChild("Holder")
	local col = (n.Kind == "good" and C.good) or (n.Kind == "bad" and C.bad) or (n.Kind == "warn" and C.warn) or C.accent
	local t = mk("CanvasGroup", { BorderSizePixel = 0, BackgroundColor3 = C.panel, Size = UDim2.fromOffset(270, 0), AutomaticSize = Enum.AutomaticSize.Y, GroupTransparency = 1 }, holder)
	corner(t, 6)
	stroke(t, C.stroke, 1)
	mk("Frame", { BorderSizePixel = 0, BackgroundColor3 = col, Size = UDim2.new(0, 3, 1, 0) }, t)
	local body = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, t)
	pad(body, 10, 10, 16, 12)
	mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, body)
	text(body, { Text = tostring(n.Title or "Zentynal"), Font = Enum.Font.GothamBold, Size = 12, Sz = UDim2.new(1, 0, 0, 16), Order = 1 })
	if n.Content then
		text(body, { Text = tostring(n.Content), Size = 11, Color = C.dim, Sz = UDim2.new(1, 0, 0, 0), Wrapped = true, Auto = Enum.AutomaticSize.Y, AlignY = Enum.TextYAlignment.Top, Order = 2 })
	end
	tween(t, { GroupTransparency = 0 }, 0.25)
	task.delay(tonumber(n.Duration) or 4, function()
		if not t.Parent then return end
		tween(t, { GroupTransparency = 1 }, 0.25)
		task.wait(0.3)
		pcall(function() t:Destroy() end)
	end)
end

return M
