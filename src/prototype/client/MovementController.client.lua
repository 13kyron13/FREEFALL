-- FREEFALL MovementController (LocalScript)
-- Location: StarterPlayer > StarterPlayerScripts > MovementController
-- Child: Abilities (ModuleScript) - Blink, Pull, Time Shift, Awareness, energy and HUD
--
-- Controls
--   WASD         move
--   SHIFT        sprint (speed builds up to SprintSpeed)
--   SPACE        vault; keep holding through the vault to springboard.
--   A / D        shimmy left / right while hanging from a ledge.
--   C            slide (or let go of a ledge / zipline)
--   Q (hold)     Blink: aim, release to teleport
--   E            Pull: yank yourself to the highlighted ledge or surface
--   R            Time Shift: slow the world for a few seconds
--   F            Awareness: toggle highlights for guards, cameras and routes
-- Wall-run: while airborne and moving fast, get within a few studs of a wall and keep a
--   movement key held. Press SPACE during a wall-run (or just after) to wall-jump.
-- Ledge grab: jump toward a ledge within reach and you catch it automatically, as long as
--   you're looking at it. While hanging, A/D shimmy along the ledge; W/SPACE climbs, C drops.
-- Zipline: jump into a cable (or press SPACE with one within reach) to ride it. SPACE jumps off, C drops.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local GAME_VERSION = "Prototype 0.6"

local function createVersionDisplay()
	local playerGui = player:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild("FREEFALLVersionDisplay")
	if existing then existing:Destroy() end
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "FREEFALLVersionDisplay"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = 20
	screenGui.Parent = playerGui
	local label = Instance.new("TextLabel")
	label.Name = "VersionLabel"
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.AnchorPoint = Vector2.new(1, 0)
	label.Position = UDim2.new(1, -12, 0, 8)
	label.Size = UDim2.fromOffset(190, 18)
	label.Font = Enum.Font.Gotham
	label.Text = "FREEFALL | " .. GAME_VERSION
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextSize = 12
	label.TextTransparency = 0.5
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.TextStrokeTransparency = 1
	label.Parent = screenGui
end
task.spawn(createVersionDisplay)

-- The VOID abilities are not part of the Rooftops core. If that module fails to load or throws an
-- error, it is switched off (with a warning in the Output window) and movement keeps working.
local abilitiesOk, Abilities = pcall(require, script:WaitForChild("Abilities"))
if not abilitiesOk then
	warn("[FREEFALL] Abilities failed to load and are disabled: " .. tostring(Abilities))
	Abilities = {
		init = function() end,
		update = function() end,
		onCharacterAdded = function() end,
	}
end
local abilitiesFailed = false
local function callAbilities(name, ...)
	if abilitiesFailed then
		return
	end
	local ok, err = pcall(Abilities[name], ...)
	if not ok then
		abilitiesFailed = true
		warn("[FREEFALL] Abilities disabled after an error in " .. name .. ": " .. tostring(err))
	end
end

local CONFIG = {
	WalkSpeed = 14,
	SprintSpeed = 30, -- reduced normal sprint target
	Acceleration = 9, -- normal ground acceleration; unchanged
	AirAcceleration = 1.5, -- much slower speed build-up while airborne; momentum remains uncapped
	AccelerationFalloff = 0.5,
	GroundMomentumCap = 30, -- ordinary ground contact immediately clamps horizontal speed
	Deceleration = 34, -- gentler ground slowdown so speed does not disappear immediately
	AirDeceleration = 2.5, -- preserve most horizontal momentum while airborne
	JumpSpeedBoost = 1.8, -- horizontal speed multiplier for jumps taken at speed (keeps distance with a shorter hang time)
	FallGravityMultiplier = 2.0, -- extra gravity while falling; the main fix for a floaty jump

	SlideStartSpeed = 42,
	SlideEndSpeed = 24,
	SlideDuration = 0.95,
	SlideMinSpeed = 21, -- must be moving at least this fast to start a slide
	SlideCooldown = 0.4,
	SlideCameraDrop = 1.6, -- studs the camera dips during a slide
	SpringboardMinSpeed = 12,
	SpringboardMomentumRetention = 1.0, -- preserve all horizontal approach momentum
	SpringboardMinLaunchSpeed = 40, -- stronger minimum horizontal launch
	SpringboardUpSpeed = 72, -- stronger upward launch

	WallCheckDistance = 3.5, -- how far from your centre a wall can be and still count (studs)
	WallRunMinSpeed = 18, -- horizontal speed needed to start a wall-run
	WallRunDuration = 1.6, -- seconds before you slip off
	WallRunSinkSpeed = -5, -- downward speed you settle into while running (studs/s)
	WallRunStick = 6, -- small push into the wall so you stay attached
	WallRunCooldown = 0.2, -- seconds after a wall-run before another can start
	WallRunTilt = 12, -- camera roll in degrees; make it negative to flip the lean direction
	TiltSmoothing = 10,

	WallJumpAwaySpeed = 28, -- push away from the wall
	WallJumpUpSpeed = 52, -- upward launch speed (about 6.9 studs of height at default gravity)
	WallJumpLockTime = 0.2, -- seconds the launch direction is held before air control returns
	WallJumpGrace = 0.18, -- seconds after a wall-run ends that you can still wall-jump
	WallSameWallLockout = 0.7, -- can't wall-run the wall you just jumped off for this long

	VaultReach = 3.5, -- how far ahead (from your centre) an obstacle can be to vault it
	VaultMinHeight = 1.5, -- obstacles shorter than this are just jumped or walked over
	VaultMaxHeight = 4.2, -- obstacles taller than this need a jump + ledge grab instead
	VaultMaxDepth = 6, -- thicker than this and you mantle on top instead of vaulting over
	VaultLandPad = 1.5, -- how far past the far edge you land
	VaultClearance = 2.0, -- how high your centre passes above the obstacle top (camera lift)
	VaultMinPathSpeed = 14, -- vault duration is based on at least this speed
	VaultCooldown = 0.3,
	MantleDuration = 0.45,

	LedgeReach = 3.2, -- how far ahead a ledge's wall can be (studs)
	LedgeReachUp = 2.6, -- ledge top can be this far above your centre
	LedgeMaxRiseSpeed = 25, -- won't grab while still shooting upward faster than this
	LedgeCooldown = 0.5, -- seconds after a drop/climb before you can grab again
	HangDrop = 2.0, -- how far below the ledge top your centre hangs
	HangWallOffset = 1.1, -- how far you hang out from the wall
	HangMinTime = 0.25, -- minimum hang before climbing can trigger
	ShimmyStep = 1.25,
	ShimmyDuration = 0.16,
	ShimmyMaxHeightDifference = 1.0,
	FacingMinDot = 0.5, -- you must be looking toward a ledge / obstacle to grab, climb, vault or mantle it (0.5 = within about 60 degrees; 1 = dead centre)
	ClimbDuration = 0.5,
	ClimbExitSpeed = 8, -- forward speed when you finish climbing or mantling

	ZiplineGrabRadius = 12, -- generous catch radius, checked from both the player and raised hands
	ZiplineHang = 3.2, -- how far below the cable your centre hangs
	ZiplineSpeed = 52, -- faster traversal to match the increased sprint speed
	ZiplineAcceleration = 22,
	ZiplineMinEntrySpeed = 14,
	ZiplineJumpUp = 36, -- upward speed when you jump off
	ZiplineCooldown = 0.6, -- seconds after leaving before you can catch another cable

	PullLedgeSearchUp = 12, -- when pulling, ledge tops up to this far above the aim point count
	PullLedgeSearchDown = 3,
	PullExitSpeed = 16, -- speed you keep when a pull lands on a surface

	FovNormal = 75,
	FovSprint = 84,
	FovSlide = 88,
	FovWallRun = 86,
	FovZipline = 90,
	FovSmoothing = 10, -- higher = snappier FOV changes
}

