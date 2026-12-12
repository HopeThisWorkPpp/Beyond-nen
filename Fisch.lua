local CHANGELOG = {
	{"2026-12-12", "Mobile: walking or jumping with the touch controls now takes over from auto fish, and the cast tap no longer lands on the left (thumbstick) side of the screen."},
	{"2026-12-12", "Rebuilt the hub on the Zentynal UI."},
	{"2026-12-09", "Extras: automatic reconnect after connection loss or timeout, with saved settings and five delayed retries."}, -- newest first; add a line for every change, it shows in the hub's changelog
	{"2026-12-08", "Reloading after a teleport now always picks up the newest version (it could reuse an older cached copy)."},
	{"2026-12-04", "Added this changelog."},
}
local function set3d(on) -- 3D off: Roblox shows white behind the menu, so lay a black screen under it
	local RunS3 = game:GetService("RunService") pcall(RunS3.Set3dRenderingEnabled, RunS3, on)
	local G = getgenv and getgenv() or _G
	if on then if G.StizzyyyBlack then pcall(G.StizzyyyBlack.Destroy, G.StizzyyyBlack) G.StizzyyyBlack = nil end return end
	if G.StizzyyyBlack and G.StizzyyyBlack.Parent then return end
	pcall(function()
		local ok, root = pcall(function() return gethui and gethui() end)
		local sg = Instance.new("ScreenGui") sg.Name = "StizzyyyBlack" sg.IgnoreGuiInset = true sg.ResetOnSpawn = false sg.DisplayOrder = -1
		local f = Instance.new("Frame") f.Size = UDim2.fromScale(1, 1) f.BackgroundColor3 = Color3.new(0, 0, 0) f.BorderSizePixel = 0 f.Parent = sg
		sg.Parent = ok and root or game:GetService("CoreGui") G.StizzyyyBlack = sg
	end)
end
local require = (function(load) -- game modules load on their own thread: a require a lighter executor refuses would take this thread's permissions with it
	return function(m) local done, ok, r = false task.spawn(function() ok, r = pcall(load, m) done = true end) while not done do task.wait() end if not ok then error(r, 2) end return r end
end)(require)
--[[ Fisch Hub · PC + mobile · Zentynal UI
     RightShift = show/hide menu · F6 = pause everything · Q = stop auto fish
     Auto fish (perfect cast, shake, legit perfect reel), auto sell with keep rules, auto favourite, auto bait,
     daily rewards, challenges, codes, crab cages, chests, meteors, island / NPC / saved-spot teleports,
     event alerts, ESP, walk on water. Moving yourself takes over. ]]

if game.GameId ~= 5750914919 then return end -- Fisch only
if not game:IsLoaded() then game.Loaded:Wait() end
local G = getgenv()
if G.HFISCH and G.HFISCH.Unload then pcall(G.HFISCH.Unload) end
local H = {conns = {}, insts = {}, alive = true, why = "starting"}
G.HFISCH = H
print("[Fisch Hub] by Stizzyyy · always free & keyless · rscripts.net/@Stizzyyy | Release stz-412938850723adb2 | Author stz-auth-v1")
function H.Unload() H.alive = false for _, c in ipairs(H.conns) do pcall(c.Disconnect, c) end for _, i in ipairs(H.insts) do pcall(i.Destroy, i) end end -- replaced once fully loaded

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Http = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local RunS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
while not Players.LocalPlayer do task.wait() end
local LP = Players.LocalPlayer
local okHui, HUI = pcall(function() return gethui and gethui() end)
if not (okHui and HUI) then HUI = game:GetService("CoreGui") end

