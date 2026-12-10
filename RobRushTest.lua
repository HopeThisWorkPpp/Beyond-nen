-- Rob Rush  ESP + Aimlock + Rage  (Zentynal Hub)
local PlaceIds = { [134478737307892] = true }

local genv = (type(getgenv) == "function" and getgenv()) or _G

if type(genv.__RobRushStop) == "function" then
	pcall(genv.__RobRushStop)
	genv.__RobRushStop = nil
end

if not PlaceIds[game.PlaceId] then
	warn(("[Zentynal] Wrong game. This hub only runs in Rob Rush! (current PlaceId: %d)."):format(game.PlaceId))
	return
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local Hub = genv.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()

-- Connection tracking (disconnected on stop)
local connections = {}
local function track(connection)
	table.insert(connections, connection)
	return connection
end

local CONFIG = {
	ToggleKey = Enum.KeyCode.RightShift,
	DebugKey = Enum.KeyCode.RightControl,

	ESP = {
		Enabled = false, Players = true, Police = true, Criminals = true,
		Box = true, Fill = true, Health = true, Names = true, Distance = true, Glow = true,
		Color = Color3.fromRGB(255, 255, 255),
		PoliceColor = Color3.fromRGB(60, 140, 255),
		CriminalColor = Color3.fromRGB(255, 60, 60),
		MaxDistance = 1500,
	},

	Aim = {
		Enabled = false,
		Hold = "Right Mouse", -- Right Mouse / Left Mouse / Always
		Fov = 180, ShowFov = true, Smoothness = 70, MaxDistance = 500,
		VisibleCheck = true, Part = "Head", Prediction = false, PredictionTime = 100,
		Police = true, Criminals = true, Peaceful = false,
		HighlightTarget = true, TargetColor = Color3.fromRGB(255, 215, 90),
	},

	Rage = { Spin = false, SpinSpeed = 720, Trigger = false },

	Alerts = { Police = true, Criminals = true, Distance = 150 },

	Police = { Keywords = { "police", "cop", "swat" }, Tag = "Police" },

	Criminal = {
		Keywords = { "criminal", "prisoner", "inmate", "robber", "thief", "outlaw" },
		Tag = "Criminal",
		Flags = { "IsCriminal", "Criminal", "Wanted", "WantedLevel", "Bounty" },
	},

	SafeZone = {
		Keywords = { "safezone", "safe zone", "safe_zone", "peacezone", "peace zone", "greenzone" },
		Tag = "SafeZone",
		Flags = { "InSafeZone", "SafeZone", "InPeaceZone", "Peaceful" },
		VerticalPadding = 8,
	},

	UseNameColor = true,
	RoleAttributes = { "Role", "Team", "Job", "Status" },
	DefaultRole = "Peaceful",
}

-- Small instance helpers
local function create(className, props, children)
	local inst = Instance.new(className)
	for k, v in pairs(props or {}) do inst[k] = v end
	for _, child in ipairs(children or {}) do child.Parent = inst end
	return inst
end

