-- Anime Champions X (Zentynal port) -- part 4: quests & combat logic (first half; continues in part05 inside the quest 'feed' branch)

local STOP_WORDS = { defeat=true, kill=true, slay=true, collect=true, gather=true, from=true, an=true, a=true, the=true, of=true, ["in"]=true, gems=true, coins=true, drops=true, enemies=true, mobs=true, find=true, repair=true, talk=true, speak=true, meet=true, visit=true, complete=true, clear=true, stage=true, boss=true, turn=true, claim=true, ["return"]=true, orders=true, notes=true }

local function extractKeywords(text)
	local kws = {}
	local cl = text:lower():gsub("<[^>]+>", " "):gsub("%d+/%d+", " "):gsub("[^%a%d%s]", " ")
	for w in cl:gmatch("%S+") do
		if #w >= 3 and not STOP_WORDS[w] then
			kws[w] = true
			if w:sub(-1) == "s" and #w > 3 then kws[w:sub(1, -2)] = true end
		end
	end
	return kws
end

local function classifyObjective(text)
	local cur, req = text:match("(%d+)%s*/%s*(%d+)")
	local l = text:lower()
	if (cur and req and tonumber(cur) >= tonumber(req)) or l:find("turn in") or l:find("claim") or l:find("completed") or l:find("ready") then return "turn_in" end
	if l:find("repair") or l:find("fix") then return "repair"
	elseif l:find("level up") or l:find("feed") or l:find("fruit") then return "feed"
	elseif l:find("equip") then return "equip"
	elseif l:find("talk") or l:find("speak") or l:find("meet") or l:find("visit") or l:find("return to") then return "meet_npc"
	elseif l:find("find") or l:find("search") or l:find("inspect") or l:find("locate") or l:find("seals") or l:find("map piece") then return "find"
	elseif l:find("stage") or l:find("raid") or l:find("defense") or l:find("dungeon") or l:find("wave") or l:find("chase") or l:find("corner") or l:find("rescue") or l:find("drill") then return "stage"
	elseif l:find("boss") or l:find("emperor") or l:find("portal") then return "boss" end
	return "combat"
end

local function isQuestAllowedByFilter(qId)
	if next(state.selectedQuestlines) == nil then return true end
	local allowedNpcs, allowedMaps = {}, {}
	local maps = workspace:FindFirstChild("Maps")
	for key, enabled in pairs(state.selectedQuestlines) do
		if enabled then
			local mName, npcName = tostring(key):match("^([^:]+):(.+)$")
			if mName and npcName then
				allowedMaps[mName] = true
				allowedNpcs[npcName:lower()] = true
				local mFolder = maps and maps:FindFirstChild(mName)
				local nf = mFolder and (mFolder:FindFirstChild("NPCs") or mFolder:FindFirstChild("Npcs"))
				local npcMdl = nf and nf:FindFirstChild(npcName)
				local nid = npcMdl and npcMdl:GetAttribute("NpcId")
				if nid then allowedNpcs[tostring(nid):lower()] = true end
			else
				allowedNpcs[tostring(key):lower()] = true
			end
		end
	end
	if QuestsConfig and QuestsConfig.giverOf then
		local okG, giver = pcall(QuestsConfig.giverOf, qId)
		if okG and giver and allowedNpcs[tostring(giver):lower()] then return true end
	end
	if QuestsConfig and QuestsConfig.getAllLines then
		local okL, lines = pcall(QuestsConfig.getAllLines)
		if okL and type(lines) == "table" then
			for _, ln in ipairs(lines) do
				if type(ln.quests) == "table" then
					local hasQ = false
					for _, q in ipairs(ln.quests) do if q == qId then hasQ = true break end end
					if hasQ then
						if ln.defaultGiver and allowedNpcs[tostring(ln.defaultGiver):lower()] then return true end
						if type(ln.givers) == "table" then
							for _, g in ipairs(ln.givers) do if allowedNpcs[tostring(g):lower()] then return true end end
						end
						if ln.id and state.selectedQuestlines[ln.id] then return true end
					end
				end
			end
		end
	end
	return false
