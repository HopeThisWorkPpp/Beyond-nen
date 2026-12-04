-- games/PracticalBasketball/offense.lua
-- Auto Play, Perfect Timing, Auto Shoot, Ghost Shot, Dribble system

local PB      = require(script.Parent.core)
local RS      = game:GetService("ReplicatedStorage")
local RunSvc  = game:GetService("RunService")
local lp      = game:GetService("Players").LocalPlayer

-- ── Settings (set by UI) ─────────────────────────────────────────────
local S = {
    -- Auto Play
    autoPlayOn          = false,
    sitOutWarmUp        = false,
    sidelineMargin      = 15,       -- studs from sideline to stay at
    rimGathers          = true,
    postHopStep         = true,
    shootAtCoverage     = true,
    coveragePct         = 60,       -- max contest % before passing
    pullUpAfterMoves    = true,
    stepBackIntoShot    = true,
    passMode            = "Smart",  -- "Smart" | "Always" | "Never"
    movesToUse          = {"Hesitation", "Crossover", "SpaceHesi"},
    useMyCombo          = false,
    myCombo             = {},

    -- Perfect Timing
    perfectTimingOn     = false,
    greenChance         = 100,      -- % of shots to attempt green
    pingCompensation    = true,
    pingSource          = "Auto",   -- "Auto" | "Manual"
    manualPing          = 50,
    autoCalibrate       = true,
    correction          = 0,        -- ms correction offset
    fineTuneOnPerfects  = true,
    corrections         = {},       -- history for auto-calibration

    -- Auto Shoot
    autoShootOn         = false,
    shootRange          = 25,       -- studs from hoop
    antiContest         = true,
    maxContest          = 40,       -- max contest% to still shoot
    lobRange            = 8,
    autoSelfLob         = false,
    jellyRange          = 12,
    smartJelly          = true,
    shotGlide           = false,
    shotGlideSpeed      = 60,

    -- Ghost Shot
    ghostShotOn         = false,
    spaceWanted         = 10,       -- studs of space to trigger ghost

    -- Dribble
    dribbleGlide        = false,
    glideSpeed          = 60,
    gatherGlide         = false,
    gatherGlideSpeed    = 60,
    autoAnkleBreaker    = false,
    ankleRange          = 8,
    dribbleSpeedOn      = false,
    dribbleSpeed        = 32,
    chainMoves          = false,
    spaceHesiOn         = false,
    spaceHesiWhen       = "OnDribble",
    finishRange         = 10,
    spaceHesiMove       = "Hesitation",
}

local PO = {}   -- public offense API

-- ── Ping helper ───────────────────────────────────────────────────────
local function getLatency()
    if S.pingSource == "Manual" then return S.manualPing end
    return PB.PingMs > 0 and PB.PingMs or 50
end

-- ── Perfect release time calculation ─────────────────────────────────
local lastCorrectionSum = 0
local correctionCount   = 0

local function getReleaseTime()
    local gw     = PB.GreenWindow
    local ping   = S.pingCompensation and getLatency() or 0
    local corr   = S.correction
    local center = gw.perfect > 0 and gw.perfect
                or (gw.start + gw.finish) / 2
    -- fire early to account for ping (server receives it at center)
    return math.max(0, center - (ping / 1000) + (corr / 1000))
end

-- ── Auto-calibration: adjust correction based on green feedback ───────
local lastShotTime = 0
PB.Remotes.Output.OnClientEvent:Connect(function(result, ...)
    if not S.perfectTimingOn or not S.fineTuneOnPerfects then return end
    if not S.autoCalibrate then return end
    local isGreen = PB.LastGreen
    if not isGreen and tick() - lastShotTime < 2 then
        -- missed — nudge correction toward green
        local drift = (tick() - lastShotTime) * 1000 - (PB.PingMs / 2)
        S.correction = S.correction + (drift > 0 and -1 or 1)
        S.correction = math.clamp(S.correction, -100, 100)
    end
end)

-- ── Shoot with timing ─────────────────────────────────────────────────
function PO.shootTimed()
    if not S.perfectTimingOn then
        pcall(function() PB.Remotes.Shoot:FireServer() end)
        return
    end
    -- random green chance check
    if math.random(100) > S.greenChance then
        pcall(function() PB.Remotes.Shoot:FireServer() end)
        return
    end
    local waitTime = getReleaseTime()
    lastShotTime = tick()
    task.delay(waitTime, function()
        pcall(function() PB.Remotes.Shoot:FireServer() end)
    end)
