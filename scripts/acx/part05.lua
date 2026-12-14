-- Anime Champions X (Zentynal port) -- part 5: continues part04 inside the quest 'feed' branch; boss, raids, stages (ends mid stepAutoRaidAndStage; continues in part06)
		local rem = net and net:FindFirstChild("FeedChampion")
		if uid and rem and ItemDefs and ItemDefs.isFeedable then
			for _, c in ipairs(getFruitChoices()) do
				if c.value ~= "auto" and (items[c.value] or 0) > 0 then
					if statusLabel then statusLabel.Text = "  Quest [Feed]: " .. c.value end
					local ok, res = pcall(function() return rem:InvokeServer(uid, { [c.value] = 1 }) end)
					if ok and res and res.success then task.wait(0.35) return true end
				end
			end
		end
	elseif obj.kind == "repair" then
		local qCfg = QuestsConfig and QuestsConfig.getQuest and QuestsConfig.getQuest(obj.questId)
		local rId = qCfg and qCfg.objectives and qCfg.objectives[1] and qCfg.objectives[1].repairId
		local repR = net and net:FindFirstChild("RepairObject")
		if rId and repR then
			local okR, resR = pcall(function() return repR:InvokeServer(rId) end)
			if okR and resR then task.wait(0.4) return true end
		end
		local pr, sc = findBestPromptInWorld(obj.keywords, "repair")
		if pr and sc > 0 then
			local pos = getPromptPosition(pr)
			if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.5) return true end
		end
	elseif obj.kind == "meet_npc" then
		local bestN, bestS = nil, 0
		for _, e in ipairs(scanQuestNPCs(LocalPlayer:GetAttribute("OverworldWorldId") or "All")) do
			local sc = getMatchScore(e.displayName .. " " .. e.npcName, obj.keywords)
			if sc > bestS then bestS = sc bestN = e end
		end
		if bestN then
			local p = bestN.model:GetPivot().Position
			moveToCFrame(hrp, CFrame.lookAt(p + Vector3.new(0,0,5), p), true) task.wait(0.15)
			triggerPrompt(bestN.prompt)
			local mr = net and net:FindFirstChild("MeetNpc")
			if mr then pcall(function() mr:FireServer(bestN.model:GetAttribute("NpcId") or bestN.npcName) end) end
			task.wait(0.35) advanceQuestDialogueUI()
			return true
		end
	elseif obj.kind == "find" then
		local snap = getDataSnapshot()
		local ctx = snap and QuestLogic and QuestLogic.contextOf and QuestLogic.contextOf(snap)
		local wantedSet = {}
		if obj.rawObjective and type(obj.rawObjective.questItemIds) == "table" then
			for _, id in ipairs(obj.rawObjective.questItemIds) do wantedSet[tostring(id)] = true end
		end
		for _, qi in ipairs(CollectionService:GetTagged("QuestItem")) do
			local qid = tostring(qi:GetAttribute("QuestItemId") or qi.Name)
			local isWanted = (next(wantedSet) ~= nil and wantedSet[qid]) or (getMatchScore(qid, obj.keywords) > 0)
			local alreadyFound = ctx and obj.questId and QuestLogic.spotFound and QuestLogic.spotFound(obj.questId, qid, ctx)
			if isWanted and not alreadyFound then
				local pos = findInstancePosition(qi)
				if pos then
					moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.15)
					for _, pr in ipairs(qi:GetDescendants()) do if pr:IsA("ProximityPrompt") and pr.Enabled then triggerPrompt(pr) end end
					local fi = net and net:FindFirstChild("FindQuestItem")
					local picked = false
					if fi then
						local okQ, rQ = false, false
						if obj.questId then okQ, rQ = pcall(function() return fi:InvokeServer(obj.questId) end) end
						if okQ and rQ then picked = true
						else
							local ok2, r2 = pcall(function() return fi:InvokeServer(qid) end)
							if ok2 and r2 then picked = true end
						end
					end
					if picked then task.wait(0.3) return true end
					-- Guarding enemies present: engage nearest enemy within 65 studs so combat clears them
					local nearE = getBestTarget(pos, nil, true)
					if nearE then
						local tH = nearE:FindFirstChild("HumanoidRootPart") or nearE.PrimaryPart
						if tH and (tH.Position - pos).Magnitude <= 65 then
							engageEnemyModel(nearE, tH)
							if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
							task.wait(0.25)
							if state.restoreIdentity then state.restoreIdentity() end
							return true
						end
					end
				end
			end
		end
		local pr, sc = findBestPromptInWorld(obj.keywords, nil)
		if pr and sc > 0 then local pos = getPromptPosition(pr) if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.4) return true end
		elseif obj.actionBtn then clickGuiButton(obj.actionBtn) task.wait(1.0) return true end
	elseif obj.kind == "flag" then
		if obj.worldId and state.autoNpcTravel then ensureWorldTravel(obj.worldId, statusLabel) end
		local flagId = obj.rawObjective and obj.rawObjective.flagId
		local flagKws = table.clone(obj.keywords or {})
		if flagId then
			local fl = tostring(flagId):lower()
			flagKws[fl] = true
			local stripped = fl:gsub("^[^_]+_", "")
			if stripped ~= "" then flagKws[stripped] = true end
			if fl:find("veil") then flagKws.veil = true flagKws.vessel = true flagKws.veil_vessel = true end
		end
		local nearE, _, _, campF = getBestTarget(hrp.Position, flagKws, false)
		if nearE then return false end
		if campF then
			moveToCFrame(hrp, CFrame.new(campF.position + Vector3.new(0, 0, 5)), true)
			task.wait(0.2)
		end
		local pr, sc = findBestPromptInWorld(flagKws, nil)
		if pr and sc > 0 then
			local pos = getPromptPosition(pr)
			if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.4) return true end
		end
	elseif obj.kind == "boss" then
		local tw = obj.worldId or LocalPlayer:GetAttribute("OverworldWorldId") or "alien"
		if state.autoNpcTravel then ensureWorldTravel(tw, statusLabel) end
		if getBestTarget(hrp.Position, obj.keywords, false) then return false end
		local gate = workspace:FindFirstChild("Maps") and workspace.Maps:FindFirstChild(tw) and workspace.Maps[tw]:FindFirstChild("BossGate")
		if gate and net then
			local repR, cb = net:FindFirstChild("RepairObject"), net:FindFirstChild("ChallengeBoss")
			if repR then pcall(function() repR:InvokeServer(gate:GetAttribute("RepairId") or (tw .. "_boss_portal")) end) end
			if cb then
				local okB, resB = pcall(function() return cb:InvokeServer(tw) end)
				if okB and resB then task.wait(1.2) return true end
			end
		end
		local pr, sc = findBestPromptInWorld(obj.keywords, "boss")
		if pr and sc > 0 then local pos = getPromptPosition(pr) if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15) triggerPrompt(pr) task.wait(0.5) return true end end
	elseif obj.kind == "stage" and state.includeStageQuests then
		local qCfg = QuestsConfig and QuestsConfig.getQuest and QuestsConfig.getQuest(obj.questId)
		local mid = qCfg and qCfg.objectives and qCfg.objectives[1] and qCfg.objectives[1].missionId
		if mid and net then
			recordPreRunServer()
			if ClientLobbyService and ClientLobbyService.OpenMission then pcall(ClientLobbyService.OpenMission, mid) end
			if net:FindFirstChild("Lobby_SetChosenMission") then pcall(function() net.Lobby_SetChosenMission:FireServer(mid) end) end
			task.wait(0.25)
			if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady, true)
			elseif net:FindFirstChild("Lobby_SetReady") then pcall(function() net.Lobby_SetReady:FireServer(true) end) end
			if statusLabel then statusLabel.Text = "  Quest [Stage]: " .. tostring(mid) end
			task.wait(1.0)
			return true
		elseif obj.actionBtn then
			clickGuiButton(obj.actionBtn) task.wait(1.0) return true
		end
	end
	return false
