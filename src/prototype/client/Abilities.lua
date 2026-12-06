-- FREEFALL Abilities (ModuleScript, child of MovementController)
-- Project VOID powers: Blink, Pull, Time Shift and Awareness, plus the energy meter and HUD.
--
-- Q (hold)  Blink      aim at a spot, release to teleport there
-- E         Pull       yank yourself to the highlighted ledge or surface
-- R         Time Shift slow the world around you for a few seconds
-- F         Awareness  toggle highlights for guards, cameras, interactables and routes
--
-- In the finished game each ability will be unlocked by story progress (you keep one after
-- Mission 1 and recover the rest from VOID facilities). For testing, everything is unlocked:
-- change CONFIG.Unlocked, or set a player attribute such as "Unlock_Blink" to true/false.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer

local Abilities = {}

local function playVoidCue(name, soundId, volume, speed)
	local sound = Instance.new("Sound")
	sound.Name = "FREEFALL_VOID_" .. name
	sound.SoundId = soundId
	sound.Volume = volume
	sound.PlaybackSpeed = speed
	sound.Parent = SoundService
	sound:Play()
	Debris:AddItem(sound, 3)
end

local CONFIG = {
	Unlocked = { Blink = true, Pull = true, TimeShift = true, Awareness = true },
	Keys = {
		Blink = Enum.KeyCode.Q,
		Pull = Enum.KeyCode.E,
		TimeShift = Enum.KeyCode.R,
		Awareness = Enum.KeyCode.F,
	},

	EnergyMax = 100,
	EnergyRegenDelay = 0.8, -- seconds after spending before energy comes back
	EnergyRegenRate = 16, -- energy per second

	BlinkCost = 25,
	BlinkRange = 40,
	BlinkMinDistance = 3,
	BlinkLedgeSearch = 6, -- blinking at a wall places you on its top if the top is this close above the aim point
	BlinkMinCarrySpeed = 12, -- you keep at least this much speed after a blink

	PullCost = 20,
	PullRange = 65,
	PullSpeed = 90, -- studs/s during the pull

	TimeShiftCost = 35,
	TimeShiftDuration = 4, -- seconds
	TimeShiftScale = 0.25, -- how fast the world runs during Time Shift (1 = normal)
	TimeShiftCooldown = 1.5,

	AwarenessStartCost = 5,
	AwarenessDrain = 3, -- energy per second while on
	AwarenessRange = 90,
	AwarenessMaxTargets = 28, -- Roblox only renders about 31 highlights at once
	AwarenessRefresh = 0.25,
}

local KIND_COLORS = {
	Guard = Color3.fromRGB(255, 70, 60),
	Camera = Color3.fromRGB(255, 150, 40),
	Interact = Color3.fromRGB(255, 225, 60),
	Route = Color3.fromRGB(80, 200, 255),
}
local DEFAULT_KIND_COLOR = Color3.fromRGB(255, 255, 255)

local COSTS = {
	Blink = CONFIG.BlinkCost,
	Pull = CONFIG.PullCost,
	TimeShift = CONFIG.TimeShiftCost,
	Awareness = CONFIG.AwarenessStartCost,
}

local ctx = nil
local remote = nil

local energy = CONFIG.EnergyMax
local lastEnergyUse = -10
local energyFlashUntil = 0

local blinkAiming = false
local blinkDestination = nil
local blinkPreview = nil

local pullTarget = nil
local pullMarker = nil

local timeShiftUntil = 0
local timeShiftCooldownUntil = 0
local timeShiftActive = false

local awarenessOn = false
local awarenessTimer = 0
local highlights = {}
local highlightFolder = nil

local effects = nil
local hud = nil
local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude
overlapParams.RespectCanCollide = true

-- Helpers --------------------------------------------------------------------

local function isUnlocked(name)
	local override = player:GetAttribute("Unlock_" .. name)
	if override ~= nil then
		return override
	end
	return CONFIG.Unlocked[name] == true