end

local function parseQuestObjectives()
	local list, allKws = {}, {}
	local snap = getDataSnapshot()
	local targetWorld = resolveWorldName(state.questMap)
	if snap and snap.QuestProgress and QuestsConfig and QuestsConfig.getQuest and QuestLogic then
		local ctx = QuestLogic.contextOf and QuestLogic.contextOf(snap)
		for qId in pairs(snap.QuestProgress) do
			if not isQuestAllowedByFilter(qId) then continue end
			local isDaily = ((QuestsConfig.isDailyId and QuestsConfig.isDailyId(qId)) or tostring(qId):lower():find("daily")) ~= nil
			if isDaily and not state.includeDailyQuests then continue end
			local isWeekly = ((QuestsConfig.isWeeklyId and QuestsConfig.isWeeklyId(qId)) or tostring(qId):lower():find("weekly")) ~= nil
			if isWeekly and not state.includeWeeklyQuests then continue end
			local okW, qWorld = pcall(QuestsConfig.worldOf, qId)
			if targetWorld ~= "All" and okW and qWorld and qWorld ~= targetWorld then continue end
			local st = ctx and QuestLogic.getQuestState and QuestLogic.getQuestState(qId, ctx)
			if st == "ready" or st == "ready_to_claim" or st == "complete" or st == "claimable" then
				local okQ, qDef = pcall(QuestsConfig.getQuest, qId)
				local kws = extractKeywords(qDef and qDef.displayName or qId)
				table.insert(list, { questId = qId, isDaily = isDaily, heading = (qDef and qDef.displayName) or qId, headingKeywords = kws, text = "Turn in " .. qId, kind = "turn_in", keywords = kws })
			elseif st == "in_progress" or not st then
				local okQ, qDef = pcall(QuestsConfig.getQuest, qId)
				if okQ and type(qDef) == "table" and type(qDef.objectives) == "table" then
					local prog = snap.QuestProgress[qId]
					for idx, ob in ipairs(qDef.objectives) do
						local cnt = (prog and prog.counts and prog.counts[idx]) or 0
						if cnt >= (ob.target or 1) then continue end
						local k = tostring(ob.kind or "")
						local mappedKind = (k == "kill" or k == "collect") and "combat" or (k == "meet" and "meet_npc" or (k == "mission" and "stage" or k))
						local kws = {}
						if ob.enemyId then kws[tostring(ob.enemyId):lower()] = true end
						if ob.npcId then kws[tostring(ob.npcId):lower()] = true end
						if ob.flagId then
							local fl = tostring(ob.flagId):lower()
							kws[fl] = true
							local stripped = fl:gsub("^[^_]+_", "")
							if stripped ~= "" and stripped ~= fl then kws[stripped] = true end
							for kw in pairs(extractKeywords(fl:gsub("_", " "))) do kws[kw] = true end
						end
						if type(ob.questItemIds) == "table" then for _, qi in ipairs(ob.questItemIds) do kws[tostring(qi):lower()] = true end end
						if ob.goal then for kw in pairs(extractKeywords(ob.goal)) do kws[kw] = true end end
						if next(kws) == nil and qDef.displayName then kws = extractKeywords(qDef.displayName) end
						for kw in pairs(kws) do allKws[kw] = true end
						table.insert(list, {
							questId = qId, isDaily = isDaily, heading = qDef.displayName or qId,
							headingKeywords = extractKeywords(qDef.displayName or ""), text = ob.goal or qDef.displayName or qId,
							kind = mappedKind, keywords = kws, rawObjective = ob, worldId = qWorld,
							anyWorldMob = (k == "kill" and ob.enemyId == nil),
						})
					end
				end
			end
		end
	end
	if #list > 0 or next(state.selectedQuestlines) ~= nil then return list, allKws end
	local hud = PlayerGui:FindFirstChild("HUD")
	local rows = hud and hud:FindFirstChild("QuestTracker") and hud.QuestTracker:FindFirstChild("Rows")
	if not rows then return list, allKws end
	for _, row in ipairs(rows:GetChildren()) do
		if row:IsA("GuiObject") and row.Visible then
			local qId = row.Name
			if not isQuestAllowedByFilter(qId) then continue end
			local isDaily = ((QuestsConfig and QuestsConfig.isDailyId and QuestsConfig.isDailyId(qId)) or qId:lower():find("daily")) ~= nil
			if isDaily and not state.includeDailyQuests then continue end
			local heading, lines = "", row:FindFirstChild("Lines")
			local hLbl = lines and lines:FindFirstChild("Kicker") and lines.Kicker:FindFirstChild("Heading") and lines.Kicker.Heading:FindFirstChild("Text")
			if hLbl and hLbl:IsA("TextLabel") then heading = hLbl.Text:gsub("<[^>]+>", "") end
			local aBtn = lines and lines:FindFirstChild("ActionRow") and lines.ActionRow:FindFirstChild("Action") and lines.ActionRow.Action:FindFirstChild("Button")
			for _, desc in ipairs(row:GetDescendants()) do
				if desc:IsA("TextLabel") and desc.Name == "Text" and desc.Parent and desc.Parent.Name == "Line" and desc.Text ~= "" then
					local cleanText = desc.Text:gsub("<[^>]+>", "")
					local lBtn = desc.Parent:FindFirstChild("Action") and desc.Parent.Action:FindFirstChild("Button")
					local kws = extractKeywords(cleanText)
					for k in pairs(kws) do allKws[k] = true end
					table.insert(list, { questId=qId, isDaily=isDaily, heading=heading, headingKeywords=extractKeywords(heading), text=cleanText, kind=classifyObjective(cleanText), keywords=kws, actionBtn=lBtn or aBtn })
				end
			end
		end
	end
	return list, allKws
