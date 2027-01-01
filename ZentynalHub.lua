--[[
	Zentynal Hub shell  v3.4
	Shared by the loader and every game script so all of them look the same.

	Usage (inside a game script):
		local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"))()
		local window, lib = Hub.Create({ Game = "Beyond Nen", Supported = true })
		window:AddGroup("Beyond Nen")
		local tFarm = window:AddTab("Farm", "Farm")        -- your game tabs
		...
		local tSet = Hub.AddSettings(window)              -- always last; add your own sections to it

	Sidebar order: Home, Info, Games, Changelog | <game tabs> | Settings
	Repo files: games.json (game list), changelog.json (Changelog tab)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local ENV = (type(getgenv) == "function" and getgenv()) or _G
local function isFn(x) return type(x) == "function" end

-- getgenv().ZentynalRepo lets a tester point the hub at a branch; normal users never set it
local REPO = (type(ENV.ZentynalRepo) == "string" and ENV.ZentynalRepo ~= "" and ENV.ZentynalRepo)
	or "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"

local Hub = {
	Version = "3.4.0",
	REPO = REPO,
	LIB_URL = REPO .. "ZentynalLib.lua",
	GAMES_URL = REPO .. "games.json",
	CHANGELOG_URL = REPO .. "changelog.json",
	LOADER_URL = REPO .. "loader.lua",
	DISCORD = "https://discord.gg/mUcHv3Czkt",
}

-- Charcoal + pink palette (classic look)
Hub.Theme = {
	-- Zentynal: layered charcoal-violet with a pink -> violet accent (matches ZentynalLib 3.2)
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
	accent2 = Color3.fromRGB(150, 110, 255),
	accentText = Color3.fromRGB(255, 255, 255),
	off = Color3.fromRGB(50, 47, 61),
	good = Color3.fromRGB(52, 211, 153),
	warn = Color3.fromRGB(251, 191, 36),
	bad = Color3.fromRGB(248, 113, 113),
	discord = Color3.fromRGB(88, 101, 242),
	white = Color3.fromRGB(255, 255, 255),
}

-- Fallback list if games.json can't be downloaded
local DEFAULT_GAMES = {
	{ name = "Beyond Nen", place_id = 6016716328, status = "online", description = "Auto farm, exam, quests, gathering, ESP and more." },
}

-- ═══════════════════════════════════════════════════════════════════════
-- Helpers
-- ═══════════════════════════════════════════════════════════════════════
local function bust(url)
	return url .. (url:find("?", 1, true) and "&" or "?") .. "t=" .. tostring(math.floor(os.time() / 60))
end

function Hub.HttpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(body) == "string" and not body:find("^404: Not Found") then return body end
	local req = (isFn(request) and request) or (isFn(http_request) and http_request) or (syn and isFn(syn.request) and syn.request)
	if req then
		local ok2, res = pcall(req, { Url = url, Method = "GET" })
		if ok2 and res and type(res.Body) == "string" and not res.Body:find("^404: Not Found") then return res.Body end
	end
	return nil
end

local function copy(text)
	local fn = (isFn(setclipboard) and setclipboard) or (isFn(toclipboard) and toclipboard) or (Clipboard and isFn(Clipboard.set) and Clipboard.set)
	if fn then return (pcall(fn, tostring(text))) end
	return false
end
Hub.Copy = copy

local function mk(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do inst[k] = v end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(inst, r) return mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, inst) end

local function tween(inst, props, t, style, dir)
	local tw = TweenService:Create(inst, TweenInfo.new(t or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

-- Theme-aware painting for our own instances (follows Settings > Theme changes)
local THEME -- set to lib.Theme once the library is loaded
local painted = setmetatable({}, { __mode = "k" })
local function paint(inst, map)
	painted[inst] = map
	for prop, key in pairs(map) do
		local v = (THEME and THEME[key]) or Hub.Theme[key]
		if v ~= nil then inst[prop] = v end
	end
	return inst
end
local function repaintAll()
	for inst, map in pairs(painted) do
		if inst.Parent then
			for prop, key in pairs(map) do
				local v = THEME and THEME[key]
				if v ~= nil then pcall(function() inst[prop] = v end) end
			end
		end
	end
end
local watching = false
local function watchTheme()
	if watching then return end
	watching = true
	task.spawn(function()
		local last = ""
		while true do
			task.wait(0.4)
			if THEME then
				local sig = tostring(THEME.accent) .. tostring(THEME.bg) .. tostring(THEME.panel) .. tostring(THEME.text)
				if sig ~= last then last = sig repaintAll() end
			end
		end
	end)
end

local function text(parent, o)
	local l = mk("TextLabel", {
		BackgroundTransparency = 1, BorderSizePixel = 0,
		Font = o.Font or Enum.Font.Gotham, TextSize = o.Size or 13, Text = o.Text or "",
		TextXAlignment = o.AlignX or Enum.TextXAlignment.Left, TextYAlignment = o.AlignY or Enum.TextYAlignment.Center,
		TextWrapped = o.Wrapped or false, TextTruncate = o.Truncate and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None,
		Size = o.Box or UDim2.new(1, 0, 0, (o.Size or 13) + 6), Position = o.Pos or UDim2.new(),
		AutomaticSize = o.Auto or Enum.AutomaticSize.None, ZIndex = o.Z or 1, LayoutOrder = o.Order or 0,
		RichText = o.Rich or false,
	}, parent)
	paint(l, { TextColor3 = o.Color or "text" })
	return l
end

local function pill(parent, label, colorKey, order)
	local p = mk("Frame", { BackgroundTransparency = 0.85, BorderSizePixel = 0, Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order or 0 }, parent)
	corner(p, 11)
	paint(p, { BackgroundColor3 = colorKey })
	mk("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 10) }, p)
	local row = mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, p)
	local dot = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(6, 6), LayoutOrder = 1 }, p)
	corner(dot, 3)
	paint(dot, { BackgroundColor3 = colorKey })
	local l = text(p, { Text = label, Size = 11, Font = Enum.Font.GothamMedium, Box = UDim2.fromOffset(0, 22), Auto = Enum.AutomaticSize.X, Order = 2 })
	paint(l, { TextColor3 = colorKey })
	return p, l, row
end

local function button(parent, o)
	local b = mk("TextButton", { AutoButtonColor = false, BorderSizePixel = 0, Text = "", Size = o.Box or UDim2.fromOffset(140, 36), Position = o.Pos or UDim2.new(),
		LayoutOrder = o.Order or 0, ZIndex = o.Z or 1 }, parent)
	corner(b, o.Radius or 18)
	paint(b, { BackgroundColor3 = o.Bg or "accent" })
	local l = text(b, { Text = o.Text or "", Font = Enum.Font.GothamBold, Size = 13, Box = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = o.Fg or "accentText", Z = (o.Z or 1) + 1 })
	local sc = mk("UIScale", { Scale = 1 }, b)
	b.MouseEnter:Connect(function() tween(sc, { Scale = 1.04 }, 0.15) end)
	b.MouseLeave:Connect(function() tween(sc, { Scale = 1 }, 0.15) end)
	b.MouseButton1Down:Connect(function() tween(sc, { Scale = 0.96 }, 0.08) end)
	b.MouseButton1Up:Connect(function() tween(sc, { Scale = 1.04 }, 0.1) end)
	if o.Callback then b.MouseButton1Click:Connect(function() task.spawn(o.Callback) end) end
	return b, l
end

local function hideColumns(page)
	for _, c in ipairs(page:GetChildren()) do
		if c:IsA("Frame") then c.Visible = false end
	end
end

local function pageScale(window)
	local s = window.Main and window.Main:FindFirstChildOfClass("UIScale")
	return (s and s.Scale > 0) and s.Scale or 1
end

-- ═══════════════════════════════════════════════════════════════════════
-- Library + theme
-- ═══════════════════════════════════════════════════════════════════════
function Hub.LoadLib()
	if Hub.lib then return Hub.lib end
	local src = Hub.HttpGet(bust(Hub.LIB_URL)) or Hub.HttpGet(Hub.LIB_URL)
	if not src then error("[Zentynal] Could not download the UI library") end
	local fn, err = loadstring(src, "@ZentynalLib")
	if not fn then error("[Zentynal] UI library failed to compile: " .. tostring(err)) end
	local lib = fn()
	Hub.UseLib(lib)
	return lib
end

function Hub.UseLib(lib)
	Hub.lib = lib
	THEME = lib.Theme
	if lib.Presets then
		-- full palette, so picking "Zentynal" after another preset restores everything
		local full = {}
		for k, v in pairs(Hub.Theme) do full[k] = v end
		lib.Presets.Zentynal = full
	end
	lib.SetTheme(Hub.Theme)
	pcall(Hub.ApplySavedTheme)
	watchTheme()
	return lib
end

function Hub.LoadGames()
	if Hub._games then return Hub._games end
	local list
	local body = Hub.HttpGet(bust(Hub.GAMES_URL))
	if body then
		local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
		if ok and type(data) == "table" then list = data.games or data end
	end
	if type(list) ~= "table" or #list == 0 then list = DEFAULT_GAMES end
	Hub._games = list
	return list
end

-- "2026-12-05" style dates from games.json / changelog.json
local function isoDay(s)
	local y, m, d = tostring(s or ""):match("^(%d%d%d%d)%-(%d%d)%-(%d%d)")
	if not y then return nil end
	return tonumber(y), tonumber(m), tonumber(d)
end
local function fmtDay(s)
	local y, m, d = isoDay(s)
	if not y then return nil end
	local ok, r = pcall(function() return DateTime.fromUniversalTime(y, m, d):FormatUniversalTime("ll", "en-us") end)
	return ok and r or string.format("%04d-%02d-%02d", y, m, d)
end
local function daysAgo(s)
	local y, m, d = isoDay(s)
	if not y then return nil end
	local ok, dt = pcall(function() return DateTime.fromUniversalTime(y, m, d) end)
	if not ok or not dt then return nil end
	return math.max(0, math.floor((os.time() - dt.UnixTimestamp) / 86400))
end
local function updatedText(s)
	local n = daysAgo(s)
	if not n then return nil end
	if n == 0 then return "updated today" end
	if n == 1 then return "updated yesterday" end
	if n < 14 then return "updated " .. n .. "d ago" end
	return "updated " .. fmtDay(s)
end
Hub.FormatDay = fmtDay

-- games.json "status" values -> label, colour, button hint
local STATUS = {
	online = { "Online", "good" },
	maintenance = { "Maintenance", "warn", "being fixed, updates in Discord" },
	patched = { "Patched", "bad", "being fixed, updates in Discord" },
	down = { "Down", "bad", "being fixed, updates in Discord" },
	soon = { "Coming soon", "warn", "get notified when it drops" },
}
local function statusOf(g)
	local s = string.lower(tostring(g.status or "online"))
	return STATUS[s] or STATUS.soon, s
end

local thumbCache = {}
local function thumbFor(g, cb)
	if g.image and g.image ~= "" then cb(tostring(g.image)) return end
	local id = tonumber(g.place_id)
	if not id then return end
	if thumbCache[id] then cb(thumbCache[id]) return end
	task.spawn(function()
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(id) end)
		if ok and info and info.IconImageAssetId and info.IconImageAssetId ~= 0 then
			thumbCache[id] = "rbxassetid://" .. tostring(info.IconImageAssetId)
			cb(thumbCache[id])
		end
	end)
end

local function currentGameName()
	local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
	if ok and info and type(info.Name) == "string" and info.Name ~= "" then return info.Name end
	return "This game"
end

-- ═══════════════════════════════════════════════════════════════════════
-- Window polish: depth gradient + accent glow line
-- ═══════════════════════════════════════════════════════════════════════
function Hub.Polish(window)
	local main = window.Main
	if not main then return end
	mk("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 206, 208)),
	}, main)
	local glow = mk("Frame", { Name = "ZentynalGlow", BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 2), ZIndex = 20 }, main)
	paint(glow, { BackgroundColor3 = "accent" })
	mk("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.15),
			NumberSequenceKeypoint.new(0.7, 0.15), NumberSequenceKeypoint.new(1, 1),
		}),
	}, glow)
	-- soft open animation
	local sc = main:FindFirstChildOfClass("UIScale")
	if sc then
		local target = sc.Scale
		sc.Scale = target * 0.94
		tween(sc, { Scale = target }, 0.35, Enum.EasingStyle.Back)
	end
