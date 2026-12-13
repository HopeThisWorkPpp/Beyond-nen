-- Zentynal | Urban Reload
-- Combat: aimbot (hold right mouse), wall check, FOV circle.
-- Visuals: player ESP (name, box, filled box, health bar/text, distance, view angle, weapon), chams, car ESP.
-- Misc: FOV changer, spin character, rainbow car, shift boost, saturation.
-- Ported from MunkeHub (AirFlow UI) to the Zentynal UI. Everything reverses on Unload.

local PlaceIds = { [84448037861644] = true }

local GENV = (type(getgenv) == "function" and getgenv()) or _G

if not PlaceIds[game.PlaceId] then
    if GENV.ZentynalUrbanReload and GENV.ZentynalUrbanReload.Unload then pcall(GENV.ZentynalUrbanReload.Unload) end
    warn(("[Zentynal] Wrong game. This script only runs in Urban Reload (current PlaceId: %d)."):format(game.PlaceId))
    return
end

if GENV.ZentynalUrbanReload and GENV.ZentynalUrbanReload.Unload then pcall(GENV.ZentynalUrbanReload.Unload) end
local H = { conns = {}, alive = true }
GENV.ZentynalUrbanReload = H
local function track(c) table.insert(H.conns, c) return c end

-- ═══ SERVICES ═══
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local CoreGui          = game:GetService("CoreGui")
local HttpService      = game:GetService("HttpService")
while not Players.LocalPlayer do task.wait() end
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ═══ ZENTYNAL HUB ═══
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local okHub, Hub = pcall(function()
    return GENV.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()
end)
if not okHub or type(Hub) ~= "table" then
    error("[Zentynal] Failed to load the hub: " .. tostring(Hub))
end

-- ═══ SETTINGS (sliders are saved; toggles always start off) ═══
local S = {
    AimSmooth = 0.35, AimFOV = 220,
    ESPFont = 13, ESPMaxDist = 0, FillTrans = 0.5, HealthSize = 3, ViewSize = 10,
    ChamsFillTrans = 0, ChamsOutTrans = 0,
    CarFillTrans = 0.75, CarOutTrans = 0,
    FOVValue = 120, SpinSpeed = 720, BoostMult = 2, SatValue = 1.8,
}
local CFG = "ZentynalUrbanReload.json"
pcall(function()
    local t = HttpService:JSONDecode(readfile(CFG))
    for k, v in pairs(t) do if S[k] ~= nil and type(S[k]) == type(v) then S[k] = v end end
end)
local function save() pcall(function() writefile(CFG, HttpService:JSONEncode(S)) end) end

-- Feature config
local v1 = {
    Aimbot = { Enabled = false, WallCheck = false, ShowFOV = false, Smoothness = S.AimSmooth, FOV = S.AimFOV },
    CarESP = {
        Enabled             = false,
        TargetNames         = { "CheapCar", "Challenger", "Cayen", "208" },
        FillColor           = Color3.fromRGB(255, 255, 255),
        FillTransparency    = S.CarFillTrans,
        OutlineColor        = Color3.fromRGB(255, 255, 255),
        OutlineTransparency = S.CarOutTrans,
    },
    Misc = {
        FOVChanger    = { Enabled = false, FOV = S.FOVValue },
        SpinCharacter = { Enabled = false, Speed = S.SpinSpeed },
        RainbowCar    = { Enabled = false },
        ShiftBoost    = { Enabled = false, Multiplier = S.BoostMult },
        Saturation    = { Enabled = false, Value = S.SatValue },
    },
}

-- ═══ PLAYER ESP (Drawing based) ═══
local Drawingnew    = Drawing.new
local Color3fromRGB = Color3.fromRGB
local Vector3new    = Vector3.new
local Vector2new    = Vector2.new
local mathfloor     = math.floor
local WHITE         = Color3fromRGB(255, 255, 255)

local esp = {
    players   = {},
    enabled   = false,
    teamcheck = false,
    fontsize  = S.ESPFont,
    font      = 2,
    maxdist   = S.ESPMaxDist,
    settings = {
        name       = { enabled = true, outline = true, displaynames = true, color = WHITE },
        box        = { enabled = true, outline = true, color = WHITE },
        filledbox  = { enabled = true, outline = true, transparency = S.FillTrans, color = WHITE },
        healthbar  = { enabled = true, size = S.HealthSize, outline = true },
        healthtext = { enabled = true, outline = true, color = WHITE },
        distance   = { enabled = true, outline = true, color = WHITE },
        viewangle  = { enabled = true, size = S.ViewSize, color = WHITE },
        weapon     = { enabled = true, outline = true, color = WHITE },
    },
    settings_chams = {
        enabled = false, teamcheck = false, outline = false,
        fill_color = WHITE, outline_color = Color3fromRGB(0, 0, 0),
        fill_transparency = S.ChamsFillTrans, outline_transparency = S.ChamsOutTrans,
        autocolor = false,
        visible_Color = Color3fromRGB(0, 255, 0), invisible_Color = Color3fromRGB(255, 0, 0),
    },
}
local DRAW_KEYS = { "name", "boxOutline", "box", "filledbox", "healthBarOutline", "healthBar", "healthText", "distance", "viewAngle", "weapon" }

