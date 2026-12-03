-- filename: games/SnipeForAnimals.lua

do
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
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

-- ───────────── Game handles ─────────────
local function hrp() local c = lp.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function tryRequire(inst)
	if not inst then return nil end
	local ok, m = pcall(require, inst)
	return ok and m or nil
end

local Shared = RS:WaitForChild("Shared", 15)
local Remotes = RS:WaitForChild("Remotes", 15)
local function mod(n) return Shared and tryRequire(Shared:FindFirstChild(n)) end

local Herd, ScopeReach, AnimalIndex, GunShop, Farm, Quests, Eggs, AfkStation =
	mod("Herd"), mod("ScopeReach"), mod("AnimalIndex"), mod("GunShop"), mod("Farm"), mod("Quests"), mod("Eggs"), mod("AfkStation")

local ClientFolder = lp:FindFirstChild("PlayerScripts") and lp.PlayerScripts:FindFirstChild("Client")
local function cmod(n) return ClientFolder and tryRequire(ClientFolder:FindFirstChild(n)) end
local Inventory, ShotCutscene, Scope = cmod("Inventory"), cmod("ShotCutscene"), cmod("Scope")

local function remote(n) return Remotes and Remotes:FindFirstChild(n) end
local function fire(n, ...)
	local r = remote(n)
	if r and r:IsA("RemoteEvent") then return pcall(r.FireServer, r, ...) end
	return false
end
local function invoke(n, ...)
	local r = remote(n)
	if r and r:IsA("RemoteFunction") then return pcall(r.InvokeServer, r, ...) end
	return false, nil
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
	fastSnipe = true,
}

-- Skip scope intro + cinematic (Bypasses the game's own module)
local origPlay, origIntro
local function patchCinema(on)
	if on then
		-- Patch ShotCutscene if available
		if ShotCutscene then
			if isFn(ShotCutscene.play) and not origPlay then origPlay = ShotCutscene.play; ShotCutscene.play = function() end end
			if isFn(ShotCutscene.intro) and not origIntro then origIntro = ShotCutscene.intro; ShotCutscene.intro = function() end end
		end
		-- Patch Scope to instantly snap
		if Scope then
			if isFn(Scope.enter) and not Scope._origEnter then
				Scope._origEnter = Scope.enter
				Scope.enter = function(...)
					local args = {...}
					if type(args[1]) == "table" then args[1].introDelay = 0 end
					return Scope._origEnter(table.unpack(args))
				end
			end
		end
	else
		if ShotCutscene then
			if origPlay then ShotCutscene.play = origPlay; origPlay = nil end
			if origIntro then ShotCutscene.intro = origIntro; origIntro = nil end
		end
		if Scope and Scope._origEnter then Scope.enter = Scope._origEnter; Scope._origEnter = nil end
	end
end

-- ───────────── Helpers ─────────────
local function money() return lp:GetAttribute("Money") or 0 end
local function onScopeLine() return lp:GetAttribute("OnScopeLine") == true end
local function isTraining() return lp:GetAttribute("AfkTraining") == true end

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

local function goToShop()
	-- Finds the Gun Shop part and teleports to it
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and d.Name:lower():find("shop") then
			local r = hrp()
			if r then
				r.CFrame = d.CFrame * CFrame.new(0, 3, 0)
				return true
			end
		end
	end
	return false
end

-- Herd entries come from HerdList remote
local herdEntries = {}
local function refreshHerd()
	local stage = S.stageOnly > 0 and S.stageOnly or (lp:GetAttribute("ReachStage") or 1)
	local ok, list = invoke("HerdList", stage)
	if ok and type(list) == "table" then
		herdEntries = list
	end
end

local function entryPos(e)
	if Herd and isFn(Herd.pose) then
		local ok, cf = pcall(Herd.pose, e, workspace:GetServerTimeNow())
		if ok and typeof(cf) == "CFrame" then return cf.Position end
	end
	local hv = workspace:FindFirstChild("HerdView")
	if hv then
		for _, m in ipairs(hv:GetDescendants()) do
			if m:IsA("Model") and m:GetAttribute("HerdId") == e.Id then return m:GetPivot().Position end
		end
	end
end

local function rankOf(name)
	if not Eggs then return 0 end
	local ok, v = pcall(function() return Eggs.TierRank[Eggs.tierOf(name)] end)
	return ok and type(v) == "number" and v or 0
end

local lastShot = 0
local function shootOnce()
	local cd = S.fastSnipe and 0.05 or (Herd and Herd.ShotCooldown or 0.5) + 0.06
	if os.clock() - lastShot < cd then return end
	
	if not onScopeLine() then
		goToScope()
		task.wait(0.1)
		if not onScopeLine() then return end
	end

	local reach = ScopeReach and isFn(ScopeReach.canShoot) and ScopeReach.canShoot or nil
	local pick, pickScore
	for _, e in ipairs(herdEntries) do
		local pos = entryPos(e)
		if pos then
			local okReach = true
			if reach then local ok, r = pcall(reach, lp, pos.Z) okReach = ok and r end
			if okReach then
				local score
				local miss = missingOrder and missingOrder[e.Name]
				if S.indexCollect and miss then
					score = 1e6 - miss * 100 + rankOf(e.Name)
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
	fire("HerdShoot", pick.Id)
end

-- ───────────── Training ─────────────
local function startTraining()
	if isTraining() then return end
	-- Find the Afk Zone part and teleport
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name:lower():find("afk") or d.Name:lower():find("train")) then
			local r = hrp()
			if r then
				r.CFrame = d.CFrame * CFrame.new(0, 3, 0)
				task.wait(0.2)
				break
			end
		end
	end
	-- Trigger training state via module
	if AfkStation and isFn(AfkStation.after) then
		pcall(AfkStation.after, lp, true)
	end
