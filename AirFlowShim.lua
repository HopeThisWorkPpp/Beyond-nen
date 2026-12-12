--[[
	AirFlowShim  v1.0
	Drop-in replacement for the AirFlow UI library that draws everything with the Zentynal hub UI.

	Use: in a script that does   loadstring(game:HttpGet(AIRFLOW_URL))()   point AIRFLOW_URL at this file.
	No other UI code needs to change. Supported calls:
	  Library:Window{Subtitle=, Keybind=}  ->  Window:Tab{Name=, Icon=}  ->  tab:Section(name)
	  tab:Toggle / Slider / Dropdown / Button / Label / Paragraph / ThemeManager / ConfigManager
	A tab named "Configs" becomes the Zentynal Settings tab (theme, scale, profile, Discord).
]]

local ENV = (type(getgenv) == "function" and getgenv()) or _G
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"

local function fetch(url)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(body) == "string" and not body:find("^404: Not Found") then return body end
end

local Hub = ENV.ZentynalHub
if type(Hub) ~= "table" or type(Hub.Create) ~= "function" then
	local src = fetch(HUB_URL .. "?t=" .. tostring(math.floor(os.time() / 60))) or fetch(HUB_URL)
	if not src then error("[AirFlowShim] could not download ZentynalHub") end
	local fn, err = loadstring(src, "@ZentynalHub")
	if not fn then error("[AirFlowShim] ZentynalHub failed to compile: " .. tostring(err)) end
	Hub = fn()
end

local Library = {}

-- AirFlow theme keys -> live Zentynal theme, so toasts etc. that read Library.Theme match the hub
local THEME_MAP = {
	Accent = "accent", AccentDark = "bg", Background = "bg", Surface = "panel", Surface2 = "panelAlt",
	Surface3 = "panelHi", Stroke = "stroke", StrokeHover = "strokeHi", Text = "text", Muted = "textDim",
	Warning = "warn", Success = "good", Error = "bad",
}
Library.Theme = setmetatable({}, {
	__index = function(_, k)
		local t = (Hub.lib and Hub.lib.Theme) or Hub.Theme
		return t[THEME_MAP[k] or k]
	end,
})

function Library:SetTheme() end -- the hub owns the theme (Settings > Theme)

function Library:Unload()
	pcall(function() if Hub.lib and Hub.lib.DestroyAll then Hub.lib.DestroyAll() end end)
end

local function noop() end

local function round(v, step)
	step = tonumber(step)
	if not step or step <= 0 then return v end
	local r = math.floor(v / step + 0.5) * step
	return tonumber(string.format("%.4f", r)) or r
end

local function makeTab(zwin, zt, tabName)
	local T = { _side = 0 }

	local function sec()
		if not T._s then T:Section("General") end
		return T._s
	end

	function T:Section(name)
		T._side += 1
		T._s = zt:Section(tostring(name or "Section"), (T._side % 2 == 1) and "Left" or "Right")
		return T._s
	end

	function T:Toggle(o)
		o = o or {}
		return sec():Toggle({ Text = tostring(o.Name or o.Text or "Toggle"), Default = o.Default == true, Callback = o.Callback })
	end

	function T:Slider(o)
		o = o or {}
		local step = tonumber(o.Step or o.Increment) or 1
		local whole = step >= 1 and step == math.floor(step)
		local cb = o.Callback
		return sec():Slider({
			Text = tostring(o.Name or o.Text or "Slider"), Min = o.Min, Max = o.Max, Default = o.Default,
			Increment = step, Format = whole and "%d" or "%.2f",
			Callback = function(v) if cb then cb(round(v, step)) end end,
		})
	end

	function T:Dropdown(o)
		o = o or {}
		return sec():Dropdown({
			Text = tostring(o.Name or o.Text or "Dropdown"), Options = o.Options or o.Values or {},
			Default = o.Default, Callback = o.Callback,
		})
	end

	function T:Button(o)
		o = o or {}
		return sec():Button({
			Text = tostring(o.Name or o.Text or "Button"), Callback = o.Callback,
			Primary = o.Style == "Primary", Danger = o.Style == "Danger",
		})
	end

	function T:Label(o)
		if type(o) ~= "table" then return sec():Label(tostring(o or "")) end
		local api = sec():Label(tostring(o.Text or ""))
		if type(o.Update) == "function" then
			local rate = tonumber(o.UpdateRate) or 1
			task.spawn(function()
				while api.Instance and api.Instance.Parent do
					local ok, txt = pcall(o.Update)
					if ok and txt ~= nil then api:Set(tostring(txt)) end
					task.wait(rate)
				end
			end)
		end
		return api
	end

	function T:Paragraph(o)
		o = o or {}
		return sec():Paragraph(tostring(o.Name or o.Title or ""), tostring(o.Content or o.Text or ""))
	end

	-- the Zentynal Settings tab already has theme + saved profile, so these are intentionally empty
	function T:ThemeManager() end
	function T:ConfigManager() end

	return setmetatable(T, { __index = function() return noop end })
end

function Library:Window(o)
	o = o or {}
	local ok, key = pcall(function() return Enum.KeyCode[tostring(o.Keybind or "RightShift")] end)
	if not ok or not key then key = Enum.KeyCode.RightShift end
	local game_name = tostring(o.Subtitle or "Hub")

	local zwin = Hub.Create({ Game = game_name, Supported = true, ToggleKey = key })
	zwin:AddGroup(game_name)

	local W = { Body = zwin.Main, Zentynal = zwin }

	function W:Tab(t)
		t = t or {}
		local name = tostring(t.Name or "Tab")
		local zt
		if name == "Configs" or name == "Settings" then
			zt = Hub.AddSettings(zwin) -- always last in the sidebar
		else
			zt = zwin:AddTab(name, name)
		end
		return makeTab(zwin, zt, name)
	end

	function W:Notify(n) zwin:Notify(n) end

	return setmetatable(W, { __index = function() return noop end })
end

return Library