end

-- ═══════════════════════════════════════════════════════════════════════
-- "This game isn't supported yet" card on Home
-- ═══════════════════════════════════════════════════════════════════════
function Hub.UnsupportedBanner(window, home, gamesTab)
	local page = home.Page
	local layout = page:FindFirstChildOfClass("UIListLayout") or mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12) }, page)
	for _, c in ipairs(page:GetChildren()) do
		if c:IsA("Frame") and c.Name ~= "ZentynalNotice" then c.LayoutOrder = 10 end
	end
	local card = mk("Frame", { Name = "ZentynalNotice", BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 0 }, page)
	corner(card, 12)
	paint(card, { BackgroundColor3 = "panel" })
	local st = mk("UIStroke", { Thickness = 1, Transparency = 0.35 }, card)
	paint(st, { Color = "warn" })
	mk("UIPadding", { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }, card)
	mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, card)
	local bar = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(28, 3), LayoutOrder = 1 }, card)
	corner(bar, 2)
	paint(bar, { BackgroundColor3 = "warn" })
	text(card, { Text = string.upper(currentGameName()), Size = 11, Font = Enum.Font.GothamBold, Color = "textMute", Order = 2, Truncate = true })
	text(card, { Text = "This game isn't supported yet", Size = 20, Font = Enum.Font.GothamBlack, Order = 3, Box = UDim2.new(1, 0, 0, 26) })
	text(card, { Text = "Join our Discord to request this game and get pinged the moment a script drops. Your key is saved, so supported games load instantly.",
		Size = 13, Color = "textDim", Wrapped = true, Box = UDim2.new(1, 0, 0, 0), Auto = Enum.AutomaticSize.Y, Order = 4 })
	local row = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 5 }, card)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, row)
	button(row, { Text = "Join Discord", Bg = "discord", Fg = "white", Box = UDim2.fromOffset(150, 36), Order = 1, Callback = function()
		copy(Hub.DISCORD)
		window:Notify({ Title = "Discord", Content = "Invite copied. Paste it in your browser to join.", Duration = 5 })
	end })
	if gamesTab then
		button(row, { Text = "Supported games  →", Bg = "panelAlt", Fg = "text", Box = UDim2.fromOffset(180, 36), Order = 2, Callback = function()
			window:SelectTab(gamesTab)
		end })
	end
	return card
