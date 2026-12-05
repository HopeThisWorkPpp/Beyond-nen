-- filename: games/TheForge.lua
-- Zentynal Hub | The Forge
-- Logic based on NexaHub | The Forge by ssn303 (used with permission), moved to the Zentynal UI.
-- Places: main game, Forgotten Kingdom, Frostspire Expanse, Crimson Sakura, Guild Island, Raid.
local Players = game:GetService('Players')
local RS = game:GetService('ReplicatedStorage')
local HS = game:GetService('HttpService')
local RunService = game:GetService('RunService')
local VirtualUser = game:GetService('VirtualUser')
local VIM = game:GetService('VirtualInputManager')
local localPlayer = Players.LocalPlayer

local PLACES = {
    [76558904092080] = true, [129009554587176] = true, [131884594917121] = true,
    [74414241680540] = true, [77021753415709] = true, [84980181568016] = true,
}
if not PLACES[game.PlaceId] then warn('[Zentynal Forge] Unsupported place'); return end
if not game:IsLoaded() then game.Loaded:Wait() end

local env = type(getgenv) == 'function' and getgenv() or _G
local ENV_KEY = '__ZENTYNAL_THE_FORGE'
if type(env[ENV_KEY]) == 'table' and type(env[ENV_KEY].Unload) == 'function' then pcall(env[ENV_KEY].Unload) end
if type(_G.NexaForgeCleanup) == 'function' then pcall(_G.NexaForgeCleanup) end

-- ───────────── Game modules ─────────────
local Knit, replica, OreList, Rarities, Enemies, Bosses, Equipments
local okModules, modErr = pcall(function()
    Knit = require(RS.Shared.Packages.Knit)
    replica = Knit.GetController('PlayerController').Replica
    OreList = require(RS.Shared.Data.Ore)
    Rarities = require(RS.Shared.Data.Rarities)
    Enemies = require(RS.Shared.Data.Enemies)
    Bosses = require(RS.Shared.Data.Bosses)
    Equipments = require(RS.Shared.Data.Equipments)
end)
if not okModules then warn('[Zentynal Forge] Game modules unavailable: ' .. tostring(modErr)); return end
local ToolService = Knit.GetService('ToolService')
local characterService = Knit.GetService('CharacterService')
local forgeController = Knit.GetController('ForgeController')
local uiController = Knit.GetController('UIController')
pcall(function() Knit.GetService('InventoryService'); Knit.GetService('ForgeService'); Knit.GetController('ToolController') end)

-- Rarity colours and rock tiers
local rarityColor = {}
for k, v in pairs(Rarities) do
    if type(v) == 'table' and v.Color then
        local c = v.Color
        if typeof(c) == 'Color3' then rarityColor[k] = c
        elseif type(c) == 'table' then rarityColor[k] = Color3.new(c[1] or 0, c[2] or 0, c[3] or 0) end
    end
end
local RARITY_TO_ROCK = {
    Common = 'Pebble', Uncommon = 'Rock', Rare = 'Rock', Epic = 'Boulder', Legendary = 'Boulder',
    Mythic = 'Lucky Block', Exotic = 'Lucky Block', Relic = 'Lucky Block', Divine = 'Lucky Block',
    Limited = 'Lucky Block', Unobtainable = 'Lucky Block',
}
local ROCK_RARITY = { Pebble = 'Common', Rock = 'Uncommon', Boulder = 'Epic', ['Lucky Block'] = 'Legendary' }
local ROCK_TYPES = { 'Pebble', 'Rock', 'Boulder', 'Lucky Block' }
local oreRock = {}
for _, ore in ipairs(OreList) do oreRock[ore.Name] = RARITY_TO_ROCK[ore.Rarity] or 'Pebble' end

-- ───────────── State ─────────────
local S = {
    AutoMine = false, OreESP = false, MaxDistance = 500, InfiniteRange = false,
    MoveMethod = 'Float / Hover Glide', MoveSpeed = 60, Noclip = false, NoclipDuringAutoMine = true,
    Selected = {}, ShowHP = true, ShowDistance = true, ShowHighlight = true, RarityColors = true,
    ESPMaxDistance = 5000, RocksMined = 0, SpeedBoost = false, CustomWalkSpeed = 45, AntiAFK = true,
    AutoSwing = true,
    ForgeCraftType = 'Weapon', ForgeOre = '', SelectedForgeOres = {}, ForgeOreAmount = 3,
    ForgeAutoStart = false, ForgeAutoPlay = false, ForgeQuality = 'Masterwork (100%)',
    ForgeStage = 'Idle', ForgeNextStart = 0, ForgeCraftActive = false, ForgeEquipBaseline = 0,
    ForgeCraftDoneAt = 0, ForgeSawMinigame = false,
    SkipLuckyBlocks = true, AutoMobFarm = false, PrioritizeBosses = true, FarmPosition = 'Behind Mob',
    FarmOffset = 6, SelectedMobs = {}, KillAura = false, AutoFaceTarget = true, AutoBlock = false,
    MobESP = false, MobESPMaxDistance = 1500, WeaponChoice = 'Keep Currently Equipped',
    CombatTargetPos = nil, CombatStatus = 'Target: None | HP: 0 | Dist: n/a',
}
_G.NexaForgeState = S
-- Settings that are saved between sessions
local SAVE_KEYS = {
    'OreESP', 'MaxDistance', 'InfiniteRange', 'MoveMethod', 'MoveSpeed', 'Noclip', 'NoclipDuringAutoMine',
    'ShowHP', 'ShowDistance', 'ShowHighlight', 'RarityColors', 'ESPMaxDistance', 'CustomWalkSpeed', 'AntiAFK',
    'AutoSwing', 'ForgeCraftType', 'ForgeOreAmount', 'ForgeQuality', 'SkipLuckyBlocks', 'PrioritizeBosses',
    'FarmPosition', 'FarmOffset', 'AutoFaceTarget', 'MobESP', 'MobESPMaxDistance',
}
local SAVE_SETS = { 'Selected', 'SelectedForgeOres', 'SelectedMobs' }

