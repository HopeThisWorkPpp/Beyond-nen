-- Grow Wings v1.0.0 (Zentynal Hub)
-- Rebuilt from the Mystrix Hub v1.1 reconstruction onto the Zentynal UI.
-- Not tested in-game yet. Auto Sell uses a best-guess remote (see sendSellRequest).

local PlaceId = 135213262003668

if game.PlaceId ~= PlaceId then
    if type(getgenv) == "function" then
        local env = getgenv()
        if type(env.__GWHubStop) == "function" then
            pcall(env.__GWHubStop)
            env.__GWHubStop = nil
        end
    end
    warn(("[Zentynal] Wrong game. This hub only runs on PlaceId %d (current: %d)."):format(PlaceId, game.PlaceId))
    return
end

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService       = game:GetService("HttpService")
local VirtualUser       = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local genv = (type(getgenv) == "function" and getgenv()) or _G
local Hub = genv.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()

local env = genv

if type(env.__GWHubStop) == "function" then
    pcall(env.__GWHubStop)
end

local VERSION = "v1.0.0"

-- ═══════════════════════════════════════════════════════════════════════
-- State
-- ═══════════════════════════════════════════════════════════════════════

local State = {
    Alive       = true,
    LastError   = nil,
    Connections = {},
    Threads     = {},
}

local Window -- set once the UI is built

local function connect(signal, callback)
    local conn = signal:Connect(callback)
    table.insert(State.Connections, conn)
    return conn
end

local function isAlive()
    return State.Alive
end

local function notify(title, content, duration)
    if Window and Window.Notify then
        pcall(Window.Notify, Window, { Title = title, Content = content, Duration = duration or 4 })
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Game modules and remotes
-- ═══════════════════════════════════════════════════════════════════════

local GrowWings     = ReplicatedStorage:WaitForChild("GrowWings")
local ClientFolder  = GrowWings:WaitForChild("Client")
local SharedFolder  = GrowWings:WaitForChild("Shared")

local Config    = require(SharedFolder:WaitForChild("Config"))
local Util      = require(SharedFolder:WaitForChild("Util"))
local PetIcons  = require(SharedFolder:WaitForChild("PetIcons"))
local Store     = require(ClientFolder:WaitForChild("Store"))
local Flight    = require(ClientFolder:WaitForChild("Flight"))
local HomeZone  = require(ClientFolder:WaitForChild("HomeZone"))
local Feathers  = require(ClientFolder:WaitForChild("Feathers"))
local Molt      = require(ClientFolder:WaitForChild("Molt"))
local Reveal    = require(ClientFolder:WaitForChild("Reveal"))
local PrizeRoll = require(ClientFolder:WaitForChild("PrizeRoll"))
local Remotes   = GrowWings:WaitForChild("Remotes")
-- Gap (1) in the source: this path was not recovered for certain.
local PetsFolder = GrowWings:WaitForChild("Runtime"):WaitForChild("Pets")

-- ═══════════════════════════════════════════════════════════════════════
-- Settings tables
-- ═══════════════════════════════════════════════════════════════════════

local Farm = {
    Running = false, Index = false,
    Mode = "Auto",          -- "Auto" (stamina-budgeted) or "Highest CPS"
    Skip = true,            -- skip banking cutscenes
    Epoch = 0,
    Species = {}, Mutations = {},
    CPSEnabled = false, Minimum = 0, Maximum = math.huge,
    Delay = 0.5, NextAttempt = 0,
    Entries = {}, Patches = {},
    Steals = 0, TrainAfter = 0, Held = false, Hold = false,
    TrainBlockedUntil = 0,
    IndexNotice = false, IndexOrder = false, IndexGoal = false, IndexSpawned = false,
    TrainSeconds = 10, TrainWaiting = false, Training = false,
    Cooldowns = setmetatable({}, { __mode = "k" }),
    PendingBank = {},
}

local Main = {
    Grow = false, Feathers = false,
    Pen = false, Wings = false, PenDelay = 1, WingsDelay = 1,
    Upgrades = false, Gifts = false, IndexRewards = false,
    Ability = false, Rebirth = false, AntiAfk = true,
}

local function newFilter()
    return { Rarities = {}, Models = {}, Mutations = {}, Sizes = {}, CPS = 0, Size = 0 }
end

local Animals = {
    AutoSell = false, SellNow = false,
    Sell = newFilter(), Hook = newFilter(),
    Webhook = false, URL = "",
    Queue = {}, Seen = {},
}

-- ═══════════════════════════════════════════════════════════════════════
-- Helpers
-- ═══════════════════════════════════════════════════════════════════════

local function isFarmActive()
    return Farm.Running or Farm.Index
end

local function isRunCurrent(epoch)
    return isAlive() and isFarmActive() and (epoch == nil or epoch == Farm.Epoch)
end

local function getCharacter()
    local character = LocalPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not (root and humanoid and humanoid.Health > 0) then return end
    return root, humanoid, character
end

local function getCarryCount()
    local count = LocalPlayer:GetAttribute("CarryCount")
    if type(count) == "number" then return count end
    local carryingId = LocalPlayer:GetAttribute("CarryingPetId") or ""
    return carryingId ~= "" and 1 or 0
end

local function fireRemote(name, ...)
    local remote = Remotes:FindFirstChild(name)
    if not (remote and remote:IsA("RemoteEvent")) then return false end
    remote:FireServer(...)
    return true
end

local function invokeRemote(name, ...)
    local remote = Remotes:FindFirstChild(name)
    if remote and remote:IsA("RemoteFunction") then
        return remote:InvokeServer(...)
    end
    return false
end

local function stopTraining()
    if Farm.Training then
        Farm.Training = false
        if Flight.Mode() == "Current" then pcall(Flight.ToggleCurrent) end
        pcall(fireRemote, "Current", false)
    end
end

local function teleportTo(position)
    local root, _, character = getCharacter()
    if not root then return false end
    local target = CFrame.new(position) * root.CFrame.Rotation
    pcall(Flight.SendHome, target)
    if (root.Position - position).Magnitude > 2 then
        character:PivotTo(target)
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    return true
end

local function returnToPen()
    stopTraining()
    local root, humanoid = getCharacter()
    local penFloor = HomeZone.PenFloor()
    if root and penFloor then
        local spot = HomeZone.Target(root.Position)
        return teleportTo(Vector3.new(
            spot.X,
            penFloor.Position.Y + (penFloor.Size.Y / 2) + humanoid.HipHeight + (root.Size.Y / 2),
            spot.Z
        ))
    end
    return false
end

local function waitUntil(predicate, timeout, shouldContinue)
    local deadline = os.clock() + timeout
    while true do
        if not (isAlive() and (not shouldContinue or shouldContinue()) and os.clock() < deadline) then
            return false
        end
        if predicate() then break end
        task.wait(0.1)
    end
    return true
end

local function isBusyWithSequence()
    return Molt.Busy() or Reveal.Busy() or PrizeRoll.Busy()
end

local function ensureGrounded()
    if LocalPlayer:GetAttribute("FlightState") == "Grounded" then return true end
    if not returnToPen() then return false end
    return waitUntil(function()
        return LocalPlayer:GetAttribute("FlightState") == "Grounded"
    end, 2)
end

-- Zentynal multi dropdowns pass a list; turn it into a set. Empty set = no filter.
local function toSet(value)
    if type(value) == "string" then value = { value } end
    local set = {}
    for key, entry in pairs(type(value) == "table" and value or {}) do
        local name = (type(key) == "string" and entry == true and key) or entry
        if type(name) == "string" then set[name] = true end
    end
    return set
end

local function matchesMutations(selected, mutation)
    if not next(selected) then return true end
    local parts = Config.MutationParts(mutation)
    if #parts == 0 then return selected.None == true end
    for _, part in ipairs(parts) do
        if selected[part] then return true end
    end
    return false
end

local function fmt(n)
    local ok, text = pcall(Util.FormatNumber, n)
    return ok and tostring(text) or tostring(n)
end

-- Number suffixes ("K", "M", "Dc", ...) read from the game's own formatter.
local suffixMultipliers = {}
for power = 1, 100 do
    local value = 1000 ^ power
    local ok, text = pcall(Util.FormatNumber, value)
    local suffix = ok and type(text) == "string" and text:match("^%s*[%d%.,]+%s*(%a+)%s*$")
    if not suffix or suffixMultipliers[suffix] then break end
    suffixMultipliers[suffix] = value
end

-- "" / "0" / "off" -> 0 (off); "2.5M", "1Dc", "1,000" -> number; invalid -> nil.
local function parseCpsInput(text)
    local cleaned = tostring(text or ""):gsub("[%s,$]", "")
    if cleaned == "" or cleaned:lower() == "off" then return 0 end
    local value = tonumber(cleaned)
    if not value then
        local number, unit = cleaned:match("^([%d%.]+)(%a+)$")
        if unit and tonumber(number) then
            for suffix, multiplier in pairs(suffixMultipliers) do
                if suffix:lower() == unit:lower() then
                    value = tonumber(number) * multiplier
                    break
                end
            end
        end
    end
    if value and value == value and value ~= math.huge and value >= 0 then return value end
