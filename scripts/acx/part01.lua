-- Anime Champions X (Zentynal port) -- part 1: services, game modules, state, persistence
-- This chunk is concatenated with part02..partNN by AnimeChampionX.lua (shared local scope)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CollectionService = game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

do
	local cfgFolder = ReplicatedStorage:FindFirstChild("Config")
	if not (cfgFolder and cfgFolder:FindFirstChild("RaidRun")) then
		return
	end
end

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

do
	local env = (getgenv and getgenv()) or _G
	if type(env.__ACX_SHUTDOWN) == "function" then pcall(env.__ACX_SHUTDOWN) end
end

local function safeRequire(inst)
	if not inst then return nil end
	local ok, res = pcall(require, inst)
	return ok and res or nil
end

local Shared, Config, Client = ReplicatedStorage:FindFirstChild("Shared"), ReplicatedStorage:FindFirstChild("Config"), ReplicatedStorage:FindFirstChild("Client")
local ClientServices = Client and Client:FindFirstChild("services")

local ClientDataService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientDataService"))
local ClientChampionAbilityService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientChampionAbilityService"))
local ClientHubWarpService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientHubWarpService"))
local ClientLobbyService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientLobbyService"))
local ClientMatchResultsService = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientMatchResultsService"))
local TraitDefs = safeRequire(Shared and Shared:FindFirstChild("TraitDefs"))
local CharacterDefs = safeRequire(Shared and Shared:FindFirstChild("CharacterDefs"))
local ItemDefs = safeRequire(Shared and Shared:FindFirstChild("ItemDefs"))
local BannerRules = safeRequire(Shared and Shared:FindFirstChild("BannerRules"))
local ChampionRanking = safeRequire(Shared and Shared:FindFirstChild("ChampionRanking"))
local ChampionLevelCap = safeRequire(Shared and Shared:FindFirstChild("ChampionLevelCap"))
local HubWarpShared = safeRequire(Shared and Shared:FindFirstChild("HubWarp"))
local ChestClaimants = safeRequire(Shared and Shared:FindFirstChild("ChestClaimants"))
local QuestLogic = safeRequire(Shared and Shared:FindFirstChild("QuestLogic"))
local BannerConfig = safeRequire(Config and Config:FindFirstChild("BannerConfig"))
local RarityConfig = safeRequire(Config and Config:FindFirstChild("RarityConfig"))
local LevelConfig = safeRequire(Config and Config:FindFirstChild("LevelConfig"))
local EquipSlotsConfig = safeRequire(Config and Config:FindFirstChild("EquipSlotsConfig"))
local QuestsConfig = safeRequire(Config and Config:FindFirstChild("Quests"))
local MerchantCatalog = safeRequire(Config and Config:FindFirstChild("MerchantCatalog"))
local RaidRunConfig = safeRequire(Config and Config:FindFirstChild("RaidRun"))
local MissionsConfig = safeRequire(Config and Config:FindFirstChild("Missions"))
local OverworldMode = safeRequire(Config and Config:FindFirstChild("OverworldMode"))

local ECS = {
	world = safeRequire(Shared and Shared:FindFirstChild("ecs") and Shared.ecs:FindFirstChild("world")),
	Components = safeRequire(Shared and Shared:FindFirstChild("Components")),
	TeamUtils = safeRequire(Shared and Shared:FindFirstChild("utils") and Shared.utils:FindFirstChild("TeamUtils")),
	Packs = safeRequire(Shared and Shared:FindFirstChild("combat") and Shared.combat:FindFirstChild("Packs")),
	replicator = safeRequire(Client and Client:FindFirstChild("replicator")),
	HostileFocus = safeRequire(Client and Client:FindFirstChild("HostileFocus")),
}

local function getLocalPlayerEcsEntity()
	if not ECS.world or not ECS.Components or not ECS.Components.Player then return nil end
	for e, p in ECS.world:query(ECS.Components.Player):iter() do
		if p == LocalPlayer then return e end
	end
	return nil
end