local function corner(radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function stroke(color, thickness, transparency)
	return create("UIStroke", {
		Color = color, Thickness = thickness or 1, Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

-- ============================================================
-- ESP
-- ============================================================
local espGui = create("ScreenGui", {
    Name = "RobRushESP",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 50,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = PlayerGui,
})

local espLayer = create("CanvasGroup", {
    Name = "Layer",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    GroupTransparency = 1,
    Visible = false,
    Parent = espGui,
})

local espEntries = {}        -- [model] = entry
local highlightRefs = setmetatable({}, { __mode = "k" })
local nextTargetEntry = nil  -- currently aimed target entry

local function makeHighlight(model)
    local h = create("Highlight", {
        Adornee = model,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        FillTransparency = 1,
        OutlineTransparency = 1,
        Enabled = false,
        Parent = model,
    })
    highlightRefs[h] = true
    return h
end

-- Role detection helpers
local function containsKeyword(text, keywords)
    text = string.lower(text)
    for _, kw in ipairs(keywords or CONFIG.Police.Keywords) do
        if string.find(text, kw, 1, true) then
            return true
        end
    end
    return false
end

local function attributeRole(inst)
    if not inst then return nil end
    for _, attr in ipairs(CONFIG.RoleAttributes) do
        local v = inst:GetAttribute(attr)
        if type(v) == "string" then
            if containsKeyword(v, CONFIG.Police.Keywords) then return "Police" end
            if containsKeyword(v, CONFIG.Criminal.Keywords) then return "Criminal" end
        end
    end
    return nil
end

local function isPolice(model, player)
    if CollectionService:HasTag(model, CONFIG.Police.Tag) or model:GetAttribute("IsPolice") then
        return true
    end
    if attributeRole(model) == "Police" or attributeRole(player) == "Police" then
        return true
    end
    if player then
        if player:GetAttribute("IsPolice") then return true end
        return player.Team ~= nil and containsKeyword(player.Team.Name)
    end
    local node = model
    while node and node ~= workspace do
        if containsKeyword(node.Name) then return true end
        node = node.Parent
    end
    return false
end

local function truthy(v)
    if v == true then return true end
    if type(v) == "number" then return v > 0 end
    if type(v) == "string" then
        local s = string.lower(v)
        return s ~= "" and s ~= "false" and s ~= "0" and s ~= "none"
    end
    return false
end

local function hasAnyFlag(inst, flags)
    if not inst then return false end
    for _, flag in ipairs(flags) do
        if truthy(inst:GetAttribute(flag)) then return true end
    end
    return false
end

local function hasLeaderstatFlag(player, flags)
    if not player then return false end
    local leaderstats = player:FindFirstChild("leaderstats")
    for _, name in ipairs(flags) do
        local v = (leaderstats and leaderstats:FindFirstChild(name)) or player:FindFirstChild(name)
        if v and v:IsA("ValueBase") and truthy(v.Value) then
            return true
        end
    end
    return false
end

local function hasRoleFlags(model, player, flags)
    return hasAnyFlag(model, flags) or hasAnyFlag(player, flags) or hasLeaderstatFlag(player, flags)
end

local function isCriminal(model, player)
    if CollectionService:HasTag(model, CONFIG.Criminal.Tag) then return true end
    if attributeRole(model) == "Criminal" or attributeRole(player) == "Criminal" then return true end
    if hasRoleFlags(model, player, CONFIG.Criminal.Flags) then return true end
    return player ~= nil and player.Team ~= nil
        and containsKeyword(player.Team.Name, CONFIG.Criminal.Keywords)
end

-- Safe zones
local safeZoneParts = {}

local function collectParts(inst)
    if inst:IsA("BasePart") then
        safeZoneParts[inst] = true
    end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") then
            safeZoneParts[d] = true
        end
    end
end

local function registerSafeZone(inst)
    if inst:IsA("BasePart") then
        local node = inst
        while node and node ~= workspace do
            if containsKeyword(node.Name, CONFIG.SafeZone.Keywords) then
                safeZoneParts[inst] = true
            end
            node = node.Parent
        end
    elseif containsKeyword(inst.Name, CONFIG.SafeZone.Keywords) then
        collectParts(inst)
    end
end

task.spawn(function()
    local count = 0
    for _, d in ipairs(workspace:GetDescendants()) do
        registerSafeZone(d)
        count = count + 1
        if count % 3000 == 0 then
            task.wait()
        end
    end
    for _, inst in ipairs(CollectionService:GetTagged(CONFIG.SafeZone.Tag)) do
        collectParts(inst)
    end
end)

track(workspace.DescendantAdded:Connect(registerSafeZone))
track(CollectionService:GetInstanceAddedSignal(CONFIG.SafeZone.Tag):Connect(collectParts))

local function isInSafeZone(position)
    local padding = CONFIG.SafeZone.VerticalPadding
    for part in pairs(safeZoneParts) do
        if part.Parent then
            local localPos = part.CFrame:PointToObjectSpace(position)
            local half = part.Size * 0.5
            if math.abs(localPos.X) <= half.X
                and math.abs(localPos.Z) <= half.Z
                and math.abs(localPos.Y) <= half.Y + padding then
                return true
            end
        else
            safeZoneParts[part] = nil
        end
    end
    return false
end

local function isSafe(model, player, rootPart)
    if hasRoleFlags(model, player, CONFIG.SafeZone.Flags) then return true end
    return rootPart ~= nil and isInSafeZone(rootPart.Position)
end

-- Nametag color reading
local nametagCache = setmetatable({}, { __mode = "k" })

local function findNametag(model, player)
    local cached = nametagCache[model]
    if cached and cached:IsDescendantOf(model) then
        return cached
    end
    local exact, fallback
    local lowerName = player and string.lower(player.Name)
    local lowerDisplay = player and string.lower(player.DisplayName)
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("TextLabel") and d:FindFirstAncestorWhichIsA("BillboardGui") then
            local txt = string.lower(d.Text)
            if txt ~= "" then
                fallback = fallback or d
                if not player
                    or string.find(txt, lowerName, 1, true)
                    or string.find(txt, lowerDisplay, 1, true) then
                    exact = d
                    break
                end
            end
        end
    end
    local result = exact or fallback
    nametagCache[model] = result
    return result
end

local function colorToRole(color)
    local h, s, v = color:ToHSV()
    if s < 0.25 and v > 0.6 then
        return "Peaceful"
    end
    if s >= 0.4 and v >= 0.4 then
        if h <= 0.05 or h >= 0.94 then
            return "Criminal"
        end
        if h >= 0.5 and h <= 0.75 then
            return "Police"
        end
    end
    return nil
end

local function roleFromNameColor(model, player)
    local tag = findNametag(model, player)
    if tag then
        local role = colorToRole(tag.TextColor3)
        if role then return role end
    end
    if player and player.Team and not player.Neutral then
        return colorToRole(player.TeamColor.Color)
    end
    return nil
end

local function resolveRole(model, player, rootPart)
    if CONFIG.UseNameColor then
        local role = roleFromNameColor(model, player)
        if role then return role end
    end
    if isPolice(model, player) then return "Police" end
    if isSafe(model, player, rootPart) then return "Peaceful" end
    if isCriminal(model, player) then return "Criminal" end
    return CONFIG.DefaultRole
end

-- Debug dump
local function collectValues(inst, out)
    if not inst then return end
    for _, c in ipairs(inst:GetChildren()) do
        if c:IsA("ValueBase") then
            table.insert(out, c.Name .. "=" .. tostring(c.Value))
        end
    end
end

local function attrsToString(inst)
    if not inst then return "-" end
    local parts = {}
    for k, v in pairs(inst:GetAttributes()) do
        table.insert(parts, k .. "=" .. tostring(v))
    end
    return #parts > 0 and table.concat(parts, ", ") or "-"
end

local function dumpPlayer(label, player, character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local values = {}
    if player then
        collectValues(player:FindFirstChild("leaderstats"), values)
        collectValues(player, values)
    end
    print(string.format("[%s] team=%s | role=%s | safezone=%s",
        label,
        (player and player.Team and player.Team.Name) or "-",
        (root and resolveRole(character, player, root)) or "?",
        tostring(root ~= nil and isSafe(character, player, root))))
    local tag = character and findNametag(character, player)
    if tag then
        local c = tag.TextColor3
        print(string.format("    nametag: %s | color=%d,%d,%d -> %s",
            tag:GetFullName(),
            math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5),
            tostring(colorToRole(c))))
    else
        print("    nametag: not found")
    end
    print("    player attrs:    " .. attrsToString(player))
    print("    character attrs: " .. attrsToString(character))
    print("    values:          " .. (#values > 0 and table.concat(values, ", ") or "-"))
end

local function dumpAll()
    local count = 0
    for _ in pairs(safeZoneParts) do count = count + 1 end
    print("====== Rob Rush: roles ====== (safe zone parts: " .. count .. ")")
    dumpPlayer("Me: " .. LocalPlayer.Name, LocalPlayer, LocalPlayer.Character)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            dumpPlayer(plr.Name, plr, plr.Character)
        end
    end
end

-- ESP entry management
local function removeEntry(model)
    local e = espEntries[model]
    espEntries[model] = nil
    if e then
        e.Holder:Destroy()
        e.Glow:Destroy()
    end
end

local function createEntry(model, player)
    local humanoid = model:FindFirstChildOfClass("Humanoid") or model:WaitForChild("Humanoid", 5)
    local root = model:FindFirstChild("HumanoidRootPart") or model:WaitForChild("HumanoidRootPart", 5)

    local holder = create("Frame", {
        Name = model.Name,
        BackgroundTransparency = 1,
        Visible = false,
        Parent = espLayer,
    })

    local outline = create("Frame", {
        Name = "Outline",
        Position = UDim2.fromOffset(-1, -1),
        Size = UDim2.new(1, 2, 1, 2),
        BackgroundTransparency = 1,
        ZIndex = 1,
        Parent = holder,
    }, { corner(7), stroke(Color3.new(0, 0, 0), 3, 0.55) })

    local boxStroke = stroke(Color3.new(1, 1, 1), 1.5, 0)
    local box = create("Frame", {
        Name = "Box",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = holder,
    }, { corner(6), boxStroke })

    local hpFill = create("Frame", {
        Name = "Fill",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(95, 230, 140),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, { create("UICorner", { CornerRadius = UDim.new(1, 0) }) })

    local hpTrack = create("Frame", {
        Name = "HP",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(0, -7, 0, 0),
        Size = UDim2.new(0, 5, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = holder,
    }, {
        create("UICorner", { CornerRadius = UDim.new(1, 0) }),
        create("UIPadding", {
            PaddingTop = UDim.new(0, 1),
            PaddingBottom = UDim.new(0, 1),
            PaddingLeft = UDim.new(0, 1),
            PaddingRight = UDim.new(0, 1),
        }),
        hpFill,
    })

    local nameLabel = create("TextLabel", {
        Name = "Name",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 0, -6),
        Size = UDim2.fromOffset(220, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        TextStrokeTransparency = 0.5,
        ZIndex = 3,
        Parent = holder,
    })

    local distLabel = create("TextLabel", {
        Name = "Dist",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 5),
        Size = UDim2.fromOffset(220, 14),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        Text = "",
        TextColor3 = Color3.fromRGB(215, 215, 225),
        TextStrokeTransparency = 0.6,
        ZIndex = 3,
        Parent = holder,
    })

    local tagLabel = create("TextLabel", {
        Name = "Tag",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 19),
        Size = UDim2.fromOffset(220, 14),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        TextStrokeTransparency = 0.6,
        Visible = false,
        ZIndex = 3,
        Parent = holder,
    })

    local glow = makeHighlight(model)

    espEntries[model] = {
        Model = model,
        Player = player,
        DisplayName = player and player.DisplayName or model.Name,
        Humanoid = humanoid,
        Root = root,
        Holder = holder,
        Outline = outline,
        Box = box,
        BoxStroke = boxStroke,
        HpTrack = hpTrack,
        HpFill = hpFill,
        Name = nameLabel,
        Dist = distLabel,
        Tag = tagLabel,
        Glow = glow,
        HP = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1),
        Role = resolveRole(model, player, root),
        NextCheck = 0,
        LastText = "",
    }
end

local function bindCharacter(player)
    local function onCharacter(character)
        task.spawn(createEntry, character, player)
    end
    track(player.CharacterAdded:Connect(onCharacter))
    track(player.CharacterRemoving:Connect(removeEntry))
    if player.Character then
        onCharacter(player.Character)
    end
end

for _, plr in ipairs(Players:GetPlayers()) do
    bindCharacter(plr)
end
track(Players.PlayerAdded:Connect(bindCharacter))
track(Players.PlayerRemoving:Connect(function(plr)
    if plr.Character then removeEntry(plr.Character) end
end))

-- NPCs / tagged models
local function onDescendant(inst)
    if not inst:IsA("Humanoid") then return end
    local model = inst.Parent
    if isPolice(model, nil) then
        task.spawn(createEntry, model, nil)
    end
end

for _, d in ipairs(workspace:GetDescendants()) do
    onDescendant(d)
end
track(workspace.DescendantAdded:Connect(onDescendant))

local function onTagged(inst)
    if inst:IsA("Model") and not Players:GetPlayerFromCharacter(inst) then
        task.spawn(createEntry, inst, nil)
    end
end

for _, inst in ipairs(CollectionService:GetTagged(CONFIG.Police.Tag)) do
    onTagged(inst)
end
track(CollectionService:GetInstanceAddedSignal(CONFIG.Police.Tag):Connect(onTagged))

-- Color blending for HP
local colorLow = Color3.fromRGB(255, 75, 85)
local colorMid = Color3.fromRGB(255, 205, 90)
local colorHigh = Color3.fromRGB(95, 230, 140)

local function healthColor(frac)
    if frac > 0.5 then
        return colorMid:Lerp(colorHigh, (frac - 0.5) * 2)
    end
    return colorLow:Lerp(colorMid, frac * 2)
end

-- ESP render loop
local espAlpha = 0
track(RunService.RenderStepped:Connect(function(dt)
    local esp = CONFIG.ESP
    local targetAlpha = esp.Enabled and 1 or 0
    espAlpha = espAlpha + (targetAlpha - espAlpha) * math.min(dt * 10, 1)
    espLayer.Visible = espAlpha > 0
    espLayer.GroupTransparency = 1 - espAlpha

    local cam = workspace.CurrentCamera
    if not cam then return end
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local myPos = (myRoot and myRoot.Position) or cam.CFrame.Position
    local now = os.clock()

    for model, entry in pairs(espEntries) do
        if not model:IsDescendantOf(workspace) or not entry.Root:IsDescendantOf(model) then
            removeEntry(model)
            continue
        end

        if not entry.Glow.Parent then
            entry.Glow = makeHighlight(model)
        end

        if now >= entry.NextCheck then
            entry.NextCheck = now + 0.3
            entry.Role = resolveRole(model, entry.Player, entry.Root)
        end

        local role = entry.Role
        local enabledForRole
        if role == "Police" then
            enabledForRole = esp.Police
        elseif role == "Criminal" then
            enabledForRole = esp.Criminals and entry.Player ~= nil
        else
            enabledForRole = entry.Player ~= nil and esp.Players
        end

        local humanoid = entry.Humanoid
        local show = espAlpha > 0 and enabledForRole and humanoid.Health > 0
        local pos = entry.Root.Position
        local screenPos, screenSize

        if show then
            if (myPos - pos).Magnitude > esp.MaxDistance then
                show = false
            else
                local top = cam:WorldToViewportPoint(pos + Vector3.new(0, 3 * model:GetScale(), 0))
                local bottom = cam:WorldToViewportPoint(pos - Vector3.new(0, 3.2 * model:GetScale(), 0))
                if top.Z <= 0 or bottom.Z <= 0 then
                    show = false
                else
                    local height = bottom.Y - top.Y
                    if height < 4 then
                        show = false
                    else
                        local width = height * 0.55
                        screenPos = Vector2.new((top.X + bottom.X) / 2 - width / 2, top.Y)
                        screenSize = Vector2.new(width, height)
                    end
                end
            end
        end

        entry.Holder.Visible = show

        if show then
            local color
            if role == "Police" then
                color = esp.PoliceColor
            elseif role == "Criminal" then
                color = esp.CriminalColor
            else
                color = esp.Color
            end

            local isAimTarget = CONFIG.Aim.Enabled and CONFIG.Aim.HighlightTarget and nextTargetEntry == entry
            if isAimTarget then
                color = CONFIG.Aim.TargetColor
            end

            entry.Holder.Position = UDim2.fromOffset(screenPos.X, screenPos.Y)
            entry.Holder.Size = UDim2.fromOffset(screenSize.X, screenSize.Y)

            entry.Box.Visible = esp.Box
            entry.Outline.Visible = esp.Box
            entry.BoxStroke.Color = color
            entry.BoxStroke.Thickness = isAimTarget and 2.2 or 1.5
            entry.Box.BackgroundColor3 = color
            entry.Box.BackgroundTransparency = esp.Fill and (isAimTarget and 0.76 or 0.88) or 1

            entry.HpTrack.Visible = esp.Health
            if esp.Health then
                local frac = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                entry.HP = entry.HP + (frac - entry.HP) * math.min(dt * 12, 1)
                entry.HpFill.Size = UDim2.fromScale(1, entry.HP)
                entry.HpFill.BackgroundColor3 = healthColor(entry.HP)
            end

            entry.Name.Visible = esp.Names
            if esp.Names then
                local txt = entry.DisplayName
                if role == "Police" then
                    txt = entry.Player and ("[POLICE] " .. txt) or string.upper(txt)
                elseif role == "Criminal" then
                    txt = "[CRIMINAL] " .. txt
                end
                if entry.LastText ~= txt then
                    entry.LastText = txt
                    entry.Name.Text = txt
                end
                entry.Name.TextColor3 = (role == "Peaceful" and not isAimTarget and Color3.new(1, 1, 1)) or color
            end

            entry.Dist.Visible = esp.Distance
            if esp.Distance then
                entry.Dist.Text = string.format("%d m", math.floor((myPos - pos).Magnitude + 0.5))
                entry.Dist.TextColor3 = (role == "Peaceful" and not isAimTarget and Color3.fromRGB(215, 215, 225)) or color
            end

            entry.Tag.Visible = false
            entry.Glow.Enabled = esp.Glow
            if esp.Glow then
                entry.Glow.FillColor = color
                entry.Glow.OutlineColor = color
                entry.Glow.FillTransparency = 1 - 0.3 * espAlpha
                entry.Glow.OutlineTransparency = 1 - 0.9 * espAlpha
            end
        else
            entry.Glow.Enabled = false
        end
    end
end))

-- ============================================================
-- Aimlock
-- ============================================================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true
rayParams.IgnoreWater = true

local fovCircle = create("Frame", {
    Name = "AimFov",
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Visible = false,
    Parent = espGui,
}, {
    create("UICorner", { CornerRadius = UDim.new(1, 0) }),
    stroke(Color3.new(1, 1, 1), 1.5, 0.4),
})

local PART_GROUPS = {
    Head = { "Head" },
    Torso = { "UpperTorso", "Torso", "HumanoidRootPart" },
}
local CLOSEST_PARTS = {
    "Head", "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart",
    "LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg",
}

local function findPart(model, names)
    for _, name in ipairs(names) do
        local part = model:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            return part
        end
    end
    return nil
end

local function getAimPart(entry)
    local partName = CONFIG.Aim.Part
    if partName == "Closest" then
        local cam = workspace.CurrentCamera
        if cam then
            local mouse = UserInputService:GetMouseLocation()
            local bestPart, bestDist
            for _, name in ipairs(CLOSEST_PARTS) do
                local part = entry.Model:FindFirstChild(name)
                if part and part:IsA("BasePart") then
                    local screen, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen and screen.Z > 0 then
                        local dist = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
                        if not bestDist or dist < bestDist then
                            bestPart, bestDist = part, dist
                        end
                    end
                end
            end
            if bestPart then return bestPart end
        end
    end
    return findPart(entry.Model, PART_GROUPS[partName] or PART_GROUPS.Head) or entry.Root
end

local function getPredictedPosition(part)
    local aim = CONFIG.Aim
    local pos = part.Position
    if aim.Prediction then
        local v = part.AssemblyLinearVelocity
        pos = pos + Vector3.new(v.X, v.Y * 0.5, v.Z) * (aim.PredictionTime / 1000)
    end
    return pos
end

local function roleTargetEnabled(role)
    local aim = CONFIG.Aim
    if role == "Police" then return aim.Police end
    if role == "Criminal" then return aim.Criminals end
    return aim.Peaceful
end

local function getValidTarget(cam, entry)
    if not entry.Model:IsDescendantOf(workspace) or not entry.Root:IsDescendantOf(entry.Model) then
        return nil
    end
    if entry.Humanoid.Health <= 0 or not roleTargetEnabled(entry.Role) then
        return nil
    end
    local part = getAimPart(entry)
    if not part or (cam.CFrame.Position - part.Position).Magnitude > CONFIG.Aim.MaxDistance then
        return nil
    end
    return part
end

local function isVisible(cam, part, targetModel)
    local myChar = LocalPlayer.Character
    rayParams.FilterDescendantsInstances = myChar and { myChar, targetModel } or { targetModel }
    local origin = cam.CFrame.Position
    return workspace:Raycast(origin, part.Position - origin, rayParams) == nil
end

local function findBestTarget(cam, mouse)
    local aim = CONFIG.Aim
    local bestEntry, bestDist
    for _, entry in pairs(espEntries) do
        local part = getValidTarget(cam, entry)
        if part then
            local screen, onScreen = cam:WorldToViewportPoint(part.Position)
            if onScreen and screen.Z > 0 then
                local dist = (Vector2.new(screen.X, screen.Y) - mouse).Magnitude
                if dist <= aim.Fov then
                    if (not bestDist or dist < bestDist)
                        and (not aim.VisibleCheck or isVisible(cam, part, entry.Model)) then
                        bestEntry, bestDist = entry, dist
                    end
                end
            end
        end
    end
    return bestEntry
end

local function isInputMatch(input, expected)
    if expected.EnumType == Enum.KeyCode then
        return input.KeyCode == expected
    end
    return input.UserInputType == expected
end

-- Aim render step (only locks while the hold input is down)
local function holdDown()
	local mode = CONFIG.Aim.Hold
	if mode == "Always" then return true end
	if mode == "Left Mouse" then return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) end
	return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
end

RunService:BindToRenderStep("RobRushAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local aim = CONFIG.Aim
	local mouse = UserInputService:GetMouseLocation()

	fovCircle.Visible = aim.Enabled and aim.ShowFov
	if fovCircle.Visible then
		fovCircle.Size = UDim2.fromOffset(aim.Fov * 2, aim.Fov * 2)
		fovCircle.Position = UDim2.fromOffset(mouse.X, mouse.Y)
	end

	local cam = workspace.CurrentCamera
	if not cam then return end

	if not (aim.Enabled and holdDown()) then
		nextTargetEntry = nil
		return
	end

	local currentPart
	if nextTargetEntry then
		currentPart = getValidTarget(cam, nextTargetEntry)
		if not currentPart then nextTargetEntry = nil end
	end
	if not nextTargetEntry then
		nextTargetEntry = findBestTarget(cam, mouse)
		currentPart = nextTargetEntry and getValidTarget(cam, nextTargetEntry)
	end

	if currentPart then
		local smooth = 1 - (aim.Smoothness / 100) ^ (dt * 60)
		cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, getPredictedPosition(currentPart)), smooth)
	end
end)

-- ============================================================
-- Rage: spin
-- ============================================================
local spinHumanoid, spinAutoRotate

local function restoreSpin()
    if spinHumanoid and spinHumanoid.Parent then
        spinHumanoid.AutoRotate = spinAutoRotate ~= false
    end
    spinHumanoid, spinAutoRotate = nil, nil
end

local spinAngle = 0
RunService:BindToRenderStep("RobRushSpin", Enum.RenderPriority.Last.Value, function(dt)
    local rage = CONFIG.Rage
    local char = LocalPlayer.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if not (rage.Spin and humanoid and root and humanoid.Health > 0 and not humanoid.Sit) then
        if spinHumanoid then restoreSpin() end
        return
    end

    if spinHumanoid ~= humanoid then
        restoreSpin()
        spinHumanoid = humanoid
        spinAutoRotate = humanoid.AutoRotate
    end

    humanoid.AutoRotate = false
    spinAngle = (spinAngle + math.rad(rage.SpinSpeed) * dt) % (math.pi * 2)
    root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, spinAngle, 0)
    root.AssemblyAngularVelocity = Vector3.zero
end)

