-- filename: test/ui-test.lua
-- Opens the Zentynal UI with lots of cards so layout problems are easy to spot.
-- Works in any game; changes nothing in the game.
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-fixes/test/ui-test.lua"))()
local ENV = (type(getgenv) == "function" and getgenv()) or _G
local REPO = (type(ENV.ZentynalRepo) == "string" and ENV.ZentynalRepo ~= "" and ENV.ZentynalRepo)
	or "https://raw.githubusercontent.com/HopeThisWorkPpp/Beyond-nen/ui-fixes/"
ENV.ZentynalRepo = REPO -- hub + lib load from the same branch
for _, g in ipairs((gethui and gethui() or game:GetService("CoreGui")):GetChildren()) do
	if g.Name == "ZentynalWindow" then pcall(function() g:Destroy() end) end
end

local Hub = assert(loadstring(game:HttpGet(REPO .. "ZentynalHub.lua?t=" .. tostring(os.time()), true), "@ZentynalHub"))()
local window = Hub.Create({ Game = "UI Test", Supported = true, Size = UDim2.fromOffset(820, 560), ToggleKey = Enum.KeyCode.RightShift })

window:AddGroup("UI Test")
for t = 1, 6 do
	local tab = window:AddTab("Test Tab " .. t, t % 2 == 0 and "Combat" or "Farm")
	for s = 1, 5 do
		local sec = tab:Section("Card " .. s, { Collapsed = (s == 5) })
		sec:Paragraph("Long text", string.rep("This line wraps to check that cards grow with their text. ", s))
		for i = 1, s + 1 do
			sec:Toggle({ Text = "Toggle " .. i, Default = i % 2 == 0, Callback = function() end })
		end
		sec:Slider({ Text = "Slider", Min = 0, Max = 100, Default = 50, Callback = function() end })
		sec:Dropdown({ Text = "Dropdown", Options = { "One", "Two", "Three" }, Default = "One", Callback = function() end })
		sec:Button({ Text = "Button", Callback = function() window:Notify({ Title = "Test", Content = "Button works", Duration = 3 }) end })
	end
end
Hub.AddSettings(window)
window:Notify({ Title = "UI Test", Content = "Check tabs and cards for overlap, collapse a card, then try Settings > UI Scale.", Duration = 6 })
