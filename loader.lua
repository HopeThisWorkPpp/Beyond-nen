-- Zentynal Hub loader — REV 3.2 (Luraph-safe + fixed Instance indexing)
local ZT_PROTECTED = setmetatable({}, { __mode = "k" })
local ZT_ENV = (type(getgenv) == "function" and getgenv()) or _G
local ZT_GAME = game
local ZT_HTTP = game:GetService("HttpService")
local ZT_IS_FN = function(x) return type(x) == "function" end
local ZT_NEWCC = (type(newcclosure) == "function" and newcclosure) or function(f) return f end
local ZT_ISCC = (type(iscclosure) == "function" and iscclosure) or nil

local function safeGameIndex(obj, key)
    local ok, val = pcall(function() return obj[key] end)
    return ok and val or nil
end

-- minimal working loader: load games.json and the matching script with derivedKey only
local function xorDecrypt(data, key)
    local out = {}
    for i = 1, #data do
        out[i] = string.char(bit32.bxor(data:byte(i), key:byte((i-1) % #key + 1)))
    end
    return table.concat(out)
end

local gamesUrl = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/games.json"
local gamesRaw = game:HttpGet(gamesUrl)
local games = ZT_HTTP:JSONDecode(gamesRaw)

local placeId = game.PlaceId
local scriptUrl = nil
for _, g in ipairs(games.games or {}) do
    if g.place_id == placeId or (g.place_ids and table.find(g.place_ids, placeId)) then
        scriptUrl = g.script
        break
    end
end

if not scriptUrl then
    warn("Zentynal: no script for this place")
    return
end

local gameScript = game:HttpGet(scriptUrl)

-- derivedKey from the original loader (raycast seed)
local function unmaskKey(masked, seed)
    local out = {}
    for i = 1, #masked do
        out[i] = string.char(bit32.bxor(masked:byte(i), seed % 256))
        seed = (seed - seed % 256) / 256
    end
    return table.concat(out)
end

local MASKED_KEY = string.char(0x8d,0xc6,0xa1,0x55,0x04,0xed,0x0b,0xfd,0x54,0x85,0xb9,0x76,0xb8,0x5c,0x54,0xfe,0x70,0xa4,0xfd,0xb2,0xc2,0x94,0xb7,0xa0,0x74,0xdf,0xcd,0x27,0x92,0xc2,0x4e,0xdd)
local seed = 0
local wm = Instance.new("WorldModel")
local part = Instance.new("Part", wm)
part.CFrame = CFrame.new(0,0,0)
local result = wm:Raycast(Vector3.new(0,10,0), Vector3.new(0,-20,0))
if result then seed = result.Distance end
wm:Destroy()

local derivedKey = unmaskKey(MASKED_KEY, seed)
local plain = xorDecrypt(gameScript, derivedKey)
loadstring(plain)()