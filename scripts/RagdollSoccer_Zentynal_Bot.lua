--[[
	Zentynal | Ragdoll Soccer  (private-game build)
	From the probe: Kick = MouseLeftButton, Curve = Q / E, goals = Workspace.Field_Roblox.Goal_East_Frame / Goal_West_Frame.
	Auto shoot only fires at the ENEMY goal (own goal = the one next to your team's keeper).
	PC: left click + Q/E curve key. Mobile: touches the on-screen shoot button (no mouse events, so the controls stay on touch).
	Runs in bot matches, or anywhere if "Private game" is on. Use only where everyone present agreed.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer

local ENV = (type(getgenv) == "function" and getgenv()) or _G
if ENV.ZentynalBotCleanup then pcall(ENV.ZentynalBotCleanup) end

local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"))()

local MatchLink
pcall(function() MatchLink = require(RS:WaitForChild("Shared", 10):WaitForChild("Game", 10):WaitForChild("MatchLink", 10)) end)
local function isBot() return MatchLink ~= nil and MatchLink.isLocal() end

local S = {
	GoalMarkers = true, AutoShoot = false, PrivateGame = true,
	ShootRange = 80, HoldTime = 0.55, Cooldown = 3,
	Curve = true, InvertCurve = false, Humanize = true,
	RequireFacing = true, FacingAngle = 45,
}
local function allowed() return isBot() or S.PrivateGame end
local function isMobile() return UIS.TouchEnabled and not UIS.KeyboardEnabled end

local folder = Instance.new("Folder")
folder.Name = "ZentynalBot"
folder.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")

local function myModel() return LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name) end
local function rootOf(m) return m and (m:FindFirstChild("Pelvis") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart", true)) end
local function posOf(i) if not i then return nil end if i:IsA("Model") then return i:GetPivot().Position end return i.Position end

-- goals (names from the probe) ------------------------------------------
local function goalParts()
	local f = workspace:FindFirstChild("Field_Roblox")
	local east = (f and f:FindFirstChild("Goal_East_Frame")) or workspace:FindFirstChild("Goal_East_FrameLive")
	local west = (f and f:FindFirstChild("Goal_West_Frame")) or workspace:FindFirstChild("Goal_West_FrameLive")
	return east, west
end

local marks = {}
local function refreshGoals()
	for _, h in pairs(marks) do pcall(function() h:Destroy() end) end
	marks = {}
	if not S.GoalMarkers then return end
	local e, w = goalParts()
	for _, g in ipairs({ e, w }) do
		if g then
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
end

local function ballOf() local b = workspace:FindFirstChild("Ball"); return b end

-- own team keeper / mates -------------------------------------------------
local function teamKeeperPos(team)
	for _, m in ipairs(CollectionService:GetTagged("MannequinCharacter")) do
		if m:GetAttribute("Team") == team and m:GetAttribute("Role") == "Goalkeeper" then
			local r = rootOf(m)
			if r then return r.Position, m end
		end
	end
	local ai = workspace:FindFirstChild(tostring(team) .. "AIGoalie")
	if ai then return posOf(ai), ai end
	return nil
end

local function enemyGoal(me)
	local e, w = goalParts()
	if not (e and w) then return nil end
	local ep, wp = posOf(e), posOf(w)
	local team = me:GetAttribute("Team")
	local ref = teamKeeperPos(team)
	if not ref then
		-- fallback: average position of my team (including me)
		local sum, n = Vector3.zero, 0
		for _, m in ipairs(CollectionService:GetTagged("MannequinCharacter")) do
			if m:GetAttribute("Team") == team then local r = rootOf(m); if r then sum += r.Position; n += 1 end end
		end
		if n == 0 then return nil end
		ref = sum / n
	end
	local own = ((ep - ref).Magnitude < (wp - ref).Magnitude) and ep or wp
	local enemy = (own == ep) and wp or ep
	local enemyKeeper = nil
	for _, t in ipairs({ "Blue", "Red" }) do
		if t ~= team then enemyKeeper = teamKeeperPos(t) end
	end
	return enemy, own, enemyKeeper
end

-- input ----------------------------------------------------------------
local function findShootButton()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then return nil end
	local best
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("GuiButton") and d.Visible and d.AbsoluteSize.X > 0 then
			local n = string.lower(d.Name)
			if string.find(n, "shoot") or string.find(n, "strike") then return d end
			if not best and (n == "kick" or string.find(n, "kick")) and not string.find(n, "tool") and not string.find(n, "cancel") then best = d end
		end
	end
	return best
end

local function holdKick(hold, curveKey)
	if isMobile() then
		local b = findShootButton()
		if not b then return false end
		local inset = GuiService:GetGuiInset()
		local c = b.AbsolutePosition + b.AbsoluteSize / 2 + inset
		VIM:SendTouchEvent(9071, 0, c.X, c.Y)
		task.wait(hold)
		VIM:SendTouchEvent(9071, 2, c.X, c.Y)
		return true
	end
	local cam = workspace.CurrentCamera
	local cx, cy = cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2
	if curveKey then VIM:SendKeyEvent(true, curveKey, false, game) end
	VIM:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
	task.wait(hold)
	VIM:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
	if curveKey then task.wait(0.05); VIM:SendKeyEvent(false, curveKey, false, game) end
	return true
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
	local r = rootOf(me)
	if not r then return end
	local enemy, own, keeperPos = enemyGoal(me)
	if not enemy then return end
	local flat = function(v) return Vector3.new(v.X, 0, v.Z) end
	local toGoal = flat(enemy - r.Position)
	if toGoal.Magnitude > S.ShootRange then return end
	-- never shoot from the half closer to my own goal
	if (own - r.Position).Magnitude < toGoal.Magnitude then return end
	if S.RequireFacing then
		local look = flat(workspace.CurrentCamera.CFrame.LookVector)
		if look.Magnitude < 0.01 or toGoal.Magnitude < 0.01 then return end
		local ang = math.deg(math.acos(math.clamp(look.Unit:Dot(toGoal.Unit), -1, 1)))
		if ang > S.FacingAngle then return end
	end

	-- curve away from the keeper (keeper left of the shot line -> curve right)
	local curveKey
	if S.Curve and not isMobile() then
		local side = 1
		if keeperPos then
			local right = toGoal.Unit:Cross(Vector3.yAxis)
			side = (flat(keeperPos - enemy):Dot(right) > 0) and -1 or 1
		end
		if S.InvertCurve then side = -side end
		curveKey = (side > 0) and Enum.KeyCode.E or Enum.KeyCode.Q
	end

	busy, lastShot = true, os.clock()
	task.spawn(function()
		local hold = S.HoldTime
		if S.Humanize then
			task.wait(0.15 + math.random() * 0.35)
			hold = hold * (0.85 + math.random() * 0.3)
		end
		pcall(holdKick, hold, curveKey)
		busy = false
	end)
end)

-- probe -------------------------------------------------------------------
local function probe()
	local lines = {}
	local function log(...)
		local t = table.pack(...)
		for i = 1, t.n do t[i] = tostring(t[i]) end
		lines[#lines + 1] = table.concat(t, " ")
	end
	log("=== Zentynal probe 2 ===")
	log("isLocal:", isBot(), "mobile:", isMobile())
	local me = myModel()
	if me then log("me team/role", me:GetAttribute("Team"), me:GetAttribute("Role")) end
	local e, w = goalParts()
	log("east", e and e:GetFullName(), posOf(e), "west", w and w:GetFullName(), posOf(w))
	if me then
		local en, own, kp = enemyGoal(me)
		log("enemy goal at", en, "own goal at", own, "enemy keeper", kp)
	end
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		for _, d in ipairs(pg:GetDescendants()) do
			if d:IsA("GuiButton") then
				local n = string.lower(d.Name)
				if string.find(n, "kick") or string.find(n, "shoot") or string.find(n, "strike") or string.find(n, "pass") or string.find(n, "curve") or string.find(n, "lob") then
					log("button", d:GetFullName(), "visible", d.Visible, "size", d.AbsoluteSize)
				end
			end
		end
	end
	local sb = findShootButton()
	log("shoot button picked:", sb and sb:GetFullName())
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

-- UI ----------------------------------------------------------------------
local window = Hub.Create({ Game = "Ragdoll Soccer (Private)", Supported = true })
window:AddGroup("Ragdoll Soccer")
local tab = window:AddTab("Match", "Match")
local sec = tab:Section("Match tools", "Left")
sec:Label("Private game: allow auto shoot outside bot matches. Use only where everyone present agreed.")
sec:Toggle({ Text = "Private game", Default = S.PrivateGame, Callback = function(v) S.PrivateGame = v end })
sec:Toggle({ Text = "Goal markers", Default = S.GoalMarkers, Callback = function(v) S.GoalMarkers = v; refreshGoals() end })
sec:Toggle({ Text = "Auto shoot (enemy goal only)", Default = S.AutoShoot, Callback = function(v) S.AutoShoot = v end })
sec:Toggle({ Text = "Curve shots (PC only)", Default = S.Curve, Callback = function(v) S.Curve = v end })
sec:Toggle({ Text = "Invert curve side", Default = S.InvertCurve, Callback = function(v) S.InvertCurve = v end })
sec:Toggle({ Text = "Humanize timing", Default = S.Humanize, Callback = function(v) S.Humanize = v end })
sec:Toggle({ Text = "Only when facing goal", Default = S.RequireFacing, Callback = function(v) S.RequireFacing = v end })
sec:Slider({ Text = "Facing angle", Min = 10, Max = 90, Default = S.FacingAngle, Increment = 5, Callback = function(v) S.FacingAngle = v end })
sec:Slider({ Text = "Shoot range", Min = 20, Max = 200, Default = S.ShootRange, Increment = 5, Callback = function(v) S.ShootRange = v end })
sec:Slider({ Text = "Hold time (s)", Min = 0.1, Max = 1.5, Default = S.HoldTime, Increment = 0.05, Callback = function(v) S.HoldTime = v end })
sec:Slider({ Text = "Cooldown (s)", Min = 1, Max = 10, Default = S.Cooldown, Increment = 0.5, Callback = function(v) S.Cooldown = v end })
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
