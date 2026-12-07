--!strict
-- Dig for Animals: PlotLayout (pure)
-- Install: ReplicatedStorage/Game/Pure/PlotLayout (ModuleScript)
--
-- Where each animal on a plot stands (phase S2). It is worked out from the plot's animal list alone, so every client
-- draws the same plot with no extra network traffic. Positions are in the plot's own frame (GameConfig.Plot: origin on
-- the paddock's ground at its centre, -Z towards the pit, +X to the right when facing the pit).
--   1. Small animals (footprint inside `spotFits` square) take the 12 spot markers, oldest first.
--   2. Giants go next: an animal too big for the paddock and every open expansion even when empty stands side-on
--      (yaw 90), facing the pit, in the `giants` area behind the paddock (it may stand over the fence and the
--      expansions; never past the plot's own wedge), back rows first. Placing them before the rest keeps the back of
--      the plot for them; animals placed later keep clear of them. A giant too big for the room left there is shown
--      smaller (scale < 1, in `giantStep` steps, never below `giantMinScale`; its tag keeps its true size).
--   3. The rest, biggest first, take free ground in the paddock, then in each open expansion, front rows first and
--      from the middle out, keeping `gap` studs clear of every other animal and of the plot's props (`blockers`).
--      One that finds no room (a crowded plot) becomes a giant too, placed as in step 2.
-- layout(animals, open, cfg) -> { [uid] = Place }
--   animals  { { uid, w, d, t } }: w = width (x), d = length (z) as built facing the pit; t = when it was caught
--   open     how many expansions are open (0, 1 or 2)
--   cfg      GameConfig.Plot
-- Place = { x, z, yaw (degrees), scale, area ("spot" | "paddock" | "expansion1" | "expansion2" | "giant"), spot? }
-- Deterministic: the same list gives the same places on every client (ties broken by t, then uid).
-- Status: specs in tests/PlotLayout.spec.luau.

local PlotLayout = {}

export type Animal = { uid: string, w: number, d: number, t: number }
export type Place = { x: number, z: number, yaw: number, scale: number, area: string, spot: number? }

type Rect = { number } -- { x1, x2, z1, z2 }

type Grid = {
	x0: number,
	z0: number,
	cell: number,
	nx: number,
	nz: number,
	used: { [number]: boolean },
}

local function newGrid(rects: { Rect }, cell: number): Grid
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, r in rects do
		x0, x1 = math.min(x0, r[1]), math.max(x1, r[2])
		z0, z1 = math.min(z0, r[3]), math.max(z1, r[4])
	end
	return { x0 = x0, z0 = z0, cell = cell, nx = math.ceil((x1 - x0) / cell), nz = math.ceil((z1 - z0) / cell), used = {} }
end

-- Every cell whose centre lies inside the box (centre cx, cz; size w, d).
local function cells(g: Grid, cx: number, cz: number, w: number, d: number): { number }
	local out = {}
	local i1 = math.max(math.ceil((cx - w / 2 - g.x0) / g.cell - 0.5), 0)
	local i2 = math.min(math.floor((cx + w / 2 - g.x0) / g.cell - 0.5), g.nx - 1)
	local j1 = math.max(math.ceil((cz - d / 2 - g.z0) / g.cell - 0.5), 0)
	local j2 = math.min(math.floor((cz + d / 2 - g.z0) / g.cell - 0.5), g.nz - 1)
	for j = j1, j2 do
		for i = i1, i2 do
			table.insert(out, j * g.nx + i)
		end
	end
	return out
end

local function free(g: Grid, list: { number }): boolean
	for _, k in list do
		if g.used[k] then
			return false
		end
	end
	return true
end

local function mark(g: Grid, list: { number })
	for _, k in list do
		g.used[k] = true
	end
end

-- Candidate centres in a rect for a w x d footprint: front rows first (or back rows first), then from the middle out.
local function candidates(r: Rect, w: number, d: number, step: number, backFirst: boolean): { { number } }
	local out = {}
	if w > r[2] - r[1] + 1e-6 or d > r[4] - r[3] + 1e-6 then
		return out
	end
	local xs, zs = {}, {}
	local mid = (r[1] + r[2]) / 2
	local half = (r[2] - r[1] - w) / 2
	xs[1] = mid
	local k = 1
	while k * step <= half + 1e-6 do
		table.insert(xs, mid - k * step)
		table.insert(xs, mid + k * step)
		k += 1
	end
	if half > 0 and (k - 1) * step < half - 1e-6 then
		table.insert(xs, mid - half)
		table.insert(xs, mid + half)
	end
	local zFront, zBack = r[3] + d / 2, r[4] - d / 2
	local z = zFront
	while z <= zBack + 1e-6 do
		table.insert(zs, z)
		z += step
	end
	if #zs == 0 or zs[#zs] < zBack - 1e-6 then
		table.insert(zs, zBack)
	end
	if backFirst then
		local rev = {}
		for i = #zs, 1, -1 do
			table.insert(rev, zs[i])
		end
		zs = rev
	end
	for _, zz in zs do
		for _, xx in xs do
			table.insert(out, { xx, zz })
		end
	end
	return out
end

local function byAge(a: Animal, b: Animal): boolean
	if a.t ~= b.t then
		return a.t < b.t
	end
	return a.uid < b.uid
end

local function byArea(a: Animal, b: Animal): boolean
	local aa, bb = a.w * a.d, b.w * b.d
	if math.abs(aa - bb) > 1e-6 then
		return aa > bb
	end
	return byAge(a, b)
end

-- The 12 spot markers' positions (GameConfig.Plot.spots: rows front to back, left to right).
function PlotLayout.spots(cfg: any): { { number } }
	local out = {}
	for _, z in cfg.spots.z do
		for _, x in cfg.spots.x do
			table.insert(out, { x, z })
		end
	end
	return out
end

function PlotLayout.layout(animals: { Animal }, open: number, cfg: any): { [string]: Place }
	local gap, cell = cfg.gap, cfg.cell
	local areas: { { name: string, rect: Rect } } = { { name = "paddock", rect = cfg.paddock } }
	for i = 1, math.clamp(open, 0, #cfg.expansions) do
		table.insert(areas, { name = `expansion{i}`, rect = cfg.expansions[i] })
	end
	local all: { Rect } = { cfg.paddock, cfg.giants }
	for _, r in cfg.expansions do
		table.insert(all, r)
	end
	local g = newGrid(all, cell)
	for _, b in cfg.blockers do
		mark(g, cells(g, b[1], b[2], b[3], b[4]))
	end

	local out: { [string]: Place } = {}
	local order = table.clone(animals)
	table.sort(order, byAge)

	-- 1. the spot markers, oldest first
	local spots = PlotLayout.spots(cfg)
	local nextSpot = 1
	local rest: { Animal } = {}
	for _, a in order do
		if nextSpot <= #spots and math.max(a.w, a.d) <= cfg.spotFits then
			local s = spots[nextSpot]
			out[a.uid] = { x = s[1], z = s[2], yaw = 0, scale = 1, area = "spot", spot = nextSpot }
			mark(g, cells(g, s[1], s[2], a.w + 2 * gap, a.d + 2 * gap))
			nextSpot += 1
		else
			table.insert(rest, a)
		end
	end

	-- a giant: side-on (its length along x) in the giants' area, back rows first, as large as the room left allows
	local function placeGiant(a: Animal)
		local scale = 1
		while true do
			local w, d = a.d * scale, a.w * scale
			for _, c in candidates(cfg.giants, w, d, cell, true) do
				local list = cells(g, c[1], c[2], w + 2 * gap, d + 2 * gap)
				if free(g, list) then
					mark(g, list)
					out[a.uid] = { x = c[1], z = c[2], yaw = 90, scale = scale, area = "giant" }
					return
				end
			end
			if scale <= cfg.giantMinScale + 1e-6 then
				break
			end
			scale = math.max(cfg.giantMinScale, math.floor((scale - cfg.giantStep) * 1000 + 0.5) / 1000)
		end
		-- no room at all: the smallest size at the back middle, overlapping (the plot is very crowded)
		local r = cfg.giants
		local s = cfg.giantMinScale
		out[a.uid] = { x = (r[1] + r[2]) / 2, z = r[4] - a.w * s / 2, yaw = 90, scale = s, area = "giant" }
	end

	-- too big for every open area even when it is empty: a giant whatever else stands on the plot
	local function tooBig(a: Animal): boolean
		for _, area in areas do
			local r = area.rect
			if a.w <= r[2] - r[1] + 1e-6 and a.d <= r[4] - r[3] + 1e-6 then
				return false
			end
		end
		return true
	end

	-- 2. the giants first, biggest first
	table.sort(rest, byArea)
	local others: { Animal } = {}
	for _, a in rest do
		if tooBig(a) then
			placeGiant(a)
		else
			table.insert(others, a)
		end
	end

	-- 3. free ground in the paddock, then the open expansions, biggest first; no room makes a giant of it
	for _, a in others do
		local placed = false
		for _, area in areas do
			for _, c in candidates(area.rect, a.w, a.d, cell, false) do
				local list = cells(g, c[1], c[2], a.w + 2 * gap, a.d + 2 * gap)
				if free(g, list) then
					mark(g, list)
					out[a.uid] = { x = c[1], z = c[2], yaw = 0, scale = 1, area = area.name }
					placed = true
					break
				end
			end
			if placed then
				break
			end
		end
		if not placed then
			placeGiant(a)
		end
	end
	return out
end

-- How many expansions a plot of this space has open (GameConfig.Plot.expansionAt).
function PlotLayout.openFor(space: number, cfg: any): number
	local n = 0
	for _, at in cfg.expansionAt do
		if space >= at then
			n += 1
		end
	end
	return n
end

return PlotLayout