-- ============================================================
-- Rage: triggerbot
-- ============================================================
local function clickTool()
    if typeof(mouse1click) == "function" then
        pcall(mouse1click)
    end
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end
end

track(RunService.Heartbeat:Connect(function()
    if not CONFIG.Rage.Trigger then return end
    local cam = workspace.CurrentCamera
    if not cam or not nextTargetEntry then return end
    local part = getValidTarget(cam, nextTargetEntry)
    if not part then return end
    local screen, onScreen = cam:WorldToViewportPoint(getPredictedPosition(part))
    if onScreen and screen.Z > 0 then
        clickTool()
    end
end))


-- ═══════════════════════════════════════════════════════════════════════
-- Stop / cleanup
-- ═══════════════════════════════════════════════════════════════════════
local running = true
local function stop()
	if not running then return end
	running = false
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	table.clear(connections)
	pcall(function() RunService:UnbindFromRenderStep("RobRushAim") end)
	pcall(function() RunService:UnbindFromRenderStep("RobRushSpin") end)
	pcall(restoreSpin)
	for model in pairs(espEntries) do pcall(removeEntry, model) end
	pcall(function() espGui:Destroy() end)
end
genv.__RobRushStop = stop

-- ═══════════════════════════════════════════════════════════════════════
-- Zentynal UI
-- ═══════════════════════════════════════════════════════════════════════
local Window = Hub.Create({ Game = "Rob Rush", ToggleKey = CONFIG.ToggleKey })

