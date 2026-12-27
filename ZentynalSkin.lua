--[[
	Zentynal Skin  v0.1  (test build)
	Gives the hub per-game banners on every tab, like Zero Hub.

	* Looks up the current game in games.json (by place id).
	* Art comes from the game's `art` list in games.json (rbxassetid://, rbxthumb://, or https image link),
	  otherwise from the game's own Roblox screenshots, downloaded at runtime.
	* Every tab a game script adds gets a banner card at the top of its left column. Tabs show different screenshots.
	* Optional per-game keys in games.json:  "accent": "#34d399"  and  "tabArt": { "Farm": "rbxassetid://123" }
	* Hub tabs (Info, Games, Changelog, Settings) are left alone; Home gets a game hero banner.
	Nothing here touches the game's own GUI.
]]

local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local ENV = (type(getgenv) == "function" and getgenv()) or _G
local function isFn(x) return type(x) == "function" end

local Skin = { Version = "0.1.0", Banners = {} }

local ART_DIR = "Zentynal/art"
local SKIP = { Home = true, Info = true, Games = true, Changelog = true, Settings = true }

local function mk(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props or {}) do i[k] = v end
	if parent then i.Parent = parent end
	return i
end

local function toColor(v)
	if typeof(v) == "Color3" then return v end
	if type(v) == "string" then
		local h = v:gsub("#", "")
		if #h == 6 then
			local r, g, b = tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16)
			if r and g and b then return Color3.fromRGB(r, g, b) end
		end
	elseif type(v) == "table" and #v >= 3 then
		return Color3.fromRGB(v[1], v[2], v[3])
	end
end

local function customAsset(path)
	local f = (isFn(getcustomasset) and getcustomasset) or (isFn(getsynasset) and getsynasset)
	if not f then return nil end
	local ok, id = pcall(f, path)
	return ok and id or nil
end

local function ensureDir()
	if not (isFn(makefolder) and isFn(isfolder)) then return false end
	pcall(function()
		if not isfolder("Zentynal") then makefolder("Zentynal") end
		if not isfolder(ART_DIR) then makefolder(ART_DIR) end
	end)
	return true
end

-- Turns an art source into something an ImageLabel can show. Returns nil if it can't.
function Skin.Resolve(src, key)
	if type(src) ~= "string" or src == "" then return nil end
	if src:match("^rbxassetid://") or src:match("^rbxthumb://") or src:match("^rbxasset://") then return src end
	if tonumber(src) then return "rbxassetid://" .. src end
	if src:match("^https?://") then
		if not (ensureDir() and isFn(writefile) and isFn(isfile)) then return nil end
		local path = ART_DIR .. "/" .. key .. ".png"
		if not isfile(path) then
			local ok, body = pcall(function() return game:HttpGet(src, true) end)
			if not ok or type(body) ~= "string" or #body < 100 then return nil end
			pcall(writefile, path, body)
		end
		return customAsset(path)
	end
	return nil
end

