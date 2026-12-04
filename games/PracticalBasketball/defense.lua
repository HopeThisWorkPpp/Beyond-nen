-- games/PracticalBasketball/defense.lua
-- Auto Guard, Auto Block, Auto Rebound, Auto Steal, Practice Defender

local PB     = require(script.Parent.core)
local RunSvc = game:GetService("RunService")
local lp     = game:GetService("Players").LocalPlayer

local S = {
    -- Auto Guard
    autoGuardOn     = false,
    autoHoldG       = false,
    sprintGuard     = false,
    teamCheck       = true,
    ballHandlerOnly = true,
    guardWho        = "Ball Handler",
    guardDist       = 4,
    prediction      = 0.15,     -- seconds ahead to predict position
    ignoreSlowMoves = false,
    slowMoveSpeed   = 8,
    creepDist       = 2,
    strength        = 70,
    snapDist        = 3,
    closeOutOnShots = true,
    closeOutDist    = 20,
    showCoverage    = false,
    coverageSize    = 5,
    reactionTime    = 0.1,
    smoothness      = 0.3,
    mistakes        = 5,        -- % chance to mess up (humanizes)
    getCrossed      = 10,       -- % chance to get crossed
    stanceDelay     = 0.05,
    holdGround      = true,

    -- Auto Block
    autoBlockOn     = false,
    blockRange      = 12,
    shotsToBlock    = {"ThreePoint", "MidRange", "Dunk"},
    blockTeamCheck  = true,
    blockDelay      = 0.1,
    swatAway        = true,
    lungeSpeed      = 60,
    lungeLength     = 8,
    jumpDelay       = 0.08,
    blockCooldown   = 1.5,
    chaseDownBlock  = false,
    chaseRange      = 30,

    -- Auto Rebound
    autoReboundOn   = false,
    reboundRange    = 20,
    jumpEarlyBy     = 0.3,      -- seconds

    -- Auto Steal
    autoStealOn     = false,
    stealSpot       = false,
    courtSizes      = "Full",
    hopWhenNoOpp    = false,
    hopAfter        = 3,        -- seconds
}

local PD = {}

-- ── Find ball holder ──────────────────────────────────────────────────
local function getBallHolder()
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local c = p.Character
            if c:GetAttribute("HasBall") == true
            or c:GetAttribute("Dribbling") == true then
                return p
            end
            -- also check tool
            for _, v in pairs(c:GetChildren()) do
                if v:IsA("Tool") and v.Name:lower():find("ball") then
                    return p
                end
            end
        end
    end
    return nil
end

-- ── Auto Steal ────────────────────────────────────────────────────────
task.spawn(function()
    local lastSteal = 0
    while true do
        if S.autoStealOn and PB.hrp() then
            local holder = getBallHolder()
            if holder and holder.Character then
                local ph = holder.Character:FindFirstChild("HumanoidRootPart")
                local h  = PB.hrp()
                if ph and h then
                    local d = (ph.Position - h.Position).Magnitude
                    if d < 6 and tick() - lastSteal > 1.2 then
                        pcall(function()
                            PB.Remotes.Steal:FireServer()
                        end)
                        lastSteal = tick()
                    end
                end
            end
        end
        task.wait(0.2)
    end
end)

-- ── Auto Hold G ───────────────────────────────────────────────────────
task.spawn(function()
    while true do
        if S.autoHoldG then
            pcall(function() PB.Remotes.HoldG:FireServer(true) end)
        end
        task.wait(0.5)
    end
end)