local function newDrawing(t, props)
    local d = Drawingnew(t)
    for k, v in next, props or {} do d[k] = v end
    return d
end

local function chamParent()
    return (type(gethui) == "function" and gethui()) or CoreGui
end

local function isEnemy(p)
    return not (LocalPlayer.Team and p.Team and LocalPlayer.Team == p.Team)
end

local function headVisible(v)
    local ray = Ray.new(Camera.CFrame.p, (v.Position - Camera.CFrame.p).Unit * 300)
    local part = workspace:FindPartOnRayWithIgnoreList(ray, { LocalPlayer.Character, Camera }, false, true)
    if part then
        local hum = part.Parent:FindFirstChildOfClass("Humanoid")
            or (part.Parent.Parent and part.Parent.Parent:FindFirstChildOfClass("Humanoid"))
        if hum and v and hum.Parent == v.Parent then
            local _, visible = Camera:WorldToScreenPoint(v.Position)
            return visible
        end
    end
    return false
end

local function removeBucket(bucket)
    for _, obj in pairs(bucket) do
        pcall(function()
            if typeof(obj) == "Instance" then obj:Destroy() else obj:Remove() end
        end)
    end
end

local function newPlayer(p)
    if p == LocalPlayer or esp.players[p] then return end
    local text = { Color = WHITE, Outline = true, Center = true, Size = 13, Font = 2, Visible = false }
    local cham = Instance.new("Highlight")
    cham.Enabled = false
    cham.FillColor = esp.settings_chams.fill_color
    cham.OutlineColor = esp.settings_chams.outline_color
    cham.Parent = chamParent()
    esp.players[p] = {
        name             = newDrawing("Text", text),
        filledbox        = newDrawing("Square", { Color = WHITE, Thickness = 1, Filled = true, Visible = false }),
        boxOutline       = newDrawing("Square", { Color = Color3fromRGB(0, 0, 0), Thickness = 3, Visible = false }),
        box              = newDrawing("Square", { Color = WHITE, Thickness = 1, Visible = false }),
        healthBarOutline = newDrawing("Line", { Color = Color3fromRGB(0, 0, 0), Thickness = 3, Visible = false }),
        healthBar        = newDrawing("Line", { Color = WHITE, Thickness = 1, Visible = false }),
        healthText       = newDrawing("Text", text),
        distance         = newDrawing("Text", text),
        viewAngle        = newDrawing("Line", { Color = WHITE, Thickness = 1, Visible = false }),
        weapon           = newDrawing("Text", text),
        cham             = cham,
    }
end

for _, p in ipairs(Players:GetPlayers()) do newPlayer(p) end
track(Players.PlayerAdded:Connect(newPlayer))
track(Players.PlayerRemoving:Connect(function(p)
    local bucket = esp.players[p]
    if not bucket then return end
    removeBucket(bucket)
    esp.players[p] = nil
end))

local function hideAll(v)
    for _, key in ipairs(DRAW_KEYS) do v[key].Visible = false end
end