do
	local origDestroy = Window.Destroy
	if type(origDestroy) == "function" then
		Window.Destroy = function(self, ...)
			pcall(stop)
			return origDestroy(self, ...)
		end
	end
end

Window:AddGroup("Rob Rush")

-- ESP
local tEsp = Window:AddTab("ESP", "Eye")
local sEsp = tEsp:Section("ESP", "Left")
sEsp:Toggle({ Text = "Enable ESP", Default = CONFIG.ESP.Enabled, Callback = function(v) CONFIG.ESP.Enabled = v end })
sEsp:Toggle({ Text = "Players", Default = CONFIG.ESP.Players, Callback = function(v) CONFIG.ESP.Players = v end })
sEsp:Toggle({ Text = "Police", Default = CONFIG.ESP.Police, Callback = function(v) CONFIG.ESP.Police = v end })
sEsp:Toggle({ Text = "Criminals", Default = CONFIG.ESP.Criminals, Callback = function(v) CONFIG.ESP.Criminals = v end })
sEsp:Slider({ Text = "Max Distance", Min = 100, Max = 5000, Default = CONFIG.ESP.MaxDistance, Format = "%d m", Increment = 50, Callback = function(v) CONFIG.ESP.MaxDistance = v end })

local sLook = tEsp:Section("Look", "Right")
sLook:Toggle({ Text = "Box", Default = CONFIG.ESP.Box, Callback = function(v) CONFIG.ESP.Box = v end })
sLook:Toggle({ Text = "Box Fill", Default = CONFIG.ESP.Fill, Callback = function(v) CONFIG.ESP.Fill = v end })
sLook:Toggle({ Text = "Health Bar", Default = CONFIG.ESP.Health, Callback = function(v) CONFIG.ESP.Health = v end })
sLook:Toggle({ Text = "Names", Default = CONFIG.ESP.Names, Callback = function(v) CONFIG.ESP.Names = v end })
sLook:Toggle({ Text = "Distance", Default = CONFIG.ESP.Distance, Callback = function(v) CONFIG.ESP.Distance = v end })
sLook:Toggle({ Text = "Glow", Default = CONFIG.ESP.Glow, Callback = function(v) CONFIG.ESP.Glow = v end })
sLook:ColorPicker({ Text = "Player Color", Default = CONFIG.ESP.Color, Callback = function(c) CONFIG.ESP.Color = c end })
sLook:ColorPicker({ Text = "Police Color", Default = CONFIG.ESP.PoliceColor, Callback = function(c) CONFIG.ESP.PoliceColor = c end })
sLook:ColorPicker({ Text = "Criminal Color", Default = CONFIG.ESP.CriminalColor, Callback = function(c) CONFIG.ESP.CriminalColor = c end })