local humanoid = nil
local rootPart = nil
local standHeight = 3 -- distance from your centre to the floor when standing (measured on spawn)

local sprintHeld = false
local sliding = false
local slideStartTime = 0
local slideDirection = Vector3.zero
local slideInitialSpeed = 0
local lastSlideEnd = 0
local currentSpeed = CONFIG.WalkSpeed
local jumpBoost = 1

local wallRunning = false
local wallRunStart = 0
local wallSide = 1 -- 1 = wall on your right, -1 = on your left
local wallNormal = Vector3.zero
local wallDir = Vector3.zero
local wallRunSpeed = 0
local wallStartY = 0
local wallPart = nil
local lastWallRunEnd = -10
local lastWallNormal = nil
local lastWallDir = nil
local lastWallSpeed = 0
local lastWallPart = nil
local lastWallJumpTime = -10
local lastWallJumpPart = nil
local wallJumpLockUntil = 0
local wallJumpHorizontal = Vector3.zero

local scripted = nil -- active scripted movement (vault, mantle, climb, pull, hang entry)
local hanging = false
local hangData = nil
local hangStart = 0
local hangMove = nil
local lastSpringboardAt = -10
local springboardQueued = false
local spaceHeld = false
local spacePressedAt = 0
local spaceActionConsumed = false
local ridingMover = nil
local previousMoverCFrame = nil
local vaultCooldownUntil = 0
local ledgeCooldownUntil = 0

local zipline = nil -- active zipline ride
local ziplineCooldownUntil = 0
local ziplines = {}
local ziplineRefreshAt = 0
local lastZiplineCount = -1

local fovKick = 0
local cameraRoll = 0
local targetRoll = 0
local cameraBobTime = 0
local landingKick = 0
local landingKickAt = 0
local lastAirVelocityY = 0
local movementSounds = {}
local footstepTimer = 0
local footstepIndex = 0
local poseMotors = {}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true

player.CameraMode = Enum.CameraMode.LockFirstPerson

local function isGrounded()
	return humanoid ~= nil and humanoid.FloorMaterial ~= Enum.Material.Air
end

local function ease(a)
	return a * a * (3 - 2 * a)
end

-- Short, built-in Roblox effects avoid requiring uploaded audio assets for the prototype.
local function refreshPoseMotors(character)
	table.clear(poseMotors)
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("Motor6D") then
			poseMotors[descendant.Name] = descendant
		end
	end
end

local function applyProceduralPose()
	-- Additive rig posing layers on top of Roblox's standard locomotion animations.
	-- This gives the local avatar a readable sprint lean, slide tuck and wall-run lean.
	local rootPitch = 0
	local waistPitch = 0
	local waistRoll = 0
	local hipPitch = 0
	local shoulderPitch = 0
	if sliding then
		rootPitch = math.rad(-16)
		waistPitch = math.rad(24)
		hipPitch = math.rad(12)
	elseif wallRunning then
		waistRoll = math.rad(wallSide * 13)
		rootPitch = math.rad(-7)
	elseif sprintHeld and humanoid and humanoid.MoveDirection.Magnitude > 0.1 then
		rootPitch = math.rad(-5)
		waistPitch = math.rad(4)
		shoulderPitch = math.rad(-5)
	end
	local transforms = {
		RootJoint = CFrame.Angles(rootPitch, 0, 0),
		Waist = CFrame.Angles(waistPitch, 0, waistRoll),
		["Left Hip"] = CFrame.Angles(hipPitch, 0, 0),
		["Right Hip"] = CFrame.Angles(hipPitch, 0, 0),
		LeftHip = CFrame.Angles(hipPitch, 0, 0),
		RightHip = CFrame.Angles(hipPitch, 0, 0),
		LeftShoulder = CFrame.Angles(shoulderPitch, 0, 0),
		RightShoulder = CFrame.Angles(shoulderPitch, 0, 0),
		["Left Shoulder"] = CFrame.Angles(shoulderPitch, 0, 0),
		["Right Shoulder"] = CFrame.Angles(shoulderPitch, 0, 0),
	}
	for name, motor in pairs(poseMotors) do
		local offset = transforms[name]
		if offset then
			motor.Transform = motor.Transform * offset
		end
	end
end

local function createMovementSounds(root)
	for _, child in ipairs(root:GetChildren()) do
		if child.Name == "FREEFALLMovementAudio" then
			child:Destroy()
		end
	end
	local folder = Instance.new("Folder")
	folder.Name = "FREEFALLMovementAudio"
	folder.Parent = root
	local definitions = {
		Jump = { "rbxasset://sounds/action_jump.mp3", 0.32, 1.0 },
		Land = { "rbxasset://sounds/action_get_up.mp3", 0.22, 0.9 },
		Slide = { "rbxasset://sounds/action_footsteps_plastic.mp3", 0.24, 0.72 },
		Vault = { "rbxasset://sounds/action_jump.mp3", 0.2, 1.25 },
		Footstep = { "rbxasset://sounds/action_footsteps_plastic.mp3", 0.12, 1.0 },
		LedgeGrab = { "rbxasset://sounds/action_jump.mp3", 0.16, 0.82 },
		Shimmy = { "rbxasset://sounds/action_footsteps_plastic.mp3", 0.1, 0.72 },
		WallRun = { "rbxasset://sounds/action_footsteps_plastic.mp3", 0.14, 1.12 },
		Zipline = { "rbxasset://sounds/action_footsteps_plastic.mp3", 0.13, 0.62 },
		Springboard = { "rbxasset://sounds/action_jump.mp3", 0.28, 1.38 },
	}
	for name, data in pairs(definitions) do
		local sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = data[1]
		sound.Volume = data[2]
		sound.PlaybackSpeed = data[3]
		sound.RollOffMaxDistance = 45
		sound.Parent = folder
		movementSounds[name] = sound
	end
end

local function playMovementSound(name, playbackSpeed)
	local sound = movementSounds[name]
	if sound then
		sound:Stop()
		sound.TimePosition = 0
		if playbackSpeed then sound.PlaybackSpeed = playbackSpeed end
		sound:Play()
	end
end

-- True when the camera is looking toward `direction` (a flat unit vector), within FacingMinDot.
local function isFacing(direction)
	local look = camera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 then
		return true -- looking almost straight up or down: don't block
	end
	return flat.Unit:Dot(direction) >= CONFIG.FacingMinDot
end

-- Scripted movement (vault / mantle / climb / pull) --------------------------
-- The character is anchored and moved along a path, so it passes through the obstacle.

local function faceCamera(position)
	local look = camera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.01 then
		return CFrame.new(position)
	end
	return CFrame.lookAt(position, position + flat)
end