end

-- ═══════════════════════════════════════════════════════════════════════
-- Supported Games carousel
-- ═══════════════════════════════════════════════════════════════════════
function Hub.GamesTab(window, opts)
	opts = opts or {}
	local games = Hub.LoadGames()
	local tab = window:AddTab("Games", "Games")
	local page = tab.Page
	hideColumns(page)
	page.ScrollingEnabled = false

	local isPremiumUser = string.lower(tostring((ENV.Zentynal and ENV.Zentynal.tier) or "free")) == "premium"
	local hasPremium = false
	for _, g in ipairs(games) do if g.premium then hasPremium = true end end

	local root = mk("Frame", { Name = "ZentynalGames", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 380), ClipsDescendants = true }, page)
	local function fit()
		local h = page.AbsoluteSize.Y / pageScale(window) - 26
		root.Size = UDim2.new(1, 0, 0, math.max(320, h))
	end
	page:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	task.defer(fit)

	local function discordInvite()
		copy(Hub.DISCORD)
		window:Notify({ Title = "Discord", Content = "Invite copied. Paste it in your browser to join.", Duration = 5 })
	end

	-- Header
	text(root, { Text = "Supported Games", Size = 22, Font = Enum.Font.GothamBlack, Box = UDim2.new(1, -200, 0, 28) })
	local subtitle = text(root, { Text = "", Size = 12, Color = "textMute", Pos = UDim2.fromOffset(0, 30), Box = UDim2.new(1, -250, 0, 16), Truncate = true })
	local hereWrap = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 4), Size = UDim2.fromOffset(200, 22) }, root)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right }, hereWrap)

	local supportedHere = false
	for _, g in ipairs(games) do if tonumber(g.place_id) == game.PlaceId then supportedHere = true end end
	pill(hereWrap, supportedHere and "Supported here" or "Not supported here", supportedHere and "good" or "warn")

	-- Filter chips (All / Free / Premium), only shown when at least one game is premium
	local filter = "All"
	local rebuild -- defined further down
	local chipRow = mk("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 30), Size = UDim2.fromOffset(240, 22) }, root)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, chipRow)
	chipRow.Visible = hasPremium
	local chips = {}
	local function chip(name, order)
		local b = mk("TextButton", { Text = name, Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false, BorderSizePixel = 0,
			Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order }, chipRow)
		corner(b, 11)
		mk("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, b)
		b.MouseButton1Click:Connect(function()
			if filter ~= name then
				filter = name
				if rebuild then rebuild() end
			end
		end)
		chips[name] = b
	end
	chip("All", 1)
	chip("Free", 2)
	chip("Premium", 3)
	local function syncChips()
		for name, b in pairs(chips) do
			local on = name == filter
			paint(b, {
				BackgroundColor3 = on and (name == "Premium" and "warn" or "accent") or "panelAlt",
				TextColor3 = on and "accentText" or "textDim",
			})
		end
	end
	local function matches(g)
		if not tonumber(g.place_id) then return true end -- "more games soon" card shows in every list
		if filter == "Premium" then return g.premium == true end
		if filter == "Free" then return not g.premium end
		return true
	end

	-- Stage
	local DETAIL_H = 120
	local stage = mk("Frame", { Name = "Stage", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 56), Size = UDim2.new(1, 0, 1, -56 - DETAIL_H - 8) }, root)
	local floor = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0.9, 0, 0, 1), BackgroundTransparency = 0.6 }, stage)
	paint(floor, { BackgroundColor3 = "stroke" })
	mk("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, floor)
	local empty = text(stage, { Text = "No games in this list yet.", Size = 14, Color = "textMute", Box = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center })
	empty.Visible = false

	local CARD_W, CARD_H = 210, 124
	local view, cards, dotList = {}, {}, {}
	local current = 1

	-- Detail panel
	local detail = mk("Frame", { Name = "Detail", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(0, 380, 0, DETAIL_H) }, root)
	corner(detail, 12)
	paint(detail, { BackgroundColor3 = "panel" })
	local dStroke = mk("UIStroke", { Thickness = 1, Transparency = 0.2 }, detail)
	paint(dStroke, { Color = "stroke" })
	local dBar = mk("Frame", { BorderSizePixel = 0, Position = UDim2.fromOffset(16, 12), Size = UDim2.fromOffset(24, 3) }, detail)
	corner(dBar, 2)
	paint(dBar, { BackgroundColor3 = "accent" })
	local dTag = text(detail, { Text = "", Size = 10, Font = Enum.Font.GothamBold, Color = "textMute", Pos = UDim2.fromOffset(16, 20), Box = UDim2.new(1, -90, 0, 14), Truncate = true })
	local dCount = text(detail, { Text = "", Size = 10, Font = Enum.Font.GothamBold, Color = "textMute", Pos = UDim2.new(1, -76, 0, 20), Box = UDim2.fromOffset(60, 14), AlignX = Enum.TextXAlignment.Right })
	local dName = text(detail, { Text = "", Size = 18, Font = Enum.Font.GothamBlack, Pos = UDim2.fromOffset(16, 34), Box = UDim2.new(1, -32, 0, 22), Truncate = true })
	local dDesc = text(detail, { Text = "", Size = 12, Color = "textDim", Pos = UDim2.fromOffset(16, 57), Box = UDim2.new(1, -32, 0, 16), Truncate = true })
	local pills = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 84), Size = UDim2.new(1, -160, 0, 22) }, detail)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pills)
	local action, actionLbl = button(detail, { Text = "Open  →", Box = UDim2.fromOffset(128, 34), Pos = UDim2.new(1, -142, 1, -48) })
	local hint = text(detail, { Text = "or press Enter", Size = 10, Color = "textMute", Pos = UDim2.new(1, -142, 1, -13), Box = UDim2.fromOffset(128, 10), AlignX = Enum.TextXAlignment.Center })

	-- Dots
	local dots = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, -8), Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X }, root)
	corner(dots, 11)
	paint(dots, { BackgroundColor3 = "panel" })
	mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, dots)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, dots)

	local function actionFor(g)
		local id = tonumber(g.place_id)
		local st, status = statusOf(g)
		if status ~= "online" or not id then
			return "Join Discord", st[3] or "get notified when it drops", discordInvite
		end
		if g.premium and not isPremiumUser then
			return "Get Premium", "needs a premium key", function()
				copy(Hub.DISCORD)
				window:Notify({ Title = "Premium required", Content = "This game needs a premium key. Discord invite copied: buy one in #buy-premium.", Duration = 6 })
			end
		end
		if id == game.PlaceId then
			return "Loaded  ✓", "you're playing this game", function()
				window:Notify({ Title = tostring(g.name), Content = "Already running here. Check the tabs on the left.", Duration = 4 })
			end
		end
		return "Teleport  →", "or press Enter", function()
			local q = (isFn(queue_on_teleport) and queue_on_teleport) or (isFn(queueonteleport) and queueonteleport) or (syn and isFn(syn.queue_on_teleport) and syn.queue_on_teleport)
			if q then pcall(q, 'loadstring(game:HttpGet("' .. Hub.LOADER_URL .. '"))()') end
			window:Notify({ Title = "Teleporting", Content = "Joining " .. tostring(g.name) .. "...", Duration = 4 })
			local ok, err = pcall(function() TeleportService:Teleport(id, LocalPlayer) end)
			if not ok then window:Notify({ Title = "Teleport failed", Content = tostring(err), Duration = 6 }) end
		end
	end

	local currentAction
	local function renderDetail()
		for _, c in ipairs(pills:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
		local g = view[current]
		if not g then
			dTag.Text = string.upper(filter)
			dName.Text = "Nothing here yet"
			dDesc.Text = "Request the next game in the Discord."
			dCount.Text = ""
			paint(dBar, { BackgroundColor3 = "accent" })
			paint(dStroke, { Color = "stroke" })
			actionLbl.Text = "Join Discord"
			hint.Text = "get notified when it drops"
			currentAction = discordInvite
			return
		end
		local tagBits = { string.upper(tostring(g.tag or g.name or "")) }
		if g.version then table.insert(tagBits, "V" .. tostring(g.version)) end
		local upd = updatedText(g.updated)
		if upd then table.insert(tagBits, string.upper(upd)) end
		dTag.Text = table.concat(tagBits, "  ·  ")
		dName.Text = tostring(g.name or "Unknown")
		dDesc.Text = tostring(g.description or "")
		dCount.Text = current .. " / " .. #view
		local premiumGame = g.premium == true
		paint(dBar, { BackgroundColor3 = premiumGame and "warn" or "accent" })
		paint(dStroke, { Color = premiumGame and "warn" or "stroke" })
		local st = statusOf(g)
		pill(pills, st[1], st[2], 1)
		if tonumber(g.place_id) == game.PlaceId then pill(pills, "You're here", "accent", 2) end
		if premiumGame then pill(pills, isPremiumUser and "PREMIUM" or "PREMIUM · LOCKED", "warn", 3) end
		local label, sub, fn = actionFor(g)
		actionLbl.Text = label
		hint.Text = sub
		currentAction = fn
	end
	action.MouseButton1Click:Connect(function() if currentAction then task.spawn(currentAction) end end)

	local function layout(instant)
		local w = math.max(stage.AbsoluteSize.X / pageScale(window), 400)
		local step = math.clamp(w * 0.27, 150, 250)
		for i, c in ipairs(cards) do
			local d = i - current
			local ad = math.abs(d)
			local scale = (ad == 0 and 1.12) or (ad == 1 and 0.84) or 0.68
			local pos = UDim2.new(0.5, d * step, 0.5, -10 + (ad == 0 and 0 or 10))
			c.Frame.ZIndex = 20 - ad
			c.Frame.Visible = ad <= 3
			local shade = (ad == 0 and 1) or (ad == 1 and 0.45) or 0.25
			if instant then
				c.Frame.Position, c.Scale.Scale, c.Shade.BackgroundTransparency = pos, scale, shade
			else
				tween(c.Frame, { Position = pos }, 0.45)
				tween(c.Scale, { Scale = scale }, 0.45)
				tween(c.Shade, { BackgroundTransparency = shade }, 0.3)
			end
			local selKey = c.Premium and "warn" or "accent"
			paint(c.Stroke, { Color = ad == 0 and selKey or (c.Premium and "warn" or "stroke") })
			c.Stroke.Transparency = (ad == 0 or not c.Premium) and 0 or 0.5
			c.Stroke.Thickness = ad == 0 and 2 or 1
			paint(c.Name, { TextColor3 = ad == 0 and "text" or "textMute" })
		end
		for i, d in ipairs(dotList) do
			local on = i == current
			local onKey = (view[i] and view[i].premium) and "warn" or "accent"
			paint(d, { BackgroundColor3 = on and onKey or "strokeHi" })
			if instant then d.Size = UDim2.fromOffset(on and 18 or 6, 6) else tween(d, { Size = UDim2.fromOffset(on and 18 or 6, 6) }, 0.25) end
		end
		renderDetail()
	end

	local function go(i)
		if #cards == 0 then return end
		current = ((i - 1) % #cards) + 1
		layout(false)
	end

	local function makeCard(i, g)
		local f = mk("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(CARD_W, CARD_H), Position = UDim2.fromScale(0.5, 0.5) }, stage)
		corner(f, 12)
		paint(f, { BackgroundColor3 = "panelAlt" })
		local sc = mk("UIScale", { Scale = 1 }, f)
		local s = mk("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1 }, f)
		paint(s, { Color = "stroke" })
		local img = mk("ImageLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, Image = "" }, f)
		corner(img, 12)
		local initial = text(f, { Text = string.sub(tostring(g.name or "?"), 1, 1), Size = 44, Font = Enum.Font.GothamBlack, Box = UDim2.fromScale(1, 1), AlignX = Enum.TextXAlignment.Center, Color = g.premium and "warn" or "accent" })
		if string.lower(tostring(g.status or "online")) ~= "online" and not g.place_id then initial.Text = "+" end
		-- bottom fade so the title reads on any thumbnail
		local fade = mk("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.5), BackgroundColor3 = Color3.new(0, 0, 0) }, f)
		corner(fade, 12)
		mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.25) }, fade)
		-- premium badge in the top-right corner
		if g.premium then
			local badge = pill(f, isPremiumUser and "PREMIUM" or "PREMIUM · LOCKED", "warn")
			badge.AnchorPoint = Vector2.new(1, 0)
			badge.Position = UDim2.new(1, -8, 0, 8)
			badge.BackgroundTransparency = 0.15
			paint(badge, { BackgroundColor3 = "bg" })
		end
		-- status / fresh-update badge in the top-left corner
		local st, status = statusOf(g)
		local ago = daysAgo(g.updated)
		local leftLabel, leftKey
		if tonumber(g.place_id) and status ~= "online" then
			leftLabel, leftKey = string.upper(st[1]), st[2]
		elseif tonumber(g.place_id) and ago and ago <= 3 then
			leftLabel, leftKey = "UPDATED", "good"
		end
		if leftLabel then
			local lb = pill(f, leftLabel, leftKey)
			lb.Position = UDim2.fromOffset(8, 8)
			lb.BackgroundTransparency = 0.15
			paint(lb, { BackgroundColor3 = "bg" })
		end
		local shade = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1 }, f)
		corner(shade, 12)
		local name = text(f, { Text = tostring(g.name or ""), Size = 13, Font = Enum.Font.GothamBold, Pos = UDim2.new(0, 0, 1, 8), Box = UDim2.new(1, 0, 0, 16), AlignX = Enum.TextXAlignment.Center, Truncate = true })
		thumbFor(g, function(id) img.Image = id initial.Visible = false end)
		f.MouseButton1Click:Connect(function()
			if current == i then if currentAction then task.spawn(currentAction) end else go(i) end
		end)
		cards[i] = { Frame = f, Scale = sc, Stroke = s, Shade = shade, Name = name, Premium = g.premium == true }

		local d = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(6, 6), LayoutOrder = i }, dots)
		corner(d, 3)
		paint(d, { BackgroundColor3 = "strokeHi" })
		local hit = mk("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 6, 1, 10), Position = UDim2.fromOffset(-3, -5) }, d)
		hit.MouseButton1Click:Connect(function() go(i) end)
		dotList[i] = d
	end

	-- Arrows
	local arrows = {}
	local function arrow(dir)
		local b = mk("TextButton", { Text = dir < 0 and "‹" or "›", Font = Enum.Font.GothamBold, TextSize = 22, AutoButtonColor = false, BorderSizePixel = 0,
			AnchorPoint = Vector2.new(dir < 0 and 0 or 1, 0.5), Position = UDim2.new(dir < 0 and 0 or 1, dir < 0 and 4 or -4, 0.5, -10), Size = UDim2.fromOffset(34, 34), ZIndex = 30 }, stage)
		corner(b, 17)
		paint(b, { BackgroundColor3 = "panelAlt", TextColor3 = "text" })
		local st = mk("UIStroke", { Thickness = 1 }, b)
		paint(st, { Color = "strokeHi" })
		b.MouseEnter:Connect(function() paint(b, { BackgroundColor3 = "accent", TextColor3 = "accentText" }) end)
		b.MouseLeave:Connect(function() paint(b, { BackgroundColor3 = "panelAlt", TextColor3 = "text" }) end)
		b.MouseButton1Click:Connect(function() go(current + dir) end)
		table.insert(arrows, b)
		return b
	end
	arrow(-1)
	arrow(1)

	-- (Re)build the carousel for the active filter
	rebuild = function()
		for _, c in ipairs(cards) do c.Frame:Destroy() end
		for _, d in ipairs(dotList) do d:Destroy() end
		view, cards, dotList = {}, {}, {}
		for _, g in ipairs(games) do if matches(g) then table.insert(view, g) end end
		current = 1
		for i, g in ipairs(view) do if tonumber(g.place_id) == game.PlaceId then current = i end end
		for i, g in ipairs(view) do makeCard(i, g) end
		local n, prem = #view, 0
		for _, g in ipairs(view) do if g.premium then prem += 1 end end
		empty.Visible = n == 0
		dots.Visible = n > 0
		for _, a in ipairs(arrows) do a.Visible = n > 1 end
		subtitle.Text = n .. (n == 1 and " game" or " games") .. ((prem > 0 and filter ~= "Premium") and ("  ·  " .. prem .. " premium") or "") .. "  ·  drag, scroll or use ← →"
		syncChips()
		layout(true)
	end
	rebuild()

	-- Input: keys, wheel, drag/swipe
	local function active() return page.Visible and window.Main and window.Main.Visible and window.Screen and window.Screen.Enabled ~= false end
	local conns = window._conns or {}
	table.insert(conns, UserInputService.InputBegan:Connect(function(input, gp)
		if gp or not active() then return end
		if input.KeyCode == Enum.KeyCode.Left then go(current - 1)
		elseif input.KeyCode == Enum.KeyCode.Right then go(current + 1)
		elseif input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KeypadEnter then
			if currentAction then task.spawn(currentAction) end
		end
	end))
	local dragStart
	stage.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragStart = input.Position.X end
	end)
	stage.InputEnded:Connect(function(input)
		if dragStart and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			local dx = input.Position.X - dragStart
			dragStart = nil
			if math.abs(dx) > 40 then go(current + (dx < 0 and 1 or -1)) end
		end
	end)
	stage.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then go(current + (input.Position.Z < 0 and 1 or -1)) end
	end)
	stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() layout(true) end)

	task.defer(function() layout(true) end)
	tab.Go = go
	tab.SetFilter = function(name)
		if chips[name] and filter ~= name then filter = name rebuild() end
	end
	return tab
