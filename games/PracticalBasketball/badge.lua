-- games/PracticalBasketball/badge.lua
-- Badge Farm, Rec auto-ready, webhooks, auto watch ad

local PB   = require(script.Parent.core)
local Http = game:GetService("HttpService")
local lp   = game:GetService("Players").LocalPlayer
local ARS  = game:GetService("ReplicatedStorage").Aero.AeroRemoteServices

local S = {
    -- Badge Farm
    badgeFarmOn     = false,
    badgeMode       = "Park",       -- "Park" | "Rec" | "1v1"
    anyRegion       = true,
    autoPlayGames   = true,
    leaveAfterScore = 10,
    webhookURL      = "",
    sendMatchResults= false,

    -- Rec
    autoReadyOn     = false,
    autoLeaveRec    = false,
    recLeaveAfter   = 30,       -- points scored before leaving
    autoJumpBall    = false,
    jumpOn          = "Tip",    -- "Tip" | "Captain"
    jumpBallTiming  = 0.15,     -- seconds before tip to press jump
    autoWatchAd     = false,

    -- Webhook
    testWebhook     = false,
}

local PBdg = {}

-- ── Webhook send ──────────────────────────────────────────────────────
local function sendWebhook(url, data)
    if url == "" or url == nil then return end
    pcall(function()
        Http:PostAsync(url, Http:JSONEncode({
            content = nil,
            embeds = {{
                title = "Practical Basketball — Match Result",
                description = data,
                color = 0x00ff88,
            }}
        }))
    end)
end

-- ── Auto Watch Ad ─────────────────────────────────────────────────────
task.spawn(function()
    while true do
        if S.autoWatchAd then
            pcall(function()
                local status = ARS.AdRewardService.GetStatus:InvokeServer()
                if status and status.Available then
                    ARS.AdRewardService.Watch:InvokeServer()
                end
            end)
        end
        task.wait(60)   -- check every minute
    end
end)

-- ── Auto Ready (Rec) ──────────────────────────────────────────────────
-- Whistle event fires when matchmaking starts, court events include ready state
PB.Remotes.Whistle.OnClientEvent:Connect(function(event, data)
    if not S.autoReadyOn then return end
    if type(event) == "string" then
        local ev = event:lower()
        if ev:find("ready") or ev:find("waiting") or ev:find("lobby") then
            task.wait(0.5)
            pcall(function()
                -- fire the ready confirmation
                ARS.CourtService.PickupAI:InvokeServer("ready")
            end)
        end
    end
end)

-- ── Auto Jump Ball ────────────────────────────────────────────────────
PB.Remotes.Captain.OnClientEvent:Connect(function(captainId, ...)
    if not S.autoJumpBall then return end
    if captainId == lp.UserId then
        task.wait(S.jumpBallTiming)
        pcall(function() PB.Remotes.Jump:FireServer() end)
    end
end)

-- ── Score tracker for Leave After ─────────────────────────────────────
local sessionScore = 0
PB.Remotes.Net.OnClientEvent:Connect(function(scorer, pts, ...)
    if scorer == lp.Name or scorer == lp.UserId then
        sessionScore = sessionScore + (pts or 2)
        if S.autoLeaveRec and sessionScore >= S.recLeaveAfter then
            sessionScore = 0
            task.wait(2)
            pcall(function()
                ARS.InterfaceService.LeaveRec:InvokeServer()
            end)
        end
    end
end)

-- ── Match summary → webhook ───────────────────────────────────────────
PB.Remotes.Summary.OnClientEvent:Connect(function(data, ...)
    if not S.sendMatchResults or S.webhookURL == "" then return end
    local msg = "Match ended"
    if type(data) == "table" then
        msg = string.format(
            "W/L: %s | Pts: %s | Reb: %s | Ast: %s",
            tostring(data.Result or "?"),
            tostring(data.Points or lp:GetAttribute("Points") or 0),
            tostring(data.Rebounds or lp:GetAttribute("Rebounds") or 0),
            tostring(data.Assists or lp:GetAttribute("Assists") or 0)
        )
    else
        msg = string.format(
            "Match ended | Pts: %d | Reb: %d",
            lp:GetAttribute("Points") or 0,
            lp:GetAttribute("Rebounds") or 0
        )
    end
    sendWebhook(S.webhookURL, msg)
end)

-- ── Badge Farm loop ────────────────────────────────────────────────────
task.spawn(function()
    while true do
        if S.badgeFarmOn and S.autoPlayGames then
            local scored = lp:GetAttribute("Points") or 0
            if scored >= S.leaveAfterScore then
                if S.sendMatchResults then
                    sendWebhook(S.webhookURL, "Badge farm: score target hit, leaving")
                end
                pcall(function()
                    ARS.InterfaceService.LeaveRec:InvokeServer()
                end)
                task.wait(5)
                -- rejoin via TeleportService
                pcall(function()
                    ARS.TeleportService.JoinPlace:InvokeServer({
                        AnyRegion = S.anyRegion,
                        Mode = S.badgeMode,
                    })
                end)
            end
        end
        task.wait(5)
    end
end)

-- test webhook button handler
function PBdg.testHook()
    sendWebhook(S.webhookURL, "Test webhook from Zentynal Hub — PB Script")
end

return { S = S, API = PBdg }