track(RunService.RenderStepped:Connect(function()
    if not H.alive then return end
    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    for p, v in pairs(esp.players) do
        local char = p.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        local hrp  = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        local valid = char and hum and hrp and head and hum.Health > 0
            and (esp.maxdist == 0 or (myHrp and (hrp.Position - myHrp.Position).Magnitude < esp.maxdist))

        if not valid then
            hideAll(v)
            v.cham.Enabled = false
        else
            local vec, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            local size = (Camera:WorldToViewportPoint(hrp.Position - Vector3new(0, 3, 0)).Y
                        - Camera:WorldToViewportPoint(hrp.Position + Vector3new(0, 2.6, 0)).Y) / 2
            local boxSize = Vector2new(mathfloor(size * 1.5), mathfloor(size * 1.9))
            local boxPos  = Vector2new(mathfloor(vec.X - size * 1.5 / 2), mathfloor(vec.Y - size * 1.6 / 2))
            local bottom  = boxSize.Y + boxPos.Y + 1
            local sc = esp.settings_chams

            -- chams
            if onScreen and sc.enabled and (not sc.teamcheck or isEnemy(p)) then
                local autoCol = sc.autocolor and (headVisible(head) and sc.visible_Color or sc.invisible_Color)
                v.cham.Adornee             = char
                v.cham.Enabled             = true
                v.cham.OutlineTransparency = sc.outline and sc.outline_transparency or 1
                v.cham.OutlineColor        = autoCol or sc.outline_color
                v.cham.FillColor           = autoCol or sc.fill_color
                v.cham.FillTransparency    = sc.fill_transparency
            else
                v.cham.Enabled = false
            end

            if onScreen and esp.enabled and (not esp.teamcheck or isEnemy(p)) then
                local st = esp.settings

                v.name.Visible = st.name.enabled
                if v.name.Visible then
                    v.name.Position = Vector2new(boxSize.X / 2 + boxPos.X, boxPos.Y - 16)
                    v.name.Outline  = st.name.outline
                    v.name.Color    = st.name.color
                    v.name.Font     = esp.font
                    v.name.Size     = esp.fontsize
                    v.name.Text     = st.name.displaynames and p.DisplayName or p.Name
                end

                v.distance.Visible = st.distance.enabled and myHrp ~= nil
                if v.distance.Visible then
                    v.distance.Position = Vector2new(boxSize.X / 2 + boxPos.X, bottom)
                    v.distance.Outline  = st.distance.outline
                    v.distance.Text     = "[" .. mathfloor((hrp.Position - myHrp.Position).Magnitude) .. "m]"
                    v.distance.Color    = st.distance.color
                    v.distance.Font     = esp.font
                    v.distance.Size     = esp.fontsize
                    bottom = bottom + 15
                end

                v.filledbox.Visible = st.filledbox.enabled
                if v.filledbox.Visible then
                    v.filledbox.Size         = boxSize + Vector2new(-2, -2)
                    v.filledbox.Position     = boxPos + Vector2new(1, 1)
                    v.filledbox.Color        = st.filledbox.color
                    v.filledbox.Transparency = st.filledbox.transparency
                end

                v.box.Visible        = st.box.enabled
                v.boxOutline.Visible = st.box.enabled and st.box.outline
                if v.box.Visible then
                    v.box.Size = boxSize;        v.box.Position = boxPos
                    v.box.Color = st.box.color
                    v.boxOutline.Size = boxSize; v.boxOutline.Position = boxPos
                end

                v.healthBar.Visible        = st.healthbar.enabled
                v.healthBarOutline.Visible = st.healthbar.enabled and st.healthbar.outline
                if v.healthBar.Visible then
                    local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    v.healthBar.From = Vector2new(boxPos.X - 5, boxPos.Y + boxSize.Y)
                    v.healthBar.To   = Vector2new(v.healthBar.From.X, v.healthBar.From.Y - hp * boxSize.Y)
                    v.healthBar.Color     = Color3fromRGB(255 - 255 * hp, 255 * hp, 0)
                    v.healthBar.Thickness = st.healthbar.size
                    v.healthBarOutline.From = Vector2new(v.healthBar.From.X, boxPos.Y + boxSize.Y + 1)
                    v.healthBarOutline.To   = Vector2new(v.healthBar.From.X, (v.healthBar.From.Y - boxSize.Y) - 1)
                    v.healthBarOutline.Thickness = st.healthbar.size + 2
                end

                v.healthText.Visible = st.healthtext.enabled
                if v.healthText.Visible then
                    v.healthText.Text     = tostring(mathfloor((hum.Health / math.max(hum.MaxHealth, 1)) * 100 + 0.5))
                    v.healthText.Position = Vector2new(boxPos.X - 20, boxPos.Y + 1)
                    v.healthText.Color    = st.healthtext.color
                    v.healthText.Outline  = st.healthtext.outline
                    v.healthText.Font     = esp.font
                    v.healthText.Size     = esp.fontsize
                end

                v.viewAngle.Visible = st.viewangle.enabled
                if v.viewAngle.Visible then
                    local headScreen = Camera:WorldToViewportPoint(head.CFrame.p)
                    local tipScreen  = Camera:WorldToViewportPoint((head.CFrame + head.CFrame.lookVector * st.viewangle.size).p)
                    v.viewAngle.From  = Vector2new(headScreen.X, headScreen.Y)
                    v.viewAngle.To    = Vector2new(tipScreen.X, tipScreen.Y)
                    v.viewAngle.Color = st.viewangle.color
                end

                v.weapon.Visible = st.weapon.enabled
                if v.weapon.Visible then
                    local tool = char:FindFirstChildOfClass("Tool")
                    v.weapon.Text     = tool and tool.Name or "Hands"
                    v.weapon.Position = Vector2new(boxSize.X + boxPos.X + v.weapon.TextBounds.X / 2 + 3, boxPos.Y - 3)
                    v.weapon.Outline  = st.weapon.outline
                    v.weapon.Color    = st.weapon.color
                    v.weapon.Font     = esp.font
                    v.weapon.Size     = esp.fontsize
                end
            else
                hideAll(v)
            end
        end
    end
end))

