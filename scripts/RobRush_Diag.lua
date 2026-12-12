-- Rob Rush diagnostic: prints every ProximityPrompt within 60 studs, with its parent chain.
-- Stand next to a loot spot, run this, then copy the output from the console (F9 / Developer Console).
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
print("[Diag] fireproximityprompt:", type(fireproximityprompt))
print("[Diag] workspace children with Loot/RR in name:")
for _, c in ipairs(workspace:GetChildren()) do
	if c.Name:find("Loot") or c.Name:find("RR") or c.Name:find("Cash") then print("  ", c.Name, c.ClassName) end
end
local total, near = 0, 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		total += 1
		local a = d.Parent
		local pos = a and ((a:IsA("Attachment") and a.WorldPosition) or (a:IsA("BasePart") and a.Position) or (a:IsA("Model") and a:GetPivot().Position))
		if root and pos and (pos - root.Position).Magnitude <= 60 then
			near += 1
			local chain, o = {}, d
			while o and o ~= workspace do table.insert(chain, o.Name); o = o.Parent end
			print(string.format("[Diag] %.0f studs | enabled=%s | action=%s | %s", (pos - root.Position).Magnitude, tostring(d.Enabled), d.ActionText, table.concat(chain, " < ")))
		end
	end
end
print("[Diag] total prompts:", total, "within 60 studs:", near)
