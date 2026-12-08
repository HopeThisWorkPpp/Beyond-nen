-- Snipe for Animals  v1.9.4  (Zentynal Hub)
local PlaceId = 134649509355224

local genv = (type(getgenv) == "function" and getgenv()) or _G

if game.PlaceId ~= PlaceId then
	if type(genv.__SFAHubStop) == "function" then
		pcall(genv.__SFAHubStop)
		genv.__SFAHubStop = nil
	end
	warn(("[Zentynal] Wrong game. This hub only runs on PlaceId %d (current: %d)."):format(PlaceId, game.PlaceId))
	return
end

if type(genv.__SFAHubStop) == "function" then
	pcall(genv.__SFAHubStop)
	genv.__SFAHubStop = nil
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local Hub = genv.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()

-- ═══════════════════════════════════════════════════════════════════════
-- Helpers / game modules
-- ═══════════════════════════════════════════════════════════════════════
local running = true
local conns = {}
local loadErrors = {}

local function req(m)
	if not m then return {} end
	local ok, v = pcall(require, m)
	return ok and type(v) == "table" and v or {}
end

local function waitFor(inst, name, t)
	if not inst then return nil end
	local ok, r = pcall(function() return inst:WaitForChild(name, t or 10) end)
	if not (ok and r) then warn("[Zentynal] missing: " .. tostring(name) .. " (game update?)") end
	return ok and r or nil
end

local function try(label, fn)
	local ok, err = pcall(fn)
	if not ok then
		table.insert(loadErrors, label .. ": " .. tostring(err))
		warn("[Zentynal] " .. label .. " failed: " .. tostring(err))
	end
end

local Shared = waitFor(ReplicatedStorage, "Shared")
local Remotes = waitFor(ReplicatedStorage, "Remotes")
local HerdShoot = waitFor(Remotes, "HerdShoot")
local ShotFx = Remotes and Remotes:FindFirstChild("ShotFx")
local HerdRefused = Remotes and Remotes:FindFirstChild("HerdRefused")
local HerdKill = Remotes and Remotes:FindFirstChild("HerdKill")
local AfkLeave = Remotes and Remotes:FindFirstChild("AfkLeave")
local AfkBoost = Remotes and Remotes:FindFirstChild("AfkBoost")

local ScopeReach = req(waitFor(Shared, "ScopeReach"))
local Eggs = req(waitFor(Shared, "Eggs"))
local Herd = req(waitFor(Shared, "Herd"))
local ClientFolder = waitFor(waitFor(LocalPlayer, "PlayerScripts"), "Client")
local Scope = req(waitFor(ClientFolder, "Scope", 5))
local LuckySwitch = req(waitFor(ClientFolder, "LuckySnipeSwitch", 5))

local state = {
	AutoSnipe = false,
	ShotVisual = true,
	HideScope = true,
	AutoBubbles = true,
	Priority = "Rarity",
	Rarities = {},
	Names = {},
	ESP = false,
	ESPInRange = true,
	ESPTag = true,
	ESPHighlight = true,
	ESPFilter = false,
}

local blocked = {}          -- herdId -> unblock time
local stats = { shots = 0, catches = 0, last = "-", refused = "-" }
local shop = { shopping = false }
local training = false
local currentTarget = nil
local pendingShot = nil

-- Rarity order
local Tiers = {}
for i, v in ipairs(Eggs.TierOrder or {}) do Tiers[i] = v end
local TierRankMap = {}
for i, v in ipairs(Tiers) do TierRankMap[v] = Eggs.TierRank and Eggs.TierRank[v] or i end
local function tierRank(t) return TierRankMap[t] or 0 end

local TierColors = {
	Common = Color3.fromRGB(190, 195, 205), Uncommon = Color3.fromRGB(90, 225, 120),
	Rare = Color3.fromRGB(70, 160, 255), Epic = Color3.fromRGB(180, 100, 255),
	Legendary = Color3.fromRGB(255, 200, 60), Mythic = Color3.fromRGB(255, 70, 100),
	Humanoid = Color3.fromRGB(255, 150, 70), Secret = Color3.fromRGB(255, 60, 210),
	Ancient = Color3.fromRGB(205, 165, 110), Divine = Color3.fromRGB(255, 240, 150),
	Ethereal = Color3.fromRGB(130, 245, 255), Cosmic = Color3.fromRGB(125, 95, 255),
	Eternal = Color3.fromRGB(255, 120, 45), Infinite = Color3.fromRGB(255, 255, 255),
	Mystery = Color3.fromRGB(150, 155, 165), Scaled = Color3.fromRGB(60, 255, 175),
	Event = Color3.fromRGB(255, 85, 85),
}
local function tierColor(t) return TierColors[t] or Color3.fromRGB(200, 200, 200) end

local tierCache = {}
local function tierOf(name)
	local c = tierCache[name]
	if c then return c end
	local ok, t = pcall(Eggs.tierOf, name)
	local v = ok and type(t) == "string" and t or "Unknown"
	tierCache[name] = v
	return v
end

local animalCache = {}
local function isAnimal(name)
	local c = animalCache[name]
	if c ~= nil then return c end
	if state.AnimalList then animalCache[name] = false return false end
	local ok, r = pcall(Eggs.isAnimal, name)
	local v = not ok or r ~= false
	animalCache[name] = v
	return v
end

-- Animal index from game data
do
	local data = Shared and Shared:FindFirstChild("Creatures") and Shared.Creatures:FindFirstChild("Data")
	local ok, index = pcall(require, data and data:FindFirstChild("Index"))
	if ok and type(index) == "table" then
		local n = 0
		for _, a in pairs(index) do
			if type(a) == "table" and type(a.name) == "string" then
				tierCache[a.name] = tostring(a.tier or "Common")
				animalCache[a.name] = true
				n = n + 1
			end
		end
		if n > 0 then state.AnimalList = index end
	end
end

local function firstLaneZ(stage, startZ, endZ)
	local lanes = tonumber(Herd.Lanes) or 3
	local laneZ = tonumber(stage:GetAttribute("LaneZ"))
	if startZ and endZ and lanes > 0 then
		local w = (endZ - startZ) / lanes
		if laneZ then return laneZ - w * (lanes - 1) / 2 end
		return startZ + w / 2
	end
	return startZ
end

-- ═══════════════════════════════════════════════════════════════════════
-- Range
-- ═══════════════════════════════════════════════════════════════════════
local reach = { edge = nil, stage = "?" }

local function rawEdge()
	local ok, r = pcall(function() return ScopeReach.edge(ScopeReach.zoomOf(LocalPlayer)) end)
	return ok and type(r) == "number" and r or 0
end

local function canShootAt(z)
	local ok, r = pcall(ScopeReach.canShoot, LocalPlayer, z)
	if ok then return r end
	return z <= rawEdge()
end

local function stageAt(z)
	local stages = workspace:FindFirstChild("Stages")
	if not stages then return "?" end
	for _, s in ipairs(stages:GetChildren()) do
		local a, b = tonumber(s:GetAttribute("StartZ")), tonumber(s:GetAttribute("EndZ"))
		if a and b and z >= a and z <= b then
			local idx = s:GetAttribute("StageIndex") or string.match(s.Name, "%d+") or "?"
			return tostring(s:GetAttribute("StageName") or s.Name) .. " (Stage " .. tostring(idx) .. ")"
		end
	end
	return "?"
end

local function inRange(z)
	if reach.edge then return z <= reach.edge end
	return canShootAt(z)
end

task.spawn(function()
	local function search()
		if not canShootAt(1) then return 0 end
		local lo, hi = 0, 6000
		for _ = 1, 16 do
			local mid = (lo + hi) / 2
			if canShootAt(mid) then lo = mid else hi = mid end
		end
		return lo
	end
	local edgeHangs = false
	while running do
		local e
		if not edgeHangs then
			local done = false
			task.spawn(function()
				local ok, r = pcall(function() return ScopeReach.edge(ScopeReach.zoomOf(LocalPlayer)) end)
				if ok and type(r) == "number" and r == r then e = r end
				done = true
			end)
			local t0 = os.clock()
			while not done and os.clock() - t0 < 0.5 do task.wait() end
			if not done then edgeHangs = true end
		end
		if not e then
			local ok, r = pcall(search)
			if ok then e = r end
		end
		if e then
			reach.edge = e
			local ok, s = pcall(stageAt, e)
			reach.stage = ok and s or "?"
		end
		task.wait(0.5)
	end
end)

local function passesFilter(name, tier)
	local hasNames = next(state.Names) ~= nil
	local hasTiers = next(state.Rarities) ~= nil
	if not hasNames and not hasTiers then return true end
	return (hasNames and state.Names[name] == true) or (hasTiers and state.Rarities[tier] == true)
