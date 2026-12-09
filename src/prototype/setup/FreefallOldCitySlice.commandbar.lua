-- FREEFALL Old City vertical slice, block OC-01 (add-on installer)
--
-- WHAT THIS IS
--   A realistic-direction greybox-plus-dressing of ONE Old City block, built from Roblox Parts, plus a
--   lighting profile and a lighting/material test scene. It follows docs/world/OLD_CITY_BLOCK_OC-01.md
--   and docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md. It is NOT final art: final quality needs
--   authored meshes, PBR textures, animation and audio (see docs/production/OLD_CITY_ASSET_BRIEFS.md).
--
-- HOW TO USE (Roblox Studio)
--   1. Run FreefallSetup.commandbar.lua first (movement scripts, Rooftop Run, foundation).
--   2. View > Command Bar, paste this ENTIRE file, press Enter.
--   3. Watch the Output window for "FREEFALL Old City slice ready", then press Play.
--
-- SAFETY
--   Everything is built inside one folder marked FREEFALLGenerated and rebuilt on re-run. Nothing else is
--   deleted. Switches below change behaviour. The only existing objects it touches are FREEFALL's own:
--   the lighting effects the main installer created, and (optionally) the main installer's SpawnLocation.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")

-- ===== Switches (change true/false, then run again) =====================================
local START_IN_OLD_CITY_SLICE = true -- spawn at the slice instead of the Rooftop Run start
local APPLY_OLD_CITY_LIGHTING = true -- apply the Old City late-afternoon lighting profile
local BUILD_LIGHTING_TEST_SCENE = true -- material swatches and fixed review cameras (LT-01)
local LINK_FROM_ROOFTOP_RUN = true -- zipline from the Rooftop Run finish roof down into the slice

local GENERATED = "FREEFALLGenerated"
local ROOT_NAME = "FREEFALL_OldCitySlice"