-- Aim
local tAim = Window:AddTab("Aimlock", "Target")
local sAim = tAim:Section("Aimlock", "Left")
sAim:Toggle({ Text = "Enable Aimlock", Description = "Locks on while the hold input is down", Default = CONFIG.Aim.Enabled, Callback = function(v) CONFIG.Aim.Enabled = v end })
sAim:Dropdown({ Text = "Hold Input", Options = { "Right Mouse", "Left Mouse", "Always" }, Default = CONFIG.Aim.Hold, Callback = function(v) CONFIG.Aim.Hold = v end })
sAim:Dropdown({ Text = "Aim Part", Options = { "Head", "Torso", "Closest" }, Default = CONFIG.Aim.Part, Callback = function(v) CONFIG.Aim.Part = v end })
sAim:Slider({ Text = "FOV", Min = 30, Max = 600, Default = CONFIG.Aim.Fov, Format = "%d", Increment = 5, Callback = function(v) CONFIG.Aim.Fov = v end })
sAim:Slider({ Text = "Smoothness", Min = 0, Max = 95, Default = CONFIG.Aim.Smoothness, Format = "%d", Increment = 1, Callback = function(v) CONFIG.Aim.Smoothness = v end })
sAim:Slider({ Text = "Max Distance", Min = 50, Max = 2000, Default = CONFIG.Aim.MaxDistance, Format = "%d m", Increment = 10, Callback = function(v) CONFIG.Aim.MaxDistance = v end })

