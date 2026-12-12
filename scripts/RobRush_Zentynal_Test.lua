-- Zentynal | Rob Rush
-- Player ESP, object ESP (cars, cargo, safes, loot, cash, shops), aimbot, trigger bot, bullet tracers,
-- car speed / nitro / noclip / unflip, instant prompts, movement mods, custom crosshair, config profiles.
-- Ported to the Zentynal UI. Settings tab, theme, Discord and key card come from ZentynalHub.

local PlaceIds = { [134478737307892] = true, [106029229464386] = true }

local GENV = (type(getgenv) == "function" and getgenv()) or _G

if not PlaceIds[game.PlaceId] then
    if GENV.ZentynalRobRush and GENV.ZentynalRobRush.Unload then pcall(GENV.ZentynalRobRush.Unload) end
    warn(("[Zentynal] Wrong game. This script only runs in Rob Rush (current PlaceId: %d)."):format(game.PlaceId))
    return
end

if GENV.ZentynalRobRush and GENV.ZentynalRobRush.Unload then pcall(GENV.ZentynalRobRush.Unload) end
local H = { conns = {}, drawings = {}, insts = {}, alive = true }
GENV.ZentynalRobRush = H

if not game:IsLoaded() then game.Loaded:Wait() end

-- ═══ SERVICES ═══
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
while not Players.LocalPlayer do task.wait() end
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local C = Color3.fromRGB
local function guiParent()
    local ok2, h = pcall(function() return gethui and gethui() end)
    if ok2 and h then return h end
    return game:GetService("CoreGui")
end

-- ═══ ZENTYNAL HUB ═══
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local okHub, Hub = pcall(function()
    return GENV.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()
end)
if not okHub or type(Hub) ~= "table" then
    error("[Zentynal] Failed to load the hub: " .. tostring(Hub))
end