end

local function spendEnergy(cost, now)
	if energy < cost then
		energyFlashUntil = now + 0.35
		return false
	end
	energy = energy - cost
	lastEnergyUse = now
	return true
end

local function makeMarker(size, color)
	local marker = Instance.new("Part")
	marker.Shape = Enum.PartType.Ball
	marker.Size = Vector3.new(size, size, size)
	marker.Material = Enum.Material.Neon
	marker.Color = color
	marker.Transparency = 0.45
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.CastShadow = false
	return marker
end

local function worldParent()
	return workspace.CurrentCamera
end

-- HUD ------------------------------------------------------------------------

local SLOT_DEFS = {
	{ name = "Blink", label = "BLINK" },
	{ name = "Pull", label = "PULL" },
	{ name = "TimeShift", label = "TIME" },
	{ name = "Awareness", label = "AWARE" },
}

local function buildHud()
	local playerGui = player:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("FreefallHUD")
	if old then
		old:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "FreefallHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5
	gui.Parent = playerGui

	local dot = Instance.new("Frame")
	dot.Name = "Crosshair"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(4, 4)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	dot.BackgroundTransparency = 0.3
	dot.BorderSizePixel = 0
	dot.Parent = gui
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = dot

	local barBack = Instance.new("Frame")
	barBack.Name = "EnergyBar"
	barBack.AnchorPoint = Vector2.new(0.5, 1)
	barBack.Position = UDim2.new(0.5, 0, 1, -24)
	barBack.Size = UDim2.fromOffset(304, 10)
	barBack.BackgroundColor3 = Color3.fromRGB(12, 16, 22)
	barBack.BackgroundTransparency = 0.35
	barBack.BorderSizePixel = 0
	barBack.Parent = gui
	local backCorner = Instance.new("UICorner")
	backCorner.CornerRadius = UDim.new(0, 3)
	backCorner.Parent = barBack

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(70, 200, 255)
	fill.BorderSizePixel = 0
	fill.Parent = barBack
	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 3)
	fillCorner.Parent = fill

	local slots = {}
	for index, def in ipairs(SLOT_DEFS) do
		local slot = Instance.new("Frame")
		slot.Name = def.name
		slot.AnchorPoint = Vector2.new(0, 1)
		slot.Position = UDim2.new(0.5, -152 + (index - 1) * 78, 1, -42)
		slot.Size = UDim2.fromOffset(70, 34)
		slot.BackgroundColor3 = Color3.fromRGB(12, 16, 22)
		slot.BackgroundTransparency = 0.4
		slot.BorderSizePixel = 0
		slot.Parent = gui
		local slotCorner = Instance.new("UICorner")
		slotCorner.CornerRadius = UDim.new(0, 4)
		slotCorner.Parent = slot
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1.5
		stroke.Color = Color3.fromRGB(80, 90, 105)
		stroke.Parent = slot

		local keyName = CONFIG.Keys[def.name].Name
		local text = Instance.new("TextLabel")
		text.BackgroundTransparency = 1
		text.Size = UDim2.fromScale(1, 1)
		text.Font = Enum.Font.GothamBold
		text.TextSize = 12
		text.Text = keyName .. "\n" .. def.label
		text.TextColor3 = Color3.new(1, 1, 1)
		text.Parent = slot

		slots[def.name] = { frame = slot, stroke = stroke, text = text }
	end

	local flash = Instance.new("Frame")
	flash.Name = "Flash"
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.fromRGB(190, 230, 255)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.ZIndex = 10
	flash.Parent = gui

	return { gui = gui, fill = fill, slots = slots, flash = flash }
end

