-- Anime Champions X (Zentynal port) -- part 3: feed helpers, network listeners, teleports, merchants, rewards

state.unitSelectedUid, state.unitFeedFruit, state.unitShinyGuard = nil, "auto", true

local function getFruitChoices()
	local out = { { label = "Auto (Best Available)", value = "auto" } }
	if ItemDefs and ItemDefs.ids then
		for _, id in ipairs(ItemDefs.ids()) do
			if ItemDefs.isFeedable and ItemDefs.isFeedable(id) then
				local d = ItemDefs.get(id)
				table.insert(out, { label = (d and d.displayName) or id, value = id })
			end
		end
	end
	return out
end

local function feedChampionAction(toCap, statusLabel)
	local uid = state.unitSelectedUid
	if not uid then if statusLabel then statusLabel.Text = "  Units: Select a champion first" end return end
	local snap = getDataSnapshot()
	local ch = snap and snap.Champions and snap.Champions[uid]
	if not ch then return end
	local items, fruitOrder = snap.Items or {}, {}
	if state.unitFeedFruit == "auto" then
		for _, c in ipairs(getFruitChoices()) do
			if c.value ~= "auto" and (items[c.value] or 0) > 0 then
				local fDef = ItemDefs.getFood(c.value)
				table.insert(fruitOrder, { id = c.value, xp = (fDef and fDef.xp) or 1, count = items[c.value] })
			end
		end
		table.sort(fruitOrder, function(a, b) return a.xp > b.xp end)
	elseif (items[state.unitFeedFruit] or 0) > 0 then
		local fDef = ItemDefs.getFood(state.unitFeedFruit)
		table.insert(fruitOrder, { id = state.unitFeedFruit, xp = (fDef and fDef.xp) or 1, count = items[state.unitFeedFruit] })
	end
	if #fruitOrder == 0 then if statusLabel then statusLabel.Text = "  Units: No fruits available" end return end
	local rem = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("FeedChampion")
	if not rem then return end
	if not toCap then
		local ok, res = pcall(function() return rem:InvokeServer(uid, { [fruitOrder[1].id] = 1 }) end)
		if statusLabel then statusLabel.Text = (ok and res and res.success) and ("  Units: Fed 1x " .. fruitOrder[1].id) or ("  Feed: " .. tostring(res and res.reason or "max/failed")) end
		return
	end
	local maxLvl = (ChampionLevelCap and ChampionLevelCap.forChampion) and ChampionLevelCap.forChampion(snap, ch) or 100
	local capXP = (LevelConfig and LevelConfig.xpForLevel) and LevelConfig.xpForLevel(maxLvl) or 999999999
	local need = capXP - (ch.total_xp or 0)
	if need <= 0 then if statusLabel then statusLabel.Text = "  Units: Already at Lv." .. maxLvl .. " cap!" end return end
	local bag = {}
	for _, f in ipairs(fruitOrder) do
		if need <= 0 then break end
		local take = math.min(f.count, math.ceil(need / math.max(f.xp, 1)))
		if take > 0 then bag[f.id] = take need = need - (take * f.xp) end
	end
	local ok, res = pcall(function() return rem:InvokeServer(uid, bag) end)
	if statusLabel then statusLabel.Text = (ok and res and res.success) and "  Units: Fed to cap!" or ("  Feed cap: " .. tostring(res and res.reason or "failed")) end
end

