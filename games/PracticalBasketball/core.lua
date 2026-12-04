-- games/PracticalBasketball/core.lua
-- Remote map + shared state for all PB modules

local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local lp = Players.LocalPlayer

-- ── Aero Remote Shorthand ────────────────────────────────────────────
local ARS = RS.Aero.AeroRemoteServices
local function svc(serviceName) return ARS[serviceName] end
local function re(serviceName, eventName)
    return svc(serviceName)[eventName]
end
local function rf(serviceName, funcName)
    return svc(serviceName)[funcName]
end

-- ── Core Remotes (all confirmed from dump) ───────────────────────────
local PB = {}
PB.Remotes = {
    -- Input (offense + defense)
    Shoot       = re("InputService", "Shoot"),
    Dribble     = re("InputService", "Dribble"),
    Jump        = re("InputService", "Jump"),
    Pass        = re("InputService", "Pass"),
    Steal       = re("InputService", "Steal"),
    HoldG       = re("InputService", "HoldG"),
    Sprint      = re("InputService", "Sprint"),
    Post        = re("InputService", "Post"),
    Screen      = re("InputService", "Screen"),
    MoveDir     = re("InputService", "MoveDirection"),
    Output      = re("InputService", "Output"),
    Clutch      = re("InputService", "Clutch"),
    DropBall    = re("InputService", "DropBall"),

    -- Meter (shot window + custom meter)
    MeterReg    = re("MeterService", "RegisterPacket"),
    MeterUnreg  = re("MeterService", "UnregisterPacket"),
    GreenWindow = re("MeterService", "UpdateGreenWindow"),

    -- Gameplay state
    Meter       = re("GameplayService", "Meter"),
    Spawn       = re("GameplayService", "Spawn"),
    Team        = re("GameplayService", "Team"),
    Camera      = re("GameplayService", "Camera"),
    RimHang     = re("GameplayService", "RimHang"),

    -- Court events
    Whistle     = re("CourtService", "Whistle"),
    Captain     = re("CourtService", "Captain"),
    Pickups     = re("CourtService", "Pickups"),
    JackpotClaimed = re("CourtService", "JackpotClaimed"),
    Net         = re("CourtService", "Net"),
    Takeback    = re("CourtService", "Takeback"),

    -- UI / Interface
    LeaveRec        = rf("InterfaceService", "LeaveRec"),
    GreenCelebration= re("InterfaceService", "GreenCelebration"),
    RunGreenEffect  = re("InterfaceService", "RunGreenEffect"),
    Summary         = re("InterfaceService", "Summary"),
    GreenToggle     = re("InterfaceService", "GreenToggle"),
    Scoreboard      = re("InterfaceService", "Scoreboard"),
    SelectChar      = rf("InterfaceService", "SelectPlayNowCharacter"),
    GetProfile      = rf("InterfaceService", "GetProfile"),

    -- Ad
    WatchAd     = rf("AdRewardService", "Watch"),
    AdStatus    = rf("AdRewardService", "GetStatus"),

    -- Teleport / matchmaking
    JoinPlace   = rf("TeleportService", "JoinPlace"),
    SkipFirst   = rf("TeleportService", "SkipFirstGame"),

    -- Player
    UpdateSetting   = re("PlayerService", "UpdateSetting"),
    GetStats        = rf("PlayerService", "GetStats"),
    GetProfile2     = rf("PlayerService", "GetProfileData"),

    -- Spots (Auto Steal Spot)
    JoinSpot    = re("SpotService", "JoinSpot"),
    LeaveSpot   = re("SpotService", "LeaveSpot"),

    -- Seat (Sit Out Warm-Up)
    SeatJump    = re("SeatService", "Jump"),

    -- Unreliable (ball physics, replication)
    BallRep     = RS.BallReplication,
    Replication = RS.Replication,
    Stamina     = RS.UpdateStamina,
}

-- ── Live Player State (from GC table #3/#4/#5 structure) ─────────────
-- Keys: Action, ReleasedShot, MeterIndex, meterOffset, GatherType,
--       DunkJumpTime, Sprinting, Debounce, OnCourt, InGame, etc.
PB.State = {}
PB.GreenWindow = {start = 0, finish = 0, perfect = 0}
PB.PingMs = 0
PB.LastGreen = false

-- ── Character helpers ─────────────────────────────────────────────────
function PB.char() return lp.Character end
function PB.hrp()
    local c = PB.char(); return c and c:FindFirstChild("HumanoidRootPart")
end
function PB.hum()
    local c = PB.char(); return c and c:FindFirstChildOfClass("Humanoid")
end

-- ── Anti-AFK ─────────────────────────────────────────────────────────
local VU = game:GetService("VirtualUser")
function PB.AntiAFK(on)
    if on then
        lp.Idled:Connect(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end

-- ── Ping measurement ─────────────────────────────────────────────────
function PB.measurePing()
    local t0 = tick()
    pcall(function() rf("PlayerService", "GetStats"):InvokeServer() end)
    PB.PingMs = math.floor((tick() - t0) * 1000)
    return PB.PingMs
end

-- ── Green window hook ─────────────────────────────────────────────────
-- UpdateGreenWindow fires before every shot with the timing packet
PB.Remotes.GreenWindow.OnClientEvent:Connect(function(data)
    if type(data) == "table" then
        PB.GreenWindow.start   = data.start   or data[1] or 0
        PB.GreenWindow.finish  = data.finish  or data[2] or 0
        PB.GreenWindow.perfect = data.perfect or data[3] or 0
        PB.GreenWindow.packet  = data
    elseif type(data) == "number" then
        -- some versions send raw timestamp
        PB.GreenWindow.start = data
    end
end)

-- ── Output hook (green/miss feedback) ────────────────────────────────
PB.Remotes.Output.OnClientEvent:Connect(function(result, ...)
    if type(result) == "string" then
        PB.LastGreen = result:lower():find("green") ~= nil
                    or result:lower():find("perfect") ~= nil
    elseif type(result) == "boolean" then
        PB.LastGreen = result
    end
end)

return PB
