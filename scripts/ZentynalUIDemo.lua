--[[
	Zentynal UI demo (v3.3)
	Shows the new Banner / Table / Progress widgets in the Zentynal dashboard layout.
	Test from the PR branch:
		loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-remake-v3.3/scripts/ZentynalUIDemo.lua"))()
]]
local ENV = (type(getgenv) == "function" and getgenv()) or _G
local REPO = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-remake-v3.3/"
ENV.ZentynalRepo = REPO -- ext layer and hub read the branch copy

local lib = loadstring(game:HttpGet(REPO .. "ZentynalLibExt.lua"))()
local Hub = loadstring(game:HttpGet(REPO .. "ZentynalHub.lua"))()
Hub.UseLib(lib)
local window = Hub.Create({ Game = "UI Demo", Supported = true })
pcall(function() lib.SetTheme("Obsidian") end)

window:AddGroup("Farm")
local farm = window:AddTab("Farm", "Farm")

local cfg = farm:Section("Farm Config", { Icon = "Farm", Toggle = { Text = "Enabled", Default = false, Callback = function() end } })
cfg:Banner({ Title = "Farm Config", Subtitle = "Position, fighting and safety" })
cfg:Dropdown({ Text = "What To Farm", Options = { "Everything", "Missions", "Bosses" }, Default = "Everything", Callback = function() end })
cfg:Slider({ Text = "Distance", Min = 0, Max = 20, Default = 8, Format = "%d", Callback = function() end })
cfg:Toggle({ Text = "Safe Zone (Recommended)", Default = true, Callback = function() end })
cfg:Button({ Text = "Go There Now", Callback = function() window:Notify({ Title = "Teleport", Content = "Going to safe zone", Duration = 3 }) end })

local boss = farm:Section("Boss Drops", { Side = "Right", Icon = "Boss" })
boss:Banner({ Title = "Boss Drops", Subtitle = "Live drop table" })
boss:Table({
	Columns = { "Boss", "Drop", "Chance" }, Widths = { 2, 2, 1 },
	Rows = {
		{ "Hidano", { "Blood Feather", "bad" }, { "3%", "warn" } },
		{ "Kisumo", { "Shark Tooth", "accent" }, "1%" },
		{ "Zabuzo", { "Chimera Scale", "good" }, "10%" },
	},
})
boss:Progress({ Text = "Run progress", Value = function() return (os.clock() % 60) / 60 end })

window:AddGroup("Other")
Hub.AddSettings(window)
window:Notify({ Title = "Zentynal", Content = "UI demo loaded", Duration = 4 })
