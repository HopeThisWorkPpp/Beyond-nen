-- Zentynal | Fight in a Town
-- Combat Menu: Anti Knockback, Anti Stun, Anti Hit Slow, Auto Dodge (direction, timing, filters), Fast Attack,
-- Auto Aim Head, Anti Lag, Free Trick Pass, Movement Boost, Auto Punish / Auto Grab / Dash Punish, Hitbox Extender,
-- Parkour tweaks, Player ESP, Vault code helper.
-- Core feature logic by Gino (Ginour); counter, hitbox, parkour, ESP and vault modules adapted from Eze Hub.
-- All toggles reverse without rejoining, except Free Trick Pass, which the game caches until you rejoin.

local PlaceIds = { [8839087061] = true, [127277800547133] = true }

local GENV = (type(getgenv) == "function" and getgenv()) or _G

if not PlaceIds[game.PlaceId] then
    if GENV.ZentynalFightInATown and GENV.ZentynalFightInATown.Unload then pcall(GENV.ZentynalFightInATown.Unload) end
    warn(("[Zentynal] Wrong game. This script only runs in Fight in a Town (current PlaceId: %d)."):format(game.PlaceId))
    return
end

if GENV.ZentynalFightInATown and GENV.ZentynalFightInATown.Unload then pcall(GENV.ZentynalFightInATown.Unload) end
local H = {conns = {}, alive = true}
GENV.ZentynalFightInATown = H

-- ═══ SERVICES ═══
local Players          = game:GetService("Players")
local RS               = game:GetService("ReplicatedStorage")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local Lighting         = game:GetService("Lighting")
local STA              = game:GetService("Stats")
local HttpService      = game:GetService("HttpService")
while not Players.LocalPlayer do task.wait() end
local lp = Players.LocalPlayer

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
    AntiKnockback = false, AntiStun = false, AntiHitSlow = false,
    AutoDodge = false, DodgeRadius = 13,
    FastAttack = false, FA_LightNext = 0.21, FA_LightRest = 0.22, FA_HeavyNext = 0.26, FA_HeavyRest = 0.28, FA_Speed = 1.65,
    AutoAimHead = false, AntiLag = false, FreeTrickPass = false,
    MoveBoost = false, Move_Walk = 14, Move_Jog = 24, Move_Sprint = 34, Move_Run = 38, Move_Max = 40, Move_Top = 44,
    Move_Jump = 6, Move_Slide = 1.3, Move_WallRun = 20,
    -- dodge extras
    DodgeM1 = true, DodgeHeavy = true, DodgeGrab = true, DodgeFacing = true, DodgeDir = "Auto", DodgeOffset = 0,
    -- counter
    Punish = false, PunishMove = "Heavy", AutoGrab = false, GrabRange = 5,
    DashPunish = false, DashMove = "M1", DashRange = 8, AutoFists = false,
    -- hitbox
    Hitbox = false, HitReach = 1, HitWidth = 0.5,
    -- parkour
    Parkour = false, ParkourReach = 3, ClimbUp = 3, WallNoLoss = false, WallInf = false,
    NoCooldowns = false, NoLandLock = false, LongSlide = false, NoFallRagdoll = false,
    -- visuals
    ESP = false, ESPInfo = true, ESPMax = 300, VaultESP = false, VaultAuto = false,
}
local CFG = "ZentynalFightInATown.json"
pcall(function()
    local t = HttpService:JSONDecode(readfile(CFG))
    for k, v in pairs(t) do if S[k] ~= nil and type(v) ~= "boolean" and type(S[k]) == type(v) then S[k] = v end end
end)
local function save() pcall(function() writefile(CFG, HttpService:JSONEncode(S)) end) end

-- ═══ WINDOW ═══
local Window = Hub.Create({ Game = "Fight in a Town" })

local function notify(title, text)
    pcall(function()
        Window:Notify({ Title = title, Content = text, Duration = 5 })
    end)
end

-- ═══ UI HELPERS (all state lives in S, so logic never reads the library) ═══
local function toggle(sec, name, key, desc, cb)
    sec:Toggle({
        Text = name,
        Default = S[key],
        Callback = function(v)
            if type(v) ~= "boolean" then return end
            S[key] = v
            if cb then pcall(cb, v) end
        end,
    })
    if desc then sec:Label(desc) end
end
local function slider(sec, name, key, min, max, step, cb)
    sec:Slider({
        Text = name, Min = min, Max = max, Default = S[key], Increment = step,
        Format = (step >= 1) and "%d" or "%s",
        Callback = function(v)
            v = tonumber(v)
            if not v then return end
            S[key] = v save()
            if cb then pcall(cb, v) end
        end,
    })
end

-- ═══ HELPERS ═══
local function req(obj)
    if not obj then return nil end
    local ok, res = pcall(require, obj)
    return ok and res or nil
end

local function getModule(name)
    for _, root in { lp:WaitForChild("PlayerScripts"), RS } do
        local found = root:FindFirstChild(name, true)
        if found and found:IsA("ModuleScript") then
            return require(found)
        end
    end
    return nil
end

local function hasConstants(fn, list)
    local ok, consts = pcall(debug.getconstants, fn)
    if not ok or type(consts) ~= "table" then return false end
    for _, t in list do
        if not table.find(consts, t) then return false end
    end
    return true
end

-- Per-feature state tables (active flag + saved originals + one-shot hook guards)
local FState = {
    AntiHitSlow   = { active = false, saved = {}, hookedBreakSprint = false, hookedBarSprint = false },
    AntiKnockback = { active = false, saved = {}, hookedKnock = false, hookedKnocked = false, sweepDone = false },
    AntiStun      = { active = false, saved = {}, hookedStun = false, hookedIsStunned = false, sweepDone = false, heartbeat = nil },
    FastAttack    = { active = false, saved = {}, hookedPunch = false },
    Movement      = { active = false, saved = nil },
}

---------------------------------------------------------------- ANTI HIT SLOW
local function AntiHitSlowStart()
    local St = FState.AntiHitSlow
    if St.active then return end
    St.active = true

    local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
    local MovementController = getModule("MovementController")

    if Config.Combat then
        if setreadonly then setreadonly(Config.Combat, false) end
        St.saved.StopsSprint = Config.Combat.StopsSprint
        St.saved.NoSprint = Config.Combat.NoSprint
        Config.Combat.StopsSprint = false
        Config.Combat.NoSprint = 0
    end
    if MovementController then
        if type(MovementController.breakSprint) == "function" and not St.hookedBreakSprint then
            St.hookedBreakSprint = true
            local orig
            orig = hookfunction(MovementController.breakSprint, function(...)
                if St.active then return end
                return orig(...)
            end)
        end
        if type(MovementController.barSprint) == "function" and not St.hookedBarSprint then
            St.hookedBarSprint = true
            local orig
            orig = hookfunction(MovementController.barSprint, function(...)
                if St.active then return end
                return orig(...)
            end)
        end
    end
end

local function AntiHitSlowStop()
    local St = FState.AntiHitSlow
    if not St.active then return end
    St.active = false
    local ok, Config = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if ok and Config and Config.Combat then
        if St.saved.StopsSprint ~= nil then Config.Combat.StopsSprint = St.saved.StopsSprint end
        if St.saved.NoSprint ~= nil then Config.Combat.NoSprint = St.saved.NoSprint end
    end
end

---------------------------------------------------------------- ANTI KNOCKBACK
local function AntiKnockbackStart()
    local St = FState.AntiKnockback
    if St.active then return end
    St.active = true

    local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
    local CombatController = getModule("CombatController")
    local MovementController = getModule("MovementController")
    local TrickController = getModule("TrickController")
    local CharRep = getModule("CharacterReplicationController")

    if Config.Combat and Config.Combat.Push then
        if setreadonly then setreadonly(Config.Combat.Push, false) end
        if not St.saved.Push then
            St.saved.Push = {
                Light = Config.Combat.Push.Light,
                Head = Config.Combat.Push.Head,
                Heavy = Config.Combat.Push.Heavy,
                HeavyHead = Config.Combat.Push.HeavyHead,
            }
        end
        Config.Combat.Push.Light = 0
        Config.Combat.Push.Head = 0
        Config.Combat.Push.Heavy = 0
        Config.Combat.Push.HeavyHead = 0
    end

    if CombatController and type(CombatController.knock) == "function" and not St.hookedKnock then
        St.hookedKnock = true
        local orig
        orig = hookfunction(CombatController.knock, function(...)
            if St.active then return false end
            return orig(...)
        end)
    end
    if TrickController and type(TrickController.knocked) == "function" and not St.hookedKnocked then
        St.hookedKnocked = true
        local orig
        orig = hookfunction(TrickController.knocked, function(...)
            if St.active then return end
            return orig(...)
        end)
    end

    -- One-time sweep; hooks stay installed but no-op when St.active is false
    if not St.sweepDone then
        St.sweepDone = true
        for _, v in getgc(false) do
            if type(v) == "function" and islclosure(v) and not isexecutorclosure(v) then
                if hasConstants(v, { "HeavyHit", "HeadHit", "Concussion", "dizzy", "stumble" }) then
                    local oldOnHit
                    oldOnHit = hookfunction(v, function(pkt, ...)
                        if not St.active then return oldOnHit(pkt, ...) end
                        local char = lp.Character
                        local root = char and char:FindFirstChild("HumanoidRootPart")
                        local localEnt = CharRep and CharRep.getLocal and CharRep.getLocal()
                        local isMe = pkt and localEnt and pkt.target == localEnt.id
                        local savedVel = (isMe and root) and root.AssemblyLinearVelocity or nil
                        local res = oldOnHit(pkt, ...)
                        if isMe then
                            local info = debug.getinfo(oldOnHit)
                            for i = 1, (info and info.nups or 0) do
                                local uv = debug.getupvalue(oldOnHit, i)
                                if type(uv) == "table" and uv.till ~= nil and uv.speed ~= nil and type(uv.drive) == "table" then
                                    if MovementController and MovementController.dash == uv.drive then
                                        MovementController.dash = nil
                                    end
                                    debug.setupvalue(oldOnHit, i, nil)
                                    if root and savedVel then
                                        root.AssemblyLinearVelocity = Vector3.new(savedVel.X, root.AssemblyLinearVelocity.Y, savedVel.Z)
                                    end
                                end
                            end
                        end
                        return res
                    end)
                end
            end
        end
    end