-- The current game's own Roblox screenshots (needs an executor that can write files)
local function fetchRobloxArt()
	local out = {}
	local uid = game.GameId
	if not uid or uid == 0 then return out end
	local url = ("https://thumbnails.roblox.com/v1/games/multiget/thumbnails?universeIds=%d&countPerUniverse=8&defaults=false&size=768x432&format=Png&isCircular=false"):format(uid)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if not ok then return out end
	local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok2 or type(data) ~= "table" or not data.data or not data.data[1] then return out end
	for i, t in ipairs(data.data[1].thumbnails or {}) do
		if t.state == "Completed" and t.imageUrl then
			local img = Skin.Resolve(t.imageUrl, uid .. "_" .. i)
			if img then out[#out + 1] = img end
		end
	end
	return out
end

local function findGame(Hub)
	local ok, games = pcall(Hub.LoadGames)
	if not ok or type(games) ~= "table" then return nil end
	local list = games.games or games
	local pid = game.PlaceId
	for _, g in ipairs(list) do
		if g.place_id == pid then return g end
		for _, p in ipairs(g.place_ids or {}) do if p == pid then return g end end
	end
end

local function buildBanner(lib, tab, o)
	local T = lib.Theme
	local accent = o.Accent or T.accent
	local card = mk("Frame", { Name = "GameBanner", BorderSizePixel = 0, BackgroundColor3 = T.panel, Size = UDim2.new(1, 0, 0, o.Height or 84),
		LayoutOrder = 0, ClipsDescendants = true }, tab.Left)
	mk("UICorner", { CornerRadius = UDim.new(0, 12) }, card)
	local st = mk("UIStroke", { Thickness = 1, Color = T.stroke, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)

	-- fallback fill (visible until art loads, or when there is none)
	local fill = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, card)
	mk("UIGradient", { Rotation = 20, Color = ColorSequence.new(accent:Lerp(Color3.new(0, 0, 0), 0.55), T.panel) }, fill)

	local img = mk("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop,
		Image = "", ImageTransparency = 1, ZIndex = 2 }, card)

	-- readability shade: dark where the title sits
	local shade = mk("Frame", { BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 3 }, card)
	mk("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.55, 0.55), NumberSequenceKeypoint.new(1, 0.9) }) }, shade)

	local bar = mk("Frame", { BorderSizePixel = 0, Size = UDim2.new(0, 3, 0, 30), Position = UDim2.new(0, 12, 0.5, -15), BackgroundColor3 = accent, ZIndex = 5 }, card)
	mk("UICorner", { CornerRadius = UDim.new(0, 2) }, bar)

	local title = mk("TextLabel", { BackgroundTransparency = 1, Text = string.upper(tostring(o.Title or tab.Name)), Font = Enum.Font.GothamBlack, TextSize = 24,
		TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(24, 14), Size = UDim2.new(1, -36, 0, 30),
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, card)
	mk("UIStroke", { Thickness = 1.2, Transparency = 0.5, Color = Color3.new(0, 0, 0) }, title)
	mk("TextLabel", { BackgroundTransparency = 1, Text = o.Subtitle or "", Font = Enum.Font.GothamMedium, TextSize = 12,
		TextColor3 = Color3.fromRGB(225, 225, 232), TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(24, 46), Size = UDim2.new(1, -36, 0, 16),
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 5 }, card)

	local b = { Card = card, Image = img, Fill = fill, Bar = bar, Tab = tab, Accent = accent, Explicit = o.Explicit }
	function b:SetImage(id)
		if not id or id == "" then return end
		img.Image = id
		TweenService:Create(img, TweenInfo.new(0.35), { ImageTransparency = 0 }):Play()
		fill.Visible = false
	end
	function b:Recolor()
		local t = lib.Theme
		if not self.Fixed then bar.BackgroundColor3 = t.accent end
		card.BackgroundColor3 = t.panel
		st.Color = t.stroke
	end
	table.insert(Skin.Banners, b)
	return b
end

function Skin.Install(Hub)
	if Hub._skinInstalled then return Hub end
	Hub._skinInstalled = true
	local origCreate = Hub.Create

	function Hub.Create(opts)
		local window, lib = origCreate(opts)
		local ok, err = pcall(Skin.Apply, Hub, window, lib, opts or {})
		if not ok then warn("[Zentynal Skin] " .. tostring(err)) end
		return window, lib
	end
	return Hub
end

function Skin.Apply(Hub, window, lib, opts)
	local entry = findGame(Hub)
	local artList, tabArt = {}, {}
	local fixedAccent

	if entry then
		for _, a in ipairs(entry.art or {}) do artList[#artList + 1] = a end
		for k, v in pairs(entry.tabArt or {}) do tabArt[string.lower(k)] = v end
		fixedAccent = toColor(entry.accent)
	end

	-- per-game accent, but never over a theme the user chose themselves
	if fixedAccent then
		local p = Hub.LoadProfile and Hub.LoadProfile() or {}
		if not p.theme and not p.accent then
			pcall(lib.SetTheme, { accent = fixedAccent })
		end
	end

	local gameName = tostring(opts.Game or (entry and entry.name) or "Game")
	local order = 0
	local resolved = {}
	local pending = {}

	local function imageFor(banner, idx)
		if banner.Explicit then
			return Skin.Resolve(banner.Explicit, "tab_" .. game.PlaceId .. "_" .. string.lower(banner.Tab.Name))
		end
		if #resolved > 0 then return resolved[((idx - 1) % #resolved) + 1] end
	end

	local function attach(tab, o)
		o = o or {}
		order = order + 1
		local idx = order
		local explicit = o.Image or tabArt[string.lower(tab.Name)]
		local banner = buildBanner(lib, tab, {
			Title = o.Title or tab.Name,
			Subtitle = o.Subtitle or gameName,
			Height = o.Height,
			Explicit = explicit,
			Accent = fixedAccent,
		})
		banner.Fixed = fixedAccent ~= nil
		banner.Index = idx
		tab.Banner = banner
		function tab:SetBanner(src)
			banner.Explicit = src
			local id = Skin.Resolve(src, "tab_" .. string.lower(tab.Name))
			if id then banner:SetImage(id) end
		end
		task.spawn(function()
			if explicit then
				banner:SetImage(imageFor(banner, idx))
			else
				table.insert(pending, banner)
				if #resolved > 0 then banner:SetImage(imageFor(banner, idx)) end
			end
		end)
		return banner
	end

	-- game tabs added after the hub is created
	local origAddTab = window.AddTab
	window.AddTab = function(self, name, icon, o)
		local tab = origAddTab(self, name, icon, o)
		if not SKIP[tostring(name)] and not (o and o.NoBanner) then
			local ok, e = pcall(attach, tab, o)
			if not ok then warn("[Zentynal Skin] banner failed: " .. tostring(e)) end
		end
		return tab
	end

	-- Home gets a hero banner with the game name
	for _, t in ipairs(window.Tabs or {}) do
		if t.Name == "Home" then
			pcall(attach, t, { Title = gameName, Subtitle = "Zentynal Hub", Height = 96 })
			break
		end
	end

	-- keep banner accents in step with theme changes
	local origSet = lib.SetTheme
	lib.SetTheme = function(...)
		local r = origSet(...)
		for _, b in ipairs(Skin.Banners) do pcall(b.Recolor, b) end
		return r
	end

	-- art loads in the background so the window opens immediately
	task.spawn(function()
		for _, a in ipairs(artList) do
			local id = Skin.Resolve(a, "game_" .. game.PlaceId .. "_" .. (#resolved + 1))
			if id then resolved[#resolved + 1] = id end
		end
		if #resolved == 0 then
			local ok, list = pcall(fetchRobloxArt)
			if ok then for _, id in ipairs(list) do resolved[#resolved + 1] = id end end
		end
		for _, b in ipairs(pending) do
			local id = imageFor(b, b.Index)
			if id then b:SetImage(id) end
		end
	end)

	window.Skin = Skin
end

ENV.ZentynalSkin = Skin
return Skin