local function conn(sig, f) local c = sig:Connect(function(...) pcall(f, ...) end) H.conns[#H.conns + 1] = c return c end
local function inst(cls, p, parent) local i = Instance.new(cls) for k, v in pairs(p or {}) do i[k] = v end if parent then i.Parent = parent end return i end
local function loop(dt, f) task.spawn(function() while H.alive do if not H.paused then pcall(f) end task.wait(type(dt) == "function" and dt() or dt) end end) end

----------------------------------------------------------------- settings (auto-saved)
local S = {ReloadTP = true, 
	-- fishing
	AutoFish = false, AutoEquip = true, CastPower = 95, AutoShake = true, ShakeDelay = 0.3, AutoReel = true,
	Recast = 60, FaceWater = true, Freeze = false, LockSpot = false, Spots = {}, QStop = true,
	-- selling + keeping
	AutoSell = false, SellMode = "Timer", SellEvery = 120, SellCatches = 20,
	KeepRarity = "Legendary", KeepSpecial = true, KeepMutated = true, KeepShiny = true, KeepWeight = 0,
	AutoFav = false, AutoBait = false, BaitMode = "Luck", AutoCrates = false,
	-- rewards + world
	AutoDaily = true, AutoChallenges = true, TriedCodes = {}, AutoCages = false, AutoChests = false, AutoMeteor = false,
	EventAlerts = true, CatchAlert = "Legendary",
	-- travel
	Tween = false, TweenSpeed = 120, Saved = {}, SpotSel = "", Island = "Moosewood", Npc = "", NpcPos = {},
	-- vision
	EventESP = true, RoamESP = false, MeteorESP = true, ChestESP = true, NpcESP = false, PlayerESP = false, BoatESP = false,
	FullBright = false, NoFog = false, NoBlur = false, TimeOn = false, Clock = 14,
	-- player
	TakeOver = true, TakeOverSecs = 5, SpeedOn = false, WalkSpeed = 24, InfJump = false, Noclip = false, WaterWalk = false,
	-- extras
	AntiAFK = true, Notify = true, No3D = false,
}
local CFG = "FischHub.json"
pcall(function() local t = Http:JSONDecode(readfile(CFG)) for k, v in pairs(t) do if S[k] ~= nil and type(v) == type(S[k]) then S[k] = v end end end)
H.S = S
local function writeCfg() pcall(function() writefile(CFG, Http:JSONEncode(S)) end) end
local saveQueued = false
local function save() -- debounced: sliders and toggles call this a lot
	if saveQueued then return end
	saveQueued = true
	task.delay(0.4, function() saveQueued = false writeCfg() end)
end

----------------------------------------------------------------- Zentynal UI
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local Hub = G.ZentynalHub
if type(Hub) ~= "table" or type(Hub.Create) ~= "function" then
	local okG, src = pcall(game.HttpGet, game, HUB_URL .. "?t=" .. os.time())
	if not okG then error("[Zentynal] Could not download the hub: " .. tostring(src)) end
	local fn, err = loadstring(src, "@ZentynalHub")
	if not fn then error("[Zentynal] Hub failed to compile: " .. tostring(err)) end
	Hub = fn()
end

local CLOG = {}
for _, e in ipairs(CHANGELOG) do CLOG[#CLOG + 1] = e[1] .. "  " .. e[2] end

local Window, ZLib = Hub.Create({Game = "Fisch", Supported = true, ToggleKey = Enum.KeyCode.RightShift, Changelog = CLOG})
H.UI = ZLib
Window:AddGroup("Fisch")

----------------------------------------------------------------- notifications (Zentynal toasts)
local NGOLD, NGREEN, NRED = Color3.fromRGB(255, 205, 90), Color3.fromRGB(110, 220, 140), Color3.fromRGB(255, 90, 90)
local function notify(title, text, col)
	if not S.Notify then return end
	local kind = col == NGREEN and "success" or col == NRED and "error" or col == NGOLD and "warn" or "info"
	pcall(Window.Notify, Window, {Title = tostring(title), Content = tostring(text), Duration = 5, Type = kind})
end

local function HubBody() -- own 200-local budget, apart from the menu library
----------------------------------------------------------------- game data
local function req(m) -- own thread: a refused require drops that thread's permissions, so keep it away from the hub's thread
	local r, fin, t0 = nil, false, os.clock()
	task.spawn(function() local ok, x = pcall(require, m) r = ok and x or nil fin = true end)
	while not fin and os.clock() - t0 < 5 do task.wait() end
	return r
end
local EV = RS:WaitForChild("events")
local LC = RS:WaitForChild("client"):WaitForChild("legacyControllers")
local LIB = RS:WaitForChild("shared"):WaitForChild("modules"):WaitForChild("library")
local FishLib = req(LIB:WaitForChild("fish")) or {}
local BaitLib = req(LIB:WaitForChild("bait")) or {}
local DC = req(LC:WaitForChild("DataController"))
local RC = req(LC:WaitForChild("ReelController"))
local VIM = game:GetService("VirtualInputManager")
local GOLD, GREEN, RED, BLUE = Color3.fromRGB(255, 205, 90), Color3.fromRGB(110, 220, 140), Color3.fromRGB(255, 90, 90), Color3.fromRGB(110, 170, 255)
local LADDER = {"Trash", "Common", "Uncommon", "Unusual", "Rare", "Legendary", "Mythical", "Exotic", "Secret"}
local SPECIAL = {Limited = 1, ["Limited+"] = 1, Special = 1, Extinct = 1, Apex = 1, Relic = 1, Fragment = 1, Gemstone = 1, Seed = 1, ["Divine Secret"] = 1, Secret = 1}

-- the game's own network remotes (favourite, bait, rewards…) sit in its Net package as "RE/<name>" / "RF/<name>"
local NetF = RS:WaitForChild("packages"):WaitForChild("Net")
local function remote(name) return NetF:FindFirstChild("RE/" .. name) or NetF:FindFirstChild("RF/" .. name) end
local function fireR(name, ...) local r = remote(name) if r then return pcall(r.FireServer, r, ...) end end
local function invokeR(name, ...) local r = remote(name) if r then return pcall(r.InvokeServer, r, ...) end end
-- inventory + player data (stronger executors share the game's data; lighter ones get nil and the menu says so)
local function inventory() local ok, t = pcall(function() return DC.InventoryReplicator:Index({"Inventory"}) end) return ok and type(t) == "table" and t or nil end
local function pdata(path) local ok, t = pcall(function() return DC.PlayerDataReplicator:Index(path) end) return ok and t or nil end

local function short(n)
	n = tonumber(n) or 0
	for _, s in ipairs({{1e12, "T"}, {1e9, "B"}, {1e6, "M"}, {1e3, "K"}}) do if math.abs(n) >= s[1] then return string.format("%.1f%s", n / s[1], s[2]) end end
	return tostring(math.floor(n))
end
local function cash() local ls = LP:FindFirstChild("leaderstats") local c = ls and ls:FindFirstChild("C$") return c and c.Value or 0 end
local function myChar() return LP.Character end
local function myHum() local c = myChar() return c and c:FindFirstChildOfClass("Humanoid") end
local function myRoot() local c = myChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function rarityOf(name) local f = FishLib[name] return type(f) == "table" and f.Rarity or nil end
local function rank(r) return table.find(LADDER, r) or (SPECIAL[r] and 10) or 0 end

local function wpos(p)
	local a = p.Parent
	return a:IsA("Attachment") and a.WorldPosition or a:IsA("BasePart") and a.Position or (a:IsA("Model") and a:GetPivot().Position) or nil
end
local function prompts(root)
	local t = {}
	for _, p in ipairs(root and root:GetDescendants() or {}) do if p:IsA("ProximityPrompt") and p.Enabled then t[#t + 1] = p end end
	return t
end
local function fire(p)
	if not (p and p.Parent) then return end
	if fireproximityprompt then pcall(fireproximityprompt, p) return end
	pcall(function() p:InputHoldBegin() task.wait(p.HoldDuration + 0.05) p:InputHoldEnd() end)
end
local function streamAt(pos) if pos then pcall(LP.RequestStreamAroundAsync, LP, pos, 5) end end

-- water: rays down that skip the fishing-zone volumes
local rp = RaycastParams.new()
rp.FilterType, rp.IgnoreWater, rp.RespectCanCollide = Enum.RaycastFilterType.Exclude, false, true -- ignore trigger pads (e.g. the Atlantis teleporter)
local function ray(p, depth) rp.FilterDescendantsInstances = {myChar(), workspace:FindFirstChild("zones"), H.platform} return workspace:Raycast(p + Vector3.new(0, 60, 0), Vector3.new(0, -(depth or 200), 0), rp) end
local function isWater(p) local r = ray(p) return r and r.Material == Enum.Material.Water, r end

----------------------------------------------------------------- moving
H.manualUntil, H.synth = 0, 0
local MOVE = {[Enum.KeyCode.W] = true, [Enum.KeyCode.A] = true, [Enum.KeyCode.S] = true, [Enum.KeyCode.D] = true, [Enum.KeyCode.Up] = true, [Enum.KeyCode.Down] = true, [Enum.KeyCode.Left] = true, [Enum.KeyCode.Right] = true, [Enum.KeyCode.Space] = true}
conn(UIS.InputBegan, function(i, gp)
	if gp or not S.TakeOver or os.clock() < H.synth then return end -- our own key presses don't count
	if MOVE[i.KeyCode] or i.KeyCode == Enum.KeyCode.Thumbstick1 then H.manualUntil = os.clock() + S.TakeOverSecs end
end)
-- touch controls never send W/A/S/D: read the character's own move direction and jump requests instead
conn(RunS.Heartbeat, function()
	if not S.TakeOver or H.walking or H.tweening or os.clock() < H.synth then return end
	local h = myHum()
	if h and h.MoveDirection.Magnitude > 0.1 then H.manualUntil = os.clock() + S.TakeOverSecs end
end)
conn(UIS.JumpRequest, function()
	if S.TakeOver and os.clock() >= H.synth then H.manualUntil = os.clock() + S.TakeOverSecs end
end)
local function manual() return S.TakeOver and os.clock() < H.manualUntil end
local function idle() return H.paused or manual() or not H.alive end

-- finds solid ground at / near a spot (streams it in first), so a teleport never drops you in the void
local function ground(pos)
	streamAt(pos)
	for r = 0, 60, 12 do
		for a = 0, r > 0 and 330 or 0, 30 do
			local p = pos + Vector3.new(math.cos(math.rad(a)) * r, 0, math.sin(math.rad(a)) * r)
			local hit = ray(p, 200) or ray(p, 1200) -- island markers float high above the land
			if hit and hit.Material ~= Enum.Material.Water then return hit.Position end
		end
	end
end
local function goTo(pos, raw)
	local c, r = myChar(), myRoot()
	if not (c and r and pos) then return false end
	local at = raw and pos or ground(pos)
	if not at then notify("Teleport", "Couldn't find solid ground there yet. Try again in a moment.", RED) return false end
	at += Vector3.new(0, 3.5, 0)
	local h = myHum()
	if h and h.SeatPart then h.Sit = false task.wait(0.2) end
	if S.Tween then
		local d = (r.Position - at).Magnitude
		H.tweening = true
		local t = TS:Create(r, TweenInfo.new(d / math.max(S.TweenSpeed, 20), Enum.EasingStyle.Linear), {CFrame = CFrame.new(at) * (r.CFrame - r.Position)})
		t:Play() t.Completed:Wait()
		H.tweening = false
	else
		c:PivotTo(CFrame.new(at) * (r.CFrame - r.Position))
	end
	return true
end

----------------------------------------------------------------- fishing
local function rodTool() local c = myChar() for _, t in ipairs(c and c:GetChildren() or {}) do if t:IsA("Tool") and t:FindFirstChild("rodClient") then return t end end end
local function bagRod() for _, t in ipairs(LP.Backpack:GetChildren()) do if t:IsA("Tool") and t:FindFirstChild("rodClient") then return t end end end
local function rodState() local r = rodTool() local v = r and r:FindFirstChild("values") and r.values:FindFirstChild("state") return v and v.Value or 0 end
-- 3 equipped · 4 casting · 5 waiting · 6 luring · 7 / 8 reeling · 9 caught
local function resetRod(rod) local h = myHum() if h and rod then h:UnequipTools() task.wait(0.4) h:EquipTool(rod) task.wait(0.8) end end
-- the bobber flies in an arc: roofs, masts and walls in the way make it drop short
local function clearArc(from, d)
	rp.FilterDescendantsInstances = {myChar(), workspace:FindFirstChild("zones"), H.platform}
	local a, b, c = from + Vector3.new(0, 2, 0), from + d * 11 + Vector3.new(0, 12, 0), from + d * 22 + Vector3.new(0, 4, 0)
	local h1, h2 = workspace:Raycast(a, b - a, rp), workspace:Raycast(b, c - b, rp)
	return not (h1 and h1.Material ~= Enum.Material.Water) and not (h2 and h2.Material ~= Enum.Material.Water)
end
local function castDir()
	local r = myRoot()
	if not r then return end
	local best, bd
	for a = 0, 350, 10 do
		local d = Vector3.new(math.cos(math.rad(a)), 0, math.sin(math.rad(a)))
		local bad = false
		for _, m in ipairs(H.misses or {}) do if os.clock() - m[2] < 90 and d:Dot(m[1]) > 0.94 then bad = true end end
		-- casts land anywhere from ~10 to ~28 studs out, so all of that has to be open water
		if not bad and isWater(r.Position + d * 10) and isWater(r.Position + d * 16) and isWater(r.Position + d * 22) and isWater(r.Position + d * 28) and clearArc(r.Position, d) then
			local dot = d:Dot(r.CFrame.LookVector)
			if not bd or dot > bd then best, bd = d, dot end
		end
	end
	return best
end
-- no water in casting range: walk (for real) toward the nearest shore within 100 studs
local function walkToWater()
	local r, h = myRoot(), myHum()
	if not (r and h) then return false end
	local best
	for a = 0, 345, 15 do
		local d = Vector3.new(math.cos(math.rad(a)), 0, math.sin(math.rad(a)))
		for dist = 10, 100, 5 do if isWater(r.Position + d * dist) then if not best or dist < best[2] then best = {d, dist} end break end end
	end
	if not best then return false end
	H.walking = true -- our own walking must not count as you taking over
	h:MoveTo(r.Position + best[1] * math.max(best[2] - 6, 2))
	local t0 = os.clock()
	repeat task.wait(0.2) until (h.MoveDirection.Magnitude < 0.05 and os.clock() - t0 > 0.6) or os.clock() - t0 > 8
	H.walking = false
	return true
end
-- a spot on screen that no menu covers, for the mouse hold
local function freeSpot()
	local vp = workspace.CurrentCamera.ViewportSize
	local rect
	pcall(function()
		local b = Window.Main
		local on = true
		if Window.Screen and Window.Screen:IsA("ScreenGui") then on = Window.Screen.Enabled end
		if typeof(b) == "Instance" and b:IsA("GuiObject") and b.Visible and on then rect = {b.AbsolutePosition, b.AbsoluteSize} end
	end)
	local touch = UIS.TouchEnabled and not UIS.KeyboardEnabled
	-- on phones the left half is the move thumbstick: never press there, or it eats your walking
	local spots = touch and {{0.72, 0.4}, {0.82, 0.3}, {0.62, 0.3}} or (rect and {{0.5, 0.62}, {0.3, 0.55}, {0.7, 0.55}, {0.5, 0.35}} or {{0.08, 0.45}, {0.92, 0.45}, {0.5, 0.62}})
	for _, f in ipairs(spots) do
		local x, y = vp.X * f[1], vp.Y * f[2]
		if not (rect and x >= rect[1].X - 10 and x <= rect[1].X + rect[2].X + 10 and y >= rect[1].Y - 10 and y <= rect[1].Y + rect[2].Y + 70) then return x, y end
	end
	return touch and vp.X * 0.72 or vp.X * 0.5, vp.Y * 0.9
end
-- real mouse hold, let go when the game's own power bar reaches your power
local function holdCast()
	local r = myRoot()
	if not r then return end
	local x, y = freeSpot()
	H.synth = os.clock() + 5
	VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
	local t0, bar = os.clock(), nil
	repeat
		task.wait()
		local g = r:FindFirstChild("power")
		bar = g and g:FindFirstChild("powerbar") and g.powerbar:FindFirstChild("bar")
	until (bar and bar.Size.Y.Scale * 100 >= S.CastPower) or os.clock() - t0 > 3.5 or manual()
	VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
	H.synth = os.clock() + 0.3
end
local function spotKey() return tostring(game.PlaceId) end
loop(0.2, function()
	if not S.AutoFish or H.busy then return end
	if manual() then H.why = "you're moving · auto fish waits" return end
	local c, r, h = myChar(), myRoot(), myHum()
	if not (c and r and h) or h.Health <= 0 then return end
	local sp = S.Spots[spotKey()]
	if S.LockSpot and sp and (r.Position - Vector3.new(sp[1], sp[2], sp[3])).Magnitude > 4 then
		H.why = "back to your farm spot"
		streamAt(Vector3.new(sp[1], sp[2], sp[3]))
		c:PivotTo(CFrame.new(sp[1], sp[2], sp[3]) * CFrame.Angles(0, sp[4] or 0, 0)) task.wait(0.3)
	end
	local rod = rodTool()
	if not rod then
		local b = S.AutoEquip and bagRod()
		if b then H.why = "equipping your rod" h:EquipTool(b) task.wait(1) else H.why = "equip a rod (or turn on auto equip)" end
		return
	end
	local st = rodState()
	if st == 3 then
		if S.FaceWater and not (S.LockSpot and sp) then
			local d = castDir()
			if not d then
				H.why = "walking to the water"
				if not (r.Anchored or not walkToWater()) then d = castDir() end
				if not d then H.why = "no water nearby · go to a shore or dock" return end
			end
			r.CFrame = CFrame.lookAt(r.Position, r.Position + d) task.wait(0.15)
		end
		H.why = "casting"
		if H.lastCaught then H.missRow = 0 H.lastCaught = nil end
		holdCast()
		H.castAt = os.clock()
		task.wait(0.8)
	elseif st == 4 or st == 5 or st == 6 then
		H.why = st == 6 and "a fish is biting" or "waiting for a bite"
		local b = rod:FindFirstChild("bobber")
		H.castAt = H.castAt or os.clock() -- a cast that was already out when the hub loaded
		local waited = os.clock() - H.castAt
		if st == 5 and b and waited > 4 and not isWater(b.Position) and b.Position.Y > 128 then
			-- landed on a dock or the beach: skip that direction for a while (and walk closer after a few misses)
			local off = b.Position - r.Position
			H.misses = H.misses or {}
			table.insert(H.misses, {Vector3.new(off.X, 0, off.Z).Unit, os.clock()})
			H.missRow = (H.missRow or 0) + 1
			H.why = "missed the water, casting again" resetRod(rod)
			if H.missRow >= 3 and not r.Anchored then H.missRow = 0 walkToWater() end
		elseif st == 5 and S.Recast > 0 and waited > S.Recast then
			H.why = "no bite for a while, casting again" resetRod(rod)
		end
	elseif st == 7 or st == 8 then H.why = "reeling"
	end
end)
-- keep still while you fish
loop(0.3, function()
	local r = myRoot()
	if not r then return end
	local want = S.Freeze and S.AutoFish and not manual() and not H.tweening
	if r.Anchored ~= want and (want or H.anchored) then r.Anchored = want H.anchored = want end
end)

-- shake: the game's own Enter-to-shake key
loop(function() return math.max(S.ShakeDelay, 0.26) end, function()
	if not S.AutoShake then return end
	local su = LP.PlayerGui:FindFirstChild("shakeui")
	if su and su.Enabled and not UIS:GetFocusedTextBox() then
		H.synth = os.clock() + 0.3
		VIM:SendKeyEvent(true, Enum.KeyCode.Return, false, game) task.wait(0.03) VIM:SendKeyEvent(false, Enum.KeyCode.Return, false, game)
	end
end)

-- reel: plays the real minigame, keeping your bar on the fish (the game logs the bar physics, so no shortcuts)
do
	local held, lf, lb, lt = false, nil, nil, 0
	local function key(down) held = down H.synth = os.clock() + 0.3 VIM:SendKeyEvent(down, Enum.KeyCode.Space, false, game) end
	conn(RunS.Heartbeat, function()
		if not S.AutoReel or H.paused then if held then key(false) end return end
		local r = RC and RC.ActiveReel
		if r and r.active and r.core and r.core.rod then
			local rm = r.core.rod
			local fv = r.core.fish and tonumber(r.core.fish.CurrentVelocity) or 0
			local want = (r.fishPosition + fv * 0.15) - (r.barPosition + (tonumber(rm.CurrentVelocity) or 0) * 0.3) > 0 and 1 or -1
			if want ~= rm.CurrentInputDirection then if want == 1 then rm:InputBegan() else rm:InputEnded() end end
			H.reelMode = "direct"
			return
		end
		if H.reelMode == "direct" then if held then key(false) end return end -- the reel screen lingers a moment after a catch
		-- lighter executors: read the bar off the screen and hold / let go of Space
		local g = LP.PlayerGui:FindFirstChild("reel")
		local bar = g and g.Enabled and g:FindFirstChild("bar")
		local pb, fish = bar and bar:FindFirstChild("playerbar"), bar and bar:FindFirstChild("fish")
		if not (pb and fish) then if held then key(false) end lf = nil return end
		local now = os.clock()
		local fp, bp = fish.Position.X.Scale, pb.Position.X.Scale
		local dt = math.max(now - lt, 1 / 240)
		local fv, bv = lf and (fp - lf) / dt or 0, lb and (bp - lb) / dt or 0
		lf, lb, lt = fp, bp, now
		local want = (fp + fv * 0.15) - (bp + bv * 0.3) > 0
		if want ~= held then key(want) end
		H.reelMode = "screen"
	end)
end

----------------------------------------------------------------- catches + session
local stats = {n = 0, perfect = 0, best = nil, last = nil, t0 = os.clock(), c0 = cash()}
H.sinceSell = 0
conn(EV:WaitForChild("anno_catch").OnClientEvent, function(d)
	if type(d) ~= "table" or d.CaughtBy ~= LP.UserId then return end
	local r = rarityOf(d.Name) or "?"
	stats.n += 1 H.sinceSell += 1 H.lastCaught = true
	stats.last = string.format("%s · %s kg · %s", tostring(d.Name), tostring(d.Weight or "?"), r)
	if not stats.best or rank(r) > stats.best[2] then stats.best = {stats.last, rank(r)} end
	local need = table.find(LADDER, S.CatchAlert)
	if need and (rank(r) >= need) then notify("Catch", stats.last, GOLD) end
end)

----------------------------------------------------------------- keeping, favourites, selling
local function keep(item)
	local f = type(item) == "table" and FishLib[item.name]
	if type(f) ~= "table" or not f.Rarity then return false end -- bait, crates, rods: not fish
	local sub = item.sub or {}
	if S.KeepSpecial and SPECIAL[f.Rarity] then return true end
	local k, i = table.find(LADDER, S.KeepRarity), table.find(LADDER, f.Rarity)
	if k and i and i >= k then return true end
	local m = sub.Mutation or sub.mutation
	if S.KeepMutated and m and tostring(m) ~= "" and tostring(m) ~= "None" then return true end
	if S.KeepShiny and (sub.Shiny or sub.Sparkling) then return true end
	return S.KeepWeight > 0 and (tonumber(sub.Weight) or 0) >= S.KeepWeight
end
-- the game never sells favourites, so keeping = favouriting
local function protect()
	local inv = inventory()
	if not inv then return false end
	local n = 0
	for id, item in pairs(inv) do
		if keep(item) and not (item.sub and item.sub.Favourited) then fireR("Backpack/Favourite", id, true) n += 1 task.wait(0.15) end
	end
	return true, n
end
local function sellNow(quiet)
	local okInv = protect()
	local before = cash()
	H.why = "selling"
	local ok, res = pcall(EV.SellAll.InvokeServer, EV.SellAll)
	task.wait(1)
	H.lastSell, H.sinceSell = os.clock(), 0
	local got = cash() - before
	H.sellMsg = got > 0 and ("+" .. short(got) .. " C$") or "nothing to sell"
	if not quiet or got > 0 then notify("Sell", (got > 0 and ("Sold for " .. short(got) .. " C$") or "Nothing to sell right now") .. (okInv and "" or " · only favourites were kept (keep rules need a stronger executor)"), got > 0 and GREEN or nil) end
	return ok and res
end
H.lastSell = os.clock()
loop(2, function()
	if not S.AutoSell then return end
	local due = S.SellMode == "Timer" and os.clock() - H.lastSell >= S.SellEvery or S.SellMode == "Catches" and H.sinceSell >= S.SellCatches
	local st = rodState()
	if due and st ~= 7 and st ~= 8 then sellNow(true) end
end)
loop(10, function() if S.AutoFav then protect() end end)
-- bait: the game keeps your bait as "bait_<name>" counts in your stats folder (readable on every executor)
local function baitFolder()
	local ps = workspace:FindFirstChild("PlayerStats")
	local me = ps and ps:FindFirstChild(LP.Name)
	local t = me and me:FindFirstChild("T")
	local inner = t and t:FindFirstChild(LP.Name)
	local st = inner and inner:FindFirstChild("Stats")
	return st and st:FindFirstChild("bait")
end
loop(10, function()
	if not S.AutoBait then return end
	local f = baitFolder()
	if not f then return end
	local best, bv
	for _, c in ipairs(f:GetChildren()) do
		local name = c.Name:match("^bait_(.+)$")
		local b = name and BaitLib[name]
		if type(b) == "table" and (tonumber(c.Value) or 0) > 0 then
			local v = tonumber(b[S.BaitMode]) or 0
			if not bv or v > bv then best, bv = name, v end
		end
	end
	if best and f.Value ~= best then fireR("Bait/Equip", best) notify("Bait", "Using " .. best, GREEN) end
end)
-- crates: equip, open, press the game's own [Yes]
local function clickGui(b)
	local p = b.AbsolutePosition + b.AbsoluteSize / 2 + game:GetService("GuiService"):GetGuiInset()
	H.synth = os.clock() + 0.5
	VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0) task.wait(0.05) VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
end
local function press(b) -- fire the button's own handler (VIM clicks don't always land), VIM click as fallback
	local ok, n = pcall(function() local c = getconnections(b.Activated) for _, x in ipairs(c) do x:Fire() end return #c end)
	if not (ok and n > 0) then clickGui(b) end
end
local function crateItems()
	local inv, t = inventory(), {}
	for id, item in pairs(inv or {}) do
		local n = type(item) == "table" and tostring(item.name) or ""
		if n:find("Crate$") and not n:find("Skin") and ((item.sub and item.sub.Stack) or 0) > 0 then t[#t + 1] = {id, n, item.sub.Stack} end
	end
	return t, inv ~= nil
end
local function openCrates()
	local list, ok = crateItems()
	if not ok then notify("Crates", "Opening crates needs a stronger executor", RED) return end
	local h = myHum()
	if #list == 0 or not h then return end
	H.busy = true
	for _, c in ipairs(list) do
		for _ = 1, c[3] do
			if not (S.AutoCrates or H.openNow) or not H.alive then break end
			H.why = "opening " .. c[2]
			local tool = myChar():FindFirstChildOfClass("Tool")
			if not (tool and tool.Name == c[2]) then h:UnequipTools() task.wait(0.3) fireR("Backpack/Equip", c[1]) task.wait(0.8) end
			local x, y = freeSpot()
			H.synth = os.clock() + 0.5
			VIM:SendMouseButtonEvent(x, y, 0, true, game, 0) task.wait(0.06) VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
			local yes
			for _ = 1, 15 do
				task.wait(0.2)
				for _, pr in ipairs(LP.PlayerGui:FindFirstChild("over") and LP.PlayerGui.over:GetChildren() or {}) do
					local q = pr.Name == "prompt" and pr:FindFirstChild("question", true)
					if q and q.Text:find(c[2], 1, true) then yes = pr:FindFirstChild("confirm", true) end
				end
				if yes then break end
			end
			if not yes then break end
			press(yes) task.wait(2)
		end
	end
	h:UnequipTools()
	task.wait(0.5)
	for _, pr in ipairs(LP.PlayerGui:FindFirstChild("over") and LP.PlayerGui.over:GetChildren() or {}) do -- close leftover crate prompts
		local q, no = pr.Name == "prompt" and pr:FindFirstChild("question", true), pr:FindFirstChild("deny", true)
		if q and no and pr.Visible and q.Text:find("Crate", 1, true) then
			press(no) task.wait(0.3)
		end
	end
	H.busy, H.openNow, H.why = false, false, "idle"
end
task.spawn(function() -- Auto open crates also confirms crate prompts you open yourself
	local over = LP.PlayerGui:WaitForChild("over", 30)
	if over then conn(over.ChildAdded, function(pr)
		task.wait(0.4)
		local q, yes = pr.Name == "prompt" and pr:FindFirstChild("question", true), pr:FindFirstChild("confirm", true)
		if S.AutoCrates and not H.busy and q and yes and q.Text:find("Crate", 1, true) then press(yes) end
	end) end
end)
loop(20, function()
	if not S.AutoCrates or manual() then return end
	local st = rodState()
	if st == 4 or st == 5 or st == 6 or st == 7 or st == 8 then return end -- never in the middle of a catch
	if #crateItems() > 0 then openCrates() end
end)

----------------------------------------------------------------- rewards + world pickups
loop(5, function() -- claim only when the game is showing the daily reward window (same call as its Claim button)
	local g = S.AutoDaily and LP.PlayerGui:FindFirstChild("DailyRewards")
	if g and g.Enabled then g.Enabled = false fireR("DailyReward/Claim") notify("Daily reward", "Claimed", GOLD) end
end)
loop(120, function()
	if not S.AutoChallenges then return end
	for _, k in ipairs({"Daily", "Weekly"}) do
		local ok, a = invokeR("Challenges/Claim", k)
		if ok and a then notify("Challenge", k .. " challenge reward claimed", GOLD) end
	end
end)
-- trips: go, use the prompt, come back to where you were fishing
local function trip(p, label)
	local r = myRoot()
	local pos = p and wpos(p)
	if not (r and pos) then return end
	local back = r.CFrame
	H.why = label
	if goTo(pos, true) then task.wait(0.4) fire(p) task.wait(0.8) end
	myChar():PivotTo(back)
end
loop(5, function()
	if idle() or rodState() == 8 or rodState() == 7 then return end
	local a = workspace:FindFirstChild("active")
	if S.AutoCages and a and a:FindFirstChild("crabcages") then
		for _, p in ipairs(prompts(a.crabcages)) do
			local t = (p.ActionText .. p.ObjectText):lower()
			if t:find("collect") or t:find("claim") then trip(p, "collecting a crab cage") end
		end
	end
	if S.AutoChests and workspace.world:FindFirstChild("ActiveChestsFolder") then
		for _, p in ipairs(prompts(workspace.world.ActiveChestsFolder)) do trip(p, "opening a treasure chest") end
	end
	if S.AutoMeteor and a and a:FindFirstChild("meteorItems") then
		for _, p in ipairs(prompts(a.meteorItems)) do trip(p, "picking up a meteor") end
	end
end)

----------------------------------------------------------------- places
-- islands: the game's own ocean markers, plus spots checked against the map
local ISLANDS = {
	{"Moosewood", 383, 134, 250}, {"Roslit Bay", -1472, 132, 707}, {"Sunstone Island", -933, 131, -1119}, {"Snowcap Island", 2648, 140, 2522},
	{"Terrapin Island", -143, 141, 1909}, {"Mushgrove Swamp", 2501, 131, -721}, {"Forsaken Shores", -2425, 133, 1555}, {"Ancient Isle", 6061, 195, 276},
	{"Statue Of Sovereignty", 22, 159, -1039}, {"Vertigo", -112, -515, 1040}, {"Desolate Deep", -1659, -214, -2847}, {"Grand Reef", -3550, 141, 539},
	{"Lost Jungle", -2690, 149, -2051}, {"Castaway Cliffs", 690, 135, -1693},
}
local function islandList()
	local names, pos = {}, {}
	for _, i in ipairs(ISLANDS) do names[#names + 1] = i[1] pos[i[1]] = Vector3.new(i[2], i[3], i[4]) end
	local poi = workspace:FindFirstChild("active") and workspace.active:FindFirstChild("OceanPOI's")
	for _, p in ipairs(poi and poi:GetChildren() or {}) do
		local ok, v = pcall(function() return p:IsA("Model") and p:GetPivot().Position or p.Position end)
		if ok and v and not pos[p.Name] then names[#names + 1] = p.Name pos[p.Name] = v end
	end
	return names, pos
end
local ISL, ISLPOS = islandList()
if not table.find(ISL, S.Island) then S.Island = ISL[1] end
-- NPCs: remembered once they've loaded near you, so you can go back any time
S.NpcPos = type(S.NpcPos) == "table" and S.NpcPos or {}
local function scanNpcs()
	local npcs = workspace.world:FindFirstChild("npcs")
	for _, m in ipairs(npcs and npcs:GetDescendants() or {}) do
		if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and m.Name ~= "" then
			local p = m:GetPivot().Position
			S.NpcPos[m.Name] = {math.floor(p.X), math.floor(p.Y), math.floor(p.Z)}
		end
	end
end
local function npcNames() local t = {} for k in pairs(S.NpcPos) do t[#t + 1] = k end table.sort(t) return #t > 0 and t or {"(none yet)"} end
pcall(scanNpcs)
loop(20, function() scanNpcs() end)

----------------------------------------------------------------- alerts
do
	local W = RS:FindFirstChild("world")
	local function watch(name, fmt, col, skip)
		local v = W and W:FindFirstChild(name)
		if not v then return end
		conn(v.Changed, function(x)
			if not S.EventAlerts or (skip and skip(x)) then return end
			notify(fmt[1], string.format(fmt[2], tostring(x)), col)
		end)
	end
	watch("event", {"Server event", "%s"}, GOLD, function(x) return x == "" or x == "None" end)
	watch("admin_event", {"Admin event", "%s is happening!"}, RED, function(x) return x == "" or x == "None" end)
	watch("weather", {"Weather", "Now %s"}, BLUE)
	watch("meteor_active", {"Meteor", "A meteor is falling!"}, GOLD, function(x) return x ~= true end)
	local z = workspace:FindFirstChild("zones") and workspace.zones:FindFirstChild("fishing")
	local WORDS = {"megalodon", "kraken", "whale", "shark", "orca", "isonade", "scylla", "hunt", "event", "storm", "boss"}
	if z then conn(z.ChildAdded, function(c)
		if not S.EventAlerts then return end
		local n = c.Name:lower()
		for _, w in ipairs(WORDS) do if n:find(w) then notify("Event zone", c.Name .. " appeared", GOLD) return end end
	end) end
end
local function worldVal(n) local W = RS:FindFirstChild("world") local v = W and W:FindFirstChild(n) return v and v.Value end

----------------------------------------------------------------- visuals
local ESPF = inst("Folder", {Name = "FISCH_ESP"}, HUI)
H.insts[#H.insts + 1] = ESPF
local esp = {}
local function tag(key, adornee, model, col, text, pri)
	local o = esp[key]
	if not o then
		o = {}
		o.bb = inst("BillboardGui", {Size = UDim2.fromOffset(200, 36), StudsOffset = Vector3.new(0, model and 3.2 or 1.5, 0), AlwaysOnTop = true, LightInfluence = 0}, ESPF)
		o.tx = inst("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextStrokeTransparency = 0.4, RichText = true}, o.bb)
		esp[key] = o
	end
	if model and not o.hl then o.hl = inst("Highlight", {FillTransparency = 0.8, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop}, ESPF) end
	o.seen, o.pri = true, pri or 3
	local r = myRoot()
	local ok, ap = pcall(function() return adornee:IsA("BasePart") and adornee.Position or adornee:GetPivot().Position end)
	o.d = (r and ok and ap) and (ap - r.Position).Magnitude or 1e9
	if o.hl then o.hl.Adornee, o.hl.FillColor, o.hl.OutlineColor = model, col, col end
	o.bb.Adornee, o.tx.TextColor3, o.tx.Text = adornee, col, text .. (o.d < 1e8 and string.format(" · %dm", o.d) or "")
end
local RCOL = {Legendary = GOLD, Mythical = Color3.fromRGB(255, 110, 200), Exotic = Color3.fromRGB(180, 120, 255), Secret = RED}
loop(0.5, function()
	for _, o in pairs(esp) do o.seen = false end
	local a = workspace:FindFirstChild("active")
	if S.EventESP then
		local z = workspace:FindFirstChild("zones") and workspace.zones:FindFirstChild("fishing")
		local ev = tostring(worldVal("event") or "")
		for _, p in ipairs(z and z:GetChildren() or {}) do
			local n = p.Name:lower()
			if p:IsA("BasePart") and (n:find("megalodon") or n:find("kraken") or n:find("whale") or n:find("shark") or n:find("orca") or n:find("isonade") or n:find("hunt") or (ev ~= "" and ev ~= "None" and n:find(ev:lower(), 1, true))) then
				tag(p, p, nil, GOLD, "EVENT · " .. p.Name, 1)
			end
		end
	end
	if S.RoamESP and a and a:FindFirstChild("roamingFish") then
		for _, f in ipairs(a.roamingFish:GetChildren()) do
			for _, m in ipairs(f:GetChildren()) do
				local part = m:IsA("BasePart") and m or m:FindFirstChildWhichIsA("BasePart", true)
				if part then tag(m, part, m:IsA("Model") and m or nil, RCOL[f.Name] or BLUE, f.Name .. " fish", 2) end
			end
		end
	end
	if S.MeteorESP and a and a:FindFirstChild("meteorItems") then
		for _, m in ipairs(a.meteorItems:GetChildren()) do local part = m:IsA("BasePart") and m or m:FindFirstChildWhichIsA("BasePart", true) if part then tag(m, part, nil, GOLD, "METEOR", 1) end end
	end
	if S.ChestESP and workspace.world:FindFirstChild("ActiveChestsFolder") then
		for _, m in ipairs(workspace.world.ActiveChestsFolder:GetChildren()) do local part = m:IsA("BasePart") and m or m:FindFirstChildWhichIsA("BasePart", true) if part then tag(m, part, nil, GREEN, "CHEST", 2) end end
	end
	if S.NpcESP and workspace.world:FindFirstChild("npcs") then
		for _, m in ipairs(workspace.world.npcs:GetDescendants()) do
			if m:IsA("Model") and m:FindFirstChild("HumanoidRootPart") then tag(m, m.HumanoidRootPart, nil, BLUE, m.Name, 4) end
		end
	end
	if S.PlayerESP then
		for _, p in ipairs(Players:GetPlayers()) do
			local c = p ~= LP and p.Character
			if c and c:FindFirstChild("HumanoidRootPart") then tag(c, c.HumanoidRootPart, c, Color3.fromRGB(240, 240, 240), p.DisplayName, 3) end
		end
	end
	if S.BoatESP and a and a:FindFirstChild("boats") then
		for _, b in ipairs(a.boats:GetChildren()) do local part = b:FindFirstChildWhichIsA("BasePart", true) if part then tag(b, part, nil, Color3.fromRGB(160, 220, 255), "boat · " .. b.Name, 5) end end
	end
	for key, o in pairs(esp) do
		if not o.seen or (typeof(key) == "Instance" and not key.Parent) then if o.hl then o.hl:Destroy() end o.bb:Destroy() esp[key] = nil end
	end
	local list = {}
	for _, o in pairs(esp) do if o.hl then list[#list + 1] = o end end
	table.sort(list, function(x, y) if x.pri ~= y.pri then return x.pri < y.pri end return x.d < y.d end)
	for i, o in ipairs(list) do o.hl.Enabled = i <= 25 end
end)
-- lighting: remembers the game's values and puts them back when you switch off
do
	local orig = {}
	local function set(obj, prop, on, val)
		if not obj then return end
		local k = obj:GetFullName() .. prop
		if on then if orig[k] == nil then orig[k] = obj[prop] end obj[prop] = val
		elseif orig[k] ~= nil then obj[prop] = orig[k] orig[k] = nil end
	end
	local function apply()
		set(Lighting, "Brightness", S.FullBright, 2.2)
		set(Lighting, "Ambient", S.FullBright, Color3.fromRGB(170, 170, 170))
		set(Lighting, "OutdoorAmbient", S.FullBright, Color3.fromRGB(170, 170, 170))
		set(Lighting, "FogEnd", S.NoFog, 1e6)
		set(Lighting:FindFirstChild("atmos"), "Density", S.NoFog, 0)
		set(Lighting:FindFirstChild("underwaterbl"), "Enabled", S.NoBlur, false)
		set(Lighting:FindFirstChild("underwatercc"), "Enabled", S.NoBlur, false)
		set(Lighting, "ClockTime", S.TimeOn, S.Clock)
	end
	conn(RunS.RenderStepped, apply)
	conn(Lighting.Changed, apply) -- the game's day cycle writes these too; put ours straight back
end

----------------------------------------------------------------- player
H.platform = inst("Part", {Name = "FischWaterWalk", Anchored = true, CanCollide = true, Transparency = 1, Size = Vector3.new(14, 1, 14), CFrame = CFrame.new(0, -1e4, 0)}, workspace)
H.insts[#H.insts + 1] = H.platform
loop(0.1, function()
	local r = myRoot()
	if not (S.WaterWalk and r) then H.platform.CFrame = CFrame.new(0, -1e4, 0) return end
	local w, hit = isWater(r.Position)
	if w and r.Position.Y - hit.Position.Y < 12 and r.Position.Y > hit.Position.Y - 1 then
		H.platform.CFrame = CFrame.new(r.Position.X, hit.Position.Y - 0.5, r.Position.Z)
	else H.platform.CFrame = CFrame.new(0, -1e4, 0) end
end)
conn(RunS.Heartbeat, function()
	local h = myHum()
	if h and S.SpeedOn and not h.SeatPart and not rodTool() then h.WalkSpeed = S.WalkSpeed end
end)
conn(RunS.Stepped, function()
	if not (S.Noclip or H.tweening) then return end
	local c = myChar()
	for _, p in ipairs(c and c:GetDescendants() or {}) do if p:IsA("BasePart") then p.CanCollide = false end end
end)
conn(UIS.JumpRequest, function() local h = myHum() if S.InfJump and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end)

----------------------------------------------------------------- extras (the same set every Stizzyyy hub has)
do
	conn(LP.Idled, function()
		if not S.AntiAFK then return end
		local VU = game:GetService("VirtualUser")
		VU:CaptureController() VU:ClickButton2(Vector2.new())
	end)
	local r3d
	loop(1, function()
		if S.No3D ~= r3d then r3d = S.No3D set3d(not r3d) end
	end)
end
local function hop(mode)
	local TP = game:GetService("TeleportService")
	if mode == "rejoin" then notify("Server", "Rejoining…") pcall(TP.TeleportToPlaceInstance, TP, game.PlaceId, game.JobId, LP) return end
	-- "very limited spots": 2-5 left, or 1 up to half the server when servers hold 6 or fewer
	local max = Players.MaxPlayers
	local lo = max <= 6 and 1 or 2
	local hi = math.min(5, math.max(lo, math.floor(max / 2)))
	local picks, cursor, reached = {}, nil, false
	for _ = 1, 3 do
		local ok, body = pcall(game.HttpGet, game, "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=" .. (mode == "small" and "Asc" or "Desc") .. "&excludeFullGames=true&limit=100" .. (cursor and ("&cursor=" .. cursor) or ""))
		local ok2, t = pcall(Http.JSONDecode, Http, ok and body or "")
		if not (ok2 and type(t) == "table") then break end
		reached = true
		for _, sv in ipairs(t.data or {}) do
			local free = (sv.maxPlayers or 0) - (sv.playing or 0)
			if sv.id ~= game.JobId and free > 0 and (mode ~= "full" or (free >= lo and free <= hi)) then picks[#picks + 1] = sv end
		end
		cursor = t.nextPageCursor
		if #picks > 0 or not cursor then break end
	end
	if not reached then notify("Server", "Couldn't look up servers on this executor.") if mode ~= "full" then pcall(TP.Teleport, TP, game.PlaceId, LP) end return end
	if #picks == 0 then notify("Server", mode == "full" and "No server with very limited spots right now. Try again in a bit." or "No other server found right now.") return end
	if mode == "small" then table.sort(picks, function(x, y) return (x.playing or 0) < (y.playing or 0) end) end
	local pick = mode == "small" and picks[1] or picks[math.random(#picks)]
	notify("Server", mode == "full" and "Joining a server with very limited spots…" or mode == "small" and "Joining a small server…" or "Joining another server…")
	if not pcall(TP.TeleportToPlaceInstance, TP, game.PlaceId, pick.id, LP) then notify("Server", "Couldn't join that server, try again.") end
end

----------------------------------------------------------------- menu helpers (Zentynal)
local TG = {} -- toggle handles by setting key, so buttons and hotkeys can flip them
local function tog(sec, name, key)
	TG[key] = sec:Toggle({Text = name, Default = S[key], Callback = function(v) S[key] = v save() end})
end
local function setT(key, v) -- change a setting and move its switch without re-firing the callback
	S[key] = v
	local h = TG[key]
	if h and h.Set then pcall(h.Set, h, v, true) end
	save()
end
local function rnd(v, step)
	if not step or step <= 0 then return v end
	return tonumber(string.format("%.4f", math.floor(v / step + 0.5) * step)) or v
end
local function sld(sec, name, key, min, max, step)
	local whole = step >= 1 and step == math.floor(step)
	sec:Slider({Text = name, Min = min, Max = max, Default = S[key], Increment = step, Format = whole and "%d" or "%.2f", Callback = function(v) S[key] = rnd(v, step) save() end})
end
local function dd(sec, name, key, opts, cb)
	if not table.find(opts, S[key]) then S[key] = opts[1] end
	sec:Dropdown({Text = name, Options = opts, Default = S[key], Callback = function(v)
		if type(v) == "table" then v = v[1] end
		if v == nil then return end
		S[key] = v save() if cb then cb(v) end
	end})
end
-- a button that steps through a list that can change while you play (NPCs, saved spots)
local function cycle(sec, name, getOpts, key)
	local btn
	local function text() local o = getOpts() local cur = table.find(o, S[key]) and S[key] or o[1] return name .. ": " .. tostring(cur) end
	btn = sec:Button({Text = text(), Callback = function()
		local o = getOpts()
		local i = table.find(o, S[key]) or 0
		S[key] = o[i % #o + 1] save()
		btn:SetText(text())
	end})
	return function() btn:SetText(text()) end
end
-- a label that refreshes itself
local function live(sec, fn, rate)
	local l = sec:Label("…")
	task.spawn(function()
		while H.alive and l.Instance and l.Instance.Parent do
			local ok, t = pcall(fn)
			if ok and t ~= nil then l:Set(tostring(t)) end
			task.wait(rate or 1)
		end
	end)
	return l
end
local function clip() local ok, t = pcall(function() return getclipboard() end) return ok and type(t) == "string" and t or nil end

----------------------------------------------------------------- tabs
local MainTab    = Window:AddTab("Main", "home")
local FishTab    = Window:AddTab("Fishing", "fish")
local SellTab    = Window:AddTab("Selling", "shop")
local RewardsTab = Window:AddTab("Rewards", "premium")
local TravelTab  = Window:AddTab("Travel", "teleport")
local VisualsTab = Window:AddTab("Visuals", "visuals")
local PlayerTab  = Window:AddTab("Player", "player")
local ExtrasTab  = Window:AddTab("Extras", "misc")
local T, s

----------------------------------------------------------------- main
T = MainTab
s = T:Section("Status", "Left")
live(s, function()
	return (S.AutoFish and H.why or "Auto fish is off") .. (H.paused and "  |  Paused (F6)" or "")
end)
live(s, function()
	local mins = math.max((os.clock() - stats.t0) / 60, 0.1)
	return string.format("%s C$  |  %d catches  |  %d min", short(cash()), stats.n, math.floor(mins))
end)
s = T:Section("Quick start", "Right")
s:Button({Text = "Start fishing (everything on)", Primary = true, Callback = function()
	for _, k in ipairs({"AutoFish", "AutoEquip", "AutoShake", "AutoReel", "FaceWater"}) do setT(k, true) end
	notify("Fisch Hub", "Auto fish is on. Stand at a shore or dock facing the water.", GREEN)
end})
s:Button({Text = "Stop fishing", Callback = function() setT("AutoFish", false) end})
s = T:Section("Zentynal Hub", "Left")
s:Paragraph("Zentynal Hub · Fisch", "Free and keyless. Updates, new games and bug reports happen in the Zentynal Discord.")
s:Paragraph("Controls", "Walk or jump (WASD, or the touch stick and jump button) and auto fish steps aside for a few seconds. F6 pauses everything, Q stops auto fish.")
s:Paragraph("Not included on purpose", "Instant reel, bar / progress edits and boat speed. The game checks those and they get accounts flagged. Nothing spends Robux.")
s:Button({Text = "Copy Discord Invite", Callback = function()
	if setclipboard and Hub.DISCORD then setclipboard(Hub.DISCORD) notify("Discord", "Invite copied. Paste it in your browser to join.", GREEN)
	else notify("Discord", "Your executor can't copy to the clipboard.", RED) end
end})

----------------------------------------------------------------- fishing
T = FishTab
s = T:Section("Auto fish", "Left")
tog(s, "Auto fish", "AutoFish")
tog(s, "Auto equip rod", "AutoEquip")
tog(s, "Face the water", "FaceWater")
tog(s, "Q stops auto fish", "QStop")
s = T:Section("Cast", "Right")
sld(s, "Cast power (%)", "CastPower", 50, 98, 1)
sld(s, "Recast if no bite (s, 0 = off)", "Recast", 0, 180, 5)
s = T:Section("Shake + reel", "Left")
tog(s, "Auto shake", "AutoShake")
sld(s, "Shake every (s)", "ShakeDelay", 0.26, 1.5, 0.02)
tog(s, "Auto reel (perfect)", "AutoReel")
live(s, function()
	return H.reelMode == "screen" and "Reel mode: reading the bar off your screen (lighter executor)." or H.reelMode == "direct" and "Reel mode: direct (smoothest)." or "Reel mode: decided on your first catch."
end)
s = T:Section("Your spot", "Right")
tog(s, "Freeze while fishing", "Freeze")
tog(s, "Lock to my farm spot", "LockSpot")
s:Button({Text = "Save this spot", Callback = function()
	local r = myRoot() if not r then return end
	local _, y = r.CFrame:ToOrientation()
	S.Spots[spotKey()] = {r.Position.X, r.Position.Y, r.Position.Z, y} save()
	notify("Farm spot", "Saved. Auto fish will keep you here.", GREEN)
end})

----------------------------------------------------------------- selling
T = SellTab
s = T:Section("Auto sell", "Left")
tog(s, "Auto sell", "AutoSell")
dd(s, "Sell by", "SellMode", {"Timer", "Catches"})
sld(s, "Every (s)", "SellEvery", 30, 900, 10)
sld(s, "Or every … catches", "SellCatches", 5, 200, 5)
s:Button({Text = "Sell now", Callback = function() sellNow() end})
live(s, function()
	return string.format("Last sale: %s  |  catches since: %d%s", H.sellMsg or "-", H.sinceSell, inventory() and "" or "  |  keep rules need a stronger executor")
end)
s = T:Section("Keep rules", "Right")
dd(s, "Keep this rarity and up", "KeepRarity", {"Off", "Rare", "Legendary", "Mythical", "Exotic", "Secret"})
tog(s, "Keep special fish", "KeepSpecial")
tog(s, "Keep mutated fish", "KeepMutated")
tog(s, "Keep shiny / sparkling", "KeepShiny")
sld(s, "Keep heavier than (kg, 0 = off)", "KeepWeight", 0, 2000, 10)
s = T:Section("Favourites", "Left")
tog(s, "Auto favourite", "AutoFav")
s:Button({Text = "Favourite by my rules now", Callback = function()
	local ok, n = protect()
	notify("Favourites", ok and ("Favourited " .. n .. " fish") or "Needs a stronger executor", ok and GREEN or RED)
end})
s:Button({Text = "Unfavourite everything", Callback = function()
	local inv = inventory()
	if not inv then notify("Favourites", "Needs a stronger executor", RED) return end
	local n = 0
	for id, item in pairs(inv) do if item.sub and item.sub.Favourited and FishLib[item.name] then fireR("Backpack/Favourite", id, false) n += 1 task.wait(0.15) end end
	notify("Favourites", "Unfavourited " .. n .. " fish", GREEN)
end})
s = T:Section("Bait", "Right")
tog(s, "Auto bait", "AutoBait")
dd(s, "Best by", "BaitMode", {"Luck", "Lure", "Resilience"})
s = T:Section("Crates", "Right")
tog(s, "Auto open crates", "AutoCrates")
s:Button({Text = "Open all crates now", Callback = function() H.openNow = true openCrates() end})

----------------------------------------------------------------- rewards
T = RewardsTab
s = T:Section("Claims", "Left")
tog(s, "Daily reward", "AutoDaily")
tog(s, "Daily + weekly challenges", "AutoChallenges")
s = T:Section("Pickups", "Left")
tog(s, "Collect crab cages", "AutoCages")
tog(s, "Open treasure chests", "AutoChests")
tog(s, "Pick up meteors", "AutoMeteor")
s = T:Section("Codes", "Right")
local codeBusy
local function redeem(found)
	if codeBusy then return end codeBusy = true
	S.TriedCodes = type(S.TriedCodes) == "table" and S.TriedCodes or {}
	local tried = 0
	for c in pairs(found) do
		if not S.TriedCodes[c] and tried < 30 then
			tried += 1 S.TriedCodes[c] = true
			pcall(EV.runcode.FireServer, EV.runcode, c)
			task.wait(1.5)
		end
	end
	save() codeBusy = false
	notify("Codes", tried == 0 and "No new codes found." or ("Sent " .. tried .. " new code(s). The game shows what each one gave."), tried > 0 and GREEN or nil)
end
s:Button({Text = "Redeem all codes", Callback = function()
	local found = {}
	local ok, body = pcall(game.HttpGet, game, "https://progameguides.com/roblox/fisch-codes/")
	if ok and type(body) == "string" then
		local active = body:split('data-tab-content="inactive"')[1]
		for c in active:gmatch('class="code%-text">%s*([%w_!]+)') do found[c] = true end
	end
	redeem(found)
end})
s:Button({Text = "Redeem the code in my clipboard", Callback = function()
	local t = clip()
	t = t and t:gsub("%s", "") or ""
	if t == "" then notify("Codes", "Copy a code first, then press this.", RED) return end
	pcall(EV.runcode.FireServer, EV.runcode, t)
	notify("Codes", "Sent " .. t, GREEN)
end})

----------------------------------------------------------------- travel
T = TravelTab
s = T:Section("Islands", "Left")
dd(s, "Island", "Island", ISL)
s:Button({Text = "Go to island", Callback = function() local p = ISLPOS[S.Island] if p then notify("Travel", "Going to " .. S.Island) goTo(p) end end})
s = T:Section("NPCs", "Right")
local npcPaint = cycle(s, "NPC", npcNames, "Npc")
s:Button({Text = "Go to NPC", Callback = function()
	local p = S.NpcPos[S.Npc or ""]
	if not p then local o = npcNames() p = S.NpcPos[o[1] ] end
	if p then goTo(Vector3.new(p[1], p[2], p[3])) else notify("Travel", "Go near an NPC first so the hub can remember it.") end
end})
s:Button({Text = "Go to the merchant", Callback = function()
	local best, bd
	for name, p in pairs(S.NpcPos) do
		if name:find("Merchant") then local d = myRoot() and (myRoot().Position - Vector3.new(p[1], p[2], p[3])).Magnitude or 0 if not bd or d < bd then best, bd = p, d end end
	end
	if best then goTo(Vector3.new(best[1], best[2], best[3])) else notify("Travel", "No merchant remembered yet.") end
end})
s = T:Section("Saved spots", "Left")
local function spotNames()
	local t = {}
	for _, sp in ipairs(S.Saved) do if sp.place == game.PlaceId then t[#t + 1] = sp.name end end
	return #t > 0 and t or {"(none saved)"}
end
local spotPaint = cycle(s, "Spot", spotNames, "SpotSel")
s:Button({Text = "Save this spot", Callback = function()
	local r = myRoot() if not r then return end
	local n = 0 for _, sp in ipairs(S.Saved) do if sp.place == game.PlaceId then n += 1 end end
	local name = "Spot " .. (n + 1)
	table.insert(S.Saved, {name = name, place = game.PlaceId, x = r.Position.X, y = r.Position.Y - 3, z = r.Position.Z})
	S.SpotSel = name save() spotPaint()
	notify("Saved spots", "Saved as " .. name, GREEN)
end})
s:Button({Text = "Go to selected spot", Callback = function()
	for _, sp in ipairs(S.Saved) do
		if sp.place == game.PlaceId and sp.name == S.SpotSel then goTo(Vector3.new(sp.x, sp.y, sp.z), true) return end
	end
	notify("Saved spots", "Pick a saved spot first.")
end})
s:Button({Text = "Delete selected spot", Callback = function()
	for i = #S.Saved, 1, -1 do if S.Saved[i].place == game.PlaceId and S.Saved[i].name == S.SpotSel then table.remove(S.Saved, i) end end
	S.SpotSel = "" save() spotPaint()
end})
s:Button({Text = "Forget all spots in this sea", Callback = function()
	for i = #S.Saved, 1, -1 do if S.Saved[i].place == game.PlaceId then table.remove(S.Saved, i) end end
	S.SpotSel = "" save() spotPaint()
end})
s = T:Section("How you travel", "Right")
tog(s, "Glide instead of teleport", "Tween")
sld(s, "Glide speed", "TweenSpeed", 40, 300, 10)

----------------------------------------------------------------- visuals
T = VisualsTab
s = T:Section("ESP", "Left")
tog(s, "Event zones", "EventESP")
tog(s, "Roaming fish", "RoamESP")
tog(s, "Meteors", "MeteorESP")
tog(s, "Treasure chests", "ChestESP")
tog(s, "NPCs", "NpcESP")
tog(s, "Players", "PlayerESP")
tog(s, "Boats", "BoatESP")
s = T:Section("Alerts", "Right")
tog(s, "Event alerts", "EventAlerts")
dd(s, "Catch alert from", "CatchAlert", {"Off", "Rare", "Legendary", "Mythical", "Exotic", "Secret"})
s = T:Section("World", "Right")
tog(s, "Fullbright", "FullBright")
tog(s, "No fog", "NoFog")
tog(s, "No underwater blur", "NoBlur")
tog(s, "Set time of day", "TimeOn")
sld(s, "Hour", "Clock", 0, 24, 1)

----------------------------------------------------------------- player
T = PlayerTab
s = T:Section("Takeover", "Left")
tog(s, "Moving yourself takes over", "TakeOver")
sld(s, "Hand back after (s)", "TakeOverSecs", 2, 30, 1)
s = T:Section("Movement", "Right")
tog(s, "Walk speed", "SpeedOn")
sld(s, "Speed", "WalkSpeed", 16, 80, 1)
tog(s, "Infinite jump", "InfJump")
tog(s, "Noclip", "Noclip")
tog(s, "Walk on water", "WaterWalk")

----------------------------------------------------------------- extras
T = ExtrasTab
s = T:Section("General", "Left")
-- Stizzyyy auto reconnect v1
do
(function(ctx)
	local G = getgenv and getgenv() or _G
	if not ctx.isolated and G.StizzyyyAutoReconnect then G.StizzyyyAutoReconnect.stop() end
	local GS = game:GetService("GuiService")
	local TP = game:GetService("TeleportService")
	local HS = game:GetService("HttpService")
	local player = game:GetService("Players").LocalPlayer
	local R = {alive=true,enabled=true,attempts=0,pending=false,links={},nextAt=0,placeId=game.PlaceId}
	local clock = ctx.clock or os.clock
	local cfg = "StizzyyyAutoReconnect.json"
	local names = {DisconnectConnectionLost=true,DisconnectTimeout=true,DisconnectReceivePacketError=true,
		DisconnectReceivePacketStreamError=true,DisconnectSendPacketError=true,DisconnectRaknetErrors=true,
		DisconnectNoResponse=true,DisconnectTransportIoInternetError=true}
	local codes = {}
	pcall(function() for _,e in ipairs(Enum.ConnectionError:GetEnumItems()) do if names[e.Name] then codes[e.Value]=true end end end)
	function R.supported(code)
		if typeof(code)=="EnumItem" then return names[code.Name]==true end
		return codes[tonumber(code)]==true
	end
	local function say(msg)
		R.status=msg
		if ctx.notice then pcall(ctx.notice,msg) end
	end
	local function connect(signal,fn)
		R.links[#R.links+1]=signal:Connect(fn)
	end
	function R.stop()
		R.alive=false R.pending=false
		for _,c in ipairs(R.links) do c:Disconnect() end table.clear(R.links)
		if not ctx.isolated and G.StizzyyyAutoReconnect==R then G.StizzyyyAutoReconnect=nil end
	end
	if not ctx.isolated then G.StizzyyyAutoReconnect=R end
	pcall(function() local t=HS:JSONDecode(readfile(cfg)) if type(t.enabled)=="boolean" then R.enabled=t.enabled end end)
	function R.setEnabled(v)
		R.enabled=v==true R.pending=false R.attempts=0 R.exhausted=false
		if not ctx.isolated then
			local ok=pcall(function() writefile(cfg,HS:JSONEncode({enabled=R.enabled})) end)
			if not ok then say("Setting applies this session; the executor could not save it.") end
		end
	end
	local function getCode()
		if ctx.getCode then return ctx.getCode() end
		local ok,code=pcall(GS.GetErrorCode,GS)
		if ok and code and (typeof(code)~="EnumItem" or code.Value~=0) and code~=0 then return code end
		-- Fallback for executors that cannot read the engine error code. Never infer from kick text.
		local prompt=game:GetService("CoreGui"):FindFirstChild("RobloxPromptGui")
		prompt=prompt and prompt:FindFirstChild("promptOverlay")
		prompt=prompt and prompt:FindFirstChild("ErrorPrompt")
		if prompt and prompt.Visible then
			for _,d in ipairs(prompt:GetDescendants()) do
				if d:IsA("TextLabel") then
					local n=d.Text:match("[Ee]rror [Cc]ode:%s*(%d+)")
					if n then return tonumber(n) end
				end
			end
		end
		return 0
	end
	R.readCode=getCode
	function R.tick()
		if not R.alive then return end
		if not ctx.gui.Parent then R.stop() return end
		if not R.enabled then return end
		local ok,code=pcall(getCode)
		if not ok then R.status="Disconnect detection unavailable on this executor" return end
		if not R.supported(code) then
			R.pending=false R.attempts=0 R.exhausted=false R.transferring=false return
		end
		if R.exhausted then return end
		local now=clock()
		if not R.pending then R.pending=true R.nextAt=now+5 say("Connection lost. Reconnect attempt in 5 seconds.") end
		if R.transferring and now-(R.transferAt or now)<45 then return end
		if now<R.nextAt then return end
		R.transferring=false R.attempts+=1
		say("Reconnecting ("..R.attempts.."/5). Your internet must be available.")
		R.nextAt=now+math.min(60,5*2^R.attempts)
		local good,err=pcall(function()
			if ctx.teleport then ctx.teleport(R.placeId) else TP:Teleport(R.placeId,player) end
		end)
		if not good then R.lastError=tostring(err) end
		if R.attempts>=5 then R.exhausted=true say("Reconnect attempts finished. Rejoin manually if the connection is still unavailable.") end
	end
	ctx.addToggle(R.enabled,R.setEnabled)
	connect(ctx.gui.AncestryChanged,function() if not ctx.gui.Parent then R.stop() end end)
	if not ctx.manual then
		pcall(function() connect(TP.TeleportInitFailed,function(p)
			if p==player and R.pending then R.transferring=false end
		end) end)
		pcall(function() connect(player.OnTeleport,function(state)
			if R.pending and (state==Enum.TeleportState.Started or state==Enum.TeleportState.InProgress) then
				R.transferring=true R.transferAt=clock()
			elseif state==Enum.TeleportState.Failed then R.transferring=false end
		end) end)
		-- Rejoin the experience entry place, not a reserved run instance. Public game metadata only.
		task.spawn(function()
			local ok,t=pcall(function() return HS:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games?universeIds="..game.GameId)) end)
			if ok and t.data and t.data[1] and t.data[1].id==game.GameId then
				local root=t.data[1].rootPlace
				if root and type(root.id)=="number" then R.placeId=root.id end
			end
		end)
		task.spawn(function() while R.alive do pcall(R.tick) task.wait(1) end end)
	end
	return R
end)({gui=Window.Screen or ESPF,addToggle=function(enabled,changed) s:Toggle({Text="Auto reconnect",Default=enabled,Callback=function(v) changed(v) end}) end})
end

tog(s, "Anti-AFK", "AntiAFK")
tog(s, "Notifications", "Notify")
tog(s, "Reload the hub after teleports", "ReloadTP")
if queue_on_teleport then pcall(queue_on_teleport, 'if not game:IsLoaded() then game.Loaded:Wait() end task.wait(3) local ok, c = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile("' .. CFG .. '")) end) if not ok or c.ReloadTP ~= false then loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/Fisch.lua?t=" .. os.time()))() end') end -- queued at load; the queued code re-checks the setting
s = T:Section("Performance", "Left")
tog(s, "Turn off 3D rendering", "No3D")
s = T:Section("Server", "Right")
s:Button({Text = "Rejoin", Callback = function() hop("rejoin") end})
s:Button({Text = "Server hop", Callback = function() hop("any") end})
s:Button({Text = "Join a small server", Callback = function() hop("small") end})
s:Button({Text = "Join a full server", Callback = function() hop("full") end})
s:Button({Text = "Join the server ID in my clipboard", Callback = function()
	local t = clip()
	t = t and t:gsub("%s", "") or ""
	if #t <= 10 then notify("Server", "Copy a server ID first, then press this.", RED) return end
	pcall(game:GetService("TeleportService").TeleportToPlaceInstance, game:GetService("TeleportService"), game.PlaceId, t, LP)
end})
s:Button({Text = "Copy this server's ID", Callback = function() if setclipboard then setclipboard(game.JobId) notify("Server", "Copied") end end})
s = T:Section("Script", "Right")
s:Button({Text = "Unload script", Danger = true, Callback = function()
	pcall(H.Unload)
	print("[Fisch Hub] Unloaded.")
end})

-- Theme, scale, profile and Discord live on the Zentynal Settings tab (always last)
Hub.AddSettings(Window)

----------------------------------------------------------------- hotkeys + background upkeep
conn(UIS.InputBegan, function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.F6 then H.paused = not H.paused notify("Fisch Hub", H.paused and "Paused · F6 to resume" or "Resumed")
	elseif i.KeyCode == Enum.KeyCode.Q and S.QStop and S.AutoFish then setT("AutoFish", false) notify("Fisch Hub", "Auto fish stopped (Q)") end
end)
local lastNpcN = 0
task.spawn(function()
	while H.alive do
		pcall(function()
			local n = 0 for _ in pairs(S.NpcPos) do n += 1 end
			if n ~= lastNpcN then lastNpcN = n save() npcPaint() end
		end)
		task.wait(1)
	end
end)

function H.Unload()
	H.alive = false
	set3d(true)
	writeCfg()
	pcall(function() local r = myRoot() if r and H.anchored then r.Anchored = false end end)
	for _, c in ipairs(H.conns) do pcall(c.Disconnect, c) end
	for _, i in ipairs(H.insts) do pcall(i.Destroy, i) end
	if G.HFISCH == H then G.HFISCH = nil end
	pcall(function() if H.UI and H.UI.DestroyAll then H.UI.DestroyAll() end end)
end

end
HubBody()
