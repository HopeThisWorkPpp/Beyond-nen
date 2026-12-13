--[[
	Zentynal | Ragdoll Soccer  (bot v2)
	How the game shoots (from the decompiled Kick modules):
	  * hold the kick input to charge (full power at 0.44 s), release to arm the kick for 0.5 s
	  * the shot direction and lift come from the CAMERA at the moment of release
	  * if the camera ray crosses the goal mouth the game treats it as an on-target shot
	So this bot locks the camera onto a goal corner while it holds and releases the kick.
	Own goal side: KeeperRules.ownSide -> Blue defends +X when workspace.BlueSide == 1, else -X.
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

local FULL_CHARGE = 0.44 -- Kick.Rules.Charge.FullTime
local AIM_NAME = "ZentynalSoccerAim"

local S = {
	PrivateGame = true, AutoShoot = false, AimLock = true,
	Target = "Auto", Height = "Low",
	ShootRange = 90, Power = 90, Cooldown = 2,
	Curve = false, InvertCurve = false, Humanize = true,
	FacingCheck = "Body", FacingAngle = 75,
	InputMode = "Auto",
	GoalMarkers = true, TargetMarker = true, BallESP = false, PlayerESP = false,
	ShotKey = Enum.KeyCode.X, Debug = false,
}
local function allowed() return isBot() or S.PrivateGame end
local function isMobile() return UIS.TouchEnabled and not UIS.KeyboardEnabled end
local function dbg(...) if S.Debug then print("[Zentynal]", ...) end end

local folder = Instance.new("Folder")
folder.Name = "ZentynalBot"
folder.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
local conns = {}

-- helpers -----------------------------------------------------------------
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function myModel() return LocalPlayer.Character or workspace:FindFirstChild(LocalPlayer.Name) end
local function rootOf(m)
	if not m then return nil end
	return m:FindFirstChild("Root") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Pelvis") or m:FindFirstChildWhichIsA("BasePart", true)
end
local function posOf(i)
	if not i then return nil end
	if i:IsA("Model") then return i:GetPivot().Position end
	if i:IsA("BasePart") then return i.Position end
	return nil
end
local function ballOf() return workspace:FindFirstChild("Ball") end
local function ballPart()
	local b = ballOf()
	if b and b:IsA("Model") then return b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart", true) end
	return b
end

local function bodies()
	local list = CollectionService:GetTagged("MannequinCharacter")
	if #list == 0 then
		for _, m in ipairs(workspace:GetChildren()) do
			if m:IsA("Model") and m:GetAttribute("DribbleId") then list[#list + 1] = m end
		end
	end
	return list
end

local function myTeam(me)
	local t = me and me:GetAttribute("Team")
	if t == nil then t = LocalPlayer:GetAttribute("Team") end
	if t == nil and LocalPlayer.Team then t = LocalPlayer.Team.Name end
	if t == "Blue" or t == "Red" then return t end
	return nil
end

local function keeperOf(team)
	for _, m in ipairs(bodies()) do
		if m:GetAttribute("Team") == team and m:GetAttribute("Role") == "Goalkeeper" then
			local r = rootOf(m)
			if r then return r.Position, m end
		end
	end
	local ai = workspace:FindFirstChild(tostring(team) .. "AIGoalie")
	if ai then return posOf(ai), ai end
	return nil
end

-- goals (same maths as Shared.Game.GoalLine.goals) -------------------------
local function framePart(i)
	if not i then return nil end
	if i:IsA("BasePart") then return i end
	if i:IsA("Model") then return i.PrimaryPart or i:FindFirstChildWhichIsA("BasePart", true) end
	return nil
end

local function goals()
	local parts = {}
	for _, p in ipairs(CollectionService:GetTagged("SoccerGoalFrame")) do
		if p:IsA("BasePart") and p:IsDescendantOf(workspace) then parts[#parts + 1] = p end
	end
	if #parts < 2 then
		parts = {}
		local f = workspace:FindFirstChild("Field_Roblox")
		for _, n in ipairs({ "Goal_East_Frame", "Goal_West_Frame" }) do
			local g = framePart((f and f:FindFirstChild(n)) or workspace:FindFirstChild(n .. "Live"))
			if g then parts[#parts + 1] = g end
		end
	end
	if #parts < 2 then return {} end
	local sumX = 0
	for _, p in ipairs(parts) do sumX = sumX + p.Position.X end
	local mid = sumX / #parts
	local out = {}
	for _, p in ipairs(parts) do
		local side = (p.Position.X > mid) and 1 or -1
		local t = 0.21428571428571425 * (p.Size.Y / 9.142857142857142)
		out[#out + 1] = {
			part = p, side = side,
			lineX = p.Position.X - side * p.Size.X / 2 + side * t,
			z = p.Position.Z,
			halfWidth = p.Size.Z / 2 - 2 * t,
			height = p.Size.Y - 2 * t,
			base = p.Position.Y - p.Size.Y / 2,
		}
	end
	return out
end

local function ownSign(team, gl)
	local bs = workspace:GetAttribute("BlueSide")
	if bs ~= nil and team then
		local blue = (bs == 1) and 1 or -1
		return (team == "Blue") and blue or -blue, "BlueSide"
	end
	-- fallback: the goal nearest our keeper (or our team's average position)
	local ref = team and keeperOf(team)
	if not ref and team then
		local sum, n = Vector3.zero, 0
		for _, m in ipairs(bodies()) do
			if m:GetAttribute("Team") == team then
				local r = rootOf(m)
				if r then sum = sum + r.Position; n = n + 1 end
			end
		end
		if n > 0 then ref = sum / n end
	end
	if not ref then return nil, "no team" end
	local best, bd
	for _, g in ipairs(gl) do
		local d = math.abs(g.lineX - ref.X)
		if not bd or d < bd then best, bd = g, d end
	end
	return best and best.side, "keeper"
end

local function goalsFor(me)
	local gl = goals()
	if #gl < 2 then return nil, nil, "goals not found" end
	local team = myTeam(me)
	local sign, how = ownSign(team, gl)
	if not sign then return nil, nil, "team unknown (" .. tostring(how) .. ")" end
	local own, enemy
	for _, g in ipairs(gl) do
		if g.side == sign then own = g else enemy = g end
	end
	if not (own and enemy) then return nil, nil, "goal sides unclear" end
	return enemy, own, nil, team
end

-- aim -----------------------------------------------------------------------
local function pickTarget(g, ballPos, keeperPos)
	local margin = math.clamp(g.halfWidth * 0.22, 1.5, 4)
	local reach = math.max(g.halfWidth - margin, 0)
	local dir = flat(Vector3.new(g.lineX, 0, g.z) - ballPos)
	if dir.Magnitude < 0.01 then dir = Vector3.new(-g.side, 0, 0) end
	local right = dir.Unit:Cross(Vector3.yAxis)
	local zA, zB = g.z - reach, g.z + reach
	local z = g.z
	if S.Target == "Auto" then
		if keeperPos then
			z = (math.abs(keeperPos.Z - zA) > math.abs(keeperPos.Z - zB)) and zA or zB
		else
			z = (math.abs(ballPos.Z - zA) > math.abs(ballPos.Z - zB)) and zA or zB
		end
	elseif S.Target == "Far post" then
		z = (math.abs(ballPos.Z - zA) > math.abs(ballPos.Z - zB)) and zA or zB
	elseif S.Target == "Near post" then
		z = (math.abs(ballPos.Z - zA) < math.abs(ballPos.Z - zB)) and zA or zB
	end
	local y
	if S.Height == "Low" then y = g.base + 1.6
	elseif S.Height == "Mid" then y = g.base + g.height * 0.5
	else y = g.base + g.height - 2.2 end
	local p = Vector3.new(g.lineX, y, z)
	local sideOfTarget = flat(p - Vector3.new(g.lineX, 0, g.z)):Dot(right)
	return p, sideOfTarget
end

-- camera that makes the game's aimNow() send the ball from ballPos through target
local function aimCFrame(camPos, ballPos, target)
	local dir = flat(target - ballPos)
	if dir.Magnitude < 0.01 then return nil end
	dir = dir.Unit
	local d
	if math.abs(dir.X) > 0.05 then d = (target.X - camPos.X) / dir.X else d = flat(target - camPos).Magnitude end
	if d <= 0.5 then d = flat(target - camPos).Magnitude end
	local look = dir * d + Vector3.new(0, target.Y - camPos.Y, 0)
	if look.Magnitude < 0.01 then return nil end
	return CFrame.lookAt(camPos, camPos + look.Unit)
end

local aimTarget = nil
pcall(function() RunService:UnbindFromRenderStep(AIM_NAME) end)
RunService:BindToRenderStep(AIM_NAME, Enum.RenderPriority.Camera.Value + 10, function()
	if not aimTarget then return end
	local cam = workspace.CurrentCamera
	local bp = posOf(ballPart())
	if not (cam and bp) then return end
	local cf = aimCFrame(cam.CFrame.Position, bp, aimTarget)
	if cf then cam.CFrame = cf end
end)

-- visuals ---------------------------------------------------------------------
local goalMarks = {}
local function refreshGoals()
	for _, h in pairs(goalMarks) do pcall(function() h:Destroy() end) end
	goalMarks = {}
	if not S.GoalMarkers then return end
	local me = myModel()
	local enemy, own = nil, nil
	if me then enemy, own = goalsFor(me) end
	for _, g in ipairs(goals()) do
		local isEnemy = enemy and g.part == enemy.part
		local isOwn = own and g.part == own.part
		local col = isEnemy and Color3.fromRGB(255, 90, 90) or (isOwn and Color3.fromRGB(80, 160, 255) or Color3.fromRGB(80, 255, 120))
		local h = Instance.new("Highlight")
		h.Adornee = g.part
		h.FillColor = col
		h.FillTransparency = 0.8
		h.OutlineColor = col
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Parent = folder
		goalMarks[#goalMarks + 1] = h
	end
end

local marker = Instance.new("Part")
marker.Name = "ZentynalAimMarker"
marker.Shape = Enum.PartType.Ball
marker.Size = Vector3.new(1.4, 1.4, 1.4)
marker.Anchored, marker.CanCollide, marker.CanQuery, marker.CanTouch = true, false, false, false
marker.Material = Enum.Material.Neon
marker.Color = Color3.fromRGB(255, 220, 60)
marker.Transparency = 1
marker.Parent = workspace.CurrentCamera

local ballHL = Instance.new("Highlight")
ballHL.FillColor = Color3.fromRGB(255, 255, 255)
ballHL.OutlineColor = Color3.fromRGB(255, 220, 60)
ballHL.FillTransparency = 0.6
ballHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
ballHL.Enabled = false
ballHL.Parent = folder

local ballTag = Instance.new("BillboardGui")
ballTag.Size = UDim2.fromOffset(160, 36)
ballTag.StudsOffset = Vector3.new(0, 2.5, 0)
ballTag.AlwaysOnTop = true
ballTag.Enabled = false
ballTag.Parent = folder
local ballText = Instance.new("TextLabel")
ballText.BackgroundTransparency = 1
ballText.Size = UDim2.fromScale(1, 1)
ballText.Font = Enum.Font.GothamBold
ballText.TextSize = 13
ballText.TextColor3 = Color3.new(1, 1, 1)
ballText.TextStrokeTransparency = 0.4
ballText.Parent = ballTag

local playerHL = {}
local TEAM_COL = { Blue = Color3.fromRGB(60, 140, 255), Red = Color3.fromRGB(255, 70, 70) }
local function clearPlayerESP()
	for m, h in pairs(playerHL) do pcall(function() h:Destroy() end) playerHL[m] = nil end
end
local function updatePlayerESP(me)
	if not S.PlayerESP then if next(playerHL) then clearPlayerESP() end return end
	local seen = {}
	for _, m in ipairs(bodies()) do
		if m ~= me and m:IsDescendantOf(workspace) then
			seen[m] = true
			local h = playerHL[m]
			if not h then
				h = Instance.new("Highlight")
				h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				h.FillTransparency = 0.75
				h.Adornee = m
				h.Parent = folder
				playerHL[m] = h
			end
			local col = TEAM_COL[m:GetAttribute("Team")] or Color3.fromRGB(200, 200, 200)
			h.FillColor = col
			h.OutlineColor = (m:GetAttribute("Role") == "Goalkeeper") and Color3.fromRGB(255, 220, 60) or col
		end
	end
	for m, h in pairs(playerHL) do
		if not seen[m] then pcall(function() h:Destroy() end) playerHL[m] = nil end
	end
end

local function possessorName(id)
	if not id or id == 0 then return "loose" end
	for _, m in ipairs(bodies()) do
		if m:GetAttribute("DribbleId") == id then return m.Name end
	end
	return "id " .. tostring(id)
end

-- input -------------------------------------------------------------------------
local function findShootButton()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local ui = pg and pg:FindFirstChild("GameUI")
	local mb = ui and ui:FindFirstChild("Mobile")
	mb = mb and mb:FindFirstChild("Buttons")
	local b = mb and mb:FindFirstChild("Shoot")
	if b and b:IsA("GuiObject") and b.Visible and b.AbsoluteSize.X > 0 then return b end
	return nil
end

local function guiCenter(b)
	local c = b.AbsolutePosition + b.AbsoluteSize / 2
	local sg = b:FindFirstAncestorOfClass("ScreenGui")
	if not (sg and sg.IgnoreGuiInset) then c = c + GuiService:GetGuiInset() end
	return c
end

local function fireSig(sig, ...)
	if not sig then return false end
	if type(firesignal) == "function" then return (pcall(firesignal, sig, ...)) end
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

local window -- set after UI build
local function clickPoint()
	local vp = workspace.CurrentCamera.ViewportSize
	local cands = {
		Vector2.new(vp.X * 0.5, vp.Y * 0.5), Vector2.new(vp.X * 0.08, vp.Y * 0.5),
		Vector2.new(vp.X * 0.92, vp.Y * 0.5), Vector2.new(vp.X * 0.5, vp.Y * 0.12),
	}
	local main = window and window.Main
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	for _, c in ipairs(cands) do
		local blocked = false
		if main and main.Visible and main.AbsoluteSize.X > 0 then
			local p, s = main.AbsolutePosition, main.AbsoluteSize
			if c.X >= p.X and c.X <= p.X + s.X and c.Y >= p.Y and c.Y <= p.Y + s.Y then blocked = true end
		end
		if not blocked and pg then
			local ok, list = pcall(function() return pg:GetGuiObjectsAtPosition(c.X, c.Y - GuiService:GetGuiInset().Y) end)
			if ok and list then
				for _, o in ipairs(list) do
					if o.Active and o.Visible then blocked = true break end
				end
			end
		end
		if not blocked then return c end
	end
	return cands[1]
end

local MOBILE_METHODS = { "Touch", "Signals", "Mouse on button" }
local autoMethod = 1

local function mobileKick(hold, method)
	local b = findShootButton()
	if not b then return false, "mobile shoot button not visible" end
	local c = guiCenter(b)
	if method == "Signals" then
		fireSig(b.MouseButton1Down, c.X, c.Y)
		task.wait(hold)
		fireSig(b.MouseButton1Up, c.X, c.Y)
		fireSig(b.MouseButton1Click)
		fireSig(b.Activated)
	elseif method == "Mouse on button" then
		VIM:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 0)
		task.wait(hold)
		VIM:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 0)
	else
		VIM:SendTouchEvent(9071, 0, c.X, c.Y)
		task.wait(hold)
		VIM:SendTouchEvent(9071, 2, c.X, c.Y)
	end
	return true, method
end

local function holdKick(hold, curveKey)
	local mode = S.InputMode
	if mode == "Auto" then mode = isMobile() and MOBILE_METHODS[autoMethod] or "PC mouse" end
	if mode ~= "PC mouse" then return mobileKick(hold, mode) end
	local c = clickPoint()
	if curveKey then VIM:SendKeyEvent(true, curveKey, false, game) end
	VIM:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 0)
	task.wait(hold)
	VIM:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 0)
	if curveKey then task.wait(0.05); VIM:SendKeyEvent(false, curveKey, false, game) end
	return true, "PC mouse"
end

-- shot logic ----------------------------------------------------------------------
local busy, lastShot = false, 0
local lastReason, lastResult = "idle", "-"
local shots, kicked = 0, 0
local fails = 0

local function hasBall(me, ball)
	local id = me:GetAttribute("DribbleId")
	return id ~= nil and id ~= 0 and ball:GetAttribute("Possessor") == id, id
end

-- returns plan table or nil, reason
local function planShot(me, ignoreRange)
	local ball = ballOf()
	if not (me and ball) then return nil, "no ball / character" end
	local has, id = hasBall(me, ball)
	if not has then return nil, "you do not have the ball" end
	local r = rootOf(me)
	local bp = posOf(ballPart())
	if not (r and bp) then return nil, "no root / ball part" end
	local enemy, own, err, team = goalsFor(me)
	if not enemy then return nil, err end
	local goalPt = Vector3.new(enemy.lineX, bp.Y, enemy.z)
	local dist = flat(goalPt - bp).Magnitude
	if not ignoreRange then
		if dist > S.ShootRange then return nil, "out of range (" .. math.floor(dist) .. ")" end
		if math.abs(own.lineX - bp.X) < math.abs(enemy.lineX - bp.X) then return nil, "in own half" end
		if (bp.X - enemy.lineX) * enemy.side > 0 then return nil, "behind goal line" end
	end
	local otherTeam = (team == "Blue") and "Red" or "Blue"
	local keeperPos = keeperOf(otherTeam)
	local target, tSide = pickTarget(enemy, bp, keeperPos)
	local shotDir = flat(target - bp)
	if not ignoreRange and S.FacingCheck ~= "Off" and shotDir.Magnitude > 0.01 then
		local look
		if S.FacingCheck == "Camera" then look = flat(workspace.CurrentCamera.CFrame.LookVector) else look = flat(r.CFrame.LookVector) end
		if look.Magnitude > 0.01 then
			local ang = math.deg(math.acos(math.clamp(look.Unit:Dot(shotDir.Unit), -1, 1)))
			if ang > S.FacingAngle then return nil, "facing " .. math.floor(ang) .. " deg away" end
		end
	end
	local curveKey
	if S.Curve and not isMobile() then
		-- curve back toward the middle of the goal: target on the right -> curve left (Q)
		local key = (tSide > 0) and Enum.KeyCode.Q or Enum.KeyCode.E
		if S.InvertCurve then key = (key == Enum.KeyCode.Q) and Enum.KeyCode.E or Enum.KeyCode.Q end
		curveKey = key
	end
	return { target = target, curveKey = curveKey, dist = dist, id = id }
end

local function shoot(plan)
	busy, lastShot = true, os.clock()
	shots = shots + 1
	task.spawn(function()
		local ball = ballOf()
		local relBefore = ball and ball:GetAttribute("ReleasedAt")
		if S.TargetMarker then marker.CFrame = CFrame.new(plan.target); marker.Transparency = 0.2 end
		if S.AimLock then aimTarget = plan.target end
		RunService.RenderStepped:Wait()
		RunService.RenderStepped:Wait()
		if S.Humanize then task.wait(0.08 + math.random() * 0.22) end
		local hold = math.max(FULL_CHARGE * S.Power / 100, 0.08)
		if S.Humanize then hold = hold * (0.92 + math.random() * 0.16) end
		local ok, res, how = pcall(holdKick, hold, plan.curveKey)
		task.wait(0.25) -- keep the aim through the release and the armed window start
		local landed = false
		local t0 = os.clock()
		while os.clock() - t0 < 0.6 do
			ball = ballOf()
			if ball and (ball:GetAttribute("ReleasedBy") == plan.id and ball:GetAttribute("ReleasedAt") ~= relBefore) then landed = true break end
			if ball and ball:GetAttribute("Possessor") ~= plan.id then landed = true break end
			RunService.Heartbeat:Wait()
		end
		aimTarget = nil
		marker.Transparency = 1
		if landed then
			kicked = kicked + 1
			fails = 0
			lastResult = "kicked (" .. tostring(how or res) .. ")"
		else
			fails = fails + 1
			lastResult = (ok and res ~= false) and ("no kick (" .. tostring(how or res) .. ")") or ("input failed: " .. tostring(how or res))
			if S.InputMode == "Auto" and isMobile() and fails >= 2 then
				autoMethod = autoMethod % #MOBILE_METHODS + 1
				fails = 0
				lastResult = lastResult .. " -> trying " .. MOBILE_METHODS[autoMethod]
			end
		end
		dbg("shot", math.floor(plan.dist), lastResult)
		busy = false
	end)
end

local function manualShot()
	if busy then return "busy" end
	local me = myModel()
	local plan, why = planShot(me, true)
	if not plan then return "No shot: " .. tostring(why) end
	shoot(plan)
	return "Shooting at " .. math.floor(plan.dist) .. " studs"
end

conns[#conns + 1] = RunService.Heartbeat:Connect(function()
	if not (S.AutoShoot and allowed()) or busy then return end
	if os.clock() - lastShot < S.Cooldown then return end
	local plan, why = planShot(myModel(), false)
	if not plan then lastReason = why return end
	lastReason = "shooting"
	shoot(plan)
end)

-- visuals loop + status
local statusLabel
local lastGoalRefresh, lastStatus = 0, 0
conns[#conns + 1] = RunService.RenderStepped:Connect(function()
	local me = myModel()
	local ball = ballOf()
	local bpart = ballPart()
	ballHL.Enabled = S.BallESP and bpart ~= nil
	ballTag.Enabled = S.BallESP and bpart ~= nil
	if S.BallESP and bpart then
		ballHL.Adornee = ballOf()
		ballTag.Adornee = bpart
		local mine = me and hasBall(me, ball)
		local dist = me and rootOf(me) and math.floor((rootOf(me).Position - bpart.Position).Magnitude) or 0
		ballText.Text = (mine and "YOUR BALL" or possessorName(ball:GetAttribute("Possessor"))) .. "  " .. dist .. "m"
	end
	updatePlayerESP(me)
	local now = os.clock()
	if now - lastGoalRefresh > 5 then lastGoalRefresh = now; refreshGoals() end
	if statusLabel and now - lastStatus > 0.4 then
		lastStatus = now
		local team = myTeam(me) or "?"
		local why = lastReason
		if not S.AutoShoot then why = "auto shoot off" elseif not allowed() then why = "not allowed (enable Private game)" end
		pcall(function() statusLabel:Set(("Team %s | %s | last: %s | %d/%d kicked"):format(team, why, lastResult, kicked, shots)) end)
	end
end)

-- probe ------------------------------------------------------------------------------
local function probe()
	local lines = {}
	local function log(...)
		local t = table.pack(...)
		for i = 1, t.n do t[i] = tostring(t[i]) end
		lines[#lines + 1] = table.concat(t, " ")
	end
	log("=== Zentynal soccer probe v2 ===")
	log("isLocal:", isBot(), "mobile:", isMobile(), "BlueSide:", workspace:GetAttribute("BlueSide"))
	local me = myModel()
	log("me:", me and me:GetFullName(), "team:", myTeam(me), "role:", me and me:GetAttribute("Role"), "DribbleId:", me and me:GetAttribute("DribbleId"))
	local r = rootOf(me)
	log("root part:", r and r:GetFullName())
	for _, g in ipairs(goals()) do
		log("goal", g.part:GetFullName(), "side", g.side, "lineX", math.floor(g.lineX), "z", math.floor(g.z), "halfWidth", math.floor(g.halfWidth * 10) / 10, "height", math.floor(g.height * 10) / 10)
	end
	if me then
		local en, own, err = goalsFor(me)
		log("enemy goal:", en and en.part.Name, "own goal:", own and own.part.Name, "err:", err)
		local plan, why = planShot(me, true)
		log("plan (no range check):", plan and tostring(plan.target) or why)
	end
	local ball = ballOf()
	log("ball:", ball and ball:GetFullName(), "possessor:", ball and ball:GetAttribute("Possessor"))
	local sb = findShootButton()
	log("mobile shoot button:", sb and sb:GetFullName(), "auto method:", MOBILE_METHODS[autoMethod])
	log("last reason:", lastReason, "last result:", lastResult, "kicked", kicked, "of", shots)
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

-- UI -----------------------------------------------------------------------------------
window = Hub.Create({ Game = "Ragdoll Soccer (Private)", Supported = true })
window:AddGroup("Ragdoll Soccer")
local function notify(t, c) pcall(function() window:Notify({ Title = t, Content = c, Duration = 4 }) end) end

local tab = window:AddTab("Shooting", "Shooting")
local sec = tab:Section("Auto shoot", "Left")
sec:Label("Private game: allows auto shoot outside bot matches. Use only where everyone present agreed.")
statusLabel = sec:Label("Status: starting")
sec:Toggle({ Text = "Private game", Default = S.PrivateGame, Callback = function(v) S.PrivateGame = v end })
sec:Toggle({ Text = "Auto shoot (enemy goal only)", Default = S.AutoShoot, Callback = function(v) S.AutoShoot = v end })
sec:Toggle({ Text = "Aim lock (camera aims at target)", Default = S.AimLock, Callback = function(v) S.AimLock = v end })
sec:Slider({ Text = "Shoot range", Min = 20, Max = 200, Default = S.ShootRange, Increment = 5, Callback = function(v) S.ShootRange = v end })
sec:Slider({ Text = "Shot power %", Min = 30, Max = 100, Default = S.Power, Increment = 5, Callback = function(v) S.Power = v end })
sec:Slider({ Text = "Cooldown (s)", Min = 0.5, Max = 10, Default = S.Cooldown, Increment = 0.5, Callback = function(v) S.Cooldown = v end })
sec:Toggle({ Text = "Humanize timing", Default = S.Humanize, Callback = function(v) S.Humanize = v end })

local sec2 = tab:Section("Aim", "Right")
sec2:Dropdown({ Text = "Target", Options = { "Auto", "Far post", "Near post", "Center" }, Default = S.Target, Callback = function(v) S.Target = v end })
sec2:Dropdown({ Text = "Height", Options = { "Low", "Mid", "High" }, Default = S.Height, Callback = function(v) S.Height = v end })
sec2:Dropdown({ Text = "Facing check", Options = { "Body", "Camera", "Off" }, Default = S.FacingCheck, Callback = function(v) S.FacingCheck = v end })
sec2:Slider({ Text = "Max facing angle", Min = 20, Max = 180, Default = S.FacingAngle, Increment = 5, Callback = function(v) S.FacingAngle = v end })
sec2:Toggle({ Text = "Curve shots (PC only, Q/E)", Default = S.Curve, Callback = function(v) S.Curve = v end })
sec2:Toggle({ Text = "Invert curve side", Default = S.InvertCurve, Callback = function(v) S.InvertCurve = v end })
sec2:Keybind({ Text = "Aimed shot key (PC)", Default = S.ShotKey, Changed = function(k) S.ShotKey = k end, Callback = function()
	if not allowed() then notify("Shot", "Enable Private game first.") return end
	local msg = manualShot()
	if msg ~= "busy" then dbg(msg) end
end })
sec2:Button({ Text = "Aimed shot now", Callback = function()
	if not allowed() then notify("Shot", "Enable Private game first.") return end
	notify("Shot", manualShot())
end })

local tab2 = window:AddTab("Visuals", "Visuals")
local v1 = tab2:Section("ESP", "Left")
v1:Toggle({ Text = "Goal markers (red = enemy, blue = own)", Default = S.GoalMarkers, Callback = function(v) S.GoalMarkers = v; refreshGoals() end })
v1:Toggle({ Text = "Aim target marker", Default = S.TargetMarker, Callback = function(v) S.TargetMarker = v end })
v1:Toggle({ Text = "Ball ESP (owner + distance)", Default = S.BallESP, Callback = function(v) S.BallESP = v end })
v1:Toggle({ Text = "Player ESP (team colours, keepers gold)", Default = S.PlayerESP, Callback = function(v) S.PlayerESP = v end })

local tab3 = window:AddTab("Debug", "Debug")
local d1 = tab3:Section("Input + debug", "Left")
d1:Dropdown({ Text = "Kick input", Options = { "Auto", "PC mouse", "Touch", "Signals", "Mouse on button" }, Default = S.InputMode, Callback = function(v) S.InputMode = v end })
d1:Toggle({ Text = "Debug prints (F9)", Default = S.Debug, Callback = function(v) S.Debug = v end })
d1:Button({ Text = "Test kick (no aim, no checks)", Callback = function()
	task.spawn(function()
		local ok, res, how = pcall(holdKick, FULL_CHARGE * S.Power / 100, nil)
		print("[Zentynal] test kick:", ok, res, how)
	end)
end })
d1:Button({ Text = "Probe (copies to clipboard + F9)", Callback = function() notify("Probe", probe()) end })
Hub.AddSettings(window)

refreshGoals()

ENV.ZentynalBotCleanup = function()
	aimTarget = nil
	pcall(function() RunService:UnbindFromRenderStep(AIM_NAME) end)
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	clearPlayerESP()
	pcall(function() marker:Destroy() end)
	pcall(function() folder:Destroy() end)
end
