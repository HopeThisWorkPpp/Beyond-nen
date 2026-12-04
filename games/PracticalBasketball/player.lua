-- games/PracticalBasketball/player.lua
-- Speed Boost, No Stun, Infinite Stamina, No Debounce, etc.

local PB     = require(script.Parent.core)
local RunSvc = game:GetService("RunService")
local lp     = game:GetService("Players").LocalPlayer

local S = {
    speedBoostOn    = false,
    speed           = 24,
    noStun          = false,
    lagSwitch       = false,
    dunkHeight      = false,
    dunkHeightVal   = 10,
    jumpShotHeight  = false,
    shotHeight      = 8,
    antiPush        = false,
    walkThrough     = false,
    infiniteStamina = false,
    sprintNoDrain   = false,
    sprintForDunks  = false,
    autoTakeover    = false,
    noColdZone      = false,
    noDebounce      = false,
    shareBuild      = false,
}

-- ── WalkSpeed lock ────────────────────────────────────────────────────
RunSvc.Heartbeat:Connect(function()
    local hum = PB.hum()
    if not hum then return end
    if S.speedBoostOn then
        hum.WalkSpeed = S.speed
    end
    if S.infiniteStamina or S.sprintNoDrain then
        -- keep stamina attribute maxed
        local c = PB.char()
        if c then
            local cur = c:GetAttribute("Stamina")
            if cur and cur < 90 then
                pcall(function() PB.Remotes.Stamina:FireServer(100) end)
            end
        end
    end
    if S.noStun then
        local c = PB.char()
        if c then c:SetAttribute("Stunned", false) end
    end
    if S.antiPush then
        local h = PB.hrp()
        if h then
            h.AssemblyAngularVelocity = Vector3.zero
        end
    end
    if S.walkThrough then
        local c = PB.char()
        if c then
            for _, p in pairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end
end)

-- ── No Debounce ───────────────────────────────────────────────────────
RunSvc.Heartbeat:Connect(function()
    if not S.noDebounce then return end
    local c = PB.char()
    if c then
        c:SetAttribute("Debounce", false)
        c:SetAttribute("ShootDebounce", false)
        c:SetAttribute("PassDebounce", false)
    end
end)

-- ── Auto Takeover ─────────────────────────────────────────────────────
task.spawn(function()
    while true do
        if S.autoTakeover then
            pcall(function()
                game:GetService("ReplicatedStorage").Aero.AeroRemoteServices
                    .UpgradeService.SwitchTakeover:InvokeServer()
            end)
        end
        task.wait(5)
    end
end)

-- ── No Cold Zone ──────────────────────────────────────────────────────
RunSvc.Heartbeat:Connect(function()
    if not S.noColdZone then return end
    local c = PB.char()
    if c then c:SetAttribute("ColdZone", false) end
end)

-- ── Lag Switch ────────────────────────────────────────────────────────
-- Pauses replication briefly to freeze position for server
local lagActive = false
function PB.toggleLagSwitch(on)
    lagActive = on
    if on then
        local h = PB.hrp()
        if h then h.Anchored = true end
    else
        local h = PB.hrp()
        if h then h.Anchored = false end
    end
end

-- ── Sprint For Dunks ─────────────────────────────────────────────────
task.spawn(function()
    while true do
        if S.sprintForDunks then
            local c = PB.char()
            if c and c:GetAttribute("Action") == "Dunk" then
                pcall(function() PB.Remotes.Sprint:FireServer(true) end)
            end
        end
        task.wait(0.2)
    end
end)

return { S = S }
