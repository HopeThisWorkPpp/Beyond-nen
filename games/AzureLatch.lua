-- Azure Latch | Zentynal UI
-- Loads the Azure Latch logic (scripts/Azure latch) and swaps its evohub UI for the Zentynal UI.
local _G_ = getgenv and getgenv() or _G
if _G.AzlScriptLoaded then
    warn("[Azl] Script was already executed!")
    return
end

local SRC_URL = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/scripts/Azure%20latch"

local buildUI = function()
-- ===== Zentynal UI adapter (replaces the evohub library) =====
local Hub
do
    local ok, res = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/ZentynalHub.lua?t=" .. tostring(os.time()), true))()
    end)
    if not ok or type(res) ~= "table" then
        error("[Azure Latch] Could not load ZentynalHub: " .. tostring(res))
    end
    Hub = res
end

local ZWindow, ZLib = Hub.Create({ Game = "Azure Latch", Supported = true })
local UIS = game:GetService("UserInputService")
local HttpSvc = game:GetService("HttpService")

local L = {}
L.ConfigSystem = {
    Elements = {},
    CurrentConfig = "azl",
    AutoSave = false,
    Folder = "ZentynalAzureLatch",
}
local CS = L.ConfigSystem
local Elements = CS.Elements

-- ---------- config save / load ----------
local function configPath(name)
    return CS.Folder .. "/" .. tostring(name or CS.CurrentConfig) .. ".json"
end

local function serialize(el)
    if el.Kind == "Keybind" then
        return { Key = el.Key and el.Key.Name or nil, Mode = el.Mode }
    elseif el.Kind == "ColorPicker" then
        local c = el.Value
        return { R = c.R, G = c.G, B = c.B }
    end
    return el.Value
end

local function applyValue(el, v)
    if el.Kind == "Keybind" then
        if type(v) == "table" then
            if v.Mode then el.Mode = v.Mode end
            if v.Key and Enum.KeyCode[v.Key] then
                el:SetKey(Enum.KeyCode[v.Key])
            end
        end
    elseif el.Kind == "ColorPicker" then
        if type(v) == "table" and v.R then
            el:SetValue(Color3.new(v.R, v.G, v.B), true)
        end
    elseif v ~= nil then
        el:SetValue(v, true)
    end
end

function CS.Save(name)
    if not (writefile and makefolder and isfolder) then return false end
    local data = {}
    for path, el in pairs(Elements) do
        local ok, val = pcall(serialize, el)
        if ok then data[path] = val end
    end
    local ok = pcall(function()
        if not isfolder(CS.Folder) then makefolder(CS.Folder) end
        writefile(configPath(name), HttpSvc:JSONEncode(data))
    end)
    return ok
end

function CS.Load(name)
    if not (readfile and isfile) then return false end
    local path = configPath(name)
    local okE, exists = pcall(isfile, path)
    if not okE or not exists then return false end
    local ok, data = pcall(function() return HttpSvc:JSONDecode(readfile(path)) end)
    if not ok or type(data) ~= "table" then return false end
    CS.Loading = true
    for p, v in pairs(data) do
        local el = Elements[p]
        if el then pcall(applyValue, el, v) end
    end
    CS.Loading = false
    return true
end

local saveQueued = false
local function queueSave()
    if CS.Loading or not CS.AutoSave or saveQueued then return end
    saveQueued = true
    task.delay(1, function()
        saveQueued = false
        CS.Save(CS.CurrentConfig)
    end)
end

-- ---------- window ----------
local W = {}
function W:CreateTopTab(name)
    ZWindow:AddGroup(name)
    return { Name = name }
end

-- All character categories share ONE "Characters" tab. A dropdown shows one character at a time.
local Chars = { Tab = nil, Names = {}, Sections = {}, Selected = nil, Selector = nil }

local function applyCharVisibility()
    for name, list in pairs(Chars.Sections) do
        for _, z in ipairs(list) do
            pcall(function() z.Instance.Visible = (name == Chars.Selected) end)
        end
    end
end

