--[[ Zentynal | Rob Rush TEST v8 (Plus + Farm tab, glide movement instead of instant teleport)
	Downloads your current Rob Rush script, adds a new "Farm" tab (auto mask, auto loot, auto farm, door opening, bag/cash/tool checks), then runs it as one script.
	Nothing is changed in the zen repo. If the script layout changes and an anchor is missing, it stops with a clear error.
]]

local SRC = "https://raw.githubusercontent.com/zen56399-oss/Beyondnen/main/RobRush"
local src = game:HttpGet(SRC)
src = (string.gsub(src, "\r\n", "\n"))

local function splice(find, build, after)
	local a, b = string.find(src, find, 1, true)
	assert(a, "[Zentynal] Rob Rush Plus: anchor not found: " .. find)
	if after then
		src = string.sub(src, 1, b) .. build .. string.sub(src, b + 1)
	else
		src = string.sub(src, 1, a - 1) .. build .. string.sub(src, a)
	end
end

-- 1) config defaults (saved with the profile)
splice("Prompt_Instant = false, Prompt_ReachMult = 1,", [==[
    AutoLoot_Enabled = false, AutoLoot_Nodes = true, AutoLoot_Cash = true, AutoLoot_Bags = true, AutoLoot_Cargo = false, AutoLoot_Reach = 12, AutoLoot_Delay = 0.4,
    AutoFarm_Enabled = false, AutoFarm_Range = 400, AutoFarm_TP = true, AutoFarm_TPSpeed = 40, AutoMask_Enabled = false,
    Farm_Doors = true, Farm_BagGuard = true, Farm_CashGuard = true, Farm_ToolGuard = true, Farm_Safes = true, Farm_MinFree = 1, Farm_Debug = false,]==], true)

