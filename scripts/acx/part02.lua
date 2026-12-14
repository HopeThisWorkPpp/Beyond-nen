-- Anime Champions X (Zentynal port) -- part 2: common helpers, chests, summon

-- Common Helpers
local function getCharacterParts()
	local char = LocalPlayer.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then return nil, nil, nil end
	return char, hum, hrp
end

local function isEnemyAlive(model)
	if not model or not model.Parent or Players:GetPlayerFromCharacter(model) or isChampionModel(model) or model:FindFirstAncestor("Geometry") then return false end
	local hum = model:FindFirstChildOfClass("Humanoid")
	local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	return hum ~= nil and hrp ~= nil and hum.Health > 0
end

local function resolveWorldName(worldValue)
	return (not worldValue or worldValue == "Current") and (LocalPlayer:GetAttribute("OverworldWorldId") or "All") or worldValue
end

local function isModelInWorld(model, worldName)
	if not worldName or worldName == "All" then return true end
	local maps = workspace:FindFirstChild("Maps")
	local mapModel = maps and maps:FindFirstChild(worldName)
	if not mapModel then return true end
	local hrp = model:IsA("BasePart") and model or (model:FindFirstChild("HumanoidRootPart") or (model:IsA("Model") and model.PrimaryPart))
	if not hrp then return false end
	local ok, cf, size = pcall(function() return mapModel:GetBoundingBox() end)
	if ok and cf and size then
		local rel = cf:PointToObjectSpace(hrp.Position)
		return math.abs(rel.X) <= (size.X * 0.5 + 150) and math.abs(rel.Z) <= (size.Z * 0.5 + 150)
	end
	return (hrp.Position - mapModel:GetPivot().Position).Magnitude <= 1200
end

local function cancelActiveTween()
	if state.activeTween then pcall(function() state.activeTween:Cancel() end) state.activeTween = nil end
end

local function moveToCFrame(hrp, targetCFrame, waitUntilDone)
	if state.moveMode == "Instant" then cancelActiveTween() hrp.CFrame = targetCFrame return end
	local dist = (hrp.Position - targetCFrame.Position).Magnitude
	if dist < 2 then cancelActiveTween() hrp.CFrame = targetCFrame return end
	local dur = math.clamp(dist / math.max(state.tweenSpeed, 10), 0.05, 8)
	cancelActiveTween()
	local tw = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = targetCFrame })
	state.activeTween = tw
	tw:Play()
	if waitUntilDone then tw.Completed:Wait() end
end

local function retreatUnits()
	if not state.autoRetreatOnStop then return end
	local net = ReplicatedStorage:FindFirstChild("Network")
	local r = net and net:FindFirstChild("RetreatUnits")
	if r and r:IsA("RemoteEvent") then pcall(function() r:FireServer() end) end
end

local function ensureWorldTravel(targetWorld, statusLabel)
	if not state.autoWorldTravel or not targetWorld or targetWorld == "All" then return end
	if LocalPlayer:GetAttribute("OverworldWorldId") == targetWorld or (os.clock() - state.lastTravelAttempt) < 3 then return end
	state.lastTravelAttempt = os.clock()
	local net = ReplicatedStorage:FindFirstChild("Network")
	local tr = net and net:FindFirstChild("Overworld_Travel")
	if tr and tr:IsA("RemoteFunction") then
		if statusLabel then statusLabel.Text = "  Traveling to " .. targetWorld .. "..." end
		pcall(function() tr:InvokeServer(targetWorld) end)
		task.wait(1.2)
	end
end

local function triggerPrompt(prompt)
	if not prompt or not prompt.Parent then return end
	if fireproximityprompt then pcall(fireproximityprompt, prompt)
	else pcall(function() prompt:InputHoldBegin() task.wait(math.max(prompt.HoldDuration, 0.05)) prompt:InputHoldEnd() end) end
end

local function clickGuiButton(btn)
	if not btn or not btn:IsA("GuiButton") then return false end
	if firesignal then pcall(firesignal, btn.Activated) pcall(firesignal, btn.MouseButton1Click) return true end
	return false
end

local function getPromptPosition(prompt)
	local p = prompt.Parent
	if p:IsA("BasePart") then return p.Position end
	if p:IsA("Attachment") and p.Parent:IsA("BasePart") then return p.Parent.Position end
	if p:IsA("Model") then return p:GetPivot().Position end
	return nil