local function startScripted(kind, duration, fov, positionAt, onFinish)
	if kind == "vault" or kind == "mantle" or kind == "climb" then
		playMovementSound("Vault")
	end
	scripted = {
		kind = kind,
		startTime = os.clock(),
		duration = duration,
		fov = fov,
		positionAt = positionAt,
		onFinish = onFinish,
	}
	humanoid.Jump = false
	sliding = false
	jumpBoost = 1
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.Anchored = true
end

local function release(velocity)
	rootPart.Anchored = false
	rootPart.AssemblyLinearVelocity = velocity or Vector3.zero
end

local function updateScripted(now)
	local s = scripted
	local alpha = math.clamp((now - s.startTime) / s.duration, 0, 1)
	rootPart.CFrame = faceCamera(s.positionAt(alpha))
	if alpha >= 1 then
		scripted = nil
		s.onFinish()
	end
end

-- Slide --------------------------------------------------------------------

local function startSlide()
	if sliding or wallRunning or scripted or hanging or zipline or not humanoid or not rootPart then
		return
	end
	if os.clock() - lastSlideEnd < CONFIG.SlideCooldown then
		return
	end
	if not isGrounded() then
		return
	end

	local velocity = rootPart.AssemblyLinearVelocity
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	if flat.Magnitude < CONFIG.SlideMinSpeed then
		return
	end

	sliding = true
	playMovementSound("Slide")
	slideStartTime = os.clock()
	slideDirection = flat.Unit
	slideInitialSpeed = flat.Magnitude
end

local function stopSlide(endSpeed)
	sliding = false
	lastSlideEnd = os.clock()
	-- Carry the slide's speed forward. If Shift is still held, update() accelerates
	-- back up to sprint speed, so sprinting continues after a slide.
	currentSpeed = endSpeed
end

-- Wall-run -----------------------------------------------------------------

-- Casts sideways (relative to travel direction) at waist and head height.
-- Returns the waist-level hit only if both rays hit a vertical, side-facing wall.
local function castWall(side, flatDir)
	local right = flatDir:Cross(Vector3.yAxis)
	local sideDir = right * side
	local direction = sideDir * CONFIG.WallCheckDistance
	local origin = rootPart.Position

	local low = workspace:Raycast(origin, direction, rayParams)
	local high = workspace:Raycast(origin + Vector3.new(0, 1.5, 0), direction, rayParams)
	if not low or not high then
		return nil
	end
	if math.abs(low.Normal.Y) > 0.25 or math.abs(high.Normal.Y) > 0.25 then
		return nil
	end
	-- The wall should face us roughly square-on, i.e. run roughly parallel to our travel
	if low.Normal:Dot(-sideDir) < 0.7 then
		return nil
	end
	return low
end

local function findWall(flatDir)
	local bestHit = nil
	local bestSide = 1
	for _, side in ipairs({ 1, -1 }) do
		local hit = castWall(side, flatDir)
		if hit and (bestHit == nil or hit.Distance < bestHit.Distance) then
			bestHit = hit
			bestSide = side
		end
	end
	return bestHit, bestSide
end

local function endWallRun(allowGrace)
	if not wallRunning then
		return
	end
	wallRunning = false
	lastWallRunEnd = os.clock()
	lastWallPart = wallPart
	if allowGrace then
		lastWallNormal = wallNormal
		lastWallDir = wallDir
		lastWallSpeed = wallRunSpeed
	else
		lastWallNormal = nil
	end
	-- Keep the wall-run's speed as we leave the wall
	currentSpeed = wallRunSpeed
	jumpBoost = 1
end

local function tryStartWallRun(moving)
	if wallRunning or sliding or scripted or hanging or zipline or not moving or isGrounded() then
		return
	end
	local now = os.clock()
	if now - lastWallRunEnd < CONFIG.WallRunCooldown then
		return
	end

	local velocity = rootPart.AssemblyLinearVelocity
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	if flat.Magnitude < CONFIG.WallRunMinSpeed then
		return
	end
	local flatDir = flat.Unit

	local hit, side = findWall(flatDir)
	if not hit then
		return
	end
	if hit.Instance == lastWallJumpPart and now - lastWallJumpTime < CONFIG.WallSameWallLockout then
		return
	end

	local normal = Vector3.new(hit.Normal.X, 0, hit.Normal.Z).Unit
	wallRunning = true
	playMovementSound("WallRun")
	wallRunStart = now
	wallSide = side
	wallNormal = normal
	wallPart = hit.Instance
	wallDir = (flatDir - normal * flatDir:Dot(normal)).Unit
	wallRunSpeed = math.max(flat.Magnitude, CONFIG.SprintSpeed) -- preserve momentum above normal sprint speed
	wallStartY = math.clamp(velocity.Y, -10, 14)
end

local function updateWallRun(moving)
	local elapsed = os.clock() - wallRunStart
	if isGrounded() then
		endWallRun(false)
		return
	end
	if not moving or elapsed >= CONFIG.WallRunDuration then
		endWallRun(true)
		return
	end

	-- Re-check that the wall is still there on the same side
	local right = wallDir:Cross(Vector3.yAxis)
	local direction = right * wallSide * CONFIG.WallCheckDistance
	local origin = rootPart.Position
	local low = workspace:Raycast(origin, direction, rayParams)
	local high = workspace:Raycast(origin + Vector3.new(0, 1.5, 0), direction, rayParams)
	if not low or not high or math.abs(low.Normal.Y) > 0.25 then
		endWallRun(true)
		return
	end

	wallNormal = Vector3.new(low.Normal.X, 0, low.Normal.Z).Unit
	wallDir = (wallDir - wallNormal * wallDir:Dot(wallNormal)).Unit

	-- Rise or fall gently toward the sink speed over the first half of the run
	local alpha = math.min(elapsed / (CONFIG.WallRunDuration * 0.5), 1)
	local yVelocity = wallStartY + (CONFIG.WallRunSinkSpeed - wallStartY) * alpha
	local horizontal = wallDir * wallRunSpeed - wallNormal * CONFIG.WallRunStick
	rootPart.AssemblyLinearVelocity = Vector3.new(horizontal.X, yVelocity, horizontal.Z)
end

local function tryWallJump()
	if scripted or hanging or zipline or not humanoid or not rootPart or humanoid.Health <= 0 then
		return
	end
	local now = os.clock()
	local normal, direction, speed, part

	if wallRunning then
		normal, direction, speed, part = wallNormal, wallDir, wallRunSpeed, wallPart
	elseif lastWallNormal and now - lastWallRunEnd <= CONFIG.WallJumpGrace and not isGrounded() then
		normal, direction, speed, part = lastWallNormal, lastWallDir, lastWallSpeed, lastWallPart
	else
		return
	end

	local forwardSpeed = math.max(speed, CONFIG.SprintSpeed)
	local horizontal = direction * forwardSpeed + normal * CONFIG.WallJumpAwaySpeed
	rootPart.AssemblyLinearVelocity = Vector3.new(horizontal.X, CONFIG.WallJumpUpSpeed, horizontal.Z)
	wallJumpHorizontal = horizontal
	wallJumpLockUntil = now + CONFIG.WallJumpLockTime
	lastWallJumpTime = now
	lastWallJumpPart = part

	endWallRun(false)
	lastWallNormal = nil
	currentSpeed = CONFIG.SprintSpeed
	jumpBoost = CONFIG.JumpSpeedBoost
end

-- Climb / mantle -------------------------------------------------------------