-- 2) logic, placed before the mobile gui block
splice('local mobileGui = Instance.new("ScreenGui")', [==[
;(function()
local CollectionService = game:GetService("CollectionService")
local rsvc = game:GetService("ReplicatedStorage")
local lootPrompts, lootScanT, lootFired = {}, 0, setmetatable({}, { __mode = "k" })
local lootBusy = false
local function dbg(...)
    if Config.Farm_Debug then print("[Farm]", ...) end
end

-- ===== game data (the game's own Loot module, with a safe fallback) =====
local LootMod
pcall(function()
    local rc = rsvc:FindFirstChild("RobRushCharacter")
    local m = rc and rc:FindFirstChild("Loot")
    if m then LootMod = require(m) end
end)
local CASH_CAP = (LootMod and LootMod.CASH_CAPACITY) or 50000
local function attr(name)
    local v = LocalPlayer:GetAttribute(name)
    if v == nil and LocalPlayer.Character then v = LocalPlayer.Character:GetAttribute(name) end
    return v
end
local function decodeInv(raw)
    if LootMod and LootMod.decode then
        local ok, a, n, c = pcall(LootMod.decode, raw)
        if ok then return a, n, c end
    end
    local names, counts, n = {}, {}, 0
    for v in (tostring(raw or "") .. ","):gmatch("([^,]*),") do
        n = n + 1
        if v ~= "" then
            local nm, ct = v:match("^(.-)%*(%d+)$")
            names[n] = nm or v
            counts[n] = tonumber(ct)
        end
    end
    return names, n, counts
end
-- returns used slots, total slots, and a name -> count table. total is 0 when unknown.
local function bagInfo()
    local raw = attr("RRInv")
    if raw == nil then return 0, 0, {} end
    local names, n, counts = decodeInv(raw)
    local used, have = 0, {}
    for i = 1, n do
        if names[i] then
            used = used + 1
            have[names[i]] = (have[names[i]] or 0) + (counts[i] or 1)
        end
    end
    return used, n, have
end
local function bagFull()
    local used, total = bagInfo()
    return total > 0 and (total - used) < math.max(1, Config.Farm_MinFree or 1)
end
local function cashFull()
    return (tonumber(attr("RRDirtyCash")) or 0) >= CASH_CAP - 100
end
-- Tools the game needs for special prompts (Mini Drill for safes, etc.)
local TOOL_FOR = {
    RRDrill = { "mini_drill_1", "drill_1" },
}
local function haveTool(ids)
    local _, _, have = bagInfo()
    for _, id in ipairs(ids) do
        if (have[id] or 0) > 0 then return true end
    end
    return false
end

-- ===== finding loot =====
local function lootKind(p)
    -- RRDrill = "Place Mini Drill" on safes (only enabled when you own a Mini Drill)
    if p.Name == "RRLootPrompt" or p.Name == "RRDrill" then
        local o = p.Parent
        for _ = 1, 6 do
            if not o or o == workspace then break end
            if o.Name:find("Cash") then return "AutoLoot_Cash" end
            o = o.Parent
        end
        if p.Name == "RRDrill" then return "Farm_Safes" end
        return "AutoLoot_Nodes"
    end
    local o = p.Parent
    for _ = 1, 5 do
        if not o or o == workspace then break end
        local n = o.Name
        if n:find("LootNode") then return "AutoLoot_Nodes" end
        if n:find("CashPile") then return "AutoLoot_Cash" end
        if n == "RRDeathBags" then return "AutoLoot_Bags" end
        if n == "RRCargo" then return "AutoLoot_Cargo" end
        o = o.Parent
    end
    return nil
end
local function scanLootPrompts()
    local list = {}
    local function scan(root)
        if not root then return end
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                local k = lootKind(d)
                if k then list[#list + 1] = { p = d, k = k } end
            end
        end
    end
    scan(workspace:FindFirstChild("LootyMap"))
    scan(workspace:FindFirstChild("RRDeathBags"))
    scan(workspace:FindFirstChild("RRCargo"))
    lootPrompts = list
end
local function ensureScan()
    local now = tick()
    if now - lootScanT > 2 then lootScanT = now; pcall(scanLootPrompts) end
end
local function lootPromptPos(p)
    local a = p.Parent
    if not a then return nil end
    if a:IsA("Attachment") then return a.WorldPosition end
    if a:IsA("BasePart") then return a.Position end
    if a:IsA("Model") then return a:GetPivot().Position end
    return nil
end
-- is the prompt allowed by the smart checks? (bag room, cash room, tool owned)
local function allowed(e)
    local p, k = e.p, e.k
    if k == "AutoLoot_Cash" then
        if Config.Farm_CashGuard and cashFull() then return false end
    else
        if Config.Farm_BagGuard and bagFull() then return false end
    end
    if Config.Farm_ToolGuard then
        local need = TOOL_FOR[p.Name]
        if need and not haveTool(need) then return false end
    end
    return true
end

-- Hold prompts (Steal/Break/Search) need the full hold time. Stay still until it ends.
-- pin (optional CFrame): spot where the hold started. If the server moves us away from it, the hold is stopped
-- (re-teleporting here made the server pull us back and forth).
local function activate(p, pin)
    if lootBusy then return end
    local hold = p.HoldDuration or 0
    if hold <= 0 then
        pcall(fireproximityprompt, p)
        return
    end
    lootBusy = true
    task.spawn(function()
        pcall(function()
            p:InputHoldBegin()
            local t0 = tick()
            while tick() - t0 < hold + 0.25 and p.Parent and p.Enabled do
                if pin then
                    local c = LocalPlayer.Character
                    local r = c and c:FindFirstChild("HumanoidRootPart")
                    if r and (r.Position - pin.Position).Magnitude > 6 then
                        dbg("hold stopped: moved away from loot")
                        break
                    end
                    if r then r.AssemblyLinearVelocity = Vector3.zero end
                end
                task.wait(0.05)
            end
            p:InputHoldEnd()
        end)
        task.wait(0.3)
        if p.Parent and p.Enabled then pcall(fireproximityprompt, p) end
        lootBusy = false
    end)
end

-- ===== doors =====
-- Doors are tagged RRDoor (swing) or RRMovable (slide/hinge). The game blocks a loot prompt while a closed door is between you and it.
local doorCool = setmetatable({}, { __mode = "k" })
local function doorPrompts()
    local list = {}
    local seen = {}
    local function add(p)
        if seen[p] or not p.Enabled then return end
        local txt = string.lower((p.ActionText or "") .. " " .. (p.ObjectText or ""))
        if txt:find("close") and not txt:find("open") then return end
        seen[p] = true
        list[#list + 1] = p
    end
    for _, tag in ipairs({ "RRDoor", "RRMovable" }) do
        for _, inst in ipairs(CollectionService:GetTagged(tag)) do
            if inst:GetAttribute("RROpen") ~= true then
                for _, d in ipairs(inst:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then add(d) end
                end
                if inst.Parent then
                    for _, d in ipairs(inst.Parent:GetChildren()) do
                        if d:IsA("ProximityPrompt") then add(d) end
                    end
                end
            end
        end
    end
    local map = workspace:FindFirstChild("LootyMap")
    if map then
        for _, d in ipairs(map:GetDescendants()) do
            if d:IsA("ProximityPrompt") and not lootKind(d) then
                local t = string.lower(d.ActionText or "")
                if t == "open" or t:find("^open ") then add(d) end
            end
        end
    end
    return list
end
local function sightBlocked(root, char, p, pos)
    local head = char:FindFirstChild("Head") or root
    local ignore = { char }
    local target = p.Parent
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.RespectCanCollide = true
    local origin = head.Position
    for _ = 1, 5 do
        rp.FilterDescendantsInstances = ignore
        local dir = pos - origin
        local r = workspace:Raycast(origin, dir, rp)
        if not r then return false end
        local hit = r.Instance
        if target and (hit == target or hit:IsDescendantOf(target) or (target.Parent and hit:IsDescendantOf(target.Parent))) then return false end
        if hit.Transparency >= 0.95 or not hit.CanCollide then
            ignore[#ignore + 1] = hit
        else
            return true, hit
        end
    end
    return true
end
local function approach(root, pos)
    root.AssemblyLinearVelocity = Vector3.zero
    root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    return root.CFrame
end
-- The server pulls you back after an instant teleport. Glide there in small steps at a set speed instead.
-- Returns true when we arrived and stayed there. If the server pulls us back, the speed is lowered for next time.
local glideCut = nil
local function travel(root, pos)
    local char = root.Parent
    if not char then return false end
    local goal = pos + Vector3.new(0, 3, 0)
    local speed = math.clamp(tonumber(Config.AutoFarm_TPSpeed) or 40, 10, 200)
    if glideCut then speed = math.min(speed, glideCut) end
    local parts = {}
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") and d.CanCollide then parts[#parts + 1] = d end
    end
    local pulled = false
    local last = root.Position
    local t0 = tick()
    while root.Parent and (goal - root.Position).Magnitude > 1 do
        if not Config.AutoFarm_Enabled or tick() - t0 > 40 then break end
        local dt = RunService.Heartbeat:Wait()
        if (root.Position - last).Magnitude > 12 then pulled = true; break end
        local delta = goal - root.Position
        local stepLen = math.min(delta.Magnitude, speed * dt)
        for _, b in ipairs(parts) do b.CanCollide = false end
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = CFrame.new(root.Position + delta.Unit * stepLen)
        last = root.Position
    end
    for _, b in ipairs(parts) do if b.Parent then b.CanCollide = true end end
    root.AssemblyLinearVelocity = Vector3.zero
    if not pulled then
        task.wait(0.35)
        pulled = (goal - root.Position).Magnitude > 8
    end
    if pulled then
        glideCut = math.max(16, math.floor(speed * 0.7))
        dbg("pulled back by the server, glide speed now", glideCut)
        return false
    end
    return true
end
-- opens closed doors near a spot. returns true if it tried at least one door.
local function openDoorsNear(root, around, radius)
    local now = tick()
    local tried = false
    for _, dp in ipairs(doorPrompts()) do
        local dpos = lootPromptPos(dp)
        if dpos and (dpos - around).Magnitude <= radius and (doorCool[dp] or 0) < now then
            doorCool[dp] = now + 20
            dbg("opening door", dp:GetFullName(), dp.ActionText)
            if not travel(root, dpos) then return tried end
            task.wait(0.25)
            pcall(function()
                if (dp.HoldDuration or 0) > 0 then
                    dp:InputHoldBegin(); task.wait(dp.HoldDuration + 0.2); dp:InputHoldEnd()
                else
                    fireproximityprompt(dp)
                end
            end)
            task.wait(0.7)
            tried = true
        end
    end
    return tried
end

-- ===== auto loot (only prompts already in reach) =====
bind(RunService.Heartbeat, function()
    if not Config.AutoLoot_Enabled or type(fireproximityprompt) ~= "function" or lootBusy then return end
    ensureScan()
    local now = tick()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, e in ipairs(lootPrompts) do
        local p = e.p
        if p.Parent and p.Enabled and Config[e.k] ~= false and (not lootFired[p] or now - lootFired[p] >= Config.AutoLoot_Delay + 1.5) and allowed(e) then
            local pos = lootPromptPos(p)
            if pos and (pos - root.Position).Magnitude <= math.min(p.MaxActivationDistance, Config.AutoLoot_Reach) then
                lootFired[p] = now
                activate(p)
                return
            end
        end
    end
end)

-- ===== auto farm =====
local farmSkip = setmetatable({}, { __mode = "k" })
local farmTries = setmetatable({}, { __mode = "k" })
local farmNote = 0
-- The game splits most loot into several steps (default 3, bank cash 7-12, dumpsters 9).
-- The farm now stays on one target and repeats it until the prompt is gone/disabled, instead of jumping away after step 1.
local FARM_MAX_STEPS = 14
local FARM_MAX_TIME = 90
local farmCur = nil -- { p, k, steps, t0, pin }
local function farmNotify(msg)
    if tick() - farmNote > 20 then farmNote = tick(); Notify("Farm", msg, "info") end
end
-- the game sets MaxActivationDistance = 0 on prompts you cannot use (wrong role, or cargo in hands)
local function usable(p)
    return p.Parent ~= nil and (p.MaxActivationDistance or 0) > 0
end
local function cargoInHands(char)
    return char and char:GetAttribute("RRCargo") ~= nil
end
local function farmStep()
    ensureScan()
    local now = tick()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then farmCur = nil; return end
    if lootBusy then return end
    if cargoInHands(char) then
        farmCur = nil
        farmNotify("You are carrying cargo. Loot prompts are locked until you drop or deliver it.")
        return
    end
    if Config.Farm_BagGuard and bagFull() then farmCur = nil; farmNotify("Bag is full. Sell at a Fence, then the farm continues."); return end

    -- keep working the current target until it is finished
    if farmCur then
        local p = farmCur.p
        local done = not usable(p) or not p.Enabled
        local stuck = farmCur.steps >= FARM_MAX_STEPS or now - farmCur.t0 > FARM_MAX_TIME
        if done or stuck or not allowed(farmCur) or Config[farmCur.k] == false then
            dbg(done and "finished" or "giving up", p:GetFullName(), "steps", farmCur.steps)
            farmSkip[p] = now + (done and 8 or 90)
            if done then farmTries[p] = nil end
            farmCur = nil
        else
            local pos = lootPromptPos(p)
            if not pos then farmCur = nil; return end
            local reach = math.min(p.MaxActivationDistance, 10)
            if (pos - root.Position).Magnitude > reach - 1 then
                if not Config.AutoFarm_TP then hum:MoveTo(pos); return end
                if not travel(root, pos) then farmCur = nil; return end
                farmCur.pin = root.CFrame
            end
            farmCur.steps = farmCur.steps + 1
            activate(p, Config.AutoFarm_TP and farmCur.pin or nil)
            return
        end
    end

    -- pick the nearest allowed target
    local best, bd = nil, Config.AutoFarm_Range
    for _, e in ipairs(lootPrompts) do
        local p = e.p
        if usable(p) and Config[e.k] ~= false and (farmSkip[p] or 0) < now and allowed(e) then
            local pos = lootPromptPos(p)
            local d = pos and (pos - root.Position).Magnitude
            if d and d < bd and (p.Enabled or Config.Farm_Doors) then best, bd = e, d end
        end
    end
    if not best then return end
    local p = best.p
    local pos = lootPromptPos(p)
    if not pos then return end
    dbg("target", p:GetFullName(), "enabled", p.Enabled, "hold", p.HoldDuration)
    local pin = Config.AutoFarm_TP and root.CFrame or nil
    -- go there
    if (pos - root.Position).Magnitude > math.min(p.MaxActivationDistance, 10) - 1 then
        if Config.AutoFarm_TP then
            if not travel(root, pos) then farmSkip[p] = now + 4; return end
            pin = root.CFrame
        else
            hum:MoveTo(pos)
        end
        local t0 = tick()
        while not Config.AutoFarm_TP and tick() - t0 < 12 and (lootPromptPos(p) or pos) and ((lootPromptPos(p) or pos) - root.Position).Magnitude > 8 and Config.AutoFarm_Enabled do
            task.wait(0.2)
        end
        task.wait(0.2)
    end
    if not p.Parent then return end
    -- door check: prompt disabled or a wall between us and it
    local blocked = (not p.Enabled) or sightBlocked(root, char, p, pos)
    if blocked and Config.Farm_Doors then
        if openDoorsNear(root, pos, 45) then
            if Config.AutoFarm_TP then
                if not travel(root, pos) then farmSkip[p] = now + 4; return end
                pin = root.CFrame
            end
            task.wait(0.4)
            blocked = (not p.Enabled) or sightBlocked(root, char, p, pos)
        end
    end
    if not p.Enabled then
        farmSkip[p] = now + 45
        dbg("skip (prompt disabled)", p:GetFullName())
        return
    end
    farmTries[p] = (farmTries[p] or 0) + 1
    if farmTries[p] > 3 then farmSkip[p] = now + 90; farmTries[p] = nil; return end
    farmCur = { p = p, k = best.k, steps = 1, t0 = now, pin = pin }
    activate(p, Config.AutoFarm_TP and pin or nil)
end
task.spawn(function()
    while task.wait(0.3) do
        if Config.AutoFarm_Enabled and type(fireproximityprompt) == "function" then
            local ok, err = pcall(farmStep)
            if not ok then dbg("farm error", err) end
        end
    end
end)

-- Auto mask: same steps the game's own Mask key does (maskstart, wait for the bar, mask)
task.spawn(function()
    while task.wait(1.5) do
        if Config.AutoMask_Enabled then
            pcall(function()
                local rc = rsvc:FindFirstChild("RobRushCharacter")
                local ev = rc and rc:FindFirstChild("CharacterEvent")
                local Roles = rc and require(rc:FindFirstChild("Roles"))
                if not (ev and Roles) then return end
                if Roles.of(LocalPlayer) == Roles.CIVILIAN then
                    ev:FireServer("maskstart")
                    task.wait((Roles.MASK_TIME or 3) + 0.3)
                    if Roles.of(LocalPlayer) == Roles.CIVILIAN then ev:FireServer("mask") end
                    task.wait(5) -- game role change cooldown
                end
            end)
        end
    end
end)
end)()
]==], false)

-- 3) new Farm tab (tab is created next to the other tabs)
splice('local ConfigTab    = Window:AddTab("Config", "Config")', [==[
local FarmTab      = Window:AddTab("Farm", "Movement")
]==], false)

-- 4) Farm tab sections (placed before the Movement tab sections)
splice("local moveSec", [==[
local farmMain = FarmTab:Section("Money farm", "Left")
farmMain:Label("Turn on Auto mask first. Loot that pays well needs you to be a Criminal.")
toggle(farmMain, "Auto mask (become criminal)", "AutoMask_Enabled")
toggle(farmMain, "Auto farm (go to loot and take it)", "AutoFarm_Enabled")
toggle(farmMain, "Glide to loot (off = walk)", "AutoFarm_TP")
slider(farmMain, "Glide speed (studs/s, lower if pulled back)", "AutoFarm_TPSpeed", 16, 150, 1)
toggle(farmMain, "Auto loot (only what is in reach)", "AutoLoot_Enabled")
slider(farmMain, "Farm range (studs)", "AutoFarm_Range", 50, 1500, 10)

local farmWhat = FarmTab:Section("What to take", "Right")
toggle(farmWhat, "Loot nodes (Steal / Search / Break)", "AutoLoot_Nodes")
toggle(farmWhat, "Cash piles", "AutoLoot_Cash")
toggle(farmWhat, "Safes (needs a Mini Drill)", "Farm_Safes")
toggle(farmWhat, "Death bags", "AutoLoot_Bags")
toggle(farmWhat, "Cargo", "AutoLoot_Cargo")

local farmSmart = FarmTab:Section("Smart checks", "Left")
farmSmart:Label("Skips loot you cannot take right now.")
toggle(farmSmart, "Stop when bag is full", "Farm_BagGuard")
slider(farmSmart, "Free bag slots to keep", "Farm_MinFree", 1, 6, 1)
toggle(farmSmart, "Skip cash when cash is full", "Farm_CashGuard")
toggle(farmSmart, "Skip loot that needs a tool you lack", "Farm_ToolGuard")

local farmDoor = FarmTab:Section("Doors and timing", "Right")
toggle(farmDoor, "Open closed doors first", "Farm_Doors")
slider(farmDoor, "Loot reach (studs)", "AutoLoot_Reach", 4, 30, 1)
slider(farmDoor, "Delay between loots (s)", "AutoLoot_Delay", 0.1, 2, 0.1)
toggle(farmDoor, "Debug prints (F9 console)", "Farm_Debug")

]==], false)

local fn, err = loadstring(src, "=RobRushPlus")
assert(fn, "[Zentynal] Rob Rush Plus failed to compile: " .. tostring(err))
fn()