end

local function autoClaimFinishedQuestsAction()
	local snap, net = getDataSnapshot(), ReplicatedStorage:FindFirstChild("Network")
	local claimRemote = net and net:FindFirstChild("ClaimQuest")
	if not snap or not QuestLogic or not QuestsConfig or not claimRemote then return 0 end
	local ctx, claimed = QuestLogic.contextOf(snap), 0
	for qId in pairs(snap.QuestProgress or {}) do
		local isD = (QuestsConfig.isDailyId and QuestsConfig.isDailyId(qId)) or tostring(qId):lower():find("daily")
		local isW = (QuestsConfig.isWeeklyId and QuestsConfig.isWeeklyId(qId)) or tostring(qId):lower():find("weekly")
		if (not isD or state.includeDailyQuests) and (not isW or state.includeWeeklyQuests) and QuestLogic.getQuestState then
			local st = QuestLogic.getQuestState(qId, ctx)
			if st == "ready" or st == "ready_to_claim" or st == "complete" or st == "claimable" then
				local ok, res = pcall(function() return claimRemote:InvokeServer(qId) end)
				if ok and res then claimed = claimed + 1 end
			end
		end
	end
	return claimed
end

local function scanQuestItemChoices()
	local out, seen = {}, {}
	local function add(qi)
		if seen[qi] then return end seen[qi] = true
		local qid = qi:GetAttribute("QuestItemId") or qi.Name
		local w = worldOfInstance(qi) or "?"
		table.insert(out, { label = string.format("%s [%s]", tostring(qid), w), value = qi:GetFullName(), instance = qi, worldId = w })
	end
	for _, qi in ipairs(CollectionService:GetTagged("QuestItem")) do add(qi) end
	if workspace:FindFirstChild("Maps") then
		for _, d in ipairs(workspace.Maps:GetDescendants()) do if d:GetAttribute("QuestItemId") ~= nil then add(d) end end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

