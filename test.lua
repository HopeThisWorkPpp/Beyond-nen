-- Burn Every Pixel v1.0.0 (Zentynal Hub)

local PlaceId = 80334177393114

if game.PlaceId ~= PlaceId then
	if type(getgenv) == "function" then
		local env = getgenv()
		if type(env.__BEPHubStop) == "function" then
			pcall(env.__BEPHubStop)
			env.__BEPHubStop = nil
		end
	end
	return
end

local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local G_ENV = (getgenv and getgenv()) or _G
local Hub = G_ENV.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()

if type(G_ENV.__BEPHubStop) == "function" then pcall(G_ENV.__BEPHubStop) end
if G_ENV.BEP_CLEANUP then pcall(G_ENV.BEP_CLEANUP) end

local cleanups, dead = {}, false
local function onCleanup(f) cleanups[#cleanups + 1] = f end
G_ENV.BEP_CLEANUP = function()
	dead = true
	for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
	table.clear(cleanups)
end
G_ENV.__BEPHubStop = G_ENV.BEP_CLEANUP

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local floor, sqrt, atan2, abs, max = math.floor, math.sqrt, math.atan2, math.abs, math.max

local REMOTES = {
	buyUpgrade = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function(id, lvl) return "upgrade", id end },
	openCrate = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function(id) return "crate", id end },
	rebirth = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function() return "rebirth" end },
	rebirthUpgrade = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function(id) return "rebirthUpgrade", id end },
	dailyGift = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function() return "daily" end },
	spin = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function() return "spin" end },
	figureBook = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function(r) return "book", r end },
	likeReward = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function(i) return "like", i end },
	communityGift = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function() return "community" end },
	questClaim = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function(q) return "quest", q end },
	redeemCode = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function(c) return "code", c end },
	enterWorld = { path = "ReplicatedStorage.Overburn.Remotes.Call", kind = "InvokeServer", build = function(w) return "world", w end },
}

local Overburn = RS:WaitForChild("Overburn", 15)
if not Overburn then return end
local Config = require(Overburn:WaitForChild("Config"))
local World = require(Overburn:WaitForChild("World"))

local function engineShape(t)
	return type(t) == "table" and rawget(t, "setTouchFire") and rawget(t, "_tenv") and rawget(t, "cast") and rawget(t, "info")
end
local function findEngine()
	if getloadedmodules then
		for _, m in ipairs(getloadedmodules()) do
			if m.Name == "Engine" then
				local ok, r = pcall(require, m)
				if ok and engineShape(r) then return r end
			end
		end
	end
	if getgc then
		for _, t in ipairs(getgc(true)) do
			if engineShape(t) then return t end
		end
	end
end
local Engine
for _ = 1, 40 do
	Engine = findEngine()
	if Engine then break end
	task.wait(0.5)
end
if not Engine then return end

local CELL, GRID, CHUNK, CPR = World.CELL, World.G, World.CHUNK, World.CPR
local cellAtRaw = Engine._tenv.cellAt
local function cellAt(x, y)
	if x < 0 or y < 0 or x >= GRID or y >= GRID then return 0 end
	return cellAtRaw(x, y)
end

local function allTrue(list, idf)
	local t = {}
	for _, v in ipairs(list) do t[idf(v)] = true end
	return t
end

