--!strict
-- Where everything on the surface and in a biome band goes, worked out from WorldConfig alone (no parts made here).
-- Surface, from the pit outward: rim walkway, station ring, ring path, plots, expansions, boundary.
-- Plots sit at (k - 0.5) * 360 / PLOT_COUNT, so north is always free for the Dig Tower.
-- Status: run in Studio 2026-11-27 (CP1 size tests). v4: the Dig Tower's sector gets no stalls when its two flanking
-- stalls would come within towerClearance of the tower (found with 8 plots: they stood inside its outer legs).
-- v5 (2026-11-29, reference image 12): a square pit (PIT_SHAPE "square") keeps the same bands as squares; plots stand
-- two per side, twelve stalls two per side and one per corner, and five stairways: one in the middle of the east,
-- south and west sides and two on the tower's side (Config.Square.stairOffsets). Run in Studio 2026-11-29.
-- Layout.routes covers the round hub only and, to stalls more than 45 degrees away, is not the shortest way (see
-- its comment); the timing targets are walked on the routes of research/square_pit_numbers.py (shortest paths) for
-- both shapes.
-- v5b (2026-11-29, after the claim check of CP1 v4): Layout.faults lists what the geometry alone shows to be wrong
-- (a stall in a plot path, a stairway under a tower leg); the square branch asserts its config. Run in Studio
-- 2026-11-29.
-- v6 (2026-11-30, Max chose the round pit, radius 64): the round hub's stairways are mirrored about the tower's
-- axis (Surface.stairSides and their mirror images; the mirrored ones go down the other way), so none lies under
-- the Dig Tower and, with 6 plots, every plot still has one 15 degrees from its path. Run in Studio 2026-11-30.
-- v6b (2026-11-30, after the check of v6): the stairway sides depend on PLOT_COUNT (with 8 plots the 6-plot sides
-- left four plot paths ending on a stairway, as the even spread had before); Layout.faults also lists a plot path
-- that ends on a stairway; a listed side must lie east of the tower's axis. Run in Studio 2026-11-30.

local Kit = require(script.Parent.Kit)

local Layout = {}

-- Do two rectangles on the ground (centre, lateral axis, half-width along it, half-depth across it) come closer
-- than `gap`? Separating-axis test in the XZ plane.
local function rectsTouch(a: any, b: any, gap: number): boolean
	local function corners(r: any): { Vector3 }
		local across = Vector3.new(-r.axis.Z, 0, r.axis.X)
		local list = {}
		for _, s in { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } } do
			table.insert(list, r.centre + r.axis * (s[1] * r.halfW) + across * (s[2] * r.halfD))
		end
		return list
	end
	local ca, cb = corners(a), corners(b)
	for _, r in { a, b } do
		for _, axis in { r.axis, Vector3.new(-r.axis.Z, 0, r.axis.X) } do
			local minA, maxA, minB, maxB = math.huge, -math.huge, math.huge, -math.huge
			for _, p in ca do
				local d = p:Dot(axis)
				minA, maxA = math.min(minA, d), math.max(maxA, d)
			end
			for _, p in cb do
				local d = p:Dot(axis)
				minB, maxB = math.min(minB, d), math.max(maxB, d)
			end
			if maxA + gap <= minB or maxB + gap <= minA then
				return false
			end
		end
	end
	return true
end

-- Compass bearing of a ground point seen from the pit centre (0 = north, clockwise).
local function bearing(cfg: any, point: Vector3): number
	local rel = point - cfg.ORIGIN
	return math.deg(math.atan2(rel.X, -rel.Z)) % 360
end

