-- Zentynal | Anime Champions X (free / keyed)
-- Place ID: 78266264678775
-- Loads the script parts in order and runs them as ONE chunk (shared local scope).
local env = (getgenv and getgenv()) or _G
local base = (type(env.ZentynalRepo) == "string" and env.ZentynalRepo ~= "" and env.ZentynalRepo) or "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"
local parts = { "01", "02", "03", "04", "05", "06", "07", "08" }
local buf = {}
for i, p in ipairs(parts) do
	local ok, src = pcall(game.HttpGet, game, base .. "scripts/acx/part" .. p .. ".lua")
	if not ok or type(src) ~= "string" or #src < 20 then
		warn("[Zentynal ACX] failed to download part " .. p)
		return
	end
	buf[i] = src
end
local fn, err = loadstring(table.concat(buf, "\n"), "=AnimeChampionX")
if not fn then warn("[Zentynal ACX] compile error: " .. tostring(err)) return end
return fn()
