-- Rob Rush Ultimate (Nezgy) - Zentynal UI build
-- Loads the original script from this repo and swaps its custom UI for the Zentynal Hub UI.
-- All game logic and every setting are unchanged.
local SRC_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/nezgy"
local src = game:HttpGet(SRC_URL)
assert(type(src) == "string" and #src > 1000, "[Zentynal] could not download base script")

local function find(p) return string.find(src, p, 1, true) end
local a = find("local function initUI()")
local b = find("    local sSilent = addSection(tCombat")
local c = find("    local sDisc = addSection(tConfig")
local d = find("-- Main Loops & Unload")
assert(a and b and c and d and a < b and b < c and c < d, "[Zentynal] base script layout changed")

local HUBLOAD = [==[
-- Zentynal Hub (UI)
local GENV_ = (getgenv and getgenv()) or _G
local HUB_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua"
local okHub, Hub = pcall(function()
    return GENV_.ZentynalHub or loadstring(game:HttpGet(HUB_URL))()
end)
if not okHub or type(Hub) ~= "table" then
    error("[Zentynal] Failed to load the hub: " .. tostring(Hub))
end
]==]
local SHIM = [==[
local function initUI()
    local Window = Hub.Create({ Game = "Rob Rush" })
    UI.Window = Window
    Window:AddGroup("Rob Rush")

    local function ctrlReg(tbl, key, ctrl)
        if ctrl then
            table.insert(RefreshCallbacks, function()
                pcall(function() ctrl:Set(tbl[key], true) end)
            end)
        end
        return ctrl
    end

    local sideCount = setmetatable({}, { __mode = "k" })
    local ICONS = { Combat = "Combat", Weapons = "Weapon", Visuals = "Visuals", Movement = "Movement", Vehicle = "Movement", World = "Visuals", Misc = "Config" }
    local function createTab(name)
        return Window:AddTab(name, ICONS[name] or "Config")
    end
    local function addSection(tab, title)
        local n = (sideCount[tab] or 0) + 1
        sideCount[tab] = n
        return tab:Section(title, (n % 2 == 1) and "Left" or "Right")
    end
    local function addToggle(sec, label, tbl, key, onChange)
        return ctrlReg(tbl, key, sec:Toggle({
            Text = label, Default = tbl[key] == true,
            Callback = function(v)
                if type(v) ~= "boolean" then return end
                tbl[key] = v
                if onChange then pcall(onChange, v) end
            end,
        }))
    end
    local function addSlider(sec, label, tbl, key, minV, maxV, step, suffix, onChange)
        local text = (suffix and suffix ~= "") and (label .. " (" .. suffix .. ")") or label
        return ctrlReg(tbl, key, sec:Slider({
            Text = text, Min = minV, Max = maxV, Default = tbl[key], Increment = step,
            Format = (step >= 1) and "%d" or "%s",
            Callback = function(v)
                v = tonumber(v)
                if not v then return end
                tbl[key] = v
                if onChange then pcall(onChange, v) end
            end,
        }))
    end
    local function addDropdown(sec, label, tbl, key, options, onChange)
        return ctrlReg(tbl, key, sec:Dropdown({
            Text = label, Options = options, Default = tbl[key],
            Callback = function(v)
                if type(v) ~= "string" then return end
                tbl[key] = v
                if onChange then pcall(onChange, v) end
            end,
        }))
    end
    local function addKeybind(sec, label, tbl, key)
        return ctrlReg(tbl, key, sec:Keybind({
            Text = label, Default = tbl[key],
            Changed = function(k) tbl[key] = k end,
        }))
    end
    local function addButtonRow(sec, leftText, leftFn, rightText, rightFn)
        sec:Button({ Text = leftText, Callback = leftFn })
        if rightText and rightFn then sec:Button({ Text = rightText, Callback = rightFn }) end
    end
    local function addSearchBox(sec, placeholder, tbl, key)
        return sec:TextBox({
            Text = placeholder, Placeholder = placeholder, Default = tostring(tbl[key] or ""),
            Callback = function(v) tbl[key] = v; LastWorldRebuildAt = 0 end,
        })
    end
    local function notify(title, msg, kind)
        pcall(function() Window:Notify({ Title = title, Content = msg, Type = kind or "info", Duration = 4 }) end)
    end

    local tCombat   = createTab("Combat")
    local tWeapons  = createTab("Weapons")
    local tESP      = createTab("Visuals")
    local tMove     = createTab("Movement")
    local tVehicle  = createTab("Vehicle")
    local tWorld    = createTab("World")
    local tConfig   = createTab("Misc")

]==]
local TAIL = [==[
    local sDisc = addSection(tConfig, "Community Discord")
    sDisc:Label(DISCORD_INVITE)
    addButtonRow(sDisc, "Copy Discord Invite", function()
        local clip = setclipboard or toclipboard or (Clipboard and Clipboard.set)
        if clip then pcall(clip, DISCORD_INVITE) end
        notify("Community Discord", "Invite copied: " .. DISCORD_INVITE, "success")
    end)

    local sCfg = addSection(tConfig, "Config Profiles")
    addDropdown(sCfg, "Config Profile", State.Misc, "Profile", { "Default", "Legit", "Rage", "Loot" })
    addButtonRow(sCfg, "Save Profile", function()
        local ok = saveConfig(State.Misc.Profile)
        notify("Config", ok and ("Saved: " .. tostring(State.Misc.Profile)) or "Saving not available", ok and "success" or "warn")
    end, "Load Profile", function()
        local ok = loadConfig(State.Misc.Profile, function()
            for _, cb in ipairs(RefreshCallbacks) do pcall(cb) end
        end)
        notify("Config", ok and ("Loaded: " .. tostring(State.Misc.Profile)) or "No profile found", ok and "success" or "warn")
    end)
    sCfg:Label("UI toggle key, theme and scale are in the Settings tab.")

    local sStat = addSection(tConfig, "Session Stats")
    local statLbl = sStat:Label("...")
    local acLbl = sStat:Label("AC Status: ...")
    addButtonRow(sStat, "Unload Script", function() if unloadAll then unloadAll() end end)

    task.spawn(function()
        while not Unloaded do
            local strikes = tonumber(LocalPlayer:GetAttribute("RRACStrikes") or 0) or 0
            local stage = tostring(LocalPlayer:GetAttribute("RRACStage") or 0)
            local lim = LocalPlayer.Character and LocalPlayer.Character:GetAttribute("RRCombatSpeedLimit")
            pcall(function()
                acLbl:Set(string.format("AC Status: Strikes=%d | Stage=%s | CombatLimit=%.1f", strikes, stage, tonumber(lim) or 0))
                local pingMs = 0
                pcall(function()
                    local net = StatsService and StatsService:FindFirstChild("Network")
                    local ssi = net and net:FindFirstChild("ServerStatsItem")
                    local dp = ssi and ssi:FindFirstChild("Data Ping")
                    if dp then pingMs = math.floor(dp:GetValue() + 0.5) end
                end)
                local el = math.floor(os.clock() - SessionStartClock)
                statLbl:Set(string.format("FPS: %d | Ping: %dms | Players: %d/%d | Session: %dm %ds",
                    math.max(1, math.floor(CurrentFPS + 0.5)), pingMs, #Players:GetPlayers(), Players.MaxPlayers, math.floor(el / 60), el % 60))
            end)
            UI.Open = Window._open ~= false
            task.wait(0.6)
        end
    end)

    trackConn(UserInputService.InputBegan, function(inp, gp)
        if Unloaded then return end
        if inp.KeyCode == State.World.FreecamKey and not gp and not UserInputService:GetFocusedTextBox() then
            setFreecam(not State.World.FreecamEnabled)
            for _, cb in ipairs(RefreshCallbacks) do pcall(cb) end
        end
    end)

    Hub.AddSettings(Window)
    notify("Zentynal", "Rob Rush Ultimate loaded - RightShift = menu", "success")
end
]==]

local rest = string.sub(src, d)
local oldDestroy = "if UI.ScreenGui and UI.ScreenGui.Parent then UI.ScreenGui:Destroy() end"
local s, e = string.find(rest, oldDestroy, 1, true)
if s then
    rest = string.sub(rest, 1, s - 1) .. "if UI.Window then pcall(function() UI.Window:Destroy() end) end" .. string.sub(rest, e + 1)
end

local out = string.sub(src, 1, a - 1) .. HUBLOAD .. SHIM .. string.sub(src, b, c - 1) .. TAIL .. "\n" .. rest
local fn, err = loadstring(out)
assert(fn, "[Zentynal] build failed: " .. tostring(err))
return fn()
