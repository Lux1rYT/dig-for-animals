--!strict
-- What can a player see from a point? (WORLD_BRIEF section 14, edit time only.)
-- Greybox parts carry an `Element` attribute (cliff1..3, backdrop, hero, flow, prop). For each such part this
-- samples a grid of points on its pit-facing (+Z) face and casts a ray from the eye to every point. A point
-- counts as seen when nothing with CanQuery on is in the way. Elevation is the angle above the horizon.
--   level view  = within 35 degrees of level (the camera's 70-degree field of view, held level)
--   raised view = up to 70 degrees above level (the camera tilted up 35 degrees)
-- Status: run in Studio 2026-11-27 for the band-height tests. It measures line of sight, not legibility.
-- v2 (2026-11-29): a part wider than three columns' worth gets more columns (one per COLUMN_EVERY studs), so the
-- long walls of a square pit are sampled as densely as the widest sides of the round pit (its backdrop ring, 42
-- studs a side). Parts narrower than 49 studs keep the three columns they had, so the round pit's numbers are
-- unchanged (checked).
-- v3 (2026-11-29, after the claim check of CP1 v4): the round pit's inner rings have narrower sides, so their three
-- columns stand closer together than the square's, and a share counted in samples weights the rings differently in
-- the two shapes. Every sample now also carries the face area it stands for (its column's width times its row's
-- height), and the whole-band numbers are given both ways: counted in samples (as before, comparable between
-- bands of one shape) and by face area (comparable between shapes). Per-element shares are the same either way
-- wherever an element's parts are all one size. Run in Studio 2026-11-29.
-- v4 (2026-11-30, after the re-check of CP1 v5): the default grid has rows 8 studs apart, and one row that lands
-- just above or just below the shadow line of a terrace edge can move a whole-band share by several points (it
-- made a 5-point gap between the two pit shapes, of which a finer grid leaves 2). `View.samples` now takes
-- the row and column spacing; without them it samples as before. Read a whole-band share by face area on the
-- default grid to about 4 points (4.1 was the largest move against the fine grid in the CP1 runs) and one
-- element's share to no better than 10; a share counted in samples on the default grid is another count
-- altogether, up to 14 points from the face-area share of the same view. Use a fine grid (rows 0.5 to 1 stud,
-- columns 1 to 2) to compare two bands: there whole-band shares were steady within 1 point. `View.from` prints one
-- decimal (it cut the decimals off before). Run in Studio 2026-11-30.

local View = {}

local ROW = 8 -- studs between sample rows (the default grid)
local COLUMNS = 3 -- the default grid's columns on a part ...
local COLUMN_EVERY = 14 -- ... or one per this many studs when that is more (the round pit's widest side, 42 studs, has three)

export type Sample = { point: Vector3, element: string, part: BasePart, area: number }

-- `rowEvery` and `columnEvery` (studs, optional) replace the default grid: rows that far apart, and one column per
-- `columnEvery` studs of width on every part (at least one).
function View.samples(root: Instance, rowEvery: number?, columnEvery: number?): { Sample }
	local list = {}
	for _, d in root:GetDescendants() do
		local element = d:IsA("BasePart") and d:GetAttribute("Element")
		if d:IsA("BasePart") and typeof(element) == "string" then
			local s = d.Size
			local rows = math.max(1, math.round(s.Y / (rowEvery or ROW)))
			local count: number
			if columnEvery then
				count = math.max(1, math.round(s.X / columnEvery))
			else
				count = math.max(COLUMNS, math.round(s.X / COLUMN_EVERY))
			end
			local area = (s.X / count) * (s.Y / rows)
			for r = 1, rows do
				local v = ((r - 0.5) / rows - 0.5) * s.Y
				for c = 1, count do
					local u = (c - 0.5) / count - 0.5
					table.insert(list, { point = d.CFrame * Vector3.new(u * s.X, v, s.Z / 2 + 0.05), element = element, part = d, area = area })
				end
			end
		end
	end
	return list
end

-- Line-of-sight numbers per element from `eye`: { [element] = { total, seen, level, raised, lo, hi, area, areaSeen,
-- areaLevel, areaRaised } }, plus the same sums under the key "ALL". `order` lists the element names.
function View.stats(samples: { Sample }, eye: Vector3, exclude: { Instance }?): ({ [string]: any }, { string })
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude or {}
	local stats: { [string]: any } = {}
	local order = {}
	local all = { total = 0, seen = 0, level = 0, raised = 0, area = 0, areaSeen = 0, areaLevel = 0, areaRaised = 0 }
	for _, s in samples do
		local st = stats[s.element]
		if not st then
			st = { total = 0, seen = 0, level = 0, raised = 0, lo = math.huge, hi = -math.huge, area = 0, areaSeen = 0, areaLevel = 0, areaRaised = 0 }
			stats[s.element] = st
			table.insert(order, s.element)
		end
		st.total += 1
		all.total += 1
		st.area += s.area
		all.area += s.area
		local to = s.point - eye
		local hit = workspace:Raycast(eye, to * 1.001, params)
		if hit == nil or hit.Instance == s.part or (hit.Position - s.point).Magnitude < 0.6 then
			local elevation = math.deg(math.asin(math.clamp(to.Unit.Y, -1, 1)))
			st.seen += 1
			all.seen += 1
			st.areaSeen += s.area
			all.areaSeen += s.area
			st.lo = math.min(st.lo, elevation)
			st.hi = math.max(st.hi, elevation)
			if math.abs(elevation) <= 35 then
				st.level += 1
				all.level += 1
				st.areaLevel += s.area
				all.areaLevel += s.area
			end
			if elevation >= -35 and elevation <= 70 then
				st.raised += 1
				all.raised += 1
				st.areaRaised += s.area
				all.areaRaised += s.area
			end
		end
	end
	table.sort(order)
	stats.ALL = all
	return stats, order
end

-- The same as text, one line per element, then the whole band counted in samples and by face area.
function View.from(samples: { Sample }, eye: Vector3, exclude: { Instance }?): string
	local stats, order = View.stats(samples, eye, exclude)
	local all = stats.ALL
	local lines = {}
	for _, name in order do
		local st = stats[name]
		table.insert(lines, string.format("  %-9s seen %5.1f%%  in a level view %5.1f%%  with the camera raised %5.1f%%  elevation %s",
			name, st.seen / st.total * 100, st.level / st.total * 100, st.raised / st.total * 100,
			if st.seen > 0 then string.format("%+.0f to %+.0f deg", st.lo, st.hi) else "-"))
	end
	table.insert(lines, string.format("  %-9s seen %5.1f%%  in a level view %5.1f%%  with the camera raised %5.1f%%  (counted in samples)", "ALL", all.seen / all.total * 100, all.level / all.total * 100, all.raised / all.total * 100))
	table.insert(lines, string.format("  %-9s seen %5.1f%%  in a level view %5.1f%%  with the camera raised %5.1f%%  (by face area)", "ALL", all.areaSeen / all.area * 100, all.areaLevel / all.area * 100, all.areaRaised / all.area * 100))
	return table.concat(lines, "\n")
end

return View