local function getMatchScore(name, keywords)
	local l, sc = name:lower(), 0
	for kw in pairs(keywords) do if l:find(kw, 1, true) then sc = sc + 1 end end
	return sc
end

local function findMatchingSpawnCampPositions(keywords, worldName)
	local maps = workspace:FindFirstChild("Maps")
	if not maps then return {} end
	local matches = {}
	for _, mm in ipairs(maps:GetChildren()) do
		if not worldName or worldName == "All" or mm.Name == worldName then
			local ef = mm:FindFirstChild("Enemies")
			if ef then
				local mw = mm.Name:lower()
				for _, cp in ipairs(ef:GetChildren()) do
					if cp:IsA("BasePart") then
						local cs = getMatchScore((cp.Name .. " " .. tostring(cp:GetAttribute("CampId") or "")):lower(), keywords)
						if cs > 0 then table.insert(matches, { position=cp.Position, campName=cp.Name, score=cs + (keywords[mw] and 1 or 0) }) end
					end
				end
			end
		end
	end
	table.sort(matches, function(a, b) return a.score > b.score end)
	return matches
end

local function collectEnemyModels()
	local seen, out = {}, {}
	local hostiles, _, _, sealedHostiles = scanEcsUnits()
	for mdl in pairs(hostiles) do
		if isEnemyAlive(mdl) and not seen[mdl] then seen[mdl] = true table.insert(out, mdl) end
	end
	if next(hostiles) == nil then
		for _, child in ipairs(workspace:GetChildren()) do
			if child:IsA("Model") and not seen[child] and not sealedHostiles[child] and isEnemyAlive(child) then
				seen[child] = true table.insert(out, child)
			end
		end
	end
	return out
end

local function scanEnemyChoices()
	local _, _, hrp = getCharacterParts()
	local origin, maxR, wn = hrp and hrp.Position, state.maxRange, resolveWorldName(state.farmWorld)
	local counts = {}
	for _, ch in ipairs(collectEnemyModels()) do
		if isModelInWorld(ch, wn) then
			local tHRP = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
			if not origin or maxR == 0 or (tHRP and (tHRP.Position - origin).Magnitude <= maxR) then
				counts[ch.Name] = (counts[ch.Name] or 0) + 1
			end
		end
	end
	local list = {}
	for n, c in pairs(counts) do table.insert(list, { label = string.format("%s (%d)", n, c), value = n }) end
	table.sort(list, function(a, b) return a.value < b.value end)
	return list
end

local function findLiveOverworldCampBoss(wn, candidates)
	local list = candidates or collectEnemyModels()
	for _, m in ipairs(CollectionService:GetTagged("OverworldCampMarker")) do
		local campId = m:GetAttribute("CampId")
		local isBossCamp = (campId == "spirit_user") or (m:GetAttribute("BossRespawnAt") ~= nil)
		if isBossCamp and m:GetAttribute("CampStanding") == true and (wn == "All" or isModelInWorld(m, wn)) then
			local mPos = findInstancePosition(m)
			if mPos then
				local bestExact, bestExactD = nil, 55
				local bestNear, bestNearD = nil, 15
				for _, child in ipairs(list) do
					local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
					if tH then
						local d = (tH.Position - mPos).Magnitude
						if campId and child.Name == campId and d < bestExactD then
							bestExactD = d
							bestExact = child
						elseif d < bestNearD then
							bestNearD = d
							bestNear = child
						end
					end
				end
				local chosen = bestExact or bestNear
				if chosen then
					local cH = chosen:FindFirstChild("HumanoidRootPart") or chosen.PrimaryPart
					return chosen, cH and cH.Position or mPos
				end
			end
		end
	end
	return nil, nil
end

