-- FREEFALL FallReset (Script, ServerScriptService)
-- Respawns players who fall and restores their latest rooftop-course checkpoint.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local function registerCheckpoint(checkpoint)
	if not checkpoint:IsA("BasePart") then
		return
	end
	checkpoint.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)
		if not player or player:GetAttribute("FREEFALLCheckpoint") == checkpoint.Name then
			return
		end
		player:SetAttribute("FREEFALLCheckpoint", checkpoint.Name)
		player:SetAttribute("FREEFALLCheckpointPosition", checkpoint.Position)
	end)
end

for _, checkpoint in ipairs(CollectionService:GetTagged("FREEFALLCheckpoint")) do
	registerCheckpoint(checkpoint)
end
CollectionService:GetInstanceAddedSignal("FREEFALLCheckpoint"):Connect(registerCheckpoint)

local function bindPlayer(player)
	player.CharacterAdded:Connect(function(character)
		local savedPosition = player:GetAttribute("FREEFALLCheckpointPosition")
		if typeof(savedPosition) == "Vector3" then
			local root = character:WaitForChild("HumanoidRootPart", 5)
			if root then
				character:PivotTo(CFrame.new(savedPosition, savedPosition + Vector3.new(1, 0, 0)))
			end
		end
	end)
end

Players.PlayerAdded:Connect(bindPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	bindPlayer(player)
end

while true do
	task.wait(0.5)
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and root.Position.Y < -60 then
			humanoid.Health = 0
		end
	end
end