-- Moves up to `approach` (above the ledge, against the wall), then forward onto `stand`.
local function startClimb(approach, stand, exitDir, duration)
	local start = rootPart.Position
	startScripted("climb", duration, CONFIG.FovNormal, function(a)
		if a < 0.55 then
			return start:Lerp(approach, ease(a / 0.55))
		end
		return approach:Lerp(stand, ease((a - 0.55) / 0.45))
	end, function()
		local now = os.clock()
		release(exitDir * CONFIG.ClimbExitSpeed)
		currentSpeed = CONFIG.WalkSpeed
		jumpBoost = 1
		ledgeCooldownUntil = now + CONFIG.LedgeCooldown
		vaultCooldownUntil = now + CONFIG.VaultCooldown
	end)
end

-- Vault / mantle -------------------------------------------------------------

local function floorHeight()
	local result = workspace:Raycast(rootPart.Position, Vector3.new(0, -8, 0), rayParams)
	if result then
		return result.Position.Y
	end
	return nil
end

-- Looks for a low obstacle straight ahead (grounded). Returns a vault or mantle plan, or nil.
local function findVault(dir)
	local floor = floorHeight()
	if not floor then
		return nil
	end
	local pos = rootPart.Position
	local rootHeight = pos.Y - floor

	-- Something solid at knee height ahead...
	local low = workspace:Raycast(Vector3.new(pos.X, floor + 1.0, pos.Z), dir * CONFIG.VaultReach, rayParams)
	if not low or math.abs(low.Normal.Y) > 0.3 then
		return nil
	end
	-- ...but nothing at the maximum vault height (otherwise it's too tall: ledge-grab territory)
	local highOrigin = Vector3.new(pos.X, floor + CONFIG.VaultMaxHeight + 0.3, pos.Z)
	if workspace:Raycast(highOrigin, dir * (CONFIG.VaultReach + 0.5), rayParams) then
		return nil
	end

	local normal = Vector3.new(low.Normal.X, 0, low.Normal.Z).Unit
	local probe = low.Position - normal * 0.5
	local topCast = workspace:Raycast(
		Vector3.new(probe.X, floor + CONFIG.VaultMaxHeight + 1, probe.Z),
		Vector3.new(0, -(CONFIG.VaultMaxHeight + 1), 0),
		rayParams
	)
	if not topCast or topCast.Normal.Y < 0.7 then
		return nil
	end
	local topY = topCast.Position.Y
	local height = topY - floor
	if height < CONFIG.VaultMinHeight or height > CONFIG.VaultMaxHeight then
		return nil
	end

	-- Walk forward across the top to find the far edge
	local edgeDistance = nil
	for i = 1, CONFIG.VaultMaxDepth + 2 do
		local p = low.Position + dir * (i - 0.5)
		local d = workspace:Raycast(Vector3.new(p.X, topY + 1.0, p.Z), Vector3.new(0, -(height + 4), 0), rayParams)
		if not d then
			return nil -- a drop-off or hole on the far side: not safe
		end
		if d.Position.Y <= topY - 0.6 then
			edgeDistance = i - 0.5
			break
		end
	end

	if not edgeDistance then
		-- Too thick to vault: mantle onto the top
		local standXZ = low.Position + dir * 1.5
		if workspace:Raycast(Vector3.new(standXZ.X, topY + 0.2, standXZ.Z), Vector3.new(0, 4.5, 0), rayParams) then
			return nil -- no headroom
		end
		return {
			kind = "mantle",
			facePos = low.Position,
			normal = normal,
			stand = Vector3.new(standXZ.X, topY + rootHeight, standXZ.Z),
		}
	end

	-- Needs clearance above the obstacle for the vault arc
	local clearOrigin = Vector3.new(low.Position.X, topY + 2.2, low.Position.Z) - dir * 0.5
	if workspace:Raycast(clearOrigin, dir * (edgeDistance + 1.0), rayParams) then
		return nil
	end

	local landXZ = low.Position + dir * (edgeDistance + CONFIG.VaultLandPad)
	local ground = workspace:Raycast(Vector3.new(landXZ.X, topY + 1.0, landXZ.Z), Vector3.new(0, -(height + 4), 0), rayParams)
	if not ground or ground.Normal.Y < 0.7 then
		return nil
	end

	return {
		kind = "vault",
		topY = topY,
		landing = Vector3.new(landXZ.X, ground.Position.Y + rootHeight, landXZ.Z),
	}
end

local function tryVault()
	if scripted or hanging or zipline or sliding or wallRunning or not humanoid or not rootPart then
		return false
	end
	if humanoid.Health <= 0 or not isGrounded() or os.clock() < vaultCooldownUntil then
		return false
	end
	local md = humanoid.MoveDirection
	if md.Magnitude < 0.1 then
		return false
	end
	local dir = Vector3.new(md.X, 0, md.Z).Unit
	if not isFacing(dir) then
		return false
	end
	local plan = findVault(dir)
	if not plan then
		return false
	end

	if plan.kind == "mantle" then
		local approach = Vector3.new(plan.facePos.X + plan.normal.X, plan.stand.Y + 0.3, plan.facePos.Z + plan.normal.Z)
		startClimb(approach, plan.stand, dir, CONFIG.MantleDuration)
		return true
	end

	local start = rootPart.Position
	local goal = plan.landing
	local flatDistance = Vector3.new(goal.X - start.X, 0, goal.Z - start.Z).Magnitude
	local speed = math.max(currentSpeed, CONFIG.VaultMinPathSpeed)
	local duration = math.clamp(flatDistance / speed, 0.3, 0.55)
	local arc = math.max((plan.topY + CONFIG.VaultClearance) - (start.Y + goal.Y) / 2, 0)

	startScripted("vault", duration, CONFIG.FovSprint, function(a)
		return start:Lerp(goal, a) + Vector3.new(0, math.sin(math.pi * a) * arc, 0)
	end, function()
		release(dir * speed)
		currentSpeed = speed
		jumpBoost = 1
		vaultCooldownUntil = os.clock() + CONFIG.VaultCooldown

		-- Holding Space through the vault OR pressing Space a second time during it queues a springboard.
		local shouldSpringboard = spaceHeld or springboardQueued
		springboardQueued = false
		if shouldSpringboard and rootPart and humanoid and humanoid.Health > 0
			and os.clock() - lastSpringboardAt >= 0.25 then
			local velocity = rootPart.AssemblyLinearVelocity
			local flat = Vector3.new(velocity.X, 0, velocity.Z)
			if flat.Magnitude >= CONFIG.SpringboardMinSpeed then
				local launch = flat.Unit * math.max(flat.Magnitude * CONFIG.SpringboardMomentumRetention, CONFIG.SpringboardMinLaunchSpeed)
				lastSpringboardAt = os.clock()
				humanoid.Jump = false
				rootPart.AssemblyLinearVelocity = Vector3.new(launch.X, CONFIG.SpringboardUpSpeed, launch.Z)
				currentSpeed = launch.Magnitude
				jumpBoost = 1
				playMovementSound("Springboard")
			end
		end
	end)
	return true
end

-- Ledge grab / hang ----------------------------------------------------------

-- Given a point on a wall face and the face normal, finds the ledge on top of that wall.
-- forPull = true searches around the aim point instead of requiring the ledge to be in hand reach.
local function ledgeFromFace(hitPosition, normal, forPull)
	local pos = rootPart.Position
	local probe = hitPosition - normal * 0.6
	local startY = pos.Y + CONFIG.LedgeReachUp + 1
	local castLength = CONFIG.LedgeReachUp + 1.5
	if forPull then
		startY = hitPosition.Y + CONFIG.PullLedgeSearchUp
		castLength = CONFIG.PullLedgeSearchUp + CONFIG.PullLedgeSearchDown
	end

	local top = workspace:Raycast(Vector3.new(probe.X, startY, probe.Z), Vector3.new(0, -castLength, 0), rayParams)
	if not top or top.Normal.Y < 0.7 then
		return nil
	end
	local topY = top.Position.Y
	if not forPull and topY - pos.Y > CONFIG.LedgeReachUp then
		return nil
	end

	-- Room to stand up there
	local standXZ = hitPosition - normal * 1.6
	if workspace:Raycast(Vector3.new(standXZ.X, topY + 0.2, standXZ.Z), Vector3.new(0, 4.5, 0), rayParams) then
		return nil
	end
	-- ...and something to stand on: thin things like posts, rails and trim aren't ledges
	local standGround = workspace:Raycast(Vector3.new(standXZ.X, topY + 1, standXZ.Z), Vector3.new(0, -2, 0), rayParams)
	if not standGround or math.abs(standGround.Position.Y - topY) > 0.6 then
		return nil
	end

	return {
		topY = topY,
		normal = normal,
		facePoint = hitPosition,
		stand = Vector3.new(standXZ.X, topY + standHeight, standXZ.Z),
	}
end

-- Looks for a wall ahead whose top edge is within hand reach (airborne).
local function findLedge(dir)
	local pos = rootPart.Position
	local hit = workspace:Raycast(pos + Vector3.new(0, -0.2, 0), dir * CONFIG.LedgeReach, rayParams)
	if not hit or math.abs(hit.Normal.Y) > 0.3 then
		return nil
	end
	local normal = Vector3.new(hit.Normal.X, 0, hit.Normal.Z).Unit
	if normal:Dot(-dir) < 0.5 then
		return nil
	end
	return ledgeFromFace(hit.Position, normal, false)
end

local function beginHang(ledge)
	local start = rootPart.Position
	local hangPos = Vector3.new(ledge.facePoint.X, ledge.topY - CONFIG.HangDrop, ledge.facePoint.Z)
		+ ledge.normal * CONFIG.HangWallOffset

	startScripted("hangEnter", 0.12, CONFIG.FovNormal, function(a)
		return start:Lerp(hangPos, ease(a))
	end, function()
		-- stay anchored: we're now hanging
		hanging = true
		hangData = ledge
		hangStart = os.clock()
		playMovementSound("LedgeGrab")
	end)
end

local function tryLedgeGrab(now)
	if scripted or hanging or zipline or wallRunning or sliding or now < ledgeCooldownUntil then
		return
	end
	local md = humanoid.MoveDirection
	if md.Magnitude < 0.1 then
		return
	end
	if rootPart.AssemblyLinearVelocity.Y > CONFIG.LedgeMaxRiseSpeed then
		return
	end
	local dir = Vector3.new(md.X, 0, md.Z).Unit
	local ledge = findLedge(dir)
	if ledge and isFacing(-ledge.normal) then
		beginHang(ledge)
	end
end

local function tryStartShimmy(side)
	if not hanging or not hangData or hangMove or not rootPart then return false end
	if os.clock() - hangStart < CONFIG.HangMinTime then return false end
	local normal = hangData.normal
	local right = camera.CFrame.RightVector
	local tangent = Vector3.new(right.X, 0, right.Z)
	tangent = tangent - normal * tangent:Dot(normal)
	if tangent.Magnitude < 0.1 then return false end
	tangent = tangent.Unit * side
	local origin = rootPart.Position + tangent * CONFIG.ShimmyStep - normal * 0.2
	local hit = workspace:Raycast(origin, -normal * (CONFIG.HangWallOffset + 1.2), rayParams)
	if not hit or math.abs(hit.Normal.Y) > 0.3 then return false end
	local nextLedge = ledgeFromFace(hit.Position, normal, false)
	if not nextLedge or math.abs(nextLedge.topY - hangData.topY) > CONFIG.ShimmyMaxHeightDifference then return false end
	local target = Vector3.new(nextLedge.facePoint.X, nextLedge.topY - CONFIG.HangDrop, nextLedge.facePoint.Z)
		+ nextLedge.normal * CONFIG.HangWallOffset
	hangMove = { from = rootPart.Position, to = target, startTime = os.clock(), ledge = nextLedge }
	playMovementSound("Shimmy")
	return true
end

local function climbFromHang()
	local ledge = hangData
	if not ledge then
		return
	end
	hanging = false
	hangData = nil
	hangMove = nil
	local start = rootPart.Position
	local approach = Vector3.new(start.X, ledge.stand.Y + 0.3, start.Z)
	startClimb(approach, ledge.stand, -ledge.normal, CONFIG.ClimbDuration)
end

local function dropFromLedge()
	if not hanging then
		return
	end
	local normal = hangData and hangData.normal or Vector3.zero
	hanging = false
	hangData = nil
	hangMove = nil
	release(normal * 6)
	ledgeCooldownUntil = os.clock() + CONFIG.LedgeCooldown
	currentSpeed = CONFIG.WalkSpeed
	jumpBoost = 1
end

local function updateHang(now)
	if not hangData then return end
	if hangMove then
		local alpha = math.clamp((now - hangMove.startTime) / CONFIG.ShimmyDuration, 0, 1)
		rootPart.CFrame = faceCamera(hangMove.from:Lerp(hangMove.to, ease(alpha)))
		if alpha >= 1 then
			hangData = hangMove.ledge
			hangMove = nil
		end
		return
	end
	if now - hangStart < CONFIG.HangMinTime or not isFacing(-hangData.normal) then return end
	local md = humanoid.MoveDirection
	local pushingIn = md.Magnitude > 0.1 and md:Dot(-hangData.normal) > 0.5
	if pushingIn or UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		climbFromHang()
	end
end

-- Ziplines ------------------------------------------------------------------
-- A zipline is a Model tagged "Zipline" with two Parts named A and B at its ends.

local function refreshZiplines()
	ziplines = {}
	local candidates = CollectionService:GetTagged("Zipline")
	local seen = {}
	for _, root in ipairs(workspace:GetChildren()) do
		if root:GetAttribute("FREEFALLGenerated") == true
			and string.sub(root.Name, 1, #"FREEFALL_PrototypeWorld") == "FREEFALL_PrototypeWorld" then
			local folder = root:FindFirstChild("Ziplines")
			if folder then
				for _, descendant in ipairs(folder:GetDescendants()) do
					if descendant:IsA("Model") and string.sub(descendant.Name, 1, 7) == "Zipline" then
						table.insert(candidates, descendant)
					end
				end
			end
		end
	end
	for _, model in ipairs(candidates) do
		if model:IsA("Model") and not seen[model] then
			seen[model] = true
			local a = model:FindFirstChild("A", true)
			local b = model:FindFirstChild("B", true)
			if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
				table.insert(ziplines, { model = model, aPart = a, bPart = b })
			else
				warn("[FREEFALL] Ignoring zipline without valid A/B endpoints: " .. model:GetFullName())
			end
		end
	end
	if #ziplines ~= lastZiplineCount then
		lastZiplineCount = #ziplines
		print("[FREEFALL] usable ziplines found: " .. #ziplines)
	end
end

local function closestOnSegment(point, a, b)
	local ab = b - a
	local lengthSquared = ab:Dot(ab)
	if lengthSquared < 1e-6 then
		return a
	end
	local t = math.clamp((point - a):Dot(ab) / lengthSquared, 0, 1)
	return a + ab * t
end

local function tryZipline(now, allowGrounded)
	if zipline or scripted or hanging or wallRunning or sliding or now < ziplineCooldownUntil then return false end
	if isGrounded() and not allowGrounded then return false end
	if now >= ziplineRefreshAt then
		ziplineRefreshAt = now + 0.5
		refreshZiplines()
	end
	if #ziplines == 0 then return false end
	local body = rootPart.Position
	local hands = body + Vector3.new(0, CONFIG.ZiplineHang, 0)
	local bestLine, bestPoint = nil, nil
	local bestDistance = CONFIG.ZiplineGrabRadius
	for _, line in ipairs(ziplines) do
		if line.model.Parent and line.aPart.Parent and line.bPart.Parent then
			local a, b = line.aPart.Position, line.bPart.Position
			if (b - a).Magnitude > 0.1 then
				local bodyPoint = closestOnSegment(body, a, b)
				local handPoint = closestOnSegment(hands, a, b)
				local bodyDistance = (bodyPoint - body).Magnitude
				local handDistance = (handPoint - hands).Magnitude
				local point, distance = bodyPoint, bodyDistance
				if handDistance < bodyDistance then point, distance = handPoint, handDistance end
				if distance < bestDistance then
					bestDistance = distance
					bestLine = { a = a, b = b }
					bestPoint = point
				end
			end
		end
	end
	if not bestLine then return false end
	local velocity = rootPart.AssemblyLinearVelocity
	local reference = Vector3.new(velocity.X, 0, velocity.Z)
	if reference.Magnitude < 3 then
		local look = camera.CFrame.LookVector
		reference = Vector3.new(look.X, 0, look.Z)
		if reference.Magnitude < 0.05 then
			local rootLook = rootPart.CFrame.LookVector
			reference = Vector3.new(rootLook.X, 0, rootLook.Z)
		end
	end
	local from, to = bestLine.a, bestLine.b
	if (to - from):Dot(reference) < 0 then from, to = to, from end
	local cable = to - from
	local length = cable.Magnitude
	if length < 0.1 then return false end
	local direction = cable / length
	local startDistance = math.clamp((bestPoint - from):Dot(direction), 0, length)
	local entrySpeed = velocity:Dot(direction)
	zipline = {
		from = from, dir = direction, len = length, s = startDistance,
		speed = math.clamp(math.max(entrySpeed, CONFIG.ZiplineMinEntrySpeed), CONFIG.ZiplineMinEntrySpeed, CONFIG.ZiplineSpeed),
		startPos = rootPart.Position, blend = 0,
	}
	playMovementSound("Zipline")
	humanoid.Jump = false
	sliding = false
	jumpBoost = 1
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.Anchored = true
	return true
end

-- mode: "end" (reached the end), "jump" (jumped off) or "drop" (let go)
local function endZipline(mode)
	local z = zipline
	if not z then
		return
	end
	zipline = nil
	ziplineCooldownUntil = os.clock() + CONFIG.ZiplineCooldown
	local velocity = z.dir * z.speed + Vector3.new(0, 6, 0)
	if mode == "jump" then
		velocity = z.dir * z.speed + Vector3.new(0, CONFIG.ZiplineJumpUp, 0)
	elseif mode == "drop" then
		velocity = z.dir * (z.speed * 0.4)
	end
	release(velocity)
	local exitFlatSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	currentSpeed = math.max(exitFlatSpeed, CONFIG.WalkSpeed)
	if mode == "drop" then
		jumpBoost = 1
	else
		jumpBoost = math.clamp(z.speed / CONFIG.SprintSpeed, 1, CONFIG.JumpSpeedBoost)
	end
end

local function updateZipline(dt)
	local z = zipline
	z.speed = math.min(CONFIG.ZiplineSpeed, z.speed + CONFIG.ZiplineAcceleration * dt)
	z.s = z.s + z.speed * dt
	if z.s >= z.len then
		endZipline("end")
		return
	end
	local target = z.from + z.dir * z.s - Vector3.new(0, CONFIG.ZiplineHang, 0)
	if z.blend < 1 then
		z.blend = math.min(1, z.blend + dt / 0.12)
		target = z.startPos:Lerp(target, ease(z.blend))
	end
	rootPart.CFrame = faceCamera(target)
end

-- Abilities hooks ------------------------------------------------------------

local ctx = {
	camera = camera,
	rayParams = rayParams,
	config = CONFIG,
}

function ctx.getHumanoid()
	return humanoid
end

function ctx.getRoot()
	return rootPart
end

function ctx.standHeight()
	return standHeight
end

function ctx.isBusy()
	return scripted ~= nil
end

function ctx.fovKick(amount)
	fovKick = amount
end

-- Lets go of anything that has the character anchored or scripted (hang, zipline, wall-run, slide).
function ctx.cancelActions()
	if hanging then
		hanging = false
		hangData = nil
		release(Vector3.zero)
	end
	if zipline then
		zipline = nil
		ziplineCooldownUntil = os.clock() + CONFIG.ZiplineCooldown
		release(Vector3.zero)
	end
	if wallRunning then
		endWallRun(false)
	end
	sliding = false
end

-- Sets velocity after a teleport and keeps the speed state sensible.
function ctx.applyMomentum(velocity)
	if not rootPart then
		return
	end
	rootPart.AssemblyLinearVelocity = velocity
	local flat = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	currentSpeed = math.max(flat, CONFIG.WalkSpeed) -- no SprintSpeed momentum cap
	jumpBoost = 1
	ledgeCooldownUntil = os.clock() + 0.2
end

function ctx.ledgeFromFace(hitPosition, normal)
	return ledgeFromFace(hitPosition, normal, true)
end

-- Scripted pull toward a destination. With a ledge, ends hanging from it; otherwise releases with some speed.
function ctx.pullTo(destination, ledge, speed)
	if scripted or not rootPart or not humanoid then
		return false
	end
	ctx.cancelActions()
	local start = rootPart.Position
	local distance = (destination - start).Magnitude
	local duration = math.clamp(distance / speed, 0.15, 0.9)

	startScripted("pull", duration, CONFIG.FovSprint + 10, function(a)
		return start:Lerp(destination, ease(a))
	end, function()
		if ledge then
			hanging = true
			hangData = ledge
			hangStart = os.clock()
		else
			local flat = Vector3.new(destination.X - start.X, 0, destination.Z - start.Z)
			local exit = Vector3.zero
			if flat.Magnitude > 0.1 then
				exit = flat.Unit * CONFIG.PullExitSpeed
			end
			release(exit)
			currentSpeed = CONFIG.WalkSpeed
			jumpBoost = 1
		end
	end)
	return true
end

-- Per-frame update ---------------------------------------------------------

local function applyCamera(dt, targetFov, targetCameraY)
	fovKick = fovKick * math.exp(-8 * dt)
	local alpha = 1 - math.exp(-CONFIG.FovSmoothing * dt)
	local goal = targetFov + fovKick
	camera.FieldOfView = camera.FieldOfView + (goal - camera.FieldOfView) * alpha

	-- Procedural first-person movement animation: rhythmic head-bob, lateral sway,
	-- slide compression and a short landing response. It is deliberately subtle.
	local flatSpeed = 0
	if rootPart then
		local velocity = rootPart.AssemblyLinearVelocity
		flatSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	end
	local grounded = isGrounded()
	local bobStrength = grounded and math.clamp(flatSpeed / 24, 0, 1) or 0.12
	if sliding then
		bobStrength = 0.3
	end
	cameraBobTime = cameraBobTime + dt * (4 + flatSpeed * 0.28)
	local bobX = math.sin(cameraBobTime * 0.5) * 0.12 * bobStrength
	local bobY = math.abs(math.cos(cameraBobTime)) * 0.1 * bobStrength
	local landingAge = os.clock() - landingKickAt
	local landingOffset = -landingKick * math.exp(-landingAge * 9) * 0.28
	local desiredOffset = Vector3.new(bobX, targetCameraY + bobY + landingOffset, 0)
	humanoid.CameraOffset = humanoid.CameraOffset:Lerp(desiredOffset, alpha)
end

-- Moving platform carry -----------------------------------------------------
-- WorldAnimator moves anchored Mover parts by updating their CFrame. Roblox does
-- not consistently carry a locally-owned character with an anchored CFrame mover,
-- so apply the platform's frame-to-frame transform while the player stands on it.
local function updateMovingPlatformCarry()
	if not humanoid or not rootPart or rootPart.Anchored or not isGrounded() then
		ridingMover = nil
		previousMoverCFrame = nil
		return
	end

	local floorHit = workspace:Raycast(
		rootPart.Position + Vector3.new(0, 0.25, 0),
		Vector3.new(0, -(standHeight + 1.25), 0),
		rayParams
	)
	local floorPart = floorHit and floorHit.Instance
	if not floorPart
		or not floorPart:IsA("BasePart")
		or not CollectionService:HasTag(floorPart, "Mover")
		or floorPart:GetAttribute("MoverKind") ~= "Slide" then
		ridingMover = nil
		previousMoverCFrame = nil
		return
	end

	local currentCFrame = floorPart.CFrame
	if ridingMover == floorPart and previousMoverCFrame then
		local platformDelta = currentCFrame * previousMoverCFrame:Inverse()
		rootPart.CFrame = platformDelta * rootPart.CFrame
	end
	ridingMover = floorPart
	previousMoverCFrame = currentCFrame
end

local function update(dt)
	if not humanoid or not rootPart or humanoid.Health <= 0 then
		return
	end

	local now = os.clock()
	if not isGrounded() then
		lastAirVelocityY = math.min(lastAirVelocityY, rootPart.AssemblyLinearVelocity.Y)
	end
	callAbilities("update", dt, now)
	if not scripted and not hanging and not zipline then
		updateMovingPlatformCarry()
	end

	-- Scripted moves (vault, mantle, climb, pull), ziplines and hanging take over completely
	if scripted then
		updateScripted(now)
		targetRoll = 0
		applyCamera(dt, scripted and scripted.fov or CONFIG.FovNormal, 0)
		return
	end
	if zipline then
		updateZipline(dt)
		targetRoll = 0
		applyCamera(dt, CONFIG.FovZipline, 0)
		return
	end
	if hanging then
		updateHang(now)
		targetRoll = 0
		applyCamera(dt, CONFIG.FovNormal, 0)
		return
	end

	local moving = humanoid.MoveDirection.Magnitude > 0.1
	if isGrounded() and moving and not sliding then
		local flatSpeed = Vector3.new(rootPart.AssemblyLinearVelocity.X, 0, rootPart.AssemblyLinearVelocity.Z).Magnitude
		local cadence = math.clamp(0.48 - flatSpeed * 0.006, 0.24, 0.44)
		footstepTimer -= dt
		if footstepTimer <= 0 then
			footstepIndex += 1
			playMovementSound("Footstep", (footstepIndex % 2 == 0) and 0.96 or 1.04)
			footstepTimer = cadence
		end
	else
		footstepTimer = 0
	end

	-- Hold Space while running at a low obstacle to vault it; airborne, catch ledges and ziplines
	if isGrounded() then
		if moving and not sliding and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			tryVault()
		end
	else
		-- Ziplines take priority over ledges so a cable post is never mistaken for a ledge
		tryZipline(now, false)
		if not scripted and not hanging and not zipline then
			tryLedgeGrab(now)
		end
	end
	if scripted or hanging or zipline then
		targetRoll = 0
		applyCamera(dt, CONFIG.FovNormal, 0)
		return
	end

	local targetFov = CONFIG.FovNormal
	local targetCameraY = 0

	if sliding then
		local t = (now - slideStartTime) / CONFIG.SlideDuration
		-- Start from the actual incoming speed and bleed it off gradually. Never snap
		-- the player to a fixed slide speed, so fast entries keep their momentum.
		local slideProgress = ease(math.clamp(t, 0, 1))
		local speed = slideInitialSpeed + (CONFIG.SlideEndSpeed - slideInitialSpeed) * slideProgress

		if t >= 1 or not isGrounded() then
			stopSlide(math.max(speed, CONFIG.WalkSpeed))
		else
			humanoid.WalkSpeed = speed
			local v = rootPart.AssemblyLinearVelocity
			rootPart.AssemblyLinearVelocity = Vector3.new(slideDirection.X * speed, v.Y, slideDirection.Z * speed)
			targetFov = CONFIG.FovSlide
			targetCameraY = -CONFIG.SlideCameraDrop
		end
	end

	-- Hold the wall-jump launch direction briefly so air control can't cancel it
	if now < wallJumpLockUntil then
		local v = rootPart.AssemblyLinearVelocity
		rootPart.AssemblyLinearVelocity = Vector3.new(wallJumpHorizontal.X, v.Y, wallJumpHorizontal.Z)
	end

	if wallRunning then
		updateWallRun(moving)
	elseif not sliding then
		tryStartWallRun(moving)
	end

	-- Ordinary ground contact clamps immediately. Sliding deliberately bypasses
	-- this rule so slide momentum is conserved; airborne and wall-run momentum remain free.
	if not sliding and isGrounded() and not wallRunning then
		local velocity = rootPart.AssemblyLinearVelocity
		local flat = Vector3.new(velocity.X, 0, velocity.Z)
		if flat.Magnitude > CONFIG.GroundMomentumCap then
			local capped = flat.Unit * CONFIG.GroundMomentumCap
			rootPart.AssemblyLinearVelocity = Vector3.new(capped.X, velocity.Y, capped.Z)
		end
		currentSpeed = math.min(currentSpeed, CONFIG.GroundMomentumCap)
	end

	if not sliding then
		local wantsSprint = sprintHeld and moving
		local targetSpeed = wantsSprint and CONFIG.SprintSpeed or CONFIG.WalkSpeed

		if currentSpeed < targetSpeed then
			local progress = math.clamp((currentSpeed - CONFIG.WalkSpeed) / (CONFIG.SprintSpeed - CONFIG.WalkSpeed), 0, 1)
			-- Air control builds speed more gently than grounded running. Momentum itself
			-- remains uncapped in the air; this only reduces how quickly new speed is added.
			local accelerationBase = isGrounded() and CONFIG.Acceleration or CONFIG.AirAcceleration
			local acceleration = accelerationBase * (1 - CONFIG.AccelerationFalloff * progress)
			currentSpeed = math.min(targetSpeed, currentSpeed + acceleration * dt)
		elseif currentSpeed > targetSpeed and not wantsSprint then
			-- SprintSpeed is the normal powered-speed target, not a hard momentum ceiling.
			-- Keep above-cap speed while sprinting; release sprint to brake naturally.
			local braking = isGrounded() and CONFIG.Deceleration or CONFIG.AirDeceleration
			currentSpeed = math.max(targetSpeed, currentSpeed - braking * dt)
		end

		-- With no directional input in the air, retain horizontal velocity instead of
		-- letting the default character controller kill the run's momentum immediately.
		if not isGrounded() and not moving then
			local v = rootPart.AssemblyLinearVelocity
			local flat = Vector3.new(v.X, 0, v.Z)
			if flat.Magnitude > 0 then
				local retainedSpeed = math.max(0, flat.Magnitude - CONFIG.AirDeceleration * dt)
				local retained = flat.Unit * retainedSpeed
				rootPart.AssemblyLinearVelocity = Vector3.new(retained.X, v.Y, retained.Z)
			end
		end

		if isGrounded() then
			jumpBoost = 1
		end
		humanoid.WalkSpeed = currentSpeed * jumpBoost

		if wantsSprint then
			targetFov = CONFIG.FovSprint
		end
	end

	if wallRunning then
		targetFov = CONFIG.FovWallRun
		targetRoll = wallSide * math.rad(CONFIG.WallRunTilt)
	else
		targetRoll = 0
	end

	-- Heavier fall: gravity is stronger on the way down, so the jump rises normally but drops fast
	if not wallRunning and not isGrounded() then
		local v = rootPart.AssemblyLinearVelocity
		if v.Y < 0 then
			local extra = workspace.Gravity * (CONFIG.FallGravityMultiplier - 1) * dt
			rootPart.AssemblyLinearVelocity = Vector3.new(v.X, v.Y - extra, v.Z)
		end
	end

	applyCamera(dt, targetFov, targetCameraY)
end

-- Setup and input ----------------------------------------------------------

local function onCharacterAdded(character)
	humanoid = character:WaitForChild("Humanoid")
	rootPart = character:WaitForChild("HumanoidRootPart")
	rayParams.FilterDescendantsInstances = { character }
	standHeight = humanoid.HipHeight + rootPart.Size.Y / 2

	sliding = false
	wallRunning = false
	lastWallNormal = nil
	wallJumpLockUntil = 0
	scripted = nil
	hanging = false
	hangData = nil
	zipline = nil
	ziplineCooldownUntil = 0
	vaultCooldownUntil = 0
	ledgeCooldownUntil = 0
	fovKick = 0
	targetRoll = 0
	cameraBobTime = 0
	landingKick = 0
	lastAirVelocityY = 0
	hangMove = nil
	lastSpringboardAt = -10
	springboardQueued = false
	spaceHeld = false
	spaceActionConsumed = false
	footstepTimer = 0
	footstepIndex = 0
	createMovementSounds(rootPart)
	refreshPoseMotors(character)

	currentSpeed = CONFIG.WalkSpeed
	jumpBoost = 1
	humanoid.WalkSpeed = CONFIG.WalkSpeed
	camera.FieldOfView = CONFIG.FovNormal

	callAbilities("onCharacterAdded", character)

	humanoid.StateChanged:Connect(function(_, newState)
		if newState == Enum.HumanoidStateType.Landed then
			local impact = math.clamp(-lastAirVelocityY / 70, 0, 1)
			if impact > 0.2 then
				landingKick = math.max(landingKick, impact)
				landingKickAt = os.clock()
				playMovementSound("Land")
			end
			lastAirVelocityY = 0
			return
		end
		if newState ~= Enum.HumanoidStateType.Jumping or not rootPart then
			return
		end
		playMovementSound("Jump")
		lastAirVelocityY = 0
		if scripted or hanging or zipline then
			return
		end
		local v = rootPart.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		if flat.Magnitude > CONFIG.WalkSpeed + 2 then
			-- Jump taken at speed: boost horizontal speed, capped so slide-jumps don't overshoot
			local boostedSpeed = flat.Magnitude * CONFIG.JumpSpeedBoost
			local boosted = flat.Unit * boostedSpeed
			rootPart.AssemblyLinearVelocity = Vector3.new(boosted.X, v.Y, boosted.Z)
			jumpBoost = CONFIG.JumpSpeedBoost
		else
			jumpBoost = 1
		end
	end)
end

refreshZiplines()
CollectionService:GetInstanceAddedSignal("Zipline"):Connect(function()
	task.defer(refreshZiplines)
end)
CollectionService:GetInstanceRemovedSignal("Zipline"):Connect(refreshZiplines)

callAbilities("init", ctx)

if player.Character then
	task.spawn(onCharacterAdded, player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = true
	elseif input.KeyCode == Enum.KeyCode.C then
		if zipline then
			endZipline("drop")
		elseif hanging then
			dropFromLedge()
		else
			startSlide()
		end
	elseif input.KeyCode == Enum.KeyCode.A then
		if hanging then tryStartShimmy(-1) end
	elseif input.KeyCode == Enum.KeyCode.D then
		if hanging then tryStartShimmy(1) end
	elseif input.KeyCode == Enum.KeyCode.Space then
		if scripted and scripted.kind == "vault" then
			-- A second Space press during the vault queues a springboard on landing.
			spaceHeld = true
			springboardQueued = true
			spaceActionConsumed = true
		elseif hanging then
			-- updateHang handles climbing while Space remains held
			spaceHeld = true
			spaceActionConsumed = true
		elseif zipline then
			endZipline("jump")
			spaceActionConsumed = true
		elseif tryZipline(os.clock(), true) then
			-- caught a cable within reach
			spaceActionConsumed = true
		else
			spaceHeld = true
			springboardQueued = false
			spacePressedAt = os.clock()
			spaceActionConsumed = false
			if humanoid then humanoid.Jump = false end
			-- Start the vault on key-down, not key-up. Holding Space through
			-- the vault is then detected by its completion callback.
			if tryVault() then
				spaceActionConsumed = true
			end
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift then
		sprintHeld = false
	elseif input.KeyCode == Enum.KeyCode.Space then
		local wasHeld = spaceHeld
		spaceHeld = false
		if wasHeld and not spaceActionConsumed then
			if not tryWallJump() and humanoid then humanoid.Jump = true end
		end
		spaceActionConsumed = false
	end
end)

RunService.Heartbeat:Connect(update)

-- Camera lean while wall-running (applied right after Roblox's own camera update)
RunService.PreSimulation:Connect(applyProceduralPose)

RunService:BindToRenderStep("FreefallCameraTilt", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local alpha = 1 - math.exp(-CONFIG.TiltSmoothing * dt)
	cameraRoll = cameraRoll + (targetRoll - cameraRoll) * alpha
	local strafe = 0
	if humanoid then
		strafe = humanoid.MoveDirection:Dot(workspace.CurrentCamera.CFrame.RightVector)
	end
	local movementRoll = -strafe * math.rad(1.2)
	local totalRoll = cameraRoll + movementRoll
	if math.abs(totalRoll) > 0.0005 then
		local currentCamera = workspace.CurrentCamera
		currentCamera.CFrame = currentCamera.CFrame * CFrame.Angles(0, 0, totalRoll)
	end
end)