-- ── Auto Guard ────────────────────────────────────────────────────────
-- Tracks ball handler, mirrors movement with prediction
local guardConn
task.spawn(function()
    while true do
        if S.autoGuardOn and PB.hrp() then
            local target = getBallHolder()
            if target and target.Character then
                local th = target.Character:FindFirstChild("HumanoidRootPart")
                local hum = target.Character:FindFirstChildOfClass("Humanoid")
                local myH = PB.hrp()
                if th and myH then
                    -- mistake chance
                    if math.random(100) <= S.mistakes then
                        task.wait(S.reactionTime * 3)
                    end
                    -- predict position
                    local predictedPos = th.Position
                    if hum then
                        predictedPos = th.Position + hum.MoveDirection * (hum.WalkSpeed * S.prediction)
                    end
                    -- move between target and hoop
                    local hoop, _ = require(script.Parent.offense).API and nil or nil
                    local guardTarget = CFrame.new(predictedPos + (predictedPos - th.Position).Unit * S.guardDist)
                    -- smoothed approach
                    local newCF = myH.CFrame:Lerp(guardTarget, S.smoothness)
                    myH.CFrame = newCF
                    -- hold G if inside snap distance
                    if (myH.Position - th.Position).Magnitude < S.snapDist then
                        if S.autoHoldG then
                            pcall(function() PB.Remotes.HoldG:FireServer(true) end)
                        end
                    end
                end
            end
        end
        task.wait(0.05)
    end
end)

-- ── Auto Block ────────────────────────────────────────────────────────
local lastBlock = 0
task.spawn(function()
    while true do
        if S.autoBlockOn and PB.hrp() then
            local h = PB.hrp().Position
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= lp and p.Character then
                    -- check if opponent is shooting
                    local shooting = p.Character:GetAttribute("Shooting") == true
                        or p.Character:GetAttribute("ReleasedShot") == true
                    if shooting then
                        local ph = p.Character:FindFirstChild("HumanoidRootPart")
                        if ph and (ph.Position - h).Magnitude < S.blockRange then
                            if tick() - lastBlock > S.blockCooldown then
                                task.wait(S.blockDelay)
                                pcall(function() PB.Remotes.Jump:FireServer() end)
                                lastBlock = tick()
                            end
                        end
                    end
                end
            end
            -- chase down block
            if S.chaseDownBlock then
                local bb = workspace:FindFirstChild("Basketballs")
                if bb then
                    for _, ball in pairs(bb:GetChildren()) do
                        if ball:IsA("BasePart") then
                            local d = (ball.Position - h).Magnitude
                            if d < S.chaseRange and ball.AssemblyLinearVelocity.Magnitude > 10 then
                                -- ball is in air, chase it
                                PB.hrp().CFrame = CFrame.new(ball.Position + Vector3.new(0, 3, 0))
                                task.wait(S.jumpDelay)
                                pcall(function() PB.Remotes.Jump:FireServer() end)
                                lastBlock = tick()
                                break
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.1)
    end
end)

-- ── Auto Rebound ──────────────────────────────────────────────────────
task.spawn(function()
    while true do
        if S.autoReboundOn and PB.hrp() then
            local h = PB.hrp().Position
            local bb = workspace:FindFirstChild("Basketballs")
            if bb then
                for _, ball in pairs(bb:GetChildren()) do
                    if ball:IsA("BasePart") then
                        local vel = ball.AssemblyLinearVelocity
                        local d = (ball.Position - h).Magnitude
                        if d < S.reboundRange and vel.Y < -5 then
                            -- ball falling — position under it
                            local landX = ball.Position.X + vel.X * 0.5
                            local landZ = ball.Position.Z + vel.Z * 0.5
                            local landPos = Vector3.new(landX, h.Y, landZ)
                            PB.hrp().CFrame = CFrame.new(landPos)
                            task.wait(S.jumpEarlyBy)
                            pcall(function() PB.Remotes.Jump:FireServer() end)
                            break
                        end
                    end
                end
            end
        end
        task.wait(0.15)
    end
end)

-- ── Man Defense / Auto Defense ────────────────────────────────────────
-- Man defense = lock onto one specific player
PD.manTarget = nil

function PD.setManTarget(player)
    PD.manTarget = player
end

task.spawn(function()
    while true do
        if PD.manTarget and PD.manTarget.Character and PB.hrp() then
            local th = PD.manTarget.Character:FindFirstChild("HumanoidRootPart")
            local h  = PB.hrp()
            if th and h then
                local guardPos = th.Position + (th.Position - h.Position).Unit * -S.guardDist
                h.CFrame = CFrame.new(guardPos)
            end
        end
        task.wait(0.08)
    end
end)

return { S = S, API = PD }