local sAim2 = tAim:Section("Options", "Right")
sAim2:Toggle({ Text = "Show FOV Circle", Default = CONFIG.Aim.ShowFov, Callback = function(v) CONFIG.Aim.ShowFov = v end })
sAim2:Toggle({ Text = "Visible Check", Default = CONFIG.Aim.VisibleCheck, Callback = function(v) CONFIG.Aim.VisibleCheck = v end })
sAim2:Toggle({ Text = "Prediction", Default = CONFIG.Aim.Prediction, Callback = function(v) CONFIG.Aim.Prediction = v end })
sAim2:Slider({ Text = "Prediction Time", Min = 0, Max = 300, Default = CONFIG.Aim.PredictionTime, Format = "%d ms", Increment = 5, Callback = function(v) CONFIG.Aim.PredictionTime = v end })
sAim2:Toggle({ Text = "Highlight Target", Default = CONFIG.Aim.HighlightTarget, Callback = function(v) CONFIG.Aim.HighlightTarget = v end })
sAim2:Toggle({ Text = "Target Police", Default = CONFIG.Aim.Police, Callback = function(v) CONFIG.Aim.Police = v end })
sAim2:Toggle({ Text = "Target Criminals", Default = CONFIG.Aim.Criminals, Callback = function(v) CONFIG.Aim.Criminals = v end })
sAim2:Toggle({ Text = "Target Peaceful", Default = CONFIG.Aim.Peaceful, Callback = function(v) CONFIG.Aim.Peaceful = v end })

