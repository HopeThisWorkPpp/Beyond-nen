-- Anime Champions X (Zentynal port) -- part 7: loops
-- Shared UI bridge (the Zentynal UI in part 8 fills these in)
local uiRefs = uiRefs or {}
local statusBadge = statusBadge or { Text = "" }
state.uiTick = state.uiTick or function() end
state.setRaidLabel = state.setRaidLabel or function() end

function state.fastStep()
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
	if state.skipAnimation and state.autoSummon then dismissBannerCutsceneOverlay() end
	if state.towerAutoClaim then state.dismissResourcesGetPopup(statusBadge) end
	if state.autoSummon and (os.clock() - state.lastSummonTime) >= state.summonDelay then state.lastSummonTime = os.clock() runOneSummon(statusBadge) end
	if state.autoTraitReroll and (os.clock() - state.lastTraitTime) >= 0.18 then state.lastTraitTime = os.clock() runTraitRerollStep(statusBadge) end
	if state.autoStatReroll and (os.clock() - state.lastStatTime) >= 0.25 then state.lastStatTime = os.clock() runStatRerollStep(statusBadge) end
	if state.autoEquipBestBase and (os.clock() - state.lastEquipCheck) >= 3.0 then state.lastEquipCheck = os.clock() equipBestBaseStatsAction(statusBadge, true) end
	if state.autoBuyMerchants and (os.clock() - state.lastMerchantCheck) >= 5.0 then state.lastMerchantCheck = os.clock() runAutoBuyMerchants(statusBadge, false) end
	if state.autoClaimRewards and (os.clock() - state.lastRewardCheck) >= 6.0 then state.lastRewardCheck = os.clock() runAutoClaimRewards(statusBadge, false) end
end
task.spawn(function()
	while state.running do
		local okF, errF = xpcall(state.fastStep, debug.traceback)
		if not okF then warn("[ACX FastLoop]", errF) task.wait(0.5) end
		task.wait((state.autoSummon or state.autoTraitReroll or state.autoStatReroll) and 0.05 or 0.25)
	end
end)