-- ═══ TRACKING (so Unload removes every connection, drawing and highlight) ═══
local function bind(signal, fn)
    local c = signal:Connect(fn)
    H.conns[#H.conns + 1] = c
    return c
end
local function newDrawing(kind)
    local d = Drawing.new(kind)
    H.drawings[#H.drawings + 1] = d
    return d
end
local function newInst(class)
    local i = Instance.new(class)
    H.insts[#H.insts + 1] = i
    return i
end

local Window
local function Notify(title, msg, kind)
    local k = string.lower(tostring(kind or "info"))
    if k == "warning" then k = "warn" end
    pcall(function()
        if Window then Window:Notify({ Title = title, Content = msg, Type = k, Duration = 5 }) end
    end)
end

-- ═══ FEATURE LOGIC (unchanged from the original, except tracking and config file names) ═══
local CONFIG_FILE = "ZentynalRobRush.json"
local Config = {
    ESP_Enabled = true, ESP_VisibleColor = C(60, 255, 60), ESP_HiddenColor = C(255, 60, 60),
    ESP_Thickness = 1.5, ESP_MaxDistance = 1000,
    Nametags_Enabled = true, Nametags_ColorMode = "Role", Nametags_StaticColor = C(255, 255, 255),
    Nametags_TextSize = 14, Nametags_ShowDistance = true,
    Tracers_Enabled = false, Tracers_FromMouse = true, Tracers_Thickness = 1,
    HealthBar_Enabled = true, HealthBar_Width = 3, HealthBar_Offset = 5, HealthBar_ShowArmor = true,
    Skeleton_Enabled = false, Skeleton_Thickness = 1, Skeleton_Color = C(255, 255, 255),
    TeamCheck_Enabled = true,
    Aimbot_Enabled = true, Aimbot_FOV = 80, Aimbot_Smoothness = 0.35, Aimbot_Part = "Head",
    Aimbot_WallCheck = true, Aimbot_VisibleOnly = true, Aimbot_IgnoreDowned = true, Aimbot_DownedPose = true, Aimbot_TargetInCars = true,
    Aimbot_VelocityPrediction = false, Aimbot_PredictionAmount = 0.05,
    FOVCircle_Enabled = true, FOVCircle_Color = C(255, 255, 255), FOVCircle_Thickness = 1,
    SprintSpeed = 35, JumpPower = 19.6,
    Crosshair_Enabled = false, Crosshair_Color = C(0, 255, 0), Crosshair_Gap = 5, Crosshair_Thickness = 1, Crosshair_Spin = 0, Crosshair_Length = 7,
    Crosshair_RGB = false, Crosshair_Preset = "Cross",
    StickyWalls_Enabled = false, StickyWalls_Strength = 50,
    DoubleJump_Enabled = false, DoubleJump_Force = 60,
    TriggerBot_Enabled = false,
    CarESP_Enabled = false, CarESP_Color = C(255, 255, 0),
    DeathBagESP_Enabled = false, DeathBagESP_Color = C(255, 0, 255),
    CargoESP_Enabled = false, CargoESP_Color = C(255, 165, 0),
    SafeESP_Enabled = false, SafeESP_Color = C(255, 50, 50),
    LootNodeESP_Enabled = false, LootNodeESP_Color = C(0, 255, 255),
    CashPileESP_Enabled = false, CashPileESP_Color = C(0, 255, 0),
    ShopESP_Enabled = false, ShopESP_Color = C(200, 100, 255),
    ItemBoxes_Enabled = true, ItemNames_Enabled = true, ItemChams_Enabled = false,
    ItemMaxDistance = 500, ItemFont = "Plex",
    BulletTracers_Enabled = false, BulletTracers_Style = "Solid", BulletTracers_Origin = "Tool Muzzle",
    BulletTracers_Lifetime = 1.2, BulletTracers_Thickness = 2, BulletTracers_Fade = true,
    BulletTracers_Segments = 12, BulletTracers_Range = 1500,
    BulletTracers_ColorMode = "Static", BulletTracers_Color = "Cyan",
    BulletTracers_HitColor = "Red", BulletTracers_MissColor = "White",
    BulletTracers_Marker = true, BulletTracers_MarkerSize = 6,
    BulletTracers_Travel = false, BulletTracers_Speed = 1200, BulletTracers_TrailLength = 40,
    BulletTracers_Interval = 0.08, BulletTracers_OnlyADS = false, BulletTracers_Max = 20,
    Mobile_Mode = "Auto", Mobile_ShowButtons = true, Mobile_AutoAim = false,
    CarMod_Enabled = false, CarMod_TopSpeed = 140, CarMod_Accel = 35,
    CarNitro_Enabled = false, CarNitro_Accel = 140, CarNitro_MaxSpeed = 140, CarNitro_Key = "LeftShift",
    CarNoclip_Enabled = false, CarStabilizer_Enabled = false,
    CarESP_ShowInfo = true, CarESP_OnlyLoot = false, CarESP_HideOwn = false,
    Prompt_Instant = false, Prompt_ReachMult = 1,
    Misc_FOV_Enabled = false, Misc_FOV = 70, Misc_Stretch_Enabled = false, Misc_StretchY = 0.65,
    Cfg_AutoSave = false,
    Chams_Enabled = false, Chams_FillTransparency = 0.6, Chams_OutlineTransparency = 0,
}
local function saveConfig()
    pcall(function()
        local data = {}
        for k, v in pairs(Config) do
            if typeof(v) == "Color3" then data[k] = { __color = true, r = v.R, g = v.G, b = v.B }
            else data[k] = v end
        end
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end)
end
local function loadConfig()
    pcall(function()
        if not isfile(CONFIG_FILE) then return end
        local raw = readfile(CONFIG_FILE)
        if not raw or raw == "" then return end
        local data = HttpService:JSONDecode(raw)
        for k, v in pairs(data) do
            if Config[k] ~= nil then
                if type(v) == "table" and v.__color then Config[k] = Color3.new(v.r, v.g, v.b)
                else Config[k] = v end
            end
        end
    end)
end
local DefaultConfig = {}
for k, v in pairs(Config) do DefaultConfig[k] = v end
loadConfig()
local ROLE_COLOR_MAP = {
    ["criminal"] = C(255, 60, 60), ["police"] = C(60, 120, 255),
    ["cop"] = C(60, 120, 255), ["officer"] = C(60, 120, 255),
    ["citizen"] = C(180, 180, 180), ["civilian"] = C(180, 180, 180),
}
local roleColorCache = {}
local function readBillboardColor(player)
    local char = player.Character
    if not char then return nil end
    local head = char:FindFirstChild("Head")
    if not head then return nil end
    for _, gui in ipairs(head:GetDescendants()) do
        if gui:IsA("BillboardGui") then
            for _, label in ipairs(gui:GetDescendants()) do
                if label:IsA("TextLabel") and label.Text ~= "" then
                    local c = label.TextColor3
                    if not (c.R > 0.95 and c.G > 0.95 and c.B > 0.95) then return c end
                end
            end
        end
    end
    local pg = player:FindFirstChild("PlayerGui")
    if pg then
        for _, gui in ipairs(pg:GetDescendants()) do
            if gui:IsA("BillboardGui") and gui.Adornee == head then
                for _, label in ipairs(gui:GetDescendants()) do
                    if label:IsA("TextLabel") and label.Text ~= "" then
                        local c = label.TextColor3
                        if not (c.R > 0.95 and c.G > 0.95 and c.B > 0.95) then return c end
                    end
                end
            end
        end
    end
    return nil
end
local function readAttributeRole(player)
    local char = player.Character
    for _, name in ipairs({"Role", "Job", "Occupation", "Team", "Class"}) do
        local val = player:GetAttribute(name)
        if type(val) == "string" then
            local lower = val:lower()
            for key, color in pairs(ROLE_COLOR_MAP) do if lower:find(key) then return color end end
        end
    end
    if char then
        for _, name in ipairs({"Role", "Job", "Occupation", "Team", "Class"}) do
            local val = char:GetAttribute(name)
            if type(val) == "string" then
                local lower = val:lower()
                for key, color in pairs(ROLE_COLOR_MAP) do if lower:find(key) then return color end end
            end
        end
        for _, name in ipairs({"Role", "Job", "Occupation", "Team"}) do
            local obj = char:FindFirstChild(name)
            if obj and obj:IsA("StringValue") then
                local lower = obj.Value:lower()
                for key, color in pairs(ROLE_COLOR_MAP) do if lower:find(key) then return color end end
            end
        end
    end
    return nil
end
local function getPlayerRoleColor(player)
    local now = tick()
    local cached = roleColorCache[player]
    if cached and (now - cached.lastUpdate) < 2 then return cached.color end
    local color = readBillboardColor(player) or readAttributeRole(player)
    if not color and player.Team and player.Team.TeamColor then color = player.Team.TeamColor.Color end
    if not color then color = C(255, 255, 255) end
    roleColorCache[player] = { color = color, lastUpdate = now }
    return color
end
local CollectionService = game:GetService("CollectionService")
local DOWN_WORDS = { "down", "knock", "incap", "ragdoll", "unconscious", "bleedout", "dying", "crawl", "laydown", "death", "dead" }
local DOWN_SKIP = { "cooldown", "countdown", "download", "shutdown", "lockdown", "knockback", "downhill", "deadzone" }
local DOWN_EXACT = { downed = true, knocked = true, incapacitated = true, isdowned = true, isknocked = true }
local function downedName(s)
    local l = tostring(s):lower()
    for _, bad in ipairs(DOWN_SKIP) do if l:find(bad, 1, true) then return false end end
    for _, w in ipairs(DOWN_WORDS) do if l:find(w, 1, true) then return true end end
    return false
end
local function truthy(v)
    if v == true then return true end
    if type(v) == "number" then return v > 0 end
    if type(v) == "string" then
        local l = v:lower()
        return l == "true" or downedName(l)
    end
    return false
end
local function flagReason(inst, label)
    for k, v in pairs(inst:GetAttributes()) do
        if (downedName(k) and truthy(v)) or (type(v) == "string" and downedName(v)) then
            return label .. " attr " .. tostring(k) .. "=" .. tostring(v)
        end
    end
    for _, tag in ipairs(CollectionService:GetTags(inst)) do
        if downedName(tag) then return label .. " tag " .. tag end
    end
    return nil
end
local function childReason(inst, label)
    for _, c in ipairs(inst:GetChildren()) do
        if c:IsA("ValueBase") and downedName(c.Name) then
            local ok, v = pcall(function() return c.Value end)
            if ok and truthy(v) then return label .. " value " .. c.Name .. "=" .. tostring(v) end
        elseif DOWN_EXACT[c.Name:lower()] and not c:IsA("LuaSourceContainer") then
            return label .. " child " .. c.Name
        end
    end
    return nil
end
local function animReason(hum)
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return nil end
    for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
        if downedName(t.Name) then return "anim " .. t.Name end
        local a = t.Animation
        if a and downedName(a.Name) then return "anim " .. a.Name end
    end
    return nil
end
local downedCache = setmetatable({}, { __mode = "k" })
local function isDowned(character, humanoid)
    if not character or not humanoid then return false end
    if humanoid.Health <= 0 then return true, "health" end
    local now = tick()
    local c = downedCache[character]
    if c and now - c.t < 0.25 then return c.v, c.why end
    local H = Enum.HumanoidStateType
    local state = humanoid:GetState()
    local why
    if state == H.Dead or state == H.Physics or state == H.PlatformStanding or state == H.Ragdoll then
        why = "state " .. tostring(state)
    end
    if not why then
        local lay = character:GetAttribute("RRLayout")
        if type(lay) == "string" then
            local l = lay:lower()
            for _, w in ipairs({ "down", "lay", "dead", "knock", "incap", "crawl" }) do
                if l:find(w, 1, true) then why = "RRLayout=" .. lay break end
            end
        end
    end
    why = why or flagReason(character, "char") or flagReason(humanoid, "hum")
    if not why then
        local player = Players:GetPlayerFromCharacter(character)
        if player then why = flagReason(player, "player") end
    end
    why = why or childReason(character, "char") or childReason(humanoid, "hum") or animReason(humanoid)
    if not why and Config.Aimbot_DownedPose and not humanoid.SeatPart and state ~= H.Swimming then
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp and hrp.CFrame.UpVector.Y < 0.4 then why = "pose lying" end
    end
    downedCache[character] = { t = now, v = why ~= nil, why = why }
    return why ~= nil, why
end
local function getVehicle(character, humanoid)
    if not character or not humanoid then return nil end
    local seat = humanoid.SeatPart
    if seat then
        local current = seat
        while current and current ~= workspace do
            if current:IsA("Model") and current ~= character then return current end
            current = current.Parent
        end
        return seat
    end
    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        for _, weld in ipairs(root:GetJoints()) do
            if weld:IsA("Weld") or weld:IsA("WeldConstraint") then
                local other = (weld.Part0 == root) and weld.Part1 or weld.Part0
                if other and other ~= root and other.Parent ~= character and other:IsA("BasePart") then
                    local model = other:FindFirstAncestorOfClass("Model")
                    if model and model ~= character then return model end
                end
            end
        end
    end
    return nil
end
local function isInVehicle(character, humanoid) return getVehicle(character, humanoid) ~= nil end
local function isEnemy(player)
    if player == LocalPlayer then return false end
    if Config.TeamCheck_Enabled and LocalPlayer.Team and player.Team then return player.Team ~= LocalPlayer.Team end
    return true
end
local function isPartVisible(part)
    if not part then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = { LocalPlayer.Character }
    if LocalPlayer.Character then
        local myHum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if myHum then
            local v = getVehicle(LocalPlayer.Character, myHum)
            if v then table.insert(filter, v) end
        end
    end
    table.insert(filter, part.Parent)
    if Config.Aimbot_TargetInCars then
        local char = part.Parent
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                local v = getVehicle(char, hum)
                if v then table.insert(filter, v) end
            end
        end
    end
    params.FilterDescendantsInstances = filter
    params.IgnoreWater = true
    return workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, params) == nil
end
local function getCharacterBounds(character)
    local root = character:FindFirstChild("HumanoidRootPart")
    local head = character:FindFirstChild("Head")
    if not root or not head then return nil end
    local top = head.Position + Vector3.new(0, 0.6, 0)
    local bottom = root.Position - Vector3.new(0, 3.0, 0)
    local ts, ton = Camera:WorldToViewportPoint(top)
    local bs, bon = Camera:WorldToViewportPoint(bottom)
    if not ton and not bon then return nil end
    if ts.Z <= 0 and bs.Z <= 0 then return nil end
    local h = math.abs(bs.Y - ts.Y)
    if h <= 2 then return nil end
    local w = h * 0.55
    local cx = (ts.X + bs.X) * 0.5
    local topY = math.min(ts.Y, bs.Y)
    return Vector2.new(cx - w * 0.5, topY), Vector2.new(w, h), Vector2.new(cx, topY)
end
local function isMobile()
    local mode = Config.Mobile_Mode
    if mode == "On" then return true end
    if mode == "Off" then return false end
    return UserInputService.TouchEnabled and not UserInputService.MouseEnabled
end
local function getAimOrigin()
    if isMobile() then
        local vs = Camera.ViewportSize
        return Vector2.new(vs.X / 2, vs.Y / 2)
    end
    return UserInputService:GetMouseLocation()
end
local stretchBase = nil
local function stretchMatrix()
    return CFrame.new(0, 0, 0, 1, 0, 0, 0, Config.Misc_StretchY, 0, 0, 0, 1)
end
local boxes, nametags, tracers, healthBars, skeletons = {}, {}, {}, {}, {}
local playerChams = {}
local carBoxes, carNames, carChams = {}, {}, {}
local deathBagBoxes, deathBagNames, deathBagChams = {}, {}, {}
local cargoBoxes, cargoNames, cargoChams = {}, {}, {}
local safeBoxes, safeNames, safeChams = {}, {}, {}
local lootNodeBoxes, lootNodeNames, lootNodeChams = {}, {}, {}
local cashPileBoxes, cashPileNames, cashPileChams = {}, {}, {}
local shopBoxes, shopNames, shopChams = {}, {}, {}
local fovOutline = newDrawing("Circle")
fovOutline.Thickness = Config.FOVCircle_Thickness + 3
fovOutline.Color = C(0, 0, 0)
fovOutline.Filled = false
fovOutline.NumSides = 64
fovOutline.Visible = false
local fovCircle = newDrawing("Circle")
fovCircle.Thickness = Config.FOVCircle_Thickness + 0.5
fovCircle.Color = C(255, 30, 30)
fovCircle.Filled = false
fovCircle.NumSides = 64
fovCircle.Visible = false
local crossLines = {}
for i = 1, 8 do
    local line = newDrawing("Line")
    line.Visible = false
    line.Thickness = Config.Crosshair_Thickness
    line.Color = Config.Crosshair_Color
    crossLines[i] = line
end
local function createBox()
    local b = newDrawing("Square")
    b.Visible = false; b.Filled = false; b.Thickness = Config.ESP_Thickness; b.Transparency = 1
    return b
end
local function createNametag()
    local t = newDrawing("Text")
    t.Visible = false; t.Center = true; t.Outline = true
    t.OutlineColor = C(0, 0, 0)
    t.Size = Config.Nametags_TextSize
    t.Font = Drawing.Fonts[Config.ItemFont] or Drawing.Fonts.Plex
    t.Transparency = 1
    return t
end
local function createChams()
    local c = newInst("Highlight")
    c.FillTransparency = 1
    c.OutlineTransparency = 0
    c.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    c.Parent = guiParent()
    return c
end
local function createTracer()
    local l = newDrawing("Line")
    l.Visible = false
    l.Thickness = Config.Tracers_Thickness
    l.Transparency = 1
    return l
end
local function createHealthBar()
    local function sq()
        local s = newDrawing("Square")
        s.Visible = false
        s.Filled = true
        s.Transparency = 1
        return s
    end
    local hb = { bg = sq(), fill = sq(), armor = sq() }
    hb.bg.Color = C(0, 0, 0)
    hb.armor.Color = C(60, 140, 255)
    return hb
end
local function setupPlayer(player)
    if player == LocalPlayer then return end
    boxes[player] = createBox()
    nametags[player] = createNametag()
    tracers[player] = createTracer()
    healthBars[player] = createHealthBar()
    skeletons[player] = {}
end
local function removePlayer(player)
    for _, tbl in ipairs({boxes, nametags, tracers}) do
        if tbl[player] then tbl[player]:Remove(); tbl[player] = nil end
    end
    if healthBars[player] then
        local h = healthBars[player]; h.bg:Remove(); h.fill:Remove(); h.armor:Remove(); healthBars[player] = nil
    end
    if skeletons[player] then
        for _, line in pairs(skeletons[player]) do line:Remove() end
        skeletons[player] = nil
    end
    if playerChams[player] then playerChams[player]:Destroy(); playerChams[player] = nil end
    roleColorCache[player] = nil
end
for _, p in ipairs(Players:GetPlayers()) do setupPlayer(p) end
bind(Players.PlayerAdded, setupPlayer)
bind(Players.PlayerRemoving, removePlayer)
local SKELETON_R15 = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" },
}
local SKELETON_R6 = {
    { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
    { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}
local function updateSkeleton(character, skeleton, visible, color)
    local conns = character:FindFirstChild("UpperTorso") and SKELETON_R15 or SKELETON_R6
    for i, pair in ipairs(conns) do
        local a = character:FindFirstChild(pair[1])
        local b = character:FindFirstChild(pair[2])
        local line = skeleton[i]
        if not line then
            line = newDrawing("Line")
            skeleton[i] = line
        end
        line.Thickness = Config.Skeleton_Thickness
        if visible and a and b then
            local sa, ona = Camera:WorldToViewportPoint(a.Position)
            local sb, onb = Camera:WorldToViewportPoint(b.Position)
            if ona and onb and sa.Z > 0 and sb.Z > 0 then
                line.From = Vector2.new(sa.X, sa.Y)
                line.To = Vector2.new(sb.X, sb.Y)
                line.Color = color
                line.Visible = true
            else line.Visible = false end
        else line.Visible = false end
    end
end
local scanCache, scanTime = {}, {}
local function scan(key, collectFn)
    local now = tick()
    if not scanCache[key] or now - (scanTime[key] or 0) > 1 then
        local set = {}
        collectFn(set)
        scanCache[key] = set
        scanTime[key] = now
    end
    return scanCache[key]
end
local function hideAll(cB, cN, cC)
    for _, b in pairs(cB) do b.Visible = false end
    for _, n in pairs(cN) do n.Visible = false end
    for _, c in pairs(cC) do c.Enabled = false end
end
local function manageObjectESP(cB, cN, cC, key, collectFn, color, enabled, maxDist, labelFn)
    if not enabled then hideAll(cB, cN, cC) return end
    local current = scan(key, collectFn)
    local limit = maxDist or Config.ItemMaxDistance
    local font = Drawing.Fonts[Config.ItemFont] or Drawing.Fonts.Plex
    for obj in pairs(current) do
        if obj.Parent then
            if not cB[obj] then
                cB[obj] = createBox()
                cN[obj] = createNametag()
            end
            local box, name = cB[obj], cN[obj]
            local pos = obj:GetPivot().Position
            local sp, on = Camera:WorldToViewportPoint(pos)
            local dist = (Camera.CFrame.Position - pos).Magnitude
            if on and sp.Z > 0 and dist <= limit then
                local size = 1000 / sp.Z
                box.Size = Vector2.new(size, size)
                box.Position = Vector2.new(sp.X - size / 2, sp.Y - size / 2)
                box.Color = color
                box.Visible = Config.ItemBoxes_Enabled
                name.Text = (labelFn and labelFn(obj, dist)) or obj.Name
                name.Font = font
                name.Position = Vector2.new(sp.X, sp.Y - size / 2 - 15)
                name.Color = color
                name.Visible = Config.ItemNames_Enabled
                if Config.ItemChams_Enabled then
                    if not cC[obj] then
                        cC[obj] = createChams()
                        cC[obj].Adornee = obj
                    end
                    cC[obj].FillColor = color
                    cC[obj].OutlineColor = color
                    cC[obj].Enabled = true
                elseif cC[obj] then
                    cC[obj].Enabled = false
                end
            else
                box.Visible = false
                name.Visible = false
                if cC[obj] then cC[obj].Enabled = false end
            end
        end
    end
    for obj, box in pairs(cB) do
        if not current[obj] or not obj.Parent then
            box:Remove()
            cN[obj]:Remove()
            if cC[obj] then cC[obj]:Destroy() end
            cB[obj], cN[obj], cC[obj] = nil, nil, nil
        end
    end
end
local carInfoCache = setmetatable({}, { __mode = "k" })
local function getCarInfo(car)
    local now = tick()
    local info = carInfoCache[car]
    if info and now - info.t < 1 then return info end
    info = info or {}
    info.t = now
    if not info.prompt or not info.prompt.Parent then
        local att = car:FindFirstChild("TrunkAttachment", true)
        info.prompt = att and att:FindFirstChild("RRTrunkPrompt") or nil
    end
    local p = info.prompt
    info.count = p and p:GetAttribute("RRTrunkCount") or nil
    info.slots = p and p:GetAttribute("RRTrunkSlots") or nil
    info.key = car:GetAttribute("CarKey") or car.Name
    local ownerId = car:GetAttribute("RROwnerId")
    info.owner = nil
    if type(ownerId) == "number" then
        if ownerId == LocalPlayer.UserId then
            info.owner = "YOU"
        else
            local pl = Players:GetPlayerByUserId(ownerId)
            info.owner = pl and pl.Name or tostring(ownerId)
        end
    end
    carInfoCache[car] = info
    return info
end
local function carLabel(car, dist)
    if not Config.CarESP_ShowInfo then return nil end
    local info = getCarInfo(car)
    local text = tostring(info.key)
    if info.owner then text = text .. " | " .. info.owner end
    if info.count ~= nil and info.slots ~= nil then text = text .. " | trunk " .. info.count .. "/" .. info.slots end
    return text .. " [" .. math.floor(dist) .. "m]"
end
local function childrenSet(root, set)
    if root then for _, o in ipairs(root:GetChildren()) do set[o] = true end end
end
local function filteredSet(root, filter, set)
    if not root then return end
    for _, o in ipairs(root:GetDescendants()) do
        if (o:IsA("Model") or o:IsA("BasePart")) and o.Name:find(filter) then set[o] = true end
    end
end
local function updateObjectESP()
    local map = workspace:FindFirstChild("LootyMap")
    local interact = map and map:FindFirstChild("RRInteract")
    local markers = map and map:FindFirstChild("RRMarkers")
    local lots = map and map:FindFirstChild("Lots")
    manageObjectESP(carBoxes, carNames, carChams, "cars", function(set)
        local f = workspace:FindFirstChild("Cars")
        if not f then return end
        for _, c in ipairs(f:GetChildren()) do
            if c:IsA("Model") then
                local mine = c:GetAttribute("RROwnerId") == LocalPlayer.UserId
                local info = getCarInfo(c)
                local hide = (Config.CarESP_HideOwn and mine) or (Config.CarESP_OnlyLoot and not ((info.count or 0) > 0))
                if not hide then set[c] = true end
            end
        end
    end, Config.CarESP_Color, Config.CarESP_Enabled, nil, carLabel)
    manageObjectESP(deathBagBoxes, deathBagNames, deathBagChams, "bags", function(set)
        childrenSet(workspace:FindFirstChild("RRDeathBags"), set)
    end, Config.DeathBagESP_Color, Config.DeathBagESP_Enabled)
    manageObjectESP(cargoBoxes, cargoNames, cargoChams, "cargo", function(set)
        childrenSet(workspace:FindFirstChild("RRCargo"), set)
    end, Config.CargoESP_Color, Config.CargoESP_Enabled)
    manageObjectESP(safeBoxes, safeNames, safeChams, "safes", function(set)
        filteredSet(interact, "Container", set)
    end, Config.SafeESP_Color, Config.SafeESP_Enabled)
    manageObjectESP(lootNodeBoxes, lootNodeNames, lootNodeChams, "nodes", function(set)
        filteredSet(interact, "LootNode", set)
    end, Config.LootNodeESP_Color, Config.LootNodeESP_Enabled, 200)
    manageObjectESP(cashPileBoxes, cashPileNames, cashPileChams, "cash", function(set)
        filteredSet(markers, "CashPile", set)
    end, Config.CashPileESP_Color, Config.CashPileESP_Enabled)
    manageObjectESP(shopBoxes, shopNames, shopChams, "shops", function(set)
        if not lots then return end
        for _, lot in ipairs(lots:GetChildren()) do
            for _, shop in ipairs(lot:GetChildren()) do
                if shop:IsA("Model") and (shop.Name:find("MiniMarket") or shop.Name:find("EquipShop")) then
                    set[shop] = true
                end
            end
        end
    end, Config.ShopESP_Color, Config.ShopESP_Enabled)
end
local function getAimPart(character) return character:FindFirstChild(Config.Aimbot_Part) or character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart") end
local function getAimPos(part)
    local pos = part.Position
    if Config.Aimbot_VelocityPrediction then
        local v = part.AssemblyLinearVelocity
        if v then pos = pos + v * Config.Aimbot_PredictionAmount end
    end
    return pos
end
local function getClosestTarget()
    local closest, closestDist = nil, Config.Aimbot_FOV
    local origin = getAimOrigin()
    for _, p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and hum and hum.Health > 0 then
                local skip = false
                if Config.Aimbot_IgnoreDowned and isDowned(char, hum) then skip = true end
                if not Config.Aimbot_TargetInCars and isInVehicle(char, hum) then skip = true end
                if not skip then
                    local part = getAimPart(char)
                    if part then
                        if Config.Aimbot_VisibleOnly and not isPartVisible(part) then skip = true end
                        if not skip then
                            local sp, on = Camera:WorldToViewportPoint(getAimPos(part))
                            if on and sp.Z > 0 then
                                local d = (Vector2.new(sp.X, sp.Y) - origin).Magnitude
                                if d < closestDist then closestDist = d; closest = p end
                            end
                        end
                    end
                end
            end
        end
    end
    return closest
end
local function aimAt(player)
    local char = player.Character
    if not char then return end
    local part = getAimPart(char)
    if not part then return end
    local cur = stretchBase or Camera.CFrame
    local newCF = CFrame.lookAt(cur.Position, getAimPos(part))
    local result = newCF
    if Config.Aimbot_Smoothness > 0 then result = cur:Lerp(newCF, 1 - Config.Aimbot_Smoothness) end
    if stretchBase then result = result * stretchMatrix() end
    Camera.CFrame = result
end
local aiming = false
local lockedTarget = nil
bind(UserInputService.InputBegan, function(input, gp)
    if not gp and input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = true
        lockedTarget = nil
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
        lockedTarget = nil
    end
end)
local triggerBotActive = false
local function triggerBotLoop()
    while H.alive and task.wait(0.01) do
        if Config.TriggerBot_Enabled and triggerBotActive then
            local target = getClosestTarget()
            if target then
                local char = target.Character
                local part = char and getAimPart(char)
                if part then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    local mousePos = getAimOrigin()
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
                    if onScreen and distance < 15 then
                        pcall(function()
                            if isMobile() then
                                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                                if tool then tool:Activate(); task.wait(0.05); tool:Deactivate(); return end
                            end
                            local vim = game:GetService("VirtualInputManager")
                            vim:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, true, game, 1)
                            task.wait(0.05)
                            vim:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, false, game, 1)
                        end)
                    end
                end
            end
        end
    end
end
task.spawn(triggerBotLoop)
local noclipEnabled = false
local sprintEnabled = false
local stickyWallsEnabled = false
local stickyAttachment, stickyForce = nil, nil
local doubleJumpEnabled = false
local airJumpsLeft = 0
local function toggleStickyWalls(state)
    stickyWallsEnabled = state
    if stickyForce then stickyForce:Destroy(); stickyForce = nil end
    if stickyAttachment then stickyAttachment:Destroy(); stickyAttachment = nil end
    if not state then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    stickyAttachment = Instance.new("Attachment")
    stickyAttachment.Parent = hrp
    stickyForce = Instance.new("VectorForce")
    stickyForce.Attachment0 = stickyAttachment
    stickyForce.Force = Vector3.new(0, 0, 0)
    stickyForce.ApplyAtCenterOfMass = true
    stickyForce.Parent = hrp
end
local function setupDoubleJump(hum)
    bind(hum.StateChanged, function(_, newState)
        if newState == Enum.HumanoidStateType.Landed or newState == Enum.HumanoidStateType.Running or newState == Enum.HumanoidStateType.Climbing then
            airJumpsLeft = 0
        end
    end)
end
if LocalPlayer.Character then
    local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then setupDoubleJump(hum) end
end
bind(LocalPlayer.CharacterAdded, function(char)
    local hum = char:WaitForChild("Humanoid")
    setupDoubleJump(hum)
    stickyAttachment, stickyForce = nil, nil
    if stickyWallsEnabled then
        char:WaitForChild("HumanoidRootPart")
        toggleStickyWalls(true)
    end
end)
bind(UserInputService.InputBegan, function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Space and doubleJumpEnabled then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hum and hrp then
                local state = hum:GetState()
                if state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping then
                    if airJumpsLeft < 1 then
                        airJumpsLeft = airJumpsLeft + 1
                        hum:ChangeState(Enum.HumanoidStateType.Jumping)
                        task.wait(0.05)
                        hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, Config.DoubleJump_Force, hrp.AssemblyLinearVelocity.Z)
                    end
                end
            end
        end
    end
end)
bind(UserInputService.InputBegan, function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.LeftShift and sprintEnabled then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = Config.SprintSpeed end
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input.KeyCode == Enum.KeyCode.LeftShift and sprintEnabled then
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 13 end
    end
end)
bind(RunService.Heartbeat, function()
    if not stickyWallsEnabled or not stickyForce or not stickyForce.Parent then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {char}
    local directions = {
        Camera.CFrame.LookVector,
        -Camera.CFrame.LookVector,
        Camera.CFrame.RightVector,
        -Camera.CFrame.RightVector
    }
    local appliedForce = Vector3.new(0, 0, 0)
    for _, dir in ipairs(directions) do
        local result = workspace:Raycast(hrp.Position, dir * 4, rayParams)
        if result then
            appliedForce = -result.Normal * Config.StickyWalls_Strength
            break
        end
    end
    stickyForce.Force = appliedForce
end)
local COLOR_PRESETS = {
    White = C(255, 255, 255), Red = C(255, 60, 60), Green = C(60, 255, 60), Cyan = C(0, 255, 255),
    Yellow = C(255, 230, 0), Pink = C(255, 60, 150), Orange = C(255, 140, 0), Purple = C(170, 80, 255),
}
local COLOR_NAMES = { "White", "Red", "Green", "Cyan", "Yellow", "Pink", "Orange", "Purple" }
local ORIGIN_OPTIONS = { "Tool Muzzle", "Right Hand", "Head", "Camera Offset" }
local STYLE_OPTIONS = { "Solid", "Dashed", "Taper", "Comet" }
local COLORMODE_OPTIONS = { "Static", "Rainbow", "Hit/Miss" }
local activeTracers = {}
local firing = false
local lastShot = 0
local tracerHue = 0
local function presetColor(name) return COLOR_PRESETS[name] or COLOR_PRESETS.White end
local function getTracerOrigin()
    local function camOffset() return Camera.CFrame:PointToWorldSpace(Vector3.new(1.1, -0.9, -1.5)) end
    local char = LocalPlayer.Character
    if not char then return camOffset() end
    local mode = Config.BulletTracers_Origin
    if mode == "Tool Muzzle" then
        local tool = char:FindFirstChildOfClass("Tool")
        local part = tool and (tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true))
        if part then return part.Position end
        mode = "Right Hand"
    end
    if mode == "Right Hand" then
        local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
        if hand then return hand.Position end
        mode = "Head"
    end
    if mode == "Head" then
        local head = char:FindFirstChild("Head")
        if head then return head.Position end
    end
    return camOffset()