-- ═══ AIMBOT ═══
local aimHeld, aimLocked, lerpPos, savedCamType = false, false, nil, nil
local shiftHeld = false

local function canTarget(p)
    if p == LocalPlayer then return false end
    if p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team then return false end
    return true
end
local function isAlive(p)
    local c = p.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0 and c:FindFirstChild("Head") ~= nil
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function hasLOS(p)
    local c = p.Character; if not c then return false end
    local head = c:FindFirstChild("Head"); if not head then return false end
    rayParams.FilterDescendantsInstances = { LocalPlayer.Character }
    local origin = Camera.CFrame.Position
    local hit = workspace:Raycast(origin, head.Position - origin, rayParams)
    return hit == nil or hit.Instance:IsDescendantOf(c)
end

local visCache = {}
local function isVisible(p)
    local now = tick()
    local e = visCache[p]
    if e and now - e.t < 0.1 then return e.v end
    local v = hasLOS(p)
    visCache[p] = { v = v, t = now }
    return v
end
track(Players.PlayerRemoving:Connect(function(p) visCache[p] = nil end))

local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1.5; fovCircle.NumSides = 64
fovCircle.Filled = false;  fovCircle.Transparency = 0.55
fovCircle.Color = WHITE;   fovCircle.Visible = false

local function findTarget()
    local center = Camera.ViewportSize / 2
    local best, bestDist = nil, v1.Aimbot.FOV
    for _, p in ipairs(Players:GetPlayers()) do
        if canTarget(p) and isAlive(p) and (not v1.Aimbot.WallCheck or isVisible(p)) then
            local vec, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
            if onScreen and vec.Z > 0 then
                local d = (Vector2new(vec.X, vec.Y) - center).Magnitude
                if d < bestDist then best, bestDist = p, d end
            end
        end
    end
    return best
end

local function releaseCamera()
    if aimLocked then
        aimLocked = false; lerpPos = nil
        Camera.CameraType = savedCamType or Enum.CameraType.Custom
        savedCamType = nil
    end
end

local AIM_BIND = "ZentynalURAim"
RunService:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Camera.Value + 1, function(dt)
    if not (H.alive and v1.Aimbot.Enabled and aimHeld) then releaseCamera(); return end
    local t = findTarget()
    if not t then releaseCamera(); return end
    if not aimLocked then savedCamType = Camera.CameraType; aimLocked = true end
    if Camera.CameraType ~= Enum.CameraType.Scriptable then
        Camera.CameraType = Enum.CameraType.Scriptable
    end
    local pos = t.Character.Head.Position
    if not lerpPos or (lerpPos - pos).Magnitude > 30 then
        lerpPos = pos
    else
        lerpPos = lerpPos:Lerp(pos, math.clamp(v1.Aimbot.Smoothness * dt * 60, 0.02, 1))
    end
    Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, lerpPos)
end)

-- ═══ CAMERA / CHARACTER / SATURATION ═══
local savedFOV, fovSaved = nil, false
local spinActive, spinYaw = false, 0
local saturation = Lighting:FindFirstChild("ZentynalURSaturation") or Instance.new("ColorCorrectionEffect")
saturation.Name = "ZentynalURSaturation"
saturation.Enabled = false
saturation.Parent = Lighting

local function stopSpin()
    if not spinActive then return end
    spinActive = false
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.AutoRotate = true end
    spinYaw = 0
end