end

-- ── Contest detection (% from hoop + defender proximity) ─────────────
local function getContestPct(hoopPos)
    local h = PB.hrp()
    if not h then return 0 end
    local myPos = h.Position
    local best = 0
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local ph = p.Character:FindFirstChild("HumanoidRootPart")
            if ph then
                -- rough contest: closer to me + between me and hoop = higher contest
                local d = (ph.Position - myPos).Magnitude
                if d < 10 then
                    local pct = math.clamp((10 - d) * 10, 0, 100)
                    if pct > best then best = pct end
                end
            end
        end
    end
    return best
end

-- ── Find nearest hoop ─────────────────────────────────────────────────
local function findHoop()
    local p = PB.hrp() and PB.hrp().Position or Vector3.zero
    local best, bd = nil, math.huge
    local hoops = workspace:FindFirstChild("Hoops")
    if hoops then
        for _, h in pairs(hoops:GetDescendants()) do
            if h:IsA("BasePart") then
                local n = h.Name:lower()
                if n:find("basket") or n:find("hoop") or n:find("rim") or n:find("net") then
                    local d = (h.Position - p).Magnitude
                    if d < bd then bd, best = d, h end
                end
            end
        end
    end
    return best, bd
end

-- ── Ghost Shot ────────────────────────────────────────────────────────
-- Fires shoot while moving to create space from defender
function PO.ghostShot()
    if not S.ghostShotOn then return end
    local h = PB.hrp()
    if not h then return end
    -- check nearest defender
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local ph = p.Character:FindFirstChild("HumanoidRootPart")
            if ph and (ph.Position - h.Position).Magnitude < S.spaceWanted then
                -- too close — ghost step back and shoot
                local away = h.CFrame * CFrame.new(0, 0, S.spaceWanted * 0.4)
                h.CFrame = away
                task.wait(0.05)
                PO.shootTimed()
                return
            end
        end
    end
    PO.shootTimed()
end

-- ── Auto Shoot loop ───────────────────────────────────────────────────
local function hasBall()
    local c = PB.char()
    if not c then return false end
    -- check if player holds a basketball tool or attribute
    for _, v in pairs(c:GetChildren()) do
        if v:IsA("Tool") and v.Name:lower():find("ball") then return true end
    end
    -- attribute-based check
    return c:GetAttribute("HasBall") == true
        or c:GetAttribute("BallHolder") == true
        or c:GetAttribute("Dribbling") == true
end

task.spawn(function()
    while true do
        if S.autoShootOn and hasBall() then
            local hoop, dist = findHoop()
            if hoop and dist <= S.shootRange then
                local contest = getContestPct(hoop.Position)
                if S.antiContest and contest > S.maxContest then
                    -- pass instead of shoot
                    if S.passMode ~= "Never" then
                        pcall(function() PB.Remotes.Pass:FireServer() end)
                    end
                else
                    if S.ghostShotOn then
                        PO.ghostShot()
                    else
                        PO.shootTimed()
                    end
                end
            elseif hoop and dist <= S.jellyRange then
                -- jelly/close range
                if S.smartJelly then
                    pcall(function() PB.Remotes.Shoot:FireServer("Layup") end)
                else
                    PO.shootTimed()
                end
            end
        end
        task.wait(0.3)
    end
end)

-- ── Dribble Glide ─────────────────────────────────────────────────────
local dribbleTween
RunSvc.Heartbeat:Connect(function()
    if not hasBall() then return end
    local hum = PB.hum()
    if S.dribbleSpeedOn and hum then
        hum.WalkSpeed = S.dribbleSpeed
    end
    if S.dribbleGlide and hum and PB.hrp() then
        local h = PB.hrp()
        local dir = hum.MoveDirection
        if dir.Magnitude > 0.1 then
            h.AssemblyLinearVelocity = dir * S.glideSpeed
        end
    end
end)

-- ── Dribble move fire ─────────────────────────────────────────────────
local MOVE_MAP = {
    Hesitation        = "Hesitation",
    Crossover         = "Crossover",
    DoubleCrossover   = "DoubleCrossover",
    Tween             = "Tween",
    BehindTheBack     = "BehindBack",
    Spin              = "Spin",
    DoubleBehindBack  = "DoubleBehindBack",
    HalfSpin          = "HalfSpin",
    BreakdownRight    = "BreakdownRight",
    BreakdownLeft     = "BreakdownLeft",
    StepBack          = "StepBack",
    SnatcbBack        = "SnatchBack",
    SwitchHand        = "SwitchHand",
    SpinGather        = "SpinGather",
    EuroStep          = "EuroStep",
    HopStepBack       = "HopStepBack",
    SideStepRight     = "SideStepRight",
    SideStepLeft      = "SideStepLeft",
    HaloDribble       = "HaloDribble",
    SpaceHesi         = "SpaceHesi",
}

