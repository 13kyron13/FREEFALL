-- FREEFALL FallReset (Script, ServerScriptService)
-- Respawns anyone who falls off the world.
local Players = game:GetService("Players")
while true do
	task.wait(0.5)
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if root and hum and root.Position.Y < -60 then
			hum.Health = 0
		end
	end
end