-- Network Listeners
do
	local net = ReplicatedStorage:FindFirstChild("Network")
	if net then
		local cd = net:FindFirstChild("OverworldBoss_ChestCooldown")
		if cd and cd:IsA("RemoteEvent") then
			table.insert(state.connections, cd.OnClientEvent:Connect(function(a1, a2)
				local secs = type(a1)=="number" and a1 or (type(a2)=="number" and a2) or (type(a1)=="table" and (a1.remaining or a1.cooldown or a1.seconds or a1.duration))
				if secs and secs > 0 then state.bossCooldownEnd = (secs > 1000000000) and (os.clock() + math.max(0, secs - os.time())) or (os.clock() + secs) end
			end))
		end
		local tr = net:FindFirstChild("Tower_Result")
		if tr and tr:IsA("RemoteEvent") then
			table.insert(state.connections, tr.OnClientEvent:Connect(function(res) state.pendingTowerResult = res end))
		end
		local rr = net:FindFirstChild("Gamemode_RunReset")
		if rr and rr:IsA("RemoteEvent") then
			table.insert(state.connections, rr.OnClientEvent:Connect(function() state.pendingTowerResult = nil end))
		end
		local dr = net:FindFirstChild("Departure_Refused")
		if dr and dr:IsA("RemoteEvent") then
			table.insert(state.connections, dr.OnClientEvent:Connect(function(a1, a2)
				if state.checkRaidWaitFromReasons then
					state.checkRaidWaitFromReasons(a1)
					state.checkRaidWaitFromReasons(a2)
				end
			end))
		end
	end
end

-- Instant Teleports (Worlds, Hub Warps, NPCs, Boss Gates, Banners, Merchants, Machines)
local function getTeleportDestinations(category)
	local out = {}
	if category == "Worlds" then
		local worlds = (OverworldMode and OverworldMode.getReleasedWorlds and OverworldMode.getReleasedWorlds()) or {}
		if #worlds > 0 then
			for _, w in ipairs(worlds) do table.insert(out, { label = (w.displayName or w.id) .. " (" .. w.id .. ")", value = w.id, kind = "world", worldId = w.id }) end
		elseif workspace:FindFirstChild("Maps") then
			for _, m in ipairs(workspace.Maps:GetChildren()) do table.insert(out, { label = m.Name, value = m.Name, kind = "world", worldId = m.Name }) end
		end
	elseif category == "Hub" and HubWarpShared then
		if HubWarpShared.cityDestinations then
			local ok, list = pcall(HubWarpShared.cityDestinations)
			if ok and type(list) == "table" then
				for _, d in ipairs(list) do
					local id = type(d) == "table" and d.id or tostring(d)
					table.insert(out, { label = type(d) == "table" and (d.label or id) or id, value = id, kind = "hub", warpId = id })
				end
			end
		end
		if HubWarpShared.worldDestinations then
			local ok, list = pcall(HubWarpShared.worldDestinations)
			if ok and type(list) == "table" then
				for _, d in ipairs(list) do
					local id = type(d) == "table" and d.id or tostring(d)
					table.insert(out, { label = "World: " .. id, value = "world:" .. id, kind = "hub", warpId = id })
				end
			end
		end
	elseif category == "NPCs" then
		for _, inst in ipairs(CollectionService:GetTagged("Npc")) do
			table.insert(out, { label = string.format("%s [%s]", inst:GetAttribute("NpcId") or inst.Name, worldOfInstance(inst) or "?"), value = inst:GetFullName(), kind = "inst", instance = inst, worldId = worldOfInstance(inst) or "?" })
		end
	elseif category == "BossGates" then
		for _, inst in ipairs(CollectionService:GetTagged("BossGate")) do
			local w = inst:GetAttribute("WorldId") or worldOfInstance(inst) or "?"
			table.insert(out, { label = "Boss Gate [" .. tostring(w) .. "]", value = inst:GetFullName(), kind = "inst", instance = inst, worldId = w })
		end
	elseif category == "Banners" then
		for _, inst in ipairs(CollectionService:GetTagged("Banner")) do
			local w = worldOfInstance(inst) or "?"
			table.insert(out, { label = string.format("%s [%s]", inst.Name, w), value = inst:GetFullName(), kind = "inst", instance = inst, worldId = w })
		end
	elseif category == "Merchants" then
		local seen = {}
		for _, inst in ipairs(CollectionService:GetTagged("Npc")) do
			local nid = tostring(inst:GetAttribute("NpcId") or inst.Name)
			if nid:lower():find("merchant") then
				local w = worldOfInstance(inst) or "?"
				if not seen[nid .. "@" .. w] then
					seen[nid .. "@" .. w] = true
					table.insert(out, { label = string.format("%s [%s]", nid, w), value = inst:GetFullName(), kind = "inst", instance = inst, worldId = w })
				end
			end
		end
	elseif category == "Machines" then
		for _, inst in ipairs(CollectionService:GetTagged("LobbyMachine")) do
			local w = worldOfInstance(inst) or "champion_city"
			table.insert(out, { label = string.format("%s [%s]", inst.Name, w), value = inst:GetFullName(), kind = "inst", instance = inst, worldId = w })
		end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

