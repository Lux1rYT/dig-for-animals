--!strict
-- Dig for Animals: FloorLooks (shared)
-- Install: ReplicatedStorage/Game/FloorLooks (ModuleScript)
--
-- The looks of a player's own dig floor, a TEST for Max to pick from pictures (2026-12-02; GameConfig.FloorLooks,
-- vault note "Dig for Animals - Map Direction (vertical vs horizontal)"):
--   V0  today's floor in the biome's dig colour
--   V1  dirt with flat stones, the same in every biome, and a low shaded rim where the floor meets the pit wall: dark
--       brown at the floor in a narrow band, then steps of lighter brown going up (Max: "really dark brown at the
--       bottom then fades towards lighter brown to the top"), painted, since real shadows are off on weak phones
--   V2  V1 with the shading up the whole wall above the floor (a comparison: it may hide the biome)
--   V3  V1 on a floor about a third of the pit's width, its side banded, a wooden rail and an invisible wall round it,
--       open air outside it (revises CP1 decision 3: a test variant only)
--   V4  the ground: dirt and flat stones with NO rim, in a muted brown with a light tint of the biome's colour
--       (after the world chat's blind scores of 2026-12-02: V1's free-standing rim cut across the lower terrace and
--       its orange-brown clashed with Blossom Valley's pink; the shovel drop's crusts and ending B's floor use it)
-- The client builds the player's own floor with it (FloorController); the capture rig builds the same in Edit mode
-- (ServerStorage.Dev.FloorLookShots). Every part carries LookTransparency (its shown transparency) and LookCollide,
-- so a caller can hide the floor and show it again without knowing the look. The model's pivot is level, at the middle
-- of the floor's top (PitGeometry.move works on it).
-- Status: run in Studio 2026-12-02 (specs 8/8; every look built and switched live in play, V3 keeping the player on
-- its floor; 48 captures). fitShade's wall-fitted mode ran in Edit mode only (default off).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local PitGeometry = require(GameShared:WaitForChild("PitGeometry"))

local FloorLooks = {}

FloorLooks.NAMES = { "V0", "V1", "V2", "V3", "V4" }

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function mark(model: Model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("LookTransparency") == nil then
				d:SetAttribute("LookTransparency", d.Transparency)
			end
			if d:GetAttribute("LookCollide") == nil then
				d:SetAttribute("LookCollide", d.CanCollide)
			end
		end
	end
end

local function flat(parent: Instance, name: string, size: Vector3, cf: CFrame, colour: Color3, material: Enum.Material?)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = colour
	p.Parent = parent
	return p
end

-- Flat stones set into the floor's top, the same layout every time (seeded), inside `radius` of the centre.
local function stones(model: Model, pit: PitGeometry.Pit, yTop: number, radius: number)
	local centre = pit.centre
	local S = GameConfig.FloorLooks.stones
	local rng = Random.new(S.seed)
	local reach = math.max(radius - S.margin, 1)
	-- S.count is for the full-width floor; a smaller floor gets as many per square stud (V3 had all 46 on a third)
	local full = math.max(pit.apothem - S.margin, 1)
	local count = math.max(3, math.floor(S.count * math.min(1, (reach / full) ^ 2) + 0.5))
	local folder = Instance.new("Folder")
	folder.Name = "Stones"
	folder.Parent = model
	for i = 1, count do
		local angle = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber()) * reach
		local size = S.sizes[rng:NextInteger(1, #S.sizes)]
		local colour = rgb(S.colors[rng:NextInteger(1, #S.colors)])
		local at = Vector3.new(centre.X + math.cos(angle) * r, yTop + S.lift / 2, centre.Z + math.sin(angle) * r)
		flat(folder, `Stone{i}`, Vector3.new(size, S.lift, size), CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, math.pi / 2), 0), colour)
	end
end

-- Shading bands on the pit wall from the floor's top up `height`: a narrow dark band at the floor, then `bands - 1`
-- steps from mid to light brown.
local function shading(model: Model, pit: PitGeometry.Pit, yTop: number, height: number, bands: number)
	local H = GameConfig.FloorLooks.shade
	local folder = Instance.new("Folder")
	folder.Name = "Shade"
	folder.Parent = model
	local inner = pit.apothem - H.inset - H.thickness
	local darkHeight = math.min(H.rimHeight * H.darkShare, height)
	PitGeometry.wallRing(folder, pit, "Dark", inner, yTop, darkHeight, H.thickness, { color = rgb(H.dark) })
	local rest = bands - 1
	local step = (height - darkHeight) / math.max(rest, 1)
	local mid, light = rgb(H.mid), rgb(H.light)
	for b = 1, rest do
		local t = if rest > 1 then (b - 1) / (rest - 1) else 1
		PitGeometry.wallRing(folder, pit, `Band{b}`, inner, yTop + darkHeight + (b - 1) * step, step, H.thickness, { color = mid:Lerp(light, t) })
	end
end

-- V3's smaller floor: a stack of discs whose side reads light at the top and dark at the bottom, a wooden rail and an
-- invisible wall at the edge.
local function smallFloor(model: Model, pit: PitGeometry.Pit, yTop: number)
	local L = GameConfig.FloorLooks
	local S, H = L.small, L.shade
	local c = pit.centre
	local layer = S.thickness / S.sideBands
	for b = 1, S.sideBands do
		-- b = 1 is the top layer (the dirt you stand on); lower layers darken toward the bottom
		local t = (b - 1) / math.max(S.sideBands - 1, 1)
		local colour = if b == 1 then rgb(L.dirt) else rgb(H.mid):Lerp(rgb(H.dark), t)
		local disc = flat(model, if b == 1 then "Disc" else `Side{b}`, Vector3.new(layer, S.radius * 2 + (b - 1) * 0.02, S.radius * 2 + (b - 1) * 0.02),
			CFrame.new(c.X, yTop - layer * (b - 0.5), c.Z) * CFrame.Angles(0, 0, math.rad(90)), colour)
		disc.Shape = Enum.PartType.Cylinder
		if b == 1 then
			disc.CanCollide = true
			disc.CanQuery = true
		end
	end
	-- the rail: posts and a ring of bars a little inside the edge
	local ring: PitGeometry.Pit = { centre = c, apothem = S.radius - 0.8, sides = 24 }
	local rail = Instance.new("Folder")
	rail.Name = "Rail"
	rail.Parent = model
	for i = 1, S.railPosts do
		local a = (i - 1) / S.railPosts * math.pi * 2
		local at = Vector3.new(c.X + math.sin(a) * (S.radius - 0.8), yTop + S.railHeight / 2, c.Z - math.cos(a) * (S.radius - 0.8))
		flat(rail, `Post{i}`, Vector3.new(S.railPost, S.railHeight, S.railPost), CFrame.new(at), rgb(S.woodDark), Enum.Material.Wood)
	end
	PitGeometry.wallRing(rail, ring, "Bar", ring.apothem - S.railBar / 2, yTop + S.railHeight - S.railBar, S.railBar, S.railBar, { color = rgb(S.wood) })
	PitGeometry.wallRing(rail, ring, "LowBar", ring.apothem - S.railBar / 2, yTop + S.railHeight * 0.45, S.railBar, S.railBar, { color = rgb(S.wood) })
	-- the invisible wall: nobody walks or jumps off the small floor
	local wall: PitGeometry.Pit = { centre = c, apothem = S.radius - 0.3, sides = 24 }
	local walls = Instance.new("Folder")
	walls.Name = "KeepIn"
	walls.Parent = model
	PitGeometry.wallRing(walls, wall, "Wall", wall.apothem, yTop, S.wallHeight, 1, { color = rgb(S.wood), transparency = 1, collide = true })
end

-- Builds the look `look` (V0..V3) with its top at world height yTop. `biomeColour` paints V0 (the biome's dig colour).
function FloorLooks.build(parent: Instance, pit: PitGeometry.Pit, look: string, yTop: number, biomeColour: Color3): Model
	local L = GameConfig.FloorLooks
	local P = GameConfig.Pit
	local model: Model
	if look == "V4" then
		model = PitGeometry.floor(parent, pit, "MyFloor", yTop, P.restThickness, { color = FloorLooks.ground(biomeColour), collide = true }, P.floorInset, P.edgeRing)
		stones(model, pit, yTop, pit.apothem)
	elseif look == "V3" then
		model = Instance.new("Model")
		model.Name = "MyFloor"
		smallFloor(model, pit, yTop)
		stones(model, pit, yTop, L.small.radius - L.small.keepIn)
		model.WorldPivot = CFrame.new(pit.centre.X, yTop, pit.centre.Z)
		model.Parent = parent
	else
		local colour = if look == "V0" then biomeColour else rgb(L.dirt)
		model = PitGeometry.floor(parent, pit, "MyFloor", yTop, P.restThickness, { color = colour, collide = true }, P.floorInset, P.edgeRing)
		if look == "V1" or look == "V2" then
			stones(model, pit, yTop, pit.apothem)
			if look == "V1" then
				shading(model, pit, yTop, L.shade.rimHeight, L.shade.rimBands)
			else
				shading(model, pit, yTop, L.shade.wallHeight, L.shade.wallBands)
			end
		end
	end
	model:SetAttribute("Look", look)
	mark(model)
	return model
end

-- Shows each shading band only where the world has a wall face behind it, at that band's height and side: a ray
-- from the pit's axis outward must hit the world within `reach` studs of the wall. A band standing where a terrace
-- opens would be a fence that hides the terrace (found in the first capture, 2026-12-02: V1's rim hid Blossom
-- Valley's lower-terrace trees). Call again when the floor has moved (the wall behind changes with depth).
-- `worldRoot`: the world's folder (Workspace.World); parts outside it never count.
function FloorLooks.fitShade(model: Model, pit: PitGeometry.Pit, worldRoot: Instance, shown: boolean)
	local shade = model:FindFirstChild("Shade")
	local H = GameConfig.FloorLooks.shade
	if not shade or not H.fitToWall then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { worldRoot }
	local reach = pit.apothem + H.wallReach
	for _, box in shade:GetChildren() do
		if box:IsA("BasePart") then
			local flatPos = Vector3.new(box.Position.X - pit.centre.X, 0, box.Position.Z - pit.centre.Z)
			local direction = if flatPos.Magnitude > 1e-3 then flatPos.Unit else Vector3.new(0, 0, -1)
			local from = Vector3.new(pit.centre.X, box.Position.Y, pit.centre.Z)
			-- see-through parts are not a wall: the world's invisible pit-boundary panels stand right at the pit's
			-- edge in every biome, so the ray goes on past them (a few times at most)
			local wall = false
			local travelled = 0
			for _ = 1, 4 do
				local hit = workspace:Raycast(from + direction * travelled, direction * (reach - travelled), params)
				if not hit then
					break
				end
				local distance = travelled + hit.Distance
				if hit.Instance.Transparency < 0.9 then
					wall = distance >= pit.apothem - H.wallReach
					break
				end
				travelled = distance + 0.05
			end
			local want = if wall then 0 else 1
			box:SetAttribute("LookTransparency", want)
			if shown then
				box.Transparency = want
			end
		end
	end
end

-- Repaints a V0 floor in a biome's colour (the other looks are the same in every biome).
function FloorLooks.paint(model: Model, colour: Color3)
	local look = model:GetAttribute("Look")
	if look ~= "V0" and look ~= "V4" then
		return
	end
	local paint = if look == "V4" then FloorLooks.ground(colour) else colour
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and not (d.Parent and d.Parent.Name == "Stones") then
			d.Color = paint
		end
	end
end

-- The ground's colour in a biome (V4, the shovel drop's crusts): a muted brown with a light tint of the biome's colour.
function FloorLooks.ground(biomeColour: Color3): Color3
	local G = GameConfig.FloorLooks.ground
	return rgb(G.color):Lerp(biomeColour, G.tint)
end

-- Shows or hides a floor built here (hidden: see-through and walk-through).
function FloorLooks.show(model: Model, visible: boolean)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Transparency = if visible then (d:GetAttribute("LookTransparency") :: number? or 0) else 1
			local collide = visible and d:GetAttribute("LookCollide") == true
			d.CanCollide = collide
			d.CanQuery = collide
		end
	end
end

-- The radius a player is kept inside on this look (nil: the whole pit).
function FloorLooks.keepRadius(look: string): number?
	if look == "V3" then
		local S = GameConfig.FloorLooks.small
		return S.radius - S.keepIn
	end
	return nil
end

return FloorLooks