-- ===== Rebuild safely: remove only an earlier copy of this slice ===========================
for _, child in ipairs(Workspace:GetChildren()) do
	if child:IsA("Folder") and child:GetAttribute(GENERATED) == true and string.sub(child.Name, 1, #ROOT_NAME) == ROOT_NAME then
		child:Destroy()
	end
end

local rootName = ROOT_NAME
do
	local suffix = 2
	while Workspace:FindFirstChild(rootName) do
		rootName = ROOT_NAME .. "_" .. suffix
		suffix += 1
	end
end
local root = Instance.new("Folder")
root.Name = rootName
root:SetAttribute(GENERATED, true)
root:SetAttribute("DistrictId", "OldCity")
root:SetAttribute("BlockId", "OC-01")
root:SetAttribute("SliceVersion", "0.7-greybox-dressing")
root:SetAttribute("LightingProfile", "OldCity_LateAfternoon")
root:SetAttribute("AmbienceProfile", "OldCity_Bed_Pending_Audio")
root.Parent = Workspace

-- ===== Coordinates ======================================================================
-- G is the street surface height: the same height as the main installer's DistrictFoundation top, so the
-- slice continues that ground. Local coordinates (x, y, z) are relative to O; y = 0 is street level.
local G = -31
local O = Vector3.new(1350, G, 300)
local FLOOR_H = 10.5 -- storey height (about 3.3 m at this project's scale)
local PLINTH = 0.4 -- interior ground floor sits 0.4 above the street

local function W(x, y, z)
	return Vector3.new(O.X + x, O.Y + y, O.Z + z)
end

-- ===== Randomness, colour and material helpers ============================================
local rng = Random.new(20261207)
local function R(a, b)
	return a + rng:NextNumber() * (b - a)
end
local function chance(p)
	return rng:NextNumber() < p
end
local function pick(list)
	return list[rng:NextInteger(1, #list)]
end

local C = Color3.fromRGB
local function vary(color, amount)
	local k = 1 + (rng:NextNumber() - 0.5) * 2 * amount
	return Color3.new(math.clamp(color.R * k, 0, 1), math.clamp(color.G * k, 0, 1), math.clamp(color.B * k, 0, 1))
end

-- Roblox added several materials in 2024. If this Studio version lacks one, fall back instead of erroring.
local function mat(name, fallback)
	local ok, found = pcall(function()
		return Enum.Material[name]
	end)
	if ok and found then
		return found
	end
	return fallback
end

-- Semantic material library. Every part gets a FFMaterial attribute naming its role, so authored
-- MaterialVariants can replace these built-in materials later without touching the layout code.
local M = {
	plaster = mat("Plaster", Enum.Material.Concrete),
	concrete = Enum.Material.Concrete,
	brick = Enum.Material.Brick,
	stone = Enum.Material.Limestone,
	cobble = Enum.Material.Cobblestone,
	asphalt = Enum.Material.Asphalt,
	pavement = Enum.Material.Pavement,
	metal = Enum.Material.Metal,
	rust = Enum.Material.CorrodedMetal,
	plate = Enum.Material.DiamondPlate,
	wood = Enum.Material.WoodPlanks,
	glass = Enum.Material.Glass,
	fabric = Enum.Material.Fabric,
	rubber = mat("Rubber", Enum.Material.SmoothPlastic),
	roofClay = mat("ClayRoofTiles", Enum.Material.Brick),
	tile = mat("CeramicTiles", Enum.Material.Concrete),
	leaf = Enum.Material.LeafyGrass,
	smooth = Enum.Material.SmoothPlastic,
	neon = Enum.Material.Neon,
}

-- Old City palette: warm, weathered masonry; muted painted trim; cool dark glass; rust and soot accents.
local PAL = {
	plasterWarm = C(186, 162, 130), plasterSand = C(198, 176, 142), plasterOchre = C(178, 142, 96),
	plasterSage = C(132, 148, 128), plasterSlate = C(128, 144, 158), plasterRose = C(180, 140, 128),
	brick = C(144, 90, 70), brickDark = C(112, 72, 58), stone = C(168, 160, 146), concrete = C(150, 148, 142),
	concreteDark = C(104, 104, 102), plinth = C(96, 92, 86), soot = C(54, 50, 48),
	frame = C(64, 54, 46), frameGreen = C(58, 76, 68), shutterWood = C(104, 78, 54), shutterGreen = C(70, 94, 80),
	shutterBlue = C(72, 88, 106), glass = C(66, 92, 100), glassWarm = C(214, 164, 92),
	metal = C(92, 96, 100), metalDark = C(52, 56, 60), rust = C(140, 82, 54), pipe = C(112, 98, 86),
	roofTar = C(58, 56, 54), roofClay = C(146, 86, 62), wood = C(124, 94, 66), woodDark = C(82, 62, 46),
	cobble = C(106, 100, 94), asphalt = C(54, 56, 60), pavement = C(132, 128, 120), kerb = C(154, 150, 142),
	foliage = C(72, 98, 58), tarp = C(94, 112, 130), lamp = C(255, 214, 150), paper = C(210, 200, 176),
	paint = C(220, 214, 200),
}
local WALL_COLORS = { PAL.plasterWarm, PAL.plasterSand, PAL.plasterOchre, PAL.plasterSage, PAL.plasterSlate, PAL.plasterRose }
local SHUTTER_COLORS = { PAL.shutterWood, PAL.shutterGreen, PAL.shutterBlue }

-- ===== Part creation ====================================================================
local partCount = 0
local lightCount = 0

-- opts: g = ghost (no collision / queries / touch), t = transparency, ns = no shadow, role = FFMaterial name
local function P(parent, name, size, cframe, color, material, opts)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or M.concrete
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts then
		if opts.g then
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
		end
		if opts.t then
			p.Transparency = opts.t
		end
		if opts.ns then
			p.CastShadow = false
		end
		if opts.role then
			p:SetAttribute("FFMaterial", opts.role)
		end
	end
	p.Parent = parent
	partCount += 1
	return p
end

-- Axis-aligned box from local min/max coordinates
local function BOX(parent, name, x0, x1, y0, y1, z0, z1, color, material, opts)
	local size = Vector3.new(math.abs(x1 - x0), math.abs(y1 - y0), math.abs(z1 - z0))
	local center = W((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	return P(parent, name, size, CFrame.new(center), color, material, opts)
end

local function cylinderPart(parent, name, diameter, length, cframe, color, material, opts)
	local p = P(parent, name, Vector3.new(length, diameter, diameter), cframe, color, material, opts)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Vertical cylinder centred at local (x, y, z) with the given height
local function vcyl(parent, name, diameter, height, x, y, z, color, material, opts)
	return cylinderPart(parent, name, diameter, height, CFrame.new(W(x, y, z)) * CFrame.Angles(0, 0, math.rad(90)), color, material, opts)
end

-- Horizontal cylinder along local X (axis = "x") or Z (axis = "z")
local function hcyl(parent, name, diameter, length, x, y, z, axis, color, material, opts)
	local rot = CFrame.Angles(0, 0, 0)
	if axis == "z" then
		rot = CFrame.Angles(0, math.rad(90), 0)
	end
	return cylinderPart(parent, name, diameter, length, CFrame.new(W(x, y, z)) * rot, color, material, opts)
end

-- A thin line (cable, rope, wire) between two local points
local function line(parent, name, a, b, thickness, color, material)
	local wa, wb = W(a.X, a.Y, a.Z), W(b.X, b.Y, b.Z)
	local length = (wb - wa).Magnitude
	local p = P(parent, name, Vector3.new(thickness, thickness, length), CFrame.lookAt((wa + wb) / 2, wb), color, material or M.metal, { g = true, ns = true })
	return p
end

local function newModel(parent, name, attributes)
	local m = Instance.new("Model")
	m.Name = name
	for k, v in pairs(attributes or {}) do
		m:SetAttribute(k, v)
	end
	m.Parent = parent
	return m
end

local function newFolder(parent, name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

-- A practical light (lamp, window glow): small emissive fixture plus a PointLight
local function lamp(parent, name, x, y, z, color, brightness, range, fixtureSize)
	local size = fixtureSize or Vector3.new(0.7, 0.7, 0.7)
	local head = P(parent, name, size, CFrame.new(W(x, y, z)), color, M.neon, { g = true, ns = true })
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = brightness
	light.Range = range
	light.Shadows = false
	light.Parent = head
	lightCount += 1
	return head
end

-- Text or symbol on a flat surface. face: NormalId of the part to draw on.
local function sign(parent, name, size, cframe, backColor, text, textColor, textSize, material)
	local p = P(parent, name, size, cframe, backColor, material or M.metal, { g = true })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- overlay parts are built with local +Z pointing out of the wall
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.6
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = textColor
	label.TextTransparency = 0.12
	label.Parent = gui
	return p
end

-- The resistance marking: a painted ring crossed by a vertical stroke. Drawn with UI shapes so it needs no image asset.
local function resistanceMark(parent, cframe, scale)
	local p = P(parent, "FF_ENV_OldCity_ResistanceMark", Vector3.new(3 * scale, 3 * scale, 0.05), cframe, PAL.plinth, M.concrete, { g = true, t = 1 })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 0.5
	gui.Parent = p
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(0.82, 0.82)
	ring.BackgroundTransparency = 1
	ring.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = ring
	local stroke = Instance.new("UIStroke")
	stroke.Color = PAL.paint
	stroke.Thickness = 7 * scale
	stroke.Transparency = 0.2
	stroke.Parent = ring
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Position = UDim2.fromScale(0.5, 0.5)
	bar.Size = UDim2.fromScale(0.07, 1.0)
	bar.BackgroundColor3 = PAL.paint
	bar.BackgroundTransparency = 0.2
	bar.BorderSizePixel = 0
	bar.Parent = gui
	return p
end

-- ===== Facade kit =======================================================================
-- A face is one outside wall of a lot. Overlay parts are built with local +Z pointing out of the wall,
-- so SurfaceGuis on them use the Back face and thickness is measured outward.
local FACE_DEFS = {
	S = { yaw = 180, out = Vector3.new(0, 0, -1), along = Vector3.new(1, 0, 0) },
	N = { yaw = 0, out = Vector3.new(0, 0, 1), along = Vector3.new(1, 0, 0) },
	W = { yaw = -90, out = Vector3.new(-1, 0, 0), along = Vector3.new(0, 0, 1) },
	E = { yaw = 90, out = Vector3.new(1, 0, 0), along = Vector3.new(0, 0, 1) },
}

local function faceFrame(b, key)
	local d = FACE_DEFS[key]
	local origin, length
	if key == "S" then
		origin, length = Vector3.new(b.x0, 0, b.z0), b.x1 - b.x0
	elseif key == "N" then
		origin, length = Vector3.new(b.x0, 0, b.z1), b.x1 - b.x0
	elseif key == "W" then
		origin, length = Vector3.new(b.x0, 0, b.z0), b.z1 - b.z0
	else
		origin, length = Vector3.new(b.x1, 0, b.z0), b.z1 - b.z0
	end
	return { key = key, origin = origin, along = d.along, out = d.out, yaw = d.yaw, length = length }
end

-- Position on a face in local coordinates: s along the wall, y above street, o outward from the wall surface
local function facePoint(fr, s, y, o)
	return fr.origin + fr.along * s + Vector3.new(0, y, 0) + fr.out * o
end

local function onWall(parent, name, fr, s, y, o, w, h, t, color, material, opts)
	local pos = facePoint(fr, s, y, o)
	return P(parent, name, Vector3.new(w, h, t), CFrame.new(W(pos.X, pos.Y, pos.Z)) * CFrame.Angles(0, math.rad(fr.yaw), 0), color, material, opts)
end

local SHOP_SIGNS = { "TEA", "REPAIRS", "TAILOR", "HARDWARE", "PHARMACY", "NOODLES", "BOOKS", "BAKERY", "LAUNDRY", "TOBACCO" }
local NOTICES = {
	"CIVIC NOTICE\nMovement after dark restricted\nBy order of the Directorate",
	"LOST\nGrey cat, answers to nothing\nAsk at the tea stall",
	"WATER RATIONING\nTaps off 22:00 - 05:00",
	"ROOMS TO LET\nNo questions asked\nNo visitors after curfew",
}

local function windowUnit(parent, fr, s, yc, st, ground)
	local w, h = 3.4, 5.0
	if ground then
		w, h = 2.8, 3.4
	end
	onWall(parent, "FF_ENV_OldCity_WindowFrame", fr, s, yc, 0.18, w + 0.9, h + 0.9, 0.36, st.frame, M.wood, { g = true, role = "OC_Frame_Painted" })
	local lit = (not ground) and chance(0.14)
	local glassColor = PAL.glass
	local glassMaterial = M.glass
	local glassOpts = { g = true, ns = true, t = 0.25, role = "OC_Glass_Dirty" }
	if lit then
		glassColor, glassMaterial, glassOpts = PAL.glassWarm, M.neon, { g = true, ns = true, t = 0.4, role = "OC_Emissive_Warm" }
	end
	onWall(parent, "FF_ENV_OldCity_WindowGlass", fr, s, yc, 0.3, w, h, 0.1, glassColor, glassMaterial, glassOpts)
	onWall(parent, "FF_ENV_OldCity_Sill", fr, s, yc - h / 2 - 0.3, 0.45, w + 1.2, 0.5, 0.9, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
	if ground then
		onWall(parent, "FF_ENV_OldCity_WindowBars", fr, s, yc, 0.55, w, h, 0.12, PAL.metalDark, M.metal, { g = true, t = 0.45, role = "OC_Metal_Painted" })
	elseif chance(0.28) then
		-- shutters: closed, or one leaf swung open against the wall
		local leafW = w / 2 + 0.15
		local shutterColor = pick(SHUTTER_COLORS)
		if chance(0.55) then
			onWall(parent, "FF_ENV_OldCity_ShutterL", fr, s - w / 4 - 0.05, yc, 0.55, leafW, h + 0.3, 0.2, shutterColor, M.wood, { g = true, role = "OC_Wood_Painted" })
			onWall(parent, "FF_ENV_OldCity_ShutterR", fr, s + w / 4 + 0.05, yc, 0.55, leafW, h + 0.3, 0.2, shutterColor, M.wood, { g = true, role = "OC_Wood_Painted" })
		else
			onWall(parent, "FF_ENV_OldCity_ShutterL", fr, s - w / 2 - leafW / 2 - 0.35, yc, 0.25, leafW, h + 0.3, 0.2, shutterColor, M.wood, { g = true, role = "OC_Wood_Painted" })
			onWall(parent, "FF_ENV_OldCity_ShutterR", fr, s + w / 4 + 0.05, yc, 0.55, leafW, h + 0.3, 0.2, shutterColor, M.wood, { g = true, role = "OC_Wood_Painted" })
		end
	end
	if chance(0.3) then
		-- rain stain streaking down from the sill
		local len = R(3, 6.5)
		onWall(parent, "FF_ENV_OldCity_Stain", fr, s + R(-0.6, 0.6), yc - h / 2 - 0.9 - len / 2, 0.05, R(0.6, 1.5), len, 0.05, PAL.soot, M.concrete, { g = true, ns = true, t = R(0.62, 0.8) })
	end
	if (not ground) and chance(0.06) then
		onWall(parent, "FF_ENV_OldCity_ACUnit", fr, s, yc - h / 2 - 1.5, 0.9, 2.4, 1.6, 1.4, PAL.concrete, M.smooth, { g = true, role = "OC_Plastic_Aged" })
	end
end

local function doorUnit(parent, fr, s, w, st)
	local h = 7.8
	onWall(parent, "FF_ENV_OldCity_DoorFrame", fr, s, h / 2 + 0.1, 0.2, w + 1.3, h + 0.6, 0.4, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
	onWall(parent, "FF_ENV_OldCity_DoorLeaf", fr, s, h / 2 + 0.1, 0.34, w, h, 0.18, PAL.woodDark, M.wood, { g = true, role = "OC_Wood_Aged" })
	onWall(parent, "FF_ENV_OldCity_DoorStep", fr, s, 0.2, 0.9, w + 1.6, 0.4, 1.3, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
end

local function shopUnit(parent, fr, s, w, st, withAwning)
	local h = 7.4
	onWall(parent, "FF_ENV_OldCity_ShopFrame", fr, s, h / 2 + 0.1, 0.2, w + 1.2, h + 0.5, 0.4, st.frame, M.wood, { g = true, role = "OC_Wood_Painted" })
	onWall(parent, "FF_ENV_OldCity_ShopShutter", fr, s, h / 2 + 0.1, 0.4, w, h, 0.2, PAL.metal, M.metal, { g = true, role = "OC_Metal_Rolled_Shutter" })
	for i = 1, 6 do
		onWall(parent, "FF_ENV_OldCity_ShutterSlat", fr, s, i * h / 7 + 0.1, 0.52, w, 0.12, 0.08, PAL.metalDark, M.metal, { g = true, ns = true })
	end
	onWall(parent, "FF_ENV_OldCity_ShopStep", fr, s, 0.2, 0.9, w + 1.2, 0.4, 1.3, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
	local signPos = facePoint(fr, s, h + 1.8, 0.35)
	sign(parent, "FF_ENV_OldCity_ShopSign", Vector3.new(w + 1.0, 1.7, 0.3), CFrame.new(W(signPos.X, signPos.Y, signPos.Z)) * CFrame.Angles(0, math.rad(fr.yaw), 0), vary(pick(WALL_COLORS), 0.3), pick(SHOP_SIGNS), PAL.paper, 0, M.wood)
	if withAwning then
		-- solid awning: a deliberate street-to-balcony stepping stone
		onWall(parent, "FF_ENV_OldCity_Awning", fr, s, h + 0.4, 1.6, w + 1.6, 0.3, 3.2, pick({ PAL.tarp, PAL.plasterRose, PAL.shutterGreen }), M.fabric, { role = "OC_Fabric_Awning" })
	end
end

local function balcony(parent, fr, s, yFloor, width, st, hasRealDoor)
	if not hasRealDoor then
		onWall(parent, "FF_ENV_OldCity_BalconyDoor", fr, s, yFloor + 3.9, 0.12, 3.4, 7.4, 0.24, PAL.soot, M.concrete, { g = true })
	end
	onWall(parent, "FF_ENV_OldCity_Balcony", fr, s, yFloor + 0.25, 1.9, width, 0.5, 3.8, st.trim, M.concrete, { role = "OC_Concrete_Balcony" })
	onWall(parent, "FF_ENV_OldCity_BalconyRail", fr, s, yFloor + 2.1, 3.65, width, 0.22, 0.22, PAL.metalDark, M.metal, { g = true, role = "OC_Metal_Painted" })
	for i = 0, 4 do
		onWall(parent, "FF_ENV_OldCity_BalconyPost", fr, s - width / 2 + 0.2 + i * (width - 0.4) / 4, yFloor + 1.3, 3.65, 0.2, 1.6, 0.2, PAL.metalDark, M.metal, { g = true })
	end
end

-- Drainpipes, cornice, floor lines, plinth, paint patches, pipe runs, cables, notices and marks for one face
local function facade(parent, b, key)
	local fr = faceFrame(b, key)
	local st = b.style
	local nb = math.max(1, math.floor(fr.length / b.bay + 0.5))
	local bw = fr.length / nb
	local fh = b.fh
	local blocked = {}
	for _, d in ipairs(b.doors or {}) do
		if d.face == key then
			table.insert(blocked, { d.s - d.w / 2 - 0.8, d.s + d.w / 2 + 0.8 })
		end
	end
	local function isBlocked(s)
		for _, r in ipairs(blocked) do
			if s > r[1] - 1.9 and s < r[2] + 1.9 then
				return true
			end
		end
		return false
	end

	onWall(parent, "FF_ENV_OldCity_Plinth", fr, fr.length / 2, 1.2, 0.08, fr.length, 2.4, 0.16, st.plinth, M.concrete, { g = true, role = "OC_Concrete_Damp_Base" })
	onWall(parent, "FF_ENV_OldCity_Cornice", fr, fr.length / 2, b.R - 0.5, 0.45, fr.length + 0.8, 1.0, 0.9, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
	for f = 2, b.floors do
		onWall(parent, "FF_ENV_OldCity_FloorLine", fr, fr.length / 2, (f - 1) * fh, 0.15, fr.length, 0.35, 0.3, st.trim, M.stone, { g = true, ns = true })
	end

	for f = 1, b.floors do
		local yBase = (f - 1) * fh
		for i = 1, nb do
			local s = (i - 0.5) * bw
			if f == 1 then
				if not isBlocked(s) and chance(0.85) then
					windowUnit(parent, fr, s, yBase + 5.2, st, true)
				end
			elseif chance(0.93) then
				windowUnit(parent, fr, s, yBase + 3.4 + 2.5, st, false)
			end
		end
	end
	for _, d in ipairs(b.doors or {}) do
		if d.face == key then
			if d.kind == "shop" then
				shopUnit(parent, fr, d.s, d.w, st, d.awning)
			elseif d.kind == "arch" then
				onWall(parent, "FF_ENV_OldCity_ArchPostL", fr, d.s - d.w / 2 - 0.5, 4.5, 0.3, 1.0, 9, 0.6, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
				onWall(parent, "FF_ENV_OldCity_ArchPostR", fr, d.s + d.w / 2 + 0.5, 4.5, 0.3, 1.0, 9, 0.6, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
				onWall(parent, "FF_ENV_OldCity_ArchHead", fr, d.s, 9.4, 0.3, d.w + 2.4, 1.0, 0.6, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
			else
				doorUnit(parent, fr, d.s, d.w, st)
			end
		end
	end
	for _, bl in ipairs(b.balconies or {}) do
		if bl.face == key then
			balcony(parent, fr, bl.s, (bl.floor - 1) * fh, bl.w or 7, st)
		end
	end

	for i = 1, 4 do
		onWall(parent, "FF_ENV_OldCity_PaintPatch", fr, R(3, fr.length - 3), R(5, b.R - 4), 0.07, R(4, 9), R(3, 7), 0.06, vary(st.wall, 0.14), st.wallMat, { g = true, ns = true, t = R(0.2, 0.4) })
	end
	for _, s in ipairs({ 0.8, fr.length - 0.8 }) do
		local p = facePoint(fr, s, 0, 0.35)
		vcyl(parent, "FF_ENV_OldCity_Downpipe", 0.5, b.R - 1, p.X, (b.R - 1) / 2 + 0.5, p.Z, PAL.pipe, M.metal, { g = true, role = "OC_Metal_Pipe" })
	end
	if chance(0.55) then
		local axis = "x"
		if key == "W" or key == "E" then
			axis = "z"
		end
		local p = facePoint(fr, fr.length * 0.5, R(4.4, 6.2), 0.55)
		hcyl(parent, "FF_ENV_OldCity_PipeRun", 0.7, fr.length * R(0.45, 0.8), p.X, p.Y, p.Z, axis, PAL.pipe, M.metal, { g = true, role = "OC_Metal_Pipe" })
	end
	if chance(0.5) then
		local np = facePoint(fr, R(5, fr.length - 5), 4.6, 0.08)
		sign(parent, "FF_ENV_OldCity_Notice", Vector3.new(2.6, 3.4, 0.06), CFrame.new(W(np.X, np.Y, np.Z)) * CFrame.Angles(0, math.rad(fr.yaw), 0), PAL.paper, pick(NOTICES), PAL.soot, 0, M.smooth)
	end
	if chance(b.markChance or 0.3) then
		local mp = facePoint(fr, R(5, fr.length - 5), R(3.2, 5.5), 0.1)
		resistanceMark(parent, CFrame.new(W(mp.X, mp.Y, mp.Z)) * CFrame.Angles(0, math.rad(fr.yaw), 0), R(0.7, 1.1))
	end
end

-- ===== Roof kit =========================================================================
local function parapetSegment(parent, b, key, s0, s1, height)
	local R0, R1 = b.R, b.R + height
	if key == "S" then
		BOX(parent, "FF_ENV_OldCity_Parapet", b.x0 + s0, b.x0 + s1, R0, R1, b.z0, b.z0 + 0.8, b.style.wall, b.style.wallMat, { role = "OC_Parapet" })
	elseif key == "N" then
		BOX(parent, "FF_ENV_OldCity_Parapet", b.x0 + s0, b.x0 + s1, R0, R1, b.z1 - 0.8, b.z1, b.style.wall, b.style.wallMat, { role = "OC_Parapet" })
	elseif key == "W" then
		BOX(parent, "FF_ENV_OldCity_Parapet", b.x0, b.x0 + 0.8, R0, R1, b.z0 + s0, b.z0 + s1, b.style.wall, b.style.wallMat, { role = "OC_Parapet" })
	else
		BOX(parent, "FF_ENV_OldCity_Parapet", b.x1 - 0.8, b.x1, R0, R1, b.z0 + s0, b.z0 + s1, b.style.wall, b.style.wallMat, { role = "OC_Parapet" })
	end
end

local function roofProp(parent, kind, x, z, y)
	if kind == "hvac" then
		BOX(parent, "FF_ENV_OldCity_RoofHVAC", x - 2.6, x + 2.6, y, y + 3, z - 2, z + 2, PAL.concrete, M.metal, { role = "OC_Metal_Painted" })
		vcyl(parent, "FF_ENV_OldCity_HVACFan", 3, 0.3, x, y + 3.15, z, PAL.metalDark, M.metal, { g = true })
		hcyl(parent, "FF_ENV_OldCity_HVACDuct", 1.2, 5, x + 4.5, y + 1, z, "x", PAL.metal, M.metal, { g = true })
	elseif kind == "vent" then
		vcyl(parent, "FF_ENV_OldCity_VentStack", 1.4, 5.5, x, y + 2.75, z, PAL.metal, M.metal, { g = true })
		vcyl(parent, "FF_ENV_OldCity_VentCap", 2.4, 0.3, x, y + 5.6, z, PAL.metalDark, M.metal, { g = true })
	elseif kind == "tank" then
		for _, off in ipairs({ { -3, -3 }, { 3, -3 }, { -3, 3 }, { 3, 3 } }) do
			BOX(parent, "FF_ENV_OldCity_TankLeg", x + off[1] - 0.25, x + off[1] + 0.25, y, y + 5, z + off[2] - 0.25, z + off[2] + 0.25, PAL.woodDark, M.wood, { g = true })
		end
		vcyl(parent, "FF_ENV_OldCity_WaterTank", 8, 9, x, y + 9.5, z, PAL.rust, M.rust, { role = "OC_Metal_Rusted" })
		for k = 0, 2 do
			vcyl(parent, "FF_ENV_OldCity_TankHoop", 8.25, 0.35, x, y + 6.5 + k * 3, z, PAL.metalDark, M.metal, { g = true })
		end
		vcyl(parent, "FF_ENV_OldCity_TankCap", 5, 0.8, x, y + 14.4, z, PAL.metalDark, M.metal, { g = true })
	elseif kind == "antenna" then
		BOX(parent, "FF_ENV_OldCity_AntennaMast", x - 0.2, x + 0.2, y, y + 10, z - 0.2, z + 0.2, PAL.metalDark, M.metal, { g = true })
		for k = 1, 3 do
			BOX(parent, "FF_ENV_OldCity_AntennaBar", x - 1.6 + k * 0.2, x + 1.6 - k * 0.2, y + 4 + k * 1.8, y + 4.2 + k * 1.8, z - 0.1, z + 0.1, PAL.metalDark, M.metal, { g = true })
		end
	elseif kind == "stack" then
		BOX(parent, "FF_ENV_OldCity_BrickChimney", x - 1.4, x + 1.4, y, y + 6.5, z - 1.4, z + 1.4, PAL.brick, M.brick, { role = "OC_Brick_Weathered" })
		BOX(parent, "FF_ENV_OldCity_ChimneyCap", x - 1.8, x + 1.8, y + 6.5, y + 7, z - 1.8, z + 1.8, PAL.concreteDark, M.concrete, { g = true })
	elseif kind == "skylight" then
		BOX(parent, "FF_ENV_OldCity_Skylight", x - 3, x + 3, y, y + 1.2, z - 2, z + 2, PAL.glass, M.glass, { t = 0.3, role = "OC_Glass_Dirty" })
	elseif kind == "crates" then
		BOX(parent, "FF_ENV_OldCity_RoofCrate", x - 1.5, x + 1.5, y, y + 3, z - 1.5, z + 1.5, PAL.wood, M.wood, { role = "OC_Wood_Aged" })
		BOX(parent, "FF_ENV_OldCity_RoofCrate", x + 1.5, x + 4.5, y, y + 2.2, z - 1.2, z + 1.8, PAL.woodDark, M.wood, { role = "OC_Wood_Aged" })
	elseif kind == "washing" then
		for _, dx in ipairs({ -4, 4 }) do
			BOX(parent, "FF_ENV_OldCity_LinePost", x + dx - 0.15, x + dx + 0.15, y, y + 6.5, z - 0.15, z + 0.15, PAL.woodDark, M.wood, { g = true })
		end
		line(parent, "FF_ENV_OldCity_WashingLine", Vector3.new(x - 4, y + 6.2, z), Vector3.new(x + 4, y + 6.0, z), 0.08, PAL.paper, M.fabric)
		for k = 1, 3 do
			BOX(parent, "FF_ENV_OldCity_Laundry", x - 3.4 + k * 2 - 0.7, x - 3.4 + k * 2 + 0.7, y + 3.4, y + 5.9, z - 0.05, z + 0.05, pick({ PAL.paper, PAL.tarp, PAL.plasterRose, PAL.shutterGreen }), M.fabric, { g = true, ns = true })
		end
	end
end

-- ===== Solid building ===================================================================
-- Creates one lot: mass, roof deck, facades, parapets and roof props. Interiors are solid; only the
-- hand-built apartments (OC-01-N2) are enterable. AccessCategory records this for streaming later.
local function building(b)
	b.fh = b.R / b.floors
	b.bay = b.bay or 9
	local model = newModel(root, "FF_ENV_OldCity_Building_" .. b.id, {
		AccessCategory = b.access or "PartiallyAccessible",
		BlockId = "OC-01",
		LotId = b.id,
		RoofHeight = b.R,
	})
	if b.mass then
		b.mass(model)
	else
		BOX(model, "FF_ENV_OldCity_Mass", b.x0, b.x1, 0, b.R - 0.15, b.z0, b.z1, b.style.wall, b.style.wallMat, { role = b.style.role or "OC_Plaster_Weathered" })
	end
	BOX(model, "FF_ENV_OldCity_RoofDeck", b.x0, b.x1, b.R - 0.15, b.R, b.z0, b.z1, PAL.roofTar, M.asphalt, { role = "OC_Roof_Tar" })
	for _, key in ipairs(b.faces or {}) do
		facade(model, b, key)
	end
	for _, p in ipairs(b.parapets or {}) do
		local key = p[1]
		local len = (key == "S" or key == "N") and (b.x1 - b.x0) or (b.z1 - b.z0)
		local height = p.height or 3
		if p.gap then
			parapetSegment(model, b, key, 0, p.gap[1], height)
			parapetSegment(model, b, key, p.gap[2], len, height)
		else
			parapetSegment(model, b, key, 0, len, height)
		end
	end
	for _, prop in ipairs(b.roofProps or {}) do
		roofProp(model, prop[1], prop[2], prop[3], b.R)
	end
	return model
end

-- ===== Enterable apartments: OC-01-N2 ========================================================
-- A real hollow building: openings in the walls, three floors, stairs, a stair head onto the roof.
-- Interior route: street door -> stairs -> roof. It is "abandoned": partial partitions, debris, markings.
local function stairFlight(parent, name, xA, xB, zStart, yStart, steps, rise, run, color, material)
	for i = 1, steps do
		BOX(parent, name, xA, xB, yStart, yStart + i * rise, zStart + (i - 1) * run, zStart + i * run, color, material, { role = "OC_Concrete_Stair" })
	end
end

local function plankRamp(parent, name, a, b, width)
	local wa, wb = W(a.X, a.Y, a.Z), W(b.X, b.Y, b.Z)
	local direction = wb - wa
	local mid = (wa + wb) / 2
	local look = CFrame.lookAt(mid, mid + direction)
	local center = mid - look.UpVector * 0.2
	local p = P(parent, name, Vector3.new(width, 0.4, direction.Magnitude), CFrame.lookAt(center, center + direction), PAL.wood, M.wood, { role = "OC_Wood_Aged" })
	return p
end

-- Solid wall made of pieces around rectangular openings. openings = { {s0, s1, y0, y1}, ... }
local function wallWithOpenings(parent, fr, thickness, height, openings, color, material, role)
	local cuts = { 0, fr.length }
	for _, o in ipairs(openings) do
		table.insert(cuts, o[1])
		table.insert(cuts, o[2])
	end
	table.sort(cuts)
	local unique = {}
	for _, v in ipairs(cuts) do
		if #unique == 0 or v - unique[#unique] > 0.001 then
			table.insert(unique, v)
		end
	end
	local function segment(a, b, y0, y1)
		onWall(parent, "FF_ENV_OldCity_Wall", fr, (a + b) / 2, (y0 + y1) / 2, -thickness / 2, b - a, y1 - y0, thickness, color, material, { role = role })
	end
	for i = 1, #unique - 1 do
		local a, b = unique[i], unique[i + 1]
		local mid = (a + b) / 2
		local spans = {}
		for _, o in ipairs(openings) do
			if o[1] <= mid and o[2] >= mid then
				table.insert(spans, { o[3], o[4] })
			end
		end
		table.sort(spans, function(p, q)
			return p[1] < q[1]
		end)
		local y = 0
		for _, span in ipairs(spans) do
			if span[1] - y > 0.001 then
				segment(a, b, y, span[1])
			end
			y = math.max(y, span[2])
		end
		if height - y > 0.001 then
			segment(a, b, y, height)
		end
	end
end

local function openingTrim(parent, fr, o, st)
	local w, h = o[2] - o[1], o[4] - o[3]
	local s, y = (o[1] + o[2]) / 2, (o[3] + o[4]) / 2
	onWall(parent, "FF_ENV_OldCity_OpeningHead", fr, s, o[4] + 0.35, 0.3, w + 1.4, 0.7, 0.6, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
	onWall(parent, "FF_ENV_OldCity_OpeningSill", fr, s, o[3] - 0.2, 0.4, w + 1.2, 0.4, 0.8, st.trim, M.stone, { g = true, role = "OC_Stone_Weathered" })
	onWall(parent, "FF_ENV_OldCity_OpeningJambL", fr, o[1] - 0.2, y, 0.2, 0.4, h, 0.4, st.trim, M.stone, { g = true })
	onWall(parent, "FF_ENV_OldCity_OpeningJambR", fr, o[2] + 0.2, y, 0.2, 0.4, h, 0.4, st.trim, M.stone, { g = true })
end

local function apartments()
	local b = {
		id = "N2", x0 = -90, x1 = -34, z0 = 9, z1 = 53, R = PLINTH + 3 * FLOOR_H, floors = 3, fh = FLOOR_H,
		style = { wall = PAL.plasterOchre, wallMat = M.plaster, trim = PAL.stone, frame = PAL.frame, plinth = PAL.plinth },
	}
	local model = newModel(root, "FF_ENV_OldCity_Building_N2", { AccessCategory = "FullyExplorable", BlockId = "OC-01", LotId = "N2", RoofHeight = b.R })
	local t = 1.2
	local ix0, ix1, iz0, iz1 = b.x0 + t, b.x1 - t, b.z0 + t, b.z1 - t
	local f2, f3, roofY = PLINTH + FLOOR_H, PLINTH + 2 * FLOOR_H, b.R
	local wallH = roofY
	local winH = 6.0

	-- Ground floor slab
	BOX(model, "FF_ENV_OldCity_GroundFloor", b.x0, b.x1, 0, PLINTH, b.z0, b.z1, PAL.concreteDark, M.concrete, { role = "OC_Concrete_Floor" })

	-- Exterior walls with real openings
	local frS, frN, frW, frE = faceFrame(b, "S"), faceFrame(b, "N"), faceFrame(b, "W"), faceFrame(b, "E")
	local function rowWindows(centers, floorTop, width)
		local list = {}
		for _, c in ipairs(centers) do
			table.insert(list, { c - width / 2, c + width / 2, floorTop + 3.0, floorTop + 3.0 + winH })
		end
		return list
	end
	local openS = { { 11, 17, PLINTH, PLINTH + 8 } } -- street door
	for _, o in ipairs(rowWindows({ 6, 19, 46 }, f2, 4)) do table.insert(openS, o) end
	table.insert(openS, { 32 - 2.3, 32 + 2.3, f2, f2 + 7.8 }) -- balcony door
	for _, o in ipairs(rowWindows({ 6, 19, 32, 46 }, f3, 4)) do table.insert(openS, o) end
	local openN = { { 37, 43, PLINTH, PLINTH + 8 } } -- rear door to the yard
	for _, o in ipairs(rowWindows({ 8, 24, 40 }, f2, 4)) do table.insert(openN, o) end
	for _, o in ipairs(rowWindows({ 8, 24, 40 }, f3, 4)) do table.insert(openN, o) end
	local openW, openE = {}, {}
	for _, o in ipairs(rowWindows({ 14, 30 }, f2, 3.4)) do table.insert(openW, o) table.insert(openE, o) end
	for _, o in ipairs(rowWindows({ 14, 30 }, f3, 3.4)) do table.insert(openW, o) table.insert(openE, o) end

	local wallColor, wallMat = b.style.wall, b.style.wallMat
	wallWithOpenings(model, frS, t, wallH, openS, wallColor, wallMat, "OC_Plaster_Weathered")
	wallWithOpenings(model, frN, t, wallH, openN, wallColor, wallMat, "OC_Plaster_Weathered")
	wallWithOpenings(model, frW, t, wallH, openW, wallColor, wallMat, "OC_Plaster_Weathered")
	wallWithOpenings(model, frE, t, wallH, openE, wallColor, wallMat, "OC_Plaster_Weathered")
	for _, o in ipairs(openS) do openingTrim(model, frS, o, b.style) end
	for _, o in ipairs(openN) do openingTrim(model, frN, o, b.style) end
	for _, o in ipairs(openW) do openingTrim(model, frW, o, b.style) end
	for _, o in ipairs(openE) do openingTrim(model, frE, o, b.style) end

	-- Facade wear and street dressing on the lane face and the alley face (windows are real, so no overlays)
	onWall(model, "FF_ENV_OldCity_Plinth", frS, 28, 1.2, 0.08, 56, 2.4, 0.16, PAL.plinth, M.concrete, { g = true })
	onWall(model, "FF_ENV_OldCity_Cornice", frS, 28, roofY - 0.5, 0.45, 56.8, 1.0, 0.9, b.style.trim, M.stone, { g = true })
	for _, s in ipairs({ 28, 44 }) do
		-- boarded ground-floor windows
		onWall(model, "FF_ENV_OldCity_BoardFrame", frS, s, 5.2, 0.15, 4.4, 4.4, 0.3, b.style.frame, M.wood, { g = true })
		for k = 0, 3 do
			onWall(model, "FF_ENV_OldCity_Board", frS, s, 3.6 + k * 1.1, 0.4, 4.2, 0.8, 0.14, pick({ PAL.wood, PAL.woodDark }), M.wood, { g = true, role = "OC_Wood_Aged" })
		end
	end
	balcony(model, frS, 32, f2 - 0.5, 7.5, b.style, true)
	resistanceMark(model, CFrame.new(W(11 + b.x0 + 3.5, 6.2, b.z0 - 0.08)) * CFrame.Angles(0, math.rad(180), 0), 1.2)
	sign(model, "FF_ENV_OldCity_Notice", Vector3.new(2.6, 3.4, 0.06), CFrame.new(W(b.x0 + 21, 4.6, b.z0 - 0.1)) * CFrame.Angles(0, math.rad(180), 0), PAL.paper, NOTICES[1], PAL.soot, 0, M.smooth)

	-- Floors with the stair void cut out
	local holeX0, holeX1, holeZ0, holeZ1 = -40.8, -35.6, 17.4, 34.5
	local function floorSlab(topY, name, isRoof)
		local y0, y1 = topY - 0.8, topY
		local function piece(x0, x1, z0, z1)
			BOX(model, name, x0, x1, y0, y1, z0, z1, PAL.concreteDark, M.concrete, { role = "OC_Concrete_Floor" })
			if isRoof then
				BOX(model, "FF_ENV_OldCity_RoofDeck", x0, x1, y1, y1 + 0.001, z0, z1, PAL.roofTar, M.asphalt, { g = true, role = "OC_Roof_Tar" })
			end
		end
		piece(b.x0, b.x1, b.z0, holeZ0)
		piece(b.x0, b.x1, holeZ1, b.z1)
		piece(b.x0, holeX0, holeZ0, holeZ1)
		piece(holeX1, b.x1, holeZ0, holeZ1)
	end
	floorSlab(f2, "FF_ENV_OldCity_Floor2")
	floorSlab(f3, "FF_ENV_OldCity_Floor3")
	floorSlab(roofY, "FF_ENV_OldCity_RoofSlab", true)

	-- Stairs: three straight flights stacked in plan (ground -> 2 -> 3 -> roof)
	local steps, rise, run, zStart = 15, 0.7, 1.5, 12
	stairFlight(model, "FF_ENV_OldCity_Stair1", -40.6, -35.8, zStart, PLINTH, steps, rise, run, PAL.concrete, M.concrete)
	stairFlight(model, "FF_ENV_OldCity_Stair2", -40.6, -35.8, zStart, f2, steps, rise, run, PAL.concrete, M.concrete)
	stairFlight(model, "FF_ENV_OldCity_Stair3", -40.6, -35.8, zStart, f3, steps, rise, run, PAL.concrete, M.concrete)
	for _, base in ipairs({ PLINTH, f2, f3 }) do
		line(model, "FF_ENV_OldCity_StairRail", Vector3.new(-41.0, base + 3.4, zStart), Vector3.new(-41.0, base + 3.4 + steps * rise, zStart + steps * run), 0.2, PAL.metalDark, M.metal)
	end

	-- Stair head on the roof
	local rh = 7.4
	BOX(model, "FF_ENV_OldCity_StairHeadW", -41.6, -40.8, roofY, roofY + rh, holeZ0 - 0.8, holeZ1, b.style.wall, b.style.wallMat, { role = "OC_Plaster_Weathered" })
	BOX(model, "FF_ENV_OldCity_StairHeadE", -35.6, -34.8, roofY, roofY + rh, holeZ0 - 0.8, holeZ1, b.style.wall, b.style.wallMat, { role = "OC_Plaster_Weathered" })
	BOX(model, "FF_ENV_OldCity_StairHeadS", -41.6, -34.8, roofY, roofY + rh, holeZ0 - 0.8, holeZ0, b.style.wall, b.style.wallMat, { role = "OC_Plaster_Weathered" })
	BOX(model, "FF_ENV_OldCity_StairHeadCap", -41.8, -34.6, roofY + rh, roofY + rh + 0.8, holeZ0 - 1, holeZ1 - 1.0, PAL.concreteDark, M.concrete, { role = "OC_Concrete_Floor" })

	-- Partial partitions (the building has partly collapsed inside): walkable routes stay open
	local function partition(x, za, zb, floorTop)
		BOX(model, "FF_ENV_OldCity_Partition", x - 0.6, x + 0.6, floorTop, floorTop + FLOOR_H - 0.8, za, zb, PAL.plasterSand, M.plaster, { role = "OC_Plaster_Weathered" })
	end
	for _, ft in ipairs({ f2, f3 }) do
		partition(-72, iz0, 32, ft)
		partition(-58, 30, iz1, ft)
	end
	partition(-66, iz0, 22, PLINTH)
	for _, c in ipairs({ { -78, 30 }, { -62, 36 }, { -50, 30 } }) do
		BOX(model, "FF_ENV_OldCity_Column", c[1] - 0.7, c[1] + 0.7, PLINTH, f2 - 0.8, c[2] - 0.7, c[2] + 0.7, PAL.concrete, M.concrete, { role = "OC_Concrete_Weathered" })
	end

	-- Abandoned belongings (kept low and sparse so every route stays clear)
	local function bed(x, z, floorTop)
		BOX(model, "FF_ENV_OldCity_BedFrame", x - 2, x + 2, floorTop + 0.6, floorTop + 1.6, z - 3.4, z + 3.4, PAL.woodDark, M.wood, { g = true })
		BOX(model, "FF_ENV_OldCity_Mattress", x - 1.8, x + 1.8, floorTop + 1.6, floorTop + 2.1, z - 3.2, z + 3.2, PAL.paper, M.fabric, { g = true })
	end
	bed(-84, 16, f2)
	bed(-80, 44, f3)
	for _, c in ipairs({ { -52, 14, f2 }, { -66, 46, f2 }, { -46, 44, f3 }, { -82, 20, PLINTH }, { -56, 16, PLINTH } }) do
		BOX(model, "FF_ENV_OldCity_Crate", c[1] - 1.5, c[1] + 1.5, c[3], c[3] + 3, c[2] - 1.5, c[2] + 1.5, PAL.wood, M.wood, { role = "OC_Wood_Aged" })
	end
	BOX(model, "FF_ENV_OldCity_Table", -64.5, -60.5, f2, f2 + 2.8, 40, 43, PAL.woodDark, M.wood, { g = true })
	BOX(model, "FF_ENV_OldCity_ShopCounter", -88.6, -80, PLINTH, PLINTH + 3.4, 26, 29, PAL.woodDark, M.wood, { role = "OC_Wood_Aged" })

	-- Practical lights (warm, dim): the interior should read as shaded, not as a lit set
	for _, l in ipairs({ { -80, 20, PLINTH }, { -56, 40, PLINTH }, { -80, 28, f2 }, { -50, 44, f2 }, { -64, 20, f3 }, { -82, 44, f3 } }) do
		lamp(model, "FF_ENV_OldCity_InteriorLamp", l[1], l[3] + FLOOR_H - 1.4, l[2], PAL.lamp, 0.7, 20, Vector3.new(1.2, 0.3, 1.2))
	end

	-- A hand-painted note and marking on the top floor
	resistanceMark(model, CFrame.new(W(-88.5, f3 + 4.4, 30)) * CFrame.Angles(0, math.rad(90), 0), 1.3)
	sign(model, "FF_ENV_OldCity_HandNote", Vector3.new(3.2, 2.2, 0.06), CFrame.new(W(-88.5, f3 + 3.2, 24)) * CFrame.Angles(0, math.rad(90), 0), PAL.paper, "THEY CHECK THE STAIRS AT NIGHT.\nUSE THE ROOF.", PAL.soot, 0, M.smooth)

	-- Roof edges and props. Gap on the east edge: the improvised plank ramp to N3 lands here.
	parapetSegment(model, b, "S", 0, 56, 3)
	parapetSegment(model, b, "N", 0, 56, 3)
	parapetSegment(model, b, "W", 0, 44, 3)
	for _, prop in ipairs({ { "hvac", -64, 20 }, { "vent", -82, 30 }, { "washing", -70, 44 }, { "antenna", -86, 14 } }) do
		roofProp(model, prop[1], prop[2], prop[3], roofY)
	end
	-- Improvised plank bridge over the 9-stud alley to N3's roof (rope rails are visual only)
	local a = Vector3.new(-34.2, roofY, 42)
	local c = Vector3.new(-24.8, 36, 42)
	plankRamp(model, "FF_ENV_OldCity_PlankRamp", a, c, 3.4)
	for _, dz in ipairs({ -1.5, 1.5 }) do
		line(model, "FF_ENV_OldCity_PlankRope", Vector3.new(a.X, a.Y + 2.6, a.Z + dz), Vector3.new(c.X, c.Y + 2.6, c.Z + dz), 0.12, PAL.paper, M.fabric)
	end
	return model
end

-- ===== Ground, streets and shared street kit ===============================================
local streets = newFolder(root, "FF_ENV_OldCity_Streets")
local props = newFolder(root, "FF_ENV_OldCity_StreetProps")

-- The slice continues the main installer's foundation (same height), so the ground is seamless.
BOX(streets, "FF_ENV_OldCity_Ground", -175, 185, -8, 0, -165, 165, C(44, 48, 54), M.concrete, { role = "OC_Concrete_Ground" })

local function cobbleStrip(name, x0, x1, z0, z1)
	BOX(streets, name, x0, x1, 0, 0.06, z0, z1, vary(PAL.cobble, 0.06), M.cobble, { role = "OC_Cobble_Worn" })
end
local function pavementStrip(name, x0, x1, z0, z1)
	BOX(streets, name, x0, x1, 0, 0.35, z0, z1, vary(PAL.pavement, 0.05), M.pavement, { role = "OC_Pavement_Stained" })
end

-- Main lane L1 (cobbled carriageway with raised pavements and asphalt repairs)
cobbleStrip("FF_ENV_OldCity_LaneCarriageway", -150, 150, -5.5, 5.5)
pavementStrip("FF_ENV_OldCity_LanePavementN", -150, 150, 5.5, 9)
pavementStrip("FF_ENV_OldCity_LanePavementS", -150, 150, -9, -5.5)
for _, r in ipairs({ { -118, -102, -4, 3 }, { -52, -38, -3, 4.5 }, { 12, 32, -4.5, 2 }, { 74, 96, -3, 4 } }) do
	BOX(streets, "FF_ENV_OldCity_AsphaltRepair", r[1], r[2], 0, 0.1, r[3], r[4], PAL.asphalt, M.asphalt, { role = "OC_Asphalt_Patch" })
end
-- Alley L2 and the four service gaps
cobbleStrip("FF_ENV_OldCity_AlleyL2", -34, -25, -70, 70)
cobbleStrip("FF_ENV_OldCity_ServiceGapNW", -96, -90, 9, 62)
cobbleStrip("FF_ENV_OldCity_ServiceGapNE", 25, 31, 9, 58)
cobbleStrip("FF_ENV_OldCity_ServiceGapSW", -100, -94, -62, -9)
cobbleStrip("FF_ENV_OldCity_ServiceGapSE", 104, 110, -66, -9)
-- Rear yards behind the north row
cobbleStrip("FF_ENV_OldCity_RearYardN2", -90, -34, 53, 72)
-- Courtyard and the arched passage into it
cobbleStrip("FF_ENV_OldCity_Courtyard", 28, 68, -66, -22)
cobbleStrip("FF_ENV_OldCity_Passage", 44, 52, -22, -9)
BOX(streets, "FF_ENV_OldCity_CourtyardPaving", 36, 60, 0.06, 0.12, -58, -30, vary(PAL.stone, 0.05), M.stone, { role = "OC_Stone_Paving" })

-- Tram rails sunk in the lane (the lane once carried a tram line)
for _, z in ipairs({ -1.0, 1.0 }) do
	BOX(streets, "FF_ENV_OldCity_TramRail", -150, 150, 0.06, 0.14, z - 0.1, z + 0.1, PAL.metal, M.metal, { g = true, role = "OC_Metal_Rail" })
end
for x = -146, 146, 4 do
	BOX(streets, "FF_ENV_OldCity_TramSleeper", x - 0.3, x + 0.3, 0.05, 0.09, -1.5, 1.5, PAL.woodDark, M.wood, { g = true, ns = true })
end
-- Manholes and drains
for _, x in ipairs({ -128, -66, 6, 62, 120 }) do
	vcyl(streets, "FF_ENV_OldCity_Manhole", 2.4, 0.1, x, 0.11, R(-3, 3), PAL.metalDark, M.metal, { g = true, ns = true, role = "OC_Metal_Cover" })
end
for x = -140, 140, 20 do
	BOX(streets, "FF_ENV_OldCity_KerbDrain", x - 0.9, x + 0.9, 0.06, 0.12, -5.9, -5.5, PAL.soot, M.metal, { g = true, ns = true })
end

-- Perimeter fence and slab edge guard so nobody walks off the generated ground
for _, w in ipairs({
	{ -175, -173, -165, 165 }, { 183, 185, -165, 165 }, { -175, 185, -165, -163 }, { -175, 185, 163, 165 },
}) do
	BOX(streets, "FF_ENV_OldCity_PerimeterFence", w[1], w[2], 0, 10, w[3], w[4], PAL.metalDark, M.rust, { role = "OC_Metal_Corrugated" })
end

-- ===== Street furniture ====================================================================
local function streetLamp(x, z, facing)
	-- facing = +1 or -1: which way the arm reaches (toward the lane centre)
	vcyl(props, "FF_ENV_OldCity_LampPole", 0.5, 10, x, 5.2, z, PAL.metalDark, M.metal, { role = "OC_Metal_Painted" })
	BOX(props, "FF_ENV_OldCity_LampArm", x - 0.15, x + 0.15, 9.9, 10.1, z, z + facing * 2.6, PAL.metalDark, M.metal, { g = true })
	lamp(props, "FF_ENV_OldCity_StreetLamp", x, 9.55, z + facing * 2.5, PAL.lamp, 1.5, 28, Vector3.new(1.2, 0.5, 1.2))
	BOX(props, "FF_ENV_OldCity_LampBase", x - 0.5, x + 0.5, 0.35, 1.4, z - 0.5, z + 0.5, PAL.metalDark, M.metal, { g = true })
end
for i, x in ipairs({ -138, -112, -84, -56, -10, 14, 40, 66, 92, 118, 142 }) do
	if i % 2 == 0 then
		streetLamp(x, 7.8, -1)
	else
		streetLamp(x, -7.8, 1)
	end
end
-- Overhead tram wire: poles, arms and a continuous wire
for _, x in ipairs({ -130, -70, 0, 60, 120 }) do
	vcyl(props, "FF_ENV_OldCity_TramPole", 0.6, 15, x, 7.8, -8.4, PAL.metalDark, M.metal, { g = true })
	BOX(props, "FF_ENV_OldCity_TramArm", x - 0.15, x + 0.15, 14.6, 14.9, -8.4, 0.2, PAL.metalDark, M.metal, { g = true })
end
line(props, "FF_ENV_OldCity_TramWire", Vector3.new(-148, 14.4, 0), Vector3.new(148, 14.4, 0), 0.1, PAL.metalDark, M.metal)
-- Sagging service cables strung across the lane between the building rows
for _, c in ipairs({ { -108, 17, 20 }, { -60, 14, 18 }, { 48, 19, 22 }, { 96, 15, 17 } }) do
	local x, yS, yN = c[1], c[2], c[3]
	local mid = Vector3.new(x + 0.5, math.min(yS, yN) - 1.1, 0)
	line(props, "FF_ENV_OldCity_ServiceCable", Vector3.new(x, yS, -9), mid, 0.12, PAL.soot, M.rubber)
	line(props, "FF_ENV_OldCity_ServiceCable", mid, Vector3.new(x, yN, 9), 0.12, PAL.soot, M.rubber)
end

-- Market stalls on the lane pavement
local function marketStall(x, z, awningColor)
	for _, off in ipairs({ { -2.2, -1.4 }, { 2.2, -1.4 }, { -2.2, 1.4 }, { 2.2, 1.4 } }) do
		BOX(props, "FF_ENV_OldCity_StallPost", x + off[1] - 0.15, x + off[1] + 0.15, 0.35, 7.2, z + off[2] - 0.15, z + off[2] + 0.15, PAL.woodDark, M.wood, { g = true })
	end
	BOX(props, "FF_ENV_OldCity_StallAwning", x - 3, x + 3, 7.2, 7.5, z - 2.1, z + 2.1, awningColor, M.fabric, { role = "OC_Fabric_Awning" })
	BOX(props, "FF_ENV_OldCity_StallTable", x - 2.4, x + 2.4, 0.35, 3.0, z - 0.8, z + 0.8, PAL.wood, M.wood, { role = "OC_Wood_Aged" })
	for k = 1, 5 do
		BOX(props, "FF_ENV_OldCity_Produce", x - 2.2 + k * 0.78, x - 1.6 + k * 0.78, 3.0, 3.5, z - 0.5, z + 0.5, pick({ PAL.foliage, PAL.roofClay, PAL.plasterOchre, PAL.plasterRose }), M.fabric, { g = true })
	end
end
marketStall(-122, -7.2, PAL.tarp)
marketStall(-104, -7.2, PAL.plasterRose)
marketStall(70, 7.2, PAL.shutterGreen)

-- Barricade closing the lane's west end (vaultable, and the way back to the Rooftop Run side)
for _, c in ipairs({ { -153, -4 }, { -153, 0 }, { -153, 4 } }) do
	BOX(props, "FF_ENV_OldCity_BarricadeBlock", c[1] - 1.2, c[1] + 1.2, 0, 3.0, c[2] - 1.6, c[2] + 1.6, PAL.concrete, M.concrete, { role = "OC_Concrete_Weathered" })
end
BOX(props, "FF_ENV_OldCity_BarricadeFence", -156, -155.8, 0, 7, -8.5, 8.5, PAL.metal, M.metal, { t = 0.35, role = "OC_Metal_Mesh" })
sign(props, "FF_ENV_OldCity_ClosedSign", Vector3.new(6, 3, 0.2), CFrame.new(W(-152, 6.2, 0)) * CFrame.Angles(0, math.rad(-90), 0), PAL.rust, "ROAD CLOSED\nAUTHORISED ACCESS ONLY", PAL.paper, 0, M.metal)

-- Steam from a street-level vent (restrained, local: a texture of life, not a feature)
local function steamVent(x, z)
	BOX(props, "FF_ENV_OldCity_VentGrate", x - 1.2, x + 1.2, 0.06, 0.16, z - 1.2, z + 1.2, PAL.metalDark, M.metal, { g = true })
	local anchor = P(props, "FF_ENV_OldCity_SteamSource", Vector3.new(1, 1, 1), CFrame.new(W(x, 0.6, z)), PAL.metal, M.metal, { g = true, t = 1 })
	local smoke = Instance.new("Smoke")
	smoke.Size = 2.2
	smoke.Opacity = 0.12
	smoke.RiseVelocity = 3
	smoke.Color = C(200, 200, 196)
	smoke.Parent = anchor
end
steamVent(-29.5, -14)
steamVent(86, -2)

-- ===== The block: lots ====================================================================
local function style(wall, material, role)
	return { wall = wall, wallMat = material, trim = PAL.stone, frame = pick({ PAL.frame, PAL.frameGreen }), plinth = PAL.plinth, role = role }
end
local plasterRole = "OC_Plaster_Weathered"
local brickRole = "OC_Brick_Weathered"

-- North row (south faces front the lane)
building({
	id = "N1", x0 = -150, x1 = -96, z0 = 9, z1 = 62, R = 38.4, floors = 4, access = "PartiallyAccessible",
	style = style(PAL.plasterSage, M.plaster, plasterRole), faces = { "S", "W", "E" }, markChance = 0.6,
	doors = { { face = "S", s = 14, w = 5.5, kind = "door" }, { face = "S", s = 38, w = 8, kind = "shop", awning = true } },
	balconies = { { face = "S", s = 25, floor = 3 }, { face = "S", s = 48, floor = 2 } },
	parapets = { { "S" }, { "W" }, { "N" }, { "E", gap = { 20, 40 } } },
	roofProps = { { "hvac", -135, 40 }, { "vent", -120, 25 }, { "antenna", -142, 18 }, { "crates", -110, 52 } },
})
apartments() -- N2, the enterable building
building({
	id = "N3", x0 = -25, x1 = 25, z0 = 9, z1 = 58, R = 36, floors = 3, access = "PartiallyAccessible",
	style = style(PAL.plasterSand, M.plaster, plasterRole), faces = { "S", "W", "E" },
	doors = { { face = "S", s = 9, w = 7, kind = "shop", awning = true }, { face = "S", s = 27, w = 7, kind = "shop" }, { face = "S", s = 41, w = 4.5, kind = "door" } },
	balconies = { { face = "S", s = 18, floor = 2 }, { face = "S", s = 36, floor = 3 } },
	parapets = { { "S", gap = { 16, 34 } }, { "N" }, { "W", gap = { 34, 50 } } },
	roofProps = { { "tank", 8, 40 }, { "skylight", -10, 30 }, { "washing", -12, 48 } },
})
building({
	id = "N4", x0 = 31, x1 = 76, z0 = 9, z1 = 56, R = 41, floors = 4, access = "PartiallyAccessible",
	style = style(PAL.plasterOchre, M.plaster, plasterRole), faces = { "S", "W", "E" },
	doors = { { face = "S", s = 11, w = 7, kind = "shop", awning = true }, { face = "S", s = 30, w = 5, kind = "door" } },
	balconies = { { face = "S", s = 20, floor = 2 }, { face = "S", s = 38, floor = 3 } },
	parapets = { { "S" }, { "N" }, { "E", gap = { 14, 32 } } },
	roofProps = { { "hvac", 48, 30 }, { "antenna", 70, 16 }, { "crates", 58, 44 }, { "vent", 40, 22 } },
})
-- N5: the boiler house (landmark), brick, with the chimney
building({
	id = "N5", x0 = 82, x1 = 132, z0 = 9, z1 = 60, R = 24, floors = 2, access = "RestrictedLandmark", bay = 11,
	style = style(PAL.brick, M.brick, brickRole), faces = { "S", "W", "E" }, markChance = 0.15,
	doors = { { face = "S", s = 25, w = 10, kind = "door" }, { face = "S", s = 8, w = 4.5, kind = "door" } },
	parapets = { { "S", height = 2 }, { "E" } },
	roofProps = { { "skylight", 100, 40 }, { "skylight", 112, 22 }, { "vent", 90, 30 }, { "vent", 126, 18 }, { "stack", 92, 52 } },
})
vcyl(props, "FF_ENV_OldCity_ChimneyShaft", 7, 62, 118, 55, 50, PAL.brick, M.brick, { role = "OC_Brick_Weathered" })
for _, hy in ipairs({ 30, 44, 58, 72 }) do
	vcyl(props, "FF_ENV_OldCity_ChimneyBand", 7.6, 0.8, 118, hy, 50, PAL.brickDark, M.brick, { g = true })
end
vcyl(props, "FF_ENV_OldCity_ChimneyCap", 8.4, 1.4, 118, 86.4, 50, PAL.soot, M.concrete, { g = true })
lamp(props, "FF_ENV_OldCity_ChimneyBeacon", 118, 88.4, 50, C(255, 70, 50), 1.2, 30, Vector3.new(1, 1, 1))

-- South row (north faces front the lane)
building({
	id = "S1", x0 = -150, x1 = -100, z0 = -62, z1 = -9, R = 27, floors = 3, access = "PartiallyAccessible",
	style = style(PAL.plasterSlate, M.plaster, plasterRole), faces = { "N", "W", "E" }, markChance = 0.5,
	doors = { { face = "N", s = 12, w = 5, kind = "door" }, { face = "N", s = 34, w = 7, kind = "shop" } },
	balconies = { { face = "N", s = 23, floor = 2 } },
	parapets = { { "N" }, { "W" }, { "S" } },
	roofProps = { { "washing", -125, -40 }, { "hvac", -112, -50 }, { "vent", -140, -30 } },
})
building({
	id = "S2", x0 = -94, x1 = -34, z0 = -56, z1 = -9, R = 36, floors = 4, access = "PartiallyAccessible",
	style = style(PAL.plasterRose, M.plaster, plasterRole), faces = { "N", "W", "E" },
	doors = { { face = "N", s = 8, w = 7, kind = "shop", awning = true }, { face = "N", s = 24, w = 7, kind = "shop" }, { face = "N", s = 40, w = 7, kind = "shop", awning = true }, { face = "N", s = 54, w = 4.5, kind = "door" } },
	balconies = { { face = "N", s = 16, floor = 2 }, { face = "N", s = 32, floor = 3 }, { face = "N", s = 47, floor = 2 } },
	parapets = { { "N", gap = { 12, 30 } }, { "S" }, { "E", gap = { 20, 40 } } },
	roofProps = { { "tank", -80, -40 }, { "hvac", -52, -24 }, { "antenna", -88, -16 } },
})
building({
	id = "S3", x0 = -25, x1 = 28, z0 = -64, z1 = -9, R = 36, floors = 4, access = "PartiallyAccessible",
	style = style(PAL.brick, M.brick, brickRole), faces = { "N", "W", "E" },
	doors = { { face = "N", s = 12, w = 5, kind = "door" }, { face = "N", s = 34, w = 8, kind = "shop", awning = true } },
	balconies = { { face = "N", s = 22, floor = 3 } },
	parapets = { { "N", gap = { 15, 35 } }, { "S" }, { "W", gap = { 20, 45 } } },
	roofProps = { { "hvac", 10, -40 }, { "washing", -8, -30 }, { "skylight", 14, -52 } },
})
-- S4: the building over the arched passage into the courtyard
building({
	id = "S4", x0 = 28, x1 = 68, z0 = -22, z1 = -9, R = 21, floors = 2, access = "PartiallyAccessible",
	style = style(PAL.plasterWarm, M.plaster, plasterRole), faces = { "N", "S" },
	doors = { { face = "N", s = 20, w = 8, kind = "arch" }, { face = "S", s = 20, w = 8, kind = "arch" } },
	parapets = { { "N" }, { "S" } },
	roofProps = { { "vent", 36, -16 }, { "crates", 58, -15 } },
	mass = function(model)
		local s4 = { wall = PAL.plasterWarm, mat = M.plaster }
		BOX(model, "FF_ENV_OldCity_Mass", 28, 44, 0, 20.85, -22, -9, s4.wall, s4.mat, { role = plasterRole })
		BOX(model, "FF_ENV_OldCity_Mass", 52, 68, 0, 20.85, -22, -9, s4.wall, s4.mat, { role = plasterRole })
		BOX(model, "FF_ENV_OldCity_Mass", 44, 52, 9.5, 20.85, -22, -9, s4.wall, s4.mat, { role = plasterRole })
	end,
})
building({
	id = "S5", x0 = 68, x1 = 104, z0 = -66, z1 = -9, R = 32, floors = 3, access = "PartiallyAccessible",
	style = style(PAL.plasterSage, M.plaster, plasterRole), faces = { "N", "W", "E" },
	doors = { { face = "N", s = 10, w = 7, kind = "shop", awning = true }, { face = "N", s = 28, w = 5, kind = "door" } },
	balconies = { { face = "N", s = 19, floor = 2 } },
	parapets = { { "N", gap = { 6, 14 } }, { "S" }, { "E" } },
	roofProps = { { "hvac", 90, -30 }, { "vent", 80, -50 }, { "antenna", 98, -20 } },
})
building({
	id = "S6", x0 = 28, x1 = 68, z0 = -78, z1 = -66, R = 21, floors = 2, access = "BackgroundOnly",
	style = style(PAL.plasterSand, M.plaster, plasterRole), faces = { "N" }, markChance = 0.6,
	doors = { { face = "N", s = 20, w = 4.5, kind = "door" } },
	parapets = { { "S" } },
	roofProps = { { "vent", 40, -72 } },
})
building({
	id = "S7", x0 = 110, x1 = 150, z0 = -60, z1 = -9, R = 31, floors = 3, access = "PartiallyAccessible",
	style = style(PAL.plasterOchre, M.plaster, plasterRole), faces = { "N", "W" },
	doors = { { face = "N", s = 12, w = 7, kind = "shop" }, { face = "N", s = 30, w = 5, kind = "door" } },
	balconies = { { face = "N", s = 21, floor = 2 } },
	parapets = { { "N" }, { "S" }, { "E" } },
	roofProps = { { "tank", 126, -30 }, { "tank", 138, -48 }, { "washing", 130, -20 } },
})

-- ===== Courtyard and the hidden service stair (shortcut to S5's roof) ============================
local court = newFolder(root, "FF_ENV_OldCity_Courtyard")

-- Well, tree, benches, washing lines: the courtyard reads as lived-in, not as a clean arena
vcyl(court, "FF_ENV_OldCity_WellRing", 4.6, 2.2, 42, 1.1, -44, PAL.stone, M.stone, { role = "OC_Stone_Weathered" })
vcyl(court, "FF_ENV_OldCity_WellWater", 3.4, 0.1, 42, 2.0, -44, PAL.soot, M.smooth, { g = true })
BOX(court, "FF_ENV_OldCity_WellBeamL", 39.6, 39.9, 2.2, 6.4, -44.2, -43.8, PAL.woodDark, M.wood, { g = true })
BOX(court, "FF_ENV_OldCity_WellBeamR", 44.1, 44.4, 2.2, 6.4, -44.2, -43.8, PAL.woodDark, M.wood, { g = true })
BOX(court, "FF_ENV_OldCity_WellBeamTop", 39.6, 44.4, 6.3, 6.7, -44.2, -43.8, PAL.woodDark, M.wood, { g = true })
vcyl(court, "FF_ENV_OldCity_TreeTrunk", 1.3, 8, 36, 4, -58, PAL.woodDark, M.wood, { role = "OC_Wood_Bark" })
for _, f in ipairs({ { 36, 11.5, -58, 11 }, { 33.5, 9.5, -56, 7.5 }, { 38.5, 10, -60, 8 } }) do
	local ball = P(court, "FF_ENV_OldCity_TreeLeaves", Vector3.new(f[4], f[4], f[4]), CFrame.new(W(f[1], f[2], f[3])), vary(PAL.foliage, 0.12), M.leaf, { g = true, role = "OC_Foliage" })
	ball.Shape = Enum.PartType.Ball
end
for _, bz in ipairs({ -36, -52 }) do
	BOX(court, "FF_ENV_OldCity_Bench", 47, 52, 1.5, 2.0, bz - 0.8, bz + 0.8, PAL.wood, M.wood, { role = "OC_Wood_Aged" })
	for _, lx in ipairs({ 47.4, 51.6 }) do
		BOX(court, "FF_ENV_OldCity_BenchLeg", lx - 0.2, lx + 0.2, 0, 1.5, bz - 0.7, bz + 0.7, PAL.metalDark, M.metal, { g = true })
	end
end
for _, ly in ipairs({ 15, 19 }) do
	line(court, "FF_ENV_OldCity_CourtLine", Vector3.new(28.6, ly, -50), Vector3.new(67.4, ly - 0.8, -42), 0.08, PAL.paper, M.fabric)
	for k = 1, 4 do
		local lx = 32 + k * 7.5
		BOX(court, "FF_ENV_OldCity_Laundry", lx - 0.8, lx + 0.8, ly - 3.4, ly - 0.8, -46.1 + k * 0.4, -45.9 + k * 0.4, pick({ PAL.paper, PAL.tarp, PAL.plasterRose, PAL.shutterGreen }), M.fabric, { g = true, ns = true })
	end
end
lamp(court, "FF_ENV_OldCity_CourtyardLamp", 48, 12.5, -24, PAL.lamp, 1.2, 30, Vector3.new(1, 1, 1))
lamp(court, "FF_ENV_OldCity_CourtyardLampB", 34, 8.5, -64.5, PAL.lamp, 1.0, 24, Vector3.new(1, 1, 1))
steamVent(60, -30)

-- Hidden service stair. A corrugated screen hides it; the only entry is a 4-stud gap behind a vaultable crate stack.
local function plateStairs(parent, name, xA, xB, zStart, zDir, yStart, steps, rise, run)
	for i = 1, steps do
		local zA = zStart + zDir * (i - 1) * run
		local zB = zStart + zDir * i * run
		local top = yStart + i * rise
		BOX(parent, name, xA, xB, top - 0.5, top, math.min(zA, zB), math.max(zA, zB), PAL.metalDark, M.plate, { role = "OC_Metal_Plate" })
	end
end
local stair = newModel(root, "FF_ENV_OldCity_ServiceStair", { AccessCategory = "PartiallyAccessible", BlockId = "OC-01", RouteRole = "HiddenShortcut" })
plateStairs(stair, "FF_ENV_OldCity_ServiceStairFlight1", 64, 68, -60, 1, 0, 23, 0.7, 1.5) -- ends at z = -25.5, y = 16.1
BOX(stair, "FF_ENV_OldCity_ServiceLanding", 59.5, 68, 15.6, 16.1, -25.5, -22.5, PAL.metalDark, M.plate, { role = "OC_Metal_Plate" })
plateStairs(stair, "FF_ENV_OldCity_ServiceStairFlight2", 59.5, 63.5, -25.5, -1, 16.1, 23, 0.691, 1.5) -- ends at z = -60, y = 32
BOX(stair, "FF_ENV_OldCity_ServiceBridge", 63.5, 68, 31.5, 32, -60, -56, PAL.metalDark, M.plate, { role = "OC_Metal_Plate" })
for _, sx in ipairs({ 59.7, 67.8 }) do
	BOX(stair, "FF_ENV_OldCity_ServicePost", sx - 0.25, sx + 0.25, 0, 15.6, -23.2, -22.7, PAL.metalDark, M.metal, { g = true })
end
line(stair, "FF_ENV_OldCity_ServiceRail1", Vector3.new(64.1, 3.4, -60), Vector3.new(64.1, 19.5, -25.5), 0.2, PAL.metalDark, M.metal)
line(stair, "FF_ENV_OldCity_ServiceRail2", Vector3.new(59.6, 19.5, -25.5), Vector3.new(59.6, 35.4, -60), 0.2, PAL.metalDark, M.metal)
for _, seg in ipairs({ { -66, -45 }, { -41, -24 } }) do
	BOX(stair, "FF_ENV_OldCity_ScreenPanel", 58.6, 59.2, 0, 9, seg[1], seg[2], PAL.rust, M.rust, { role = "OC_Metal_Corrugated" })
end
BOX(stair, "FF_ENV_OldCity_ScreenTop", 58.6, 59.2, 9, 9.4, -66, -24, PAL.metalDark, M.metal, { g = true })
BOX(stair, "FF_ENV_OldCity_ShortcutCrates", 54.2, 58.2, 0, 3, -46.2, -39.8, PAL.wood, M.wood, { role = "OC_Wood_Aged" })
BOX(stair, "FF_ENV_OldCity_ShortcutCrates", 55, 57.5, 3, 4.2, -45, -41, PAL.woodDark, M.wood, { g = true })
resistanceMark(stair, CFrame.new(W(58.5, 4.6, -52)) * CFrame.Angles(0, math.rad(-90), 0), 1.0)
lamp(stair, "FF_ENV_OldCity_ServiceStairLamp", 62, 10, -40, C(255, 190, 120), 0.8, 18, Vector3.new(0.8, 0.8, 0.8))

-- Rear yard behind the apartments: a small stash and a dead end (story set-dressing only)
for _, c in ipairs({ { -84, 58 }, { -80, 62 }, { -60, 60 }, { -50, 66 } }) do
	BOX(props, "FF_ENV_OldCity_RearCrate", c[1] - 1.5, c[1] + 1.5, 0, 3, c[2] - 1.5, c[2] + 1.5, PAL.wood, M.wood, { role = "OC_Wood_Aged" })
end
resistanceMark(props, CFrame.new(W(-62, 5, 72 - 0.2)) * CFrame.Angles(0, math.rad(180), 0), 1.2)

-- ===== Ziplines (same Model + A/B parts + "Zipline" tag the movement script already uses) ==============
local zipRoot = newFolder(root, "FF_Ziplines")
local zipCount = 0
local function zipline(pa, pb, baseA, baseB)
	zipCount += 1
	local model = newModel(zipRoot, "Zipline_OC" .. zipCount, {})
	local wa, wb = W(pa.X, pa.Y, pa.Z), W(pb.X, pb.Y, pb.Z)
	local cableColor = C(214, 176, 72)
	P(model, "A", Vector3.new(1, 1, 1), CFrame.new(wa), cableColor, M.metal, { g = true })
	P(model, "B", Vector3.new(1, 1, 1), CFrame.new(wb), cableColor, M.metal, { g = true })
	P(model, "Cable", Vector3.new(0.3, 0.3, (wb - wa).Magnitude), CFrame.lookAt((wa + wb) / 2, wb), cableColor, M.metal, { g = true, ns = true })
	for _, e in ipairs({ { pa, baseA }, { pb, baseB } }) do
		local p, base = e[1], e[2]
		if p.Y - base > 0.5 then
			BOX(model, "Post", p.X - 0.4, p.X + 0.4, base, p.Y, p.Z - 0.4, p.Z + 0.4, PAL.metalDark, M.metal, { g = true })
		end
		lamp(model, "ZiplineMarker", p.X, p.Y + 0.9, p.Z, C(255, 190, 90), 0.7, 14, Vector3.new(0.6, 0.6, 0.6))
	end
	CollectionService:AddTag(model, "Zipline")
	CollectionService:AddTag(model, "AwarenessTarget")
	model:SetAttribute("Kind", "Route")
	return model
end

-- A laundry-line crossing over the lane between two equal-height roofs (N3 and S3, both 36 high)
zipline(Vector3.new(0, 40.5, 11), Vector3.new(0, 40.5, -11), 36, 36)

-- Link from the Rooftop Run finish roof (world 1112, 51.5, 300) down onto N1's roof
local MAIN_WORLD_PREFIX = "FREEFALL_PrototypeWorld"
local mainWorld = nil
for _, child in ipairs(Workspace:GetChildren()) do
	if child:IsA("Folder") and child:GetAttribute(GENERATED) == true and string.sub(child.Name, 1, #MAIN_WORLD_PREFIX) == MAIN_WORLD_PREFIX then
		mainWorld = child
	end
end
if LINK_FROM_ROOFTOP_RUN and mainWorld then
	zipline(Vector3.new(1112 - O.X, 51.5 - O.Y, 300 - O.Z), Vector3.new(-128, 38.4 + 4.5, 30), 46 - O.Y, 38.4)
elseif LINK_FROM_ROOFTOP_RUN then
	warn("[FREEFALL] Rooftop Run not found, so the zipline into the Old City was skipped. Run FreefallSetup.commandbar.lua first.")
end

-- ===== Checkpoints (the existing FallReset script respawns players at the last one touched) =============
local function checkpoint(name, x, y, z)
	local trigger = P(root, name, Vector3.new(8, 6, 8), CFrame.new(W(x, y, z)), C(255, 190, 90), M.neon, { t = 1 })
	trigger.CanCollide = false
	trigger.CanQuery = false
	CollectionService:AddTag(trigger, "FREEFALLCheckpoint")
	return trigger
end
checkpoint("OldCityCheckpoint_Entrance", -132, 3, 0)
checkpoint("OldCityCheckpoint_Courtyard", 48, 3, -30)
checkpoint("OldCityCheckpoint_ApartmentRoof", -37, PLINTH + 3 * FLOOR_H + 3, 45)

-- ===== District fabric: background-only massing, so the slice sits inside a city and not in a void =======
local fabric = newFolder(root, "FF_ENV_OldCity_BackgroundFabric")
local function bgBlock(x0, x1, z0, z1, h, color, facing)
	local m = newModel(fabric, "FF_ENV_OldCity_Background", { AccessCategory = "BackgroundOnly", BlockId = "OC-01" })
	BOX(m, "FF_ENV_OldCity_BackgroundMass", x0, x1, 0, h, z0, z1, color, M.plaster, { role = "OC_Plaster_Weathered" })
	local floors = math.floor(h / 9.5)
	for f = 1, floors do
		local y = f * 9.5 - 3.5
		if facing == "S" then
			BOX(m, "FF_ENV_OldCity_BackgroundWindows", x0 + 1.5, x1 - 1.5, y - 1.7, y + 1.7, z0 - 0.1, z0, PAL.glass, M.glass, { g = true, t = 0.3, ns = true })
		elseif facing == "N" then
			BOX(m, "FF_ENV_OldCity_BackgroundWindows", x0 + 1.5, x1 - 1.5, y - 1.7, y + 1.7, z1, z1 + 0.1, PAL.glass, M.glass, { g = true, t = 0.3, ns = true })
		elseif facing == "W" then
			BOX(m, "FF_ENV_OldCity_BackgroundWindows", x0 - 0.1, x0, y - 1.7, y + 1.7, z0 + 1.5, z1 - 1.5, PAL.glass, M.glass, { g = true, t = 0.3, ns = true })
		else
			BOX(m, "FF_ENV_OldCity_BackgroundWindows", x1, x1 + 0.1, y - 1.7, y + 1.7, z0 + 1.5, z1 - 1.5, PAL.glass, M.glass, { g = true, t = 0.3, ns = true })
		end
	end
	if chance(0.6) then
		roofProp(m, pick({ "hvac", "tank", "antenna", "vent" }), (x0 + x1) / 2, (z0 + z1) / 2, h)
	end
end
do
	local x = -152
	while x < 152 do
		local w = R(38, 62)
		if x + w > 152 then w = 152 - x end
		bgBlock(x, x + w, 72, 96, R(30, 60), vary(pick(WALL_COLORS), 0.1), "S")
		bgBlock(x, x + w, -96, -72, R(30, 60), vary(pick(WALL_COLORS), 0.1), "N")
		x += w
	end
	for _, band in ipairs({ { 12, 70 }, { -70, -12 } }) do
		bgBlock(-172, -152, band[1], band[2], R(26, 40), vary(pick(WALL_COLORS), 0.1), "E")
	end
	bgBlock(152, 176, -72, 72, 42, PAL.brickDark, "W")
end

-- Distant towers (The Heights silhouette) beyond the block; ghosts, because nobody can reach them
local function distantTower(x, z, w, d, h)
	local t = P(fabric, "FF_ENV_Skyline_Tower", Vector3.new(w, h + 60, d), CFrame.new(W(x, (h - 60) / 2, z)), C(120, 146, 170), M.glass, { g = true, role = "OC_Glass_Distant" })
	for k = 1, math.floor(h / 14) do
		P(fabric, "FF_ENV_Skyline_Band", Vector3.new(w + 0.2, 0.7, d + 0.2), CFrame.new(W(x, k * 14, z)), C(70, 86, 104), M.metal, { g = true, ns = true })
	end
	return t
end
for _, t in ipairs({ { 205, 150, 34, 30, 130 }, { 250, 215, 40, 38, 165 }, { 300, 130, 36, 34, 118 }, { 330, 260, 46, 40, 190 }, { 230, 280, 32, 32, 110 }, { 380, 190, 40, 36, 150 } }) do
	distantTower(t[1], t[2], t[3], t[4], t[5])
end

-- ===== Spawn =================================================================================
local spawn = Instance.new("SpawnLocation")
spawn.Name = "OldCitySliceSpawn"
spawn.Size = Vector3.new(8, 0.2, 8)
spawn.CFrame = CFrame.new(W(-138, 0.1, 0)) * CFrame.Angles(0, math.rad(-90), 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Duration = 0
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Enabled = START_IN_OLD_CITY_SLICE
spawn:SetAttribute(GENERATED, true)
spawn.Parent = root
-- Only one spawn should be active. The Rooftop Run spawn belongs to the main installer, so changing its Enabled flag is safe.
if mainWorld then
	local runSpawn = mainWorld:FindFirstChild("SpawnLocation", true)
	if runSpawn and runSpawn:IsA("SpawnLocation") then
		runSpawn.Enabled = not START_IN_OLD_CITY_SLICE
	end
end

-- ===== Lighting profile: Old City, late afternoon ==============================================
-- Starting values taken from docs/production/AAA_QUALITY_VISION_AND_IMPLEMENTATION.md (realistic lighting,
-- warm key light, restrained effects). They are a first pass to be judged in Studio with the LT-01 scene,
-- not final numbers. The effects below are the ones the main installer created, so they are updated in place.
local function setLighting(property, value)
	local ok = pcall(function()
		Lighting[property] = value
	end)
	if not ok then
		warn("[FREEFALL] Lighting." .. property .. " is not available in this Studio version; skipped.")
	end
end

local function ownedEffect(className, name)
	local existing = Lighting:FindFirstChild(name)
	if existing then
		if existing:GetAttribute(GENERATED) == true and existing.ClassName == className then
			return existing
		end
		warn("[FREEFALL] Lighting effect " .. name .. " exists and is not FREEFALL's, so it was left alone.")
		return nil
	end
	local effect = Instance.new(className)
	effect.Name = name
	effect:SetAttribute(GENERATED, true)
	effect.Parent = Lighting
	return effect
end

if APPLY_OLD_CITY_LIGHTING then
	pcall(function()
		Lighting.LightingStyle = Enum.LightingStyle.Realistic
	end)
	setLighting("PrioritizeLightingQuality", true)
	setLighting("ClockTime", 16.9)
	setLighting("Brightness", 2.4)
	setLighting("Ambient", C(86, 82, 84))
	setLighting("OutdoorAmbient", C(120, 114, 112))
	setLighting("ColorShift_Top", C(255, 206, 156))
	setLighting("EnvironmentDiffuseScale", 0.55)
	setLighting("EnvironmentSpecularScale", 0.7)
	setLighting("ShadowSoftness", 0.2)
	setLighting("GlobalShadows", true)
	setLighting("FogColor", C(188, 162, 134))

	local atmosphere = ownedEffect("Atmosphere", "FREEFALL_Atmosphere")
	if atmosphere then
		atmosphere.Density = 0.34
		atmosphere.Offset = 0.1
		atmosphere.Color = C(206, 180, 148)
		atmosphere.Decay = C(112, 94, 82)
		atmosphere.Glare = 0.18
		atmosphere.Haze = 1.7
	end
	local bloom = ownedEffect("BloomEffect", "FREEFALL_Bloom")
	if bloom then
		bloom.Intensity = 0.25
		bloom.Size = 24
		bloom.Threshold = 1.7
	end
	local grade = ownedEffect("ColorCorrectionEffect", "FREEFALL_ColorGrade")
	if grade then
		grade.Brightness = 0
		grade.Contrast = 0.06
		grade.Saturation = 0.04
		grade.TintColor = C(255, 246, 236)
	end
	local rays = ownedEffect("SunRaysEffect", "FREEFALL_SunRays")
	if rays then
		rays.Intensity = 0.06
		rays.Spread = 0.55
	end
end

-- ===== LT-01: lighting and material test scene ====================================================
-- Neutral exposure cards, one swatch per semantic material (with its name), a window sample and street
-- surfaces, all under the same light as the block. Fixed review cameras are listed in the ReviewCameras folder.
if BUILD_LIGHTING_TEST_SCENE then
	local lt = newFolder(root, "FF_ENV_LightingTest")

	local function label(part, text)
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(200, 54)
		gui.StudsOffset = Vector3.new(0, 7.2, 0)
		gui.MaxDistance = 110
		gui.Parent = part
		local t = Instance.new("TextLabel")
		t.Size = UDim2.fromScale(1, 1)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.GothamMedium
		t.TextScaled = true
		t.Text = text
		t.TextColor3 = C(255, 255, 255)
		t.TextStrokeTransparency = 0.4
		t.Parent = gui
	end

	-- Neutral references: about 90% white, 18% grey and near-black cards for judging exposure and contrast
	local cardX = -170
	for i, card in ipairs({ { "WHITE 90%", C(230, 230, 230) }, { "GREY 18%", C(119, 119, 119) }, { "BLACK 3%", C(24, 24, 24) } }) do
		local c = BOX(lt, "FF_ENV_LT_Card", cardX + (i - 1) * 6, cardX + (i - 1) * 6 + 5, 0, 8, -141, -140.4, card[2], M.smooth, { role = "LT_Neutral_Card" })
		label(c, card[1])
	end

	-- One swatch per semantic material: tall wall sample plus a flat floor sample in front
	local swatches = {
		{ "OC_Plaster_Weathered", M.plaster, PAL.plasterWarm }, { "OC_Plaster_Painted", M.plaster, PAL.plasterSage },
		{ "OC_Brick_Weathered", M.brick, PAL.brick }, { "OC_Stone_Weathered", M.stone, PAL.stone },
		{ "OC_Concrete_Weathered", M.concrete, PAL.concrete }, { "OC_Cobble_Worn", M.cobble, PAL.cobble },
		{ "OC_Asphalt_Patch", M.asphalt, PAL.asphalt }, { "OC_Pavement_Stained", M.pavement, PAL.pavement },
		{ "OC_Metal_Painted", M.metal, PAL.metal }, { "OC_Metal_Rusted", M.rust, PAL.rust },
		{ "OC_Metal_Plate", M.plate, PAL.metalDark }, { "OC_Wood_Aged", M.wood, PAL.wood },
		{ "OC_Wood_Painted", M.wood, PAL.shutterGreen }, { "OC_Fabric_Awning", M.fabric, PAL.tarp },
		{ "OC_Glass_Dirty", M.glass, PAL.glass }, { "OC_Roof_Tar", M.asphalt, PAL.roofTar },
		{ "OC_Emissive_Warm", M.neon, PAL.glassWarm },
	}
	for i, sw in ipairs(swatches) do
		local x = -150 + (i - 1) * 7.5
		local wall = BOX(lt, "FF_ENV_LT_WallSwatch", x, x + 6.5, 0, 8, -141, -140.2, sw[3], sw[2], { role = sw[1] })
		BOX(lt, "FF_ENV_LT_FloorSwatch", x, x + 6.5, 0, 0.3, -138, -132, sw[3], sw[2], { role = sw[1] })
		label(wall, sw[1])
	end

	-- A window sample wall: frame, glass, sill, lintel, shutters and a stain, on plaster
	local sampleB = { x0 = -60, x1 = -40, z0 = -121, z1 = -120 }
	BOX(lt, "FF_ENV_LT_WindowWall", -60, -40, 0, 16, -121, -120, PAL.plasterWarm, M.plaster, { role = "OC_Plaster_Weathered" })
	local frame = faceFrame(sampleB, "N") -- wall at z1, facing +Z
	for k, s in ipairs({ 5, 10, 15 }) do
		windowUnit(lt, frame, s, 8.5, { frame = PAL.frame, trim = PAL.stone, wall = PAL.plasterWarm, wallMat = M.plaster, plinth = PAL.plinth }, false)
	end
	doorUnit(lt, frame, 2.5, 3.6, { trim = PAL.stone, frame = PAL.frame })
	local ltWall = BOX(lt, "FF_ENV_LT_Label", -51, -49, 15.5, 15.6, -120.1, -120, PAL.plasterWarm, M.plaster, { g = true, t = 1 })
	label(ltWall, "WINDOW / DOOR SAMPLE")

	-- Street surfaces side by side
	for i, s in ipairs({ { M.cobble, PAL.cobble }, { M.asphalt, PAL.asphalt }, { M.pavement, PAL.pavement }, { M.concrete, PAL.concrete } }) do
		BOX(lt, "FF_ENV_LT_StreetSample", -34 + (i - 1) * 8, -34 + (i - 1) * 8 + 7.5, 0, 0.3, -130, -112, s[2], s[1], { role = "LT_Street_Sample" })
	end

	-- Fixed review cameras: copy a camera's snippet into the Command Bar (edit mode) to look from it
	local cams = newFolder(root, "FF_ReviewCameras")
	local views = {
		{ "ReviewCam_01_LaneEstablishing", Vector3.new(-132, 6.5, 0), Vector3.new(0, 14, 0) },
		{ "ReviewCam_02_Landmark", Vector3.new(40, 6, 3), Vector3.new(118, 48, 50) },
		{ "ReviewCam_03_Courtyard", Vector3.new(34, 5.8, -26), Vector3.new(52, 7, -56) },
		{ "ReviewCam_04_InteriorStair", Vector3.new(-78, 6.4, 14), Vector3.new(-38, 7, 24) },
		{ "ReviewCam_05_RoofSkyline", Vector3.new(-60, PLINTH + 3 * FLOOR_H + 6, 30), Vector3.new(-200, 40, 0) },
		{ "ReviewCam_06_MaterialRow", Vector3.new(-100, 5.5, -118), Vector3.new(-100, 4.5, -140) },
	}
	for _, v in ipairs(views) do
		local m = P(cams, v[1], Vector3.new(1, 1, 1), CFrame.new(W(v[2].X, v[2].Y, v[2].Z)), C(255, 255, 255), M.smooth, { g = true, t = 1 })
		local eye, look = W(v[2].X, v[2].Y, v[2].Z), W(v[3].X, v[3].Y, v[3].Z)
		m:SetAttribute("CameraPosition", eye)
		m:SetAttribute("CameraLookAt", look)
		m:SetAttribute("Snippet", string.format("workspace.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(%.1f, %.1f, %.1f), Vector3.new(%.1f, %.1f, %.1f))", eye.X, eye.Y, eye.Z, look.X, look.Y, look.Z))
	end
end

-- ===== Done ======================================================================================
root:SetAttribute("PartCount", partCount)
root:SetAttribute("LightCount", lightCount)
print(string.format("FREEFALL Old City slice ready: %d parts, %d lights. Press Play%s.", partCount, lightCount, START_IN_OLD_CITY_SLICE and " (you spawn in the Old City lane)" or ""))
if partCount > 9000 then
	warn("[FREEFALL] The slice has more than 9,000 parts; check performance in Studio (MicroProfiler) before adding more.")
end