end

-- ═══════════════════════════════════════════════════════════════════════
-- Character / scope line
-- ═══════════════════════════════════════════════════════════════════════
local function getRoot()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function exitScope()
	if Scope and Scope.isActive and Scope.exit then
		pcall(function() if Scope.isActive() then Scope.exit() end end)
	end
end

local function scopeLine()
	local ok, lines = pcall(ScopeReach.lines)
	local first = ok and type(lines) == "table" and lines[1]
	if not first then return end
	local ok2, pos, dir = pcall(ScopeReach.lineOf, first)
	if not ok2 or typeof(pos) ~= "Vector3" then return end
	return pos, typeof(dir) == "Vector3" and dir.Magnitude > 0 and dir.Unit or Vector3.new(0, 0, 1)
end

local function stayOnLine()
	local root = getRoot()
	local pos, dir = scopeLine()
	if not (root and pos) then return end
	if Vector3.new(root.Position.X - pos.X, 0, root.Position.Z - pos.Z).Magnitude > 3
		or LocalPlayer:GetAttribute("OnScopeLine") ~= true then
		local p = pos + Vector3.new(0, 3, 0)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(p, p + dir)
	end
end

local function stepOffLine()
	exitScope()
	local root = getRoot()
	local pos, dir = scopeLine()
	if not (root and pos) then return end
	local p = pos - dir * 10 + Vector3.new(0, 3, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = CFrame.lookAt(p, p + dir)
end

local function isTraining() return LocalPlayer:GetAttribute("AfkTraining") == true end

local function leaveStation()
	if isTraining() and AfkLeave then pcall(AfkLeave.FireServer, AfkLeave) end
	local t0 = os.clock()
	while isTraining() and os.clock() - t0 < 3 do task.wait(0.1) end
end

-- ═══════════════════════════════════════════════════════════════════════
-- Auto Snipe
-- ═══════════════════════════════════════════════════════════════════════
do
	local function hitPos(m)
		local p = m:FindFirstChild("Hitbox") or m:FindFirstChild("Body") or m:FindFirstChild("Root")
		return p and p.Position or m:GetPivot().Position
	end

	local function pickTarget()
		local view = workspace:FindFirstChild("HerdView")
		if not view then return nil end
		local now = os.clock()
		local hunt = state.Hunt
		if hunt and (hunt.on or hunt.mysteryOn) and hunt.pick and hunt.ready then
			local ok, p = pcall(hunt.pick, view, now)
			return ok and p or nil
		end
		local rarityFirst = state.Priority == "Rarity" or next(state.Names) ~= nil
		local best, bestZ, bestR
		for _, m in ipairs(view:GetChildren()) do
			local id = m:IsA("Model") and m:GetAttribute("HerdId")
			if id and not (blocked[id] and blocked[id] > now) and isAnimal(m.Name) then
				local tier = tierOf(m.Name)
				if passesFilter(m.Name, tier) then
					local z = m:GetPivot().Position.Z
					if inRange(z) then
						local r = tierRank(tier)
						local better
						if not best then better = true
						elseif rarityFirst then better = r > bestR or (r == bestR and z > bestZ)
						else better = z > bestZ + 0.5 or (math.abs(z - bestZ) <= 0.5 and r > bestR) end
						if better then best, bestZ, bestR = m, z, r end
					end
				end
			end
		end
		return best
	end

	local function luckyOn()
		if LuckySwitch and LuckySwitch.isOn then
			local ok, v = pcall(LuckySwitch.isOn)
			if ok then return v end
		end
		return false
	end

	local cooldown = (Herd.ShotCooldown or 0.3) + 0.05
	local refuseWait = { Line = 0.6, Event = 2, Loading = 1, Wait = 0 }
	local nextShot, lockUntil = 0, 0

	local function killLock(a, b, c, d)
		local n = type(d) == "table" and #d or 0
		local ok, r = pcall(Herd.killLockFor, false, n, c == true, tonumber(a) or 1, b, false)
		if ok and type(r) == "number" and r > 0 and r < 60 then return r end
		return Herd.KillLock or 4
	end

	task.spawn(function()
		while running do
			local now = os.clock()
			if pendingShot and now - pendingShot.t > 0.8 then pendingShot = nil end
			if state.AutoSnipe and not shop.shopping and not pendingShot and now >= nextShot then
				local target = pickTarget()
				currentTarget = target
				if target then
					local id = target:GetAttribute("HerdId")
					if HerdShoot then pcall(HerdShoot.FireServer, HerdShoot, id, luckyOn()) end
					stats.shots = stats.shots + 1
					pendingShot = { id = id, t = now, pos = hitPos(target) }
					nextShot = now + cooldown
				else
					nextShot = now + 0.1
				end
			elseif not state.AutoSnipe then
				currentTarget = nil
			end
			RunService.Heartbeat:Wait()
		end
	end)

	if HerdRefused then
		table.insert(conns, HerdRefused.OnClientEvent:Connect(function(id, reason)
			local now = os.clock()
			if pendingShot and pendingShot.id == id then pendingShot = nil end
			if reason == "Wait" then
				if lockUntil > now then nextShot = lockUntil - 0.03
				elseif now - lockUntil < 1 then nextShot = now + 0.1
				else nextShot = now + 0.4 end
			elseif refuseWait[reason] then
				nextShot = now + refuseWait[reason]
			elseif id then
				blocked[id] = now + (reason == "Yours" and 30 or 3)
				nextShot = now + 0.05
			end
			stats.refused = tostring(reason)
		end))
	end

	if HerdKill then
		table.insert(conns, HerdKill.OnClientEvent:Connect(function(id, userId, animal, a, b, c, _, d)
			local mine = pendingShot and pendingShot.id == id and pendingShot
			if mine then pendingShot = nil end
			if tonumber(userId) == LocalPlayer.UserId then
				if mine and state.ShotVisual and ShotFx then pcall(ShotFx.FireServer, ShotFx, mine.pos) end
				lockUntil = os.clock() + killLock(a, b, c, d)
				nextShot = lockUntil - 0.03
				stats.catches = stats.catches + 1
				stats.last = tostring(animal)
				if state.Hunt and state.Hunt.onCatch then pcall(state.Hunt.onCatch, tostring(animal), mine and mine.pos) end
			end
		end))
	end
end

-- Keep the player on the line while sniping
task.spawn(function()
	local was = false
	while running do
		local on = state.AutoSnipe
		if on then
			if not shop.shopping then
				if isTraining() and AfkLeave then pcall(AfkLeave.FireServer, AfkLeave) end
				stayOnLine()
				if state.HideScope then exitScope() end
			end
		elseif was then
			if shop.shopping then exitScope() else stepOffLine() end
		end
		was = on
		task.wait(0.25)
	end
end)

-- ═══════════════════════════════════════════════════════════════════════
-- Stage streaming (loads the stages that hold your targets)
-- ═══════════════════════════════════════════════════════════════════════
do
	local maxStages = tonumber(Herd.MaxStagesDrawn) or 6
	local stages = {}
	local watch = { list = {}, hooked = false }
	local stagesLoaded = false

	local function wantedStages()
		local out = {}
		local hunt = state.Hunt
		if state.AutoSnipe and hunt and (hunt.on or hunt.mysteryOn) and type(hunt.stages) == "table" then
			for _, s in ipairs(hunt.stages) do if #out < maxStages then out[#out + 1] = s end end
		end
		if not state.AutoSnipe or (next(state.Names) == nil and next(state.Rarities) == nil) then return out end
		local cand = {}
		for idx, s in pairs(stages) do
			local z = s.reachZ or (s.startZ and s.startZ + 1)
			if z and inRange(z) then
				local bestR
				for _, name in ipairs(s.animals) do
					local t = tierOf(name)
					if passesFilter(name, t) then
						local r = tierRank(t)
						if not bestR or r > bestR then bestR = r end
					end
				end
				if bestR then table.insert(cand, { idx = idx, r = bestR, z = s.startZ }) end
			end
		end
		local rarityFirst = state.Priority == "Rarity" or next(state.Names) ~= nil
		table.sort(cand, function(a, b)
			if rarityFirst and a.r ~= b.r then return a.r > b.r end
			return a.z > b.z
		end)
		for _, c in ipairs(cand) do
			if #out >= maxStages then break end
			if not table.find(out, c.idx) then out[#out + 1] = c.idx end
		end
		return out
	end

	local function hookStages()
		local g = type(getgenv) == "function" and getgenv()
		if not (g and getgc and hookfunction and debug and debug.info) then return false end
		local w = g.SNIPE_WATCH or { provider = nil, done = setmetatable({}, { __mode = "k" }) }
		w.done = w.done or setmetatable({}, { __mode = "k" })
		g.SNIPE_WATCH = w
		local hooked = next(w.done) ~= nil
		for _, fn in ipairs(getgc()) do
			if type(fn) == "function" and islclosure(fn) and not w.done[fn] then
				local ok, n = pcall(debug.info, fn, "n")
				if ok and n == "stagesInView" then
					local ok2, src = pcall(debug.info, fn, "s")
					if ok2 and type(src) == "string" and string.find(src, "CaveWalkers", 1, true) then
						local old
						local function doHook()
							old = hookfunction(fn, function(a)
								local base = old(a)
								local extra = w.provider and w.provider()
								if type(extra) ~= "table" or #extra == 0 then return base end
								local out = {}
								local function add(x) if #out < maxStages and not table.find(out, x) then out[#out + 1] = x end end
								for _, x in ipairs(extra) do add(x) end
								for _, x in ipairs(a or {}) do add(x) end
								for _, x in ipairs(base or {}) do add(x) end
								return out
							end)
						end
						if pcall(doHook) and old then
							w.done[fn] = true
							w.done[old] = true
							hooked = true
						end
					end
				end
			end
		end
		return hooked
	end

	local function loadStages()
		local byName = {}
		local folder = workspace:FindFirstChild("Stages")
		for _, s in ipairs(folder and folder:GetChildren() or {}) do
			local n = tonumber(string.match(s.Name, "^Stage(%d+)$") or "")
			local sName = s:GetAttribute("StageName")
			if n and sName then
				byName[sName] = n
				stages[n] = {
					name = tostring(sName),
					startZ = tonumber(s:GetAttribute("StartZ")),
					endZ = tonumber(s:GetAttribute("EndZ")),
					animals = {},
				}
				stages[n].reachZ = firstLaneZ(s, stages[n].startZ, stages[n].endZ)
			end
		end
		local list = {}
		for _, a in pairs(state.AnimalList or {}) do list[#list + 1] = a end
		if #list == 0 then
			local Creatures = req(waitFor(Shared, "Creatures", 5))
			local function fetch()
				local ok, idx = pcall(Creatures.index)
				if ok and type(idx) == "table" then list = idx end
			end
			fetch()
			if #list == 0 and setthreadidentity then
				local done = false
				task.spawn(function() pcall(fetch) done = true end)
				local t0 = os.clock()
				while not done and os.clock() - t0 < 3 do task.wait() end
			end
			if #list > 0 then
				for _, a in pairs(list) do
					if type(a) == "table" and type(a.name) == "string" then
						tierCache[a.name] = tostring(a.tier or "Common")
						animalCache[a.name] = true
					end
				end
				state.AnimalList = list
			end
		end
		local count, creatures = 0, {}
		for _, a in pairs(list) do
			if type(a) == "table" and type(a.name) == "string" and isAnimal(a.name) then
				local n = byName[a.stage]
				if n then
					table.insert(stages[n].animals, a.name)
					count = count + 1
					local t = tierOf(a.name)
					if t == "Unknown" then t = tostring(a.tier) end
					creatures[#creatures + 1] = { name = a.name, stage = n, tier = t }
				end
			end
		end
		stagesLoaded = count > 0
		state.Stages = stages
		if count > 0 then state.CreatureList = creatures end
	end

	task.spawn(function()
		local ok, err = pcall(loadStages)
		if not ok then state.LoadError = tostring(err) end
		local ok2, r = pcall(hookStages)
		watch.hooked = ok2 and r == true
		if watch.hooked then getgenv().SNIPE_WATCH.provider = function() return watch.list end end
		local t0 = os.clock()
		while running do
			if not stagesLoaded and os.clock() - t0 > 5 then
				t0 = os.clock()
				local ok3, e = pcall(loadStages)
				state.LoadError = not ok3 and tostring(e) or nil
			end
			local ok4, l = pcall(wantedStages)
			watch.list = ok4 and l or {}
			task.wait(0.5)
		end
	end)
end

-- ═══════════════════════════════════════════════════════════════════════
-- Auto Train (AFK station) + 2x bubbles
-- ═══════════════════════════════════════════════════════════════════════
local function stopTraining()
	leaveStation()
	if shop.shopping or training then return end
	local root = getRoot()
	local pos, dir = scopeLine()
	if root and pos then
		local p = pos - dir * 10 + Vector3.new(0, 3, 0)
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(p, p + dir)
	end
end

task.spawn(function()
	local lastTry = 0
	while running do
		if training and not shop.shopping and not isTraining() and AfkBoost and os.clock() - lastTry > 2 then
			lastTry = os.clock()
			pcall(AfkBoost.FireServer, AfkBoost)
		end
		task.wait(0.5)
	end
end)

do
	local seen = setmetatable({}, { __mode = "k" })
	local function tap(btn)
		seen[btn] = true
		task.wait(0.15 + math.random() * 0.2)
		if not btn.Parent or not btn.Active then return end
		local done = false
		if firesignal then done = pcall(firesignal, btn.Activated) end
		if not done and getconnections then
			local ok, cs = pcall(getconnections, btn.Activated)
			if ok and type(cs) == "table" then
				for _, c in ipairs(cs) do pcall(function() c:Fire() end) end
			end
		end
	end
	task.spawn(function()
		while running do
			if state.AutoBubbles and isTraining() then
				local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
				local st = pg and pg:FindFirstChild("AfkStation")
				if st then
					for _, b in ipairs(st:GetDescendants()) do
						if b:IsA("GuiButton") and not seen[b] and b.Active and b:FindFirstChild("Times") and b:FindFirstChild("Hand") then
							task.spawn(tap, b)
						end
					end
				end
			end
			task.wait(0.15)
		end
	end)
end

-- ═══════════════════════════════════════════════════════════════════════
-- Rotation: Snipe <-> Train
-- ═══════════════════════════════════════════════════════════════════════
local ActNames = { Snipe = "Auto Snipe Animals", Train = "Auto Train" }
local ActTime = { Snipe = 300, Train = 300 }
local wanted = { Snipe = false, Train = false }
local rot = { active = nil, phaseStart = 0, endsAt = nil, switching = false, token = 0 }

local function other(a) return a == "Snipe" and "Train" or "Snipe" end
local function rotating() return wanted.Snipe and wanted.Train end

local function setAct(a, on)
	if a == "Snipe" then
		state.AutoSnipe = on
	else
		training = on
		if not on then task.spawn(stopTraining) end
	end
end

local function resetTimer()
	rot.phaseStart = os.clock()
	rot.endsAt = rot.active and rotating() and rot.phaseStart + ActTime[rot.active] or nil
end

local function stopAll()
	local a = rot.active
	rot.active, rot.endsAt, rot.switching = nil, nil, false
	rot.token = rot.token + 1
	if a then setAct(a, false) end
end

local function setTime(a, secs)
	ActTime[a] = secs
	if rot.active == a and rot.endsAt then rot.endsAt = rot.phaseStart + secs end
end

local function start(a)
	rot.active = a
	setAct(a, true)
	resetTimer()
end

local switchTo

local function setWanted(a, on)
	if wanted[a] == on then return end
	wanted[a] = on
	if on then
		if not rot.switching then
			if not rot.active then start(a) else resetTimer() end
		end
	elseif not rot.switching then
		if rot.active == a then
			if wanted[other(a)] then switchTo(other(a)) else stopAll() end
		else
			resetTimer()
		end
	end
end

function switchTo(a)
	local prev = rot.active
	rot.token = rot.token + 1
	local token = rot.token
	rot.switching, rot.active, rot.endsAt = true, nil, nil
	if prev then setAct(prev, false) end
	task.spawn(function()
		if prev == "Train" then
			local t0 = os.clock()
			while isTraining() and os.clock() - t0 < 4 do task.wait(0.1) end
			task.wait(0.4)
		elseif prev == "Snipe" then
			task.wait(0.8)
		end
		if rot.token ~= token or not running then return end
		rot.switching = false
		local nxt = wanted[a] and a or (wanted[other(a)] and other(a)) or nil
		if nxt then start(nxt) end
	end)
end

task.spawn(function()
	while running do
		local a = rot.active
		if a and not rot.switching and rot.endsAt and os.clock() >= rot.endsAt then
			if rotating() then switchTo(other(a)) else rot.endsAt = nil end
		end
		task.wait(0.2)
	end
end)

local function mmss(s)
	local t = math.max(0, math.floor(s + 0.5))
	return string.format("%02d:%02d", math.floor(t / 60), t % 60)
end

local function rotationText()
	local mode
	if rotating() then
		local a = rot.active or "Snipe"
		mode = "Mode: Rotation - " .. ActNames[a] .. " -> " .. ActNames[other(a)]
	elseif wanted.Snipe or wanted.Train then
		mode = "Mode: Individual - " .. ActNames[wanted.Snipe and "Snipe" or "Train"]
	else
		mode = "Mode: Off"
	end
	local cur, left
	if rot.switching then
		cur, left = "Running: switching...", "Time left: --:--"
	elseif rot.active then
		cur = "Running: " .. ActNames[rot.active]
		left = rot.endsAt and ("Time left: " .. mmss(rot.endsAt - os.clock())) or "Time left: no timer (runs until you turn it off)"
	else
		cur, left = "Running: None", "Time left: --:--"
	end
	local nxt
	if rotating() then nxt = "Next: " .. ActNames[other(rot.active or "Train")]
	elseif rot.active then nxt = "Next: none (turn on the other one to rotate)"
	else nxt = "Next: none" end
	return mode, cur, left, nxt
end

-- ═══════════════════════════════════════════════════════════════════════
-- Upgrades (farm, AFK station, gun)
-- ═══════════════════════════════════════════════════════════════════════
local FarmData = req(waitFor(Shared, "Farm", 5))
local AfkData = req(waitFor(Shared, "AfkStation", 5))
local GunData = req(waitFor(Shared, "GunShop", 5))
local Format = req(waitFor(Shared, "Format", 5))
local FarmUpgrade = Remotes and Remotes:FindFirstChild("FarmUpgrade")
local AfkUpgrade = Remotes and Remotes:FindFirstChild("AfkUpgrade")
local GunShopBuy = Remotes and Remotes:FindFirstChild("GunShopBuy")
local GunShopEquip = Remotes and Remotes:FindFirstChild("GunShopEquip")
local GunShopResult = Remotes and Remotes:FindFirstChild("GunShopResult")

local function money() return tonumber(LocalPlayer:GetAttribute("Money")) or 0 end
local function cash(n)
	if n == nil then return "-" end
	local ok, s = pcall(Format.count, n)
	if ok and type(s) == "string" then return "$" .. s end
	return "$" .. tostring(math.floor(n))
end

local upg = {
	Farm = { on = false, status = "Waiting for Cash", lastTry = 0, boughtAt = 0 },
	Afk = { on = false, status = "Waiting for Cash", lastTry = 0, boughtAt = 0 },
	Gun = { on = false, status = "Waiting for Cash", lastTry = 0, boughtAt = 0, busy = false, failText = nil },
}

local function ownedGuns()
	local t = {}
	for id in string.gmatch(tostring(LocalPlayer:GetAttribute("OwnedGuns") or ""), "%d+") do t[tonumber(id)] = true end
	return t
end
local function farmInfo()
	local lvl = tonumber(LocalPlayer:GetAttribute("FarmLevel")) or 1
	return lvl, type(FarmData.Prices) == "table" and tonumber(FarmData.Prices[lvl + 1]) or nil
end
local function afkInfo()
	local lvl = tonumber(LocalPlayer:GetAttribute(AfkData.LevelAttribute or "AfkTargetLevel")) or 0
	local nxt = type(AfkData.Levels) == "table" and AfkData.Levels[lvl + 1] or nil
	return lvl, nxt and tonumber(nxt.Price) or nil
end
local function gunName(g) return type(g) == "table" and tostring(g.Name or g[2] or "?") or "?" end
local function gunId(g) return tonumber(type(g) == "table" and (g.Id or g[1])) end
local function gunInfo()
	local guns = type(GunData.Guns) == "table" and GunData.Guns or {}
	local owned = ownedGuns()
	local top = 0
	for i, g in ipairs(guns) do if owned[gunId(g)] then top = i end end
	local cur, nxt = guns[top], guns[top + 1]
	local price
	if nxt then
		local def = type(GunData.ById) == "table" and GunData.ById[gunId(nxt)] or nxt
		price = tonumber(def.Price or nxt.Price or nxt[4])
	end
	return cur, nxt, price, owned
end

local function upgStatus(u, price)
	if not price then return "Max level" end
	if os.clock() - u.boughtAt < 2.5 then return "Purchased" end
	if money() >= price then return u.on and "Affordable - buying..." or "Affordable" end
	return "Waiting for Cash"
end

-- Teleport to a pad, do something, then go back to the line or old spot
local function shopTrip(findPad, job)
	local wasBusy = state.AutoSnipe or training or rot.switching
	shop.shopping = true
	local ok, err = pcall(function()
		leaveStation()
		exitScope()
		local root = getRoot()
		if not root then error("no character") end
		local pad = findPad()
		if not pad then error("pad not found") end
		local back = root.CFrame
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(pad.Position + Vector3.new(0, 4, 0))
		job()
		task.wait(0.3)
		if not (state.AutoSnipe or training or rot.switching) then
			if wasBusy then
				local pos, dir = scopeLine()
				if pos and root.Parent then
					local p = pos - dir * 10 + Vector3.new(0, 3, 0)
					root.CFrame = CFrame.lookAt(p, p + dir)
				end
			elseif root.Parent then
				root.CFrame = back
			end
		end
	end)
	shop.shopping = false
	return ok, err
end

do
	local function tryUpgrade(u, remote, info)
		local lvl, price = info()
		u.status = upgStatus(u, price)
		if not (u.on and price and remote) then return end
		if money() < price or os.clock() - u.lastTry < 2 then return end
		u.lastTry = os.clock()
		pcall(remote.FireServer, remote)
		local t0 = os.clock()
		while os.clock() - t0 < 3 do
			task.wait(0.2)
			if info() > lvl then u.boughtAt = os.clock() break end
		end
	end

	local function gunPad()
		local pad = CollectionService:GetTagged(GunData.PadTag or "GunShopPad")[1]
		if not pad then
			local gs = workspace:FindFirstChild("Spawn") and workspace.Spawn:FindFirstChild("GunShop")
			pad = gs and gs:FindFirstChild("GunShopPad")
		end
		return pad and pad:IsA("BasePart") and pad or nil
	end

	local function buyGun(id)
		local g = upg.Gun
		g.busy = true
		local ok, err = shopTrip(gunPad, function()
			task.wait(0.5)
			local fail
			local c
			if GunShopResult then
				c = GunShopResult.OnClientEvent:Connect(function(r)
					if type(r) == "table" and r.Ok == false then fail = tostring(r.Text or "refused") end
				end)
			end
			pcall(GunShopBuy.FireServer, GunShopBuy, id)
			local t0 = os.clock()
			while os.clock() - t0 < 4 and not ownedGuns()[id] and not fail do task.wait(0.1) end
			if c then c:Disconnect() end
			if ownedGuns()[id] then
				if LocalPlayer:GetAttribute("GunId") ~= id and GunShopEquip then pcall(GunShopEquip.FireServer, GunShopEquip, id) end
				g.boughtAt = os.clock()
				g.failText = nil
			else
				g.failText = fail or "no answer from shop"
			end
		end)
		if not ok then g.failText = tostring(err) end
		g.busy = false
	end

	task.spawn(function()
		while running do
			pcall(tryUpgrade, upg.Farm, FarmUpgrade, farmInfo)
			pcall(tryUpgrade, upg.Afk, AfkUpgrade, afkInfo)
			pcall(function()
				local g = upg.Gun
				local _, nxt, price, owned = gunInfo()
				if g.busy then g.status = "Buying..." return end
				if g.failText and os.clock() - g.lastTry < 8 then g.status = "Failed: " .. g.failText .. " (retrying)" return end
				g.status = upgStatus(g, nxt and price or nil)
				if not nxt then g.status = "All guns owned" return end
				local id = gunId(nxt)
				if g.on and price and id and not owned[id] and GunShopBuy and not shop.shopping
					and money() >= price and os.clock() - g.lastTry > 3 then
					g.lastTry = os.clock()
					task.spawn(buyGun, id)
				end
			end)
			task.wait(0.5)
		end
	end)
end

-- ═══════════════════════════════════════════════════════════════════════
-- Pets: Auto Equip Best + Auto Sell
-- ═══════════════════════════════════════════════════════════════════════
local Inventory = req(waitFor(ClientFolder, "Inventory", 5))
local EggAction = Remotes and Remotes:FindFirstChild("EggAction")

local function invState() return type(Inventory.state) == "table" and Inventory.state or {} end
local function pets() local s = invState() return type(s.Pets) == "table" and s.Pets or {} end
local function maxEquipped() return tonumber(invState().MaxEquipped) or 12 end

local equip = { on = false, status = "Off", seen = {}, tries = {}, skip = {}, nextTry = 0, okAt = 0, eqSig = "" }

local function equipBest()
	if EggAction then return pcall(EggAction.FireServer, EggAction, "EquipBest") end
	if Inventory.send then return pcall(Inventory.send, "EquipBest") end
	return false
end

local function plotInfo()
	local n, weakest, bestBag = 0, nil, nil
	for _, p in pairs(pets()) do
		local c = tonumber(p.Cash) or 0
		if p.Equipped == true then
			n = n + 1
			if not weakest or c < weakest then weakest = c end
		elseif c > 0 and (not bestBag or c > bestBag) then
			bestBag = c
		end
	end
	return n, maxEquipped(), weakest, bestBag
end

local function equipCandidate()
	local all, max, ids, n, weakest = pets(), maxEquipped(), {}, 0, nil
	for _, p in pairs(all) do
		if p.Equipped == true then
			n = n + 1
			ids[#ids + 1] = tostring(p.Id)
			local c = tonumber(p.Cash) or 0
			if not weakest or c < weakest then weakest = c end
		end
	end
	table.sort(ids)
	local now, best = os.clock(), nil
	for _, p in pairs(all) do
		local c = tonumber(p.Cash) or 0
		if p.Id ~= nil and p.Equipped ~= true then
			if not equip.seen[p.Id] then equip.seen[p.Id] = now end
			if c > 0 and not equip.skip[p.Id] and (n < max or (weakest and c > weakest)) then
				if not best or c > (tonumber(best.Cash) or 0) then best = p end
			end
		end
	end
	return best, table.concat(ids, ",")
end

task.spawn(function()
	local DELAY, VERIFY, TRIES = 1, 2.5, 3
	while running do
		pcall(function()
			local now = os.clock()
			local cand, sig = equipCandidate()
			if sig ~= equip.eqSig then
				equip.eqSig, equip.tries, equip.skip, equip.nextTry = sig, {}, {}, 0
				cand = equipCandidate()
			end
			if not equip.on then equip.status = cand and "Off (a better pet is in your bag)" or "Off" return end
			if not cand then
				equip.status = now - equip.okAt < 3 and "Equipped best" or "Plot already has your best pets"
				return
			end
			local name = tostring(cand.Animal or "pet")
			if DELAY - (now - (equip.seen[cand.Id] or now)) > 0 then equip.status = "New better pet (" .. name .. "), equipping in 1s" return end
			if now < equip.nextTry then equip.status = "Equipping " .. name .. "..." return end
			local tries = equip.tries[cand.Id] or 0
			if tries >= TRIES then
				equip.skip[cand.Id] = true
				equip.status = "Game keeps " .. name .. " in the bag, skipped"
				return
			end
			equip.tries[cand.Id] = tries + 1
			equip.nextTry = now + VERIFY
			equip.status = "Equipping " .. name .. "..."
			local id = cand.Id
			if equipBest() then
				task.delay(VERIFY - 0.2, function()
					for _, p in pairs(pets()) do
						if p.Id == id and p.Equipped == true then equip.okAt = os.clock() end
					end
				end)
			end
		end)
		task.wait(0.25)
	end
end)

local sell = { on = false, at = 50, status = "Off", busy = false, last = 0, waitSince = nil, total = 0, fails = 0, pauseUntil = 0 }
state.Sell = sell

local function sellPlan()
	local bag, n, weakest = {}, 0, nil
	for _, p in pairs(pets()) do
		if p.Equipped == true then
			n = n + 1
			local c = tonumber(p.Cash) or 0
			if not weakest or c < weakest then weakest = c end
		else
			bag[#bag + 1] = p
		end
	end
	table.sort(bag, function(a, b) return (tonumber(a.Cash) or 0) > (tonumber(b.Cash) or 0) end)
	local keep, free, total, ids = 0, math.max(0, maxEquipped() - n), 0, {}
	for _, p in ipairs(bag) do
		local c = tonumber(p.Cash) or 0
		if c > 0 and (free > 0 or (weakest and c > weakest)) then
			keep = keep + 1
			free = math.max(0, free - 1)
		else
			ids[#ids + 1] = p.Id
			total = total + (tonumber(p.Sell) or 0)
		end
	end
	return #bag, keep, ids, total
end

local function sellPad()
	local pad = CollectionService:GetTagged("SellPad")[1]
	if not pad then
		local ss = workspace:FindFirstChild("Spawn") and workspace.Spawn:FindFirstChild("SellShop")
		pad = ss and ss:FindFirstChild("SellPad")
	end
	return pad and pad:IsA("BasePart") and pad or nil
end

local function doSell()
	sell.busy = true
	local ok, err = shopTrip(sellPad, function()
		task.wait(0.8)
		local bagCount, keep, ids, value = sellPlan()
		if #ids == 0 then error("nothing to sell") end
		local target = bagCount - #ids
		local fail
		local c = Remotes and Remotes:FindFirstChild("EggResult") and Remotes.EggResult.OnClientEvent:Connect(function(r)
			if type(r) == "table" and r.Ok == false then fail = tostring(r.Text or "refused") end
		end)
		if keep == 0 then
			pcall(EggAction.FireServer, EggAction, "SellAll")
		else
			for _, id in ipairs(ids) do
				pcall(EggAction.FireServer, EggAction, "Sell", id)
				task.wait(0.06)
			end
		end
		local t0 = os.clock()
		while os.clock() - t0 < 5 and sellPlan() > target and not fail do task.wait(0.2) end
		if c then c:Disconnect() end
		local sold = bagCount - sellPlan()
		if sold > 0 then
			sell.total = sell.total + sold
			sell.fails = 0
			sell.status = sold >= #ids and ("Sold " .. sold .. " animals for " .. cash(value))
				or ("Sold " .. sold .. " of " .. #ids .. " animals (rest next time)")
		else
			sell.fails = sell.fails + 1
			sell.status = "Sell failed: " .. (fail or "no answer from the game")
		end
	end)
	if not ok then
		if tostring(err):find("nothing to sell", 1, true) then
			sell.status = "Nothing to sell (your bag pets belong on your plot)"
		else
			sell.fails = sell.fails + 1
			sell.status = "Sell failed: " .. tostring(err)
		end
	end
	if sell.fails >= 2 then
		sell.pauseUntil = os.clock() + 60
		sell.fails = 0
		sell.status = sell.status .. " (paused 60s)"
	end
	sell.busy = false
	sell.last = os.clock()
end

task.spawn(function()
	while running do
		pcall(function()
			if sell.busy then return end
			local bagCount, keep, ids = sellPlan()
			if not sell.on then
				sell.waitSince = nil
				if os.clock() - sell.last > 6 then sell.status = "Off" end
				return
			end
			if bagCount < sell.at or #ids == 0 then
				sell.waitSince = nil
				if os.clock() - sell.last > 6 then sell.status = "Waiting (sells at " .. sell.at .. " animals)" end
				return
			end
			if os.clock() - sell.last < 8 or os.clock() < sell.pauseUntil or shop.shopping or not EggAction then return end
			if keep > 0 and equip.on then
				sell.waitSince = sell.waitSince or os.clock()
				if os.clock() - sell.waitSince < 15 then sell.status = "Waiting for Auto Equip Best first..." return end
			end
			sell.waitSince = nil
			sell.status = "Selling " .. #ids .. " animals..."
			doSell()
		end)
		task.wait(1)
	end
end)

-- Anti-AFK
local antiAfk = { on = true }
table.insert(conns, LocalPlayer.Idled:Connect(function()
	if not antiAfk.on then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end))

-- ═══════════════════════════════════════════════════════════════════════
-- Index Hunt / Mystery Hunt
-- ═══════════════════════════════════════════════════════════════════════
local hunt = {
	startedAt = os.clock(), on = false, mysteryOn = false,
	names = {}, stages = {}, mystery = nil, catches = {}, info = {},
}
state.Hunt = hunt
local AnimalIndex = req(waitFor(Shared, "AnimalIndex", 5))
local huntDirty = true

do
	local function unlocked()
		local t = {}
		for n in string.gmatch(tostring(LocalPlayer:GetAttribute(AnimalIndex.Attribute or "UnlockedAnimals") or ""), "[^,]+") do t[n] = true end
		return t
	end
	local function stageOfZ(z)
		for k, s in pairs(state.Stages or {}) do
			if s.startZ and s.endZ and z >= s.startZ and z <= s.endZ then return k end
		end
	end
	local function mysteryOdds(stage)
		local ok, ch = pcall(Herd.mysteryChance, stage)
		if ok and type(ch) == "number" and ch > 0 then return math.floor(1 / ch + 0.5) end
	end
	hunt.odds = mysteryOdds
	local function stageInReach(stage)
		local s = state.Stages and state.Stages[stage]
		local z = s and (s.reachZ or (s.startZ and s.startZ + 1))
		return z and inRange(z)
	end

	local function ensureData()
		if state.CreatureList and state.Stages and next(state.Stages) then return true end
		if type(state.AnimalList) ~= "table" then return false, "game animal list missing" end
		local folder = workspace:FindFirstChild("Stages")
		if not folder then return false, "stages not loaded yet" end
		local byName, stages = {}, {}
		for _, s in ipairs(folder:GetChildren()) do
			local n = tonumber(string.match(s.Name, "^Stage(%d+)$") or "")
			local sName = s:GetAttribute("StageName")
			if n and sName then
				byName[sName] = n
				stages[n] = { name = tostring(sName), startZ = tonumber(s:GetAttribute("StartZ")), endZ = tonumber(s:GetAttribute("EndZ")), animals = {} }
				stages[n].reachZ = firstLaneZ(s, stages[n].startZ, stages[n].endZ)
			end
		end
		local list = {}
		for _, a in pairs(state.AnimalList) do
			if type(a) == "table" and type(a.name) == "string" and byName[a.stage] then
				list[#list + 1] = { name = a.name, stage = byName[a.stage], tier = tostring(a.tier or tierOf(a.name)) }
			end
		end
		if #list == 0 then return false, "no animals matched the stages" end
		if not (state.Stages and next(state.Stages)) then state.Stages = stages end
		state.CreatureList = list
		return true
	end

	local function refresh()
		local ok, err = ensureData()
		if not ok then hunt.err = err return false end
		local have = unlocked()
		local names, mysteries, stageBest = {}, {}, {}
		local total, got, missIn, missOut, nextStage = 0, 0, 0, 0, nil
		for _, a in ipairs(state.CreatureList) do
			total = total + 1
			if have[a.name] then
				got = got + 1
			elseif stageInReach(a.stage) then
				missIn = missIn + 1
				if a.tier == (AnimalIndex.MysteryTier or "Mystery") then
					mysteries[#mysteries + 1] = a
				else
					names[a.name] = a.tier
					stageBest[a.stage] = math.max(stageBest[a.stage] or 0, tierRank(a.tier))
				end
			else
				missOut = missOut + 1
				local s = state.Stages[a.stage]
				if s and s.startZ and (not nextStage or s.startZ < state.Stages[nextStage].startZ) then nextStage = a.stage end
			end
		end
		table.sort(mysteries, function(a, b) return (mysteryOdds(a.stage) or 1e9) < (mysteryOdds(b.stage) or 1e9) end)
		local order = {}
		for k, r in pairs(stageBest) do order[#order + 1] = { idx = k, r = r } end
		table.sort(order, function(a, b) return a.r > b.r end)
		local want = {}
		if hunt.on then for _, s in ipairs(order) do want[#want + 1] = s.idx end end
		if hunt.mysteryOn and mysteries[1] and not table.find(want, mysteries[1].stage) then want[#want + 1] = mysteries[1].stage end
		local normIn = 0
		for _ in pairs(names) do normIn = normIn + 1 end
		hunt.names, hunt.mystery, hunt.stages = names, mysteries[1], want
		hunt.info = { total = total, got = got, missIn = missIn, missOut = missOut, nextStage = nextStage, mysLeft = #mysteries, normIn = normIn }
		hunt.ready = true
		return true
	end

	function hunt.pick(view, now)
		local best, bestR, bestZ
		for _, m in ipairs(hunt.on and view:GetChildren() or {}) do
			local id = m:IsA("Model") and m:GetAttribute("HerdId")
			local tier = id and hunt.names[m.Name]
			if tier and not (blocked[id] and blocked[id] > now) then
				local z = m:GetPivot().Position.Z
				if inRange(z) then
					local r = tierRank(tier)
					if not best or r > bestR or (r == bestR and z > bestZ) then best, bestR, bestZ = m, r, z end
				end
			end
		end
		if best then return best end
		local mys = hunt.mysteryOn and hunt.mystery
		local s = mys and state.Stages and state.Stages[mys.stage]
		if not (s and s.startZ and s.endZ) then return nil end
		for _, m in ipairs(view:GetChildren()) do
			local id = m:IsA("Model") and m:GetAttribute("HerdId")
			if id and not (blocked[id] and blocked[id] > now) and isAnimal(m.Name) then
				local z = m:GetPivot().Position.Z
				if z >= s.startZ and z <= s.endZ and inRange(z) then
					local r = tierRank(tierOf(m.Name))
					if not best or r > bestR or (r == bestR and z > bestZ) then best, bestR, bestZ = m, r, z end
				end
			end
		end
		return best
	end

	function hunt.onCatch(name, pos)
		hunt.names[name] = nil
		local st = typeof(pos) == "Vector3" and stageOfZ(pos.Z)
		if st then hunt.catches[st] = (hunt.catches[st] or 0) + 1 end
	end

	table.insert(conns, LocalPlayer:GetAttributeChangedSignal(AnimalIndex.Attribute or "UnlockedAnimals"):Connect(function() huntDirty = true end))

	task.spawn(function()
		local last = 0
		while running do
			if huntDirty or os.clock() - last > 2 then
				local ok, r = pcall(refresh)
				if ok and r then huntDirty = false hunt.err = nil
				elseif not ok then hunt.err = tostring(r) end
				last = os.clock()
			end
			task.wait(0.5)
		end
	end)
end

local function stageName(i)
	return tostring(state.Stages and state.Stages[i] and state.Stages[i].name or "?")
end
local function num(v)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return "?" end
	return tostring(math.floor(v))
end

-- ═══════════════════════════════════════════════════════════════════════
-- ESP
-- ═══════════════════════════════════════════════════════════════════════
local espFolder = Instance.new("Folder")
espFolder.Name = "ZentynalSnipeESP"
do
	local parent
	if gethui then local ok, h = pcall(gethui) if ok then parent = h end end
	if not parent then
		if not pcall(function() espFolder.Parent = CoreGui end) then parent = LocalPlayer:WaitForChild("PlayerGui") end
	end
	if parent then espFolder.Parent = parent end
end

do
	local esp = {}
	local function newLabel(props, parent)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBold
		for k, v in pairs(props) do l[k] = v end
		local s = Instance.new("UIStroke")
		s.Thickness = 1.5
		s.Transparency = 0.2
		s.Parent = l
		l.Parent = parent
		return l
	end
	local function make(m)
		local part = m:FindFirstChild("Hitbox") or m:FindFirstChild("Body") or m:FindFirstChild("Root") or m:FindFirstChildWhichIsA("BasePart")
		if not part then return end
		local bb = Instance.new("BillboardGui")
		bb.Adornee = part
		bb.AlwaysOnTop = true
		bb.Size = UDim2.fromOffset(180, 40)
		bb.StudsOffset = Vector3.new(0, 4, 0)
		bb.LightInfluence = 0
		bb.MaxDistance = 5000
		bb.Parent = espFolder
		local hl = Instance.new("Highlight")
		hl.Adornee = m
		hl.FillTransparency = 0.75
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Enabled = false
		hl.Parent = espFolder
		local e = {
			bb = bb, hl = hl,
			name = newLabel({ Size = UDim2.new(1, 0, 0, 18), TextSize = 14, TextColor3 = Color3.new(1, 1, 1) }, bb),
			tag = newLabel({ Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 16), TextSize = 12 }, bb),
		}
		esp[m] = e
		return e
	end
	local function remove(m)
		local e = esp[m]
		if e then
			pcall(function() e.bb:Destroy() e.hl:Destroy() end)
			esp[m] = nil
		end
	end
	local function update()
		local view = workspace:FindFirstChild("HerdView")
		local shown, keep = {}, {}
		if state.ESP and view then
			for _, m in ipairs(view:GetChildren()) do
				if m:IsA("Model") and m:GetAttribute("HerdId") and isAnimal(m.Name) then
					local tier = tierOf(m.Name)
					local ok = inRange(m:GetPivot().Position.Z)
					if (not state.ESPInRange or ok) and (not state.ESPFilter or passesFilter(m.Name, tier)) then
						local e = esp[m] or make(m)
						if e then
							keep[m] = true
							local col = tierColor(tier)
							local isTarget = m == currentTarget
							e.bb.Enabled = true
							e.name.Text = (isTarget and "[TARGET] " or "") .. m.Name
							e.name.TextColor3 = isTarget and Color3.fromRGB(255, 80, 80) or Color3.new(1, 1, 1)
							local parts = {}
							if state.ESPTag then parts[#parts + 1] = "[" .. string.upper(tier) .. "]" end
							if not ok then parts[#parts + 1] = "OUT" end
							e.tag.Text = table.concat(parts, "  ")
							e.tag.TextColor3 = ok and col or Color3.fromRGB(130, 130, 140)
							e.hl.FillColor = col
							e.hl.OutlineColor = col
							shown[#shown + 1] = { e = e, r = tierRank(tier) + (isTarget and 100 or 0) }
						end
					end
				end
			end
		end
		table.sort(shown, function(a, b) return a.r > b.r end)
		for i, s in ipairs(shown) do s.e.hl.Enabled = state.ESPHighlight and i <= 28 end
		for m in pairs(esp) do if not keep[m] or not m.Parent then remove(m) end end
	end
	task.spawn(function()
		local warned = false
		while running do
			local ok, err = pcall(update)
			if not ok and not warned then warned = true warn("[Zentynal] esp: " .. tostring(err)) end
			task.wait(0.15)
		end
	end)
end

-- ═══════════════════════════════════════════════════════════════════════
-- Stop / cleanup
-- ═══════════════════════════════════════════════════════════════════════
local function stop()
	if not running then return end
	if state.AutoSnipe then pcall(stepOffLine) end
	pcall(function() getgenv().SNIPE_WATCH.provider = nil end)
	training = false
	for k in pairs(wanted) do wanted[k] = false end
	rot.token = rot.token + 1
	rot.active = nil
	if isTraining() and AfkLeave then pcall(AfkLeave.FireServer, AfkLeave) end
	for _, u in pairs(upg) do u.on = false end
	equip.on = false
	sell.on = false
	running = false
	state.AutoSnipe = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() espFolder:Destroy() end)
end
genv.__SFAHubStop = stop

-- ═══════════════════════════════════════════════════════════════════════
-- Zentynal UI
-- ═══════════════════════════════════════════════════════════════════════
local Window = Hub.Create({ Game = "Snipe for Animals" })

do
	local origDestroy = Window.Destroy
	if type(origDestroy) == "function" then
		Window.Destroy = function(self, ...)
			pcall(stop)
			return origDestroy(self, ...)
		end
	end
end

Window:AddGroup("Snipe for Animals")
local tFarm = Window:AddTab("Farm", "Farm")
local tFilters = Window:AddTab("Filters", "Filters")
local tIndex = Window:AddTab("Index", "Index")
local tESP = Window:AddTab("ESP", "ESP")
local tUpg = Window:AddTab("Upgrades", "Upgrades")

local TimeOptions = { "5 min", "10 min", "15 min" }
local TimeSecs = { ["5 min"] = 300, ["10 min"] = 600, ["15 min"] = 900 }

-- Farm: left
local sSnipe = tFarm:Section("Auto Snipe", "Left")
sSnipe:Toggle({ Text = "Auto Snipe Animals", Default = false, Description = "Shoots the best target in range, then the next",
	Callback = function(v) setWanted("Snipe", v) end })
sSnipe:Dropdown({ Text = "Snipe Time (rotation only)", Options = TimeOptions, Default = "5 min",
	Callback = function(v) setTime("Snipe", TimeSecs[v] or 300) end })
sSnipe:Segment({ Text = "Target Priority", Options = { "Rarity", "Distance" }, Default = "Rarity",
	Callback = function(v) state.Priority = v end })
sSnipe:Toggle({ Text = "Hide Scope Window", Default = true, Description = "Stay on the line with your normal camera",
	Callback = function(v)
		state.HideScope = v
		if not v and state.AutoSnipe and not shop.shopping then task.spawn(stepOffLine) end
	end })
sSnipe:Toggle({ Text = "Shot Tracer", Default = true, Description = "Show the bullet effect for every auto shot",
	Callback = function(v) state.ShotVisual = v end })

local sTrain = tFarm:Section("Auto Train", "Left")
sTrain:Toggle({ Text = "Auto Train", Default = false, Description = "Trains at your AFK station to grow your range",
	Callback = function(v) setWanted("Train", v) end })
sTrain:Dropdown({ Text = "Train Time (rotation only)", Options = TimeOptions, Default = "5 min",
	Callback = function(v) setTime("Train", TimeSecs[v] or 300) end })
sTrain:Toggle({ Text = "Auto Click 2x Bubbles", Default = true, Description = "Taps every x2 boost bubble while you train",
	Callback = function(v) state.AutoBubbles = v end })

-- Farm: right
local sLive = tFarm:Section("Live Info", "Right")
local lRange = sLive:Label("Max Range: ...")
local lTarget = sLive:Label("Target: ...")
local lShots = sLive:Label("Shots: 0  |  Catches: 0")
local lMode = sLive:Label("Mode: Off")
local lRun = sLive:Label("Running: None")
local lLeft = sLive:Label("Time left: --:--")
local lNext = sLive:Label("Next: none")

local sPets = tFarm:Section("Pets", "Right")
sPets:Toggle({ Text = "Auto Equip Best", Default = false, Description = "Equips a bag pet when it earns more than one on your plot",
	Callback = function(v) equip.on = v end })
local lPlot = sPets:Label("Plot: ...")
local lBag = sPets:Label("Best in bag: ...")
local lEquip = sPets:Label("Status: Off")

local sSell = tFarm:Section("Auto Sell", "Right")
sSell:Toggle({ Text = "Auto Sell", Default = false, Description = "Sells your bag at the amount below (keeps pets better than your plot)",
	Callback = function(v) sell.on = v end })
sSell:Segment({ Text = "Sell when bag has", Options = { "25", "50", "100" }, Default = "50",
	Callback = function(v) sell.at = tonumber(v) or 50 end })
local lSellBag = sSell:Label("Bag: ...")
local lSell = sSell:Label("Status: Off")

local sOther = tFarm:Section("Other", "Right")
sOther:Toggle({ Text = "Anti-AFK", Default = true, Description = "Stops Roblox from kicking you after 20 min idle",
	Callback = function(v) antiAfk.on = v end })

-- Filters
local sRarity = tFilters:Section("Rarity Filter", "Left")
sRarity:Label("Pick rarities to snipe. None selected = all animals.")
local rarityDrop = sRarity:Dropdown({ Text = "Rarities", Options = Tiers, Multi = true, Default = {},
	Callback = function(list)
		state.Rarities = {}
		for _, t in ipairs(list or {}) do state.Rarities[t] = true end
	end })
sRarity:Button({ Text = "Select All", Callback = function() rarityDrop:Set(Tiers) end })
sRarity:Button({ Text = "Clear", Callback = function() rarityDrop:Set({}) end })

local sNames = tFilters:Section("Animal Name Filter", "Right")
sNames:Label("Picked animals are always hunted, rarest first.")
local lNames = sNames:Label("Loading animals...")
local namesDrop = sNames:Dropdown({ Text = "Animals", Options = {}, Multi = true, Default = {},
	Callback = function(list)
		state.Names = {}
		for _, n in ipairs(list or {}) do state.Names[n] = true end
		lNames:Set(#(list or {}) .. " selected")
	end })
sNames:Button({ Text = "Clear Names", Callback = function() namesDrop:Set({}) end })

local namesLoaded = false
task.spawn(function()
	local ok, err = pcall(function()
		local data = Shared and Shared:FindFirstChild("Creatures") and Shared.Creatures:FindFirstChild("Data")
		local list = {}
		for i, m in ipairs(data and data:GetChildren() or {}) do
			if m:IsA("ModuleScript") and isAnimal(m.Name) then table.insert(list, { name = m.Name, tier = tierOf(m.Name) }) end
			if i % 40 == 0 then task.wait() end
		end
		table.sort(list, function(a, b)
			local ra, rb = tierRank(a.tier), tierRank(b.tier)
			if ra ~= rb then return ra > rb end
			return a.name < b.name
		end)
		local opts = {}
		for i, a in ipairs(list) do opts[i] = a.name end
		namesDrop:SetOptions(opts)
		lNames:Set(#opts > 0 and ("0 selected  |  " .. #opts .. " animals") or "No animals found (game update?)")
	end)
	if not ok then
		lNames:Set("Animal list failed to load")
		table.insert(loadErrors, "Animal list: " .. tostring(err))
	end
	namesLoaded = true
end)

-- Index
local sIdx = tIndex:Section("Your Index", "Left")
local lIdx1 = sIdx:Label("Index: loading animal data...")
local lIdx2 = sIdx:Label("")
local lIdx3 = sIdx:Label("")
local lIdx4 = sIdx:Label("")

local sHunt = tIndex:Section("Index Hunt", "Left")
sHunt:Toggle({ Text = "Index Hunt", Default = false, Description = "Hunts missing normal animals, rarest first (needs Auto Snipe)",
	Callback = function(v) hunt.on = v huntDirty = true end })
local lHunt1 = sHunt:Label("")
local lHunt2 = sHunt:Label("")

local sMys = tIndex:Section("Mystery Hunt", "Right")
sMys:Toggle({ Text = "Mystery Hunt", Default = false, Description = "Catches on a stage until its Mystery animal drops (needs Auto Snipe)",
	Callback = function(v) hunt.mysteryOn = v huntDirty = true end })
local lMys1 = sMys:Label("")
local lMys2 = sMys:Label("")
local lMys3 = sMys:Label("")

-- ESP
local sEsp = tESP:Section("Animal ESP", "Left")
sEsp:Toggle({ Text = "Animal ESP", Default = false, Description = "Show animals through walls", Callback = function(v) state.ESP = v end })
sEsp:Toggle({ Text = "Only In Range", Default = true, Description = "Hide animals past your max range", Callback = function(v) state.ESPInRange = v end })
sEsp:Toggle({ Text = "Rarity Tag", Default = true, Description = "Coloured [RARITY] tag above each animal", Callback = function(v) state.ESPTag = v end })
sEsp:Toggle({ Text = "Highlight Glow", Default = true, Description = "Outline animals in their rarity colour", Callback = function(v) state.ESPHighlight = v end })
sEsp:Toggle({ Text = "Use Filters", Default = false, Description = "Only show animals matching your filters", Callback = function(v) state.ESPFilter = v end })

-- Upgrades
local sFarmU = tUpg:Section("Farm Upgrade", "Left")
sFarmU:Toggle({ Text = "Auto Farm Upgrade", Default = false, Description = "Buys the next farm upgrade when you can afford it",
	Callback = function(v) upg.Farm.on = v end })
local lFarmU = sFarmU:Label("...")

local sAfkU = tUpg:Section("AFK Station Upgrade", "Left")
sAfkU:Toggle({ Text = "Auto AFK Upgrade", Default = false, Description = "Buys the next AFK station upgrade when you can afford it",
	Callback = function(v) upg.Afk.on = v end })
local lAfkU = sAfkU:Label("...")

local sGunU = tUpg:Section("Gun", "Right")
sGunU:Toggle({ Text = "Auto Upgrade Gun", Default = false, Description = "Buys the next gun in order when you can afford it",
	Callback = function(v) upg.Gun.on = v end })
local lGunU = sGunU:Label("...")

local tSet = Hub.AddSettings(Window)
local sStatus = tSet:Section("Snipe for Animals", "Right")
sStatus:Label("Version 1.9.4  |  Work in progress, report bugs in the Discord.")
local lLoad = sStatus:Label("Status: loading...")

-- Live updates
local function upgText(title, lvl, price, u)
	local m = money()
	return string.format("%s: Level %s%s\nCash: %s\nNext cost: %s\nStill needed: %s\nStatus: %s",
		title, tostring(lvl), price and (" -> " .. tostring(lvl + 1)) or " (max)",
		cash(m), price and cash(price) or "-", price and cash(math.max(0, price - m)) or "-", u.status)
end

task.spawn(function()
	while running do
		pcall(function()
			lRange:Set("Max Range: " .. num(reach.edge) .. " studs  |  " .. tostring(reach.stage))
			lTarget:Set("Target: " .. (currentTarget and currentTarget.Parent and (currentTarget.Name .. " [" .. tierOf(currentTarget.Name) .. "]") or "-"))
			lShots:Set("Shots: " .. stats.shots .. "  |  Catches: " .. stats.catches .. "  |  Last: " .. stats.last)
			local a, b, c, d = rotationText()
			lMode:Set(a) lRun:Set(b) lLeft:Set(c) lNext:Set(d)
		end)
		pcall(function()
			local n, max, weakest, bestBag = plotInfo()
			lPlot:Set("Plot: " .. n .. "/" .. max .. "  |  weakest " .. (weakest and (cash(weakest) .. "/s") or "-"))
			lBag:Set("Best in bag: " .. (bestBag and (cash(bestBag) .. "/s") or "none"))
			lEquip:Set("Status: " .. equip.status)
		end)
		pcall(function()
			local bagCount, keep = sellPlan()
			lSellBag:Set("Bag: " .. bagCount .. " animals  |  sells at " .. sell.at .. (keep > 0 and ("  |  keeping " .. keep) or ""))
			lSell:Set("Status: " .. sell.status .. (sell.total > 0 and ("  (" .. sell.total .. " sold)") or ""))
		end)
		pcall(function()
			local lvl, price = farmInfo()
			lFarmU:Set(upgText("Farm", lvl, price, upg.Farm))
		end)
		pcall(function()
			local lvl, price = afkInfo()
			lAfkU:Set(upgText("AFK Station", lvl, price, upg.Afk))
		end)
		pcall(function()
			local cur, nxt, price = gunInfo()
			local m = money()
			lGunU:Set(string.format("Current gun: %s\nNext gun: %s\nNext price: %s\nCash: %s\nStill needed: %s\nStatus: %s",
				cur and (tostring(gunId(cur)) .. "  " .. gunName(cur)) or "-",
				nxt and (tostring(gunId(nxt)) .. "  " .. gunName(nxt)) or "none (all owned)",
				price and cash(price) or "-", cash(m), price and cash(math.max(0, price - m)) or "-", upg.Gun.status))
		end)
		pcall(function()
			local info = hunt.info
			if not info.total then
				lIdx1:Set(os.clock() - hunt.startedAt > 10 and ("Index error: " .. tostring(hunt.err or "unknown")) or "Index: loading animal data...")
				return
			end
			lIdx1:Set("Index: " .. info.got .. "/" .. info.total .. " caught")
			lIdx2:Set(info.normIn == 0 and "Normal animals in reach: all caught" or ("Normal animals in reach: " .. info.normIn .. " missing"))
			lIdx3:Set(info.mysLeft == 0 and "Mystery animals in reach: all caught" or ("Mystery animals in reach: " .. info.mysLeft .. " missing (random drops)"))
			local ns = info.nextStage and state.Stages[info.nextStage]
			lIdx4:Set(ns and ("Next stage: " .. ns.name .. " at " .. num(ns.reachZ or ns.startZ) .. " studs (you: " .. num(reach.edge) .. ")") or "Next stage: none (all stages in reach)")

			local missing = {}
			for n, t in pairs(hunt.names) do missing[#missing + 1] = { n = n, r = tierRank(t), t = t } end
			table.sort(missing, function(x, y) return x.r > y.r end)
			if #missing == 0 then
				lHunt1:Set("Every animal within reach is already in your Index")
				lHunt2:Set(hunt.on and "Index Hunt paused, starts again when your reach grows" or "New ones get added when your reach grows")
			else
				lHunt1:Set("Missing: " .. missing[1].n .. " (" .. string.upper(missing[1].t) .. ")" .. (#missing > 1 and ("  +" .. (#missing - 1) .. " more") or ""))
				lHunt2:Set(not hunt.on and "Status: Off" or not state.AutoSnipe and "Status: turn on Auto Snipe Animals to start" or ("Status: hunting " .. missing[1].n .. ", rarest first"))
			end

			local mys = hunt.mystery
			if not mys then
				lMys1:Set("All Mystery animals in your reach caught")
				lMys2:Set("")
				lMys3:Set("")
			else
				lMys1:Set("Next: " .. mys.name .. " on " .. stageName(mys.stage) .. "  |  1 in " .. tostring(hunt.odds(mys.stage) or "?") .. " per catch")
				lMys2:Set("Catches on " .. stageName(mys.stage) .. ": " .. tostring(hunt.catches[mys.stage] or 0) .. "  |  " .. info.mysLeft .. " left (easiest first)")
				lMys3:Set(not hunt.mysteryOn and "Status: Off" or not state.AutoSnipe and "Status: turn on Auto Snipe Animals to start"
					or (#missing > 0 and hunt.on) and "Status: waiting, Index Hunt goes first" or ("Status: catching animals on " .. stageName(mys.stage)))
			end
		end)
		task.wait(0.5)
	end
end)

task.spawn(function()
	local t0 = os.clock()
	while not namesLoaded and os.clock() - t0 < 20 do task.wait(0.2) end
	local extra = state.AnimalList and ("  |  animal data OK (" .. tostring(#state.AnimalList) .. ")") or "  |  animal data: backup method"
	if state.LoadError then extra = extra .. "\nStage list error: " .. state.LoadError end
	if #loadErrors == 0 and namesLoaded then
		lLoad:Set("Status: everything loaded" .. extra)
	else
		lLoad:Set("Status: some parts failed to load:\n" .. (#loadErrors > 0 and table.concat(loadErrors, "\n") or "Animal list is still loading..."))
	end
end)

Window:Notify({ Title = "Snipe for Animals", Content = "Loaded. Turn on Auto Snipe in the Farm tab.", Duration = 5 })