end

-- forward declaration (used by boss cycle before its definition in the original)
local findNearestInstanceEnemy

local function runOverworldBossCycle(statusLabel)
	if state.isDoingBossRun then return end
	state.isDoingBossRun = true
	pcall(function()
		local tw = resolveWorldName(state.bossWorld)
		if tw == "All" then tw = LocalPlayer:GetAttribute("OverworldWorldId") or "alien" end
		local gate = workspace:FindFirstChild("Maps") and workspace.Maps:FindFirstChild(tw) and workspace.Maps[tw]:FindFirstChild("BossGate")
		if not gate then statusLabel.Text = "  Boss: No BossGate in " .. tw return end
		local rp, cp = nil, nil
		for _, d in ipairs(gate:GetDescendants()) do
			if d:IsA("ProximityPrompt") then if d.Name:lower():find("repair") or (d.ActionText or ""):lower():find("repair") then rp = d else cp = d end end
		end
		local _, _, hrp = getCharacterParts()
		if not hrp then return end
		ensureWorldTravel(tw, statusLabel)
		if state.autoOpenChest then openEligibleChests(tw, state.openKeyChests, statusLabel) end
		if os.clock() < state.bossCooldownEnd then statusLabel.Text = "  Boss: Cooldown " .. formatSeconds(state.bossCooldownEnd - os.clock()) return end
		if state.autoRepairGate and rp and rp.Enabled then
			local repR = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("RepairObject")
			local rid = gate:GetAttribute("RepairId") or (tw .. "_boss_portal")
			if repR then pcall(function() repR:InvokeServer(rid) end) end
			local pos = getPromptPosition(rp) if pos then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15) triggerPrompt(rp) task.wait(0.8) end
		end
		if state.autoChallengeBoss and cp and cp.Enabled then
			local pos = getPromptPosition(cp)
			if pos then
				statusLabel.Text = "  Boss: Challenging..."
				moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,5), pos), true) task.wait(0.15)
				local cb = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("ChallengeBoss")
				if cb then pcall(function() cb:InvokeServer(tw) end) else triggerPrompt(cp) end
				task.wait(1.5)
				local bossM = getBestTarget(pos, extractKeywords(cp.ActionText or "boss"), false)
				if not bossM then bossM = select(1, findNearestInstanceEnemy(pos)) end
				if bossM then
					local clicked = false
					while state.running and state.autoBoss and isEnemyAlive(bossM) do
						local _, _, cH = getCharacterParts()
						local bH = bossM:FindFirstChild("HumanoidRootPart") or bossM.PrimaryPart
						if cH and bH then
							local gCF = CFrame.lookAt((bH.CFrame * CFrame.new(0, state.offsetY, state.offsetZ)).Position, bH.Position)
							local dist = (cH.Position - bH.Position).Magnitude
							if not clicked then
								moveToCFrame(cH, gCF, false)
								if dist <= state.engageRange or state.moveMode == "Instant" then cancelActiveTween() engageEnemyModel(bossM, bH) clicked = true end
							else
								statusLabel.Text = "  Boss: Fighting " .. bossM.Name
								engageEnemyModel(bossM, bH)
								if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
							end
						end
						task.wait(0.15)
					end
					if state.autoOpenChest then task.wait(0.8) openEligibleChests(tw, state.openKeyChests, statusLabel) end
				end
			end
		end
	end)
	state.isDoingBossRun = false