track(RunService.RenderStepped:Connect(function(dt)
    if not H.alive then return end
    if v1.Misc.FOVChanger.Enabled then
        if not fovSaved then savedFOV = Camera.FieldOfView; fovSaved = true end
        if Camera.FieldOfView ~= v1.Misc.FOVChanger.FOV then
            Camera.FieldOfView = v1.Misc.FOVChanger.FOV
        end
    elseif fovSaved then
        Camera.FieldOfView = savedFOV; fovSaved = false
    end

    local char = LocalPlayer.Character
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if v1.Misc.SpinCharacter.Enabled and hum and hrp then
        if not spinActive then
            spinActive = true; hum.AutoRotate = false
            local _, y = hrp.CFrame:ToEulerAnglesYXZ(); spinYaw = y
        end
        spinYaw = spinYaw + math.rad(v1.Misc.SpinCharacter.Speed) * dt
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, spinYaw, 0)
    elseif spinActive then
        stopSpin()
    end

    saturation.Enabled    = v1.Misc.Saturation.Enabled
    saturation.Saturation = v1.Misc.Saturation.Value

    if v1.Aimbot.ShowFOV and v1.Aimbot.Enabled then
        fovCircle.Position = Camera.ViewportSize / 2
        fovCircle.Radius   = v1.Aimbot.FOV
        fovCircle.Visible  = true
    else
        fovCircle.Visible = false
    end
end))

-- ═══ INPUT (hold RMB = aim, hold Shift = boost) ═══
local function isShift(k) return k == Enum.KeyCode.LeftShift or k == Enum.KeyCode.RightShift end
track(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then aimHeld = true end
    if isShift(input.KeyCode) and v1.Misc.ShiftBoost.Enabled then shiftHeld = true end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then aimHeld = false end
    if isShift(input.KeyCode) then shiftHeld = false end
end))

-- ═══ CAR ESP ═══
local carLabels = {}
local function isTargetCar(model)
    for _, n in ipairs(v1.CarESP.TargetNames) do if model.Name == n then return true end end
    return false
end
local function getCar()
    local c = LocalPlayer.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not h or not h.SeatPart then return nil end
    local node = h.SeatPart
    while node and node ~= workspace do
        if node:IsA("Model") and isTargetCar(node) then return node end
        node = node.Parent
    end
end

local function dropCar(m)
    local d = carLabels[m]
    if not d then return end
    pcall(function() d.hl:Destroy() end)
    pcall(function() d.label:Remove() end)
    carLabels[m] = nil
end
local function clearCars() for m in pairs(carLabels) do dropCar(m) end end

local function attachCar(model)
    if carLabels[model] or not H.alive then return end
    local hl = Instance.new("Highlight")
    hl.FillColor           = v1.CarESP.FillColor
    hl.OutlineColor        = v1.CarESP.OutlineColor
    hl.FillTransparency    = v1.CarESP.FillTransparency
    hl.OutlineTransparency = v1.CarESP.OutlineTransparency
    hl.DepthMode           = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee             = model
    hl.Parent              = chamParent()
    local txt = Drawing.new("Text")
    txt.Size = 13; txt.Center = true; txt.Outline = true
    txt.Color = v1.CarESP.OutlineColor
    txt.OutlineColor = Color3fromRGB(0, 0, 0)
    txt.Font = 2; txt.Visible = false
    carLabels[model] = { hl = hl, label = txt }
end

local function scanCars()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("Model") or obj:IsA("BasePart")) and isTargetCar(obj) then attachCar(obj) end
    end
end

local function refreshCars()
    if not v1.CarESP.Enabled then
        if next(carLabels) then clearCars() end
        return
    end
    for m, d in pairs(carLabels) do
        if not m.Parent then
            dropCar(m)
        else
            d.hl.FillColor           = v1.CarESP.FillColor
            d.hl.OutlineColor        = v1.CarESP.OutlineColor
            d.hl.FillTransparency    = v1.CarESP.FillTransparency
            d.hl.OutlineTransparency = v1.CarESP.OutlineTransparency
            d.label.Color            = v1.CarESP.OutlineColor
            local p = m:IsA("Model") and m:GetBoundingBox().Position or m.Position
            local vec, on = Camera:WorldToViewportPoint(p + Vector3new(0, 3, 0))
            if on then
                d.label.Position = Vector2new(vec.X, vec.Y); d.label.Text = m.Name; d.label.Visible = true
            else
                d.label.Visible = false
            end
        end
    end
end
track(workspace.DescendantAdded:Connect(function(d)
    if v1.CarESP.Enabled and (d:IsA("Model") or d:IsA("BasePart")) and isTargetCar(d) then
        task.wait(0.05); attachCar(d)
    end
end))
track(workspace.DescendantRemoving:Connect(function(d)
    if carLabels[d] then dropCar(d) end
end))

-- ═══ RAINBOW CAR / SHIFT BOOST ═══
local rainbowConn, rainbowParts, rainbowOrig, rainbowTarget = nil, {}, {}, nil
local function stopRainbow()
    if rainbowConn then rainbowConn:Disconnect(); rainbowConn = nil end
    for i, p in ipairs(rainbowParts or {}) do
        if p.Parent and rainbowOrig[i] then p.Color = rainbowOrig[i] end
    end
    rainbowParts, rainbowOrig, rainbowTarget = {}, {}, nil