-- The square hub: the bands are already in L. Everything is placed by side (angle 0, 90, 180 or 270) and a distance
-- along that side from its middle (`lateral`, clockwise positive).
local function squareSurface(cfg: any, L: any): any
	local S, Q = cfg.Surface, cfg.Square
	local R = cfg.PIT_RADIUS
	assert(cfg.PIT_SIDES == 4, "a square pit needs PIT_SIDES = 4 and PIT_RADIUS = half its side: build the config with Config.square()")
	local sides = Q.plotSides[cfg.PLOT_COUNT]
	assert(sides, "Config.Square.plotSides has no entry for this PLOT_COUNT")
	-- a plot path must end on its wall, clear of the corner (side 96 with plotOffset 48 does not: two masts would meet)
	assert(Q.plotOffset + S.plotPathWidth / 2 <= R, "Config.Square.plotOffset puts the plot paths past the pit's corners: use a smaller offset or a longer side")
	local towerPoint = Kit.at(cfg, 0, R + S.rimLipWidth + S.towerDepth / 2, 0)
	local mastOut = L.rimInner + S.stairWidth + S.mastOut
	-- the side of a path a mast stands on: the one farther from the Dig Tower, so it never stands in the view of the map
	local function mastSign(angle: number, lateral: number): number
		local plus = (Kit.at(cfg, angle, mastOut, 0, lateral + S.mastSide) - towerPoint).Magnitude
		local minus = (Kit.at(cfg, angle, mastOut, 0, lateral - S.mastSide) - towerPoint).Magnitude
		return if plus >= minus then 1 else -1
	end

	-- Plots, numbered clockwise from the first one east of north. The frame sits at the gate centre: -Z points at the pit.
	L.plots = {}
	local hasPlots = {}
	for _, angle in sides do
		hasPlots[angle] = true
		for _, lateral in { -Q.plotOffset, Q.plotOffset } do
			local gate = Kit.at(cfg, angle, L.plotInner, 0, lateral)
			table.insert(L.plots, { angle = angle, lateral = lateral, gate = gate, bearing = bearing(cfg, gate), cframe = CFrame.lookAt(gate, gate - Kit.dir(angle)) })
		end
	end
	table.sort(L.plots, function(a, b)
		return a.bearing < b.bearing
	end)
	for i, p in L.plots do
		p.index = i
	end

	-- Masts: one at the rim end of every plot path. Bunting "across" joins opposite masts, so it also needs spare
	-- masts (no owner) where a side has no plots; "ring" joins neighbours and needs none.
	L.masts = {}
	for _, p in L.plots do
		table.insert(L.masts, { angle = p.angle, lateral = p.lateral, sign = mastSign(p.angle, p.lateral), plot = p.index, bearing = p.bearing })
	end
	for _, angle in { 0, 90, 180, 270 } do
		if Q.bunting == "across" and not hasPlots[angle] then
			for _, lateral in { -Q.plotOffset, Q.plotOffset } do
				table.insert(L.masts, { angle = angle, lateral = lateral, sign = mastSign(angle, lateral), bearing = bearing(cfg, Kit.at(cfg, angle, L.plotInner, 0, lateral)) })
			end
		end
	end
	table.sort(L.masts, function(a, b)
		return a.bearing < b.bearing
	end)
	for i, m in L.masts do
		m.index = i
	end
	if Q.bunting == "ring" then
		-- neighbour to neighbour, clockwise; the last mast is not joined to the first, so nothing crosses the tower
		L.buntingHeight = Q.buntingHeight
		L.buntingPairs = {}
		for i = 1, #L.masts - 1 do
			table.insert(L.buntingPairs, { i, i + 1 })
		end
	elseif Q.bunting == "none" then
		L.buntingPairs = {}
	end

	-- Stations: slots clockwise from the first one east of the Dig Tower. Per side: one stall, the corner stall
	-- (turned 45 degrees), then the next side's first stall. Config.Square.stationOrder names the station on each slot.
	local byId = {}
	for _, entry in cfg.Stations do
		byId[entry.id] = entry
	end
	L.stations = {}
	local function slot(cf: CFrame)
		local index = #L.stations + 1
		table.insert(L.stations, { index = index, angle = bearing(cfg, cf.Position), cframe = cf, station = byId[Q.stationOrder[index]] })
	end
	for _, angle in { 0, 90, 180, 270 } do
		slot(Kit.frame(cfg, angle, L.stationRadius, 0, Q.stallOffset))
		slot(Kit.frame(cfg, angle + 45, L.stationRadius * math.sqrt(2), 0))
		slot(Kit.frame(cfg, angle + 90, L.stationRadius, 0, -Q.stallOffset))
	end
	-- the two stalls beside the tower must clear it (the same test as the round hub; there it moves the stalls, here
	-- the slots are fixed, so a config that fails it is refused)
	local towerRect = { centre = towerPoint, axis = Kit.tangent(0), halfW = S.towerWidth / 2, halfD = S.towerDepth / 2 }
	local flankRect = { centre = Kit.at(cfg, 0, L.stationRadius, 0, Q.stallOffset), axis = Kit.tangent(0), halfW = S.stationSize.X / 2, halfD = S.stationSize.Z / 2 }
	L.northStalls = not rectsTouch(towerRect, flankRect, S.towerClearance)
	assert(L.northStalls, "Config.Square.stallOffset puts the flanking stalls within towerClearance of the Dig Tower")

	-- Stairways: stretches of the rim's inner band (Config.Square.stairOffsets). `from` and `to` run along the side.
	L.stairSides = {}
	L.stairs = {}
	for i = 0, cfg.PIT_SIDES - 1 do
		local angle = Kit.sideAngle(cfg, i)
		for n, offset in Q.stairOffsets[angle] or {} do
			table.insert(L.stairs, { side = i, label = `{i}_{n}`, angle = angle, from = offset - Q.stairLength / 2, to = offset + Q.stairLength / 2 })
		end
	end
	return L
