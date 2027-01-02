--[[
	Zentynal hub on the Supra UI (test build, branch ui-supra-style)

	UI: Supra UI by SupraStar1 (https://github.com/SupraStar1/supraUi), used with the author's permission.
	This file maps the existing Zentynal API (CreateWindow / AddTab / Section / Toggle / Slider / ...) onto Supra's
	Window > Page > Tab > Card > row layout, so game scripts keep working unchanged.

	Test:
		local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-supra-style/ui2/ZentynalHubSupra.lua"))()
		Hub.Create({ Game = "Test" })
]]

local ENV = (type(getgenv) == "function" and getgenv()) or _G
local Players = game:GetService("Players")

local REPO = (type(ENV.ZentynalRepo) == "string" and ENV.ZentynalRepo ~= "" and ENV.ZentynalRepo)
	or "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"
local SUPRA_URL = (type(ENV.ZentynalSupraUrl) == "string" and ENV.ZentynalSupraUrl ~= "" and ENV.ZentynalSupraUrl)
	or "https://raw.githubusercontent.com/SupraStar1/supraUi/main/Supra.lua"

local function http(url)
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" and body ~= "" then return body end
	return nil
end

local function copy(text)
	local fn = setclipboard or toclipboard or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)
	if type(fn) == "function" then return pcall(fn, text) end
	return false
end

-- ═══════════════════════════════════════════════════════════════════════
-- Supra (one window per script, so load it once)
-- ═══════════════════════════════════════════════════════════════════════
local Supra = ENV.__ZentynalSupra
if not Supra then
	local src = http(SUPRA_URL)
	if not src then error("[Zentynal] Could not download the Supra UI") end
	local fn, err = loadstring(src, "@Supra")
	if not fn then error("[Zentynal] Supra UI failed to compile: " .. tostring(err)) end
	Supra = fn()
	ENV.__ZentynalSupra = Supra
end

-- ═══════════════════════════════════════════════════════════════════════
-- Adapter: Zentynal library API on top of Supra
-- ═══════════════════════════════════════════════════════════════════════
local Adapter = { Flags = {}, Theme = {}, Presets = {}, IsSupra = true }

local ICONS = {
	home = "house", changelog = "scroll-text", settings = "settings", games = "gamepad-2", combat = "swords",
	visuals = "eye", esp = "eye", movement = "footprints", player = "user", misc = "layers", farm = "pickaxe",
	teleport = "map-pin", world = "globe", main = "house", info = "info", premium = "crown",
}
local function iconFor(icon)
	if type(icon) ~= "string" or icon == "" then return nil end
	local k = string.lower(icon)
	return ICONS[k] or k
end

local function keyName(k)
	if typeof(k) == "EnumItem" then return k.Name end
	if type(k) == "string" and k ~= "" then return k end
	if k == false then return false end
	return nil
end
local function keyEnum(n)
	if type(n) ~= "string" then return nil end
	local ok, e = pcall(function() return Enum.KeyCode[n] end)
	return ok and e or nil
end

local function warnf(what, err) warn("[Zentynal/Supra] " .. what .. ": " .. tostring(err)) end

-- Wraps a Supra row in the control shape Zentynal scripts expect (Get / Set(self, v, silent) / Flag)
local function wrapControl(el, state, kind, flag)
	local ctl = { Type = kind, Flag = flag, Element = el }
	function ctl.Get() return el and el:Get() end
	function ctl.Set(a, b, c)
		local v, silent
		if a == ctl then v, silent = b, c else v, silent = a, b end
		if not el then return end
		if silent then state.mute = true end
		local ok, err = pcall(function() el:Set(v) end)
		state.mute = false
		if not ok then warnf("Set failed", err) end
	end
	function ctl.SetText(a, b) local t = (a == ctl) and b or a if el and el.SetText then pcall(function() el:SetText(t) end) end end
	function ctl.SetOptions(a, b) local l = (a == ctl) and b or a if el and el.SetOptions then pcall(function() el:SetOptions(l) end) end end
	function ctl.Add(a, b) end
	function ctl.SetVisible(a, b) local v = (a == ctl) and b or a if el then pcall(function() el:SetVisible(v) end) end end
	function ctl.Destroy() if el then pcall(function() el:Destroy() end) end end
	if flag then Adapter.Flags[flag] = ctl end
	return ctl