end

local function AntiKnockbackStop()
    local St = FState.AntiKnockback
    if not St.active then return end
    St.active = false
    local ok, Config = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if ok and Config and Config.Combat and Config.Combat.Push and St.saved.Push then
        for k, v in pairs(St.saved.Push) do
            Config.Combat.Push[k] = v
        end
    end
end

---------------------------------------------------------------- ANTI STUN WEAVE
local function AntiStunStart()
    local St = FState.AntiStun
    if St.active then return end
    St.active = true

    local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
    local CombatController = getModule("CombatController")
    local MovementController = getModule("MovementController")
    local CombatEffects = getModule("CombatEffects")

    if Config.Combat and Config.Combat.Weave then
        if setreadonly then setreadonly(Config.Combat.Weave, false) end
        if not St.saved.Weave then
            St.saved.Weave = {
                Stun = Config.Combat.Weave.Stun,
                Slow = Config.Combat.Weave.Slow,
            }
        end
        Config.Combat.Weave.Stun = 0
        Config.Combat.Weave.Slow = 1
    end

    if CombatEffects and type(CombatEffects.stun) == "function" and not St.hookedStun then
        St.hookedStun = true
        local orig
        orig = hookfunction(CombatEffects.stun, function(...)
            if St.active then return end
            return orig(...)
        end)
    end
    if CombatController and type(CombatController.isStunned) == "function" and not St.hookedIsStunned then
        St.hookedIsStunned = true
        local orig
        orig = hookfunction(CombatController.isStunned, function(...)
            if St.active then return false end
            return orig(...)
        end)
    end

    if not St.sweepDone then
        St.sweepDone = true
        for _, v in getgc(false) do
            if type(v) == "function" and islclosure(v) and not isexecutorclosure(v) then
                if hasConstants(v, { "Weave", "Stun", "Slow", "stun", "hits", "CameraShake" })
                    or hasConstants(v, { "slowUntil", "holding", "Weave", "Stun", "Slow" }) then
                    local orig
                    orig = hookfunction(v, function(...)
                        if St.active then return end
                        return orig(...)
                    end)
                end
            end
        end
    end

    if MovementController then
        if not St.heartbeat then
            St.heartbeat = RunService.Heartbeat:Connect(function()
                if not St.active then return end
                if MovementController.slow ~= 1 then MovementController.slow = 1 end
            end)
        end
        MovementController.slow = 1
    end
end

local function AntiStunStop()
    local St = FState.AntiStun
    if not St.active then return end
    St.active = false
    local ok, Config = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if ok and Config and Config.Combat and Config.Combat.Weave and St.saved.Weave then
        Config.Combat.Weave.Stun = St.saved.Weave.Stun
        Config.Combat.Weave.Slow = St.saved.Weave.Slow
    end
    if St.heartbeat then
        St.heartbeat:Disconnect()
        St.heartbeat = nil
    end
end

---------------------------------------------------------------- FAST ATTACK
local function FastAttackStart()
    local St = FState.FastAttack
    if St.active then return end
    St.active = true

    local getupvalues = debug.getupvalues or getupvalues
    local setupvalue = debug.setupvalue or setupvalue
    local setro = setreadonly or (make_writeable and function(tbl, ro)
        if not ro then make_writeable(tbl) end
    end)

    local CombatController = getModule("CombatController")
    local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
    local Styles = require(RS:WaitForChild("Shared"):WaitForChild("Styles"))

    if not St.saved.Out then
        St.saved.Out = Config.Combat.Out
        St.saved.Light = { Next = Config.Combat.Light.Next, Rest = Config.Combat.Light.Rest }
        St.saved.Heavy = { Next = Config.Combat.Heavy.Next, Rest = Config.Combat.Heavy.Rest }
        St.saved.StyleSpeeds = {}
        for i, style in ipairs(Styles.List) do
            if style.stats then St.saved.StyleSpeeds[i] = style.stats.Speed end
        end
    end

    if setro then
        pcall(function()
            setro(Config.Combat, false)
            Config.Combat.Out = 0
            setro(Config.Combat.Light, false)
            Config.Combat.Light.Next = S.FA_LightNext
            Config.Combat.Light.Rest = S.FA_LightRest
            setro(Config.Combat.Heavy, false)
            Config.Combat.Heavy.Next = S.FA_HeavyNext
            Config.Combat.Heavy.Rest = S.FA_HeavyRest
            for _, style in ipairs(Styles.List) do
                if style.stats then
                    setro(style.stats, false)
                    style.stats.Speed = math.max(style.stats.Speed or 1, S.FA_Speed)
                end
            end
        end)
    end

    if getupvalues and type(CombatController.punch) == "function" and not St.hookedPunch then
        St.hookedPunch = true
        local punchFn
        for _, v in pairs(getupvalues(CombatController.punch)) do
            if type(v) == "function" then punchFn = v break end
        end
        if punchFn then
            local oldPunch
            oldPunch = hookfunction(punchFn, function(...)
                local res = { oldPunch(...) }
                if not St.active then return table.unpack(res) end
                local now = os.clock()
                local lr = S.FA_LightRest
                for i, v in pairs(getupvalues(oldPunch)) do
                    if type(v) == "number" and v > now + 0.23 and v < now + 5 then
                        pcall(setupvalue, oldPunch, i, now + lr)
                    end
                end
                return table.unpack(res)
            end)
        end
    end
end

local function FastAttackStop()
    local St = FState.FastAttack
    if not St.active then return end
    St.active = false
    local ok, Config = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    local ok2, Styles = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Styles"))
    if ok and Config and Config.Combat then
        if St.saved.Out ~= nil then Config.Combat.Out = St.saved.Out end
        if St.saved.Light then
            Config.Combat.Light.Next = St.saved.Light.Next
            Config.Combat.Light.Rest = St.saved.Light.Rest
        end
        if St.saved.Heavy then
            Config.Combat.Heavy.Next = St.saved.Heavy.Next
            Config.Combat.Heavy.Rest = St.saved.Heavy.Rest
        end
    end
    if ok2 and Styles and St.saved.StyleSpeeds then
        for i, spd in pairs(St.saved.StyleSpeeds) do
            if Styles.List[i] and Styles.List[i].stats then
                Styles.List[i].stats.Speed = spd
            end
        end
    end
end

---------------------------------------------------------------- ANTI LAG
local function AntiLagStart()
    if type(GENV.__AntiLagStop) == "function" then pcall(GENV.__AntiLagStop) end
    local conns = {}
    local function track(c) table.insert(conns, c) return c end

    local sharedFolder = RS:FindFirstChild("Shared")
    local cfg = sharedFolder and req(sharedFolder:FindFirstChild("Config"))
    local clientDir = lp:WaitForChild("PlayerScripts"):WaitForChild("Client")
    local modulesDir = clientDir:FindFirstChild("Modules")
    local settingsMod = modulesDir and req(modulesDir:FindFirstChild("ClientSettings"))
    local fxMod = modulesDir and req(modulesDir:FindFirstChild("CombatEffects"))

    if settingsMod and type(settingsMod.set) == "function" then
        local function setOpt(k, v)
            if not settingsMod.has or settingsMod.has(k) then pcall(settingsMod.set, k, v) end
        end
        setOpt("Shadows", "Off")
        setOpt("Blood", false)
        setOpt("MotionBlur", false)
        setOpt("CameraShake", false)

        local destQuality = "Low"
        if cfg and cfg.Destruction and type(cfg.Destruction.Quality) == "table" then
            local bestScore = math.huge
            for name, info in pairs(cfg.Destruction.Quality) do
                if name == "Off" or name == "None" then destQuality = name break end
                local score = math.huge
                if type(info) == "table" then
                    score = info.Pieces or info.Max or info.Budget or math.huge
                elseif type(info) == "number" then
                    score = info
                end
                if type(score) == "number" and score < bestScore then
                    bestScore = score
                    destQuality = name
                end
            end
        end
        setOpt("Destruction", destQuality)
    end

    local restoredFx = {}
    if type(fxMod) == "table" then
        local setro = setreadonly or (make_writeable and function(t, ro)
            if ro then if make_readonly then make_readonly(t) end else make_writeable(t) end
        end)
        if table.isfrozen and table.isfrozen(fxMod) and setro then pcall(setro, fxMod, false) end
        local noop = function() end
        for _, fnName in ipairs({ "blood", "dust", "trail", "mark", "killLine", "flash", "jolt" }) do
            if type(fxMod[fnName]) == "function" then
                restoredFx[fnName] = fxMod[fnName]
                pcall(function() fxMod[fnName] = noop end)
            end
        end
    end

    local vfxFolders = { Rubble = true, FlightEffects = true, SpeedEffects = true, DeadlyDragLimbs = true }
    if cfg and cfg.Destruction and type(cfg.Destruction.PREVIEW) == "string" then
        vfxFolders[cfg.Destruction.PREVIEW] = true
    end

    local function clearFolder(folder)
        for _, child in ipairs(folder:GetChildren()) do pcall(child.Destroy, child) end
        track(folder.ChildAdded:Connect(function(child) task.defer(pcall, child.Destroy, child) end))
    end
    for _, child in ipairs(Workspace:GetChildren()) do
        if vfxFolders[child.Name] then clearFolder(child) end
    end
    track(Workspace.ChildAdded:Connect(function(child)
        if vfxFolders[child.Name] then clearFolder(child) end
    end))

    local function stripInstance(inst)
        if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam")
            or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
            inst.Enabled = false
        elseif inst:IsA("BasePart") then
            inst.CastShadow = false
        elseif inst:IsA("Light") then
            inst.Shadows = false
        elseif inst:IsA("BloomEffect") or inst:IsA("BlurEffect")
            or inst:IsA("DepthOfFieldEffect") or inst:IsA("SunRaysEffect") then
            inst.Enabled = false
        end
    end

    pcall(function() Lighting.GlobalShadows = false Lighting.FogEnd = 9e9 end)
    pcall(function()
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then terrain.Decoration = false end
    end)
    for _, d in ipairs(Lighting:GetDescendants()) do stripInstance(d) end
    for _, d in ipairs(Workspace:GetDescendants()) do stripInstance(d) end
    track(Lighting.DescendantAdded:Connect(stripInstance))
    track(Workspace.DescendantAdded:Connect(stripInstance))

    GENV.__AntiLagStop = function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        if type(fxMod) == "table" then
            for fnName, orig in pairs(restoredFx) do
                pcall(function() fxMod[fnName] = orig end)
            end
        end
        GENV.__AntiLagStop = nil
    end