end

-- Raids, Boons, Stages, Return Server
local function getRaidChoices()
	local out = { { label = "Today's Offered (Auto)", value = "offered" } }
	if RaidRunConfig and RaidRunConfig.getBaseIds then
		local ok, ids = pcall(RaidRunConfig.getBaseIds)
		if ok and type(ids) == "table" then
			for _, id in ipairs(ids) do local b = RaidRunConfig.getBase and RaidRunConfig.getBase(id) table.insert(out, { label = (b and b.displayName) or id, value = id }) end
		end
	end
	if #out <= 1 then
		for _, fb in ipairs(CHOICES.FALLBACK_RAIDS) do table.insert(out, fb) end
	end
	return out
end

local function getRaidTierChoices()
	local out = { { label = "Intro (Tier 0)", value = 0 } }
	for i = 1, 15 do table.insert(out, { label = "Tier " .. i, value = i }) end
	return out
end

local function getStageMissionChoices()
	local out = {}
	if MissionsConfig and MissionsConfig.getAll then
		local ok, allM = pcall(MissionsConfig.getAll)
		if ok and type(allM) == "table" then
			for _, m in ipairs(allM) do table.insert(out, { label = string.format("%s [%s]", tostring(m.name or m.title or m.id), tostring(m.world or m.worldId or "?")), value = m.id }) end
		end
	end
	if #out == 0 then
		for _, fb in ipairs(CHOICES.FALLBACK_MISSIONS) do table.insert(out, fb) end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

recordPreRunServer = function()
	state.preRunPlaceId, state.preRunJobId = game.PlaceId, game.JobId
	saveConfig()
end

local function returnToCustomServer(statusLabel)
	if state.returnServerMode == "lobby" or (os.clock() - state.lastReturnAttempt) < 12 then return false end
	local tpId, tjId = 0, ""
	if state.returnServerMode == "previous" then tpId, tjId = state.preRunPlaceId, state.preRunJobId
	elseif state.returnServerMode == "saved" then tpId, tjId = state.savedServerPlaceId, state.savedServerJobId end
	if tpId <= 0 or tjId == "" or (tpId == game.PlaceId and tjId == game.JobId) then return false end
	state.lastReturnAttempt = os.clock()
	state.pendingPostRunReturn = false
	if state.autoExecuteOnTeleport then queueTeleportReload() end
	saveConfig()
	if statusLabel then statusLabel.Text = "  Returning to custom server..." end
	pcall(function() TeleportService:TeleportToPlaceInstance(tpId, tjId, LocalPlayer) end)
	return true