end

local function base(o)
	return {
		Name = tostring(o.Text or o.Name or "Option"),
		Desc = (o.Description ~= nil and o.Description ~= "") and tostring(o.Description) or o.Desc,
		Flag = o.Flag,
		Locked = o.Locked or o.Premium or nil,
		Disabled = o.Disabled or nil,
	}
end

local function newState(cb)
	local state = { mute = false }
	state.cb = function(...)
		if state.mute or not cb then return end
		cb(...)
	end
	return state
end

local function makeSection(card, tab)
	local S = { Card = card, Tab = tab }

	local function row(kind, o, build)
		o = o or {}
		local state = newState(o.Callback)
		local ok, el = pcall(build, state)
		if not ok then
			warnf(kind .. " '" .. tostring(o.Text or o.Name) .. "' failed", el)
			return wrapControl(nil, state, kind, o.Flag)
		end
		return wrapControl(el, state, kind, o.Flag)
	end

	function S:Toggle(o)
		return row("Toggle", o, function(state)
			local p = base(o)
			p.Default = o.Default == true
			p.Callback = state.cb
			if o.Keybind ~= nil then p.Bind = keyName(o.Keybind) end
			return card:Toggle(p)
		end)
	end

	function S:Button(o)
		o = o or {}
		local ctl = row("Button", o, function(state)
			local p = base(o)
			p.Flag = nil
			p.Text = "Run"
			p.Callback = function() if o.Callback then o.Callback() end end
			p.Primary = o.Primary
			return card:Button(p)
		end)
		return ctl
	end

	function S:Slider(o)
		return row("Slider", o, function(state)
			local p = base(o)
			p.Min = tonumber(o.Min) or 0
			p.Max = tonumber(o.Max) or 100
			if p.Max <= p.Min then p.Max = p.Min + 1 end
			p.Default = math.clamp(tonumber(o.Default) or p.Min, p.Min, p.Max)
			local inc = tonumber(o.Increment or o.Rounding)
			p.Step = inc or ((p.Max - p.Min >= 20) and 1 or 0.1)
			if type(o.Format) == "string" and string.find(o.Format, "%%%%") then p.Unit = "%" end
			p.Callback = state.cb
			return card:Slider(p)
		end)
	end

	function S:Dropdown(o)
		return row("Dropdown", o, function(state)
			local p = base(o)
			p.Options = o.Options or o.Values or {}
			p.Multi = o.Multi == true
			p.Default = o.Default
			p.Callback = state.cb
			return card:Dropdown(p)
		end)
	end

	function S:Segment(o)
		return row("Segment", o, function(state)
			local p = base(o)
			p.Options = o.Options or {}
			p.Default = o.Default
			p.Callback = state.cb
			return card:Dropdown(p)
		end)
	end

	function S:Chips(o)
		return row("Chips", o, function(state)
			local p = base(o)
			p.Options = o.Options or {}
			p.Multi = o.Multi ~= false
			p.AllowNone = true
			if p.Multi then
				p.Default = type(o.Default) == "table" and o.Default or (o.Default ~= nil and { o.Default } or {})
			else
				p.Default = o.Default
			end
			p.Callback = state.cb
			return card:Dropdown(p)
		end)
	end

	function S:TextBox(o)
		return row("TextBox", o, function(state)
			local p = base(o)
			p.Default = tostring(o.Default or "")
			p.Placeholder = o.Placeholder
			p.Callback = state.cb
			return card:Textbox(p)
		end)
	end
	S.Textbox = S.TextBox
	S.Input = S.TextBox

	function S:Keybind(o)
		o = o or {}
		return row("Keybind", o, function(state)
			local p = base(o)
			p.Default = keyName(o.Default)
			if p.Default == nil then p.Default = false end
			p.Callback = state.cb
			p.Changed = function(k) if o.Changed and not state.mute then o.Changed(k and keyEnum(k) or nil) end end
			return card:Keybind(p)
		end)
	end

	function S:ColorPicker(o)
		return row("ColorPicker", o, function(state)
			local p = base(o)
			p.Default = typeof(o.Default) == "Color3" and o.Default or Color3.new(1, 1, 1)
			p.Callback = state.cb
			return card:Colour(p)
		end)
	end
	S.Color = S.ColorPicker

	function S:Label(text)
		local ok, el = pcall(function() return card:Paragraph({ Text = tostring(text or "") }) end)
		if not ok then warnf("Label failed", el) end
		local api = {}
		function api.Set(a, b) local t = (a == api) and b or a if ok and el and el.SetText then pcall(function() el:SetText(tostring(t)) end) end end
		api.SetText = api.Set
		return api
	end

	function S:Paragraph(a, b)
		local p = (b == nil) and { Text = tostring(a or "") } or { Name = tostring(a or ""), Text = tostring(b) }
		local ok, el = pcall(function() return card:Paragraph(p) end)
		if not ok then warnf("Paragraph failed", el) end
		local api = {}
		function api.Set(_, x, y) if ok and el and el.SetText then pcall(function() el:SetText(tostring(y == nil and x or y)) end) end end
		return api
	end

	function S:Divider(text) pcall(function() card:Divider({ Text = text }) end) end

	function S:Stats(tiles, cols)
		local els = {}
		for i, t in ipairs(tiles or {}) do
			local v = t.Value or t.Default or ""
			if type(v) == "function" then local ok, r = pcall(v) v = ok and r or "" end
			local ok, el = pcall(function() return card:Label({ Name = tostring(t.Label or t.Text or t.Title or ("Stat " .. i)), Text = tostring(v) }) end)
			els[i] = ok and el or nil
		end
		local api = {}
		function api.Set(_, i, v) if els[i] and els[i].SetText then pcall(function() els[i]:SetText(tostring(v)) end) end end
		return api
	end

	function S:Advanced() return S end
	function S:SetCollapsed() end
	function S:Filter() end
	function S:Get() end
	function S:Set() end
	return S
