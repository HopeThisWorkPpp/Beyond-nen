-- Anime Champions X (Zentynal port) -- part 8: Zentynal UI
-- Replaces the original custom GUI. All logic lives in parts 1-7.

local Hub = (function()
	local env = (getgenv and getgenv()) or _G
	local repo = (type(env.ZentynalRepo) == "string" and env.ZentynalRepo ~= "" and env.ZentynalRepo) or "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"
	local src = game:HttpGet(repo .. "ZentynalHub.lua")
	return loadstring(src)()
end)()

local window = Hub.Create({ Game = "Anime Champions X", Supported = true })

local function persist() if state.autoExecuteOnTeleport then pcall(saveConfig) end end
local dynamic = {}

local function mapItems(items)
	local labels, l2v, v2l = {}, {}, {}
	for _, it in ipairs(items or {}) do
		local lb = tostring(it.label or it.value)
		labels[#labels + 1] = lb
		l2v[lb] = it.value
		v2l[it.value] = lb
	end
	return labels, l2v, v2l
end

local function tog(sec, text, key, after)
	return sec:Toggle({ Text = text, Default = state[key] == true, Callback = function(v)
		state[key] = v
		if after then after(v) end
		persist()
	end })
end

local function stopFarmReset(on)
	if not on then
		cancelActiveTween() state.currentTarget = nil state.clickedTarget = nil retreatUnits() statusBadge.Text = "Idle"
	end
end

-- single-select dropdown bound to state[key]
local function dd(sec, text, getItems, key, after, dynamicRefresh)
	local labels, l2v, v2l = mapItems(getItems())
	local ctrl
	ctrl = sec:Dropdown({ Text = text, Options = labels, Default = v2l[state[key]], Callback = function(lb)
		local v = l2v[lb]
		if v ~= nil then state[key] = v if after then after(v) end persist() end
	end })
	if dynamicRefresh then
		table.insert(dynamic, function()
			local l2, m2, v2 = mapItems(getItems())
			l2v, v2l = m2, v2
			pcall(function() ctrl:SetOptions(l2, true) end)
		end)
	end
	return ctrl
end

-- multi-select dropdown bound to a set table (value -> true)
local function setdd(sec, text, getItems, setTable, dynamicRefresh)
	local labels, l2v, v2l = mapItems(getItems())
	local def = {}
	for v, on in pairs(setTable) do if on and v2l[v] then def[#def + 1] = v2l[v] end end
	local ctrl
	ctrl = sec:Dropdown({ Text = text, Options = labels, Multi = true, Default = def, Callback = function(out)
		table.clear(setTable)
		for _, lb in ipairs(out) do local v = l2v[lb] if v ~= nil then setTable[v] = true end end
		persist()
	end })
	if dynamicRefresh then
		table.insert(dynamic, function()
			local l2, m2, v2 = mapItems(getItems())
			l2v, v2l = m2, v2
			pcall(function() ctrl:SetOptions(l2, true) end)
		end)
	end
	return ctrl
end

window:AddGroup("Anime Champions X")

-- ====================== FARM ======================
local tFarm = window:AddTab("Farm", "Farm")
do
	local s = tFarm:Section("Mob Farm")
	tog(s, "Auto Farm", "autoFarm", stopFarmReset)
	setdd(s, "Enemies", scanEnemyChoices, state.selectedEnemies, true)
	dd(s, "World", getWorldChoices, "farmWorld", nil, true)
	dd(s, "Nearest Range", function() return CHOICES.RANGE end, "maxRange")
	dd(s, "Move Mode", function() return CHOICES.MOVE end, "moveMode")
	dd(s, "Tween Speed", function() return CHOICES.SPEED end, "tweenSpeed")
	local qp = s:Label("Quest: (none detected)")
	uiRefs.questPreview = qp

	local r = tFarm:Section("Combat & Options", "Right")
	tog(r, "Left-Click Attack", "autoClick")
	tog(r, "Auto Abilities", "autoAbilities")
	local slotItems = getAbilitySlotChoices()
	local sl, s2v, v2s = mapItems(slotItems)
	local defSlots = {}
	for i = 1, 10 do if state.abilitySlots[i] and v2s[i] then defSlots[#defSlots + 1] = v2s[i] end end
	r:Dropdown({ Text = "Ability Slots", Options = sl, Multi = true, Default = defSlots, Callback = function(out)
		for i = 1, 10 do state.abilitySlots[i] = false end
		for _, lb in ipairs(out) do local v = s2v[lb] if v then state.abilitySlots[v] = true end end
		persist()
	end })
	dd(r, "Cast Delay", function() return CHOICES.ABILITY_INTERVAL end, "abilityInterval")
	tog(r, "Quest Priority Mode", "questPriority")
	tog(r, "Auto World Travel", "autoWorldTravel")
	tog(r, "Retreat on Stop", "autoRetreatOnStop")
	tog(r, "Prioritize Spirit User (mini boss)", "prioritizeOverworldBoss")
	tog(r, "Server Hop (Spirit User)", "hopForMiniBoss")

	local b = tFarm:Section("Overworld Boss")
	tog(b, "Auto Overworld Boss", "autoBoss", function(on) if not on then cancelActiveTween() retreatUnits() statusBadge.Text = "Idle" end end)
	dd(b, "Boss World", getWorldChoices, "bossWorld", nil, true)
	b:Button({ Text = "Run Boss Cycle Now", Callback = function() task.spawn(runOverworldBossCycle, statusBadge) end })
	uiRefs.bossCd = b:Label("Cooldown: Ready!")

	local c = tFarm:Section("Boss & Chests", "Right")
	tog(c, "Auto Repair Gate", "autoRepairGate")
	tog(c, "Auto Challenge Boss", "autoChallengeBoss")
	tog(c, "Auto Open Boss Chest", "autoOpenChest")
	tog(c, "Auto Open Chests (Anti-Robux)", "autoOpenChests")
	tog(c, "Optional Key Chests (Safe)", "openKeyChests")
	c:Button({ Text = "Open Eligible Chests Now", Callback = function()
		task.spawn(function()
			local n = openEligibleChests(resolveWorldName(state.farmWorld), state.openKeyChests, statusBadge)
			if n == 0 then statusBadge.Text = "Chests: none ready (Robux guarded)" end
		end)
	end })
end

-- ====================== QUESTS ======================
local tQuest = window:AddTab("Quests", "Quests")
do
	local s = tQuest:Section("Full Auto Quest")
	tog(s, "Full Auto Quest", "fullAutoQuest", stopFarmReset)
	dd(s, "Quest Map", getWorldChoices, "questMap", nil, true)
	setdd(s, "Questlines", scanQuestlineChoices, state.selectedQuestlines, true)
	s:Button({ Text = "Get / Turn-In Quests Now", Callback = function() task.spawn(runAutoGetQuests, statusBadge) end })
	tog(s, "Auto Claim Finished Quests", "autoClaimFinishedQuests")

	local selItem = nil
	local qiCtrl
	local qiMap = {}
	local function qiOptions()
		local items = scanQuestItemChoices() or {}
		qiMap = {}
		local labels = {}
		for _, it in ipairs(items) do labels[#labels + 1] = it.label qiMap[it.label] = it end
		return labels
	end
	qiCtrl = s:Dropdown({ Text = "Quest Item", Options = qiOptions(), Callback = function(lb) selItem = qiMap[lb] end })
	table.insert(dynamic, function() pcall(function() qiCtrl:SetOptions(qiOptions(), true) end) end)
	s:Button({ Text = "TP to Selected Quest Item", Callback = function()
		task.spawn(function()
			local items = scanQuestItemChoices()
			local t = selItem or (items and items[1])
			if t then executeTeleport({ kind = "inst", instance = t.instance, worldId = t.worldId, label = t.label }, statusBadge)
			else statusBadge.Text = "Quests: no quest items spawned" end
		end)
	end })

	local r = tQuest:Section("Quest Options", "Right")
	tog(r, "Auto Get Quests (NPCs)", "autoGetQuests")
	tog(r, "Include Daily Quests", "includeDailyQuests")
	tog(r, "Include Weekly Quests", "includeWeeklyQuests")
	tog(r, "Include Stage Quests", "includeStageQuests")
	tog(r, "Auto NPC Travel", "autoNpcTravel")
	r:Label("Checks the quest tracker first, then travels to NPCs. Handles kill, collect, find, meet NPC, repair, boss and daily/weekly/stage quests.")
end

-- ====================== WORLD ======================
local tWorld = window:AddTab("World", "World")
do
	local s = tWorld:Section("Teleports")
	local selTp = nil
	local destCtrl, destMap = nil, {}
	local function destOptions()
		local items = getTeleportDestinations(state.tpCategory) or {}
		destMap = {}
		local labels = {}
		for _, it in ipairs(items) do labels[#labels + 1] = it.label destMap[it.label] = it end
		return labels
	end
	local catLabels, catL2V, catV2L = mapItems(CHOICES.TP_CATEGORY)
	s:Dropdown({ Text = "TP Group", Options = catLabels, Default = catV2L[state.tpCategory], Callback = function(lb)
		local v = catL2V[lb]
		if v ~= nil then state.tpCategory = v end
		selTp = nil
		if destCtrl then pcall(function() destCtrl:SetOptions(destOptions()) end) end
	end })
	destCtrl = s:Dropdown({ Text = "Location", Options = destOptions(), Callback = function(lb) selTp = destMap[lb] end })
	s:Button({ Text = "Instant Teleport Now", Callback = function() task.spawn(executeTeleport, selTp, statusBadge) end })
	uiRefs.worldInfo = s:Label("World: -")

	local m = tWorld:Section("Merchants", "Right")
	tog(m, "Auto Buy Merchants", "autoBuyMerchants")
	setdd(m, "Merchants", function() return CHOICES.MERCHANT_CURRENCY end, state.selectedMerchants)
	setdd(m, "Offer Items (empty = all unlocked)", getMerchantItemChoices, state.selectedMerchantItems, true)
	m:Button({ Text = "Buy Affordable Offers Now", Callback = function() task.spawn(runAutoBuyMerchants, statusBadge, true) end })
	uiRefs.merchBalance = m:Label("Gold: 0")
end

-- ====================== REWARDS ======================
local tRew = window:AddTab("Rewards", "Rewards")
do
	local s = tRew:Section("Auto Claim")
	tog(s, "Auto Claim Rewards", "autoClaimRewards")
	setdd(s, "Sources", function() return CHOICES.REWARD_SOURCE end, state.rewardSources)
	s:Button({ Text = "Claim All Selected Now", Callback = function() task.spawn(runAutoClaimRewards, statusBadge, true) end })
	s:Label("Daily bonus, milestones, season pass, countdown pack, free store claims, discoveries and optional gifts (gifts off by default to protect F2P status).")

	local r = tRew:Section("Code Redeemer", "Right")
	local codeText = ""
	local resLbl = r:Label("Ready to redeem")
	r:TextBox({ Text = "Code(s) - one, or separated by newline / comma", Placeholder = "CODE1, CODE2", Callback = function(t) codeText = tostring(t or "") end })
	r:Button({ Text = "Redeem Code(s)", Callback = function()
		local proxy = setmetatable({}, { __newindex = function(_, k, v) if k == "Text" then pcall(function() resLbl:Set(v) end) end end })
		task.spawn(redeemCodesBatch, codeText, statusBadge, proxy)
	end })
end

-- ====================== SUMMON ======================
local tSum = window:AddTab("Summon", "Summon")
do
	local s = tSum:Section("Fast Auto Summon")
	local summonTog = tog(s, "Fast Auto Summon", "autoSummon")
	dd(s, "Banner", getBannerChoices, "summonBanner", nil, true)
	dd(s, "Pull Count", function() return CHOICES.PULL_COUNT end, "summonCount")
	dd(s, "Booster", function() return CHOICES.BOOSTER end, "summonBooster")
	dd(s, "Delay", function() return CHOICES.PULL_DELAY end, "summonDelay")
	setdd(s, "Stop At", getBannerPoolChoices, state.stopSummonTargets, true)
	s:Button({ Text = "Pull Once Now", Callback = function() task.spawn(runOneSummon, statusBadge) end })
	uiRefs.summonInfo = s:Label("Gems: 0 | Units: 0")
	uiRefs.summonToggle = summonTog

	local r = tSum:Section("Summon Options", "Right")
	tog(r, "Skip Summon Animation", "skipAnimation")
	tog(r, "Auto-Lock Mythic/Secret/Shiny", "autoLockHigh")
	tog(r, "Auto-Dismantle Rarities", "autoDismantle")
	setdd(r, "Dismantle", getRarityChoices, state.dismantleRarities)
end

-- ====================== RAIDS ======================
local tRaid = window:AddTab("Raids", "Raid")
do
	local s = tRaid:Section("Raid")
	tog(s, "Auto Raid", "autoRaid")
	dd(s, "Raid", getRaidChoices, "raidBaseId", nil, true)
	dd(s, "Tier", getRaidTierChoices, "raidTier")
	tog(s, "Farm Other on Raid Wait", "raidWaitFallbackFarm")
	uiRefs.raidCd = s:Label("Raid Status: Ready")

	local r = tRaid:Section("Raid Options", "Right")
	tog(r, "Auto-Start Raid Lobby", "raidAutoStart")
	tog(r, "Auto-Engage Waves & TP", "raidAutoEngage")
	tog(r, "Auto-Vote Boons (Priority)", "autoVoteBoons")
	tog(r, "Auto-Ready Next Stage", "autoReadyNextStage")
	tog(r, "Auto Open Raid Chests", "autoOpenChests", function(v) state.autoOpenChest = v end)
	tog(r, "Open Big / Key Chests", "openKeyChests")

	local t = tRaid:Section("Tower")
	tog(t, "Auto Tower", "autoTower")
	dd(t, "Tower", function() return CHOICES.TOWER_TYPE end, "towerId")
	tog(t, "Auto-Start Tower", "towerAutoStart")
	tog(t, "Auto-Engage Waves & TP", "towerAutoEngage")
	tog(t, "Auto-Claim On Result", "towerAutoClaim")

	local q = tRaid:Section("Raid (Quest) / Stage", "Right")
	tog(q, "Raid (Quest)", "autoStage")
	dd(q, "Mission", getStageMissionChoices, "stageMissionId", nil, true)
	dd(q, "End Vote", function() return CHOICES.AFTER_MATCH_VOTE end, "afterMatchVote")
	tog(q, "Auto-Start Lobby", "stageAutoStart")
	tog(q, "Auto-Engage Waves & TP", "stageAutoEngage")
	tog(q, "Auto-Skip Cutscenes", "autoSkipCutscenes")

	local sv = tRaid:Section("Server")
	dd(sv, "Return To", function() return CHOICES.RETURN_SERVER_MODE end, "returnServerMode")
	tog(sv, "Auto Return After Match", "autoReturnPostRun")
	sv:Button({ Text = "Save Current Server as Private", Callback = function()
		state.savedServerPlaceId = game.PlaceId state.savedServerJobId = game.JobId pcall(saveConfig)
		statusBadge.Text = "Saved current server"
	end })
	sv:Button({ Text = "Return to Picked Server Now", Callback = function()
		if not returnToCustomServer(statusBadge) then statusBadge.Text = "No custom server saved" end
	end })
	uiRefs.serverInfo = sv:Label("Current Place: -")

	-- Boon + task priority (move-up / move-down lists instead of drag rows)
	local function priorityEditor(sec, title, list, nameOf, defaultFn)
		local orderLbl = sec:Label("")
		local sel = 1
		local ctrl
		local map = {}
		local function opts()
			map = {}
			local o = {}
			for i, id in ipairs(list) do local lb = string.format("#%d %s", i, nameOf(id)) o[#o + 1] = lb map[lb] = i end
			return o
		end
		local function showOrder()
			local t = {}
			for i, id in ipairs(list) do t[#t + 1] = string.format("%d. %s", i, nameOf(id)) end
			orderLbl:Set(table.concat(t, "\n"))
			pcall(function() ctrl:SetOptions(opts()) end)
		end
		ctrl = sec:Dropdown({ Text = title, Options = opts(), Callback = function(lb) sel = map[lb] or 1 end })
		sec:Button({ Text = "Move Up", Callback = function()
			if sel > 1 then list[sel], list[sel - 1] = list[sel - 1], list[sel] sel = sel - 1 persist() showOrder() end
		 end })
		sec:Button({ Text = "Move Down", Callback = function()
			if sel < #list then list[sel], list[sel + 1] = list[sel + 1], list[sel] sel = sel + 1 persist() showOrder() end
		end })
		if defaultFn then
			sec:Button({ Text = "Reset Default Order", Callback = function()
				local d = defaultFn()
				table.clear(list)
				for i, v in ipairs(d) do list[i] = v end
				sel = 1 persist() showOrder()
			end })
		end
		showOrder()
		return showOrder
	end

	local bs = tRaid:Section("Boon Priority (#1 = top)", "Right")
	priorityEditor(bs, "Boon", state.boonPriority, function(bid)
		local d = RaidRunConfig and RaidRunConfig.getBoon and RaidRunConfig.getBoon(bid)
		return (d and d.name) or tostring(bid)
	end, getDefaultBoonPriority)
end

-- ====================== CONFIG / AFK / WEBHOOK ======================
local tCfg = window:AddTab("Config", "Settings")

local function fmtCommas(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	while true do
		local ns, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		s = ns
		if k == 0 then break end
	end
	return s
end

function state.applyAfkBlackScreen(enabled)
	local rs = game:GetService("RunService")
	if enabled then
		pcall(function() rs:Set3dRenderingEnabled(false) end)
		state.afkLastTickAt = os.clock()
		if PlayerGui then
			for _, g in ipairs(PlayerGui:GetChildren()) do
				if g:IsA("ScreenGui") and g.Enabled and not tostring(g.Name):lower():find("zentynal") then
					state.afkHiddenGuis[g] = true
					g.Enabled = false
				end
			end
		end
	else
		pcall(function() rs:Set3dRenderingEnabled(true) end)
		for g in pairs(state.afkHiddenGuis or {}) do
			if g and g.Parent and g:IsA("ScreenGui") then pcall(function() g.Enabled = true end) end
		end
		state.afkHiddenGuis = {}
	end
end

function state.resetAfkStats()
	state.afkSessionSeconds = 0
	state.afkEarnedGems = 0
	state.afkEarnedGold = 0
	state.afkEarnedMedals = 0
	local snap = getDataSnapshot()
	local it = snap and snap.Items or {}
	state.afkLastGems = tonumber(it.gems) or 0
	state.afkLastGold = tonumber(it.gold) or 0
	state.afkLastMedals = tonumber(it.raid_medal) or 0
	state.afkLastTickAt = os.clock()
	pcall(saveConfig)
	if state.updateAfkStats then state.updateAfkStats() end
end

function state.updateAfkStats()
	local now = os.clock()
	local dt = (state.afkLastTickAt and state.afkLastTickAt > 0) and math.clamp(now - state.afkLastTickAt, 0, 5) or 0
	state.afkLastTickAt = now
	if state.afkBlackScreen then
		state.afkSessionSeconds = (state.afkSessionSeconds or 0) + dt
		if PlayerGui then
			for _, g in ipairs(PlayerGui:GetChildren()) do
				if g:IsA("ScreenGui") and g.Enabled and not tostring(g.Name):lower():find("zentynal") then
					state.afkHiddenGuis[g] = true
					g.Enabled = false
				end
			end
		end
	end
	local snap = getDataSnapshot()
	if snap and snap.Items then
		local it = snap.Items
		local g, gd, rm = tonumber(it.gems) or 0, tonumber(it.gold) or 0, tonumber(it.raid_medal) or 0
		if state.afkBlackScreen then
			if state.afkLastGems ~= nil and g > state.afkLastGems then state.afkEarnedGems = (state.afkEarnedGems or 0) + (g - state.afkLastGems) end
			if state.afkLastGold ~= nil and gd > state.afkLastGold then state.afkEarnedGold = (state.afkEarnedGold or 0) + (gd - state.afkLastGold) end
			if state.afkLastMedals ~= nil and rm > state.afkLastMedals then state.afkEarnedMedals = (state.afkEarnedMedals or 0) + (rm - state.afkLastMedals) end
		end
		state.afkLastGems, state.afkLastGold, state.afkLastMedals = g, gd, rm
	end
	if state.afkBlackScreen and (now - (state.afkLastSaveAt or 0)) >= 5 then
		state.afkLastSaveAt = now
		pcall(saveConfig)
	end
	local sec = math.floor(state.afkSessionSeconds or 0)
	local tStr = string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
	if uiRefs.afkSummary then
		pcall(function()
			uiRefs.afkSummary:Set(string.format("AFK Time: %s\nGems: +%s\nGold: +%s\nRaid Medals: +%s", tStr, fmtCommas(state.afkEarnedGems), fmtCommas(state.afkEarnedGold), fmtCommas(state.afkEarnedMedals)))
		end)
	end
end

function state.sendDiscordWebhook(isTest)
	if state.webhookSending then return false end
	local url = tostring(state.webhookUrl or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if not url:match("^https?://") then
		state.webhookLastStatus = "Invalid URL"
		if isTest then statusBadge.Text = "Webhook: invalid URL" end
		return false
	end
	local reqFn = request or http_request or (syn and syn.request) or (http and http.request)
	if type(reqFn) ~= "function" then
		state.webhookLastStatus = "No HTTP request API"
		if isTest then statusBadge.Text = "Webhook: HTTP unsupported" end
		return false
	end
	state.webhookSending = true
	local snap = getDataSnapshot()
	local it = (snap and snap.Items) or {}
	local sec = math.floor(state.afkSessionSeconds or 0)
	local tStr = string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
	local payload = {
		username = "Zentynal | ACX",
		embeds = { {
			title = isTest and "Anime Champions X - Webhook Test" or "Anime Champions X - 5m Status Report",
			color = 693759,
			fields = {
				{ name = "Player", value = tostring(LocalPlayer.Name), inline = true },
				{ name = "World / Mode", value = string.format("%s (%s)", tostring(LocalPlayer:GetAttribute("OverworldWorldId") or "-"), tostring(workspace:GetAttribute("GamemodeId") or "overworld")), inline = true },
				{ name = "Gems", value = fmtCommas(it.gems or 0), inline = true },
				{ name = "Gold", value = fmtCommas(it.gold or 0), inline = true },
				{ name = "Raid Medals", value = fmtCommas(it.raid_medal or 0), inline = true },
				{ name = "Trait Tokens", value = fmtCommas(it.trait_tokens or 0), inline = true },
				{ name = "AFK Time", value = tStr, inline = true },
				{ name = "AFK Farmed", value = string.format("+%s Gems | +%s Gold | +%s Medals", fmtCommas(state.afkEarnedGems), fmtCommas(state.afkEarnedGold), fmtCommas(state.afkEarnedMedals)), inline = false },
			},
			footer = { text = os.date("Zentynal %Y-%m-%d %H:%M:%S") },
		} },
	}
	local okEnc, body = pcall(HttpService.JSONEncode, HttpService, payload)
	local okReq, res = false, nil
	if okEnc and type(body) == "string" then
		okReq, res = pcall(reqFn, { Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = body })
	end
	state.webhookSending = false
	if state.restoreIdentity then state.restoreIdentity() end
	local code = type(res) == "table" and tonumber(res.StatusCode or res.Status) or nil
	if okReq and (code == nil or (code >= 200 and code < 300)) then
		state.lastWebhookUnix = os.time()
		state.webhookLastStatus = "Sent OK (" .. os.date("%H:%M:%S") .. ")"
		pcall(saveConfig)
		statusBadge.Text = isTest and "Webhook test sent" or "Webhook 5m report sent"
		return true
	end
	state.webhookLastStatus = "Error " .. tostring(code or res or "failed")
	if isTest then statusBadge.Text = "Webhook failed: " .. tostring(code or "err") end
	return false
end

do
	local s = tCfg:Section("General")
	s:Toggle({ Text = "Auto Execute on Teleport", Default = state.autoExecuteOnTeleport == true, Callback = function(v)
		state.autoExecuteOnTeleport = v
		if syncAutoExecuteSetup then pcall(syncAutoExecuteSetup) end
		pcall(saveConfig)
		statusBadge.Text = v and "Auto-Execute enabled" or "Auto-Execute disabled"
	end })
	s:Button({ Text = "Save All Settings Now", Callback = function()
		local ok, err = pcall(saveConfig)
		statusBadge.Text = ok and "Config saved" or ("Save error: " .. tostring(err))
	end })
	s:Button({ Text = "Queue Teleport Reload Now", Callback = function()
		local ok, res = pcall(queueTeleportReload)
		statusBadge.Text = (ok and res) and "Queued reload" or "queue_on_teleport unavailable"
	end })
	s:Label("Auto Execute stores settings in ACXStudio/config.json and resumes active farms, raids, AFK stats and priority order across teleports.")

	local p = tCfg:Section("Task Priority (#1 = top)", "Right")
	local showOrder
	do
		local orderLbl = p:Label("")
		local sel, map, ctrl = 1, {}, nil
		local function nameOf(id) return (state.TASK_META and state.TASK_META[id]) or id end
		local function opts()
			map = {}
			local o = {}
			for i, id in ipairs(state.taskPriority) do local lb = string.format("#%d %s", i, nameOf(id)) o[#o + 1] = lb map[lb] = i end
			return o
		end
		function showOrder()
			local t = {}
			for i, id in ipairs(state.taskPriority) do t[#t + 1] = string.format("%d. %s [%s]", i, nameOf(id), state[id] and "ON" or "OFF") end
			orderLbl:Set(table.concat(t, "\n"))
		end
		ctrl = p:Dropdown({ Text = "Task", Options = opts(), Callback = function(lb) sel = map[lb] or 1 end })
		p:Button({ Text = "Move Up", Callback = function()
			local l = state.taskPriority
			if sel > 1 then l[sel], l[sel - 1] = l[sel - 1], l[sel] sel = sel - 1 pcall(saveConfig) pcall(function() ctrl:SetOptions(opts()) end) showOrder() end
		end })
		p:Button({ Text = "Move Down", Callback = function()
			local l = state.taskPriority
			if sel < #l then l[sel], l[sel + 1] = l[sel + 1], l[sel] sel = sel + 1 pcall(saveConfig) pcall(function() ctrl:SetOptions(opts()) end) showOrder() end
		end })
		showOrder()
	end
	table.insert(dynamic, function() if showOrder then pcall(showOrder) end end)

	local a = tCfg:Section("AFK Bot")
	a:Toggle({ Text = "Black Screen (disable 3D rendering)", Default = state.afkBlackScreen == true, Callback = function(v)
		state.afkBlackScreen = v
		state.applyAfkBlackScreen(v)
		pcall(saveConfig)
		statusBadge.Text = v and "AFK black screen: ON" or "AFK black screen: OFF"
	end })
	a:Button({ Text = "Reset AFK Stats", Callback = function() state.resetAfkStats() statusBadge.Text = "AFK stats reset" end })
	uiRefs.afkSummary = a:Label("AFK Time: 00:00:00\nGems: +0\nGold: +0\nRaid Medals: +0")
	a:Label("Keeps AFK time and farmed Gems / Gold / Raid Medals across server hops and teleports.")
	if state.afkBlackScreen then state.applyAfkBlackScreen(true) end

	local w = tCfg:Section("Discord Webhook", "Right")
	w:Toggle({ Text = "Auto Send Webhook (5m)", Default = state.webhookEnabled == true, Callback = function(v)
		state.webhookEnabled = v pcall(saveConfig)
		statusBadge.Text = v and "Webhook auto-send: ON" or "Webhook auto-send: OFF"
	end })
	w:TextBox({ Text = "Discord Webhook URL", Placeholder = "https://discord.com/api/webhooks/...", Default = tostring(state.webhookUrl or ""), Callback = function(t)
		state.webhookUrl = tostring(t or ""):gsub("^%s+", ""):gsub("%s+$", "")
		pcall(saveConfig)
		statusBadge.Text = "Webhook URL saved"
	end })
	w:Button({ Text = "Test Webhook Now", Callback = function() task.spawn(function() state.sendDiscordWebhook(true) end) end })
	uiRefs.webhookStatus = w:Label("Webhook: OFF")
end

-- ====================== STATUS ======================
local tStatus = window:AddTab("Status", "Info")
do
	local s = tStatus:Section("Live Status")
	uiRefs.status = s:Label("Idle")
	s:Button({ Text = "Open / Close Items Bag", Callback = function() task.spawn(openItemsBag) end })
end

-- status badge proxy: every statusBadge.Text = ... lands in the Status tab
do
	local cur = "Idle"
	rawset(statusBadge, "Text", nil)
	setmetatable(statusBadge, {
		__index = function(_, k) if k == "Text" then return cur end end,
		__newindex = function(_, k, v)
			if k == "Text" then
				cur = tostring(v):gsub("^%s+", "")
				if uiRefs.status then pcall(function() uiRefs.status:Set(cur) end) end
			end
		end,
	})
end

Hub.AddSettings(window)

-- live label updates (called from the main loop about every 1.2s)
local lastDyn = 0
function state.setRaidLabel(t) if uiRefs.raidCd then pcall(function() uiRefs.raidCd:Set(t) end) end end
function state.uiTick()
	local function set(ref, txt) if ref then pcall(function() ref:Set(txt) end) end end
	local okO, objs = pcall(parseQuestObjectives)
	set(uiRefs.questPreview, (okO and objs and #objs > 0) and ("Quest: " .. objs[1].text) or "Quest: (none detected)")
	local rem = (state.bossCooldownEnd or 0) - os.clock()
	set(uiRefs.bossCd, rem > 0 and ("Cooldown: " .. formatSeconds(rem)) or "Cooldown: Ready!")
	set(uiRefs.worldInfo, string.format("World: %s\nMode: %s\nPlaceId: %d", tostring(LocalPlayer:GetAttribute("OverworldWorldId") or "-"), tostring(workspace:GetAttribute("GamemodeId") or "overworld"), game.PlaceId))
	set(uiRefs.serverInfo, string.format("Current Place: %d\nCurrent Job: %s\nPre-Run Job: %s\nSaved Private: %s", game.PlaceId, game.JobId ~= "" and game.JobId:sub(1, 16) .. "..." or "-", (state.preRunJobId or "") ~= "" and state.preRunJobId:sub(1, 16) .. "..." or "-", (state.savedServerJobId or "") ~= "" and state.savedServerJobId:sub(1, 16) .. "..." or "-"))
	local snap = getDataSnapshot()
	if snap then
		local it = snap.Items or {}
		local cnt = 0 for _ in pairs(snap.Champions or {}) do cnt = cnt + 1 end
		set(uiRefs.summonInfo, string.format("Gems: %d | Units: %d", it.gems or 0, cnt))
		set(uiRefs.merchBalance, string.format("Gold: %d | Raid Medals: %d\nComet Shards: %d\nDefense: %d | Tower: %d", it.gold or 0, it.raid_medal or 0, it.comet_shard or 0, it.defense_crystals or 0, it.tower_coin or 0))
	end
	local remWh = math.max(0, (state.webhookInterval or 300) - (os.time() - (tonumber(state.lastWebhookUnix) or 0)))
	set(uiRefs.webhookStatus, string.format("Auto Send (5m): %s\nNext Send: %s\nLast Status: %s", state.webhookEnabled and "ON" or "OFF", state.webhookEnabled and string.format("%d:%02d", math.floor(remWh / 60), remWh % 60) or "-", tostring(state.webhookLastStatus or "Ready")))
	if (os.clock() - lastDyn) >= 10 then
		lastDyn = os.clock()
		for _, fn in ipairs(dynamic) do pcall(fn) end
	end
end

window:Notify({ Title = "Anime Champions X", Content = "Loaded. RightShift toggles the window.", Duration = 5 })
