--!strict
-- Dig for Animals: GroundFill (shared; used by the client's floors and the Edit-mode capture rig)
-- Install: ReplicatedStorage/Game/GroundFill (ModuleScript)
--
-- The dig floor's ground continued from the pit's edge out to the biome's walls at the floor's height, all the way
-- round, so a player never sees past the floor's edge (Max, 2026-12-02, on the drop block-out at Glow Circuit: "the
-- walls for the biomes are not 'connected' to the dirt floor and u can see through when looking at the side"). The
-- floor is drawn at the pit's radius (64); the biomes' cliffs stand 32 to 96 studs farther out, so there was an open
-- ring round it. Ground, not a wall: the floor looks test showed anything standing round the floor costs the view.
--   * Out to the wall: `rays` rays go out from the pit's axis, level, just above the floor's top, against the world
--     (Workspace.World). A ray goes on through what is not a wall: see-through parts (the pit's invisible boundary) and
--     thin props (trunks, posts, signs: narrower than `minWallWidth` across). Each ray's box runs from inside the
--     floor's edge to the wall plus `embed` studs; next to a nearer neighbour it reaches as far as the farther one
--     (within `joinStuds`), so the steps between rays close inside the wall. Boxes as wide as their outer chord cover
--     the ring between rays.
--   * The elevator notch (8 wide, 6 deep, due north, every band's full height; the world chat, 2026-12-02): its decor
--     takes no rays and the terraces behind are hollow, so where a ray in it finds no wall, the notch's back is the wall.
--     Since the world's NotchBack panels (CanQuery on, 2026-12-02) the rays stop on them; this rule is left for the open
--     stretch over each landing's deck and door, and for a world without them. `notch.keepClear` leaves it open (if the
--     elevator cage ever runs in it).
--   * Refit as the floor moves (`refitStuds`); distances are cached per stud of height.
--   * The cap: one dark slab under the deepest built biome, so no sky shows under the world. A stand-in: FloorController
--     leaves it out once the world has its own BottomCap (the ReplicatedStorage attribute WorldBottomCap).
-- Drawn only for its player (FloorController, DropController); other divers' floors stay glass at the pit's radius.
-- GameConfig.GroundFill; the ReplicatedStorage attribute GroundFill (true/false) wins (DevTools "GroundFill").
-- Status: see the scripting plan's "Ground to the walls" section.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any

local GroundFill = {}

export type Pit = { centre: Vector3, apothem: number, sides: number }
export type Fill = { model: Model, boxes: { Part }, y: number, pit: Pit, root: Instance?, colour: Color3, cache: { [number]: { number } } }

local G = GameConfig.GroundFill
local NONE = -1 -- a ray that found no wall
local CLEAR = -2 -- a ray whose box is left out (the elevator notch kept clear)

-- On unless the live switch says off.
function GroundFill.enabled(): boolean
	local live = ReplicatedStorage:GetAttribute("GroundFill")
	if type(live) == "boolean" then
		return live
	end
	return G.on == true
end

local function skippable(part: Instance): boolean
	if not part:IsA("BasePart") then
		return true
	end
	if part.Transparency >= 0.9 then
		return true -- the pit's invisible boundary, markers
	end
	local size = part.Size
	return math.max(size.X, size.Z) < G.minWallWidth -- a trunk, a post, a sign, a lamp
end

-- The distance from the pit's axis to the first wall at height y, for each ray (cached per stud).
local function distances(fill: Fill, y: number): { number }
	local key = math.floor(y + 0.5)
	local cached = fill.cache[key]
	if cached then
		return cached
	end
	local out: { number } = {}
	local root = fill.root
	local pit = fill.pit
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = if root then { root } else {}
	for i = 0, G.rays - 1 do
		local a = math.rad(i * 360 / G.rays)
		local dir = Vector3.new(math.sin(a), 0, -math.cos(a))
		local origin = Vector3.new(pit.centre.X, y + G.probeHeight, pit.centre.Z) + dir * (pit.apothem - 1)
		local travelled = pit.apothem - 1
		local found = NONE
		for _ = 1, 16 do
			if not root then
				break
			end
			local hit = Workspace:Raycast(origin, dir * (G.maxRadius - travelled), params)
			if not hit then
				break
			end
			local reach = (hit.Position - Vector3.new(pit.centre.X, hit.Position.Y, pit.centre.Z)).Magnitude
			if skippable(hit.Instance) then
				origin = hit.Position + dir * 0.05
				travelled = reach + 0.05
			else
				found = reach
				break
			end
		end
		out[i + 1] = found
	end
	-- The elevator notch (the world chat, 2026-12-02): `notch.width` studs wide and `notch.depth` deep in the pit wall at
	-- `notch.angle`, the full height of every band. Its rail, ties, ruler and panels take no rays (CanQuery off) and the
	-- terraces behind it are hollow shells, so a ray in it finds no wall: its back is the wall there. With keepClear (the
	-- elevator cage running in it) the ground leaves the notch open (CLEAR).
	local notch = G.notch
	if notch then
		local half = math.deg(math.atan2(notch.width / 2, pit.apothem))
		for i = 0, G.rays - 1 do
			local off = math.abs((i * 360 / G.rays - notch.angle + 180) % 360 - 180)
			if off <= half + 1e-6 then
				if notch.keepClear then
					out[i + 1] = CLEAR
				elseif out[i + 1] == NONE then
					out[i + 1] = pit.apothem + notch.depth
				end
			end
		end
	end
	-- A ray that found no wall looks into an opening (a passage in the band's bottom ring, found at every band's
	-- bottom, due north): the ground takes its nearest neighbour's distance and stops at the opening's mouth, instead
	-- of running maxRadius studs into it. With no wall anywhere, it goes out to maxRadius.
	local n = #out
	local filled = table.clone(out)
	for i = 1, n do
		if out[i] == NONE then
			local best = G.maxRadius
			for step = 1, n // 2 do
				local left, right = out[(i - 1 - step) % n + 1], out[(i - 1 + step) % n + 1]
				if left >= 0 or right >= 0 then
					best = if left >= 0 and right >= 0 then math.min(left, right) elseif left >= 0 then left else right
					break
				end
			end
			filled[i] = best
		end
	end
	fill.cache[key] = filled
	return filled
end

-- Fits the ground to a floor whose top is at world height y.
function GroundFill.fit(fill: Fill, y: number)
	local d = distances(fill, y)
	local n = #d
	local pit = fill.pit
	local inner = pit.apothem - G.overlap
	for i, box in fill.boxes do
		local own = d[i]
		if own == CLEAR then
			-- left out: a speck out of sight under the floor
			box.Size = Vector3.new(0.05, 0.05, 0.05)
			box.CFrame = CFrame.new(pit.centre.X, y - G.thickness, pit.centre.Z)
			continue
		end
		local reach = own
		for _, j in { (i - 2) % n + 1, i % n + 1 } do
			if d[j] > reach and d[j] - own <= G.joinStuds then
				reach = d[j]
			end
		end
		local outer = math.max(reach + G.embed, inner + 1)
		local a = math.rad((i - 1) * 360 / n)
		local dir = Vector3.new(math.sin(a), 0, -math.cos(a))
		local side = Vector3.new(math.cos(a), 0, math.sin(a))
		local width = 2 * outer * math.tan(math.pi / n) + 0.2
		local middle = pit.centre + dir * ((inner + outer) / 2)
		box.Size = Vector3.new(width, G.thickness, outer - inner)
		box.CFrame = CFrame.fromMatrix(Vector3.new(middle.X, y - G.sink - G.thickness / 2, middle.Z), side, Vector3.yAxis)
	end
	fill.y = y
end

-- Builds the ground for a floor (its top colour) at height y. `root`: the world to fit to (Workspace.World).
-- `material`: the soil's (FloorLooks.soil; default SmoothPlastic).
function GroundFill.build(parent: Instance, pit: Pit, root: Instance?, y: number, colour: Color3, material: Enum.Material?): Fill
	local model = Instance.new("Model")
	model.Name = "GroundFill"
	local boxes: { Part } = {}
	for i = 1, G.rays do
		local p = Instance.new("Part")
		p.Name = `Ground{i}`
		p.Anchored = true
		p.CanCollide = false -- the floor's own disc holds you; the ground is for the eye
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Color = colour
		p.Parent = model
		table.insert(boxes, p)
	end
	local fill: Fill = { model = model, boxes = boxes, y = math.huge, pit = pit, root = root, colour = colour, cache = {} }
	GroundFill.fit(fill, y)
	model.Parent = parent
	return fill
end

-- `material` (optional): the soil's as well (FloorLooks.soil).
function GroundFill.paint(fill: Fill, colour: Color3, material: Enum.Material?)
	if fill.colour == colour and (material == nil or fill.boxes[1] == nil or fill.boxes[1].Material == material) then
		return
	end
	fill.colour = colour
	for _, box in fill.boxes do
		box.Color = colour
		if material then
			box.Material = material
		end
	end
end

function GroundFill.show(fill: Fill, visible: boolean)
	for _, box in fill.boxes do
		box.Transparency = if visible then 0 else 1
	end
end

-- The cap under the deepest built biome: one dark slab, its top `bottomY`.
function GroundFill.cap(parent: Instance, pit: Pit, bottomY: number): Part
	local p = Instance.new("Part")
	p.Name = "WorldCap"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromRGB(G.capColor[1], G.capColor[2], G.capColor[3])
	p.Size = Vector3.new(G.capThickness, G.capRadius * 2, G.capRadius * 2)
	p.CFrame = CFrame.new(pit.centre.X, bottomY - G.capThickness / 2 - G.capSink, pit.centre.Z) * CFrame.Angles(0, 0, math.rad(90))
	p.Parent = parent
	return p
end

-- Thin world parts (narrower than minWallWidth: trunks, pillars, signs) that pass up through the ground (their base
-- under it, their top over it), between the pit's edge and the wall: what may look cut through. { name, path } each.
function GroundFill.crossing(fill: Fill): { { name: string, path: string } }
	local out = {}
	local seen: { [Instance]: boolean } = {}
	local root = fill.root
	if not root then
		return out
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { root }
	local y = fill.y
	for _, box in fill.boxes do
		for _, p in Workspace:GetPartBoundsInBox(CFrame.new(box.Position.X, y, box.Position.Z) * box.CFrame.Rotation, Vector3.new(box.Size.X, 0.2, box.Size.Z), params) do
			-- only thin things (a trunk, a pillar, a sign): a wall the ground runs into is meant to cross it
			if not seen[p] and p.Transparency < 0.9 and math.max(p.Size.X, p.Size.Z) < G.minWallWidth then
				seen[p] = true
				local half = p.Size.Y / 2 -- level parts; a turned part is checked by its box
				if p.Position.Y - half < y - 0.1 and p.Position.Y + half > y + 0.3 then
					table.insert(out, { name = p.Name, path = p:GetFullName() })
				end
			end
		end
	end
	return out
end

return GroundFill