end

---------------------------------------------------------------- AUTO AIM HEAD (no getgc sweep -> no lag)
local function AimHeadStart()
    if type(GENV.__DirectHeadAimStop) == "function" then pcall(GENV.__DirectHeadAimStop) end

    local sharedFolder = RS:WaitForChild("Shared")
    local cfg = req(sharedFolder:WaitForChild("Config"))
    local controllers = lp:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers")
    local cmb = req(controllers:WaitForChild("CombatController"))
    local crc = req(controllers:WaitForChild("CharacterReplicationController"))
    local mvc = req(controllers:FindFirstChild("MovementController"))
    local rdc = req(controllers:FindFirstChild("RagdollController"))

    if not cfg or not cfg.Combat or not cmb or not crc then return end
    if not (debug and debug.getupvalues and debug.setupvalue) then return end

    local active = true
    local cmc = cfg.Combat
    local reach = (GENV.ZFiatBase and GENV.ZFiatBase[1]) or cmc.Reach or 5.6
    local neckOff = cmc.Neck or 1.1
    local maxPitch = math.rad(cmc.Pitch or 50)
    local aimDist = reach * 0.6
    local shiftOffY = cfg.Movement and cfg.Movement.ShiftLock and cfg.Movement.ShiftLock.Offset and cfg.Movement.ShiftLock.Offset.Y or 0
    local safeTag = cfg.SafeZones and cfg.SafeZones.Tag or "Safe"
    local protTag = cfg.Protection and cfg.Protection.Tag or "Protected"

    local getUps = debug.getupvalues
    local setUp = debug.setupvalue
    local getInfo = debug.info
    local upId = debug.upvalueid

    local function isAimFunc(fn)
        if type(fn) ~= "function" then return false end
        local ok, ups = pcall(getUps, fn)
        if not ok or type(ups) ~= "table" then return false end
        local a, b, c, d, e = false, false, false, false, false
        for _, v in pairs(ups) do
            if v == cmc then a = true
            elseif v == crc then b = true
            elseif v == UserInputService then c = true
            elseif v == Workspace then d = true
            elseif type(v) == "number" and math.abs(v - aimDist) < 1e-4 then e = true
            end
        end
        if not (a and b and c and d and e) then return false end
        local name = getInfo and getInfo(fn, "n")
        if name == "aim" then return true end
        if mvc then
            for _, v in pairs(ups) do if v == mvc then return true end end
        end
        return false
    end

    local origAim, visited = nil, {}
    local function scanForAim(fn)
        if type(fn) ~= "function" or visited[fn] then return end
        visited[fn] = true
        if isAimFunc(fn) then origAim = fn return end
        local ok, ups = pcall(getUps, fn)
        if not ok or type(ups) ~= "table" then return end
        for _, v in pairs(ups) do
            if type(v) == "function" and not visited[v] then
                scanForAim(v)
                if origAim then return end
            end
        end
    end

    for _, v in pairs(cmb) do
        if type(v) == "function" then
            scanForAim(v)
            if origAim then break end
        end
    end
    if not origAim then
        warn("[Aim head] aim function not found")
        return
    end

    local pitchIdx
    local aimUps = getUps(origAim)
    if upId and type(cmb.inspect) == "function" then
        local inspectUps = getUps(cmb.inspect)
        for i, v in pairs(aimUps) do
            if type(v) == "number" then
                local idA = upId(origAim, i)
                for j, iv in pairs(inspectUps) do
                    if type(iv) == "number" and upId(cmb.inspect, j) == idA then pitchIdx = i break end
                end
            end
            if pitchIdx then break end
        end
    end
    if not pitchIdx and type(cmb.inspect) == "function" then
        local okIns, ins = pcall(cmb.inspect)
        local curPitch = okIns and type(ins) == "table" and type(ins.aimPitch) == "number" and math.rad(ins.aimPitch) or 0
        for i, v in pairs(aimUps) do
            if type(v) == "number" and math.abs(v - aimDist) > 1e-4
                and math.abs(v - shiftOffY) > 1e-4 and math.abs(v - curPitch) < 1e-3 then
                pitchIdx = i
                break
            end
        end
    end

    local function validTarget(mdl)
        if not mdl or not mdl.Parent or mdl == lp.Character then return false end
        if mdl:HasTag(safeTag) or mdl:HasTag(protTag) then return false end
        local hum = mdl:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return false end
        if rdc and type(rdc.isDown) == "function" then
            local okD, down = pcall(rdc.isDown, mdl)
            if okD and down then return false end
        end
        return true
    end

    local nearSq = (reach + 7) * (reach + 7)
    local function headTarget(origin)
        local bestPos, bestDist = nil, reach + 4.5
        local ok, list = pcall(crc.getRemotes)
        if not ok or type(list) ~= "table" then return nil end
        for _, rem in pairs(list) do
            if rem.x then
                local dx, dy, dz = rem.x - origin.X, rem.y - origin.Y, rem.z - origin.Z
                if dx * dx + dy * dy + dz * dz <= nearSq then
                    local mdl = rem.model
                    if validTarget(mdl) then
                        local head = mdl:FindFirstChild("Head")
                        local aimPos = head and head.Position or Vector3.new(rem.x, rem.y + math.max(neckOff + 0.65, 1.55), rem.z)
                        local d = (aimPos - origin).Magnitude
                        if d < bestDist then bestDist = d bestPos = aimPos end
                    end
                end
            end
        end
        return bestPos
    end

    local cacheAt, cachePos = 0, nil
    local lastPitch, lastSet = nil, 0

    local function hookedAim(origin)
        if not active then lastPitch = nil return origAim(origin) end
        local now = os.clock()
        if now - cacheAt >= 0.1 then
            cacheAt = now
            cachePos = headTarget(origin)
        end
        local targetPos = cachePos
        if not targetPos then lastPitch = nil return origAim(origin) end

        local delta = targetPos - origin
        local flat = Vector3.new(delta.X, 0, delta.Z)
        local flatDist = flat.Magnitude
        local flatDir
        if flatDist > 0.05 then
            flatDir = flat.Unit
        else
            local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            local lv = root and root.CFrame.LookVector or Vector3.new(0, 0, 1)
            local f = Vector3.new(lv.X, 0, lv.Z)
            flatDir = f.Magnitude > 0.01 and f.Unit or Vector3.new(0, 0, 1)
        end
        local pitch = math.clamp(math.atan2(delta.Y, math.max(flatDist, 0.1)), -maxPitch, maxPitch)
        if pitchIdx and (not lastPitch or math.abs(pitch - lastPitch) > 0.002 or now - lastSet > 0.25) then
            lastPitch = pitch
            lastSet = now
            pcall(setUp, origAim, pitchIdx, pitch)
        end
        return flatDir * math.cos(pitch) + Vector3.new(0, math.sin(pitch), 0)
    end

    local patched, seen = {}, {}
    local function replaceRef(fn)
        if type(fn) ~= "function" or seen[fn] or fn == hookedAim then return end
        seen[fn] = true
        local ok, ups = pcall(getUps, fn)
        if not ok or type(ups) ~= "table" then return end
        for idx, val in pairs(ups) do
            if val == origAim then
                if pcall(setUp, fn, idx, hookedAim) then
                    table.insert(patched, { fn = fn, idx = idx })
                end
            elseif type(val) == "function" and not seen[val] then
                replaceRef(val)
            end
        end
    end

    -- Only patch refs inside cmb. No getgc sweep = no lag.
    for _, v in pairs(cmb) do
        if type(v) == "function" then replaceRef(v) end
    end

    if #patched == 0 then
        warn("[Aim head] no refs patched, head aim not active")
        return
    end

    GENV.__DirectHeadAimStop = function()
        active = false
        for _, item in ipairs(patched) do
            pcall(setUp, item.fn, item.idx, origAim)
        end
        GENV.__DirectHeadAimStop = nil
    end
end

---------------------------------------------------------------- AUTO DODGE
local DodgeStarted = false
local RAD = S.DodgeRadius

