--[[ Zentynal | Rob Rush: Auto loot add-on
	Fires loot prompts you are standing next to (loot nodes, cash piles, death bags, cargo).
	It does not teleport or walk for you. Run it after (or without) the main Rob Rush script.
	Prompt locations come from the existing Rob Rush script: workspace.LootyMap (RRInteract / RRMarkers), RRDeathBags, RRCargo.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local ENV = (type(getgenv) == "function" and getgenv()) or _G
if ENV.ZentynalRobRushLoot then pcall(ENV.ZentynalRobRushLoot) end

local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"))()

local C = {
	Enabled = false, Nodes = true, Cash = true, Bags = true, Cargo = false,
	Reach = 12, Delay = 0.4, Debug = false,
}

local prompts, scanT, fired = {}, 0, setmetatable({}, { __mode = "k" })

local function kindOf(p)
	local o = p.Parent
	for _ = 1, 5 do
		if not o or o == workspace then break end
		local n = o.Name
		if n:find("LootNode") then return "Nodes" end
		if n:find("CashPile") then return "Cash" end
		if n == "RRDeathBags" then return "Bags" end
		if n == "RRCargo" then return "Cargo" end
		o = o.Parent
	end
	return nil
end

local function scan()
	local list = {}
	local function walk(root)
		if not root then return end
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				local k = kindOf(d)
				if k then list[#list + 1] = { p = d, k = k } end
			end
		end
	end
	walk(workspace:FindFirstChild("LootyMap"))
	walk(workspace:FindFirstChild("RRDeathBags"))
	walk(workspace:FindFirstChild("RRCargo"))
	prompts = list
end

local function posOf(p)
	local a = p.Parent
	if a:IsA("Attachment") then return a.WorldPosition end
	if a:IsA("BasePart") then return a.Position end
	if a:IsA("Model") then return a:GetPivot().Position end
	return nil
end

local conn = RunService.Heartbeat:Connect(function()
	if not C.Enabled or type(fireproximityprompt) ~= "function" then return end
	local now = tick()
	if now - scanT > 2 then
		scanT = now
		pcall(scan)
		if C.Debug then print("[Zentynal] loot prompts found:", #prompts) end
	end
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	for _, e in ipairs(prompts) do
		local p = e.p
		if p.Parent and p.Enabled and C[e.k] and (not fired[p] or now - fired[p] >= C.Delay + 0.6) then
			local pos = posOf(p)
			if pos and (pos - root.Position).Magnitude <= math.min(p.MaxActivationDistance, C.Reach) then
				fired[p] = now
				pcall(fireproximityprompt, p)
				if C.Debug then print("[Zentynal] looted", p:GetFullName()) end
				return
			end
		end
	end
end)

local window = Hub.Create({ Game = "Rob Rush: Auto loot", Supported = true })
window:AddGroup("Rob Rush")
local tab = window:AddTab("Loot", "Movement")
local sec = tab:Section("Auto loot", "Left")
sec:Label("Fires loot prompts you are standing next to. It does not teleport or walk for you.")
sec:Toggle({ Text = "Auto loot", Default = C.Enabled, Callback = function(v) C.Enabled = v end })
sec:Toggle({ Text = "Loot nodes", Default = C.Nodes, Callback = function(v) C.Nodes = v end })
sec:Toggle({ Text = "Cash piles", Default = C.Cash, Callback = function(v) C.Cash = v end })
sec:Toggle({ Text = "Death bags", Default = C.Bags, Callback = function(v) C.Bags = v end })
sec:Toggle({ Text = "Cargo", Default = C.Cargo, Callback = function(v) C.Cargo = v end })
sec:Slider({ Text = "Loot reach (studs)", Min = 4, Max = 30, Default = C.Reach, Increment = 1, Callback = function(v) C.Reach = v end })
sec:Slider({ Text = "Delay between loots (s)", Min = 0.1, Max = 2, Default = C.Delay, Increment = 0.1, Callback = function(v) C.Delay = v end })
sec:Toggle({ Text = "Debug prints (F9)", Default = C.Debug, Callback = function(v) C.Debug = v end })
Hub.AddSettings(window)

ENV.ZentynalRobRushLoot = function()
	pcall(function() conn:Disconnect() end)
	pcall(function() window:Destroy() end)
end