end

-- ═══════════════════════════════════════════════════════════════════════
-- Changelog tab (reads changelog.json from the repo)
-- ═══════════════════════════════════════════════════════════════════════
function Hub.LoadChangelog()
	if Hub._changelog then return Hub._changelog end
	local list
	local body = Hub.HttpGet(bust(Hub.CHANGELOG_URL))
	if body then
		local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
		if ok and type(data) == "table" then list = data.entries or data end
	end
	if type(list) ~= "table" then list = {} end
	table.sort(list, function(a, b) return tostring(a.date or "") > tostring(b.date or "") end)
	Hub._changelog = list
	return list
end

function Hub.ChangelogTab(window)
	local entries = Hub.LoadChangelog()
	local tab = window:AddTab("Changelog", "Changelog")
	if #entries == 0 then
		local s = tab:Section("Changelog", "Left")
		s:Label("Could not load the changelog right now. Updates are also posted in the Discord.")
		return tab
	end
	local p = Hub.LoadProfile()
	local seen = tostring(p.seenChangelog or "")
	local newest = tostring(entries[1].date or "")
	local unseen = 0
	for _, e in ipairs(entries) do if tostring(e.date or "") > seen then unseen += 1 end end
	if unseen > 0 and tab.SetBadge then pcall(function() tab:SetBadge(unseen > 9 and "9+" or unseen) end) end
	local function markSeen()
		if unseen == 0 then return end
		unseen = 0
		p.seenChangelog = newest
		Hub.SaveProfile()
		if tab.SetBadge then pcall(function() tab:SetBadge(nil) end) end
	end
	if tab.Button then tab.Button.MouseButton1Click:Connect(markSeen) end

	for i, e in ipairs(entries) do
		if i > 20 then break end
		local isNew = tostring(e.date or "") > seen
		local title = (fmtDay(e.date) or "Update") .. "  ·  " .. tostring(e.title or "Update") .. (isNew and "  (new)" or "")
		local s = tab:Section(title, (i % 2 == 1) and "Left" or "Right")
		if e.game then s:Label(string.upper(tostring(e.game)), "accent") end
		for _, item in ipairs(type(e.items) == "table" and e.items or {}) do
			s:Label("• " .. tostring(item))
		end
	end
	return tab