-- Rage
local tRage = Window:AddTab("Rage", "Rage")
local sRage = tRage:Section("Rage", "Left")
sRage:Toggle({ Text = "Spinbot", Default = CONFIG.Rage.Spin, Callback = function(v) CONFIG.Rage.Spin = v end })
sRage:Slider({ Text = "Spin Speed", Min = 60, Max = 2000, Default = CONFIG.Rage.SpinSpeed, Format = "%d", Increment = 20, Callback = function(v) CONFIG.Rage.SpinSpeed = v end })
sRage:Toggle({ Text = "Triggerbot", Description = "Clicks when your aim target is on screen", Default = CONFIG.Rage.Trigger, Callback = function(v) CONFIG.Rage.Trigger = v end })

local sAlert = tRage:Section("Nearby Alerts", "Right")
sAlert:Toggle({ Text = "Police Alerts", Default = CONFIG.Alerts.Police, Callback = function(v) CONFIG.Alerts.Police = v end })
sAlert:Toggle({ Text = "Criminal Alerts", Default = CONFIG.Alerts.Criminals, Callback = function(v) CONFIG.Alerts.Criminals = v end })
sAlert:Slider({ Text = "Alert Distance", Min = 25, Max = 500, Default = CONFIG.Alerts.Distance, Format = "%d m", Increment = 5, Callback = function(v) CONFIG.Alerts.Distance = v end })

