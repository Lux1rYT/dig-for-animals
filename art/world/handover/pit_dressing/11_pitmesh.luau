-- 11_pitmesh: PitDressing v6 -> v7.1 (the mesh kit), made by make_pitmesh_chunk.py. World chat, 2026-12-18.
-- Edits the ModuleScript TARGET; asserts the checksums before and after. Running it again reports 'already v7.1'.
local TARGET = TARGET or game:GetService("ServerStorage").WorldGen.PitDressing
local function ck(s) local k = 0 for i = 1, #s do k = (k * 31 + string.byte(s, i)) % 2147483647 end return #s, k end
local src = (TARGET.Source :: string):gsub("\r\n", "\n")
local l0, k0 = ck(src)
if l0 == 32129 and k0 == 781085962 then return "PitDressing already v7.1 (32129/781085962)" end
assert(l0 == 21663 and k0 == 466460595, string.format("PitDressing is not the v6 this chunk expects: %d/%d", l0, k0))
local function swap(o, n)
	local at = string.find(src, o, 1, true)
	assert(at and not string.find(src, o, at + 1, true), "a hunk's old text is not there exactly once")
	src = string.sub(src, 1, at - 1) .. n .. string.sub(src, at + #o)
end
swap([==[
-- Visual only: every part is Anchored, with CanCollide, CanQuery and CanTouch off. No scripts and no tags. Nothing sits on or
-- under the pit floor (the floor break, throws, catches and walks never meet it), and raycasts pass through all of it.
-- Edit time only: PitDressing.build(world) replaces its own folder (World.Surface.PitDressing); PitDressing.check(world)
-- returns lines and faults; PitDressing.remove(world) removes the folder. `world` is Workspace.World.

local CollectionService = game:GetService("CollectionService")
]==], [==[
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
]==])
swap([==[

PitDressing.FOLDER = "PitDressing"
PitDressing.VERSION = "v6 2026-12-18"

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
]==], [==[

PitDressing.FOLDER = "PitDressing"
PitDressing.VERSION = "v7.1 2026-12-18"
PitDressing.KIT = { "ServerStorage", "PropKit", "PitKit" } -- the props chat's mesh kit, set up by PropKitSetup (kit "PitKit")

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
]==])
swap([==[
	{ 3.4, Vector3.new(2.2, 0.7, 1.6) },
}

local function seq(points: { { number } }): NumberSequence
]==], [==[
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
]==])
swap([==[
end

function PitDressing.remove(world: Instance): boolean
	local surface = world:FindFirstChild("Surface")
]==], [==[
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
]==])
swap([==[
end

function PitDressing.build(world: Instance): string
	local pit = pitOf(world)
	local plots = plotsOf(world, pit)
	PitDressing.remove(world)
	local f = Instance.new("Folder")
]==], [==[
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
]==])
swap([==[
	f:SetAttribute("Generator", "PitDressing")
	f:SetAttribute("Version", PitDressing.VERSION)
	for _, p in plots do
		local m = folder(f, p.name)
		heapBig(m, pit, p)
		heapSmall(m, pit, p)
		hole(m, pit, p)
		spill(m, pit, p)
	end
	-- the other sides: every 15 degrees from the first plot's angle, skipping the plots' own sides and the stairs' sides
]==], [==[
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
]==])
swap([==[
	steps.RespectCanCollide = false
	local skipped = 0
	local walls = folder(f, "Walls")
	for k = 0, 23 do
		local angle = plots[1].angle + k * 15
		local free = true
		for _, a in stairs do
]==], [==[
	steps.RespectCanCollide = false
	local skipped = 0
	local kinds: { [string]: number } = { Wide = 0, Medium = 0, Narrow = 0, none = 0 }
	local walls = folder(f, "Walls")
	for k = 0, SIDES - 1 do
		local angle = plots[1].angle + k * 360 / SIDES
		local free = true
		for _, a in stairs do
]==])
swap([==[
			free = free and math.abs(wrap(p.angle - angle)) > 5
		end
		if free then
			skipped += wallSpill(walls, pit, angle, k, steps)
		end
]==], [==[
			free = free and math.abs(wrap(p.angle - angle)) > 5
		end
		if free and kit then
			local key = meshWall(walls, pit, angle, k, steps, kit) or "none"
			kinds[key] += 1
		elseif free then
			skipped += wallSpill(walls, pit, angle, k, steps)
		end
]==])
swap([==[
		end
	end
	return string.format(
		"PitDressing %s: %d plots, %d parts, %d emitters, %d wall slabs left out beside stairs",
		PitDressing.VERSION,
		#plots,
		parts,
]==], [==[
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
]==])
swap([==[
			emitters += 1
			rate += d.Rate
		elseif not (d:IsA("Model") or d:IsA("Folder") or d:IsA("Attachment")) then
			table.insert(faults, d:GetFullName() .. " is a " .. d.ClassName)
]==], [==[
			emitters += 1
			rate += d.Rate
		elseif d:IsA("SurfaceAppearance") and d.Parent and d.Parent:IsA("MeshPart") then
			-- the kit's stud image on a mesh (PropKitSetup's "Studs"): look only
		elseif not (d:IsA("Model") or d:IsA("Folder") or d:IsA("Attachment")) then
			table.insert(faults, d:GetFullName() .. " is a " .. d.ClassName)
]==])
swap([==[
		lines,
		string.format(
			"PitDressing %s: %d parts, %d emitters (%.2f particles/s in all), lowest point y %.2f (floor %.2f)",
			tostring(f:GetAttribute("Version")),
			parts,
			emitters,
]==], [==[
		lines,
		string.format(
			"PitDressing %s (%s): %d parts, %d emitters (%.2f particles/s in all), lowest point y %.2f (floor %.2f)",
			tostring(f:GetAttribute("Version")),
			tostring(f:GetAttribute("Source") or "parts"),
			parts,
			emitters,
]==])
local l1, k1 = ck(src)
assert(l1 == 32129 and k1 == 781085962, string.format("PitDressing after the hunks is %d/%d, want 32129/781085962", l1, k1))
TARGET.Source = src
return "PitDressing v7.1 written (32129/781085962) to " .. TARGET:GetFullName()
