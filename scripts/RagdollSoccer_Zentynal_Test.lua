--[[
	Zentynal | Ragdoll Soccer  (test build)
	Visual + information features only. Built from the logger dump:
	  Ball      = Workspace.Ball   (attrs: Possessor, ReleasedBy, Gravity, ...)
	  Players   = models tagged "MannequinCharacter" (attrs: Team Blue/Red, Role Outfield/Goalkeeper, DribbleId, BodyState)
	Possessor on the ball == DribbleId on the character that holds it.
	Kick / tackle automation is NOT included: kicks are planned client-side and validated by the server (KickPlan).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ENV = (type(getgenv) == "function" and getgenv()) or _G
if ENV.ZentynalSoccerCleanup then pcall(ENV.ZentynalSoccerCleanup) end

local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"))()

local CONFIG_FILE = "ZentynalSoccer.json"
local TEAM_COLORS = { Blue = Color3.fromRGB(60, 140, 255), Red = Color3.fromRGB(255, 70, 80) }
local KEEPER_COLOR = Color3.fromRGB(255, 220, 60)

local function BuildZentynalUI()
	-- settings -----------------------------------------------------------
	local S = {
		BallESP = true, BallTracer = true, BallLanding = true, BallTrail = false,
		PlayerESP = true, ShowTeammates = true, ShowEnemies = true, ShowNames = true, MarkKeepers = true, MarkCarrier = true,
		HUD = true, HUDBall = true, HUDCarrier = true,
		FOVOn = false, FOV = 80,
		BallColor = { 255, 255, 255 }, LandColor = { 236, 72, 153 },
	}
	local function toColor(t) return Color3.fromRGB(t[1], t[2], t[3]) end
	local function fromColor(c) return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) } end

	local canFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
	local function saveConfig()
		if not canFile then return false end
		return pcall(writefile, CONFIG_FILE, HttpService:JSONEncode(S))
	end
	local function loadConfig()
		if not (canFile and isfile(CONFIG_FILE)) then return false end
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
		if not ok or type(data) ~= "table" then return false end
		for k, v in pairs(data) do
			if S[k] ~= nil and type(S[k]) == type(v) then S[k] = v end
		end
		return true
	end
	loadConfig()

	-- containers ---------------------------------------------------------
	local guiParent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
	local folder = Instance.new("Folder")
	folder.Name = "ZentynalSoccer"
	folder.Parent = guiParent

	local hudGui = Instance.new("ScreenGui")
	hudGui.Name = "ZentynalSoccerHUD"
	hudGui.ResetOnSpawn = false
	hudGui.IgnoreGuiInset = true
	hudGui.Parent = guiParent

	local hudFrame = Instance.new("Frame")
	hudFrame.Size = UDim2.fromOffset(230, 74)
	hudFrame.Position = UDim2.new(0.5, -115, 0, 10)
	hudFrame.BackgroundColor3 = Color3.fromRGB(15, 13, 19)
	hudFrame.BackgroundTransparency = 0.15
	hudFrame.BorderSizePixel = 0
	hudFrame.Parent = hudGui
	Instance.new("UICorner", hudFrame).CornerRadius = UDim.new(0, 8)
	local stroke = Instance.new("UIStroke", hudFrame)
	stroke.Color = Color3.fromRGB(236, 72, 153)
	stroke.Thickness = 1
	local hudText = Instance.new("TextLabel")
	hudText.BackgroundTransparency = 1
	hudText.Size = UDim2.new(1, -12, 1, -8)
	hudText.Position = UDim2.fromOffset(6, 4)
	hudText.Font = Enum.Font.GothamMedium
	hudText.TextSize = 13
	hudText.TextXAlignment = Enum.TextXAlignment.Left
	hudText.TextYAlignment = Enum.TextYAlignment.Top
	hudText.TextColor3 = Color3.fromRGB(250, 247, 255)
	hudText.RichText = true
	hudText.Text = ""
	hudText.Parent = hudFrame

	-- ball helpers -------------------------------------------------------
	local function getBall()
		local b = workspace:FindFirstChild("Ball")
		if not b then
			for _, t in ipairs(CollectionService:GetTagged("SoccerBall")) do b = t break end
		end
		if not b then return nil, nil end
		if b:IsA("BasePart") then return b, b end
		if b:IsA("Model") then
			local p = b.PrimaryPart or b:FindFirstChildWhichIsA("BasePart", true)
			return b, p
		end
		return nil, nil
	end

	local ballHL = Instance.new("Highlight")
	ballHL.FillTransparency = 0.6
	ballHL.OutlineTransparency = 0
	ballHL.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	ballHL.Enabled = false
	ballHL.Parent = folder

	local landing = Instance.new("Part")
	landing.Name = "ZentLanding"
	landing.Anchored = true
	landing.CanCollide = false
	landing.CanQuery = false
	landing.CanTouch = false
	landing.CastShadow = false
	landing.Shape = Enum.PartType.Cylinder
	landing.Material = Enum.Material.Neon
	landing.Transparency = 0.35
	landing.Size = Vector3.new(0.2, 6, 6)
	landing.Parent = nil

	local tracer, trail
	if type(Drawing) == "table" and Drawing.new then
		pcall(function()
			tracer = Drawing.new("Line")
			tracer.Thickness = 1.5
			tracer.Visible = false
		end)
	end

	-- player ESP ---------------------------------------------------------
	local esp = {} -- model -> {hl, tag, label}
	local function clearEsp(model)
		local e = esp[model]
		if not e then return end
		pcall(function() e.hl:Destroy() end)
		pcall(function() e.tag:Destroy() end)
		esp[model] = nil
	end
	local function makeEsp(model)
		local hl = Instance.new("Highlight")
		hl.FillTransparency = 0.7
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Adornee = model
		hl.Parent = folder

		local root = model:FindFirstChild("Head") or model:FindFirstChild("Pelvis") or model:FindFirstChildWhichIsA("BasePart", true)
		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.fromOffset(140, 22)
		tag.StudsOffset = Vector3.new(0, 3, 0)
		tag.AlwaysOnTop = true
		tag.Adornee = root
		tag.Parent = folder
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 13
		lbl.TextStrokeTransparency = 0.4
		lbl.Text = ""
		lbl.Parent = tag
		esp[model] = { hl = hl, tag = tag, label = lbl }
	end

	local function myModel()
		local c = LocalPlayer.Character
		if c then return c end
		return workspace:FindFirstChild(LocalPlayer.Name)
	end

	local function mannequins()
		local list = CollectionService:GetTagged("MannequinCharacter")
		if #list == 0 then
			for _, m in ipairs(workspace:GetChildren()) do
				if m:IsA("Model") and m:GetAttribute("RigType") == "Mannequin" then list[#list + 1] = m end
			end
		end
		return list
	end

	local function carrierModel(ball)
		local id = ball and ball:GetAttribute("Possessor")
		if type(id) ~= "number" or id == 0 then return nil end
		for _, m in ipairs(mannequins()) do
			if m:GetAttribute("DribbleId") == id then return m end
		end
		return nil
	end

	-- main loop ----------------------------------------------------------
	local lastBallPos, lastBallT, ballVel = nil, nil, Vector3.zero
	local conn
	conn = RunService.RenderStepped:Connect(function()
		Camera = workspace.CurrentCamera or Camera
		if S.FOVOn and Camera then Camera.FieldOfView = S.FOV end

		local ballObj, ballPart = getBall()

		-- ball esp
		if ballObj and S.BallESP then
			ballHL.Adornee = ballObj
			ballHL.FillColor = toColor(S.BallColor)
			ballHL.OutlineColor = toColor(S.BallColor)
			ballHL.Enabled = true
		else
			ballHL.Enabled = false
		end

		-- ball velocity (use physics velocity, fall back to position delta)
		local bpos, speed = nil, 0
		if ballPart then
			bpos = ballPart.Position
			local now = os.clock()
			if lastBallPos and lastBallT and now > lastBallT then
				ballVel = (bpos - lastBallPos) / (now - lastBallT)
			end
			lastBallPos, lastBallT = bpos, now
			local av = ballPart.AssemblyLinearVelocity
			local useVel = (av.Magnitude > 0.5) and av or ballVel
			speed = useVel.Magnitude

			-- tracer
			if tracer then
				if S.BallTracer and Camera then
					local sp, on = Camera:WorldToViewportPoint(bpos)
					local vs = Camera.ViewportSize
					tracer.From = Vector2.new(vs.X / 2, vs.Y)
					tracer.To = Vector2.new(sp.X, sp.Y)
					tracer.Color = toColor(S.BallColor)
					tracer.Visible = on and sp.Z > 0
				else
					tracer.Visible = false
				end
			end

			-- landing marker (ballistic, ignores drag/bounce)
			if S.BallLanding and useVel.Magnitude > 3 then
				local g = tonumber(ballObj:GetAttribute("Gravity")) or 46
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				local ex = { ballObj, folder }
				for _, m in ipairs(mannequins()) do ex[#ex + 1] = m end
				params.FilterDescendantsInstances = ex
				local hit = workspace:Raycast(bpos, Vector3.new(0, -400, 0), params)
				local groundY = hit and hit.Position.Y or 0
				local radius = ballPart.Size.Y / 2
				local h = bpos.Y - (groundY + radius)
				local disc = useVel.Y * useVel.Y + 2 * g * h
				if disc >= 0 and (h > 1.5 or useVel.Y > 2) then
					local t = (useVel.Y + math.sqrt(disc)) / g
					local land = bpos + Vector3.new(useVel.X * t, 0, useVel.Z * t)
					landing.Color = toColor(S.LandColor)
					landing.CFrame = CFrame.new(land.X, groundY + 0.15, land.Z) * CFrame.Angles(0, 0, math.rad(90))
					landing.Parent = Camera
				else
					landing.Parent = nil
				end
			else
				landing.Parent = nil
			end
		else
			if tracer then tracer.Visible = false end
			landing.Parent = nil
		end

		-- players
		local me = myModel()
		local myTeam = me and me:GetAttribute("Team")
		local carrier = carrierModel(ballObj)
		local seen = {}
		if S.PlayerESP then
			for _, m in ipairs(mannequins()) do
				if m ~= me and m.Parent then
					local team = m:GetAttribute("Team")
					local same = (team ~= nil and team == myTeam)
					local show = (same and S.ShowTeammates) or ((not same) and S.ShowEnemies)
					if show then
						seen[m] = true
						if not esp[m] then makeEsp(m) end
						local e = esp[m]
						local isKeeper = m:GetAttribute("Role") == "Goalkeeper"
						local col = TEAM_COLORS[team] or Color3.fromRGB(220, 220, 220)
						if S.MarkKeepers and isKeeper then col = KEEPER_COLOR end
						e.hl.FillColor = col
						e.hl.OutlineColor = col
						e.hl.Enabled = true
						local name = m.Name
						if S.MarkKeepers and isKeeper then name = name .. " [GK]" end
						if S.MarkCarrier and carrier == m then name = name .. "  (BALL)" end
						e.label.Text = name
						e.label.TextColor3 = col
						e.tag.Enabled = S.ShowNames
					end
				end
			end
		end
		for m in pairs(esp) do
			if not seen[m] or not m.Parent then clearEsp(m) end
		end

		-- HUD
		hudGui.Enabled = S.HUD
		if S.HUD then
			local lines = {}
			lines[#lines + 1] = '<font color="#EC4899"><b>ZENTYNAL</b></font>  Ragdoll Soccer'
			if S.HUDCarrier then
				local who = "loose ball"
				if carrier then
					who = carrier.Name .. " (" .. tostring(carrier:GetAttribute("Team") or "?") .. ")"
					if carrier == me then who = "YOU" end
				elseif not ballObj then
					who = "no ball found"
				end
				lines[#lines + 1] = "Possession: " .. who
			end
			if S.HUDBall and ballPart then
				local dist = 0
				local root = me and (me:FindFirstChild("Pelvis") or me:FindFirstChildWhichIsA("BasePart", true))
				if root then dist = (root.Position - ballPart.Position).Magnitude end
				lines[#lines + 1] = string.format("Ball speed: %.0f   Distance: %.0f", speed, dist)
			end
			if me then
				lines[#lines + 1] = "You: " .. tostring(myTeam or "no team") .. " / " .. tostring(me:GetAttribute("Role") or "?")
			end
			hudText.Text = table.concat(lines, "\n")
			hudFrame.Size = UDim2.fromOffset(230, 12 + 17 * #lines)
		end
	end)

	-- UI -----------------------------------------------------------------
	local window = Hub.Create({ Game = "Ragdoll Soccer", Supported = true })
	window:AddGroup("Ragdoll Soccer")

	local tVis = window:AddTab("Visuals", "Visuals")
	local sBall = tVis:Section("Ball", "Left")
	sBall:Toggle({ Text = "Ball ESP", Default = S.BallESP, Callback = function(v) S.BallESP = v end })
	sBall:Toggle({ Text = "Ball Tracer", Default = S.BallTracer, Callback = function(v) S.BallTracer = v end })
	sBall:Toggle({ Text = "Landing Marker", Default = S.BallLanding, Callback = function(v) S.BallLanding = v end })
	sBall:ColorPicker({ Text = "Ball Color", Default = toColor(S.BallColor), Callback = function(c) S.BallColor = fromColor(c) end })
	sBall:ColorPicker({ Text = "Landing Color", Default = toColor(S.LandColor), Callback = function(c) S.LandColor = fromColor(c) end })
	sBall:Label("Landing marker is a straight-line estimate. It ignores air drag, spin and bounces.")

	local sPl = tVis:Section("Players", "Right")
	sPl:Toggle({ Text = "Player ESP", Default = S.PlayerESP, Callback = function(v) S.PlayerESP = v end })
	sPl:Toggle({ Text = "Show Teammates", Default = S.ShowTeammates, Callback = function(v) S.ShowTeammates = v end })
	sPl:Toggle({ Text = "Show Opponents", Default = S.ShowEnemies, Callback = function(v) S.ShowEnemies = v end })
	sPl:Toggle({ Text = "Show Names", Default = S.ShowNames, Callback = function(v) S.ShowNames = v end })
	sPl:Toggle({ Text = "Mark Goalkeepers", Default = S.MarkKeepers, Callback = function(v) S.MarkKeepers = v end })
	sPl:Toggle({ Text = "Mark Ball Carrier", Default = S.MarkCarrier, Callback = function(v) S.MarkCarrier = v end })
	sPl:Label("Blue / Red team colors. Keepers are yellow.")

	local tHud = window:AddTab("HUD", "HUD")
	local sHud = tHud:Section("Match HUD", "Left")
	sHud:Toggle({ Text = "Show HUD", Default = S.HUD, Callback = function(v) S.HUD = v end })
	sHud:Toggle({ Text = "Ball Carrier", Default = S.HUDCarrier, Callback = function(v) S.HUDCarrier = v end })
	sHud:Toggle({ Text = "Ball Speed / Distance", Default = S.HUDBall, Callback = function(v) S.HUDBall = v end })
	sHud:Label("Score and match clock are not shown yet. Their location in the game is unknown.")

	local tCam = window:AddTab("Camera", "Camera")
	local sCam = tCam:Section("Field of View", "Left")
	sCam:Toggle({ Text = "Custom FOV", Default = S.FOVOn, Callback = function(v)
		S.FOVOn = v
		if not v and Camera then Camera.FieldOfView = 70 end
	end })
	sCam:Slider({ Text = "FOV", Min = 40, Max = 120, Default = S.FOV, Increment = 1, Callback = function(v) S.FOV = v end })
	sCam:Label("The game camera may override FOV during kicks. Toggle off to restore 70.")

	local tCfg = window:AddTab("Config", "Config")
	local sCfg = tCfg:Section("Config", "Left")
	sCfg:Label(canFile and "Saved to ZentynalSoccer.json in your executor workspace." or "Your executor has no file functions. Config cannot be saved.")
	sCfg:Button({ Text = "Save Config", Callback = function()
		local ok = saveConfig()
		window:Notify({ Title = "Config", Content = ok and "Saved." or "Could not save.", Duration = 4 })
	end })
	sCfg:Button({ Text = "Load Config (re-run script to apply)", Callback = function()
		local ok = loadConfig()
		window:Notify({ Title = "Config", Content = ok and "Loaded. Re-run the script to refresh the controls." or "No saved config found.", Duration = 5 })
	end })

	Hub.AddSettings(window)

	-- cleanup ------------------------------------------------------------
	ENV.ZentynalSoccerCleanup = function()
		pcall(function() conn:Disconnect() end)
		for m in pairs(esp) do clearEsp(m) end
		pcall(function() folder:Destroy() end)
		pcall(function() hudGui:Destroy() end)
		pcall(function() landing:Destroy() end)
		if tracer then pcall(function() tracer:Remove() end) end
		if S.FOVOn and Camera then Camera.FieldOfView = 70 end
	end
end

BuildZentynalUI()