local function getBestTarget(originPos, overrideKeywords, allowFallback)
	local maxR, wn = state.maxRange, resolveWorldName(state.farmWorld)
	local _, qKws = parseQuestObjectives()
	if overrideKeywords then qKws = overrideKeywords end
	local hasQ, useQ = next(qKws) ~= nil, state.questPriority or (overrideKeywords ~= nil)
	local candidates = collectEnemyModels()

	if state.prioritizeOverworldBoss and not overrideKeywords then
		local bossM, bPos = findLiveOverworldCampBoss(wn, candidates)
		if bossM and bPos then
			return bossM, (bPos - originPos).Magnitude, false, nil
		end
	end

	if useQ and hasQ then
		local camps = findMatchingSpawnCampPositions(qKws, wn)
		if #camps > 0 then
			local bestM, bestD = nil, math.huge
			for _, camp in ipairs(camps) do
				for _, child in ipairs(candidates) do
					local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
					if tH and (tH.Position - camp.position).Magnitude <= 35 then
						local d = (tH.Position - originPos).Magnitude
						if d < bestD then bestD = d bestM = child end
					end
				end
			end
			if bestM then return bestM, bestD, true, nil end
			return nil, math.huge, true, camps[1]
		end
	end

	local hasEnemyFilter = next(state.selectedEnemies) ~= nil
	local bQM, bQD, bQS, bSM, bSD = nil, math.huge, 0, nil, math.huge
	for _, child in ipairs(candidates) do
		if isModelInWorld(child, wn) then
			local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
			local dist = (tH.Position - originPos).Magnitude
			if maxR == 0 or dist <= maxR then
				if useQ and hasQ then
					local qs = getMatchScore(child.Name, qKws)
					if qs > 0 and (qs > bQS or (qs == bQS and dist < bQD)) then bQS = qs bQD = dist bQM = child end
				end
				if (not hasEnemyFilter or state.selectedEnemies[child.Name]) and dist < bSD then bSD = dist bSM = child end
			end
		end
	end
	if useQ and bQM then return bQM, bQD, true, nil end
	if allowFallback == false then return nil, math.huge, false, nil end
	if not bSM and maxR > 0 then
		for _, child in ipairs(candidates) do
			if isModelInWorld(child, wn) then
				local tH = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
				if tH and (not hasEnemyFilter or state.selectedEnemies[child.Name]) then
					local dist = (tH.Position - originPos).Magnitude
					if dist < bSD then bSD = dist bSM = child end
				end
			end
		end
	end
	return bSM, bSD, false, nil
end

local function leftClickEnemy(targetHRP)
	local cam = workspace.CurrentCamera
	if not cam or not targetHRP then return end
	local sp, onScr = cam:WorldToViewportPoint(targetHRP.Position)
	if not onScr or sp.Z <= 0 then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, targetHRP.Position) task.wait(0.03) sp = cam:WorldToViewportPoint(targetHRP.Position) end
	local x, y = math.floor(sp.X), math.floor(sp.Y)
	pcall(function()
		VirtualInputManager:SendMouseMoveEvent(x, y, game) task.wait(0.03)
		VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1) task.wait(0.05)
		VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
	end)
end

local function engageEnemyModel(model, targetHRP)
	local engagedByEcs = false
	if model and ECS.world and ECS.replicator then
		local hostiles, _, packByModel = scanEcsUnits()
		if hostiles[model] then
			local pack = packByModel[model]
			local srv = pack and ECS.replicator.get_server_entity and ECS.replicator:get_server_entity(pack)
			if srv then
				local alreadyFocused = false
				if ECS.HostileFocus and ECS.HostileFocus.resolve then
					local okH, hf = pcall(ECS.HostileFocus.resolve)
					if okH and hf and hf.packSet and hf.packSet[pack] then alreadyFocused = true end
				end
				local net = ReplicatedStorage:FindFirstChild("Network")
				local ep = net and net:FindFirstChild("EngagePack")
				if ep then
					engagedByEcs = true
					if (not alreadyFocused) or (os.clock() - (state.lastEngagePackAt or 0)) >= 1.5 then
						state.lastEngagePackAt = os.clock()
						pcall(function() ep:FireServer(srv) end)
					end
				end
			end
		end
	end
	if (not engagedByEcs) and state.autoClick and targetHRP then leftClickEnemy(targetHRP) end