end
local function startRainbow(model)
    rainbowParts, rainbowOrig, rainbowTarget = {}, {}, model
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then table.insert(rainbowParts, p); table.insert(rainbowOrig, p.Color) end
    end
    rainbowConn = RunService.RenderStepped:Connect(function()
        if not rainbowTarget or not rainbowTarget.Parent then stopRainbow(); return end
        local h = os.clock() * 0.5 % 1
        for _, p in ipairs(rainbowParts) do
            if p.Parent then p.Color = Color3.fromHSV(h, 1, 1) end
        end
    end)
end

local speedSeats, primaryPart, boostCar, boosted = {}, nil, nil, false
local function clearSpeed()
    for _, s in ipairs(speedSeats or {}) do
        if s.seat and s.seat.Parent then
            s.seat.MaxSpeed = s.max
            s.seat.Torque   = s.torque
        end
    end
    speedSeats, primaryPart, boostCar, boosted = {}, nil, nil, false
end
local function boostSpeed(on)
    for _, s in ipairs(speedSeats or {}) do
        if s.seat and s.seat.Parent then
            s.seat.MaxSpeed = on and s.max * v1.Misc.ShiftBoost.Multiplier or s.max
            s.seat.Torque   = on and s.torque * v1.Misc.ShiftBoost.Multiplier or s.torque
        end
    end
end

track(RunService.RenderStepped:Connect(function(dt)
    if not H.alive then return end
    if v1.Misc.RainbowCar.Enabled then
        local car = getCar()
        if car then
            if rainbowTarget ~= car then stopRainbow(); startRainbow(car) end
        elseif rainbowConn then stopRainbow() end
    elseif rainbowConn then stopRainbow() end

    if v1.Misc.ShiftBoost.Enabled then
        local car = getCar()
        if car and boostCar ~= car then
            clearSpeed()
            boostCar = car
            primaryPart = car.PrimaryPart or car:FindFirstChildWhichIsA("BasePart", true)
            for _, d in ipairs(car:GetDescendants()) do
                if d:IsA("VehicleSeat") then
                    table.insert(speedSeats, { seat = d, max = d.MaxSpeed, torque = d.Torque })
                end
            end
        elseif not car and boostCar then
            clearSpeed()
        end
        if primaryPart and shiftHeld then
            if not boosted then boosted = true; boostSpeed(true) end
            local v = primaryPart.AssemblyLinearVelocity
            local flat = Vector3new(v.X, 0, v.Z)
            local target = flat.Magnitude * v1.Misc.ShiftBoost.Multiplier
            if flat.Magnitude < target then
                local dir = flat.Magnitude > 0.5 and flat.Unit or primaryPart.CFrame.LookVector
                local add = (target - flat.Magnitude) * math.min(dt * 4, 1)
                primaryPart.AssemblyLinearVelocity = v + dir * add
            end
        elseif boosted then
            boosted = false; boostSpeed(false)
        end
    elseif boostCar then
        clearSpeed()
    end

    refreshCars()
end))

-- ═══ WINDOW ═══
local Window = Hub.Create({ Game = "Urban Reload" })

local function notify(title, text)
    pcall(function() Window:Notify({ Title = title, Content = text, Duration = 5 }) end)
end

-- ═══ UI HELPERS ═══
local function toggle(sec, name, default, desc, cb)
    sec:Toggle({
        Text = name, Default = default, Description = desc,
        Callback = function(v)
            if type(v) ~= "boolean" then return end
            pcall(cb, v)
        end,
    })
end
local function slider(sec, name, key, min, max, step, cb)
    sec:Slider({
        Text = name, Min = min, Max = max, Default = S[key], Increment = step,
        Format = (step >= 1) and "%d" or "%s",
        Callback = function(v)
            v = tonumber(v)
            if not v then return end
            S[key] = v save()
            pcall(cb, v)
        end,
    })
end
local function color(sec, name, default, cb)
    sec:ColorPicker({
        Text = name, Default = default,
        Callback = function(c) if typeof(c) == "Color3" then pcall(cb, c) end end,
    })
end

-- ═══ TABS ═══
Window:AddGroup("Urban Reload")
local CombatTab = Window:AddTab("Combat",  "Combat")
local VisTab    = Window:AddTab("Visuals", "Visuals")
local MiscTab   = Window:AddTab("Misc",    "Misc")

