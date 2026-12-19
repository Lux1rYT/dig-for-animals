--!strict
-- Dig for Animals, world chat: PitDressing (2026-12-18). Dirt round the pit, so the view from a plot's spawn reads as a dig
-- site (the invisible-tutorial test, studio-run-1 fix brief: three test agents saw "a pink checkered area", nothing that
-- said digging). Max, through the master chat: "Before launch if safe"; visual dressing only.
--
-- Per plot, where its path arrives at the rim (the plot's own angle round the pit):
--   * HeapBig: a stepped spoil heap with a shovel stuck in it, on the side away from the plot's mast
--   * HeapSmall: a smaller heap on the mast side, spilling over the lip
--   * Hole: a half-dug hole on the rim beyond the big heap (a dark disc, a ring of clods, a little spoil)
--   * Spill: dirt hanging down the pit wall below the arrival, from the lip to about 3 studs above the floor. This wall is
--     the one the opposite plot's spawn looks at across the pit. Every other side without a stair gets a lighter spill
--     (WallSpill), so the far wall reads as an earth bank from every spawn.
--   * light emitters: dust rising up that wall, and clods and dust popping off the big heap's top
-- The layout is mirrored by the side the plot's mast stands on, so every plot sees the same scene.
--
-- Visual only: every part is Anchored, with CanCollide, CanQuery and CanTouch off. No scripts and no tags. Nothing sits on or
-- under the pit floor (the floor break, throws, catches and walks never meet it), and raycasts pass through all of it.
-- Edit time only: PitDressing.build(world, opts?) replaces its own folder (World.Surface.PitDressing); PitDressing.check(world)
-- returns lines and faults; PitDressing.remove(world) removes the folder. `world` is Workspace.World.
--
-- v7 (2026-12-18): the pieces can be the props chat's Blender meshes (Max: "The digging stuff around the digging site. Make
-- the models in blender instead."; kit art/world/props_stud/pit_v1/KIT.md, spec handover/pit_dressing/MESH_SPEC.md).
--   * build(world) uses the mesh kit when ServerStorage.PropKit.PitKit is there (Max's import, then PropKitSetup with
--     kit "PitKit"), and the part version (v6, unchanged) when it is not.
--   * opts.parts = true builds the part version even with the kit there.
--   * opts.blocks = require(PropKitData_PitKit) builds stand-ins before the import: each mesh as a block at its centre
--     and size, the same boxes the meshes have, for testing the spots and the check.
-- With meshes, the spots are the part version's (AT, the spill below each plot's arrival, a wall spill on every other
-- side), each piece a clone of its template with its pivot where the part version's pivot was. Roblox cannot mirror a
-- mesh, so plots 4 to 6 get each piece as it is, front still toward the pit (the big heap's shovel leans toward the
-- piece's +X on every plot). The emitters are the part version's, on attachments at the kit's spots.
-- v7.1 (2026-12-18): the hole's pivot goes to the bottom centre of its box once it is placed (the mesh sinks 0.3 below
-- the rim, so a pivot on the rim sat exactly the world audit's limit above the bottom and failed it on all six plots).

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local PitDressing = {}

PitDressing.FOLDER = "PitDressing"
PitDressing.VERSION = "v7.1 2026-12-18"
PitDressing.KIT = { "ServerStorage", "PropKit", "PitKit" } -- the props chat's mesh kit, set up by PropKitSetup (kit "PitKit")

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"

local COLOR = {
	dirt1 = Color3.fromRGB(112, 74, 46),
	dirt2 = Color3.fromRGB(128, 86, 54),
	dirt3 = Color3.fromRGB(142, 97, 61),
	dirt4 = Color3.fromRGB(156, 108, 68),
	clod = Color3.fromRGB(98, 64, 40),
	hole = Color3.fromRGB(52, 36, 26),
	spillA = Color3.fromRGB(125, 85, 55),
	spillB = Color3.fromRGB(108, 72, 46),
	wood = Color3.fromRGB(204, 142, 105),
	steel = Color3.fromRGB(140, 145, 150),
	dust = Color3.fromRGB(205, 170, 125),
}

-- Where each piece stands, in degrees round the pit from the plot's own angle, times the mast side `s` (+1 or -1), and in
-- studs from the pit's axis. Measured on the world place 2026-12-18: the plot's rim stripe at 0 (3 wide), its mast at
-- +6.3 (r 73.4), the stair barrier from +10.2 (r 73.7), and on four plots a rail from -10.4 (r 67.2) on the other side.
local AT = {
	heapBig = { da = -6.2, r = 71 },
	heapSmall = { da = 7.6, r = 68.3 },
	hole = { da = -14, r = 76.5 },
}

-- { name, size, centre (x along the rim, y above the rim top, z outward), yaw in degrees, colour, casts a shadow }
type Block = { string | Vector3 | number | boolean }

local HEAP_BIG: { Block } = {
	{ "Tier1", Vector3.new(9.5, 1.8, 8), Vector3.new(0, 0.9, 0), 0, "dirt1", true },
	{ "Tier2", Vector3.new(7.4, 1.8, 6.2), Vector3.new(-0.5, 2.7, 0.3), 6, "dirt2", true },
	{ "Tier3", Vector3.new(5.4, 1.8, 4.4), Vector3.new(0.4, 4.5, -0.1), -7, "dirt3", true },
	{ "Tier4", Vector3.new(3.6, 1.6, 3), Vector3.new(-0.2, 6.2, 0.2), 10, "dirt4", true },
	{ "Cap", Vector3.new(2, 1, 1.6), Vector3.new(0.3, 7.5, 0), -12, "dirt4", false },
	{ "Clod", Vector3.new(1.2, 1, 1.1), Vector3.new(4.2, 0.5, 3), 20, "clod", false },
	{ "Clod", Vector3.new(0.9, 0.8, 1), Vector3.new(-5, 0.4, -1.2), -15, "clod", false },
	{ "Clod", Vector3.new(1, 0.9, 0.9), Vector3.new(1.5, 0.45, -4.6), 35, "clod", false },
}

local HEAP_SMALL: { Block } = {
	{ "Tier1", Vector3.new(6.6, 1.6, 5.6), Vector3.new(0, 0.8, 0), 0, "dirt1", true },
	{ "Tier2", Vector3.new(4.8, 1.6, 3.8), Vector3.new(0.3, 2.4, -0.2), -7, "dirt2", true },
	{ "Tier3", Vector3.new(3, 1.4, 2.4), Vector3.new(-0.2, 3.9, 0.2), 10, "dirt3", false },
	{ "Clod", Vector3.new(1, 0.8, 0.9), Vector3.new(-3.6, 0.4, 1.6), 25, "clod", false },
	{ "Clod", Vector3.new(0.8, 0.7, 0.8), Vector3.new(2.9, 0.35, 2.6), -20, "clod", false },
}

-- Dirt down the pit wall: { along the side, width, drop below the lip's top }. A side is 16.85 studs long.
local SPILL = {
	{ -6.0, 3.0, 4.0 },
	{ -2.6, 3.6, 6.5 },
	{ 0.6, 2.4, 3.0 },
	{ 3.4, 3.2, 5.5 },
	{ 6.4, 2.2, 2.5 },
}
-- The lighter spill on the other sides without a stair, three patterns taken in turn (the deepest ends 3.4 below the rim)
local WALL_SPILL = {
	{ { -5.5, 3.4, 3.5 }, { -1.2, 3.0, 5.0 }, { 2.6, 3.6, 3.0 }, { 6.2, 2.4, 4.2 } },
	{ { -6.2, 2.6, 4.5 }, { -2.8, 3.2, 2.8 }, { 1.0, 3.4, 4.8 }, { 5.4, 3.0, 2.6 } },
	{ { -4.8, 4.0, 3.0 }, { -0.4, 2.8, 4.4 }, { 3.6, 3.8, 3.4 } },
}
-- Lumps lying on the lip above the spill: { along the side, size }
local LUMPS = {
	{ -2.6, Vector3.new(2.6, 0.8, 1.8) },
	{ 3.4, Vector3.new(2.2, 0.7, 1.6) },
}

-- The mesh kit (v7): the template behind each piece, by the name the piece keeps in the folder (wall spills by width).
local MESH = {
	HeapBig = "PitHeapBig",
	HeapSmall = "PitHeapSmall",
	Hole = "PitHole",
	Spill = "PitSpill",
	Wide = "PitWallSpillWide",
	Medium = "PitWallSpillMedium",
	Narrow = "PitWallSpillNarrow",
}
-- Where a template's pivot goes in its spot's frame (frameAt at AT): the part version's pivot, the bottom centre of its
-- parts' box (MESH_SPEC's table). On plots 4 to 6 it is mirrored along the rim (x times s) as in that table; the mesh is
-- not. Unmirrored, the big heap's clods met the rail post on plots 4 and 5 (the stand-in test, 2026-12-18).
local PIVOT = {
	HeapBig = Vector3.new(-0.31, 0, -0.63),
	HeapSmall = Vector3.new(-0.42, 0, 0.16),
	Hole = Vector3.new(1.02, 0, 0.09),
}
-- The spill's pivot: 0.7 behind the wall face, 6.4 below the lip's top (y -4.9), as the part version's
local SPILL_OUT, SPILL_BELOW_LIP = 0.7, 6.4
-- The emitters' spots in the templates' pivot frames (KIT.md): Pop on the big heap's cap; Dust in front of the spill's
-- deepest strip, its height taken from the floor as in the part version
local POP = Vector3.new(-0.19, 8.0, 0.63)
local DUST = Vector3.new(-2.75, 0, -2.55)
-- The wall spill on a free side, taken in turn like the part version's patterns: { template, offset along the side }
local WALL_MESH = { { "Wide", -0.8 }, { "Wide", 0.8 }, { "Medium", 0 } }
local SIDES = 24 -- the pit's sides (one every 15 degrees)

local function seq(points: { { number } }): NumberSequence
	local keys = {}
	for _, p in points do
		table.insert(keys, NumberSequenceKeypoint.new(p[1], p[2], p[3] or 0))
	end
	return NumberSequence.new(keys)
end

local EMITTERS = {
	WallDust = {
		Texture = SMOKE,
		Color = ColorSequence.new(COLOR.dust),
		LightInfluence = 0.7,
		Size = seq({ { 0, 3 }, { 1, 9 } }),
		Transparency = seq({ { 0, 0.45 }, { 0.25, 0.3 }, { 1, 1 } }),
		Lifetime = NumberRange.new(2.8, 3.6),
		Rate = 0.6,
		Speed = NumberRange.new(3, 5),
		SpreadAngle = Vector2.new(30, 30),
		Acceleration = Vector3.new(0, 0.6, 0),
		Drag = 0.8,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-25, 25),
	},
	HeapDust = {
		Texture = SMOKE,
		Color = ColorSequence.new(COLOR.dust),
		LightInfluence = 0.7,
		Size = seq({ { 0, 2 }, { 1, 6 } }),
		Transparency = seq({ { 0, 0.5 }, { 0.3, 0.4 }, { 1, 1 } }),
		Lifetime = NumberRange.new(2, 2.8),
		Rate = 0.4,
		Speed = NumberRange.new(1.5, 3),
		SpreadAngle = Vector2.new(40, 40),
		Acceleration = Vector3.new(0, 0.4, 0),
		Drag = 0.8,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-25, 25),
	},
	HeapClods = {
		Texture = SQUARE,
		Color = ColorSequence.new(COLOR.clod),
		LightInfluence = 1,
		Size = seq({ { 0, 0.7, 0.2 }, { 1, 0.7, 0.2 } }),
		Transparency = seq({ { 0, 0 }, { 0.85, 0 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.9, 1.3),
		Rate = 1,
		Speed = NumberRange.new(11, 15),
		SpreadAngle = Vector2.new(28, 28),
		Acceleration = Vector3.new(0, -35, 0),
		Drag = 0,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-200, 200),
	},
}

