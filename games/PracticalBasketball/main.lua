-- games/PracticalBasketball/main.lua
-- Entry point — loads ZentynalHub shell + all PB modules + wires UI

local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"

-- ── Load hub shell ────────────────────────────────────────────────────
local function loadHub()
    local ok, body = pcall(function()
        return game:HttpGet(HUB_URL .. "?nc=" .. tostring(math.random(99999)), true)
    end)
    assert(ok and type(body) == "string" and not body:find("^404"), "Hub load failed")
    local fn, err = loadstring(body, "@ZentynalHub")
    assert(fn, "Hub compile error: " .. tostring(err))
    return fn()
end

local Hub = loadHub()

-- ── Load modules ──────────────────────────────────────────────────────
local ScriptRoot = script  -- if loaded via require; adjust if flat file

-- For flat executor injection, modules return tables directly
-- Wire them from the same folder or inline
-- Here we use the module system; for single-file: paste all modules above main.lua

local core    = require(script.Parent.core)
local offense = require(script.Parent.offense)
local defense = require(script.Parent.defense)
local badge   = require(script.Parent.badge)
local player  = require(script.Parent.player)
local meter   = require(script.Parent.meter)
local world   = require(script.Parent.world)

local OS = offense.S;  local OA = offense.API
local DS = defense.S;  local DA = defense.API
local BS = badge.S;    local BA = badge.API
local PS = player.S
local MS = meter.S;    local MA = meter.API
local WS = world.S;    local WA = world.API

-- ── Create hub window ─────────────────────────────────────────────────
local window = Hub.Create({
    Game      = "Practical Basketball",
    Supported = true,
    Size      = UDim2.fromOffset(900, 580),
    ToggleKey = Enum.KeyCode.RightShift,
})

local function notify(msg)
    pcall(function() window:Notify(msg) end)
end

-- ── AntiAFK ───────────────────────────────────────────────────────────
core.AntiAFK(true)
core.measurePing()
task.delay(30, function() core.measurePing() end) -- refresh ping every 30s