local function screenFlash(strength)
	if not hud then
		return
	end
	hud.flash.BackgroundTransparency = 1 - strength
	TweenService:Create(hud.flash, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
end

local function updateHud(now)
	if not hud then
		return
	end
	local fraction = energy / CONFIG.EnergyMax
	hud.fill.Size = UDim2.fromScale(fraction, 1)
	if now < energyFlashUntil then
		hud.fill.BackgroundColor3 = Color3.fromRGB(255, 80, 70)
	elseif fraction < 0.25 then
		hud.fill.BackgroundColor3 = Color3.fromRGB(255, 170, 60)
	else
		hud.fill.BackgroundColor3 = Color3.fromRGB(70, 200, 255)
	end

	for name, slot in pairs(hud.slots) do
		local unlocked = isUnlocked(name)
		local affordable = energy >= COSTS[name]
		local active = false
		if name == "Blink" then
			active = blinkAiming
		elseif name == "Pull" then
			active = pullTarget ~= nil and affordable
		elseif name == "TimeShift" then
			active = timeShiftActive
		elseif name == "Awareness" then
			active = awarenessOn
		end

		if not unlocked then
			slot.text.TextColor3 = Color3.fromRGB(90, 95, 105)
			slot.stroke.Color = Color3.fromRGB(50, 55, 62)
		elseif active then
			slot.text.TextColor3 = Color3.fromRGB(255, 255, 255)
			slot.stroke.Color = Color3.fromRGB(90, 220, 255)
		elseif not affordable then
			slot.text.TextColor3 = Color3.fromRGB(150, 110, 110)
			slot.stroke.Color = Color3.fromRGB(110, 70, 70)
		else
			slot.text.TextColor3 = Color3.fromRGB(220, 230, 240)
			slot.stroke.Color = Color3.fromRGB(80, 90, 105)
		end
	end
end

-- Screen tint (Time Shift / Awareness) -----------------------------------------

local function buildEffects()
	local old = Lighting:FindFirstChild("FreefallEffects")
	if old then
		old:Destroy()
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "FreefallEffects"
	cc.Parent = Lighting
	return cc
end

local function updateEffects(dt)
	if not effects then
		return
	end
	local saturation = 0
	local contrast = 0
	local tint = Color3.new(1, 1, 1)
	if timeShiftActive then
		saturation = -0.6
		contrast = 0.12
		tint = Color3.fromRGB(190, 205, 255)
	elseif awarenessOn then
		saturation = -0.25
		contrast = 0.08
		tint = Color3.fromRGB(205, 235, 255)
	end
	local alpha = 1 - math.exp(-6 * dt)
	effects.Saturation = effects.Saturation + (saturation - effects.Saturation) * alpha
	effects.Contrast = effects.Contrast + (contrast - effects.Contrast) * alpha
	effects.TintColor = effects.TintColor:Lerp(tint, alpha)
end

-- Blink ----------------------------------------------------------------------

local function spaceIsClear(position)
	local boxCFrame = CFrame.new(position + Vector3.new(0, -0.15, 0))
	local parts = workspace:GetPartBoundsInBox(boxCFrame, Vector3.new(2.2, 5.4, 2.2), overlapParams)
	for _, part in ipairs(parts) do
		if part.CanCollide then
			return false
		end
	end
	return true
end

-- Tries the aimed point first, then nudges up / back toward you until the space is clear.
local function resolveClear(destination, look)
	local offsets = {
		Vector3.zero,
		Vector3.new(0, 1.2, 0),
		Vector3.new(0, 2.4, 0),
		-look * 1.5,
		-look * 3,
		Vector3.new(0, 1.2, 0) - look * 1.5,
	}
	for _, offset in ipairs(offsets) do
		local candidate = destination + offset
		if spaceIsClear(candidate) then
			return candidate
		end
	end
	return nil
end

local function computeBlink()
	local root = ctx.getRoot()
	local cam = ctx.camera
	local origin = cam.CFrame.Position
	local look = cam.CFrame.LookVector
	local standHeight = ctx.standHeight()

	local hit = workspace:Raycast(origin, look * CONFIG.BlinkRange, ctx.rayParams)
	local destination = nil
	if hit then
		local normal = hit.Normal
		if normal.Y > 0.7 then
			destination = hit.Position + Vector3.new(0, standHeight, 0)
		elseif normal.Y < -0.7 then
			destination = hit.Position + Vector3.new(0, -3.4, 0)
		else
			local flat = Vector3.new(normal.X, 0, normal.Z)
			if flat.Magnitude < 0.05 then
				return nil
			end
			flat = flat.Unit
			local probe = hit.Position - flat * 1.2
			local top = workspace:Raycast(
				probe + Vector3.new(0, CONFIG.BlinkLedgeSearch, 0),
				Vector3.new(0, -(CONFIG.BlinkLedgeSearch + 0.5), 0),
				ctx.rayParams
			)
			if top and top.Normal.Y > 0.7 then
				destination = Vector3.new(probe.X, top.Position.Y + standHeight, probe.Z)
			else
				destination = hit.Position + flat * 1.5
			end
		end
	else
		destination = origin + look * CONFIG.BlinkRange
	end

	local resolved = resolveClear(destination, look)
	if not resolved then
		return nil
	end
	if (resolved - root.Position).Magnitude < CONFIG.BlinkMinDistance then
		return nil
	end
	return resolved
end

local function performBlink(destination, now)
	local root = ctx.getRoot()
	local oldVelocity = root.AssemblyLinearVelocity
	local oldFlat = Vector3.new(oldVelocity.X, 0, oldVelocity.Z)

	ctx.cancelActions()

	local look = ctx.camera.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 0.05 then
		flatLook = Vector3.new(0, 0, -1)
	end
	flatLook = flatLook.Unit

	root.CFrame = CFrame.new(destination) * root.CFrame.Rotation
	local carry = math.max(oldFlat.Magnitude, CONFIG.BlinkMinCarrySpeed)
	local vertical = math.clamp(oldVelocity.Y, -10, 10)
	ctx.applyMomentum(flatLook * carry + Vector3.new(0, vertical, 0))
	ctx.fovKick(14)
	screenFlash(0.45)
	playVoidCue("Blink", "rbxasset://sounds/action_jump.mp3", 0.32, 1.65)
end

local function beginBlinkAim(now)
	if not isUnlocked("Blink") or blinkAiming or ctx.isBusy() then
		return
	end
	if energy < CONFIG.BlinkCost then
		energyFlashUntil = now + 0.35
		return
	end
	blinkAiming = true
end

local function endBlinkAim(execute, now)
	if not blinkAiming then
		return
	end
	blinkAiming = false
	if blinkPreview then
		blinkPreview.Parent = nil
	end
	if execute and blinkDestination and not ctx.isBusy() then
		if spendEnergy(CONFIG.BlinkCost, now) then
			performBlink(blinkDestination, now)
		end
	end
	blinkDestination = nil
end

-- Pull -----------------------------------------------------------------------

local function computePull()
	local root = ctx.getRoot()
	local cam = ctx.camera
	local origin = cam.CFrame.Position
	local look = cam.CFrame.LookVector
	local standHeight = ctx.standHeight()
	local cfg = ctx.config

	local hit = workspace:Raycast(origin, look * CONFIG.PullRange, ctx.rayParams)
	if not hit then
		return nil
	end
	local normal = hit.Normal

	if normal.Y > 0.7 then
		-- A floor, roof or platform top: land on it
		local destination = hit.Position + Vector3.new(0, standHeight, 0)
		if (destination - root.Position).Magnitude < 8 then
			return nil
		end
		if workspace:Raycast(hit.Position + Vector3.new(0, 0.2, 0), Vector3.new(0, 4.5, 0), ctx.rayParams) then
			return nil
		end
		return { destination = destination, point = hit.Position, ledge = nil }
	end

	if math.abs(normal.Y) < 0.3 then
		-- A wall: find the ledge along its top and hang from it
		local flat = Vector3.new(normal.X, 0, normal.Z).Unit
		local ledge = ctx.ledgeFromFace(hit.Position, flat)
		if not ledge then
			return nil
		end
		local hangPosition = Vector3.new(ledge.facePoint.X, ledge.topY - cfg.HangDrop, ledge.facePoint.Z)
			+ flat * cfg.HangWallOffset
		if (hangPosition - root.Position).Magnitude < 4 then
			return nil
		end
		return {
			destination = hangPosition,
			point = Vector3.new(hit.Position.X, ledge.topY, hit.Position.Z),
			ledge = ledge,
		}
	end
	return nil
end

local function tryPull(now)
	if not isUnlocked("Pull") or ctx.isBusy() then
		return
	end
	if not pullTarget then
		return
	end
	if not spendEnergy(CONFIG.PullCost, now) then
		return
	end
	local target = pullTarget
	pullTarget = nil
	if pullMarker then
		pullMarker.Parent = nil
	end
	if ctx.pullTo(target.destination, target.ledge, CONFIG.PullSpeed) then
		ctx.fovKick(10)
		playVoidCue("Pull", "rbxasset://sounds/action_footsteps_plastic.mp3", 0.28, 0.58)
	end
end

-- Time Shift -----------------------------------------------------------------

local function tryTimeShift(now)
	if not isUnlocked("TimeShift") or timeShiftActive or now < timeShiftCooldownUntil then
		return
	end
	if not spendEnergy(CONFIG.TimeShiftCost, now) then
		return
	end
	timeShiftActive = true
	timeShiftUntil = now + CONFIG.TimeShiftDuration
	if remote then
		remote:FireServer(CONFIG.TimeShiftScale, CONFIG.TimeShiftDuration)
	end
	ctx.fovKick(-6)
	playVoidCue("TimeShift", "rbxasset://sounds/action_jump.mp3", 0.3, 0.52)
end

-- Awareness ------------------------------------------------------------------

local function clearHighlights()
	for inst, highlight in pairs(highlights) do
		highlight:Destroy()
		highlights[inst] = nil
	end
end

local function refreshAwareness()
	local root = ctx.getRoot()
	if not root then
		return
	end
	local origin = root.Position
	local list = {}
	for _, inst in ipairs(CollectionService:GetTagged("AwarenessTarget")) do
		local ok, pivot = pcall(function()
			return inst:GetPivot().Position
		end)
		if ok then
			local distance = (pivot - origin).Magnitude
			if distance <= CONFIG.AwarenessRange then
				table.insert(list, { inst = inst, distance = distance })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.distance < b.distance
	end)

	local keep = {}
	for i = 1, math.min(#list, CONFIG.AwarenessMaxTargets) do
		local inst = list[i].inst
		keep[inst] = true
		if not highlights[inst] then
			local color = KIND_COLORS[inst:GetAttribute("Kind")] or DEFAULT_KIND_COLOR
			local highlight = Instance.new("Highlight")
			highlight.Adornee = inst
			highlight.FillColor = color
			highlight.OutlineColor = color
			highlight.FillTransparency = 0.55
			highlight.OutlineTransparency = 0
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			highlight.Parent = highlightFolder
			highlights[inst] = highlight
		end
	end
	for inst, highlight in pairs(highlights) do
		if not keep[inst] then
			highlight:Destroy()
			highlights[inst] = nil
		end
	end
end

local function setAwareness(on)
	awarenessOn = on
	if on then
		awarenessTimer = 0
		playVoidCue("AwarenessOn", "rbxasset://sounds/action_jump.mp3", 0.18, 2.0)
	else
		clearHighlights()
		playVoidCue("AwarenessOff", "rbxasset://sounds/action_footsteps_plastic.mp3", 0.14, 0.7)
	end
end

local function toggleAwareness(now)
	if not isUnlocked("Awareness") then
		return
	end
	if awarenessOn then
		setAwareness(false)
		return
	end
	if not spendEnergy(CONFIG.AwarenessStartCost, now) then
		return
	end
	setAwareness(true)
end

-- Public API -----------------------------------------------------------------

function Abilities.getTimeScale()
	if timeShiftActive then
		return CONFIG.TimeShiftScale
	end
	return 1
end

function Abilities.setUnlocked(name, value)
	CONFIG.Unlocked[name] = value
end

function Abilities.init(context)
	ctx = context
	remote = ReplicatedStorage:WaitForChild("FREEFALL_TimeShiftEvent", 3)
	hud = buildHud()
	effects = buildEffects()

	highlightFolder = Instance.new("Folder")
	highlightFolder.Name = "FreefallAwareness"
	highlightFolder.Parent = worldParent()

	blinkPreview = makeMarker(2.6, Color3.fromRGB(90, 200, 255))
	pullMarker = makeMarker(1.4, Color3.fromRGB(255, 225, 90))

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not ctx then
			return
		end
		local key = input.KeyCode
		local now = os.clock()
		if key == CONFIG.Keys.Blink then
			beginBlinkAim(now)
		elseif key == CONFIG.Keys.Pull then
			tryPull(now)
		elseif key == CONFIG.Keys.TimeShift then
			tryTimeShift(now)
		elseif key == CONFIG.Keys.Awareness then
			toggleAwareness(now)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == CONFIG.Keys.Blink then
			endBlinkAim(true, os.clock())
		end
	end)