local function AutoDodgeStart()
    local SWM, SWH = false, false
    local FMN, BIA, MRG, GOF, KND = 0.2, 0.5, 0.0, 0.0, 3

    local KNW = {
        ["Basic"] = true, ["Martial Artist"] = true, ["Skilled Fighter"] = true,
        ["Peak A Boo"] = true, ["Street Fighter"] = true, ["Kung Fu"] = true,
    }
    local DIRS = {
        ["Street Fighter"] = { M1 = { [4] = "back" }, Heavy = { [2] = "back" } },
        ["Martial Artist"] = { Heavy = { [2] = "back" } },
    }
    local DIR = { left = 1, right = 2, back = 3 }
    local KNM = { [1] = "M1", [2] = "Heavy" }

    local shr = RS:WaitForChild("Shared")
    local sty = req(shr:WaitForChild("Styles"))
    local cfg = req(shr:WaitForChild("Config"))
    local pdt = req(shr:FindFirstChild("PlayerData"))
    local ctl = lp:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers")
    local cmb = req(ctl:WaitForChild("CombatController"))
    local crc = req(ctl:WaitForChild("CharacterReplicationController"))
    if not sty or not cmb or not crc then return end

    local wvc = cfg and cfg.Combat and cfg.Combat.Weave or {}
    local TIM = wvc.Time or 0.25
    local grb = cfg and cfg.Combat and cfg.Combat.Grab or {}

    local function gGrb(knd)
        if knd == 2 then
            local win = grb.Dive and grb.Dive.Window
            return win and win[1] or 0.199
        end
        local win = grb.Window
        return win and win[1] or 0.2
    end

    local function fRem()
        local pkt = req(shr:FindFirstChild("Packets"))
        if pkt and pkt.CombatSwung then return pkt end
        local cdc = RS:FindFirstChild("CharacterCodec", true)
        while not cdc do
            task.wait(0.5)
            cdc = RS:FindFirstChild("CharacterCodec", true)
        end
        for _, mod in cdc.Parent:GetChildren() do
            if mod:IsA("ModuleScript") and mod ~= cdc and mod.Name ~= "Config" then
                local res = req(mod)
                if type(res) == "table" and res.CombatSwung then return res end
            end
        end
        return nil
    end

    local function gPng()
        local suc, val = pcall(function() return STA.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        if suc and type(val) == "number" then return val / 1000 end
        return 0.08
    end
    local function gRt(plr) return plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") end
    local function gMdl(id)
        local suc, res = pcall(crc.getModel, id)
        return suc and res or nil
    end
    local function gMe()
        local suc, res = pcall(crc.getLocal)
        if suc and res then return res.id end
        return nil
    end
    local function gPos(id, mdl)
        local suc, rem = pcall(crc.getRemote, id)
        if suc and rem and rem.x then return Vector3.new(rem.x, rem.y, rem.z) end
        local rot = mdl and mdl:FindFirstChild("HumanoidRootPart")
        return rot and rot.Position or nil
    end
    local function gSty(plr)
        local nam = nil
        if pdt and pdt.get then
            local suc, res = pcall(pdt.get, plr, "Style")
            if suc then nam = res end
        end
        if not nam then
            local dat = plr:FindFirstChild("Data")
            local val = dat and dat:FindFirstChild("Style")
            if val then nam = val.Value end
        end
        if nam and sty.exists(nam) then return nam end
        return sty.Default
    end
    local function isFcg(mdl, apos)
        if not S.DodgeFacing then return true end
        local mrt = gRt(lp)
        local rot = mdl:FindFirstChild("HumanoidRootPart")
        if not mrt or not rot then return false end
        local dir = mrt.Position - apos
        if dir.Magnitude < 0.01 then return true end
        return rot.CFrame.LookVector:Dot(dir.Unit) >= FMN
    end
    local function inRng(apos, ext)
        local mrt = gRt(lp)
        if not mrt or not apos then return false end
        return (apos - mrt.Position).Magnitude <= RAD + ext
    end
    local function gStarts(stl, knm, idx)
        local ent = sty.get(stl) or sty.get(sty.Default)
        local wns = ent.windows[knm]
        local lst = wns and (wns[idx] or wns[#wns])
        local spd = math.max(ent.stats.Speed or 1, 0.2)
        local res = {}
        if not lst then return res end
        for pos = 1, #lst, 2 do table.insert(res, lst[pos] / spd) end
        return res
    end
    local function sFrI(idx, swp)
        local odd = (idx % 2) == 1
        if swp then odd = not odd end
        return odd and 1 or 2
    end
    local function gDir(stl, knm, idx, swp)
        local ovr = DIRS[stl] and DIRS[stl][knm] and DIRS[stl][knm][idx]
        if ovr then return DIR[ovr] end
        local mov = sty.moveOf(stl, knm, idx)
        if mov and (mov.lunge or mov.finish) then return 3 end
        if not KNW[stl] and mov and mov.knock then
            local kno = mov.knock
            if kno.way == "Away" and (kno.distance or 0) >= KND then return 3 end
        end
        return sFrI(idx, swp)
    end
    local function pickWay(way, apos)
        local mode = S.DodgeDir
        if mode == "Left" then return 1 elseif mode == "Right" then return 2 elseif mode == "Back" then return 3 end
        if mode ~= "Smart" then return way end
        local mrt = gRt(lp)
        if not mrt or not apos then return way end
        local away = Vector3.new(mrt.Position.X - apos.X, 0, mrt.Position.Z - apos.Z)
        away = away.Magnitude > 0.01 and away.Unit or -mrt.CFrame.LookVector
        local cf = mrt.CFrame
        local dirs = { -cf.RightVector, cf.RightVector, -cf.LookVector }
        local straight = way == 3
        local best, score = way, -math.huge
        for w, v in ipairs(dirs) do
            v = Vector3.new(v.X, 0, v.Z)
            if v.Magnitude > 0.01 then
                local a = v.Unit:Dot(away)
                local sc = straight and a or (1 - math.abs(a)) + a * 0.5
                if sc > score then best, score = w, sc end
            end
        end
        return best
    end
    -- hitAt = estimated time the attack lands; used to retry while the weave is on cooldown or blocked
    local function dge(way, hitAt)
        if not S.AutoDodge then return end
        local okI, ins = pcall(cmb.inspect)
        local cd = (okI and type(ins) == "table" and tonumber(ins.weaveReady)) or 0
        if cd > 0 then
            if hitAt and os.clock() + cd < hitAt - 0.02 then
                task.delay(cd + 0.01, function() dge(way, hitAt) end)
            end
            return
        end
        if not cmb.canAct() then
            if hitAt and os.clock() < hitAt - 0.03 then
                task.delay(1 / 60, function() dge(way, hitAt) end)
            end
            return
        end
        pcall(cmb.weave, way)
    end
    local function sched(apos, lst, way, off)
        local png = gPng()
        way = pickWay(way, apos)
        local offset = off + (S.DodgeOffset or 0) / 1000
        for _, tim in lst do
            local wtt = tim - TIM * BIA - png - offset
            local hitAt = os.clock() + tim - png
            if wtt <= 0 then
                dge(way, hitAt)
            else
                task.delay(wtt, function()
                    if inRng(apos, 3) then dge(way, hitAt) end
                end)
            end
        end
    end

    local lEv = {}
    local function dup(key)
        local now = os.clock()
        local lst = lEv[key]
        lEv[key] = now
        return lst ~= nil and now - lst < 0.05
    end

    local rms = fRem()
    if not rms then return end

    rms.CombatSwung:listen(function(dat)
        if not S.AutoDodge then return end
        local me = gMe()
        if me and dat.entity == me then return end
        local knm = KNM[dat.kind]
        if not knm then return end
        if (knm == "M1" and not S.DodgeM1) or (knm == "Heavy" and not S.DodgeHeavy) then return end
        local mdl = gMdl(dat.entity)
        if not mdl then return end
        local plr = Players:GetPlayerFromCharacter(mdl)
        if plr == lp then return end
        local apos = gPos(dat.entity, mdl)
        if not apos or not inRng(apos, 0) or not isFcg(mdl, apos) then return end
        if dup(tostring(dat.entity) .. knm .. dat.index .. tostring(dat.pitch)) then return end
        local stl = plr and gSty(plr) or sty.Default
        local way = gDir(stl, knm, dat.index, dat.kind == 1 and SWM or SWH)
        sched(apos, gStarts(stl, knm, dat.index), way, MRG)
    end)

    rms.GrabTried:listen(function(dat)
        if not S.AutoDodge or not S.DodgeGrab then return end
        local me = gMe()
        if me and dat.id == me then return end
        local mdl = gMdl(dat.id)
        if not mdl then return end
        if Players:GetPlayerFromCharacter(mdl) == lp then return end
        local apos = gPos(dat.id, mdl)
        if not apos or not inRng(apos, 0) or not isFcg(mdl, apos) then return end
        if dup("grab" .. tostring(dat.id)) then return end
        sched(apos, { gGrb(dat.kind) }, 3, GOF)
    end)
end

---------------------------------------------------------------- FREE TRICK PASS
local function FreeTrickPassStart()
    if type(GENV.__FreeTrickPassCleanup) == "function" then
        pcall(GENV.__FreeTrickPassCleanup)
    end

    local function unfreeze(tbl)
        if type(tbl) ~= "table" then return end
        if setreadonly then pcall(setreadonly, tbl, false) end
        if make_writeable then pcall(make_writeable, tbl) end
    end

    local function findModule(name)
        local ps = lp:FindFirstChild("PlayerScripts")
        local shr = RS:FindFirstChild("Shared")
        for _, root in { ps, shr, RS } do
            if root then
                local found = root:FindFirstChild(name, true)
                if found and found:IsA("ModuleScript") then
                    return req(found)
                end
            end
        end
        return nil
    end

    local shr = RS:WaitForChild("Shared")
    local cfgMod = req(shr:FindFirstChild("Config"))
    local ctl = lp:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers")
    local mcMod = req(ctl:FindFirstChild("MovementController"))

    local Passes = findModule("Passes")
    if not Passes or type(Passes.owns) ~= "function" then
        warn("[FreeTrickPass] Passes module not found")
        return
    end

    local trickPass = cfgMod and cfgMod.Movement and cfgMod.Movement.Tricks and cfgMod.Movement.Tricks.Pass
    if not trickPass then
        warn("[FreeTrickPass] Tricks.Pass config not found")
        return
    end

    local getups = debug.getupvalues or getupvalues
    unfreeze(Passes)

    local origOwns = GENV.__FreeTrickPassOrigOwns or Passes.owns
    GENV.__FreeTrickPassOrigOwns = origOwns
    GENV.__FreeTrickPassId = trickPass
    GENV.__FreeTrickPassActive = true

    if type(hookfunction) == "function" then
        if not GENV.__FreeTrickPassHooked then
            local okHook, oldFn = pcall(hookfunction, origOwns, function(id, ...)
                if GENV.__FreeTrickPassActive and id == GENV.__FreeTrickPassId then
                    return true
                end
                return GENV.__FreeTrickPassOrigOwns(id, ...)
            end)
            if okHook and type(oldFn) == "function" then
                origOwns = oldFn
                GENV.__FreeTrickPassOrigOwns = oldFn
                GENV.__FreeTrickPassHooked = true
            else
                Passes.owns = function(id, ...)
                    if GENV.__FreeTrickPassActive and id == GENV.__FreeTrickPassId then
                        return true
                    end
                    return origOwns(id, ...)
                end
            end
        end
    else
        Passes.owns = function(id, ...)
            if GENV.__FreeTrickPassActive and id == GENV.__FreeTrickPassId then
                return true
            end
            return origOwns(id, ...)
        end
    end

    local function applyTrickPass()
        if not GENV.__FreeTrickPassActive then return end
        if getups then
            local okUps, ups = pcall(getups, origOwns)
            if okUps and type(ups) == "table" then
                for _, uv in pairs(ups) do
                    if type(uv) == "table" then
                        unfreeze(uv)
                        uv[trickPass] = true
                    end
                end
            end
            if type(Passes.observe) == "function" then
                local okObs, obsUps = pcall(getups, Passes.observe)
                if okObs and type(obsUps) == "table" then
                    for _, tbl in pairs(obsUps) do
                        if type(tbl) == "table" and type(tbl[trickPass]) == "table" then
                            for _, cb in pairs(tbl[trickPass]) do
                                if type(cb) == "function" then
                                    pcall(cb, true)
                                end
                            end
                        end
                    end
                end
            end
        end
        if Passes.changed and type(Passes.changed.Fire) == "function" then
            pcall(function()
                Passes.changed:Fire(trickPass, true)
            end)
        end
        local curMC = mcMod or findModule("MovementController")
        if curMC then
            unfreeze(curMC)
            curMC.tricksLocked = false
            if type(curMC.touchRefresh) == "function" then
                pcall(curMC.touchRefresh)
            end
        end
    end

    applyTrickPass()

    local charConn = lp.CharacterAdded:Connect(function()
        task.wait(0.25)
        applyTrickPass()
    end)

    GENV.__FreeTrickPassCleanup = function()
        GENV.__FreeTrickPassActive = false
        if charConn then
            pcall(function() charConn:Disconnect() end)
        end
        if not GENV.__FreeTrickPassHooked and Passes then
            pcall(function()
                unfreeze(Passes)
                Passes.owns = origOwns
            end)
        end
    end
end

---------------------------------------------------------------- SHARED (config, field setter, dropdown helper)
local ConfigMod = req(RS:WaitForChild("Shared"):WaitForChild("Config"))
local SharedF = RS:WaitForChild("Shared")

local function setField(t, k, v)
    if type(t) ~= "table" or t[k] == v then return end
    pcall(function()
        local frozen = table.isfrozen and table.isfrozen(t)
        if frozen and setreadonly then setreadonly(t, false) end
        t[k] = v
        if frozen and setreadonly then setreadonly(t, true) end
    end)
end

local function dropdown(sec, name, key, options, cb)
    sec:Dropdown({
        Text = name, Options = options, Default = S[key],
        Callback = function(v)
            if type(v) ~= "string" then return end
            S[key] = v save()
            if cb then pcall(cb, v) end
        end,
    })
end

---------------------------------------------------------------- HITBOX EXTENDER
local CombatCfg = ConfigMod and ConfigMod.Combat
if CombatCfg and not GENV.ZFiatBase then GENV.ZFiatBase = { CombatCfg.Reach, CombatCfg.Radius } end

local function applyHitbox()
    local b = GENV.ZFiatBase
    if not (CombatCfg and b and b[1] ~= nil) then return end
    setField(CombatCfg, "Reach", b[1] + (S.Hitbox and S.HitReach or 0))
    if b[2] ~= nil then setField(CombatCfg, "Radius", b[2] + (S.Hitbox and S.HitWidth or 0)) end
end
local function hitboxReset()
    local b = GENV.ZFiatBase
    if CombatCfg and b and b[1] ~= nil then
        setField(CombatCfg, "Reach", b[1])
        if b[2] ~= nil then setField(CombatCfg, "Radius", b[2]) end
    end
end
applyHitbox()

---------------------------------------------------------------- PARKOUR (reach, wall run, cooldowns)
local MvCfg = ConfigMod and ConfigMod.Movement
local Ledge, Vault, WallRun = MvCfg and MvCfg.Ledge, MvCfg and MvCfg.Vault, MvCfg and MvCfg.WallRun
GENV.ZFiatPK = GENV.ZFiatPK or {
    range = Ledge and Ledge.Range, up = Ledge and Ledge.ReachUp, upFall = Ledge and Ledge.ReachUpFalling,
    early = Vault and Vault.EarlyStart,
    loss = WallRun and WallRun.SpeedLoss, cost = WallRun and WallRun.ClimbCost, maxT = WallRun and WallRun.MaxTime,
}
local PK = GENV.ZFiatPK

local MOVES = {}
if MvCfg then
    MOVES = {
        NoCooldowns = { { MvCfg.Vault, "Cooldown", 0 }, { MvCfg.Ledge, "Cooldown", 0 }, { MvCfg.WallRun, "Cooldown", 0 }, { MvCfg.Slide, "Cooldown", 0 }, { MvCfg.Jump, "Cooldown", 0 } },
        NoLandLock = { { MvCfg.HardLanding, "Lock", 0 }, { MvCfg.HardLanding, "Height", 1e6 } },
        LongSlide = { { MvCfg.Slide, "MaxTime", 1e6 }, { MvCfg.Slide, "Friction", 1 } },
        NoFallRagdoll = { { MvCfg.FallDamage, "RagdollHeight", 1e6 } },
    }
end
GENV.ZFiatMB = GENV.ZFiatMB or {}
local MB = GENV.ZFiatMB
for key, list in pairs(MOVES) do
    MB[key] = MB[key] or {}
    for i, e in ipairs(list) do
        if type(e[1]) == "table" and MB[key][i] == nil then MB[key][i] = e[1][e[2]] end
    end
end

-- puts every parkour field back to its original value
local function ParkourRestore()
    if Ledge then
        if PK.range ~= nil then setField(Ledge, "Range", PK.range) end
        if PK.up ~= nil then setField(Ledge, "ReachUp", PK.up) end
        if PK.upFall ~= nil then setField(Ledge, "ReachUpFalling", PK.upFall) end
    end
    if Vault and PK.early ~= nil then setField(Vault, "EarlyStart", PK.early) end
    if WallRun then
        if PK.loss ~= nil then setField(WallRun, "SpeedLoss", PK.loss) end
        if PK.cost ~= nil then setField(WallRun, "ClimbCost", PK.cost) end
        if PK.maxT ~= nil then setField(WallRun, "MaxTime", PK.maxT) end
    end
    for key, list in pairs(MOVES) do
        for i, e in ipairs(list) do
            if type(e[1]) == "table" and MB[key] and MB[key][i] ~= nil then setField(e[1], e[2], MB[key][i]) end
        end
    end
end

-- applies only the features that are switched on
local function ParkourApply()
    if S.Parkour then
        if Ledge then
            if PK.range ~= nil then setField(Ledge, "Range", PK.range + S.ParkourReach) end
            if PK.up ~= nil then setField(Ledge, "ReachUp", PK.up + S.ClimbUp) end
            if PK.upFall ~= nil then setField(Ledge, "ReachUpFalling", PK.upFall + S.ClimbUp) end
        end
        if Vault and PK.early ~= nil then setField(Vault, "EarlyStart", PK.early + S.ParkourReach * 0.12) end
    end
    if WallRun then
        if S.WallNoLoss then
            setField(WallRun, "SpeedLoss", 0)
            setField(WallRun, "ClimbCost", 0)
        end
        if S.WallInf then setField(WallRun, "MaxTime", 1e6) end
    end
    for key, list in pairs(MOVES) do
        if S[key] then
            for _, e in ipairs(list) do
                if type(e[1]) == "table" then setField(e[1], e[2], e[3]) end
            end
        end
    end
end

---------------------------------------------------------------- COUNTER (punish / auto grab / dash punish / keep fists)
local Counter = { started = false, unlisten = {}, conns = {} }

local function CounterStart()
    if Counter.started then return end
    local ctl = lp:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers")
    local Styles = req(SharedF:WaitForChild("Styles"))
    local Packets = req(SharedF:WaitForChild("Packets"))
    local Combat = req(ctl:WaitForChild("CombatController"))
    local Rep = req(ctl:WaitForChild("CharacterReplicationController"))
    pcall(function() if setthreadidentity then setthreadidentity(8) end end)
    if not (ConfigMod and ConfigMod.Combat and Styles and Packets and Combat and Rep) then
        warn("[Zentynal] Counter: game modules not found")
        return
    end
    Counter.started = true

    local C = ConfigMod.Combat
    local Weave = C.Weave or {}
    local savedWeave = FState.AntiStun.saved.Weave
    local SLIP_STUN = (savedWeave and savedWeave.Stun) or Weave.Stun or 0.8
    local WEAVE_IFRAMES = Weave.Time or 0.34
    local GRAB = C.Grab or {}
    local PROT_TAG = ConfigMod.Protection and ConfigMod.Protection.Tag
    local BASE_REACH = (GENV.ZFiatBase and GENV.ZFiatBase[1]) or C.Reach or 5.6

    local function alive() return H.alive and Counter.started end
    local function ping()
        local ok, v = pcall(function() return STA.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        return (ok and type(v) == "number") and v / 1000 or 0.1
    end
    local function myRoot()
        local c = lp.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end
    local function myId()
        local ok, l = pcall(Rep.getLocal)
        return ok and l and l.id or nil
    end
    local function modelOf(id)
        local ok, m = pcall(Rep.getModel, id)
        return ok and m or nil
    end
    local function posOf(id)
        local ok, r = pcall(Rep.getRemote, id)
        if ok and r and r.x then return Vector3.new(r.x, r.y, r.z) end
        local m = modelOf(id)
        local hrp = m and m:FindFirstChild("HumanoidRootPart")
        return hrp and hrp.Position or nil
    end
    local function distTo(id)
        local me, p = myRoot(), posOf(id)
        if not me or not p then return math.huge end
        return (Vector3.new(p.X, me.Position.Y, p.Z) - me.Position).Magnitude
    end
    local function protected(id)
        local m = modelOf(id)
        return PROT_TAG and m and m:HasTag(PROT_TAG) or false
    end
    local function state()
        local ok, s = pcall(Combat.inspect)
        return (ok and type(s) == "table") and s or {}
    end
    local function windowStarts(style, kind, index)
        local e = Styles.get(style) or Styles.get(Styles.Default)
        local list = e and e.windows and e.windows[kind]
        local w = list and (list[index] or list[#list])
        local spd = math.max((e and e.stats and e.stats.Speed) or 1, 0.2)
        local out = {}
        if w then for i = 1, #w, 2 do table.insert(out, w[i] / spd) end end
        return out
    end
    local function myStart(move)
        local name = state().style or Styles.Default
        local s = windowStarts(name, move == "Heavy" and "Heavy" or "M1", 1)
        return s[1] or 0.2
    end
    local function hitReach() return BASE_REACH + 1.2 end

    local faceTarget, faceUntil = nil, 0
    table.insert(Counter.conns, RunService.RenderStepped:Connect(function()
        if not faceTarget or os.clock() > faceUntil then faceTarget = nil return end
        local me, p = myRoot(), posOf(faceTarget)
        if not me or not p then return end
        local flat = Vector3.new(p.X, me.Position.Y, p.Z)
        if (flat - me.Position).Magnitude > 0.1 then
            me.CFrame = CFrame.lookAt(me.Position, flat)
        end
    end))

    local function attack(id, move)
        if not Combat.canAct() or protected(id) then return false end
        local kind = move == "Heavy" and 2 or 1
        local wait = state().ready or 0
        if wait > (C.Buffer or 0.22) then return false end
        faceTarget, faceUntil = id, os.clock() + math.max(wait, 0) + 0.65
        local me, p = myRoot(), posOf(id)
        if me and p then me.CFrame = CFrame.lookAt(me.Position, Vector3.new(p.X, me.Position.Y, p.Z)) end
        return pcall(Combat.punch, kind)
    end

    local lastGrab = -math.huge
    local function grabReady()
        return Combat.grab ~= nil and os.clock() - lastGrab >= (GRAB.Every or 30)
    end
    local function tryGrab(id)
        if not Combat.canAct() or protected(id) or not select(2, pcall(Combat.ready)) then return false end
        local me, p = myRoot(), posOf(id)
        if me and p then me.CFrame = CFrame.lookAt(me.Position, Vector3.new(p.X, me.Position.Y, p.Z)) end
        pcall(Combat.grab)
        if Combat.canAct() and select(2, pcall(Combat.ready)) then return false end
        lastGrab = os.clock()
        return true
    end

    local function onWeaved(d)
        if not S.DashPunish then return end
        local me = myId()
        if not me or d.entity == me then return end
        if distTo(d.entity) > S.DashRange then return end
        local m = modelOf(d.entity)
        local hrp = m and m:FindFirstChild("HumanoidRootPart")
        local p0 = posOf(d.entity)
        if not hrp or not p0 then return end
        local cf = hrp.CFrame
        local dir = d.way == 1 and -cf.RightVector or d.way == 2 and cf.RightVector or -cf.LookVector
        local flatDir = Vector3.new(dir.X, 0, dir.Z)
        if flatDir.Magnitude < 0.01 then return end
        local land = p0 + flatDir.Unit * ((Weave.Speed or 0) * (Weave.Dash or 0))
        local at = WEAVE_IFRAMES + 0.03 - myStart(S.DashMove) - ping() * 0.5
        local function go()
            if not alive() or not S.DashPunish then return end
            local mr = myRoot()
            if not mr then return end
            local flat = Vector3.new(land.X, mr.Position.Y, land.Z)
            if (flat - mr.Position).Magnitude > hitReach() or distTo(d.entity) > hitReach() + 0.5 then return end
            attack(d.entity, S.DashMove)
        end
        if at <= 0 then go() else task.delay(at, go) end
    end

    local function onHit(d)
        local me = myId()
        if not me then return end
        if bit32.band(d.flags or 0, 4) == 0 then return end -- not a perfect dodge
        if not ((S.Punish or S.AutoGrab) and d.target == me and d.attacker ~= me) then return end
        local t0 = os.clock() - ping() * 0.5
        local grabBy = t0 + SLIP_STUN - ((GRAB.Window and GRAB.Window[1]) or 0.25)
        local hitBy = t0 + SLIP_STUN - myStart(S.PunishMove)
        task.spawn(function()
            while alive() and os.clock() < math.max(grabBy, hitBy) do
                local dist = distTo(d.attacker)
                if S.AutoGrab and grabReady() and os.clock() < grabBy and dist <= S.GrabRange then
                    if tryGrab(d.attacker) then return end
                elseif S.Punish and os.clock() < hitBy and dist <= hitReach() and attack(d.attacker, S.PunishMove) then
                    return
                end
                task.wait(0.03)
            end
        end)
    end

    local function listen(pkt, fn)
        if pkt and type(pkt.listen) == "function" then
            local ok, un = pcall(pkt.listen, pkt, fn)
            if ok and type(un) == "function" then table.insert(Counter.unlisten, un) end
        end
    end
    listen(Packets.CombatWeaved, onWeaved)
    listen(Packets.CombatHit, onHit)

    task.spawn(function()
        while alive() do
            task.wait(0.5)
            if S.AutoFists then
                local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and not Combat.isFighting() then
                    pcall(Combat.toggleFists)
                    task.wait(1)
                end
            end
        end
    end)
end

local function CounterStop()
    Counter.started = false
    for _, f in ipairs(Counter.unlisten) do pcall(f) end
    for _, c in ipairs(Counter.conns) do pcall(function() c:Disconnect() end) end
    Counter.unlisten, Counter.conns = {}, {}
end

---------------------------------------------------------------- PLAYER ESP
local Esp = { root = nil, items = {}, tags = {} }
local PlayerDataMod = req(SharedF:FindFirstChild("PlayerData"))

local function espRoot()
    if Esp.root and Esp.root.Parent then return Esp.root end
    local f = Instance.new("Folder")
    f.Name = "ZentynalFiatESP"
    f.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    Esp.root = f
    return f
end

local function clearEsp(plr)
    local e = Esp.items[plr]
    if e then
        pcall(function() e.hl:Destroy() end)
        pcall(function() e.bb:Destroy() end)
        Esp.items[plr] = nil
    end
end

local function clearAllEsp()
    for plr in pairs(Esp.items) do clearEsp(plr) end
    for part, tag in pairs(Esp.tags) do
        pcall(function() tag:Destroy() end)
        Esp.tags[part] = nil
    end
end

local function espFor(plr, char)
    local e = Esp.items[plr]
    if e and e.char == char then return e end
    clearEsp(plr)
    local root = espRoot()
    local hl = Instance.new("Highlight")
    hl.FillTransparency = 0.75
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = char
    hl.Parent = root
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.fromOffset(200, 34)
    bb.StudsOffset = Vector3.new(0, 3.4, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    bb.Parent = root
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Size = UDim2.fromScale(1, 1)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.TextStrokeTransparency = 0.4
    t.TextColor3 = Color3.new(1, 1, 1)
    t.Parent = bb
    e = { hl = hl, bb = bb, text = t, char = char }
    Esp.items[plr] = e
    return e
end

task.spawn(function()
    while H.alive do
        pcall(function()
            if not S.ESP then
                if next(Esp.items) then
                    for plr in pairs(Esp.items) do clearEsp(plr) end
                end
                return
            end
            local c = lp.Character
            local me = c and c:FindFirstChild("HumanoidRootPart")
            for _, plr in ipairs(Players:GetPlayers()) do
                local char = plr ~= lp and plr.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local dist = (me and hrp) and (hrp.Position - me.Position).Magnitude or math.huge
                if hum and hum.Health > 0 and hrp and dist <= S.ESPMax then
                    local e = espFor(plr, char)
                    local hp = hum.Health / math.max(hum.MaxHealth, 1)
                    local col = Color3.fromHSV(0.33 * hp, 0.85, 1)
                    e.hl.FillColor, e.hl.OutlineColor = col, col
                    e.bb.Enabled = S.ESPInfo
                    if S.ESPInfo then
                        local style = PlayerDataMod and select(2, pcall(PlayerDataMod.get, plr, "Style"))
                        e.text.Text = string.format("%s  %d HP  %dm\n%s", plr.DisplayName, math.floor(hum.Health), math.floor(dist), type(style) == "string" and style or "")
                        e.text.TextColor3 = col
                    end
                else
                    clearEsp(plr)
                end
            end
            for plr in pairs(Esp.items) do
                if plr.Parent ~= Players then clearEsp(plr) end
            end
        end)
        task.wait(0.2)
    end
end)

---------------------------------------------------------------- VAULT CODE (papers + keypad)
local VC = ConfigMod and ConfigMod.Vault
if VC and VC.Papers and VC.Keypad and VC.Digits and VC.Enabled ~= false then
    task.spawn(function()
        local VaultPackets = req(SharedF:FindFirstChild("Packets"))
        local paperSent, vaultTried, keypad = {}, "", nil
        local function vaultCode()
            local c = lp:GetAttribute("VaultCode")
            return type(c) == "string" and c or ""
        end
        local function havePaper(n)
            local bits = lp:GetAttribute("VaultPapers")
            return type(bits) == "number" and bit32.band(bits, bit32.lshift(1, n - 1)) ~= 0
        end
        local function findKeypad()
            if keypad and keypad.Parent then return keypad end
            local map = Workspace:FindFirstChild("Map")
            for _, d in ipairs(map and map:GetDescendants() or {}) do
                if d.Name == VC.Keypad.Model and d:IsA("Model") then keypad = d return d end
            end
        end
        while H.alive do
            task.wait(0.25)
            pcall(function()
                if not (S.VaultESP or S.VaultAuto) then
                    for part, tag in pairs(Esp.tags) do
                        pcall(function() tag:Destroy() end)
                        Esp.tags[part] = nil
                    end
                    return
                end
                local c = lp.Character
                local mr = c and c:FindFirstChild("HumanoidRootPart")
                local folder = Workspace:FindFirstChild((VC.Papers.Store or "") .. "Papers") or Workspace:FindFirstChild("VaultPapers")
                local seen = {}
                for _, part in ipairs(folder and folder:GetChildren() or {}) do
                    local n = part:GetAttribute("Paper")
                    if type(n) == "number" and part:IsA("BasePart") then
                        seen[part] = true
                        local got = havePaper(n)
                        local dist = mr and (part.Position - mr.Position).Magnitude or math.huge
                        local tag = Esp.tags[part]
                        if S.VaultESP then
                            if not tag then
                                tag = Instance.new("BillboardGui")
                                tag.Size = UDim2.fromOffset(160, 30)
                                tag.StudsOffset = Vector3.new(0, 2, 0)
                                tag.AlwaysOnTop = true
                                tag.Adornee = part
                                local t = Instance.new("TextLabel")
                                t.Name = "T"
                                t.BackgroundTransparency = 1
                                t.Size = UDim2.fromScale(1, 1)
                                t.Font = Enum.Font.GothamBold
                                t.TextSize = 14
                                t.TextStrokeTransparency = 0.3
                                t.Parent = tag
                                tag.Parent = espRoot()
                                Esp.tags[part] = tag
                            end
                            tag.T.Text = string.format("CODE PAPER %d  %dm%s", n, math.floor(dist), got and "  (have)" or "")
                            tag.T.TextColor3 = got and Color3.fromRGB(150, 150, 150) or Color3.fromRGB(255, 220, 90)
                        elseif tag then
                            tag:Destroy()
                            Esp.tags[part] = nil
                        end
                        if S.VaultAuto and VaultPackets and not got and dist <= (VC.Papers.Reach or 10) - 1 and os.clock() - (paperSent[n] or 0) > 2 then
                            paperSent[n] = os.clock()
                            pcall(function() VaultPackets.VaultPaper:send({ paper = n }) end)
                        end
                    end
                end
                for part, tag in pairs(Esp.tags) do
                    if not seen[part] then
                        pcall(function() tag:Destroy() end)
                        Esp.tags[part] = nil
                    end
                end
                local code = vaultCode()
                if S.VaultAuto and VaultPackets and #code == VC.Digits and not code:find("_", 1, true) and code ~= vaultTried and mr then
                    local kp = findKeypad()
                    if kp and (kp:GetPivot().Position - mr.Position).Magnitude <= (VC.Keypad.Reach or 10) - 0.5 then
                        vaultTried = code
                        task.spawn(function()
                            pcall(function() return VaultPackets.VaultTry:call({ code = code }) end)
                        end)
                    end
                end
            end)
        end
    end)
end

---------------------------------------------------------------- MOVEMENT
local function applyMoveValues(m)
    m.WalkSpeed = S.Move_Walk
    m.JogSpeed = S.Move_Jog
    m.SprintSpeed = S.Move_Sprint
    m.RunUpSpeed = S.Move_Run
    m.MaxSpeed = S.Move_Max
    m.TopSpeed = S.Move_Top
    m.SprintRampTime = 0.08
    m.SprintSlowTime = 0.08
    m.RunUpTime = 0.15

    if m.Jump then
        m.Jump.Height = S.Move_Jump
        m.Jump.Cooldown = 0.05
        m.Jump.Coyote = 0.25
    end
    if m.LongJump then
        m.LongJump.MinSpeed = 10
        m.LongJump.Height = S.Move_Jump + 0.5
        m.LongJump.Boost = 1.25
        m.LongJump.MaxSpeed = S.Move_Max
    end
    if m.Slide then
        m.Slide.MinSpeed = 6
        m.Slide.Boost = S.Move_Slide
        m.Slide.MaxSpeed = S.Move_Max + 2
        m.Slide.Friction = 4
        m.Slide.Cooldown = 0.1
    end
    if m.Vault then
        m.Vault.Cooldown = 0.05
        m.Vault.RiseSpeed = 30
        m.Vault.MinRate = 1.0
        m.Vault.MaxRate = 1.6
    end
    if m.Ledge then
        m.Ledge.Cooldown = 0.05
        m.Ledge.ClimbRate = 1.8
    end
    if m.WallRun then
        m.WallRun.HoldSpeed = S.Move_WallRun
        m.WallRun.DiveMaxSpeed = S.Move_Max + 2
        m.WallRun.SpeedLoss = 0
        m.WallRun.MaxTime = 12
    end
    if m.WallClimb then
        m.WallClimb.MinSpeed = 10
        m.WallClimb.Height = { 24, 38 }
        m.WallClimb.HeightSpeed = { 26, 36 }
    end
end

local function MoveStart()
    local St = FState.Movement
    if St.active then return end
    St.active = true

    local Config = require(RS:WaitForChild("Shared"):WaitForChild("Config"))
    local m = Config.Movement
    if not m then return end

    ParkourRestore()
    if not St.saved then
        local function dc(t)
            if type(t) ~= "table" then return t end
            local c = {}
            for k, v in pairs(t) do c[k] = dc(v) end
            return c
        end
        St.saved = dc(m)
    end

    local function unlock(t)
        if type(t) == "table" then
            if setreadonly then setreadonly(t, false) end
            for _, v in pairs(t) do
                if type(v) == "table" then unlock(v) end
            end
        end
    end
    unlock(m)

    applyMoveValues(m)
    ParkourApply()
end

local function MoveStop()
    local St = FState.Movement
    if not St.active then return end
    St.active = false

    local ok, Config = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if not ok or not Config or not Config.Movement or not St.saved then return end
    local m = Config.Movement
    local function restore(dst, src)
        for k, v in pairs(src) do
            if type(v) == "table" and type(dst[k]) == "table" then
                restore(dst[k], v)
            else
                dst[k] = v
            end
        end
    end
    restore(m, St.saved)
    ParkourApply()
end

local function moveRefresh()
    if not FState.Movement.active then return end
    local ok, C = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if ok and C and C.Movement then
        applyMoveValues(C.Movement)
        ParkourApply()
    end
end

-- rebuilds movement values: originals, then movement boost, then parkour tweaks on top
local function ReapplyMods()
    ParkourRestore()
    if FState.Movement.active then moveRefresh() end
    ParkourApply()
end

-- ═══ TABS ═══
Window:AddGroup("Fight in a Town")
local CombatTab = Window:AddTab("Combat",   "Combat")
local MoveTab   = Window:AddTab("Movement", "Movement")

-- Combat: defense
local Defense = CombatTab:Section("Defense", "Left")
toggle(Defense, "Anti knockback", "AntiKnockback", "Blocks knockback and lurch. Toggleable without rejoining.", function(v)
    if v then task.spawn(AntiKnockbackStart) else AntiKnockbackStop() end
end)
toggle(Defense, "Anti stun weave", "AntiStun", "Removes weave stun and slow.", function(v)
    if v then task.spawn(AntiStunStart) else AntiStunStop() end
end)
toggle(Defense, "Anti hit slow", "AntiHitSlow", "Hits no longer break sprint.", function(v)
    if v then task.spawn(AntiHitSlowStart) else AntiHitSlowStop() end
end)
toggle(Defense, "Auto dodge", "AutoDodge", "Dodges incoming swings and grabs from players in range.", function(v)
    if v and not DodgeStarted then
        DodgeStarted = true
        task.spawn(AutoDodgeStart)
    end
end)
slider(Defense, "Dodge radius (studs)", "DodgeRadius", 5, 30, 1, function(v) RAD = v end)
toggle(Defense, "Dodge punches (M1)", "DodgeM1")
toggle(Defense, "Dodge heavies", "DodgeHeavy")
toggle(Defense, "Dodge grabs / tackles", "DodgeGrab")
toggle(Defense, "Only if attacker faces me", "DodgeFacing")
dropdown(Defense, "Dodge direction", "DodgeDir", { "Auto", "Smart", "Left", "Right", "Back" })
slider(Defense, "Timing offset (ms, + = earlier)", "DodgeOffset", -150, 150, 5)

-- Combat: offense / misc
local Offense = CombatTab:Section("Offense", "Right")
slider(Offense, "Light next", "FA_LightNext", 0.1, 0.5, 0.01, function(v)
    if not FState.FastAttack.active then return end
    local ok, C = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if ok and C and C.Combat and C.Combat.Light then C.Combat.Light.Next = v end
end)
slider(Offense, "Light rest", "FA_LightRest", 0.1, 0.5, 0.01, function(v)
    if not FState.FastAttack.active then return end
    local ok, C = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if ok and C and C.Combat and C.Combat.Light then C.Combat.Light.Rest = v end
end)
slider(Offense, "Heavy next", "FA_HeavyNext", 0.1, 0.6, 0.01, function(v)
    if not FState.FastAttack.active then return end
    local ok, C = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if ok and C and C.Combat and C.Combat.Heavy then C.Combat.Heavy.Next = v end
end)
slider(Offense, "Heavy rest", "FA_HeavyRest", 0.1, 0.6, 0.01, function(v)
    if not FState.FastAttack.active then return end
    local ok, C = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Config"))
    if ok and C and C.Combat and C.Combat.Heavy then C.Combat.Heavy.Rest = v end
end)
slider(Offense, "Style speed", "FA_Speed", 1, 3, 0.05, function(v)
    if not FState.FastAttack.active then return end
    local ok, Styles = pcall(require, RS:WaitForChild("Shared"):WaitForChild("Styles"))
    if ok and Styles then
        for _, style in ipairs(Styles.List) do
            if style.stats then style.stats.Speed = math.max(style.stats.Speed or 1, v) end
        end
    end
end)
toggle(Offense, "Fast attack", "FastAttack", "Reduced attack cooldowns. Toggleable without rejoining.", function(v)
    if v then task.spawn(FastAttackStart) else FastAttackStop() end
end)
toggle(Offense, "Auto aim head", "AutoAimHead", "Aims your swings at the nearest head in reach.", function(v)
    if v then
        task.spawn(AimHeadStart)
    elseif type(GENV.__DirectHeadAimStop) == "function" then
        GENV.__DirectHeadAimStop()
    end
end)

local Misc = CombatTab:Section("Misc", "Left")
toggle(Misc, "Anti lag", "AntiLag", "Strips effects, shadows and particles for more FPS.", function(v)
    if v then
        task.spawn(AntiLagStart)
    elseif type(GENV.__AntiLagStop) == "function" then
        GENV.__AntiLagStop()
    end
end)
toggle(Misc, "Free trick pass", "FreeTrickPass", "Unlocks tricks/flips without the pass. The game caches it until you rejoin.", function(v)
    if v then
        task.spawn(FreeTrickPassStart)
    elseif type(GENV.__FreeTrickPassCleanup) == "function" then
        GENV.__FreeTrickPassCleanup()
    end
end)

-- Combat: counter (punish / grab / dashes)
local function startCounter(v) if v then task.spawn(CounterStart) end end
local CounterSec = CombatTab:Section("Counter", "Right")
toggle(CounterSec, "Auto punish after perfect dodge", "Punish", "Hits back right after you perfect-dodge. Fists must be out (key 1).", startCounter)
dropdown(CounterSec, "Punish attack", "PunishMove", { "Heavy", "M1" })
toggle(CounterSec, "Auto grab after perfect dodge", "AutoGrab", "Grabs first after a perfect dodge. Punish hits while grab is on cooldown or out of range.", startCounter)
slider(CounterSec, "Grab range (studs)", "GrabRange", 3, 7, 1)
toggle(CounterSec, "Auto hit wasted dashes", "DashPunish", "Hits enemies who dash and miss you.", startCounter)
dropdown(CounterSec, "Dash punish attack", "DashMove", { "M1", "Heavy" })
slider(CounterSec, "Dash punish range (studs)", "DashRange", 5, 14, 1)
toggle(CounterSec, "Keep fists out", "AutoFists", "Re-equips your fists automatically.", startCounter)

-- Combat: hitbox
local HitSec = CombatTab:Section("Hitbox", "Left")
toggle(HitSec, "Hitbox extender", "Hitbox", "Longer and wider punch hitbox.", function() applyHitbox() end)
slider(HitSec, "Extra reach (studs)", "HitReach", 0, 3, 0.1, function() applyHitbox() end)
slider(HitSec, "Extra width (studs)", "HitWidth", 0, 2, 0.1, function() applyHitbox() end)

-- Movement
local Speeds = MoveTab:Section("Movement speeds", "Left")
slider(Speeds, "Walk speed",     "Move_Walk",    10, 30, 1,    moveRefresh)
slider(Speeds, "Jog speed",      "Move_Jog",     14, 40, 1,    moveRefresh)
slider(Speeds, "Sprint speed",   "Move_Sprint",  20, 60, 1,    moveRefresh)
slider(Speeds, "Run-up speed",   "Move_Run",     24, 70, 1,    moveRefresh)
slider(Speeds, "Max speed",      "Move_Max",     30, 80, 1,    moveRefresh)
slider(Speeds, "Top speed",      "Move_Top",     35, 90, 1,    moveRefresh)
slider(Speeds, "Jump height",    "Move_Jump",    4,  20, 1,    moveRefresh)
slider(Speeds, "Slide boost",    "Move_Slide",   1,  3,  0.05, moveRefresh)
slider(Speeds, "Wall run speed", "Move_WallRun", 10, 50, 1,    moveRefresh)
local Apply = MoveTab:Section("Apply", "Right")
toggle(Apply, "Enable movement boost", "MoveBoost", "Applies the speed values on the left. Toggleable without rejoining.", function(v)
    if v then task.spawn(MoveStart) else MoveStop() end
end)

-- Movement: parkour
local Parkour = MoveTab:Section("Parkour", "Right")
toggle(Parkour, "Parkour reach", "Parkour", "Press space in the air near a ledge: grabs from farther and higher.", function() ReapplyMods() end)
slider(Parkour, "Extra reach (studs)", "ParkourReach", 0.5, 100, 0.5, function() ReapplyMods() end)
slider(Parkour, "Climb height (studs)", "ClimbUp", 0, 100, 0.5, function() ReapplyMods() end)
toggle(Parkour, "No wall run speed loss", "WallNoLoss", nil, function() ReapplyMods() end)
toggle(Parkour, "Infinite wall run", "WallInf", "Look up while wall running to climb the wall.", function() ReapplyMods() end)
toggle(Parkour, "No parkour cooldowns", "NoCooldowns", nil, function() ReapplyMods() end)
toggle(Parkour, "No hard landing lock", "NoLandLock", nil, function() ReapplyMods() end)
toggle(Parkour, "Endless slide", "LongSlide", nil, function() ReapplyMods() end)
toggle(Parkour, "No fall ragdoll", "NoFallRagdoll", nil, function() ReapplyMods() end)

-- Visuals
local VisTab = Window:AddTab("Visuals", "Visuals")
local EspSec = VisTab:Section("Player ESP", "Left")
toggle(EspSec, "Player ESP", "ESP", "Color goes green to red with health.")
toggle(EspSec, "Show name / HP / distance / style", "ESPInfo")
slider(EspSec, "Max distance", "ESPMax", 50, 1000, 10)
local VaultSec = VisTab:Section("Vault code", "Right")
toggle(VaultSec, "Show code papers", "VaultESP", "Each paper gives one digit of the vault code.")
toggle(VaultSec, "Auto take papers + enter code", "VaultAuto", "Walk near the papers, then near the bunker keypad.")

-- ═══ UNLOAD ═══
local cleaned = false
local function cleanup()
    if cleaned then return end
    cleaned = true
    S.AutoDodge = false
    if GENV.__DirectHeadAimStop then pcall(GENV.__DirectHeadAimStop) end
    if GENV.__AntiLagStop then pcall(GENV.__AntiLagStop) end
    if GENV.__FreeTrickPassCleanup then pcall(GENV.__FreeTrickPassCleanup) end
    if FState.AntiKnockback.active then pcall(AntiKnockbackStop) end
    if FState.AntiStun.active then pcall(AntiStunStop) end
    if FState.AntiHitSlow.active then pcall(AntiHitSlowStop) end
    if FState.FastAttack.active then pcall(FastAttackStop) end
    if FState.Movement.active then pcall(MoveStop) end
    S.Hitbox, S.Parkour, S.WallNoLoss, S.WallInf = false, false, false, false
    S.NoCooldowns, S.NoLandLock, S.LongSlide, S.NoFallRagdoll = false, false, false, false
    S.ESP, S.VaultESP, S.VaultAuto = false, false, false
    pcall(CounterStop)
    pcall(hitboxReset)
    pcall(ParkourRestore)
    pcall(clearAllEsp)
    if Esp.root then pcall(function() Esp.root:Destroy() end) end
    for _, c in ipairs(H.conns) do pcall(c.Disconnect, c) end
    H.alive = false
end
function H.Unload()
    cleanup()
    pcall(function() Window:Destroy() end)
    if GENV.ZentynalFightInATown == H then GENV.ZentynalFightInATown = nil end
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

notify("Zentynal", "Fight in a Town v2 loaded - RightShift = menu")
