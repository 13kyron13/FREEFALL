-- FREEFALL WorldAnimator (Script, ServerScriptService)
-- Drives moving machinery in the world and slows it down during Time Shift.
--
-- Tag a Part "Mover" and give it these attributes:
--   MoverKind = "Slide": Offset (Vector3, total travel), Period (seconds for there-and-back), Phase (seconds)
--   MoverKind = "Spin":  Axis (Vector3), Speed (degrees/second), Phase (seconds)
--   Kill = true (optional): touching it resets the player
-- The Workspace attribute "TimeScale" mirrors the current Time Shift (1 = normal).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local remote = ReplicatedStorage:FindFirstChild("FREEFALL_TimeShiftEvent")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "FREEFALL_TimeShiftEvent"
	remote.Parent = ReplicatedStorage
end

local targetScale = 1
local currentScale = 1
local token = 0
local lastShift = {}
workspace:SetAttribute("TimeScale", 1)

remote.OnServerEvent:Connect(function(player, scale, duration)
	if typeof(scale) ~= "number" or typeof(duration) ~= "number" then
		return
	end
	scale = math.clamp(scale, 0.1, 1)
	duration = math.clamp(duration, 0.5, 6)

	local now = os.clock()
	if lastShift[player] and now - lastShift[player] < 1 then
		return
	end
	lastShift[player] = now

	token = token + 1
	local myToken = token
	targetScale = scale
	workspace:SetAttribute("TimeScale", scale)
	task.delay(duration, function()
		if token == myToken then
			targetScale = 1
			workspace:SetAttribute("TimeScale", 1)
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	lastShift[player] = nil
end)

local movers = {}
local registered = {}

local function register(part)
	if registered[part] or not part:IsA("BasePart") then
		return
	end
	local kind = part:GetAttribute("MoverKind")
	if kind ~= "Slide" and kind ~= "Spin" then
		return
	end
	registered[part] = true

	local entry = {
		part = part,
		kind = kind,
		base = part.CFrame,
		time = part:GetAttribute("Phase") or 0,
	}
	if kind == "Slide" then
		entry.offset = part:GetAttribute("Offset") or Vector3.new(0, 10, 0)
		entry.period = math.max(part:GetAttribute("Period") or 6, 0.1)
	else
		local axis = part:GetAttribute("Axis") or Vector3.new(0, 1, 0)
		entry.axis = axis.Unit
		entry.speed = part:GetAttribute("Speed") or 60
	end
	table.insert(movers, entry)

	if part:GetAttribute("Kill") then
		part.Touched:Connect(function(hit)
			local model = hit.Parent
			local humanoid = model and model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				humanoid.Health = 0
			end
		end)
	end
end

for _, part in ipairs(CollectionService:GetTagged("Mover")) do
	register(part)
end
CollectionService:GetInstanceAddedSignal("Mover"):Connect(register)

RunService.Heartbeat:Connect(function(dt)
	currentScale = currentScale + (targetScale - currentScale) * math.min(1, dt * 6)
	local step = dt * currentScale
	for _, entry in ipairs(movers) do
		entry.time = entry.time + step
		if entry.kind == "Slide" then
			local alpha = 0.5 - 0.5 * math.cos((entry.time / entry.period) * 2 * math.pi)
			entry.part.CFrame = entry.base + entry.offset * alpha
		else
			entry.part.CFrame = entry.base * CFrame.fromAxisAngle(entry.axis, math.rad(entry.speed) * entry.time)
		end
	end
end)