end

local function hopToNextPublicServer(statusLabel)
	if (os.clock() - state.lastServerHop) < 12 then return false end
	state.lastServerHop = os.clock()
	state.visitedHopServers[game.JobId] = true
	if statusLabel then pcall(function() statusLabel.Text = "  Server Hop: Finding server..." end) end
	local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
	local body = nil
	local okH, resH = pcall(function() return game:HttpGet(url) end)
	if okH and type(resH) == "string" and #resH > 10 then
		body = resH
	elseif type(request) == "function" or type(http_request) == "function" then
		local reqFn = request or http_request
		local okR, r = pcall(reqFn, { Url = url, Method = "GET" })
		if okR and type(r) == "table" and type(r.Body) == "string" then body = r.Body end
	end
	local chosenId = nil
	if body then
		local okJ, data = pcall(HttpService.JSONDecode, HttpService, body)
		if okJ and type(data) == "table" and type(data.data) == "table" then
			local pool = {}
			for _, srv in ipairs(data.data) do
				if type(srv) == "table" and srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 999) and not state.visitedHopServers[srv.id] then
					table.insert(pool, srv.id)
				end
			end
			if #pool == 0 then
				state.visitedHopServers = { [game.JobId] = true }
				for _, srv in ipairs(data.data) do
					if type(srv) == "table" and srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 999) then
						table.insert(pool, srv.id)
					end
				end
			end
			if #pool > 0 then chosenId = pool[math.random(1, math.min(#pool, 10))] end
		end
	end
	if state.autoExecuteOnTeleport then queueTeleportReload() end
	saveConfig()
	if chosenId then
		if statusLabel then pcall(function() statusLabel.Text = "  Server Hop: Teleporting..." end) end
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, chosenId, LocalPlayer) end)
	else
		if statusLabel then pcall(function() statusLabel.Text = "  Server Hop: Random Teleport..." end) end
		pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
	end
	return true
end

function findNearestInstanceEnemy(originPos)
	local hostiles = scanEcsUnits()
	local bestM, bestD = nil, math.huge
	for mdl in pairs(hostiles) do
		if mdl.Parent and isEnemyAlive(mdl) then
			local h = mdl:FindFirstChild("HumanoidRootPart") or mdl.PrimaryPart
			if h then local d = (h.Position - originPos).Magnitude if d < bestD then bestD = d bestM = mdl end end
		end
	end
	if bestM then return bestM, bestD end
	for _, list in ipairs({ workspace:GetChildren(), workspace:FindFirstChild("Maps") and workspace.Maps:GetDescendants() or {} }) do
		for _, inst in ipairs(list) do
			local okE, alive = pcall(function() return inst:IsA("Model") and isEnemyAlive(inst) end)
			if okE and alive then
				local h = inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart
				if h then local d = (h.Position - originPos).Magnitude if d < bestD then bestD = d bestM = inst end end
			end
		end
	end
	return bestM, bestD
end

local function engageWaveEnemy(target, statusLabel, prefix)
	local _, _, hrp = getCharacterParts()
	if not hrp or not target then return end
	local tH = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
	if not tH then return end
	local goalCF = CFrame.lookAt((tH.CFrame * CFrame.new(0, state.offsetY, state.offsetZ)).Position, tH.Position)
	local dist = (hrp.Position - tH.Position).Magnitude
	if dist > state.engageRange then
		moveToCFrame(hrp, goalCF, false)
	end
	if dist <= state.engageRange or state.moveMode == "Instant" then
		cancelActiveTween()
		engageEnemyModel(target, tH)
		if state.autoAbilities and (os.clock() - state.lastAbilityTime) >= state.abilityInterval then state.lastAbilityTime = os.clock() useChampionAbilities() end
	else
		engageEnemyModel(target, tH)
	end
	if statusLabel then pcall(function() statusLabel.Text = string.format("  %s %s (%.1f)", prefix, tostring(target and target.Name or "?"), dist or 0) end) end
end

