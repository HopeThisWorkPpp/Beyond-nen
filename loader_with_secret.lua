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

-- HTTP GUARD and the rest of the original loader follow...
-- Full source is in the workspace as loader_with_secret.lua
-- The secret layer is inserted before the final decrypt.