end

-- "" / "0" / "off" -> 0; "5" / "x5" -> 5; a size name such as "Huge" -> its scale.
local function parseSizeInput(text)
    local cleaned = tostring(text or ""):lower():gsub("%s", ""):gsub("^x", "")
    if cleaned == "" or cleaned == "off" then return 0 end
    local value = tonumber(cleaned)
    if value and value == value and value >= 0 and value < math.huge then return value end
    -- Gap (5) in the source: name normalisation rebuilt as lowercase, no spaces.
    for _, size in ipairs(Config.Sizes) do
        local name = tostring(size.Name):lower():gsub("%s", "")
        if name == cleaned then return size.Scale end
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Cutscene skip (patches PrizeRoll.Add / Play while farming)
-- ═══════════════════════════════════════════════════════════════════════

local function restorePrizeRollPatches()
    for _, patch in ipairs(Farm.Patches) do
        if PrizeRoll[patch.Key] == patch.Replacement then
            PrizeRoll[patch.Key] = patch.Original
        end
    end
    table.clear(Farm.Patches)
end

local function applyCutsceneSkip()
    restorePrizeRollPatches()
    if not isRunCurrent() or not Farm.Skip then return end
    for _, key in ipairs({ "Add", "Play" }) do
        local original = PrizeRoll[key]
        if type(original) == "function" then
            local replacement = function() return true end
            table.insert(Farm.Patches, { Key = key, Original = original, Replacement = replacement })
            PrizeRoll[key] = replacement
        end
    end
    if PrizeRoll.Busy() and type(PrizeRoll._abort) == "function" then
        pcall(PrizeRoll._abort)
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Tracking wild / dropped animals
-- ═══════════════════════════════════════════════════════════════════════

local function trackPet(pet)
    if Farm.Entries[pet] then return end
    local entry = { Data = pet:GetAttributes() }
    Farm.Entries[pet] = entry
    entry.Connection = pet.AttributeChanged:Connect(function(attr)
        entry.Data[attr] = pet:GetAttribute(attr)
        if attr == "Species" or attr == "Size" or attr == "Mutation" then
            entry.Income = nil
        end
    end)
end

local function untrackPet(pet)
    local entry = Farm.Entries[pet]
    if entry and entry.Connection then entry.Connection:Disconnect() end
    Farm.Entries[pet] = nil
    Farm.Cooldowns[pet] = nil
end

-- ═══════════════════════════════════════════════════════════════════════
-- Index farm
-- ═══════════════════════════════════════════════════════════════════════

local function getSpeciesBandAndIncome(species)
    local info = Config.Species[species]
    local band = Config.SpeciesHomeBand(species)
    local cameo = Config.StormCameo and Config.StormCameo[species]
    if not band and cameo then band = cameo.MinBand end
    return band or 999, (info and info.Income) or 0
end

