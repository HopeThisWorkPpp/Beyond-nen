local sky = Lighting:FindFirstChildOfClass("Sky")
if sky then
OrigSkyProps = {
SkyboxBk = sky.SkyboxBk, SkyboxDn = sky.SkyboxDn, SkyboxFt = sky.SkyboxFt,
SkyboxLf = sky.SkyboxLf, SkyboxRt = sky.SkyboxRt, SkyboxUp = sky.SkyboxUp,
}
end
end
snapshotLightingObjects()
local WeatherPart, WeatherEmitter = nil, nil
local function destroyWeather()
if WeatherPart and WeatherPart.Parent then WeatherPart:Destroy() end
WeatherPart, WeatherEmitter = nil, nil
end
local function applyWorldVisuals()
local w = State.World
if w.LightingPreset == "Vanilla" then
for k, v in pairs(OrigLighting) do pcall(function() Lighting[k] = v end) end
elseif w.LightingPreset == "Fullbright" then
Lighting.Brightness = 3; Lighting.ClockTime = 14; Lighting.FogEnd = 100000
Lighting.Ambient = Color3.fromRGB(235, 235, 235)
Lighting.OutdoorAmbient = Color3.fromRGB(235, 235, 235)
elseif w.LightingPreset == "Night" then
Lighting.ClockTime = 0.5; Lighting.Brightness = 0.8
Lighting.Ambient = Color3.fromRGB(35, 42, 65)
Lighting.OutdoorAmbient = Color3.fromRGB(45, 52, 78)
elseif w.LightingPreset == "Sunset" then
Lighting.ClockTime = 17.8; Lighting.Brightness = 2.2
Lighting.Ambient = Color3.fromRGB(165, 115, 95)
Lighting.OutdoorAmbient = Color3.fromRGB(190, 130, 90)
elseif w.LightingPreset == "CyberDusk" then
Lighting.ClockTime = 20.5; Lighting.Brightness = 1.6
Lighting.Ambient = Color3.fromRGB(95, 65, 145)
Lighting.OutdoorAmbient = Color3.fromRGB(70, 95, 165)
end
if w.CustomTime then Lighting.ClockTime = w.ClockTime end
Lighting.GlobalShadows = w.Shadows
local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
if atmo then
if w.AtmosphereCustom then
atmo.Density = w.AtmosphereDensity
atmo.Haze = w.AtmosphereHaze
atmo.Glare = w.AtmosphereGlare
else
for k, v in pairs(OrigAtmoProps) do pcall(function() atmo[k] = v end) end
end
end
local sky = Lighting:FindFirstChildOfClass("Sky")
if sky then
local src = (w.Skybox == "Default" and OrigSkyProps) or SKYBOX_PRESETS[w.Skybox]
if src then
for k, v in pairs(src) do pcall(function() sky[k] = v end) end
end
end
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
if bloom then bloom.Enabled = w.BloomEnabled; bloom.Intensity = w.BloomIntensity end
local sun = Lighting:FindFirstChildOfClass("SunRaysEffect")
if sun then sun.Enabled = w.SunRaysEnabled end
local cc = Lighting:FindFirstChild("RobRush_Color") or Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
if cc then cc.Saturation = w.ColorSaturation end
if w.Weather == "Clear" then
destroyWeather()
else
if not WeatherPart or not WeatherPart.Parent then
WeatherPart = Instance.new("Part")
WeatherPart.Name = "__RRWeather"
WeatherPart.Anchored = true; WeatherPart.CanCollide = false; WeatherPart.CanQuery = false; WeatherPart.CanTouch = false
WeatherPart.Transparency = 1; WeatherPart.Size = Vector3.new(90, 2, 90)
WeatherPart.Parent = workspace
WeatherEmitter = Instance.new("ParticleEmitter", WeatherPart)
end
if w.Weather == "Rain" or w.Weather == "HeavyRain" then
local heavy = w.Weather == "HeavyRain"
WeatherEmitter.Texture = "rbxassetid://241685484"
WeatherEmitter.Color = ColorSequence.new(Color3.fromRGB(175, 205, 255))
WeatherEmitter.Rate = heavy and 300 or 150
WeatherEmitter.Lifetime = NumberRange.new(0.8, 1.3)
WeatherEmitter.Speed = NumberRange.new(65, 85)
WeatherEmitter.EmissionDirection = Enum.NormalId.Bottom
WeatherEmitter.Size = NumberSequence.new(heavy and 0.25 or 0.16)
WeatherEmitter.Transparency = NumberSequence.new(0.35)
elseif w.Weather == "Snow" then
WeatherEmitter.Texture = "rbxassetid://241594314"
WeatherEmitter.Color = ColorSequence.new(Color3.fromRGB(245, 250, 255))
WeatherEmitter.Rate = 140
WeatherEmitter.Lifetime = NumberRange.new(3, 5)
WeatherEmitter.Speed = NumberRange.new(10, 16)
WeatherEmitter.EmissionDirection = Enum.NormalId.Bottom
WeatherEmitter.Size = NumberSequence.new(0.35)
WeatherEmitter.Transparency = NumberSequence.new(0.15)
elseif w.Weather == "Sandstorm" then
WeatherEmitter.Texture = "rbxassetid://241594314"
WeatherEmitter.Color = ColorSequence.new(Color3.fromRGB(235, 195, 130))
WeatherEmitter.Rate = 200
WeatherEmitter.Lifetime = NumberRange.new(1.5, 2.5)
WeatherEmitter.Speed = NumberRange.new(35, 55)
WeatherEmitter.EmissionDirection = Enum.NormalId.Right
WeatherEmitter.Size = NumberSequence.new(2.2)
WeatherEmitter.Transparency = NumberSequence.new(0.65)
elseif w.Weather == "Ash" then
WeatherEmitter.Texture = "rbxassetid://241594314"
WeatherEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 120, 50))
WeatherEmitter.Rate = 95
WeatherEmitter.Lifetime = NumberRange.new(2.5, 4.0)
WeatherEmitter.Speed = NumberRange.new(6, 12)
WeatherEmitter.EmissionDirection = Enum.NormalId.Bottom
WeatherEmitter.Size = NumberSequence.new(0.28)
WeatherEmitter.Transparency = NumberSequence.new(0.2)
end
end
end
local FreecamPos, FreecamYaw, FreecamPitch = nil, 0, 0
local FreecamLastPos = nil
local function setFreecam(on)
State.World.FreecamEnabled = on
local cam = workspace.CurrentCamera
local _, _, root = getChar()
if on and cam then
FreecamPos = cam.CFrame.Position
local _, y, _ = cam.CFrame:ToEulerAnglesYXZ()
FreecamYaw, FreecamPitch = y, 0
if root then root.Anchored = true end
cam.CameraType = Enum.CameraType.Scriptable
UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
else
FreecamPos = nil
if root then root.Anchored = false end
if cam then cam.CameraType = Enum.CameraType.Custom end
UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end
end
trackConn(UserInputService.InputChanged, function(inp)
if Unloaded or not State.World.FreecamEnabled then return end
if inp.UserInputType == Enum.UserInputType.MouseMovement then
FreecamYaw -= inp.Delta.X * 0.003
FreecamPitch = math.clamp(FreecamPitch - inp.Delta.Y * 0.003, -1.45, 1.45)
end
end)
local LastSurvivalAt = 0
local function useBagItemByPrefix(prefix)
if not Remotes.Inventory then return false end
local invStr = LocalPlayer:GetAttribute("RRInv")
if not invStr or not Mods.Loot or not Mods.Loot.decode then return false end
local ids, count = Mods.Loot.decode(invStr)
for i = 1, count do
if ids[i] and string.find(ids[i], prefix, 1, true) then
pcall(function() Remotes.Inventory:FireServer("use", "bag", i) end)
return true
end
end
return false
end
local function stepMiscUtilities()
local now = os.clock()
if now - LastSurvivalAt < 0.35 then return end
LastSurvivalAt = now
local char, hum, root = getChar()
if not char or not hum or not root or hum.Health <= 0 or isKnocked(char) then return end
if State.Misc.AutoHeal and (hum.Health / math.max(1, hum.MaxHealth) * 100) <= State.Misc.HealThreshold then
useBagItemByPrefix("afak")
end
if State.Misc.AutoArmor then
local arm = LocalPlayer:GetAttribute("RRArmor") or 0
local maxArm = math.max(1, LocalPlayer:GetAttribute("RRArmorMax") or 25)
if (arm / maxArm * 100) <= State.Misc.ArmorThreshold then
useBagItemByPrefix("armor_plate")
end
end
if State.Misc.AutoDisableAlarms then
for box in pairs(CachedAlarms) do
if box and box.Parent then
local pos = getInstPos(box)
if pos and (pos - root.Position).Magnitude <= 12 then
local offUntil = box:GetAttribute("RRAlarmOffUntil") or 0
if offUntil <= workspace:GetServerTimeNow() then
local pr = box:FindFirstChildWhichIsA("ProximityPrompt", true)
if pr and pr.Enabled and fireproximityprompt then
pcall(fireproximityprompt, pr)
end
end
end
end
end
end
end
local HasDrawing = (typeof(Drawing) == "table" or type(Drawing) == "table") and type(Drawing.new) == "function"
local function newDrawing(kind, props)
if not HasDrawing then return nil end
local ok, d = pcall(Drawing.new, kind)
if not ok or not d then return nil end
if props then for k, v in pairs(props) do pcall(function() d[k] = v end) end end
return d
end
local PlayerPacks = {}
local PlayerInvCache = {}
local PROTECTED_INV_KINDS = {
weapon = true, ammo = true, vest = true, backpack = true,
belt = true, medicine = true, plate = true, tool = true,
key = true, helikey = true, grenade = true, carpart = true,
}
local function fmtCash(n)
n = math.floor(tonumber(n) or 0)
if n <= 0 then return "$0" end
if n >= 1000000 then return string.format("$%.2fM", n / 1000000) end
if n >= 1000 then return string.format("$%.1fk", n / 1000) end
return "$" .. tostring(n)
end
local function getPlayerMoneyText(plr, char)
local rawInv = plr:GetAttribute("RRInv")
if rawInv == nil and char then rawInv = char:GetAttribute("RRInv") end
local cargoId = char and char:GetAttribute("RRCargo") or nil
local attrCash = tonumber(
plr:GetAttribute("RRCash")
or plr:GetAttribute("Cash")
or plr:GetAttribute("Money")
or plr:GetAttribute("RRMoney")
or plr:GetAttribute("RRDirtyCash")
or plr:GetAttribute("RRBagCash")
or plr:GetAttribute("RRBagValue")
)
if attrCash == nil then
local ls = plr:FindFirstChild("leaderstats")
if ls then
local cv = ls:FindFirstChild("Cash") or ls:FindFirstChild("Money") or ls:FindFirstChild("Bounty")
if cv and (cv:IsA("IntValue") or cv:IsA("NumberValue")) then
attrCash = tonumber(cv.Value)
end
end
end
local cached = PlayerInvCache[plr]
if cached and cached.rawInv == rawInv and cached.cargoId == cargoId and cached.attrCash == attrCash then
return cached.text, cached.hasValue
end
local cashVal, bagVal, cargoVal, itemCount = 0, 0, 0, 0
if type(rawInv) == "string" and rawInv ~= "" and Mods.Loot and Mods.Loot.decode then
local okDec, cells, n, counts = pcall(Mods.Loot.decode, rawInv)
if okDec and type(cells) == "table" then
local maxN = math.max(tonumber(n) or 0, #cells)
for i = 1, maxN do
local id = cells[i]
if type(id) == "string" and id ~= "" then
local qty = (type(counts) == "table" and tonumber(counts[i])) or 1
local meta = Mods.Loot.ITEMS and Mods.Loot.ITEMS[id]
local kind = meta and meta.kind
local worth = 0
if Mods.Loot.worth then
local okW, w = pcall(Mods.Loot.worth, id, qty)
if okW and type(w) == "number" then worth = w end
end
if worth <= 0 and Mods.Loot.sellPrice then
local okS, sp = pcall(Mods.Loot.sellPrice, id)
if okS and type(sp) == "number" then worth = sp * qty end
end
if worth <= 0 and meta then
worth = (tonumber(meta.price or meta.value or meta.sell or 0) or 0) * qty
end
worth = math.floor(worth + 0.5)
if id == "cash_1" or kind == "cash" then
cashVal += (worth > 0 and worth or qty)
elseif not (kind and PROTECTED_INV_KINDS[kind]) then
itemCount += 1
bagVal += worth
end
end
end
end
end
if cashVal == 0 and attrCash and attrCash > 0 then
cashVal = math.floor(attrCash)
end
if cargoId then
local cMeta = Mods.CargoKinds and Mods.CargoKinds.LIST and Mods.CargoKinds.LIST[cargoId]
cargoVal = (cMeta and tonumber(cMeta.exchange or cMeta.value or cMeta.cash))
or ((cargoId == "weapon_box") and 120000 or 25000)
end
local total = cashVal + bagVal + cargoVal
local text, hasVal = "", total > 0
if total > 0 then
if cashVal > 0 and (bagVal + cargoVal) > 0 then
text = string.format("%s (Cash %s + Bag %s)", fmtCash(total), fmtCash(cashVal), fmtCash(bagVal + cargoVal))
elseif cashVal > 0 then
text = fmtCash(cashVal)
else
text = string.format("%s (%d)", fmtCash(bagVal + cargoVal), math.max(itemCount, cargoVal > 0 and 1 or 0))
end
elseif rawInv ~= nil or attrCash ~= nil then
text = "$0"
end
PlayerInvCache[plr] = {
rawInv = rawInv,
cargoId = cargoId,
attrCash = attrCash,
text = text,
hasValue = hasVal,
}
return text, hasVal
end
local WorldDrawCache = {}  -- [key] = Drawing Text (reused via Visible = false!)
local StaticESP = {
SilentFOV = newDrawing("Circle", { Visible = false, NumSides = 48, Thickness = 1.4, Filled = false, Color = Color3.fromRGB(196, 250, 48) }),
AimFOV    = newDrawing("Circle", { Visible = false, NumSides = 48, Thickness = 1.2, Filled = false, Color = Color3.fromRGB(115, 195, 255) }),
CrossH    = newDrawing("Line",   { Visible = false, Thickness = 1.5, Color = Color3.fromRGB(196, 250, 48) }),
CrossV    = newDrawing("Line",   { Visible = false, Thickness = 1.5, Color = Color3.fromRGB(196, 250, 48) }),
Banner    = newDrawing("Text",   { Visible = false, Size = 15, Center = true, Outline = true, Font = 2 }),
Tracer    = newDrawing("Line",   { Visible = false, Thickness = 1.6 }),
RadarBG   = newDrawing("Square", { Visible = false, Filled = true, Transparency = 0.55, Color = Color3.fromRGB(16, 18, 25) }),
RadarBd   = newDrawing("Square", { Visible = false, Filled = false, Thickness = 1.2, Color = Color3.fromRGB(60, 68, 92) }),
RadarSelf = newDrawing("Circle", { Visible = false, Filled = true, Radius = 3.5, Color = Color3.fromRGB(196, 250, 48) }),
RadarDots = {},
}
for i = 1, 24 do
StaticESP.RadarDots[i] = newDrawing("Circle", { Visible = false, Filled = true, Radius = 2.8, Color = Color3.fromRGB(255, 80, 90) })
end
local function hidePack(pack)
if not pack then return end
if pack.box then pack.box.Visible = false end
if pack.boxOut then pack.boxOut.Visible = false end
if pack.hpBG then pack.hpBG.Visible = false end
if pack.hpBar then pack.hpBar.Visible = false end
if pack.name then pack.name.Visible = false end
if pack.info then pack.info.Visible = false end
if pack.inv then pack.inv.Visible = false end
if pack.snap then pack.snap.Visible = false end
end
local function destroyAllDrawings()
for _, pack in pairs(PlayerPacks) do
for _, d in pairs(pack) do
pcall(function() if typeof(d) == "Instance" then d:Destroy() else d:Remove() end end)
end
end
table.clear(PlayerPacks)
table.clear(PlayerInvCache)
for _, d in pairs(WorldDrawCache) do pcall(function() d:Remove() end) end
table.clear(WorldDrawCache)
for k, d in pairs(StaticESP) do
if k == "RadarDots" then
for _, dot in pairs(d) do pcall(function() dot:Remove() end) end
elseif d then
pcall(function() d:Remove() end)
end
end
end
local function getRoleColor(role, knocked)
if knocked then return Color3.fromRGB(165, 165, 165) end
if role == "Police" then return Color3.fromRGB(85, 175, 255) end
if role == "Criminal" then return Color3.fromRGB(255, 85, 95) end
return Color3.fromRGB(130, 235, 145)
end
local ActiveWorldItems = {}
local LastWorldRebuildAt = 0
local function matchesItemFilter(r, dispName, rawId)
local key = "Rarity" .. tostring(math.clamp(tonumber(r) or 1, 1, 6))
local q = string.lower((State.ESP.ItemSearch or ""):gsub("^%s+", ""):gsub("%s+$", ""))
if q ~= "" then
return string.lower(tostring(dispName or "")):find(q, 1, true) ~= nil
or string.lower(tostring(rawId or "")):find(q, 1, true) ~= nil
end
return State.ESP[key] == true
end
local function rebuildActiveWorldItems()
table.clear(ActiveWorldItems)
local esp = State.ESP
if esp.ItemESP then
local serverNow = workspace:GetServerTimeNow()
for inst in pairs(CachedPickups) do
if inst and inst.Parent then
local itemId = inst:GetAttribute("Item")
if itemId then
local pos = getInstPos(inst)
if pos then
local count = tonumber(inst:GetAttribute("Count")) or 1
local meta = Mods.Loot and Mods.Loot.ITEMS and Mods.Loot.ITEMS[itemId]
local rarity = (meta and tonumber(meta.rarity)) or 1
local dispName = (meta and (meta.name or meta.label)) or tostring(itemId)
if matchesItemFilter(rarity, dispName, itemId) then
local worth = 0
if Mods.Loot and Mods.Loot.worth then
local ok, w = pcall(Mods.Loot.worth, itemId, count)
if ok and type(w) == "number" then worth = math.floor(w) end
elseif meta and meta.value then
worth = math.floor((tonumber(meta.value) or 0) * count)
end
local qty = count > 1 and (" x" .. count) or ""
local valStr = worth > 0 and (" $" .. worth) or ""
table.insert(ActiveWorldItems, {
key = "pk_" .. tostring(inst),
pos = pos,
inst = inst,
isItem = true,
label = string.format("[%s] %s%s%s", string.upper(RARITY_NAMES[rarity] or "ITEM"), dispName, qty, valStr),
color = RARITY_COLORS[rarity] or RARITY_COLORS[4],
})
end
end
end
else
CachedPickups[inst] = nil
end
end
if esp.ItemIncludeCargo then
local cargoFolder = workspace:FindFirstChild("RRCargo")
if cargoFolder then
for _, c in ipairs(cargoFolder:GetChildren()) do
local cid = c:GetAttribute("Cargo")
if cid then
local pos = getInstPos(c)
if pos then
local meta = Mods.CargoKinds and Mods.CargoKinds.LIST and Mods.CargoKinds.LIST[cid]
local rarity = (meta and tonumber(meta.rarity)) or (tostring(cid):find("legendary") and 6 or 5)
local dispName = (meta and (meta.name or meta.label)) or tostring(cid)
if matchesItemFilter(rarity, dispName, cid) then
table.insert(ActiveWorldItems, {
key = "cg_" .. tostring(c),
pos = pos,
inst = c,
isItem = true,
label = string.format("[%s CARGO] %s", string.upper(RARITY_NAMES[rarity] or "CARGO"), dispName),
color = RARITY_COLORS[rarity] or RARITY_COLORS[5],
})
end
end
end
end
end
end
if esp.ItemIncludeContainers then
for inst, entry in pairs(CachedHighNodes) do
if inst and inst.Parent then
if entry.rarity >= 4 or (esp.ItemSearch ~= "" or esp.Rarity1 or esp.Rarity2 or esp.Rarity3) then
local pr = entry.prompt
local hb = entry.hitbox
local emptyUntil = (hb and hb:GetAttribute("RREmptyUntil")) or 0
local promptOk = (not pr) or pr.Enabled
local stocked = promptOk and (emptyUntil <= 0 or emptyUntil <= serverNow)
if stocked and matchesItemFilter(entry.rarity, entry.dispName, entry.rawId) then
table.insert(ActiveWorldItems, {
key = "nd_" .. tostring(inst),
pos = entry.pos,
inst = nil, -- static map container
isItem = true,
label = entry.label,
color = entry.color,
})
end
end
else
CachedHighNodes[inst] = nil
end
end
end
end
if esp.DeathBagESP then
local bags = workspace:FindFirstChild("RRDeathBags")
if bags then
for _, bag in ipairs(bags:GetChildren()) do
if bag:IsA("BasePart") then
table.insert(ActiveWorldItems, {
key = "bag_" .. tostring(bag),
pos = bag.Position,
inst = bag,
label = string.format("[DeathBag] %s", tostring(bag:GetAttribute("RRBagRole") or "Loot")),
color = Color3.fromRGB(235, 110, 255),
})
end
end
end
end
if esp.VehicleESP then
for _, car in ipairs(CollectionService:GetTagged("RRCar")) do
local pos = getInstPos(car)
if pos then
table.insert(ActiveWorldItems, {
key = "car_" .. tostring(car),
pos = pos + Vector3.new(0, 3, 0),
inst = car.PrimaryPart or car,
label = "[Car] " .. tostring(car:GetAttribute("CarKey") or car.Name),
color = Color3.fromRGB(115, 225, 255),
})
end
end
end
if esp.NpcESP then
local npcs = workspace:FindFirstChild("RRNpcs")
if npcs then
for _, npc in ipairs(npcs:GetChildren()) do
local root = npc:FindFirstChild("HumanoidRootPart")
local hum = npc:FindFirstChildOfClass("Humanoid")
if root and (not hum or hum.Health > 0) then
table.insert(ActiveWorldItems, {
key = "npc_" .. tostring(npc),
pos = root.Position + Vector3.new(0, 2.6, 0),
inst = root,
label = "[NPC] " .. npc.Name,
color = Color3.fromRGB(255, 195, 120),
})
end
end
end
end
end
local ActivePlayerSet = {}
local VisibleWorldSet = {}
local function stepESP(dt)
local cam = workspace.CurrentCamera
if not cam then return end
local now = os.clock()
local vp = cam.ViewportSize
local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
local myChar, _, myRoot = getChar()
local myPos = (myRoot and myRoot.Position) or cam.CFrame.Position
if State.World.FreecamEnabled and FreecamPos then
local move = Vector3.zero
if not UserInputService:GetFocusedTextBox() then
local cf = cam.CFrame
if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
end
if move.Magnitude > 0.01 then FreecamPos += move.Unit * State.World.FreecamSpeed * dt end
cam.CFrame = CFrame.new(FreecamPos) * CFrame.fromEulerAnglesYXZ(FreecamPitch, FreecamYaw, 0)
end
if State.World.FOVEnabled and math.abs(cam.FieldOfView - State.World.FieldOfView) > 0.1 then
cam.FieldOfView = State.World.FieldOfView
end
if WeatherPart and WeatherPart.Parent then
WeatherPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 32, 0))
end
if StaticESP.SilentFOV then
StaticESP.SilentFOV.Visible = State.SilentAim.Enabled and State.SilentAim.ShowFOV
StaticESP.SilentFOV.Position = center
StaticESP.SilentFOV.Radius = State.SilentAim.FOV
end
if StaticESP.AimFOV then
StaticESP.AimFOV.Visible = State.Aimbot.Enabled and State.Aimbot.ShowFOV
StaticESP.AimFOV.Position = center
StaticESP.AimFOV.Radius = State.Aimbot.FOV
end
if StaticESP.CrossH and StaticESP.CrossV then
local on = State.ESP.Crosshair
StaticESP.CrossH.Visible = on
StaticESP.CrossV.Visible = on
if on then
local sz = State.ESP.CrosshairSize
StaticESP.CrossH.From = Vector2.new(center.X - sz, center.Y)
StaticESP.CrossH.To   = Vector2.new(center.X + sz, center.Y)
StaticESP.CrossV.From = Vector2.new(center.X, center.Y - sz)
StaticESP.CrossV.To   = Vector2.new(center.X, center.Y + sz)
end
end
local esp = State.ESP
table.clear(ActivePlayerSet)
local activeSet = ActivePlayerSet
if esp.Enabled then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
local char = plr.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
local head = char and char:FindFirstChild("Head")
local show = char and hum and root and head and hum.Health > 0
and (not esp.TeamCheck or not isTeammate(plr, char))
if show then
local dist = (root.Position - myPos).Magnitude
if dist <= esp.MaxDistance then
local topSP, on1 = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
local botSP, on2 = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 2.7, 0))
if (on1 or on2) and topSP.Z > 0 and botSP.Z > 0 then
activeSet[plr] = true
local pack = PlayerPacks[plr]
if not pack then
pack = {
boxOut = newDrawing("Square", { Thickness = 3, Filled = false, Color = Color3.new(0, 0, 0) }),
box    = newDrawing("Square", { Thickness = 1.4, Filled = false }),
hpBG   = newDrawing("Line",   { Thickness = 3, Color = Color3.new(0, 0, 0) }),
hpBar  = newDrawing("Line",   { Thickness = 1.5 }),
name   = newDrawing("Text",   { Size = 13, Center = true, Outline = true, Font = 2 }),
info   = newDrawing("Text",   { Size = 12, Center = true, Outline = true, Font = 2 }),
inv    = newDrawing("Text",   { Size = 12, Center = true, Outline = true, Font = 2 }),
snap   = newDrawing("Line",   { Thickness = 1.2 }),
}
PlayerPacks[plr] = pack
end
local col = getRoleColor(getRole(plr, char), isKnocked(char))
local h = math.max(14, math.abs(botSP.Y - topSP.Y))
local w = h * 0.56
local x, y = topSP.X - w * 0.5, topSP.Y
if pack.box then
pack.box.Visible = esp.Boxes; pack.boxOut.Visible = esp.Boxes
if esp.Boxes then
pack.box.Position = Vector2.new(x, y); pack.box.Size = Vector2.new(w, h); pack.box.Color = col
pack.boxOut.Position = pack.box.Position; pack.boxOut.Size = pack.box.Size
end
end
if pack.hpBar then
pack.hpBar.Visible = esp.HealthBar; pack.hpBG.Visible = esp.HealthBar
if esp.HealthBar then
local frac = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
local bx = x - 5
pack.hpBG.From = Vector2.new(bx, y); pack.hpBG.To = Vector2.new(bx, y + h)
pack.hpBar.From = Vector2.new(bx, y + h); pack.hpBar.To = Vector2.new(bx, y + h - h * frac)
pack.hpBar.Color = Color3.fromHSV(frac * 0.33, 0.85, 0.95)
end
end
if pack.name then
local showName = esp.Names or esp.Role
pack.name.Visible = showName
if showName then
local role = getRole(plr, char)
local txt = esp.Names and plr.DisplayName or ""
if esp.Role and role then txt = (txt ~= "" and (txt .. " [" .. role .. "]") or ("[" .. role .. "]")) end
pack.name.Text = txt
pack.name.Position = Vector2.new(x + w * 0.5, y - 16)
pack.name.Color = col
end
end
if pack.info then
local wn = esp.Weapon and (char:GetAttribute("Weapon") or "Fists") or nil
local ds = esp.Distance and (tostring(math.floor(dist)) .. "m") or nil
local txt = wn and ds and (wn .. " | " .. ds) or (wn or ds or "")
pack.info.Visible = txt ~= ""
if txt ~= "" then
pack.info.Text = txt
pack.info.Position = Vector2.new(x + w * 0.5, y + h + 2)
pack.info.Color = Color3.fromRGB(225, 232, 245)
end
end
if pack.inv then
if esp.Inventory then
local invTxt, hasMoney = getPlayerMoneyText(plr, char)
pack.inv.Visible = invTxt ~= ""
if invTxt ~= "" then
local invY = (pack.info and pack.info.Visible) and (y + h + 15) or (y + h + 2)
pack.inv.Text = invTxt
pack.inv.Position = Vector2.new(x + w * 0.5, invY)
pack.inv.Color = hasMoney and Color3.fromRGB(103, 248, 120) or Color3.fromRGB(160, 168, 182)
end
else
pack.inv.Visible = false
end
end
if pack.snap then
pack.snap.Visible = esp.Snaplines
if esp.Snaplines then
pack.snap.From = Vector2.new(center.X, vp.Y)
pack.snap.To = Vector2.new(x + w * 0.5, y + h)
pack.snap.Color = col
end
end
if esp.Chams then
if not pack.cham or pack.cham.Parent ~= char then
if pack.cham then pcall(function() pack.cham:Destroy() end) end
local hl = Instance.new("Highlight")
hl.Name = "__RRESPCham"
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.FillTransparency = 0.55; hl.OutlineTransparency = 0.1
hl.Adornee = char; hl.Parent = char
pack.cham = hl
end
pack.cham.FillColor = col; pack.cham.OutlineColor = Color3.new(1, 1, 1)
elseif pack.cham then
pcall(function() pack.cham:Destroy() end)
pack.cham = nil
end
end
end
end
end
end
end
for plr, pack in pairs(PlayerPacks) do
if not activeSet[plr] then
hidePack(pack)
if pack.cham and (not esp.Enabled or not esp.Chams or not plr.Parent) then
pcall(function() pack.cham:Destroy() end)
pack.cham = nil
end
end
end
if StaticESP.RadarBG then
local on = esp.Radar
StaticESP.RadarBG.Visible = on
StaticESP.RadarBd.Visible = on
StaticESP.RadarSelf.Visible = on
if on then
local sz = esp.RadarSize
local rx, ry = 18, 80
local rc = Vector2.new(rx + sz * 0.5, ry + sz * 0.5)
StaticESP.RadarBG.Position = Vector2.new(rx, ry); StaticESP.RadarBG.Size = Vector2.new(sz, sz)
StaticESP.RadarBd.Position = Vector2.new(rx, ry); StaticESP.RadarBd.Size = Vector2.new(sz, sz)
StaticESP.RadarSelf.Position = rc
local camCF = cam.CFrame
local dotIdx = 0
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer and plr.Character then
local r = plr.Character:FindFirstChild("HumanoidRootPart")
if r then
local rel = camCF:PointToObjectSpace(r.Position)
local scale = (sz * 0.45) / math.max(50, esp.RadarRange)
local px = math.clamp(rel.X * scale, -sz * 0.46, sz * 0.46)
local py = math.clamp(rel.Z * scale, -sz * 0.46, sz * 0.46)
dotIdx += 1
local dot = StaticESP.RadarDots[dotIdx]
if dot then
dot.Visible = true
dot.Position = Vector2.new(rc.X + px, rc.Y + py)
dot.Color = getRoleColor(getRole(plr, plr.Character), isKnocked(plr.Character))
end
end
end
end
for i = dotIdx + 1, #StaticESP.RadarDots do StaticESP.RadarDots[i].Visible = false end
else
for i = 1, #StaticESP.RadarDots do StaticESP.RadarDots[i].Visible = false end
end
end
local anyWorld = esp.ItemESP or esp.DeathBagESP or esp.VehicleESP or esp.NpcESP
if anyWorld then
if now - LastWorldRebuildAt >= 0.65 then
LastWorldRebuildAt = now
rebuildActiveWorldItems()
end
table.clear(VisibleWorldSet)
local visibleThisFrame = VisibleWorldSet
local bestItem, bestDist = nil, math.huge
local matchCount = 0
for _, item in ipairs(ActiveWorldItems) do
local pos = (item.inst and item.inst.Parent) and (getInstPos(item.inst) or item.pos) or item.pos
local dist = (pos - myPos).Magnitude
local maxD = (item.isItem and (esp.ItemMapWide and math.huge or esp.ItemMaxDistance)) or (esp.MaxDistance * 1.4)
if dist <= maxD then
if item.isItem then
matchCount += 1
if dist < bestDist then
bestDist = dist
bestItem = item
bestItem._livePos = pos
end
end
local sp, vis = cam:WorldToViewportPoint(pos)
if vis and sp.Z > 0 then
visibleThisFrame[item.key] = true
local txt = WorldDrawCache[item.key]
if not txt then
txt = newDrawing("Text", { Size = item.isItem and 13 or 12, Center = true, Outline = true, Font = 2 })
WorldDrawCache[item.key] = txt
end
if txt then
txt.Visible = true
txt.Text = string.format("%s [%dm]", item.label, math.floor(dist))
txt.Position = Vector2.new(sp.X, sp.Y)
txt.Color = item.color
end
end
end
end
for k, d in pairs(WorldDrawCache) do
if not visibleThisFrame[k] then
d.Visible = false
end
end
if esp.ItemESP and bestItem then
local bPos = bestItem._livePos or bestItem.pos
if StaticESP.Banner then
StaticESP.Banner.Visible = esp.ItemBanner
if esp.ItemBanner then
StaticESP.Banner.Position = Vector2.new(center.X, 42)
StaticESP.Banner.Color = bestItem.color
StaticESP.Banner.Text = string.format("NEAREST: %s (%dm | %d total)", bestItem.label, math.floor(bestDist), matchCount)
end
end
if StaticESP.Tracer then
StaticESP.Tracer.Visible = esp.ItemTracer
if esp.ItemTracer then
local sp, vis = cam:WorldToViewportPoint(bPos)
local toPt
if vis and sp.Z > 0 then
toPt = Vector2.new(sp.X, sp.Y)
else
local raw = Vector2.new(sp.X, sp.Y) - center
if sp.Z <= 0 then raw = -raw end
local dir2 = raw.Magnitude > 0.01 and raw.Unit or Vector2.new(0, 1)
local rx = (center.X - 24) / math.max(0.01, math.abs(dir2.X))
local ry = (center.Y - 24) / math.max(0.01, math.abs(dir2.Y))
toPt = center + dir2 * math.min(rx, ry)
end
StaticESP.Tracer.From = Vector2.new(center.X, vp.Y - 4)
StaticESP.Tracer.To = toPt
StaticESP.Tracer.Color = bestItem.color
end
end
else
if StaticESP.Banner then StaticESP.Banner.Visible = false end
if StaticESP.Tracer then StaticESP.Tracer.Visible = false end
end
else
for _, d in pairs(WorldDrawCache) do d.Visible = false end
if StaticESP.Banner then StaticESP.Banner.Visible = false end
if StaticESP.Tracer then StaticESP.Tracer.Visible = false end
end
end
local CONFIG_DIR = "Zentynal_RobRush_Configs"
local function serializeConfig()
local data = {}
for secName, secTbl in pairs(State) do
if type(secTbl) == "table" and secName ~= "UI" then
data[secName] = {}
for k, v in pairs(secTbl) do
if typeof(v) == "Color3" then
data[secName][k] = { __color = { math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5) } }
elseif typeof(v) == "EnumItem" then
data[secName][k] = { __enum = tostring(v) }
elseif type(v) ~= "table" and type(v) ~= "function" then
data[secName][k] = v
end
end
end
end
return HttpService:JSONEncode(data)
end
local function saveConfig(profile)
if not writefile then return false, "writefile missing" end
if makefolder and isfolder and not isfolder(CONFIG_DIR) then pcall(makefolder, CONFIG_DIR) end
local ok, err = pcall(writefile, CONFIG_DIR .. "/" .. tostring(profile) .. ".json", serializeConfig())
return ok, err
end
local function loadConfig(profile, refreshUICb)
if not readfile or (isfile and not isfile(CONFIG_DIR .. "/" .. tostring(profile) .. ".json")) then
return false, "not found"
end
local ok, raw = pcall(readfile, CONFIG_DIR .. "/" .. tostring(profile) .. ".json")
if not ok or type(raw) ~= "string" then return false end
local ok2, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
if not ok2 or type(decoded) ~= "table" then return false end
for secName, secTbl in pairs(decoded) do
if type(State[secName]) == "table" and type(secTbl) == "table" then
for k, v in pairs(secTbl) do
if type(v) == "table" and v.__color then
State[secName][k] = Color3.fromRGB(v.__color[1], v.__color[2], v.__color[3])
elseif type(v) == "table" and type(v.__enum) == "string" then
local et, ev = v.__enum:match("^Enum%.([^%.]+)%.([^%.]+)$")
if et and ev and Enum[et] and Enum[et][ev] then
State[secName][k] = Enum[et][ev]
end
elseif State[secName][k] ~= nil then
State[secName][k] = v
end
end
end
end
applyGunMods()
applyCarStatMods()
applyWorldVisuals()
applySelfChams()
applyDoorPhaseState(State.Movement.DoorPhase)
if refreshUICb then pcall(refreshUICb) end
return true
end
local unloadAll
local RefreshCallbacks = {}
local GENV_ = (getgenv and getgenv()) or _G
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local okHub, Hub = pcall(function()
return GENV_.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()
end)
if not okHub or type(Hub) ~= "table" then
error("[Zentynal] Failed to load the hub: " .. tostring(Hub))
end
local function initUI()
local Window = Hub.Create({ Game = "Rob Rush" })
UI.Window = Window
Window:AddGroup("Rob Rush")
local function ctrlReg(tbl, key, ctrl)
if ctrl then
table.insert(RefreshCallbacks, function()
pcall(function() ctrl:Set(tbl[key], true) end)
end)
end
return ctrl
end
local sideCount = setmetatable({}, { __mode = "k" })
local ICONS = { Combat = "Combat", Weapons = "Weapon", Visuals = "Visuals", Movement = "Movement", Vehicle = "Movement", World = "Visuals", Misc = "Config" }
local function createTab(name)
return Window:AddTab(name, ICONS[name] or "Config")
end
local function addSection(tab, title)
local n = (sideCount[tab] or 0) + 1
sideCount[tab] = n
return tab:Section(title, (n % 2 == 1) and "Left" or "Right")
end
local function addToggle(sec, label, tbl, key, onChange)
return ctrlReg(tbl, key, sec:Toggle({
Text = label, Default = tbl[key] == true,
Callback = function(v)
if type(v) ~= "boolean" then return end
tbl[key] = v
if onChange then pcall(onChange, v) end
end,
}))
end
local function addSlider(sec, label, tbl, key, minV, maxV, step, suffix, onChange)
local text = (suffix and suffix ~= "") and (label .. " (" .. suffix .. ")") or label
return ctrlReg(tbl, key, sec:Slider({
Text = text, Min = minV, Max = maxV, Default = tbl[key], Increment = step,
Format = (step >= 1) and "%d" or "%s",
Callback = function(v)
v = tonumber(v)
if not v then return end
tbl[key] = v
if onChange then pcall(onChange, v) end
end,
}))
end
local function addDropdown(sec, label, tbl, key, options, onChange)
return ctrlReg(tbl, key, sec:Dropdown({
Text = label, Options = options, Default = tbl[key],
Callback = function(v)
if type(v) ~= "string" then return end
tbl[key] = v
if onChange then pcall(onChange, v) end
end,
}))
end
local function addKeybind(sec, label, tbl, key)
return ctrlReg(tbl, key, sec:Keybind({
Text = label, Default = tbl[key],
Changed = function(k) tbl[key] = k end,
}))
end
local function addButtonRow(sec, leftText, leftFn, rightText, rightFn)
sec:Button({ Text = leftText, Callback = leftFn })
if rightText and rightFn then sec:Button({ Text = rightText, Callback = rightFn }) end
end
local function addSearchBox(sec, placeholder, tbl, key)
return sec:TextBox({
Text = placeholder, Placeholder = placeholder, Default = tostring(tbl[key] or ""),
Callback = function(v) tbl[key] = v; LastWorldRebuildAt = 0 end,
})
end
local function notify(title, msg, kind)
pcall(function() Window:Notify({ Title = title, Content = msg, Type = kind or "info", Duration = 4 }) end)
end
local tCombat   = createTab("Combat")
local tWeapons  = createTab("Weapons")
local tESP      = createTab("Visuals")
local tMove     = createTab("Movement")
local tVehicle  = createTab("Vehicle")
local tWorld    = createTab("World")
local tConfig   = createTab("Misc")
local sSilent = addSection(tCombat, "Silent Aim (Combat v2)")
addToggle(sSilent, "Enable Silent Aim", State.SilentAim, "Enabled")
addToggle(sSilent, "Auto Shoot", State.SilentAim, "AutoShoot")
addToggle(sSilent, "Use FOV", State.SilentAim, "UseFOV")
addToggle(sSilent, "Show FOV Circle", State.SilentAim, "ShowFOV")
addSlider(sSilent, "FOV Radius", State.SilentAim, "FOV", 20, 600, 5, "px")
addDropdown(sSilent, "Aim Part", State.SilentAim, "AimPart", { "Head", "Chest", "Belly", "Legs", "Root", "Nearest" })
addSlider(sSilent, "Hit Chance", State.SilentAim, "HitChance", 10, 100, 5, "%")
addToggle(sSilent, "Velocity Prediction", State.SilentAim, "Prediction")
addToggle(sSilent, "Team Check", State.SilentAim, "TeamCheck")
addToggle(sSilent, "Wall Check", State.SilentAim, "WallCheck")
addToggle(sSilent, "Alive Check", State.SilentAim, "AliveCheck")
local sTrig = addSection(tCombat, "Triggerbot")
addToggle(sTrig, "Enable Triggerbot", State.Triggerbot, "Enabled")
addToggle(sTrig, "Use FOV Cone (Off = Crosshair Ray)", State.Triggerbot, "UseFOV")
addSlider(sTrig, "FOV Radius", State.Triggerbot, "FOV", 10, 200, 5, "px")
addDropdown(sTrig, "Aim Part", State.Triggerbot, "AimPart", { "Any", "Head", "Chest", "Belly", "Legs", "Root" })
addSlider(sTrig, "Reaction Delay", State.Triggerbot, "ReactionMs", 0, 350, 5, "ms")
addToggle(sTrig, "Team Check", State.Triggerbot, "TeamCheck")
addToggle(sTrig, "Wall Check", State.Triggerbot, "WallCheck")
addToggle(sTrig, "Alive Check", State.Triggerbot, "AliveCheck")
local sAim = addSection(tCombat, "Aimbot")
addToggle(sAim, "Enable Aimbot", State.Aimbot, "Enabled")
addToggle(sAim, "Always On", State.Aimbot, "AlwaysOn")
addKeybind(sAim, "Hold Key", State.Aimbot, "HoldKey")
addDropdown(sAim, "Mode", State.Aimbot, "Mode", { "Hybrid", "Camera", "Mouse" })
addToggle(sAim, "Use FOV", State.Aimbot, "UseFOV")
addToggle(sAim, "Show FOV Circle", State.Aimbot, "ShowFOV")
addSlider(sAim, "FOV Radius", State.Aimbot, "FOV", 20, 600, 5, "px")
addSlider(sAim, "Smoothness", State.Aimbot, "Smoothness", 0.05, 0.90, 0.05, "")
addDropdown(sAim, "Aim Part", State.Aimbot, "AimPart", { "Head", "Chest", "Belly", "Legs", "Root", "Nearest" })
addToggle(sAim, "Team Check", State.Aimbot, "TeamCheck")
addToggle(sAim, "Wall Check", State.Aimbot, "WallCheck")
addToggle(sAim, "Alive Check", State.Aimbot, "AliveCheck")
local sKA = addSection(tCombat, "Kill Aura & Melee Aura")
addToggle(sKA, "Kill Aura (Auto Shoot)", State.KillAura, "Enabled")
addSlider(sKA, "Kill Aura Range", State.KillAura, "Range", 10, 250, 5, "m")
addDropdown(sKA, "Kill Aura Part", State.KillAura, "AimPart", { "Head", "Chest", "Belly", "Legs", "Root" })
addToggle(sKA, "Kill Aura Team Check", State.KillAura, "TeamCheck")
addToggle(sKA, "Kill Aura Wall Check", State.KillAura, "WallCheck")
addToggle(sKA, "Kill Aura Alive Check", State.KillAura, "AliveCheck")
addToggle(sKA, "Melee Aura (Fists)", State.MeleeAura, "Enabled")
addSlider(sKA, "Melee Range", State.MeleeAura, "Range", 4, 15, 0.5, "m")
addToggle(sKA, "Melee Face Target", State.MeleeAura, "FaceTarget")
addToggle(sKA, "Melee Team Check", State.MeleeAura, "TeamCheck")
addToggle(sKA, "Melee Alive Check", State.MeleeAura, "AliveCheck")
local sHB = addSection(tCombat, "Hitbox Expander")
addToggle(sHB, "Enable Hitbox Expander", State.Hitbox, "Enabled", function() if not State.Hitbox.Enabled then restoreAllHitboxes() end end)
addToggle(sHB, "Team Check", State.Hitbox, "TeamCheck")
addToggle(sHB, "Alive Check", State.Hitbox, "AliveCheck")
addDropdown(sHB, "Target Part", State.Hitbox, "Part", { "Head", "Chest", "Belly", "Legs", "Root" })
addSlider(sHB, "Scale", State.Hitbox, "Scale", 1.2, 6.0, 0.2, "x")
addSlider(sHB, "Transparency", State.Hitbox, "Transparency", 0, 1, 0.05, "")
local sGM = addSection(tWeapons, "Gun & Melee Mods")
addToggle(sGM, "No Recoil", State.GunMods, "NoRecoil", applyGunMods)
addToggle(sGM, "No Spread", State.GunMods, "NoSpread", applyGunMods)
addToggle(sGM, "No Sway", State.GunMods, "NoSway", applyGunMods)
addToggle(sGM, "Instant Equip", State.GunMods, "InstantEquip", applyGunMods)
addToggle(sGM, "Fire Rate Boost", State.GunMods, "FireRateEnabled", applyGunMods)
addSlider(sGM, "Fire Rate Mult", State.GunMods, "FireRateMult", 1.0, 4.0, 0.1, "x", applyGunMods)
addToggle(sGM, "Force Full Auto", State.GunMods, "ForceAuto", applyGunMods)
addToggle(sGM, "Fast / No Reload", State.GunMods, "NoReload", applyGunMods)
addToggle(sGM, "Auto Reload Empty", State.GunMods, "AutoReload")
addToggle(sGM, "Punch Speed Boost", State.GunMods, "PunchSpeedEnabled", applyGunMods)
addSlider(sGM, "Punch Speed Mult", State.GunMods, "PunchSpeedMult", 1.0, 4.0, 0.2, "x", applyGunMods)
local sVisW = addSection(tWeapons, "Tracers & Self Chams")
addToggle(sVisW, "Bullet Tracers", State.Tracers, "Enabled")
addToggle(sVisW, "Own Tracers Only", State.Tracers, "OwnOnly")
addSlider(sVisW, "Tracer Duration", State.Tracers, "Duration", 0.15, 2.0, 0.05, "s")
addToggle(sVisW, "Self Chams", State.SelfChams, "Enabled", applySelfChams)
addDropdown(sVisW, "Self Chams Material", State.SelfChams, "Material", { "ForceField", "Neon", "Glass", "SmoothPlastic" }, applySelfChams)
addSlider(sVisW, "Fill Transparency", State.SelfChams, "FillTransparency", 0, 1, 0.05, "", applySelfChams)
local sHE = addSection(tWeapons, "Hit Effects")
addToggle(sHE, "Hit Notify", State.HitEffects, "HitNotify")
addToggle(sHE, "Hit Sound", State.HitEffects, "HitSound")
addSlider(sHE, "Hit Sound Volume", State.HitEffects, "HitSoundVolume", 0.1, 2.0, 0.05, "")
addToggle(sHE, "Hit Overlay Flash", State.HitEffects, "HitOverlay")
addToggle(sHE, "Hit Chams", State.HitEffects, "HitChams")
local sDis = addSection(tWeapons, "Disable In-Game FX")
addToggle(sDis, "Disable Damage Numbers", State.Disable, "DamageNumbers")
addToggle(sDis, "Disable Hitmarker", State.Disable, "Hitmarker")
addToggle(sDis, "Disable Default Hit Sound", State.Disable, "HitSound")
addToggle(sDis, "Disable Kill Overlay", State.Disable, "KillOverlay")
addToggle(sDis, "Disable Death FX / Greyscreen", State.Disable, "DeathEffects")
local sPESP = addSection(tESP, "Player ESP")
addToggle(sPESP, "Enable Player ESP", State.ESP, "Enabled")
addToggle(sPESP, "Boxes", State.ESP, "Boxes")
addToggle(sPESP, "Names", State.ESP, "Names")
addToggle(sPESP, "Distance", State.ESP, "Distance")
addToggle(sPESP, "Health Bar", State.ESP, "HealthBar")
addToggle(sPESP, "Weapon", State.ESP, "Weapon")
addToggle(sPESP, "Role Tag", State.ESP, "Role")
addToggle(sPESP, "Inventory / Money ($)", State.ESP, "Inventory")
addToggle(sPESP, "Player Chams", State.ESP, "Chams")
addToggle(sPESP, "Snaplines", State.ESP, "Snaplines")
addToggle(sPESP, "Team Check", State.ESP, "TeamCheck")
addSlider(sPESP, "Max Distance", State.ESP, "MaxDistance", 100, 2000, 50, "m")
local sIESP = addSection(tESP, "Item ESP (Epic / Legendary / Mythic)")
addToggle(sIESP, "Enable Item ESP", State.ESP, "ItemESP", function() LastWorldRebuildAt = 0 end)
addToggle(sIESP, "Show Epic (Rarity 4)", State.ESP, "Rarity4", function() LastWorldRebuildAt = 0 end)
addToggle(sIESP, "Show Legendary (Rarity 5)", State.ESP, "Rarity5", function() LastWorldRebuildAt = 0 end)
addToggle(sIESP, "Show Mythic (Rarity 6)", State.ESP, "Rarity6", function() LastWorldRebuildAt = 0 end)
addToggle(sIESP, "Show Rare (Rarity 3)", State.ESP, "Rarity3", function() LastWorldRebuildAt = 0 end)
addToggle(sIESP, "Include Cargo", State.ESP, "ItemIncludeCargo", function() LastWorldRebuildAt = 0 end)
addToggle(sIESP, "Include Safes & Gold Containers", State.ESP, "ItemIncludeContainers", function() LastWorldRebuildAt = 0 end)
addToggle(sIESP, "Map-Wide Range", State.ESP, "ItemMapWide")
addToggle(sIESP, "Nearest Item Banner", State.ESP, "ItemBanner")
addToggle(sIESP, "Nearest Item Tracer", State.ESP, "ItemTracer")
addSearchBox(sIESP, "Filter Item Name/ID (optional)", State.ESP, "ItemSearch")
local sWESP = addSection(tESP, "World & HUD ESP")
addToggle(sWESP, "Vehicle ESP", State.ESP, "VehicleESP", function() LastWorldRebuildAt = 0 end)
addToggle(sWESP, "DeathBag ESP", State.ESP, "DeathBagESP", function() LastWorldRebuildAt = 0 end)
addToggle(sWESP, "NPC ESP", State.ESP, "NpcESP", function() LastWorldRebuildAt = 0 end)
addToggle(sWESP, "2D Radar", State.ESP, "Radar")
addSlider(sWESP, "Radar Size", State.ESP, "RadarSize", 90, 240, 10, "px")
addToggle(sWESP, "Center Crosshair", State.ESP, "Crosshair")
local sMove = addSection(tMove, "Movement")
addToggle(sMove, "Custom Walk Speed", State.Movement, "WalkSpeedEnabled")
addSlider(sMove, "Walk Speed", State.Movement, "WalkSpeed", 8, 60, 1, "")
addToggle(sMove, "AC-Safe Speed Cap (Prevent Snapback)", State.Movement, "SafeACClamp")
addToggle(sMove, "Custom Jump Power", State.Movement, "JumpPowerEnabled")
addSlider(sMove, "Jump Power", State.Movement, "JumpPower", 25, 130, 5, "")
addToggle(sMove, "Infinite Jump", State.Movement, "InfiniteJump")
addToggle(sMove, "Long Jump Boost", State.Movement, "LongJump")
addSlider(sMove, "Long Jump Power", State.Movement, "LongJumpBoost", 25, 90, 5, "")
addToggle(sMove, "Auto Strafe (Air Control)", State.Movement, "AutoStrafe")
addToggle(sMove, "No Fall Damage (Block FallEvent)", State.Movement, "NoFallDamage")
addToggle(sMove, "Door Phase (Event-Cached Doors)", State.Movement, "DoorPhase", function(on) applyDoorPhaseState(on) end)
local sKnock = addSection(tMove, "Knockdown")
addToggle(sKnock, "Fast Crawl", State.Knockdown, "FastCrawl")
addSlider(sKnock, "Crawl Speed", State.Knockdown, "CrawlSpeed", 6, 40, 1, "")
addToggle(sKnock, "Instant Respawn", State.Knockdown, "InstantRespawn")
addToggle(sKnock, "Skip Bleedout When Knocked", State.Knockdown, "SkipBleedout")
local sVeh = addSection(tVehicle, "Vehicle Controls")
addToggle(sVeh, "Vehicle Fly (WASD + Space/Ctrl)", State.Vehicle, "FlyEnabled")
addSlider(sVeh, "Fly Speed", State.Vehicle, "FlySpeed", 30, 250, 5, "")
addToggle(sVeh, "Vehicle Speed Boost", State.Vehicle, "SpeedEnabled", applyCarStatMods)
addSlider(sVeh, "Speed Multiplier", State.Vehicle, "SpeedMult", 1.0, 4.0, 0.1, "x", applyCarStatMods)
addSlider(sVeh, "Accel Multiplier", State.Vehicle, "AccelMult", 1.0, 4.0, 0.1, "x", applyCarStatMods)
addToggle(sVeh, "Auto Flip Vehicle", State.Vehicle, "AutoFlip")
addToggle(sVeh, "Vehicle Noclip", State.Vehicle, "Noclip")
local sWVisuals = addSection(tWorld, "World Visuals")
addDropdown(sWVisuals, "Lighting Preset", State.World, "LightingPreset", { "Vanilla", "Fullbright", "Night", "Sunset", "CyberDusk" }, applyWorldVisuals)
addToggle(sWVisuals, "Custom ClockTime", State.World, "CustomTime", applyWorldVisuals)
addSlider(sWVisuals, "ClockTime", State.World, "ClockTime", 0, 24, 0.5, "h", applyWorldVisuals)
addToggle(sWVisuals, "Global Shadows", State.World, "Shadows", applyWorldVisuals)
addToggle(sWVisuals, "Custom Atmosphere", State.World, "AtmosphereCustom", applyWorldVisuals)
addSlider(sWVisuals, "Atmosphere Density", State.World, "AtmosphereDensity", 0, 1, 0.05, "", applyWorldVisuals)
addSlider(sWVisuals, "Atmosphere Haze", State.World, "AtmosphereHaze", 0, 5, 0.2, "", applyWorldVisuals)
addDropdown(sWVisuals, "Weather", State.World, "Weather", { "Clear", "Rain", "HeavyRain", "Snow", "Sandstorm", "Ash" }, applyWorldVisuals)
addDropdown(sWVisuals, "Skybox", State.World, "Skybox", { "Default", "Nebula", "NightSpace", "RedSky", "GoldenSunset" }, applyWorldVisuals)
addToggle(sWVisuals, "Bloom Enabled", State.World, "BloomEnabled", applyWorldVisuals)
addSlider(sWVisuals, "Bloom Intensity", State.World, "BloomIntensity", 0, 3, 0.1, "", applyWorldVisuals)
addToggle(sWVisuals, "SunRays Enabled", State.World, "SunRaysEnabled", applyWorldVisuals)
addSlider(sWVisuals, "Saturation", State.World, "ColorSaturation", -1, 1, 0.1, "", applyWorldVisuals)
local sCam = addSection(tWorld, "Camera & Freecam")
addToggle(sCam, "Custom Camera FOV", State.World, "FOVEnabled")
addSlider(sCam, "Camera FOV", State.World, "FieldOfView", 50, 120, 1, "")
addToggle(sCam, "Freecam", State.World, "FreecamEnabled", function(on) setFreecam(on) end)
addSlider(sCam, "Freecam Speed", State.World, "FreecamSpeed", 20, 220, 5, "")
addKeybind(sCam, "Freecam Key", State.World, "FreecamKey")
local sUtil = addSection(tConfig, "Survival & AC Status")
addToggle(sUtil, "Auto Heal (A-FAK)", State.Misc, "AutoHeal")
addSlider(sUtil, "Heal Threshold", State.Misc, "HealThreshold", 10, 95, 5, "%")
addToggle(sUtil, "Auto Armor Plate", State.Misc, "AutoArmor")
addSlider(sUtil, "Armor Threshold", State.Misc, "ArmorThreshold", 10, 95, 5, "%")
addToggle(sUtil, "Auto Disable Nearby Alarms", State.Misc, "AutoDisableAlarms")
local sDisc = addSection(tConfig, "Community Discord")
sDisc:Label(DISCORD_INVITE)
addButtonRow(sDisc, "Copy Discord Invite", function()
local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
if clip then pcall(clip, DISCORD_INVITE) end
notify("Community Discord", "Invite copied: " .. DISCORD_INVITE, "success")
end)
local sCfg = addSection(tConfig, "Config Profiles")
addDropdown(sCfg, "Config Profile", State.Misc, "Profile", { "Default", "Legit", "Rage", "Loot" })
addButtonRow(sCfg, "Save Profile", function()
local ok = saveConfig(State.Misc.Profile)
notify("Config", ok and ("Saved: " .. tostring(State.Misc.Profile)) or "Saving not available", ok and "success" or "warn")
end, "Load Profile", function()
local ok = loadConfig(State.Misc.Profile, function()
for _, cb in ipairs(RefreshCallbacks) do pcall(cb) end
end)
notify("Config", ok and ("Loaded: " .. tostring(State.Misc.Profile)) or "No profile found", ok and "success" or "warn")
end)
sCfg:Label("UI toggle key, theme and scale are in the Settings tab.")
local sStat = addSection(tConfig, "Session Stats")
local statLbl = sStat:Label("...")
local acLbl = sStat:Label("AC Status: ...")
addButtonRow(sStat, "Unload Script", function() if unloadAll then unloadAll() end end)
task.spawn(function()
while not Unloaded do
local strikes = tonumber(LocalPlayer:GetAttribute("RRACStrikes") or 0) or 0
local stage = tostring(LocalPlayer:GetAttribute("RRACStage") or 0)
local lim = LocalPlayer.Character and LocalPlayer.Character:GetAttribute("RRCombatSpeedLimit")
pcall(function()
acLbl:Set(string.format("AC Status: Strikes=%d | Stage=%s | CombatLimit=%.1f", strikes, stage, tonumber(lim) or 0))
local pingMs = 0
pcall(function()
local net = StatsService and StatsService:FindFirstChild("Network")
local ssi = net and net:FindFirstChild("ServerStatsItem")
local dp = ssi and ssi:FindFirstChild("Data Ping")
if dp then pingMs = math.floor(dp:GetValue() + 0.5) end
end)
local el = math.floor(os.clock() - SessionStartClock)
statLbl:Set(string.format("FPS: %d | Ping: %dms | Players: %d/%d | Session: %dm %ds",
math.max(1, math.floor(CurrentFPS + 0.5)), pingMs, #Players:GetPlayers(), Players.MaxPlayers, math.floor(el / 60), el % 60))
end)
UI.Open = Window._open ~= false
task.wait(0.6)
end
end)
trackConn(UserInputService.InputBegan, function(inp, gp)
if Unloaded then return end
if inp.KeyCode == State.World.FreecamKey and not gp and not UserInputService:GetFocusedTextBox() then
setFreecam(not State.World.FreecamEnabled)
for _, cb in ipairs(RefreshCallbacks) do pcall(cb) end
end
end)
Hub.AddSettings(Window)
notify("Zentynal", "Rob Rush loaded - RightShift = menu", "success")
end
local LastHitboxStepAt = 0
local LastCombatAt = 0
bindStep("Zentynal_RR_VisualStep", Enum.RenderPriority.Camera.Value + 5, function(dt)
if Unloaded then return end
if dt and dt > 0.001 then
CurrentFPS = CurrentFPS * 0.9 + (1 / dt) * 0.1
end
pcall(stepAimbot, dt)
pcall(stepESP, dt)
end)
trackConn(RunService.Stepped, function(_, dt)
if Unloaded then return end
pcall(stepMovement, dt)
end)
trackConn(RunService.Heartbeat, function(dt)
if Unloaded then return end
local now = os.clock()
if now - LastCombatAt >= 0.03 then
LastCombatAt = now
pcall(stepCombatActions)
end
pcall(stepKnockdownAndDisable)
pcall(stepVehicle, dt)
pcall(stepMiscUtilities)
if now - LastHitboxStepAt >= 0.14 then
LastHitboxStepAt = now
pcall(stepHitboxExpander)
end
end)
trackConn(LocalPlayer.CharacterAdded, function()
task.wait(0.5)
if Unloaded then return end
applyGunMods()
applySelfChams()
end)
unloadAll = function()
if Unloaded then return end
Unloaded = true
for _, name in ipairs(BoundSteps) do pcall(function() RunService:UnbindFromRenderStep(name) end) end
table.clear(BoundSteps)
for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
table.clear(Connections)
if Mods.GunFeel then
for k, fn in pairs(HookOriginals) do
if Mods.GunFeel[k] ~= nil then pcall(function() Mods.GunFeel[k] = fn end) end
end
end
if Mods.Hud then
if HookOriginals.Hud_hit then Mods.Hud.hit = HookOriginals.Hud_hit end
if HookOriginals.Hud_kill then Mods.Hud.kill = HookOriginals.Hud_kill end
end
if Mods.Sfx and HookOriginals.Sfx_ui then Mods.Sfx.ui = HookOriginals.Sfx_ui end
if oldNamecall and hookmetamethod then
pcall(hookmetamethod, game, "__namecall", oldNamecall)
end
for k in pairs(State.GunMods) do State.GunMods[k] = false end
State.Vehicle.SpeedEnabled = false
pcall(applyGunMods)
pcall(applyCarStatMods)
pcall(restoreAllHitboxes)
pcall(clearSelfChams)
pcall(cleanupCarFly)
pcall(restoreCarNoclip)
pcall(applyDoorPhaseState, false)
pcall(destroyWeather)
pcall(setFreecam, false)
pcall(destroyAllDrawings)
for k, v in pairs(OrigLighting) do pcall(function() Lighting[k] = v end) end
if EffectsGui and EffectsGui.Parent then EffectsGui:Destroy() end
if UI.Window then pcall(function() UI.Window:Destroy() end) end
end
do
local env = (getgenv and getgenv()) or _G
env.__ZENT_ROBRUSH_CLEANUP = unloadAll
end
local function linkCommunityDiscord()
local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
if clip then pcall(clip, DISCORD_INVITE) end
pushToast("Rob Rush", "All features loaded! Discord copied.", 4.5)
pushToast("Community Discord", DISCORD_INVITE, 5.5)
end
initUI()
applyGunMods()
applyCarStatMods()
