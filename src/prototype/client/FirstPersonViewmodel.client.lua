-- FREEFALL FirstPersonViewmodel (LocalScript)
-- Location: StarterPlayer > StarterPlayerScripts > FirstPersonViewmodel
-- Prototype 0.6: procedural first-person arms for movement feedback.
-- Movement language: clean, athletic parkour. VOID casting effects will be layered on later.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local BIND_NAME = "FREEFALL_FirstPersonViewmodel"
local ARM_WHITE = Color3.fromRGB(238, 240, 242)
local GLOVE_RED = Color3.fromRGB(220, 48, 55)
local CUFF_DARK = Color3.fromRGB(48, 52, 58)

local character
local humanoid
local rootPart
local viewmodel
local arms = {}
local runClock = 0
local wasAirborne = false
local landingKick = 0
local previousVerticalSpeed = 0
local activeCamera

local function makePart(name, size, color, shape, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Shape = shape or Enum.PartType.Block
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function makeArm(side)
	local model = Instance.new("Model")
	model.Name = side < 0 and "LeftViewArm" or "RightViewArm"
	model.Parent = viewmodel

	local sleeve = makePart("Sleeve", Vector3.new(0.29, 0.82, 0.29), ARM_WHITE, Enum.PartType.Cylinder, model)
	local cuff = makePart("RedCuff", Vector3.new(0.305, 0.12, 0.305), GLOVE_RED, Enum.PartType.Cylinder, model)
	local glove = makePart("Glove", Vector3.new(0.34, 0.19, 0.34), GLOVE_RED, Enum.PartType.Block, model)
	local thumb = makePart("Thumb", Vector3.new(0.13, 0.16, 0.19), GLOVE_RED, Enum.PartType.Block, model)

	return {
		side = side,
		sleeve = sleeve,
		cuff = cuff,
		glove = glove,
		thumb = thumb,
	}
end

local function buildViewmodel()
	if viewmodel then
		viewmodel:Destroy()
		viewmodel = nil
	end
	local camera = workspace.CurrentCamera
	if not camera then return end

	viewmodel = Instance.new("Folder")
	viewmodel.Name = "FREEFALL_FirstPersonArms"
	viewmodel.Parent = camera
	arms = { makeArm(-1), makeArm(1) }
	activeCamera = camera
end

local function setCharacter(newCharacter)
	character = newCharacter
	humanoid = character:WaitForChild("Humanoid", 10)
	rootPart = character:WaitForChild("HumanoidRootPart", 10)
	wasAirborne = false
	landingKick = 0
	previousVerticalSpeed = 0
	buildViewmodel()
end

local function positionArm(arm, cameraCFrame, phase, speedFactor, sprinting, airborne, verticalSpeed, dt)
	local side = arm.side
	local swingAmount = sprinting and 0.19 or 0.105
	local swing = math.sin(phase + (side * math.pi)) * swingAmount * speedFactor
	local bob = math.abs(math.cos(phase * 2)) * 0.035 * speedFactor
	local airRaise = airborne and (verticalSpeed > 2 and 0.13 or 0.02) or 0
	local landingDrop = landingKick * 0.22

	local shoulder = Vector3.new(side * (0.64 + swing * 0.42), -0.58 + bob + airRaise - landingDrop, -0.72)
	local wrist = Vector3.new(side * (0.43 + swing), -0.99 + bob * 1.4 + airRaise - landingDrop, -1.34)
	local cuffPoint = wrist:Lerp(shoulder, 0.16)
	local cameraShoulder = cameraCFrame:PointToWorldSpace(shoulder)
	local cameraWrist = cameraCFrame:PointToWorldSpace(wrist)
	local cameraCuff = cameraCFrame:PointToWorldSpace(cuffPoint)

	local segment = cameraWrist - cameraShoulder
	local sleeveFrame = CFrame.lookAt((cameraShoulder + cameraCuff) * 0.5, cameraCuff) * CFrame.Angles(math.rad(90), 0, 0)
	arm.sleeve.Size = Vector3.new(0.29, math.max(segment.Magnitude * 0.84, 0.2), 0.29)
	arm.sleeve.CFrame = sleeveFrame

	local cuffFrame = CFrame.lookAt(cameraCuff, cameraWrist) * CFrame.Angles(math.rad(90), 0, 0)
	arm.cuff.CFrame = cuffFrame
	arm.glove.CFrame = cameraCFrame * CFrame.new(wrist + Vector3.new(0, -0.015, -0.045))
	arm.thumb.CFrame = cameraCFrame * CFrame.new(wrist + Vector3.new(-side * 0.17, 0.015, -0.025))
end

local function updateViewmodel(dt)
	local camera = workspace.CurrentCamera
	if not camera then return end
	if camera ~= activeCamera or not viewmodel or not viewmodel.Parent then
		buildViewmodel()
	end
	if not humanoid or humanoid.Health <= 0 or not rootPart or #arms == 0 then
		if viewmodel then viewmodel.Parent = nil end
		return
	end
	if viewmodel and viewmodel.Parent ~= camera then
		viewmodel.Parent = camera
	end

	local velocity = rootPart.AssemblyLinearVelocity
	local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local moving = humanoid.MoveDirection.Magnitude > 0.08
	local sprinting = moving and (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift))
	local airborne = humanoid.FloorMaterial == Enum.Material.Air
	local speedFactor = math.clamp(horizontalSpeed / 30, 0, 1.35)

	if moving then
		runClock += dt * (sprinting and 11 or 8) * math.max(speedFactor, 0.35)
	else
		runClock += dt * 1.5
	end

	if wasAirborne and not airborne and previousVerticalSpeed < -12 then
		landingKick = math.clamp(math.abs(previousVerticalSpeed) / 55, 0.15, 1)
	end
	landingKick = math.max(0, landingKick - dt * 3.8)
	wasAirborne = airborne
	previousVerticalSpeed = velocity.Y

	for _, arm in ipairs(arms) do
		positionArm(arm, camera.CFrame, runClock, speedFactor, sprinting, airborne, velocity.Y, dt)
	end
end

player.CharacterAdded:Connect(setCharacter)
if player.Character then
	task.spawn(setCharacter, player.Character)
end

RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 2, updateViewmodel)

script.Destroying:Connect(function()
	RunService:UnbindFromRenderStep(BIND_NAME)
	if viewmodel then viewmodel:Destroy() end
end)