local function getIndexOrder()
    if Farm.IndexOrder then return Farm.IndexOrder end
    local order = {}
    for species in pairs(Config.Species) do
        if not Config.IsBanked(species) and not Config.IsTest(species) then
            order[#order + 1] = species
        end
    end
    table.sort(order, function(a, b)
        local bandA, incomeA = getSpeciesBandAndIncome(a)
        local bandB, incomeB = getSpeciesBandAndIncome(b)
        if bandA ~= bandB then return bandA < bandB end
        if incomeA ~= incomeB then return incomeA < incomeB end
        return a < b
    end)
    Farm.IndexOrder = order
    return order
end

local function getDiscovered()
    local snapshot = Store.Snapshot
    local discovered = snapshot and snapshot.Discovered
    if type(discovered) ~= "table" then return {}, false end
    return discovered, true
end

local function getIndexProgress()
    local discovered, isKnown = getDiscovered()
    local order = getIndexOrder()
    local count = 0
    for _, species in ipairs(order) do
        if discovered[species] then count += 1 end
    end
    return count, #order, isKnown
end

local function getIndexPosition(species)
    local order = getIndexOrder()
    return table.find(order, species) or 0, #order
end

local function describeArea(species)
    local band = getSpeciesBandAndIncome(species)
    local area = Config.World.Bands[band]
    if not area then return "No wild area" end
    return string.format("Area %d: %s", band, area.Name)
end

local function announceIndexTarget(species)
    if type(species) ~= "string" or Farm.IndexNotice == species then return end
    local info = Config.Species[species]
    if not info then return end
    Farm.IndexNotice = species
    local discovered, total = getIndexProgress()
    local position, count = getIndexPosition(species)
    notify("Index: catching " .. Config.SpeciesName(species), string.format(
        "%s | %s | order %d/%d | discovered %d/%d",
        tostring(info.Rarity), describeArea(species), position, count, discovered, total
    ), 5)
end

local function getNextMissingSpecies()
    local discovered = getDiscovered()
    for _, species in ipairs(getIndexOrder()) do
        if not discovered[species] then return species end
    end
    return "Done"
end

local function isSpeciesSpawned(species)
    for pet, entry in pairs(Farm.Entries) do
        local data = entry.Data
        if data.Species == species and (data.State == "Wild" or data.State == "Dropped") and pet.Parent == PetsFolder then
            return true
        end
    end
    return false
end

local function refreshIndexGoal(force)
    if not Farm.Index then return end
    local goal = getNextMissingSpecies()
    if goal == "Done" then
        if Farm.IndexGoal ~= "Done" then
            Farm.IndexGoal = "Done"
            notify("Index Farm", "Every obtainable animal is already discovered.", 6)
        end
        return
    end

    local spawned = isSpeciesSpawned(goal)
    if not force and Farm.IndexGoal == goal and Farm.IndexSpawned == spawned then return end
    Farm.IndexGoal = goal
    Farm.IndexSpawned = spawned

    local info = Config.Species[goal]
    local discovered, total, isKnown = getIndexProgress()
    local position, count = getIndexPosition(goal)
    local summary = string.format(
        "%s | %s | order %d/%d | discovered %s",
        tostring(info.Rarity), describeArea(goal), position, count,
        isKnown and (discovered .. "/" .. total) or "unknown"
    )
    if spawned then
        notify("Index goal spawned: " .. Config.SpeciesName(goal), summary .. " | going for it now", 6)
    else
        notify("Index goal: " .. Config.SpeciesName(goal), summary .. " | not spawned yet", 6)
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Target selection
-- ═══════════════════════════════════════════════════════════════════════

-- Returns worldPosition, income, kind ("Index" / "Normal"), or nothing.
local function evaluatePet(pet)
    local entry = Farm.Entries[pet]
    if not entry or pet.Parent ~= PetsFolder then return end
    if (Farm.Cooldowns[pet] or 0) > os.clock() then return end

    local data = entry.Data
    if data.State ~= "Wild" and data.State ~= "Dropped" then return end
    if not Config.Species[data.Species] then return end

    local userId = LocalPlayer.UserId
    local owner = data.OwnerUserId or 0
    if owner ~= 0 and owner ~= userId then return end
    local tutorialOwner = data.TutorialOwner or 0
    if tutorialOwner ~= 0 and tutorialOwner ~= userId then return end

    local now = workspace:GetServerTimeNow()
    local reservedFor = data.ReservedFor or 0
    if reservedFor ~= 0 and reservedFor ~= userId and now < (data.ReservedUntil or 0) then return end
    if data.State == "Dropped" and data.DroppedBy == userId
        and (now - (data.DT0 or 0)) < Config.Rules.VoluntaryDropPickupDelay then
        return
    end

    if not matchesMutations(Farm.Mutations, data.Mutation) then return end

    local kind
    if Farm.Index then
        local snapshot = Store.Snapshot
        if snapshot and snapshot.Discovered and not snapshot.Discovered[data.Species] then
            kind = "Index"
        end
    end
    if not kind and Farm.Running and (not next(Farm.Species) or Farm.Species[data.Species]) then
        kind = "Normal"
    end
    if not kind then return end

    entry.Income = entry.Income or Config.PetIncome(data.Species, data.Size, data.Mutation or "None")
    if Farm.CPSEnabled and (entry.Income < Farm.Minimum or entry.Income > Farm.Maximum) then return end

    local position = Util.PetPosition(data, now)
    if typeof(position) ~= "Vector3" then return end
    return position, entry.Income, kind
end

local function isBetterTarget(a, b)
    if not b then return true end
    if a.Tier ~= b.Tier then return a.Tier < b.Tier end
    if a.Tier == 0 then
        if a.Zone ~= b.Zone then return a.Zone < b.Zone end
        if a.Base ~= b.Base then return a.Base < b.Base end
    end
    if a.Income ~= b.Income then return a.Income > b.Income end
    return a.Distance < b.Distance
end

local function pickTarget()
    local root = getCharacter()
    if not root then return end

    local autoMode = Farm.Mode == "Auto"
    local home = HomeZone.Target(root.Position)
    local staminaBudget, speciesInfo

    if autoMode then
        local stamina = LocalPlayer:GetAttribute("Stamina")
        local maxStamina = LocalPlayer:GetAttribute("MaxStamina")
        if type(stamina) ~= "number" or type(maxStamina) ~= "number" or maxStamina <= 0 then return end
        staminaBudget = math.max(0, math.min(stamina, maxStamina) - math.max(4, maxStamina * 0.2))
        speciesInfo = Store.SpeciesInfo()
    end

    local function staminaCost(from, to, speedMult)
        local delta = to - from
        local horizontal = Vector3.new(delta.X, 0, delta.Z).Magnitude
        local climb = math.max(delta.Y, 0)
        local descend = math.max(-delta.Y, 0)
        local cost = (horizontal * Config.Stamina.HorizontalCostPerStud)
            + (climb * Config.Stamina.ClimbCostPerStud)
            + ((horizontal / math.max(speciesInfo.Speed * speedMult, 1))
                + (climb / math.max(speciesInfo.Climb * speedMult, 1))
                + (descend / math.max(speciesInfo.Descend * speedMult, 1))
                + 0.5) * Config.Stamina.GlideCostPerSecond
        return cost * (speciesInfo.CostMult or 1) * math.max(Config.ThinAirAt(from.Y), Config.ThinAirAt(to.Y))
    end

    local best
    for pet, entry in pairs(Farm.Entries) do
        local ok, position, income, kind = pcall(evaluatePet, pet)
        if ok and position then
            local affordable = true
            if autoMode then
                local scale = Config.SizeScaleOf(entry.Data.Size)
                local carrySpeed = scale > 2 and Config.CarrySpeedMult(scale) or 1
                local roundTrip = staminaCost(home, position, 1)
                    + staminaCost(position, home, math.clamp(carrySpeed, 0.05, 1))
                affordable = roundTrip <= staminaBudget
            end
            if affordable then
                local zone, base = 0, 0
                if kind == "Index" then zone, base = getSpeciesBandAndIncome(entry.Data.Species) end
                local candidate = {
                    Instance = pet, Kind = kind,
                    Tier = kind == "Index" and 0 or 1,
                    Zone = zone, Base = base, Income = income,
                    Distance = (position - root.Position).Magnitude,
                }
                if isBetterTarget(candidate, best) then best = candidate end
            end
        end
    end
    if best then return best.Instance, best.Kind end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Pickup and banking
-- ═══════════════════════════════════════════════════════════════════════

local function checkPendingPickup()
    local pending = Farm.PendingPickup
    if isRunCurrent() and pending
        and (getCarryCount() > pending.Before or LocalPlayer:GetAttribute("CarryingPetId") == pending.Id) then
        pending.Confirmed = true
    end
end

local function attemptPickup(pet, kind)
    local epoch = Farm.Epoch
    local character = LocalPlayer.Character
    local pending = { Id = pet.Name, Before = getCarryCount(), Confirmed = false }

    if kind == "Index" then
        local entry = Farm.Entries[pet]
        if entry then announceIndexTarget(entry.Data.Species) end
    end

    Farm.PendingPickup = pending
    Farm.PendingBank[pending.Id] = os.clock() + 60

    local deadline = os.clock() + 12
    local nextMoveAt, nextCatchAt, lostSince = 0, os.clock() + 0.15, nil

    while isRunCurrent(epoch) and LocalPlayer.Character == character and os.clock() < deadline do
        checkPendingPickup()
        if pending.Confirmed then break end

        local root = getCharacter()
        if not root or LocalPlayer:GetAttribute("FlightState") == "Exhausted" then break end

        local position = evaluatePet(pet)
        if not position then
            lostSince = lostSince or os.clock()
            if os.clock() - lostSince > 0.8 then break end
        else
            lostSince = nil
            if os.clock() >= nextMoveAt then
                if (root.Position - position).Magnitude > 1.5 then teleportTo(position) end
                nextMoveAt = os.clock() + 0.1
            end
            if os.clock() >= nextCatchAt and LocalPlayer:GetAttribute("FlightState") ~= "Current" then
                fireRemote("Catch", pet.Name)
                nextCatchAt = os.clock() + 0.4
            end
        end
        task.wait(0.04)
    end

    checkPendingPickup()
    if Farm.PendingPickup == pending then Farm.PendingPickup = nil end

    if pending.Confirmed then
        Farm.Held = pending.Id
    else
        Farm.Cooldowns[pet] = os.clock() + 8
        Farm.PendingBank[pending.Id] = nil
    end
    return pending.Confirmed
end

local function finishHeldPet()
    local heldId = Farm.Held
    Farm.Held = false
    if heldId and Farm.PendingBank[heldId] then
        Farm.PendingBank[heldId] = nil
        Farm.Steals += 1
    end
end

local function deliverHeldPet()
    if not returnToPen() then return end
    local nextRetryAt = os.clock() + 1
    local banked = waitUntil(function()
        if getCarryCount() == 0 then return true end
        if os.clock() >= nextRetryAt then
            returnToPen()
            nextRetryAt = os.clock() + 1
        end
        return false
    end, 4)
    if banked then finishHeldPet() end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Stamina-current training
-- ═══════════════════════════════════════════════════════════════════════

local hasReadyJob -- assigned after the job list

local function isInCurrent()
    return LocalPlayer:GetAttribute("FlightState") == "Current" or Flight.Mode() == "Current"
end

local function trainInCurrent(whileWaiting)
    local epoch = Farm.Epoch
    if not isRunCurrent(epoch) or getCarryCount() > 0 then return end
    if not whileWaiting and Farm.TrainSeconds <= 0 then return end

    local root = getCharacter()
    if not root then return end

    local current = Config.World.Current
    local flat = Vector3.new(root.Position.X, 0, root.Position.Z)
    local direction = flat.Magnitude > 1 and flat.Unit or Vector3.xAxis
    local entryPoint = (direction * current.Radius) + Vector3.new(0, Config.World.GroundY + current.Height, 0)
    local sawNearCurrent = false

    local function mountCurrent(timeout)
        local deadline = os.clock() + timeout
        local nextToggleAt = 0
        while true do
            if not (isRunCurrent(epoch) and os.clock() < deadline) then return isInCurrent() end
            if isInCurrent() then break end
            local rootNow = getCharacter()
            if not rootNow then return false end
            if (rootNow.Position - entryPoint).Magnitude > 1.5 then teleportTo(entryPoint) end
            if Store.Local.NearCurrent == true then
                sawNearCurrent = true
                if os.clock() >= nextToggleAt and Flight.Mode() ~= "Current" then
                    nextToggleAt = os.clock() + 0.6
                    pcall(Flight.ToggleCurrent)
                end
            end
            task.wait(0.05)
        end
        return true
    end

    Farm.Training = true
    local startedAt = os.clock()
    local mounted = mountCurrent(8)
    local endsAt = whileWaiting and math.huge or (startedAt + Farm.TrainSeconds)
    local reason = mounted and "stopped" or "never mounted"
    local outsideSince = nil

    while mounted do
        if not isRunCurrent(epoch) then reason = "auto farm stopped" break end
        if getCarryCount() > 0 then reason = "carrying a pet" break end
        if os.clock() >= endsAt then reason = "Train For timer finished" break end
        if whileWaiting then
            if not Farm.TrainWaiting then reason = "Train While Waiting turned off" break end
            if pickTarget() then reason = "a target is available" break end
            if hasReadyJob() then reason = "a job is ready" break end
        end
        if not isInCurrent() then
            outsideSince = outsideSince or os.clock()
            if os.clock() - outsideSince > 1 then
                if mountCurrent(5) then
                    outsideSince = nil
                else
                    reason = "the game ejected us from the current"
                    break
                end
            end
        else
            outsideSince = nil
        end
        task.wait(0.25)
    end

    stopTraining()

    if not mounted then
        if isRunCurrent(epoch) then
            Farm.TrainBlockedUntil = os.clock() + 10
            notify("Training", string.format(
                "Could not mount the current (near=%s, state=%s, mode=%s). Retrying in 10s.",
                tostring(sawNearCurrent), tostring(LocalPlayer:GetAttribute("FlightState")), tostring(Flight.Mode())
            ), 5)
        end
    else
        if not whileWaiting then Farm.Steals = 0 end
        notify("Training", string.format("Left the current after %ds: %s.", math.floor(os.clock() - startedAt), reason), 4)
    end

    if isAlive() then returnToPen() end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Animal filters (Auto Sell and webhook)
-- ═══════════════════════════════════════════════════════════════════════

-- Sell: income below CPS and scale below Size. Webhook: income above CPS and scale at least Size.
local function matchesFilter(pet, filter, isWebhook)
    local info = Config.Species[pet.S]
    if not info then return false end

    if next(filter.Rarities) or next(filter.Models) then
        if not (filter.Rarities[info.Rarity] or filter.Models[pet.S]) then return false end
    end
    if not matchesMutations(filter.Mutations, pet.M) then return false end

    local scale = Config.SizeScaleOf(pet.Z)
    if next(filter.Sizes) and not filter.Sizes[Config.SizeInfo(pet.Z).Name] then return false end

    local income = Config.PetIncome(pet.S, pet.Z, pet.M or "None")
    if not isWebhook then
        return (filter.CPS <= 0 or income < filter.CPS) and (filter.Size <= 0 or scale < filter.Size)
    end
    return (filter.CPS <= 0 or income > filter.CPS) and (filter.Size <= 0 or scale >= filter.Size)
end

-- ═══════════════════════════════════════════════════════════════════════
-- Auto Sell
-- ═══════════════════════════════════════════════════════════════════════

local function getOwnedPetIds()
    local ids = {}
    local snapshot = Store.Snapshot
    for _, pet in ipairs((snapshot and snapshot.Pets) or {}) do
        if pet.Id then ids[pet.Id] = true end
    end
    return ids
end

local function getSellCandidates()
    local candidates = {}
    local snapshot = Store.Snapshot
    if not snapshot then return candidates end

    local protected = { [snapshot.Equipped or ""] = true }
    for _, id in pairs(snapshot.Pen or {}) do protected[id] = true end

    for _, pet in ipairs(snapshot.Pets or {}) do
        if pet.Id and not protected[pet.Id] and not pet.Locked and not pet.Favorite and not pet.NoSell
            and not Config.IsAscended(pet.M) and matchesFilter(pet, Animals.Sell, false) then
            candidates[#candidates + 1] = pet
            if #candidates >= 400 then break end
        end
    end
    return candidates
end

-- Gap (3) in the source: the real sell remote was not recovered.
-- Best guess: a dedicated "Sell"/"SellPets" remote, else PetAction("Sell", ids).
-- Use Settings > "Copy Remote Names" in-game to find the right one, then fix this.
local function sendSellRequest(petIds)
    for _, name in ipairs({ "SellPets", "Sell" }) do
        local remote = Remotes:FindFirstChild(name)
        if remote then
            if remote:IsA("RemoteFunction") then return remote:InvokeServer(petIds) end
            if remote:IsA("RemoteEvent") then remote:FireServer(petIds) return true end
        end
    end
    return invokeRemote("PetAction", "Sell", petIds)
end

local function sellMatchingPets()
    local wasRequested = Animals.SellNow
    Animals.SellNow = false

    local candidates = getSellCandidates()
    if #candidates == 0 then
        if wasRequested then notify("Auto Sell", "No animals match the sell filters.", 4) end
        return
    end

    local petsById, ids = {}, {}
    for _, pet in ipairs(candidates) do
        ids[#ids + 1] = pet.Id
        petsById[pet.Id] = pet
    end

    -- The server takes at most 50 ids per request.
    for startIndex = 1, #ids, 50 do
        if not isAlive() then return end
        local ok, err = pcall(sendSellRequest, table.move(ids, startIndex, math.min(startIndex + 49, #ids), 1, {}))
        if not ok then State.LastError = "sell: " .. tostring(err) end
    end

    waitUntil(function()
        local owned = getOwnedPetIds()
        for _, id in ipairs(ids) do
            if owned[id] then return false end
        end
        return true
    end, 2)

    local owned = getOwnedPetIds()
    local soldCount, bySpecies = 0, {}
    for _, id in ipairs(ids) do
        if not owned[id] then
            soldCount += 1
            local name = Config.SpeciesName(petsById[id].S)
            bySpecies[name] = (bySpecies[name] or 0) + 1
        end
    end

    local ranking = {}
    for name, count in pairs(bySpecies) do ranking[#ranking + 1] = { name, count } end
    table.sort(ranking, function(a, b) return a[2] > b[2] or (a[2] == b[2] and a[1] < b[1]) end)

    local lines = {}
    for i = 1, math.min(#ranking, 4) do lines[#lines + 1] = ranking[i][1] .. " x" .. ranking[i][2] end
    if #ranking > 4 then lines[#lines + 1] = "+" .. (#ranking - 4) .. " more" end

    if soldCount == 0 then
        notify("Auto Sell", "Sell request sent but the server kept every animal. The sell remote may be wrong.", 6)
        Animals.AutoSell = false -- avoid spamming a remote that does not work
    else
        notify("Auto Sell", "Sold " .. soldCount .. " animals: " .. table.concat(lines, ", "), 5)
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Wings
-- ═══════════════════════════════════════════════════════════════════════

local function getBetterWings()
    local better = {}
    local snapshot = Store.Snapshot
    if not snapshot then return better end

    local currentScore = Config.WingScore(
        LocalPlayer:GetAttribute("Species") or "Sparrow",
        LocalPlayer:GetAttribute("WingMutation") or "None"
    )
    for _, pet in ipairs(snapshot.Pets or {}) do
        if pet.Id and pet.Id ~= snapshot.Equipped and Config.Species[pet.S] then
            local score = Config.WingScore(pet.S, pet.M or "None")
            if score > currentScore + 0.01 then
                better[#better + 1] = { Id = pet.Id, Score = score }
            end
        end
    end
    table.sort(better, function(a, b) return a.Score > b.Score end)
    return better
end

local function equipBetterWings()
    local candidates = getBetterWings()
    for i = 1, math.min(#candidates, 3) do
        local petId = candidates[i].Id
        invokeRemote("PetAction", "Equip", petId)
        local equipped = waitUntil(function()
            local snapshot = Store.Snapshot
            return snapshot ~= nil and snapshot.Equipped == petId
        end, 1.5)
        if equipped then return end
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Upgrades
-- ═══════════════════════════════════════════════════════════════════════

local function getUpgradeSignature()
    return tostring(LocalPlayer:GetAttribute("TreeOwned")) .. "|"
        .. tostring(LocalPlayer:GetAttribute("TrainingLevel")) .. "|"
        .. tostring(LocalPlayer:GetAttribute("PenLevel")) .. "|"
        .. tostring(LocalPlayer:GetAttribute("TrampolineLevel"))
end

-- Training first, then Pens, then the rest; cheapest inside each group.
local function pickNextUpgrade()
    local tree = Config.SkyTree
    local ownedNodes = {}
    local levels = {
        Training   = LocalPlayer:GetAttribute("TrainingLevel") or 0,
        Pens       = LocalPlayer:GetAttribute("PenLevel") or 0,
        Trampoline = LocalPlayer:GetAttribute("TrampolineLevel") or 0,
    }
    for nodeId in (LocalPlayer:GetAttribute("TreeOwned") or ""):gmatch("[^,]+") do
        ownedNodes[nodeId] = true
    end
    local money = LocalPlayer:GetAttribute("Money") or 0
    local bestY = LocalPlayer:GetAttribute("BestY") or 0

    local bestNode, bestPriority, bestPrice
    for _, node in ipairs(tree.List) do
        if node.Kind ~= "Start" and not tree.Owns(node, ownedNodes, levels)
            and tree.CanReach(node, ownedNodes, levels) and not Config.NodeLockZone(node, bestY) then
            local price = tree.Price(node, tree.CreepFor(node, ownedNodes))
            local priority = (node.Upgrade == "Training" and 1) or (node.Upgrade == "Pens" and 2) or 3
            if price and price <= money
                and (not bestNode or priority < bestPriority or (priority == bestPriority and price < bestPrice)) then
                bestNode, bestPriority, bestPrice = node, priority, price
            end
        end
    end
    return bestNode
end

local function buyUpgrades()
    local purchases = 0
    while isAlive() and Main.Upgrades and purchases < 25 do
        local node = pickNextUpgrade()
        if not node then break end
        local before = getUpgradeSignature()
        if node.Kind == "Spine" then
            invokeRemote("Upgrade", node.Upgrade)
        else
            invokeRemote("SkyTree", "Buy", node.Id)
        end
        purchases += 1
        if not waitUntil(function() return getUpgradeSignature() ~= before end, 0.6) then
            return 1
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Gifts and index rewards
-- ═══════════════════════════════════════════════════════════════════════

local function getClaimableGifts()
    local claimable = {}
    local snapshot = Store.Snapshot
    if not snapshot or not snapshot.Gifts then return claimable end
    local claimed = snapshot.Gifts.Claimed or {}
    local playtime = LocalPlayer:GetAttribute("GiftPlaytime") or 0
    for index, gift in ipairs(Config.PlaytimeGifts) do
        if not claimed[tostring(index)] and playtime >= gift.Minutes * 60 then
            claimable[#claimable + 1] = index
        end
    end
    return claimable
end

local function claimGifts()
    local anyUnconfirmed = false
    for _, giftIndex in ipairs(getClaimableGifts()) do
        if not isAlive() then return end
        invokeRemote("ClaimGift", giftIndex)
        local confirmed = waitUntil(function()
            local snapshot = Store.Snapshot
            return snapshot ~= nil and snapshot.Gifts ~= nil and snapshot.Gifts.Claimed ~= nil
                and snapshot.Gifts.Claimed[tostring(giftIndex)] ~= nil
        end, 0.5)
        if not confirmed then anyUnconfirmed = true end
    end
    if anyUnconfirmed then return 5 end
end

local function hasIndexRewards()
    local snapshot = Store.Snapshot
    return snapshot ~= nil and next(snapshot.IndexRewards or {}) ~= nil
end

local function claimIndexRewards()
    invokeRemote("IndexClaim", "All")
    if not waitUntil(function() return not hasIndexRewards() end, 1.5) then return 5 end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Teleport destinations
-- ═══════════════════════════════════════════════════════════════════════

local destinationNames, destinationTiers = {}, {}
for tierIndex, tier in ipairs(Config.World.Tiers) do
    local name = (tier.Gates and "The Gates") or (tier.R == 0 and "Ascension Altar") or ("Tier " .. tierIndex)
    for _, band in ipairs(Config.World.Bands) do
        local offset = band.MinY - tier.Y
        if offset > 0 and offset < 100 then
            name = band.Name
            break
        end
    end
    if not destinationTiers[name] then
        destinationNames[#destinationNames + 1] = name
    end
    destinationTiers[name] = tier
end
local selectedDestination = destinationTiers["Event Horizon"] and "Event Horizon" or destinationNames[1]

local function travelTo(position)
    local root = getCharacter()
    if not root then return false end

    stopTraining()
    local hoverPoint = position + Vector3.new(0, 60, 0)
    local ok, hovered = pcall(Flight.Hover, CFrame.new(hoverPoint) * root.CFrame.Rotation)
    if not ok or not hovered then teleportTo(hoverPoint) end

    local world = workspace:FindFirstChild("GrowWingsWorld")
    local islands = world and world:FindFirstChild("Islands")
    if not islands then return false end

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Include
    rayParams.FilterDescendantsInstances = { islands }
    local rayOrigin = position + Vector3.new(0, 120, 0)
    local hit
    waitUntil(function()
        hit = workspace:Raycast(rayOrigin, Vector3.new(0, -260, 0), rayParams)
        return hit ~= nil
    end, 5)

    local rootNow, humanoid = getCharacter()
    if not hit or not rootNow then return false end
    return teleportTo(hit.Position + Vector3.new(0, humanoid.HipHeight + (rootNow.Size.Y / 2) + 0.5, 0))
end

local function teleportToSelectedDestination()
    local tier = destinationTiers[selectedDestination]
    if tier then return travelTo(Config.IslandPosition(tier, 1)) end
    return false
end

-- ═══════════════════════════════════════════════════════════════════════
-- Cooldowns and pen signature
-- ═══════════════════════════════════════════════════════════════════════

local skippedAbilities = { Wormhole = true, HomewardGallop = true }
local penState = { Signature = false, At = 0 }

local function getPenSignature()
    local snapshot = Store.Snapshot
    if not snapshot then return false end
    local penIds = {}
    for _, id in pairs(snapshot.Pen or {}) do penIds[#penIds + 1] = tostring(id) end
    table.sort(penIds)
    return #(snapshot.Pets or {}) .. "|" .. table.concat(penIds, ",")
end

local cooldownUntil = {}

local function tryCooldown(key, seconds)
    if os.clock() >= (cooldownUntil[key] or 0) then
        cooldownUntil[key] = os.clock() + seconds
        return true
    end
    return false
end

local function isCooldownReady(key)
    return os.clock() >= (cooldownUntil[key] or 0)
end

local function setCooldown(key, seconds)
    cooldownUntil[key] = os.clock() + seconds
end

-- ═══════════════════════════════════════════════════════════════════════
-- Jobs (run between farming trips)
-- Key = cooldown name, Moves = travels, On = enabled, Need = has work,
-- Run = does it (may return a custom retry delay)
-- ═══════════════════════════════════════════════════════════════════════

local jobs = {
    {
        Key = "Grow", Moves = true, Delay = 1.5,
        On = function() return Main.Grow end,
        Need = function()
            local stage = LocalPlayer:GetAttribute("Stage") or 1
            if stage >= #Config.Stages then return false end
            if (LocalPlayer:GetAttribute("Feathers") or 0) < Config.Stage(stage + 1).Cost then return false end
            return not not Feathers.NestPosition()
        end,
        Run = function()
            local stage = LocalPlayer:GetAttribute("Stage") or 1
            if stage >= #Config.Stages then return false end
            if (LocalPlayer:GetAttribute("Feathers") or 0) < Config.Stage(stage + 1).Cost then return false end
            local nest = Feathers.NestPosition()
            local root, humanoid = getCharacter()
            if not nest or not root then return false end
            if not teleportTo(nest + Vector3.new(0, humanoid.HipHeight + (root.Size.Y / 2) + 0.1, 0)) then
                return false
            end
            task.wait(0.25)
            if isAlive() and Main.Grow then
                Feathers.TryGrow()
                waitUntil(function()
                    return Molt.Busy() or (LocalPlayer:GetAttribute("Stage") or 1) > stage
                end, 3)
                waitUntil(function() return not Molt.Busy() end, 15)
            end
            if isAlive() and not Molt.Busy() then returnToPen() end
            return true
        end,
    },
    {
        Key = "Feathers", Moves = true, Delay = 0.5,
        On = function() return Main.Feathers end,
        Need = function()
            local root = getCharacter()
            return root ~= nil and typeof(Feathers.NearestPen(root.Position)) == "Vector3"
        end,
        Run = function()
            local hops, lastPen, repeats = 0, nil, 0
            while isAlive() and Main.Feathers and hops < 40 do
                local root, humanoid = getCharacter()
                if not root then break end
                local pen = Feathers.NearestPen(root.Position)
                if typeof(pen) ~= "Vector3" then break end
                if lastPen and (pen - lastPen).Magnitude < 1 then
                    repeats += 1
                    if repeats >= 2 then break end
                else
                    repeats = 0
                end
                lastPen = pen
                teleportTo(pen + Vector3.new(0, humanoid.HipHeight + (root.Size.Y / 2), 0))
                hops += 1
                task.wait(0.3)
            end
            if hops > 0 and isAlive() then returnToPen() end
            if repeats >= 2 then return 5 end
        end,
    },
    {
        Key = "Ascend", Moves = true, Delay = 5,
        On = function() return Main.Rebirth end,
        Need = function()
            local ascension = Config.Ascension
            if not ascension.Enabled or LocalPlayer:GetAttribute("AscUnlocked") ~= true then return false end
            local nextLevel = Config.AscendNext(math.floor(tonumber(LocalPlayer:GetAttribute("AscLevel")) or 0))
            if nextLevel == nil then return false end
            local staminaStat = tonumber(LocalPlayer:GetAttribute("StaminaStat")) or 0
            if staminaStat < nextLevel.Stamina + (ascension.StaminaFloor or 0) then return false end
            return (tonumber(LocalPlayer:GetAttribute("Money")) or 0) >= nextLevel.Cash
        end,
        Run = function()
            if travelTo(Config.Ascension.AltarPos + Vector3.new(0, 0, -20)) then
                local ascended = invokeRemote("Ascend", "Ascend")
                returnToPen()
                return ascended and 5 or 15
            end
            return 5
        end,
    },
    {
        Key = "Ability", Moves = true, Delay = 2,
        On = function() return Main.Ability end,
        Need = function()
            local info = Store.SpeciesInfo()
            local abilityName = info and info.Ability
            local ability = abilityName and Config.Abilities[abilityName]
            if not ability or ability.Passive or skippedAbilities[abilityName] or Flight.Locked or Flight.HoldInputs then
                return false
            end
            if ability.Timed then
                local a, b = Flight.Timed()
                return a <= 0 and b <= 0
            end
            if Flight.AbilityCharges() < 1 then return false end
            if (ability.Duration or 0) >= 2 and Flight.AbilityActive(abilityName) then return false end
            if abilityName == "SnackTime" or abilityName == "AuroraSurge" then
                local stamina = LocalPlayer:GetAttribute("Stamina")
                local maxStamina = LocalPlayer:GetAttribute("MaxStamina")
                if type(stamina) ~= "number" or type(maxStamina) ~= "number" or stamina > maxStamina * 0.7 then
                    return false
                end
            end
            return true
        end,
        Run = function() return Flight.UseAbility() end,
    },
    {
        Key = "Upgrades", Delay = 0.5,
        On = function() return Main.Upgrades end,
        Need = function() return pickNextUpgrade() ~= nil end,
        Run = buyUpgrades,
    },
    {
        Key = "Gifts", Delay = 0.5,
        On = function() return Main.Gifts end,
        Need = function() return #getClaimableGifts() > 0 end,
        Run = claimGifts,
    },
    {
        Key = "IndexRewards", Delay = 0.5,
        On = function() return Main.IndexRewards end,
        Need = hasIndexRewards,
        Run = claimIndexRewards,
    },
    {
        Key = "Wings", Delay = function() return Main.WingsDelay end,
        On = function() return Main.Wings end,
        Need = function() return #getBetterWings() > 0 end,
        Run = equipBetterWings,
    },
    {
        Key = "Pen", Delay = function() return Main.PenDelay end,
        On = function() return Main.Pen end,
        Need = function()
            local signature = getPenSignature()
            return signature ~= false and (signature ~= penState.Signature or (os.clock() - penState.At) > 60)
        end,
        Run = function()
            invokeRemote("PetAction", "PenBest")
            penState.Signature = getPenSignature()
            penState.At = os.clock()
        end,
    },
    {
        Key = "Sell", Delay = 1,
        On = function() return Animals.AutoSell or Animals.SellNow end,
        Need = function() return Animals.SellNow or #getSellCandidates() > 0 end,
        Run = sellMatchingPets,
    },
}

local function getJobDelay(job)
    if type(job.Delay) == "function" then return job.Delay() end
    return job.Delay
end

local function isJobDue(job)
    if not job.On() or not isCooldownReady(job.Key) then return false end
    local ok, needed = pcall(job.Need)
    if not (ok and needed) then
        setCooldown(job.Key, getJobDelay(job))
        return false
    end
    return true
end

hasReadyJob = function()
    for _, job in ipairs(jobs) do
        if isJobDue(job) then return true end
    end
    return false
end

local function runJobs()
    if getCarryCount() > 0 or isBusyWithSequence() then return false end

    local dueJobs = {}
    for _, job in ipairs(jobs) do
        if isJobDue(job) then dueJobs[#dueJobs + 1] = job end
    end
    if #dueJobs == 0 then return false end

    for _, job in ipairs(dueJobs) do
        if not isAlive() or getCarryCount() > 0 or isBusyWithSequence() then break end
        local ok, result = true, nil
        if job.Moves then
            ok, result = pcall(job.Run)
        elseif ensureGrounded() and isAlive() and getCarryCount() == 0 then
            ok, result = pcall(job.Run)
        end
        if not ok then State.LastError = job.Key .. ": " .. tostring(result) end
        setCooldown(job.Key, type(result) == "number" and result or getJobDelay(job))
    end
    return true
end

-- ═══════════════════════════════════════════════════════════════════════
-- Main loop step
-- ═══════════════════════════════════════════════════════════════════════

local function farmStep()
    if Farm.Hold then task.wait(0.2) return end

    if Farm.Index and tryCooldown("IndexGoal", 1) then
        local ok, err = pcall(refreshIndexGoal)
        if not ok then State.LastError = "index: " .. tostring(err) end
    end

    if not getCharacter() then task.wait(0.5) return end

    if isFarmActive() and getCarryCount() > 0 then
        deliverHeldPet()
        Farm.NextAttempt = os.clock() + Farm.Delay
        return
    end

    if isBusyWithSequence() then task.wait(0.2) return end
    if runJobs() then return end
    if not isRunCurrent() then task.wait(0.25) return end
    if not HomeZone.PenFloor() then task.wait(0.5) return end

    if Farm.TrainAfter > 0 and Farm.Steals >= Farm.TrainAfter and Farm.TrainSeconds > 0
        and os.clock() >= Farm.TrainBlockedUntil then
        trainInCurrent(false)
        return
    end

    if os.clock() < Farm.NextAttempt then task.wait(0.15) return end

    -- Below 95% stamina: recover at home before hunting.
    local stamina = LocalPlayer:GetAttribute("Stamina")
    local maxStamina = LocalPlayer:GetAttribute("MaxStamina")
    if type(stamina) == "number" and type(maxStamina) == "number" and maxStamina > 0 and stamina < maxStamina * 0.95 then
        if tryCooldown("Recover", 1) then returnToPen() end
        task.wait(0.2)
        return
    end

    local target, kind = pickTarget()
    if target then
        attemptPickup(target, kind)
        if isAlive() and not Molt.Busy() then
            if getCarryCount() > 0 then deliverHeldPet() else returnToPen() end
        end
        Farm.NextAttempt = os.clock() + Farm.Delay
        return
    end

    if Farm.TrainWaiting and os.clock() >= Farm.TrainBlockedUntil then
        trainInCurrent(true)
    else
        task.wait(0.3)
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Farm control
-- ═══════════════════════════════════════════════════════════════════════

local function resetFarm()
    Farm.Epoch += 1
    Farm.PendingPickup = nil
    Farm.NextAttempt = 0
    stopTraining()
    applyCutsceneSkip()
    if not isFarmActive() and not Molt.Busy() then pcall(returnToPen) end
end

local function setRunning(enabled)
    Farm.Running = enabled == true
    resetFarm()
end

local function setIndex(enabled)
    Farm.Index = enabled == true
    Farm.IndexNotice, Farm.IndexGoal, Farm.IndexSpawned = false, false, false
    resetFarm()
    if Farm.Index then
        task.spawn(function()
            task.wait(0.2)
            local ok, err = pcall(refreshIndexGoal, true)
            if not ok then
                State.LastError = "index: " .. tostring(err)
                notify("Index Farm", "Goal lookup failed: " .. tostring(err), 8)
            end
        end)
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Discord webhook
-- ═══════════════════════════════════════════════════════════════════════

local function buildWebhookBody(pet)
    local mutation = pet.M or "None"
    local info = Config.Species[pet.S]
    local income = Config.PetIncome(pet.S, pet.Z, mutation)
    return {
        username = "Zentynal Hub",
        content = "",
        allowed_mentions = { parse = {} },
        embeds = { {
            title = "Animal Obtained",
            description = table.concat({
                "**Animal:** " .. Config.SpeciesName(pet.S),
                "**Mutation:** " .. mutation,
                "**Rarity:** " .. tostring(info and info.Rarity),
                "**CPS:** $" .. fmt(income) .. "/s",
                "**Size:** " .. Config.SizeInfo(pet.Z).Name .. " (x" .. string.format("%g", Config.SizeScaleOf(pet.Z)) .. ")",
            }, "\n"),
            color = 9133302,
            footer = { text = "Zentynal Hub | Grow Wings " .. VERSION .. " | " .. LocalPlayer.Name },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
        } },
    }
end

local function isWebhookUrl(url)
    if type(url) ~= "string" then return false end
    return (url:match("^https://discord%.com/api/webhooks/%d+/[%w_%-]+$")
        or url:match("^https://discordapp%.com/api/webhooks/%d+/[%w_%-]+$")) ~= nil
end

local function queueWebhook(body, isTest)
    if not isWebhookUrl(Animals.URL) then
        if isTest then notify("Webhook", "Enter a valid Discord webhook URL first.", 4) end
        return
    end
    if #Animals.Queue < 64 then
        table.insert(Animals.Queue, { Body = body, URL = Animals.URL, Test = isTest, Tries = 0, At = 0 })
    end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Game event hooks
-- ═══════════════════════════════════════════════════════════════════════

connect(Remotes:WaitForChild("Banked").OnClientEvent, function(info)
    if type(info) ~= "table" then return end
    if info.Id and Farm.PendingBank[info.Id] then
        Farm.PendingBank[info.Id] = nil
        Farm.Steals += 1
    end
    if not Animals.Webhook or not info.Id or Animals.Seen[info.Id] then return end
    Animals.Seen[info.Id] = os.clock()
    local ok, matched = pcall(matchesFilter, info, Animals.Hook, true)
    if ok and matched then
        local built, body = pcall(buildWebhookBody, info)
        if built then queueWebhook(body) end
    end
end)

connect(PetsFolder.ChildAdded, trackPet)
connect(PetsFolder.ChildRemoved, untrackPet)
connect(LocalPlayer:GetAttributeChangedSignal("CarryingPetId"), checkPendingPickup)
connect(LocalPlayer:GetAttributeChangedSignal("CarryCount"), checkPendingPickup)

connect(LocalPlayer.Idled, function()
    if not Main.AntiAfk then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.zero)
    end)
end)

for _, pet in ipairs(PetsFolder:GetChildren()) do
    trackPet(pet)
end

-- ═══════════════════════════════════════════════════════════════════════
-- Dropdown option lists
-- ═══════════════════════════════════════════════════════════════════════

local speciesNames = {}
for species in pairs(Config.Species) do speciesNames[#speciesNames + 1] = species end
table.sort(speciesNames)

local mutationOptions = { "None" } -- "None" = non-mutated
for _, mutation in ipairs(Config.Mutations) do
    if mutation.Name ~= "None" then mutationOptions[#mutationOptions + 1] = mutation.Name end
end

local rarityOptions = {}
for rarity in pairs(Config.Rarities) do rarityOptions[#rarityOptions + 1] = rarity end
table.sort(rarityOptions, function(a, b)
    return (Config.Rarities[a].Order or 0) < (Config.Rarities[b].Order or 0)
end)

local sizeOptions = {}
for _, size in ipairs(Config.Sizes) do sizeOptions[#sizeOptions + 1] = size.Name end

local function sortedKeys(set)
    local keys = {}
    for key in pairs(set) do keys[#keys + 1] = key end
    table.sort(keys)
    return keys
end

local function describeFilter(prefix, filter, isWebhook)
    local rarities = sortedKeys(filter.Rarities)
    local models = {}
    for _, species in ipairs(sortedKeys(filter.Models)) do models[#models + 1] = Config.SpeciesName(species) end

    local subject = "all animals"
    if #rarities > 0 and #models > 0 then
        subject = table.concat(rarities, ", ") .. " animals and " .. table.concat(models, ", ")
    elseif #rarities > 0 then
        subject = table.concat(rarities, ", ") .. " animals"
    elseif #models > 0 then
        subject = table.concat(models, ", ")
    end

    local mutations = {}
    for _, m in ipairs(sortedKeys(filter.Mutations)) do
        mutations[#mutations + 1] = m == "None" and "non-mutated" or m
    end

    local text = prefix .. " " .. (#mutations > 0 and (table.concat(mutations, ", ") .. " ") or "") .. subject
    if next(filter.Sizes) then text = text .. " with sizes " .. table.concat(sortedKeys(filter.Sizes), ", ") end
    if filter.CPS > 0 then
        text = text .. (isWebhook and " earning above $" or " earning below $") .. fmt(filter.CPS) .. "/s"
    end
    if filter.Size > 0 then
        text = text .. (isWebhook and " at least x" or " smaller than x") .. string.format("%g", filter.Size)
    end
    return text
end

-- ═══════════════════════════════════════════════════════════════════════
-- Zentynal UI
-- ═══════════════════════════════════════════════════════════════════════

Window = Hub.Create({ Game = "Grow Wings" })

Window:AddGroup("Grow Wings")
local tMain     = Window:AddTab("Main",     "Main")
local tFarm     = Window:AddTab("Farm",     "Farm")
local tPets     = Window:AddTab("Pets",     "Shop")
local tTeleport = Window:AddTab("Teleport", "Teleport")

-- Main
local fe = tMain:Section("Feathers", "Left")
fe:Toggle({ Text = "Auto Grow", Default = false, Description = "Visits the nest when you can afford the next wing stage",
    Callback = function(v) Main.Grow = v end })
fe:Toggle({ Text = "Auto Collect Feathers", Default = false, Description = "Collects pen feather drops between farming trips",
    Callback = function(v) Main.Feathers = v end })

local up = tMain:Section("Upgrades", "Left")
up:Toggle({ Text = "Auto Upgrades", Default = false, Description = "Training and pen upgrades first, then the cheapest sky tree node",
    Callback = function(v) Main.Upgrades = v end })

local rw = tMain:Section("Rewards", "Left")
rw:Toggle({ Text = "Auto Claim Free Gifts", Default = false, Description = "Claims unlocked playtime gifts",
    Callback = function(v) Main.Gifts = v end })
rw:Toggle({ Text = "Auto Claim Index Rewards", Default = false,
    Callback = function(v) Main.IndexRewards = v end })

local eq = tMain:Section("Equip", "Right")
eq:Toggle({ Text = "Equip Best Pets", Default = false, Description = "Uses the game's Pen Best action",
    Callback = function(v) Main.Pen = v end })
eq:Slider({ Text = "Pets Delay (s)", Min = 0.5, Max = 60, Default = 1, Increment = 0.5, Format = "%.1f",
    Callback = function(v) Main.PenDelay = v end })
eq:Divider()
eq:Toggle({ Text = "Equip Best Wings", Default = false, Description = "Equips the owned wings with the highest wing score",
    Callback = function(v) Main.Wings = v end })
eq:Slider({ Text = "Wings Delay (s)", Min = 0.5, Max = 60, Default = 1, Increment = 0.5, Format = "%.1f",
    Callback = function(v) Main.WingsDelay = v end })

local au = tMain:Section("Automation", "Right")
au:Toggle({ Text = "Auto Ability", Default = false, Description = "Uses your wings' ability when ready (skips Wormhole and Homeward Gallop)",
    Callback = function(v) Main.Ability = v end })
au:Toggle({ Text = "Auto Rebirth", Default = false, Description = "Ascends at the altar when you can afford the next level",
    Callback = function(v) Main.Rebirth = v end })
au:Toggle({ Text = "Anti AFK", Default = true,
    Callback = function(v) Main.AntiAfk = v end })

-- Farm
local af = tFarm:Section("Auto Farm", "Left")
af:Toggle({ Text = "Auto Farm", Default = false, Description = "Catches animals that match your filters and banks them",
    Callback = function(v) setRunning(v) end })
af:Toggle({ Text = "Auto Index", Default = false, Description = "Catches missing species from the lowest area up. Index animals come first when Auto Farm is also on",
    Callback = function(v) setIndex(v) end })
af:Toggle({ Text = "Skip Cutscenes", Default = true, Description = "Skips banking reveals while farming",
    Callback = function(v) Farm.Skip = v applyCutsceneSkip() end })
af:Segment({ Text = "Selection Mode", Options = { "Auto", "Highest CPS" }, Default = "Auto",
    Callback = function(v) Farm.Mode = v == "Highest CPS" and "Highest CPS" or "Auto" end })
af:Slider({ Text = "Steal Delay (s)", Min = 0, Max = 10, Default = 0.5, Increment = 0.1, Format = "%.1f",
    Callback = function(v) Farm.Delay = v end })

local ff = tFarm:Section("Farm Filters", "Left")
ff:Dropdown({ Text = "Pets", Options = speciesNames, Default = {}, Multi = true,
    Callback = function(list) Farm.Species = toSet(list) end })
ff:Dropdown({ Text = "Mutations", Options = mutationOptions, Default = {}, Multi = true,
    Callback = function(list) Farm.Mutations = toSet(list) end })
ff:Label("Empty = any. CPS accepts 1K, 2.5M, 1Dc.")
ff:Toggle({ Text = "Use CPS Range", Default = false,
    Callback = function(v) Farm.CPSEnabled = v end })
ff:TextBox({ Text = "Min CPS", Placeholder = "0", Default = "",
    Callback = function(text)
        local value = parseCpsInput(text)
        if value then Farm.Minimum = value end
    end })
ff:TextBox({ Text = "Max CPS", Placeholder = "off", Default = "",
    Callback = function(text)
        local value = parseCpsInput(text)
        if value then Farm.Maximum = (value > 0) and value or math.huge end
    end })

local tr = tFarm:Section("Training", "Right")
tr:Slider({ Text = "Train After Steals", Min = 0, Max = 100, Default = 0, Increment = 1, Format = "%d",
    Callback = function(v) Farm.TrainAfter = math.floor(v) end })
tr:Label("0 disables scheduled training.")
tr:Slider({ Text = "Train For (s)", Min = 0, Max = 300, Default = 10, Increment = 1, Format = "%d",
    Callback = function(v) Farm.TrainSeconds = v end })
tr:Toggle({ Text = "Train While Waiting", Default = false, Description = "Trains in the current when nothing matches, then leaves when a target appears",
    Callback = function(v) Farm.TrainWaiting = v end })

local st = tFarm:Section("Status", "Right")
local lblStamina = st:Label("Stamina: -")
local lblCarry   = st:Label("Carrying: -")
local lblSteals  = st:Label("Steals: 0")
local lblIndex   = st:Label("Index: -")
local lblGoal    = st:Label("Index goal: -")

-- Pets
local filterSummaries = {}

local function addFilterControls(section, filter, prefix, isWebhook)
    local summary = section:Paragraph("Filters", describeFilter(prefix, filter, isWebhook))
    local function refresh()
        pcall(function() summary:Set("Filters", describeFilter(prefix, filter, isWebhook)) end)
    end
    filterSummaries[#filterSummaries + 1] = refresh

    section:Dropdown({ Text = "Mutations", Options = mutationOptions, Default = {}, Multi = true,
        Callback = function(list) filter.Mutations = toSet(list) refresh() end })
    section:Dropdown({ Text = "Rarity", Options = rarityOptions, Default = {}, Multi = true,
        Callback = function(list) filter.Rarities = toSet(list) refresh() end })
    section:Dropdown({ Text = "Animals", Options = speciesNames, Default = {}, Multi = true,
        Callback = function(list) filter.Models = toSet(list) refresh() end })
    section:Dropdown({ Text = "Sizes", Options = sizeOptions, Default = {}, Multi = true,
        Callback = function(list) filter.Sizes = toSet(list) refresh() end })
    return refresh
end

local se = tPets:Section("Auto Sell", "Left")
se:Label("Experimental: the sell remote is a best guess.", "warn")
se:Toggle({ Text = "Auto Sell", Default = false, Description = "Pen pets, equipped wings, locked, favorite and ascended pets are never sold",
    Callback = function(v) Animals.AutoSell = v end })
se:Button({ Text = "Sell Now", Callback = function()
    Animals.SellNow = true
    cooldownUntil.Sell = 0
end })
se:Divider()
local refreshSell = addFilterControls(se, Animals.Sell, "Selling", false)
se:TextBox({ Text = "Sell Below CPS", Placeholder = "0 = off (1K, 2.5M, 1Dc)", Default = "",
    Callback = function(text)
        local value = parseCpsInput(text)
        if value then Animals.Sell.CPS = value refreshSell() end
    end })
se:TextBox({ Text = "Sell Below Size", Placeholder = "0 = off (5, x5, Huge)", Default = "",
    Callback = function(text)
        local value = parseSizeInput(text)
        if value then Animals.Sell.Size = value refreshSell() end
    end })

local wh = tPets:Section("Webhook", "Right")
wh:Toggle({ Text = "Enable Webhook", Default = false, Description = "Posts banked animals that match the filters to Discord",
    Callback = function(v)
        Animals.Webhook = v
        if not v then table.clear(Animals.Queue) end
    end })
wh:TextBox({ Text = "Webhook URL", Placeholder = "https://discord.com/api/webhooks/...", Default = "",
    Callback = function(text) Animals.URL = tostring(text or ""):match("^%s*(.-)%s*$") end })
if type(getclipboard) == "function" then
    wh:Button({ Text = "Paste URL From Clipboard", Callback = function()
        local ok, clip = pcall(getclipboard)
        if ok then
            Animals.URL = tostring(clip):match("^%s*(.-)%s*$")
            notify("Webhook", isWebhookUrl(Animals.URL) and "URL pasted." or "Clipboard is not a Discord webhook URL.", 3)
        end
    end })
end
wh:Button({ Text = "Send Test Message", Callback = function()
    queueWebhook({
        username = "Zentynal Hub",
        content = "**Player:** " .. LocalPlayer.Name .. "\nWebhook is working!",
        allowed_mentions = { parse = {} },
    }, true)
end })
wh:Divider()
local refreshHook = addFilterControls(wh, Animals.Hook, "Webhooks for", true)
wh:TextBox({ Text = "Webhook Above CPS", Placeholder = "0 = off (1K, 2.5M, 1Dc)", Default = "",
    Callback = function(text)
        local value = parseCpsInput(text)
        if value then Animals.Hook.CPS = value refreshHook() end
    end })
wh:TextBox({ Text = "Webhook Min Size", Placeholder = "0 = off (5, x5, Huge)", Default = "",
    Callback = function(text)
        local value = parseSizeInput(text)
        if value then Animals.Hook.Size = value refreshHook() end
    end })

-- Teleport
local tp = tTeleport:Section("Islands", "Left")
tp:Dropdown({ Text = "Destination", Options = destinationNames, Default = selectedDestination,
    Callback = function(v) selectedDestination = (type(v) == "table" and v[1]) or v end })
tp:Button({ Text = "Teleport", Callback = function()
    task.spawn(function()
        Farm.Hold = true
        task.wait(0.5)
        local ok, moved = pcall(teleportToSelectedDestination)
        Farm.Hold = false
        if not (ok and moved) then notify("Teleport", "Could not reach " .. tostring(selectedDestination) .. ".", 4) end
    end)
end })
tp:Button({ Text = "Return To Pen", Callback = function()
    task.spawn(function()
        Farm.Hold = true
        pcall(returnToPen)
        Farm.Hold = false
    end)
end })

local dbg = tTeleport:Section("Debug", "Right")
local lblError = dbg:Label("Last error: none")
dbg:Button({ Text = "Copy Remote Names", Callback = function()
    local names = {}
    for _, r in ipairs(Remotes:GetChildren()) do names[#names + 1] = r.Name .. " (" .. r.ClassName .. ")" end
    table.sort(names)
    local text = table.concat(names, "\n")
    if type(setclipboard) == "function" then
        pcall(setclipboard, text)
        notify("Debug", #names .. " remote names copied.", 3)
    else
        print(text)
        notify("Debug", "Printed " .. #names .. " remote names to the console.", 3)
    end
end })

-- ═══════════════════════════════════════════════════════════════════════
-- Background tasks
-- ═══════════════════════════════════════════════════════════════════════

local httpRequest = request or http_request or (syn and syn.request)

-- Webhook sender: one post at a time, retries on 429 / 5xx / network failure.
State.Threads.Webhook = task.spawn(function()
    while isAlive() do
        local item = Animals.Queue[1]
        if not (item and os.clock() >= item.At) then
            task.wait(0.4)
            continue
        end
        table.remove(Animals.Queue, 1)

        if httpRequest and (item.Test or Animals.Webhook) and item.URL == Animals.URL then
            local ok, response = pcall(httpRequest, {
                Url = item.URL, Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode(item.Body),
            })
            local status = (ok and type(response) == "table" and tonumber(response.StatusCode)) or 0
            if (status == 429 or status == 0 or status >= 500) and item.Tries < 3 then
                item.Tries += 1
                local retryAfter = 2 ^ item.Tries
                if status == 429 then
                    local decoded, body = pcall(HttpService.JSONDecode, HttpService, response.Body or "")
                    if decoded and type(body) == "table" then
                        retryAfter = math.max(retryAfter, tonumber(body.retry_after) or 0)
                    end
                end
                item.At = os.clock() + retryAfter
                table.insert(Animals.Queue, 1, item)
            elseif item.Test then
                notify("Webhook", (status >= 200 and status < 300) and "Test message sent." or ("Test failed (status " .. status .. ")."), 4)
            end
        elseif item.Test and not httpRequest then
            notify("Webhook", "Your executor has no HTTP request function.", 4)
        end
        task.wait(1.2)
    end
end)

-- Main worker.
State.Threads.Worker = task.spawn(function()
    while isAlive() do
        local ok, err = pcall(farmStep)
        if not ok then
            State.LastError = tostring(err)
            pcall(stopTraining)
            if not Molt.Busy() then pcall(returnToPen) end
            task.wait(1)
        end
        if tryCooldown("Cleanup", 30) then
            local now = os.clock()
            for petId, expiresAt in pairs(Farm.PendingBank) do
                if expiresAt < now then Farm.PendingBank[petId] = nil end
            end
            for petId, seenAt in pairs(Animals.Seen) do
                if now - seenAt > 600 then Animals.Seen[petId] = nil end
            end
        end
        task.wait(0.12)
    end
end)

-- Status labels.
State.Threads.Status = task.spawn(function()
    while isAlive() do
        pcall(function()
            local stamina = LocalPlayer:GetAttribute("Stamina")
            local maxStamina = LocalPlayer:GetAttribute("MaxStamina")
            if type(stamina) == "number" and type(maxStamina) == "number" then
                lblStamina:Set(string.format("Stamina: %d / %d", math.floor(stamina), math.floor(maxStamina)))
            end
            lblCarry:Set("Carrying: " .. getCarryCount())
            lblSteals:Set("Steals: " .. Farm.Steals .. (Farm.Training and " (training)" or ""))
            local found, total, known = getIndexProgress()
            lblIndex:Set("Index: " .. (known and (found .. " / " .. total) or "unknown"))
            local goal = Farm.IndexGoal
            lblGoal:Set("Index goal: " .. ((type(goal) == "string" and goal ~= "Done") and Config.SpeciesName(goal) or (goal == "Done" and "done" or "-")))
            lblError:Set("Last error: " .. (State.LastError and tostring(State.LastError):sub(1, 80) or "none"))
        end)
        task.wait(1)
    end
end)

env.__GWHubStop = function()
    State.Alive = false
    Farm.Running = false
    Farm.Index = false
    Farm.Held = false
    Farm.Epoch += 1
    Farm.PendingPickup = nil
    Main.AntiAfk = false
    Animals.AutoSell = false
    Animals.Webhook = false
    table.clear(Animals.Queue)
    pcall(stopTraining)
    pcall(restorePrizeRollPatches)
    for pet in pairs(Farm.Entries) do pcall(untrackPet, pet) end
    for _, conn in ipairs(State.Connections) do pcall(function() conn:Disconnect() end) end
    table.clear(State.Connections)
    for _, thread in pairs(State.Threads) do
        if thread ~= coroutine.running() then pcall(task.cancel, thread) end
    end
    table.clear(State.Threads)
end

Hub.AddSettings(Window)
