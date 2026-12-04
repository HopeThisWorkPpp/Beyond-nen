-- games/PracticalBasketball/meter.lua
-- Custom Meter + Perfect Timing window intercept

local PB      = require(script.Parent.core)
local Players = game:GetService("Players")
local RunSvc  = game:GetService("RunService")
local TweenSvc= game:GetService("TweenService")
local lp      = Players.LocalPlayer

local S = {
    -- Custom Meter
    changeMeter     = false,
    shape           = "Bar",        -- "Bar" | "Circle" | "Diamond" | "Custom"
    imageId         = "",           -- custom image asset id
    fillColor       = Color3.fromRGB(255, 255, 255),
    greenColor      = Color3.fromRGB(0, 255, 100),
    perfectColor    = Color3.fromRGB(0, 255, 255),
    fadeColor       = Color3.fromRGB(255, 100, 0),
    posX            = 0.5,
    posY            = 0.85,
    meterSize       = 200,          -- pixels wide
    moveX           = 0,
    moveY           = 0,
    hideGameMeter   = false,
    showText        = true,
    length          = 200,
    thickness       = 12,
    roundCorners    = true,
    outline         = true,
    climbingText    = true,
    greenText       = "NICE",
    perfectText     = "PERFECT",
    font            = Enum.Font.GothamBold,
    textSize        = 20,
    ownTextColor    = Color3.fromRGB(255, 255, 255),
    preview         = false,
}

local PM = {}

-- ── Build custom meter UI ─────────────────────────────────────────────
local screenGui, meterFrame, fillBar, greenZone, textLabel, outlineFrame
local meterPacket = nil     -- latest packet from MeterService.RegisterPacket
local fillTween   = nil

local function buildMeterUI()
    if screenGui then screenGui:Destroy() end

    screenGui = Instance.new("ScreenGui")
    screenGui.Name = "ZentynalMeter"
    screenGui.ResetOnSpawn = false
    screenGui.DisplayOrder = 999
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = lp.PlayerGui

    -- Outline frame
    outlineFrame = Instance.new("Frame")
    outlineFrame.Name = "Outline"
    outlineFrame.Size = UDim2.fromOffset(S.length + 4, S.thickness + 4)
    outlineFrame.Position = UDim2.new(
        S.posX + S.moveX, -((S.length + 4) / 2),
        S.posY + S.moveY, -((S.thickness + 4) / 2)
    )
    outlineFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    outlineFrame.BackgroundTransparency = S.outline and 0 or 1
    outlineFrame.BorderSizePixel = 0
    outlineFrame.Parent = screenGui
    if S.roundCorners then
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = outlineFrame
    end

    -- Background track
    meterFrame = Instance.new("Frame")
    meterFrame.Name = "Track"
    meterFrame.Size = UDim2.fromOffset(S.length, S.thickness)
    meterFrame.Position = UDim2.new(0, 2, 0, 2)
    meterFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    meterFrame.BorderSizePixel = 0
    meterFrame.Parent = outlineFrame
    if S.roundCorners then
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 4)
        c.Parent = meterFrame
    end

    -- Green zone indicator
    greenZone = Instance.new("Frame")
    greenZone.Name = "GreenZone"
    greenZone.Size = UDim2.fromOffset(1, S.thickness)
    greenZone.Position = UDim2.fromOffset(0, 0)
    greenZone.BackgroundColor3 = S.greenColor
    greenZone.BackgroundTransparency = 0.3
    greenZone.BorderSizePixel = 0
    greenZone.Parent = meterFrame
    if S.roundCorners then
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 4)
        c.Parent = greenZone
    end

    -- Fill bar (the moving indicator)
    fillBar = Instance.new("Frame")
    fillBar.Name = "Fill"
    fillBar.Size = UDim2.fromOffset(S.thickness, S.thickness)
    fillBar.Position = UDim2.fromOffset(0, 0)
    fillBar.BackgroundColor3 = S.fillColor
    fillBar.BorderSizePixel = 0
    fillBar.Parent = meterFrame
    if S.roundCorners then
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 4)
        c.Parent = fillBar
    end

    -- Text label
    textLabel = Instance.new("TextLabel")
    textLabel.Name = "MeterText"
    textLabel.Size = UDim2.fromOffset(S.length, 24)
    textLabel.Position = UDim2.new(0, 0, 0, -(S.textSize + 6))
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = S.ownTextColor
    textLabel.Font = S.font
    textLabel.TextSize = S.textSize
    textLabel.Text = ""
    textLabel.TextXAlignment = Enum.TextXAlignment.Center
    textLabel.Parent = meterFrame

    PM.gui = screenGui