end

local function makeTab(win, page, name, group)
	local tab = { Name = name, Group = group, Sections = {}, Page = page }
	local ok, sub = pcall(function() return page:Tab({ Name = "General" }) end)
	if not ok then warnf("Tab failed", sub) end
	tab.SupraTab = ok and sub or nil

	function tab:Section(title, so)
		if type(so) == "string" then so = { Side = so } end
		so = so or {}
		local side = (so.Side == "Right") and 2 or 1
		local cardOk, card = pcall(function() return self.SupraTab:Card({ Name = tostring(title or "Section"), Side = side }) end)
		if not cardOk then
			cardOk, card = pcall(function() return self.SupraTab:Card({ Name = tostring(title or "Section") }) end)
		end
		if not cardOk then warnf("Card failed", card) card = nil end
		local s = card and makeSection(card, self) or makeSection(setmetatable({}, { __index = function() return function() error("no card") end end }), self)
		table.insert(self.Sections, s)
		return s
	end
	tab.AddSection = tab.Section

	function tab:Select() pcall(function() page:Select() end) end
	function tab:SetBadge() end
	function tab:Filter() end
	return tab
end

local function kindFor(k)
	k = string.lower(tostring(k or "info"))
	if k == "success" or k == "ok" then return "Success" end
	if k == "warning" or k == "warn" then return "Warning" end
	if k == "error" or k == "bad" then return "Error" end
	return "Info"
end

function Adapter.SetTheme(t)
	-- Supra has its own themes. Only an explicit accent change (colour picker) is forwarded;
	-- full palettes (the old pink preset) are ignored.
	if type(t) ~= "table" or t.bg ~= nil then return end
	if typeof(t.accent) == "Color3" then
		pcall(function() Supra:SetAccent(t.accent, typeof(t.accent2) == "Color3" and t.accent2 or t.accent) end)
	end
end

