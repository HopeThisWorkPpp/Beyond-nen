--[[
	Zentynal Skin  v0.2  (test build)
	Gives the hub per-game banners on every tab, like Zero Hub.

	* Looks up the current game in games.json (by place id).
	* Art comes from the game's `art` list in games.json (rbxassetid://, rbxthumb://, or https image link),
	  otherwise from the game's own Roblox screenshots, downloaded at runtime.
	* Every tab a game script adds gets a banner card at the top of its left column. Tabs show different screenshots.
	* v0.2: tab icons + banners are matched by tab name to images found in the game's own GUI (PlayerGui).
	* Optional per-game keys in games.json:  "accent": "#34d399",  "tabArt": { "Farm": "rbxassetid://123" },  "tabIcons": { "Farm": "rbxassetid://456" }
	* Hub tabs (Info, Games, Changelog, Settings) are left alone; Home gets a game hero banner.
	Nothing here touches the game's own GUI.
]]

local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local ENV = (type(getgenv) == "function" and getgenv()) or _G
local function isFn(x) return type(x) == "function" end

local Skin = { Version = "0.2.0", Banners = {} }
local LocalPlayer = game:GetService("Players").LocalPlayer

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


-- ── Game image harvest (no getgc/hooks: only reads the game's own GUI, works on Delta) ──────────
local STOP = { frame = 1, image = 1, icon = 1, img = 1, button = 1, btn = 1, holder = 1, main = 1, template = 1, content = 1, list = 1, scroll = 1, scrolling = 1, label = 1, container = 1, bg = 1, background = 1, the = 1, and_ = 1 }

local function hintOf(d)
	local parts, n, cur = {}, 0, d
	while cur and n < 4 do
		parts[#parts + 1] = cur.Name
		cur = cur.Parent
		n = n + 1
	end
	return string.lower(table.concat(parts, " "))
end

local function harvestGameImages()
	local list, seen = {}, {}
	local roots = {}
	local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then roots[#roots + 1] = pg end
	local count = 0
	for _, root in ipairs(roots) do
		for _, d in ipairs(root:GetDescendants()) do
			count = count + 1
			if count % 400 == 0 then task.wait() end
			if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and type(d.Image) == "string" and d.Image:match("^rbxassetid://%d+") then
				local inHub = false
				pcall(function() inHub = d:FindFirstAncestor("ZentynalWindow") ~= nil or d:FindFirstAncestor("ZentynalKey") ~= nil end)
				local key = d.Image .. "|" .. tostring(d.ImageRectOffset) .. tostring(d.ImageRectSize)
				if not inHub and not seen[key] then
					seen[key] = true
					local sz = d.AbsoluteSize
					list[#list + 1] = {
						image = d.Image, hint = hintOf(d), w = sz.X, h = sz.Y,
						rectOff = d.ImageRectOffset, rectSize = d.ImageRectSize,
					}
				end
			end
		end
	end
	return list
end

local function words(s)
	local w = {}
	for x in string.lower(tostring(s)):gmatch("%a%a%a+") do if not STOP[x] then w[#w + 1] = x end end
	return w
end

-- best harvested image for a tab name. kind = "icon" (small) or "banner" (wide)
local function matchImage(harvest, tabName, kind)
	local ws = words(tabName)
	local best, bestScore
	for _, e in ipairs(harvest) do
		local wide = e.w >= 140 and e.w >= e.h * 1.3
		local small = e.w <= 110 and e.h <= 110 and e.w >= 12
		if (kind == "icon" and small) or (kind == "banner" and wide) then
			local score = 0
			for _, w in ipairs(ws) do
				if e.hint:find(w, 1, true) then score = score + 2 end
				-- singular/plural: "eggs" matches "egg"
				if #w > 3 and w:sub(-1) == "s" and e.hint:find(w:sub(1, -2), 1, true) then score = score + 2 end
			end
			if kind == "icon" and e.hint:find("icon", 1, true) then score = score + 0.5 end
			if score > 0 and (not bestScore or score > bestScore) then best, bestScore = e, score end
		end
	end
	return best
end

local function setTabIcon(tab, entry, fallback)
	local back = tab._tileBack
	if not back then return end
	local old = back:FindFirstChild("SkinIcon")
	if old then old:Destroy() end
	local img = Instance.new("ImageLabel")
	img.Name = "SkinIcon"
	img.BackgroundTransparency = 1
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.fromScale(0.5, 0.5)
	img.Size = UDim2.fromOffset(22, 22)
	img.ScaleType = Enum.ScaleType.Fit
	img.ZIndex = 5
	if type(entry) == "table" then
		img.Image = entry.image
		if entry.rectSize and entry.rectSize.X > 0 then
			img.ImageRectOffset, img.ImageRectSize = entry.rectOff, entry.rectSize
		end
	else
		img.Image = entry
	end
	img.Parent = back
	if tab._icon then pcall(function() tab._icon.Visible = false end) end
	if tab._tile then pcall(function() tab._tile.Visible = false end) end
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

	-- Zero-style flat look (only when the user has not picked their own theme)
	do
		local p = Hub.LoadProfile and Hub.LoadProfile() or {}
		if not p.theme and not p.accent and not (entry and entry.accent) then
			pcall(lib.SetTheme, {
				bg = Color3.fromRGB(17, 17, 17), sidebar = Color3.fromRGB(21, 21, 21), panel = Color3.fromRGB(27, 27, 27),
				panelHi = Color3.fromRGB(38, 38, 38), panelAlt = Color3.fromRGB(42, 42, 42), tile = Color3.fromRGB(31, 31, 31),
				stroke = Color3.fromRGB(40, 40, 40), strokeHi = Color3.fromRGB(66, 66, 66),
				text = Color3.fromRGB(245, 245, 245), textDim = Color3.fromRGB(165, 165, 165), textMute = Color3.fromRGB(115, 115, 115),
				accent = Color3.fromRGB(236, 236, 240), accent2 = Color3.fromRGB(160, 160, 170), accentText = Color3.fromRGB(14, 14, 18),
				off = Color3.fromRGB(52, 52, 52),
			})
		end
	end

	local gameName = tostring(opts.Game or (entry and entry.name) or "Game")
	local harvest = {}
	local harvested = false
	local function paintTabIcon(tab)
		if SKIP[tostring(tab.Name)] and tab.Name ~= "Home" then return end
		local e = matchImage(harvest, tab.Name, "icon")
		local custom = entry and entry.tabIcons and entry.tabIcons[tab.Name]
		local id = custom and Skin.Resolve(custom, "icon_" .. game.PlaceId .. "_" .. string.lower(tab.Name))
		if id then setTabIcon(tab, id) elseif e then setTabIcon(tab, e) end
	end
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
		if harvested then pcall(paintTabIcon, tab) end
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
		-- the game's own images: tab icons + banners
		task.wait(1.5) -- let the game's GUI finish loading
		local okH, h = pcall(harvestGameImages)
		if okH and type(h) == "table" then harvest = h end
		harvested = true
		for _, t in ipairs(window.Tabs or {}) do pcall(paintTabIcon, t) end
		for _, b in ipairs(Skin.Banners) do
			if not b.Explicit and not b.Image.Image:match("%S") then
				local e = matchImage(harvest, b.Tab.Name, "banner")
				if e then b.Explicit = nil pcall(b.SetImage, b, e.image) end
			end
		end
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
			if id and b.Image.Image == "" then b:SetImage(id) end
		end
	end)

	window.Skin = Skin
end

ENV.ZentynalSkin = Skin
return Skin