local function executeTeleport(entry, statusLabel)
	if not entry then if statusLabel then statusLabel.Text = "  Teleport: Select a destination" end return end
	local net = ReplicatedStorage:FindFirstChild("Network")
	if entry.kind == "world" then
		local tr = net and net:FindFirstChild("Overworld_Travel")
		if tr and tr:IsA("RemoteFunction") then
			if statusLabel then statusLabel.Text = "  Warping -> " .. entry.worldId end
			pcall(function() tr:InvokeServer(entry.worldId) end)
		end
	elseif entry.kind == "hub" then
		local ok = ClientHubWarpService and ClientHubWarpService.Warp and pcall(ClientHubWarpService.Warp, entry.warpId)
		if not ok then
			local hw = net and net:FindFirstChild("HubWarp_Request")
			if hw and hw:IsA("RemoteFunction") then pcall(function() hw:InvokeServer(entry.warpId) end) end
		end
		if statusLabel then statusLabel.Text = "  Hub Warp -> " .. tostring(entry.warpId) end
	elseif entry.kind == "inst" and entry.instance and entry.instance.Parent then
		if entry.worldId and entry.worldId ~= "?" and LocalPlayer:GetAttribute("OverworldWorldId") ~= entry.worldId then
			local tr = net and net:FindFirstChild("Overworld_Travel")
			if tr and tr:IsA("RemoteFunction") then pcall(function() tr:InvokeServer(entry.worldId) end) task.wait(1.0) end
		end
		local pos = findInstancePosition(entry.instance)
		local _, _, hrp = getCharacterParts()
		if pos and hrp then cancelActiveTween() hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 4)) if statusLabel then statusLabel.Text = "  Teleported -> " .. entry.label end end
	end
end

-- Auto Buy Merchants
local function getMerchantItemChoices()
	local seen, out = {}, {}
	if not MerchantCatalog or not MerchantCatalog.getAll then return out end
	for mId, m in pairs(MerchantCatalog.getAll()) do
		for _, off in ipairs(m.offers or {}) do
			if off.itemId and not seen[off.itemId] then
				seen[off.itemId] = true
				local d = ItemDefs and ItemDefs.get and ItemDefs.get(off.itemId)
				table.insert(out, { label = string.format("%s (%s)", (d and d.displayName) or off.itemId, m.displayName or mId), value = off.itemId })
			end
		end
	end
	table.sort(out, function(a, b) return a.label < b.label end)
	return out
end

local function runAutoBuyMerchants(statusLabel, manual)
	if not MerchantCatalog or not MerchantCatalog.getAll then return 0 end
	local buyRemote = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("PurchaseMerchantOffer")
	local snap = getDataSnapshot()
	if not buyRemote or not snap then return 0 end
	local hasM, hasI = next(state.selectedMerchants) ~= nil, next(state.selectedMerchantItems) ~= nil
	if not hasM and not manual then return 0 end

	local bought, now = 0, workspace:GetServerTimeNow()
	local weekNum = (QuestsConfig and QuestsConfig.dailyWeekOf) and QuestsConfig.dailyWeekOf(now) or 0
	for mId, m in pairs(MerchantCatalog.getAll()) do
		if (not hasM or state.selectedMerchants[mId]) and MerchantCatalog.isOpen(m, now) then
			local bal = (snap.Items and snap.Items[m.currencyId]) or 0
			for idx, off in ipairs(m.offers or {}) do
				if (not hasI or state.selectedMerchantItems[off.itemId]) and MerchantCatalog.isOfferUnlocked(off, snap.ClearedBosses or {}) then
					local pack = (MerchantCatalog.getPackSize and MerchantCatalog.getPackSize(off)) or (off.packSize or 1)
					local wRec = snap.MerchantWeeklyBuys and MerchantCatalog.weeklyKey and snap.MerchantWeeklyBuys[MerchantCatalog.weeklyKey(mId, off.itemId)]
					local maxQty = (MerchantCatalog.weeklyLeft and MerchantCatalog.weeklyLeft(off, wRec, weekNum)) or 999
					local price = (MerchantCatalog.getTotalPrice and MerchantCatalog.getTotalPrice(off, pack)) or (off.price or 999999)
					if price > 0 and bal >= price and maxQty >= pack then
						local packs = math.min(math.floor(bal / price), math.floor(maxQty / pack))
						local qty = packs * pack
						if qty > 0 then
							local ok, res = pcall(function() return buyRemote:InvokeServer(mId, idx, qty) end)
							if ok and res == true then bought = bought + qty bal = bal - (packs * price) end
						end
					end
				end
			end
		end
	end
	if statusLabel and (bought > 0 or manual) then
		statusLabel.Text = bought > 0 and ("  Merchants: Bought " .. bought .. "x") or "  Merchants: Nothing affordable"
	end
	return bought