end

-- ── Animate fill bar based on green window ────────────────────────────
local animConn
local function startMeterAnim(packet)
    if animConn then animConn:Disconnect() end
    if not meterFrame then return end

    -- packet structure from UpdateGreenWindow:
    -- {start, finish, perfect} in server timestamps or normalized [0..1]
    local gw = PB.GreenWindow
    local duration = (gw.finish - gw.start)
    if duration <= 0 then duration = 1 end

    -- green zone position on bar
    local greenStart = math.clamp((gw.start - gw.start) / duration, 0, 1)
    local greenEnd   = math.clamp((gw.finish - gw.start) / duration, 0, 1)
    local perfectPct = gw.perfect > 0
        and math.clamp((gw.perfect - gw.start) / duration, 0, 1)
        or 0.5

    -- draw green zone
    local zoneStartPx = greenStart * S.length
    local zoneWidthPx = (greenEnd - greenStart) * S.length
    greenZone.Position = UDim2.fromOffset(zoneStartPx, 0)
    greenZone.Size = UDim2.fromOffset(math.max(zoneWidthPx, 4), S.thickness)

    -- animate fill bar across bar
    fillBar.Position = UDim2.fromOffset(0, 0)
    fillBar.BackgroundColor3 = S.fillColor

    local t0 = tick()
    animConn = RunSvc.Heartbeat:Connect(function()
        if not fillBar or not fillBar.Parent then
            animConn:Disconnect(); return
        end
        local elapsed = tick() - t0
        local pct = math.clamp(elapsed / duration, 0, 1)
        local px = pct * (S.length - S.thickness)
        fillBar.Position = UDim2.fromOffset(px, 0)

        -- color shift: white → green zone → cyan perfect → fade
        if pct >= greenStart and pct <= greenEnd then
            local inZone = (pct - greenStart) / (greenEnd - greenStart)
            if math.abs(pct - perfectPct) < 0.05 then
                fillBar.BackgroundColor3 = S.perfectColor
            else
                fillBar.BackgroundColor3 = S.greenColor
            end
        else
            fillBar.BackgroundColor3 = S.fillColor
        end

        if pct >= 1 then animConn:Disconnect() end
    end)
end

-- ── Green/Perfect text flash ──────────────────────────────────────────
PB.Remotes.Output.OnClientEvent:Connect(function(result, ...)
    if not S.changeMeter or not textLabel then return end
    local isGreen = PB.LastGreen
    if isGreen then
        textLabel.Text = S.perfectText
        textLabel.TextColor3 = S.perfectColor
    else
        textLabel.Text = ""
    end
    task.delay(0.8, function()
        if textLabel then textLabel.Text = "" end
    end)
end)

-- ── Hook MeterService.RegisterPacket ─────────────────────────────────
-- This fires every time a shot meter is registered for the local player
PB.Remotes.MeterReg.OnClientEvent:Connect(function(packet, ...)
    meterPacket = packet
    if S.changeMeter then
        startMeterAnim(packet)
    end
end)

-- ── Hook UpdateGreenWindow for timing display ─────────────────────────
PB.Remotes.GreenWindow.OnClientEvent:Connect(function(data, ...)
    if S.changeMeter then
        startMeterAnim(data)
    end
end)

-- ── Hide / show native game meter ────────────────────────────────────
local function findNativeMeter()
    for _, gui in pairs(lp.PlayerGui:GetChildren()) do
        if gui.Name:lower():find("meter") or gui.Name:lower():find("shot") then
            return gui
        end
    end
    return nil
end

RunSvc.Heartbeat:Connect(function()
    if not S.changeMeter then return end
    local native = findNativeMeter()
    if native and native.Name ~= "ZentynalMeter" then
        native.Enabled = not S.hideGameMeter
    end
end)

-- ── Build/rebuild on toggle ───────────────────────────────────────────
function PM.toggle(on)
    S.changeMeter = on
    if on then
        buildMeterUI()
    else
        if screenGui then
            screenGui:Destroy()
            screenGui = nil
        end
    end
end

function PM.updateSettings(newSettings)
    for k, v in pairs(newSettings) do S[k] = v end
    if S.changeMeter then
        buildMeterUI()
    end
end

return { S = S, API = PM }