end

local function useChampionAbilities()
	for slot = 1, 10 do
		if state.abilitySlots[slot] then
			local ok = ClientChampionAbilityService and ClientChampionAbilityService.ActivateBySlotIndex and pcall(ClientChampionAbilityService.ActivateBySlotIndex, slot)
			if not ok then
				local kc = CHOICES.SLOT_KEYCODES[slot]
				if kc then pcall(function() VirtualInputManager:SendKeyEvent(true, kc, false, game) task.wait(0.02) VirtualInputManager:SendKeyEvent(false, kc, false, game) end) end
			end
		end
	end
end

local function scanQuestNPCs(mapFilter)
	local maps = workspace:FindFirstChild("Maps")
	if not maps then return {} end
	local res = {}
	for _, mm in ipairs(maps:GetChildren()) do
		if mapFilter == "All" or mm.Name == mapFilter then
			local nf = mm:FindFirstChild("NPCs") or mm:FindFirstChild("Npcs")
			if nf then
				for _, npc in ipairs(nf:GetChildren()) do
					for _, d in ipairs(npc:GetDescendants()) do
						if d:IsA("ProximityPrompt") and (d.ActionText or ""):lower():find("talk") then
							local dn = (d.ObjectText ~= "" and d.ObjectText) or npc.Name
							table.insert(res, { key=mm.Name..":"..npc.Name, mapName=mm.Name, npcName=npc.Name, displayName=dn, model=npc, prompt=d })
							break
						end
					end
				end
			end
		end
	end
	table.sort(res, function(a, b) return a.mapName ~= b.mapName and a.mapName < b.mapName or a.displayName < b.displayName end)
	return res
end

local function scanQuestlineChoices()
	local out = {}
	for _, e in ipairs(scanQuestNPCs(resolveWorldName(state.questMap))) do table.insert(out, { label = string.format("%s [%s]", e.displayName, e.mapName), value = e.key }) end
	return out
end