local tSet = Hub.AddSettings(Window)
local sInfo = tSet:Section("Rob Rush", "Right")
sInfo:Label("Hold the Hold Input to lock on. Report bugs in the Discord.")
sInfo:Button({ Text = "Print role debug (Output)", Callback = dumpAll })

track(UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == CONFIG.DebugKey then dumpAll() end
end))

-- Nearby alerts
do
	local alertDefs = {
		Police = { Title = "Police nearby", Flag = "Police" },
		Criminal = { Title = "Criminal nearby", Flag = "Criminals" },
	}
	local active = {}
	local lastNotify = { Police = 0, Criminal = 0 }

	track(RunService.Heartbeat:Connect(function()
		local alerts = CONFIG.Alerts
		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not myRoot then table.clear(active) return end
		local now = os.clock()
		local nearRadius, clearRadius = alerts.Distance, alerts.Distance + 15

		for model, entry in pairs(espEntries) do
			local def = alertDefs[entry.Role]
			local enabled = def and alerts[def.Flag] and entry.Humanoid.Health > 0 and entry.Root:IsDescendantOf(workspace)
			if enabled then
				local dist = (myRoot.Position - entry.Root.Position).Magnitude
				if active[model] then
					if dist > clearRadius then active[model] = nil end
				elseif dist <= nearRadius then
					active[model] = true
					if now - lastNotify[entry.Role] >= 3 then
						lastNotify[entry.Role] = now
						Window:Notify({ Title = def.Title, Content = string.format("%d m away", math.floor(dist + 0.5)), Duration = 3 })
					end
				end
			else
				active[model] = nil
			end
		end
		for model in pairs(active) do
			if not espEntries[model] then active[model] = nil end
		end
	end))
end

Window:Notify({ Title = "Rob Rush", Content = "Loaded. ESP, Aimlock and Rage are in the tabs on the left.", Duration = 5 })