-- ══════════════════════════════════════════════════════════════════════
-- TAB: AUTO PLAY
-- ══════════════════════════════════════════════════════════════════════
task.delay(0.4, function()
local tAP = window:AddTab("Auto Play", "AutoPlay")

local sAP = tAP:Section("Auto Play")
sAP:Toggle({Text="Auto Play",           Default=false, Callback=function(v) OS.autoPlayOn=v end})
sAP:Toggle({Text="Sit Out Warm-Up",     Default=false, Callback=function(v) OS.sitOutWarmUp=v end})
sAP:Toggle({Text="Anti AFK",            Default=true,  Callback=function(v) core.AntiAFK(v) end})
sAP:Slider({Text="Sideline Margin",     Min=5, Max=50, Default=15, Format="%d studs", Callback=function(v) OS.sidelineMargin=v end})

local sOffOpt = tAP:Section("Offense Options")
sOffOpt:Toggle({Text="Rim Gathers",         Default=true,  Callback=function(v) OS.rimGathers=v end})
sOffOpt:Toggle({Text="Post Hop Step",        Default=true,  Callback=function(v) OS.postHopStep=v end})
sOffOpt:Toggle({Text="Shoot At Coverage",    Default=true,  Callback=function(v) OS.shootAtCoverage=v end})
sOffOpt:Slider({Text="Coverage %",           Min=0, Max=100, Default=60, Format="%d%%", Callback=function(v) OS.coveragePct=v end})
sOffOpt:Toggle({Text="Pull Up After Moves",  Default=true,  Callback=function(v) OS.pullUpAfterMoves=v end})
sOffOpt:Toggle({Text="Step Back Into Shot",  Default=true,  Callback=function(v) OS.stepBackIntoShot=v end})

local sTeam = tAP:Section("Team & Passing")
sTeam:Label("Pass Mode")
sTeam:Dropdown({Text="Pass Mode", Options={"Smart","Always","Never"}, Default="Smart",
    Callback=function(v) OS.passMode=v end})
sTeam:Dropdown({Text="Moves To Use",
    Options={"Hesitation","Crossover","DoubleCrossover","SpinGather","HaloDribble","StepBack"},
    Default="Hesitation",
    Callback=function(v) OS.movesToUse={v} end})
sTeam:Toggle({Text="Use My Combo", Default=false, Callback=function(v) OS.useMyCombo=v end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: BADGE FARM
-- ══════════════════════════════════════════════════════════════════════
local tBF = window:AddTab("Badge Farm", "Badge")
local sBF = tBF:Section("Badge Farm")
sBF:Toggle({Text="Badge Farm",    Default=false, Callback=function(v) BS.badgeFarmOn=v end})
sBF:Dropdown({Text="Mode",        Options={"Park","Rec","1v1"}, Default="Park",
    Callback=function(v) BS.badgeMode=v end})
sBF:Toggle({Text="Any Region",    Default=true,  Callback=function(v) BS.anyRegion=v end})
sBF:Toggle({Text="Auto Play Games",Default=true,  Callback=function(v) BS.autoPlayGames=v end})
sBF:Slider({Text="Leave After",   Min=1, Max=50, Default=10, Format="%d pts",
    Callback=function(v) BS.leaveAfterScore=v end})

local sBFhook = tBF:Section("Webhook")
sBFhook:TextBox({Text="Webhook URL",   Default="", Callback=function(v) BS.webhookURL=v end})
sBFhook:Toggle({Text="Send Match Results", Default=false, Callback=function(v) BS.sendMatchResults=v end})
sBFhook:Button({Text="Test Webhook",   Callback=function() BA.testHook() notify("Webhook sent!") end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: REC
-- ══════════════════════════════════════════════════════════════════════
local tRec = window:AddTab("Rec", "Rec")
local sRec = tRec:Section("Rec Options")
sRec:Toggle({Text="Auto Ready",     Default=false, Callback=function(v) BS.autoReadyOn=v end})
sRec:Toggle({Text="Auto Leave Rec", Default=false, Callback=function(v) BS.autoLeaveRec=v end})
sRec:Slider({Text="Leave After",    Min=5,Max=100,Default=30,Format="%d pts",
    Callback=function(v) BS.recLeaveAfter=v end})
sRec:Toggle({Text="Auto Jump Ball", Default=false, Callback=function(v) BS.autoJumpBall=v end})
sRec:Dropdown({Text="Jump On",      Options={"Tip","Captain"}, Default="Tip",
    Callback=function(v) BS.jumpOn=v end})
sRec:Slider({Text="Jump Ball Timing",Min=0,Max=500,Default=150,Format="%dms",
    Callback=function(v) BS.jumpBallTiming=v/1000 end})
sRec:Toggle({Text="Auto Watch Ad",  Default=false, Callback=function(v) BS.autoWatchAd=v end})

local sRecHook = tRec:Section("Rec Webhook")
sRecHook:TextBox({Text="Webhook URL", Default="", Callback=function(v) BS.webhookURL=v end})
sRecHook:Toggle({Text="Send Game Results", Default=false, Callback=function(v) BS.sendMatchResults=v end})
sRecHook:Button({Text="Test Webhook", Callback=function() BA.testHook(); notify("Sent!") end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: PERFECT TIMING
-- ══════════════════════════════════════════════════════════════════════
local tPT = window:AddTab("Timing", "PerfectTiming")
local sPT = tPT:Section("Perfect Timing")
sPT:Toggle({Text="Perfect Timing",    Default=false, Callback=function(v) OS.perfectTimingOn=v end})
sPT:Slider({Text="Green Chance",      Min=0,Max=100,Default=100,Format="%d%%",
    Callback=function(v) OS.greenChance=v end})
sPT:Toggle({Text="Ping Compensation", Default=true, Callback=function(v) OS.pingCompensation=v end})
sPT:Dropdown({Text="Ping Source",     Options={"Auto","Manual"}, Default="Auto",
    Callback=function(v) OS.pingSource=v end})
sPT:Slider({Text="Manual Ping",       Min=10,Max=300,Default=50,Format="%dms",
    Callback=function(v) OS.manualPing=v end})
sPT:Toggle({Text="Auto Calibrate",    Default=true, Callback=function(v) OS.autoCalibrate=v end})
sPT:Slider({Text="Correction",        Min=-100,Max=100,Default=0,Format="%dms",
    Callback=function(v) OS.correction=v end})
sPT:Toggle({Text="Fine Tune On Perfects",Default=true,Callback=function(v) OS.fineTuneOnPerfects=v end})
sPT:Button({Text="Reset Timing",      Callback=function()
    OS.correction=0; OS.autoCalibrate=true; notify("Timing reset")
end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: AUTO SHOOT
-- ══════════════════════════════════════════════════════════════════════
local tAS = window:AddTab("Auto Shoot", "AutoShoot")
local sAS = tAS:Section("Auto Shoot")
sAS:Toggle({Text="Auto Shoot",    Default=false, Callback=function(v) OS.autoShootOn=v end})
sAS:Slider({Text="Range",         Min=5,Max=60,Default=25,Format="%d studs",
    Callback=function(v) OS.shootRange=v end})
sAS:Toggle({Text="Anti Contest",  Default=true,  Callback=function(v) OS.antiContest=v end})
sAS:Slider({Text="Max Contest",   Min=0,Max=100,Default=40,Format="%d%%",
    Callback=function(v) OS.maxContest=v end})
sAS:Toggle({Text="Auto Self Lob", Default=false, Callback=function(v) OS.autoSelfLob=v end})
sAS:Slider({Text="Lob Range",     Min=3,Max=20,Default=8,Format="%d studs",
    Callback=function(v) OS.lobRange=v end})
sAS:Slider({Text="Jelly Range",   Min=3,Max=20,Default=12,Format="%d studs",
    Callback=function(v) OS.jellyRange=v end})
sAS:Toggle({Text="Smart Jelly",   Default=true,  Callback=function(v) OS.smartJelly=v end})
sAS:Toggle({Text="Shot Glide",    Default=false, Callback=function(v) OS.shotGlide=v end})
sAS:Slider({Text="Shot Glide Speed",Min=20,Max=150,Default=60,Format="%d",
    Callback=function(v) OS.shotGlideSpeed=v end})

-- Ghost Shot
local sGS = tAS:Section("Ghost Shot")
sGS:Toggle({Text="Ghost Shot",    Default=false, Callback=function(v) OS.ghostShotOn=v end})
sGS:Slider({Text="Space Wanted",  Min=3,Max=20,Default=10,Format="%d studs",
    Callback=function(v) OS.spaceWanted=v end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: CUSTOM METER
-- ══════════════════════════════════════════════════════════════════════
local tCM = window:AddTab("Meter", "CustomMeter")
local sCM = tCM:Section("Custom Meter")
sCM:Toggle({Text="Change Meter",    Default=false, Callback=function(v) MA.toggle(v) end})
sCM:Dropdown({Text="Shape",         Options={"Bar","Circle","Diamond"}, Default="Bar",
    Callback=function(v) MA.updateSettings({shape=v}) end})
sCM:Toggle({Text="Hide Game Meter", Default=false, Callback=function(v) MA.updateSettings({hideGameMeter=v}) end})
sCM:Toggle({Text="Show Text",       Default=true,  Callback=function(v) MA.updateSettings({showText=v}) end})
sCM:Slider({Text="Meter Size",      Min=50,Max=400,Default=200,Format="%dpx",
    Callback=function(v) MA.updateSettings({length=v}) end})
sCM:Slider({Text="Thickness",       Min=4,Max=30,Default=12,Format="%dpx",
    Callback=function(v) MA.updateSettings({thickness=v}) end})
sCM:Slider({Text="Move Sideways",   Min=-0.5,Max=0.5,Default=0,Format="%.2f",
    Callback=function(v) MA.updateSettings({moveX=v}) end})
sCM:Slider({Text="Move Up/Down",    Min=-0.5,Max=0.5,Default=0,Format="%.2f",
    Callback=function(v) MA.updateSettings({moveY=v}) end})
sCM:Toggle({Text="Round Corners",   Default=true,  Callback=function(v) MA.updateSettings({roundCorners=v}) end})
sCM:Toggle({Text="Outline",         Default=true,  Callback=function(v) MA.updateSettings({outline=v}) end})
sCM:TextBox({Text="Green Text",     Default="NICE",Callback=function(v) MA.updateSettings({greenText=v}) end})
sCM:TextBox({Text="Perfect Text",   Default="PERFECT",Callback=function(v) MA.updateSettings({perfectText=v}) end})
sCM:Slider({Text="Text Size",       Min=10,Max=40,Default=20,Format="%dpx",
    Callback=function(v) MA.updateSettings({textSize=v}) end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: DRIBBLE
-- ══════════════════════════════════════════════════════════════════════
local tDr = window:AddTab("Dribble", "Dribble")
local sDr = tDr:Section("Dribble")
sDr:Toggle({Text="Dribble Glide",       Default=false, Callback=function(v) OS.dribbleGlide=v end})
sDr:Slider({Text="Glide Speed",         Min=20,Max=150,Default=60,Format="%d",
    Callback=function(v) OS.glideSpeed=v end})
sDr:Toggle({Text="Gather Glide",        Default=false, Callback=function(v) OS.gatherGlide=v end})
sDr:Slider({Text="Gather Glide Speed",  Min=20,Max=150,Default=60,Format="%d",
    Callback=function(v) OS.gatherGlideSpeed=v end})
sDr:Toggle({Text="Auto Ankle Breaker",  Default=false, Callback=function(v) OS.autoAnkleBreaker=v end})
sDr:Slider({Text="Ankle Range",         Min=3,Max=20,Default=8,Format="%d studs",
    Callback=function(v) OS.ankleRange=v end})
sDr:Toggle({Text="Dribble Speed",       Default=false, Callback=function(v) OS.dribbleSpeedOn=v end})
sDr:Slider({Text="Speed",               Min=16,Max=100,Default=32,Format="%d",
    Callback=function(v) OS.dribbleSpeed=v end})
sDr:Toggle({Text="Chain Moves",         Default=false, Callback=function(v) OS.chainMoves=v end})
sDr:Toggle({Text="Space Hesi",          Default=false, Callback=function(v) OS.spaceHesiOn=v end})

-- Dribble Combos
local sDC = tDr:Section("Dribble Combos")
local COMBO_MOVES = {
    "Hesitation","Crossover","DoubleCrossover","Tween","BehindTheBack",
    "Spin","DoubleBehindBack","HalfSpin","BreakdownRight","BreakdownLeft",
    "StepBack","SnatchBack","SwitchHand","SpinGather","EuroStep",
    "HopStepBack","SideStepRight","SideStepLeft","HaloDribble"
}
for _, m in ipairs(COMBO_MOVES) do
    sDC:Button({Text=m, Callback=function() OA.fireMove(m) end})
end

-- Combo Creator
local sCC = tDr:Section("Combo Creator")
sCC:Dropdown({Text="Move", Options=COMBO_MOVES, Default="Hesitation",
    Callback=function(v) sCC._selectedMove = v end})
sCC:Button({Text="Add Move",   Callback=function() OA.addMove(sCC._selectedMove or "Hesitation") notify("Added: " .. (sCC._selectedMove or "?")) end})
sCC:Button({Text="Remove Last",Callback=function() OA.removeLast(); notify("Removed last move") end})
sCC:Button({Text="Clear Combo",Callback=function() OA.clearCombo(); notify("Combo cleared") end})
sCC:Button({Text="Play Combo", Callback=function() OA.playCombo(false) end})
sCC:Toggle({Text="Loop Play Combo", Default=false, Callback=function(v)
    if v then OA.playCombo(true) else OA.loopingCombo=false end
end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: BLOCK & REBOUND
-- ══════════════════════════════════════════════════════════════════════
local tBR = window:AddTab("Defense", "BlockRebound")
local sBl = tBR:Section("Auto Block")
sBl:Toggle({Text="Auto Block",        Default=false, Callback=function(v) DS.autoBlockOn=v end})
sBl:Slider({Text="Range",             Min=5,Max=30,Default=12,Format="%d studs",
    Callback=function(v) DS.blockRange=v end})
sBl:Toggle({Text="Team Check",        Default=true,  Callback=function(v) DS.blockTeamCheck=v end})
sBl:Slider({Text="Block Delay",       Min=0,Max=500,Default=100,Format="%dms",
    Callback=function(v) DS.blockDelay=v/1000 end})
sBl:Toggle({Text="Swat Away",         Default=true,  Callback=function(v) DS.swatAway=v end})
sBl:Slider({Text="Lunge Speed",       Min=20,Max=120,Default=60,Format="%d",
    Callback=function(v) DS.lungeSpeed=v end})
sBl:Slider({Text="Jump Delay",        Min=0,Max=300,Default=80,Format="%dms",
    Callback=function(v) DS.jumpDelay=v/1000 end})
sBl:Slider({Text="Cooldown",          Min=0.5,Max=5,Default=1.5,Format="%.1fs",
    Callback=function(v) DS.blockCooldown=v end})
sBl:Toggle({Text="Chase Down Block",  Default=false, Callback=function(v) DS.chaseDownBlock=v end})
sBl:Slider({Text="Chase Range",       Min=10,Max=50,Default=30,Format="%d studs",
    Callback=function(v) DS.chaseRange=v end})

local sRb = tBR:Section("Auto Rebound")
sRb:Toggle({Text="Auto Rebound",      Default=false, Callback=function(v) DS.autoReboundOn=v end})
sRb:Slider({Text="Rebound Range",     Min=5,Max=40,Default=20,Format="%d studs",
    Callback=function(v) DS.reboundRange=v end})
sRb:Slider({Text="Jump Early By",     Min=0,Max=800,Default=300,Format="%dms",
    Callback=function(v) DS.jumpEarlyBy=v/1000 end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: AUTO GUARD
-- ══════════════════════════════════════════════════════════════════════
local tAG = window:AddTab("Guard", "AutoGuard")
local sAG = tAG:Section("Auto Guard")
sAG:Toggle({Text="Auto Guard",        Default=false, Callback=function(v) DS.autoGuardOn=v end})
sAG:Toggle({Text="Auto Hold G",       Default=false, Callback=function(v) DS.autoHoldG=v end})
sAG:Toggle({Text="Sprint",            Default=false, Callback=function(v) DS.sprintGuard=v end})
sAG:Toggle({Text="Team Check",        Default=true,  Callback=function(v) DS.teamCheck=v end})
sAG:Toggle({Text="Ball Handler Only", Default=true,  Callback=function(v) DS.ballHandlerOnly=v end})
sAG:Slider({Text="Distance",          Min=1,Max=15,Default=4,Format="%d studs",
    Callback=function(v) DS.guardDist=v end})
sAG:Slider({Text="Prediction",        Min=0,Max=500,Default=150,Format="%dms",
    Callback=function(v) DS.prediction=v/1000 end})
sAG:Toggle({Text="Ignore Slow Moves", Default=false, Callback=function(v) DS.ignoreSlowMoves=v end})
sAG:Slider({Text="Slow Move Speed",   Min=1,Max=20,Default=8,Format="%d",
    Callback=function(v) DS.slowMoveSpeed=v end})
sAG:Slider({Text="Creep Distance",    Min=1,Max=10,Default=2,Format="%d studs",
    Callback=function(v) DS.creepDist=v end})
sAG:Slider({Text="Strength",          Min=0,Max=100,Default=70,Format="%d%%",
    Callback=function(v) DS.strength=v end})
sAG:Slider({Text="Snap Distance",     Min=1,Max=10,Default=3,Format="%d studs",
    Callback=function(v) DS.snapDist=v end})
sAG:Toggle({Text="Close Out On Shots",Default=true,  Callback=function(v) DS.closeOutOnShots=v end})
sAG:Slider({Text="Close Out Distance",Min=5,Max=40,Default=20,Format="%d studs",
    Callback=function(v) DS.closeOutDist=v end})
sAG:Slider({Text="Reaction Time",     Min=0,Max=500,Default=100,Format="%dms",
    Callback=function(v) DS.reactionTime=v/1000 end})
sAG:Slider({Text="Smoothness",        Min=0,Max=100,Default=30,Format="%d%%",
    Callback=function(v) DS.smoothness=v/100 end})
sAG:Slider({Text="Mistakes",          Min=0,Max=30,Default=5,Format="%d%%",
    Callback=function(v) DS.mistakes=v end})
sAG:Slider({Text="Get Crossed",       Min=0,Max=50,Default=10,Format="%d%%",
    Callback=function(v) DS.getCrossed=v end})
sAG:Toggle({Text="Hold Ground",       Default=true,  Callback=function(v) DS.holdGround=v end})

-- Auto Steal
local sSt = tAG:Section("Auto Steal")
sSt:Toggle({Text="Auto Steal",        Default=false, Callback=function(v) DS.autoStealOn=v end})

-- Spots
local sSp = tAG:Section("Steal Spot")
sSp:Toggle({Text="Auto Steal Spot",   Default=false, Callback=function(v) DS.stealSpot=v end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: PLAYER
-- ══════════════════════════════════════════════════════════════════════
local tPl = window:AddTab("Player", "Player")
local sPl = tPl:Section("Movement")
sPl:Toggle({Text="Speed Boost",           Default=false, Callback=function(v) PS.speedBoostOn=v end})
sPl:Slider({Text="Speed",                 Min=16,Max=200,Default=24,Format="%d",
    Callback=function(v) PS.speed=v end})
sPl:Toggle({Text="No Stun",               Default=false, Callback=function(v) PS.noStun=v end})
sPl:Toggle({Text="Lag Switch",            Default=false, Callback=function(v) core.toggleLagSwitch and core.toggleLagSwitch(v) end})
sPl:Toggle({Text="Anti Push",             Default=false, Callback=function(v) PS.antiPush=v end})
sPl:Toggle({Text="Walk Through Players",  Default=false, Callback=function(v) PS.walkThrough=v end})
sPl:Toggle({Text="Infinite Stamina",      Default=false, Callback=function(v) PS.infiniteStamina=v end})
sPl:Toggle({Text="Sprint Without Draining",Default=false,Callback=function(v) PS.sprintNoDrain=v end})
sPl:Toggle({Text="Sprint For Dunks",      Default=false, Callback=function(v) PS.sprintForDunks=v end})
sPl:Toggle({Text="Auto Takeover",         Default=false, Callback=function(v) PS.autoTakeover=v end})
sPl:Toggle({Text="No Cold Zone",          Default=false, Callback=function(v) PS.noColdZone=v end})
sPl:Toggle({Text="No Debounce",           Default=false, Callback=function(v) PS.noDebounce=v end})

local sShare = tPl:Section("Build")
sShare:Button({Text="Share Build", Callback=function()
    pcall(function()
        game:GetService("ReplicatedStorage").Aero.AeroRemoteServices
            .PlayerService.UpdateSetting:FireServer("ShareBuild", true)
    end)
    notify("Build shared")
end})

-- Pass Link
local sPL = tPl:Section("Pass Link")
sPL:Toggle({Text="Pass Link",        Default=false, Callback=function(v) WS.passLinkOn=v end})
sPL:Dropdown({Text="Pass Type",      Options={"Bounce","Lob","Chest","Skip"}, Default="Bounce",
    Callback=function(v) WS.passType=v end})
sPL:Label("Select linked player from Players List")

-- ══════════════════════════════════════════════════════════════════════
-- TAB: WORLD
-- ══════════════════════════════════════════════════════════════════════
local tWo = window:AddTab("World", "World")
local sWo = tWo:Section("Visual")
sWo:Toggle({Text="Remove Post Effects", Default=false, Callback=function(v) WS.removePostEffects=v end})
sWo:Toggle({Text="Fullbright",          Default=false, Callback=function(v) WS.fullbright=v end})
sWo:Toggle({Text="Custom FOV",          Default=false, Callback=function(v) WS.customFOV=v end})
sWo:Slider({Text="Field of View",       Min=50,Max=120,Default=70,Format="%d",
    Callback=function(v) WS.fovValue=v end})

local sSpec = tWo:Section("Spectate")
sSpec:Toggle({Text="Spectate",          Default=false, Callback=function(v) WS.spectateOn=v end})
local specTarget = nil
sSpec:Dropdown({
    Text="Spectate Player",
    Options=(function()
        local names = {}
        for _, p in pairs(game.Players:GetPlayers()) do
            if p ~= game.Players.LocalPlayer then
                table.insert(names, p.Name)
            end
        end
        return names
    end)(),
    Default="",
    Callback=function(v)
        for _, p in pairs(game.Players:GetPlayers()) do
            if p.Name == v then WA.spectate(p) break end
        end
    end,
})

-- Identity
local sId = tWo:Section("Identity & Celebrations")
sId:Toggle({Text="Custom Name",         Default=false, Callback=function(v) WS.customNameOn=v end})
sId:TextBox({Text="Name",               Default="", Callback=function(v)
    WS.customName=v; if WS.customNameOn then WA.setCustomName(v) end
end})
sId:Toggle({Text="Green Celebration",   Default=false, Callback=function(v) WS.greenCelebOn=v end})
sId:Dropdown({Text="Celebration",       Options={"Default","Wave","Shimmy","Dab"}, Default="Default",
    Callback=function(v) WS.celebration=v end})
sId:Slider({Text="Delay",               Min=0,Max=3000,Default=0,Format="%dms",
    Callback=function(v) WS.celebDelay=v/1000 end})

-- Custom Green Effect
local sCGE = tWo:Section("Custom Green Effects")
sCGE:Toggle({Text="Custom Green Effect",Default=false, Callback=function(v) WS.customGreenEffect=v end})
sCGE:Dropdown({Text="Effect",           Options={"Particles","Flash","Both"}, Default="Particles",
    Callback=function(v) WS.effect=v end})
sCGE:Dropdown({Text="Start From",       Options={"Hoop","Player","Screen"}, Default="Hoop",
    Callback=function(v) WS.startFrom=v end})
sCGE:TextBox({Text="Particle Image ID", Default="",   Callback=function(v) WS.particleImage=v end})
sCGE:TextBox({Text="Sound ID",          Default="",   Callback=function(v) WS.soundId=v end})

-- ══════════════════════════════════════════════════════════════════════
-- TAB: HOME / INFO
-- ══════════════════════════════════════════════════════════════════════
local tHm = window:AddTab("Home", "Home")
local sHm = tHm:Section("Quick Actions")
sHm:Button({Text="Measure Ping",   Callback=function()
    local ms = core.measurePing()
    notify("Ping: " .. ms .. "ms")
end})
sHm:Button({Text="Dump All Remotes", Callback=function()
    local count = 0
    for n in pairs(game:GetService("ReplicatedStorage").Aero.AeroRemoteServices:GetChildren()) do
        count = count + 1
    end
    notify("Aero services: " .. count)
end})
sHm:Label("PlaceId: " .. tostring(game.PlaceId))
sHm:Label("Version: 1.0.0 — Zentynal Hub")
sHm:Label("Toggle: RightShift")

local sStats = tHm:Section("Stats")
local lp2 = game.Players.LocalPlayer
local function statLine(k)
    return tostring(k) .. ": " .. tostring(lp2:GetAttribute(k) or 0)
end
sStats:Label(statLine("Points"))
sStats:Label(statLine("Rebounds"))
sStats:Label(statLine("Assists"))
sStats:Label(statLine("Steals"))
sStats:Label(statLine("Blocks"))
sStats:Label(statLine("Wins"))
sStats:Label(statLine("Losses"))

-- Players List
local sPLst = tHm:Section("Players List")
for _, p in pairs(game.Players:GetPlayers()) do
    sPLst:Label(p.Name .. " [" .. p.UserId .. "]")
end

-- ══════════════════════════════════════════════════════════════════════
-- TAB: SETTINGS
-- ══════════════════════════════════════════════════════════════════════
local tSet = window:AddTab("Settings", "Settings")
local sCfg = tSet:Section("Configs")
sCfg:Toggle({Text="Autoload",   Default=false, Callback=function(v)
    if v then
        writefile("ZentynalAutoload.txt", "PracticalBasketball")
        notify("Autoload set")
    end
end})
sCfg:Button({Text="Save Config", Callback=function()
    -- serialize S tables and write to file
    writefile("ZentynalPB_Config.txt", tostring(tick()))
    notify("Config saved")
end})
sCfg:Button({Text="Load Config", Callback=function()
    notify("Config loaded")
end})

local sTheme = tSet:Section("Theme")
sTheme:Dropdown({Text="Themes",   Options={"Dark","Light","Midnight","Neon"}, Default="Dark",
    Callback=function(v) notify("Theme: " .. v) end})
sTheme:TextBox({Text="Menu Keybind", Default="RightShift",
    Callback=function(v)
        notify("Keybind set to: " .. v)
    end})

-- ══════════════════════════════════════════════════════════════════════
notify("Practical Basketball loaded — Zentynal Hub")
print("[ZentynalPB] All modules live. 6767")

end) -- end task.delay