local function advanceQuestDialogueUI()
	for _ = 1, 6 do
		local clicked = false
		for _, gui in ipairs(PlayerGui:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= EXISTING_GUI_NAME then
				local gL = gui.Name:lower()
				if gL:find("talk") or gL:find("quest") or gL:find("mission") or gL:find("scene") or gL:find("dialog") then
					for _, btn in ipairs(gui:GetDescendants()) do
						if btn:IsA("GuiButton") and btn.Visible then
							local txt = btn:IsA("TextButton") and btn.Text:lower() or ((btn:FindFirstChildOfClass("TextLabel") and btn:FindFirstChildOfClass("TextLabel").Text:lower()) or "")
							if txt:find("accept") or txt:find("claim") or txt:find("continue") or txt:find("next") or txt:find("start") or txt:find("ok") then
								if clickGuiButton(btn) then clicked = true end
							end
						end
					end
				end
			end
		end
		if not clicked then break end
		task.wait(0.25)
	end
end

local function findBestPromptInWorld(keywords, actionHint)
	local wn = LocalPlayer:GetAttribute("OverworldWorldId") or "All"
	local root = (workspace:FindFirstChild("Maps") and workspace.Maps:FindFirstChild(wn)) or workspace
	local bestP, bestS = nil, -1
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Enabled then
			local act, obj = (d.ActionText or ""):lower(), (d.ObjectText or ""):lower()
			local pn = (d.Parent and d.Parent.Name:lower() or "") .. " " .. ((d.Parent and d.Parent.Parent and d.Parent.Parent.Name:lower()) or "")
			local sc = getMatchScore(act .. " " .. obj .. " " .. pn, keywords) + ((actionHint and act:find(actionHint, 1, true)) and 3 or 0)
			if sc > bestS then bestS = sc bestP = d end
		end
	end
	return bestP, bestS
end

local function runAutoGetQuests(statusLabel)
	if state.isDoingQuestAction then return end
	state.isDoingQuestAction = true
	pcall(function()
		local wm = resolveWorldName(state.questMap)
		if state.questMap == "All" and OverworldMode and OverworldMode.getReleasedWorlds and state.autoNpcTravel then
			local tr = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("Overworld_Travel")
			for _, w in ipairs(OverworldMode.getReleasedWorlds()) do
				if tr and tr:IsA("RemoteFunction") then
					local okT, resT = pcall(function() return tr:InvokeServer(w.id) end)
					if okT and resT ~= false then task.wait(0.8) end
				end
			end
		end
		local snapQ = getDataSnapshot()
		local clearedBosses = (snapQ and snapQ.ClearedBosses) or {}
		local claimedLines = (snapQ and snapQ.ClaimedQuestlines) or {}
		local unlockedWorlds = { hub=true, alien=true, pirate=clearedBosses.alien==true, ninja=clearedBosses.pirate==true, city=clearedBosses.ninja==true, ant=clearedBosses.city==true }
		local npcs, hasF, targets = scanQuestNPCs(wm), next(state.selectedQuestlines) ~= nil, {}
		for _, e in ipairs(npcs) do
			if (not hasF or state.selectedQuestlines[e.key]) and (state.questMap ~= "All" or unlockedWorlds[e.mapName] ~= false) then
				table.insert(targets, e)
			end
		end
		if #targets == 0 then if statusLabel then statusLabel.Text = "  Quests: No matching NPCs" end return end
		local net = ReplicatedStorage:FindFirstChild("Network")
		local accR, clR = net and net:FindFirstChild("AcceptNpcQuest"), net and net:FindFirstChild("ClaimQuest")
		local function nextQuestForNpc(nid)
			if not QuestsConfig or not QuestsConfig.getAllLines then return nil end
			local okL, lines = pcall(QuestsConfig.getAllLines)
			if not okL or type(lines) ~= "table" then return nil end
			for _, ln in ipairs(lines) do
				local matchG = (ln.defaultGiver == nid)
				if not matchG and type(ln.givers) == "table" then for _, g in ipairs(ln.givers) do if g == nid then matchG = true break end end end
				if matchG and type(ln.quests) == "table" then
					local nx = (claimedLines[ln.id] or 0) + 1
					if ln.quests[nx] and not (snapQ and snapQ.QuestProgress and snapQ.QuestProgress[ln.quests[nx]]) then
						return ln.quests[nx]
					end
				end
			end
			return nil
		end
		for _, entry in ipairs(targets) do
			if not state.running then break end
			local npcId = entry.model and (entry.model:GetAttribute("NpcId") or entry.npcName) or entry.npcName
			local nextQid = nextQuestForNpc(npcId)
			if nextQid and accR and accR:IsA("RemoteFunction") then
				if state.autoNpcTravel then ensureWorldTravel(entry.mapName, statusLabel) end
				local okA, resA = pcall(function() return accR:InvokeServer(npcId, nextQid) end)
				if okA and resA then
					if statusLabel then statusLabel.Text = "  Accepted: " .. tostring(nextQid) end
					task.wait(0.25)
					if state.restoreIdentity then state.restoreIdentity() end
				else
					local _, _, hrp = getCharacterParts()
					if hrp and entry.model and entry.model.Parent then
						if state.autoNpcTravel then local p = entry.model:GetPivot().Position moveToCFrame(hrp, CFrame.lookAt(p + Vector3.new(0,0,5), p), true) task.wait(0.15) end
						if statusLabel then statusLabel.Text = "  Quests: Talking to " .. entry.displayName end
						triggerPrompt(entry.prompt) task.wait(0.35) advanceQuestDialogueUI()
						if clR and clR:IsA("RemoteFunction") then pcall(function() clR:InvokeServer(npcId) end) end
						pcall(function() accR:InvokeServer(npcId, nextQid) end)
						task.wait(0.3)
					end
				end
			end
		end
		if statusLabel then statusLabel.Text = "  Quests: NPC check complete" end
	end)
	state.isDoingQuestAction = false
end

local recordPreRunServer
local function executeFullQuestObjective(obj, statusLabel)
	local _, _, hrp = getCharacterParts()
	if not hrp then return false end
	local net = ReplicatedStorage:FindFirstChild("Network")
	if obj.kind == "turn_in" then
		statusLabel.Text = "  Quest [Turn In]: " .. (obj.heading ~= "" and obj.heading or obj.text)
		local clR = net and net:FindFirstChild("ClaimQuest")
		if obj.questId and clR then pcall(function() clR:InvokeServer(obj.questId) end) end
		if obj.actionBtn then clickGuiButton(obj.actionBtn) task.wait(0.4) end
		local bestN, bestS = nil, 0
		for _, e in ipairs(scanQuestNPCs(LocalPlayer:GetAttribute("OverworldWorldId") or "All")) do
			local sc = getMatchScore(e.displayName .. " " .. e.npcName, obj.headingKeywords) + getMatchScore(e.displayName .. " " .. e.npcName, obj.keywords)
			if sc > bestS then bestS = sc bestN = e end
		end
		if bestN then
			local p = bestN.model:GetPivot().Position
			moveToCFrame(hrp, CFrame.lookAt(p + Vector3.new(0,0,5), p), true) task.wait(0.15)
			triggerPrompt(bestN.prompt) task.wait(0.35) advanceQuestDialogueUI()
			local nid, accR = bestN.model:GetAttribute("NpcId") or bestN.npcName, net and net:FindFirstChild("AcceptNpcQuest")
			if clR then pcall(function() clR:InvokeServer(nid) end) end
			if accR then pcall(function() accR:InvokeServer(nid) end) end
			task.wait(0.4)
			return true
		end
	elseif obj.kind == "equip" then
		local snap = getDataSnapshot()
		local rem = net and net:FindFirstChild("SetEquippedChampions")
		if snap and snap.Champions and rem and CharacterDefs and CharacterDefs.get then
			local wantEl = nil
			for _, el in ipairs({"Nature","Fire","Spark","Water","Light","Dark","Normal"}) do
				if obj.text:lower():find(el:lower(), 1, true) then wantEl = el break end
			end
			if wantEl then
				local pickUid = nil
				for uid, ch in pairs(snap.Champions) do
					local okD, def = pcall(CharacterDefs.get, ch.id)
					if okD and def and def.element == wantEl then pickUid = uid break end
				end
				if pickUid then
					local eq = table.clone(snap.EquippedChampions or {})
					local already = false
					for _, u in ipairs(eq) do if u == pickUid then already = true break end end
					if not already then
						if #eq > 0 then eq[#eq] = pickUid else eq[1] = pickUid end
						rem:FireServer(eq)
						if statusLabel then statusLabel.Text = "  Quest [Equip]: " .. wantEl end
						task.wait(0.4)
						return true
					end
				end
			end
		end
	elseif obj.kind == "feed" then
		local snap = getDataSnapshot()
		local items = (snap and snap.Items) or {}
		local uid, bestLv = nil, math.huge
		for _, cUid in ipairs((snap and snap.EquippedChampions) or {}) do
			local ch = snap.Champions and snap.Champions[cUid]
			local lv = (ch and ch.level) or 1
			if lv < bestLv then bestLv = lv uid = cUid end
		end
		if not uid and snap and snap.Champions then
			for cUid, ch in pairs(snap.Champions) do
				local lv = ch.level or 1
				if lv < bestLv then bestLv = lv uid = cUid end
			end
		end
