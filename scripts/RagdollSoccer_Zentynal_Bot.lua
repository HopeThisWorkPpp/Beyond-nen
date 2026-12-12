--[[
	Zentynal | Ragdoll Soccer  (private-game build)
	Auto shoot runs in bot matches (MatchLink.isLocal) or, if "Private game" is on, in any match.
	Only turn "Private game" on in a closed game where everyone present has agreed.
	UNVERIFIED: kick key, goal part names. Use the Probe button; the output is printed and copied to your clipboard.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

local ENV = (type(getgenv) == "function" and getgenv()) or _G
if ENV.ZentynalBotCleanup then pcall(ENV.ZentynalBotCleanup) end

local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"))()

local MatchLink
pcall(function() MatchLink = require(RS:WaitForChild("Shared", 10):WaitForChild("Game", 10):WaitForChild("MatchLink", 10)) end)
local function isBot() return MatchLink ~= nil and MatchLink.isLocal() end

local S = { GoalMarkers = true, AutoShoot = false, PrivateGame = true, ShootRange = 90, HoldTime = 0.55, KickKey = "MouseButton1", Cooldown = 1.5 }
local function allowed() return isBot() or S.PrivateGame end

local folder = Instance.new("Folder")
folder.Name = "ZentynalBot"
folder.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")

local function myModel() return LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name) end
local function rootOf(m) return m and (m:FindFirstChild("Pelvis") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)) end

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
	if not S.GoalMarkers then return end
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
	for _, g in ipairs(findGoals()) do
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
	if not (S.AutoShoot and allowed()) or busy then return end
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
		local cam = workspace.CurrentCamera
		local function send(down)
			if key == "MouseButton1" then
				VIM:SendMouseButtonEvent(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2, 0, down, game, 0)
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
	local lines = {}
	local function log(...)
		local t = table.pack(...)
		for i = 1, t.n do t[i] = tostring(t[i]) end
		lines[#lines + 1] = table.concat(t, " ")
	end
	log("=== Zentynal probe ===")
	log("MatchLink loaded:", MatchLink ~= nil, "isLocal:", isBot(), "name:", MatchLink and MatchLink.localName and MatchLink.localName())
	local me = myModel()
	if me then for k, v in pairs(me:GetAttributes()) do log("me attr", k, v) end end
	for _, g in ipairs(findGoals()) do log("goal?", g:GetFullName(), g.ClassName, g:GetAttribute("NetName"), g:GetAttribute("Team")) end
	for k, v in pairs(workspace:GetAttributes()) do log("workspace attr", k, v) end
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then for _, d in ipairs(pg:GetDescendants()) do if d.Name == "KickTools" or d.Name == "KickMeter" then log("gui", d:GetFullName()) end end end
	for _, d in ipairs(LocalPlayer:GetDescendants()) do
		if d:IsA("InputBinding") or d:GetAttribute("DefaultKeyCode") ~= nil then log("binding", d:GetFullName(), d:GetAttribute("DefaultKeyCode"), d:GetAttribute("Key")) end
	end
	log("=== end probe ===")
	local text = table.concat(lines, "\n")
	print(text)
	local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
	if clip then
		local ok = pcall(clip, text)
		return ok and "Probe copied to clipboard." or "Clipboard copy failed. See F9 console."
	end
	return "Your executor has no clipboard function. See F9 console."
end

local window = Hub.Create({ Game = "Ragdoll Soccer (Private)", Supported = true })
window:AddGroup("Ragdoll Soccer")
local tab = window:AddTab("Match", "Match")
local sec = tab:Section("Match tools", "Left")
sec:Label("Private game: allow auto shoot outside bot matches. Use only where everyone present agreed.")
sec:Toggle({ Text = "Private game", Default = S.PrivateGame, Callback = function(v) S.PrivateGame = v end })
sec:Toggle({ Text = "Goal markers", Default = S.GoalMarkers, Callback = function(v) S.GoalMarkers = v; refreshGoals() end })
sec:Toggle({ Text = "Auto shoot", Default = S.AutoShoot, Callback = function(v) S.AutoShoot = v end })
sec:Slider({ Text = "Shoot range", Min = 20, Max = 200, Default = S.ShootRange, Increment = 5, Callback = function(v) S.ShootRange = v end })
sec:Slider({ Text = "Hold time (s)", Min = 0.1, Max = 1.5, Default = S.HoldTime, Increment = 0.05, Callback = function(v) S.HoldTime = v end })
sec:Dropdown({ Text = "Kick input", Options = { "MouseButton1", "E", "F", "Q", "R", "Space" }, Default = S.KickKey, Callback = function(v) S.KickKey = v end })
sec:Button({ Text = "Probe (copies to clipboard + F9)", Callback = function()
	local msg = probe()
	pcall(function() window:Notify({ Title = "Probe", Content = msg, Duration = 5 }) end)
end })
Hub.AddSettings(window)

refreshGoals()

ENV.ZentynalBotCleanup = function()
	pcall(function() conn:Disconnect() end)
	pcall(function() folder:Destroy() end)
end
