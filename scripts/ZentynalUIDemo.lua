--[[ Zentynal UI v4 demo. Run from the PR branch:
loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-remake-v3.3/scripts/ZentynalUIDemo.lua"))()
]]
local REPO = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-remake-v3.3/"
local UI = loadstring(game:HttpGet(REPO .. "ZentynalUI.lua"))()
UI.DestroyAll()

local win = UI.CreateWindow({ Title = "Zentynal", Subtitle = "UI v4 demo" })
win:BuildHome({
	Plan = "Free", Game = "Demo", Discord = "https://discord.gg/8nsm67njG",
	Stats = { { "Level", 80 }, { "Rank", "Chunin" }, { "Ryo", 119789 }, { "Element", "Lava" }, { "Missions", 12 }, { "Bloodline", "None" } },
})

win:AddGroup("Farm")
local tab = win:AddTab("Priority", "P")
local pr = tab:Section("Priority", { Icon = "P", Side = "Left" })
pr:Banner({ Title = "PRIORITY" })
pr:Checkbox({ Text = "Priority Farming", Default = false, Callback = function(v) print("priority", v) end })
pr:Dropdown({ Text = "1st Farm", Options = { "Rank Ups", "Raids", "Bosses", "Missions" }, Default = "Rank Ups" })
pr:Dropdown({ Text = "2nd Farm", Options = { "Rank Ups", "Raids", "Bosses", "Missions" }, Default = "Raids" })
pr:Slider({ Text = "Distance", Min = 0, Max = 20, Default = 8 })
pr:Button({ Text = "Go There Now", Callback = function() win:Notify({ Title = "Kaitun", Content = "Going to the area" }) end })

local now = tab:Section("Now", { Icon = "N", Side = "Right" })
now:Table({ Columns = { "Farm", "Status" }, Widths = { 2, 1 }, Rows = {
	{ "1. Rank Ups", "Off" }, { "2. Raids", "Off" }, { "3. Bosses", "Off" }, { "4. Missions", "Off" } } })
now:Progress({ Text = "Run progress", Value = function() return (os.clock() % 60) / 60 end })

local spins = win:AddTab("Spins", "Sp")
local sp = spins:Section("Bloodline Spins", { Icon = "B", Side = "Left" })
sp:Banner({ Title = "SPINS" })
sp:Checkbox({ Text = "Spin Sniper", Default = true })
sp:Dropdown({ Text = "Spin For", Options = { "Akuma Obuto", "Akuma Itochi", "Lava", "Ice", "Byakugen" }, Multi = true, Default = { "Akuma Obuto", "Akuma Itochi" } })
local odds = spins:Section("Odds", { Icon = "%", Side = "Right" })
odds:Table({ Columns = { "Name", "Rarity" }, Widths = { 2, 1 }, Rows = {
	{ { "Akuma Obuto", "#ef5a5a" }, { "Mythic", "#ef5a5a" } },
	{ { "Lava", "#4aa3ff" }, { "Rare", "#4aa3ff" } },
	{ { "Immortal", "#f6b23c" }, { "Legendary", "#f6b23c" } },
	{ { "Byakugen", "#a06bff" }, { "Epic", "#a06bff" } },
	{ { "Saara", "#9a9aa0" }, { "Common", "#9a9aa0" } },
	{ { "Ice", "#5ed678" }, { "Uncommon", "#5ed678" } } } })

win:BuildSettings()
win:Notify({ Title = "Zentynal", Content = "UI v4 loaded" })
