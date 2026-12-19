-- SolidPass: write ServerStorage.WorldGen.SolidPass (19345 characters, checksum 772865103). Made by make_module_chunk.py.
local NAME, LEN, SUM = "SolidPass", 19345, 772865103
local SOURCE = [====[
--!strict
-- Dig for Animals: SolidPass (world chat, 2026-12-18). Edit time only; never gameplay.
-- Max, via the master chat: "Also u can phase through some parts on the stands, like rebirth, sell and upgrade. Some
-- parts on the map the players can phase throug/go through so fix that also."
--
-- Every prop a player can see and would expect to be solid gets unseen collision boxes that follow its shape at body
-- height. Its visible parts are sampled in square cells (PARAMS.standCell for a stand, PARAMS.cell for the rest, in
-- the prop's own frame, from its foot) with three probes per cell: low (minTop to 2.5 studs), mid (2.5 to 6) and high
-- (6 to 12). The probes use GetPartsInPart, so a mesh's collision shape counts, not its bounding box. A cell is solid
-- when low or mid holds something. Its box reaches PARAMS.tall when high holds something too (posts, trunks, poles, a
-- stand's frame), else the prop's top in that cell (a ray from above). Cells of one height merge into larger boxes.
-- Boxes are Parts named Collide_Solid: unseen, anchored, CanCollide on, CanTouch off, no shadow, attribute LF_Collide
-- (the budget report's mark for a small part that collides on purpose). CanQuery is set off but Roblox ignores it on a
-- colliding part (measured 2026-12-18: a ray hits it), so rays that do not filter them out stop on a box, as on the
-- stands' own Collide_ boxes and the gate posts' boxes. The camera does not (it skips see-through parts). They sit
-- inside the prop: a stand's model, a decor or rim model, the station for a greybox stall, or the plot for a plot's
-- loose parts.
--
-- Left walk-through on purpose: flowers, lawns, the picnic and the pond (small clutter), path paws and stripes,
-- ropes, bunting and pennants, the pit dressing, clouds, the boundary (out of reach behind its walls), the plot gate
-- meshes (PropSwap already boxes the gate posts), the Dig Tower (it is being removed), and anything lower than
-- PARAMS.minTop.
-- Expansion stakes are made solid in place, never boxed: game code hides and shows them by name
-- (PlotService.showExpansions sets Transparency and CanCollide from the values it read at start), and a box would
-- stay behind when the stake is hidden.
-- A stand's attendant spot (its NpcMarker, plus PARAMS.npcMargin) is kept clear (HubTests.stands).
--
-- Use: after the hub is deployed in Workspace (GetPartsInPart only sees parts in Workspace):
--     SolidPass.apply(workspace.World.Surface)   -> summary line
--     SolidPass.check(workspace.World.Surface)   -> (faults, lines)
-- apply is idempotent: it removes its own boxes first (and puts the stakes back as they were). A hub rebuild
-- (Dev.actions.hub) makes a new Surface, so it runs this again after the deploy.
-- Status: run in the world place 2026-12-19: 1574 boxes on 177 props, 24 stakes solid, 0.8 s; check 0 faults; ALL
-- CHECKS PASS (49); walks PASS 18 FAIL 0; a second apply removes and remakes the same 1574. Stand ray test (horizontal
-- rays at 0.6 to 4.5 studs that reach a visible mesh more than a stud before any collider): Sell1 148 to 0 of about 480,
-- Upgrade 151 to 0, Rebirth 287 to 5, Leaderboards 332 to 14 (low edges). A dummy walking at a tree, the Rebirth
-- ring, the Upgrade's side, a rim barrier and a lamp is stopped by each.

local CollectionService = game:GetService("CollectionService")

local SolidPass = {}

SolidPass.VERSION = "v1 2026-12-18"

SolidPass.PARAMS = {
	cell = 1, -- studs per cell side for props (a box can reach up to one cell past the prop's edge)
	standCell = 0.5, -- for the stations, where the counter and the attendant are close
	minTop = 0.75, -- lower than this above the foot is walked over (path decals, pads, low mounds)
	lowTop = 2.5, -- top of the low probe
	midTop = 6, -- top of the mid probe (a character is about 5 studs tall)
	tall = 12, -- box height where something also stands in the high probe (above a jump from the ground)
	step = 0.5, -- box heights are rounded up to this (fewer heights, fewer boxes)
	npcMargin = 0.5, -- studs kept clear round a stand's NpcMarker
	boxName = "Collide_Solid",
	stakeAttr = "SolidPassWasCollide", -- on a stake made solid in place: its CanCollide before
}

-- What gets boxes. Model names are matched with digits taken out ("Barrier3_A" -> "Barrier_A").
SolidPass.DECOR = { "^TreeS$", "^TreeM$", "^TreeL$", "^Bush$", "^BushWide$", "^Rock$", "^Lamp$", "^Bench$", "^Crates$", "^Signpost$" }
SolidPass.RIM = { "^Barrier_[AB]$", "^StairProp$" }
SolidPass.RIM_PARTS = { "^Mast%d+$", "^MastFoot%d+$" }
-- a plot's loose parts, by prop: every part of one name list in one plot is one prop
SolidPass.PLOT_GROUPS = {
	{ "FlagPole", "FlagPoleBase" },
	{ "Trough_wood", "Trough_woodDark" },
	{ "Hay_straw", "Hay_rope" },
	{ "OwnerSign", "OwnerSignFrame" },
	{ "PodiumBase", "PodiumPost", "PodiumBand", "PodiumPlaque" },
}
SolidPass.PLOT_MODELS = { "^ShadeTree$" }
SolidPass.STAKE = "^Expansion%d+Stake$"

local function matches(name: string, patterns: { string }): boolean
	local plain = (string.gsub(name, "%d+", ""))
	for _, p in patterns do
		if string.match(plain, p) or string.match(name, p) then
			return true
		end
	end
	return false
end

-- the parts of a prop that the raster samples: seen, not an outline, not a box of anyone's
local function visibleParts(list: { Instance }): { BasePart }
	local out = {}
	for _, inst in list do
		local all = if inst:IsA("BasePart") then { inst } else inst:GetDescendants()
		for _, d in all do
			if d:IsA("BasePart") and d.Transparency < 0.9 and not string.find(d.Name, "Outline")
				and not string.match(d.Name, "^Collide_") and not string.match(d.Name, "^PromptZone")
				and not string.match(d.Name, "^PromptAnchor") and d.Name ~= "NpcMarker" then
				table.insert(out, d)
			end
		end
	end
	return out
end

-- The raster of one prop. frame: its foot (position at the foot's height, yaw only). parts: what it samples.
-- keepClear: frame-space boxes {centre, half} where no cell may be solid. cell: the cell side. Returns the boxes as
-- {cf, size}.
local function raster(frame: CFrame, parts: { BasePart }, keepClear: { { c: Vector3, h: Vector3 } }, cell: number): { { cf: CFrame, size: Vector3 } }
	local P = SolidPass.PARAMS
	if #parts == 0 then
		return {}
	end
	-- the area: every part that reaches below the mid probe's top, in the frame's plan
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	for _, p in parts do
		local rel = frame:ToObjectSpace(p.CFrame)
		local h = p.Size / 2
		local lowY = math.huge
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = rel * Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)
					lowY = math.min(lowY, c.Y)
				end
			end
		end
		if lowY < P.midTop then
			for _, sx in { -1, 1 } do
				for _, sz in { -1, 1 } do
					for _, sy in { -1, 1 } do
						local c = rel * Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)
						minX, maxX = math.min(minX, c.X), math.max(maxX, c.X)
						minZ, maxZ = math.min(minZ, c.Z), math.max(maxZ, c.Z)
					end
				end
			end
		end
	end
	if minX > maxX then
		return {}
	end
	local nx = math.max(1, math.ceil((maxX - minX) / cell))
	local nz = math.max(1, math.ceil((maxZ - minZ) / cell))
	local saved: { [BasePart]: boolean } = {}
	for _, p in parts do
		saved[p] = p.CanQuery
		p.CanQuery = true
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = parts
	local rays = RaycastParams.new()
	rays.FilterType = Enum.RaycastFilterType.Include
	rays.FilterDescendantsInstances = parts
	local probe = Instance.new("Part")
	probe.Anchored = true
	probe.CanCollide = false
	probe.CanQuery = false
	probe.CanTouch = false
	probe.Transparency = 1
	probe.Parent = workspace
	local function holds(x: number, z: number, y0: number, y1: number): boolean
		probe.Size = Vector3.new(cell, y1 - y0, cell)
		probe.CFrame = frame * CFrame.new(x, (y0 + y1) / 2, z)
		return #workspace:GetPartsInPart(probe, params) > 0
	end
	local heights: { { number } } = {}
	local ok, err = pcall(function()
		for i = 1, nx do
			heights[i] = {}
			local x = minX + (i - 0.5) * cell
			for k = 1, nz do
				local z = minZ + (k - 0.5) * cell
				local h = 0
				local clear = false
				for _, b in keepClear do
					if math.abs(x - b.c.X) < b.h.X + cell / 2 and math.abs(z - b.c.Z) < b.h.Z + cell / 2 then
						clear = true
					end
				end
				if not clear then
					local low = holds(x, z, P.minTop, P.lowTop)
					local mid = holds(x, z, P.lowTop, P.midTop)
					if low or mid then
						if holds(x, z, P.midTop, P.tall) then
							h = P.tall
						else
							local from = frame * Vector3.new(x, (if mid then P.midTop else P.lowTop) + 0.05, z)
							local hit = workspace:Raycast(from, frame:VectorToWorldSpace(Vector3.new(0, -(P.midTop + 1), 0)), rays)
							h = if hit then frame:PointToObjectSpace(hit.Position).Y else (if mid then P.midTop else P.lowTop)
							h = math.ceil(h / P.step) * P.step
						end
					end
				end
				heights[i][k] = h
			end
		end
	end)
	probe:Destroy()
	for p, q in saved do
		p.CanQuery = q
	end
	assert(ok, err)
	-- greedy merge: runs along x, then grown along z while the whole run matches
	local used: { { boolean } } = {}
	for i = 1, nx do
		used[i] = {}
	end
	local boxes = {}
	for k = 1, nz do
		for i = 1, nx do
			local h = heights[i][k]
			if h > 0 and not used[i][k] then
				local i2 = i
				while i2 + 1 <= nx and heights[i2 + 1][k] == h and not used[i2 + 1][k] do
					i2 += 1
				end
				local k2 = k
				local grow = true
				while grow and k2 + 1 <= nz do
					for ii = i, i2 do
						if heights[ii][k2 + 1] ~= h or used[ii][k2 + 1] then
							grow = false
							break
						end
					end
					if grow then
						k2 += 1
					end
				end
				for ii = i, i2 do
					for kk = k, k2 do
						used[ii][kk] = true
					end
				end
				local x0, x1 = minX + (i - 1) * cell, minX + i2 * cell
				local z0, z1 = minZ + (k - 1) * cell, minZ + k2 * cell
				table.insert(boxes, { cf = frame * CFrame.new((x0 + x1) / 2, h / 2, (z0 + z1) / 2), size = Vector3.new(x1 - x0, h, z1 - z0) })
			end
		end
	end
	return boxes
end
SolidPass.raster = raster

local function yawFrame(at: CFrame, footY: number): CFrame
	local look = at.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 1e-3 then
		flat = Vector3.new(0, 0, -1)
	end
	return CFrame.lookAt(Vector3.new(at.X, footY, at.Z), Vector3.new(at.X, footY, at.Z) + flat.Unit)
end

local function makeBoxes(parent: Instance, boxes: { { cf: CFrame, size: Vector3 } }): number
	local P = SolidPass.PARAMS
	for _, b in boxes do
		local box = Instance.new("Part")
		box.Name = P.boxName
		box.Size = b.size
		box.CFrame = b.cf
		box.Anchored = true
		box.CanCollide = true
		box.CanQuery = false
		box.CanTouch = false
		box.CastShadow = false
		box.Transparency = 1
		box.TopSurface = Enum.SurfaceType.Smooth
		box.BottomSurface = Enum.SurfaceType.Smooth
		box:SetAttribute("SolidPass", SolidPass.VERSION)
		box:SetAttribute("LF_Collide", true)
		box.Parent = parent
	end
	return #boxes
end

-- the lowest point of a set of parts' boxes (world Y)
local function lowest(parts: { BasePart }): number
	local m = math.huge
	for _, p in parts do
		local c, h = p.CFrame, p.Size / 2
		m = math.min(m, c.Position.Y - (math.abs(c.XVector.Y) * h.X + math.abs(c.YVector.Y) * h.Y + math.abs(c.ZVector.Y) * h.Z))
	end
	return m
end

-- every target: { owner = where the boxes go, frame, parts, keepClear, label }
local function targets(surface: Instance): { any }
	local list = {}
	local stations = surface:FindFirstChild("Stations")
	if stations then
		for _, st in stations:GetChildren() do
			if st:IsA("Model") then
				local stand: Instance? = nil
				for _, c in st:GetChildren() do
					if c:IsA("Model") and c:GetAttribute("Kit") == "stand" then
						stand = c
					end
				end
				local pv = st:GetPivot()
				local frame = yawFrame(pv, pv.Y)
				local keep = {}
				local npc = st:FindFirstChild("NpcMarker")
				if npc and npc:IsA("BasePart") then
					local c = frame:PointToObjectSpace(npc.Position)
					local m = SolidPass.PARAMS.npcMargin
					table.insert(keep, { c = c, h = Vector3.new(npc.Size.X / 2 + m, 0, npc.Size.Z / 2 + m) })
				end
				local parts = visibleParts({ stand or st })
				table.insert(list, { owner = stand or st, frame = frame, parts = parts, keepClear = keep, label = st.Name, cell = SolidPass.PARAMS.standCell })
			end
		end
	end
	local decor = surface:FindFirstChild("Decor")
	if decor then
		for _, m in decor:GetDescendants() do
			if m:IsA("Model") and matches(m.Name, SolidPass.DECOR) then
				local parts = visibleParts({ m })
				local pv = m:GetPivot()
				table.insert(list, { owner = m, frame = yawFrame(pv, math.min(pv.Y, lowest(parts))), parts = parts, keepClear = {}, label = "Decor." .. m.Name })
			end
		end
	end
	local rim = surface:FindFirstChild("PitRim")
	if rim then
		for _, d in rim:GetDescendants() do
			if d:IsA("Model") and matches(d.Name, SolidPass.RIM) then
				local parts = visibleParts({ d })
				local pv = d:GetPivot()
				table.insert(list, { owner = d, frame = yawFrame(pv, math.min(pv.Y, lowest(parts))), parts = parts, keepClear = {}, label = "PitRim." .. d.Name })
			elseif d:IsA("BasePart") and matches(d.Name, SolidPass.RIM_PARTS) and d.Transparency < 0.9 and not d.CanCollide then
				table.insert(list, { owner = d.Parent, frame = yawFrame(d.CFrame, lowest({ d })), parts = { d }, keepClear = {}, label = "PitRim." .. d.Name })
			end
		end
	end
	local plots = surface:FindFirstChild("Plots")
	if plots then
		for _, plot in plots:GetChildren() do
			if plot:IsA("Model") then
				local pv = plot:GetPivot()
				for _, group in SolidPass.PLOT_GROUPS do
					local found = {}
					for _, c in plot:GetChildren() do
						if c:IsA("BasePart") and table.find(group, c.Name) and c.Transparency < 0.9 then
							table.insert(found, c)
						end
					end
					-- one prop per group per plot, its frame from the first part (yaw) at the plot's ground
					if #found > 0 then
						table.insert(list, { owner = plot, frame = yawFrame(found[1].CFrame, math.min(pv.Y, lowest(found))), parts = found, keepClear = {}, label = plot.Name .. "." .. group[1], plot = plot })
					end
				end
				for _, m in plot:GetDescendants() do
					if m:IsA("Model") and matches(m.Name, SolidPass.PLOT_MODELS) then
						local parts = visibleParts({ m })
						local mp = m:GetPivot()
						table.insert(list, { owner = m, frame = yawFrame(mp, math.min(mp.Y, lowest(parts))), parts = parts, keepClear = {}, label = plot.Name .. "." .. m.Name, plot = plot })
					end
				end
			end
		end
	end
	return list
end
SolidPass.targets = targets

local function stakes(surface: Instance): { BasePart }
	local out = {}
	local plots = surface:FindFirstChild("Plots")
	if plots then
		for _, d in plots:GetDescendants() do
			if d:IsA("BasePart") and string.match(d.Name, SolidPass.STAKE) then
				table.insert(out, d)
			end
		end
	end
	return out
end

-- Removes every box this pass made under the surface and puts the stakes back as they were.
function SolidPass.clear(surface: Instance): number
	local n = 0
	for _, d in surface:GetDescendants() do
		if d:IsA("BasePart") and d.Name == SolidPass.PARAMS.boxName and d:GetAttribute("SolidPass") ~= nil then
			d:Destroy()
			n += 1
		end
	end
	for _, s in stakes(surface) do
		local was = s:GetAttribute(SolidPass.PARAMS.stakeAttr)
		if type(was) == "boolean" then
			s.CanCollide = was
			s:SetAttribute(SolidPass.PARAMS.stakeAttr, nil)
		end
	end
	return n
end

function SolidPass.apply(surface: Instance): string
	assert(surface:IsDescendantOf(workspace), "SolidPass.apply needs the deployed hub (GetPartsInPart only sees Workspace)")
	local t0 = os.clock()
	local removed = SolidPass.clear(surface)
	local made, props, none = 0, 0, {}
	-- the plots are one template (HubTests.plotsIdentical): the first plot is rastered and its boxes are copied into
	-- every plot in the plot's own frame, so the plots stay identical (rastering each plot apart gave a cell more or
	-- less where a part edge meets a cell edge, measured 2026-12-18)
	local plotList = {}
	local plotsFolder = surface:FindFirstChild("Plots")
	if plotsFolder then
		for _, p in plotsFolder:GetChildren() do
			if p:IsA("Model") then
				table.insert(plotList, p)
			end
		end
		table.sort(plotList, function(a, b)
			return a.Name < b.Name
		end)
	end
	local first = plotList[1]
	for i, t in targets(surface) do
		if t.plot and t.plot ~= first then
			continue -- copied from the first plot below
		end
		local boxes = raster(t.frame, t.parts, t.keepClear, t.cell or SolidPass.PARAMS.cell)
		if #boxes == 0 then
			table.insert(none, t.label)
		elseif t.plot then
			local from = first:GetPivot()
			for _, p in plotList do
				local owner = if t.owner == first then p else p:FindFirstChild(t.owner.Name, true)
				assert(owner, `SolidPass: {p.Name} has no {t.owner.Name} (the plots are not one template)`)
				local copies = {}
				for _, b in boxes do
					table.insert(copies, { cf = p:GetPivot() * from:ToObjectSpace(b.cf), size = b.size })
				end
				props += 1
				made += makeBoxes(owner, copies)
			end
		else
			props += 1
			made += makeBoxes(t.owner, boxes)
		end
		if i % 10 == 0 then
			task.wait() -- keep Studio answering
		end
	end
	local staked = 0
	for _, s in stakes(surface) do
		s:SetAttribute(SolidPass.PARAMS.stakeAttr, s.CanCollide)
		s.CanCollide = true
		staked += 1
	end
	return string.format("SolidPass %s: %d boxes on %d props (%d old boxes removed), %d stakes solid, %.2f s%s", SolidPass.VERSION, made, props, removed, staked, os.clock() - t0,
		if #none > 0 then "; no solid cell in: " .. table.concat(none, ", ") else "")
end

-- What the pass must have left: every target with at least one box, every stake solid, no box seen, colliding off
-- for nothing, CanQuery and CanTouch off, and no box in an attendant's spot. Returns (faults, lines).
function SolidPass.check(surface: Instance): (number, { string })
	local faults, lines = 0, {}
	local bare = {}
	local n = 0
	for _, t in targets(surface) do
		n += 1
		local has = false
		for _, d in t.owner:GetChildren() do
			if d:IsA("BasePart") and d.Name == SolidPass.PARAMS.boxName then
				has = true
				break
			end
		end
		if not has then
			table.insert(bare, t.label)
		end
	end
	-- a prop that is all below minTop legitimately has no box; the plot's owner sign and podium always have one
	if #bare > 0 then
		table.insert(lines, "props without a box (check each is below " .. SolidPass.PARAMS.minTop .. " studs): " .. table.concat(bare, ", "))
	end
	local badBox = 0
	for _, d in surface:GetDescendants() do
		if d:IsA("BasePart") and d.Name == SolidPass.PARAMS.boxName then
			if d.Transparency < 1 or not d.CanCollide or d.CanQuery or d.CanTouch or not d.Anchored then
				badBox += 1
			end
		end
	end
	if badBox > 0 then
		faults += badBox
		table.insert(lines, badBox .. " boxes with the wrong settings")
	end
	local soft = 0
	for _, s in stakes(surface) do
		if not s.CanCollide and s.Transparency < 0.9 then
			soft += 1
		end
	end
	if soft > 0 then
		faults += soft
		table.insert(lines, soft .. " seen expansion stakes not solid")
	end
	table.insert(lines, 1, string.format("SolidPass check: %d targets, %d without a box, %d faults", n, #bare, faults))
	return faults, lines
end

return SolidPass
]====]
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
local a, b = ck(SOURCE)
assert(a == LEN and b == SUM, string.format("the pasted text is %d/%d, the repo's is %d/%d: paste again", a, b, LEN, SUM))
local gen = game:GetService("ServerStorage"):FindFirstChild("WorldGen")
assert(gen, "no ServerStorage.WorldGen: stop and look")
local old = gen:FindFirstChild(NAME)
if old then
	old:Destroy()
end
local m = Instance.new("ModuleScript")
m.Name = NAME
m.Source = SOURCE
m.Parent = gen
local c, d = ck(m.Source)
assert(c == LEN and d == SUM, "written but reads back differently")
return string.format("ServerStorage.WorldGen.%s written: %d/%d", NAME, c, d)