end

-- ═══════════════════════════════════════════════════════════════════════
-- Zentynal profile (saved on this device only)
-- ═══════════════════════════════════════════════════════════════════════
local PROFILE_DIR, PROFILE_FILE = "Zentynal", "Zentynal/profile.json"
local function libMask(name)
	name = tostring(name or "")
	if #name <= 2 then return name end
	return name:sub(1, 2) .. string.rep("*", math.min(#name - 2, 12))
end

function Hub.LoadProfile()
	if Hub._profile then return Hub._profile end
	local p
	pcall(function()
		if isFn(isfile) and isfile(PROFILE_FILE) then p = HttpService:JSONDecode(readfile(PROFILE_FILE)) end
	end)
	if type(p) ~= "table" then p = {} end
	if p.mask == nil then p.mask = true end
	p.sessions = tonumber(p.sessions) or 0
	p.first = tonumber(p.first) or os.time()
	Hub._profile = p
	return p
end

function Hub.SaveProfile()
	local p = Hub.LoadProfile()
	pcall(function()
		if isFn(makefolder) and isFn(isfolder) and not isfolder(PROFILE_DIR) then makefolder(PROFILE_DIR) end
		if isFn(writefile) then writefile(PROFILE_FILE, HttpService:JSONEncode(p)) end
	end)
end

-- one session per launch (teleport re-runs within a minute are not counted twice)
local function countSession()
	local p = Hub.LoadProfile()
	if Hub._counted then return end
	Hub._counted = true
	local now = os.time()
	if not p.last or now - (tonumber(p.last) or 0) > 60 then p.sessions += 1 end
	p.last = now
	Hub.SaveProfile()
end

function Hub.ShownName()
	local p = Hub.LoadProfile()
	return p.mask and libMask(LocalPlayer.Name) or LocalPlayer.Name
end

local nameLabels = setmetatable({}, { __mode = "k" }) -- label -> prefix
local maskListeners = {}
local function refreshNames()
	for l, prefix in pairs(nameLabels) do
		if l.Parent then pcall(function() l.Text = prefix .. Hub.ShownName() end) end
	end
	for _, fn in ipairs(maskListeners) do pcall(fn, Hub.LoadProfile().mask) end
end

function Hub.SetMask(v)
	local p = Hub.LoadProfile()
	v = v and true or false
	if p.mask == v then return end
	p.mask = v
	Hub.SaveProfile()
	refreshNames()
end

-- Theme, accent colour and UI scale (saved in the profile on this device)
local function toRGB(c) return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) } end
local function fromRGB(t)
	if type(t) == "table" and tonumber(t[1]) and tonumber(t[2]) and tonumber(t[3]) then
		return Color3.fromRGB(math.clamp(t[1], 0, 255), math.clamp(t[2], 0, 255), math.clamp(t[3], 0, 255))
	end
