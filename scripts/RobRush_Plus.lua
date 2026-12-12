--[[ Zentynal | Rob Rush Plus
	Downloads your current Rob Rush script, adds Auto loot to the Car tab, then runs it as one script.
	Nothing is changed in the zen repo. If the script layout changes and an anchor is missing, it stops with a clear error.
]]

local SRC = "https://raw.githubusercontent.com/zen56399-oss/Beyondnen/main/RobRush"
local src = game:HttpGet(SRC)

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
    AutoLoot_Enabled = false, AutoLoot_Nodes = true, AutoLoot_Cash = true, AutoLoot_Bags = true, AutoLoot_Cargo = false, AutoLoot_Reach = 12, AutoLoot_Delay = 0.4,]==], true)

-- 2) logic, placed before the mobile gui block
splice('local mobileGui = Instance.new("ScreenGui")', [==[
local lootPrompts, lootScanT, lootFired = {}, 0, setmetatable({}, { __mode = "k" })
local function lootKind(p)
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
local function lootPromptPos(p)
    local a = p.Parent
    if a:IsA("Attachment") then return a.WorldPosition end
    if a:IsA("BasePart") then return a.Position end
    if a:IsA("Model") then return a:GetPivot().Position end
    return nil
end
bind(RunService.Heartbeat, function()
    if not Config.AutoLoot_Enabled or type(fireproximityprompt) ~= "function" then return end
    local now = tick()
    if now - lootScanT > 2 then lootScanT = now; pcall(scanLootPrompts) end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, e in ipairs(lootPrompts) do
        local p = e.p
        if p.Parent and p.Enabled and Config[e.k] and (not lootFired[p] or now - lootFired[p] >= Config.AutoLoot_Delay + 0.6) then
            local pos = lootPromptPos(p)
            if pos and (pos - root.Position).Magnitude <= math.min(p.MaxActivationDistance, Config.AutoLoot_Reach) then
                lootFired[p] = now
                pcall(fireproximityprompt, p)
                return
            end
        end
    end
end)
]==], false)

-- 3) UI section in the Car tab, before the Movement section
splice("\n-- Movement\nlocal moveSec", [==[

local lootSec = CarTab:Section("Auto loot", "Right")
lootSec:Label("Fires loot prompts you are standing next to. It does not teleport or walk for you.")
toggle(lootSec, "Auto loot", "AutoLoot_Enabled")
toggle(lootSec, "Loot nodes", "AutoLoot_Nodes")
toggle(lootSec, "Cash piles", "AutoLoot_Cash")
toggle(lootSec, "Death bags", "AutoLoot_Bags")
toggle(lootSec, "Cargo", "AutoLoot_Cargo")
slider(lootSec, "Loot reach (studs)", "AutoLoot_Reach", 4, 30, 1)
slider(lootSec, "Delay between loots (s)", "AutoLoot_Delay", 0.1, 2, 0.1)
]==], false)

local fn, err = loadstring(src, "=RobRushPlus")
assert(fn, "[Zentynal] Rob Rush Plus failed to compile: " .. tostring(err))
fn()