end

-- Auto Claim Rewards & Batch Code Redeemer
local function runAutoClaimRewards(statusLabel, manual)
	local net, snap = ReplicatedStorage:FindFirstChild("Network"), getDataSnapshot()
	if not net or not snap then return 0 end
	local claimed, src = 0, state.rewardSources
	local function inv(name, ...)
		local r = net:FindFirstChild(name)
		if r and r:IsA("RemoteFunction") then
			local args = { ... }
			local ok, res = pcall(function() return r:InvokeServer(table.unpack(args)) end)
			if ok and (res == true or (type(res) == "number" and res > 0)) then claimed = claimed + 1 return true end
		end
		return false
	end
	if src.daily_bonus and snap.DailyBonusClaimed == false then inv("ClaimDailyBonus") end
	if src.milestones then inv("ClaimAllMilestones") end
	if src.season_pass then
		inv("ClaimAllSeasonPass")
		if snap.SeasonPass and type(snap.SeasonPass.repeatables) == "table" then
			for rk in pairs(snap.SeasonPass.repeatables) do inv("ClaimSeasonRepeatable", rk) end
		end
	end
	if src.countdown_pack and snap.CountdownPack and next(snap.CountdownPack) ~= nil then
		local r = net:FindFirstChild("CountdownPack_Claim")
		if r and r:IsA("RemoteEvent") then pcall(function() r:FireServer() end) claimed = claimed + 1 end
	end
	if src.free_store and snap.FreeClaims then
		for key, can in pairs(snap.FreeClaims) do
			if can == true and not (snap.PurchasedPacks and snap.PurchasedPacks[key]) then inv("ClaimFreeProduct", key) end
		end
	end
	if src.discoveries then inv("ClaimAllDiscoveries") end
	if src.gifts and snap.Gifts then
		for gUid in pairs(snap.Gifts) do inv("ClaimGift", gUid) end
	end
	if statusLabel and (claimed > 0 or manual) then
		statusLabel.Text = claimed > 0 and ("  Rewards: Claimed " .. claimed .. "!") or "  Rewards: None ready"
	end
	return claimed
end

local function redeemCodesBatch(rawText, statusLabel, resultLbl)
	if not rawText or rawText == "" then if resultLbl then resultLbl.Text = "Enter codes first" end return end
	local r = ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("RedeemCode")
	if not r then if resultLbl then resultLbl.Text = "RedeemCode remote missing" end return end
	local codes, okC, failC = {}, 0, 0
	for tok in rawText:gmatch("[^%s,;]+") do table.insert(codes, tok) end
	for _, code in ipairs(codes) do
		local ok, res = pcall(function() return r:InvokeServer(code) end)
		if ok and (res == true or res == "ok" or res == "success" or res == "redeemed") then okC = okC + 1 else failC = failC + 1 end
		task.wait(0.25)
	end
	local msg = string.format("Redeemed %d / Failed %d (Total %d)", okC, failC, #codes)
	if resultLbl then resultLbl.Text = msg end
	if statusLabel then statusLabel.Text = "  Codes: " .. msg end
end