local function handleRaidIntermission(statusLabel)
	local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	local UIG = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientUIService") and ClientServices.ClientUIService:FindFirstChild("UIGlobals"))
	local uiState = (Fu and Fu.peek and UIG and UIG.RaidIntermission) and Fu.peek(UIG.RaidIntermission) or nil
	local attr = LocalPlayer:GetAttribute("RaidIntermission")
	local data, voteKey = nil, nil
	if type(uiState) == "table" and next(uiState) ~= nil then
		data = uiState
		voteKey = tostring(data.nextStage or data.stage or data.startedAt or #((data.cards or data.options or data.choices) or {}))
	elseif type(uiState) == "string" and uiState ~= "" then
		local ok, dec = pcall(HttpService.JSONDecode, HttpService, uiState)
		if ok and type(dec) == "table" then
			data = dec
			voteKey = tostring(data.nextStage or data.stage or data.startedAt or uiState)
		end
	elseif type(attr) == "string" and attr ~= "" then
		local ok, dec = pcall(HttpService.JSONDecode, HttpService, attr)
		if ok and type(dec) == "table" then
			data = dec
			voteKey = tostring(data.nextStage or data.stage or data.startedAt or attr)
		end
	end
	if not data then return false end
	local net = ReplicatedStorage:FindFirstChild("Network")
	local uidStr = tostring(LocalPlayer.UserId)
	local alreadyVoted = (state.lastIntermissionVoted == voteKey) or (type(data.votes) == "table" and data.votes[uidStr] ~= nil) or (data.chosen ~= nil)
	local alreadyReady = (type(data.ready) == "table" and data.ready[uidStr] == true)
	local cards = data.cards or data.options or data.choices or {}
	if not alreadyVoted and state.autoVoteBoons and #cards > 0 then
		local bestCid, bestRk, rankMap = nil, math.huge, {}
		for i, id in ipairs(state.boonPriority) do rankMap[id] = i end
		for _, c in ipairs(cards) do
			local cid = type(c) == "table" and (c.id or c.boonId or c.cardId) or c
			local rk = rankMap[cid] or 999
			if rk < bestRk then bestRk = rk bestCid = cid end
		end
		if bestCid and net and net:FindFirstChild("Raid_VoteCard") then
			pcall(function() net.Raid_VoteCard:FireServer(bestCid) end)
			state.lastIntermissionVoted = voteKey
			if statusLabel then pcall(function() statusLabel.Text = "  Boon Voted: " .. tostring(bestCid) end) end
		end
	end
	if not alreadyReady and state.autoReadyNextStage and net and net:FindFirstChild("Raid_ReadyNextStage") then
		task.wait(0.2)
		pcall(function() net.Raid_ReadyNextStage:FireServer() end)
		if statusLabel then pcall(function() statusLabel.Text = "  Raid: Ready Next Stage" end) end
	end
	return true
end

local function skipStageCutscenesStep()
	local net = ReplicatedStorage:FindFirstChild("Network")
	local cont = net and net:FindFirstChild("StageScene_Continue")
	local anyG = false
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= EXISTING_GUI_NAME then
			local gL = gui.Name:lower()
			if gL:find("talk") or gL:find("dialogue") or gL:find("scene") or gL:find("missiontalk") then
				local subVis = false
				for _, ch in ipairs(gui:GetChildren()) do
					if ch:IsA("GuiObject") and ch.Visible then subVis = true break end
				end
				if subVis then
					anyG = true
					for _, b in ipairs(gui:GetDescendants()) do if b:IsA("GuiButton") and b.Visible then clickGuiButton(b) end end
				end
			end
		end
	end
	if anyG and (os.clock() - state.lastCutsceneSkip) >= 0.35 then
		state.lastCutsceneSkip = os.clock()
		local cds = safeRequire(ClientServices and ClientServices:FindFirstChild("ClientDialogueService"))
		if cds and cds.Advance then pcall(cds.Advance) end
		if cont then pcall(function() cont:FireServer() end) end
	end
end

local function handleMatchResultsVote(statusLabel, voteOverride, postWaitSec)
	local visible = false
	for _, g in ipairs(PlayerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g.Enabled and g.Name:lower():find("matchresult") then
			local root = g:FindFirstChild("MatchResultsRoot")
			local panel = root and root:FindFirstChild("MatchResults")
			if panel and panel:IsA("GuiObject") then
				if panel.Visible then visible = true break end
			else
				for _, ch in ipairs(g:GetChildren()) do
					if ch:IsA("GuiObject") and ch.Visible then visible = true break end
				end
				if visible then break end
			end
		end
	end
	if not visible and ClientMatchResultsService and ClientMatchResultsService.HasMatchResults and ClientMatchResultsService.MatchOngoing then
		local okM, ready = pcall(function()
			local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
			return Fu and Fu.peek and Fu.peek(ClientMatchResultsService.HasMatchResults) and (not Fu.peek(ClientMatchResultsService.MatchOngoing))
		end)
		if okM and ready then visible = true end
	end
	if not visible then state.matchVoteCastAt = 0 state.matchResultSeenAt = 0 return false end
	if ClientMatchResultsService and ClientMatchResultsService.MatchOngoing then
		local okO, ongoing = pcall(function()
			local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
			return Fu and Fu.peek and Fu.peek(ClientMatchResultsService.MatchOngoing)
		end)
		if okO and ongoing then state.matchResultSeenAt = 0 return false end
	end
	if (state.matchResultSeenAt or 0) == 0 then state.matchResultSeenAt = os.clock() end
	local waitSec = tonumber(postWaitSec) or 0
	if waitSec > 0 and (os.clock() - state.matchResultSeenAt) < waitSec then
		if statusLabel then
			pcall(function() statusLabel.Text = string.format("  Waiting %.1fs post-raid...", math.max(0, waitSec - (os.clock() - state.matchResultSeenAt))) end)
		end
		return true
	end
	if (workspace:GetAttribute("GamemodeId") or "") == "raid" and state.autoRaid then
		local mrGui = PlayerGui and PlayerGui:FindFirstChild("MatchResults")
		local cdSecs, onlyRegroup = nil, false
		if mrGui then
			local sawRetryOrNext = false
			for _, d in ipairs(mrGui:GetDescendants()) do
				if d:IsA("TextLabel") and d.Visible and type(d.Text) == "string" and d.Text ~= "" then
					local low = d.Text:lower()
					if low:find("regroup in champion city") then
						if not (low:find("retry") or low:find("next tier") or low:find("next world")) then
							onlyRegroup = true
						else
							sawRetryOrNext = true
						end
					end
					if low:find("retry %d+:%d+") or low:find("next tier %d+:%d+") or low:find("next %d+:%d+") or low:find("raid ready in %d+:%d+") or low:find("refills in %d+:%d+") then
						local h, m, s = d.Text:match("(%d+):(%d+):(%d+)")
						if h and m and s then
							cdSecs = tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s)
						else
							local m2, s2 = d.Text:match("(%d+):(%d+)")
							if m2 and s2 then cdSecs = tonumber(m2) * 60 + tonumber(s2) end
						end
						if cdSecs and cdSecs > 0 then break end
					end
				end
			end
			if sawRetryOrNext then onlyRegroup = false end
		end
		local liveWait = state.getLiveRaidCooldownSecs and state.getLiveRaidCooldownSecs(state.raidTier) or nil
		if (not cdSecs or cdSecs <= 0) and liveWait and liveWait > 0 then
			cdSecs = liveWait
		end
		if cdSecs and cdSecs > 0 then
			state.raidCooldownEnd = os.clock() + cdSecs
			state.raidCooldownUnixEnd = os.time() + cdSecs
			if not state.raidWaitFallbackFarm then
				saveConfig()
				if statusLabel then
					pcall(function() statusLabel.Text = string.format("  [Raid] Waiting %d:%02d (Stay)", math.floor(cdSecs / 60), cdSecs % 60) end)
				end
				return true
			end
			state.raidWaitWarped = false
			if state.autoExecuteOnTeleport then queueTeleportReload() end
			saveConfig()
			if state.returnServerMode ~= "lobby" and state.autoReturnPostRun and returnToCustomServer(statusLabel) then return true end
			if state.matchVoteCastAt and (os.clock() - state.matchVoteCastAt) < 12 then return true end
			state.matchVoteCastAt = os.clock()
			local net = ReplicatedStorage:FindFirstChild("Network")
			local lr = net and net:FindFirstChild("MatchResults_LeaveRun")
			if lr then pcall(function() lr:FireServer() end) end
			if ClientMatchResultsService and ClientMatchResultsService.RequestLeaveMatch then
				pcall(ClientMatchResultsService.RequestLeaveMatch)
			end
			local vr2 = net and net:FindFirstChild("MatchResults_SetVote")
			if vr2 then pcall(function() vr2:FireServer("lobby", true) end) end
			if statusLabel then
				pcall(function() statusLabel.Text = string.format("  [Raid] CD %d:%02d -> Leaving to Champion City", math.floor(cdSecs / 60), cdSecs % 60) end)
			end
			return true
		elseif onlyRegroup then
			voteOverride = "lobby"
		end
	end
	if state.returnServerMode ~= "lobby" and state.autoReturnPostRun and returnToCustomServer(statusLabel) then return true end
	if state.matchVoteCastAt and (os.clock() - state.matchVoteCastAt) < 20 then return true end
	state.matchVoteCastAt = os.clock()
	local opt = voteOverride or state.afterMatchVote or "retry"
	local vr = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("MatchResults_SetVote")
	if vr then pcall(function() vr:FireServer(opt, true) end)
	elseif ClientMatchResultsService and ClientMatchResultsService.SetVote then pcall(ClientMatchResultsService.SetVote, opt) end
	if statusLabel then pcall(function() statusLabel.Text = "  Match Vote: " .. opt end) end
	return true
end

state.lastResourcesGetDismiss = 0
function state.dismissResourcesGetPopup(statusLabel)
	if (os.clock() - (state.lastResourcesGetDismiss or 0)) < 0.35 then return false end
	local rg = PlayerGui and PlayerGui:FindFirstChild("ResourcesGet")
	if not (rg and rg:IsA("ScreenGui") and rg.Enabled) then return false end
	local inner = rg:FindFirstChild("ResourcesGet")
	local popup = (inner and inner:FindFirstChild("ResourcesGetPopup")) or rg:FindFirstChild("ResourcesGetPopup")
	local content = popup and popup:FindFirstChild("Content")
	if not (content and content:IsA("GuiObject") and content.Visible) then return false end
	local hitbox = content:FindFirstChild("CloseHitbox")
	if not (hitbox and hitbox:IsA("GuiButton") and hitbox.Visible and hitbox.Active) then return false end
	state.lastResourcesGetDismiss = os.clock()
	local clicked = clickGuiButton(hitbox)
	if not clicked and getconnections then
		pcall(function()
			for _, conn in ipairs(getconnections(hitbox.Activated)) do
				conn:Fire()
				clicked = true
			end
		end)
	end
	if not clicked then
		pcall(function()
			local pos = hitbox.AbsolutePosition + (hitbox.AbsoluteSize * 0.5)
			VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
			VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
		end)
	end
	if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Continued past result popup" end) end
	return true
end

function state.getLiveRaidCooldownSecs(targetTier)
	if not (ClientDataService and ClientDataService.Fusion and RaidRunConfig and RaidRunConfig.allowanceLeft) then
		return nil
	end
	local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	if not (Fu and Fu.peek) then return nil end
	local okA, allow = pcall(Fu.peek, ClientDataService.Fusion.RaidAllowance)
	if not okA then return nil end
	local okT, serverNow = pcall(function() return math.floor(workspace:GetServerTimeNow()) end)
	local nowSec = (okT and type(serverNow) == "number" and serverNow > 0) and serverNow or os.time()
	local tier = tonumber(targetTier)
	if tier ~= nil and RaidRunConfig.winUsesAllowance then
		local highestTier = nil
		if ClientDataService.Fusion.HighestRaidTier then
			local okH, hVal = pcall(Fu.peek, ClientDataService.Fusion.HighestRaidTier)
			if okH then highestTier = hVal end
		end
		local okU, usesAllow = pcall(RaidRunConfig.winUsesAllowance, tier, highestTier)
		if okU and usesAllow == false then
			return 0
		end
	end
	local okL, left = pcall(RaidRunConfig.allowanceLeft, allow, nowSec)
	if not okL or type(left) ~= "number" then return nil end
	if left > 0 then return 0 end
	local okW, waitSec = pcall(RaidRunConfig.allowanceWait, allow, nowSec)
	if okW and type(waitSec) == "number" and waitSec > 0 then
		return math.ceil(waitSec)
	end
	return 0
end

function state.syncRaidCooldown(persistClear)
	local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
	if Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby then
		local okL, curLob = pcall(Fu.peek, ClientLobbyService.CurrentLobby)
		if okL and type(curLob) == "table" and type(curLob.memberUserIds) == "table" and #curLob.memberUserIds > 1 and type(curLob.memberRaidReadyAt) == "table" then
			local okT, sNow = pcall(function() return workspace:GetServerTimeNow() end)
			local nowSec = (okT and type(sNow) == "number" and sNow > 0) and sNow or os.time()
			for _, readyAt in pairs(curLob.memberRaidReadyAt) do
				if type(readyAt) == "number" and readyAt > nowSec then
					return
				end
			end
		end
	end
	local liveSecs = state.getLiveRaidCooldownSecs(state.raidTier)
	if liveSecs ~= nil then
		if liveSecs <= 0 then
			if (state.raidCooldownEnd or 0) > os.clock() or (tonumber(state.raidCooldownUnixEnd) or 0) > 0 then
				state.raidCooldownEnd = 0
				state.raidCooldownUnixEnd = 0
				state.raidWaitWarped = false
				if persistClear ~= false then saveConfig() end
			end
		elseif (state.raidCooldownEnd or 0) <= os.clock() then
			state.raidCooldownEnd = os.clock() + liveSecs
			state.raidCooldownUnixEnd = os.time() + liveSecs
		end
	end
end

function state.checkRaidWaitFromReasons(reasons, curLob)
	local foundSecs = nil
	if type(curLob) == "table" and type(curLob.memberRaidReadyAt) == "table" then
		local okT, sNow = pcall(function() return workspace:GetServerTimeNow() end)
		local nowSec = (okT and type(sNow) == "number" and sNow > 0) and sNow or os.time()
		for _, readyAt in pairs(curLob.memberRaidReadyAt) do
			if type(readyAt) == "number" and readyAt > nowSec then
				local diff = math.ceil(readyAt - nowSec)
				if not foundSecs or diff > foundSecs then foundSecs = diff end
			end
		end
	end
	if not foundSecs and reasons then
		local prMod = safeRequire(Shared and Shared:FindFirstChild("PartyRules"))
		local list = (type(reasons) == "table" and (#reasons > 0 or reasons[1] ~= nil)) and reasons or { reasons }
		for _, r in ipairs(list) do
			local isWait = false
			if prMod and prMod.isRaidWaitReason and type(r) == "table" then
				local okW, resW = pcall(prMod.isRaidWaitReason, r)
				if okW and resW then isWait = true end
			end
			local timeTbl = type(r) == "table" and (type(r.args) == "table" and r.args or (type(r.params) == "table" and r.params)) or nil
			local timeStr = (timeTbl and tostring(timeTbl.time or "")) or ""
			local txt = type(r) == "string" and r or (type(r) == "table" and tostring(r.template or r.text or r.message or "")) or ""
			local low = txt:lower()
			if low:find("raid ready in") or low:find("refills in") or low:find("cooldown") then isWait = true end
			if isWait then
				local src = (timeStr ~= "" and timeStr) or txt
				local h, m, s = src:match("(%d+):(%d+):(%d+)")
				if h and m and s then
					foundSecs = tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(s)
				else
					local m2, s2 = src:match("(%d+):(%d+)")
					if m2 and s2 then
						foundSecs = tonumber(m2) * 60 + tonumber(s2)
					else
						local liveWait = state.getLiveRaidCooldownSecs and state.getLiveRaidCooldownSecs(state.raidTier) or nil
						if liveWait and liveWait > 0 then foundSecs = liveWait end
					end
				end
				if foundSecs and foundSecs > 0 then break end
			end
		end
	end
	if foundSecs and foundSecs > 0 then
		state.raidCooldownEnd = os.clock() + foundSecs
		state.raidCooldownUnixEnd = os.time() + foundSecs
		saveConfig()
		return true, foundSecs
	end
	return false
end

function state.warpToChampionCity(statusLabel)
	if state.raidWaitWarped then return false end
	state.raidWaitWarped = true
	if LocalPlayer:GetAttribute("OverworldWorldId") == "champion_city" then return false end
	local ok = ClientHubWarpService and ClientHubWarpService.Warp and pcall(ClientHubWarpService.Warp, "Summon")
	if not ok then
		local net = ReplicatedStorage:FindFirstChild("Network")
		local hw = net and net:FindFirstChild("HubWarp_Request")
		if hw and hw:IsA("RemoteFunction") then
			ok = pcall(function() hw:InvokeServer("Summon") end)
		end
		if not ok then
			local tr = net and net:FindFirstChild("Overworld_Travel")
			if tr and tr:IsA("RemoteFunction") then pcall(function() tr:InvokeServer("champion_city") end) end
		end
	end
	if statusLabel then pcall(function() statusLabel.Text = "  [Raid] Cooldown -> Champion City" end) end
	if state.restoreIdentity then state.restoreIdentity() end
	return true
end

function state.getActivePriorityTask()
	for _, tid in ipairs(state.taskPriority or {}) do
		if tid == "autoRaid" then
			if state.autoRaid and (state.raidCooldownEnd or 0) <= os.clock() then return "autoRaid" end
		elseif tid == "autoStage" then
			if state.autoStage or (state.fullAutoQuest and state.includeStageQuests) then return "autoStage" end
		elseif tid == "autoTower" then
			if state.autoTower then return "autoTower" end
		elseif tid == "autoBoss" then
			if state.autoBoss and os.clock() >= (state.bossCooldownEnd or 0) then return "autoBoss" end
		elseif tid == "fullAutoQuest" then
			if state.fullAutoQuest then return "fullAutoQuest" end
		elseif tid == "autoFarm" then
			if state.autoFarm then return "autoFarm" end
		end
	end
	return nil
end