function PO.fireMove(moveName)
    local mapped = MOVE_MAP[moveName] or moveName
    pcall(function()
        PB.Remotes.Dribble:FireServer(mapped)
    end)
end

-- ── Auto Ankle Breaker ────────────────────────────────────────────────
task.spawn(function()
    while true do
        if S.autoAnkleBreaker and hasBall() and PB.hrp() then
            local h = PB.hrp().Position
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= lp and p.Character then
                    local ph = p.Character:FindFirstChild("HumanoidRootPart")
                    if ph and (ph.Position - h).Magnitude < S.ankleRange then
                        PO.fireMove("HaloDribble")
                        task.wait(0.8)
                        break
                    end
                end
            end
        end
        task.wait(0.4)
    end
end)

-- ── Combo Creator engine ──────────────────────────────────────────────
PO.combo = {}
PO.loopingCombo = false

function PO.addMove(move) table.insert(PO.combo, move) end
function PO.removeLast() table.remove(PO.combo) end
function PO.clearCombo() PO.combo = {} end

function PO.playCombo(loop)
    PO.loopingCombo = loop
    task.spawn(function()
        repeat
            for _, m in ipairs(PO.combo) do
                if not hasBall() then break end
                PO.fireMove(m)
                task.wait(0.65)
            end
        until not PO.loopingCombo
    end)
end

-- ── Auto Play core loop ────────────────────────────────────────────────
-- Full decision tree: has ball → move → shoot or pass
-- No ball → auto guard / cut

task.spawn(function()
    while true do
        if S.autoPlayOn and PB.char() and PB.hrp() then
            if hasBall() then
                local hoop, dist = findHoop()
                if dist and dist <= S.shootRange then
                    local contest = getContestPct(hoop and hoop.Position)
                    -- decide: shoot vs pass
                    if contest > S.coveragePct and S.shootAtCoverage == false then
                        pcall(function() PB.Remotes.Pass:FireServer() end)
                    else
                        -- optionally do a move before shooting
                        if S.pullUpAfterMoves and #S.movesToUse > 0 then
                            local m = S.movesToUse[math.random(#S.movesToUse)]
                            PO.fireMove(m)
                            task.wait(0.5)
                        end
                        if S.stepBackIntoShot then
                            PO.fireMove("StepBack")
                            task.wait(0.4)
                        end
                        if S.ghostShotOn then PO.ghostShot()
                        else PO.shootTimed() end
                    end
                elseif dist and dist <= S.jellyRange then
                    pcall(function() PB.Remotes.Shoot:FireServer("Layup") end)
                elseif dist and dist <= S.lobRange and S.autoSelfLob then
                    pcall(function() PB.Remotes.Shoot:FireServer("Lob") end)
                else
                    -- move toward hoop
                    if S.chainMoves and hasBall() then
                        local m = S.movesToUse[math.random(math.max(1, #S.movesToUse))]
                        PO.fireMove(m)
                    end
                end
            end
        end
        task.wait(0.25)
    end
end)

-- ── Sit Out Warm-Up ───────────────────────────────────────────────────
-- Uses SeatService.Jump to stay seated during warmup phase
local inWarmUp = false
PB.Remotes.Whistle.OnClientEvent:Connect(function(event, ...)
    if type(event) == "string" then
        inWarmUp = event:lower():find("warmup") ~= nil
            or event:lower():find("start") == nil
    end
end)

task.spawn(function()
    while true do
        if S.sitOutWarmUp and inWarmUp then
            pcall(function() PB.Remotes.SeatJump:FireServer() end)
        end
        task.wait(1)
    end
end)

-- ── Post Ups / Post Fades ─────────────────────────────────────────────
function PO.doPost()
    pcall(function() PB.Remotes.Post:FireServer("PostUp") end)
end
function PO.doPostFade()
    pcall(function() PB.Remotes.Post:FireServer("PostFade") end)
end

-- ── Set Screens ───────────────────────────────────────────────────────
function PO.setScreen()
    pcall(function() PB.Remotes.Screen:FireServer() end)
end

return { S = S, API = PO }
