-- Anime Champions X (Zentynal port) -- part 6: raid / stage / tower step logic

local function stepAutoRaidAndStage(statusLabel)
	local gm = workspace:GetAttribute("GamemodeId") or "overworld"
	if state.autoSkipCutscenes and (gm == "stage" or gm == "raid") then skipStageCutscenesStep() end
	if gm == "raid" or gm == "stage" then
		if not state.pendingPostRunReturn then state.pendingPostRunReturn = true saveConfig() end
	end
	if gm == "raid" and state.autoRaid then
		if (state.autoOpenChests or state.autoOpenChest) and (os.clock() - state.lastChestCheck) >= 1.5 then
			state.lastChestCheck = os.clock()
			openEligibleChests("All", state.openKeyChests, statusLabel)
		end
		local raidVote = (state.afterMatchVote == "next") and "next" or "retry"
		if handleRaidIntermission(statusLabel) then return end
		if handleMatchResultsVote(statusLabel, raidVote, 5) then return end
		state.raidCooldownEnd = 0
		state.raidCooldownUnixEnd = 0
		state.raidWaitWarped = false
		if state.raidAutoEngage then
			local nw = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("Defense_RequestNextWave")
			if nw and (os.clock() - state.lastRaidAction) >= 3 then state.lastRaidAction = os.clock() pcall(function() nw:FireServer() end) end
			local _, _, hrp = getCharacterParts()
			if hrp then local t = findNearestInstanceEnemy(hrp.Position) if t then engageWaveEnemy(t, statusLabel, "[Raid]") end end
		end
		return
	end
	if gm == "tower" and state.autoTower then
		if state.towerAutoClaim and state.dismissResourcesGetPopup(statusLabel) then return end
		if state.pendingTowerResult and state.towerAutoClaim and type(state.pendingTowerResult) == "table" and state.pendingTowerResult.runId then
			local tc = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("Tower_Claim")
			if tc then
				local rid = state.pendingTowerResult.runId
				state.pendingTowerResult = nil
				pcall(function() tc:InvokeServer(rid) end)
				if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Claimed floor rewards" end) end
				task.delay(0.6, function()
					if state.running and state.towerAutoClaim then state.dismissResourcesGetPopup(statusLabel) end
				end)
			end
			return
		end
		if state.towerAutoEngage then
			local _, _, hrp = getCharacterParts()
			if hrp then local t = findNearestInstanceEnemy(hrp.Position) if t then engageWaveEnemy(t, statusLabel, "[Tower]") end end
		end
		return
	end
	if gm == "stage" and (state.autoStage or (state.fullAutoQuest and state.includeStageQuests)) then
		local voteOverride = state.autoStage and nil or "lobby"
		if handleMatchResultsVote(statusLabel, voteOverride) then return end
		if state.stageAutoEngage or state.fullAutoQuest then
			local _, _, hrp = getCharacterParts()
			if hrp then local t = findNearestInstanceEnemy(hrp.Position) if t then engageWaveEnemy(t, statusLabel, "[Stage]") end end
		end
		return
	end
	if gm == "overworld" then
		if state.pendingPostRunReturn and state.autoReturnPostRun and state.returnServerMode ~= "lobby" then
			if returnToCustomServer(statusLabel) then return end
		end
		if (os.clock() - state.lastRaidAction) < 3.5 then return end
		state.lastRaidAction = os.clock()
		local net = ReplicatedStorage:FindFirstChild("Network")
		local Fu = safeRequire(ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Fusion"))
		if state.syncRaidCooldown then state.syncRaidCooldown(true) end
		if state.autoRaid and state.raidWaitFallbackFarm and (state.raidCooldownEnd or 0) > os.clock() and not state.raidWaitWarped then
			state.warpToChampionCity(statusLabel)
		end
		if (state.raidCooldownEnd or 0) <= os.clock() then
			state.raidWaitWarped = false
		end
		local topTask = state.getActivePriorityTask()
		if topTask == "autoRaid" and state.autoRaid and (state.raidAutoStart or true) and net then
			if (state.raidCooldownEnd or 0) > os.clock() then
				if statusLabel and not state.autoFarm and not state.fullAutoQuest and not state.autoBoss then
					local rem = math.max(0, math.ceil(state.raidCooldownEnd - os.clock()))
					pcall(function() statusLabel.Text = string.format("  [Raid] Cooldown %d:%02d", math.floor(rem / 60), rem % 60) end)
				end
			else
				recordPreRunServer()
				local candidates = {}
				if state.raidBaseId == "offered" and RaidRunConfig and RaidRunConfig.offeredPairs and QuestsConfig and QuestsConfig.dailyCurrentDay then
					local okP, pL = pcall(function() return RaidRunConfig.offeredPairs(QuestsConfig.dailyCurrentDay()) end)
					if okP and type(pL) == "table" then
						for _, pr in ipairs(pL) do if pr.baseId then table.insert(candidates, pr.baseId) end end
					end
				elseif state.raidBaseId and state.raidBaseId ~= "offered" then
					table.insert(candidates, state.raidBaseId)
				end
				if #candidates == 0 then table.insert(candidates, "marines") end
				local chosenBase, hitWait = candidates[1], false
				for _, bId in ipairs(candidates) do
					chosenBase = bId
					if ClientLobbyService and ClientLobbyService.SetChosenChallenge then
						pcall(ClientLobbyService.SetChosenChallenge, bId, state.raidTier)
					elseif net:FindFirstChild("Lobby_SetChosenChallenge") then
						pcall(function() net.Lobby_SetChosenChallenge:FireServer(bId, state.raidTier) end)
					end
					task.wait(0.25)
					if state.restoreIdentity then state.restoreIdentity() end
					local curLob = (Fu and Fu.peek and ClientLobbyService and ClientLobbyService.CurrentLobby) and Fu.peek(ClientLobbyService.CurrentLobby)
					local blk = curLob and curLob.memberBlockReasons
					if state.checkRaidWaitFromReasons and state.checkRaidWaitFromReasons(blk, curLob) then
						hitWait = true
						break
					end
					local hasBlk = false
					if type(blk) == "table" then
						for _, br in pairs(blk) do
							if (type(br) == "string" and br ~= "") or type(br) == "table" then hasBlk = true break end
						end
					end
					if not hasBlk then break end
				end
				if hitWait then
					if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady, false) end
					if net:FindFirstChild("Lobby_Leave") then pcall(function() net.Lobby_Leave:FireServer() end) end
					if state.raidWaitFallbackFarm then state.warpToChampionCity(statusLabel) end
					if statusLabel then
						local rem = math.max(0, math.ceil((state.raidCooldownEnd or 0) - os.clock()))
						pcall(function() statusLabel.Text = string.format("  [Raid] CD (%d:%02d)%s", math.floor(rem / 60), rem % 60, state.raidWaitFallbackFarm and " -> Champion City" or " (Stay)") end)
					end
					return
				end
				if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady, true)
				elseif net:FindFirstChild("Lobby_SetReady") then pcall(function() net.Lobby_SetReady:FireServer(true) end) end
				if statusLabel then pcall(function() statusLabel.Text = string.format("  [Raid] Queuing %s (T%d)", tostring(chosenBase), state.raidTier) end) end
			end
		elseif topTask == "autoStage" and (state.autoStage or (state.fullAutoQuest and state.includeStageQuests)) and (state.stageAutoStart or state.autoStage) and net then
			local mId = state.autoStage and state.stageMissionId or nil
			if not mId and QuestsConfig and QuestsConfig.getQuest then
				local snap = getDataSnapshot()
				for qId, prog in pairs((snap and snap.QuestProgress) or {}) do
					local okQ, qDef = pcall(QuestsConfig.getQuest, qId)
					local objs = okQ and type(qDef) == "table" and qDef.objectives
					if type(objs) == "table" then
						for idx, ob in ipairs(objs) do
							if ob.kind == "mission" and ob.missionId and ((prog.counts and prog.counts[idx]) or 0) < (ob.target or 1) then
								mId = ob.missionId
								break
							end
						end
					end
					if not mId and okQ and type(qDef) == "table" and QuestsConfig.missionOf then
						local okM, mo = pcall(QuestsConfig.missionOf, qDef)
						if okM and mo and ((prog.counts and prog.counts[1]) or 0) < 1 then mId = mo end
					end
					if mId then break end
				end
			end
			if mId then
				recordPreRunServer()
				if ClientLobbyService and ClientLobbyService.OpenMission then pcall(ClientLobbyService.OpenMission, mId) end
				if net:FindFirstChild("Lobby_SetChosenMission") then pcall(function() net.Lobby_SetChosenMission:FireServer(mId) end) end
				task.wait(0.25)
				if state.restoreIdentity then state.restoreIdentity() end
				if ClientLobbyService and ClientLobbyService.SetReady then pcall(ClientLobbyService.SetReady, true)
				elseif net:FindFirstChild("Lobby_SetReady") then pcall(function() net.Lobby_SetReady:FireServer(true) end) end
				if statusLabel then pcall(function() statusLabel.Text = "  [Stage] Queuing " .. tostring(mId) end) end
			end
		elseif topTask == "autoTower" and state.autoTower and state.towerAutoStart and net then
			local ts = net:FindFirstChild("Tower_Start")
			if ts and (os.clock() - state.lastTowerAction) >= 4 then
				state.lastTowerAction = os.clock()
				state.pendingTowerResult = nil
				recordPreRunServer()
				if statusLabel then pcall(function() statusLabel.Text = "  [Tower] Starting " .. tostring(state.towerId) end) end
				pcall(function() ts:InvokeServer(state.towerId) end)
				if state.restoreIdentity then state.restoreIdentity() end
			end
		end
	end
end