local ABILITY_IDS = {}
for _, e in ipairs(Config.AbilityKeys) do ABILITY_IDS[#ABILITY_IDS + 1] = e[1] end

local CFG = {
	autoBurn = false, autoMove = false, infiniteFuel = false,
	targetMode = "All Pixels", fallbackAll = true,
	prioritizeBoss = true, dodgeBoss = true, protectCoins = true,
	autoAbilities = false, abilities = allTrue(ABILITY_IDS, function(v) return v end), noCooldown = false,
	abilityRange = 260, scanRadius = 120, specialChunkRadius = 5, standFactor = 0.6,
	specialKinds = { silver = true, gold = true, rainbow = true, platinum = true, diamond = true },
	autoUpgrade = false, upgradeSel = allTrue(Config.Upgrades, function(v) return v.id end),
	prioritizeGreed = true, coinReserve = 0,
	autoRebirth = false, autoRebirthUps = false, rbSel = allTrue(Config.RebirthUps, function(v) return v.id end),
	autoDaily = false, autoSpin = false, autoBook = false, autoLikes = false, autoCommunity = false, autoQuests = false,
	autoCodes = false, codesText = "",
	autoChests = false, chestSel = allTrue(Config.CrateOrder, function(v) return v end),
	autoNextWorld = false,
	webhookUrl = "", hookBoss = true, hookFigure = true, hookWorld = true, hookRebirth = true,
	worldOverride = nil, -- nil = auto detect (was hardcoded to 1, which forced World 1 everywhere)
}

local status = {}
local function setStatus(k, v) status[k] = v end

local function pathOf(inst)
	local parts, cur = {}, inst
	while cur and cur ~= game do
		table.insert(parts, 1, cur.Name)
		cur = cur.Parent
	end
	return table.concat(parts, ".")
end

local function ser(v, d)
	d = d or 0
	local t = typeof(v)
	if t == "string" then return ("%q"):format(v:sub(1, 80))
	elseif t == "number" or t == "boolean" or t == "nil" then return tostring(v)
	elseif t == "Instance" then return "Instance(" .. pathOf(v) .. ")"
	elseif t == "buffer" then return "buffer(" .. buffer.len(v) .. ")"
	elseif t == "table" then
		if d >= 3 then return "{...}" end
		local out, n = {}, 0
		for k, x in pairs(v) do
			n += 1
			if n > 14 then out[#out + 1] = "..." break end
			out[#out + 1] = "[" .. ser(k, d + 1) .. "]=" .. ser(x, d + 1)
		end
		return "{" .. table.concat(out, ", ") .. "}"
	end
	return t .. ":" .. tostring(v)
end

local function resolvePath(p)
	local cur = game
	for part in tostring(p):gmatch("[^%.]+") do
		cur = cur and cur:FindFirstChild(part)
		if not cur then return nil end
	end
	return cur
end

local function callRemote(key, ...)
	local def = REMOTES[key]
	if not (def and def.path and def.kind and def.build) then return false, ("remote '%s' not set"):format(key) end
	local inst = resolvePath(def.path)
	if not inst then return false, "path not found: " .. def.path end
	local args = table.pack(def.build(...))
	local ok, res = pcall(function()
		if def.kind == "InvokeServer" then return inst:InvokeServer(table.unpack(args, 1, args.n)) end
		inst:FireServer(table.unpack(args, 1, args.n))
		return true
	end)
	return ok, res
end

local reqFn = (syn and syn.request) or http_request or request
local function sendWebhook(title, desc, color)
	if CFG.webhookUrl == "" then return false, "no webhook url" end
	if not reqFn then return false, "no request function in this executor" end
	local okE, body = pcall(HttpService.JSONEncode, HttpService, {
		username = "Zentynal Hub",
		embeds = {{ title = title, description = desc, color = color or 0xFF8C00 }},
	})
	if not okE then return false, "json encode failed" end
	local ok, res = pcall(reqFn, { Url = CFG.webhookUrl, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
	if not ok then return false, tostring(res) end
	return (res.StatusCode or 0) < 300, "HTTP " .. tostring(res.StatusCode)
end
local function hook(title, desc, color) task.spawn(sendWebhook, title, desc, color) end

local jobs = {}
local function enqueue(fn) jobs[#jobs + 1] = fn end
task.spawn(function()
	while not dead do
		local j = table.remove(jobs, 1)
		if j then pcall(j) task.wait(0.3) else task.wait(0.2) end
	end
end)

local lastT = {}
local function due(k, iv)
	local t = os.clock()
	if not lastT[k] or t - lastT[k] >= iv then lastT[k] = t return true end
	return false
end

local statsTbl
local function findStats()
	if not (debug and debug.getupvalues) then return nil end
	local ok, ups = pcall(debug.getupvalues, Engine.setStats)
	if not ok or type(ups) ~= "table" then return nil end
	for _, v in pairs(ups) do
		if type(v) == "table" and type(rawget(v, "fuelUse")) == "number" and type(rawget(v, "abilities")) == "table" then return v end
	end
end

local origFuel = setmetatable({}, { __mode = "k" })
local origCd = setmetatable({}, { __mode = "k" })
local function patchStats(s)
	if type(s) ~= "table" then return end
	if type(s.fuelUse) == "number" then
		if CFG.infiniteFuel then
			if origFuel[s] == nil then origFuel[s] = s.fuelUse end
			s.fuelUse = 0
		elseif origFuel[s] ~= nil then
			s.fuelUse = origFuel[s]
			origFuel[s] = nil
		end
	end
	if type(s.abilities) == "table" then
		for _, a in pairs(s.abilities) do
			if type(a) == "table" and type(a.cooldown) == "number" then
				if CFG.noCooldown then
					if origCd[a] == nil then origCd[a] = a.cooldown end
					a.cooldown = 0
				elseif origCd[a] ~= nil then
					a.cooldown = origCd[a]
					origCd[a] = nil
				end
			end
		end
	end
end

local origCompute = Config.computeStats
local okWrap = pcall(function()
	Config.computeStats = function(...)
		local s = origCompute(...)
		patchStats(s)
		return s
	end
end)
if okWrap then onCleanup(function() Config.computeStats = origCompute end) end

local origSetStats = Engine.setStats
Engine.setStats = function(s, ...)
	statsTbl = s
	patchStats(s)
	return origSetStats(s, ...)
end
onCleanup(function() Engine.setStats = origSetStats end)
statsTbl = findStats()

local curWorld
local slot
local figHits, figDone, specCache = {}, {}, {}
local function resetWorldState()
	table.clear(figHits) table.clear(figDone) table.clear(specCache)
end

local origEnter = Engine.enter
Engine.enter = function(a, ...)
	if type(a) == "table" and type(a.world) == "number" then curWorld = a.world resetWorldState() end
	return origEnter(a, ...)
end
local origFigReset = Engine._fig.reset
Engine._fig.reset = function(...) resetWorldState() return origFigReset(...) end
local origTouch = Engine._fig.touch
Engine._fig.touch = function(x, y, flag)
	if flag and curWorld then
		local ok, id, inst = pcall(World.figure, curWorld, x, y)
		if ok and id and id > 0 then
			figHits[inst] = (figHits[inst] or 0) + 1
			local def = World.FIGURES[id]
			if def and figHits[inst] >= def.count * 0.25 then figDone[inst] = true end
		end
	end
	return origTouch(x, y, flag)
end
onCleanup(function()
	Engine.enter = origEnter
	Engine._fig.reset = origFigReset
	Engine._fig.touch = origTouch
end)

local lastDetect = -1e9
local function detectWorld(info)
	local gx, gy = floor(info.x / CELL), floor(info.y / CELL)
	local cx, cy = gx // CHUNK, gy // CHUNK
	local best, bestScore, second = nil, 0, 0
	for id in pairs(World.ById) do
		local ok, buf = pcall(World.generateChunk, id, cx, cy)
		if ok then
			local match, n = 0, 0
			for ly = 0, CHUNK - 1, 3 do
				for lx = 0, CHUNK - 1, 3 do
					n += 1
					local a = (buf and buffer.readu8(buf, ly * CHUNK + lx) ~= 0) or false
					local b = cellAt(cx * CHUNK + lx, cy * CHUNK + ly) ~= 0
					if a == b then match += 1 end
				end
			end
			local score = match / n
			if score > bestScore then second = bestScore best, bestScore = id, score
			elseif score > second then second = score end
		end
	end
	if best and bestScore >= 0.9 and bestScore - second >= 0.02 then return best end
	return nil
end
local function getWorld(info)
	if CFG.worldOverride then return CFG.worldOverride end
	if curWorld then return curWorld end
	if slot and type(slot.world) == "number" then
		curWorld = slot.world
		resetWorldState()
		setStatus("world", "from save table: " .. curWorld)
		return curWorld
	end
	if os.clock() - lastDetect > 5 then
		lastDetect = os.clock()
		local w = detectWorld(info)
		if w then curWorld = w resetWorldState() setStatus("world", "detected " .. w)
		else setStatus("world", "ambiguous - pick a world in World Override or re-enter a world") end
	end
	return curWorld
end

local function specialList(w, cx, cy)
	local k = w .. ":" .. cx .. ":" .. cy
	local c = specCache[k]
	if c == nil then
		local ok, l = pcall(World.specialsIn, w, cx, cy)
		c = (ok and type(l) == "table") and l or false
		specCache[k] = c
	end
	return c
end
local function kindAllowed(kind)
	local def = Config.Specials[kind]
	return def and CFG.specialKinds[def.id] == true
end

local function makeScan(kind, w, gx, gy)
	return coroutine.create(function()
		local n, budget = 0, 700
		local pred
		if kind == "Figures" then
			pred = function(x, y)
				if cellAt(x, y) == 0 then return false end
				local id, inst = World.figure(w, x, y)
				return id and id > 0 and not figDone[inst]
			end
		else
			pred = function(x, y) return cellAt(x, y) ~= 0 end
		end
		local function visit(x, y)
			if x < 0 or y < 0 or x >= GRID or y >= GRID then return false end
			n += 1
			if n % budget == 0 then coroutine.yield() end
			return pred(x, y)
		end
		if visit(gx, gy) then return gx, gy end
		for r = 1, CFG.scanRadius do
			for d = -r, r do
				if visit(gx + d, gy - r) then return gx + d, gy - r end
				if visit(gx + d, gy + r) then return gx + d, gy + r end
			end
			for d = -r + 1, r - 1 do
				if visit(gx - r, gy + d) then return gx - r, gy + d end
				if visit(gx + r, gy + d) then return gx + r, gy + d end
			end
		end
		return nil
	end)
end

local function makeSpecialScan(w, gx, gy)
	return coroutine.create(function()
		local pcx, pcy = gx // CHUNK, gy // CHUNK
		for cr = 0, CFG.specialChunkRadius do
			local best, bd
			for dy = -cr, cr do
				for dx = -cr, cr do
					if max(abs(dx), abs(dy)) == cr then
						local cx, cy = pcx + dx, pcy + dy
						if cx >= 0 and cy >= 0 and cx < CPR and cy < CPR then
							local list = specialList(w, cx, cy)
							if list then
								for _, v in ipairs(list) do
									local idx = v // 8
									local x, y = cx * CHUNK + idx % CHUNK, cy * CHUNK + idx // CHUNK
									if kindAllowed(v % 8) and cellAt(x, y) ~= 0 then
										local d = (x - gx) ^ 2 + (y - gy) ^ 2
										if not bd or d < bd then best, bd = { x, y }, d end
									end
								end
							end
							coroutine.yield()
						end
					end
				end
			end
			if best then return best[1], best[2] end
		end
		return nil
	end)
end

local target, scan
local function targetValid(w)
	if cellAt(target.x, target.y) == 0 then return false end
	if target.inst and figDone[target.inst] then return false end
	return true
end

local function stepTarget(info, w)
	-- Protect coins from goblins
	if CFG.protectCoins and Engine._events and Engine._events.gobs then
		for _, gob in pairs(Engine._events.gobs) do
			if gob.x and gob.y then
				target = { x = floor(gob.x / CELL), y = floor(gob.y / CELL), kind = "Goblin" }
				return
			end
		end
	end

	-- Prioritize boss
	if CFG.prioritizeBoss and Engine._events and Engine._events.boss_ then
		local boss = Engine._events.boss_
		target = { x = floor(boss.x / CELL), y = floor(boss.y / CELL), kind = "Boss" }
		return
	end

	-- World chests
	if CFG.targetMode == "World Chests" and Engine._events and Engine._events.chestPop then
		for _, chest in pairs(Engine._events.chestPop) do
			if chest.x and chest.y then
				target = { x = floor(chest.x / CELL), y = floor(chest.y / CELL), kind = "Chest" }
				return
			end
		end
	end

	if target and not targetValid(w) then target = nil end
	if target then return end
	local gx, gy = floor(info.x / CELL), floor(info.y / CELL)
	if not scan then
		local kind = CFG.targetMode
		scan = { kind = kind, co = (kind == "Special Pixels") and makeSpecialScan(w, gx, gy) or makeScan(kind, w, gx, gy) }
	end
	local ok, x, y = coroutine.resume(scan.co)
	if not ok then scan = nil return end
	if coroutine.status(scan.co) == "dead" then
		local kind = scan.kind
		scan = nil
		if x then
			local inst
			if kind == "Figures" then local _, i = World.figure(w, x, y) inst = i end
			target = { x = x, y = y, kind = kind, inst = inst }
		elseif kind ~= "All Pixels" and CFG.fallbackAll then
			scan = { kind = "All Pixels", co = makeScan("All Pixels", w, gx, gy) }
		end
	end
end

local function findSlot()
	if not getgc then return nil end
	local best
	for _, t in ipairs(getgc(true)) do
		if type(t) == "table"
			and type(rawget(t, "coins")) == "number" and type(rawget(t, "upgrades")) == "table"
			and type(rawget(t, "owned")) == "table" and type(rawget(t, "equip")) == "table"
			and type(rawget(t, "rebirths")) == "number" then
			if not best or (rawget(t, "last") or 0) > (rawget(best, "last") or 0) then best = t end
		end
	end
	return best
end

local mypad = { mx = 0, my = 0, aim = nil }
local prevPad, padSet, burnHeld = nil, false, false
local lastPos, lastSampleT, stuckN, strafeUntil, strafeSign = nil, 0, 0, 0, 1

local function releaseAll()
	if burnHeld then pcall(Engine.setTouchFire, false) burnHeld = false end
	if padSet then Engine.touch = prevPad padSet = false end
end
onCleanup(releaseAll)

local function stepMove(info, dt)
	local w = getWorld(info)
	if not w then mypad.mx, mypad.my = 0, 0 return end
	if not padSet then prevPad = Engine.touch padSet = true end
	Engine.touch = mypad
	stepTarget(info, w)
	if not target then
		mypad.mx, mypad.my, mypad.aim = 0, 0, nil
		if not status.target or not status.target:find("gated") then setStatus("target", "searching / none within radius") end
		return
	end
	local tx, ty = (target.x + 0.5) * CELL, (target.y + 0.5) * CELL
	local dx, dy = tx - info.x, ty - info.y
	local dist = sqrt(dx * dx + dy * dy)
	setStatus("target", ("%s @ cell %d,%d dist %.0f"):format(target.kind, target.x, target.y, dist))
	if dist < 0.01 then return end
	mypad.aim = atan2(dy, dx)

	-- Dodge boss
	if target.kind == "Boss" and CFG.dodgeBoss and dist < 150 then
		local ux, uy = -dx / dist, -dy / dist
		mypad.mx, mypad.my = ux, uy
		setStatus("target", ("Dodging Boss! dist %.0f"):format(dist))
		return
	end

	local range = (statsTbl and statsTbl.range) or World.BASE_RANGE
	local ux, uy = dx / dist, dy / dist
	local mx, my = 0, 0
	if dist > range * CFG.standFactor then mx, my = ux, uy end
	local now = os.clock()
	if now - lastSampleT > 0.4 then
		if lastPos and (mx ~= 0 or my ~= 0) and sqrt((info.x - lastPos[1]) ^ 2 + (info.y - lastPos[2]) ^ 2) < 1 then
			stuckN += 1
			if stuckN >= 3 then strafeUntil = now + 0.8 strafeSign = -strafeSign stuckN = 0 end
		else
			stuckN = 0
		end
		lastPos = { info.x, info.y }
		lastSampleT = now
	end
	if now < strafeUntil then
		mx, my = ux * 0.3 - uy * strafeSign * 0.9, uy * 0.3 + ux * strafeSign * 0.9
	end
	local m = sqrt(mx * mx + my * my)
	if m > 1 then mx, my = mx / m, my / m end
	mypad.mx, mypad.my = mx, my
end

local function stepAbilities(info)
	if info.busy and info.busy > 0 then return end
	if CFG.autoMove and target then
		local d = sqrt(((target.x + 0.5) * CELL - info.x) ^ 2 + ((target.y + 0.5) * CELL - info.y) ^ 2)
		if d > CFG.abilityRange then return end
	end
	for _, id in ipairs(ABILITY_IDS) do
		if CFG.abilities[id] then
			local cd = info.cooldowns[id]
			if cd and cd.left <= 0 then
				if Engine.cast(id) then return end
			end
		end
	end
end

local buyTry = {}
local function stepUpgrades()
	if not slot then setStatus("upgrade", "slot not found (needs getgc)") return end
	local coins = slot.coins
	local pick
	local greed = Config.UpgradeById.greed
	if CFG.prioritizeGreed and greed and CFG.upgradeSel.greed ~= false and (Config.canUpgrade(slot, greed)) then
		pick = greed
	else
		local bestCost
		for _, def in ipairs(Config.Upgrades) do
			if CFG.upgradeSel[def.id] and Config.canUpgrade(slot, def) then
				local c = Config.upgradeCost(def, slot.upgrades[def.id] or 0)
				if not bestCost or c < bestCost then pick, bestCost = def, c end
			end
		end
	end
	if not pick then setStatus("upgrade", "nothing selectable") return end
	local lvl = slot.upgrades[pick.id] or 0
	local cost = Config.upgradeCost(pick, lvl)
	if coins - cost < CFG.coinReserve then setStatus("upgrade", ("saving for %s lv%d (%s)"):format(pick.name, lvl + 1, Config.short(cost))) return end
	local tag = buyTry[pick.id]
	if tag and tag.lvl == lvl and os.clock() - tag.t < 8 then return end
	buyTry[pick.id] = { lvl = lvl, t = os.clock() }
	enqueue(function()
		local ok, res = callRemote("buyUpgrade", pick.id, lvl)
		setStatus("upgrade", ok and ("sent " .. pick.id) or tostring(res))
	end)
end

local function stepRebirth()
	if not slot then setStatus("rebirth", "slot not found") return end
	if CFG.autoRebirth and due("rebirth", 10) then
		local cost = Config.rebirthCost(slot.rebirths)
		if slot.coins >= cost then
			enqueue(function()
				local ok, res = callRemote("rebirth")
				setStatus("rebirth", ok and "sent" or tostring(res))
			end)
		end
	end
	if CFG.autoRebirthUps and due("rbup", 5) then
		local points = Config.rbPoints(slot)
		local pick, pl
		for _, def in ipairs(Config.RebirthUps) do
			local l = Config.rbLevel(slot, def.id)
			if CFG.rbSel[def.id] and (not def.max or l < def.max) and points >= Config.rbUpCost(l) then
				if not pl or l < pl then pick, pl = def, l end
			end
		end
		if pick then
			enqueue(function()
				local ok, res = callRemote("rebirthUpgrade", pick.id)
				setStatus("rbup", ok and ("sent " .. pick.id) or tostring(res))
			end)
		end
	end
end

local function pollRemote(key, flag, interval, fn)
	if flag and due("poll_" .. key, interval) then
		enqueue(function()
			local ok, res = fn()
			setStatus(key, ok and "sent" or tostring(res))
		end)
	end
end

local redeemed = {}
local function redeemEntered()
	for code in CFG.codesText:gmatch("[^%s,;]+") do
		if not redeemed[code] then
			redeemed[code] = true
			enqueue(function()
				local ok, res = callRemote("redeemCode", code)
				setStatus("code:" .. code, ok and "sent" or tostring(res))
			end)
		end
	end
end

local function stepRewards()
	pollRemote("dailyGift", CFG.autoDaily, 60, function() return callRemote("dailyGift") end)
	pollRemote("spin", CFG.autoSpin, 60, function() return callRemote("spin") end)
	pollRemote("communityGift", CFG.autoCommunity, 120, function() return callRemote("communityGift") end)
	pollRemote("figureBook", CFG.autoBook, 90, function()
		for _, r in ipairs(Config.BookOrder) do local o, e = callRemote("figureBook", r) if not o then return o, e end task.wait(0.3) end
		return true
	end)
	pollRemote("likeReward", CFG.autoLikes, 90, function()
		for i = 1, #Config.Likes.Goals do local o, e = callRemote("likeReward", i) if not o then return o, e end task.wait(0.3) end
		return true
	end)
	pollRemote("questClaim", CFG.autoQuests, 90, function()
		for _, q in ipairs(Config.Quests.list) do local o, e = callRemote("questClaim", q.id) if not o then return o, e end task.wait(0.3) end
		return true
	end)
	if CFG.autoCodes and due("codes", 20) then redeemEntered() end
	if CFG.autoChests and due("chests", 6) then
		local crates = slot and slot.crates
		if type(crates) ~= "table" then
			setStatus("chests", "slot has no .crates map (field name unverified)")
		else
			for _, id in ipairs(Config.CrateOrder) do
				if CFG.chestSel[id] and (crates[id] or 0) > 0 then
					enqueue(function()
						local ok, res = callRemote("openCrate", id)
						setStatus("chests", ok and ("sent " .. id) or tostring(res))
					end)
					break
				end
			end
		end
	end
end

local bossPrev, worldDoneKey, rebirthPrev = false, nil, nil
local function discoveryWrapper(def)
	if CFG.hookFigure then
		hook("Figure discovered", tostring(type(def) == "table" and (def.name or def.id) or def or "?"), 0x57F287)
	end
end
local ourDiscovery, prevDiscovery
local function ensureHooks()
	if Engine.on.discovery ~= ourDiscovery then
		prevDiscovery = Engine.on.discovery
		ourDiscovery = function(def, ...)
			if prevDiscovery then pcall(prevDiscovery, def, ...) end
			discoveryWrapper(def)
		end
		Engine.on.discovery = ourDiscovery
	end
end
onCleanup(function() if Engine.on.discovery == ourDiscovery then Engine.on.discovery = prevDiscovery end end)

local function stepWatchers(info)
	local b = Engine.bossNow() and true or false
	if bossPrev and not b and CFG.hookBoss then
		hook("Boss gone", "Boss event ended (defeated or timed out; the client cannot tell which).", 0xED4245)
	end
	bossPrev = b
	if info.total and info.total > 0 and info.burned >= info.total then
		local key = tostring(curWorld) .. ":" .. info.total
		if worldDoneKey ~= key then
			worldDoneKey = key
			if CFG.hookWorld then hook("World completed", "World " .. tostring(curWorld) .. " burned to 100%", 0xFEE75C) end
			if CFG.autoNextWorld then
				local nextW = (curWorld or 0) + 1
				if World.ById[nextW] then
					enqueue(function()
						local ok, res = callRemote("enterWorld", nextW)
						setStatus("nextWorld", ok and ("sent " .. nextW) or tostring(res))
					end)
				end
			end
		end
	end
	if slot then
		if rebirthPrev and slot.rebirths > rebirthPrev and CFG.hookRebirth then
			hook("Rebirth completed", "Rebirths: " .. slot.rebirths, 0xEB459E)
		end
		rebirthPrev = slot.rebirths
	end
end

local slowAcc = 0
local applied = { tbl = nil, sig = nil }
local conn = RunService.Heartbeat:Connect(function(dt)
	if dead then return end
	if Engine.mode() ~= "game" then
		releaseAll()
		target, scan = nil, nil
		return
	end
	local raw = Engine.info()
	local info = { x = raw.x, y = raw.y, burned = raw.burned, total = raw.total, busy = raw.busy, cooldowns = raw.cooldowns }

	if CFG.autoBurn then Engine.setTouchFire(true) burnHeld = true
	elseif burnHeld then Engine.setTouchFire(false) burnHeld = false end

	if CFG.autoMove then stepMove(info, dt)
	elseif padSet then Engine.touch = prevPad padSet = false target, scan = nil, nil end

	slowAcc += dt
	if CFG.autoAbilities and due("abil", 0.25) then stepAbilities(info) end
	if slowAcc >= 1 then
		slowAcc = 0
		ensureHooks()
		if due("slot", 20) or not slot then slot = findSlot() or slot end
		local function fullStats(t)
			if type(t) ~= "table" then return false end
			for _, k in ipairs({ "fuelUse", "fuelMax", "fuelRegen", "regenDelay", "lockout", "move", "range", "cones" }) do
				if type(t[k]) ~= "number" then return false end
			end
			return type(t.abilities) == "table"
		end
		local src = findStats()
		if not src and slot and fullStats(slot.stats) then src = slot.stats end
		if src then
			statsTbl = src
			patchStats(src)
			local sig = tostring(CFG.infiniteFuel) .. tostring(CFG.noCooldown)
			if applied.tbl ~= src or applied.sig ~= sig then
				applied.tbl, applied.sig = src, sig
				pcall(origSetStats, src)
			end
		end
		stepWatchers(info)
		if slot then setStatus("slot", ("coins %s, rebirths %d (client copy, unverified)"):format(Config.short(slot.coins), slot.rebirths)) end
		if CFG.autoUpgrade then stepUpgrades() end
		stepRebirth()
		stepRewards()
	end
end)
onCleanup(function() conn:Disconnect() end)

-- Zentynal UI ------------------------------------------------------------

local Window = Hub.Create({ Game = "Burn Every Pixel" })

local function notify(title, content, dur)
	pcall(function() Window:Notify({ Title = title, Content = content, Duration = dur or 4 }) end)
end

-- Multi dropdown helpers: show names, store ids in the CFG set tables
local function namedOptions(list)
	local names, byName, all = {}, {}, {}
	for _, o in ipairs(list) do
		local id, name = o[1], tostring(o[2] or o[1])
		if byName[name] then name = name .. " (" .. tostring(id) .. ")" end
		names[#names + 1] = name
		byName[name] = id
		all[#all + 1] = name
	end
	return names, byName, all
end
local function multiPick(section, text, tbl, list)
	local names, byName, all = namedOptions(list)
	section:Dropdown({ Text = text, Options = names, Default = all, Multi = true,
		Callback = function(sel)
			table.clear(tbl)
			for _, n in ipairs(sel or {}) do
				local id = byName[n]
				if id ~= nil then tbl[id] = true end
			end
		end })
end

local specialOpts = {}
for _, s in ipairs(Config.Specials) do specialOpts[#specialOpts + 1] = { s.id, s.name } end
local abilityOpts = {}
for _, id in ipairs(ABILITY_IDS) do
	local d = Config.UpgradeById[id] or (Config.SpecialById and Config.SpecialById[id])
	abilityOpts[#abilityOpts + 1] = { id, d and d.name or id }
end
local upgradeOpts = {}
for _, d in ipairs(Config.Upgrades) do upgradeOpts[#upgradeOpts + 1] = { d.id, d.name } end
local rbOpts = {}
for _, d in ipairs(Config.RebirthUps) do rbOpts[#rbOpts + 1] = { d.id, d.name } end
local chestOpts = {}
for _, id in ipairs(Config.CrateOrder) do
	local c = Config.Crates and Config.Crates[id]
	chestOpts[#chestOpts + 1] = { id, c and c.name or id }
end
local worldNames, worldByName = { "Auto" }, {}
do
	local ids = {}
	for id in pairs(World.ById) do if type(id) == "number" then ids[#ids + 1] = id end end
	table.sort(ids)
	for _, id in ipairs(ids) do
		local w = World.ById[id]
		local n = ("World %d"):format(id)
		if type(w) == "table" and w.name then n = n .. " - " .. tostring(w.name) end
		worldNames[#worldNames + 1] = n
		worldByName[n] = id
	end
end

Window:AddGroup("Burn Every Pixel")
local tFarm     = Window:AddTab("Farm",     "Farm")
local tUpgrades = Window:AddTab("Upgrades", "Progression")
local tRewards  = Window:AddTab("Rewards",  "Loot")
local tMisc     = Window:AddTab("Misc",     "Misc")

-- Farm ------------------------------------------------------------------
local bf = tFarm:Section("Auto Farm", "Left")
bf:Toggle({ Text = "Auto Burn", Default = false, Description = "Holds the flamethrower on",
	Callback = function(v) CFG.autoBurn = v end })
bf:Toggle({ Text = "Auto Move to Pixels", Default = false, Description = "Walks to the nearest target that matches Pixel Target",
	Callback = function(v) CFG.autoMove = v end })
bf:Toggle({ Text = "Infinite Fuel", Default = false,
	Callback = function(v) CFG.infiniteFuel = v end })
bf:Dropdown({ Text = "Pixel Target", Options = { "All Pixels", "Figures", "Special Pixels", "World Chests" }, Default = "All Pixels",
	Callback = function(v) CFG.targetMode = v target, scan = nil, nil end })
bf:Toggle({ Text = "Fallback to All Pixels", Default = true, Description = "Burns any pixel when nothing of the chosen target is in range",
	Callback = function(v) CFG.fallbackAll = v end })
multiPick(bf, "Special Pixel Kinds", CFG.specialKinds, specialOpts)
bf:Slider({ Text = "Scan Radius (cells)", Min = 20, Max = 400, Default = CFG.scanRadius, Increment = 5, Format = "%d",
	Callback = function(v) CFG.scanRadius = v target, scan = nil, nil end })
bf:Dropdown({ Text = "World Override", Options = worldNames, Default = "Auto",
	Callback = function(v) CFG.worldOverride = worldByName[v] target, scan = nil, nil resetWorldState() end })

local ev = tFarm:Section("Events", "Right")
ev:Toggle({ Text = "Prioritize Boss", Default = true,
	Callback = function(v) CFG.prioritizeBoss = v end })
ev:Toggle({ Text = "Dodge Boss Attacks", Default = true, Description = "Backs off when the boss is close",
	Callback = function(v) CFG.dodgeBoss = v end })
ev:Toggle({ Text = "Protect Coins from Goblins", Default = true,
	Callback = function(v) CFG.protectCoins = v end })

local ab = tFarm:Section("Abilities", "Right")
ab:Toggle({ Text = "Auto Use Abilities", Default = false,
	Callback = function(v) CFG.autoAbilities = v end })
multiPick(ab, "Abilities", CFG.abilities, abilityOpts)
ab:Toggle({ Text = "No Ability Cooldown", Default = false,
	Callback = function(v) CFG.noCooldown = v end })
ab:Slider({ Text = "Cast Range (px, with Auto Move)", Min = 50, Max = 1000, Default = CFG.abilityRange, Increment = 10, Format = "%d",
	Callback = function(v) CFG.abilityRange = v end })

-- Upgrades --------------------------------------------------------------
local up = tUpgrades:Section("Upgrades", "Left")
up:Toggle({ Text = "Auto Upgrade", Default = false, Description = "Buys the cheapest selected upgrade",
	Callback = function(v) CFG.autoUpgrade = v end })
up:Toggle({ Text = "Prioritize Greed", Default = true,
	Callback = function(v) CFG.prioritizeGreed = v end })
multiPick(up, "Upgrades", CFG.upgradeSel, upgradeOpts)
up:TextBox({ Text = "Keep Coins Reserve", Placeholder = "0", Default = "",
	Callback = function(text) CFG.coinReserve = tonumber(text) or 0 end })

local rb = tUpgrades:Section("Rebirth", "Right")
rb:Toggle({ Text = "Auto Rebirth", Default = false,
	Callback = function(v) CFG.autoRebirth = v end })
rb:Toggle({ Text = "Auto Rebirth Upgrades", Default = false,
	Callback = function(v) CFG.autoRebirthUps = v end })
multiPick(rb, "Rebirth Upgrades", CFG.rbSel, rbOpts)

-- Rewards ---------------------------------------------------------------
local rw = tRewards:Section("Rewards", "Left")
rw:Toggle({ Text = "Auto Claim Daily Gift", Default = false, Callback = function(v) CFG.autoDaily = v end })
rw:Toggle({ Text = "Auto Free Spin", Default = false, Callback = function(v) CFG.autoSpin = v end })
rw:Toggle({ Text = "Auto Claim Figure Book", Default = false, Callback = function(v) CFG.autoBook = v end })
rw:Toggle({ Text = "Auto Claim Like Rewards", Default = false, Callback = function(v) CFG.autoLikes = v end })
rw:Toggle({ Text = "Auto Claim Community Gift", Default = false, Callback = function(v) CFG.autoCommunity = v end })
rw:Toggle({ Text = "Auto Claim Daily Quests", Default = false, Callback = function(v) CFG.autoQuests = v end })

local cw = tRewards:Section("Chests & Worlds", "Right")
cw:Toggle({ Text = "Auto Open Chests", Default = false, Callback = function(v) CFG.autoChests = v end })
multiPick(cw, "Chest Types", CFG.chestSel, chestOpts)
cw:Toggle({ Text = "Auto Enter Next World", Default = false, Description = "Moves on when the world hits 100%",
	Callback = function(v) CFG.autoNextWorld = v end })

local cd = tRewards:Section("Codes", "Right")
cd:Toggle({ Text = "Auto Redeem Codes", Default = false, Callback = function(v) CFG.autoCodes = v end })
cd:TextBox({ Text = "Codes", Placeholder = "CODE1, CODE2 ...", Default = "",
	Callback = function(text) CFG.codesText = tostring(text or "") end })
cd:Button({ Text = "Redeem Entered Codes", Callback = function()
	redeemEntered()
	notify("Codes", "Sending entered codes.", 3)
end })

-- Misc ------------------------------------------------------------------
local wh = tMisc:Section("Webhook", "Left")
wh:TextBox({ Text = "Webhook URL", Placeholder = "https://discord.com/api/webhooks/...", Default = "",
	Callback = function(text) CFG.webhookUrl = tostring(text or ""):match("^%s*(.-)%s*$") end })
if type(getclipboard) == "function" then
	wh:Button({ Text = "Paste URL From Clipboard", Callback = function()
		local ok, clip = pcall(getclipboard)
		if ok then
			CFG.webhookUrl = tostring(clip):match("^%s*(.-)%s*$")
			notify("Webhook", CFG.webhookUrl:find("discord") and "URL pasted." or "Clipboard is not a Discord webhook URL.", 3)
		end
	end })
end
wh:Toggle({ Text = "Boss Ended", Default = true, Callback = function(v) CFG.hookBoss = v end })
wh:Toggle({ Text = "Figure Discovered", Default = true, Callback = function(v) CFG.hookFigure = v end })
wh:Toggle({ Text = "World Completed", Default = true, Callback = function(v) CFG.hookWorld = v end })
wh:Toggle({ Text = "Rebirth Completed", Default = true, Callback = function(v) CFG.hookRebirth = v end })
wh:Button({ Text = "Send Test Message", Callback = function()
	local ok, res = sendWebhook("Test", "Burn Every Pixel webhook test from " .. LP.Name, 0x5865F2)
	notify("Webhook", ok and ("Sent (" .. tostring(res) .. ")") or tostring(res), 4)
end })

local wd = tMisc:Section("World", "Right")
wd:Button({ Text = "Re-detect World", Callback = function()
	curWorld = nil lastDetect = -1e9 resetWorldState() target, scan = nil, nil
	notify("World", "Re-detecting world.", 3)
end })

Hub.AddSettings(Window)