end
-- dark text on light accents so buttons stay readable
local function textOn(c)
	return (0.299 * c.R + 0.587 * c.G + 0.114 * c.B) > 0.62 and Color3.fromRGB(14, 14, 18) or Color3.fromRGB(255, 255, 255)
end

function Hub.ApplySavedTheme()
	local lib = Hub.lib
	if not lib then return end
	local p = Hub.LoadProfile()
	local presets = lib.Presets or {}
	if type(p.theme) == "string" and p.theme ~= "Zentynal" and presets[p.theme] then
		if presets.Zentynal then lib.SetTheme(presets.Zentynal) end
		lib.SetTheme(presets[p.theme])
	end
	local a = fromRGB(p.accent)
	if a then lib.SetTheme({ accent = a, accentText = textOn(a) }) end
end

function Hub.SetThemePreset(name)
	local lib = Hub.lib
	local presets = lib and lib.Presets or {}
	if not presets[name] then return end
	local p = Hub.LoadProfile()
	p.theme = name
	p.accent = nil
	Hub.SaveProfile()
	if presets.Zentynal then lib.SetTheme(presets.Zentynal) end
	lib.SetTheme(presets[name])
end

function Hub.SetAccent(c)
	if typeof(c) ~= "Color3" or not Hub.lib then return end
	local p = Hub.LoadProfile()
	p.accent = toRGB(c)
	Hub.SaveProfile()
	Hub.lib.SetTheme({ accent = c, accentText = textOn(c) })
end

function Hub.ResetTheme()
	local p = Hub.LoadProfile()
	p.theme, p.accent = nil, nil
	Hub.SaveProfile()
	if Hub.lib then
		local presets = Hub.lib.Presets or {}
		Hub.lib.SetTheme(presets.Zentynal or Hub.Theme)
	end
end

local scaleSaveQueued = false
function Hub.SetScale(window, pct)
	pct = math.clamp(tonumber(pct) or 100, 60, 140)
	pcall(function() window:SetScale(pct / 100) end)
	Hub.LoadProfile().scale = pct
	if not scaleSaveQueued then
		scaleSaveQueued = true
		task.delay(1, function() scaleSaveQueued = false Hub.SaveProfile() end)
	end
end

-- days since 1970-01-01 for a UTC civil date
local function daysFromCivil(y, m, d)
	y = (m <= 2) and (y - 1) or y
	local era = math.floor(y / 400)
	local yoe = y - era * 400
	local mp = (m + 9) % 12
	local doy = math.floor((153 * mp + 2) / 5) + d - 1
	local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
	return era * 146097 + doe - 719468
end

local function expiryEpoch(v)
	if v == nil then return nil end
	local n = tonumber(v)
	if n then return n > 1e11 and math.floor(n / 1000) or n end
	local y, mo, d, h, mi, s = tostring(v):match("(%d+)%-(%d+)%-(%d+)[T ](%d+):(%d+):(%d+)")
	if not y then return nil end
	local t = daysFromCivil(tonumber(y), tonumber(mo), tonumber(d)) * 86400 + tonumber(h) * 3600 + tonumber(mi) * 60 + tonumber(s)
	local sign, oh, om = tostring(v):match("([%+%-])(%d%d):?(%d%d)$")
	if sign then
		local off = tonumber(oh) * 3600 + tonumber(om) * 60
		t = sign == "+" and (t - off) or (t + off)
	end
	return t
end

function Hub.KeyTimeLeft()
	local z = ENV.Zentynal or {}
	local exp = expiryEpoch(z.expires_at)
	if not exp then
		return (string.lower(tostring(z.tier or "free")) == "premium") and "Lifetime" or "No expiry"
	end
	local left = exp - os.time()
	if left <= 0 then return "Expired" end
	local d, h, m = math.floor(left / 86400), math.floor(left % 86400 / 3600), math.floor(left % 3600 / 60)
	if d > 0 then return d .. "d " .. h .. "h" end
	if h > 0 then return h .. "h " .. m .. "m" end
	return math.max(m, 1) .. "m"
end

local TILE_H = 56
local function tile(parent, title, order, accentKey)
	local t = mk("Frame", { BorderSizePixel = 0, LayoutOrder = order, ClipsDescendants = true }, parent)
	corner(t, 10)
	paint(t, { BackgroundColor3 = "tile" })
	local st = mk("UIStroke", { Thickness = 1, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, t)
	paint(st, { Color = "stroke" })
	-- thin accent bar on the left edge
	local bar = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(0, 3, 1, -18), Position = UDim2.fromOffset(0, 9) }, t)
	corner(bar, 2)
	paint(bar, { BackgroundColor3 = accentKey or "accent" })
	local inner = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -26, 1, 0), Position = UDim2.fromOffset(14, 0) }, t)
	text(inner, { Text = string.upper(title), Size = 10, Font = Enum.Font.GothamBold, Color = "textMute", Box = UDim2.new(1, 0, 0, 12), Pos = UDim2.fromOffset(0, 11), Truncate = true })
	local v = text(inner, { Text = "...", Size = 15, Font = Enum.Font.GothamBold, Box = UDim2.new(1, 0, 0, 18), Pos = UDim2.fromOffset(0, 27), Truncate = true })
	t.MouseEnter:Connect(function() paint(st, { Color = accentKey or "accent" }) tween(st, { Transparency = 0.1 }, 0.15) end)
	t.MouseLeave:Connect(function() paint(st, { Color = "stroke" }) tween(st, { Transparency = 0.35 }, 0.15) end)
	return v, bar
end