local lastUiRefresh = 0
function state.mainStep()
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
	if (os.clock() - lastUiRefresh) >= 1.2 then lastUiRefresh = os.clock() pcall(state.uiTick) end
	if state.updateAfkStats then pcall(state.updateAfkStats) end
	if state.webhookEnabled and not state.webhookSending and type(state.webhookUrl) == "string" and state.webhookUrl:match("^https?://") and (os.time() - (tonumber(state.lastWebhookUnix) or 0)) >= (state.webhookInterval or 300) then
		state.lastWebhookUnix = os.time()
		task.spawn(function() state.sendDiscordWebhook(false) end)
	end
	if state.autoClaimFinishedQuests and (os.clock() - state.lastClaimQuestCheck) >= 2.0 then
		state.lastClaimQuestCheck = os.clock()
		autoClaimFinishedQuestsAction()
	end
	local gm = workspace:GetAttribute("GamemodeId") or "overworld"
	if state.autoRaid or state.autoStage or state.autoTower or (state.fullAutoQuest and state.includeStageQuests) then stepAutoRaidAndStage(statusBadge) end
	if not state.running then return end
	if state.restoreIdentity then state.restoreIdentity() end
	if gm == "overworld" then
		if state.syncRaidCooldown then state.syncRaidCooldown(true) end
		local topTask = state.getActivePriorityTask and state.getActivePriorityTask() or nil
		local raidOnWait = state.autoRaid and (state.raidCooldownEnd or 0) > os.clock()
		if raidOnWait and state.raidWaitFallbackFarm and not state.raidWaitWarped then state.warpToChampionCity(statusBadge) end
		local allowOther = (topTask ~= "autoRaid" and topTask ~= "autoStage" and topTask ~= "autoTower")
		if raidOnWait and state.raidWaitFallbackFarm == false then allowOther = false topTask = nil end
		if raidOnWait then
			local rem = math.max(0, math.ceil(state.raidCooldownEnd - os.clock()))
			state.setRaidLabel(string.format("Raid Wait: %d:%02d%s", math.floor(rem / 60), rem % 60, allowOther and (" -> " .. tostring(topTask or "Idle")) or ""))
		else
			state.setRaidLabel("Raid Status: Ready")
		end
		if allowOther and state.autoOpenChests and not state.isDoingBossRun and not state.isDoingQuestAction and (os.clock() - state.lastChestCheck) >= 2.5 then
			state.lastChestCheck = os.clock() openEligibleChests(resolveWorldName(state.farmWorld), state.openKeyChests, statusBadge)
		end
		if topTask == "autoBoss" and state.autoBoss and not state.isDoingBossRun and not state.isDoingQuestAction and os.clock() >= state.bossCooldownEnd then
			runOverworldBossCycle(statusBadge)
		end
		if allowOther and state.autoGetQuests and not state.isDoingQuestAction and not state.isDoingBossRun and (os.clock() - state.lastQuestCheck) >= state.questCheckInterval then
			state.lastQuestCheck = os.clock() runAutoGetQuests(statusBadge)
		end
	end
	local activeTaskNow = (gm == "overworld" and state.getActivePriorityTask) and state.getActivePriorityTask() or nil
	if gm == "overworld" and (activeTaskNow == "autoFarm" or activeTaskNow == "fullAutoQuest") and (not ((state.autoRaid and (state.raidCooldownEnd or 0) > os.clock()) and state.raidWaitFallbackFarm == false)) and (state.autoFarm or state.fullAutoQuest) and not state.isDoingQuestAction and not state.isDoingBossRun then
		local char, _, hrp = getCharacterParts()
		if char and hrp then
			local activeQKws, activeQWorld, allowAnyMob, skipCombat = nil, nil, false, false
			if state.fullAutoQuest then
				local objs = parseQuestObjectives()
				if #objs == 0 then statusBadge.Text = "  No active quest, talking to NPC..." runAutoGetQuests(statusBadge) skipCombat = true
				else
					for _, o in ipairs(objs) do if o.kind == "turn_in" and executeFullQuestObjective(o, statusBadge) then skipCombat = true break end end
					if not skipCombat then for _, o in ipairs(objs) do if o.kind ~= "combat" and o.kind ~= "turn_in" and (o.kind ~= "stage" or (state.includeStageQuests and not (o.text:lower():find("raid") and not state.autoRaid))) and executeFullQuestObjective(o, statusBadge) then skipCombat = true break end end end
					if not skipCombat then
						for _, o in ipairs(objs) do if o.kind == "combat" or o.kind == "boss" or o.kind == "flag" then local m, _, _, cf = getBestTarget(hrp.Position, o.keywords, false) if m or cf then activeQKws = o.keywords activeQWorld = o.worldId break end end end
						if not activeQKws then for _, o in ipairs(objs) do if o.kind == "combat" or o.kind == "boss" then activeQKws = o.keywords activeQWorld = o.worldId allowAnyMob = o.anyWorldMob == true break end end end
					end
				end
			end
			if not skipCombat then
				local wn = resolveWorldName(state.farmWorld)
				if state.fullAutoQuest and activeQWorld and state.autoWorldTravel then ensureWorldTravel(activeQWorld, statusBadge) wn = activeQWorld
				elseif state.autoFarm and state.autoWorldTravel then ensureWorldTravel(wn, statusBadge) end
				local target, isQ, campF = state.currentTarget, false, nil
				local liveMiniBoss = nil
				if (state.prioritizeOverworldBoss or state.hopForMiniBoss) and state.autoFarm and not state.fullAutoQuest then
					liveMiniBoss = findLiveOverworldCampBoss(wn)
					if liveMiniBoss then
						state.sawMiniBossAt = os.clock()
						state.lastMiniBossTarget = liveMiniBoss
						if target ~= liveMiniBoss then target = nil end
					else
						if state.lastMiniBossTarget and target == state.lastMiniBossTarget then
							target = nil
							state.currentTarget = nil
							state.clickedTarget = nil
							cancelActiveTween()
						end
						state.lastMiniBossTarget = nil
						if state.hopForMiniBoss and (os.clock() - state.scriptLoadedAt) >= 6 then
							if not state.sawMiniBossAt or (os.clock() - state.sawMiniBossAt) >= 6.5 then
								openEligibleChests(wn, state.openKeyChests, statusBadge)
								if hopToNextPublicServer(statusBadge) then skipCombat = true end
							end
						end
					end
				end
				local hostilesNow, _, _, sealedHostiles = scanEcsUnits()
				local hasEcsHostiles = next(hostilesNow) ~= nil
				local targetValid = isEnemyAlive(target) and not sealedHostiles[target] and (not hasEcsHostiles or hostilesNow[target] ~= nil)
				if not skipCombat and not targetValid then
					state.currentTarget = nil state.clickedTarget = nil
					target, _, isQ, campF = getBestTarget(hrp.Position, activeQKws, (not state.fullAutoQuest) or state.autoFarm or allowAnyMob)
					state.currentTarget = target
				end
				if target then
					local tH = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
					if tH then
						local goalCF = CFrame.lookAt((tH.CFrame * CFrame.new(0, state.offsetY, state.offsetZ)).Position, tH.Position)
						local dist = (hrp.Position - tH.Position).Magnitude
						if state.clickedTarget == target and dist > math.max(state.engageRange * 2, 35) then state.clickedTarget = nil end
						if state.clickedTarget ~= target then
							statusBadge.Text = string.format("  %sMoving: %s (%.1f)", isQ and "[Quest] " or "", target.Name, dist)
							moveToCFrame(hrp, goalCF, false)
							if dist <= state.engageRange or state.moveMode == "Instant" then
								cancelActiveTween()
								engageEnemyModel(target, tH)
								state.clickedTarget = target
							elseif dist <= 100 then
								engageEnemyModel(target, tH)
							end
						else
							statusBadge.Text = string.format("  Waiting for %s to die...", target.Name)
							engageEnemyModel(target, tH)
							if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
						end
					end
				elseif campF then
					statusBadge.Text = string.format("  [Quest] Moving to camp: %s", campF.campName)
					moveToCFrame(hrp, CFrame.new(campF.position + Vector3.new(0, 0, 6)), false)
				else
					cancelActiveTween()
					statusBadge.Text = state.fullAutoQuest and "  Quest target not found" or "  No matching enemies in filter"
				end
			end
		else cancelActiveTween() statusBadge.Text = "  Waiting for character..." end
	end
end
task.spawn(function()
	while state.running do
		local okM, errM = xpcall(state.mainStep, debug.traceback)
		if not okM then warn("[ACX MainLoop]", errM) task.wait(0.5) end
		task.wait(0.15)
	end
end)

-- Shutdown hook (used by UI close + auto-exec re-run)
local function shutdownHub(shouldRetreat)
	state.running = false state.autoFarm = false state.fullAutoQuest = false state.autoGetQuests = false
	state.autoBoss = false state.autoSummon = false state.autoTraitReroll = false state.autoStatReroll = false state.autoEquipBestBase = false state.autoRaid = false state.autoStage = false state.autoTower = false
	if state.applyAfkBlackScreen then pcall(state.applyAfkBlackScreen, false) end
	cancelActiveTween()
	if shouldRetreat then retreatUnits() end
	for _, c in ipairs(state.connections) do pcall(function() c:Disconnect() end) end
end
do
	local env = (getgenv and getgenv()) or _G
	env.__ACX_SHUTDOWN = function() shutdownHub(false) end
end
