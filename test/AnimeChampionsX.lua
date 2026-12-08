--[[
	Anime Champions X  -  Zentynal UI edition
	Game logic is the original ACX Studio script (pinned to a fixed upstream commit, unchanged).
	Only the UI layer is replaced with ZentynalHub. The two sources are spliced at load time:
	  upstream logic (everything above its UI)  +  Zentynal UI  +  upstream AFK/webhook/loop logic.
]]
local UPSTREAM_PIN  = "e981211c535b9f55e97a030886f1dd52ad858716"
local UPSTREAM_URL  = "https://raw.githubusercontent.com/zck1412/Anime-Champ/" .. UPSTREAM_PIN .. "/autofarm_main.luau"
local UPSTREAM_MAIN = "https://raw.githubusercontent.com/zck1412/Anime-Champ/refs/heads/main/autofarm_main.luau"
local SELF_URL      = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/test/AnimeChampionsX.lua"

local function plainReplace(s, a, b)
	local out, pos = {}, 1
	while true do
		local i, j = s:find(a, pos, true)
		if not i then break end
		out[#out + 1] = s:sub(pos, i - 1)
		out[#out + 1] = b
		pos = j + 1
	end
	out[#out + 1] = s:sub(pos)
	return table.concat(out)
end

local function cut(s, a, b)
	local i = s:find(a, 1, true)
	assert(i, "upstream marker missing: " .. a)
	local j
	if b then
		j = s:find(b, i, true)
		assert(j, "upstream marker missing: " .. b)
	end
	return s:sub(i, (j or (#s + 1)) - 1)
end

local src = game:HttpGet(UPSTREAM_URL)

local head = src:sub(1, (src:find("-- ZCK HUB: MACOS TRANSLUCENT", 1, true) or error("upstream UI marker missing")) - 1)
head = plainReplace(head, UPSTREAM_MAIN, SELF_URL) -- teleport reload loads this script, not the original UI

local afk   = cut(src, "\tlocal function fmtCommas(n)", "\n\tlocal whL, whR")
afk = plainReplace(afk, "g ~= screenGui", 'g ~= uiRefs.hudGui and not tostring(g.Name):find("^Zentynal")')
local hook  = cut(src, "\tfunction state.sendDiscordWebhook(isTest)", "\nend\n\n-- Live Refresh & Controls")
local loops = cut(src, "-- Fast Loop\nfunction state.fastStep()")

local UI_HEAD = [==[
-- ============================================================================
-- ZENTYNAL UI (replaces the original custom "Zck Hub" window; game logic above is unchanged)
-- ============================================================================
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local THEME = {
	amber = Color3.fromRGB(240, 185, 95),
	muted = Color3.fromRGB(150, 155, 170),
	green = Color3.fromRGB(115, 225, 145),
	red   = Color3.fromRGB(235, 90, 90),
}
local statusBadge, uiRefs, updateLiveLabels, shutdownHub, Window
uiRefs = {}

local function esc(s)
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- Proxy so the original logic can keep doing `label.Text = "..."`
local function labelProxy(api)
	return setmetatable({}, {
		__newindex = function(_, k, v)
			if k == "Text" and api then pcall(api.Set, api, esc(v)) end
		end,
		__index = function() return nil end,
	})
end

do
	local genv = (type(getgenv) == "function" and getgenv()) or _G
	local Hub = genv.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()
	local win = Hub.Create({ Game = "Anime Champions X" })
	Window = win
	uiRefs.Window = win

	local dyn = {}          -- refresh callbacks for dropdowns whose options change at runtime
	local toggleRefs = {}   -- stateKey -> list of toggle controls (kept in sync with state)

	local function save()
		if state.autoExecuteOnTeleport then pcall(saveConfig) end
	end

	-- ---------- helpers ----------
	local function tog(sec, text, key, desc, onAfter)
		local c = sec:Toggle({
			Text = text, Description = desc, Default = state[key] == true,
			Callback = function(v)
				state[key] = v
				if onAfter then onAfter(v) end
				save()
			end,
		})
		toggleRefs[key] = toggleRefs[key] or {}
		table.insert(toggleRefs[key], c)
		return c
	end

	local function btn(sec, text, fn, primary)
		return sec:Button({ Text = text, Primary = primary, Callback = fn })
	end

	local function labelOf(it) return tostring(it.label or it.value or it.name or "?") end

	local function buildMap(items)
		local map, labels = {}, {}
		for _, it in ipairs(items or {}) do
			local l = labelOf(it)
			if map[l] ~= nil then l = l .. " (" .. tostring(it.value) .. ")" end
			map[l] = it
			table.insert(labels, l)
		end
		return map, labels
	end

	-- single-select dropdown. o = { dynamic, placeholder }
	local function single(sec, text, getItems, getCur, onSet, o)
		o = o or {}
		local map, labels = buildMap(getItems())
		local function curLabel()
			local cur = getCur()
			for _, l in ipairs(labels) do
				if map[l].value == cur then return l end
			end
			return nil
		end
		local ctrl = sec:Dropdown({
			Text = text, Options = labels,
			Default = curLabel() or o.placeholder or tostring(getCur()),
			Callback = function(l)
				local it = map[l]
				if it then onSet(it) save() end
			end,
		})
		local api = {}
		function api.refresh()
			map, labels = buildMap(getItems())
			ctrl:SetOptions(labels, true)
			ctrl:Set(curLabel() or o.placeholder or tostring(getCur()), true)
		end
		if o.dynamic then table.insert(dyn, api.refresh) end
		return api
	end

	local function stateSingle(sec, text, getItems, key, o)
		return single(sec, text, getItems, function() return state[key] end, function(it) state[key] = it.value end, o)
	end

	-- multi-select dropdown. sel = set table, or { is = fn(v), set = fn(v, on) }. o = { dynamic, bulk }
	local function multi(sec, text, getItems, sel, o)
		o = o or {}
		local isSel, setSel
		if sel.is then
			isSel, setSel = sel.is, sel.set
		else
			isSel = function(v) return sel[v] == true end
			setSel = function(v, on) sel[v] = on and true or nil end
		end
		local map, labels = buildMap(getItems())
		local function selLabels()
			local out = {}
			for _, l in ipairs(labels) do
				if isSel(map[l].value) then table.insert(out, l) end
			end
			return out
		end
		local ctrl = sec:Dropdown({
			Text = text, Options = labels, Multi = true, Default = selLabels(),
			Callback = function(out)
				local on = {}
				for _, l in ipairs(out) do on[l] = true end
				for l, it in pairs(map) do setSel(it.value, on[l] == true) end
				save()
			end,
		})
		local api = {}
		function api.refresh()
			map, labels = buildMap(getItems())
			ctrl:SetOptions(labels, true)
			ctrl:Set(selLabels(), true)
		end
		if o.dynamic then table.insert(dyn, api.refresh) end
		if o.bulk then
			sec:Button({ Text = "Select All: " .. text, Callback = function()
				for _, it in pairs(map) do setSel(it.value, true) end
				api.refresh() save()
			end })
			sec:Button({ Text = "Clear: " .. text, Callback = function()
				for _, it in pairs(map) do setSel(it.value, false) end
				api.refresh() save()
			end })
		end
		return api
	end

	-- up/down list reordering (replaces the drag lists)
	local function reorder(sec, title, getList, nameOf, resetFn)
		local selIdx, last = 1, ""
		local dd, lbl
		local function labels()
			local out = {}
			for i, id in ipairs(getList()) do out[i] = string.format("#%d  %s", i, nameOf(id)) end
			return out
		end
		local api = {}
		function api.render()
			local ls = labels()
			if selIdx > #ls then selIdx = math.max(#ls, 1) end
			if selIdx < 1 then selIdx = 1 end
			dd:SetOptions(ls, false)
			dd:Set(ls[selIdx] or "None", true)
			last = table.concat(ls, "\n")
			lbl:Set(esc(last))
		end
		function api.tick()
			if table.concat(labels(), "\n") ~= last then pcall(api.render) end
		end
		dd = sec:Dropdown({ Text = title .. " (pick a row, then move)", Options = labels(), Default = labels()[1] or "None",
			Callback = function(l) selIdx = tonumber(tostring(l):match("^#(%d+)")) or 1 end })
		lbl = sec:Label("")
		sec:Button({ Text = "Move Up", Callback = function()
			local list = getList()
			if selIdx > 1 and selIdx <= #list then
				list[selIdx], list[selIdx - 1] = list[selIdx - 1], list[selIdx]
				selIdx = selIdx - 1
				save() api.render()
			end
		end })
		sec:Button({ Text = "Move Down", Callback = function()
			local list = getList()
			if selIdx >= 1 and selIdx < #list then
				list[selIdx], list[selIdx + 1] = list[selIdx + 1], list[selIdx]
				selIdx = selIdx + 1
				save() api.render()
			end
		end })
		if resetFn then
			sec:Button({ Text = "Reset Default Order", Callback = function() resetFn() save() api.render() end })
		end
		api.render()
		return api
	end

	uiRefs.syncToggles = function()
		for key, list in pairs(toggleRefs) do
			local want = state[key] == true
			for _, c in ipairs(list) do
				local okG, cur = pcall(c.Get)
				if okG and cur ~= want then pcall(c.Set, c, want, true) end
			end
		end
	end
	uiRefs.refreshDynamic = function()
		for _, f in ipairs(dyn) do pcall(f) end
	end

	-- ---------- status HUD for AFK stats (separate gui, stays visible during black screen) ----------
	local parentGui = PlayerGui
	do
		local okH, hui = pcall(function() return gethui and gethui() end)
		if okH and typeof(hui) == "Instance" then parentGui = hui end
	end
	do
		local hud = Instance.new("ScreenGui")
		hud.Name = "ZckAfkStatsHud"
		hud.ResetOnSpawn = false
		hud.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		if not pcall(function() hud.Parent = parentGui end) or not hud.Parent then hud.Parent = PlayerGui end
		uiRefs.hudGui = hud
		local f = Instance.new("Frame", hud)
		f.Name = "ZckAfkStatsHudFrame"
		f.Position = UDim2.new(0, 18, 1, -134)
		f.Size = UDim2.fromOffset(270, 116)
		f.BackgroundTransparency = 1
		f.Visible = false
		uiRefs.afkStatsHud = f
		local l = Instance.new("TextLabel", f)
		l.Size, l.BackgroundTransparency = UDim2.new(1, 0, 1, 0), 1
		l.Text, l.TextColor3, l.Font, l.TextSize = "AFK Time: 00:00:00\nGems: +0\nGold: +0\nRaid Medals: +0", Color3.new(1, 1, 1), Enum.Font.GothamBold, 15
		l.TextWrapped, l.TextXAlignment, l.TextYAlignment, l.TextStrokeTransparency = true, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, 0.25
		uiRefs.afkStatsHudLbl = l
	end

	-- ---------- tabs ----------
	win:AddGroup("Anime Champions X")
	local tFarm    = win:AddTab("Farm", "Combat")
	local tBoss    = win:AddTab("Boss & Chests", "Boss")
	local tQuests  = win:AddTab("Quests", "Quests")
	local tWorld   = win:AddTab("World", "World")
	local tRewards = win:AddTab("Rewards", "Rewards")
	local tSummon  = win:AddTab("Summon", "Summon")
	local tRaids   = win:AddTab("Raids", "Raids")
	local tTower   = win:AddTab("Tower & Stage", "Tower")
	local tServer  = win:AddTab("Server", "Server")
	local tConfig  = win:AddTab("Config", "Config")
	local tAfk     = win:AddTab("AFK Bot", "AFK")
	local tHook    = win:AddTab("Webhook", "Webhook")

	local function stopFarmCleanup(on)
		if not on then
			cancelActiveTween() state.currentTarget = nil state.clickedTarget = nil retreatUnits()
			statusBadge.Text = "  Idle"
		end
	end

	-- Farm
	do
		local st = tFarm:Section("Status", "Left")
		local stApi = st:Label("Status: Idle")
		statusBadge = setmetatable({ _t = "Idle" }, {
			__index = function(t, k) if k == "Text" then return rawget(t, "_t") end end,
			__newindex = function(t, k, v)
				if k == "Text" then
					local s = tostring(v):gsub("^%s+", "")
					rawset(t, "_t", s)
					pcall(stApi.Set, stApi, "Status: " .. esc(s))
				end
			end,
		})
		btn(st, "Items Bag (open / close)", function() task.spawn(state.openItemsBag) end)

		local mf = tFarm:Section("Mob Farm", "Left")
		tog(mf, "Auto Farm", "autoFarm", nil, stopFarmCleanup)
		uiRefs.enemyDropdown = multi(mf, "Enemies", scanEnemyChoices, state.selectedEnemies, { dynamic = true, bulk = true })
		stateSingle(mf, "World", getWorldChoices, "farmWorld", { dynamic = true })
		stateSingle(mf, "Nearest", function() return CHOICES.RANGE end, "maxRange")
		stateSingle(mf, "Move", function() return CHOICES.MOVE end, "moveMode")
		stateSingle(mf, "Speed", function() return CHOICES.SPEED end, "tweenSpeed")
		uiRefs.questPreviewLbl = labelProxy(mf:Label("Quest: (none detected)"))

		local ab = tFarm:Section("Abilities & Combat", "Right")
		tog(ab, "Left-Click Attack", "autoClick")
		tog(ab, "Auto Abilities", "autoAbilities")
		multi(ab, "Ability Slots", getAbilitySlotChoices, {
			is = function(v) return state.abilitySlots[v] == true end,
			set = function(v, on) state.abilitySlots[v] = on end,
		}, { bulk = true })
		stateSingle(ab, "Cast Delay", function() return CHOICES.ABILITY_INTERVAL end, "abilityInterval")
		tog(ab, "Quest Priority Mode", "questPriority")
		tog(ab, "Auto World Travel", "autoWorldTravel")
		tog(ab, "Retreat on Stop", "autoRetreatOnStop")
		tog(ab, "Prioritize Spirit User", "prioritizeOverworldBoss")
		tog(ab, "Server Hop (Spirit User)", "hopForMiniBoss")
	end

	-- Boss & Chests
	do
		local b = tBoss:Section("Overworld Boss", "Left")
		tog(b, "Auto Overworld Boss", "autoBoss", nil, function(on)
			if not on then cancelActiveTween() retreatUnits() statusBadge.Text = "  Idle" end
		end)
		stateSingle(b, "Boss World", getWorldChoices, "bossWorld", { dynamic = true })
		btn(b, "Run Boss Cycle Now", function() task.spawn(runOverworldBossCycle, statusBadge) end, true)
		uiRefs.bossCooldownLabel = labelProxy(b:Label("Cooldown: Ready!"))

		local c = tBoss:Section("Gate & Chests", "Right")
		tog(c, "Auto Repair Gate", "autoRepairGate")
		tog(c, "Auto Challenge Boss", "autoChallengeBoss")
		tog(c, "Auto Open Boss Chest", "autoOpenChest")
		tog(c, "Auto Open Chests (Anti-Robux)", "autoOpenChests")
		tog(c, "Optional Key Chests (Safe)", "openKeyChests")
		btn(c, "Open Eligible Chests Now", function()
			task.spawn(function()
				local n = openEligibleChests(resolveWorldName(state.farmWorld), state.openKeyChests, statusBadge)
				if n == 0 then statusBadge.Text = "  Chests: None ready (Robux guarded)" end
			end)
		end, true)
	end

	-- Quests
	do
		local l = tQuests:Section("Full Auto Quest", "Left")
		tog(l, "Full Auto Quest", "fullAutoQuest", nil, stopFarmCleanup)
		stateSingle(l, "Quest Map", getWorldChoices, "questMap", { dynamic = true })
		multi(l, "Questlines", scanQuestlineChoices, state.selectedQuestlines, { dynamic = true, bulk = true })
		btn(l, "Get / Turn-In Quests Now", function() task.spawn(runAutoGetQuests, statusBadge) end, true)
		tog(l, "Auto Claim Finished Quests", "autoClaimFinishedQuests")
		local selQuestItem = nil
		single(l, "Quest Item", scanQuestItemChoices,
			function() return selQuestItem and selQuestItem.value or nil end,
			function(it) selQuestItem = it end,
			{ dynamic = true, placeholder = "Pick Quest Item" })
		btn(l, "TP to Selected Quest Item", function()
			task.spawn(function()
				local items = scanQuestItemChoices()
				local t = selQuestItem or items[1]
				if t then executeTeleport({ kind = "inst", instance = t.instance, worldId = t.worldId, label = t.label }, statusBadge)
				else statusBadge.Text = "  Quests: No Quest Items spawned" end
			end)
		end)

		local r = tQuests:Section("Quest Sources", "Right")
		tog(r, "Auto Get Quests (NPCs)", "autoGetQuests")
		tog(r, "Include Daily Quests", "includeDailyQuests")
		tog(r, "Include Weekly Quests", "includeWeeklyQuests")
		tog(r, "Include Stage Quests", "includeStageQuests")
		tog(r, "Auto NPC Travel", "autoNpcTravel")
		r:Label("Checks QuestTracker first; if none accepted, travels to NPCs. Supports kill, collect, find, meet NPC, repair, boss and daily/weekly/stage quests.")
	end

	-- World
	do
		local tp = tWorld:Section("Teleports", "Left")
		local selTp = nil
		local destApi
		single(tp, "TP Group", function() return CHOICES.TP_CATEGORY end,
			function() return state.tpCategory end,
			function(it) state.tpCategory = it.value selTp = nil if destApi then destApi.refresh() end end)
		destApi = single(tp, "Location", function() return getTeleportDestinations(state.tpCategory) end,
			function() return selTp and selTp.value or nil end,
			function(it) selTp = it end,
			{ placeholder = "Select Location" })
		btn(tp, "Instant Teleport Now", function() task.spawn(executeTeleport, selTp, statusBadge) end, true)
		uiRefs.worldInfoLbl = labelProxy(tp:Label("World: -\nMode: -"))

		local m = tWorld:Section("Auto Merchants", "Right")
		tog(m, "Auto Buy Merchants", "autoBuyMerchants")
		multi(m, "Merchants", function() return CHOICES.MERCHANT_CURRENCY end, state.selectedMerchants, { bulk = true })
		multi(m, "Offer Items", getMerchantItemChoices, state.selectedMerchantItems, { dynamic = true, bulk = true })
		btn(m, "Buy Affordable Offers Now", function() task.spawn(runAutoBuyMerchants, statusBadge, true) end, true)
		uiRefs.merchBalanceLbl = labelProxy(m:Label("Gold: 0 | Medals: 0"))
	end

	-- Rewards
	do
		local r = tRewards:Section("Auto Rewards", "Left")
		tog(r, "Auto Claim Rewards", "autoClaimRewards")
		multi(r, "Sources", function() return CHOICES.REWARD_SOURCE end, state.rewardSources, { bulk = true })
		btn(r, "Claim All Selected Now", function() task.spawn(runAutoClaimRewards, statusBadge, true) end, true)
		r:Label("Daily Bonus, Milestones, Season Pass, Countdown Pack, Free Store Claims, Discoveries and optional gifts (off by default to protect F2P status).")

		local c = tRewards:Section("Code Redeemer", "Right")
		local codeText = ""
		local codeBox = c:TextBox({ Text = "Codes (single, or many separated by newline / comma)", Default = "", Placeholder = "CODE1, CODE2...",
			Callback = function(v) codeText = tostring(v or "") end })
		local codeRes = labelProxy(c:Label("Ready to redeem"))
		btn(c, "Redeem Code(s)", function() task.spawn(redeemCodesBatch, codeText, statusBadge, codeRes) end, true)
		btn(c, "Clear", function() codeText = "" pcall(codeBox.Set, codeBox, "") codeRes.Text = "Cleared" end)
	end

	-- Summon
	do
		local l = tSummon:Section("Fast Auto Summon", "Left")
		tog(l, "Fast Auto Summon", "autoSummon")
		stateSingle(l, "Banner", getBannerChoices, "summonBanner", { dynamic = true })
		stateSingle(l, "Pull Count", function() return CHOICES.PULL_COUNT end, "summonCount")
		stateSingle(l, "Booster", function() return CHOICES.BOOSTER end, "summonBooster")
		stateSingle(l, "Delay", function() return CHOICES.PULL_DELAY end, "summonDelay")
		multi(l, "Stop At", getBannerPoolChoices, state.stopSummonTargets, { dynamic = true, bulk = true })
		uiRefs.summonGemsLbl = labelProxy(l:Label("Gems: 0 | Units: 0"))

		local r = tSummon:Section("Summon Options", "Right")
		tog(r, "Skip Summon Animation", "skipAnimation")
		tog(r, "Auto-Lock Mythic/Secret/Shiny", "autoLockHigh")
		tog(r, "Auto-Dismantle Rarities", "autoDismantle")
		multi(r, "Dismantle", getRarityChoices, state.dismantleRarities, { bulk = true })
		btn(r, "Pull Once Now", function() task.spawn(runOneSummon, statusBadge) end, true)
	end

	-- Raids
	do
		local l = tRaids:Section("Raid", "Left")
		tog(l, "Auto Raid", "autoRaid")
		stateSingle(l, "Raid", getRaidChoices, "raidBaseId", { dynamic = true })
		stateSingle(l, "Tier", getRaidTierChoices, "raidTier", { dynamic = true })
		tog(l, "Farm Other on Raid Wait", "raidWaitFallbackFarm")
		uiRefs.raidCooldownLbl = labelProxy(l:Label("Raid Status: Ready"))

		local r = tRaids:Section("Raid Options", "Right")
		tog(r, "Auto-Start Raid Lobby", "raidAutoStart")
		tog(r, "Auto-Engage Waves & TP", "raidAutoEngage")
		tog(r, "Auto-Vote Boons (Priority)", "autoVoteBoons")
		tog(r, "Auto-Ready Next Stage", "autoReadyNextStage")
		tog(r, "Auto Open Raid Chests", "autoOpenChests", nil, function(v) state.autoOpenChest = v end)
		tog(r, "Open Big / Key Chests", "openKeyChests")

		local b = tRaids:Section("Boon Priority (#1 = top)", "Left")
		uiRefs.boonReorder = reorder(b, "Boon", function() return state.boonPriority end,
			function(bid)
				local d = RaidRunConfig and RaidRunConfig.getBoon and RaidRunConfig.getBoon(bid)
				return string.format("%s (%s)", tostring((d and d.name) or bid), tostring(bid))
			end,
			function() state.boonPriority = getDefaultBoonPriority() end)
	end

	-- Tower & Stage
	do
		local t = tTower:Section("Tower", "Left")
		tog(t, "Auto Tower", "autoTower")
		stateSingle(t, "Tower", function() return CHOICES.TOWER_TYPE end, "towerId")
		tog(t, "Auto-Start Tower", "towerAutoStart")
		tog(t, "Auto-Engage Waves & TP", "towerAutoEngage")
		tog(t, "Auto-Claim On Result", "towerAutoClaim")

		local s = tTower:Section("Raid (Quest) Stage", "Right")
		tog(s, "Raid(Quest)", "autoStage")
		stateSingle(s, "Mission", getStageMissionChoices, "stageMissionId", { dynamic = true })
		stateSingle(s, "End Vote", function() return CHOICES.AFTER_MATCH_VOTE end, "afterMatchVote")
		tog(s, "Auto-Start Raid(Quest) Lobby", "stageAutoStart")
		tog(s, "Auto-Engage Waves & TP", "stageAutoEngage")
		tog(s, "Auto-Skip Cutscenes", "autoSkipCutscenes")
	end

	-- Server
	do
		local l = tServer:Section("Return Server", "Left")
		stateSingle(l, "Return To", function() return CHOICES.RETURN_SERVER_MODE end, "returnServerMode")
		tog(l, "Auto Return After Match", "autoReturnPostRun")
		btn(l, "Save Current Server as Private", function()
			state.savedServerPlaceId = game.PlaceId state.savedServerJobId = game.JobId saveConfig()
			statusBadge.Text = "  Saved current server!"
		end, true)
		btn(l, "Return to Picked Server Now", function()
			if not returnToCustomServer(statusBadge) then statusBadge.Text = "  No custom server saved" end
		end)
		local r = tServer:Section("Server Info", "Right")
		uiRefs.serverInfoLbl = labelProxy(r:Label("Current Job: -\nPre-Run Job: -\nSaved Private: -"))
	end

	-- Config
	do
		local g = tConfig:Section("General", "Left")
		tog(g, "Auto Execute on Teleport", "autoExecuteOnTeleport", nil, function(v)
			syncAutoExecuteSetup()
			statusBadge.Text = v and "  Auto-Execute Enabled" or "  Auto-Execute Disabled"
		end)
		btn(g, "Save All Settings Now", function()
			local ok, err = saveConfig()
			statusBadge.Text = ok and "  Config saved!" or ("  Save error: " .. tostring(err))
		end, true)
		btn(g, "Queue Teleport Reload Now", function()
			statusBadge.Text = queueTeleportReload() and "  Queued reload!" or "  queue_on_teleport unavailable"
		end)
		btn(g, "Unload Hub", function() shutdownHub(true) end)
		g:Label("Auto Execute stores settings in ACXStudio/config.json and resumes active farms, raids, AFK stats and priority order across teleports. UI scale and theme are in the Settings tab.")

		local p = tConfig:Section("Task Priority (#1 = top)", "Right")
		uiRefs.taskReorder = reorder(p, "Task", function() return state.taskPriority end,
			function(tid)
				local n = (state.TASK_META and state.TASK_META[tid]) or tid
				return string.format("%s  [%s]", tostring(n), state[tid] and "ON" or "OFF")
			end)
	end

	-- AFK Bot
	do
		local l = tAfk:Section("AFK Bot", "Left")
		tog(l, "Black Screen (Disable 3D Render)", "afkBlackScreen", nil, function(v)
			state.applyAfkBlackScreen(v)
			statusBadge.Text = v and "  AFK Black Screen: ON" or "  AFK Black Screen: OFF"
		end)
		btn(l, "Reset AFK Stats", function() state.resetAfkStats() statusBadge.Text = "  AFK Stats Reset!" end)
		l:Label("Disables 3D rendering and hides game UIs while keeping AFK stats visible to save CPU/GPU across multiple Roblox tabs. AFK time and farmed Gems / Gold / Raid Medals stay saved across server hops.")
		local r = tAfk:Section("AFK Stats", "Right")
		uiRefs.afkBotSummaryLbl = labelProxy(r:Label("AFK Time: 00:00:00\nGems Farmed: +0\nGold Farmed: +0\nRaid Medals: +0"))
	end

	-- Webhook
	do
		local l = tHook:Section("Discord Webhook", "Left")
		tog(l, "Auto Send Webhook (5m)", "webhookEnabled", nil, function(v)
			statusBadge.Text = v and "  Webhook Auto-Send: ON" or "  Webhook Auto-Send: OFF"
		end)
		local url = tostring(state.webhookUrl or "")
		local box = l:TextBox({ Text = "Discord Webhook URL", Default = url, Placeholder = "https://discord.com/api/webhooks/...",
			Callback = function(v)
				state.webhookUrl = (tostring(v or ""):gsub("^%s+", ""):gsub("%s+$", ""))
				save()
			end })
		btn(l, "Save Webhook URL", function() saveConfig() statusBadge.Text = "  Webhook URL saved!" end, true)
		btn(l, "Test Webhook Now", function() task.spawn(function() state.sendDiscordWebhook(true) end) end)
		l:Label("Sends an embed every 5 minutes with Player, World/Mode, Gems, Gold, Raid Medals, Trait Tokens and AFK stats. Paste the URL, press Enter, then Save.")
		local r = tHook:Section("Webhook Status", "Right")
		uiRefs.webhookStatusLbl = labelProxy(r:Label("Webhook: OFF\nNext Send: -\nLast Status: Ready"))
	end

	-- AFK / webhook logic (unchanged from the original)
]==]

local UI_TAIL = [==[
end -- do (Zentynal UI)

-- Live Refresh
updateLiveLabels = function()
	if state.updateAfkStats then state.updateAfkStats() end
	if Window and Window._open == false then return end
	local ok, err = pcall(function()
		if uiRefs.syncToggles then uiRefs.syncToggles() end
		if os.clock() - (uiRefs.lastDyn or 0) > 6 then
			uiRefs.lastDyn = os.clock()
			uiRefs.refreshDynamic()
		end
		if uiRefs.taskReorder then uiRefs.taskReorder.tick() end
		if uiRefs.boonReorder then uiRefs.boonReorder.tick() end
		if uiRefs.webhookStatusLbl then
			local remWh = math.max(0, (state.webhookInterval or 300) - (os.time() - (tonumber(state.lastWebhookUnix) or 0)))
			uiRefs.webhookStatusLbl.Text = string.format(
				"Auto Send (5m): %s\nNext Send: %s\nLast Status: %s\n\nIncludes: Player, World & Gamemode, Gems, Gold, Raid Medals, Tokens, AFK Time & Farmed Totals",
				state.webhookEnabled and "ON" or "OFF",
				state.webhookEnabled and string.format("%d:%02d", math.floor(remWh / 60), remWh % 60) or "-",
				tostring(state.webhookLastStatus or "Ready")
			)
		end
		local objs = parseQuestObjectives()
		uiRefs.questPreviewLbl.Text = #objs > 0 and ("Quest: " .. objs[1].text) or "Quest: (none detected)"
		local rem = state.bossCooldownEnd - os.clock()
		uiRefs.bossCooldownLabel.Text = rem > 0 and ("Cooldown: " .. formatSeconds(rem)) or "Cooldown: Ready!"
		uiRefs.worldInfoLbl.Text = string.format("World: %s\nMode: %s\nPlaceId: %d", tostring(LocalPlayer:GetAttribute("OverworldWorldId") or "-"), tostring(workspace:GetAttribute("GamemodeId") or "overworld"), game.PlaceId)
		uiRefs.serverInfoLbl.Text = string.format("Current Place: %d\nCurrent Job: %s\n\nPre-Run Job: %s\n\nSaved Private: %s", game.PlaceId, game.JobId ~= "" and game.JobId:sub(1, 16) .. "..." or "-", state.preRunJobId ~= "" and state.preRunJobId:sub(1, 16) .. "..." or "-", state.savedServerJobId ~= "" and state.savedServerJobId:sub(1, 16) .. "..." or "-")
		local snap = getDataSnapshot()
		if snap then
			local it = snap.Items or {}
			local cnt = 0 for _ in pairs(snap.Champions or {}) do cnt = cnt + 1 end
			uiRefs.summonGemsLbl.Text = string.format("Gems: %d | Units: %d", it.gems or 0, cnt)
			uiRefs.merchBalanceLbl.Text = string.format("Gold: %d\nRaid Medals: %d\nComet Shards: %d\nDefense: %d | Tower: %d", it.gold or 0, it.raid_medal or 0, it.comet_shard or 0, it.defense_crystals or 0, it.tower_coin or 0)
		end
	end)
	if not ok then warn("[ACX UI]", err) end
end

shutdownHub = function(shouldRetreat)
	state.running = false state.autoFarm = false state.fullAutoQuest = false state.autoGetQuests = false
	state.autoBoss = false state.autoSummon = false state.autoTraitReroll = false state.autoStatReroll = false state.autoEquipBestBase = false state.autoRaid = false state.autoStage = false state.autoTower = false
	if state.applyAfkBlackScreen then pcall(state.applyAfkBlackScreen, false) end
	cancelActiveTween() if shouldRetreat then retreatUnits() end
	for _, c in ipairs(state.connections) do pcall(function() c:Disconnect() end) end
	pcall(function() uiRefs.hudGui:Destroy() end)
	pcall(function() Window:Destroy() end)
end
do
	local env = (getgenv and getgenv()) or _G
	env.__ACX_SHUTDOWN = function() shutdownHub(false) end
end

-- Hub settings tab (theme, scale, toggle key) must be added last

updateLiveLabels()

]==]

local full = head .. UI_HEAD .. "\n\n" .. afk .. "\n\n" .. hook .. "\n\n\tHub.AddSettings(win)\n" .. UI_TAIL .. loops

local fn, err = loadstring(full, "=AnimeChampionsX")
if not fn then
	warn("[ACX] Failed to compile: " .. tostring(err))
	return
end
return fn()
