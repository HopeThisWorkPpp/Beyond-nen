--[[
	Zentynal | Ragdoll Soccer  (private-game build, debug)
	Kick = MouseLeftButton, Curve = Q / E, goals = Workspace.Field_Roblox.Goal_East_Frame / Goal_West_Frame,
	mobile shoot button = PlayerGui.GameUI.Mobile.Buttons.Shoot.
	Auto shoot only fires at the ENEMY goal (own goal = the one next to your team's keeper).
	Private game: use only where everyone present agreed.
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
	MobSignal = true, MobTouch = true, Debug = true,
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

local function ballOf() return workspace:FindFirstChild("Ball") end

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
	local ui = pg:FindFirstChild("GameUI")
	local mb = ui and ui:FindFirstChild("Mobile")
	mb = mb and mb:FindFirstChild("Buttons")
	local b = mb and mb:FindFirstChild("Shoot")
	if b and b:IsA("GuiButton") and b.Visible and b.AbsoluteSize.X > 0 then return b end
	if isMobile() then return nil end
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("GuiButton") and d.Visible and d.AbsoluteSize.X > 0 and d.Name == "Shoot" then return d end
	end
	return nil
end

local function btnCenter(b)
	local c = b.AbsolutePosition + b.AbsoluteSize / 2
	local sg = b:FindFirstAncestorOfClass("ScreenGui")
	if not (sg and sg.IgnoreGuiInset) then c += GuiService:GetGuiInset() end
	return c
end

local function fireSig(sig, ...)
	if type(firesignal) == "function" then return pcall(firesignal, sig, ...) end
	if type(getconnections) == "function" then
		local ok = false
		for _, cn in ipairs(getconnections(sig)) do
			local f = cn.Function
			if f then ok = pcall(f, ...) or ok end
		end
		return ok
	end
	return false
end

local function holdKick(hold, curveKey)
	if isMobile() then
		local b = findShootButton()
		if not b then return false end
		if S.MobSignal then
			fireSig(b.MouseButton1Down, 0, 0)
		end
		local c = btnCenter(b)
		if S.MobTouch then VIM:SendTouchEvent(9071, 0, c.X, c.Y) end
		task.wait(hold)
		if S.MobTouch then VIM:SendTouchEvent(9071, 2, c.X, c.Y) end
		if S.MobSignal then
			fireSig(b.MouseButton1Up, 0, 0)
			fireSig(b.MouseButton1Click)
			fireSig(b.Activated)
		end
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
local lastDbg, lastReason = 0, nil
local function why(r)
	if not S.Debug then return end
	lastReason = r
	if os.clock() - lastDbg > 2 then lastDbg = os.clock(); print('[Zentynal] no shot:', r) end
end
local conn = RunService.Heartbeat:Connect(function()
	if not (S.AutoShoot and allowed()) or busy then return end
	local me = myModel()
	local ball = ballOf()
	if not (me and ball) then return end
	local id = me:GetAttribute("DribbleId")
	if not id or ball:GetAttribute("Possessor") ~= id then why('you do not have the ball (DribbleId '..tostring(id)..' vs Possessor '..tostring(ball:GetAttribute('Possessor'))..')') return end
	if os.clock() - lastShot < S.Cooldown then return end
	local r = rootOf(me)
	if not r then return end
	local enemy, own, keeperPos = enemyGoal(me)
	if not enemy then why('enemy goal not found') return end
	local flat = function(v) return Vector3.new(v.X, 0, v.Z) end
	local toGoal = flat(enemy - r.Position)
	if toGoal.Magnitude > S.ShootRange then why('out of range: '..math.floor(toGoal.Magnitude)) return end
	if (own - r.Position).Magnitude < toGoal.Magnitude then why('closer to own goal') return end
	if S.RequireFacing then
		local look = flat(workspace.CurrentCamera.CFrame.LookVector)
		if look.Magnitude < 0.01 or toGoal.Magnitude < 0.01 then return end
		local ang = math.deg(math.acos(math.clamp(look.Unit:Dot(toGoal.Unit), -1, 1)))
		if ang > S.FacingAngle then why('camera angle '..math.floor(ang)..' > '..S.FacingAngle) return end
	end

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

	if S.Debug then print('[Zentynal] SHOOT dist', math.floor(toGoal.Magnitude)) end
	busy, lastShot = true, os.clock()
	task.spawn(function()
		local hold = S.HoldTime
		if S.Humanize then
			task.wait(0.15 + math.random() * 0.35)
			hold = hold * (0.85 + math.random() * 0.3)
		end
		local ok, res = pcall(holdKick, hold, curveKey)
		if S.Debug then print('[Zentynal] kick input result:', ok, res) end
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
	log("=== Zentynal probe 3 ===")
	log("isLocal:", isBot(), "mobile:", isMobile())
	local me = myModel()
	if me then
		local en, own, kp = enemyGoal(me)
		log("enemy goal at", en, "own goal at", own, "enemy keeper", kp)
	end
	local sb = findShootButton()
	log("shoot button picked:", sb and sb:GetFullName())
	log("last no-shot reason:", lastReason)
	log("firesignal:", type(firesignal), "getconnections:", type(getconnections))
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
sec:Toggle({ Text = "Mobile: fire button signals", Default = S.MobSignal, Callback = function(v) S.MobSignal = v end })
sec:Toggle({ Text = "Mobile: virtual touch", Default = S.MobTouch, Callback = function(v) S.MobTouch = v end })
sec:Toggle({ Text = "Debug prints (F9)", Default = S.Debug, Callback = function(v) S.Debug = v end })
sec:Button({ Text = "Test kick now (skips all checks)", Callback = function()
	task.spawn(function()
		local ok, res = pcall(holdKick, S.HoldTime, nil)
		print('[Zentynal] test kick:', ok, res)
	end)
end })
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
