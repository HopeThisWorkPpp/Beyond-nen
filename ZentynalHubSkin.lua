-- TEST ENTRY (branch ui-per-game-skin): loads the hub, then the per-game skin on top.
-- Usage in an executor:
--   getgenv().ZentynalRepo = "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-per-game-skin/"
--   loadstring(game:HttpGet(getgenv().ZentynalRepo .. "ZentynalHubSkin.lua"))()
-- Then run a game script that calls ZentynalHub.Create (the Hub is cached in getgenv().ZentynalHub).
local ENV = (type(getgenv) == "function" and getgenv()) or _G
local REPO = (type(ENV.ZentynalRepo) == "string" and ENV.ZentynalRepo ~= "" and ENV.ZentynalRepo)
	or "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/main/"
local Hub = loadstring(game:HttpGet(REPO .. "ZentynalHub.lua", true), "@ZentynalHub")()
local Skin = loadstring(game:HttpGet(REPO .. "ZentynalSkin.lua", true), "@ZentynalSkin")()
Skin.Install(Hub)
return Hub
