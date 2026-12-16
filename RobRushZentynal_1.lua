--[[
Zentynal Hub // Rob Rush
Target PlaceId: 134478737307892
UI: Zentynal Hub (toggle key in the Settings tab)
]]
local function getService(name)
local svc = game:GetService(name)
if cloneref then
local ok, res = pcall(cloneref, svc)
if ok and res then return res end
end
return svc
end
local Players            = getService("Players")
local ReplicatedStorage  = getService("ReplicatedStorage")
local RunService         = getService("RunService")
local UserInputService   = getService("UserInputService")
local TweenService       = getService("TweenService")
local Lighting           = getService("Lighting")
local CollectionService  = getService("CollectionService")
local HttpService        = getService("HttpService")
local SoundService       = getService("SoundService")
local CoreGui            = getService("CoreGui")
local StarterGui         = getService("StarterGui")
local StatsService       = getService("Stats")
local DISCORD_INVITE = "https://discord.gg/8nsm67njG"
local CurrentFPS = 60
local SessionStartClock = os.clock()
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
LocalPlayer = Players.LocalPlayer
end
do
local env = (getgenv and getgenv()) or _G
if type(env.__ZENT_ROBRUSH_CLEANUP) == "function" then
pcall(env.__ZENT_ROBRUSH_CLEANUP)
end
end
local function resolveNS(suffix)
return ReplicatedStorage:FindFirstChild("RobRush" .. suffix)
or ReplicatedStorage:FindFirstChild("RobRun" .. suffix)
end
local NS = {
Weapons   = resolveNS("Weapons"),
Character = resolveNS("Character"),
Cargo     = resolveNS("Cargo"),
Cars      = resolveNS("Cars"),
}
local function safeRequire(inst)
if not inst then return nil end
local ok, mod = pcall(require, inst)
return ok and type(mod) == "table" and mod or nil
end
local Mods = {
WeaponConfig = NS.Weapons   and safeRequire(NS.Weapons:FindFirstChild("Config"))    or nil,
GunFeel      = NS.Weapons   and safeRequire(NS.Weapons:FindFirstChild("GunFeel"))   or nil,
Hud          = NS.Weapons   and safeRequire(NS.Weapons:FindFirstChild("Hud"))       or nil,
Sfx          = NS.Weapons   and safeRequire(NS.Weapons:FindFirstChild("Sfx"))       or nil,
Loot         = NS.Character and safeRequire(NS.Character:FindFirstChild("Loot"))    or nil,
CargoKinds   = NS.Cargo     and safeRequire(NS.Cargo:FindFirstChild("Kinds"))       or nil,
CarData      = NS.Cars      and safeRequire(NS.Cars:FindFirstChild("CarData"))      or nil,
CarPhysics   = NS.Cars      and safeRequire(NS.Cars:FindFirstChild("CarPhysics"))   or nil,
CarHit       = NS.Character and safeRequire(NS.Character:FindFirstChild("CarHit"))  or nil,
}
local Remotes = {
Combat         = NS.Weapons   and NS.Weapons:FindFirstChild("Combat")           or nil,
Inventory      = NS.Character and NS.Character:FindFirstChild("Inventory")      or nil,
CharacterEvent = NS.Character and NS.Character:FindFirstChild("CharacterEvent") or nil,
FallEvent      = NS.Character and NS.Character:FindFirstChild("FallEvent")      or nil,
CarAction      = NS.Cars      and NS.Cars:FindFirstChild("CarAction")           or nil,
UseItemBind    = NS.Weapons   and NS.Weapons:FindFirstChild("UseItem")          or nil,
}
local State = {
UI = { Open = true, ToggleKey = Enum.KeyCode.RightShift },
SilentAim = {
Enabled = false,
AutoShoot = false,
UseFOV = true,
ShowFOV = false,
FOV = 180,
AimPart = "Head", -- Head, Chest, Belly, Legs, Root, Nearest
HitChance = 100,
Prediction = false,
PredictionScale = 0.08,
TeamCheck = true,
WallCheck = true,
AliveCheck = true,
IgnoreKnocked = true,
TargetInCars = true,
},
Triggerbot = {
Enabled = false,
UseFOV = false,
FOV = 40,
AimPart = "Any", -- Any, Head, Chest, Belly, Legs, Root
ReactionMs = 45,
TeamCheck = true,
WallCheck = true,
AliveCheck = true,
IgnoreKnocked = true,
},
Aimbot = {
Enabled = false,
HoldKey = Enum.UserInputType.MouseButton2,
AlwaysOn = false,
Mode = "Hybrid", -- Hybrid, Camera, Mouse
UseFOV = true,
ShowFOV = false,
FOV = 160,
Smoothness = 0.25,
AimPart = "Head",
TeamCheck = true,
WallCheck = true,
AliveCheck = true,
IgnoreKnocked = true,
TargetInCars = true,
},
KillAura = {
Enabled = false,
Range = 65,
AimPart = "Head",
TeamCheck = true,
WallCheck = true,
AliveCheck = true,
IgnoreKnocked = true,
VisualTracer = true,
},
MeleeAura = {
Enabled = false,
Range = 8.5,
FaceTarget = true,
TeamCheck = true,
AliveCheck = true,
IgnoreKnocked = true,
},
GunMods = {
NoRecoil = false,
NoSpread = false,
NoSway = false,
InstantEquip = false,
FireRateEnabled = false,
FireRateMult = 1.5,
ForceAuto = false,
NoReload = false,
AutoReload = false,
InfAmmo = false,
PunchSpeedEnabled = false,
PunchSpeedMult = 2.0,
},
Knockdown = {
FastCrawl = false,
CrawlSpeed = 20,
InstantRespawn = false,
SkipBleedout = false,
},
Hitbox = {
Enabled = false,
TeamCheck = true,
AliveCheck = true,
Part = "Head",
Scale = 2.5,
Transparency = 0.65,
},
Tracers = {
Enabled = false,
OwnOnly = false,
Color = Color3.fromRGB(0, 235, 255),
Thickness = 0.14,
Duration = 0.65,
},
SelfChams = {
Enabled = false,
Material = "ForceField",
Color = Color3.fromRGB(115, 195, 255),
FillTransparency = 0.65,
OutlineColor = Color3.fromRGB(255, 255, 255),
OutlineTransparency = 0.2,
},
HitEffects = {
HitNotify = false,
HitSound = false,
HitSoundId = "rbxassetid://4817809188",
HitSoundVolume = 0.85,
HitSoundPitch = 1.0,
HitOverlay = false,
HitOverlayColor = Color3.fromRGB(255, 65, 85),
HitChams = false,
HitChamsColor = Color3.fromRGB(255, 70, 90),
HitChamsDuration = 0.75,
},
Disable = {
DamageNumbers = false,
Hitmarker = false,
HitSound = false,
KillOverlay = false,
DeathEffects = false,
},
ESP = {
Enabled = false,
Boxes = true,
Names = true,
Distance = true,
HealthBar = true,
Weapon = true,
Role = true,
Inventory = true,
Chams = false,
Snaplines = false,
TeamCheck = false,
MaxDistance = 900,
Crosshair = false,
CrosshairSize = 8,
Radar = false,
RadarSize = 140,
RadarRange = 300,
VehicleESP = false,
DeathBagESP = false,
NpcESP = false,
ItemESP = false,
ItemMapWide = true,
ItemMaxDistance = 1200,
ItemBanner = true,
ItemTracer = true,
ItemIncludeCargo = true,
ItemIncludeContainers = true,
ItemSearch = "",
Rarity1 = false,
Rarity2 = false,
Rarity3 = false,
Rarity4 = true, -- Epic
Rarity5 = true, -- Legendary
Rarity6 = true, -- Mythic
},
World = {
LightingPreset = "Vanilla", -- Vanilla, Fullbright, Night, Sunset, CyberDusk
CustomTime = false,
ClockTime = 14,
Shadows = true,
AtmosphereCustom = false,
AtmosphereDensity = 0.3,
AtmosphereHaze = 1.0,
AtmosphereGlare = 0.0,
Weather = "Clear", -- Clear, Rain, HeavyRain, Snow, Sandstorm, Ash
Skybox = "Default", -- Default, Nebula, NightSpace, RedSky, GoldenSunset
BloomEnabled = true,
BloomIntensity = 0.4,
SunRaysEnabled = true,
ColorSaturation = 0.0,
FOVEnabled = false,
FieldOfView = 90,
FreecamEnabled = false,
FreecamSpeed = 75,
FreecamKey = Enum.KeyCode.P,
},
Movement = {
WalkSpeedEnabled = false,
WalkSpeed = 24,
SafeACClamp = true,
JumpPowerEnabled = false,
JumpPower = 50,
InfiniteJump = false,
LongJump = false,
LongJumpBoost = 42,
AutoStrafe = false,
NoFallDamage = false,
DoorPhase = false,
},
Vehicle = {
FlyEnabled = false,
FlySpeed = 95,
SpeedEnabled = false,
SpeedMult = 1.8,
AccelMult = 1.8,
AutoFlip = false,
Noclip = false,
},
Misc = {
AutoHeal = false,
HealThreshold = 55,
AutoArmor = false,
ArmorThreshold = 45,
AutoDisableAlarms = false,
Profile = "Default",
},
}
local Unloaded = false
local Connections = {}
local BoundSteps = {}
local HookOriginals = {}
local OrigWeaponStats = {}
local OrigFistPunches = {}
local OrigCarStats = {}
local OrigCarTune = {}
local OrigLighting = {}
local OrigAtmoProps = {}
local OrigSkyProps = {}
local ActiveSilentShot = nil
local HitChamsStore = {}
local ExpandedParts = {}
local SelfChamBackups = {}
local SelfChamHighlight = nil
local UI = { ScreenGui = nil, Open = true }
local function trackConn(sig, fn)
if not sig then return nil end
local c = sig:Connect(fn)
table.insert(Connections, c)
return c
end
local function bindStep(name, priority, fn)
RunService:BindToRenderStep(name, priority, fn)
table.insert(BoundSteps, name)
end
local function snapshotOriginals()
if Mods.WeaponConfig then
for key, w in pairs(Mods.WeaponConfig) do
if type(w) == "table" and w.kind == "gun" then
local rr = w.rr
OrigWeaponStats[key] = {
recoil = w.recoil,
spreadAim = w.spreadAim,
spreadHip = w.spreadHip,
take = w.take,
aimIn = w.aimIn,
aimOut = w.aimOut,
rpm = w.rpm,
mode = w.mode,
mag = w.mag,
reloadTime = w.reloadTime,
shells = type(w.shells) == "table" and table.clone(w.shells) or nil,
cam = w.cam and table.clone(w.cam) or nil,
spread = w.spread and {
aim = w.spread.aim and table.clone(w.spread.aim) or nil,
air = w.spread.air and table.clone(w.spread.air) or nil,
hip = w.spread.hip and table.clone(w.spread.hip) or nil,
move = w.spread.move and table.clone(w.spread.move) or nil,
perShot = w.spread.perShot,
} or nil,
rr = rr and {
cd = rr.cd,
auto = rr.auto,
take = rr.take,
aimIn = rr.aimIn,
aimOut = rr.aimOut,
cam = rr.cam and table.clone(rr.cam) or nil,
recoil = rr.recoil and {
bullet = rr.recoil.bullet,
cum = rr.recoil.cum,
off = rr.recoil.off and table.clone(rr.recoil.off) or nil,
} or nil,
spread = rr.spread and {
inc = rr.spread.inc,
ss = rr.spread.ss and table.clone(rr.spread.ss) or nil,
sc = rr.spread.sc and table.clone(rr.spread.sc) or nil,
ms = rr.spread.ms and table.clone(rr.spread.ms) or nil,
mc = rr.spread.mc and table.clone(rr.spread.mc) or nil,
air = rr.spread.air and table.clone(rr.spread.air) or nil,
aim = rr.spread.aim and table.clone(rr.spread.aim) or nil,
} or nil,
view = rr.view and table.clone(rr.view) or nil,
} or nil,
}
end
end
if Mods.WeaponConfig.Fists and Mods.WeaponConfig.Fists.punches then
for i, p in ipairs(Mods.WeaponConfig.Fists.punches) do
OrigFistPunches[i] = { cooldown = p.cooldown, hitAt = p.hitAt }
end
end
end
if Mods.CarData then
for key, car in pairs(Mods.CarData) do
if type(car) == "table" and type(car.Stats) == "table" then
OrigCarStats[key] = table.clone(car.Stats)
end
end
end
if Mods.CarPhysics and type(Mods.CarPhysics.TUNE) == "table" then
OrigCarTune = table.clone(Mods.CarPhysics.TUNE)
end
end
snapshotOriginals()
local function applyGunMods()
if not Mods.WeaponConfig then return end
local gm = State.GunMods
for key, w in pairs(Mods.WeaponConfig) do
local orig = OrigWeaponStats[key]
if type(w) == "table" and orig then
local rr = w.rr
if gm.NoRecoil then
w.recoil = 0
if w.cam then w.cam.fov = 0; w.cam.roll = 0; w.cam.rollDisp = 0 end
if rr then
if rr.cam then rr.cam.fov = 0; rr.cam.roll = 0; rr.cam.disp = 0 end
if rr.recoil then
rr.recoil.bullet = 0; rr.recoil.cum = 0
if rr.recoil.off then
for idx = 1, #rr.recoil.off do rr.recoil.off[idx] = 0 end
end
end
end
else
w.recoil = orig.recoil
if w.cam and orig.cam then
for k, v in pairs(orig.cam) do w.cam[k] = v end
end
if rr and orig.rr then
if rr.cam and orig.rr.cam then
for k, v in pairs(orig.rr.cam) do rr.cam[k] = v end
end
if rr.recoil and orig.rr.recoil then
rr.recoil.bullet = orig.rr.recoil.bullet
rr.recoil.cum = orig.rr.recoil.cum
if rr.recoil.off and orig.rr.recoil.off then
for idx, val in ipairs(orig.rr.recoil.off) do rr.recoil.off[idx] = val end
end
end
end
end
if gm.NoSpread then
w.spreadAim = 0; w.spreadHip = 0
if w.spread then
w.spread.perShot = 0
for _, sub in ipairs({ "aim", "air", "hip", "move" }) do
if w.spread[sub] then w.spread[sub][1] = 0; w.spread[sub][2] = 0 end
end
end
if rr and rr.spread then
rr.spread.inc = 0
for _, sub in ipairs({ "ss", "sc", "ms", "mc", "air", "aim" }) do
if rr.spread[sub] then rr.spread[sub][1] = 0; rr.spread[sub][2] = 0 end
end
end
else
w.spreadAim = orig.spreadAim; w.spreadHip = orig.spreadHip
if w.spread and orig.spread then
w.spread.perShot = orig.spread.perShot
for _, sub in ipairs({ "aim", "air", "hip", "move" }) do
if w.spread[sub] and orig.spread[sub] then
w.spread[sub][1] = orig.spread[sub][1]
w.spread[sub][2] = orig.spread[sub][2]
end
end
end
if rr and rr.spread and orig.rr and orig.rr.spread then
rr.spread.inc = orig.rr.spread.inc
for _, sub in ipairs({ "ss", "sc", "ms", "mc", "air", "aim" }) do
if rr.spread[sub] and orig.rr.spread[sub] then
rr.spread[sub][1] = orig.rr.spread[sub][1]
rr.spread[sub][2] = orig.rr.spread[sub][2]
end
end
end
end
if rr and rr.view and orig.rr and orig.rr.view then
if gm.NoSway then
if rr.view.force ~= nil then rr.view.force = 0 end
if rr.view.acc ~= nil then rr.view.acc = 0 end
if rr.view.hip then rr.view.hip[1] = 0; rr.view.hip[2] = 0 end
if rr.view.move then rr.view.move[1] = 0; rr.view.move[2] = 0 end
if rr.view.air then rr.view.air[1] = 0; rr.view.air[2] = 0 end
else
for k, v in pairs(orig.rr.view) do
if type(v) == "table" and type(rr.view[k]) == "table" then
for idx, vv in ipairs(v) do rr.view[k][idx] = vv end
else
rr.view[k] = v
end
end
end
end
if gm.InstantEquip then
w.take = 0; w.aimIn = 0.01; w.aimOut = 0.01
if rr then rr.take = 0; rr.aimIn = 0.01; rr.aimOut = 0.01 end
else
w.take = orig.take; w.aimIn = orig.aimIn; w.aimOut = orig.aimOut
if rr and orig.rr then
rr.take = orig.rr.take; rr.aimIn = orig.rr.aimIn; rr.aimOut = orig.rr.aimOut
end
end
if gm.FireRateEnabled then
local mult = math.max(1, gm.FireRateMult)
w.rpm = (orig.rpm or 300) * mult
if rr and orig.rr and orig.rr.cd then rr.cd = math.max(0.02, orig.rr.cd / mult) end
else
w.rpm = orig.rpm
if rr and orig.rr then rr.cd = orig.rr.cd end
end
if gm.ForceAuto then
w.mode = "auto"
if rr then rr.auto = true end
else
w.mode = orig.mode
if rr and orig.rr then rr.auto = orig.rr.auto end
end
if gm.NoReload then
w.reloadTime = 0.01
if type(w.shells) == "table" then
if w.shells.preTime then w.shells.preTime = 0.01 end
if w.shells.castTime then w.shells.castTime = 0.01 end
if w.shells.postTime then w.shells.postTime = 0.01 end
end
else
w.reloadTime = orig.reloadTime
if type(w.shells) == "table" and orig.shells then
for sk, sv in pairs(orig.shells) do w.shells[sk] = sv end
end
end
w.mag = gm.InfAmmo and math.max(orig.mag or 30, 999) or orig.mag
end
end
if Mods.GunFeel and HookOriginals.SPREAD_EASE ~= nil then
Mods.GunFeel.SPREAD_EASE = gm.NoSpread and 0 or HookOriginals.SPREAD_EASE
end
if Mods.WeaponConfig.Fists and Mods.WeaponConfig.Fists.punches then
for i, p in ipairs(Mods.WeaponConfig.Fists.punches) do
local op = OrigFistPunches[i]
if op then
if gm.PunchSpeedEnabled then
local mult = math.max(1, gm.PunchSpeedMult)
p.cooldown = math.max(0.08, op.cooldown / mult)
p.hitAt = math.max(0.02, op.hitAt / mult)
else
p.cooldown = op.cooldown; p.hitAt = op.hitAt
end
end
end
end
local curChar = LocalPlayer.Character
local curWName = curChar and curChar:GetAttribute("Weapon") or "Fists"
local curWCfg = Mods.WeaponConfig and Mods.WeaponConfig[curWName]
if Mods.GunFeel and Mods.GunFeel.setWeapon then
pcall(Mods.GunFeel.setWeapon, nil)
if curWCfg and curWCfg.kind == "gun" then pcall(Mods.GunFeel.setWeapon, curWCfg) end
end
end
local function applyCarStatMods()
local vc = State.Vehicle
if Mods.CarData then
for key, car in pairs(Mods.CarData) do
local orig = OrigCarStats[key]
if type(car) == "table" and type(car.Stats) == "table" and orig then
if vc.SpeedEnabled then
car.Stats.Vmax = orig.Vmax * vc.SpeedMult
car.Stats.Speed = orig.Speed * vc.SpeedMult
car.Stats.Accel = orig.Accel * vc.AccelMult
else
for k, v in pairs(orig) do car.Stats[k] = v end
end
end
end
end
if Mods.CarPhysics and type(Mods.CarPhysics.TUNE) == "table" and next(OrigCarTune) then
if vc.SpeedEnabled then
Mods.CarPhysics.TUNE.BOOST_TOP = (OrigCarTune.BOOST_TOP or 0.12) * vc.SpeedMult
Mods.CarPhysics.TUNE.BOOST_ACCEL = (OrigCarTune.BOOST_ACCEL or 0.45) * vc.AccelMult
Mods.CarPhysics.TUNE.DRIVE_MU = (OrigCarTune.DRIVE_MU or 1.9) * math.min(2.5, vc.AccelMult)
else
for k, v in pairs(OrigCarTune) do Mods.CarPhysics.TUNE[k] = v end
end
end
end
if Mods.GunFeel then
HookOriginals.SPREAD_EASE   = Mods.GunFeel.SPREAD_EASE
HookOriginals.recoilShot    = Mods.GunFeel.recoilShot
HookOriginals.recoilStep    = Mods.GunFeel.recoilStep
HookOriginals.kickShot      = Mods.GunFeel.kickShot
HookOriginals.kickStep      = Mods.GunFeel.kickStep
HookOriginals.bodyKick      = Mods.GunFeel.bodyKick
HookOriginals.pointKick     = Mods.GunFeel.pointKick
HookOriginals.fakeShot      = Mods.GunFeel.fakeShot
HookOriginals.spread        = Mods.GunFeel.spread
HookOriginals.spreadStep    = Mods.GunFeel.spreadStep
HookOriginals.fakeSpread    = Mods.GunFeel.fakeSpread
HookOriginals.crosshairStep = Mods.GunFeel.crosshairStep
HookOriginals.popup         = Mods.GunFeel.popup
Mods.GunFeel.recoilShot = function(...)
if State.GunMods.NoRecoil then return end
return HookOriginals.recoilShot(...)
end
Mods.GunFeel.recoilStep = function(...)
if State.GunMods.NoRecoil then return Vector2.zero end
return HookOriginals.recoilStep(...)
end
Mods.GunFeel.kickShot = function(...)
if State.GunMods.NoRecoil or State.GunMods.NoSway then return end
return HookOriginals.kickShot(...)
end
Mods.GunFeel.kickStep = function(...)
if State.GunMods.NoRecoil or State.GunMods.NoSway then return 0, 0 end
return HookOriginals.kickStep(...)
end
Mods.GunFeel.bodyKick = function(...)
if State.GunMods.NoRecoil then return end
return HookOriginals.bodyKick(...)
end
Mods.GunFeel.pointKick = function(...)
if State.GunMods.NoSpread or State.GunMods.NoRecoil or State.GunMods.NoSway then return end
return HookOriginals.pointKick(...)
end
if HookOriginals.fakeShot then
Mods.GunFeel.fakeShot = function(...)
if State.GunMods.NoRecoil or State.GunMods.NoSpread then return end
return HookOriginals.fakeShot(...)
end
end
Mods.GunFeel.spread = function(...)
if State.GunMods.NoSpread then return 0 end
return HookOriginals.spread(...)
end
Mods.GunFeel.spreadStep = function(dt, args)
if State.GunMods.NoSpread then return end
return HookOriginals.spreadStep(dt, args)
end
Mods.GunFeel.fakeSpread = function(...)
if State.GunMods.NoSpread then return 0 end
return HookOriginals.fakeSpread(...)
end
if HookOriginals.crosshairStep then
Mods.GunFeel.crosshairStep = function(dt, st)
if State.GunMods.NoSpread then
local cur = Mods.GunFeel.data and Mods.GunFeel.data()
return 0, (cur and cur.view and cur.view.aimType) or "dot"
end
return HookOriginals.crosshairStep(dt, st)
end
end
Mods.GunFeel.popup = function(...)
if State.Disable.DamageNumbers then return end
return HookOriginals.popup(...)
end
end
if Mods.Hud then
HookOriginals.Hud_hit = Mods.Hud.hit
HookOriginals.Hud_kill = Mods.Hud.kill
Mods.Hud.hit = function(...)
if State.Disable.Hitmarker then return end
return HookOriginals.Hud_hit(...)
end
Mods.Hud.kill = function(...)
if State.Disable.KillOverlay then return end
return HookOriginals.Hud_kill(...)
end
end
if Mods.Sfx then
HookOriginals.Sfx_ui = Mods.Sfx.ui
Mods.Sfx.ui = function(name, ...)
if State.Disable.HitSound and (name == "hit_head" or name == "hit_body") then return end
return HookOriginals.Sfx_ui(name, ...)
end
end
local PART_MAP = {
Head  = { "RRHitHead", "Head" },
Chest = { "Hitbox_Chest", "UpperTorso", "Torso" },
Belly = { "Hitbox_Belly", "LowerTorso", "Torso" },
Legs  = { "Hitbox_Legs", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" },
Root  = { "HumanoidRootPart", "Hitbox_Chest" },
}
local function getChar(player)
player = player or LocalPlayer
local c = player and player.Character
if not c then return nil, nil, nil end
return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
end
local function isAlive(char, hum)
if not char or not char.Parent then return false end
hum = hum or char:FindFirstChildOfClass("Humanoid")
return hum ~= nil and hum.Health > 0
end
local function isKnocked(char)
return char and char:GetAttribute("RRKnocked") == true
end
local function getRole(player, char)
local r = player and player:GetAttribute("RRRole")
if r ~= nil then return r end
if char then return char:GetAttribute("RRRole") end
return nil
end
local function isTeammate(otherPlayer, otherChar)
if otherPlayer == LocalPlayer then return true end
if otherPlayer and LocalPlayer.Team and otherPlayer.Team == LocalPlayer.Team then
return true
end
local myParty = LocalPlayer:GetAttribute("RRParty")
local oParty = otherPlayer and otherPlayer:GetAttribute("RRParty")
if myParty and oParty and myParty ~= "" and myParty == oParty then
return true
end
local myRole = getRole(LocalPlayer, LocalPlayer.Character)
local oRole = getRole(otherPlayer, otherChar)
if myRole and oRole then
if myRole == "Police" and oRole == "Police" then return true end
if myRole == "Civilian" and oRole == "Civilian" then return true end
end
return false
end
local QUERY_HITBOX_FALLBACK = {
"RRHitHead", "Head", "Hitbox_Chest", "UpperTorso", "Hitbox_Belly", "LowerTorso", "HumanoidRootPart",
}
local function isCharSeated(char)
local hum = char and char:FindFirstChildOfClass("Humanoid")
return (hum and hum.SeatPart ~= nil) or (char and char:GetAttribute("RRSeated") == true) or false
end
local function resolveAimPart(char, pref, screenCenter)
if not char then return nil end
if isCharSeated(char) then
for _, nm in ipairs({ "RRHitHead", "Head", "Hitbox_Chest", "UpperTorso" }) do
local p = char:FindFirstChild(nm)
if p and p:IsA("BasePart") then return p end
end
end
if pref == "Nearest" then
local cam = workspace.CurrentCamera
if not cam or not screenCenter then
return char:FindFirstChild("RRHitHead") or char:FindFirstChild("Hitbox_Chest") or char:FindFirstChild("Head")
end
local bestPart, bestD = nil, math.huge
for _, nm in ipairs({ "RRHitHead", "Hitbox_Chest", "Hitbox_Belly", "Hitbox_Legs", "Head" }) do
local p = char:FindFirstChild(nm)
if p and p:IsA("BasePart") then
local sp, vis = cam:WorldToViewportPoint(p.Position)
if vis and sp.Z > 0 then
local dx, dy = sp.X - screenCenter.X, sp.Y - screenCenter.Y
local d = dx * dx + dy * dy
if d < bestD then bestD = d; bestPart = p end
end
end
end
return bestPart or char:FindFirstChild("RRHitHead") or char:FindFirstChild("Head")
end
local list = PART_MAP[pref] or PART_MAP.Head
for _, nm in ipairs(list) do
local p = char:FindFirstChild(nm)
if p and p:IsA("BasePart") then return p end
end
return char:FindFirstChild("RRHitHead") or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end
local SeatCarCache = {}
local function getSeatCarModel(char)
if not char then return nil end
local hum = char:FindFirstChildOfClass("Humanoid")
local seat = hum and hum.SeatPart
if seat then
if Mods.CarHit and Mods.CarHit.carOf then
local ok, carM = pcall(Mods.CarHit.carOf, seat)
if ok and carM then return carM end
end
local p = seat.Parent
while p and p ~= workspace do
if p:IsA("Model") and (
CollectionService:HasTag(p, "RRCar")
or p:GetAttribute("CarKey") ~= nil
or p:FindFirstChild("Chassis") ~= nil
or (p.Parent and (p.Parent.Name == "RRCars" or p.Parent.Name == "Cars"))
) then
return p
end
p = p.Parent
end
local anc = seat:FindFirstAncestorOfClass("Model")
if anc and anc ~= workspace then return anc end
end
if char:GetAttribute("RRSeated") == true then
local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
if root then
local bestCar, bestDist = nil, 14
for _, car in ipairs(CollectionService:GetTagged("RRCar")) do
local cr = car.PrimaryPart or car:FindFirstChild("Chassis") or car:FindFirstChildWhichIsA("BasePart")
if cr then
local d = (cr.Position - root.Position).Magnitude
if d < bestDist then
bestDist = d
bestCar = car
end
end
end
return bestCar
end
end
return nil
end
local function getMyEyeOrigin(camPos)
local myChar, _, myRoot = getChar()
if myChar then
local head = myChar:FindFirstChild("Head")
if head and head:IsA("BasePart") then return head.Position end
if myRoot then return myRoot.Position + Vector3.new(0, 1.5, 0) end
end
return camPos
end
local function getEquippedGunRange()
local char = LocalPlayer.Character
local wn = char and char:GetAttribute("Weapon")
local cfg = wn and Mods.WeaponConfig and Mods.WeaponConfig[wn]
if cfg and cfg.kind == "gun" then
local scaleM = (Mods.GunFeel and Mods.GunFeel.M) or 3.57142857
if cfg.rr and cfg.rr.dmg and cfg.rr.dmg.range then
return math.max(cfg.rr.dmg.range * scaleM, 1200)
end
if type(cfg.range) == "number" and cfg.range > 10 then
return math.max(cfg.range, 1200)
end
end
return 1200
end
local SharedRayParams = RaycastParams.new()
SharedRayParams.FilterType = Enum.RaycastFilterType.Exclude
SharedRayParams.IgnoreWater = true
local SolidOverlapParams = OverlapParams.new()
SolidOverlapParams.FilterType = Enum.RaycastFilterType.Exclude
SolidOverlapParams.RespectCanCollide = true
local SharedExcludeList = {}
local function buildSharedExclude(targetChar, ignoreTargetCar)
table.clear(SharedExcludeList)
if LocalPlayer.Character then
table.insert(SharedExcludeList, LocalPlayer.Character)
local myCar = getSeatCarModel(LocalPlayer.Character)
if myCar then table.insert(SharedExcludeList, myCar) end
end
local cam = workspace.CurrentCamera
if cam then table.insert(SharedExcludeList, cam) end
local wVis = workspace:FindFirstChild("RRWeaponVisuals")
if wVis then table.insert(SharedExcludeList, wVis) end
if ignoreTargetCar and targetChar then
local targetCar = getSeatCarModel(targetChar)
if targetCar then table.insert(SharedExcludeList, targetCar) end
end
end
local function castSolidSegment(fromPos, toPos, targetChar, ignoreTargetCar, ignoreGlass)
local delta = toPos - fromPos
local totalDist = delta.Magnitude
if totalDist <= 0.1 then return true, nil end
buildSharedExclude(targetChar, ignoreTargetCar)
SharedRayParams.FilterDescendantsInstances = SharedExcludeList
local unitDir = delta.Unit
local curStart = fromPos
local remaining = totalDist
for _ = 1, 14 do
local hit = workspace:Raycast(curStart, unitDir * remaining, SharedRayParams)
if not hit then return true, nil end
local inst = hit.Instance
if not inst or (targetChar and inst:IsDescendantOf(targetChar)) then
return true, nil
end
local skip = false
if not inst.CanCollide then
skip = true
elseif ignoreGlass and CollectionService:HasTag(inst, "RRGlass") then
skip = true
elseif inst.Parent and inst.Parent:IsA("Accessory") then
skip = true
else
local hitMdl = inst:FindFirstAncestorOfClass("Model")
local hitHum = hitMdl and hitMdl:FindFirstChildOfClass("Humanoid")
if hitHum and hitHum.Health <= 0 then
skip = true
end
end
if skip then
local step = math.max(0.06, hit.Distance + 0.06)
curStart = curStart + unitDir * step
remaining = remaining - step
if remaining <= 0.06 then return true, nil end
else
return false, hit
end
end
return false, nil
end
local function isPointInsideSolid(pt, targetChar)
buildSharedExclude(nil, false)
if targetChar then table.insert(SharedExcludeList, targetChar) end
SolidOverlapParams.FilterDescendantsInstances = SharedExcludeList
local ok, hits = pcall(workspace.GetPartBoundsInRadius, workspace, pt, 0.32, SolidOverlapParams)
return ok and type(hits) == "table" and #hits > 0
end
local function canPenetrateCarToTarget(fromPos, toPos, targetChar, targetCar)
if not targetCar then
return (castSolidSegment(fromPos, toPos, targetChar, false, true))
end
local worldClear = castSolidSegment(fromPos, toPos, targetChar, true, true)
if not worldClear then return false end
local chassis = targetCar:FindFirstChild("Chassis") or targetCar.PrimaryPart
if Mods.CarHit and Mods.CarHit.cast and chassis then
local delta = toPos - fromPos
if delta.Magnitude > 0.08 then
local chassisCF = chassis.CFrame
local localOrig = chassisCF:PointToObjectSpace(fromPos)
local localDir = chassisCF:VectorToObjectSpace(delta.Unit)
local ok, kind = pcall(
Mods.CarHit.cast,
targetCar,
targetCar:GetAttribute("CarKey"),
chassisCF,
localOrig,
localDir,
delta.Magnitude + 10,
LocalPlayer.Character
)
if ok then
if kind == "person" then return true end
if kind == "car" then return false end
end
end
end
return (castSolidSegment(fromPos, toPos, targetChar, false, true))
end
local function isVisible(origin, targetPart, targetChar, allowInCars)
if not targetPart then return false end
local delta = targetPart.Position - origin
if delta.Magnitude <= 0.1 then return true end
local ok, hit = castSolidSegment(origin, targetPart.Position, targetChar, false, true)
if ok then return true end
if allowInCars and targetChar and isCharSeated(targetChar) then
local targetCar = getSeatCarModel(targetChar)
if targetCar then
if canPenetrateCarToTarget(origin, targetPart.Position, targetChar, targetCar) then
return true
end
if hit and hit.Instance and hit.Instance:IsDescendantOf(targetCar) then
return (castSolidSegment(origin, targetPart.Position, targetChar, true, true))
end
end
end
return false
end
local function getPredictedPos(part, char, opts)
local pos = part.Position
if opts and opts.Prediction then
local root = char and char:FindFirstChild("HumanoidRootPart")
local seatCar = getSeatCarModel(char)
local carRoot = seatCar and (seatCar:FindFirstChild("Chassis") or seatCar.PrimaryPart)
local vel = (carRoot and carRoot.AssemblyLinearVelocity)
or (root and root.AssemblyLinearVelocity)
or part.AssemblyLinearVelocity
if vel and vel.Magnitude > 0.5 then
local lead = vel * math.clamp(opts.PredictionScale or 0.08, 0, 0.12)
local maxLead = seatCar and 4.0 or 2.5
if lead.Magnitude > maxLead then
lead = lead.Unit * maxLead
end
pos = pos + lead
end
end
return pos
end
local CAR_HITBOX_OFFSETS = {
Vector3.zero,
Vector3.new(0, 0.28, 0),
Vector3.new(0, -0.18, 0),
Vector3.new(0.22, 0.12, 0),
Vector3.new(-0.22, 0.12, 0),
Vector3.new(0, 0.12, 0.22),
Vector3.new(0, 0.12, -0.22),
}
local function solveCarShotOriginAndPt(shooterOrig, eyeOrig, camPos, tChar, tPart, fallbackAimPt, rangeLimit, opts)
local maxRange = math.max(rangeLimit or 1200, 1200)
local targetCar = getSeatCarModel(tChar)
local aimPts = {}
local seenParts = {}
local function pushPartPoints(p, withOffsets)
if not p or not p:IsA("BasePart") or seenParts[p] then return end
seenParts[p] = true
local basePos = getPredictedPos(p, tChar, opts)
table.insert(aimPts, { part = p, pos = basePos })
if withOffsets then
for idx = 2, #CAR_HITBOX_OFFSETS do
table.insert(aimPts, { part = p, pos = basePos + CAR_HITBOX_OFFSETS[idx] })
end
end
end
pushPartPoints(tChar:FindFirstChild("RRHitHead"), true)
pushPartPoints(tChar:FindFirstChild("Head"), true)
pushPartPoints(tPart, false)
pushPartPoints(tChar:FindFirstChild("Hitbox_Chest"), false)
pushPartPoints(tChar:FindFirstChild("UpperTorso"), false)
if #aimPts == 0 and fallbackAimPt then
table.insert(aimPts, { part = tPart, pos = fallbackAimPt })
end
local candOrigins = {}
if shooterOrig then
table.insert(candOrigins, { pos = shooterOrig, isOffset = false })
end
if eyeOrig and (not shooterOrig or (eyeOrig - shooterOrig).Magnitude > 0.15) then
table.insert(candOrigins, { pos = eyeOrig, isOffset = true })
end
for _, origEntry in ipairs(candOrigins) do
local orig = origEntry.pos
for _, ptEntry in ipairs(aimPts) do
local delta = ptEntry.pos - orig
local dist = delta.Magnitude
if dist > 0.05 and dist <= maxRange then
if canPenetrateCarToTarget(orig, ptEntry.pos, tChar, targetCar) then
return orig, delta.Unit, ptEntry.pos, ptEntry.part, origEntry.isOffset
end
end
end
end
local anchor = eyeOrig or shooterOrig
if anchor and #aimPts > 0 then
local primaryPt = aimPts[1]
if (not opts.WallCheck) or castSolidSegment(anchor, primaryPt.pos, tChar, true, true) then
local toT = primaryPt.pos - anchor
local flat = Vector3.new(toT.X, 0, toT.Z)
local fwd = flat.Magnitude > 0.05 and flat.Unit or Vector3.new(0, 0, -1)
local right = fwd:Cross(Vector3.new(0, 1, 0))
local peekDirs = {
Vector3.new(0, 1, 0),
right, -right,
(right + Vector3.new(0, 0.85, 0)).Unit,
(-right + Vector3.new(0, 0.85, 0)).Unit,
}
for _, radius in ipairs({ 1.6, 3.0, 4.4 }) do
for _, pd in ipairs(peekDirs) do
local candOrig = anchor + pd * radius
if (not isPointInsideSolid(candOrig, tChar))
and castSolidSegment(anchor, candOrig, nil, false, true)
then
for i = 1, math.min(#aimPts, 5) do
local ptEntry = aimPts[i]
local d = ptEntry.pos - candOrig
if d.Magnitude > 0.05 and d.Magnitude <= maxRange
and canPenetrateCarToTarget(candOrig, ptEntry.pos, tChar, targetCar)
then
return candOrig, d.Unit, ptEntry.pos, ptEntry.part, true
end
end
end
end
end
end
end
if shooterOrig and fallbackAimPt then
local d = fallbackAimPt - shooterOrig
if d.Magnitude > 0.05 and d.Magnitude <= maxRange then
return shooterOrig, d.Unit, fallbackAimPt, tPart, false
end
end
return nil, nil, fallbackAimPt, tPart, false
end
local CandidateSortBuf = {}
local function getBestTarget(opts, maxWorldDist)
local cam = workspace.CurrentCamera
if not cam then return nil, nil end
local vp = cam.ViewportSize
local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
local camPos = cam.CFrame.Position
local myChar = LocalPlayer.Character
local useFOV = opts.UseFOV ~= false
local maxFovSq = (opts.FOV or 180) ^ 2
local limitDist = maxWorldDist or 1200
local allowInCars = opts.TargetInCars ~= false
table.clear(CandidateSortBuf)
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= LocalPlayer then
local c = plr.Character
local hum = c and c:FindFirstChildOfClass("Humanoid")
if c and hum and c.Parent
and (not opts.AliveCheck or hum.Health > 0)
and (not opts.IgnoreKnocked or not isKnocked(c))
and (not opts.TeamCheck or not isTeammate(plr, c))
and (allowInCars or not isCharSeated(c))
then
local part = resolveAimPart(c, opts.AimPart, center)
if part then
local wDist = (part.Position - camPos).Magnitude
if wDist <= limitDist then
local sp, vis = cam:WorldToViewportPoint(part.Position)
if not useFOV or (vis and sp.Z > 0) then
local fovSq
if vis and sp.Z > 0 then
local dx, dy = sp.X - center.X, sp.Y - center.Y
fovSq = dx * dx + dy * dy
else
fovSq = 1e9 + wDist
end
if not useFOV or fovSq <= maxFovSq then
table.insert(CandidateSortBuf, {
char = c,
part = part,
score = useFOV and fovSq or wDist,
})
end
end
end
end
end
end
end
if #CandidateSortBuf == 0 then return nil, nil end
if #CandidateSortBuf > 1 then
table.sort(CandidateSortBuf, function(a, b) return a.score < b.score end)
end
local eyeOrig = getMyEyeOrigin(camPos)
for i = 1, #CandidateSortBuf do
local cand = CandidateSortBuf[i]
if not opts.WallCheck then
return cand.char, cand.part
end
if isCharSeated(cand.char) then
local seatCar = getSeatCarModel(cand.char)
for _, nm in ipairs({ "RRHitHead", "Head", "Hitbox_Chest", "UpperTorso" }) do
local p = cand.char:FindFirstChild(nm)
if p and p:IsA("BasePart") then
if canPenetrateCarToTarget(eyeOrig or camPos, p.Position, cand.char, seatCar) then
return cand.char, p
end
end
end
if isVisible(camPos, cand.part, cand.char, true) or (eyeOrig and isVisible(eyeOrig, cand.part, cand.char, true)) then
return cand.char, cand.part
end
elseif isVisible(camPos, cand.part, cand.char, allowInCars) then
return cand.char, cand.part
end
end
return nil, nil
end
local function isHoldingGun()
local char = LocalPlayer.Character
local wn = char and char:GetAttribute("Weapon")
if not wn or wn == "Fists" then return false end
local cfg = Mods.WeaponConfig and Mods.WeaponConfig[wn]
return cfg and cfg.kind == "gun" or false
end
local function triggerMouseShot()
if mouse1press and mouse1release then
mouse1press()
task.defer(mouse1release)
elseif mouse1click then
mouse1click()
end
end
local function spawnTracer(fromPos, toPos, color, thickness, duration)
if Unloaded or typeof(fromPos) ~= "Vector3" or typeof(toPos) ~= "Vector3" then return end
local delta = toPos - fromPos
local dist = delta.Magnitude
if dist < 0.2 or dist > 2000 then return end
local p = Instance.new("Part")
p.Name = "__RRTracer"
p.Anchored = true
p.CanCollide = false
p.CanQuery = false
p.CanTouch = false
p.Material = Enum.Material.Neon
p.Color = color or State.Tracers.Color
local th = thickness or State.Tracers.Thickness
p.Size = Vector3.new(th, th, dist)
p.CFrame = CFrame.lookAt(fromPos:Lerp(toPos, 0.5), toPos)
p.Parent = workspace
local dur = math.max(0.08, duration or State.Tracers.Duration)
local tw = TweenService:Create(p, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Transparency = 1,
Size = Vector3.new(0.01, 0.01, dist),
})
tw:Play()
task.delay(dur + 0.04, function()
if p and p.Parent then p:Destroy() end
end)
end
local function pickSilentTarget()
if Unloaded or not State.SilentAim.Enabled then return nil, nil end
if State.SilentAim.HitChance < 100 and math.random(1, 100) > State.SilentAim.HitChance then
return nil, nil
end
return getBestTarget(State.SilentAim)
end
if Mods.GunFeel then
if type(Mods.GunFeel.computeShot) == "function" then
HookOriginals.computeShot = Mods.GunFeel.computeShot
Mods.GunFeel.computeShot = function(weaponCfg, footPos, crouchAlpha, camCFrame, aimed, filterList)
if Unloaded then
return HookOriginals.computeShot(weaponCfg, footPos, crouchAlpha, camCFrame, aimed, filterList)
end
local useFilter = filterList
local myCar = LocalPlayer.Character and getSeatCarModel(LocalPlayer.Character)
if myCar and type(filterList) == "table" and not table.find(filterList, myCar) then
useFilter = table.clone(filterList)
table.insert(useFilter, myCar)
end
ActiveSilentShot = nil
local usedCamCF = camCFrame
local tChar, tPart = nil, nil
local aimPt = nil
if State.SilentAim.Enabled then
tChar, tPart = pickSilentTarget()
if tChar and tPart and typeof(camCFrame) == "CFrame" then
aimPt = getPredictedPos(tPart, tChar, State.SilentAim)
if aimPt and (aimPt - camCFrame.Position).Magnitude > 0.25 then
usedCamCF = CFrame.lookAt(camCFrame.Position, aimPt)
