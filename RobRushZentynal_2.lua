end
end
end
local res = HookOriginals.computeShot(weaponCfg, footPos, crouchAlpha, usedCamCF, aimed, useFilter)
if type(res) ~= "table" then return res end
if State.GunMods.NoSpread and typeof(usedCamCF) == "CFrame" then
local bd = usedCamCF.LookVector
res.dir = bd
res.inputDir = bd
res.spreadX = 0
res.spreadY = 0
if type(res.pellets) == "table" then
for i = 1, #res.pellets do res.pellets[i] = bd end
end
end
if State.SilentAim.Enabled then
if tChar and tPart then
aimPt = aimPt or getPredictedPos(tPart, tChar, State.SilentAim) or tPart.Position
local camPos = typeof(camCFrame) == "CFrame" and camCFrame.Position or nil
local eyeOrig = getMyEyeOrigin(camPos)
local orig = res.inputOrigin or res.origin or camPos or eyeOrig
if orig then
if isCharSeated(tChar) then
local gunRange = math.max((res.range and res.range > 10) and res.range or 0, getEquippedGunRange())
local solvedOrig, aimDir, solvedPt, solvedPart, wasOffset = solveCarShotOriginAndPt(
orig, eyeOrig, camPos, tChar, tPart, aimPt, gunRange, State.SilentAim
)
if solvedOrig and aimDir then
local dist = (solvedPt - solvedOrig).Magnitude
if wasOffset then
res.origin = solvedOrig
res.inputOrigin = solvedOrig
res.start = 0
elseif dist <= (res.start or 0) + 0.5 then
res.start = 0
end
res.blocked = false
res.inputDir = aimDir
res.dir = aimDir
res.spreadX = 0
res.spreadY = 0
if type(res.pellets) == "table" then
for i = 1, #res.pellets do res.pellets[i] = aimDir end
end
ActiveSilentShot = {
hit = true,
char = tChar,
part = solvedPart or tPart,
aimPos = solvedPt,
origin = solvedOrig,
dir = aimDir,
offset = wasOffset == true,
res = res,
expire = os.clock() + 0.25,
}
return res
end
else
local delta = aimPt - orig
local dist = delta.Magnitude
if dist > 0.05 and dist <= (res.range or 1000) then
local aimDir = delta.Unit
if dist <= (res.start or 0) + 0.5 then res.start = 0 end
res.inputDir = aimDir
res.dir = aimDir
res.spreadX = 0
res.spreadY = 0
if type(res.pellets) == "table" then
for i = 1, #res.pellets do res.pellets[i] = aimDir end
end
ActiveSilentShot = {
hit = true,
char = tChar,
part = tPart,
aimPos = aimPt,
origin = orig,
dir = aimDir,
offset = false,
res = res,
expire = os.clock() + 0.25,
}
return res
end
end
end
end
ActiveSilentShot = { hit = false, res = res, expire = os.clock() + 0.25 }
end
return res
end
end
if type(Mods.GunFeel.castPellet) == "function" then
HookOriginals.castPellet = Mods.GunFeel.castPellet
Mods.GunFeel.castPellet = function(shotTbl, pelletDir)
local shot = ActiveSilentShot
local active = not Unloaded and State.SilentAim.Enabled
and shot and shot.res == shotTbl and shot.hit and os.clock() <= shot.expire
local castDir = (active and shot.dir) or pelletDir
local hit, startPos = HookOriginals.castPellet(shotTbl, castDir)
if not active then
return hit, startPos
end
local tChar, tPart = shot.char, shot.part
if tChar and tPart and tChar.Parent and tPart.Parent then
startPos = startPos or shot.origin or (shotTbl.origin + castDir * (shotTbl.start or 0))
local aimPt = shot.aimPos or tPart.Position
local delta = aimPt - startPos
local dist = delta.Magnitude
if dist <= math.max(shotTbl.range or 1000, 1200) then
local hitOk = hit and hit.Instance and hit.Instance:IsDescendantOf(tChar)
if not hitOk then
local norm = dist > 0.01 and (startPos - aimPt).Unit or -castDir
return {
Instance = tPart,
Position = aimPt,
Normal = norm,
Material = tPart.Material or Enum.Material.Plastic,
Distance = dist,
}, startPos
end
end
end
return hit, startPos
end
end
end
local oldNamecall = nil
if hookmetamethod and getnamecallmethod and (Remotes.Combat or Remotes.FallEvent) then
local okHook, prev = pcall(function()
return hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
local method = getnamecallmethod()
if not Unloaded and not checkcaller() and method == "FireServer" then
if Remotes.FallEvent and self == Remotes.FallEvent and State.Movement.NoFallDamage then
return nil
end
if Remotes.Combat and self == Remotes.Combat then
local argc = select("#", ...)
local args = { ... }
if args[1] == "shoot" and State.SilentAim.Enabled then
local shot = ActiveSilentShot
local tChar, tPart, aimPt, shotOrig, wasOffset = nil, nil, nil, nil, false
if shot and os.clock() <= shot.expire then
if not shot.hit then
return oldNamecall(self, table.unpack(args, 1, argc))
end
tChar, tPart, aimPt, shotOrig, wasOffset = shot.char, shot.part, shot.aimPos, shot.origin, shot.offset == true
else
tChar, tPart = pickSilentTarget()
aimPt = tPart and getPredictedPos(tPart, tChar, State.SilentAim) or nil
end
if tChar and tPart and tChar.Parent and tPart.Parent then
local targetPos = aimPt or tPart.Position
local cam = workspace.CurrentCamera
local origin = (wasOffset and shotOrig)
or (typeof(args[2]) == "Vector3" and args[2])
or shotOrig
or (cam and cam.CFrame.Position)
if origin then
local aimDir
if not shotOrig and isCharSeated(tChar) then
local camPos = cam and cam.CFrame.Position
local eyeOrig = getMyEyeOrigin(camPos)
local sOrig, sDir, sPt, sPart, sOff = solveCarShotOriginAndPt(
origin, eyeOrig, camPos, tChar, tPart, targetPos, getEquippedGunRange(), State.SilentAim
)
if sOrig and sDir then
origin = sOrig
aimDir = sDir
targetPos = sPt or targetPos
tPart = sPart or tPart
wasOffset = sOff == true
end
end
if not aimDir then
local delta = targetPos - origin
if delta.Magnitude > 0.05 then
aimDir = delta.Unit
end
end
if aimDir then
if wasOffset or typeof(args[2]) ~= "Vector3" then
args[2] = origin
end
if type(args[6]) == "table" then
local p6 = table.clone(args[6])
p6.direction = aimDir
args[6] = p6
end
if type(args[3]) == "table" then
for i = 1, #args[3] do args[3][i] = targetPos end
if type(args[4]) == "table" then
for i = 1, #args[3] do args[4][i] = tPart end
end
if type(args[5]) == "table" then
for i = 1, #args[3] do args[5][i] = false end
end
elseif typeof(args[3]) == "Vector3" or args[4] ~= nil then
args[3] = targetPos
args[4] = tPart
end
if State.Tracers.Enabled then
task.spawn(spawnTracer, args[2] or origin, targetPos)
end
local outCount = (type(args[6]) == "table") and math.max(argc, 6) or argc
return oldNamecall(self, table.unpack(args, 1, outCount))
end
end
end
elseif args[1] == "aim" and State.SilentAim.Enabled then
local tChar, tPart, aimPt, shotOrig, wasOffset = nil, nil, nil, nil, false
if ActiveSilentShot and ActiveSilentShot.hit and os.clock() <= ActiveSilentShot.expire then
tChar, tPart, aimPt, shotOrig, wasOffset = ActiveSilentShot.char, ActiveSilentShot.part, ActiveSilentShot.aimPos, ActiveSilentShot.origin, ActiveSilentShot.offset == true
else
tChar, tPart = getBestTarget(State.SilentAim)
aimPt = tPart and getPredictedPos(tPart, tChar, State.SilentAim) or nil
end
if tChar and tPart and tChar.Parent and tPart.Parent then
local cam = workspace.CurrentCamera
local orig = (wasOffset and shotOrig)
or (typeof(args[4]) == "Vector3" and args[4])
or shotOrig
or (cam and cam.CFrame.Position or tPart.Position)
local d = (aimPt or tPart.Position) - orig
if d.Magnitude > 0.05 then
return oldNamecall(self, "aim", tChar, d.Unit, orig)
end
end
end
end
end
return oldNamecall(self, ...)
end))
end)
if okHook then oldNamecall = prev end
end
local function getGuiRoot()
if gethui then
local ok, root = pcall(gethui)
if ok and root then return root end
end
return CoreGui or LocalPlayer:WaitForChild("PlayerGui")
end
local EffectsGui = Instance.new("ScreenGui")
EffectsGui.Name = "ZentynalRobRushFX"
EffectsGui.ResetOnSpawn = false
EffectsGui.IgnoreGuiInset = true
EffectsGui.DisplayOrder = 45
EffectsGui.Parent = getGuiRoot()
local HitOverlayFrame = Instance.new("Frame", EffectsGui)
HitOverlayFrame.Size = UDim2.fromScale(1, 1)
HitOverlayFrame.BackgroundColor3 = State.HitEffects.HitOverlayColor
HitOverlayFrame.BackgroundTransparency = 1
HitOverlayFrame.BorderSizePixel = 0
local NotifyHolder = Instance.new("Frame", EffectsGui)
NotifyHolder.AnchorPoint = Vector2.new(0.5, 0)
NotifyHolder.Position = UDim2.new(0.5, 0, 0.14, 0)
NotifyHolder.Size = UDim2.fromOffset(310, 140)
NotifyHolder.BackgroundTransparency = 1
local NotifyLayout = Instance.new("UIListLayout", NotifyHolder)
NotifyLayout.Padding = UDim.new(0, 4)
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
local ToastHolder = Instance.new("Frame", EffectsGui)
ToastHolder.AnchorPoint = Vector2.new(1, 1)
ToastHolder.Position = UDim2.new(1, -18, 1, -18)
ToastHolder.Size = UDim2.fromOffset(256, 260)
ToastHolder.BackgroundTransparency = 1
local ToastLayout = Instance.new("UIListLayout", ToastHolder)
ToastLayout.Padding = UDim.new(0, 8)
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
local function pushToast(title, subtitle, duration)
if not ToastHolder or not ToastHolder.Parent then return end
local cards = {}
for _, ch in ipairs(ToastHolder:GetChildren()) do
if ch:IsA("Frame") then table.insert(cards, ch) end
end
if #cards >= 4 then cards[1]:Destroy() end
local dur = math.max(1.5, duration or 4)
local card = Instance.new("Frame")
card.Size = UDim2.new(1, 0, 0, 56)
card.BackgroundColor3 = Color3.fromRGB(14, 15, 21)
card.BackgroundTransparency = 0.04
card.BorderSizePixel = 0
card.ClipsDescendants = true
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
local st = Instance.new("UIStroke", card)
st.Color = Color3.fromRGB(38, 40, 52)
st.Thickness = 1
local tLbl = Instance.new("TextLabel", card)
tLbl.Position = UDim2.fromOffset(12, 8)
tLbl.Size = UDim2.new(1, -34, 0, 16)
tLbl.BackgroundTransparency = 1
tLbl.Font = Enum.Font.GothamBold
tLbl.TextSize = 12
tLbl.TextXAlignment = Enum.TextXAlignment.Left
tLbl.TextColor3 = Color3.fromRGB(225, 45, 57)
tLbl.Text = tostring(title or "Rob Rush")
local mLbl = Instance.new("TextLabel", card)
mLbl.Position = UDim2.fromOffset(12, 26)
mLbl.Size = UDim2.new(1, -22, 0, 16)
mLbl.BackgroundTransparency = 1
mLbl.Font = Enum.Font.Gotham
mLbl.TextSize = 11
mLbl.TextTruncate = Enum.TextTruncate.AtEnd
mLbl.TextXAlignment = Enum.TextXAlignment.Left
mLbl.TextColor3 = Color3.fromRGB(220, 224, 234)
mLbl.Text = tostring(subtitle or "")
local closeBtn = Instance.new("TextButton", card)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -6, 0, 6)
closeBtn.Size = UDim2.fromOffset(18, 18)
closeBtn.BackgroundTransparency = 1
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.fromRGB(130, 136, 154)
closeBtn.Text = "×"
local prog = Instance.new("Frame", card)
prog.AnchorPoint = Vector2.new(0, 1)
prog.Position = UDim2.new(0, 0, 1, 0)
prog.Size = UDim2.new(1, 0, 0, 2)
prog.BackgroundColor3 = Color3.fromRGB(225, 45, 57)
prog.BorderSizePixel = 0
card.Parent = ToastHolder
local closed = false
local function dismiss()
if closed or not card or not card.Parent then return end
closed = true
local tw = TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
BackgroundTransparency = 1,
})
tw:Play()
task.delay(0.23, function()
if card and card.Parent then card:Destroy() end
end)
end
closeBtn.MouseButton1Click:Connect(dismiss)
TweenService:Create(prog, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
task.delay(dur, dismiss)
end
local function playCustomHitSound()
local s = Instance.new("Sound")
s.SoundId = State.HitEffects.HitSoundId
s.Volume = State.HitEffects.HitSoundVolume
s.PlaybackSpeed = State.HitEffects.HitSoundPitch
s.Parent = SoundService
s:Play()
task.delay(2.5, function()
if s and s.Parent then s:Destroy() end
end)
end
local function pushHitNotify(victim, dmg, kind, isKill)
if #NotifyHolder:GetChildren() > 6 then
for _, ch in ipairs(NotifyHolder:GetChildren()) do
if ch:IsA("TextLabel") then ch:Destroy(); break end
end
end
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(1, 0, 0, 22)
lbl.BackgroundColor3 = Color3.fromRGB(16, 18, 25)
lbl.BackgroundTransparency = 0.25
lbl.BorderSizePixel = 0
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 12
local nameStr = victim and victim.Name or "Target"
local boneStr = kind == "head" and "HEAD" or (kind == "punch" and "MELEE" or "BODY")
lbl.TextColor3 = kind == "head" and Color3.fromRGB(255, 95, 95) or Color3.fromRGB(235, 240, 250)
lbl.Text = string.format("Hit %s (%s) -%d%s", nameStr, boneStr, math.floor((tonumber(dmg) or 0) + 0.5), isKill and " [KILL]" or "")
Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 4)
lbl.Parent = NotifyHolder
task.delay(1.7, function()
if lbl and lbl.Parent then
local tw = TweenService:Create(lbl, TweenInfo.new(0.25), { TextTransparency = 1, BackgroundTransparency = 1 })
tw:Play()
tw.Completed:Wait()
if lbl and lbl.Parent then lbl:Destroy() end
end
end)
end
local function applyHitCham(victimModel)
if not victimModel or not victimModel.Parent then return end
if HitChamsStore[victimModel] and HitChamsStore[victimModel].Parent then
HitChamsStore[victimModel]:Destroy()
end
local hl = Instance.new("Highlight")
hl.Name = "__RRHitCham"
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.FillColor = State.HitEffects.HitChamsColor
hl.OutlineColor = Color3.new(1, 1, 1)
hl.FillTransparency = 0.25
hl.OutlineTransparency = 0.1
hl.Adornee = victimModel
hl.Parent = victimModel
HitChamsStore[victimModel] = hl
local dur = math.max(0.1, State.HitEffects.HitChamsDuration)
TweenService:Create(hl, TweenInfo.new(dur), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
task.delay(dur + 0.05, function()
if hl and hl.Parent then hl:Destroy() end
end)
end
if Remotes.Combat then
trackConn(Remotes.Combat.OnClientEvent, function(ev, victimOrShooter, arg2, arg3, arg4, attackerPlayer, _, _, isKill)
if Unloaded then return end
if ev == "shot" then
if State.Tracers.Enabled and (not State.Tracers.OwnOnly or victimOrShooter == LocalPlayer.Character) then
if typeof(arg3) == "Vector3" and victimOrShooter then
local h = victimOrShooter:FindFirstChild("Head")
if h then spawnTracer(h.Position, arg3) end
end
end
elseif ev == "hit" and attackerPlayer == LocalPlayer then
if State.HitEffects.HitSound then playCustomHitSound() end
if State.HitEffects.HitNotify then pushHitNotify(victimOrShooter, arg2, arg4, isKill == true) end
if State.HitEffects.HitOverlay then
HitOverlayFrame.BackgroundColor3 = State.HitEffects.HitOverlayColor
HitOverlayFrame.BackgroundTransparency = isKill and 0.65 or 0.78
TweenService:Create(HitOverlayFrame, TweenInfo.new(0.28), { BackgroundTransparency = 1 }):Play()
end
if State.HitEffects.HitChams and typeof(victimOrShooter) == "Instance" and victimOrShooter:IsA("Model") then
applyHitCham(victimOrShooter)
end
end
end)
end
local function clearSelfChams()
if SelfChamHighlight and SelfChamHighlight.Parent then SelfChamHighlight:Destroy() end
SelfChamHighlight = nil
for part, orig in pairs(SelfChamBackups) do
if part and part.Parent then
pcall(function() part.Material = orig.Material; part.Color = orig.Color end)
end
end
table.clear(SelfChamBackups)
end
local function applySelfChams()
local char = LocalPlayer.Character
if not State.SelfChams.Enabled or not char or not char.Parent then
clearSelfChams()
return
end
local matMap = {
ForceField = Enum.Material.ForceField,
Neon = Enum.Material.Neon,
Glass = Enum.Material.Glass,
SmoothPlastic = Enum.Material.SmoothPlastic,
}
local targetMat = matMap[State.SelfChams.Material] or Enum.Material.ForceField
for _, desc in ipairs(char:GetDescendants()) do
if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" and not desc.Name:find("Hitbox") and desc.Name ~= "RRHitHead" then
if not SelfChamBackups[desc] then
SelfChamBackups[desc] = { Material = desc.Material, Color = desc.Color }
end
desc.Material = targetMat
desc.Color = State.SelfChams.Color
end
end
if not SelfChamHighlight or SelfChamHighlight.Parent ~= char then
if SelfChamHighlight then SelfChamHighlight:Destroy() end
local hl = Instance.new("Highlight")
hl.Name = "__RRSelfCham"
hl.DepthMode = Enum.HighlightDepthMode.Occluded
hl.Adornee = char
hl.Parent = char
SelfChamHighlight = hl
end
SelfChamHighlight.FillColor = State.SelfChams.Color
SelfChamHighlight.FillTransparency = State.SelfChams.FillTransparency
SelfChamHighlight.OutlineColor = State.SelfChams.OutlineColor
SelfChamHighlight.OutlineTransparency = State.SelfChams.OutlineTransparency
end
local function restoreHitboxForPlayer(plr)
local list = ExpandedParts[plr]
if not list then return end
for part, orig in pairs(list) do
if part and part.Parent then
pcall(function()
part.Size = orig.Size
part.Transparency = orig.Transparency
part.CanCollide = orig.CanCollide
part.Massless = orig.Massless
end)
end
end
ExpandedParts[plr] = nil
end
local function restoreAllHitboxes()
for plr in pairs(ExpandedParts) do restoreHitboxForPlayer(plr) end
end
local function stepHitboxExpander()
if not State.Hitbox.Enabled then
if next(ExpandedParts) then restoreAllHitboxes() end
return
end
local targetList = PART_MAP[State.Hitbox.Part] or PART_MAP.Head
local scale = State.Hitbox.Scale
local transp = State.Hitbox.Transparency
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
local char = plr.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local skip = not char or not hum
or (State.Hitbox.AliveCheck and hum.Health <= 0)
or (State.Hitbox.TeamCheck and isTeammate(plr, char))
if skip then
restoreHitboxForPlayer(plr)
else
local chosen = nil
for _, nm in ipairs(targetList) do
local p = char:FindFirstChild(nm)
if p and p:IsA("BasePart") then chosen = p; break end
end
if chosen then
ExpandedParts[plr] = ExpandedParts[plr] or {}
for oldPart, oldOrig in pairs(ExpandedParts[plr]) do
if oldPart ~= chosen and oldPart.Parent then
oldPart.Size = oldOrig.Size
oldPart.Transparency = oldOrig.Transparency
oldPart.CanCollide = oldOrig.CanCollide
oldPart.Massless = oldOrig.Massless
ExpandedParts[plr][oldPart] = nil
end
end
if not ExpandedParts[plr][chosen] then
ExpandedParts[plr][chosen] = {
Size = chosen.Size,
Transparency = chosen.Transparency,
CanCollide = chosen.CanCollide,
Massless = chosen.Massless,
}
end
chosen.Size = ExpandedParts[plr][chosen].Size * scale
chosen.Transparency = transp
chosen.CanCollide = false
chosen.Massless = true
end
end
end
end
end
local TriggerHoverSince = 0
local LastAutoShotAt = 0
local LastKillAuraAt = 0
local LastMeleeAt = 0
local MeleeCombo = 1
local KillRayParams = RaycastParams.new()
KillRayParams.FilterType = Enum.RaycastFilterType.Exclude
local KillExcl = {}
local function isHoldInputDown(keyOrType)
if typeof(keyOrType) == "EnumItem" then
if keyOrType.EnumType == Enum.UserInputType then
return UserInputService:IsMouseButtonPressed(keyOrType)
elseif keyOrType.EnumType == Enum.KeyCode then
return UserInputService:IsKeyDown(keyOrType)
end
end
return false
end
local function canPlayerActInCombat()
if UserInputService:GetFocusedTextBox() then return false end
local char, hum = getChar()
if not char or not isAlive(char, hum) or isKnocked(char) then return false end
local stateAttr = char:GetAttribute("RRState")
if stateAttr == "Dead" or stateAttr == "Arrested" or stateAttr == "Surrender" or stateAttr == "GettingUp" then
return false
end
if hum.SeatPart then return false end
return true
end
local function stepAimbot(dt)
if not State.Aimbot.Enabled then return end
if not State.Aimbot.AlwaysOn and not isHoldInputDown(State.Aimbot.HoldKey) then return end
if not canPlayerActInCombat() then return end
local cam = workspace.CurrentCamera
if not cam then return end
local tChar, tPart = getBestTarget(State.Aimbot)
if not tChar or not tPart then return end
local alpha = math.clamp(1 - math.pow(math.clamp(State.Aimbot.Smoothness, 0.01, 0.96), dt * 60), 0.04, 1)
if State.Aimbot.Mode == "Mouse" and mousemoverel then
local sp, vis = cam:WorldToViewportPoint(tPart.Position)
if vis and sp.Z > 0 then
local c = cam.ViewportSize * 0.5
mousemoverel((sp.X - c.X) * alpha, (sp.Y - c.Y) * alpha)
end
else
local goal = CFrame.lookAt(cam.CFrame.Position, tPart.Position)
cam.CFrame = cam.CFrame:Lerp(goal, alpha)
end
end
local function stepCombatActions()
local now = os.clock()
if not canPlayerActInCombat() then
TriggerHoverSince = 0
return
end
local cam = workspace.CurrentCamera
local char, _, root = getChar()
if not cam or not char or not root then return end
local holdingGun = isHoldingGun()
if State.GunMods.AutoReload and holdingGun and Remotes.Combat then
local slot = LocalPlayer:GetAttribute("RRWeaponSlot") or 0
local mag = LocalPlayer:GetAttribute("RRMag_" .. tostring(slot))
if type(mag) == "number" and mag <= 0 and not char:GetAttribute("RRReloading") then
if now - LastAutoShotAt > 0.25 then
LastAutoShotAt = now
pcall(function() Remotes.Combat:FireServer("reload") end)
end
end
end
if State.SilentAim.Enabled and State.SilentAim.AutoShoot and not UI.Open and holdingGun then
local tChar, tPart = pickSilentTarget()
if tChar and tPart then
local cfg = Mods.WeaponConfig and Mods.WeaponConfig[char:GetAttribute("Weapon") or ""]
local cd = math.max(0.06, (cfg and cfg.rr and cfg.rr.cd) or (cfg and cfg.rpm and 60 / cfg.rpm) or 0.14)
if now - LastAutoShotAt >= cd then
LastAutoShotAt = now
triggerMouseShot()
end
end
end
if State.Triggerbot.Enabled and not UI.Open and holdingGun then
local trigHit = false
local center = cam.ViewportSize * 0.5
if State.Triggerbot.UseFOV then
local tc, tp = getBestTarget(State.Triggerbot)
trigHit = (tc ~= nil and tp ~= nil)
else
table.clear(KillExcl)
table.insert(KillExcl, char)
KillRayParams.FilterDescendantsInstances = KillExcl
local r = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 1000, KillRayParams)
if r and r.Instance then
local hitChar = r.Instance:FindFirstAncestorOfClass("Model")
local hitPlr = hitChar and Players:GetPlayerFromCharacter(hitChar)
local hitHum = hitChar and hitChar:FindFirstChildOfClass("Humanoid")
if hitPlr and hitPlr ~= LocalPlayer and hitHum
and (not State.Triggerbot.AliveCheck or hitHum.Health > 0)
and (not State.Triggerbot.IgnoreKnocked or not isKnocked(hitChar))
and (not State.Triggerbot.TeamCheck or not isTeammate(hitPlr, hitChar))
then
local pref = State.Triggerbot.AimPart
if pref == "Any" then
trigHit = true
else
local wantList = PART_MAP[pref]
if wantList then
for _, wn in ipairs(wantList) do
if r.Instance.Name == wn then trigHit = true; break end
end
end
end
end
end
end
if trigHit then
if TriggerHoverSince == 0 then TriggerHoverSince = now end
if (now - TriggerHoverSince) * 1000 >= State.Triggerbot.ReactionMs then
if now - LastAutoShotAt >= 0.08 then
LastAutoShotAt = now
triggerMouseShot()
end
end
else
TriggerHoverSince = 0
end
else
TriggerHoverSince = 0
end
if State.KillAura.Enabled and holdingGun and Remotes.Combat then
local wn = char:GetAttribute("Weapon") or ""
local cfg = Mods.WeaponConfig and Mods.WeaponConfig[wn]
local cd = math.max(0.08, (cfg and cfg.rr and cfg.rr.cd) or (cfg and cfg.rpm and 60 / cfg.rpm) or 0.16)
if now - LastKillAuraAt >= cd then
local kaOpts = {
AimPart = State.KillAura.AimPart,
UseFOV = false,
TeamCheck = State.KillAura.TeamCheck,
WallCheck = State.KillAura.WallCheck,
AliveCheck = State.KillAura.AliveCheck,
IgnoreKnocked = State.KillAura.IgnoreKnocked,
TargetInCars = true,
}
local tc, tp = getBestTarget(kaOpts, State.KillAura.Range)
if tc and tp then
LastKillAuraAt = now
local head = char:FindFirstChild("Head")
local orig = (head and head.Position) or (root.Position + Vector3.new(0, 1.5, 0))
local aimPt = tp.Position
local delta = aimPt - orig
if delta.Magnitude > 0.05 then
local dir = delta.Unit
local serverTime = workspace:GetServerTimeNow()
pcall(function()
Remotes.Combat:FireServer("aim", tc, dir, orig)
Remotes.Combat:FireServer("shoot", orig, nil, nil, nil, {
version = 2,
direction = dir,
at = serverTime,
})
end)
if State.KillAura.VisualTracer then
spawnTracer(orig, aimPt, Color3.fromRGB(255, 85, 95), 0.12, 0.35)
end
end
end
end
end
if State.MeleeAura.Enabled and (char:GetAttribute("Weapon") or "Fists") == "Fists" and Remotes.Combat then
if now - LastMeleeAt >= 0.22 then
local mOpts = {
AimPart = "Chest",
UseFOV = false,
TeamCheck = State.MeleeAura.TeamCheck,
WallCheck = false,
AliveCheck = State.MeleeAura.AliveCheck,
IgnoreKnocked = State.MeleeAura.IgnoreKnocked,
}
local tc, tp = getBestTarget(mOpts, State.MeleeAura.Range)
if tc and tp then
LastMeleeAt = now
if State.MeleeAura.FaceTarget then
local flat = Vector3.new(tp.Position.X - root.Position.X, 0, tp.Position.Z - root.Position.Z)
if flat.Magnitude > 0.2 then
root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
end
end
pcall(function() Remotes.Combat:FireServer("punch", MeleeCombo) end)
MeleeCombo = (MeleeCombo % 3) + 1
end
end
end
end
local CachedPickups = {}      -- [Instance] = true
local CachedHighNodes = {}    -- [Instance] = { inst, hitbox, prompt, r, label, color, pos }
local CachedDoorParts = {}    -- [BasePart] = { origCollide, origTouch, origQuery }
local CachedAlarms = {}       -- [Instance] = true
local RARITY_COLORS = {
[1] = Color3.fromRGB(154, 152, 148),
[2] = Color3.fromRGB(103, 248, 53),
[3] = Color3.fromRGB(0, 166, 236),
[4] = Color3.fromRGB(227, 117, 255), -- Epic
[5] = Color3.fromRGB(255, 213, 0),   -- Legendary
[6] = Color3.fromRGB(217, 63, 63),   -- Mythic
}
local RARITY_NAMES = {
[1] = "Common", [2] = "Uncommon", [3] = "Rare",
[4] = "Epic", [5] = "Legendary", [6] = "Mythic",
}
local function getInstPos(inst)
if not inst or not inst.Parent then return nil end
if inst:IsA("Attachment") then return inst.WorldPosition end
if inst:IsA("BasePart") then return inst.Position end
if inst:IsA("Model") then
local p = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
if p then return p.Position end
local ok, cf = pcall(inst.GetBoundingBox, inst)
if ok and cf then return cf.Position end
end
return nil
end
local function classifyContainer(modelName, nodeAttr, objText)
local low = string.lower((nodeAttr or "") .. " " .. (modelName or "") .. " " .. (objText or ""))
if low:find("showcase") or low:find("vault") then
return 6, (objText ~= "" and objText or "Showcase / Vault"), "vault"
elseif low:find("bank_gold") or low:find("goldbar") or low:find("gold") or low:find("exhibit") then
return 5, (objText ~= "" and objText or "Gold / Exhibit"), "gold_bar_1"
elseif low:find("safe_legendary") then
return 6, (objText ~= "" and objText or "Legendary Safe"), "safe_legendary"
elseif low:find("safe") then
return 5, (objText ~= "" and objText or "Safe"), (nodeAttr or "safe")
elseif low:find("bank_cell") or low:find("deposit") then
return 4, (objText ~= "" and objText or "Deposit Box"), "bank_cell"
elseif low:find("jewelry") or low:find("statue") or low:find("antique") or low:find("figurine") then
return 4, (objText ~= "" and objText or "Jewelry / Antique"), (nodeAttr or modelName)
elseif low:find("electronics") or low:find("carparts") or low:find("equipment") then
return 3, (objText ~= "" and objText or modelName), (nodeAttr or modelName)
elseif low:find("cash") or low:find("atm") or low:find("ammo") then
return 2, (objText ~= "" and objText or modelName), (nodeAttr or modelName)
end
return 1, (objText ~= "" and objText or modelName), (nodeAttr or modelName)
end
local function registerDoorInstance(doorLeaf)
if not doorLeaf or not doorLeaf.Parent then return end
if doorLeaf:IsA("BasePart") then
if not CachedDoorParts[doorLeaf] then
CachedDoorParts[doorLeaf] = {
c = doorLeaf.CanCollide,
t = doorLeaf.CanTouch,
q = doorLeaf.CanQuery,
}
end
end
for _, ch in ipairs(doorLeaf:GetDescendants()) do
if ch:IsA("BasePart") and not CachedDoorParts[ch] then
CachedDoorParts[ch] = { c = ch.CanCollide, t = ch.CanTouch, q = ch.CanQuery }
end
end
end
local function registerNodeTag(inst)
if not inst or not inst.Parent then return end
local mdl = inst:FindFirstAncestorWhichIsA("Model")
local hitbox = inst:IsA("BasePart") and inst or (mdl and (mdl:FindFirstChild("Hitbox") or mdl:FindFirstChildWhichIsA("BasePart")))
local prompt = inst:FindFirstChildWhichIsA("ProximityPrompt", true)
or (mdl and mdl:FindFirstChildWhichIsA("ProximityPrompt", true))
local itemAttr = inst:GetAttribute("Item") or (hitbox and hitbox:GetAttribute("Item")) or (mdl and mdl:GetAttribute("Item"))
local nodeAttr = inst:GetAttribute("Node") or (hitbox and hitbox:GetAttribute("Node")) or (mdl and mdl:GetAttribute("Node"))
local mName = mdl and mdl.Name or inst.Name
local objText = (prompt and prompt.ObjectText) or ""
local r, disp, rawId
if itemAttr and Mods.Loot and Mods.Loot.ITEMS and Mods.Loot.ITEMS[itemAttr] then
local meta = Mods.Loot.ITEMS[itemAttr]
r = tonumber(meta.rarity) or 1
disp = meta.name or itemAttr
rawId = itemAttr
else
r, disp, rawId = classifyContainer(mName, nodeAttr, objText)
end
local pos = getInstPos(hitbox or inst)
if not pos then return end
CachedHighNodes[inst] = {
inst = inst,
hitbox = hitbox or inst,
prompt = prompt,
rarity = r,
rawId = rawId or "",
dispName = disp,
label = string.format("[%s] %s", string.upper(RARITY_NAMES[r] or "NODE"), disp),
color = RARITY_COLORS[r] or RARITY_COLORS[4],
pos = pos,
}
end
local function applyDoorPhaseState(enabled)
for part, orig in pairs(CachedDoorParts) do
if part and part.Parent then
if enabled then
part.CanCollide = false
part.CanTouch = false
part.CanQuery = false
else
part.CanCollide = orig.c
part.CanTouch = orig.t
part.CanQuery = orig.q
end
else
CachedDoorParts[part] = nil
end
end
end
local function initEventCaches()
for _, p in ipairs(CollectionService:GetTagged("RRPickup")) do
CachedPickups[p] = true
end
for _, ch in ipairs(workspace:GetChildren()) do
if ch.Name == "RRPlacedItem" or ch.Name == "RRDroppedItem" or ch:GetAttribute("Item") then
CachedPickups[ch] = true
end
end
trackConn(CollectionService:GetInstanceAddedSignal("RRPickup"), function(inst) CachedPickups[inst] = true end)
trackConn(CollectionService:GetInstanceRemovedSignal("RRPickup"), function(inst) CachedPickups[inst] = nil end)
trackConn(workspace.ChildAdded, function(ch)
if ch.Name == "RRPlacedItem" or ch.Name == "RRDroppedItem" or ch:GetAttribute("Item") then
CachedPickups[ch] = true
end
end)
trackConn(workspace.ChildRemoved, function(ch)
CachedPickups[ch] = nil
end)
for _, d in ipairs(CollectionService:GetTagged("RRDoor")) do registerDoorInstance(d) end
trackConn(CollectionService:GetInstanceAddedSignal("RRDoor"), function(d)
registerDoorInstance(d)
if State.Movement.DoorPhase then applyDoorPhaseState(true) end
end)
for _, a in ipairs(CollectionService:GetTagged("RRAlarmBox")) do CachedAlarms[a] = true end
trackConn(CollectionService:GetInstanceAddedSignal("RRAlarmBox"), function(a) CachedAlarms[a] = true end)
trackConn(CollectionService:GetInstanceRemovedSignal("RRAlarmBox"), function(a) CachedAlarms[a] = nil end)
task.spawn(function()
local tags = { "RRLootNode", "RRSafe", "RRVault", "RRLevelled" }
local seen = {}
local count = 0
for _, tag in ipairs(tags) do
for _, inst in ipairs(CollectionService:GetTagged(tag)) do
if Unloaded then return end
if not seen[inst] then
seen[inst] = true
registerNodeTag(inst)
count += 1
if count % 80 == 0 then task.wait() end
end
end
trackConn(CollectionService:GetInstanceAddedSignal(tag), function(inst)
registerNodeTag(inst)
end)
trackConn(CollectionService:GetInstanceRemovedSignal(tag), function(inst)
CachedHighNodes[inst] = nil
end)
end
end)
end
initEventCaches()
local LastDeathClearAt = 0
local LastRespawnAt = 0
local LastFlipAt = 0
local CarFlyAttach, CarFlyLV, CarFlyAO, CarFlySeat = nil, nil, nil, nil
local CarNoclipBackups = {}
local CarNoclipModel = nil
local function cleanupCarFly()
if CarFlyLV then pcall(function() CarFlyLV:Destroy() end) end
if CarFlyAO then pcall(function() CarFlyAO:Destroy() end) end
if CarFlyAttach then pcall(function() CarFlyAttach:Destroy() end) end
CarFlyLV, CarFlyAO, CarFlyAttach, CarFlySeat = nil, nil, nil, nil
end
local function restoreCarNoclip()
for part, c in pairs(CarNoclipBackups) do
if part and part.Parent then pcall(function() part.CanCollide = c end) end
end
table.clear(CarNoclipBackups)
CarNoclipModel = nil
end
local function stepKnockdownAndDisable()
local now = os.clock()
local char, hum = getChar()
if State.Knockdown.SkipBleedout and char and hum and isKnocked(char) and hum.Health > 0 then
hum.Health = 0
end
if State.Knockdown.InstantRespawn and Remotes.CharacterEvent and hum then
local diedAt = LocalPlayer:GetAttribute("RRDiedAt")
local waitS = LocalPlayer:GetAttribute("RRRespawnWait")
if (hum.Health <= 0 or diedAt) and (now - LastRespawnAt > 1.0) then
if not diedAt or not waitS or (workspace:GetServerTimeNow() - diedAt >= waitS) then
LastRespawnAt = now
pcall(function() Remotes.CharacterEvent:FireServer("respawn") end)
end
end
end
if State.Disable.DeathEffects and (now - LastDeathClearAt > 0.25) then
LastDeathClearAt = now
local deathGrey = Lighting:FindFirstChild("RRDeathGrey")
if deathGrey and deathGrey.Enabled then deathGrey.Enabled = false end
local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
local hudGui = pg and pg:FindFirstChild("RRHud")
local vig = hudGui and hudGui:FindFirstChild("LowHpVignette", true)
if vig and vig.Visible then vig.Visible = false end
end
end
local function stepMovement(dt)
local char, hum, root = getChar()
if not char or not hum or not root or hum.Health <= 0 then return end
if isKnocked(char) then
if State.Knockdown.FastCrawl then
hum.WalkSpeed = State.Knockdown.CrawlSpeed
end
return
end
if State.Movement.WalkSpeedEnabled then
local spd = State.Movement.WalkSpeed
if State.Movement.SafeACClamp then
local limit = char:GetAttribute("RRCombatSpeedLimit")
if type(limit) == "number" and limit > 1 then
spd = math.min(spd, limit * 1.18 + 6)
end
end
hum.WalkSpeed = spd
end
if State.Movement.JumpPowerEnabled then
hum.UseJumpPower = true
hum.JumpPower = State.Movement.JumpPower
end
if State.Movement.AutoStrafe and hum.FloorMaterial == Enum.Material.Air and hum.MoveDirection.Magnitude > 0.1 then
local targetXZ = hum.MoveDirection * (hum.WalkSpeed * 1.04)
local vel = root.AssemblyLinearVelocity
root.AssemblyLinearVelocity = Vector3.new(
vel.X + (targetXZ.X - vel.X) * math.min(1, dt * 8),
vel.Y,
vel.Z + (targetXZ.Z - vel.Z) * math.min(1, dt * 8)
)
end
end
trackConn(UserInputService.JumpRequest, function()
if Unloaded then return end
local char, hum, root = getChar()
if not char or not hum or not root or hum.Health <= 0 or isKnocked(char) then return end
if State.Movement.InfiniteJump then
hum:ChangeState(Enum.HumanoidStateType.Jumping)
local vel = root.AssemblyLinearVelocity
local jp = State.Movement.JumpPowerEnabled and State.Movement.JumpPower or hum.JumpPower
root.AssemblyLinearVelocity = Vector3.new(vel.X, math.max(jp, 48), vel.Z)
end
if State.Movement.LongJump and hum.MoveDirection.Magnitude > 0.1 then
local dir = hum.MoveDirection.Unit
local curY = root.AssemblyLinearVelocity.Y
root.AssemblyLinearVelocity = Vector3.new(dir.X * State.Movement.LongJumpBoost, math.max(curY, 32), dir.Z * State.Movement.LongJumpBoost)
end
end)
local function stepVehicle(dt)
local char, hum, root = getChar()
local seat = hum and hum.SeatPart
if not seat or not seat:IsA("VehicleSeat") then
cleanupCarFly()
if next(CarNoclipBackups) then restoreCarNoclip() end
return
end
local car = getSeatCarModel(char)
if not car then return end
if State.Vehicle.Noclip then
if CarNoclipModel ~= car then
restoreCarNoclip()
CarNoclipModel = car
for _, d in ipairs(car:GetDescendants()) do
if d:IsA("BasePart") and d.CanCollide then
CarNoclipBackups[d] = true
d.CanCollide = false
end
end
end
elseif CarNoclipModel or next(CarNoclipBackups) then
restoreCarNoclip()
end
if State.Vehicle.AutoFlip then
local chassis = car.PrimaryPart or seat
if chassis and chassis.CFrame.UpVector.Y < 0.25 and (os.clock() - LastFlipAt > 1.2) then
LastFlipAt = os.clock()
if Remotes.CarAction then
pcall(function() Remotes.CarAction:FireServer("flip", car) end)
else
chassis.CFrame = CFrame.new(chassis.Position + Vector3.new(0, 4, 0))
end
end
end
if State.Vehicle.FlyEnabled then
local targetPart = car.PrimaryPart or seat
if not CarFlyAttach or CarFlySeat ~= seat or not CarFlyAttach.Parent then
cleanupCarFly()
CarFlySeat = seat
CarFlyAttach = Instance.new("Attachment")
CarFlyAttach.Name = "__RRCarFlyAttach"
CarFlyAttach.Parent = targetPart
CarFlyLV = Instance.new("LinearVelocity")
CarFlyLV.Name = "__RRCarFlyLV"
CarFlyLV.Attachment0 = CarFlyAttach
CarFlyLV.MaxForce = 9e6
CarFlyLV.VectorVelocity = Vector3.zero
CarFlyLV.RelativeTo = Enum.ActuatorRelativeTo.World
CarFlyLV.Parent = targetPart
CarFlyAO = Instance.new("AlignOrientation")
CarFlyAO.Name = "__RRCarFlyAO"
CarFlyAO.Attachment0 = CarFlyAttach
CarFlyAO.Mode = Enum.OrientationAlignmentMode.OneAttachment
CarFlyAO.MaxTorque = 9e6
CarFlyAO.Responsiveness = 45
CarFlyAO.CFrame = targetPart.CFrame
CarFlyAO.Parent = targetPart
end
local cam = workspace.CurrentCamera
if cam and CarFlyLV and CarFlyAO then
local move = Vector3.zero
if not UserInputService:GetFocusedTextBox() then
if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
move += Vector3.new(0, 1, 0)
end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
move -= Vector3.new(0, 1, 0)
end
end
CarFlyLV.VectorVelocity = (move.Magnitude > 0.01 and move.Unit or Vector3.zero) * State.Vehicle.FlySpeed
local lookFlat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
if lookFlat.Magnitude > 0.05 then
CarFlyAO.CFrame = CFrame.lookAt(targetPart.Position, targetPart.Position + lookFlat)
end
end
else
cleanupCarFly()
end
end
local SKYBOX_PRESETS = {
Nebula = {
SkyboxBk = "rbxassetid://159454299", SkyboxDn = "rbxassetid://159454296",
SkyboxFt = "rbxassetid://159454293", SkyboxLf = "rbxassetid://159454286",
SkyboxRt = "rbxassetid://159454300", SkyboxUp = "rbxassetid://159454288",
},
NightSpace = {
SkyboxBk = "rbxassetid://12064107", SkyboxDn = "rbxassetid://12064152",
SkyboxFt = "rbxassetid://12064121", SkyboxLf = "rbxassetid://12063984",
SkyboxRt = "rbxassetid://12064115", SkyboxUp = "rbxassetid://12064131",
},
RedSky = {
SkyboxBk = "rbxassetid://149397692", SkyboxDn = "rbxassetid://149397686",
SkyboxFt = "rbxassetid://149397697", SkyboxLf = "rbxassetid://149397684",
SkyboxRt = "rbxassetid://149397688", SkyboxUp = "rbxassetid://149397702",
},
GoldenSunset = {
SkyboxBk = "rbxassetid://458016711", SkyboxDn = "rbxassetid://458016826",
SkyboxFt = "rbxassetid://458016532", SkyboxLf = "rbxassetid://458016655",
SkyboxRt = "rbxassetid://458016782", SkyboxUp = "rbxassetid://458016792",
},
}
local function snapshotLightingObjects()
OrigLighting = {
Brightness = Lighting.Brightness,
ClockTime = Lighting.ClockTime,
Ambient = Lighting.Ambient,
OutdoorAmbient = Lighting.OutdoorAmbient,
FogEnd = Lighting.FogEnd,
GlobalShadows = Lighting.GlobalShadows,
}
local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
if atmo then
OrigAtmoProps = { Density = atmo.Density, Haze = atmo.Haze, Glare = atmo.Glare }
end