-- Combat
local Aim = CombatTab:Section("Aimbot", "Left")
toggle(Aim, "Aimbot", false, "Hold right mouse to lock onto the nearest head.", function(v) v1.Aimbot.Enabled = v end)
toggle(Aim, "Wall check", false, "Only targets players you can see.", function(v) v1.Aimbot.WallCheck = v end)
toggle(Aim, "Show FOV circle", false, nil, function(v) v1.Aimbot.ShowFOV = v end)
local AimTune = CombatTab:Section("Tuning", "Right")
slider(AimTune, "Smoothness", "AimSmooth", 0.02, 1, 0.01, function(v) v1.Aimbot.Smoothness = v end)
slider(AimTune, "FOV (px)", "AimFOV", 50, 500, 1, function(v) v1.Aimbot.FOV = v end)

-- Visuals: master
local Master = VisTab:Section("Player ESP", "Left")
toggle(Master, "Player ESP", false, "Boxes, names, health and more.", function(v) esp.enabled = v end)
toggle(Master, "Team check", false, "Hides teammates.", function(v) esp.teamcheck = v end)
slider(Master, "Font size", "ESPFont", 8, 24, 1, function(v) esp.fontsize = mathfloor(v) end)
slider(Master, "Max distance (0 = no limit)", "ESPMaxDist", 0, 2000, 10, function(v) esp.maxdist = mathfloor(v) end)

-- Visuals: labels
local Labels = VisTab:Section("Labels", "Right")
toggle(Labels, "Names", true, nil, function(v) esp.settings.name.enabled = v end)
toggle(Labels, "Use display names", true, nil, function(v) esp.settings.name.displaynames = v end)
toggle(Labels, "Name outline", true, nil, function(v) esp.settings.name.outline = v end)
color(Labels, "Name color", WHITE, function(c) esp.settings.name.color = c end)
toggle(Labels, "Distance", true, nil, function(v) esp.settings.distance.enabled = v end)
color(Labels, "Distance color", WHITE, function(c) esp.settings.distance.color = c end)
toggle(Labels, "Weapon", true, nil, function(v) esp.settings.weapon.enabled = v end)
color(Labels, "Weapon color", WHITE, function(c) esp.settings.weapon.color = c end)

-- Visuals: box and health
local BoxSec = VisTab:Section("Box & health", "Left")
toggle(BoxSec, "Box", true, nil, function(v) esp.settings.box.enabled = v end)
toggle(BoxSec, "Box outline", true, nil, function(v) esp.settings.box.outline = v end)
color(BoxSec, "Box color", WHITE, function(c) esp.settings.box.color = c end)
toggle(BoxSec, "Filled box", true, nil, function(v) esp.settings.filledbox.enabled = v end)
slider(BoxSec, "Fill transparency", "FillTrans", 0, 1, 0.05, function(v) esp.settings.filledbox.transparency = v end)
color(BoxSec, "Fill color", WHITE, function(c) esp.settings.filledbox.color = c end)
toggle(BoxSec, "Health bar", true, nil, function(v) esp.settings.healthbar.enabled = v end)
slider(BoxSec, "Health bar size", "HealthSize", 1, 6, 1, function(v) esp.settings.healthbar.size = mathfloor(v) end)
toggle(BoxSec, "Health bar outline", true, nil, function(v) esp.settings.healthbar.outline = v end)
toggle(BoxSec, "Health text", true, nil, function(v) esp.settings.healthtext.enabled = v end)
color(BoxSec, "Health text color", WHITE, function(c) esp.settings.healthtext.color = c end)

-- Visuals: view angle
local ViewSec = VisTab:Section("View angle", "Right")
toggle(ViewSec, "View angle line", true, nil, function(v) esp.settings.viewangle.enabled = v end)
slider(ViewSec, "Line length", "ViewSize", 5, 50, 1, function(v) esp.settings.viewangle.size = mathfloor(v) end)
color(ViewSec, "Line color", WHITE, function(c) esp.settings.viewangle.color = c end)