local function scanEcsUnits()
	local hostiles, champions, packByModel, sealedHostiles = {}, {}, {}, {}
	if not ECS.world or not ECS.Components or not ECS.Components.CharacterModel or not ECS.Components.Team then
		return hostiles, champions, packByModel, sealedHostiles
	end
	local lpEnt = getLocalPlayerEcsEntity()
	for e, mdl in ECS.world:query(ECS.Components.CharacterModel):with(ECS.Components.Team):iter() do
		local sealed = ECS.Components.Sealed and ECS.world:has(e, ECS.Components.Sealed)
		local targetable = ECS.Components.Targetable and ECS.world:has(e, ECS.Components.Targetable)
		local isHostile = lpEnt and ECS.TeamUtils and ECS.TeamUtils.areEntitiesHostile and ECS.TeamUtils.areEntitiesHostile(lpEnt, e)
		if isHostile then
			if targetable and not sealed then
				hostiles[mdl] = e
				if ECS.Packs and ECS.Packs.packOf then packByModel[mdl] = ECS.Packs.packOf(e) end
			else
				sealedHostiles[mdl] = true
			end
		else
			champions[mdl] = e
		end
	end
	return hostiles, champions, packByModel, sealedHostiles
end

-- Exclude all Champion models (your own & other players') from enemy & drop targeting
local CHAMPION_MODEL_NAMES = {}
if CharacterDefs and CharacterDefs.ids then
	local okIds, ids = pcall(CharacterDefs.ids)
	if okIds and type(ids) == "table" then
		for _, cid in ipairs(ids) do
			CHAMPION_MODEL_NAMES[cid] = true
			local okD, def = pcall(CharacterDefs.get, cid)
			if okD and type(def) == "table" and def.shinyModel then CHAMPION_MODEL_NAMES[def.shinyModel] = true end
		end
	end
end

local function isChampionModel(model)
	if not model then return false end
	local hostiles, champions = scanEcsUnits()
	if hostiles[model] then return false end
	if champions[model] then return true end
	return CHAMPION_MODEL_NAMES[model.Name] == true
end

local function getDataSnapshot()
	if not ClientDataService or not ClientDataService.GetStore then return nil end
	local ok, store = pcall(ClientDataService.GetStore)
	if not ok or not store then return nil end
	local okG, snap = pcall(function() return store:get() end)
	return okG and snap or nil
end

local function getDefaultBoonPriority()
	local order = {}
	if RaidRunConfig and RaidRunConfig.getBoonIds then
		local ok, ids = pcall(RaidRunConfig.getBoonIds)
		if ok and type(ids) == "table" then
			for _, id in ipairs(ids) do table.insert(order, id) end
		end
	end
	if #order == 0 then
		order = { "second_wind", "giant_slayer", "showdown", "grievous_wounds", "double_dose", "no_respite", "killer_instinct", "mend", "overload", "quickcast", "elemental_fury", "hold_the_line", "shatter", "deadeye", "finisher", "behind_the_shield", "triage" }
	end
	return order
end

local CHOICES = {
	RANGE = { {label="Unlimited",value=0}, {label="Nearest 50",value=50}, {label="Nearest 100",value=100}, {label="Nearest 250",value=250}, {label="Nearest 500",value=500} },
	MOVE = { {label="Tween (Smooth)",value="Tween"}, {label="Instant TP",value="Instant"} },
	SPEED = { {label="Slow (45)",value=45}, {label="Normal (90)",value=90}, {label="Fast (140)",value=140}, {label="Turbo (220)",value=220} },
	ABILITY_INTERVAL = { {label="250 ms",value=0.25}, {label="500 ms",value=0.5}, {label="1.0 s",value=1.0}, {label="1.5 s",value=1.5}, {label="2.0 s",value=2.0}, {label="3.0 s",value=3.0}, {label="5.0 s",value=5.0} },
	PULL_COUNT = { {label="1x Pull",value=1}, {label="5x Pull",value=5}, {label="10x Pull",value=10}, {label="15x Pull",value=15}, {label="20x Pull",value=20}, {label="25x Pull",value=25}, {label="30x Pull",value=30}, {label="40x Pull",value=40}, {label="50x Pull",value=50} },
	PULL_DELAY = { {label="100 ms (Max)",value=0.1}, {label="200 ms",value=0.2}, {label="350 ms",value=0.35}, {label="600 ms",value=0.6} },
	BOOSTER = { {label="None",value="none"}, {label="Luck Booster",value="luck_booster"}, {label="Super Luck Booster",value="super_luck_booster"}, {label="Ultra Luck Booster",value="ultra_luck_booster"} },
	TP_CATEGORY = { {label="Worlds",value="Worlds"}, {label="Champion City Hub",value="Hub"}, {label="NPCs",value="NPCs"}, {label="Boss Gates",value="BossGates"}, {label="Banners",value="Banners"}, {label="Merchants",value="Merchants"}, {label="Machines",value="Machines"} },
	MERCHANT_CURRENCY = { {label="Gold (Gold Merchant)",value="GoldMerchant"}, {label="Raid Medals (Raid Merchant)",value="RaidMerchant"}, {label="Comet Shards (Shard Merchant)",value="ShardMerchant"}, {label="Defense Crystals (Defense Merchant)",value="DefenseMerchant"}, {label="Tower Coins (Tower Merchant)",value="TowerMerchant"} },
	TOWER_TYPE = { {label="Infinite Tower",value="infinite"}, {label="Elemental Tower",value="elemental"} },
	REWARD_SOURCE = { {label="Daily Bonus",value="daily_bonus"}, {label="Milestones",value="milestones"}, {label="Season Pass",value="season_pass"}, {label="Countdown Pack",value="countdown_pack"}, {label="Free Store Claims",value="free_store"}, {label="Discoveries",value="discoveries"}, {label="Optional Gifts (Removes F2P)",value="gifts"} },
	AFTER_MATCH_VOTE = { {label="Retry",value="retry"}, {label="Next",value="next"}, {label="Return to Lobby",value="lobby"} },
	RETURN_SERVER_MODE = { {label="Lobby (Normal)",value="lobby"}, {label="Previous Server Before Run",value="previous"}, {label="Saved Private Server",value="saved"} },
	SLOT_KEYCODES = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine, Enum.KeyCode.Zero },
	FALLBACK_RAIDS = {
		{ label = "Marines", value = "marines" },
		{ label = "Ant Hive", value = "ant_hive" },
		{ label = "Fire Clan", value = "fire_clan" },
		{ label = "Curse City", value = "curse_city" },
	},
	FALLBACK_BANNERS = {
		{ id = "alien", name = "First King" },
		{ id = "pirate", name = "Fire Devil" },
		{ id = "ninja", name = "Wood Sage" },
		{ id = "city", name = "Solo Hunter" },
		{ id = "ant", name = "Special Grade" },
	},
	FALLBACK_MISSIONS = {
		{ label = "Save the Scout [alien]", value = "alien_rescue" },
		{ label = "Corner the General [alien]", value = "alien_corner" },
		{ label = "The Stockade Keys [pirate]", value = "pirate_lieutenant" },
		{ label = "Jailbreak [pirate]", value = "pirate_jailbreak" },
		{ label = "The Dig [pirate]", value = "pirate_cove" },
		{ label = "The Sealed Spire [ninja]", value = "ninja_spire" },
		{ label = "Put Out the Fires [ninja]", value = "ninja_fire_clan" },
		{ label = "Thunder Road [ninja]", value = "ninja_lightning_clan" },
		{ label = "Into the Dunes [ninja]", value = "ninja_sand_clan" },
		{ label = "The Water Hideout [ninja]", value = "ninja_water_clan" },
		{ label = "Deeper Dig [ninja]", value = "pirate_deeper_dig" },
		{ label = "The Quiet Veil [city]", value = "city_quiet_veil" },
		{ label = "The Deep Veil [city]", value = "city_deep_veil" },
		{ label = "The Chase [city]", value = "city_veil_chase" },
		{ label = "Lesson: The Chant [city]", value = "city_drill_chant" },
		{ label = "Lesson: The Wall [city]", value = "city_drill_wall" },
		{ label = "Lesson: The Nest [city]", value = "city_nest" },
		{ label = "The Exam [city]", value = "city_exam" },
		{ label = "Deeper Still [city]", value = "pirate_deeper_still" },
		{ label = "The Bottom [city]", value = "pirate_the_bottom" },
		{ label = "Scout the Palace [ant]", value = "ant_scout" },
		{ label = "The First Rift [ant]", value = "ant_first_rift" },
		{ label = "The Second Rift [ant]", value = "ant_second_rift" },
		{ label = "The Last Rift [ant]", value = "ant_last_rift" },
	},
}

