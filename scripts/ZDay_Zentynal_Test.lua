-- Zentynal | Operation Z-Day
-- Zombie ESP, aimbot, trigger bot, silent aim, gun mods (no recoil / no spread / rapid fire / auto shoot /
-- fast reload / auto reload / auto sprint), fly, noclip, double jump, environment and skin changer, crosshair.
-- Ported to the Zentynal UI. Settings tab, theme, Discord and key card come from ZentynalHub.

local GENV = (type(getgenv) == "function" and getgenv()) or _G
if GENV.ZentynalZDay and GENV.ZentynalZDay.Unload then pcall(GENV.ZentynalZDay.Unload) end
local H = { alive = true }
GENV.ZentynalZDay = H

if not game:IsLoaded() then game.Loaded:Wait() end

-- ═══ ZENTYNAL HUB ═══
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local okHub, Hub = pcall(function()
    return GENV.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()
end)
if not okHub or type(Hub) ~= "table" then
    error("[Zentynal] Failed to load the hub: " .. tostring(Hub))
end

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace         = game:GetService("Workspace")
local Lighting          = game:GetService("Lighting")
local CoreGui           = game:GetService("CoreGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local PhysicsService    = game:GetService("PhysicsService")
local HttpService       = game:GetService("HttpService")
local TeleportService   = game:GetService("TeleportService")

while not Players.LocalPlayer do task.wait() end
local player = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local rgb = Color3.fromRGB

local Connections = {}
local function Track(c) Connections[#Connections + 1] = c; return c end
local Unloaded = false

local Window
local function Notify(title, msg, kind)
    local k = string.lower(tostring(kind or "info"))
    if k == "warning" then k = "warn" end
    pcall(function()
        if Window then Window:Notify({ Title = title, Content = msg, Type = k, Duration = 5 }) end
    end)
end
local function guiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    return CoreGui
end

local Config = {
    ZombieESP = false,
    ZombieESPColor = rgb(255, 75, 75),
    ZombieESPHealth = true,
    ZombieESPDistance = true,
    ZombieESPBoxes = true,
    ZombieESPNames = true,

    Aim_Enabled = false, Aim_FOV = 150, Aim_Smooth = 0.35, Aim_ShowFOV = true,
    Aim_Part = "Head",
    Aim_FovColor = rgb(255, 75, 75),

    TriggerBot = false,
    TriggerDelay = 0.05,

    Crosshair_Enabled = false,
    Crosshair_Color = rgb(0, 255, 200),
    Crosshair_Gap = 10,
    Crosshair_Width = 2,
    Crosshair_Length = 8,
    Crosshair_Spin = false,
    Crosshair_SpinSpeed = 90,

    DoubleJump = false,
    Fly = false,
    FlySpeed = 50,
    NoClip = false,

    -- Environment
    CurrentTime = 10.4,
    CurrentSky = "Default",
    AtmosphereDensity = 0.455,
    AtmosphereColor = rgb(198, 208, 224),

    -- Skin
    SkinEnabled = false,
    SkinColor = rgb(255, 0, 0),
    SkinMaterial = Enum.Material.Neon,
    SkinRGB = false,
}

local hasDrawing = pcall(function() return Drawing.new("Line") end)
local function D(class)
    if hasDrawing then return Drawing.new(class) end
    return setmetatable({}, {
        __index = function() return function() end end,
        __newindex = function(t, k, v) rawset(t, k, v) end,
    })
end

-- ═══ ENVIRONMENT CHANGER ═══
local SkyPresets = {
    Default = { bk = 6444884337, dn = 6444884785, ft = 6444884337, lf = 6444884337, rt = 6444884337, up = 6412503613 },
    Galaxy = { bk = 6272083396, dn = 6272083396, ft = 6272083396, lf = 6272083396, rt = 6272083396, up = 6272083396 },
    Sunset = { bk = 6051053519, dn = 6051053519, ft = 6051053519, lf = 6051053519, rt = 6051053519, up = 6051053519 },
    Neon = { bk = 4708017958, dn = 4708017958, ft = 4708017958, lf = 4708017958, rt = 4708017958, up = 4708017958 },
    Night = { bk = 6444884337, dn = 6444884785, ft = 6444884337, lf = 6444884337, rt = 6444884337, up = 6412503613 },
    Void = { bk = 0, dn = 0, ft = 0, lf = 0, rt = 0, up = 0 }
}

local function applyTime(time)
    Config.CurrentTime = time
    Lighting.ClockTime = time
    Lighting.TimeOfDay = string.format("%02d:%02d:00", math.floor(time), math.floor((time % 1) * 60))
end

local function applySkybox(name)
    Config.CurrentSky = name
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if sky then
        local preset = SkyPresets[name] or SkyPresets.Default
        if preset.bk > 0 then sky.SkyboxBk = "rbxassetid://" .. preset.bk else sky.SkyboxBk = "" end
        if preset.dn > 0 then sky.SkyboxDn = "rbxassetid://" .. preset.dn else sky.SkyboxDn = "" end
        if preset.ft > 0 then sky.SkyboxFt = "rbxassetid://" .. preset.ft else sky.SkyboxFt = "" end
        if preset.lf > 0 then sky.SkyboxLf = "rbxassetid://" .. preset.lf else sky.SkyboxLf = "" end
        if preset.rt > 0 then sky.SkyboxRt = "rbxassetid://" .. preset.rt else sky.SkyboxRt = "" end
        if preset.up > 0 then sky.SkyboxUp = "rbxassetid://" .. preset.up else sky.SkyboxUp = "" end
    end
end

local function applyAtmosphere(density, color)
    Config.AtmosphereDensity = density
    Config.AtmosphereColor = color
    local atm = Lighting:FindFirstChildOfClass("Atmosphere")
    if atm then
        atm.Density = density
        atm.Color = color
    end
end

-- ═══ CHARACTER SKIN CHANGER (RGB + Manual) ═══
local hue = 0

local function applyCharacterSkin()
    local char = player.Character
    if not char then return end

    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if Config.SkinEnabled then
                if Config.SkinRGB then
                    hue = (hue + 0.005) % 1
                    part.Color = Color3.fromHSV(hue, 1, 1)
                else
                    part.Color = Config.SkinColor
                end
                part.Material = Config.SkinMaterial
            end
        end
    end
end

local function changeSkinManually(material, color)
    Config.SkinEnabled = true
    Config.SkinRGB = false
    Config.SkinMaterial = material
    Config.SkinColor = color
    applyCharacterSkin()
end

local function toggleRGB(state)
    Config.SkinEnabled = state
    Config.SkinRGB = state
end

-- ═══ ZOMBIE CORE ═══
local zombieFolder = Workspace:FindFirstChild("ZY_Zombies")

local function isValidZombie(model)
    if not model or not model.Parent then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function getZombies()
    local list = {}
    if not zombieFolder then zombieFolder = Workspace:FindFirstChild("ZY_Zombies") end
    if not zombieFolder then return list end
    for _, obj in ipairs(zombieFolder:GetChildren()) do
        if obj:IsA("Model") and isValidZombie(obj) then
            table.insert(list, obj)
        end
    end
    return list
end

local function getParts(model)
    local head = model:FindFirstChild("Head")
    local torso = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart")
    return head, torso
end

-- ═══ ESP ═══
local espGui = Instance.new("ScreenGui")
espGui.Name = "Zentynal_ZombieESP"
espGui.ResetOnSpawn = false
espGui.Parent = guiParent()
local activeESP = {}

local function createLine(color, thickness)
    if hasDrawing then
        local l = Drawing.new("Line")
        l.Color = color; l.Thickness = thickness; l.Visible = false; l.Transparency = 1
        return l
    else
        local f = Instance.new("Frame", espGui)
        f.BackgroundColor3 = color; f.BorderSizePixel = 0; f.Visible = false
        return f
    end
end

local function createText(color, size)
    if hasDrawing then
        local t = Drawing.new("Text")
        t.Color = color; t.Size = size; t.Center = true; t.Outline = true
        t.Visible = false; t.Transparency = 1
        return t
    end
end

local function drawLine(obj, a, b, color)
    if hasDrawing then
        obj.From = a; obj.To = b; obj.Color = color; obj.Visible = true
    end
end

local function getESP(model)
    if activeESP[model] then return activeESP[model] end
    local e = {
        box = {},
        name = createText(Config.ZombieESPColor, 13),
        dist = createText(Config.ZombieESPColor, 12),
        hpBg = createLine(rgb(0,0,0), 3),
        hpFg = createLine(rgb(0,255,0), 2),
    }
    for i = 1, 4 do e.box[i] = createLine(Config.ZombieESPColor, 1) end
    activeESP[model] = e
    return e
end

local function hideESP(e)
    for i = 1, 4 do e.box[i].Visible = false end
    if e.name then e.name.Visible = false end
    if e.dist then e.dist.Visible = false end
    e.hpBg.Visible = false; e.hpFg.Visible = false
end

local function removeESP(e)
    for i = 1, 4 do pcall(function() e.box[i]:Remove() end) end
    pcall(function() e.name:Remove() end)
    pcall(function() e.dist:Remove() end)
    pcall(function() e.hpBg:Remove() end)
    pcall(function() e.hpFg:Remove() end)
end

local function renderZombieESP()
    if not Config.ZombieESP then
        for model, e in pairs(activeESP) do hideESP(e) end
        return
    end

    local zombies = getZombies()
    local seen = {}

    for _, model in ipairs(zombies) do
        local e = getESP(model)
        local hum = model:FindFirstChildOfClass("Humanoid")
        local head, torso = getParts(model)

        if hum and head and torso then
            seen[model] = true
            local dist = (torso.Position - Camera.CFrame.Position).Magnitude

            local headPos, onHead = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
            local footPos, onFoot = Camera:WorldToViewportPoint(torso.Position - Vector3.new(0, 2.5, 0))

            if onHead and onFoot and headPos.Z > 0 and footPos.Z > 0 then
                local h = math.abs(footPos.Y - headPos.Y)
                local w = h * 0.55
                local cx = (headPos.X + footPos.X) / 2

                local topL = Vector2.new(cx - w/2, headPos.Y)
                local topR = Vector2.new(cx + w/2, headPos.Y)
                local botL = Vector2.new(cx - w/2, footPos.Y)
                local botR = Vector2.new(cx + w/2, footPos.Y)

                local col = Config.ZombieESPColor

                if Config.ZombieESPBoxes then
                    drawLine(e.box[1], topL, topR, col)
                    drawLine(e.box[2], botL, botR, col)
                    drawLine(e.box[3], topL, botL, col)
                    drawLine(e.box[4], topR, botR, col)
                else
                    for i = 1, 4 do e.box[i].Visible = false end
                end

                if Config.ZombieESPHealth then
                    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    local hpCol = pct > 0.6 and rgb(80,255,80) or pct > 0.3 and rgb(255,255,0) or rgb(255,60,60)
                    local hx = topL.X - 5
                    drawLine(e.hpBg, Vector2.new(hx, headPos.Y), Vector2.new(hx, footPos.Y), rgb(0,0,0))
                    drawLine(e.hpFg, Vector2.new(hx, footPos.Y - h * pct), Vector2.new(hx, footPos.Y), hpCol)
                else
                    e.hpBg.Visible = false; e.hpFg.Visible = false
                end

                if hasDrawing then
                    if Config.ZombieESPNames then
                        e.name.Text = model.Name
                        e.name.Position = Vector2.new(cx, headPos.Y - 16)
                        e.name.Color = col
                        e.name.Visible = true
                    else
                        e.name.Visible = false
                    end

                    if Config.ZombieESPDistance then
                        e.dist.Text = math.floor(dist) .. "m"
                        e.dist.Position = Vector2.new(cx, footPos.Y + 6)
                        e.dist.Color = col
                        e.dist.Visible = true
                    else
                        e.dist.Visible = false
                    end
                end
            else
                hideESP(e)
            end
        else
            hideESP(e)
        end
    end

    -- free drawings for zombies that died or despawned (the original only hid them)
    for model, e in pairs(activeESP) do
        if not seen[model] then
            hideESP(e)
            if not model.Parent then
                if hasDrawing then removeESP(e) end
                activeESP[model] = nil
            end
        end
    end
end

-- ═══ CROSSHAIR ═══
local crossLines = {}
for i = 1, 4 do
    crossLines[i] = D("Line")
    crossLines[i].Thickness = Config.Crosshair_Width
    crossLines[i].Color = Config.Crosshair_Color
    crossLines[i].Visible = false
end

local currentSpin = 0

local function updateCrosshair(dt)
    if not Config.Crosshair_Enabled then
        for i = 1, 4 do crossLines[i].Visible = false end
        return
    end

    local center = Camera.ViewportSize / 2
    local gap = Config.Crosshair_Gap
    local len = Config.Crosshair_Length

    if Config.Crosshair_Spin then
        currentSpin = currentSpin + Config.Crosshair_SpinSpeed * dt
    end

    local rot = math.rad(currentSpin)
    local cos, sin = math.cos(rot), math.sin(rot)

    local offsets = {
        {x1 = 0, y1 = -gap, x2 = 0, y2 = -gap - len},
        {x1 = 0, y1 = gap, x2 = 0, y2 = gap + len},
        {x1 = -gap, y1 = 0, x2 = -gap - len, y2 = 0},
        {x1 = gap, y1 = 0, x2 = gap + len, y2 = 0}
    }

    for i = 1, 4 do
        local o = offsets[i]
        local p1x = o.x1 * cos - o.y1 * sin
        local p1y = o.x1 * sin + o.y1 * cos
        local p2x = o.x2 * cos - o.y2 * sin
        local p2y = o.x2 * sin + o.y2 * cos

        local line = crossLines[i]
        line.From = Vector2.new(center.X + p1x, center.Y + p1y)
        line.To = Vector2.new(center.X + p2x, center.Y + p2y)
        line.Color = Config.Crosshair_Color
        line.Thickness = Config.Crosshair_Width
        line.Visible = true
    end
end

-- ═══ AIMBOT ═══
local function getClosestZombie()
    local closest, minDist = nil, Config.Aim_FOV
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, model in ipairs(getZombies()) do
        local head, torso = getParts(model)
        local part = head or torso
        if Config.Aim_Part == "Torso" then part = torso end

        if part then
            local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
            if onScreen and pos.Z > 0 then
                local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                if dist < minDist then
                    minDist = dist
                    closest = part
                end
            end
        end
    end
    return closest
end

local fovCircle = D("Circle")
fovCircle.Thickness = 1.5
fovCircle.NumSides = 60
fovCircle.Transparency = 0.5
fovCircle.Color = Config.Aim_FovColor
fovCircle.Visible = false

-- ═══ TRIGGER BOT ═══
local triggerBotActive = false

local function triggerBotLoop()
    if not Config.TriggerBot then return end
    local part = getClosestZombie()
    if part then
        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if onScreen then
            local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
            if dist < 15 and not triggerBotActive then
                triggerBotActive = true
                -- run the click off the render thread so the frame is never paused
                task.spawn(function()
                    pcall(function()
                        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
                        task.wait(Config.TriggerDelay)
                        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
                    end)
                    task.wait(0.1)
                    triggerBotActive = false
                end)
            end
        end
    end
end

-- ═══ SILENT AIM (hooks the game's Bullets.fire + the Fire remote) ═══
-- Targets come from the game's ZombieRenderer record list; falls back to the ZY_Zombies folder.
local SA = {
    Enabled = false, WallCheck = true, Mode = "Nearest", BossPriority = false,
    FOVEnabled = true, FOVRadius = 120, ShowFOV = true, FOVColor = rgb(0, 255, 200),
    cache = nil, cacheT = 0,
    bulletsMod = nil, bulletsOrig = nil, bulletsWrapped = nil,
    fireRemote = nil, nc = false, ncOld = nil, ncHook = nil,
}
local Mods = { bullets = nil, zr = nil }

local MODULE_PATHS = {
    bullets = { name = "Bullets", paths = { { "ReplicatedStorage", "Shared", "Bullets" }, { "ReplicatedStorage", "Bullets" } } },
    zr = { name = "ZombieRenderer", paths = { { "ReplicatedStorage", "Shared", "ZombieRenderer" }, { "ReplicatedStorage", "ZombieRenderer" } } },
}

local function findModule(key)
    local def = MODULE_PATHS[key]
    for _, path in ipairs(def.paths) do
        local node = game
        for _, seg in ipairs(path) do node = node and node:FindFirstChild(seg) end
        if node and node:IsA("ModuleScript") then return node end
    end
    local ok, list = pcall(game.GetDescendants, game)
    if ok and type(list) == "table" then
        for _, d in ipairs(list) do
            if d:IsA("ModuleScript") and d.Name == def.name then return d end
        end
    end
    return nil
end

local function requireModule(key)
    local ms = findModule(key)
    if not ms then return nil end
    local ident = getthreadidentity and getthreadidentity()
    local ok, res = pcall(require, ms)
    if ident and setthreadidentity then pcall(setthreadidentity, ident) end
    if ok and type(res) == "table" then return res end
    return nil
end

local tbuf = {}
local function fallbackRecords()
    local out = {}
    for _, m in ipairs(getZombies()) do
        local head, torso = getParts(m)
        local hum = m:FindFirstChildOfClass("Humanoid")
        out[#out + 1] = {
            body = { parts = { Head = head or torso, Torso = torso } },
            health = hum and hum.Health, model = m, cfg = { Name = m.Name },
            position = torso and torso.Position,
        }
    end
    return out
end

local function getRecords()
    local zr = Mods.zr
    if zr and type(zr.targets) == "function" then
        table.clear(tbuf)
        local ok, res = pcall(zr.targets, tbuf)
        if ok then return type(res) == "table" and res or tbuf end
    end
    return fallbackRecords()
end

local function isPod(rec)
    local cfg = rec and rec.cfg
    return type(cfg) == "table" and (cfg.Drawer == "MutantPod" or cfg.Name == "MutantPod")
end

local function aimPartOf(rec)
    local parts = rec and rec.body and rec.body.parts
    if type(parts) ~= "table" then return nil end
    local pod = isPod(rec)
    local part = pod and parts.Torso or parts.Head
    if typeof(part) ~= "Instance" or not part:IsA("BasePart") or not part.Parent or not part:IsDescendantOf(Workspace) then
        return nil
    end
    if pod and part.CanQuery ~= true then return nil end
    return part
end

local function zeroDamageBoss(rec)
    local cfg = rec and rec.cfg
    local zr = Mods.zr
    if type(cfg) ~= "table" or (cfg.Boss ~= true and cfg.Drawer == nil) then return false end
    local boss = rec.body and rec.body.boss
    if type(boss) == "table" and boss.shield ~= nil then return true end
    if rec.id == nil or type(zr) ~= "table" then return false end
    if type(zr.weak) == "function" then
        local ok, v = pcall(zr.weak, rec.id, "Head")
        if ok and type(v) == "number" and v <= 0 then return true end
    end
    if type(zr.vulnerability) == "function" then
        local ok, v = pcall(zr.vulnerability, rec.id)
        if ok and type(v) == "number" and v <= 0 then return true end
    end
    return false
end

local function validRecord(rec)
    if type(rec) ~= "table" or rec.thrall == true then return false end
    if type(rec.health) == "number" and rec.health <= 0 then return false end
    local part = aimPartOf(rec)
    if not part then return false end
    if typeof(rec.position) == "Vector3" and (part.Position - rec.position).Magnitude > 40 then return false end
    local torso = rec.body.parts.Torso
    if typeof(torso) == "Instance" and torso:IsA("BasePart") and torso.Parent and (part.Position - torso.Position).Magnitude > 40 then
        return false
    end
    return not zeroDamageBoss(rec)
end

local sRay = RaycastParams.new()
sRay.FilterType = Enum.RaycastFilterType.Exclude
pcall(function()
    if PhysicsService:IsCollisionGroupRegistered("Bullets") then sRay.CollisionGroup = "Bullets" end
end)

local function canSee(origin, part, rec)
    local pod = isPod(rec)
    if not SA.WallCheck and not pod then return true end
    local list = { Workspace.CurrentCamera }
    if player.Character then list[#list + 1] = player.Character end
    local fx = Workspace:FindFirstChild("ZY_Effects")
    if fx then list[#list + 1] = fx end
    sRay.FilterDescendantsInstances = list
    local hit = Workspace:Raycast(origin, part.Position - origin, sRay)
    if not hit then return not pod end
    if pod then
        local zr = Mods.zr
        if type(zr) == "table" and type(zr.identify) == "function" then
            local ok, who = pcall(zr.identify, hit.Instance)
            return ok and who == rec
        end
    end
    local model = rec.model or (rec.body and rec.body.model) or part.Parent
    return hit.Instance == part or (model ~= nil and hit.Instance:IsDescendantOf(model))
end

local function rankOf(rec)
    local cfg = rec and rec.cfg
    if type(cfg) ~= "table" then return 2 end
    if cfg.Boss == true or cfg.Drawer ~= nil then return 0 end
    if cfg.Storm ~= nil or cfg.Leap ~= nil or cfg.Spit ~= nil or cfg.Lance ~= nil or cfg.Burst ~= nil then return 1 end
    return 2
end

local function cursorPos(cam)
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
        or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) then
        local vs = cam.ViewportSize
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    return UserInputService:GetMouseLocation()
end

local function findBest(origin)
    local cam = Workspace.CurrentCamera
    if not cam then return nil end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local myPos = hrp and hrp.Position
    local head = char and char:FindFirstChild("Head")
    origin = origin or (head and head.Position) or cam.CFrame.Position
    local from = myPos or cam.CFrame.Position
    local cur = SA.FOVEnabled and cursorPos(cam) or nil
    local camPos, look = cam.CFrame.Position, cam.CFrame.LookVector
    local thirdPerson = myPos ~= nil and (camPos - myPos).Magnitude > 2

    local best, bestHp, bestDist, bestRank
    for _, rec in ipairs(getRecords()) do
        local part = aimPartOf(rec)
        if part and validRecord(rec) then
            local pos = part.Position
            local ok = true
            local dist = (pos - from).Magnitude
            if cur then
                ok = false
                if not thirdPerson or (pos - myPos):Dot(look) >= 0 then
                    local sp, on = cam:WorldToViewportPoint(pos)
                    if on and sp.Z > 0 then
                        dist = (Vector2.new(sp.X, sp.Y) - cur).Magnitude
                        ok = dist <= SA.FOVRadius
                    end
                end
            end
            if ok then
                local hp = tonumber(rec.health) or math.huge
                local rank = SA.BossPriority and rankOf(rec) or 0
                local better
                if not best then
                    better = true
                elseif SA.BossPriority then
                    better = rank < bestRank or (rank == bestRank and dist < bestDist)
                elseif SA.Mode == "Low Health" then
                    better = hp < bestHp or (hp == bestHp and dist < bestDist)
                else
                    better = dist < bestDist
                end
                if better and canSee(origin, part, rec) then
                    best, bestHp, bestDist, bestRank = rec, hp, dist, rank
                end
            end
        end
    end
    return best
end

local function stillGood(rec, origin)
    if not validRecord(rec) then return false end
    local part = aimPartOf(rec)
    if not part then return false end
    local zr = Mods.zr
    if rec.id ~= nil and type(zr) == "table" and type(zr.find) == "function" then
        local ok, r = pcall(zr.find, rec.id)
        if ok and r ~= rec then return false end
    end
    if origin and (SA.WallCheck or isPod(rec)) then return canSee(origin, part, rec) end
    return true
end

local function pickTarget(origin)
    local now = os.clock()
    if now - SA.cacheT < 0.05 and stillGood(SA.cache, origin) then return SA.cache end
    local ok, rec = pcall(findBest, origin)
    if ok then
        SA.cache, SA.cacheT = rec, now
        return rec
    end
    return nil
end

local function hookBullets(bullets)
    if SA.bulletsMod == bullets or type(bullets.fire) ~= "function" then return end
    local orig = bullets.fire
    local function wrapped(p, ...)
        if SA.Enabled and type(p) == "table" then
            pcall(function()
                local origin = p.origin or p.muzzle
                if typeof(origin) ~= "Vector3" then return end
                local rec = pickTarget(origin)
                local part = rec and aimPartOf(rec)
                if part and part.Parent then
                    local dir = part.Position - origin
                    if dir.Magnitude > 0.01 then
                        p.direction = dir.Unit
                        p.target = nil
                    end
                end
            end)
        end
        return orig(p, ...)
    end
    if pcall(function() bullets.fire = wrapped end) and bullets.fire == wrapped then
        SA.bulletsMod, SA.bulletsOrig, SA.bulletsWrapped = bullets, orig, wrapped
    end
end

local function installNamecall()
    if SA.nc or not SA.fireRemote then return end
    if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(getnamecallmethod) ~= "function" then return end
    local remote = SA.fireRemote
    local old
    local hookFn = newcclosure(function(self, ...)
        if self ~= remote or not SA.Enabled then return old(self, ...) end
        if checkcaller and checkcaller() then return old(self, ...) end
        local method = getnamecallmethod()
        if method == "FireServer" then
            local args = table.pack(...)
            pcall(function()
                local t = args[1]
                if typeof(t) == "table" and typeof(t.o) == "Vector3" and typeof(t.d) == "Vector3" then
                    local rec = pickTarget(t.o)
                    local part = rec and aimPartOf(rec)
                    if part and part.Parent then
                        local dir = part.Position - t.o
                        if dir.Magnitude > 0.01 then
                            local u = dir.Unit
                            t.d = u
                            if typeof(t.e) == "Vector3" then t.e = part.Position end
                            if type(t.p) == "table" then
                                for i = 1, #t.p do t.p[i] = u end
                            end
                        end
                    end
                end
            end)
            if setnamecallmethod then setnamecallmethod(method) end
            return old(self, table.unpack(args, 1, args.n))
        end
        return old(self, ...)
    end)
    local okh, prev = pcall(hookmetamethod, game, "__namecall", hookFn)
    if okh and prev then
        old = prev
        SA.nc, SA.ncOld, SA.ncHook = true, prev, hookFn
    end
end

local function removeNamecall()
    if not SA.nc then return end
    local ok, mt = pcall(getrawmetatable, game)
    if ok and type(mt) == "table" then
        local ok2, cur = pcall(rawget, mt, "__namecall")
        if ok2 and cur == SA.ncHook then pcall(hookmetamethod, game, "__namecall", SA.ncOld) end
    end
    SA.nc = false
end

local function removeBulletsHook()
    if SA.bulletsMod and SA.bulletsWrapped then
        pcall(function()
            if SA.bulletsMod.fire == SA.bulletsWrapped then SA.bulletsMod.fire = SA.bulletsOrig end
        end)
    end
    SA.bulletsMod, SA.bulletsOrig, SA.bulletsWrapped = nil, nil, nil
end

local function ensureHooks()
    if Mods.bullets then hookBullets(Mods.bullets) end
    installNamecall()
end

local function loadModules()
    if not Mods.bullets then
        local b = requireModule("bullets")
        if b and type(b.fire) == "function" then
            Mods.bullets = b
            if SA.Enabled then hookBullets(b) end
        end
    end
    if not Mods.zr then
        local z = requireModule("zr")
        if z and type(z.targets) == "function" then Mods.zr = z end
    end
end

task.spawn(function()
    for _ = 1, 60 do
        if Unloaded then return end
        pcall(loadModules)
        if Mods.bullets and Mods.zr then break end
        task.wait(3)
    end
end)

task.spawn(function()
    local remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
    local fire = remotes and remotes:WaitForChild("Fire", 15)
    if fire and fire:IsA("RemoteEvent") and not Unloaded then
        SA.fireRemote = fire
        if SA.Enabled then installNamecall() end
    end
end)

local function setSilentAim(v)
    SA.Enabled = v and true or false
    SA.cache = nil
    if SA.Enabled then ensureHooks() end
end

local saCircle = D("Circle")
saCircle.Thickness = 1.5
saCircle.NumSides = 64
saCircle.Filled = false
saCircle.Transparency = 0.7
saCircle.Visible = false

local function updateSilentFOV()
    local cam = Workspace.CurrentCamera
    if SA.Enabled and SA.FOVEnabled and SA.ShowFOV and cam then
        saCircle.Position = cursorPos(cam)
        saCircle.Radius = SA.FOVRadius
        saCircle.Color = SA.FOVColor
        saCircle.Visible = true
    else
        saCircle.Visible = false
    end
end

-- ═══ GUN MODS (all restore the game's original values when switched off) ═══
local GM = {
    weapons = nil, controller = nil,
    spreadSaved = {}, pelletSaved = {}, recoilSaved = {}, recoilMulOrig = nil,
    noSpread = false, noRecoil = false,
    rapid = false, rapidConn = nil, rw = nil, rwBefore = nil, rwWritten = nil, rapidBlocked = {},
    autoShoot = false, autoShootConn = nil, autoFiring = false,
    fastReload = false, reloadMul = 0.3, quickOrig = nil, quickWritten = nil,
    autoReload = false, autoReloadConn = nil, mag = nil, reserve = nil, magAt = 0, lastReload = 0, stateConn = nil,
    autoSprint = false, sprintConn = nil, sprintDown = false, nextSprint = 0,
}

local SPREAD_KEYS = { "Hip", "Aim", "Move", "Air", "PerShot", "Max" }
local RECOIL_KEYS = { "Climb", "Side", "Punch", "Kick", "Rise", "Roll", "Shake" }

local function writable(t)
    if type(setreadonly) == "function" then pcall(setreadonly, t, false) end
end

local function getWeaponsCfg()
    if GM.weapons then return GM.weapons end
    pcall(function()
        local shared = ReplicatedStorage:FindFirstChild("Shared") or ReplicatedStorage:WaitForChild("Shared", 5)
        local cfg = shared and (shared:FindFirstChild("Config") or shared:WaitForChild("Config", 5))
        local w = cfg and (cfg:FindFirstChild("Weapons") or cfg:WaitForChild("Weapons", 5))
        if w then
            local t = require(w)
            if type(t) == "table" then GM.weapons = t end
        end
    end)
    return GM.weapons
end

local function discoverController()
    if GM.controller then return GM.controller end
    local function scan(list)
        for _, m in ipairs(list) do
            if m:IsA("ModuleScript") and m.Name == "WeaponController" then
                local ok, t = pcall(require, m)
                if ok and type(t) == "table" and type(t.update) == "function" and type(t.weapon) == "function" and type(t.able) == "function" then
                    return t
                end
            end
        end
    end
    GM.controller = scan(game:GetDescendants())
    if not GM.controller and type(getnilinstances) == "function" then
        local ok, list = pcall(getnilinstances)
        if ok and type(list) == "table" then GM.controller = scan(list) end
    end
    return GM.controller
end

local function netRemote(name)
    local ok, net = pcall(function()
        local s = ReplicatedStorage:FindFirstChild("Shared")
        local n = s and s:FindFirstChild("Net")
        return n and require(n)
    end)
    if ok and type(net) == "table" and type(net.get) == "function" then
        local ok2, r = pcall(net.get, name)
        if ok2 and typeof(r) == "Instance" then return r end
    end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local r = remotes and remotes:FindFirstChild(name)
    if r then return r end
    for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
        if d.Name == name and d:IsA("RemoteEvent") then return d end
    end
    return nil
end

local function applyNoSpread()
    local w = getWeaponsCfg()
    if not w or not GM.noSpread then return end
    for _, def in pairs(w) do
        if type(def) == "table" then
            if type(def.Spread) == "table" and not GM.spreadSaved[def.Spread] then
                local saved = {}
                writable(def.Spread)
                for _, k in ipairs(SPREAD_KEYS) do
                    if type(def.Spread[k]) == "number" then
                        saved[k] = def.Spread[k]
                        pcall(function() def.Spread[k] = 0 end)
                    end
                end
                GM.spreadSaved[def.Spread] = saved
            end
            if type(def.PelletSpread) == "number" and GM.pelletSaved[def] == nil then
                GM.pelletSaved[def] = def.PelletSpread
                writable(def)
                pcall(function() def.PelletSpread = 0 end)
            end
        end
    end
end

local function restoreNoSpread()
    for tbl, saved in pairs(GM.spreadSaved) do
        for k, v in pairs(saved) do pcall(function() tbl[k] = v end) end
    end
    for def, v in pairs(GM.pelletSaved) do pcall(function() def.PelletSpread = v end) end
    table.clear(GM.spreadSaved)
    table.clear(GM.pelletSaved)
end

local function applyNoRecoil()
    if not GM.noRecoil then return end
    if player:GetAttribute("RecoilMul") ~= 0 then pcall(function() player:SetAttribute("RecoilMul", 0) end) end
    local w = getWeaponsCfg()
    if not w or not GM.noRecoil then return end
    for _, def in pairs(w) do
        if type(def) == "table" and type(def.Recoil) == "table" and not GM.recoilSaved[def.Recoil] then
            local saved = {}
            writable(def.Recoil)
            for _, k in ipairs(RECOIL_KEYS) do
                if type(def.Recoil[k]) == "number" then
                    saved[k] = def.Recoil[k]
                    pcall(function() def.Recoil[k] = 0 end)
                end
            end
            GM.recoilSaved[def.Recoil] = saved
        end
    end
end

local function restoreNoRecoil()
    if player:GetAttribute("RecoilMul") == 0 then
        pcall(function() player:SetAttribute("RecoilMul", GM.recoilMulOrig) end)
    end
    GM.recoilMulOrig = nil
    for tbl, saved in pairs(GM.recoilSaved) do
        for k, v in pairs(saved) do pcall(function() tbl[k] = v end) end
    end
    table.clear(GM.recoilSaved)
end

Track(player:GetAttributeChangedSignal("RecoilMul"):Connect(function()
    if Unloaded or not GM.noRecoil then return end
    local v = player:GetAttribute("RecoilMul")
    if v ~= 0 then
        GM.recoilMulOrig = v
        pcall(function() player:SetAttribute("RecoilMul", 0) end)
    end
end))

local function rapidEligible(w)
    if type(w) ~= "table" or w.BoltAction or w.Pump or w.Spin or w.Heat or w.Power or w.ShellTime or w.Break or w.Revolver then
        return false
    end
    if w.Mode == "Auto" or w.Mode == "Semi" then return not (w.Burst or w.BurstDelay) end
    if w.Mode == "Burst" then
        local b, bd = w.Burst, w.BurstDelay
        return type(b) == "number" and b >= 1 and b <= 100 and b == math.floor(b) and type(bd) == "number" and bd >= 0 and bd < math.huge
    end
    return false
end

local function restoreRapid()
    local w, before, written = GM.rw, GM.rwBefore, GM.rwWritten
    GM.rw, GM.rwBefore, GM.rwWritten = nil, nil, nil
    if w and w.RPM == written then pcall(function() w.RPM = before end) end
end

local function rapidStep()
    if Unloaded or not GM.rapid then return end
    local ctl = discoverController()
    local w
    if ctl and type(ctl.weapon) == "function" then
        local ok, res = pcall(ctl.weapon)
        if ok then w = res end
    end
    if ctl and ctl.sheathed == true then w = nil end
    if w and not rapidEligible(w) then w = nil end
    if GM.rw and (GM.rw ~= w or GM.rw.RPM ~= GM.rwWritten) then
        if GM.rw.RPM ~= GM.rwWritten then GM.rapidBlocked[GM.rw] = true end
        restoreRapid()
    end
    if not w or GM.rw or GM.rapidBlocked[w] then return end
    local rpm = w.RPM
    if type(rpm) ~= "number" or rpm ~= rpm or rpm <= 0 or rpm > 10000 then return end
    local new = rpm * 2
    if pcall(function() w.RPM = new end) and w.RPM == new then
        GM.rw, GM.rwBefore, GM.rwWritten = w, rpm, new
    else
        GM.rapidBlocked[w] = true
    end
end

local function setAutoFire(v)
    local ctl = discoverController()
    if ctl and ctl.autoFire ~= v then pcall(function() ctl.autoFire = v end) end
    GM.autoFiring = v
end

local function autoShootStep()
    if Unloaded or not GM.autoShoot or not SA.Enabled then
        if GM.autoFiring then setAutoFire(false) end
        return
    end
    local cam = Workspace.CurrentCamera
    local head = player.Character and player.Character:FindFirstChild("Head")
    local ok, rec = pcall(findBest, head and head.Position or (cam and cam.CFrame.Position))
    local want = false
    if ok and rec then
        local part = aimPartOf(rec)
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if part and hrp and (part.Position - hrp.Position).Magnitude <= 400 then want = true end
    end
    if want ~= GM.autoFiring then setAutoFire(want) end
end

local function applyFastReload()
    if not GM.fastReload then return end
    local cur = player:GetAttribute("QuickReload")
    if cur ~= GM.reloadMul then
        if GM.quickWritten == nil or cur ~= GM.quickWritten then GM.quickOrig = cur end
        GM.quickWritten = GM.reloadMul
        pcall(function() player:SetAttribute("QuickReload", GM.reloadMul) end)
    end
end

local function restoreFastReload()
    if GM.quickWritten ~= nil and player:GetAttribute("QuickReload") == GM.quickWritten then
        pcall(function() player:SetAttribute("QuickReload", GM.quickOrig) end)
    end
    GM.quickOrig, GM.quickWritten = nil, nil
end

Track(player:GetAttributeChangedSignal("QuickReload"):Connect(function()
    if Unloaded or not GM.fastReload then return end
    if player:GetAttribute("QuickReload") ~= GM.quickWritten then applyFastReload() end
end))

local function hookWeaponState()
    if GM.stateConn then return end
    local r = netRemote("WeaponState")
    if not r or not r:IsA("RemoteEvent") then return end
    GM.stateConn = Track(r.OnClientEvent:Connect(function(state)
        if type(state) ~= "table" or type(state.ammo) ~= "table" then return end
        local entry = state.ammo[state.equipped]
        if type(entry) ~= "table" then
            entry = state.ammo[1]
            if type(entry) ~= "table" then
                for _, v in next, state.ammo do
                    if type(v) == "table" then entry = v break end
                end
            end
        end
        if type(entry) == "table" and type(entry.mag) == "number" then
            GM.mag, GM.reserve, GM.magAt = entry.mag, entry.reserve, os.clock()
        end
    end))
end

local function canSendKeyboard()
    local ok = false
    pcall(function() ok = UserInputService.KeyboardEnabled == true and UserInputService.MouseEnabled == true end)
    return ok
end

local function autoReloadStep()
    if Unloaded or not GM.autoReload then return end
    local now = os.clock()
    if GM.mag ~= 0 or now - GM.magAt > 10 then return end
    if type(GM.reserve) == "number" and GM.reserve <= 0 then return end
    if now - GM.lastReload < 2 or not canSendKeyboard() or UserInputService:GetFocusedTextBox() then return end
    GM.lastReload = now
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
        task.delay(0.03, function()
            pcall(function() VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game) end)
        end)
    end)
end

local function sprintKey(down)
    local ok = pcall(function()
        VirtualInputManager:SendKeyEvent(down, Enum.KeyCode.LeftShift, false, game)
    end)
    if ok then GM.sprintDown = down end
end

local function sprintStep()
    if Unloaded or not GM.autoSprint or not canSendKeyboard() then return end
    local now = os.clock()
    if now < GM.nextSprint then return end
    GM.nextSprint = now + 0.5
    sprintKey(true)
end

local function startLoop(key, fn)
    if GM[key] then return end
    GM[key] = Track(RunService.Heartbeat:Connect(function() pcall(fn) end))
end
local function stopLoop(key)
    if GM[key] then pcall(function() GM[key]:Disconnect() end); GM[key] = nil end
end

function GM.setNoSpread(v)
    GM.noSpread = v
    if v then task.spawn(applyNoSpread) else restoreNoSpread() end
end
function GM.setNoRecoil(v)
    if v and not GM.noRecoil then GM.recoilMulOrig = player:GetAttribute("RecoilMul") end
    GM.noRecoil = v
    if v then task.spawn(applyNoRecoil) else restoreNoRecoil() end
end
function GM.setRapid(v)
    GM.rapid = v
    if v then startLoop("rapidConn", rapidStep) else stopLoop("rapidConn"); restoreRapid(); table.clear(GM.rapidBlocked) end
end
function GM.setAutoShoot(v)
    GM.autoShoot = v
    if v then startLoop("autoShootConn", autoShootStep) else stopLoop("autoShootConn"); if GM.autoFiring then setAutoFire(false) end end
end
function GM.setFastReload(v)
    GM.fastReload = v
    if v then applyFastReload() else restoreFastReload() end
end
function GM.setAutoReload(v)
    GM.autoReload = v
    if v then task.spawn(hookWeaponState); startLoop("autoReloadConn", autoReloadStep) else stopLoop("autoReloadConn") end
end
function GM.setAutoSprint(v)
    GM.autoSprint = v
    if v then startLoop("sprintConn", sprintStep) else stopLoop("sprintConn"); if GM.sprintDown then sprintKey(false) end end
end

function GM.restoreAll()
    GM.noSpread, GM.noRecoil, GM.rapid, GM.autoShoot, GM.fastReload, GM.autoReload, GM.autoSprint = false, false, false, false, false, false, false
    pcall(restoreNoSpread)
    pcall(restoreNoRecoil)
    pcall(restoreRapid)
    pcall(restoreFastReload)
    if GM.autoFiring then pcall(setAutoFire, false) end
    if GM.sprintDown then pcall(sprintKey, false) end
end

-- ═══ MOVEMENT ═══
Track(UserInputService.JumpRequest:Connect(function()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and Config.DoubleJump then
        if hum:GetState() == Enum.HumanoidStateType.Freefall then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

local flyConn = nil
local flyBV = nil
local flyBG = nil

local function stopFly()
    if flyBV then flyBV:Destroy() end
    if flyBG then flyBG:Destroy() end
    if flyConn then flyConn:Disconnect() end
    flyBV = nil; flyBG = nil; flyConn = nil
end

local function startFly()
    stopFly()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.new(0, 0, 0)
    flyBV.Parent = hrp

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyBG.P = 1000
    flyBG.D = 50
    flyBG.CFrame = hrp.CFrame
    flyBG.Parent = hrp

    flyConn = RunService.Heartbeat:Connect(function()
        if not Config.Fly or not flyBV or not flyBV.Parent then
            stopFly()
            return
        end
        local moveDir = Vector3.new(0, 0, 0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.E) then moveDir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q) then moveDir -= Vector3.new(0, 1, 0) end

        if moveDir.Magnitude > 0 then
            flyBV.Velocity = moveDir.Unit * Config.FlySpeed
        else
            flyBV.Velocity = Vector3.new(0, 0, 0)
        end
        flyBG.CFrame = Camera.CFrame
    end)
end

-- keep flying after respawn
Track(player.CharacterAdded:Connect(function(char)
    if not Config.Fly then return end
    char:WaitForChild("HumanoidRootPart", 10)
    if Config.Fly and not Unloaded then startFly() end
end))

Track(RunService.Stepped:Connect(function()
    if Config.NoClip then
        local char = player.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
end))

-- ═══ UNLOAD ═══
local function Unload()
    if Unloaded then return end
    Unloaded = true
    H.alive = false
    SA.Enabled = false
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    Connections = {}
    pcall(removeNamecall)
    pcall(removeBulletsHook)
    pcall(GM.restoreAll)
    pcall(function() fovCircle:Remove() end)
    pcall(function() saCircle:Remove() end)
    for i = 1, 4 do pcall(function() crossLines[i]:Remove() end) end
    if hasDrawing then
        for _, e in pairs(activeESP) do removeESP(e) end
    end
    activeESP = {}
    stopFly()
    Config.NoClip = false
    pcall(function() espGui:Destroy() end)
    pcall(function() if Window then Window:Destroy() end end)
    if GENV.ZentynalZDay == H then GENV.ZentynalZDay = nil end
end
H.Unload = Unload

-- ═══ MAIN LOOP ═══
Track(RunService.RenderStepped:Connect(function(dt)
    Camera = Workspace.CurrentCamera
    renderZombieESP()
    updateCrosshair(dt)
    updateSilentFOV()

    if Config.SkinEnabled and Config.SkinRGB then
        applyCharacterSkin()
    end

    if Config.Aim_Enabled then
        fovCircle.Position = Camera.ViewportSize / 2
        fovCircle.Radius = Config.Aim_FOV
        fovCircle.Color = Config.Aim_FovColor
        fovCircle.Visible = Config.Aim_ShowFOV

        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            local target = getClosestZombie()
            if target then
                local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, target.Position)
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, 1 - Config.Aim_Smooth)
            end
        end
    else
        fovCircle.Visible = false
    end

    triggerBotLoop()
end))

-- ═══ ZENTYNAL UI ═══
local function BuildZentynalUI()
    Window = Hub.Create({ Game = "Operation Z-Day" })

    -- every control stores its value in State[key]; Save / Load read and write State
    local CONFIG_FILE = "ZentynalZDay.json"
    local State, Controls = {}, {}
    local loading = false
    local CHECK = {
        Toggle = function(v) return type(v) == "boolean" end,
        Slider = function(v) return tonumber(v) ~= nil end,
        Dropdown = function(v) return type(v) == "string" end,
        ColorPicker = function(v) return typeof(v) == "Color3" end,
    }
    local function add(kind, sec, key, opts, apply)
        State[key] = opts.Default
        opts.Callback = function(v)
            if not CHECK[kind](v) then return end
            if kind == "Slider" then v = tonumber(v) end
            State[key] = v
            if apply then pcall(apply, v) end
        end
        local ctrl = sec[kind](sec, opts)
        if ctrl then Controls[key] = { ctrl = ctrl, apply = apply } end
        return ctrl
    end
    local function toggle(sec, text, key, default, apply, desc)
        return add("Toggle", sec, key, { Text = text, Description = desc, Default = default }, apply)
    end
    local function slider(sec, text, key, min, max, step, default, apply)
        return add("Slider", sec, key, { Text = text, Min = min, Max = max, Increment = step, Default = default,
            Format = (step >= 1) and "%d" or "%s" }, apply)
    end
    local function dropdown(sec, text, key, options, default, apply)
        return add("Dropdown", sec, key, { Text = text, Options = options, Default = default }, apply)
    end
    local function color(sec, text, key, default, apply)
        return add("ColorPicker", sec, key, { Text = text, Default = default }, apply)
    end

    local function saveConfig()
        local ok = pcall(function()
            local data = {}
            for k, v in pairs(State) do
                if typeof(v) == "Color3" then data[k] = { __color = true, r = v.R, g = v.G, b = v.B }
                else data[k] = v end
            end
            writefile(CONFIG_FILE, HttpService:JSONEncode(data))
        end)
        return ok
    end
    local function loadConfig()
        local ok, data = pcall(function()
            if not isfile(CONFIG_FILE) then return nil end
            return HttpService:JSONDecode(readfile(CONFIG_FILE))
        end)
        if not ok or type(data) ~= "table" then return false end
        loading = true
        for k, v in pairs(data) do
            local c = Controls[k]
            if c then
                if type(v) == "table" and v.__color then v = Color3.new(v.r, v.g, v.b) end
                State[k] = v
                pcall(function() c.ctrl:Set(v, true) end)
                if c.apply then pcall(c.apply, v) end
            end
        end
        loading = false
        return true
    end

    Window:AddGroup("Operation Z-Day")
    local CombatTab   = Window:AddTab("Combat", "Combat")
    local GunTab      = Window:AddTab("Gun Mods", "Weapon")
    local VisualsTab  = Window:AddTab("Visuals", "Visuals")
    local MovementTab = Window:AddTab("Movement", "Movement")
    local MiscTab     = Window:AddTab("Crosshair", "Aim")
    local ConfigTab   = Window:AddTab("Config", "Config")

    -- Combat
    local aim = CombatTab:Section("Aimbot", "Left")
    toggle(aim, "Zombie aimbot (hold RMB)", "aim_on", false, function(v) Config.Aim_Enabled = v end)
    slider(aim, "FOV", "aim_fov", 50, 500, 5, 150, function(v) Config.Aim_FOV = v end)
    slider(aim, "Smoothness", "aim_smooth", 0.05, 0.95, 0.01, 0.35, function(v) Config.Aim_Smooth = v end)
    dropdown(aim, "Target part", "aim_part", { "Head", "Torso" }, "Head", function(v) Config.Aim_Part = v end)
    toggle(aim, "Show FOV circle", "aim_fovshow", true, function(v) Config.Aim_ShowFOV = v end)
    color(aim, "FOV circle color", "aim_fovcolor", rgb(255, 75, 75), function(c) Config.Aim_FovColor = c end)

    local trig = CombatTab:Section("Trigger bot", "Left")
    toggle(trig, "Trigger bot", "trigger_on", false, function(v) Config.TriggerBot = v end, "Clicks when a zombie is under your crosshair.")
    slider(trig, "Trigger delay (s)", "trigger_delay", 0.01, 0.5, 0.01, 0.05, function(v) Config.TriggerDelay = v end)

    local sa = CombatTab:Section("Silent aim", "Right")
    toggle(sa, "Silent aim", "sa_on", false, function(v) setSilentAim(v) end, "Redirects your shots to the best zombie target.")
    toggle(sa, "Wall check", "sa_wall", true, function(v) SA.WallCheck = v; SA.cache = nil end)
    dropdown(sa, "Target mode", "sa_mode", { "Nearest", "Low Health" }, "Nearest", function(v) SA.Mode = v; SA.cache = nil end)
    toggle(sa, "Boss / special priority", "sa_boss", false, function(v) SA.BossPriority = v; SA.cache = nil end)
    toggle(sa, "Use FOV", "sa_fov", true, function(v) SA.FOVEnabled = v; SA.cache = nil end)
    toggle(sa, "Show silent FOV circle", "sa_showfov", true, function(v) SA.ShowFOV = v end)
    slider(sa, "Silent FOV radius", "sa_fovr", 10, 500, 5, 120, function(v) SA.FOVRadius = v; SA.cache = nil end)
    color(sa, "Silent FOV color", "sa_fovcolor", rgb(0, 255, 200), function(c) SA.FOVColor = c end)

    -- Gun mods
    local gun = GunTab:Section("Weapon", "Left")
    toggle(gun, "No recoil", "gm_norecoil", false, function(v) GM.setNoRecoil(v) end)
    toggle(gun, "No spread", "gm_nospread", false, function(v) GM.setNoSpread(v) end)
    toggle(gun, "Rapid fire (2x RPM)", "gm_rapid", false, function(v) GM.setRapid(v) end)
    toggle(gun, "Auto shoot", "gm_autoshoot", false, function(v) GM.setAutoShoot(v) end, "Needs silent aim on.")

    local reload = GunTab:Section("Reload and sprint", "Right")
    toggle(reload, "Fast reload (animation)", "gm_fastreload", false, function(v) GM.setFastReload(v) end, "The server still enforces its own reload time.")
    slider(reload, "Reload speed (lower = faster)", "gm_reloadmul", 0.05, 1, 0.05, 0.3, function(v)
        GM.reloadMul = v
        if GM.fastReload then applyFastReload() end
    end)
    toggle(reload, "Auto reload (presses R at 0 ammo)", "gm_autoreload", false, function(v) GM.setAutoReload(v) end, "Needs a keyboard.")
    toggle(reload, "Auto sprint", "gm_autosprint", false, function(v) GM.setAutoSprint(v) end)

    -- Visuals
    local esp = VisualsTab:Section("Zombie ESP", "Left")
    toggle(esp, "Zombie ESP", "zesp_on", false, function(v) Config.ZombieESP = v end)
    toggle(esp, "Boxes", "zesp_box", true, function(v) Config.ZombieESPBoxes = v end)
    toggle(esp, "Names", "zesp_names", true, function(v) Config.ZombieESPNames = v end)
    toggle(esp, "Health bars", "zesp_hp", true, function(v) Config.ZombieESPHealth = v end)
    toggle(esp, "Distances", "zesp_dist", true, function(v) Config.ZombieESPDistance = v end)
    color(esp, "ESP color", "zesp_color", rgb(255, 75, 75), function(c) Config.ZombieESPColor = c end)

    local env = VisualsTab:Section("Environment", "Right")
    slider(env, "Time (0-24)", "env_time", 0, 24, 0.1, 10, function(v) if not loading or v ~= 10 then applyTime(v) end end)
    dropdown(env, "Skybox", "env_sky", { "Default", "Galaxy", "Sunset", "Neon", "Night", "Void" }, "Default", function(v)
        if not loading or v ~= "Default" then applySkybox(v) end
    end)
    slider(env, "Atmosphere density", "env_density", 0, 1, 0.005, 0.455, function(v) applyAtmosphere(v, Config.AtmosphereColor) end)
    color(env, "Atmosphere color", "env_color", rgb(198, 208, 224), function(c) applyAtmosphere(Config.AtmosphereDensity, c) end)

    local skin = VisualsTab:Section("Character skin", "Left")
    toggle(skin, "RGB skin", "skin_rgb", false, function(v) toggleRGB(v) end)
    color(skin, "Skin color", "skin_color", rgb(255, 0, 0), function(c)
        if loading then Config.SkinColor = c return end
        changeSkinManually(Config.SkinMaterial, c)
    end)
    skin:Button({ Text = "Apply neon", Callback = function() changeSkinManually(Enum.Material.Neon, Config.SkinColor) end })
    skin:Button({ Text = "Apply glass", Callback = function() changeSkinManually(Enum.Material.Glass, rgb(255, 255, 255)) end })
    skin:Button({ Text = "Reset skin", Callback = function()
        Config.SkinEnabled = false
        Config.SkinRGB = false
        State.skin_rgb = false
        pcall(function() Controls.skin_rgb.ctrl:Set(false, true) end)
        local char = player.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.Material = Enum.Material.Plastic
                    part.Color = rgb(163, 162, 165)
                end
            end
        end
    end })

    -- Movement
    local move = MovementTab:Section("Movement", "Left")
    toggle(move, "Double jump", "dbl_jump", false, function(v) Config.DoubleJump = v end)
    toggle(move, "Fly (WASD + QE)", "fly_on", false, function(v)
        Config.Fly = v
        if v then startFly() else stopFly() end
    end)
    slider(move, "Fly speed", "fly_speed", 10, 200, 1, 50, function(v) Config.FlySpeed = v end)
    toggle(move, "Noclip", "noclip_on", false, function(v) Config.NoClip = v end, "Risky: may get you flagged.")

    -- Crosshair
    local cross = MiscTab:Section("Custom crosshair", "Left")
    toggle(cross, "Crosshair", "cross_on", false, function(v) Config.Crosshair_Enabled = v end)
    color(cross, "Crosshair color", "cross_color", rgb(0, 255, 200), function(c) Config.Crosshair_Color = c end)
    slider(cross, "Gap size", "cross_gap", 0, 50, 1, 10, function(v) Config.Crosshair_Gap = v end)
    slider(cross, "Width", "cross_width", 1, 10, 1, 2, function(v) Config.Crosshair_Width = v end)
    slider(cross, "Length", "cross_len", 1, 50, 1, 8, function(v) Config.Crosshair_Length = v end)
    toggle(cross, "Spin", "cross_spin", false, function(v) Config.Crosshair_Spin = v end)
    slider(cross, "Spin speed", "cross_spin_spd", 10, 360, 5, 90, function(v) Config.Crosshair_SpinSpeed = v end)

    -- Config
    local cfg = ConfigTab:Section("Config", "Left")
    cfg:Button({ Text = "Save config", Callback = function()
        if saveConfig() then Notify("Config", "Saved to " .. CONFIG_FILE, "success")
        else Notify("Config", "Could not save (no writefile).", "warn") end
    end })
    cfg:Button({ Text = "Load config", Callback = function()
        if loadConfig() then Notify("Config", "Loaded " .. CONFIG_FILE, "success")
        else Notify("Config", "No saved config in " .. CONFIG_FILE, "warn") end
    end })
    cfg:Button({ Text = "Delete saved config", Callback = function()
        local ok = pcall(function() delfile(CONFIG_FILE) end)
        Notify("Config", ok and ("Deleted " .. CONFIG_FILE) or "Could not delete (no file, or no delfile).", ok and "success" or "warn")
    end })
    cfg:Label("Your saved config loads automatically on execute.")

    -- Settings tab (always last): theme, profile and Discord from the hub, plus script tools
    local SettingsTab = Hub.AddSettings(Window)
    if SettingsTab then
        local Script = SettingsTab:Section("Script", "Left")
        Script:Button({ Text = "Copy game ID", Callback = function()
            local fn = setclipboard or toclipboard
            if fn then pcall(fn, tostring(game.PlaceId)) Notify("Copied", "Game ID: " .. tostring(game.PlaceId), "success")
            else Notify("Game ID", tostring(game.PlaceId)) end
        end })
        Script:Button({ Text = "Rejoin server", Callback = function()
            pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
        end })
        Script:Button({ Text = "Unload script", Callback = function()
            Unload()
            print("[Zentynal] Unloaded.")
        end })
    end

    loadConfig()
    Notify("Zentynal", "Operation Z-Day loaded - RightShift = menu", "success")
end
BuildZentynalUI()