end

local function findInstancePosition(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Model") then return inst:GetPivot().Position end
	local p = inst:FindFirstChildWhichIsA("BasePart", true)
	return p and p.Position or nil
end

local function worldOfInstance(inst)
	local maps = workspace:FindFirstChild("Maps")
	if not maps or not inst then return nil end
	local cur = inst
	while cur and cur.Parent do if cur.Parent == maps then return cur.Name end cur = cur.Parent end
	return nil
end

local function formatSeconds(sec)
	sec = math.max(0, math.floor(sec))
	local m, s = math.floor(sec / 60), sec % 60
	return m > 0 and string.format("%dm %02ds", m, s) or string.format("%ds", s)
end

local function getWorldChoices()
	local opts = { {label="Current World",value="Current"}, {label="All Worlds",value="All"} }
	local maps = workspace:FindFirstChild("Maps")
	if maps then for _, m in ipairs(maps:GetChildren()) do table.insert(opts, {label=m.Name,value=m.Name}) end end
	return opts
end

local function getRarityChoices()
	local order = (RarityConfig and RarityConfig.ORDER) or { "Common","Rare","Epic","Legendary","Mythic","Secret" }
	local out = {}
	for _, r in ipairs(order) do
		local d = (RarityConfig and RarityConfig.getDisplayName and RarityConfig.getDisplayName(r)) or r
		table.insert(out, { label = d, value = r })
	end
	return out
end

local function getBannerChoices()
	local ids = (BannerRules and BannerRules.orderedIds and BannerRules.orderedIds())
	local out = {}
	if type(ids) == "table" and #ids > 0 then
		for _, id in ipairs(ids) do
			local cfg = BannerConfig and BannerConfig[id]
			table.insert(out, { label = ((cfg and cfg.displayName) or id) .. " (" .. id .. ")", value = id })
		end
	else
		for _, fb in ipairs(CHOICES.FALLBACK_BANNERS) do
			local cfg = BannerConfig and BannerConfig[fb.id]
			table.insert(out, { label = ((cfg and cfg.displayName) or fb.name) .. " (" .. fb.id .. ")", value = fb.id })
		end
	end
	return out
end

local function getAbilitySlotChoices()
	local out = {}
	for i = 1, 10 do table.insert(out, { label = "Slot " .. i, value = i }) end
	return out
end

-- Safe Chests (Anti-Robux Guard + Optional Key Chests)
local function isChestEligible(chestInst, allowKeyChests)
	if not chestInst or not chestInst.Parent then return false, nil, false end
	local chestId = chestInst:GetAttribute("ChestId")
	if not chestId then return false, nil, false end
	if ChestClaimants and ChestClaimants.mayClaim then
		if not ChestClaimants.mayClaim(chestInst:GetAttribute(ChestClaimants.ATTRIBUTE), LocalPlayer.UserId) then
			return false, chestId, false
		end
	end
	local keyId = chestInst:GetAttribute((ChestClaimants and ChestClaimants.KEY_ATTRIBUTE) or "LockKeyItemId")
	if keyId ~= nil and tostring(keyId) ~= "" then
		local freeAttr = chestInst:GetAttribute((ChestClaimants and ChestClaimants.FREE_ATTRIBUTE) or "LockFreeUserIds")
		local isFreeForUser = freeAttr ~= nil and ChestClaimants and ChestClaimants.mayClaim and ChestClaimants.mayClaim(freeAttr, LocalPlayer.UserId)
		if not isFreeForUser then
			if not allowKeyChests then return false, chestId, true end
			local snap = getDataSnapshot()
			local cnt = (snap and snap.Items and snap.Items[keyId]) or 0
			if not (ChestClaimants and ChestClaimants.opensFor and ChestClaimants.opensFor(freeAttr, LocalPlayer.UserId, cnt)) then
				return false, chestId, true -- Anti-Robux Guard: NEVER open if opensFor is false
			end
		end
	end
	return true, chestId, (keyId ~= nil)
end

local function openEligibleChests(worldFilter, allowKeyChests, statusLabel)
	local net = ReplicatedStorage:FindFirstChild("Network")
	local openRemote = net and net:FindFirstChild("OpenChest")
	if not openRemote then return 0 end
	local opened = 0
	for _, inst in ipairs(CollectionService:GetTagged("Chest")) do
		if (not worldFilter or worldFilter == "All" or isModelInWorld(inst, worldFilter)) then
			local ok, cid, isKey = isChestEligible(inst, allowKeyChests)
			if ok then
				local _, _, hrp = getCharacterParts()
				local pos = findInstancePosition(inst)
				if hrp and pos then
					if statusLabel then pcall(function() statusLabel.Text = string.format("  Opening %sChest: %s", isKey and "Key " or "", tostring(cid)) end) end
					if (hrp.Position - pos).Magnitude > 14 then moveToCFrame(hrp, CFrame.lookAt(pos + Vector3.new(0,0,4), pos), true) task.wait(0.1) end
					for _, pr in ipairs(inst:GetDescendants()) do if pr:IsA("ProximityPrompt") and pr.Enabled then triggerPrompt(pr) end end
					pcall(function() openRemote:FireServer(cid) end)
					opened = opened + 1
					task.wait(0.25)
					if state.restoreIdentity then state.restoreIdentity() end
				end
			end
		end
	end
	return opened
end

-- Champions, Summon
local function getChampionInfo(champId)
	if CharacterDefs and CharacterDefs.get then
		local ok, def = pcall(CharacterDefs.get, champId)
		if ok and def then return def.displayName or champId, def.rarity or "Common" end
	end
	return tostring(champId), "Common"
end

local function getEquippedSet(snap)
	local s = {}
	for _, uid in pairs((snap and snap.EquippedChampions) or {}) do s[uid] = true end
	return s
end

local function getBannerPoolChoices()
	local out = {}
	if BannerRules and BannerRules.poolIds then
		local ok, pool = pcall(BannerRules.poolIds, state.summonBanner)
		if ok and type(pool) == "table" then
			for _, cid in ipairs(pool) do local n, r = getChampionInfo(cid) table.insert(out, { label = string.format("%s [%s]", n, r), value = cid }) end
		end
	end
	return out
end

local function lockHighRarityAndShiny()
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return 0 end
	local locks, cnt = {}, 0
	for uid, ch in pairs(snap.Champions) do
		if not ch.locked then
			local _, rar = getChampionInfo(ch.id)
			if ch.shiny == true or rar == "Mythic" or rar == "Secret" then locks[uid] = true cnt = cnt + 1 end
		end
	end
	if cnt > 0 then
		local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("SetChampionLocks")
		if rem then pcall(function() rem:InvokeServer(locks) end) end
	end
	return cnt
end

local function dismantleByRarity(raritySet, shinyGuard, statusLabel)
	local snap = getDataSnapshot()
	if not snap or not snap.Champions then return 0 end
	local eq, uids = getEquippedSet(snap), {}
	for uid, ch in pairs(snap.Champions) do
		if not ch.locked and not eq[uid] and not (shinyGuard and ch.shiny == true) then
			local _, rar = getChampionInfo(ch.id)
			if raritySet[rar] then table.insert(uids, uid) end
		end
	end
	if #uids > 0 then
		local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("DismantleChampions")
		if rem then
			local ok, res = pcall(function() return rem:InvokeServer(uids) end)
			if ok and res and res.success and statusLabel then statusLabel.Text = string.format("  Dismantled %d champion(s)", #uids) return #uids end
		end
	end
	return 0
end

local function equipBestBaseStatsAction(statusLabel, silent)
	local snap = getDataSnapshot()
	if not snap or not snap.Champions or not ChampionRanking or not EquipSlotsConfig then return end
	local baseChamps = {}
	for uid, ch in pairs(snap.Champions) do local cl = table.clone(ch) cl.total_xp = 0 baseChamps[uid] = cl end
	local slots = EquipSlotsConfig.resolve(snap)
	local cur = snap.EquippedChampions or {}
	local best = ChampionRanking.pickBest(baseChamps, slots, cur)
	if not best then return end
	local same = (#best == #cur)
	if same then
		local curSet = {} for _, u in ipairs(cur) do curSet[u] = true end
		for _, u in ipairs(best) do if not curSet[u] then same = false break end end
	end
	if same then if not silent and statusLabel then statusLabel.Text = "  Units: Already wearing best base team!" end return end
	local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("SetEquippedChampions")
	if rem then
		rem:FireServer(best)
		if statusLabel then
			local names = {}
			for _, u in ipairs(best) do local c = snap.Champions[u] if c then table.insert(names, (getChampionInfo(c.id))) end end
			statusLabel.Text = "  Base Best (" .. #best .. "): " .. table.concat(names, ", ")
		end
	end
end

local function dismissBannerCutsceneOverlay()
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled then
			local gL = gui.Name:lower()
			if gL:find("summon") or gL:find("unlock") or gL:find("reveal") then
				local anyBtn = false
				for _, b in ipairs(gui:GetDescendants()) do
					if b:IsA("GuiButton") and b.Visible then
						local t = b:IsA("TextButton") and b.Text:lower() or ""
						if t == "" or t:find("skip") or t:find("continue") or t:find("tap") or t:find("close") then
							if clickGuiButton(b) then anyBtn = true end
						end
					end
				end
				if not anyBtn then
					for _, child in ipairs(gui:GetChildren()) do
						if child:IsA("GuiObject") and child.Visible then
							pcall(function() VirtualInputManager:SendMouseButtonEvent(400,300,0,true,game,1) VirtualInputManager:SendMouseButtonEvent(400,300,0,false,game,1) end)
							break
						end
					end
				end
			end
		end
	end
end

local function runOneSummon(statusLabel)
	local pullRemote = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("PullFromBanner")
	if not pullRemote then return end
	local pullCount = tonumber(state.summonCount) or 10
	local sSnap = getDataSnapshot()
	if BannerConfig and BannerRules and BannerRules.maxPulls and BannerConfig[state.summonBanner] then
		local okR, RepairsMod = pcall(function() return require(ReplicatedStorage.Config.Repairs) end)
		local okRR, RepairRulesMod = pcall(function() return require(ReplicatedStorage.Shared.RepairRules) end)
		if okR and okRR and RepairsMod and RepairsMod.summonSizes and RepairRulesMod and RepairRulesMod.isRepaired and sSnap then
			local bonus = 0
			for _, v in ipairs(RepairsMod.summonSizes()) do
				if RepairRulesMod.isRepaired(sSnap.Repaired, v.id) and v.opens and v.opens.kind == "summon_pulls" then
					bonus = bonus + (v.opens.amount or v.opens.pulls or 0)
				end
			end
			local maxAllowed = BannerRules.maxPulls(BannerConfig[state.summonBanner], bonus)
			if type(maxAllowed) == "number" and maxAllowed > 0 and pullCount > maxAllowed then
				pullCount = maxAllowed
			end
		end
	end
	local boosterArg = (state.summonBooster ~= "none") and state.summonBooster or nil
	if boosterArg and ((sSnap and sSnap.Items and sSnap.Items[boosterArg]) or 0) <= 0 then boosterArg = nil end
	local ok, res = pcall(function()
		if boosterArg then return pullRemote:InvokeServer(state.summonBanner, pullCount, boosterArg) end
		return pullRemote:InvokeServer(state.summonBanner, pullCount)
	end)
	if not ok or type(res) ~= "table" then if statusLabel then statusLabel.Text = "  Summon failed" end return end
	local pulls = res.champions or res.pulls or res.results or {}
	local okPull = res.success or (type(pulls) == "table" and #pulls > 0)
	if not okPull then if statusLabel then statusLabel.Text = "  Summon: " .. tostring(res.reason or res.error or "stopped") end state.autoSummon = false return end
	if state.skipAnimation then dismissBannerCutsceneOverlay() end
	local stopHit, pulled = nil, 0
	for _, entry in ipairs(res.champions or res.pulls or res.results or {}) do
		pulled = pulled + 1
		local cid = (type(entry) == "table" and entry.id) or entry
		if cid and state.stopSummonTargets[cid] then stopHit = getChampionInfo(cid) end
	end
	if state.autoLockHigh then lockHighRarityAndShiny() end
	if state.autoEquipBestBase then equipBestBaseStatsAction(statusLabel, true) end
	if state.autoDismantle and next(state.dismantleRarities) ~= nil then dismantleByRarity(state.dismantleRarities, true, nil) end
	if stopHit then state.autoSummon = false if statusLabel then statusLabel.Text = "  Summon: Got target " .. stopHit .. "!" end
	elseif statusLabel then statusLabel.Text = string.format("  Summoned %dx (%d new)", state.summonCount, pulled) end
end