local state = {
	running = true, activeTab = "Farm", farmSubTab = "Combat", raidsSubTab = "Raid",
	autoFarm = false, autoClick = true, autoAbilities = false,
	abilitySlots = { [1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=false,[8]=false,[9]=false,[10]=false },
	questPriority = false, prioritizeOverworldBoss = true, hopForMiniBoss = false, lastServerHop = 0, scriptLoadedAt = os.clock(), visitedHopServers = {}, moveMode = "Tween", autoWorldTravel = true, autoRetreatOnStop = true,
	farmWorld = "Current", maxRange = 0, tweenSpeed = 90, offsetZ = 6, offsetY = 0, engageRange = 18,
	abilityInterval = 1.0, lastAbilityTime = 0, lastTravelAttempt = 0, selectedEnemies = {},
	activeTween = nil, currentTarget = nil, clickedTarget = nil,
	autoOpenChests = false, openKeyChests = false, lastChestCheck = 0,
	autoGetQuests = false, fullAutoQuest = false, includeDailyQuests = false, includeWeeklyQuests = true, includeStageQuests = false,
	autoClaimFinishedQuests = true, autoNpcTravel = true, questMap = "Current", selectedQuestlines = {},
	questCheckInterval = 12, lastQuestCheck = 0, lastClaimQuestCheck = 0, isDoingQuestAction = false,
	autoBoss = false, bossWorld = "Current", autoRepairGate = true, autoChallengeBoss = true, autoOpenChest = true,
	bossCooldownEnd = 0, isDoingBossRun = false,
	tpCategory = "Worlds", autoBuyMerchants = false,
	selectedMerchants = { GoldMerchant=false, RaidMerchant=false, ShardMerchant=false, DefenseMerchant=false, TowerMerchant=false },
	selectedMerchantItems = {}, lastMerchantCheck = 0,
	autoClaimRewards = false,
	rewardSources = { daily_bonus=true, milestones=true, season_pass=true, countdown_pack=true, free_store=true, discoveries=true, gifts=false },
	lastRewardCheck = 0,
	autoSummon = false, summonBanner = "alien", summonCount = 10, summonBooster = "none", summonDelay = 0.1,
	skipAnimation = true, stopSummonTargets = {}, autoLockHigh = true, autoDismantle = false,
	dismantleRarities = { Common=true, Rare=true }, lastSummonTime = 0,
	autoEquipBestBase = false, lastEquipCheck = 0,
	autoRaid = false, raidBaseId = "offered", raidTier = 1, raidAutoStart = true, raidAutoEngage = true,
	autoVoteBoons = true, autoReadyNextStage = true, boonPriority = getDefaultBoonPriority(),
	lastRaidAction = 0, lastIntermissionVoted = "", raidCooldownEnd = 0, raidCooldownUnixEnd = 0, raidWaitFallbackFarm = true, raidWaitWarped = false,
	taskPriority = { "autoRaid", "autoStage", "autoTower", "autoBoss", "fullAutoQuest", "autoFarm" },
	TASK_META = {
		autoRaid = "Auto Raid",
		autoStage = "Raid(Quest)",
		autoTower = "Auto Tower",
		autoBoss = "Auto Overworld Boss",
		fullAutoQuest = "Full Auto Quest",
		autoFarm = "Auto Farm",
	},
	autoTower = false, towerId = "infinite", towerAutoStart = true, towerAutoEngage = true, towerAutoClaim = true,
	pendingTowerResult = nil, lastTowerAction = 0,
	autoStage = false, stageMissionId = "alien_rescue", stageAutoStart = true, stageAutoEngage = true,
	autoSkipCutscenes = true, afterMatchVote = "retry", lastCutsceneSkip = 0,
	returnServerMode = "lobby", savedServerPlaceId = 0, savedServerJobId = "", preRunPlaceId = 0, preRunJobId = "",
	pendingPostRunReturn = false, autoReturnPostRun = true, lastReturnAttempt = 0,
	autoExecuteOnTeleport = false, queuedTeleportHook = false, antiAfk = true, connections = {},
	configSubTab = "General", afkBlackScreen = false, afkSessionSeconds = 0,
	afkEarnedGems = 0, afkEarnedGold = 0, afkEarnedMedals = 0,
	afkLastGems = nil, afkLastGold = nil, afkLastMedals = nil,
	afkLastTickAt = 0, afkLastSaveAt = 0, afkHiddenGuis = {},
	webhookEnabled = false, webhookUrl = "", webhookInterval = 300, lastWebhookUnix = 0, webhookSending = false, webhookLastStatus = "Ready",
}

-- Persistence & Auto-Execute on Teleport
local CFG_FOLDER, CFG_PATH = "ZentynalHub", "ZentynalHub/acx_config.json"
local PERSIST_KEYS = {
	"farmSubTab","raidsSubTab","configSubTab","autoFarm","autoClick","autoAbilities","abilitySlots","questPriority","prioritizeOverworldBoss","hopForMiniBoss","moveMode",
	"autoWorldTravel","autoRetreatOnStop","farmWorld","maxRange","tweenSpeed","abilityInterval","selectedEnemies",
	"autoOpenChests","openKeyChests","autoGetQuests","fullAutoQuest","includeDailyQuests","includeWeeklyQuests","includeStageQuests",
	"autoClaimFinishedQuests","autoNpcTravel","questMap","selectedQuestlines","autoBoss","bossWorld","autoRepairGate",
	"autoChallengeBoss","autoOpenChest","selectedMerchants","selectedMerchantItems","autoBuyMerchants",
	"autoClaimRewards","rewardSources","autoSummon","summonBanner","summonCount","summonBooster","summonDelay","skipAnimation",
	"stopSummonTargets","autoLockHigh","autoDismantle","dismantleRarities","autoEquipBestBase",
	"autoRaid","raidBaseId","raidTier","raidAutoStart","raidAutoEngage","raidWaitFallbackFarm","raidCooldownUnixEnd","taskPriority","autoVoteBoons","autoReadyNextStage","boonPriority","antiAfk",
	"autoTower","towerId","towerAutoStart","towerAutoEngage","towerAutoClaim",
	"autoStage","stageMissionId","stageAutoStart","stageAutoEngage","autoSkipCutscenes","afterMatchVote",
	"returnServerMode","savedServerPlaceId","savedServerJobId","preRunPlaceId","preRunJobId","pendingPostRunReturn",
	"autoReturnPostRun","autoExecuteOnTeleport","afkBlackScreen","afkSessionSeconds","afkEarnedGems","afkEarnedGold","afkEarnedMedals","afkLastGems","afkLastGold","afkLastMedals","webhookEnabled","webhookUrl","lastWebhookUnix",
}

local function saveConfig()
	if not writefile then return false, "writefile unavailable" end
	if makefolder then pcall(makefolder, CFG_FOLDER) end
	local out = {}
	if isfile and readfile and isfile(CFG_PATH) then
		local okR, raw = pcall(readfile, CFG_PATH)
		if okR and type(raw) == "string" and raw ~= "" then
			local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
			if okD and type(dec) == "table" then out = dec end
		end
	end
	for _, k in ipairs(PERSIST_KEYS) do out[k] = state[k] end
	local ok, enc = pcall(HttpService.JSONEncode, HttpService, out)
	if not ok then return false, tostring(enc) end
	return pcall(writefile, CFG_PATH, enc)
end

local function loadConfig()
	if not (isfile and readfile and isfile(CFG_PATH)) then return false end
	local okR, raw = pcall(readfile, CFG_PATH)
	if not okR or type(raw) ~= "string" or raw == "" then return false end
	local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
	if not okD or type(dec) ~= "table" then return false end
	for _, k in ipairs(PERSIST_KEYS) do
		if dec[k] ~= nil then state[k] = dec[k] end
	end
	if tonumber(state.raidCooldownUnixEnd) and state.raidCooldownUnixEnd > os.time() then
		state.raidCooldownEnd = os.clock() + (state.raidCooldownUnixEnd - os.time())
	else
		state.raidCooldownUnixEnd = 0
		state.raidCooldownEnd = 0
	end
	if state.syncRaidCooldown then state.syncRaidCooldown(false) end
	if type(state.taskPriority) ~= "table" or #state.taskPriority == 0 then
		state.taskPriority = { "autoRaid", "autoStage", "autoTower", "autoBoss", "fullAutoQuest", "autoFarm" }
	else
		local seenT = {}
		for _, id in ipairs(state.taskPriority) do seenT[id] = true end
		for _, id in ipairs({ "autoRaid", "autoStage", "autoTower", "autoBoss", "fullAutoQuest", "autoFarm" }) do
			if not seenT[id] then table.insert(state.taskPriority, id) end
		end
	end
	if type(state.abilitySlots) == "table" then
		local fixed = {}
		for k, v in pairs(state.abilitySlots) do local n = tonumber(k) if n then fixed[n] = (v == true) end end
		for i = 1, 10 do if fixed[i] == nil then fixed[i] = (i <= 6) end end
		state.abilitySlots = fixed
	end
	if type(state.boonPriority) ~= "table" or #state.boonPriority == 0 then state.boonPriority = getDefaultBoonPriority() end
	return true
end
loadConfig()

function state.restoreIdentity()
	if not state.needsElevatedUi then return end
	if type(getthreadidentity) == "function" and type(setthreadidentity) == "function" then
		if getthreadidentity() < 8 then pcall(setthreadidentity, 8) end
	end
end

-- Anti-AFK (Idled hook + periodic VirtualUser/VIM heartbeat)
do
	local function pulseAntiAfk()
		if not state.antiAfk then return end
		local okVU, vu = pcall(game.GetService, game, "VirtualUser")
		if okVU and vu then
			pcall(function()
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
			end)
		elseif VirtualInputManager then
			pcall(function()
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightControl, false, game)
				task.wait(0.03)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightControl, false, game)
			end)
		end
	end
	table.insert(state.connections, LocalPlayer.Idled:Connect(pulseAntiAfk))
	task.spawn(function()
		while state.running do
			task.wait(120)
			if state.running and state.antiAfk then pulseAntiAfk() end
		end
	end)
