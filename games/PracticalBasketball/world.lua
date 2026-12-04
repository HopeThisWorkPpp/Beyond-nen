-- games/PracticalBasketball/world.lua
-- Fullbright, FOV, Spectate, Mascot, Post Effects, Custom Name

local PB         = require(script.Parent.core)
local Players    = game:GetService("Players")
local Lighting   = game:GetService("Lighting")
local RunSvc     = game:GetService("RunService")
local lp         = Players.LocalPlayer
local cam        = workspace.CurrentCamera

local S = {
    -- World
    unlockAll           = false,
    mascotOn            = false,
    mascotName          = "",
    customMascot        = "",
    wearMascot          = false,
    customLogoOn        = false,
    customLogo          = "",
    removePostEffects   = false,
    fullbright          = false,
    customFOV           = false,
    fovValue            = 70,
    spectateOn          = false,
    spectateTarget      = nil,

    -- Identity
    customNameOn        = false,
    customName          = "",
    buildName           = "",
    greenCelebOn        = false,
    celebration         = "Default",
    celebDelay          = 0,

    -- Custom Green Effect
    customGreenEffect   = false,
    effect              = "Particles",
    startFrom           = "Hoop",
    effectColor         = Color3.fromRGB(0, 255, 100),
    fadeColor           = Color3.fromRGB(255, 255, 255),
    effectSize          = 1,
    particleImage       = "",
    soundId             = "",
}

local PW = {}

-- ── Fullbright ────────────────────────────────────────────────────────
local origAmbient, origBrightness
RunSvc.Heartbeat:Connect(function()
    if S.fullbright then
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
        Lighting.FogEnd = 100000
        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("BlurEffect") or v:IsA("SunRaysEffect")
            or v:IsA("ColorCorrectionEffect") or v:IsA("DepthOfFieldEffect") then
                v.Enabled = false
            end
        end
    end
end)

-- ── Remove Post Effects ───────────────────────────────────────────────
RunSvc.Heartbeat:Connect(function()
    if not S.removePostEffects then return end
    for _, v in pairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") then v.Enabled = false end
    end
    for _, v in pairs(cam:GetChildren()) do
        if v:IsA("PostEffect") then v.Enabled = false end
    end
end)

-- ── Custom FOV ────────────────────────────────────────────────────────
RunSvc.Heartbeat:Connect(function()
    if S.customFOV then
        cam.FieldOfView = S.fovValue
    end
end)

-- ── Spectate ──────────────────────────────────────────────────────────
local specConn
function PW.spectate(player)
    if specConn then specConn:Disconnect() end
    if not player or not player.Character then return end
    S.spectateTarget = player
    cam.CameraType = Enum.CameraType.Scriptable
    specConn = RunSvc.Heartbeat:Connect(function()
        if not S.spectateOn then
            specConn:Disconnect()
            cam.CameraType = Enum.CameraType.Custom
            return
        end
        local t = S.spectateTarget
        if t and t.Character then
            local th = t.Character:FindFirstChild("HumanoidRootPart")
            if th then
                cam.CFrame = CFrame.new(
                    th.Position + Vector3.new(0, 8, 14),
                    th.Position
                )
            end
        end
    end)
end

-- ── Custom Name ───────────────────────────────────────────────────────
function PW.setCustomName(name)
    if name == "" then return end
    pcall(function()
        game:GetService("ReplicatedStorage").Aero.AeroRemoteServices
            .StoreService.ChangeNickname:InvokeServer(name)
    end)
end

-- ── Green Celebration ─────────────────────────────────────────────────
PB.Remotes.Net.OnClientEvent:Connect(function(scorer, pts, ...)
    if not S.greenCelebOn then return end
    if scorer ~= lp.Name and scorer ~= lp.UserId then return end
    task.delay(S.celebDelay, function()
        pcall(function()
            PB.Remotes.GreenCelebration:FireServer(S.celebration)
        end)
    end)
end)

-- ── Custom Green Effect ───────────────────────────────────────────────
-- Hooks InterfaceService.RunGreenEffect to inject custom particles
PB.Remotes.RunGreenEffect.OnClientEvent:Connect(function(hoopPos, ...)
    if not S.customGreenEffect then return end
    local origin = type(hoopPos) == "userdata" and hoopPos
        or (PB.hrp() and PB.hrp().Position)
        or Vector3.zero

    -- spawn a quick particle burst
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanCollide = false
    part.Transparency = 1
    part.Size = Vector3.new(1, 1, 1)
    part.Position = origin
    part.Parent = workspace

    local emitter = Instance.new("ParticleEmitter")
    emitter.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, S.effectColor),
        ColorSequenceKeypoint.new(1, S.fadeColor),
    })
    emitter.Size = NumberSequence.new(S.effectSize)
    emitter.Lifetime = NumberRange.new(0.5, 1.2)
    emitter.Speed = NumberRange.new(10, 25)
    emitter.SpreadAngle = Vector2.new(90, 90)
    emitter.Rate = 0
    if S.particleImage ~= "" then
        emitter.Texture = "rbxassetid://" .. S.particleImage
    end
    emitter.Parent = part
    emitter:Emit(40)

    if S.soundId ~= "" then
        local snd = Instance.new("Sound")
        snd.SoundId = "rbxassetid://" .. S.soundId
        snd.Volume = 1
        snd.Parent = part
        snd:Play()
    end

    game:GetService("Debris"):AddItem(part, 2)
end)

-- ── Mascot ────────────────────────────────────────────────────────────
-- Adds a mascot model following the player
function PW.addMascot(name)
    -- attempt to find mascot model in RS or workspace
    local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
    if not assets then return end
    for _, v in pairs(assets:GetDescendants()) do
        if v.Name:lower() == name:lower() and v:IsA("Model") then
            local clone = v:Clone()
            clone.Parent = workspace
            -- anchor it to player
            RunSvc.Heartbeat:Connect(function()
                if not S.mascotOn or not PB.hrp() then return end
                local h = PB.hrp()
                local pivot = clone:GetPivot()
                clone:PivotTo(CFrame.new(
                    h.Position + Vector3.new(2, 0, 0)
                ))
            end)
            return clone
        end
    end
end

-- ── Pass Link (telepathic pass) ───────────────────────────────────────
-- Links to a specific player — auto pass to them when you have the ball
S.passLinkOn     = false
S.passLinkTarget = nil
S.passType       = "Bounce"

task.spawn(function()
    while true do
        if S.passLinkOn and S.passLinkTarget then
            local c = PB.char()
            if c and c:GetAttribute("HasBall") == true then
                pcall(function()
                    PB.Remotes.Pass:FireServer(S.passLinkTarget.UserId, S.passType)
                end)
                task.wait(2)
            end
        end
        task.wait(0.3)
    end
end)

return { S = S, API = PW }