export type Pit = {
	centre: Vector3, -- on the pit's axis, y 0
	apothem: number, -- the wall's inner face, studs from the axis
	floorY: number, -- the rest floor's top
	rimY: number, -- the rim top's surface
	lipY: number, -- the lip's top
	rim: Instance,
}

local function pitOf(world: Instance): Pit
	local marker: BasePart? = nil
	for _, m in CollectionService:GetTagged("DigVolume") do
		if m:IsDescendantOf(world) and m:GetAttribute("Biome") == 0 and m:IsA("BasePart") then
			marker = m
		end
	end
	if not marker then
		local markers = world:FindFirstChild("_Markers")
		local surface = markers and markers:FindFirstChild("Surface")
		local dv = surface and surface:FindFirstChild("DigVolume")
		if dv and dv:IsA("BasePart") then
			marker = dv
		end
	end
	assert(marker, "PitDressing: no surface DigVolume marker under " .. world:GetFullName())
	local apothem, floorY = marker:GetAttribute("Radius"), marker:GetAttribute("Top")
	assert(type(apothem) == "number" and type(floorY) == "number", "PitDressing: the DigVolume marker has no Radius or Top")
	local surface = world:FindFirstChild("Surface")
	local rim = surface and surface:FindFirstChild("PitRim")
	assert(rim, "PitDressing: no World.Surface.PitRim")
	local rimY, lipY = -math.huge, -math.huge
	for _, p in rim:GetChildren() do
		if p:IsA("BasePart") then
			local top = p.Position.Y + p.Size.Y / 2
			if p.Name:match("^RimTop_%d+_%d+_%d+$") then
				rimY = math.max(rimY, top)
			elseif p.Name:match("^Lip_%d+_%d+_%d+$") then
				lipY = math.max(lipY, top)
			end
		end
	end
	assert(rimY > -math.huge and lipY > rimY, "PitDressing: could not read the rim top and the lip")
	return {
		centre = Vector3.new(marker.Position.X, 0, marker.Position.Z),
		apothem = apothem,
		floorY = floorY,
		rimY = rimY,
		lipY = lipY,
		rim = rim,
	}