end

function Abilities.onCharacterAdded(character)
	overlapParams.FilterDescendantsInstances = { character }
	energy = CONFIG.EnergyMax
	blinkAiming = false
	blinkDestination = nil
	pullTarget = nil
	timeShiftActive = false
	timeShiftUntil = 0
	setAwareness(false)
	if blinkPreview then
		blinkPreview.Parent = nil
	end
	if pullMarker then
		pullMarker.Parent = nil
	end
end

function Abilities.update(dt, now)
	if not ctx then
		return
	end
	local root = ctx.getRoot()
	if not root then
		return
	end

	-- Energy
	local drain = 0
	if awarenessOn then
		drain = CONFIG.AwarenessDrain
	end
	if drain > 0 then
		energy = math.max(0, energy - drain * dt)
		lastEnergyUse = now
		if energy <= 0 then
			setAwareness(false)
		end
	elseif now - lastEnergyUse >= CONFIG.EnergyRegenDelay then
		energy = math.min(CONFIG.EnergyMax, energy + CONFIG.EnergyRegenRate * dt)
	end

	-- Time Shift timing
	if timeShiftActive and now >= timeShiftUntil then
		timeShiftActive = false
		timeShiftCooldownUntil = now + CONFIG.TimeShiftCooldown
	end

	-- Blink aiming preview
	if blinkAiming then
		if ctx.isBusy() then
			endBlinkAim(false, now)
		else
			blinkDestination = computeBlink()
			if blinkDestination then
				blinkPreview.Position = blinkDestination
				blinkPreview.Color = Color3.fromRGB(90, 200, 255)
			else
				blinkPreview.Position = ctx.camera.CFrame.Position + ctx.camera.CFrame.LookVector * 6
				blinkPreview.Color = Color3.fromRGB(255, 90, 80)
			end
			blinkPreview.Parent = worldParent()
		end
	end

	-- Pull target marker
	pullTarget = nil
	if isUnlocked("Pull") and not blinkAiming and not ctx.isBusy() then
		pullTarget = computePull()
	end
	if pullTarget and energy >= CONFIG.PullCost then
		pullMarker.Position = pullTarget.point
		pullMarker.Parent = worldParent()
	else
		pullMarker.Parent = nil
	end

	-- Awareness highlights
	if awarenessOn then
		awarenessTimer = awarenessTimer - dt
		if awarenessTimer <= 0 then
			awarenessTimer = CONFIG.AwarenessRefresh
			refreshAwareness()
		end
	end

	updateEffects(dt)
	updateHud(now)
end

return Abilities