end
local function ownerPlayer(inst)
    local m = inst
    while m and m ~= workspace do
        if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then
            return Players:GetPlayerFromCharacter(m)
        end
        m = m.Parent
    end
    return nil
end
local function removeTracer(t)
    for _, l in ipairs(t.lines) do l:Remove() end
    t.marker:Remove()
end
local function clearTracers()
    for i = #activeTracers, 1, -1 do removeTracer(activeTracers[i]); activeTracers[i] = nil end
end
local function fireTracer()
    local char = LocalPlayer.Character
    if not char then return end
    local mouse = getAimOrigin()
    local ray = Camera:ViewportPointToRay(mouse.X, mouse.Y)
    local dir = ray.Direction.Unit
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filter = { char }
    local hum = char:FindFirstChildOfClass("Humanoid")
    local veh = hum and getVehicle(char, hum)
    if veh then table.insert(filter, veh) end
    params.FilterDescendantsInstances = filter
    params.IgnoreWater = true
    local range = Config.BulletTracers_Range
    local result = workspace:Raycast(ray.Origin, dir * range, params)
    local target = result and result.Position or (ray.Origin + dir * range)
    local hitPlayer = result ~= nil and ownerPlayer(result.Instance) ~= nil
    local origin = getTracerOrigin()
    local dist = (target - origin).Magnitude
    if dist < 1 then return end
    local color
    local mode = Config.BulletTracers_ColorMode
    if mode == "Rainbow" then
        tracerHue = (tracerHue + 0.07) % 1
        color = Color3.fromHSV(tracerHue, 1, 1)
    elseif mode == "Hit/Miss" then
        color = hitPlayer and presetColor(Config.BulletTracers_HitColor) or presetColor(Config.BulletTracers_MissColor)
    else
        color = presetColor(Config.BulletTracers_Color)
    end
    while #activeTracers >= math.floor(Config.BulletTracers_Max) do
        removeTracer(table.remove(activeTracers, 1))
    end
    local style = Config.BulletTracers_Style
    local segs = (style == "Solid") and 1 or math.floor(Config.BulletTracers_Segments)
    local lines = {}
    for i = 1, segs do
        local l = newDrawing("Line")
        l.Visible = false
        l.Transparency = 1
        lines[i] = l
    end
    local marker = newDrawing("Circle")
    marker.Visible = false
    marker.Filled = false
    marker.NumSides = 16
    marker.Thickness = 1.5
    marker.Transparency = 1
    table.insert(activeTracers, {
        origin = origin, target = target, unit = (target - origin) / dist, dist = dist,
        born = tick(), color = color, style = style, lines = lines, marker = marker, hit = result ~= nil,
    })