local function ensureCharsTab(top)
    if Chars.Tab then return Chars.Tab end
    local tab = ZWindow:AddTab("Characters", "Player", { Group = top.Name })
    Chars.Tab = tab
    local selSec = tab:Section("Character", "Left")
    Chars.Selector = selSec:Dropdown({
        Text = "Character",
        Options = {},
        Callback = function(v)
            Chars.Selected = v
            applyCharVisibility()
            ZWindow:_relayout()
        end,
    })
    -- keep the selector visible while searching and make search reach every character
    function tab:Filter(q)
        local hits = 0
        for _, sec in ipairs(self.Sections) do
            if q == "" then
                sec:Filter("")
                local owner
                for name, list in pairs(Chars.Sections) do
                    for _, z in ipairs(list) do if z == sec then owner = name end end
                end
                if owner then sec.Instance.Visible = (owner == Chars.Selected) end
            elseif sec:Filter(q) then
                hits = hits + 1
            end
        end
        return hits
    end
    return tab
end

function W:CreateCategory(top, name)
    local tabName = (name == "Settings") and "Misc" or name
    if top.Name == "Player" and name ~= "Base Moves" then
        local tab = ensureCharsTab(top)
        table.insert(Chars.Names, name)
        Chars.Sections[name] = {}
        if not Chars.Selected then Chars.Selected = name end
        pcall(function() Chars.Selector.SetOptions(Chars.Selector, Chars.Names, true) end)
        pcall(function() Chars.Selector:Set(Chars.Selected, true) end)
        return { Name = name, Top = top, Tab = tab, Char = name }
    end
    local tab = ZWindow:AddTab(tabName, top.Name, { Group = top.Name })
    return { Name = name, Top = top, Tab = tab }
end

function W:SetToggleKey(k) pcall(function() ZWindow:SetToggleKey(k) end) end
function W:SetVisible(v) pcall(function() ZWindow:SetOpen(v and true or false) end) end
function W:Toggle() pcall(function() ZWindow:Toggle() end) end
function W:SetUIScale(p) pcall(function() ZWindow:SetScale((tonumber(p) or 100) / 100) end) end
W.Watermark = { SetVisible = function() end }

function L:CreateWindow() return W end

function L:CreateSection(cat, name, column)
    local sec = { Name = name, Cat = cat }
    if name == "UI Settings" then
        sec.Stub = true -- Zentynal's own Settings tab already covers these
        return sec
    end
    local side = (tostring(column or "left"):lower() == "right") and "Right" or "Left"
    sec.Z = cat.Tab:Section(name, side)
    if cat.Char then
        table.insert(Chars.Sections[cat.Char], sec.Z)
        sec.Z.Instance.Visible = (cat.Char == Chars.Selected)
    end
    return sec
end

function L:CreateNotification(cfg)
    cfg = cfg or {}
    pcall(function()
        ZWindow:Notify({ Title = "Azure Latch", Content = tostring(cfg.Message or ""), Duration = cfg.Duration or 3 })
    end)
end
function L:LoadNotificationSounds() end
function L:UpdateAccentColor() end

-- ---------- helpers ----------
local function pathOf(sec, name)
    return sec.Cat.Top.Name .. "_" .. sec.Cat.Name .. "_" .. sec.Name .. "_" .. name
end

local function register(sec, cfg, el)
    el.Name = cfg.Name
    el.Path = pathOf(sec, cfg.Name)
    Elements[el.Path] = el
    return el
end

local function stubEl(cfg, kind)
    local el = { Kind = kind, Name = cfg.Name, Value = cfg.Default }
    function el:SetValue(v) self.Value = v end
    function el:GetValue() return self.Value end
    return el
end

local function fire(el, cfg, v)
    if cfg.Callback then task.spawn(cfg.Callback, v) end
end

-- ---------- toggle ----------
function L:CreateToggle(sec, cfg)
    if sec.Stub then
        local s = stubEl(cfg, "Toggle")
        if cfg.Callback then task.defer(cfg.Callback, cfg.Default) end
        return s
    end
    local el = { Kind = "Toggle", Value = cfg.Default and true or false }
    el.Z = sec.Z:Toggle({
        Text = cfg.Name,
        Default = el.Value,
        Callback = function(v)
            el.Value = v and true or false
            fire(el, cfg, el.Value)
            queueSave()
        end,
    })
    function el:SetValue(v, skipSave)
        v = v and true or false
        self.Value = v
        pcall(function() self.Z:Set(v, true) end)
        fire(self, cfg, v)
        if not skipSave then queueSave() end
    end
    function el:GetValue() return self.Value end
    register(sec, cfg, el)
    if el.Value then fire(el, cfg, true) end
    return el
