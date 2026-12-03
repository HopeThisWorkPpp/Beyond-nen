-- filename: games/SnipeForAnimals.lua
-- Snipe for Animals Hub — uses the shared Zentynal Hub shell (ZentynalHub.lua)
-- Place ID: 134649509355224

do
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local lp = Players.LocalPlayer

local ENV = (type(getgenv) == "function" and getgenv()) or _G
if ENV.SnipeForAnimalsHub and ENV.SnipeForAnimalsHub.Destroy then pcall(ENV.SnipeForAnimalsHub.Destroy) end

local function isFn(x) return type(x) == "function" end
local function safeGetHui()
	if isFn(gethui) then local ok, h = pcall(gethui) if ok and h then return h end end
	return game:GetService("CoreGui")
end
for _, p in pairs({safeGetHui(), game:GetService("CoreGui"), lp:FindFirstChild("PlayerGui")}) do
	if p then for _, g in pairs(p:GetChildren()) do
		if g.Name == "ZentynalWindow" or g.Name == "SnipeForAnimalsHub" then pcall(function() g:Destroy() end) end
	end end
end

local dead = false
local connections = {}
local function bind(c) connections[#connections+1] = c return c end

local firePP = fireproximityprompt
if not isFn(firePP) then
	firePP = function(p)
		if p and p:IsA("ProximityPrompt") then
			p:InputHoldBegin(); task.wait((p.HoldDuration or 0) + 0.05); p:InputHoldEnd()
		end
	end
end

-- ───────────── Hub shell ─────────────
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local function loadHub()
	local src
	local ok, body = pcall(function() return game:HttpGet(HUB_URL .. "?t=" .. tostring(math.floor(os.time() / 60)), true) end)
	if ok and type(body) == "string" and not body:find("^404") then src = body end
	if not src then pcall(function() src = request and request({ Url = HUB_URL, Method = "GET" }).Body end) end
	if type(src) ~= "string" or src:find("^404") then error("[SnipeHub] Could not download ZentynalHub.lua") end
	local fn, err = loadstring(src, "@ZentynalHub")
	if not fn then error("[SnipeHub] ZentynalHub failed to compile: " .. tostring(err)) end
	return fn()
end
local Hub = loadHub()
local window, lib = Hub.Create({
	Game = "Snipe for Animals",
	Supported = true,
	Size = UDim2.fromOffset(820, 560),
	ToggleKey = Enum.KeyCode.RightShift,
})
local function notify(msg) pcall(function() window:Notify(msg) end) end

-- ───────────── Game handles (all optional / pcall-guarded) ─────────────
local function hrp() local c = lp.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function tryRequire(inst)
	if not inst then return nil end
	local ok, m = pcall(require, inst)
	return ok and m or nil
end
local Shared = RS:WaitForChild("Shared", 15)
local Remotes = RS:WaitForChild("Remotes", 15)
local function mod(n) return Shared and tryRequire(Shared:FindFirstChild(n)) end
local Herd, ScopeReach, AnimalIndex, GunShop, Farm, Quests =
	mod("Herd"), mod("ScopeReach"), mod("AnimalIndex"), mod("GunShop"), mod("Farm"), mod("Quests")
local ClientFolder = lp:FindFirstChild("PlayerScripts") and lp.PlayerScripts:FindFirstChild("Client")
local function cmod(n) return ClientFolder and tryRequire(ClientFolder:FindFirstChild(n)) end
local Inventory, ShotCutscene = cmod("Inventory"), cmod("ShotCutscene")

local function remote(n) return Remotes and Remotes:FindFirstChild(n) end
local function fire(n, ...)
	local r = remote(n)
	if r and r:IsA("RemoteEvent") then return pcall(r.FireServer, r, ...) end
	return false
end

-- ───────────── State ─────────────
local S = {
	farm = false, silent = true, skipCinema = true,
	indexCollect = false,
	stageOnly = 0, cycle = false, trainTime = 120, snipeTime = 120,
	training = false, taps = false,
	quest = false, indexClaim = false, reroll = false, offline = false,
	gun = false, trainUp = false, farmUp = false,
	sell = false, sellLimit = 1000, autoEquip = false, chest = false,
}

-- Skip scope intro + cinematic (client side only; patches the game's own modules)
local origPlay, origIntro
local function patchCinema(on)
	if not ShotCutscene then return end
	if on then
		if isFn(ShotCutscene.play) and not origPlay then origPlay = ShotCutscene.play; ShotCutscene.play = function() end end
		if isFn(ShotCutscene.intro) and not origIntro then origIntro = ShotCutscene.intro; ShotCutscene.intro = function() end end
	else
		if origPlay then ShotCutscene.play = origPlay; origPlay = nil end
		if origIntro then ShotCutscene.intro = origIntro; origIntro = nil end
	end
end

-- ───────────── Helpers ─────────────
local function money() return lp:GetAttribute("Money") or 0 end

local function findScopeZone()
	local best, bd
	local root = hrp()
	local function consider(p)
		if p:IsA("BasePart") then
			local d = root and (p.Position - root.Position).Magnitude or 0
			if not bd or d < bd then best, bd = p, d end
		end
	end
	local ok, tagged = pcall(CollectionService.GetTagged, CollectionService, "ScopeZone")
	if ok then for _, p in ipairs(tagged) do consider(p) end end
	if not best then
		for _, d in ipairs(workspace:GetDescendants()) do
			if d.Name == "ScopeZone" then consider(d) end
		end
	end
	return best
end

local function goToScope()
	local z, r = findScopeZone(), hrp()
	if z and r then
		r.CFrame = z.CFrame * CFrame.new(0, z.Size.Y / 2 + 3, 0)
		return true
	end
	return false
end

-- Herd entries come from the HerdList remote (arg = stage number, returns {Id, Name, Stage, ...}).
-- Positions come from Herd.pose(entry, serverTime), the same call the game uses to place models.
local herdEntries = {}
local function refreshHerd()
	local r = remote("HerdList")
	if not (r and r:IsA("RemoteFunction")) then return end
	local reach = math.clamp(lp:GetAttribute("ReachStage") or 1, 1, 20)
	local lo = S.stageOnly > 0 and S.stageOnly or 1
	local hi = S.stageOnly > 0 and S.stageOnly or reach
	local out = {}
	for st = lo, hi do
		local ok, list = pcall(r.InvokeServer, r, st)
		if ok and type(list) == "table" then
			for _, e in ipairs(list) do if type(e) == "table" and e.Id ~= nil then out[#out+1] = e end end
		end
	end
	herdEntries = out
end
local function entryPos(e)
	if Herd and isFn(Herd.pose) then
		local ok, cf = pcall(Herd.pose, e, workspace:GetServerTimeNow())
		if ok and typeof(cf) == "CFrame" then return cf.Position end
		return nil -- expired / not on screen any more
	end
	local hv = workspace:FindFirstChild("HerdView")
	if hv then
		for _, m in ipairs(hv:GetDescendants()) do
			if m:IsA("Model") and m:GetAttribute("HerdId") == e.Id then return m:GetPivot().Position end
		end
	end
end

-- rarity rank from the Eggs module (TierRank[tierOf(name)])
local Eggs = mod("Eggs")
local function rankOf(name)
	local ok, v = pcall(function() return Eggs.TierRank[Eggs.tierOf(name)] end)
	return ok and type(v) == "number" and v or 0
end

-- Index: which animals are still missing, ordered by map (stage) order
local missingOrder = {}
local function refreshMissing()
	missingOrder = {}
	if not (AnimalIndex and isFn(AnimalIndex.stages) and isFn(AnimalIndex.unlocked)) then return end
	local ok, have = pcall(AnimalIndex.unlocked, lp)
	if not ok or type(have) ~= "table" then return end
	local okS, stages = pcall(AnimalIndex.stages, lp:GetAttribute(AnimalIndex.AdminAttribute or "") == true)
	if not okS or type(stages) ~= "table" then return end
	local i = 0
	for _, st in ipairs(stages) do
		for _, a in ipairs(st.Animals or {}) do
			local n = type(a) == "table" and (a.name or a.Name) or a
			i = i + 1
			if n and have[n] ~= true then missingOrder[n] = i end
		end
	end
end

local lastShot = 0
local function shootOnce()
	local cd = (Herd and Herd.ShotCooldown or 0.5) + 0.06
	if os.clock() - lastShot < cd then return end
	local reach = ScopeReach and isFn(ScopeReach.canShoot) and ScopeReach.canShoot or nil
	local pick, pickScore
	for _, e in ipairs(herdEntries) do
		local pos = entryPos(e)
		if pos then
			local okReach = true
			if reach then local ok, r = pcall(reach, lp, pos.Z) okReach = ok and r end
			if okReach then
				local score
				local miss = missingOrder[e.Name]
				if S.indexCollect and miss then
					score = 1e6 - miss * 100 + rankOf(e.Name) -- lowest map first
				elseif S.farm then
					score = rankOf(e.Name)
				end
				if score and (not pickScore or score > pickScore) then pick, pickScore = e, score end
			end
		end
	end
	if not pick then return end
	lastShot = os.clock()
	for i, e in ipairs(herdEntries) do if e == pick then table.remove(herdEntries, i) break end end
	if not S.silent then local p = entryPos(pick) if p then fire("ShotFx", p) end end
	fire("HerdShoot", pick.Id)
end

local function onScopeLine() return lp:GetAttribute("OnScopeLine") == true end
local function isTraining() return lp:GetAttribute("AfkTraining") == true end

-- ───────────── Training + cycle ─────────────
local function findAfkPrompt()
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			local p = d.Parent
			local chain = d.Name .. " " .. (p and p.Name or "") .. " " .. (p and p.Parent and p.Parent.Name or "")
			if chain:lower():find("afk") or chain:lower():find("train") then return d, p end
		end
	end
end
local function startTraining()
	if isTraining() then return end
	local pp, part = findAfkPrompt()
	local r = hrp()
	if pp and r then
		local target = part and part:IsA("BasePart") and part or (part and part:FindFirstChildWhichIsA("BasePart", true))
		if target then r.CFrame = target.CFrame * CFrame.new(0, 3, 0) end
		task.wait(0.4)
		pcall(firePP, pp)
	end
end
local function stopTraining() if isTraining() then fire("AfkLeave") end end

local mode = "snipe" -- cycle state
local modeSince = os.clock()

task.spawn(function()
	while not dead do
		task.wait(0.15)
		pcall(function()
			if S.cycle then
				local limit = (mode == "train") and S.trainTime or S.snipeTime
				if os.clock() - modeSince >= limit then
					mode = (mode == "train") and "snipe" or "train"
					modeSince = os.clock()
					if mode == "train" then startTraining() else stopTraining(); task.wait(0.5); goToScope() end
				end
			end
			local sniping = (S.farm or S.indexCollect) and (not S.cycle or mode == "snipe") and not isTraining()
			if sniping then
				if not onScopeLine() then goToScope(); task.wait(1) end
				shootOnce()
			end
		end)
	end
end)

task.spawn(function() -- keep missing list fresh
	while not dead do
		if S.indexCollect then pcall(refreshMissing) end
		task.wait(3)
	end
end)

task.spawn(function() -- plain auto training (no cycle)
	while not dead do
		task.wait(2)
		if S.training and not S.cycle and not isTraining() then pcall(startTraining) end
	end
end)

task.spawn(function() -- x2 popup taps (AfkBoost, no args)
	while not dead do
		task.wait(0.5)
		if S.taps and isTraining() then fire("AfkBoost") end
	end
end)

-- ───────────── Quests / index / rewards / upgrades ─────────────
local function readBounty()
	if not (Quests and Quests.Attribute) then return nil end
	local raw = lp:GetAttribute(Quests.Attribute)
	if type(raw) ~= "string" then return nil end
	local ok, t = pcall(HttpService.JSONDecode, HttpService, raw)
	return ok and type(t) == "table" and t or nil
end

local function tick(interval, flag, fn)
	task.spawn(function()
		while not dead do
			task.wait(interval)
			if S[flag] then pcall(fn) end
		end
	end)
end

-- Bounty: claim finished slots (server validates), then free-reroll luck quests sitting at 0
tick(3, "quest", function()
	local b = readBounty()
	if not b or type(b.Slots) ~= "table" then return end
	for i = 1, #b.Slots do fire("Bounty", "Reward", i); task.wait(0.15) end
end)
tick(5, "reroll", function()
	local b = readBounty()
	if not b or type(b.Slots) ~= "table" then return end
	for i, slot in ipairs(b.Slots) do
		local s = HttpService:JSONEncode(slot):lower()
		local prog = type(slot) == "table" and (slot.Progress or slot.Have or slot.Count or 0) or 0
		if s:find("luck") and prog == 0 then fire("Bounty", "Reroll", i); task.wait(0.3) end
	end
end)

tick(4, "indexClaim", function()
	if not (AnimalIndex and isFn(AnimalIndex.claimable)) then return end
	local ok, c = pcall(AnimalIndex.claimable, lp)
	if ok and type(c) == "table" then
		for stage, v in pairs(c) do if v == true then fire("ClaimTrail", stage); task.wait(0.2) end end
	end
end)

task.spawn(function() -- keep the herd list fresh
	while not dead do
		if S.farm or S.indexCollect then pcall(refreshHerd) end
		task.wait(1)
	end
end)

tick(10, "offline", function() fire("OfflineEarnings", "claim") end)
tick(6, "chest", function() fire("FreeChestClaim") end)

-- Guns: try the next gun in id order; server rejects if not affordable
tick(3, "gun", function()
	if not (GunShop and type(GunShop.Guns) == "table") then return end
	local best = lp:GetAttribute("GunId") or 0
	local nextId
	for _, g in ipairs(GunShop.Guns) do
		local id = g[1]
		if type(id) == "number" and id > best and (not nextId or id < nextId) then nextId = id end
	end
	if nextId then
		fire("GunShopBuy", nextId)
		task.wait(0.5)
		fire("GunShopEquip", nextId)
	end
end)

tick(3, "trainUp", function() if isTraining() then fire("AfkUpgrade") end end)

tick(3, "farmUp", function()
	if not (Farm and type(Farm.Prices) == "table") then return end
	local lvl = lp:GetAttribute("Level") or lp:GetAttribute("FarmLevel") or 1
	local price = Farm.Prices[lvl + 1]
	if price and money() >= price then fire("FarmUpgrade") end
end)

-- Sell animals worth less than the limit (never touches equipped / NoSell pets)
tick(3, "sell", function()
	if not (Inventory and Inventory.state and type(Inventory.state.Pets) == "table" and isFn(Inventory.send)) then return end
	for _, pet in pairs(Inventory.state.Pets) do
		if not (pet.Equipped or pet.NoSell) and (pet.Sell or 0) < S.sellLimit then
			Inventory.send("Sell", pet.Id)
			task.wait(0.1)
		end
	end
end)

-- Equip best pet right after the pet list grows
local lastPets = 0
tick(2, "autoEquip", function()
	if not (Inventory and Inventory.state and type(Inventory.state.Pets) == "table" and isFn(Inventory.send)) then return end
	local n = 0
	for _ in pairs(Inventory.state.Pets) do n = n + 1 end
	if n > lastPets then Inventory.send("EquipBest") end
	lastPets = n
end)

-- Anti-AFK
bind(lp.Idled:Connect(function()
	pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
end))

-- ───────────── UI ─────────────
patchCinema(S.skipCinema)

window:AddGroup("Snipe for Animals")
local tSnipe = window:AddTab("Snipe", "Combat")
local tTrain = window:AddTab("Training", "Farm")
local tAuto = window:AddTab("Automation", "Stats")
local tSet = Hub.AddSettings(window)

local sFarm = tSnipe:Section("Auto Snipe")
sFarm:Toggle({Text="Farm best rarity (non-stop)", Default=false, Callback=function(v) S.farm=v end})
sFarm:Toggle({Text="Collect missing index animals (lowest map first)", Default=false, Callback=function(v) S.indexCollect=v; if v then pcall(refreshMissing) end end})
sFarm:Toggle({Text="Silent snipe (hide shots from others)", Default=true, Callback=function(v) S.silent=v end})
sFarm:Toggle({Text="Skip scope intro & cinema", Default=true, Callback=function(v) S.skipCinema=v; patchCinema(v) end})
sFarm:Slider({Text="Only this stage (0 = all reached)", Min=0, Max=20, Default=0, Format="%d", Callback=function(v) S.stageOnly=v end})
sFarm:Button({Text="Teleport to scope line", Callback=function() if not goToScope() then notify("Scope zone not found") end end})

local sCycle = tSnipe:Section("Training + Snipe Cycle")
sCycle:Toggle({Text="Alternate training and sniping", Default=false, Callback=function(v)
	S.cycle=v; mode="snipe"; modeSince=os.clock()
end})
sCycle:Slider({Text="Training seconds", Min=30, Max=900, Default=120, Format="%d", Callback=function(v) S.trainTime=v end})
sCycle:Slider({Text="Sniping seconds", Min=30, Max=900, Default=120, Format="%d", Callback=function(v) S.snipeTime=v end})

local sT = tTrain:Section("Training")
sT:Toggle({Text="Auto train", Default=false, Callback=function(v) S.training=v end})
sT:Toggle({Text="Auto tap x2 popup", Default=false, Callback=function(v) S.taps=v end})
sT:Toggle({Text="Auto upgrade training target", Default=false, Callback=function(v) S.trainUp=v end})
sT:Button({Text="Leave training", Callback=stopTraining})

local sQ = tAuto:Section("Quests & Rewards")
sQ:Toggle({Text="Auto daily quest rewards", Default=false, Callback=function(v) S.quest=v end})
sQ:Toggle({Text="Auto free reroll (luck quest at 0)", Default=false, Callback=function(v) S.reroll=v end})
sQ:Toggle({Text="Auto claim index trails", Default=false, Callback=function(v) S.indexClaim=v end})
sQ:Toggle({Text="Auto claim offline earnings", Default=false, Callback=function(v) S.offline=v end})
sQ:Toggle({Text="Auto claim free chest", Default=false, Callback=function(v) S.chest=v end})

local sU = tAuto:Section("Upgrades")
sU:Toggle({Text="Auto buy next gun", Default=false, Callback=function(v) S.gun=v end})
sU:Toggle({Text="Auto upgrade farm (more slots)", Default=false, Callback=function(v) S.farmUp=v end})

local sSell = tAuto:Section("Animals")
sSell:Toggle({Text="Auto equip best after new catch", Default=false, Callback=function(v) S.autoEquip=v end})
sSell:Toggle({Text="Auto sell animals below limit", Default=false, Callback=function(v) S.sell=v end})
sSell:Slider({Text="Income limit ($)", Min=0, Max=1000000, Default=1000, Format="%d", Callback=function(v) S.sellLimit=v end})

local function destroy()
	dead = true
	patchCinema(false)
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	pcall(function() window:Destroy() end)
end
ENV.SnipeForAnimalsHub = {Destroy = destroy, Window = window}
notify("Snipe for Animals loaded")
end