end
local function tryShoot()
    if not Config.BulletTracers_Enabled then return end
    if Config.BulletTracers_OnlyADS and not aiming then return end
    local now = tick()
    if now - lastShot < Config.BulletTracers_Interval then return end
    lastShot = now
    pcall(fireTracer)
end
bind(UserInputService.InputBegan, function(input, gp)
    if gp then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        firing = true
        tryShoot()
    end
end)
bind(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then firing = false end
end)
local function projectSeg(cf, a, b)
    local ca, cb = cf:PointToObjectSpace(a), cf:PointToObjectSpace(b)
    local near = -0.1
    if ca.Z > near and cb.Z > near then return nil end
    if ca.Z > near then ca = ca:Lerp(cb, (near - ca.Z) / (cb.Z - ca.Z))
    elseif cb.Z > near then cb = cb:Lerp(ca, (near - cb.Z) / (ca.Z - cb.Z)) end
    local sa = Camera:WorldToViewportPoint(cf:PointToWorldSpace(ca))
    local sb = Camera:WorldToViewportPoint(cf:PointToWorldSpace(cb))
    return Vector2.new(sa.X, sa.Y), Vector2.new(sb.X, sb.Y)
end
local function updateBulletTracers()
    if not Config.BulletTracers_Enabled then
        if #activeTracers > 0 then clearTracers() end
        return
    end
    if firing then tryShoot() end
    local now = tick()
    local cf = Camera.CFrame
    local life = math.max(Config.BulletTracers_Lifetime, 0.05)
    for i = #activeTracers, 1, -1 do
        local t = activeTracers[i]
        local age = now - t.born
        if age >= life then
            removeTracer(t)
            table.remove(activeTracers, i)
        else
            local headD, tailD = t.dist, 0
            if Config.BulletTracers_Travel then
                local travelled = Config.BulletTracers_Speed * age
                headD = math.min(t.dist, travelled)
                tailD = math.min(t.dist, math.max(0, travelled - Config.BulletTracers_TrailLength))
            end
            local fade = Config.BulletTracers_Fade and (1 - age / life) or 1
            local p0 = t.origin + t.unit * tailD
            local p1 = t.origin + t.unit * headD
            local alive = (headD - tailD) > 0.01
            local n = #t.lines
            local thick = Config.BulletTracers_Thickness
            for s = 1, n do
                local line = t.lines[s]
                local f0, f1 = (s - 1) / n, s / n
                local show, alpha, w = alive, fade, thick
                if t.style == "Dashed" then
                    show = show and (s % 2 == 1)
                elseif t.style == "Taper" then
                    w = math.max(0.5, thick * (0.2 + 0.8 * f1))
                elseif t.style == "Comet" then
                    alpha = fade * f1
                end
                if show then
                    local a, b = projectSeg(cf, p0:Lerp(p1, f0), p0:Lerp(p1, f1))
                    if a then
                        line.From = a; line.To = b
                        line.Color = t.color
                        line.Thickness = w
                        line.Transparency = math.max(alpha, 0.02)
                        line.Visible = true
                    else line.Visible = false end
                else line.Visible = false end
            end
            local m = t.marker
            if Config.BulletTracers_Marker and t.hit and headD >= t.dist - 0.01 then
                local sp, on = Camera:WorldToViewportPoint(t.target)
                if on and sp.Z > 0 then
                    m.Position = Vector2.new(sp.X, sp.Y)
                    m.Radius = Config.BulletTracers_MarkerSize
                    m.Color = t.color
                    m.Transparency = math.max(fade, 0.02)
                    m.Visible = true
                else m.Visible = false end
            else m.Visible = false end
        end
    end