end

-- Re-runs the Zentynal loader after a teleport (the loader picks the right game script)
local function queueTeleportReload()
	local qFunc = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
	if not qFunc then return false end
	local env = (getgenv and getgenv()) or _G
	local key = tostring(game.PlaceId) .. ":" .. tostring(game.JobId)
	if env.__ACX_TP_KEY == key then return true end
	env.__ACX_TP_KEY = key
	return pcall(qFunc, [[task.spawn(function()
		repeat task.wait(0.25) until game:IsLoaded()
		local lp = game:GetService("Players").LocalPlayer or game:GetService("Players").PlayerAdded:Wait()
		if not lp.Character then lp.CharacterAdded:Wait() end
		task.wait(1.0)
		local okH, body = pcall(function()
			return game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/loader.lua")
		end)
		if okH and type(body) == "string" and #body > 100 then
			local fn = loadstring(body)
			if fn then pcall(fn) end
		end
	end)]])
end

local function syncAutoExecuteSetup()
	saveConfig()
	if state.autoExecuteOnTeleport and not state.queuedTeleportHook then
		state.queuedTeleportHook = true
		queueTeleportReload()
		table.insert(state.connections, LocalPlayer.OnTeleport:Connect(function()
			saveConfig()
			if state.autoExecuteOnTeleport then queueTeleportReload() end
		end))
	end
end
if state.autoExecuteOnTeleport then task.defer(syncAutoExecuteSetup) end