function Adapter.CreateWindow(opts)
	opts = opts or {}
	local win = Supra:Window({ Title = tostring(opts.Title or "Zentynal"), Folder = "Zentynal" })
	local premium = string.lower(tostring(opts.Plan or "free")) == "premium"
	pcall(function() win:SetTier(premium and "premium" or "free") end)
	pcall(function()
		win:SetUpgrade({
			Title = "Premium feature",
			Message = "Premium skips the key system and unlocks extra features. Invite copied to your clipboard.",
			Invite = tostring(opts.Discord or ""),
		})
	end)

	local started = os.clock()
	local w = {
		Title = tostring(opts.Title or "Zentynal"),
		Subtitle = tostring(opts.Subtitle or ""),
		Tabs = {},
		Groups = {},
		_group = "Main",
		_conns = {},
		_plan = opts.Plan or "Free",
		ToggleKey = opts.ToggleKey or Enum.KeyCode.RightShift,
		Discord = opts.Discord,
		Supra = win,
		Library = Supra,
	}

	function w:AddGroup(name) self._group = tostring(name or "Main") return self._group end

	function w:AddTab(name, icon, o)
		o = o or {}
		local group = o.Group or self._group
		local page
		local ok, res = pcall(function() return win:Page({ Name = tostring(name), Icon = iconFor(icon or name), Section = string.upper(tostring(group)) }) end)
		if ok then page = res else
			ok, res = pcall(function() return win:Page({ Name = tostring(name), Section = string.upper(tostring(group)) }) end)
			if not ok then error("[Zentynal/Supra] Page failed: " .. tostring(res)) end
			page = res
		end
		local tab = makeTab(win, page, tostring(name), group)
		table.insert(self.Tabs, tab)
		return tab
	end

	function w:SelectTab(tab) if tab and tab.Select then tab:Select() end end
	function w:SetPlan(p)
		self._plan = tostring(p or "Free")
		pcall(function() win:SetTier(string.lower(self._plan) == "premium" and "premium" or "free") end)
	end

	function w:Notify(o)
		o = o or {}
		local ok, err = pcall(function()
			return Supra:Notify({
				Title = tostring(o.Title or "Zentynal"),
				Text = o.Content ~= nil and tostring(o.Content) or (o.Text ~= nil and tostring(o.Text) or nil),
				Kind = kindFor(o.Type or o.Kind),
				Duration = o.Duration,
			})
		end)
		if not ok then warnf("Notify failed", err) end
	end

	function w:Dialog(o)
		o = o or {}
		local buttons = {}
		for _, b in ipairs(o.Buttons or {}) do
			table.insert(buttons, { Text = tostring(b.Text or b.Name or "OK"), Primary = b.Primary, Callback = b.Callback })
		end
		local ok, res = pcall(function()
			return Supra:Dialog({ Title = tostring(o.Title or "Zentynal"), Text = o.Content or o.Text, Buttons = #buttons > 0 and buttons or nil })
		end)
		return ok and res or nil
	end

	-- home page built from the same options as the old BuildHome
	function w:BuildHome(h)
		h = h or {}
		self:AddGroup(h.Group or "Hub")
		local tab = self:AddTab("Home", "Home")
		local lp = Players.LocalPlayer
		local s = tab:Section("Welcome", "Left")
		s:Paragraph("Hi " .. tostring(lp and lp.DisplayName or "there"), (self.Subtitle ~= "" and (self.Subtitle .. "  ·  ") or "") .. tostring(self._plan) .. " plan")
		if string.lower(tostring(self._plan)) ~= "premium" and h.FreeText then s:Paragraph(h.FreeText) end
		if h.Discord then
			s:Button({ Text = "Copy Discord invite", Description = "Updates, new games, bug reports and suggestions", Callback = function()
				copy(h.Discord)
				self:Notify({ Title = "Discord", Content = "Invite copied. Paste it in your browser to join.", Duration = 5 })
			end })
		end
		if type(h.Changelog) == "table" and #h.Changelog > 0 then
			local c = tab:Section("What's new", "Right")
			for _, line in ipairs(h.Changelog) do c:Paragraph("• " .. tostring(line)) end
		end
		return tab
	end

	function w:BuildInterface(tab)
		local s = tab:Section("Interface", "Left")
		s:Paragraph("Theme, accent colour, UI scale, transparency and the menu key are in the settings (gear icon) at the top of the window.")
		return s
	end

	function w:GetFPS() return math.floor(workspace:GetRealPhysicsFPS()) end
	function w:GetPing()
		local ok, v = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
		return ok and v or 0
	end
	function w:GetSession() return os.clock() - started end
	function w:SetScale() end
	function w:SetSidebar() end
	function w:SetToggleKey(k) self.ToggleKey = k end
	function w:SetOpen(v) pcall(function() Supra:Toggle(v) end) end
	function w:Toggle() pcall(function() Supra:Toggle() end) end
	function w:Destroy() pcall(function() Supra:Unload() end) ENV.__ZentynalSupra = nil end
	return w
end

-- Key system and splash still use the original library (they are separate screens, not part of the window)
local mainLib
local function getMainLib()
	if mainLib then return mainLib end
	local src = http(REPO .. "ZentynalLib.lua")
	if not src then error("[Zentynal] Could not download the UI library") end
	local fn, err = loadstring(src, "@ZentynalLib")
	if not fn then error("[Zentynal] UI library failed to compile: " .. tostring(err)) end
	mainLib = fn()
	return mainLib
end
function Adapter.KeySystem(o) return getMainLib().KeySystem(o) end
function Adapter.Splash(o) return getMainLib().Splash(o) end
function Adapter.DestroyAll() pcall(function() Supra:Unload() end) ENV.__ZentynalSupra = nil if mainLib then pcall(mainLib.DestroyAll) end end

-- ═══════════════════════════════════════════════════════════════════════
-- Hub: reuse the existing hub's non-UI code (games list, changelog, profile), replace its window building
-- ═══════════════════════════════════════════════════════════════════════
local hubSrc = http(REPO .. "ZentynalHub.lua")
if not hubSrc then error("[Zentynal] Could not download the hub") end
local hubFn, hubErr = loadstring(hubSrc, "@ZentynalHub")
if not hubFn then error("[Zentynal] Hub failed to compile: " .. tostring(hubErr)) end
local Hub = hubFn()

function Hub.LoadLib() Hub.lib = Adapter return Adapter end
function Hub.UseLib() Hub.lib = Adapter return Adapter end
function Hub.AddSettings() end -- Supra's gear icon holds the settings

function Hub.GamesPage(window)
	local tab = window:AddTab("Games", "Games")
	local list = Hub.LoadGames()
	local s = tab:Section("Supported games", "Left")
	for _, g in ipairs(list) do
		local status = tostring(g.status or "online")
		local tier = g.premium and "Premium" or "Free"
		local ok, err = pcall(function()
			s.Card:Label({
				Name = tostring(g.name or "Game"),
				Desc = tostring(g.description or ""),
				Text = tier .. "  ·  " .. status,
			})
		end)
		if not ok then warnf("Game row failed", err) end
	end
	return tab
end

function Hub.ChangelogPage(window)
	local entries = Hub.LoadChangelog()
	local tab = window:AddTab("Changelog", "Changelog")
	if #entries == 0 then
		tab:Section("Changelog", "Left"):Paragraph("Could not load the changelog right now. Updates are also posted in the Discord.")
		return tab
	end
	for i, e in ipairs(entries) do
		if i > 12 then break end
		local title = tostring(e.date or "") .. "  ·  " .. tostring(e.title or "Update")
		local s = tab:Section(title, (i % 2 == 1) and "Left" or "Right")
		if e.game then s:Paragraph(string.upper(tostring(e.game))) end
		for _, item in ipairs(type(e.items) == "table" and e.items or {}) do s:Paragraph("• " .. tostring(item)) end
	end
	return tab
end

function Hub.Create(opts)
	opts = opts or {}
	Hub.lib = Adapter
	local z = ENV.Zentynal or {}
	local premium = string.lower(tostring(z.tier or "free")) == "premium"
	local supported = opts.Supported ~= false
	local window = Adapter.CreateWindow({
		Title = "Zentynal",
		Subtitle = supported and tostring(opts.Game or "Hub") or "Not supported",
		Discord = Hub.DISCORD,
		Plan = premium and "Premium" or "Free",
		ToggleKey = opts.ToggleKey,
	})
	local home = window:BuildHome({
		Discord = Hub.DISCORD,
		Group = "Hub",
		Changelog = opts.Changelog,
		FreeText = "You're on the free key. Premium skips the key system and unlocks extra features.",
	})
	if not supported then
		local s = home:Section("Not supported yet", "Left")
		s:Paragraph("This game doesn't have a script yet. Join the Discord to request it.")
	end
	pcall(Hub.GamesPage, window)
	pcall(Hub.ChangelogPage, window)
	window:SelectTab(home)
	window.Hub = Hub
	return window, Adapter
end

function Hub.Unsupported(opts)
	opts = opts or {}
	opts.Supported = false
	local window, lib = Hub.Create(opts)
	window:Notify({ Title = "Zentynal", Content = "This game isn't supported yet. Join the Discord to request it.", Duration = 6 })
	return window, lib
end

Hub.Adapter = Adapter
ENV.ZentynalHub = Hub
return Hub