end
local hookedTools = setmetatable({}, { __mode = "k" })
local function hookTool(tool)
    if not tool:IsA("Tool") or hookedTools[tool] then return end
    hookedTools[tool] = true
    bind(tool.Activated, function() firing = true; tryShoot() end)
    bind(tool.Deactivated, function() firing = false end)
end
local function hookCharacterTools(char)
    for _, c in ipairs(char:GetChildren()) do hookTool(c) end
    bind(char.ChildAdded, hookTool)
end
if LocalPlayer.Character then hookCharacterTools(LocalPlayer.Character) end
bind(LocalPlayer.CharacterAdded, hookCharacterTools)
local carKeys = { nitro = Enum.KeyCode.LeftShift }
local function setNitroKey(name)
    local ok, k = pcall(function() return Enum.KeyCode[name] end)
    if ok and k then carKeys.nitro = k end
end
setNitroKey(Config.CarNitro_Key)
local nitroHeld = false
local CAR_SPEED_CAP = 140
local NITRO_ACCEL_CAP = 140
local ncParts, ncTick, lastUnflip = {}, 0, 0
local function getDrivenCar()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat or not seat:IsA("VehicleSeat") then return nil end
    local cars = workspace:FindFirstChild("Cars")
    local cur = seat
    while cur and cur ~= workspace do
        if cars and cur.Parent == cars then return cur, seat end
        cur = cur.Parent
    end
    return seat:FindFirstAncestorOfClass("Model"), seat
end
local function getMyCar()
    local car = getDrivenCar()
    if car then return car end
    local cars = workspace:FindFirstChild("Cars")
    if cars then
        for _, c in ipairs(cars:GetChildren()) do
            if c:GetAttribute("RROwnerId") == LocalPlayer.UserId then return c end
        end
    end
    return nil
end
local function unflipCar(car)
    local pivot = car:GetPivot()
    local look = pivot.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.1 then
        local up = pivot.UpVector
        flat = Vector3.new(up.X, 0, up.Z)
    end
    if flat.Magnitude < 0.1 then flat = Vector3.new(0, 0, -1) end
    local pos = pivot.Position + Vector3.new(0, 3, 0)
    car:PivotTo(CFrame.lookAt(pos, pos + flat.Unit))
    for _, d in ipairs(car:GetDescendants()) do
        if d:IsA("BasePart") then
            d.AssemblyLinearVelocity = Vector3.zero
            d.AssemblyAngularVelocity = Vector3.zero
        end
    end
end
local function restoreCarCollision()
    for p in pairs(ncParts) do if p.Parent then p.CanCollide = true end end
    ncParts = {}
end
bind(RunService.Heartbeat, function(dt)
    local car, seat = getDrivenCar()
    if not car or not seat then
        if next(ncParts) then restoreCarCollision() end
        return
    end
    if Config.CarNoclip_Enabled then
        local now = tick()
        if now - ncTick > 0.2 then
            ncTick = now
            for _, d in ipairs(car:GetDescendants()) do
                if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false; ncParts[d] = true end
            end
        end
    elseif next(ncParts) then
        restoreCarCollision()
    end
    if Config.CarStabilizer_Enabled and car:GetPivot().UpVector.Y < 0.35 and tick() - lastUnflip > 2 then
        lastUnflip = tick()
        unflipCar(car)
        return
    end
    local root = seat.AssemblyRootPart or car.PrimaryPart
    if not root then return end
    local vel = root.AssemblyLinearVelocity
    local flat = Vector3.new(vel.X, 0, vel.Z)
    local speed = flat.Magnitude
    local thr = seat.ThrottleFloat
    local look = seat.CFrame.LookVector
    local fwd = Vector3.new(look.X, 0, look.Z)
    fwd = fwd.Magnitude > 0.05 and fwd.Unit or Vector3.new(0, 0, -1)
    local dir = fwd
    if speed > 8 and flat.Unit:Dot(fwd) > 0 then dir = flat.Unit end
    local topSpeed = math.min(Config.CarMod_TopSpeed, CAR_SPEED_CAP)
    local nitroMax = math.min(Config.CarNitro_MaxSpeed, CAR_SPEED_CAP)
    local newVel, changed = vel, false
    if thr > 0.05 then
        if Config.CarMod_Enabled and speed < topSpeed then
            local a = math.min(Config.CarMod_Accel * thr * dt, topSpeed - speed)
            newVel = newVel + dir * a
            changed = true
        end
        if Config.CarNitro_Enabled and nitroHeld and speed < nitroMax then
            local a = math.min(math.min(Config.CarNitro_Accel, NITRO_ACCEL_CAP) * dt, nitroMax - speed)
            newVel = newVel + dir * a
            changed = true
        end
    end
    if changed then root.AssemblyLinearVelocity = newVel end
end)
bind(UserInputService.InputBegan, function(input, gp)
    if gp then return end
    if input.KeyCode == carKeys.nitro then nitroHeld = true end
end)
bind(UserInputService.InputEnded, function(input)
    if input.KeyCode == carKeys.nitro then nitroHeld = false end
end)
local promptOrig = setmetatable({}, { __mode = "k" })
local function tunePrompt(p)
    if not p:IsA("ProximityPrompt") then return end
    local o = promptOrig[p]
    if not o then
        o = { p.MaxActivationDistance, p.HoldDuration }
        promptOrig[p] = o
    end
    p.MaxActivationDistance = o[1] * Config.Prompt_ReachMult
    p.HoldDuration = Config.Prompt_Instant and 0 or o[2]
end
local function retuneAllPrompts()
    task.spawn(function()
        local n = 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") then pcall(tunePrompt, d) end
            n = n + 1
            if n % 500 == 0 then task.wait() end
        end
    end)
