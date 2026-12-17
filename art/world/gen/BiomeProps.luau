--!strict
-- A biome's Blender prop kit in place of its block-built kit models (biome 1, Blossom Valley v2; art/world/props_stud).
-- Edit time only. Everything is driven by the biome's config, `B.props` (ConfigB01.props); while `use` is off this
-- module is not even required and the biome builds part for part as before.
--   BiomeProps.contracts(B, store?)      the import test: what the generator needs from the templates and does not
--                                        find. Run it right after the import; the build runs it too and stops on it
--   BiomeProps.config(B)                 B with the scales the kit's props are placed at
--   BiomeProps.kit(cfg, B, colors)       ReplicatedStorage.WorldKit.<key>: the templates, dressed for the generator
--   BiomeProps.lead(cfg, B, ctx, parent) the lead landmark and its light
--   BiomeProps.clash(a, b, tolerance)    do two units really meet? (WorldChecks.propOverlaps asks this)
--   BiomeProps.overlaps(root, tolerance) the kit's props against every other unit, thin ones too
--   BiomeProps.check(root, cfg, B)       the built biome against the config: number of faults, lines
--   BiomeProps.selfTest(root, cfg, B)    plants a fault per test and says whether it was seen
-- Why `clash`: a kit's prop is one mesh per colour, so a part's box is the box round every block of that colour (the
-- Great Blossom Tree's body: 94 x 44 x 54 studs) and boxes meet where props do not. BiomePropsCells.luau has every prop
-- as the solid boxes it was built from; a model made here carries its cells' name in the attribute PropSolids.
-- Frames: a template's front is -Z and it sits at the identity, its pivot on the ground under its middle (the lead:
-- under its trunk). Kit.frame's +Z faces the pit, so a prop placed with yaw 180 faces the pit; the lead, the shrine and
-- the bamboo are modelled with their pit side at +Z and take no turn, as the block-built ones.
-- Status: run in Studio 2026-12-17 by the props chat, in a throwaway copy of the world place (b01swap/README.md has the
-- results); not yet run in the world place.

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)
local Cells = require(script.Parent.BiomePropsCells) :: any

local BiomeProps = {}