-- Fills the Home "Welcome" section with the Zentynal profile card
function Hub.ProfileCard(window, home)
	local p = Hub.LoadProfile()
	local z = ENV.Zentynal or {}
	local premium = string.lower(tostring(z.tier or "free")) == "premium"
	local sec = home.Sections and home.Sections[1]
	if not sec or not sec.Body then return end
	-- rename header + clear the default welcome content
	for _, d in ipairs(sec.Instance:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text == "Welcome" then d.Text = "Profile" break end
	end
	for _, c in ipairs(sec.Body:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end

	-- header row: avatar + names + badges, name toggle on the right
	local top = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 68), LayoutOrder = 1 }, sec.Body)
	local ring = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(60, 60), Position = UDim2.fromOffset(0, 4) }, top)
	corner(ring, 30)
	paint(ring, { BackgroundColor3 = premium and "warn" or "accent" })
	local av = mk("ImageLabel", { BorderSizePixel = 0, Size = UDim2.fromOffset(54, 54), Position = UDim2.fromOffset(3, 3), Image = "" }, ring)
	corner(av, 27)
	paint(av, { BackgroundColor3 = "panelAlt" })
	-- online dot
	local dot = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(44, 44), ZIndex = 3 }, ring)
	corner(dot, 7)
	paint(dot, { BackgroundColor3 = "good" })
	local dotSt = mk("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, dot)
	paint(dotSt, { Color = "panel" })
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if ok and img then av.Image = img end
	end)
	local RW = 90 -- room for the toggle on the right
	local disp = text(top, { Text = LocalPlayer.DisplayName, Size = 17, Font = Enum.Font.GothamBlack, Pos = UDim2.fromOffset(74, 6), Box = UDim2.new(1, -74 - RW, 0, 20), Truncate = true })
	local user = text(top, { Text = "@" .. Hub.ShownName(), Size = 12, Font = Enum.Font.GothamMedium, Color = "textDim", Pos = UDim2.fromOffset(74, 27), Box = UDim2.new(1, -74 - RW, 0, 15), Truncate = true })
	nameLabels[user] = "@"
	local function syncDisp()
		local masked = Hub.LoadProfile().mask
		disp.Text = (masked and LocalPlayer.DisplayName == LocalPlayer.Name) and libMask(LocalPlayer.DisplayName) or LocalPlayer.DisplayName
	end
	syncDisp()
	table.insert(maskListeners, syncDisp)
	local badges = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -74, 0, 22), Position = UDim2.fromOffset(74, 45) }, top)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, badges)
	pill(badges, "ZENTYNAL", "accent", 1)
	pill(badges, premium and "PREMIUM" or "FREE", premium and "warn" or "textDim", 2)

	local tb, bl = button(top, { Text = "", Bg = "panelAlt", Fg = "textDim", Box = UDim2.fromOffset(82, 26), Pos = UDim2.new(1, -82, 0, 6), Radius = 13, Callback = function()
		Hub.SetMask(not Hub.LoadProfile().mask)
	end })
	bl.TextSize = 11
	local tbSt = mk("UIStroke", { Thickness = 1, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, tb)
	paint(tbSt, { Color = "stroke" })
	local function syncBtn(masked) bl.Text = masked and "Show name" or "Hide name" end
	syncBtn(p.mask)
	table.insert(maskListeners, syncBtn)

	-- divider
	local div = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 1), LayoutOrder = 2, BackgroundTransparency = 0.3 }, sec.Body)
	paint(div, { BackgroundColor3 = "stroke" })

	-- stat tiles: 2 columns on phones, 4 on wide cards. Height is set in code
	-- because AutomaticSize mis-measures inside the window's UIScale.
	local GAP = 8
	local grid = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TILE_H * 2 + GAP), LayoutOrder = 3 }, sec.Body)
	local gl = mk("UIGridLayout", { CellSize = UDim2.new(0.5, -GAP / 2, 0, TILE_H), CellPadding = UDim2.fromOffset(GAP, GAP), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local function fitGrid()
		local sc = pageScale(window)
		local w = grid.AbsoluteSize.X / sc
		local cols = (w >= 560) and 4 or 2
		gl.CellSize = UDim2.new(1 / cols, -GAP * (cols - 1) / cols, 0, TILE_H)
		local rows = math.ceil(4 / cols)
		grid.Size = UDim2.new(1, 0, 0, rows * TILE_H + (rows - 1) * GAP)
	end
	grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitGrid)
	task.defer(fitGrid)

	local tPlan = tile(grid, "Plan", 1, premium and "warn" or "accent")
	local tKey, keyBar = tile(grid, "Key time left", 2)
	local tSess = tile(grid, "Sessions", 3)
	local tSince = tile(grid, "Member since", 4)
	tPlan.Text = premium and "Premium" or "Free"
	paint(tPlan, { TextColor3 = premium and "warn" or "text" })
	tSess.Text = tostring(p.sessions)
	local okD, since = pcall(function() return DateTime.fromUnixTimestamp(p.first):FormatLocalTime("ll", "en-us") end)
	tSince.Text = okD and since or "Today"
	local function tickKey()
		local s = Hub.KeyTimeLeft()
		tKey.Text = s
		local exp = expiryEpoch(z.expires_at)
		local left = exp and (exp - os.time())
		local key = "text"
		if s == "Expired" then key = "bad"
		elseif left and left < 3 * 3600 then key = "warn" end
		paint(tKey, { TextColor3 = key })
		paint(keyBar, { BackgroundColor3 = (key == "text") and "accent" or key })
	end
	tickKey()
	task.spawn(function()
		while sec.Body.Parent do task.wait(30) pcall(tickKey) end
	end)

	-- fade the card in once
	for i, c in ipairs(grid:GetChildren()) do
		if c:IsA("Frame") then
			c.BackgroundTransparency = 1
			task.delay(0.04 * i, function() pcall(tween, c, { BackgroundTransparency = 0 }, 0.3) end)
		end
	end
end

-- Sidebar footer name follows the mask setting too
local function hookFooterName(window)
	local main = window.Main
	if not main then return end
	local masked = libMask(LocalPlayer.Name)
	for _, d in ipairs(main:GetDescendants()) do
		if d:IsA("TextLabel") and (d.Text == masked or d.Text == LocalPlayer.Name) then
			nameLabels[d] = ""
			d.Text = Hub.ShownName()
		end
	end
end

-- ═══════════════════════════════════════════════════════════════════════
-- "Your key" card on Home (no HWID reset here on purpose)
-- ═══════════════════════════════════════════════════════════════════════
local PLAN_NAMES = { ["1week"] = "1 Week", ["1month"] = "1 Month", lifetime = "Lifetime" }
local function savedKey()
	local k
	pcall(function()
		if isFn(isfile) and isFn(readfile) and isfile("Zentynal/key.txt") then k = (readfile("Zentynal/key.txt"):gsub("%s+", "")) end
	end)
	if k == "" then k = nil end
	return k
end
local function maskKey(k)
	if not k then return "Not saved" end
	if #k <= 9 then return string.rep("*", #k) end
	return k:sub(1, 5) .. "****" .. k:sub(-4)
end

function Hub.KeyCard(window, home)
	local z = ENV.Zentynal or {}
	local premium = string.lower(tostring(z.tier or "free")) == "premium"
	local key = savedKey()
	local sec = home:Section("Your key", "Right")
	if not sec or not sec.Body then return end

	local grid = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 }, sec.Body)
	mk("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 44), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local tPlan = tile(grid, "Plan", 1)
	local tKey = tile(grid, "Key", 2)
	local tExp = tile(grid, "Expires", 3)
	local tDev = tile(grid, "Device", 4)

	local planName = PLAN_NAMES[string.lower(tostring(z.plan or ""))]
	tPlan.Text = premium and ("Premium" .. (planName and (" · " .. planName) or "")) or "Free"
	paint(tPlan, { TextColor3 = premium and "warn" or "text" })
	tKey.Text = maskKey(key)
	tDev.Text = premium and "Locked to this device" or "This device"

	local exp = expiryEpoch(z.expires_at)
	local function tickExp()
		if not exp then
			tExp.Text = premium and "Never" or "No expiry"
			paint(tExp, { TextColor3 = "text" })
			return
		end
		local left = exp - os.time()
		local okD, when = pcall(function() return DateTime.fromUnixTimestamp(exp):FormatLocalTime("ll", "en-us") end)
		tExp.Text = (okD and when or "?") .. "  (" .. Hub.KeyTimeLeft() .. ")"
		paint(tExp, { TextColor3 = (left <= 0 and "bad") or (left < 3 * 86400 and "warn") or "text" })
	end
	tickExp()
	task.spawn(function()
		while sec.Body.Parent do task.wait(30) pcall(tickExp) end
	end)

	local row = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 2 }, sec.Body)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, row)
	if key then
		button(row, { Text = "Copy key", Bg = "panelAlt", Fg = "text", Box = UDim2.fromOffset(110, 30), Radius = 15, Order = 1, Callback = function()
			if copy(key) then
				window:Notify({ Title = "Key", Content = "Key copied. Don't share it: it's locked to your device.", Duration = 5 })
			else
				window:Notify({ Title = "Key", Content = "Your executor can't copy to the clipboard.", Duration = 5 })
			end
		end })
	end
	local expiring = exp and (exp - os.time()) < 3 * 86400
	if not premium or expiring then
		button(row, { Text = premium and "Renew premium" or "Get premium", Bg = "warn", Fg = "accentText", Box = UDim2.fromOffset(140, 30), Radius = 15, Order = 2, Callback = function()
			copy(Hub.DISCORD)
			window:Notify({ Title = "Premium", Content = "Discord invite copied. Buy a key in #buy-premium.", Duration = 6 })
		end })
	end
	return sec