local running = true
local connections = {}
local function track(c) if c then connections[#connections + 1] = c end; return c end
local window
local function notify(title, content, kind)
    if window then pcall(function() window:Notify({ Title = title, Content = content, Type = kind or 'info', Duration = 4 }) end) end
end
local function setStage(s) S.ForgeStage = s end
local function setText(lbl, text) if lbl and lbl.Set then pcall(lbl.Set, lbl, text) end end
local function baseName(m) return (tostring(m.Name):gsub('%d+$', '')) end
local function setKeys(t) local out = {}; for k in pairs(t) do out[#out + 1] = k end; table.sort(out); return out end

-- ───────────── Character helpers ─────────────
local function getCharacter() return localPlayer.Character end
local function getHumanoid() local c = getCharacter(); return c and c:FindFirstChildOfClass('Humanoid') end
local function getRoot() local c = getCharacter(); return c and c:FindFirstChild('HumanoidRootPart') end
local function modelPos(inst) return inst:IsA('Model') and inst:GetModelCFrame().Position or inst.Position end
local function distanceTo(inst)
    local root = getRoot()
    if not root or not inst then return math.huge end
    return (root.Position - modelPos(inst)).Magnitude
end
local function rockHealth(r) return r and r:GetAttribute('Health') or 0 end
local function maxHealth(r) return r and r:GetAttribute('MaxHealth') or 0 end
local function mobHealth(m) local h = m and m:FindFirstChildOfClass('Humanoid'); return h and h.Health or 0 end
local function getRange() return S.InfiniteRange and 2500 or S.MaxDistance end

local function equipCount()
    local n = 0
    for _ in pairs(replica.Data.Inventory.Equipments) do n = n + 1 end
    return n
end
local function addedOreTotal()
    local forge = uiController.Modules.Forge
    local total = 0
    if forge and type(forge.addedOres) == 'table' then
        for _, v in pairs(forge.addedOres) do if type(v) == 'number' then total = total + v end end
    end
    return total
end

-- ───────────── Rocks ─────────────
local rockCooldown = {}
local function getRocks()
    local now, out = os.clock(), {}
    local rocks = workspace:FindFirstChild('Rocks')
    if not rocks then return out end
    for _, r in ipairs(rocks:GetDescendants()) do
        if r:IsA('Model') and table.find(ROCK_TYPES, r.Name) and r:GetAttribute('Health') ~= nil then
            local cd = rockCooldown[r]
            if (not cd or cd < now) and rockHealth(r) > 0 then out[#out + 1] = r
            elseif cd and cd < now then rockCooldown[r] = nil end
        end
    end
    return out
end
local function rockAllowed(r)
    if S.SkipLuckyBlocks and r.Name == 'Lucky Block' and not S.Selected['Lucky Block'] and not S.Selected['[Tier] Lucky Block'] then return false end
    if next(S.Selected) == nil then return true end
    if S.Selected['[Tier] ' .. r.Name] or S.Selected[r.Name] then return true end
    for k in pairs(S.Selected) do
        local tier = k:match('^%[Tier%] (.+)$')
        if tier then
            if tier == r.Name then return true end
        elseif oreRock[k] == r.Name then
            return true
        end
    end
    return false
end
local function nearestRock(maxDist, filtered)
    local best, bestDist = nil, math.huge
    for _, r in ipairs(getRocks()) do
        if not filtered or rockAllowed(r) then
            local d = distanceTo(r)
            if d < bestDist and (not maxDist or d <= maxDist) then best, bestDist = r, d end
        end
    end
    return best, bestDist
end

-- ───────────── Mobs ─────────────
local mobCooldown = {}
local function getMobs()
    local now, out = os.clock(), {}
    local living = workspace:FindFirstChild('Living')
    if not living then return out end
    for _, m in ipairs(living:GetChildren()) do
        if m:IsA('Model') and m:GetAttribute('IsNpc') == true then
            local cd = mobCooldown[m]
            if (not cd or cd < now) and mobHealth(m) > 0 then out[#out + 1] = m
            elseif cd and cd < now then mobCooldown[m] = nil end
        end
    end
    return out
end
local function mobAllowed(m)
    if next(S.SelectedMobs) == nil then return true end
    return S.SelectedMobs[baseName(m)] == true or S.SelectedMobs[m.Name] == true
end
local function isBoss(m) return Bosses[baseName(m)] ~= nil end
local function nearestMob(maxDist, filtered, preferBoss)
    local bestDist, bossDist = math.huge, math.huge
    local best, boss
    for _, m in ipairs(getMobs()) do
        if not filtered or mobAllowed(m) then
            local d = distanceTo(m)
            if d <= maxDist then
                if preferBoss and isBoss(m) and d < bossDist then bossDist, boss = d, m end
                if d < bestDist then bestDist, best = d, m end
            end
        end
    end
    if preferBoss and boss then return boss, bossDist end
    return best, bestDist
end

-- ───────────── Tools ─────────────
local function equipToolMatching(pattern)
    local char = getCharacter()
    local held = char and char:FindFirstChildWhichIsA('Tool')
    if held and held.Name:find(pattern) then return held end
    local backpack = localPlayer:FindFirstChild('Backpack')
    local hum = getHumanoid()
    if not backpack or not hum then return nil end
    for _, t in ipairs(backpack:GetChildren()) do
        if t:IsA('Tool') and t.Name:find(pattern) then
            pcall(function() hum:EquipTool(t) end)
            return t
        end
    end
    return nil
end
local function equipWeapon() return equipToolMatching('^Weapon$') ~= nil end

-- Swing the held tool. Added by Zentynal: the decompiled source had no swing call.
local lastSwing, blockUntil = 0, 0
local function swing(pattern)
    if os.clock() - lastSwing < 0.25 then return end
    lastSwing = os.clock()
    blockUntil = os.clock() + 0.35
    if not S.AutoSwing then return end
    local tool = equipToolMatching(pattern)
    if tool then pcall(function() tool:Activate() end) end
end

-- ───────────── Face target ─────────────
local faceGyro
local function clearFace()
    if faceGyro then pcall(function() faceGyro:Destroy() end); faceGyro = nil end
    local hum = getHumanoid()
    if hum then pcall(function() hum.AutoRotate = true end) end
end
local function faceTarget(pos)
    local root = getRoot()
    if not root or not pos then return end
    if not S.AutoFaceTarget then clearFace(); return end
    local above = S.AutoMobFarm and S.FarmPosition == 'Above Mob'
    if not faceGyro then
        faceGyro = Instance.new('BodyGyro')
        faceGyro.Name = 'NexaFaceTarget'
        faceGyro.P = 25000
        faceGyro.D = 500
        faceGyro.Parent = root
    end
    faceGyro.MaxTorque = above and Vector3.new(1e6, 1e6, 1e6) or Vector3.new(0, 1e6, 0)
    local hum = getHumanoid()
    if hum then hum.AutoRotate = false end
    pcall(function()
        faceGyro.CFrame = above and CFrame.lookAt(root.Position, pos, Vector3.new(0, 0, 1))
            or CFrame.lookAt(root.Position, Vector3.new(pos.X, root.Position.Y, pos.Z))
    end)
end

-- ───────────── Noclip ─────────────
local noclipParts = setmetatable({}, { __mode = 'k' })
local noclipConn
local function noclipStep()
    local char = getCharacter()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA('BasePart') then
            if p.CanCollide then noclipParts[p] = true end
            p.CanCollide = false
        end
    end
end
local function noclipWanted()
    return S.Noclip or (S.AutoMine and S.NoclipDuringAutoMine) or S.AutoMobFarm
end
local function stopNoclip()
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    for p in pairs(noclipParts) do if p and p.Parent then p.CanCollide = true end end
    noclipParts = setmetatable({}, { __mode = 'k' })
    local char = getCharacter()
    if char then
        for _, n in ipairs({ 'HumanoidRootPart', 'UpperTorso', 'LowerTorso' }) do
            local p = char:FindFirstChild(n)
            if p and p:IsA('BasePart') then p.CanCollide = true end
        end
    end
end
local function updateNoclip()
    if noclipWanted() then
        if not noclipConn then noclipConn = track(RunService.Stepped:Connect(noclipStep)) end
    else
        stopNoclip()
    end
end

-- ───────────── Movement ─────────────
local glideAtt, glideVel, hoverForce, hoverAtt, hoverVel
local function clearGlide()
    if glideVel then pcall(function() glideVel:Destroy() end); glideVel = nil end
    if glideAtt then pcall(function() glideAtt:Destroy() end); glideAtt = nil end
end
local function clearHover()
    if hoverVel then pcall(function() hoverVel:Destroy() end); hoverVel = nil end
    if hoverForce then pcall(function() hoverForce:Destroy() end); hoverForce = nil end
    if hoverAtt then pcall(function() hoverAtt:Destroy() end); hoverAtt = nil end
    local hum = getHumanoid()
    if hum then
        pcall(function() hum.AutoRotate = true end)
        pcall(function() hum.PlatformStand = false end)
        pcall(function() hum.WalkSpeed = 16 end)
    end
end
local function stopMoving()
    clearHover()
    clearGlide()
    local hum = getHumanoid()
    local root = getRoot()
    if hum and root then pcall(function() hum:MoveTo(root.Position) end) end
end
local function ensureHover()
    local root = getRoot()
    if not root then return end
    clearGlide()
    local hum = getHumanoid()
    if hum then pcall(function() hum.PlatformStand = false end) end
    if not hoverAtt then hoverAtt = Instance.new('Attachment'); hoverAtt.Name = 'NexaHoverAtt'; hoverAtt.Parent = root end
    if not hoverForce then hoverForce = Instance.new('BodyForce'); hoverForce.Name = 'NexaHoverGravity'; hoverForce.Parent = root end
    if not hoverVel then
        hoverVel = Instance.new('LinearVelocity')
        hoverVel.Name = 'NexaHoverVelocity'
        hoverVel.Attachment0 = hoverAtt
        hoverVel.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
        hoverVel.MaxForce = 100000
        hoverVel.Parent = root
    end
    hoverForce.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
    hoverVel.Enabled = true
end
local moveTo
local function hoverTo(pos)
    local hum, root = getHumanoid(), getRoot()
    if not hum or not root then return end
    local speed = math.clamp(S.MoveSpeed, 16, 120)
    local delta = pos - root.Position
    local mag = delta.Magnitude
    local dir = mag > 0.001 and delta.Unit or Vector3.zero
    if S.MoveMethod == 'Float / Hover Glide' then
        ensureHover()
        hoverVel.VectorVelocity = dir * math.min(speed, mag * 5)
    else
        moveTo(pos - Vector3.new(0, 4, 0))
    end
end
function moveTo(pos)
    local hum, root = getHumanoid(), getRoot()
    if not hum or not root then return end
    local speed = math.clamp(S.MoveSpeed, 16, 120)
    local delta = pos + Vector3.new(0, 4, 0) - root.Position
    local mag = delta.Magnitude
    local dir = mag > 0.001 and delta.Unit or Vector3.zero
    if S.MoveMethod == 'Float / Hover Glide' then
        ensureHover()
        hoverVel.VectorVelocity = dir * math.min(speed, mag * 4)
    elseif S.MoveMethod == 'Velocity Glide' then
        clearHover(); clearGlide()
        glideAtt = Instance.new('Attachment'); glideAtt.Name = 'NexaGlideAtt'; glideAtt.Parent = root
        glideVel = Instance.new('LinearVelocity')
        glideVel.Name = 'NexaGlideVelocity'
        glideVel.Attachment0 = glideAtt
        glideVel.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
        glideVel.MaxForce = 100000
        glideVel.Parent = root
        local s = math.clamp(speed, 16, 80)
        glideVel.VectorVelocity = Vector3.new(dir.X * s, 0, dir.Z * s)
    elseif S.MoveMethod == 'Smooth Tween' then
        clearHover(); clearGlide()
        hum.WalkSpeed = 16
        for i = 16, speed, math.max(4, (speed - 16) / 6) do
            hum.WalkSpeed = i
            pcall(function() hum:MoveTo(pos) end)
            task.wait(0.12)
        end
        hum.WalkSpeed = speed
    else
        clearHover(); clearGlide()
        hum.WalkSpeed = speed
        pcall(function() hum:MoveTo(pos) end)
    end
end

-- ───────────── Forge ─────────────
local function fireSignal(obj, signalName, ...)
    local args = { ... }
    local ok, sig = pcall(function() return obj[signalName] end)
    if not ok or not sig then return end
    if type(getconnections) == 'function' then
        for _, c in ipairs(getconnections(sig)) do pcall(function() c:Fire(table.unpack(args)) end) end
    end
    if type(firesignal) == 'function' then pcall(function() firesignal(sig, table.unpack(args)) end) end
end
local function forgeGui() return localPlayer.PlayerGui:FindFirstChild('Forge') end
local function forgeIdleAtSelect()
    if forgeController.ForgeActive then return false end
    local f = forgeGui()
    local sel = f and f:FindFirstChild('OreSelect')
    if not f or not sel then return false end
    for _, n in ipairs({ 'MeltMinigame', 'PourMinigame', 'HammerMinigame', 'EndScreen' }) do
        local g = f:FindFirstChild(n)
        if g and g.Visible then return false end
    end
    return true
end
local function forgeBusy()
    if forgeController.ForgeActive then return true end
    local f = forgeGui()
    if not f then return false end
    for _, n in ipairs({ 'MeltMinigame', 'PourMinigame', 'HammerMinigame', 'OreSelect', 'EndScreen' }) do
        local g = f:FindFirstChild(n)
        if g and g.Visible then return true end
    end
    return false
end
local hammerSeen, pourHeld, nextMoldClick = {}, false, 0
local function resetForgeRun()
    for k in pairs(hammerSeen) do hammerSeen[k] = nil end
    pourHeld = false
    nextMoldClick = 0
    S.ForgeSawMinigame = false
    S.ForgeCraftDoneAt = 0
    setStage('Idle')
end
local function closeEndScreen()
    local f = forgeGui()
    if not f then return end
    local endScreen = f:FindFirstChild('EndScreen')
    if endScreen then
        for _, path in ipairs({ 'Stats.Frame.AcceptButton', 'YesNo.Frame.Buttons.Yes', 'RecycleYesNo.Frame.Buttons.Yes', 'NamePopup.Frame.Buttons.Yes' }) do
            local node = endScreen
            for _, part in ipairs(string.split(path, '.')) do node = node and node:FindFirstChild(part) end
            if node then fireSignal(node, 'MouseButton1Click'); fireSignal(node, 'Activated') end
        end
    end
    if forgeController.ForgeActive then pcall(function() forgeController:EndForge() end) end
end
local function finishCraft()
    closeEndScreen()
    S.ForgeNextStart = os.clock() + 5
    resetForgeRun()
    S.ForgeCraftActive = false
end
local function nearestForge()
    local root = getRoot()
    local best, bestDist = nil, math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if d.Name == 'Forge' and (d:IsA('BasePart') or d:IsA('Model')) then
            local dist = root and ((d:IsA('BasePart') and d.Position or d:GetModelCFrame().Position) - root.Position).Magnitude or 0
            if dist < bestDist then best, bestDist = d, dist end
        end
    end
    return best
end
-- Speeds up the melt minigame by editing the game's own RenderStepped upvalues.
local function boostMelt()
    if type(getconnections) ~= 'function' or not debug.getupvalues then return false end
    for _, c in ipairs(getconnections(RunService.RenderStepped)) do
        local fn = c.Function
        if type(fn) == 'function' then
            local ok, ups = pcall(debug.getupvalues, fn)
            if ok and type(ups) == 'table' then
                local idx
                for i, v in ipairs(ups) do
                    if typeof(v) == 'Instance' and v.Name == 'MeltMinigame' then idx = i; break end
                end
                if idx then
                    local target = debug.getupvalue(fn, idx + 6)
                    if type(target) == 'number' and target > 0 then
                        pcall(function() debug.setupvalue(fn, idx + 5, target) end)
                        pcall(function() debug.setupvalue(fn, idx + 10, 1) end)
                        return true
                    end
                end
            end
        end
    end
    return false
end

local startingCraft = false
local function startCraftInner()
    S.ForgeCraftActive = true
    if next(S.SelectedForgeOres) == nil then S.ForgeCraftActive = false; return false end
    local f = forgeGui()
    local oreSelect = f and f:FindFirstChild('OreSelect')
    if not forgeIdleAtSelect() then S.ForgeCraftActive = false; return false end
    local station = nearestForge()
    if not station then S.ForgeCraftActive = false; return false end
    local function prompt() return station:FindFirstChildWhichIsA('ProximityPrompt', true) or station:FindFirstChildOfClass('ProximityPrompt') end

    if not forgeController.ForgeActive then
        if not pcall(function() forgeController:StartForge(station) end) then
            local p = prompt()
            if p and type(fireproximityprompt) == 'function' then pcall(fireproximityprompt, p) end
        end
        for _ = 1, 30 do if forgeController.ForgeActive then break end; task.wait(0.1) end
        if not forgeController.ForgeActive then S.ForgeCraftActive = false; return false end
        task.wait(0.4)
    end

    if not oreSelect or not oreSelect.Visible then
        local p = prompt()
        if not p then S.ForgeCraftActive = false; return false end
        if type(fireproximityprompt) == 'function' then pcall(fireproximityprompt, p) end
        for _ = 1, 30 do if oreSelect and oreSelect.Visible then break end; task.wait(0.1) end
        if not oreSelect or not oreSelect.Visible then S.ForgeCraftActive = false; return false end
        task.wait(0.4)
    end

    local forgeModule = uiController.Modules.Forge
    resetForgeRun()
    S.ForgeEquipBaseline = equipCount()

    local craftType = S.ForgeCraftType
    if replica.Data.Quests and replica.Data.Quests.Introduction5 and craftType == 'Weapon' then craftType = 'Armor' end
    local oresFrame = oreSelect:FindFirstChild('OresFrame')
    local itemTypes = oresFrame and oresFrame:FindFirstChild('ItemTypes')
    local typeBtn = itemTypes and itemTypes:FindFirstChild(craftType)
    if typeBtn then
        fireSignal(typeBtn, 'MouseButton1Click'); fireSignal(typeBtn, 'MouseButton1Down'); fireSignal(typeBtn, 'Activated')
    end
    pcall(function() forgeModule:SelectItemType(craftType) end)

    local wanted = math.floor(S.ForgeOreAmount)
    local need = math.max(0, wanted - addedOreTotal())
    local frame = oresFrame and oresFrame:FindFirstChild('Frame')
    local background = frame and frame:FindFirstChild('Background')
    local ores = {}
    for name in pairs(S.SelectedForgeOres) do
        local have = replica.Data.Inventory[name]
        if type(have) == 'number' and have > 0 and background and background:FindFirstChild(name) then ores[#ores + 1] = name end
    end
    table.sort(ores)
    if #ores == 0 then ores = { S.ForgeOre } end
    local owned = 0
    for _, name in ipairs(ores) do
        local have = replica.Data.Inventory[name]
        if type(have) == 'number' then owned = owned + have end
    end
    if owned < need then
        if forgeController.ForgeActive then pcall(function() forgeController:EndForge() end) end
        S.ForgeCraftActive = false
        S.ForgeNextStart = os.clock() + 10
        notify('Forge', 'Not enough ores (have ' .. owned .. ', need ' .. need .. '). Select another ore.', 'warning')
        return false
    end

    local tries = 0
    while addedOreTotal() < wanted and tries < need * 3 do
        tries = tries + 1
        local name = ores[(tries - 1) % #ores + 1]
        local btn = background and background:FindFirstChild(name)
        if btn and type(getconnections) == 'function' then
            local input = {
                UserInputType = Enum.UserInputType.MouseButton1, KeyCode = Enum.KeyCode.Unknown,
                Position = Vector2.new(), Delta = Vector2.zero, UserInputState = Enum.UserInputState.End,
            }
            for _, c in ipairs(getconnections(btn.InputBegan)) do pcall(function() c:Fire(input) end) end
            for _, c in ipairs(getconnections(btn.InputEnded)) do pcall(function() c:Fire(input) end) end
        else
            pcall(function() forgeModule:AddOre(name) end)
        end
        task.wait(0.35)
    end
    task.wait(0.3)
    local forgeBtn = oreSelect:FindFirstChild('Forge')
    if forgeBtn then
        S.ForgeNextStart = os.clock() + 12
        fireSignal(forgeBtn, 'Activated')
        return true
    end
    S.ForgeCraftActive = false
    return false
end
local function startCraft()
    if startingCraft or S.ForgeCraftActive then return false end
    startingCraft = true
    local ok, res = pcall(startCraftInner)
    startingCraft = false
    if not ok then S.ForgeCraftActive = false; return false end
    return res == true
end

-- ───────────── ESP cleanup ─────────────
local oreEsp, mobEsp = {}, {}
local function clearEspMap(map)
    for k, parts in pairs(map) do
        for _, p in pairs(parts) do if p.Parent then pcall(p.Destroy, p) end end
        map[k] = nil
    end
end
local function newEsp(parent, prefix, fill)
    local h = Instance.new('Highlight')
    h.Name = prefix .. 'ESP'
    h.FillTransparency = 0.75
    h.OutlineTransparency = 0.1
    if fill then h.FillColor = fill; h.OutlineColor = fill end
    h.Parent = parent
    local bb = Instance.new('BillboardGui')
    bb.Name = prefix .. 'Label'
    bb.Size = UDim2.new(0, 180, 0, 30)
    bb.StudsOffset = Vector3.new(0, 2.4, 0)
    bb.AlwaysOnTop = true
    bb.Parent = parent
    local t = Instance.new('TextLabel')
    t.Name = prefix .. 'Label'
    t.Size = UDim2.new(1, 0, 1, 0)
    t.BackgroundTransparency = 1
    t.TextStrokeTransparency = 0.5
    t.Font = Enum.Font.GothamBold
    t.TextSize = 14
    if fill then t.TextColor3 = Color3.fromRGB(255, 150, 150) end
    t.Parent = bb
    return { h = h, b = bb, t = t }
end

-- ───────────── Unload ─────────────
local function unload()
    running = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    connections = {}
    pcall(stopMoving)
    pcall(stopNoclip)
    pcall(clearFace)
    clearEspMap(oreEsp)
    clearEspMap(mobEsp)
    for _, d in ipairs(workspace:GetDescendants()) do
        local n = d.Name
        if n == 'NexaOreESP' or n == 'NexaOreLabel' or n == 'NexaMobESP' or n == 'NexaMobLabel' then pcall(d.Destroy, d) end
    end
    local char = getCharacter()
    if char then char:SetAttribute('EmoteWalkSpeed', nil) end
    local hum = getHumanoid()
    if hum then pcall(function() hum.WalkSpeed = 16 end) end
    if window then pcall(function() if window.Destroy then window:Destroy() elseif window.Gui then window.Gui:Destroy() end end) end
    window = nil
    if env[ENV_KEY] and env[ENV_KEY].Unload == unload then env[ENV_KEY] = nil end
end
_G.NexaForgeCleanup = unload

-- ───────────── Zentynal hub UI ─────────────
local HUB_URL = 'https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua'
local function loadHub()
    local src
    local ok, body = pcall(function() return game:HttpGet(HUB_URL .. '?t=' .. tostring(math.floor(os.time() / 60)), true) end)
    if ok and type(body) == 'string' and not body:find('^404') then src = body end
    if not src then pcall(function() src = request and request({ Url = HUB_URL, Method = 'GET' }).Body end) end
    if type(src) ~= 'string' or src:find('^404') then error('[Zentynal Forge] Could not download ZentynalHub.lua') end
    local fn, err = loadstring(src, '@ZentynalHub')
    if not fn then error('[Zentynal Forge] ZentynalHub failed to compile: ' .. tostring(err)) end
    return fn()
end
local hubOk, Hub = pcall(loadHub)
if not hubOk or type(Hub) ~= 'table' or type(Hub.Create) ~= 'function' then warn('[Zentynal Forge] Could not load interface: ' .. tostring(Hub)); unload(); return end
env[ENV_KEY] = { Unload = unload }

-- Remove leftover hub windows from an earlier run.
pcall(function()
    local roots = { game:GetService('CoreGui'), localPlayer:FindFirstChildOfClass('PlayerGui') }
    if type(gethui) == 'function' then roots[#roots + 1] = gethui() end
    for _, r in ipairs(roots) do
        if r then
            for _, g in ipairs(r:GetChildren()) do
                if g.Name == 'ZentynalWindow' or g.Name == 'NexaHub_Yurei' then pcall(g.Destroy, g) end
            end
        end
    end
end)

-- Settings persistence (small JSON file)
local CONFIG_DIR, CONFIG_FILE = 'Zentynal', 'Zentynal/TheForge.json'
local canSave = type(writefile) == 'function' and type(readfile) == 'function' and type(isfile) == 'function'
local function saveConfig()
    if not canSave then return end
    pcall(function()
        if type(isfolder) == 'function' and type(makefolder) == 'function' and not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
        local out = {}
        for _, k in ipairs(SAVE_KEYS) do out[k] = S[k] end
        for _, k in ipairs(SAVE_SETS) do out[k] = setKeys(S[k]) end
        writefile(CONFIG_FILE, HS:JSONEncode(out))
    end)
end
local saveQueued = false
local function queueSave()
    if saveQueued then return end
    saveQueued = true
    task.delay(1, function() saveQueued = false; saveConfig() end)
end
if canSave then
    pcall(function()
        if not isfile(CONFIG_FILE) then return end
        local data = HS:JSONDecode(readfile(CONFIG_FILE))
        if type(data) ~= 'table' then return end
        for _, k in ipairs(SAVE_KEYS) do if data[k] ~= nil and type(data[k]) == type(S[k]) then S[k] = data[k] end end
        for _, k in ipairs(SAVE_SETS) do
            if type(data[k]) == 'table' then
                S[k] = {}
                for _, v in ipairs(data[k]) do if type(v) == 'string' then S[k][v] = true end end
            end
        end
    end)
end
S.ForgeOre = setKeys(S.SelectedForgeOres)[1] or ''

-- Dropdown option lists
local oreFilterOptions = {}
for _, t in ipairs(ROCK_TYPES) do oreFilterOptions[#oreFilterOptions + 1] = '[Tier] ' .. t end
for _, ore in ipairs(OreList) do oreFilterOptions[#oreFilterOptions + 1] = ore.Name end
local forgeOreOptions = {}
for _, ore in ipairs(OreList) do forgeOreOptions[#forgeOreOptions + 1] = ore.Name end
table.sort(forgeOreOptions)
local weaponOptions, seenWeapon = { 'Keep Currently Equipped' }, {}
for _, item in pairs(replica.Data.Inventory.Equipments) do
    if type(item) == 'table' and item.GUID and Equipments.Items and Equipments.Items.Weapon and Equipments.Items.Weapon[item.Type] and not seenWeapon[item.Type] then
        seenWeapon[item.Type] = true
        weaponOptions[#weaponOptions + 1] = item.Type
    end
end
table.sort(weaponOptions, function(a, b)
    if a == 'Keep Currently Equipped' then return true end
    if b == 'Keep Currently Equipped' then return false end
    return a < b
end)
local mobOptions, seenMob = {}, {}
for k in pairs(Enemies) do if not seenMob[k] then seenMob[k] = true; mobOptions[#mobOptions + 1] = k end end
for k in pairs(Bosses) do if not seenMob[k] then seenMob[k] = true; mobOptions[#mobOptions + 1] = k end end
for _, m in ipairs(getMobs()) do local b = baseName(m); if not seenMob[b] then seenMob[b] = true; mobOptions[#mobOptions + 1] = b end end
table.sort(mobOptions)

local ui = {}
local built, buildErr = pcall(function()
    window = Hub.Create({
        Game = 'The Forge',
        Supported = true,
        Size = UDim2.fromOffset(820, 560),
        ToggleKey = Enum.KeyCode.RightShift,
    })
    local function toggle(sec, text, k, after)
        return sec:Toggle({ Text = text, Default = S[k] == true, Flag = 'Forge_' .. k, Callback = function(v)
            S[k] = v == true
            if after then after(S[k]) end
            queueSave()
        end })
    end
    local function slider(sec, text, k, min, max, inc, fmt)
        return sec:Slider({ Text = text, Min = min, Max = max, Increment = inc or 1, Default = S[k], Format = fmt or '%d', Flag = 'Forge_' .. k,
            Callback = function(v) S[k] = math.clamp(tonumber(v) or S[k], min, max); queueSave() end })
    end
    local function dropdown(sec, text, k, options, after)
        return sec:Dropdown({ Text = text, Options = options, Default = S[k], Flag = 'Forge_' .. k, Callback = function(v)
            if after then after(v) end
            S[k] = v
            queueSave()
        end })
    end
    local function multi(sec, text, k, options, after)
        return sec:Dropdown({ Text = text, Options = options, Multi = true, Default = setKeys(S[k]), Flag = 'Forge_' .. k, Callback = function(list)
            local set = {}
            for _, v in ipairs(list or {}) do set[v] = true end
            S[k] = set
            if after then after() end
            queueSave()
        end })
    end
    local function listText(set, empty) local l = setKeys(set); return #l == 0 and empty or table.concat(l, ', ') end

    window:AddGroup('The Forge')
    local tMine = window:AddTab('Mining', 'Farm')
    local tForge = window:AddTab('Auto Forge', 'Stats')
    local tCombat = window:AddTab('Combat', 'Combat')
    local tCredits = window:AddTab('Credits', 'Info')

    -- Mining
    local mine = tMine:Section('Auto mine', 'Left')
    toggle(mine, 'Auto mine', 'AutoMine', function(v) if not v then stopMoving() end; updateNoclip() end)
    toggle(mine, 'Infinite range', 'InfiniteRange')
    toggle(mine, 'Skip Lucky Blocks', 'SkipLuckyBlocks')
    toggle(mine, 'Auto swing tool', 'AutoSwing')
    slider(mine, 'Auto-mine range', 'MaxDistance', 20, 2500, 10, '%d studs')
    local oreFilterLabel
    ui.oreFilter = multi(mine, 'Ore / rock filter (none = all)', 'Selected', oreFilterOptions, function()
        setText(oreFilterLabel, 'Active filter: ' .. listText(S.Selected, 'All ores'))
    end)
    oreFilterLabel = mine:Label('Active filter: ' .. listText(S.Selected, 'All ores'))
    mine:Button({ Text = 'Reset to all ores', Callback = function()
        S.Selected = {}
        pcall(function() ui.oreFilter:Set({}, true) end)
        setText(oreFilterLabel, 'Active filter: All ores')
        queueSave()
        notify('Filter', 'Reset to all ores', 'success')
    end })

    local move = tMine:Section('Movement', 'Right')
    dropdown(move, 'Movement method', 'MoveMethod', { 'Float / Hover Glide', 'Velocity Glide', 'Fast WalkTo', 'Smooth Tween' }, function() stopMoving() end)
    slider(move, 'Move speed', 'MoveSpeed', 16, 120, 1, '%d studs/s')
    toggle(move, 'Noclip', 'Noclip', updateNoclip)
    toggle(move, 'Noclip during auto mine', 'NoclipDuringAutoMine', updateNoclip)

    local esp = tMine:Section('Ore ESP', 'Left')
    toggle(esp, 'Ore ESP', 'OreESP', function(v) if not v then clearEspMap(oreEsp) end end)
    slider(esp, 'ESP max distance', 'ESPMaxDistance', 50, 5000, 50, '%d studs')
    toggle(esp, 'Show HP', 'ShowHP')
    toggle(esp, 'Show distance', 'ShowDistance')
    toggle(esp, 'Show highlight', 'ShowHighlight')
    toggle(esp, 'Rarity colours', 'RarityColors')

    local sess = tMine:Section('Session & player', 'Right')
    ui.target = sess:Label('Current target: None')
    ui.mined = sess:Label('Rocks mined: 0')
    ui.mineStatus = sess:Label('Status: Ready')
    toggle(sess, 'Speed boost', 'SpeedBoost', function(v)
        if not v then
            local char = getCharacter()
            if char then char:SetAttribute('EmoteWalkSpeed', nil) end
            local hum = getHumanoid()
            if hum then pcall(function() hum.WalkSpeed = 16 end) end
        end
    end)
    slider(sess, 'WalkSpeed', 'CustomWalkSpeed', 16, 100, 1)
    toggle(sess, 'Anti-AFK', 'AntiAFK')

    -- Auto Forge
    local setup = tForge:Section('Forge setup', 'Left')
    dropdown(setup, 'Craft type', 'ForgeCraftType', { 'Weapon', 'Armor' })
    local forgeOreLabel
    ui.forgeOres = multi(setup, 'Use ores', 'SelectedForgeOres', forgeOreOptions, function()
        S.ForgeOre = setKeys(S.SelectedForgeOres)[1] or ''
        setText(forgeOreLabel, 'Active forge ores: ' .. listText(S.SelectedForgeOres, 'None'))
    end)
    forgeOreLabel = setup:Label('Active forge ores: ' .. listText(S.SelectedForgeOres, 'None'))
    setup:Button({ Text = 'Clear ores', Callback = function()
        S.SelectedForgeOres = {}
        S.ForgeOre = ''
        pcall(function() ui.forgeOres:Set({}, true) end)
        setText(forgeOreLabel, 'Active forge ores: None')
        queueSave()
        notify('Forge', 'Ores cleared', 'success')
    end })
    slider(setup, 'Ore amount', 'ForgeOreAmount', 1, 10, 1)
    toggle(setup, 'Auto-start forge', 'ForgeAutoStart', function(v)
        resetForgeRun()
        if v then
            S.ForgeNextStart = os.clock() + 1
            if next(S.SelectedForgeOres) == nil then notify('Forge', 'Select at least 1 ore in Use ores', 'warning')
            else notify('Forge', 'Auto-start armed: ' .. S.ForgeOre .. ' x' .. S.ForgeOreAmount, 'success') end
        else
            S.ForgeCraftActive = false
        end
    end)

    local mg = tForge:Section('Minigame auto-player', 'Right')
    ui.stage = mg:Label('Stage: Idle')
    toggle(mg, 'Auto-play minigames', 'ForgeAutoPlay', function() resetForgeRun() end)
    dropdown(mg, 'Target quality', 'ForgeQuality', { 'Masterwork (100%)', 'High Quality (95%)' })

    -- Combat
    local farm = tCombat:Section('Auto mob farm', 'Left')
    toggle(farm, 'Auto mob farm', 'AutoMobFarm', function(v) updateNoclip(); if not v then stopMoving(); clearFace() end end)
    toggle(farm, 'Prioritise bosses', 'PrioritizeBosses')
    dropdown(farm, 'Farm position', 'FarmPosition', { 'Behind Mob', 'Above Mob', 'Direct / WalkTo' })
    slider(farm, 'Farm offset', 'FarmOffset', 3, 14, 1, '%d studs')
    farm:Dropdown({ Text = 'Weapon', Options = weaponOptions, Default = 'Keep Currently Equipped', Callback = function(v)
        S.WeaponChoice = v
        if v == 'Keep Currently Equipped' then return end
        for _, item in pairs(replica.Data.Inventory.Equipments) do
            if type(item) == 'table' and item.GUID and item.Type == v then
                local ok, res = pcall(function() return characterService:EquipItem(item):await() end)
                notify('Combat', ok and ('Equipped ' .. v) or ('Equip failed: ' .. tostring(res)), ok and 'success' or 'error')
                break
            end
        end
    end })
    local mobFilterLabel
    ui.mobFilter = multi(farm, 'Mob filter (none = all)', 'SelectedMobs', mobOptions, function()
        setText(mobFilterLabel, 'Active mob filter: ' .. listText(S.SelectedMobs, 'All mobs'))
    end)
    mobFilterLabel = farm:Label('Active mob filter: ' .. listText(S.SelectedMobs, 'All mobs'))
    farm:Button({ Text = 'Reset to all mobs', Callback = function()
        S.SelectedMobs = {}
        pcall(function() ui.mobFilter:Set({}, true) end)
        setText(mobFilterLabel, 'Active mob filter: All mobs')
        queueSave()
        notify('Combat', 'Mob filter reset to all mobs', 'success')
    end })

    local aura = tCombat:Section('Kill aura & assist', 'Right')
    toggle(aura, 'Kill aura', 'KillAura', function(v) if not v then clearFace() end end)
    toggle(aura, 'Auto face target', 'AutoFaceTarget', function(v) if not v then clearFace() end end)
    toggle(aura, 'Auto block (while idle)', 'AutoBlock')
    toggle(aura, 'Mob ESP', 'MobESP', function(v) if not v then clearEspMap(mobEsp) end end)
    slider(aura, 'Mob ESP max distance', 'MobESPMaxDistance', 50, 5000, 50, '%d studs')
    ui.combat = aura:Label(S.CombatStatus)

    -- Credits
    local cr = tCredits:Section('Credits', 'Left')
    cr:Paragraph('The Forge', 'Script logic by ssn303 (NexaHub), used with permission.\nZentynal UI port.')
    cr:Button({ Text = 'Copy NexaHub Discord', Callback = function()
        local link = 'https://discord.gg/XPtXQfwCZD'
        if type(setclipboard) == 'function' then setclipboard(link) elseif type(toclipboard) == 'function' then toclipboard(link) end
        notify('Discord', 'Copied ' .. link, 'success')
    end })

    if type(Hub.AddSettings) == 'function' then Hub.AddSettings(window) end
end)
if not built then warn('[Zentynal Forge] UI error: ' .. tostring(buildErr)); unload(); return end
updateNoclip()

-- ───────────── Loops ─────────────
-- Auto mine
task.spawn(function()
    while running do
        task.wait(0.18)
        if S.AutoMine then
            local rock, dist = nearestRock(getRange(), true)
            if not rock then
                local any = nearestRock(nil, false)
                if any then moveTo(any:GetModelCFrame().Position) else stopMoving() end
            elseif rockHealth(rock) <= 0 then
                rockCooldown[rock] = os.clock() + 12
                stopMoving()
            elseif dist > 6 then
                moveTo(rock:GetModelCFrame().Position)
            else
                stopMoving()
                faceTarget(rock:GetModelCFrame().Position)
                swing('Pickaxe')
                if rockHealth(rock) <= 0 then
                    S.RocksMined = S.RocksMined + 1
                    rockCooldown[rock] = os.clock() + 12
                    if oreEsp[rock] then for _, p in pairs(oreEsp[rock]) do pcall(p.Destroy, p) end; oreEsp[rock] = nil end
                end
            end
        end
    end
end)

-- Ore ESP + mine status
task.spawn(function()
    while running do
        task.wait(0.35)
        if S.OreESP then
            for _, r in ipairs(getRocks()) do
                if rockAllowed(r) and distanceTo(r) <= S.ESPMaxDistance then
                    local e = oreEsp[r]
                    if not e then e = newEsp(r, 'NexaOre'); oreEsp[r] = e end
                    local col = (S.RarityColors and rarityColor[ROCK_RARITY[r.Name] or 'Common']) or Color3.fromRGB(255, 230, 150)
                    e.h.FillColor = col; e.h.OutlineColor = col; e.t.TextColor3 = col
                    e.h.Enabled = S.ShowHighlight
                    local txt = r.Name
                    if S.ShowHP then txt = txt .. ' - ' .. math.ceil(rockHealth(r)) .. ' / ' .. math.ceil(maxHealth(r)) .. ' HP' end
                    if S.ShowDistance then txt = txt .. ' [' .. math.floor(distanceTo(r)) .. 'm]' end
                    e.t.Text = txt
                end
            end
            for r, parts in pairs(oreEsp) do
                if not r.Parent or rockHealth(r) <= 0 or not rockAllowed(r) or distanceTo(r) > S.ESPMaxDistance then
                    for _, p in pairs(parts) do if p.Parent then pcall(p.Destroy, p) end end
                    oreEsp[r] = nil
                end
            end
        elseif next(oreEsp) then
            clearEspMap(oreEsp)
        end
        local r, d = nearestRock(nil, false)
        setText(ui.mineStatus, 'Status: ' .. (r and r.Name or 'none') .. ' | HP ' .. (r and math.ceil(rockHealth(r)) or 0)
            .. ' | ' .. (d == math.huge and 'n/a' or (math.floor(d) .. ' studs')) .. ' | ' .. S.MoveMethod .. ' ' .. S.MoveSpeed)
    end
end)

-- Forge minigames
track(RunService.RenderStepped:Connect(function()
    if not S.ForgeAutoPlay then
        if pourHeld then pourHeld = false; pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0) end) end
        return
    end
    local f = forgeGui()
    if not f then return end
    local melt, pour, hammer = f:FindFirstChild('MeltMinigame'), f:FindFirstChild('PourMinigame'), f:FindFirstChild('HammerMinigame')
    if (melt and melt.Visible) or (pour and pour.Visible) or (hammer and hammer.Visible) then S.ForgeSawMinigame = true end
    if melt and melt.Visible then
        setStage('Melting')
        boostMelt()
        pcall(function() melt.Bar.Area.Size = UDim2.fromScale(1, 1) end)
    elseif pour and pour.Visible then
        setStage('Pouring')
        local fr = pour:FindFirstChild('Frame')
        local line, area = fr and fr:FindFirstChild('Line'), fr and fr:FindFirstChild('Area')
        if line and area then
            local hold = line.Position.Y.Scale > area.Position.Y.Scale + area.Size.Y.Scale * 0.5
            if hold ~= pourHeld then
                pourHeld = hold
                pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, hold, game, 0) end)
            end
        end
    elseif hammer and hammer.Visible then
        setStage('Hammering')
        if os.clock() >= nextMoldClick then
            nextMoldClick = os.clock() + 0.25
            local debris = workspace:FindFirstChild('Debris')
            for _, mold in ipairs(debris and debris:GetChildren() or {}) do
                if mold.Name == 'Mold' then
                    local cd = mold:FindFirstChild('ClickDetector', true)
                    local part = mold:IsA('BasePart') and mold or mold:FindFirstChildWhichIsA('BasePart', true)
                    if cd and part then
                        if type(getconnections) == 'function' then
                            for _, c in ipairs(getconnections(cd.MouseClick)) do
                                pcall(function() c:Fire(localPlayer) end)
                                local fn = c.Function
                                if type(fn) == 'function' and debug.getupvalues then
                                    for i, v in ipairs(debug.getupvalues(fn)) do
                                        if type(v) == 'number' and v >= 0 and v <= 3 then pcall(function() debug.setupvalue(fn, i, 3) end); break end
                                    end
                                end
                            end
                        end
                        if type(fireclickdetector) == 'function' then pcall(fireclickdetector, cd) end
                        local sp = workspace.CurrentCamera:WorldToViewportPoint(part.Position)
                        task.spawn(function()
                            pcall(function() VIM:SendMouseButtonEvent(sp.X, sp.Y, 0, true, game, 0) end)
                            task.wait(0.05)
                            pcall(function() VIM:SendMouseButtonEvent(sp.X, sp.Y, 0, false, game, 0) end)
                        end)
                    end
                end
            end
        end
        for _, note in ipairs(hammer:GetChildren()) do
            if note:IsA('TextButton') and note.Name == 'Frame' and not hammerSeen[note] then
                hammerSeen[note] = true
                local circle = note:FindFirstChild('Circle', true)
                local startScale = circle and circle.Size.X.Scale or 1
                task.spawn(function()
                    local hit = startScale * 0.43181818181818
                    while note.Parent and circle and circle.Parent and circle.Size.X.Scale > hit do task.wait() end
                    if note.Parent then
                        for _, sig in ipairs({ 'MouseButton1Click', 'MouseButton1Down', 'Activated' }) do fireSignal(note, sig) end
                    end
                end)
            end
        end
    elseif forgeBusy() then
        setStage('Cooling & finishing')
    else
        setStage('Idle')
        pourHeld = false
    end
end))

-- Forge auto-start / finish
task.spawn(function()
    while running do
        task.wait(0.5)
        local f = forgeGui()
        local oreSelect = f and f:FindFirstChild('OreSelect')
        local noMinigame = true
        if f then
            for _, n in ipairs({ 'MeltMinigame', 'PourMinigame', 'HammerMinigame' }) do
                local g = f:FindFirstChild(n)
                if g and g.Visible then noMinigame = false end
            end
        end
        if S.ForgeCraftActive and S.ForgeSawMinigame and S.ForgeCraftDoneAt == 0 then
            local endScreen = f and f:FindFirstChild('EndScreen')
            if (endScreen and endScreen.Visible) or equipCount() > S.ForgeEquipBaseline
                or (noMinigame and oreSelect and oreSelect.Visible and addedOreTotal() == 0) then
                S.ForgeCraftDoneAt = os.clock() + 2.5
                notify('Forge', 'Craft finished, closing station', 'success')
            end
        end
        if S.ForgeCraftActive and S.ForgeCraftDoneAt > 0 and os.clock() >= S.ForgeCraftDoneAt then finishCraft() end
        if S.ForgeAutoStart and not startingCraft and not S.ForgeCraftActive and next(S.SelectedForgeOres) ~= nil
            and forgeIdleAtSelect() and os.clock() >= S.ForgeNextStart then
            if startCraft() then
                S.ForgeNextStart = os.clock() + 5
                notify('Forge', 'Started ' .. S.ForgeOre .. ' x' .. S.ForgeOreAmount, 'success')
            end
        end
    end
end)

-- Labels
task.spawn(function()
    while running do
        task.wait(0.4)
        local r = nearestRock(nil, false)
        setText(ui.target, 'Current target: ' .. (r and (r.Name .. ' (' .. math.ceil(rockHealth(r)) .. ' HP)') or 'None'))
        setText(ui.mined, 'Rocks mined: ' .. tostring(S.RocksMined))
        setText(ui.stage, 'Stage: ' .. tostring(S.ForgeStage))
        setText(ui.combat, S.CombatStatus)
    end
end)

-- Anti-AFK
pcall(function()
    track(localPlayer.Idled:Connect(function()
        if not S.AntiAFK then return end
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end))
end)

-- Auto mob farm
task.spawn(function()
    while running do
        task.wait(0.25)
        if S.AutoMobFarm then
            local mob, dist = nearestMob(getRange(), true, S.PrioritizeBosses)
            if not mob then
                S.CombatTargetPos = nil
                stopMoving(); clearFace()
                S.CombatStatus = 'Target: None | HP: 0 | Dist: n/a'
            elseif mobHealth(mob) <= 0 then
                mobCooldown[mob] = os.clock() + 12
                S.CombatTargetPos = nil
                stopMoving()
                S.CombatStatus = 'Target: None | HP: 0 | Dist: n/a'
            else
                equipWeapon()
                local cf = mob:GetModelCFrame()
                local pos = cf.Position
                S.CombatTargetPos = pos
                local above = S.FarmPosition == 'Above Mob'
                local goal = pos
                if S.FarmPosition == 'Behind Mob' then goal = pos - cf.LookVector * 5
                elseif above then goal = pos + Vector3.new(0, S.FarmOffset, 0) end
                local root = getRoot()
                local d3 = root and (root.Position - pos).Magnitude or dist
                local flat = above and root and Vector3.new(root.Position.X - pos.X, 0, root.Position.Z - pos.Z).Magnitude or d3
                faceTarget(pos)
                if flat > 6 then
                    if above then hoverTo(goal) else moveTo(goal - Vector3.new(0, 4, 0)) end
                else
                    if above then hoverTo(goal) else stopMoving() end
                    swing('^Weapon$')
                end
                S.CombatStatus = 'Target: ' .. baseName(mob) .. ' | HP: ' .. math.ceil(mobHealth(mob)) .. ' | Dist: ' .. math.floor(d3)
            end
        else
            if S.CombatTargetPos and not S.KillAura then S.CombatTargetPos = nil; clearFace() end
            if not S.KillAura then S.CombatStatus = 'Target: None | HP: 0 | Dist: n/a' end
        end
    end
end)

-- Kill aura
task.spawn(function()
    while running do
        task.wait(0.2)
        if S.KillAura then
            local best, bestDist = nil, math.huge
            for _, m in ipairs(getMobs()) do
                if mobAllowed(m) then
                    local d = distanceTo(m)
                    if d <= 18 and d < bestDist then best, bestDist = m, d end
                end
            end
            if best then
                local pos = best:GetModelCFrame().Position
                faceTarget(pos)
                equipWeapon()
                if not S.AutoMobFarm then
                    S.CombatTargetPos = pos
                    swing('^Weapon$')
                    S.CombatStatus = 'Target: ' .. baseName(best) .. ' | HP: ' .. math.ceil(mobHealth(best)) .. ' | Dist: ' .. math.floor(bestDist)
                end
            elseif not S.AutoMobFarm then
                S.CombatTargetPos = nil
                clearFace()
                S.CombatStatus = 'Target: None | HP: 0 | Dist: n/a'
            end
        end
    end
end)

-- Auto block (keeps the weapon ready when mobs are close and not attacking)
task.spawn(function()
    while running do
        task.wait(0.2)
        if S.AutoBlock and os.clock() >= blockUntil then
            for _, m in ipairs(getMobs()) do
                if mobAllowed(m) and distanceTo(m) <= 16 then equipWeapon(); break end
            end
        end
    end
end)

-- Keep facing the combat target
track(RunService.RenderStepped:Connect(function()
    local pos = S.CombatTargetPos
    if not S.AutoFaceTarget or not pos then
        if faceGyro and not S.AutoMine then clearFace() end
        return
    end
    local root = getRoot()
    if not root or not getHumanoid() then return end
    if (root.Position - Vector3.new(pos.X, root.Position.Y, pos.Z)).Magnitude > 25 then clearFace(); return end
    faceTarget(pos)
end))

-- Mob ESP
task.spawn(function()
    while running do
        task.wait(0.35)
        if S.MobESP then
            for _, m in ipairs(getMobs()) do
                if mobAllowed(m) and distanceTo(m) <= S.MobESPMaxDistance then
                    local e = mobEsp[m]
                    if not e then e = newEsp(m, 'NexaMob', Color3.fromRGB(255, 90, 90)); mobEsp[m] = e end
                    e.t.Text = '[' .. baseName(m) .. '] - ' .. math.ceil(mobHealth(m)) .. ' HP [' .. math.floor(distanceTo(m)) .. 'm]'
                end
            end
            for m, parts in pairs(mobEsp) do
                if not m.Parent or mobHealth(m) <= 0 or not mobAllowed(m) or distanceTo(m) > S.MobESPMaxDistance then
                    for _, p in pairs(parts) do if p.Parent then pcall(p.Destroy, p) end end
                    mobEsp[m] = nil
                end
            end
        elseif next(mobEsp) then
            clearEspMap(mobEsp)
        end
    end
end)

-- Speed boost
local function applySpeed()
    local char, hum = getCharacter(), getHumanoid()
    if not char or not hum then return end
    if S.SpeedBoost and not S.AutoMine and not S.AutoMobFarm then
        if char:GetAttribute('EmoteWalkSpeed') ~= S.CustomWalkSpeed then char:SetAttribute('EmoteWalkSpeed', S.CustomWalkSpeed) end
        if hum.WalkSpeed ~= S.CustomWalkSpeed then pcall(function() hum.WalkSpeed = S.CustomWalkSpeed end) end
    elseif char:GetAttribute('EmoteWalkSpeed') ~= nil then
        char:SetAttribute('EmoteWalkSpeed', nil)
    end
end
track(RunService.Heartbeat:Connect(function() if running then applySpeed() end end))
track(localPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if not running then return end
    noclipParts = setmetatable({}, { __mode = 'k' })
    faceGyro, hoverAtt, hoverForce, hoverVel, glideAtt, glideVel = nil, nil, nil, nil, nil, nil
    applySpeed()
end))

notify('The Forge', 'Loaded. Toggle with RightShift.', 'success')
