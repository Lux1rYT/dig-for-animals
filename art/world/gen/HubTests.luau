--!strict
-- Test helpers for the greybox hubs (CP1; edit time only, never gameplay). They collect the checks that were first run
-- as loose snippets, so the round and the square hub are measured by the same code:
--   HubTests.build      builds a hub into a parent, tags its ground for the toolkit's audit
--   HubTests.check      part counts, dig volume, unanchored, auditWorld, overlaps between groups, masts against
--                       stairways and the lip, stalls against plot paths, the tower's legs against the ground,
--                       Layout.faults, plots identical, mobile budget: one line of text
--   HubTests.snapshot / HubTests.diff   every part as a text row, to compare a rebuilt hub with an earlier one
--   HubTests.mapSight   how much of the Dig Tower's biome map can be seen from each plot's spawn or rim point
--   HubTests.routes     turns computed routes (research/square_pit_numbers.py) into world points for the play-mode walker
--   HubTests.stands     the modelled stands (Config.Hub.stands) on a hub built with them (run in Studio 2026-12-01)
-- The numbers in PARAMS are test settings (eye heights, sample grids, thresholds), not world dimensions.
-- Status: run in Studio 2026-11-29 (CP1, reference image 12).
-- v2 (2026-11-29, after the claim check of CP1 v4): `overlaps` could not see decor (a spatial query skips parts
-- whose CanQuery is off, and the kit switches it off on all decor), so it only found another group's collidable
-- parts; it now makes the hub answer queries for the test and confirms every candidate pair with an exact box test.
-- New: stallsInPaths, towerFooting and Layout.faults in the check line (nothing compared stalls with plot paths or
-- the tower's legs with the stairways before). Run in Studio 2026-11-29.
-- v2b (2026-11-30, after the re-check of CP1 v5): `mastsNearStairs` could not see a stairway (its box stopped at the
-- rim and the steps lie below it); it now reaches down, and `mastStairGap` gives the distance in plan. `overlaps`
-- tells pairs apart by part, not by name. Run in Studio 2026-11-30.
-- v2c (2026-11-30, after the final check of CP1 v6): `mastsNearStairs` counts masts, not mast-and-part pairs.
-- Run in Studio 2026-11-30.
-- v2d (2026-11-30, after the check of the v7 stairway change): `pathsOnStairs` (a plot path's stripe over a stair
-- step; found with 8 plots, where no check compared plot paths with stairways). Run in Studio 2026-11-30.
-- v2e (2026-12-01, the stand swap): `stands` (new); `mapSight` lets its rays through invisible parts (Transparency 1:
-- collision boxes, markers, anchors hide nothing; the generated hub's numbers did not change); `stallsInPaths` names
-- the station, not the part's parent (a stand's boxes sit one level deeper). Run in Studio 2026-12-01 on hub copies.
-- v2f (2026-12-01, Max: "Scoped exception"): `check` leaves the modelled stands out of the unique-mesh rule when
-- Config.Hub.stands.uniqueMeshException is on (the rest of the hub is still held to it).

local CollectionService = game:GetService("CollectionService")

local Kit = require(script.Parent.Kit)
local Layout = require(script.Parent.Layout)
local Surface = require(script.Parent.SurfaceBlockout)
local Checks = require(script.Parent.Checks)
local World = require(script.Parent.LihFolkWorld) :: any

local HubTests = {}

HubTests.PARAMS = {
	overlapShrink = 0.1, -- studs taken off a part before the overlap query, so touching faces do not count
	mastMargin = 1, -- studs added to a mast's footprint when testing it against stairways and the lip
	mastReach = 40, -- the mast test box reaches this far below the mast's foot (stair steps lie below the rim)
	auditMaxUnits = 2000,
	identicalTolerance = 0.01, -- studs: plots may differ by this much and still count as identical
	headHeight = 4.5, -- eye of a standing R15 character above the ground
	cameraBack = 12, -- the default follow camera: this far behind the head ...
	cameraUp = 4, -- ... and this far above it
	sampleU = { -0.8, -0.4, 0, 0.4, 0.8 }, -- sample points across a sign face (share of half its width)
	sampleV = { -0.6, 0, 0.6 }, -- and up it (share of half its height)
	sampleProud = 0.05, -- studs in front of the face
	clearShare = 0.9, -- a row is clear when at least this share of one face is in line of sight ...
	clearAngle = 60, -- ... and that face is at most this many degrees off-axis
	hitTolerance = 0.3, -- a ray that ends this close to its sample point counts as seen
	rimOut = 12, -- the rim point: this far out from the pit wall, on the plot path's line
	footInset = 0.5, -- a tower leg's foot is probed at its centre and this far in from each corner
	footReach = 24, -- studs a foot probe looks down
	footGap = 0.25, -- a foot point has ground when something walkable is within this far under it
	standTolerance = 0.01, -- studs: heights the stand check compares (marker bottom, icon centre, nothing below the grass)
	npcHeight = 5, -- the attendant's body over its marker (an R15 character), tested against the stand's collision boxes
	standFloat = 0.25, -- studs: a stand whose lowest point is higher than this above the grass floats (LihFolkWorld's floatTol)
	passInvisible = 8, -- mapSight: a sight ray passes through at most this many invisible parts (Transparency 1)
	uniqueMeshShare = 0.5, -- the toolkit's unique-mesh rule (LihFolkWorld.budgetReport), re-applied without the stands
}

-- Runs `fn` with every part of the hub answering spatial queries and rays (decor has CanQuery off), then sets the
-- parts back, also when `fn` fails.
local function withQuery<T...>(root: Instance, fn: () -> T...): T...
	local restore = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not d.CanQuery then
			d.CanQuery = true
			table.insert(restore, d)
		end
	end
	local result = table.pack(pcall(fn))
	for _, d in restore do
		d.CanQuery = false
	end
	if not result[1] then
		error(result[2], 0)
	end
	return table.unpack(result, 2, result.n)
end

-- Do two boxes share volume? Exact for box parts (separating-axis test on their 15 axes); `shrink` studs come off
-- every side of `a` first, so faces that only touch do not count. Wedges and round parts are taken as their boxes.
local function boxesOverlap(a: BasePart, b: BasePart, shrink: number): boolean
	local ca, cb = a.CFrame, b.CFrame
	local ha, hb = a.Size / 2 - Vector3.new(shrink, shrink, shrink), b.Size / 2
	local axesA = { ca.XVector, ca.YVector, ca.ZVector }
	local axesB = { cb.XVector, cb.YVector, cb.ZVector }
	local between = cb.Position - ca.Position
	local function separated(axis: Vector3): boolean
		if axis.Magnitude < 1e-6 then
			return false
		end
		local n = axis.Unit
		local ra = math.abs(axesA[1]:Dot(n)) * ha.X + math.abs(axesA[2]:Dot(n)) * ha.Y + math.abs(axesA[3]:Dot(n)) * ha.Z
		local rb = math.abs(axesB[1]:Dot(n)) * hb.X + math.abs(axesB[2]:Dot(n)) * hb.Y + math.abs(axesB[3]:Dot(n)) * hb.Z
		return math.abs(between:Dot(n)) >= ra + rb
	end
	for _, axis in axesA do
		if separated(axis) then
			return false
		end
	end
	for _, axis in axesB do
		if separated(axis) then
			return false
		end
	end
	for _, x in axesA do
		for _, y in axesB do
			if separated(x:Cross(y)) then
				return false
			end
		end
	end
	return true
end

-- Builds a hub, parents it and tags its walkable ground LF_Ground (the toolkit's audit needs that).
function HubTests.build(cfg: any, name: string, parent: Instance, strip: { any }?): Folder
	local root = Surface.build(cfg, name, strip)
	root:SetAttribute("Origin", cfg.ORIGIN)
	root.Parent = parent
	task.wait()
	for _, folderName in { "Ground", "PitRim", "PlotPaths", "Boundary" } do
		local folder = root:FindFirstChild(folderName)
		if folder then
			for _, d in folder:GetDescendants() do
				if d:IsA("BasePart") and not d:FindFirstAncestor("Masts") then
					CollectionService:AddTag(d, "LF_Ground")
				end
			end
		end
	end
	local plots = root:FindFirstChild("Plots")
	if plots then
		for _, plot in plots:GetChildren() do
			local grass = plot:FindFirstChild("Grass")
			if grass then
				CollectionService:AddTag(grass, "LF_Ground")
			end
		end
	end
	return root
end

local function groupsOf(root: Instance): { [string]: Instance }
	local groups: { [string]: Instance } = {}
	local tower = root:FindFirstChild("DigTower", true)
	if tower then
		groups.tower = tower
	end
	local rim = root:FindFirstChild("PitRim")
	local masts = rim and rim:FindFirstChild("Masts")
	if masts then
		groups.masts = masts
	end
	for _, folderName in { "Stations", "Plots" } do
		local folder = root:FindFirstChild(folderName)
		if folder then
			for _, child in folder:GetChildren() do
				groups[child.Name] = child
			end
		end
	end
	return groups
end

-- Every part of one group (the tower, each stall, each plot, the masts) against every part of every other group,
-- decor included: the hub answers queries for the test (v2). The spatial query finds candidates; the exact box test
-- decides. A pair of parts is listed once, whichever group it is found from (v2b: pairs are told apart by part, not
-- by name, so two posts of one stall that both meet something count as two).
function HubTests.overlaps(root: Instance): { string }
	local P = HubTests.PARAMS
	local groups = groupsOf(root)
	local isGroup: { [Instance]: boolean } = {}
	for _, g in groups do
		isGroup[g] = true
	end
	return withQuery(root, function(): { string }
		local hits = {}
		local seen: { [BasePart]: { [BasePart]: boolean } } = {} -- by part, not by name: a stall has four parts named Post
		for gname, g in groups do
			local params = OverlapParams.new()
			params.FilterType = Enum.RaycastFilterType.Include
			local others = {}
			for oname, o in groups do
				if oname ~= gname then
					table.insert(others, o)
				end
			end
			params.FilterDescendantsInstances = others
			for _, p in g:GetDescendants() do
				if p:IsA("BasePart") then
					for _, q in workspace:GetPartBoundsInBox(p.CFrame, p.Size - Vector3.new(P.overlapShrink, P.overlapShrink, P.overlapShrink), params) do
						local known = (seen[p] and seen[p][q]) or (seen[q] and seen[q][p])
						if not known and boxesOverlap(p, q, P.overlapShrink / 2) then
							seen[p] = seen[p] or {}
							seen[p][q] = true
							local a = `{g.Name}/{p.Name}`
							local owner: Instance = q
							while not isGroup[owner] and owner.Parent and owner.Parent ~= root do
								owner = owner.Parent :: Instance
							end
							local b = `{owner.Name}/{q.Name}`
							table.insert(hits, if a < b then `{a} x {b}` else `{b} x {a}`)
						end
					end
				end
			end
		end
		table.sort(hits)
		return hits
	end)
end

-- Collidable parts of any stall whose footprint reaches into a plot path (v2; the exact box test in plan, on the
-- path's own part stretched up to head height). Returns the count and the pairs.
function HubTests.stallsInPaths(root: Instance): (number, { string })
	local P = HubTests.PARAMS
	local paths, stations = root:FindFirstChild("PlotPaths"), root:FindFirstChild("Stations")
	local count, list = 0, {}
	if not (paths and stations) then
		return count, list
	end
	local probe = Instance.new("Part") -- never parented: only its CFrame and Size are read
	for _, path in paths:GetChildren() do
		if path:IsA("BasePart") and string.match(path.Name, "^Path%d+$") then
			probe.Size = Vector3.new(path.Size.X, P.headHeight * 2, path.Size.Z)
			probe.CFrame = path.CFrame * CFrame.new(0, P.headHeight, 0)
			for _, q in stations:GetDescendants() do
				if q:IsA("BasePart") and q.CanCollide and boxesOverlap(probe, q, P.overlapShrink / 2) then
					count += 1
					if #list < 12 then
						-- named by its station (a stand's boxes sit one level deeper, in the stand model)
						local owner: Instance = q
						while owner.Parent and owner.Parent ~= stations do
							owner = owner.Parent :: Instance
						end
						table.insert(list, `{owner.Name}/{q.Name} in {path.Name}`)
					end
				end
			end
		end
	end
	probe:Destroy()
	table.sort(list)
	return count, list
end

-- Plot path stripes that run over a stair step, in plan (v2d). A stripe is the band in the plot's colour that runs
-- from the gate across the rim to the lip; over a stairway it hangs in the air, and the path's walker steps off the
-- rim there. Returns the count and which stripe is over which step (the first step found for each).
function HubTests.pathsOnStairs(root: Instance): (number, { string })
	local P = HubTests.PARAMS
	local paths = root:FindFirstChild("PlotPaths")
	local rim = root:FindFirstChild("PitRim")
	local count, list = 0, {}
	if not (paths and rim) then
		return count, list
	end
	local steps = {}
	for _, d in rim:GetDescendants() do
		if d:IsA("BasePart") and string.find(d.Name, "^Stair") then
			table.insert(steps, d)
		end
	end
	local probe = Instance.new("Part") -- never parented
	for _, stripe in paths:GetChildren() do
		if stripe:IsA("BasePart") and string.match(stripe.Name, "^PathStripe%d+$") then
			probe.Size = Vector3.new(stripe.Size.X, 1000, stripe.Size.Z)
			for _, step in steps do
				probe.CFrame = CFrame.new(stripe.Position.X, step.Position.Y, stripe.Position.Z) * stripe.CFrame.Rotation
				if boxesOverlap(probe, step, P.overlapShrink / 2) then
					count += 1
					table.insert(list, `{stripe.Name} over {step.Name}`)
					break
				end
			end
		end
	end
	probe:Destroy()
	table.sort(list)
	return count, list
end

-- Does every leg of the Dig Tower stand on the ground? Each leg's foot is probed at five points (its centre and
-- near its corners) with a ray straight down against the hub's ground and rim. Returns the number of foot points
-- probed, the number with nothing walkable right under them, and what those are over instead (with the drop).
function HubTests.towerFooting(root: Instance): (number, number, { string })
	local P = HubTests.PARAMS
	local tower = root:FindFirstChild("DigTower", true)
	local targets = {}
	for _, name in { "Ground", "PitRim" } do
		local folder = root:FindFirstChild(name)
		if folder then
			table.insert(targets, folder)
		end
	end
	local probed, bare, over = 0, 0, {}
	if not tower then
		return probed, bare, over
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = targets
	local seen: { [string]: boolean } = {}
	for _, leg in tower:GetChildren() do
		if leg:IsA("BasePart") and leg.Name == "Leg" then
			local s = leg.Size / 2
			local spots = { Vector3.new(0, -s.Y, 0) }
			for _, x in { -1, 1 } do
				for _, z in { -1, 1 } do
					table.insert(spots, Vector3.new(x * (s.X - P.footInset), -s.Y, z * (s.Z - P.footInset)))
				end
			end
			for _, spot in spots do
				local foot = leg.CFrame * spot
				probed += 1
				local hit = workspace:Raycast(foot + Vector3.new(0, 1, 0), Vector3.new(0, -(P.footReach + 1), 0), params)
				local drop = if hit then foot.Y - hit.Position.Y else math.huge
				if drop > P.footGap then
					bare += 1
					local what = if hit then string.format("%s %.1f studs below", hit.Instance.Name, drop) else "nothing"
					if not seen[what] then
						seen[what] = true
						table.insert(over, what)
					end
				end
			end
		end
	end
	table.sort(over)
	return probed, bare, over
end

-- How many masts stand too close to a stair step or the lip: the mast's footprint is grown by mastMargin / 2 on
-- every side (a box, so off a corner it reaches 1.4 times as far: the count can take in a step up to 0.71 studs
-- away, never miss one nearer than 0.5). v2b (2026-11-30): the test box used to keep the mast's own height (the rim
-- upward), and every stair step lies below the rim, so it could never find a stairway, only the lip. The box now
-- reaches mastReach below the mast's foot, and the exact box test decides. v2c: a mast is counted once, however
-- many steps it meets (v2b counted mast-and-part pairs, so one mast over two steps printed 2).
function HubTests.mastsNearStairs(root: Instance): number
	local P = HubTests.PARAMS
	local rim = root:FindFirstChild("PitRim")
	local masts = rim and rim:FindFirstChild("Masts")
	if not (rim and masts) then
		return 0
	end
	local targets = {}
	for _, d in rim:GetDescendants() do
		if d:IsA("BasePart") and (string.find(d.Name, "Stair") or string.find(d.Name, "^Lip")) then
			table.insert(targets, d)
		end
	end
	local probe = Instance.new("Part") -- never parented: only its CFrame and Size are read
	local count = 0
	for _, m in masts:GetChildren() do
		if m:IsA("BasePart") and string.match(m.Name, "^Mast%d+$") then
			probe.Size = Vector3.new(m.Size.X + P.mastMargin, m.Size.Y + P.mastReach, m.Size.Z + P.mastMargin)
			probe.CFrame = m.CFrame * CFrame.new(0, -P.mastReach / 2, 0)
			for _, target in targets do
				if boxesOverlap(probe, target, 0) then
					count += 1
					break
				end
			end
		end
	end
	probe:Destroy()
	return count
end

-- The smallest distance in plan between a mast's footprint and a stair step, in studs (0 when they meet). A
-- measure to go with mastsNearStairs: it says how much room there is, not only whether the margin is kept.
function HubTests.mastStairGap(root: Instance): number
	local rim = root:FindFirstChild("PitRim")
	local masts = rim and rim:FindFirstChild("Masts")
	local best = math.huge
	if not (rim and masts) then
		return best
	end
	local function corners(p: BasePart): { Vector3 }
		local s = p.Size / 2
		local list = {}
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				local c = p.CFrame * Vector3.new(x * s.X, 0, z * s.Z)
				table.insert(list, Vector3.new(c.X, 0, c.Z))
			end
		end
		return { list[1], list[2], list[4], list[3] } -- in order round the rectangle
	end
	local function pointToSegment(q: Vector3, a: Vector3, b: Vector3): number
		local ab = b - a
		local t = if ab.Magnitude > 0 then math.clamp((q - a):Dot(ab) / ab:Dot(ab), 0, 1) else 0
		return (a + ab * t - q).Magnitude
	end
	local steps = {}
	for _, d in rim:GetDescendants() do
		if d:IsA("BasePart") and string.find(d.Name, "Stair") then
			table.insert(steps, d)
		end
	end
	local probe = Instance.new("Part") -- never parented
	for _, m in masts:GetChildren() do
		if m:IsA("BasePart") and string.match(m.Name, "^Mast%d+$") then
			local mc = corners(m)
			probe.Size = Vector3.new(m.Size.X, 1000, m.Size.Z)
			for _, d in steps do
				-- do the two footprints overlap in plan? (the mast's footprint as a tall box at the step's height)
				probe.CFrame = CFrame.new(m.Position.X, d.Position.Y, m.Position.Z) * m.CFrame.Rotation
				if boxesOverlap(probe, d, 0) then
					best = 0
				else
					local dc = corners(d)
					for i = 1, 4 do
						for j = 1, 4 do
							best = math.min(best, pointToSegment(mc[i], dc[j], dc[j % 4 + 1]), pointToSegment(dc[j], mc[i], mc[i % 4 + 1]))
						end
					end
				end
			end
		end
	end
	probe:Destroy()
	return best
end

-- Are all plots the same model (same parts, sizes and places relative to each plot's pivot)?
function HubTests.plotsIdentical(root: Instance): (boolean, number)
	local P = HubTests.PARAMS
	local plots = root:FindFirstChild("Plots")
	local ref: { any }? = nil
	local same, worst = true, 0
	if not plots then
		return false, 0
	end
	for _, plot in plots:GetChildren() do
		if plot:IsA("Model") then
			local pivot = plot:GetPivot()
			local rows = {}
			for _, d in plot:GetDescendants() do
				if d:IsA("BasePart") then
					table.insert(rows, { key = d.Name .. "|" .. d.ClassName, size = d.Size, rel = pivot:ToObjectSpace(d.CFrame) })
				end
			end
			table.sort(rows, function(a, b)
				if a.key ~= b.key then
					return a.key < b.key
				end
				return a.rel.Position.Magnitude < b.rel.Position.Magnitude
			end)
			if not ref then
				ref = rows
			elseif #rows ~= #ref then
				same = false
			else
				for i, r in rows do
					local q = ref[i]
					local d = math.max((r.size - q.size).Magnitude, (r.rel.Position - q.rel.Position).Magnitude)
					worst = math.max(worst, d)
					if r.key ~= q.key or d > P.identicalTolerance then
						same = false
					end
				end
			end
		end
	end
	return same, worst
end

-- The scoped exception for the modelled stands (Config.Hub.stands.uniqueMeshException, Max 2026-12-01): the toolkit's
-- unique-mesh rule is applied again to the hub's MeshParts outside the stands only (a stand is a Model whose Kit
-- attribute is "stand", as StandSetup's templates are), and its warning replaced by that result. Returns the
-- warnings and a note for the check line ("" when the exception is off or the stands are off).
local function standMeshException(root: Instance, cfg: any, warnings: { string }): ({ string }, string)
	local St = cfg.Hub and cfg.Hub.stands
	if not (St and St.use and St.uniqueMeshException) then
		return warnings, ""
	end
	local parts, standParts = 0, 0
	local ids: { [string]: boolean } = {}
	for _, d in root:GetDescendants() do
		if d:IsA("MeshPart") then
			local inStand = false
			local node = d.Parent
			while node and node ~= root do
				if node:IsA("Model") and node:GetAttribute("Kit") == "stand" then
					inStand = true
					break
				end
				node = node.Parent
			end
			if inStand then
				standParts += 1
			else
				parts += 1
				ids[d.MeshId] = true
			end
		end
	end
	local unique = 0
	for _ in ids do
		unique += 1
	end
	local kept = {}
	for _, w in warnings do
		if not string.find(w, "unique meshes for", 1, true) then
			table.insert(kept, w)
		end
	end
	if parts > 0 and unique > parts * HubTests.PARAMS.uniqueMeshShare then
		table.insert(kept, string.format("%d unique meshes for %d MeshParts outside the modelled stands: reuse 3-5 base meshes per prop type", unique, parts))
	end
	return kept, string.format(" (the unique-mesh rule leaves out the %d MeshParts of the modelled stands: Hub.stands.uniqueMeshException)", standParts)
end

-- All automatic checks on one hub, as one line.
function HubTests.check(root: Instance, cfg: any): string
	local P = HubTests.PARAMS
	local budget = World.budgetReport(root, "mobile")
	local budgetWarnings, budgetNote = standMeshException(root, cfg, budget.warnings)
	local issues = World.auditWorld(root, { maxUnits = P.auditMaxUnits })
	local kinds: { [string]: number } = {}
	for _, issue in issues do
		kinds[tostring(issue.kind)] = (kinds[tostring(issue.kind)] or 0) + 1
	end
	local kindList = {}
	for k, n in kinds do
		table.insert(kindList, `{k} {n}`)
	end
	local hits = HubTests.overlaps(root)
	local same, worst = HubTests.plotsIdentical(root)
	local inside, insideList = Checks.digVolume(root, cfg)
	local unanchored = Checks.unanchored(root)
	local inPaths, inPathsList = HubTests.stallsInPaths(root)
	local probed, bare, over = HubTests.towerFooting(root)
	local onStairs, onStairsList = HubTests.pathsOnStairs(root)
	local faults = Layout.faults(cfg)
	local function listed(items: { string }, limit: number): string
		return if #items > 0 then " [" .. string.sub(table.concat(items, "; "), 1, limit) .. "]" else ""
	end
	return string.format(
		"%s: %d parts, %d instances; dig volume %d%s; unanchored %d; auditWorld (whole hub) %d%s; overlaps between groups, decor included %d%s; masts within %.1f of a stairway or the lip %d (the nearest stair step is %.2f studs from a mast in plan); stall parts in a plot path %d%s; plot path stripes over a stairway %d%s; tower foot points without ground %d of %d%s; layout faults %d%s; plots identical %s (largest difference %.4f); budget warnings %s",
		root.Name, budget.parts, budget.instances, inside, listed(insideList, 700), unanchored,
		#issues, listed(kindList, 300), #hits, listed(hits, 900),
		P.mastMargin / 2, HubTests.mastsNearStairs(root), HubTests.mastStairGap(root), inPaths, listed(inPathsList, 500), onStairs, listed(onStairsList, 300), bare, probed, listed(over, 300), #faults, listed(faults, 500),
		tostring(same), worst, (if #budgetWarnings == 0 then "none" else table.concat(budgetWarnings, " | ")) .. budgetNote)
end

-- The modelled stands (Config.Hub.stands), on a hub built with them on. For every station of a stand kind: exactly one
-- stand, a direct child named as the config says, with no mark meshes left in it and no generated Platform or Sign
-- beside it; nothing of the station below the grass; one attendant's marker, its bottom npcLift above the grass, with
-- an attendant's body over it clear of the stand's Collide_ boxes; words on every board the stand has a socket for,
-- saying what the config says; the icon's centre Hub.icon.height above the grass. Returns the number of faults and
-- one line per stand station, plus a fault when fewer stations of a stand kind are found than the config lists (a hub
-- built with the stands off, the wrong root) and one for each kinds key that matches no station (such as "Sell1"). The attendant's body is tested
-- against the stand's Collide_ boxes only, not its meshes (those have no collision; measure a new spot in Studio with
-- precise shapes on a copy, as done for the ring on 2026-12-01).
function HubTests.stands(root: Instance, cfg: any): (number, { string })
	local P = HubTests.PARAMS
	local St = cfg.Hub.stands
	if not (St and St.use) then
		return 0, { "stands off" }
	end
	local stations = root:FindFirstChild("Stations")
	if not stations then
		return 1, { "the stands are on but " .. root:GetFullName() .. " has no Stations folder" }
	end
	local expected = 0
	local matched: { [string]: boolean } = {}
	for _, s in cfg.Stations do
		local key = (string.gsub(s.id, "%d+$", ""))
		if St.kinds[key] then
			expected += 1
			matched[key] = true
		end
	end
	local unmatched = {}
	for key in St.kinds do
		if not matched[key] then
			table.insert(unmatched, key)
		end
	end
	local checked = 0
	local ground, tol = cfg.ORIGIN.Y, P.standTolerance
	local slots: { [string]: any } = {}
	for _, s in cfg.Stations do
		slots[s.id] = s
	end
	-- the lowest point of a part's box above the grass
	local function low(p: BasePart): number
		local c, h = p.CFrame, p.Size / 2
		return c.Position.Y - (math.abs(c.XVector.Y) * h.X + math.abs(c.YVector.Y) * h.Y + math.abs(c.ZVector.Y) * h.Z) - ground
	end
	local function lowest(inst: Instance): number
		local m = math.huge
		for _, d in inst:GetDescendants() do
			if d:IsA("BasePart") then
				m = math.min(m, low(d))
			end
		end
		return m
	end
	local faults, lines = 0, {}
	for _, st in stations:GetChildren() do
		local id = st:GetAttribute("StationId")
		local kind = if type(id) == "string" then St.kinds[(string.gsub(id, "%d+$", ""))] else nil
		if kind then
			checked += 1
			local bad = {}
			local stands, npcs = {}, {}
			for _, c in st:GetChildren() do
				if c:IsA("Model") and c.Name == kind.model then
					table.insert(stands, c)
				elseif c:IsA("BasePart") and c.Name == "NpcMarker" then
					table.insert(npcs, c)
				end
			end
			if #stands ~= 1 then
				table.insert(bad, `{#stands} {kind.model}`)
			end
			for _, name in { "Platform", "Sign" } do
				if st:FindFirstChild(name) then
					table.insert(bad, "a generated " .. name .. " is left")
				end
			end
			local stand: Model? = stands[1]
			local standLow = if stand then lowest(stand) else 0
			local stationLow = lowest(st)
			if stationLow < -tol or standLow < -tol then
				table.insert(bad, "below the grass")
			end
			-- the toolkit's floating test sees the station as one unit, whose lowest point is the marker on the grass:
			-- a stand hovering inside its station would pass it, so the stand's own lowest point is held here
			if standLow > P.standFloat then
				table.insert(bad, string.format("the stand floats %.3f above the grass", standLow))
			end
			if stand then
				for _, d in stand:GetDescendants() do
					if d:IsA("MeshPart") and string.match(d.Name, "_Mark[OF]$") then
						table.insert(bad, "mark " .. d.Name)
					end
				end
			end
			if #npcs ~= 1 then
				table.insert(bad, `{#npcs} NpcMarker`)
			end
			local npc: BasePart? = npcs[1]
			if npc then
				if math.abs(low(npc) - St.npcLift) > tol then
					table.insert(bad, string.format("NpcMarker bottom %.3f", low(npc)))
				end
				local body = Instance.new("Part")
				body.Size = Vector3.new(npc.Size.X, P.npcHeight, npc.Size.Z)
				body.CFrame = npc.CFrame * CFrame.new(0, (P.npcHeight - npc.Size.Y) / 2, 0)
				for _, c in (if stand then stand:GetChildren() else {}) do
					if c:IsA("BasePart") and string.match(c.Name, "^Collide_") and boxesOverlap(body, c, P.overlapShrink) then
						table.insert(bad, "the attendant stands in " .. c.Name)
					end
				end
				body:Destroy()
			end
			local standRoot = stand and stand:FindFirstChild("Root")
			-- Task C (Hub.stands.cleanup): a cleaned stand's cut carriers and its line carrier are checked below instead
			local Cl = St.cleanup
			local K = if Cl and Cl.use then Cl.kinds[kind.model] else nil
			local skip: { [string]: boolean } = {}
			if K then
				for _, name in K.cut or {} do
					skip[name] = true
				end
				if K.line then
					skip[K.line] = true
				end
			end
			for _, b in St.boards do
				if standRoot and standRoot:FindFirstChild(b[2]) and not skip[b[1]] then
					local carrier = st:FindFirstChild(b[1])
					local gui = carrier and carrier:FindFirstChild("Sign_" .. b[4])
					local label = gui and gui:FindFirstChild("Label")
					local want = slots[id :: string] and slots[id :: string][b[5]]
					if not (label and label:IsA("TextLabel") and label.Text == want) then
						table.insert(bad, `no words "{tostring(want)}" on {b[1]}`)
					end
				end
			end
			if K then
				local slot = slots[id :: string]
				if not st:GetAttribute("Cleaned") then
					table.insert(bad, "not cleaned")
				end
				for _, name in { "PromptZonePath", "PromptZonePit" } do
					if st:FindFirstChild(name) then
						table.insert(bad, "a ground pad is left: " .. name)
					end
				end
				for name in skip do
					if name ~= K.line and st:FindFirstChild(name) then
						table.insert(bad, name .. " is left")
					end
				end
				local anchors = {}
				for _, c in st:GetChildren() do
					if c.Name == "PromptAnchor" then
						table.insert(anchors, c)
					end
				end
				local a = anchors[1]
				if K.prompt then
					if #anchors ~= 1 or not a:IsA("BasePart") then
						table.insert(bad, `{#anchors} PromptAnchor`)
					elseif not (CollectionService:HasTag(a, "StationPrompt") and a:GetAttribute("StationId") == id and a:GetAttribute("Reach") == Cl.reach and a.Transparency == 1 and not a.CanCollide and a:FindFirstChild("PromptPoint")) then
						table.insert(bad, "the PromptAnchor lacks its tag, StationId, Reach, PromptPoint or is seen or solid")
					elseif math.abs(low(a) + a.Size.Y / 2 - Cl.anchorUp) > tol then
						table.insert(bad, string.format("PromptAnchor centre %.3f above the grass", low(a) + a.Size.Y / 2))
					end
				elseif #anchors > 0 then
					table.insert(bad, "a PromptAnchor on a stand without a prompt")
				end
				for _, w in K.walls or {} do
					local wall = stand and stand:FindFirstChild(w[1])
					if not (wall and wall:IsA("BasePart") and wall.CanCollide and wall.Transparency == 1) then
						table.insert(bad, "no solid unseen " .. w[1])
					end
				end
				for _, c in K.covers or {} do
					if not st:FindFirstChild(c[1]) then
						table.insert(bad, "no " .. c[1])
					end
				end
				-- the StandSign words: the name board's title (upper case, as StandSign writes it) and the line
				local function words(part: Instance?, path: { string }): string?
					local node: Instance? = part and part:FindFirstChild("StandSign_Front")
					for _, n in path do
						node = node and node:FindFirstChild(n)
					end
					return if node and node:IsA("TextLabel") then node.Text else nil
				end
				if K.nameBoard then
					local want = string.upper(slot and slot.title or "?")
					if words(st:FindFirstChild("NameBoard"), { "Title", "Face", "Text" }) ~= want then
						table.insert(bad, `no name board "{want}"`)
					end
				end
				if K.line then
					local want = slot and slot.line or "?"
					if words(st:FindFirstChild(K.line), { "Line", "Text" }) ~= want then
						table.insert(bad, `no line "{want}" on {K.line}`)
					end
				end
			end
			local anchor = st:FindFirstChild("IconAnchor")
			local gui = anchor and anchor:FindFirstChild("Icon")
			local iconAt = if anchor and anchor:IsA("BasePart") and gui and gui:IsA("BillboardGui") then anchor.Position.Y + gui.StudsOffsetWorldSpace.Y - ground else nil
			if not iconAt then
				table.insert(bad, "no icon")
			elseif math.abs(iconAt - cfg.Hub.icon.height) > tol then
				table.insert(bad, string.format("icon centre %.3f", iconAt))
			end
			faults += #bad
			table.insert(lines, string.format("%s: %s; lowest %.3f (stand) and %.3f (station) above the grass; icon centre %s; %s", st.Name, kind.model, standLow, stationLow,
				if iconAt then string.format("%.2f", iconAt) else "-", if #bad == 0 then "ok" else table.concat(bad, ", ")))
		end
	end
	local Cl = St.cleanup
	if Cl and Cl.use then
		for _, st in stations:GetChildren() do
			local id = st:GetAttribute("StationId")
			if type(id) == "string" and Cl.remove[id] then
				faults += 1
				table.insert(lines, st.Name .. ": removed by Hub.stands.cleanup but still here")
			end
		end
	end
	table.sort(lines)
	if checked ~= expected then
		faults += 1
		table.insert(lines, string.format("%d stand stations found, the config lists %d", checked, expected))
	end
	if #unmatched > 0 then
		table.sort(unmatched)
		faults += #unmatched
		table.insert(lines, "Hub.stands.kinds keys that match no station (a kind is the id without its trailing digits): " .. table.concat(unmatched, ", "))
	end
	return faults, lines
end

-- Every part as one text row (path under the root, size, position, orientation, class, transparency), sorted.
-- A zero is always written without a sign: a saved and reloaded part can come back with -0 for 0.
function HubTests.snapshot(root: Instance): { string }
	local function n3(x: number): string
		local s = string.format("%.3f", x)
		return if s == "-0.000" then "0.000" else s
	end
	local function n2(x: number): string
		local s = string.format("%.2f", x)
		return if s == "-0.00" then "0.00" else s
	end
	local rows = {}
	local prefix = #root:GetFullName() + 2
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			local p, s = d.Position, d.Size
			local rx, ry, rz = d.CFrame:ToOrientation()
			table.insert(rows, string.format("%s|%s,%s,%s|%s,%s,%s|%s,%s,%s|%s|%s", string.sub(d:GetFullName(), prefix), n3(s.X), n3(s.Y), n3(s.Z), n3(p.X), n3(p.Y), n3(p.Z),
				n2(math.deg(rx)), n2(math.deg(ry)), n2(math.deg(rz)), d.ClassName, n2(d.Transparency)))
		end
	end
	table.sort(rows)
	return rows
end

-- Rows written before the snapshot dropped the sign of a zero: the same rows with "-0.00" turned into "0.00".
function HubTests.normalise(rows: { string }): { string }
	local out = {}
	for i, r in rows do
		out[i] = (string.gsub(r, "%-(0%.0+)([,|])", "%1%2"))
	end
	table.sort(out)
	return out
end

-- Rows in `now` that are not in `before` plus rows in `before` that are gone, and a few examples.
function HubTests.diff(now: { string }, before: { string }): (number, { string })
	local count: { [string]: number } = {}
	for _, r in before do
		count[r] = (count[r] or 0) + 1
	end
	local differences, sample = 0, {}
	for _, r in now do
		if count[r] and count[r] > 0 then
			count[r] -= 1
		else
			differences += 1
			if #sample < 3 then
				table.insert(sample, "new " .. r)
			end
		end
	end
	for r, n in count do
		if n > 0 then
			differences += n
			if #sample < 6 then
				table.insert(sample, "gone " .. r)
			end
		end
	end
	return differences, sample
end

-- The biome map on the Dig Tower from each plot. `where` is "spawn" (the plot's spawn pad) or "rim" (the rim end of
-- the plot's path). Two eyes per place: the head, and the follow camera behind and above it. Every part of the hub is
-- in the rays (decor is made to answer rays for the test and set back afterwards). Returns lines of text.
function HubTests.mapSight(root: Instance, cfg: any, where: string): { string }
	local P = HubTests.PARAMS
	local S = cfg.Surface
	local L = Layout.surface(cfg)
	local tower = root:FindFirstChild("DigTower", true)
	assert(tower, "the hub has no DigTower")
	return withQuery(root, function(): { string }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { root }
	local bands: { [string]: { any } } = {}
	local order = {}
	for _, p in tower:GetDescendants() do
		if p:IsA("BasePart") and p:GetAttribute("Element") == "towersign" then
			local band = string.gsub(p.Name, "_[LR]$", "")
			if not bands[band] then
				bands[band] = {}
				table.insert(order, band)
			end
			for _, g in p:GetChildren() do
				if g:IsA("SurfaceGui") then
					table.insert(bands[band], { part = p, face = g.Face })
				end
			end
		end
	end
	local function samples(part: BasePart, face: Enum.NormalId): ({ Vector3 }, Vector3)
		local n = Vector3.FromNormalId(face)
		local s = part.Size
		local u, w
		if face == Enum.NormalId.Front or face == Enum.NormalId.Back then
			u, w = Vector3.xAxis, s.X
		else
			u, w = Vector3.zAxis, s.Z
		end
		local list = {}
		for _, a in P.sampleU do
			for _, b in P.sampleV do
				table.insert(list, part.CFrame * (n * s / 2 + n * P.sampleProud + u * (a * w / 2) + Vector3.yAxis * (b * s.Y / 2)))
			end
		end
		return list, part.CFrame:VectorToWorldSpace(n)
	end
	-- a sight ray goes on through invisible parts (Transparency 1: collision boxes, markers, anchors), which hide nothing
	local function castVisible(from: Vector3, dir: Vector3): RaycastResult?
		local start, left = from, dir
		for _ = 1, P.passInvisible do
			local hit = workspace:Raycast(start, left, params)
			if not hit or hit.Instance.Transparency < 1 then
				return hit
			end
			local step = (hit.Position - start).Magnitude + 0.01
			if step >= left.Magnitude then
				return nil
			end
			start += left.Unit * step
			left = left.Unit * (left.Magnitude - step)
		end
		return nil
	end
	local lines = {}
	for _, plot in L.plots do
		local ground: Vector3
		if where == "rim" then
			ground = Kit.at(cfg, plot.angle, L.rimInner + P.rimOut, 0, plot.lateral)
		else
			ground = (plot.cframe * CFrame.new(0, 0, -S.spawnOut)).Position
		end
		local head = ground + Vector3.new(0, P.headHeight, 0)
		local toPit = (Vector3.new(cfg.ORIGIN.X, head.Y, cfg.ORIGIN.Z) - head).Unit
		for _, eyeSpec in { { "head", head }, { "camera", head - toPit * P.cameraBack + Vector3.new(0, P.cameraUp, 0) } } do
			local eye: Vector3 = eyeSpec[2] :: any
			local clear, worstSeen, worstAngle = 0, 1, 0
			local blockers: { [string]: number } = {}
			for _, band in order do
				local bestSeen, ok, bestAngle = 0, false, 180
				for _, f in bands[band] do
					local pts, normal = samples(f.part, f.face)
					local centre = f.part.CFrame * (Vector3.FromNormalId(f.face) * f.part.Size / 2)
					local angle = math.deg(math.acos(math.clamp(normal:Dot((eye - centre).Unit), -1, 1)))
					local seen = 0
					for _, pt in pts do
						local to = pt - eye
						if normal:Dot(-to) > 0 then
							local hit = castVisible(eye, to * 1.002)
							if hit == nil or hit.Instance == f.part or (hit.Position - pt).Magnitude < P.hitTolerance then
								seen += 1
							else
								local owner: Instance = hit.Instance
								while owner.Parent and owner.Parent ~= root and owner.Parent.Parent ~= root do
									owner = owner.Parent :: Instance
								end
								local key = owner.Name .. "." .. hit.Instance.Name
								blockers[key] = (blockers[key] or 0) + 1
							end
						end
					end
					local share = seen / #pts
					if angle <= P.clearAngle then
						bestSeen = math.max(bestSeen, share)
					end
					if share >= P.clearShare and angle <= P.clearAngle then
						ok = true
					end
					bestAngle = math.min(bestAngle, angle)
				end
				if ok then
					clear += 1
				end
				worstSeen = math.min(worstSeen, bestSeen)
				worstAngle = math.max(worstAngle, bestAngle)
			end
			local top, topN = "", 0
			for name, n in blockers do
				if n > topN then
					top, topN = name, n
				end
			end
			table.insert(lines, string.format("%s of plot %d, %s: %d of %d rows clear; least-seen row %.0f%%; steepest row %.0f deg off-axis%s", where, plot.index, eyeSpec[1], clear, #order,
				worstSeen * 100, worstAngle, if topN > 0 then ", main blocker " .. top else ""))
		end
	end
	return lines
	end)
end

-- Computed routes (a list of { name, studs, points = { { x, z }, ... } } relative to the pit centre, x east and z
-- south) as world points for the walker: { name, length, points = { { X, Z }, ... } }.
function HubTests.routes(list: { any }, origin: Vector3): { any }
	local out = {}
	for _, r in list do
		local points = {}
		for _, p in r.points do
			table.insert(points, { origin.X + p[1], origin.Z + p[2] })
		end
		table.insert(out, { name = r.name, length = r.studs, points = points })
	end
	return out
end

return HubTests
