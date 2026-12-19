--!strict
-- Automatic checks for the REAL build (WORLD_BRIEF section 14). Edit time only.
--   WorldChecks.run(cfg)        every check on the hub, the shared elements and each built biome, as lines of text
--   WorldChecks.selfTest(cfg)   plants one failure for every check and says whether the check found it
-- What is checked, and where each check is blind:
--   dig cylinder   Checks.digCylinder on Surface, Biomes and Shared (parts tagged DigVolume are the cylinder itself
--                  and are left out; they live in _Markers, which is not looked at)
--   unanchored     Checks.unanchored
--   hub            HubTests.check (its overlap pass looks at the tower, the masts, every stall and every plot)
--   props          WorldChecks.propOverlaps: every prop model against every other prop model of the same area, decor
--                  included (parts answer queries for the test); units or parts marked LF_AllowOverlap are left out,
--                  and so is foliage against foliage (two parts that both carry the attribute Foliage: crowns and
--                  canopies may merge). Blind to: loose parts that are not in a model, and anything thinner than
--                  twice the tolerance (strings, ropes, thin plates).
--   audit          the toolkit's auditWorld, one area at a time. Underground it can only be used with the ground
--                  tags of everything above masked: its "buried" test drops a ray from 200 studs above a prop, and
--                  in a stacked world that ray meets a ceiling first. WorldChecks.audit masks every LF_Ground tag
--                  except the area's own floors for the run and puts them back.
--   budget         the toolkit's budgetReport(root, "mobile") per area
--   markers        every tag of WORLD_BRIEF section 12 counted per plot, per stall and per biome
-- The numbers in PARAMS are test settings, not world dimensions.
-- Status: run in Studio 2026-11-30 (Phase 2). Self-test 1b (a pit-floor part above the pit's floor, 2026-12-02):
-- run in Studio 2026-12-02 (FOUND; 8 of 8).

local CollectionService = game:GetService("CollectionService")

local Checks = require(script.Parent.Checks)
local HubTests = require(script.Parent.HubTests)
local World = require(script.Parent.LihFolkWorld) :: any

local WorldChecks = {}

WorldChecks.PARAMS = {
	overlapTolerance = 0.3, -- studs two props may sink into each other before it counts
	auditMaxUnits = 4000,
	animalSpots = { 8, 12 }, -- AnimalSpot markers per biome (brief section 12)
	plot = { PlotClaimPad = 1, PlotOwnerSign = 1, PlotDisplay = 1, PlotAnimalSpot = 12, PlotSpawn = 1, PlotExpansion = 1 },
	station = { StationPrompt = 2, StationNPC = 1 },
	biome = { BiomeNameplate = 5, ElevatorStop = 1, BiomeLanding = 1 },
	dressing = { "Heroes", "Props", "Flow", "Floating", "Lights", "Markers" }, -- a biome's folders the audit looks at (its shell is its ground)
}

local function world(): Instance
	local w = workspace:FindFirstChild("World")
	assert(w, "Workspace.World is missing")
	return w
end

-- A child that has to be there.
local function need(parent: Instance, name: string): Instance
	local child = parent:FindFirstChild(name)
	assert(child, parent:GetFullName() .. " has no " .. name)
	return child
end

local function tagged(root: Instance, tag: string): number
	local n = 0
	for _, d in root:GetDescendants() do
		if CollectionService:HasTag(d, tag) then
			n += 1
		end
	end
	if CollectionService:HasTag(root, tag) then
		n += 1
	end
	return n
end

-- Do two boxes share volume? Exact for box parts (15 separating axes); `shrink` studs come off every side of `a`.
local function boxesOverlap(a: BasePart, b: BasePart, shrink: number): boolean
	local ca, cb = a.CFrame, b.CFrame
	local ha, hb = a.Size / 2 - Vector3.new(shrink, shrink, shrink), b.Size / 2
	if ha.X <= 0 or ha.Y <= 0 or ha.Z <= 0 then
		return false
	end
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

-- The prop units of an area: every Model whose parent is not a Model.
function WorldChecks.units(root: Instance): { Model }
	local list = {}
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and not (d.Parent and d.Parent:IsA("Model")) then
			table.insert(list, d)
		end
	end
	return list
end

-- A prop of a biome's Blender kit is one mesh per colour, so its parts' boxes reach far past the prop and meet where
-- nothing does. Where such a prop stands under `root` (attribute PropSolids), a pair found by its boxes is looked at
-- again block by block (BiomeProps.clash); everywhere else this returns nil and nothing changes.
local function exactTest(root: Instance): ((Instance, Instance, number) -> boolean)?
	for _, d in root:GetDescendants() do
		if d:GetAttribute("PropSolids") ~= nil then
			local module = need(script.Parent :: Instance, "BiomeProps")
			return (require :: any)(module).clash
		end
	end
	return nil
end

-- Every prop model of `root` against every other one, decor included. Returns the pairs that sink into each other
-- by more than the tolerance, as text.
function WorldChecks.propOverlaps(root: Instance): { string }
	local P = WorldChecks.PARAMS
	local units = WorldChecks.units(root)
	local unitOf: { [Instance]: Model } = {}
	for _, u in units do
		unitOf[u] = u
	end
	local exact = exactTest(root)
	local restore = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not d.CanQuery then
			d.CanQuery = true
			table.insert(restore, d)
		end
	end
	local hits = {}
	local ok, err = pcall(function()
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = units
		local seen: { [string]: boolean } = {}
		local shrink = Vector3.new(P.overlapTolerance, P.overlapTolerance, P.overlapTolerance) * 2
		for _, u in units do
			if u:GetAttribute("LF_AllowOverlap") ~= true then
				for _, p in u:GetDescendants() do
					if p:IsA("BasePart") and p.Transparency < 1 and p:GetAttribute("LF_AllowOverlap") ~= true then
						local size = p.Size - shrink
						if size.X > 0 and size.Y > 0 and size.Z > 0 then
							for _, q in workspace:GetPartBoundsInBox(p.CFrame, size, params) do
								local other: Instance? = q
								while other and not unitOf[other] do
									other = other.Parent
								end
								local thin = math.min(q.Size.X, q.Size.Y, q.Size.Z) <= P.overlapTolerance * 2
								local bothSoft = p:GetAttribute("Foliage") == true and q:GetAttribute("Foliage") == true
								if other and other ~= u and (other :: Instance):GetAttribute("LF_AllowOverlap") ~= true and q.Transparency < 1 and q:GetAttribute("LF_AllowOverlap") ~= true
									and not thin and not bothSoft and boxesOverlap(p, q, P.overlapTolerance) then
									local a, b = u:GetFullName(), (other :: Instance):GetFullName()
									local key = if a < b then a .. " x " .. b else b .. " x " .. a
									if not seen[key] then
										seen[key] = true
										if exact == nil or exact(u, other :: Instance, P.overlapTolerance) then
											table.insert(hits, key)
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end)
	for _, d in restore do
		d.CanQuery = false
	end
	if not ok then
		error(err, 0)
	end
	table.sort(hits)
	return hits
end

-- The toolkit's audit on one area, with every LF_Ground tag outside `floors` masked for the run (see the header).
function WorldChecks.audit(root: Instance, floors: { Instance }): ({ any }, string)
	local keep: { [Instance]: boolean } = {}
	for _, f in floors do
		for _, d in f:GetDescendants() do
			keep[d] = true
		end
		keep[f] = true
	end
	local masked = {}
	for _, p in CollectionService:GetTagged("LF_Ground") do
		if not keep[p] then
			CollectionService:RemoveTag(p, "LF_Ground")
			table.insert(masked, p)
		end
	end
	local ok, issues = pcall(World.auditWorld, root, { maxUnits = WorldChecks.PARAMS.auditMaxUnits })
	for _, p in masked do
		CollectionService:AddTag(p, "LF_Ground")
	end
	if not ok then
		error(issues, 0)
	end
	local kinds: { [string]: number } = {}
	for _, issue in issues do
		kinds[tostring(issue.kind)] = (kinds[tostring(issue.kind)] or 0) + 1
	end
	local list = {}
	for k, n in kinds do
		table.insert(list, `{k} {n}`)
	end
	table.sort(list)
	return issues, if #list > 0 then table.concat(list, ", ") else "0"
end

local function short(items: { string }, limit: number, strip: string?): string
	if #items == 0 then
		return ""
	end
	local text = table.concat(items, "; ")
	if strip then
		text = string.gsub(text, strip, "")
	end
	return " [" .. string.sub(text, 1, limit) .. (if #text > limit then " ..." else "") .. "]"
end

-- Markers of one biome: its folder under Biomes and its folder under _Markers.
function WorldChecks.biomeMarkers(biome: Instance, markers: Instance?): (boolean, string)
	local P = WorldChecks.PARAMS
	local ok = true
	local parts = {}
	for tag, want in P.biome do
		local n = tagged(biome, tag)
		if n ~= want then
			ok = false
		end
		table.insert(parts, `{tag} {n} of {want}`)
	end
	local spots = tagged(biome, "AnimalSpot")
	if spots < P.animalSpots[1] or spots > P.animalSpots[2] then
		ok = false
	end
	table.insert(parts, `AnimalSpot {spots} (wanted {P.animalSpots[1]} to {P.animalSpots[2]})`)
	local volumes = if markers then tagged(markers, "DigVolume") else 0
	local panels = if markers then tagged(markers, "PitBoundary") else 0
	if volumes ~= 1 or panels < 1 then
		ok = false
	end
	table.insert(parts, `DigVolume {volumes} of 1`)
	table.insert(parts, `PitBoundary panels {panels}`)
	table.sort(parts)
	return ok, table.concat(parts, ", ")
end

-- Markers of the hub: every plot and every stall carries its full set. With cfg and Hub.stands.cleanup on (Task C,
-- 2026-12-19) a kept stand has one StationPrompt (its PromptAnchor), or none when its kind has no prompt.
function WorldChecks.hubMarkers(surface: Instance, cfg: any?): (boolean, string)
	local P = WorldChecks.PARAMS
	local ok = true
	local bad = {}
	local plots = surface:FindFirstChild("Plots")
	local stations = surface:FindFirstChild("Stations")
	local plotCount, stationCount = 0, 0
	if plots then
		for _, plot in plots:GetChildren() do
			plotCount += 1
			for tag, want in P.plot do
				local n = tagged(plot, tag)
				if n ~= want then
					ok = false
					table.insert(bad, `{plot.Name} {tag} {n} of {want}`)
				end
			end
		end
	end
	if stations then
		local St = cfg and cfg.Hub.stands
		local Cl = if St and St.use and St.cleanup and St.cleanup.use then St.cleanup else nil
		for _, st in stations:GetChildren() do
			stationCount += 1
			local wants = P.station
			if Cl then
				local id = st:GetAttribute("StationId")
				local kind = if type(id) == "string" then St.kinds[(string.gsub(id, "%d+$", ""))] else nil
				local K = kind and Cl.kinds[kind.model]
				if K then
					wants = table.clone(P.station)
					wants.StationPrompt = if K.prompt then 1 else 0
				end
			end
			for tag, want in wants do
				local n = tagged(st, tag)
				if n ~= want then
					ok = false
					table.insert(bad, `{st.Name} {tag} {n} of {want}`)
				end
			end
		end
	end
	local stops = tagged(surface, "ElevatorStop")
	if stops ~= 1 then
		ok = false
		table.insert(bad, `surface ElevatorStop (the cage floor, or the LiftPlate with the tower off) {stops} of 1`)
	end
	return ok, string.format("%d plots and %d stalls with full marker sets%s", plotCount, stationCount, short(bad, 500))
end

-- Every check, as lines of text. `pass` is false when any check that has a pass mark failed.
function WorldChecks.run(cfg: any): ({ string }, boolean)
	local w = world()
	local lines = {}
	local pass = true
	local function fail(cond: boolean): string
		if not cond then
			pass = false
		end
		return if cond then "PASS" else "FAIL"
	end
	local surface, biomes, shared, markers = need(w, "Surface"), need(w, "Biomes"), need(w, "Shared"), need(w, "_Markers")
	-- dig cylinder and anchoring, per area
	local totalParts, totalInstances = 0, 0
	for _, area in { surface, biomes, shared } do
		local inside, list = Checks.digCylinder(area, cfg)
		local loose, looseList = Checks.unanchored(area)
		local parts, all = Checks.count(area)
		totalParts += parts
		totalInstances += all
		table.insert(lines, string.format("%s %s: %d parts, %d instances; in the dig cylinder %d%s; unanchored %d%s", fail(inside == 0 and loose == 0), area.Name, parts, all, inside, short(list, 400), loose, short(looseList, 300)))
	end
	table.insert(lines, string.format("     the built world (Surface, Biomes, Shared): %d parts, %d instances", totalParts, totalInstances))
	-- the hub
	local hub = HubTests.check(surface, cfg)
	local hubClean = string.find(hub, "dig volume 0;", 1, true) ~= nil and string.find(hub, "unanchored 0;", 1, true) ~= nil and string.find(hub, "auditWorld (whole hub) 0;", 1, true) ~= nil
		and string.find(hub, "decor included 0;", 1, true) ~= nil and string.find(hub, "the lip 0 ", 1, true) ~= nil and string.find(hub, "plot path 0;", 1, true) ~= nil
		and string.find(hub, "over a stairway 0;", 1, true) ~= nil and string.find(hub, "without ground 0 of", 1, true) ~= nil and string.find(hub, "layout faults 0;", 1, true) ~= nil
		and string.find(hub, "plots identical true", 1, true) ~= nil and string.find(hub, "budget warnings none", 1, true) ~= nil
	table.insert(lines, fail(hubClean) .. " HubTests.check: " .. hub)
	local hubHits = WorldChecks.propOverlaps(surface)
	table.insert(lines, string.format("%s Surface props against each other, decor included: %d%s", fail(#hubHits == 0), #hubHits, short(hubHits, 900, "Workspace%.World%.Surface%.")))
	local okHub, hubMarks = WorldChecks.hubMarkers(surface, cfg)
	table.insert(lines, fail(okHub) .. " Surface markers: " .. hubMarks)
	-- the modelled stands (the stands session's check; "stands off" while Config.Hub.stands.use is false)
	local nStand, standLines = HubTests.stands(surface, cfg)
	table.insert(lines, fail(nStand == 0) .. " Surface stands: " .. table.concat(standLines, "; "))
	-- shared
	local _, sharedAudit = WorldChecks.audit(shared, {})
	local depthPlates = tagged(shared, "DepthPlate")
	local wantPlates = math.floor((cfg.SURFACE_THICKNESS + cfg.BuiltBiomes * cfg.BIOME_HEIGHT - 1) / cfg.Shared.plateEvery)
	table.insert(lines, string.format("%s Shared: audit %s; DepthPlate %d of %d", fail(sharedAudit == "0" and depthPlates == wantPlates), sharedAudit, depthPlates, wantPlates))
	local surfaceVolume = markers:FindFirstChild("Surface")
	table.insert(lines, string.format("%s _Markers.Surface: DigVolume %d of 1", fail(surfaceVolume ~= nil and tagged(surfaceVolume, "DigVolume") == 1), if surfaceVolume then tagged(surfaceVolume, "DigVolume") else 0))
	-- each biome
	local names = {}
	for _, b in biomes:GetChildren() do
		table.insert(names, b.Name)
	end
	table.sort(names)
	for _, name in names do
		local b = need(biomes, name)
		local budget = World.budgetReport(b, "mobile")
		-- the audit looks at the dressing, folder by folder; the biome's own terraces and landing deck are its floors
		local floors = {}
		for _, floorName in { "Terraces", "Landing" } do
			local f = b:FindFirstChild(floorName)
			if f then
				table.insert(floors, f)
			end
		end
		local kinds: { [string]: number } = {}
		local first = {}
		local total = 0
		for _, folderName in WorldChecks.PARAMS.dressing do
			local folder = b:FindFirstChild(folderName)
			if folder then
				local issues = WorldChecks.audit(folder, floors)
				for _, issue in issues do
					total += 1
					kinds[tostring(issue.kind)] = (kinds[tostring(issue.kind)] or 0) + 1
					if #first < 8 then
						table.insert(first, issue.kind .. " " .. folderName .. "." .. issue.instance.Name .. " (" .. issue.detail .. ")")
					end
				end
			end
		end
		local kindList = {}
		for k, n in kinds do
			table.insert(kindList, `{k} {n}`)
		end
		table.sort(kindList)
		local audit = if total == 0 then "0" else table.concat(kindList, ", ")
		local hits = WorldChecks.propOverlaps(b)
		local okMarks, marks = WorldChecks.biomeMarkers(b, markers:FindFirstChild(name))
		table.insert(lines, string.format("%s %s budget (mobile): %d instances, %d parts, %d lights (%d with shadows), %d emitters, %d textures; warnings %s", fail(#budget.warnings == 0), name,
			budget.instances, budget.parts, budget.lights, budget.shadowLights, budget.emitters, budget.decalsTextures, if #budget.warnings == 0 then "none" else table.concat(budget.warnings, " | ")))
		table.insert(lines, string.format("%s %s audit (ground tags above masked): %s%s", fail(audit == "0"), name, audit, short(first, 400)))
		table.insert(lines, string.format("%s %s props against each other, decor included: %d%s", fail(#hits == 0), name, #hits, short(hits, 900, "Workspace%.World%.Biomes%." .. name .. "%.")))
		table.insert(lines, string.format("%s %s markers: %s", fail(okMarks), name, marks))
		-- the biome's Blender prop kit (no line while its config's props.use is off)
		local B = cfg[string.format("B%02d", b:GetAttribute("Biome") or 0)]
		if B and B.props and B.props.use then
			local nProp, propLines = (require :: any)(need(script.Parent :: Instance, "BiomeProps")).check(b, cfg, B)
			table.insert(lines, fail(nProp == 0) .. " " .. name .. " prop kit: " .. table.concat(propLines, "; "))
		end
	end
	return lines, pass
end

-- Plants one failure per check and reports whether the check saw it. Everything planted is removed again.
function WorldChecks.selfTest(cfg: any): { string }
	local w = world()
	local lines = {}
	local surface, biomes = need(w, "Surface"), need(w, "Biomes")
	local firstBiome = biomes:GetChildren()[1]
	local function part(parent: Instance, size: Vector3, cf: CFrame, anchored: boolean): Part
		local p = Instance.new("Part")
		p.Name = "PLANTED"
		p.Size = size
		p.CFrame = cf
		p.Anchored = anchored
		p.CanCollide = false
		p.CanQuery = false
		p.Parent = parent
		return p
	end
	local function verdict(name: string, found: boolean)
		table.insert(lines, string.format("%s planted %s", if found then "FOUND" else "MISSED", name))
	end
	-- 1. a part inside the dig cylinder, below the dig floor's start
	local p1 = part(surface, Vector3.new(4, 4, 4), CFrame.new(cfg.ORIGIN + Vector3.new(cfg.PIT_RADIUS - 6, -cfg.DIG_START_DEPTH - 6, 0)), true)
	verdict("a part in the dig cylinder", (Checks.digCylinder(surface, cfg)) == 1)
	p1:Destroy()
	-- 1b. a part marked PitFloor that stands above the deepest built band's bottom: the pit-floor exception must not
	-- hide it (2026-12-02, the bottom cap)
	local p1b = part(surface, Vector3.new(4, 4, 4), CFrame.new(cfg.ORIGIN + Vector3.new(0, Checks.pitFloorTop(cfg) - cfg.ORIGIN.Y + 6, 0)), true)
	p1b:SetAttribute("PitFloor", true)
	verdict("a pit-floor part above the pit's floor", (Checks.digCylinder(surface, cfg)) == 1)
	p1b:Destroy()
	-- 2. an unanchored part (far out and resting on nothing; it is destroyed at once)
	local p2 = part(surface, Vector3.new(2, 2, 2), CFrame.new(cfg.ORIGIN + Vector3.new(0, 400, 0)), false)
	verdict("an unanchored part", (Checks.unanchored(surface)) == 1)
	p2:Destroy()
	-- 3. a prop model pushed into a stall
	local stations = surface:FindFirstChild("Stations")
	local stall = stations and stations:GetChildren()[1]
	if stall and stall:IsA("Model") then
		local decor = need(surface, "Decor")
		local m = Instance.new("Model")
		m.Name = "PLANTED"
		part(m, Vector3.new(4, 4, 4), stall:GetPivot() * CFrame.new(0, 3, -cfg.Surface.stationSize.Z / 2 + cfg.Hub.stall.post + cfg.Hub.stall.counter.Z / 2), true) -- in the cloth counter
		m.Parent = decor
		local hits = WorldChecks.propOverlaps(surface)
		verdict("a prop inside a stall", #hits >= 1)
		m:Destroy()
	end
	if firstBiome then
		-- 4. a floating prop in a biome
		local props = need(firstBiome, "Props")
		local terraces = need(firstBiome, "Terraces")
		local m = Instance.new("Model")
		m.Name = "PLANTED"
		-- over the largest box of the lowest terrace's cap, well inside the terrace: the first part found used to be a
		-- cap box, but since fix round 2 (cap lips) it can be a corner wedge at the pit's edge, and a block planted over the
		-- pit's void was not seen as floating (2026-12-01)
		local anyCap: BasePart? = nil
		local best = 0
		for _, p in terraces:GetChildren() do
			if p:IsA("Part") and string.sub(p.Name, 1, 4) == "Cap1" and p.Size.X * p.Size.Z > best then
				best, anyCap = p.Size.X * p.Size.Z, p
			end
		end
		if not anyCap then
			anyCap = terraces:FindFirstChildWhichIsA("BasePart")
		end
		assert(anyCap, "the biome's Terraces folder has no parts")
		part(m, Vector3.new(4, 4, 4), CFrame.new(anyCap.Position + Vector3.new(0, 30, 0)), true)
		m.WorldPivot = CFrame.new(anyCap.Position + Vector3.new(0, 28, 0))
		m.Parent = props
		local issues = WorldChecks.audit(firstBiome, { terraces })
		local found = false
		for _, issue in issues do
			if issue.instance == m and issue.kind == "floating" then
				found = true
			end
		end
		verdict("a floating prop in " .. firstBiome.Name, found)
		m:Destroy()
		-- 5. a missing marker
		local markers = need(w, "_Markers"):FindFirstChild(firstBiome.Name)
		local stop: Instance? = nil
		for _, d in firstBiome:GetDescendants() do
			if CollectionService:HasTag(d, "ElevatorStop") then
				stop = d
				break
			end
		end
		if stop then
			CollectionService:RemoveTag(stop, "ElevatorStop")
			local ok = WorldChecks.biomeMarkers(firstBiome, markers)
			verdict("a missing ElevatorStop tag in " .. firstBiome.Name, not ok)
			CollectionService:AddTag(stop, "ElevatorStop")
		end
	end
	-- 6. a plot that differs from the others, and a plot with a missing marker
	local plots = surface:FindFirstChild("Plots")
	local plot = plots and plots:GetChildren()[1]
	if plot then
		local extra = part(plot, Vector3.new(1, 1, 1), plot:GetPivot() * CFrame.new(0, 3, 10), true)
		verdict("a plot that differs from the others", (HubTests.plotsIdentical(surface)) == false)
		extra:Destroy()
		local pad: Instance? = nil
		for _, d in plot:GetDescendants() do
			if CollectionService:HasTag(d, "PlotClaimPad") then
				pad = d
			end
		end
		if pad then
			CollectionService:RemoveTag(pad, "PlotClaimPad")
			verdict("a plot without its claim pad tag", (WorldChecks.hubMarkers(surface, cfg)) == false)
			CollectionService:AddTag(pad, "PlotClaimPad")
		end
	end
	return lines
end

return WorldChecks
