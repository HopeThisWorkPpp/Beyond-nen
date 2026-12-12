--[[
	Zentynal | Ragdoll Soccer  (bot-match build)
	Every feature here only runs while MatchLink.isLocal() is true (bot / practice matches the client simulates itself).
	In a public server it does nothing.
	UNVERIFIED: kick key, goal part names. Use the Probe button, then send me the printed output.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

local ENV = (type(getgenv) == "function" and getgenv()) or _G
if ENV.ZentynalBotCleanup then pcall(ENV.ZentynalBotCleanup) end

local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"))()

local MatchLink
pcall(function() MatchLink = require(RS:WaitForChild("Shared", 10):WaitForChild("Game", 10):WaitForChild("MatchLink", 10)) end)
local function isBot() return MatchLink ~= nil and MatchLink.isLocal() end

local S = { GoalMarkers = true, AutoShoot = false, ShootRange = 90, HoldTime = 0.55, KickKey = "MouseButton1", Cooldown = 1.5 }
local folder = Instance.new("Folder")
folder.Name = "ZentynalBot"
folder.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")

local function myModel() return LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name) end
local function mannequins() return CollectionService:GetTagged("MannequinCharacter") end
local function rootOf(m) return m and (m:FindFirstChild("Pelvis") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)) end

-- goals: parts/models carrying a NetName attribute (seen in World module), fallback: names containing "goal"
local function findGoals()
	local out = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if (d:IsA("BasePart") or d:IsA("Model")) and (d:GetAttribute("NetName") ~= nil or string.find(string.lower(d.Name), "goal")) then
			out[#out + 1] = d
		end
	end
	return out
end

local marks = {}
local function refreshGoals()
	for _, h in pairs(marks) do pcall(function() h:Destroy() end) end
	marks = {}
	if not (S.GoalMarkers and isBot()) then return end
	for _, g in ipairs(findGoals()) do
		local h = Instance.new("Highlight")
		h.Adornee = g
		h.FillColor = Color3.fromRGB(80, 255, 120)
		h.FillTransparency = 0.8
		h.OutlineColor = Color3.fromRGB(80, 255, 120)
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Parent = folder
		marks[#marks + 1] = h
	end
end

local function ballOf() local b = workspace:FindFirstChild("Ball"); return b, b and (b:IsA("BasePart") and b or b:FindFirstChildWhichIsA("BasePart", true)) end

local function enemyGoalPos(me)
	local best, bd
	local r = rootOf(me)
	if not r then return nil end
	local goals = findGoals()
	-- the enemy goal is the far one; pick farthest from my own keeper side approximation: farthest from me is wrong when close, so use team attr if present
	for _, g in ipairs(goals) do
		local p = g:IsA("Model") and g:GetPivot().Position or g.Position
		local t = g:GetAttribute("Team")
		if t ~= nil and t ~= me:GetAttribute("Team") then return p end
		local d = (p - r.Position).Magnitude
		if not bd or d < bd then best, bd = p, d end
	end
	return best
end

local busy, lastShot = false, 0
local conn = RunService.Heartbeat:Connect(function()
	if not (S.AutoShoot and isBot()) or busy then return end
	local me = myModel()
	local ball = ballOf()
	if not (me and ball) then return end
	local id = me:GetAttribute("DribbleId")
	if not id or ball:GetAttribute("Possessor") ~= id then return end
	if os.clock() - lastShot < S.Cooldown then return end
	local gp = enemyGoalPos(me)
	local r = rootOf(me)
	if not (gp and r) or (gp - r.Position).Magnitude > S.ShootRange then return end
	busy, lastShot = true, os.clock()
	task.spawn(function()
		local key = S.KickKey
		local function send(down)
			if key == "MouseButton1" then
				VIM:SendMouseButtonEvent(workspace.CurrentCamera.ViewportSize.X / 2, workspace.CurrentCamera.ViewportSize.Y / 2, 0, down, game, 0)
			else
				VIM:SendKeyEvent(down, Enum.KeyCode[key], false, game)
			end
		end
		send(true)
		task.wait(S.HoldTime)
		send(false)
		busy = false
	end)
end)

local function probe()
	print("=== Zentynal probe ===")
	print("MatchLink loaded:", MatchLink ~= nil, "isLocal:", isBot(), "name:", MatchLink and MatchLink.localName and MatchLink.localName())
	local me = myModel()
	if me then for k, v in pairs(me:GetAttributes()) do print("me attr", k, v) end end
	for _, g in ipairs(findGoals()) do print("goal?", g:GetFullName(), g.ClassName, g:GetAttribute("NetName"), g:GetAttribute("Team")) end
	for k, v in pairs(workspace:GetAttributes()) do print("workspace attr", k, v) end
	local ps = LocalPlayer:FindFirstChild("PlayerScripts")
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then for _, d in ipairs(pg:GetDescendants()) do if d.Name == "KickTools" or d.Name == "KickMeter" then print("gui", d:GetFullName()) end end end
	for _, d in ipairs(LocalPlayer:GetDescendants()) do
		if d:IsA("InputBinding") or d:GetAttribute("DefaultKeyCode") ~= nil then print("binding", d:GetFullName(), d:GetAttribute("DefaultKeyCode"), d:GetAttribute("Key")) end
	end
	print("=== end probe ===")
end

local window = Hub.Create({ Game = "Ragdoll Soccer (Bot)", Supported = true })
window:AddGroup("Ragdoll Soccer")
local tab = window:AddTab("Bot Match", "Bot Match")
local sec = tab:Section("Bot match only", "Left")
sec:Label("Features run only in local (bot) matches. Public servers are untouched.")
sec:Toggle({ Text = "Goal markers", Default = S.GoalMarkers, Callback = function(v) S.GoalMarkers = v; refreshGoals() end })
sec:Toggle({ Text = "Auto shoot", Default = S.AutoShoot, Callback = function(v) S.AutoShoot = v end })
sec:Slider({ Text = "Shoot range", Min = 20, Max = 200, Default = S.ShootRange, Increment = 5, Callback = function(v) S.ShootRange = v end })
sec:Slider({ Text = "Hold time (s)", Min = 0.1, Max = 1.5, Default = S.HoldTime, Increment = 0.05, Callback = function(v) S.HoldTime = v end })
sec:Dropdown({ Text = "Kick input", Options = { "MouseButton1", "E", "F", "Q", "R", "Space" }, Default = S.KickKey, Callback = function(v) S.KickKey = v end })
sec:Button({ Text = "Probe (prints to F9 console)", Callback = probe })
Hub.AddSettings(window)

local lastLocal = nil
local poll = RunService.Heartbeat:Connect(function()
	local now = isBot()
	if now ~= lastLocal then lastLocal = now; refreshGoals() end
end)

ENV.ZentynalBotCleanup = function()
	pcall(function() conn:Disconnect() end)
	pcall(function() poll:Disconnect() end)
	pcall(function() folder:Destroy() end)
end