end

local function stopTraining()
	if isTraining() then
		fire("AfkLeave")
	end
end

-- ───────────── Main Loops ─────────────
local mode = "snipe"
local modeSince = os.clock()

task.spawn(function()
	while not dead do
		local dt = RunService.Heartbeat:Wait()
		pcall(function()
			if S.cycle then
				local limit = (mode == "train") and S.trainTime or S.snipeTime
				if os.clock() - modeSince >= limit then
					mode = (mode == "train") and "snipe" or "train"
					modeSince = os.clock()
					if mode == "train" then startTraining() else stopTraining(); task.wait(0.3); goToScope() end
				end
			end
			local sniping = (S.farm or S.indexCollect) and (not S.cycle or mode == "snipe") and not isTraining()
			if sniping then
				shootOnce()
			end
		end)
	end
end)

task.spawn(function()
	while not dead do
		if S.farm or S.indexCollect then pcall(refreshHerd) end
		task.wait(1)
	end
end)

task.spawn(function()
	while not dead do
		task.wait(2)
		if S.training and not S.cycle and not isTraining() then pcall(startTraining) end
	end
end)

-- Faster X2 Taps
task.spawn(function()
	while not dead do
		if S.taps and isTraining() then
			fire("AfkBoost")
			task.wait(0.1) -- Sped up to 10 times per second
		else
			task.wait(0.5)
		end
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

tick(10, "offline", function() fire("OfflineEarnings", "claim") end)
tick(6, "chest", function() fire("FreeChestClaim") end)

-- Fixed Auto Buy: Only buy if we have money and teleport to shop
tick(3, "gun", function()
	if not (GunShop and type(GunShop.Guns) == "table") then return end
	local currentMoney = money()
	local best = lp:GetAttribute("GunId") or 0
	local nextId, nextPrice
	for _, g in ipairs(GunShop.Guns) do
		local id, price = g[1], g[2]
		if type(id) == "number" and id > best and (not nextId or id < nextId) then
			nextId = id
			nextPrice = price
		end
	end
	if nextId and currentMoney >= nextPrice then
		goToShop()
		task.wait(0.2) -- Wait for teleport to register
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

tick(3, "sell", function()
	if not (Inventory and Inventory.state and type(Inventory.state.Pets) == "table" and isFn(Inventory.send)) then return end
	for _, pet in pairs(Inventory.state.Pets) do
		if not (pet.Equipped or pet.NoSell) and (pet.Sell or 0) < S.sellLimit then
			Inventory.send("Sell", pet.Id)
			task.wait(0.1)
		end
	end
end)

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
sFarm:Toggle({Text="Fast Snipe (no cooldown delay)", Default=true, Callback=function(v) S.fastSnipe=v end})
sFarm:Toggle({Text="Collect missing index animals (lowest map first)", Default=false, Callback=function(v) S.indexCollect=v end})
sFarm:Toggle({Text="Silent snipe (hide shots from others)", Default=true, Callback=function(v) S.silent=v end})
sFarm:Toggle({Text="Skip scope intro & cinema", Default=true, Callback=function(v) S.skipCinema=v; patchCinema(v) end})
sFarm:Slider({Text="Only this stage (0 = current)", Min=0, Max=20, Default=0, Format="%d", Callback=function(v) S.stageOnly=v end})
sFarm:Button({Text="Teleport to scope line", Callback=function() if not goToScope() then notify("Scope zone not found") end end})

local sCycle = tSnipe:Section("Training + Snipe Cycle")
sCycle:Toggle({Text="Alternate training and sniping", Default=false, Callback=function(v)
	S.cycle=v; mode="snipe"; modeSince=os.clock()
end})
sCycle:Slider({Text="Training seconds", Min=30, Max=900, Default=120, Format="%d", Callback=function(v) S.trainTime=v end})
sCycle:Slider({Text="Sniping seconds", Min=30, Max=900, Default=120, Format="%d", Callback=function(v) S.snipeTime=v end})

local sT = tTrain:Section("Training")
sT:Toggle({Text="Auto train", Default=false, Callback=function(v) S.training=v end})
sT:Toggle({Text="Fast Auto tap x2", Default=false, Callback=function(v) S.taps=v end})
sT:Toggle({Text="Auto upgrade training target", Default=false, Callback=function(v) S.trainUp=v end})
sT:Button({Text="Leave training", Callback=stopTraining})

local sQ = tAuto:Section("Quests & Rewards")
sQ:Toggle({Text="Auto daily quest rewards", Default=false, Callback=function(v) S.quest=v end})
sQ:Toggle({Text="Auto free reroll (luck quest at 0)", Default=false, Callback=function(v) S.reroll=v end})
sQ:Toggle({Text="Auto claim index trails", Default=false, Callback=function(v) S.indexClaim=v end})
sQ:Toggle({Text="Auto claim offline earnings", Default=false, Callback=function(v) S.offline=v end})
sQ:Toggle({Text="Auto claim free chest", Default=false, Callback=function(v) S.chest=v end})

local sU = tAuto:Section("Upgrades")
sU:Toggle({Text="Auto buy next gun (with shop tp)", Default=false, Callback=function(v) S.gun=v end})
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