end
bind(workspace.DescendantAdded, function(d)
    if d:IsA("ProximityPrompt") and (Config.Prompt_Instant or Config.Prompt_ReachMult ~= 1) then
        task.defer(function() pcall(tunePrompt, d) end)
    end
end)
local mobileGui = Instance.new("ScreenGui")
mobileGui.Name = "\0RRM"
mobileGui.ResetOnSpawn = false
mobileGui.IgnoreGuiInset = true
mobileGui.Enabled = false
pcall(function() mobileGui.DisplayOrder = 998 end)
mobileGui.Parent = guiParent()
local function mobBtn(text, pos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(62, 62)
    b.Position = pos
    b.BackgroundColor3 = C(25, 25, 30)
    b.BackgroundTransparency = 0.25
    b.Text = text
    b.TextColor3 = C(240, 240, 242)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    local cr = Instance.new("UICorner")
    cr.CornerRadius = UDim.new(1, 0)
    cr.Parent = b
    b.Parent = mobileGui
    return b
end
local aimBtn = mobBtn("AIM", UDim2.new(1, -150, 0.45, 0))
local nitroBtn = mobBtn("NITRO", UDim2.new(1, -150, 0.45, 70))
local menuBtn = mobBtn("MENU", UDim2.new(0, 12, 0.3, 0))
bind(aimBtn.Activated, function()
    aiming = not aiming
    lockedTarget = nil
    aimBtn.BackgroundColor3 = aiming and C(30, 160, 90) or C(25, 25, 30)
end)
local function isPress(i)
    return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end
bind(nitroBtn.InputBegan, function(i)
    if isPress(i) then nitroHeld = true; nitroBtn.BackgroundColor3 = C(200, 90, 20) end
end)
bind(nitroBtn.InputEnded, function(i)
    if isPress(i) then nitroHeld = false; nitroBtn.BackgroundColor3 = C(25, 25, 30) end
end)
bind(menuBtn.Activated, function()
    pcall(function() if Window then Window:Toggle() end end)
end)
task.spawn(function()
    while H.alive and task.wait(1) do
        mobileGui.Enabled = Config.Mobile_ShowButtons and isMobile()
    end
end)
local profileSlot = "Default"
local function dumpTargetFlags()
    local best, bd = nil, math.huge
    local origin = getAimOrigin()
    for _, p in ipairs(Players:GetPlayers()) do
        local hrp = p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            local sp, on = Camera:WorldToViewportPoint(hrp.Position)
            if on and sp.Z > 0 then
                local d = (Vector2.new(sp.X, sp.Y) - origin).Magnitude
                if d < bd then best, bd = p, d end
            end
        end
    end
    if not best then return "No player on screen. Aim at one first." end
    local char = best.Character
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return "Target has no Humanoid." end
    local out = {}
    local function add(s) out[#out + 1] = s end
    local down, why = isDowned(char, hum)
    add("player=" .. best.Name .. " downedResult=" .. tostring(down) .. " why=" .. tostring(why))
    local hrp = char:FindFirstChild("HumanoidRootPart")
    add(string.format("health=%.1f/%.1f state=%s upY=%.2f", hum.Health, hum.MaxHealth, tostring(hum:GetState()), hrp and hrp.CFrame.UpVector.Y or 0))
    local function flags(inst, label)
        local list = {}
        for k, v in pairs(inst:GetAttributes()) do list[#list + 1] = tostring(k) .. "=" .. tostring(v) end
        table.sort(list)
        add(label .. " attrs: " .. (#list > 0 and table.concat(list, ", ") or "none"))
        add(label .. " tags: " .. table.concat(CollectionService:GetTags(inst), ", "))
    end
    flags(char, "char"); flags(hum, "hum"); flags(best, "player")
    local vals = {}
    for _, root in ipairs({ char, hum }) do
        for _, c in ipairs(root:GetChildren()) do
            if c:IsA("ValueBase") then
                local ok, v = pcall(function() return c.Value end)
                vals[#vals + 1] = root.Name .. "/" .. c.Name .. "=" .. tostring(ok and v or "?")
            end
        end
    end
    add("values: " .. (#vals > 0 and table.concat(vals, ", ") or "none"))
    local anims = {}
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, t in ipairs(animator:GetPlayingAnimationTracks()) do anims[#anims + 1] = t.Name end
    end
    add("anims: " .. (#anims > 0 and table.concat(anims, ", ") or "none"))
    local kids = {}
    for _, c in ipairs(char:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName .. "]" end
    add("char children: " .. table.concat(kids, ", "))
    return table.concat(out, "\n")
end
task.spawn(function()
    while H.alive and task.wait(30) do
        if Config.Cfg_AutoSave then saveConfig() end
    end
end)
local function applyConfigSideEffects()
    setNitroKey(Config.CarNitro_Key)
    retuneAllPrompts()
end
local crossSpinAngle = 0
local rgbHue = 0
local fovApplied, fovOriginal = false, nil
bind(RunService.RenderStepped, function(dt)
    Camera = workspace.CurrentCamera
    if not Camera then return end
    if Config.Misc_FOV_Enabled then
        if not fovApplied then fovApplied = true; fovOriginal = Camera.FieldOfView end
        Camera.FieldOfView = Config.Misc_FOV
    elseif fovApplied then
        fovApplied = false
        Camera.FieldOfView = fovOriginal or 70
    end
    stretchBase = nil
    if Config.Misc_Stretch_Enabled then
        stretchBase = Camera.CFrame
        Camera.CFrame = stretchBase * stretchMatrix()
    end
    if Config.FOVCircle_Enabled and Config.Aimbot_Enabled then
        local fovPos = getAimOrigin()
        fovOutline.Position = fovPos
        fovOutline.Radius = Config.Aimbot_FOV
        fovOutline.Visible = true
        fovCircle.Position = fovPos
        fovCircle.Radius = Config.Aimbot_FOV
        fovCircle.Visible = true
    else
        fovOutline.Visible = false
        fovCircle.Visible = false
    end
    if Config.Crosshair_Enabled then
        local m = getAimOrigin()
        local cx, cy = m.X, m.Y
        crossSpinAngle = crossSpinAngle + Config.Crosshair_Spin * dt
        local currentColor = Config.Crosshair_Color
        if Config.Crosshair_RGB then
            rgbHue = (rgbHue + dt * 0.5) % 1
            currentColor = Color3.fromHSV(rgbHue, 1, 1)
        end
        local gap, length, thickness = Config.Crosshair_Gap, Config.Crosshair_Length, Config.Crosshair_Thickness
        local visibleLines = 4
        if Config.Crosshair_Preset == "Dot" then
            gap = 0; length = 2; thickness = 4
        elseif Config.Crosshair_Preset == "X" then
            gap = 5; length = 10; thickness = 2
        elseif Config.Crosshair_Preset == "Circle" then
            visibleLines = 8
        end
        for i = 1, 8 do
            local line = crossLines[i]
            if i > visibleLines then
                line.Visible = false
                continue
            end
            line.Visible = true
            line.Color = currentColor
            line.Thickness = thickness
            local angle
            if Config.Crosshair_Preset == "X" then
                angle = (i - 1) * math.pi / 2 + math.pi / 4 + crossSpinAngle
            elseif Config.Crosshair_Preset == "Circle" then
                angle = (i - 1) * math.pi / 4 + crossSpinAngle
            else
                angle = (i - 1) * math.pi / 2 + crossSpinAngle
            end
            local dirX, dirY = math.cos(angle), math.sin(angle)
            line.From = Vector2.new(cx + dirX * gap, cy + dirY * gap)
            line.To = Vector2.new(cx + dirX * (gap + length), cy + dirY * (gap + length))
        end
    else
        for i = 1, 8 do crossLines[i].Visible = false end
    end
    for player, box in pairs(boxes) do
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if playerChams[player] then playerChams[player].Enabled = false end
        local active = Config.ESP_Enabled and isEnemy(player) and char and hum and hum.Health > 0
        if active and Config.ESP_MaxDistance then
            local mr = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local tr = char and char:FindFirstChild("HumanoidRootPart")
            if mr and tr then
                if (mr.Position - tr.Position).Magnitude > Config.ESP_MaxDistance then active = false end
            end
        end
        if active then
            local topLeft, size, centerTop = getCharacterBounds(char)
            if topLeft and size then
                local head = char:FindFirstChild("Head")
                local visible = head and isPartVisible(head) or false
                local currentColor = visible and Config.ESP_VisibleColor or Config.ESP_HiddenColor
                box.Position = topLeft; box.Size = size; box.Color = currentColor; box.Thickness = Config.ESP_Thickness; box.Visible = true
                local tag = nametags[player]
                if tag then
                    if Config.Nametags_Enabled then
                        local text = player.Name
                        if Config.Nametags_ShowDistance and LocalPlayer.Character then
                            local mr = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            local tr = char:FindFirstChild("HumanoidRootPart")
                            if mr and tr then text = text .. "  [" .. math.floor((mr.Position - tr.Position).Magnitude) .. "m]" end
                        end
                        tag.Text = text; tag.Size = Config.Nametags_TextSize; tag.Position = Vector2.new(centerTop.X, topLeft.Y - (Config.Nametags_TextSize + 6))
                        local color
                        if Config.Nametags_ColorMode == "Role" then color = getPlayerRoleColor(player)
                        elseif Config.Nametags_ColorMode == "Team" then color = (player.Team and player.Team.TeamColor and player.Team.TeamColor.Color) or Color3.new(1, 1, 1)
                        elseif Config.Nametags_ColorMode == "ESP" then color = box.Color
                        else color = Config.Nametags_StaticColor end
                        tag.Color = color; tag.Visible = true
                    else tag.Visible = false end
                end
                local tr = tracers[player]
                if tr then
                    if Config.Tracers_Enabled then
                        local ml = getAimOrigin()
                        local from = Config.Tracers_FromMouse and Vector2.new(ml.X, ml.Y) or Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                        tr.From = from; tr.To = centerTop; tr.Color = currentColor; tr.Visible = true
                    else tr.Visible = false end
                end
                local hb = healthBars[player]
                if hb then
                    if Config.HealthBar_Enabled then
                        local hx = topLeft.X - Config.HealthBar_Offset - Config.HealthBar_Width
                        local bw, bh = Config.HealthBar_Width, size.Y
                        local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        hb.bg.Position = Vector2.new(hx, topLeft.Y); hb.bg.Size = Vector2.new(bw, bh); hb.bg.Visible = true
                        hb.fill.Position = Vector2.new(hx, topLeft.Y + bh * (1 - ratio)); hb.fill.Size = Vector2.new(bw, bh * ratio)
                        hb.fill.Color = C(math.floor(255 * (1 - ratio)), math.floor(255 * ratio), 60); hb.fill.Visible = true
                        if Config.HealthBar_ShowArmor then
                            local armor = char:GetAttribute("Armor") or char:GetAttribute("Shield")
                            if type(armor) == "number" and armor > 0 then
                                local ar = math.clamp(armor / 100, 0, 1)
                                hb.armor.Position = Vector2.new(hx - bw - 1, topLeft.Y + bh * (1 - ar)); hb.armor.Size = Vector2.new(bw, bh * ar); hb.armor.Visible = true
                            else hb.armor.Visible = false end
                        else hb.armor.Visible = false end
                    else hb.bg.Visible = false; hb.fill.Visible = false; hb.armor.Visible = false end
                end
                if skeletons[player] then updateSkeleton(char, skeletons[player], Config.Skeleton_Enabled and visible, currentColor) end
                if Config.Chams_Enabled then
                    local cham = playerChams[player]
                    if not cham then cham = createChams(); playerChams[player] = cham end
                    cham.Adornee = char
                    cham.FillColor = currentColor
                    cham.OutlineColor = currentColor
                    cham.FillTransparency = Config.Chams_FillTransparency
                    cham.OutlineTransparency = Config.Chams_OutlineTransparency
                    cham.Enabled = true
                end
            else
                box.Visible = false
                if nametags[player] then nametags[player].Visible = false end
                if tracers[player] then tracers[player].Visible = false end
                if healthBars[player] then healthBars[player].bg.Visible = false; healthBars[player].fill.Visible = false; healthBars[player].armor.Visible = false end
                if skeletons[player] then for _, l in pairs(skeletons[player]) do l.Visible = false end end
            end
        else
            box.Visible = false
            if nametags[player] then nametags[player].Visible = false end
            if tracers[player] then tracers[player].Visible = false end
            if healthBars[player] then healthBars[player].bg.Visible = false; healthBars[player].fill.Visible = false; healthBars[player].armor.Visible = false end
            if skeletons[player] then for _, l in pairs(skeletons[player]) do l.Visible = false end end
        end
    end
    pcall(updateObjectESP)
    pcall(updateBulletTracers)
    if Config.Aimbot_Enabled and (aiming or (Config.Mobile_AutoAim and isMobile())) then
        if not lockedTarget then lockedTarget = getClosestTarget() end
        if lockedTarget then
            local char = lockedTarget.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not char or not hum or hum.Health <= 0 or (Config.Aimbot_IgnoreDowned and isDowned(char, hum)) then
                lockedTarget = nil
            else
                local part = getAimPart(char)
                if part then
                    local sp, on = Camera:WorldToViewportPoint(getAimPos(part))
                    local mouse = getAimOrigin()
                    local dist = on and (Vector2.new(sp.X, sp.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude or 9999
                    if not on or dist > Config.Aimbot_FOV * 1.5 then
                        lockedTarget = nil
                    else
                        aimAt(lockedTarget)
                    end
                else
                    lockedTarget = nil
                end
            end
        end
    end
    if noclipEnabled then
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and (part.Name == "LowerTorso" or part.Name == "HumanoidRootPart" or part.Name == "UpperTorso") then
                    part.CanCollide = false
                end
            end
        end
    end
end)
task.spawn(function()
    while H.alive and task.wait(0.1) do
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.JumpPower ~= Config.JumpPower then hum.JumpPower = Config.JumpPower end
    end
end)
local function BuildZentynalUI()

-- ═══ WINDOW ═══
Window = Hub.Create({ Game = "Rob Rush" })

-- ═══ UI HELPERS (state lives in Config, so Load / Reset can refresh every control) ═══
local Controls = {}
local function reg(get, ctrl)
    if ctrl then Controls[#Controls + 1] = { get = get, ctrl = ctrl } end
    return ctrl
end
local function refreshControls()
    for _, c in ipairs(Controls) do
        pcall(function() c.ctrl:Set(c.get(), true) end)
    end
end
local function toggle(sec, text, key, desc, cb)
    return reg(function() return Config[key] == true end, sec:Toggle({
        Text = text, Description = desc, Default = Config[key] == true,
        Callback = function(v)
            if type(v) ~= "boolean" then return end
            Config[key] = v
            if cb then pcall(cb, v) end
        end,
    }))
end
local function slider(sec, text, key, min, max, step, cb)
    return reg(function() return Config[key] end, sec:Slider({
        Text = text, Min = min, Max = max, Default = Config[key], Increment = step,
        Format = (step >= 1) and "%d" or "%s",
        Callback = function(v)
            v = tonumber(v)
            if not v then return end
            Config[key] = v
            if cb then pcall(cb, v) end
        end,
    }))
end
local function dropdown(sec, text, key, options, cb)
    return reg(function() return Config[key] end, sec:Dropdown({
        Text = text, Options = options, Default = Config[key],
        Callback = function(v)
            if type(v) ~= "string" then return end
            Config[key] = v
            if cb then pcall(cb, v) end
        end,
    }))
end
local function color(sec, text, key, cb)
    return reg(function() return Config[key] end, sec:ColorPicker({
        Text = text, Default = Config[key],
        Callback = function(c)
            if typeof(c) ~= "Color3" then return end
            Config[key] = c
            if cb then pcall(cb, c) end
        end,
    }))
end

-- ═══ TABS ═══
Window:AddGroup("Rob Rush")
local VisualsTab   = Window:AddTab("Visuals", "Visuals")
local AimbotTab    = Window:AddTab("Aimbot", "Combat")
local BulletsTab   = Window:AddTab("Bullets", "Weapon")
local CarTab       = Window:AddTab("Car", "Movement")
local MovementTab  = Window:AddTab("Movement", "Movement")
local CrosshairTab = Window:AddTab("Crosshair", "Aim")
local ConfigTab    = Window:AddTab("Config", "Config")

-- Visuals
local espSec = VisualsTab:Section("Player ESP", "Left")
toggle(espSec, "ESP enabled", "ESP_Enabled")
slider(espSec, "Max distance", "ESP_MaxDistance", 100, 3000, 10)
slider(espSec, "Box thickness", "ESP_Thickness", 1, 5, 0.5)
toggle(espSec, "Team check", "TeamCheck_Enabled", "Hides players on your team.")
color(espSec, "Visible color", "ESP_VisibleColor")
color(espSec, "Hidden color", "ESP_HiddenColor")

local tagSec = VisualsTab:Section("Nametags", "Right")
toggle(tagSec, "Nametags", "Nametags_Enabled")
toggle(tagSec, "Show distance", "Nametags_ShowDistance")
slider(tagSec, "Text size", "Nametags_TextSize", 10, 24, 1)
dropdown(tagSec, "Color mode", "Nametags_ColorMode", { "Role", "Team", "Static", "ESP" })
color(tagSec, "Static color", "Nametags_StaticColor")

local otherSec = VisualsTab:Section("Other visuals", "Left")
toggle(otherSec, "Tracers", "Tracers_Enabled")
toggle(otherSec, "Health bar", "HealthBar_Enabled")
toggle(otherSec, "Skeleton", "Skeleton_Enabled")
toggle(otherSec, "Player chams", "Chams_Enabled")
slider(otherSec, "Chams fill transparency", "Chams_FillTransparency", 0, 1, 0.05)

local camSec = VisualsTab:Section("Camera", "Left")
toggle(camSec, "FOV changer", "Misc_FOV_Enabled")
slider(camSec, "Camera FOV", "Misc_FOV", 30, 120, 1)
toggle(camSec, "Stretch res", "Misc_Stretch_Enabled")
slider(camSec, "Stretch amount (lower = wider)", "Misc_StretchY", 0.3, 1, 0.01)

local objSec = VisualsTab:Section("Object ESP", "Right")
toggle(objSec, "Show boxes", "ItemBoxes_Enabled")
toggle(objSec, "Show names", "ItemNames_Enabled")
toggle(objSec, "Show chams", "ItemChams_Enabled")
slider(objSec, "Item max distance", "ItemMaxDistance", 50, 1000, 10)
dropdown(objSec, "Item font", "ItemFont", { "Plex", "UI", "System", "Monospace" })
toggle(objSec, "Car ESP", "CarESP_Enabled")
toggle(objSec, "Death bag ESP", "DeathBagESP_Enabled")
toggle(objSec, "Cargo ESP", "CargoESP_Enabled")
toggle(objSec, "Safe ESP", "SafeESP_Enabled")
toggle(objSec, "Loot node ESP", "LootNodeESP_Enabled")
toggle(objSec, "Cash pile ESP", "CashPileESP_Enabled")
toggle(objSec, "Shop ESP", "ShopESP_Enabled")

-- Aimbot
local aimSec = AimbotTab:Section("Aimbot", "Left")
toggle(aimSec, "Aimbot", "Aimbot_Enabled")
slider(aimSec, "FOV", "Aimbot_FOV", 50, 500, 5)
slider(aimSec, "Smoothness", "Aimbot_Smoothness", 0, 0.9, 0.01)
toggle(aimSec, "Wall check", "Aimbot_WallCheck")
toggle(aimSec, "Visible only", "Aimbot_VisibleOnly")
toggle(aimSec, "Show FOV circle", "FOVCircle_Enabled")

local targetSec = AimbotTab:Section("Targeting", "Right")
toggle(targetSec, "Ignore downed", "Aimbot_IgnoreDowned")
toggle(targetSec, "Downed: pose check", "Aimbot_DownedPose")
toggle(targetSec, "Target in cars", "Aimbot_TargetInCars")
toggle(targetSec, "Velocity prediction", "Aimbot_VelocityPrediction")
slider(targetSec, "Prediction amount", "Aimbot_PredictionAmount", 0, 0.2, 0.005)
targetSec:Button({ Text = "Copy target flags (debug)", Callback = function()
    local text = dumpTargetFlags()
    local fn = setclipboard or toclipboard
    if fn then
        pcall(fn, text)
        Notify("Debug", "Target flags copied.", "success")
    else
        Notify("Debug", "No clipboard function available.", "warn")
    end
end })

local trigSec = AimbotTab:Section("Trigger bot", "Left")
reg(function() return triggerBotActive end, trigSec:Toggle({
    Text = "Trigger bot", Description = "Fires when your crosshair is on an enemy's head. Needs the aimbot on.",
    Default = triggerBotActive,
    Callback = function(v)
        if type(v) ~= "boolean" then return end
        Config.TriggerBot_Enabled = v
        triggerBotActive = v
    end,
}))

local mobSec = AimbotTab:Section("Mobile", "Right")
dropdown(mobSec, "Mobile mode", "Mobile_Mode", { "Auto", "On", "Off" })
toggle(mobSec, "On-screen buttons", "Mobile_ShowButtons")
toggle(mobSec, "Auto aim (no AIM button)", "Mobile_AutoAim")
mobSec:Label("On mobile the FOV circle, crosshair and shots lock to screen center. Tap AIM to toggle the aimbot, MENU to open this window.")

-- Bullets
local btMain = BulletsTab:Section("Bullet tracers", "Left")
toggle(btMain, "Bullet tracers", "BulletTracers_Enabled")
dropdown(btMain, "Style", "BulletTracers_Style", STYLE_OPTIONS)
dropdown(btMain, "Origin", "BulletTracers_Origin", ORIGIN_OPTIONS)
slider(btMain, "Lifetime (s)", "BulletTracers_Lifetime", 0.1, 5, 0.1)
slider(btMain, "Thickness", "BulletTracers_Thickness", 1, 6, 0.5)
slider(btMain, "Segments (non-solid)", "BulletTracers_Segments", 4, 24, 1)
slider(btMain, "Max range", "BulletTracers_Range", 100, 3000, 10)
toggle(btMain, "Fade out", "BulletTracers_Fade")

local btColor = BulletsTab:Section("Colors and impact", "Right")
dropdown(btColor, "Color mode", "BulletTracers_ColorMode", COLORMODE_OPTIONS)
dropdown(btColor, "Static color", "BulletTracers_Color", COLOR_NAMES)
dropdown(btColor, "Hit color (player)", "BulletTracers_HitColor", COLOR_NAMES)
dropdown(btColor, "Miss color", "BulletTracers_MissColor", COLOR_NAMES)
toggle(btColor, "Impact marker", "BulletTracers_Marker")
slider(btColor, "Marker size", "BulletTracers_MarkerSize", 2, 20, 1)

local btAdv = BulletsTab:Section("Advanced", "Left")
toggle(btAdv, "Bullet travel animation", "BulletTracers_Travel")
slider(btAdv, "Travel speed (studs/s)", "BulletTracers_Speed", 200, 3000, 10)
slider(btAdv, "Trail length", "BulletTracers_TrailLength", 5, 150, 1)
slider(btAdv, "Fire interval (s)", "BulletTracers_Interval", 0.02, 0.5, 0.01)
slider(btAdv, "Max tracers", "BulletTracers_Max", 5, 50, 1)
toggle(btAdv, "Only while aiming (RMB)", "BulletTracers_OnlyADS")

-- Car
local carSpeed = CarTab:Section("Speed and nitro", "Left")
toggle(carSpeed, "Speed mod", "CarMod_Enabled")
slider(carSpeed, "Top speed (studs/s)", "CarMod_TopSpeed", 75, 140, 1)
toggle(carSpeed, "Nitro (hold key)", "CarNitro_Enabled")
slider(carSpeed, "Nitro acceleration", "CarNitro_Accel", 20, 140, 1)
slider(carSpeed, "Nitro max speed", "CarNitro_MaxSpeed", 100, 140, 1)
dropdown(carSpeed, "Nitro key", "CarNitro_Key", { "LeftShift", "LeftControl", "E", "Q", "F", "G", "C", "X", "V" }, function(v) setNitroKey(v) end)

local carPhys = CarTab:Section("Physics", "Right")
toggle(carPhys, "Car noclip", "CarNoclip_Enabled")
toggle(carPhys, "Auto unflip", "CarStabilizer_Enabled")
carPhys:Button({ Text = "Unflip car now", Callback = function()
    local car = getMyCar()
    if car then unflipCar(car) else Notify("Car", "No car found.", "warn") end
end })

local carEsp = CarTab:Section("Car ESP info", "Left")
toggle(carEsp, "Show owner / trunk", "CarESP_ShowInfo")
toggle(carEsp, "Only cars with loot", "CarESP_OnlyLoot")
toggle(carEsp, "Hide my car", "CarESP_HideOwn")
carEsp:Label("Turn on Car ESP in Visuals. Labels show car name, owner and trunk fill.")

local promptSec = CarTab:Section("Prompts", "Right")
toggle(promptSec, "Instant prompts", "Prompt_Instant", nil, function() retuneAllPrompts() end)
slider(promptSec, "Prompt reach (x)", "Prompt_ReachMult", 1, 3, 0.1, function() retuneAllPrompts() end)

-- Movement
local moveSec = MovementTab:Section("Movement mods", "Left")
local function setNoclip(state)
    noclipEnabled = state
    if state then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and (part.Name == "LowerTorso" or part.Name == "HumanoidRootPart" or part.Name == "UpperTorso") then
            part.CanCollide = true
        end
    end
end
reg(function() return noclipEnabled end, moveSec:Toggle({ Text = "Noclip", Default = noclipEnabled, Callback = function(v)
    if type(v) == "boolean" then setNoclip(v) end
end }))

local stickySec = MovementTab:Section("Sticky walls", "Left")
reg(function() return stickyWallsEnabled end, stickySec:Toggle({ Text = "Sticky walls", Description = "Spider-Man style wall climbing.", Default = stickyWallsEnabled, Callback = function(v)
    if type(v) == "boolean" then toggleStickyWalls(v) end
end }))
slider(stickySec, "Stick strength", "StickyWalls_Strength", 10, 200, 1)

local sprintSec = MovementTab:Section("Sprint", "Right")
reg(function() return sprintEnabled end, sprintSec:Toggle({ Text = "Shift sprint", Default = sprintEnabled, Callback = function(v)
    if type(v) == "boolean" then sprintEnabled = v end
end }))
slider(sprintSec, "Sprint speed", "SprintSpeed", 20, 100, 1)

local jumpSec = MovementTab:Section("Jump", "Right")
slider(jumpSec, "Jump power", "JumpPower", 19, 100, 1, function(v)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = v end
end)
reg(function() return doubleJumpEnabled end, jumpSec:Toggle({ Text = "Double jump", Default = doubleJumpEnabled, Callback = function(v)
    if type(v) ~= "boolean" then return end
    doubleJumpEnabled = v
    if not v then airJumpsLeft = 0 end
end }))
slider(jumpSec, "Double jump force", "DoubleJump_Force", 20, 100, 1)

-- Crosshair
local crossSec = CrosshairTab:Section("Custom crosshair", "Left")
toggle(crossSec, "Crosshair", "Crosshair_Enabled")
local CROSS_PRESETS = {
    Dot = { 0, 2, 4 }, X = { 5, 10, 2 }, Circle = { 8, 4, 2 }, Cross = { 5, 7, 1 },
}
dropdown(crossSec, "Preset", "Crosshair_Preset", { "Cross", "Dot", "X", "Circle" }, function(v)
    local p = CROSS_PRESETS[v]
    if not p then return end
    Config.Crosshair_Gap, Config.Crosshair_Length, Config.Crosshair_Thickness = p[1], p[2], p[3]
    refreshControls()
end)
slider(crossSec, "Gap size", "Crosshair_Gap", 0, 30, 1)
slider(crossSec, "Line length", "Crosshair_Length", 2, 20, 1)
slider(crossSec, "Spin speed", "Crosshair_Spin", 0, 10, 0.5)
slider(crossSec, "Thickness", "Crosshair_Thickness", 1, 5, 0.5)

local crossColor = CrosshairTab:Section("Color", "Right")
toggle(crossColor, "RGB mode", "Crosshair_RGB")
color(crossColor, "Crosshair color", "Crosshair_Color", function()
    Config.Crosshair_RGB = false
    refreshControls()
end)

-- Config
local cfgSec = ConfigTab:Section("Profiles", "Left")
local function slotFile(v)
    return (v == "Default") and "ZentynalRobRush.json" or ("ZentynalRobRush_" .. v:match("%d+") .. ".json")
end
cfgSec:Dropdown({
    Text = "Profile slot",
    Options = { "Default", "Slot 1", "Slot 2", "Slot 3", "Slot 4", "Slot 5" },
    Default = profileSlot,
    Callback = function(v)
        if type(v) ~= "string" then return end
        profileSlot = v
        CONFIG_FILE = slotFile(v)
        Notify("Config", "Profile: " .. v .. " (" .. CONFIG_FILE .. ")")
    end,
})
cfgSec:Button({ Text = "Save config", Callback = function()
    saveConfig()
    Notify("Config", "Saved to " .. CONFIG_FILE, "success")
end })
cfgSec:Button({ Text = "Load config", Callback = function()
    local exists = false
    pcall(function() exists = isfile(CONFIG_FILE) end)
    if not exists then Notify("Config", "No saved config in " .. CONFIG_FILE, "warn") return end
    loadConfig()
    applyConfigSideEffects()
    refreshControls()
    Notify("Config", "Loaded " .. CONFIG_FILE, "success")
end })
cfgSec:Button({ Text = "Reset to defaults", Callback = function()
    for k, v in pairs(DefaultConfig) do Config[k] = v end
    applyConfigSideEffects()
    refreshControls()
    Notify("Config", "Reset to defaults. Press Save to keep it.", "success")
end })
cfgSec:Button({ Text = "Delete saved config", Callback = function()
    local ok = pcall(function() delfile(CONFIG_FILE) end)
    Notify("Config", ok and ("Deleted " .. CONFIG_FILE) or "Could not delete (no file, or no delfile).", ok and "success" or "warn")
end })

local cfgOpts = ConfigTab:Section("Options", "Right")
toggle(cfgOpts, "Auto-save (every 30s)", "Cfg_AutoSave")
cfgOpts:Label("The Default slot loads automatically on execute.")

-- ═══ UNLOAD ═══
local function cleanup()
    if not H.alive then return end
    H.alive = false
    for _, c in ipairs(H.conns) do pcall(function() c:Disconnect() end) end
    pcall(clearTracers)
    for _, d in ipairs(H.drawings) do pcall(function() d.Visible = false d:Remove() end) end
    for _, i in ipairs(H.insts) do pcall(function() i:Destroy() end) end
    pcall(function() mobileGui:Destroy() end)
    pcall(setNoclip, false)
    pcall(toggleStickyWalls, false)
    if fovApplied then pcall(function() workspace.CurrentCamera.FieldOfView = fovOriginal or 70 end) end
    Config.Prompt_Instant, Config.Prompt_ReachMult = false, 1
    pcall(retuneAllPrompts)
end
function H.Unload()
    cleanup()
    pcall(function() Window:Destroy() end)
    if GENV.ZentynalRobRush == H then GENV.ZentynalRobRush = nil end
end

-- Settings tab (always last): theme, profile and Discord from the hub, plus script tools
local SettingsTab = Hub.AddSettings(Window)
if SettingsTab then
    local Script = SettingsTab:Section("Script", "Left")
    Script:Button({ Text = "Copy game ID", Callback = function()
        local fn = setclipboard or toclipboard
        if fn then pcall(fn, tostring(game.PlaceId)) Notify("Copied", "Game ID: " .. tostring(game.PlaceId), "success")
        else Notify("Game ID", tostring(game.PlaceId)) end
    end })
    Script:Button({ Text = "Rejoin server", Callback = function()
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end })
    Script:Button({ Text = "Unload script", Callback = function()
        H.Unload()
        print("[Zentynal] Unloaded.")
    end })
end

Notify("Zentynal", "Rob Rush loaded - RightShift = menu", "success")

end
BuildZentynalUI()