end

function Layout.surface(cfg: any): any
	local S = cfg.Surface
	local R = cfg.PIT_RADIUS
	local L = {} :: any
	L.rimInner = R
	L.rimOuter = R + S.rimWidth
	L.stationInner = L.rimOuter
	L.stationOuter = L.rimOuter + S.stationBand
	L.stationRadius = (L.stationInner + L.stationOuter) / 2
	L.pathInner = L.stationOuter
	L.pathOuter = L.pathInner + S.ringPathWidth
	L.plotInner = L.pathOuter + S.plotGap
	L.plotOuter = L.plotInner + cfg.PLOT_DEPTH
	L.expansionOuter = L.plotOuter + cfg.PLOT_EXPANSIONS * cfg.PLOT_EXPANSION_DEPTH
	L.boundary = L.expansionOuter + S.boundaryGap
	if cfg.PIT_SHAPE == "square" then
		return squareSurface(cfg, L)
	end

	-- Plots. The plot frame sits at the gate centre on the ground: -Z points at the pit, +Z into the paddock.
	L.plots = {}
	local sector = 360 / cfg.PLOT_COUNT
	for k = 1, cfg.PLOT_COUNT do
		local angle = (k - 0.5) * sector
		local gate = Kit.at(cfg, angle, L.plotInner, 0)
		L.plots[k] = { index = k, angle = angle, gate = gate, cframe = CFrame.lookAt(gate, gate - Kit.dir(angle)) }
	end

	-- Stations: the gap between two plot paths is a sector; sector 0 is centred on north. Each sector gets
	-- stationCount / PLOT_COUNT stalls, and any left over go to evenly spread sectors.
	-- The north sector takes one of the spare stalls, so its two flank the Dig Tower, unless those two would come
	-- within towerClearance of the tower; then it gets none and the stalls spread over the other sectors (v4).
	L.stations = {}
	local towerRect = {
		centre = Kit.at(cfg, 0, R + S.rimLipWidth + S.towerDepth / 2, 0),
		axis = Kit.tangent(0), halfW = S.towerWidth / 2, halfD = S.towerDepth / 2,
	}
	local flank = sector / 4
	local flankRect = {
		centre = Kit.at(cfg, flank, L.stationRadius, 0),
		axis = Kit.tangent(flank), halfW = S.stationSize.X / 2, halfD = S.stationSize.Z / 2,
	}
	L.northStalls = not rectsTouch(towerRect, flankRect, S.towerClearance)
	local sectors = {}
	for j = (if L.northStalls then 0 else 1), cfg.PLOT_COUNT - 1 do
		table.insert(sectors, j)
	end
	local per = S.stationCount // #sectors
	local extra = S.stationCount - per * #sectors
	for k, j in sectors do
		local n = per
		if ((k - 1) * extra) % #sectors < extra then
			n += 1
		end
		for s = 1, n do
			-- n stalls sit sector / n apart round the sector's middle: its middle (n = 1), its quarter points (n = 2),
			-- or its middle and a third of a sector either side (n = 3: radius 48 with 6 plots, where the outer two
			-- reach into the plot paths; Layout.faults reports it, nothing re-spreads them)
			local offset = if n == 1 then 0 else (s - (n + 1) / 2) * sector / n
			local angle = (j * sector + offset) % 360
			table.insert(L.stations, { index = #L.stations + 1, angle = angle, cframe = Kit.frame(cfg, angle, L.stationRadius, 0) })
		end
	end
	table.sort(L.stations, function(a, b)
		return a.angle < b.angle
	end)
	for i, s in L.stations do
		s.index = i
	end

	-- Stairways: one polygon side each. v6: the sides of Surface.stairSides (east of the tower's axis) and their
	-- mirror images west of it. A mirrored stairway goes down the other way (L.stairReversed), so every stairway
	-- starts at its end nearer the tower. (Until v5: evenly spread from one side, which put one under a tower leg.)
	L.stairSides = {}
	L.stairReversed = {}
	local stairList = S.stairSides[cfg.PLOT_COUNT]
	assert(stairList, "Config.Surface.stairSides has no entry for this PLOT_COUNT")
	for _, side in stairList do
		-- a listed side must lie east of the tower's axis: its mirror image is the one that goes down the other way
		assert(side % 1 == 0 and side > 0 and side <= cfg.PIT_SIDES / 2, "Surface.stairSides takes whole side numbers east of the tower's axis (1 to PIT_SIDES / 2)")
		local mirror = cfg.PIT_SIDES - side
		L.stairSides[side] = true
		if mirror ~= side then
			L.stairSides[mirror] = true
			L.stairReversed[mirror] = true
		end
	end
	return L
end

-- One biome band: heights are relative to ORIGIN, distances are from the pit centre.
function Layout.band(cfg: any, index: number): any
	local B = cfg.Biome
	local top = -cfg.SURFACE_THICKNESS - (index - 1) * cfg.BIOME_HEIGHT
	local bottom = top - cfg.BIOME_HEIGHT
	local ceiling = top - cfg.TRANSITION_HEIGHT
	local open = ceiling - bottom
	local terraces = {}
	local inner = cfg.PIT_RADIUS
	for i, t in B.terraces do
		local outer = cfg.PIT_RADIUS + t.outer * cfg.GALLERY_DEPTH
		local floor = bottom + math.round(t.top * open / cfg.CELL) * cfg.CELL
		terraces[i] = { floor = floor, inner = inner, outer = outer }
		inner = outer
	end
	return { index = index, top = top, bottom = bottom, ceiling = ceiling, open = open, terraces = terraces, back = cfg.PIT_RADIUS + cfg.GALLERY_DEPTH }
end

-- What the geometry alone shows to be wrong with a layout, as a list of sentences (empty when it is clean):
--   a stall whose platform stands in a plot path (found at radius 48 with 6 plots: the emptied tower sector puts
--   three stalls in some sectors, and the outer ones reach into the paths);
--   a stairway that lies under a leg of the Dig Tower (found on the round hub: the stairway on side 23);
--   a plot path that ends on a stairway (found with 8 plots on the round hub).
-- Nothing is moved here: a fault is reported so the checks can show it (HubTests.check).
function Layout.faults(cfg: any): { string }
	local S = cfg.Surface
	local R = cfg.PIT_RADIUS
	local L = Layout.surface(cfg)
	local list = {}
	local length = L.plotInner - L.rimOuter
	for _, plot in L.plots do
		local path = { centre = Kit.at(cfg, plot.angle, (L.plotInner + L.rimOuter) / 2, 0, plot.lateral), axis = Kit.tangent(plot.angle), halfW = S.plotPathWidth / 2, halfD = length / 2 }
		for _, st in L.stations do
			local cf: CFrame = st.cframe
			local stall = { centre = cf.Position, axis = cf.XVector, halfW = S.stationSize.X / 2, halfD = S.stationSize.Z / 2 }
			if rectsTouch(path, stall, 0) then
				table.insert(list, `stall slot {st.index} stands in plot {plot.index}'s path`)
			end
		end
	end
	local legs = {}
	for _, out in { R + S.rimLipWidth + S.towerLeg / 2, R + S.rimLipWidth + S.towerDepth - S.towerLeg / 2 } do
		for _, side in { -1, 1 } do
			table.insert(legs, { centre = Kit.at(cfg, 0, out, 0, side * (S.towerWidth - S.towerLeg) / 2), axis = Kit.tangent(0), halfW = S.towerLeg / 2, halfD = S.towerLeg / 2 })
		end
	end
	local stairs = {}
	if L.stairs then
		for _, stair in L.stairs do
			table.insert(stairs, { name = `stairway {stair.label}`, rect = { centre = Kit.at(cfg, stair.angle, R + S.stairWidth / 2, 0, (stair.from + stair.to) / 2), axis = Kit.tangent(stair.angle), halfW = (stair.to - stair.from) / 2, halfD = S.stairWidth / 2 } })
		end
	else
		for side in L.stairSides do
			local angle = Kit.sideAngle(cfg, side)
			table.insert(stairs, { name = `stairway {side}`, rect = { centre = Kit.at(cfg, angle, R + S.stairWidth / 2, 0), axis = Kit.tangent(angle), halfW = Kit.halfSide(cfg, R), halfD = S.stairWidth / 2 } })
		end
	end
	for _, stair in stairs do
		for _, leg in legs do
			if rectsTouch(stair.rect, leg, 0) then
				table.insert(list, `{stair.name} lies under a leg of the Dig Tower`)
				break
			end
		end
	end
	-- a plot path whose line, carried on across the rim to the pit wall, runs onto a stairway (v6b; found with 8
	-- plots, whose paths run to the polygon's corners, where a stairway side can begin)
	for _, plot in L.plots do
		local pathEnd = { centre = Kit.at(cfg, plot.angle, (R + L.rimOuter) / 2, 0, plot.lateral), axis = Kit.tangent(plot.angle), halfW = S.plotPathWidth / 2, halfD = (L.rimOuter - R) / 2 }
		for _, stair in stairs do
			if rectsTouch(pathEnd, stair.rect, 0) then
				table.insert(list, `plot {plot.index}'s path ends on {stair.name}`)
			end
		end
	end
	table.sort(list)
	return list
end

-- Hand-planned walking routes of v1 to v3 (WORLD_BRIEF 6.6), as lists of ground points. To a stall within 45
-- degrees of the plot: the straight line from the gate to the stall's front, which is the shortest way. To any other
-- stall: in to the rim, round the middle of the rim walkway, out again beside the stall, which is not (v4 found the
-- shortest routes 1.3 to 3.3 s quicker). The timing targets are walked on the routes of
-- research/square_pit_numbers.py. Kept because the v1 to v3 walk times in CP1_TESTS.md were measured on these.
function Layout.routes(cfg: any): any
	local S = cfg.Surface
	local L = Layout.surface(cfg)
	local rimMid = L.rimInner + S.stairWidth + (S.rimWidth - S.stairWidth) / 2 -- behind the stairways
	local routes = {}
	local function stationFront(st: any): Vector3
		return Kit.at(cfg, st.angle, L.stationRadius + S.stationPromptOut, 0)
	end
	for _, plot in L.plots do
		local spawn = (plot.cframe * CFrame.new(0, 0, -S.spawnOut)).Position
		local rim = Kit.at(cfg, plot.angle, L.rimInner + S.rimLipWidth + 1, 0)
		table.insert(routes, { name = `plot{plot.index}_gate_to_rim`, points = { plot.gate, rim } })
		table.insert(routes, { name = `plot{plot.index}_spawn_to_rim`, points = { spawn, rim } })
		for _, st in L.stations do
			-- shorter way round
			local delta = (st.angle - plot.angle + 540) % 360 - 180
			local points = { plot.gate }
			if math.abs(delta) <= 45 then
				-- near stalls: straight along the ring path
				table.insert(points, stationFront(st))
			else
				table.insert(points, Kit.at(cfg, plot.angle, rimMid, 0))
				local steps = math.max(1, math.ceil(math.abs(delta) / 15))
				for n = 1, steps do
					table.insert(points, Kit.at(cfg, plot.angle + delta * n / steps, rimMid, 0))
				end
				-- leave the rim beside the stall, then round to its front
				local side = if delta > 0 then -1 else 1
				table.insert(points, Kit.at(cfg, st.angle, L.stationRadius, 0, side * (S.stationSize.X / 2 + 4)))
				table.insert(points, Kit.at(cfg, st.angle, L.stationRadius + S.stationPromptOut, 0, side * (S.stationSize.X / 2 + 4)))
				table.insert(points, stationFront(st))
			end
			table.insert(routes, { name = `plot{plot.index}_to_station{st.index}`, plot = plot.index, station = st.index, delta = delta, points = points })
		end
	end
	return routes
end

-- Length of a route in studs.
function Layout.length(points: { Vector3 }): number
	local total = 0
	for i = 2, #points do
		total += (points[i] - points[i - 1]).Magnitude
	end
	return total
end

return Layout