end

local function angleOf(pit: Pit, p: Vector3): number
	return math.deg(math.atan2(p.Z - pit.centre.Z, p.X - pit.centre.X))
end

local function wrap(d: number): number
	return (d + 540) % 360 - 180
end

-- Each plot: its name, its angle round the pit (its spawn's) and the side its mast stands on (s).
type PlotAt = { name: string, angle: number, s: number }

local function plotsOf(world: Instance, pit: Pit): { PlotAt }
	local surface = world:FindFirstChild("Surface")
	assert(surface, "PitDressing: no World.Surface")
	local plotsFolder = surface:FindFirstChild("Plots")
	assert(plotsFolder, "PitDressing: no World.Surface.Plots")
	local masts = {}
	local mastFolder = pit.rim:FindFirstChild("Masts")
	assert(mastFolder, "PitDressing: no PitRim.Masts")
	for _, m in mastFolder:GetChildren() do
		if m:IsA("BasePart") and m.Name:match("^Mast%d+$") then
			table.insert(masts, angleOf(pit, m.Position))
		end
	end
	local out = {}
	for _, plot in plotsFolder:GetChildren() do
		local spawn: BasePart? = nil
		for _, d in plot:GetDescendants() do
			if d:IsA("BasePart") and CollectionService:HasTag(d, "PlotSpawn") then
				spawn = d
			end
		end
		if spawn then
			local a = angleOf(pit, spawn.Position)
			local best = math.huge
			for _, m in masts do
				if math.abs(wrap(m - a)) < math.abs(best) then
					best = wrap(m - a)
				end
			end
			assert(math.abs(best) < 15, "PitDressing: no mast near " .. plot.Name .. "'s angle")
			table.insert(out, { name = plot.Name, angle = a, s = if best > 0 then 1 else -1 })
		end
	end
	table.sort(out, function(x, y)
		return x.name < y.name
	end)
	assert(#out > 0, "PitDressing: no plot has a PlotSpawn")
	return out
end

-- A frame on the rim: x along the rim (toward smaller angles), y up, z outward from the pit's axis.
local function frameAt(pit: Pit, angle: number, r: number, y: number): CFrame
	local t = math.rad(angle)
	local out = Vector3.new(math.cos(t), 0, math.sin(t))
	return CFrame.fromMatrix(pit.centre + out * r + Vector3.new(0, y, 0), Vector3.yAxis:Cross(out), Vector3.yAxis, out)
end

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, shadow: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = shadow == true
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Parent = parent
	return p
end

local function emitter(parent: Instance, kind: string)
	local e = Instance.new("ParticleEmitter")
	e.Name = kind
	for k, v in (EMITTERS :: any)[kind] do
		(e :: any)[k] = v
	end
	e.EmissionDirection = Enum.NormalId.Top
	e.Parent = parent
end

local function blocks(parent: Instance, base: CFrame, list: { Block }, s: number): { [string]: Part }
	local named = {}
	for _, b in list do
		local name, size, at, yaw, color, shadow =
			b[1] :: string, b[2] :: Vector3, b[3] :: Vector3, b[4] :: number, b[5] :: string, b[6] :: boolean
		local cf = base * CFrame.new(at.X * s, at.Y, at.Z) * CFrame.Angles(0, math.rad(yaw * s), 0)
		named[name] = part(parent, name, size, cf, (COLOR :: any)[color], shadow)
	end
	return named
end

local function model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

-- Each piece is one prop for the world's audit (LihFolkWorld.auditWorld): its pivot at the bottom centre of its box,
-- the box upright and turned like `frame`.
local function settle(m: Model, frame: CFrame)
	m.PrimaryPart = nil
	m.WorldPivot = frame
	local cf, size = m:GetBoundingBox()
	m.WorldPivot = cf * CFrame.new(0, -size.Y / 2, 0)
end

local function heapBig(parent: Instance, pit: Pit, p: PlotAt)
	local m = model(parent, "HeapBig")
	local base = frameAt(pit, p.angle + AT.heapBig.da * p.s, AT.heapBig.r, pit.rimY)
	local named = blocks(m, base, HEAP_BIG, p.s)
	-- the shovel: tip in the third tier, leaning along the rim, its grip about 14 studs above the rim
	local tip = base * CFrame.new(1.0 * p.s, 5.6, 0.2) * CFrame.Angles(math.rad(8), 0, math.rad(-20 * p.s))
	part(m, "ShovelBlade", Vector3.new(2.2, 2.2, 0.35), tip * CFrame.new(0, 0.6, 0), COLOR.steel, true)
	part(m, "ShovelHandle", Vector3.new(0.6, 7, 0.6), tip * CFrame.new(0, 4.8, 0), COLOR.wood, true)
	part(m, "ShovelGrip", Vector3.new(1.9, 0.5, 0.5), tip * CFrame.new(0, 8.3, 0), COLOR.wood, false)
	local cap = named.Cap
	local a = Instance.new("Attachment")
	a.Name = "Pop"
	a.Position = Vector3.new(0, cap.Size.Y / 2, 0)
	a.Parent = cap
	emitter(a, "HeapClods")
	emitter(a, "HeapDust")
	settle(m, base)
end

local function heapSmall(parent: Instance, pit: Pit, p: PlotAt)
	local m = model(parent, "HeapSmall")
	local base = frameAt(pit, p.angle + AT.heapSmall.da * p.s, AT.heapSmall.r, pit.rimY)
	blocks(m, base, HEAP_SMALL, p.s)
	settle(m, base)
end

-- The lighter spill on a side with no plot and no stair (`k` picks the pattern). A slab that would come within a stud of a
-- stair's steps (they run on into the next sides, set into the wall) is left out, so no stair is hidden.
local function wallSpill(parent: Instance, pit: Pit, angle: number, k: number, steps: OverlapParams): number
	local m = model(parent, "WallSpill")
	local top = pit.lipY + 0.1
	local skipped, kept = 0, 0
	for j, sl in WALL_SPILL[(k % #WALL_SPILL) + 1] do
		local cf = frameAt(pit, angle, pit.apothem - 0.05, top - sl[3] / 2) * CFrame.new(sl[1], 0, 0)
		local size = Vector3.new(sl[2], sl[3], 0.9)
		if #Workspace:GetPartBoundsInBox(cf, size + Vector3.new(2, 0, 3), steps) > 0 then
			skipped += 1
		else
			part(m, "Slab", size, cf, if (j + k) % 2 == 0 then COLOR.spillB else COLOR.spillA)
			kept += 1
		end
	end
	if kept == 0 then
		m:Destroy()
	else
		-- it hangs down the pit wall, below the rim and over the pit, by design (the world audit's opt-outs)
		m:SetAttribute("LF_AllowBury", true)
		m:SetAttribute("LF_AllowFloat", true)
		settle(m, frameAt(pit, angle, pit.apothem, 0))
	end
	return skipped
end

local function hole(parent: Instance, pit: Pit, p: PlotAt)
	local m = model(parent, "Hole")
	local base = frameAt(pit, p.angle + AT.hole.da * p.s, AT.hole.r, pit.rimY)
	local disc = part(m, "Hole", Vector3.new(0.12, 4.2, 4.2), base * CFrame.new(0, 0.06, 0) * CFrame.Angles(0, 0, math.rad(90)), COLOR.hole)
	disc.Shape = Enum.PartType.Cylinder
	for k = 0, 6 do
		local t = math.rad(k * 360 / 7 + 10)
		local w = 0.9 + ((k * 37) % 5) * 0.1
		local h = 0.6 + ((k * 53) % 4) * 0.1
		part(
			m,
			"Clod",
			Vector3.new(w, h, w * 0.9),
			base * CFrame.new(math.cos(t) * 2.5, h / 2, math.sin(t) * 2.5) * CFrame.Angles(0, t + k, 0),
			if k % 2 == 0 then COLOR.clod else COLOR.dirt2
		)
	end
	part(m, "Spoil", Vector3.new(2.2, 0.9, 1.8), base * CFrame.new(3.8 * p.s, 0.45, 0.8) * CFrame.Angles(0, math.rad(15 * p.s), 0), COLOR.dirt2, true)
	settle(m, base)
end

local function spill(parent: Instance, pit: Pit, p: PlotAt)
	local m = model(parent, "Spill")
	local top = pit.lipY + 0.1
	local deepest: Part? = nil
	for k, sl in SPILL do
		local u, w, d = sl[1] * p.s, sl[2], sl[3]
		local cf = frameAt(pit, p.angle, pit.apothem - 0.05, top - d / 2) * CFrame.new(u, 0, 0)
		local slab = part(m, "Slab", Vector3.new(w, d, 0.9), cf, if k % 2 == 0 then COLOR.spillB else COLOR.spillA)
		if not deepest or d > deepest.Size.Y then
			deepest = slab
		end
	end
	for _, l in LUMPS do
		local size = l[2] :: Vector3
		local cf = frameAt(pit, p.angle, pit.apothem + 1.0, pit.lipY + size.Y / 2) * CFrame.new((l[1] :: number) * p.s, 0, 0)
		part(m, "Lump", size, cf, COLOR.spillA)
	end
	-- dust rising up the wall from near the floor, in front of the deepest slab
	local slab = deepest :: Part
	local a = Instance.new("Attachment")
	a.Name = "Dust"
	a.Position = Vector3.new(0, (pit.floorY + 1.5) - slab.Position.Y, -1.8)
	a.Parent = slab
	emitter(a, "WallDust")
	-- it hangs down the pit wall, below the rim and over the pit, by design (the world audit's opt-outs)
	m:SetAttribute("LF_AllowBury", true)
	m:SetAttribute("LF_AllowFloat", true)
	settle(m, frameAt(pit, p.angle, pit.apothem, 0))
end

-- The mesh kit (v7) ---------------------------------------------------------------------------------------------------

type Kit = { [string]: Model }

-- The templates in ServerStorage.PropKit.PitKit, or nil when the kit is not there.
local function kitOf(): (Kit?, string?)
	local node: Instance? = game
	for _, name in PitDressing.KIT do
		node = node and node:FindFirstChild(name)
	end
	if not node then
		return nil, nil
	end
	local kit = {}
	for key, name in MESH do
		local m = node:FindFirstChild(name)
		assert(m and m:IsA("Model"), "PitDressing: " .. node:GetFullName() .. " has no model " .. name)
		kit[key] = m
	end
	return kit, node:GetFullName()
end

-- Stand-ins from the kit's data (PropKitData_PitKit): each mesh as a block with the mesh's centre and size, the way
-- PropKitSetup.fromAssets places the meshes (template at the identity, front -Z).
local function standIns(data: any): Kit
	local kit = {}
	for key, name in MESH do
		local p = data.props[name]
		assert(p, "PitDressing: the kit's data has no " .. name)
		local m = Instance.new("Model")
		m.Name = name
		for _, d in p.parts do
			local size = Vector3.new(d.size[1], d.size[2], d.size[3])
			local b = part(m, d.name, size, CFrame.new(d.centre[1], d.centre[2], d.centre[3]), Color3.fromRGB(d.color[1], d.color[2], d.color[3]))
			b.CastShadow = p.setup.shadow == true and math.max(size.X, size.Y, size.Z) >= 2
		end
		m.WorldPivot = CFrame.identity
		kit[key] = m
	end
	return kit
end

-- One piece: a clone of its template, its pivot at `pivot`, visual only. The template's shadows are kept (the kit's rule).
local function piece(parent: Instance, kit: Kit, key: string, name: string, pivot: CFrame): Model
	local m = kit[key]:Clone()
	m.Name = name
	for _, a in { "Kit", "PropKit", "FootprintX", "FootprintZ", "Height" } do
		m:SetAttribute(a, nil) -- PropKitSetup's template marks; other builders look for "Kit"
	end
	m:SetAttribute("Mesh", MESH[key])
	m:PivotTo(pivot)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
	m.Parent = parent
	return m
end

-- An attachment at `at` in the piece's pivot frame, upright, on the piece's part whose box centre is nearest.
local function attachAt(m: Model, name: string, at: Vector3): Attachment
	local world = m:GetPivot() * CFrame.new(at)
	local best: BasePart? = nil
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and (not best or (d.Position - world.Position).Magnitude < (best.Position - world.Position).Magnitude) then
			best = d
		end
	end
	local host = best :: BasePart
	local a = Instance.new("Attachment")
	a.Name = name
	a.CFrame = host.CFrame:ToObjectSpace(CFrame.new(world.Position))
	a.Parent = host
	return a
end

-- A template's box against its pivot: centre and size.
local function boxOf(template: Model): (CFrame, Vector3)
	local cf, size = template:GetBoundingBox()
	return template.WorldPivot:ToObjectSpace(cf), size
end

local function meshPlot(parent: Instance, pit: Pit, p: PlotAt, kit: Kit)
	for _, key in { "HeapBig", "HeapSmall", "Hole" } do
		local at = (AT :: any)[key:sub(1, 1):lower() .. key:sub(2)]
		local base = frameAt(pit, p.angle + at.da * p.s, at.r, pit.rimY)
		local m = piece(parent, kit, key, key, base * CFrame.new(PIVOT[key] * Vector3.new(p.s, 1, 1)))
		if key == "HeapBig" then
			local a = attachAt(m, "Pop", POP)
			emitter(a, "HeapClods")
			emitter(a, "HeapDust")
		elseif key == "Hole" then
			-- the mesh stays; only its pivot moves, to the bottom centre of its box (the world audit's rule). Nothing reads
			-- the pivot after this, and the hole has no attachments.
			local cf, size = m:GetBoundingBox()
			m.WorldPivot = cf * CFrame.new(0, -size.Y / 2, 0)
		end
	end
	local spillY = pit.lipY - SPILL_BELOW_LIP
	local m = piece(parent, kit, "Spill", "Spill", frameAt(pit, p.angle, pit.apothem + SPILL_OUT, spillY))
	emitter(attachAt(m, "Dust", DUST + Vector3.new(0, (pit.floorY + 1.5) - spillY, 0)), "WallDust")
	-- it hangs down the pit wall, below the rim and over the pit, by design (the world audit's opt-outs)
	m:SetAttribute("LF_AllowBury", true)
	m:SetAttribute("LF_AllowFloat", true)
end

-- The wall spill on a free side: the side's own template at its offset if its box, a stud longer at each end and 1.5 studs
-- deeper each way, meets no stair step (a stair's steps run along its side; the part version's margin); else the place
-- along the side with the most room, for the medium and then the narrow template; else none. Its top is flush with the
-- lip's top and its back on the wall face. Returns the template's key, or nil when nothing fits.
local function meshWall(parent: Instance, pit: Pit, angle: number, k: number, steps: OverlapParams, kit: Kit): string?
	local half = pit.apothem * math.tan(math.rad(180 / SIDES))
	local first = WALL_MESH[(k % #WALL_MESH) + 1]
	local function clear(key: string, u: number): CFrame?
		local cf, size = boxOf(kit[key])
		local pivot = frameAt(pit, angle, pit.apothem, pit.lipY - (cf.Y + size.Y / 2)) * CFrame.new(u, 0, 0)
		if #Workspace:GetPartBoundsInBox(pivot * cf, size + Vector3.new(2, 0, 3), steps) > 0 then
			return nil
		end
		return pivot
	end
	local function place(key: string, pivot: CFrame): string
		local m = piece(parent, kit, key, "WallSpill", pivot)
		m:SetAttribute("LF_AllowBury", true)
		m:SetAttribute("LF_AllowFloat", true)
		return key
	end
	local pivot = clear(first[1], first[2])
	if pivot then
		return place(first[1], pivot)
	end
	for _, key in { "Medium", "Narrow" } do
		local _, size = boxOf(kit[key])
		local reach = half - size.X / 2
		-- the longest run of clear offsets, in steps of a quarter stud; the piece goes in its middle
		local runs, run = {}, nil
		for u = -reach, reach + 1e-6, 0.25 do
			if clear(key, u) then
				run = run or { from = u, to = u }
				run.to = u
			elseif run then
				table.insert(runs, run)
				run = nil
			end
		end
		if run then
			table.insert(runs, run)
		end
		local best = nil
		for _, r in runs do
			if not best or r.to - r.from > best.to - best.from then
				best = r
			end
		end
		if best then
			return place(key, clear(key, (best.from + best.to) / 2) :: CFrame)
		end
	end
	return nil
end

function PitDressing.remove(world: Instance): boolean
	local surface = world:FindFirstChild("Surface")
	local f = surface and surface:FindFirstChild(PitDressing.FOLDER)
	if not f then
		return false
	end
	assert(f:GetAttribute("Generator") == "PitDressing", "PitDressing: World.Surface.PitDressing was not built by this module")
	f:Destroy()
	return true
end

function PitDressing.build(world: Instance, opts: { parts: boolean?, blocks: any? }?): string
	local o = opts or {}
	local pit = pitOf(world)
	local plots = plotsOf(world, pit)
	local kit: Kit?, source: string = nil, "parts"
	if o.blocks then
		kit, source = standIns(o.blocks), "stand-in: blocks from PropKitData_PitKit"
	elseif not o.parts then
		local found, at = kitOf()
		if found then
			kit, source = found, "meshes from " .. (at :: string)
		end
	end
	PitDressing.remove(world)
	local f = Instance.new("Folder")
	f.Name = PitDressing.FOLDER
	f:SetAttribute("Generator", "PitDressing")
	f:SetAttribute("Version", PitDressing.VERSION)
	f:SetAttribute("Source", source)
	for _, p in plots do
		local m = folder(f, p.name)
		if kit then
			meshPlot(m, pit, p, kit)
		else
			heapBig(m, pit, p)
			heapSmall(m, pit, p)
			hole(m, pit, p)
			spill(m, pit, p)
		end
	end
	-- the other sides: every 15 degrees from the first plot's angle, skipping the plots' own sides and the stairs' sides
	local stairs, stepParts = {}, {}
	for _, c in pit.rim:GetChildren() do
		if c:IsA("BasePart") and c.Name:match("^Stair%d+_Step%d+$") then
			table.insert(stepParts, c)
			if c.Name:match("_Step1$") then
				table.insert(stairs, angleOf(pit, c.Position))
			end
		end
	end
	local steps = OverlapParams.new()
	steps.FilterType = Enum.RaycastFilterType.Include
	steps.FilterDescendantsInstances = stepParts
	steps.RespectCanCollide = false
	local skipped = 0
	local kinds: { [string]: number } = { Wide = 0, Medium = 0, Narrow = 0, none = 0 }
	local walls = folder(f, "Walls")
	for k = 0, SIDES - 1 do
		local angle = plots[1].angle + k * 360 / SIDES
		local free = true
		for _, a in stairs do
			free = free and math.abs(wrap(a - angle)) > 5
		end
		for _, p in plots do
			free = free and math.abs(wrap(p.angle - angle)) > 5
		end
		if free and kit then
			local key = meshWall(walls, pit, angle, k, steps, kit) or "none"
			kinds[key] += 1
		elseif free then
			skipped += wallSpill(walls, pit, angle, k, steps)
		end
	end
	f.Parent = world:FindFirstChild("Surface")
	local parts, emitters = 0, 0
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
		elseif d:IsA("ParticleEmitter") then
			emitters += 1
		end
	end
	if kit then
		return string.format(
			"PitDressing %s (%s): %d plots, %d parts, %d emitters; wall spills %d wide, %d medium, %d narrow, %d sides left bare beside stairs",
			PitDressing.VERSION,
			source,
			#plots,
			parts,
			emitters,
			kinds.Wide,
			kinds.Medium,
			kinds.Narrow,
			kinds.none
		)
	end
	return string.format(
		"PitDressing %s (%s): %d plots, %d parts, %d emitters, %d wall slabs left out beside stairs",
		PitDressing.VERSION,
		source,
		#plots,
		parts,
		emitters,
		skipped
	)
end

-- Faults: anything that could touch gameplay. Notes: other parts a dressing part overlaps (to look at, not faults).
function PitDressing.check(world: Instance): ({ string }, { string })
	local lines, faults = {}, {}
	local surface = world:FindFirstChild("Surface")
	local f = surface and surface:FindFirstChild(PitDressing.FOLDER)
	if not f then
		table.insert(faults, "no World.Surface.PitDressing")
		return lines, faults
	end
	local pit = pitOf(world)
	local parts, emitters, rate, lowest = 0, 0, 0, math.huge
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") then
			parts += 1
			if not d.Anchored or d.CanCollide or d.CanQuery or d.CanTouch then
				table.insert(faults, d:GetFullName() .. " is not anchored and non-colliding")
			end
			if #CollectionService:GetTags(d) > 0 then
				table.insert(faults, d:GetFullName() .. " has tags")
			end
			local cf, h = d.CFrame, d.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local c = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
						lowest = math.min(lowest, c.Y)
						local r = Vector2.new(c.X - pit.centre.X, c.Z - pit.centre.Z).Magnitude
						if c.Y < pit.rimY - 0.05 and r < pit.apothem - 0.6 then
							table.insert(faults, d:GetFullName() .. " reaches into the pit's open space")
						end
					end
				end
			end
		elseif d:IsA("ParticleEmitter") then
			emitters += 1
			rate += d.Rate
		elseif d:IsA("SurfaceAppearance") and d.Parent and d.Parent:IsA("MeshPart") then
			-- the kit's stud image on a mesh (PropKitSetup's "Studs"): look only
		elseif not (d:IsA("Model") or d:IsA("Folder") or d:IsA("Attachment")) then
			table.insert(faults, d:GetFullName() .. " is a " .. d.ClassName)
		end
	end
	if lowest < pit.floorY + 2 then
		table.insert(faults, string.format("a part reaches y %.2f, within 2 studs of the pit floor (%.2f)", lowest, pit.floorY))
	end
	table.insert(
		lines,
		string.format(
			"PitDressing %s (%s): %d parts, %d emitters (%.2f particles/s in all), lowest point y %.2f (floor %.2f)",
			tostring(f:GetAttribute("Version")),
			tostring(f:GetAttribute("Source") or "parts"),
			parts,
			emitters,
			rate,
			lowest,
			pit.floorY
		)
	)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { f }
	local seen = {}
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") then
			for _, o in Workspace:GetPartBoundsInBox(d.CFrame, d.Size * 0.96, params) do
				local n = o.Name
				if not (n:match("^RimTop") or n:match("^Lip_") or n:match("^RimWall") or n == "TestFloor") then
					local key = d.Parent.Parent.Name .. "." .. d.Parent.Name .. "." .. d.Name .. " x " .. o:GetFullName()
					if not seen[key] then
						seen[key] = true
						table.insert(lines, "overlaps: " .. key)
					end
				end
			end
		end
	end
	return lines, faults
end

return PitDressing