end

-- ---------- slider ----------
function L:CreateSlider(sec, cfg)
    if sec.Stub then
        local s = stubEl(cfg, "Slider")
        if cfg.Callback then task.defer(cfg.Callback, cfg.Default) end
        return s
    end
    local min, max = cfg.Min or 0, cfg.Max or 100
    local step = cfg.Step or 1
    local def = cfg.Default or min
    local suffix = tostring(cfg.Suffix or ""):gsub("%%", "%%%%")
    local decimals = 0
    local s = string.format("%.6f", step):gsub("0+$", "")
    local frac = s:match("%.(%d*)$")
    if frac then decimals = #frac end
    local fmt = (decimals == 0) and ("%d" .. suffix) or ("%." .. decimals .. "f" .. suffix)
    local mult = 10 ^ decimals
    local function snap(v) return math.floor(v * mult + 0.5) / mult end

    local el = { Kind = "Slider", Value = def }
    el.Z = sec.Z:Slider({
        Text = cfg.Name, Min = min, Max = max, Default = def,
        Increment = step, Format = fmt,
        Callback = function(v)
            v = snap(v)
            el.Value = v
            fire(el, cfg, v)
            queueSave()
        end,
    })
    function el:SetValue(v, skipSave)
        v = snap(math.clamp(tonumber(v) or def, min, max))
        self.Value = v
        pcall(function() self.Z:Set(v, true) end)
        fire(self, cfg, v)
        if not skipSave then queueSave() end
    end
    function el:GetValue() return self.Value end
    register(sec, cfg, el)
    fire(el, cfg, el.Value)
    return el
end

-- ---------- dropdown ----------
function L:CreateDropdown(sec, cfg)
    if sec.Stub then return stubEl(cfg, "Dropdown") end
    local opts = cfg.Options or {}
    local def = cfg.Default
    if def == nil then def = opts[1] end
    local el = { Kind = "Dropdown", Value = def, Options = opts }
    el.Z = sec.Z:Dropdown({
        Text = cfg.Name, Options = opts, Default = def,
        Callback = function(v)
            el.Value = v
            fire(el, cfg, v)
            queueSave()
        end,
    })
    function el:SetValue(v, skipSave)
        self.Value = v
        pcall(function() self.Z:Set(v, true) end)
        fire(self, cfg, v)
        if not skipSave then queueSave() end
    end
    function el:GetValue() return self.Value end
    function el:Refresh(newOpts, keep)
        if keep == nil then keep = true end
        self.Options = newOpts or {}
        pcall(function() self.Z.SetOptions(self.Z, self.Options, keep) end)
        local cur = self.Z.Get and self.Z.Get()
        if cur ~= nil then self.Value = cur end
    end
    el.SetOptions = el.Refresh
    register(sec, cfg, el)
    if def ~= nil then fire(el, cfg, def) end
    return el
end

-- ---------- color picker ----------
function L:CreateColorPicker(sec, cfg)
    if sec.Stub then
        local s = stubEl(cfg, "ColorPicker")
        if cfg.Callback then task.defer(cfg.Callback, cfg.Default) end
        return s
    end
    local def = cfg.Default or Color3.new(1, 1, 1)
    local el = { Kind = "ColorPicker", Value = def, Color = def }
    el.Z = sec.Z:ColorPicker({
        Text = cfg.Name, Default = def,
        Callback = function(c)
            el.Value, el.Color = c, c
            fire(el, cfg, c)
            queueSave()
        end,
    })
    function el:SetValue(c, skipSave)
        if typeof(c) ~= "Color3" then return end
        self.Value, self.Color = c, c
        pcall(function() self.Z:Set(c, true) end)
        fire(self, cfg, c)
        if not skipSave then queueSave() end
    end
    function el:GetValue() return self.Value end
    register(sec, cfg, el)
    fire(el, cfg, def)
    return el
end