-- Visuals: chams
local Chams = VisTab:Section("Chams", "Left")
toggle(Chams, "Chams", false, "Highlights players through walls.", function(v) esp.settings_chams.enabled = v end)
toggle(Chams, "Chams team check", false, nil, function(v) esp.settings_chams.teamcheck = v end)
toggle(Chams, "Chams outline", false, nil, function(v) esp.settings_chams.outline = v end)
color(Chams, "Fill color", WHITE, function(c) esp.settings_chams.fill_color = c end)
color(Chams, "Outline color", Color3fromRGB(0, 0, 0), function(c) esp.settings_chams.outline_color = c end)
slider(Chams, "Fill transparency", "ChamsFillTrans", 0, 1, 0.05, function(v) esp.settings_chams.fill_transparency = v end)
slider(Chams, "Outline transparency", "ChamsOutTrans", 0, 1, 0.05, function(v) esp.settings_chams.outline_transparency = v end)
toggle(Chams, "Auto color (visible / hidden)", false, nil, function(v) esp.settings_chams.autocolor = v end)
color(Chams, "Visible color", Color3fromRGB(0, 255, 0), function(c) esp.settings_chams.visible_Color = c end)
color(Chams, "Hidden color", Color3fromRGB(255, 0, 0), function(c) esp.settings_chams.invisible_Color = c end)

-- Visuals: car ESP
local CarSec = VisTab:Section("Car ESP", "Right")
toggle(CarSec, "Car ESP", false, "CheapCar, Challenger, Cayen, 208.", function(v)
    v1.CarESP.Enabled = v
    if v then task.spawn(scanCars) else clearCars() end
end)
color(CarSec, "Fill color", WHITE, function(c) v1.CarESP.FillColor = c end)
slider(CarSec, "Fill transparency", "CarFillTrans", 0, 1, 0.05, function(v) v1.CarESP.FillTransparency = v end)
color(CarSec, "Outline color", WHITE, function(c) v1.CarESP.OutlineColor = c end)
slider(CarSec, "Outline transparency", "CarOutTrans", 0, 1, 0.05, function(v) v1.CarESP.OutlineTransparency = v end)

-- Misc
local CamSec = MiscTab:Section("Camera", "Left")
toggle(CamSec, "FOV changer", false, nil, function(v) v1.Misc.FOVChanger.Enabled = v end)
slider(CamSec, "FOV value", "FOVValue", 70, 120, 1, function(v) v1.Misc.FOVChanger.FOV = mathfloor(v) end)
toggle(CamSec, "Saturation", false, nil, function(v) v1.Misc.Saturation.Enabled = v end)
slider(CamSec, "Saturation value", "SatValue", 0, 3, 0.05, function(v) v1.Misc.Saturation.Value = v end)

local CharSec = MiscTab:Section("Character", "Right")
toggle(CharSec, "Spin character", false, nil, function(v) v1.Misc.SpinCharacter.Enabled = v end)
slider(CharSec, "Spin speed", "SpinSpeed", 100, 1440, 10, function(v) v1.Misc.SpinCharacter.Speed = mathfloor(v) end)

local CarMisc = MiscTab:Section("Vehicle", "Left")
toggle(CarMisc, "Rainbow car", false, "Colors the car you are sitting in.", function(v) v1.Misc.RainbowCar.Enabled = v end)
toggle(CarMisc, "Shift boost", false, "Hold Shift while driving for extra speed.", function(v)
    v1.Misc.ShiftBoost.Enabled = v
    if not v then shiftHeld = false end
end)
slider(CarMisc, "Boost multiplier", "BoostMult", 1, 5, 0.1, function(v) v1.Misc.ShiftBoost.Multiplier = v end)

-- ═══ UNLOAD ═══
local cleaned = false
local function cleanup()
    if cleaned then return end
    cleaned = true
    H.alive = false
    v1.Aimbot.Enabled, v1.CarESP.Enabled = false, false
    for _, m in pairs(v1.Misc) do m.Enabled = false end
    pcall(function() RunService:UnbindFromRenderStep(AIM_BIND) end)
    for _, c in ipairs(H.conns) do pcall(function() c:Disconnect() end) end
    pcall(releaseCamera)
    if fovSaved then pcall(function() Camera.FieldOfView = savedFOV end) fovSaved = false end
    pcall(stopSpin)
    pcall(stopRainbow)
    pcall(clearSpeed)
    pcall(clearCars)
    pcall(function() fovCircle:Remove() end)
    pcall(function() saturation:Destroy() end)
    for p, bucket in pairs(esp.players) do removeBucket(bucket) esp.players[p] = nil end
end
function H.Unload()
    cleanup()
    pcall(function() Window:Destroy() end)
    if GENV.ZentynalUrbanReload == H then GENV.ZentynalUrbanReload = nil end
end

-- Settings tab (always last), with an unload button
local SettingsTab = Hub.AddSettings(Window)
if SettingsTab then
    local Script = SettingsTab:Section("Script", "Left")
    Script:Button({ Text = "Unload Script", Callback = function()
        H.Unload()
        print("[Zentynal] Unloaded.")
    end })
end

notify("Zentynal", "Urban Reload loaded - RightShift = menu")
