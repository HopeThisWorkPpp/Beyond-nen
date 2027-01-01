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

-- load games.json and run the matching script
local gamesUrl = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/games.json"
local gamesRaw = game:HttpGet(gamesUrl)
local games = ZT_HTTP:JSONDecode(gamesRaw)

local placeId = game.PlaceId
local scriptUrl = nil
for _, g in ipairs(games.games or {}) do
    local ids = g.place_ids or {g.place_id}
    for _, id in ipairs(ids) do
        if id == placeId then
            scriptUrl = g.script
            break
        end
    end
    if scriptUrl then break end
end

if not scriptUrl then
    warn("Zentynal: no script for this place")
    return
end

local gameScript = game:HttpGet(scriptUrl)
loadstring(gameScript)()