-- ---------- button ----------
function L:CreateButton(sec, cfg)
    if sec.Stub then return stubEl(cfg, "Button") end
    local el = { Kind = "Button" }
    el.Z = sec.Z:Button({ Text = cfg.Name, Callback = function() fire(el, cfg) end })
    return el
end

-- ---------- text input ----------
function L:CreateInput(sec, cfg)
    if sec.Stub then return stubEl(cfg, "Input") end
    local el = { Kind = "Input", Value = cfg.Default or "" }
    el.Z = sec.Z:TextBox({
        Text = cfg.Name, Default = el.Value, Placeholder = cfg.Placeholder,
        Callback = function(text)
            el.Value = text
            fire(el, cfg, text)
            queueSave()
        end,
    })
    function el:SetValue(v, skipSave)
        v = tostring(v or "")
        self.Value = v
        pcall(function() self.Z:Set(v) end)
        fire(self, cfg, v)
        if not skipSave then queueSave() end
    end
    function el:GetValue() return self.Value end
    register(sec, cfg, el)
    return el
end

-- ---------- keybind (own Toggle/Hold logic on top of Zentynal's key row) ----------
local function matches(input, key)
    if not key then return false end
    if key.EnumType == Enum.KeyCode then return input.KeyCode == key end
    return input.UserInputType == key
end

function L:CreateKeybind(sec, cfg)
    local el = {
        Kind = "Keybind",
        Key = cfg.Default,
        Mode = cfg.Mode or "Toggle",
        Active = false,
        Callback = cfg.Callback,
        ManualWatermark = cfg.ManualWatermark,
    }
    function el:SetKey(k)
        self.Key = k
        if self.Z then pcall(function() self.Z:Set(k) end) end
    end
    function el:SetActive(a)
        self.Active = a and true or false
        if self.Callback then task.spawn(self.Callback, self.Active) end
    end
    function el:SetValue(v)
        if type(v) == "table" then
            if v.Mode then self.Mode = v.Mode end
            if v.Key then self:SetKey(v.Key) end
        end
    end
    function el:GetValue() return { Key = self.Key, Mode = self.Mode } end

    if sec.Stub then
        el.Name = cfg.Name
        -- the UI toggle key is driven through Window:SetToggleKey by the script
        el.SetKey = function(self, k)
            self.Key = k
        end
        return el
    end

    el.Z = sec.Z:Keybind({
        Text = cfg.Name,
        Default = cfg.Default,
        Changed = function(k)
            el.Key = k
            queueSave()
        end,
    })

    local conns = ZWindow._conns
    local function onBegin(input, gp)
        if gp or not matches(input, el.Key) then return end
        if el.Mode == "Toggle" then
            el:SetActive(not el.Active)
        else
            el:SetActive(true)
        end
    end
    local function onEnd(input)
        if el.Mode == "Hold" and el.Active and matches(input, el.Key) then
            el:SetActive(false)
        end
    end
    local c1 = UIS.InputBegan:Connect(onBegin)
    local c2 = UIS.InputEnded:Connect(onEnd)
    if conns then table.insert(conns, c1) table.insert(conns, c2) end

    register(sec, cfg, el)
    return el
end

L.Hub = Hub
L.ZWindow = ZWindow
return L

end

local Library = buildUI()
_G_.__AzlZentynalLibrary = Library

local ok, src = pcall(function() return game:HttpGet(SRC_URL .. "?t=" .. tostring(os.time()), true) end)
if not ok or type(src) ~= "string" or #src < 1000 then
    error("[Azure Latch] Could not download the script logic: " .. tostring(src))
end

local pattern = 'loadstring%(game:HttpGet%(%s*"https://evohub%.asia/files/updatedui%.lua",%s*true%)%)%(%)'
local s, e = src:find(pattern)
if not s then
    error("[Azure Latch] Could not find the UI library line in the source.")
end
src = src:sub(1, s - 1) .. "getgenv().__AzlZentynalLibrary" .. src:sub(e + 1)
src = src .. "\npcall(function() Library.Hub.AddSettings(Library.ZWindow) end)\n"

local fn, err = loadstring(src, "=AzureLatch")
if not fn then error("[Azure Latch] Compile error: " .. tostring(err)) end
fn()