end

-- ═══════════════════════════════════════════════════════════════════════
-- Public entry points
-- ═══════════════════════════════════════════════════════════════════════
-- opts: Game (string), Supported (bool, default true), Size (UDim2), ToggleKey, Changelog ({string}), Lib (already-loaded library)
function Hub.Create(opts)
	opts = opts or {}
	local lib = opts.Lib and Hub.UseLib(opts.Lib) or Hub.LoadLib()
	local z = ENV.Zentynal or {}
	local premium = string.lower(tostring(z.tier or "free")) == "premium"
	local supported = opts.Supported ~= false
	local window = lib.CreateWindow({
		Title = "Zentynal",
		Subtitle = supported and tostring(opts.Game or "Hub") or "Not supported",
		Discord = Hub.DISCORD,
		Plan = premium and "Premium" or "Free",
		Size = opts.Size or UDim2.fromOffset(860, 560),
		ToggleKey = opts.ToggleKey or Enum.KeyCode.RightShift,
		Logo = "Z",
		Version = Hub.Version,
	})
	Hub.Polish(window)
	local home = window:BuildHome({
		Discord = Hub.DISCORD,
		Group = "Hub",
		Changelog = opts.Changelog,
		FreeText = "You're on the free key. Premium skips the key system and unlocks extra features.",
	})
	countSession()
	pcall(Hub.ProfileCard, window, home)
	pcall(Hub.KeyCard, window, home)
	pcall(hookFooterName, window)
	local gamesTab = Hub.GamesTab(window)
	pcall(Hub.ChangelogTab, window)
	local savedScale = tonumber(Hub.LoadProfile().scale)
	if savedScale and savedScale ~= 100 then pcall(function() window:SetScale(savedScale / 100) end) end
	if not supported then Hub.UnsupportedBanner(window, home, gamesTab) end
	window:SelectTab(home)
	window.Hub = Hub
	return window, lib
end

-- Same controls as the library's Interface section, but theme, accent and scale are saved
local function compactNow()
	local cam = workspace.CurrentCamera
	local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if vs.X > 0 and (vs.X < 820 or vs.Y < 500) then return true end
	return UserInputService.TouchEnabled == true and UserInputService.KeyboardEnabled ~= true
end

function Hub.InterfaceSection(window, tab)
	local lib = Hub.lib
	local presets = lib.Presets or {}
	local p = Hub.LoadProfile()
	local s = tab:Section("Interface")
	local names = {}
	for n in pairs(presets) do names[#names + 1] = n end
	table.sort(names)
	local current = (type(p.theme) == "string" and presets[p.theme]) and p.theme or "Zentynal"
	local picker, dd
	local function syncPicker()
		if picker and picker.Set and THEME then pcall(function() picker:Set(THEME.accent, true) end) end
	end
	dd = s:Dropdown({ Text = "Theme", Options = names, Default = current, Callback = function(v)
		if v == current then return end
		current = v
		Hub.SetThemePreset(v)
		syncPicker()
	end })
	picker = s:ColorPicker({ Text = "Accent color", Default = (THEME and THEME.accent) or Hub.Theme.accent, Callback = function(c) Hub.SetAccent(c) end })
	s:Slider({ Text = "UI Scale", Min = 60, Max = 140, Default = tonumber(p.scale) or 100, Format = "%d%%", Increment = 5, Callback = function(v) Hub.SetScale(window, v) end })
	s:Toggle({ Text = "Compact Sidebar", Default = compactNow(), Callback = function(v) window:SetSidebar(not v) end })
	s:Keybind({ Text = "Toggle UI Key", Default = window.ToggleKey, Changed = function(k) if k then window.ToggleKey = k end end })
	s:Button({ Text = "Reset theme", Callback = function()
		Hub.ResetTheme()
		current = "Zentynal"
		if dd and dd.Set then pcall(function() dd:Set("Zentynal", true) end) end
		syncPicker()
		window:Notify({ Title = "Theme", Content = "Back to the default Zentynal theme.", Duration = 4 })
	end })
	s:Label("Theme, accent color and UI scale are saved on this device.")
	return s
end

function Hub.AddSettings(window)
	window:AddGroup("Settings")
	local tab = window:AddTab("Settings", "Settings")
	local okI = pcall(Hub.InterfaceSection, window, tab)
	if not okI then window:BuildInterface(tab) end
	local pr = tab:Section("Profile", "Right")
	local syncing = false
	local tg = pr:Toggle({ Text = "Mask my username", Default = Hub.LoadProfile().mask, Callback = function(v)
		if syncing then return end
		Hub.SetMask(v)
	end })
	table.insert(maskListeners, function(m)
		if tg and tg.Set then syncing = true pcall(function() tg:Set(m) end) syncing = false end
	end)
	pr:Label("Saved on this device. Hides your Roblox username in the hub for screenshots and streams.")
	local c = tab:Section("Community", "Right")
	c:Label("Updates, new games, bug reports and suggestions all happen in the Discord.")
	c:Button({ Text = "Copy Discord Invite", Callback = function()
		copy(Hub.DISCORD)
		window:Notify({ Title = "Discord", Content = "Invite copied. Paste it in your browser to join.", Duration = 5 })
	end })
	return tab
end

-- Window shown by the loader when the current game has no script yet
function Hub.Unsupported(opts)
	opts = opts or {}
	opts.Supported = false
	local window, lib = Hub.Create(opts)
	Hub.AddSettings(window)
	window:Notify({ Title = "Zentynal", Content = "This game isn't supported yet. Join the Discord to request it.", Duration = 6 })
	return window, lib
end

ENV.ZentynalHub = Hub
return Hub