BiomeProps.PARAMS = {
	sizeTolerance = 0.05, -- studs a template may measure from its cells (PropKitSetup's own limit for a mesh)
	placeTolerance = 0.01, -- studs a placed prop may stand from where the config puts it
}

type Solid = { cf: CFrame, half: Vector3, reach: number, soft: boolean }

-- ------------------------------------------------------------------------------------------------------- templates

-- The folder the set-up templates are kept in (`B.props.store`: a service, then folders), or nil and what is missing.
local function findStore(P: any): (Instance?, string?)
	local at: Instance = game:GetService(P.store[1])
	for i = 2, #P.store do
		local child = at:FindFirstChild(P.store[i])
		if not child then
			return nil, `{at:GetFullName()} has no '{P.store[i]}': make the templates first (PropKitSetup.fromAssets, b01swap/README.md)`
		end
		at = child
	end
	return at, nil
end

-- The box of a template's meshes, in the template's own frame.
local function meshBox(m: Instance): (Vector3, Vector3, number)
	local lo, hi, n = Vector3.one * math.huge, Vector3.one * -math.huge, 0
	for _, p in m:GetChildren() do
		if p:IsA("MeshPart") then
			lo, hi, n = lo:Min(p.Position - p.Size / 2), hi:Max(p.Position + p.Size / 2), n + 1
		end
	end
	return lo, hi, n
end

local function cellBox(name: string): (Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, c in Cells[name] do
		local at, half = Vector3.new(c[1], c[2], c[3]), Vector3.new(c[4], c[5], c[6]) / 2
		lo, hi = lo:Min(at - half), hi:Max(at + half)
	end
	return lo, hi
end

function BiomeProps.contracts(B: any, store: Instance?): { string }
	local P = B.props
	local faults: { string } = {}
	local from = store
	if not from then
		local found, why = findStore(P)
		if not found then
			return { why :: string }
		end
		from = found
	end
	local templates: { [string]: Instance } = {}
	local names = table.clone(P.kit)
	table.insert(names, P.lead.template)
	for _, name in names do
		local t = (from :: Instance):FindFirstChild(name)
		if not (t and t:IsA("Model")) then
			table.insert(faults, `no template '{name}'`)
			continue
		end
		templates[name] = t
		if not Cells[name] then
			table.insert(faults, `{name}: BiomePropsCells has no cells for it (run make_cells.py)`)
			continue
		end
		local lo, hi, n = meshBox(t)
		local wantLo, wantHi = cellBox(name)
		local off = math.max((lo - wantLo).Magnitude, (hi - wantHi).Magnitude)
		if n == 0 then
			table.insert(faults, `{name}: no meshes in it`)
		elseif off > BiomeProps.PARAMS.sizeTolerance then
			table.insert(faults, string.format("%s: its box is %.2f studs off its cells: another build, or not at the identity (run make_cells.py on the build that was imported)", name, off))
		end
		if (t:GetPivot().Position).Magnitude > BiomeProps.PARAMS.placeTolerance then
			table.insert(faults, `{name}: its pivot is not at the origin`)
		end
		for _, p in t:GetChildren() do
			if p:IsA("MeshPart") and p.MeshId == "" then
				table.insert(faults, `{name}: {p.Name} has no mesh id`)
			end
		end
	end
	-- the names the generator looks for (Biome01.north: the giant lantern's `Light`)
	for name, map in P.parts do
		for new, old in map do
			local t = templates[name]
			local part = t and t:FindFirstChild(old)
			if t and not (part and part:IsA("BasePart")) then
				table.insert(faults, `{name}: no part '{old}', which the generator needs as '{new}'`)
			elseif not t and not table.find(P.kit, name) then
				table.insert(faults, `props.parts names '{name}', which is not in props.kit`)
			end
		end
	end
	local pairNames = {}
	for _, pair in P.meets do
		table.insert(pairNames, pair[1])
		table.insert(pairNames, pair[2])
	end
	for listName, list in { hanging = P.hanging, scaleOne = P.scaleOne, meets = pairNames } do
		for _, name in list do
			if not table.find(P.kit, name) then
				table.insert(faults, `props.{listName} names '{name}', which is not in props.kit`)
			end
		end
	end
	for group, moves in P.moves do
		for name in moves do
			local n = 0
			for _, item in B.groups[group] or {} do
				n += if item[1] == name then 1 else 0
			end
			if n ~= 1 then
				table.insert(faults, `props.moves: '{name}' stands {n} times in the group '{group}', not once`)
			end
		end
	end
	-- every part of the lead has its element for the sight tests, and every element its part
	local lead = templates[P.lead.template]
	if lead then
		local seen: { [string]: boolean } = {}
		for _, p in lead:GetChildren() do
			if p:IsA("MeshPart") then
				local key = tostring(p:GetAttribute("ColourKey"))
				seen[key] = true
				if not P.lead.elements[key] then
					table.insert(faults, `{lead.Name}: props.lead.elements has no element for its colour '{key}'`)
				end
			end
		end
		for key in P.lead.elements do
			if not seen[key] then
				table.insert(faults, `{lead.Name}: no part of the colour '{key}' (props.lead.elements)`)
			end
		end
	end
	return faults
end

-- The templates' folder; stops with every fault named when a contract is broken.
local function need(B: any): Instance
	local faults = BiomeProps.contracts(B)
	assert(#faults == 0, `biome {B.name}: the prop kit does not fit the generator: {table.concat(faults, "; ")}`)
	return (findStore(B.props)) :: Instance
end

-- ----------------------------------------------------------------------------------------------------------- build

-- The config the biome is built from: the props in `scaleOne` are placed at their modelled size in every group, and
-- `moves` puts single props of a group clear of their neighbours. The lead stands at props.lead.out.
function BiomeProps.config(B: any): any
	local P = B.props
	local out = table.clone(B)
	out.groups = {}
	for name, list in B.groups do
		local copy = {}
		for i, item in list do
			copy[i] = table.clone(item)
			if table.find(P.scaleOne, item[1]) then
				copy[i][5] = 1
			end
			local to = P.moves[name] and P.moves[name][item[1]]
			if to then
				copy[i][2], copy[i][3] = to[1], to[2]
			end
		end
		out.groups[name] = copy
	end
	out.lead = table.clone(B.lead)
	out.lead.out = P.lead.out
	return out
end

local function dressed(template: Instance, B: any): Model
	local m = template:Clone() :: Model
	m:SetAttribute("Biome", B.name)
	m:SetAttribute("PropSolids", template.Name)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CastShadow = false -- nothing in a biome casts a shadow (the templates' setup is the hub's, where big props do)
		end
	end
	return m
end

function BiomeProps.kit(cfg: any, B: any, colors: any): Folder
	local P = B.props
	local store = need(B)
	local blocks = table.clone(B.kit)
	for _, name in P.kit do
		blocks[name] = nil
	end
	local folder = Art.buildKit(cfg, B.key, blocks, colors, B.name)
	for _, name in P.kit do
		local m = dressed(store:FindFirstChild(name) :: Instance, B)
		for new, old in P.parts[name] or {} do
			(m:FindFirstChild(old) :: Instance).Name = new
		end
		if table.find(P.hanging, name) then
			for _, p in m:GetChildren() do
				if p:IsA("BasePart") then
					p:SetAttribute("Element", "hanging")
				end
			end
		end
		m.Parent = folder
	end
	for _, pair in P.meets do
		(folder:FindFirstChild(pair[1]) :: Instance):SetAttribute("PropMeets", pair[2])
	end
	return folder
end

function BiomeProps.lead(cfg: any, B: any, ctx: any, parent: Instance)
	local T, L = B.lead, B.props.lead
	local m = dressed(need(B):FindFirstChild(L.template) :: Instance, B)
	m:SetAttribute("Landmark", "lead")
	-- as the block-built lead: the middle of its box lies over the next terrace, so the audit would read it as buried
	m:SetAttribute("LF_AllowBury", true)
	-- the template's own light is left out: the light comes from the config, as every landmark's does
	local anchor = m:FindFirstChild("LightAnchor")
	if anchor then
		anchor:Destroy()
	end
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") then
			local key = tostring(p:GetAttribute("ColourKey"))
			p:SetAttribute("Element", L.elements[key])
			if table.find(L.compass, key) then
				p:SetAttribute("Direction", L.direction)
			end
		end
	end
	m:PivotTo(Kit.frame(cfg, T.angle, T.out, ctx.L.terraces[T.terrace].floor)) -- no turn: its +Z is its pit side
	m.Parent = parent
	local base = Kit.frame(cfg, T.angle, T.out, ctx.L.bottom) -- T.light.at is a band height
	local bulb = Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, T.light.out), T.light, ctx.colors.glow, ctx.colors.glowNeon)
	bulb.Name = "LeadLight"
	bulb.Transparency = 1 -- it hangs in the open in front of this tree's crown; the block-built crown hid it
end

-- ---------------------------------------------------------------------------------------------------------- solids

-- What a unit is made of: the cells of every prop of a kit in it, and the box of every other visible part.
local function solidsOf(unit: Instance): { Solid }
	local list: { Solid } = {}
	local function add(cf: CFrame, size: Vector3, soft: boolean)
		table.insert(list, { cf = cf, half = size / 2, reach = size.Magnitude / 2, soft = soft })
	end
	local function walk(inst: Instance)
		local name = inst:GetAttribute("PropSolids")
		if inst:IsA("Model") and typeof(name) == "string" then
			local pivot, scale = inst:GetPivot(), inst:GetScale()
			for _, c in Cells[name] do
				add(pivot * CFrame.new(c[1] * scale, c[2] * scale, c[3] * scale), Vector3.new(c[4], c[5], c[6]) * scale, c[7] == 1)
			end
			return
		end
		if inst:IsA("BasePart") and inst.Transparency < 1 and inst:GetAttribute("LF_AllowOverlap") ~= true then
			add(inst.CFrame, inst.Size, inst:GetAttribute("Foliage") == true)
		end
		for _, c in inst:GetChildren() do
			walk(c)
		end
	end
	walk(unit)
	return list
end

-- Do two boxes sink into each other by more than `tolerance` along every axis that could part them?
local function sink(a: Solid, b: Solid, tolerance: number): boolean
	local between = b.cf.Position - a.cf.Position
	if between.Magnitude >= a.reach + b.reach then
		return false
	end
	local axesA = { a.cf.XVector, a.cf.YVector, a.cf.ZVector }
	local axesB = { b.cf.XVector, b.cf.YVector, b.cf.ZVector }
	local function parted(axis: Vector3): boolean
		if axis.Magnitude < 1e-4 then
			return false
		end
		local n = axis.Unit
		local ra = math.abs(axesA[1]:Dot(n)) * a.half.X + math.abs(axesA[2]:Dot(n)) * a.half.Y + math.abs(axesA[3]:Dot(n)) * a.half.Z
		local rb = math.abs(axesB[1]:Dot(n)) * b.half.X + math.abs(axesB[2]:Dot(n)) * b.half.Y + math.abs(axesB[3]:Dot(n)) * b.half.Z
		return math.abs(between:Dot(n)) >= ra + rb - tolerance
	end
	for i = 1, 3 do
		if parted(axesA[i]) or parted(axesB[i]) then
			return false
		end
	end
	for i = 1, 3 do
		for j = 1, 3 do
			if parted(axesA[i]:Cross(axesB[j])) then
				return false
			end
		end
	end
	return true
end

-- A unit's prop name when the whole unit is one prop of a kit.
local function propName(unit: Instance): string?
	local name = unit:GetAttribute("PropSolids")
	return if typeof(name) == "string" then name else nil
end

-- Do two units meet? Foliage may stand in foliage, and two props of `props.meets` stand in each other on purpose (the
-- attribute PropMeets). Compared block by block, not by the meshes' boxes.
function BiomeProps.clash(a: Instance, b: Instance, tolerance: number): boolean
	local na, nb = propName(a), propName(b)
	if na and nb and (a:GetAttribute("PropMeets") == nb or b:GetAttribute("PropMeets") == na) then
		return false
	end
	local sa, sb = solidsOf(a), solidsOf(b)
	for _, x in sa do
		for _, y in sb do
			if not (x.soft and y.soft) and sink(x, y, tolerance) then
				return true
			end
		end
	end
	return false
end

-- ---------------------------------------------------------------------------------------------------------- checks

-- The props of a kit under `root` (a hanging lantern is inside its cluster's model).
local function propsIn(root: Instance): { Model }
	local list = {}
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and propName(d) then
			table.insert(list, d)
		end
	end
	return list
end

-- The kit's props against every other unit, block by block: WorldChecks.propOverlaps leaves out parts thinner than
-- twice its tolerance, and the stepping stones, the flower patch and the pond are made of such parts. Returns the pairs.
function BiomeProps.overlaps(root: Instance, tolerance: number): { string }
	local units: { { unit: Model, at: Vector3, reach: number, kit: boolean } } = {}
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and not (d.Parent :: Instance):IsA("Model") and d:GetAttribute("LF_AllowOverlap") ~= true then
			local cf, size = d:GetBoundingBox()
			table.insert(units, { unit = d, at = cf.Position, reach = size.Magnitude / 2, kit = propName(d) ~= nil or #propsIn(d) > 0 })
		end
	end
	local hits = {}
	for i, a in units do
		for j = i + 1, #units do
			local b = units[j]
			if (a.kit or b.kit) and (a.at - b.at).Magnitude < a.reach + b.reach and BiomeProps.clash(a.unit, b.unit, tolerance) then
				table.insert(hits, `{(a.unit.Parent :: Instance).Name}.{a.unit.Name} x {(b.unit.Parent :: Instance).Name}.{b.unit.Name}`)
			end
		end
	end
	return hits
end

function BiomeProps.check(root: Instance, cfg: any, B: any): (number, { string })
	local P = B.props
	if not (P and P.use) then
		return 0, { "props off" }
	end
	local PR = BiomeProps.PARAMS
	local faults: { string } = {}
	local function fault(text: string)
		table.insert(faults, text)
	end
	for _, f in BiomeProps.contracts(B) do
		fault(f)
	end
	local props = propsIn(root)
	local store = findStore(P)
	local counts: { [string]: number } = {}
	for _, m in props do
		local name = propName(m) :: string
		counts[name] = (counts[name] or 0) + 1
		if math.abs(m:GetScale() - 1) > 1e-3 then
			fault(string.format("%s is at scale %.2f", m:GetFullName(), m:GetScale()))
		end
		if m:GetPivot().UpVector.Y < 0.9999 then
			fault(`{m:GetFullName()} does not stand upright`)
		end
		local template = store and store:FindFirstChild(name)
		local _, _, have = meshBox(m)
		local _, _, want = meshBox(template or m)
		if have ~= want then
			fault(`{m:GetFullName()} has {have} meshes of {want}`)
		end
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and (not p.Anchored or p.CanCollide or p.CanTouch) then
				fault(`{p:GetFullName()} is loose, collides or takes touches`)
			end
			if p:IsA("BasePart") and p.CastShadow then
				fault(`{p:GetFullName()} casts a shadow`)
			end
		end
	end
	for _, pair in BiomeProps.overlaps(root, P.tolerance) do
		fault(`{pair} stand in each other`)
	end
	-- nothing block-built is left of a prop that is swapped
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and not propName(d) and table.find(P.kit, tostring(d:GetAttribute("Kit"))) then
			fault(`{d:GetFullName()} is still block-built`)
		end
	end
	-- every group holds what the config lists, where it says
	local C = BiomeProps.config(B)
	local bottom = cfg.ORIGIN.Y - cfg.SURFACE_THICKNESS - B.index * cfg.BIOME_HEIGHT
	local folder = root:FindFirstChild("Props")
	for n, place in C.placements do
		local name = string.format("%02d_%s_%d", n, place[1], place[2])
		local group = folder and folder:FindFirstChild(name)
		local list = C.groups[place[1]]
		local here = if group then group:GetChildren() else {}
		if #here ~= #list then
			fault(`group {name} has {#here} props of {#list}`)
			continue
		end
		for _, item in list do
			local at = Kit.at(cfg, place[2], place[3] + item[3], bottom - cfg.ORIGIN.Y + B.terraces[place[4]].floor, item[2])
			local found = false
			for _, m in here do
				if m:IsA("Model") and m.Name == item[1] and (m:GetPivot().Position - at).Magnitude < PR.placeTolerance then
					found = true
				end
			end
			if not found then
				fault(`group {name}: no {item[1]} where the config puts it`)
			end
		end
	end
	-- the lead: on its terrace at its ring, unturned, out of the dig hole and under the ceiling
	local heroes = root:FindFirstChild("Heroes")
	local lead = heroes and heroes:FindFirstChild(P.lead.template)
	if lead and lead:IsA("Model") and propName(lead) then
		local T = C.lead
		local want = Kit.frame(cfg, T.angle, T.out, bottom - cfg.ORIGIN.Y + B.terraces[T.terrace].floor)
		local pivot = lead:GetPivot()
		if (pivot.Position - want.Position).Magnitude > PR.placeTolerance or pivot.ZVector:Dot(want.ZVector) < 0.9999 then
			fault(`{lead.Name} does not stand at its frame (angle {T.angle}, ring {T.out}, its +Z to the pit)`)
		end
		local ring, top = math.huge, -math.huge
		local lowest, ledge = math.huge, 0 -- the lead's lowest corner over a higher terrace, above that terrace's floor
		for _, s in solidsOf(lead) do
			for _, x in { -1, 1 } do
				for _, z in { -1, 1 } do
					local corner = s.cf * Vector3.new(x * s.half.X, s.half.Y, z * s.half.Z) - cfg.ORIGIN
					local away = Vector2.new(corner.X, corner.Z).Magnitude
					ring = math.min(ring, away)
					top = math.max(top, corner.Y + cfg.ORIGIN.Y - bottom)
					for i = T.terrace + 1, #B.terraces do
						local over = corner.Y - 2 * s.half.Y + cfg.ORIGIN.Y - bottom - B.terraces[i].floor
						if away > B.terraces[i].inner and over < lowest then
							lowest, ledge = over, i
						end
					end
				end
			end
		end
		if lowest < P.lead.overLedge then
			fault(string.format("%s has a block %.2f studs over terrace %d's floor, past its lip (at least %g)", lead.Name, lowest, ledge, P.lead.overLedge))
		end
		if ring < cfg.PIT_RADIUS then
			fault(string.format("%s reaches in to ring %.1f, over the dig hole (%d)", lead.Name, ring, cfg.PIT_RADIUS))
		end
		if top > cfg.BIOME_HEIGHT - cfg.TRANSITION_HEIGHT then
			fault(string.format("%s reaches band %.1f, into the ceiling (%d)", lead.Name, top, cfg.BIOME_HEIGHT - cfg.TRANSITION_HEIGHT))
		end
		for _, p in lead:GetChildren() do
			if p:IsA("BasePart") and p:GetAttribute("Element") == nil then
				fault(`{lead.Name}.{p.Name} has no Element`)
			end
		end
	else
		fault(`Heroes has no {P.lead.template} of the kit`)
	end
	-- the generator's lights shine in the open, not inside a prop
	local lights = root:FindFirstChild("Lights")
	for _, name in P.lights do
		local bulb = lights and lights:FindFirstChild(name)
		if not (bulb and bulb:IsA("BasePart") and bulb:FindFirstChildWhichIsA("PointLight")) then
			fault(`Lights has no {name}`)
			continue
		end
		for _, m in props do
			for _, s in solidsOf(m) do
				local q = s.cf:PointToObjectSpace(bulb.Position)
				if math.abs(q.X) < s.half.X and math.abs(q.Y) < s.half.Y and math.abs(q.Z) < s.half.Z then
					fault(`{name} is inside {m:GetFullName()}`)
					break
				end
			end
		end
	end
	for _, name in P.hanging do
		for _, m in props do
			if propName(m) == name then
				for _, p in m:GetChildren() do
					if p:IsA("BasePart") and p:GetAttribute("Element") ~= "hanging" then
						fault(`{p:GetFullName()} is not tagged hanging`)
					end
				end
			end
		end
	end
	local names = {}
	for name, n in counts do
		table.insert(names, `{name} {n}`)
	end
	table.sort(names)
	for _, name in P.kit do
		if not counts[name] then
			fault(`{name} is in props.kit and nowhere in the biome`)
		end
	end
	local lines = { `{#props} props of the kit ({table.concat(names, ", ")}); faults {#faults}` }
	for i, f in faults do
		if i > 12 then
			table.insert(lines, `... and {#faults - 12} more`)
			break
		end
		table.insert(lines, f)
	end
	return #faults, lines
end

-- Plants one fault per test and reports whether it was seen; everything planted is taken away again.
function BiomeProps.selfTest(root: Instance, cfg: any, B: any): { string }
	local P = B.props
	local lines = {}
	local function verdict(name: string, good: boolean)
		table.insert(lines, `{if good then "FOUND" else "MISSED"} {name}`)
	end
	local function any(list: { string }, text: string): boolean
		for _, l in list do
			if string.find(l, text, 1, true) then
				return true
			end
		end
		return false
	end
	-- the import test, on copies of the templates
	local store = findStore(P) :: Instance
	for name, map in P.parts do
		for new, old in map do
			local copy = store:Clone()
			;((copy:FindFirstChild(name) :: Instance):FindFirstChild(old) :: Instance).Name = "PLANTED"
			verdict(`an import without {old}`, any(BiomeProps.contracts(B, copy), `no part '{old}'`))
			copy:Destroy()
		end
	end
	do
		local copy = store:Clone();
		(copy:FindFirstChild(P.lead.template) :: Instance):Destroy()
		local part = (copy:FindFirstChild(P.kit[1]) :: Instance):FindFirstChildWhichIsA("MeshPart") :: MeshPart
		part.Size += Vector3.new(0, 4, 0)
		local faults = BiomeProps.contracts(B, copy)
		verdict("an import without the lead", any(faults, `no template '{P.lead.template}'`))
		verdict("a template of another build", any(faults, `{P.kit[1]}: its box`))
		copy:Destroy()
	end
	-- the block-by-block test beside the lead: a prop in its trunk, and one inside its meshes' boxes but in the air
	local lead = (root:FindFirstChild("Heroes") :: Instance):FindFirstChild(P.lead.template) :: Model
	local probe = dressed(store:FindFirstChild(P.test.probe) :: Instance, B)
	probe:PivotTo(lead:GetPivot() * CFrame.new(P.test.inTrunk))
	verdict("a prop inside the lead's trunk", BiomeProps.clash(lead, probe, P.tolerance))
	probe:PivotTo(lead:GetPivot() * CFrame.new(P.test.inAir))
	verdict("(as clear) a prop in the air inside the lead's mesh boxes", not BiomeProps.clash(lead, probe, P.tolerance))
	probe:Destroy()
	-- the built biome
	local before = (BiomeProps.check(root, cfg, B))
	local lights = root:FindFirstChild("Lights") :: Instance
	local bulb = lights:FindFirstChild(P.lights[1]) :: BasePart
	local was = bulb.CFrame
	bulb.CFrame = lead:GetPivot() * CFrame.new(P.test.inTrunk + Vector3.yAxis)
	local _, litLines = BiomeProps.check(root, cfg, B)
	verdict(`{P.lights[1]} inside the lead`, any(litLines, `{P.lights[1]} is inside`))
	bulb.CFrame = was
	-- the lead at the block-built lead's ring: its low lantern over the next terrace's lip
	local T = BiomeProps.config(B).lead
	local leadHome = lead:GetPivot()
	lead:PivotTo(leadHome * CFrame.new(0, 0, T.out - B.lead.out))
	local _, lipLines = BiomeProps.check(root, cfg, B)
	verdict("a block of the lead low over the next terrace's lip", any(lipLines, "past its lip"))
	lead:PivotTo(leadHome)
	local group = ((root:FindFirstChild("Props") :: Instance):FindFirstChild(string.format("%02d_%s_%d", 1, B.placements[1][1], B.placements[1][2])) :: Instance)
	local member = group:FindFirstChildWhichIsA("Model") :: Model
	local home = member:GetPivot()
	local caster = member:FindFirstChildWhichIsA("MeshPart", true) :: MeshPart
	caster.CastShadow = true
	local _, shadowLines = BiomeProps.check(root, cfg, B)
	verdict("a part that casts a shadow", any(shadowLines, "casts a shadow"))
	caster.CastShadow = false
	member:ScaleTo(0.8)
	local _, smallLines = BiomeProps.check(root, cfg, B)
	verdict("a prop at scale 0.8", any(smallLines, "is at scale 0.80"))
	member:ScaleTo(1)
	member:PivotTo(home * CFrame.new(1, 0, 0))
	local _, movedLines = BiomeProps.check(root, cfg, B)
	verdict("a prop a stud off its place", any(movedLines, "where the config puts it"))
	member:PivotTo(home)
	local thin: Model? = nil
	for _, m in propsIn(root) do
		if propName(m) == P.test.thin then
			thin = m
		end
	end
	assert(thin, `selfTest: no {P.test.thin} in the biome`)
	local thinHome = thin:GetPivot()
	thin:PivotTo(member:GetPivot())
	verdict(`a thin prop ({P.test.thin}) in another`, #BiomeProps.overlaps(root, P.tolerance) > 0)
	thin:PivotTo(thinHome)
	verdict("(as clean) the biome after the test as before it", (BiomeProps.check(root, cfg, B)) == before)
	return lines
end

return BiomeProps
