--!strict
-- Automatic checks for the world (WORLD_BRIEF section 14). Edit time only.
--   Checks.digCylinder(root, cfg)  parts that reach inside the clear dig cylinder (must be 0)
--   Checks.digVolume(root, cfg)    the same for any pit: the cylinder of a round pit, the square prism of a square one
--   Checks.unanchored(root)        parts that are not anchored (must be 0)
-- Anything with the attribute TestOnly, and anything under a folder named _Test, is left out.
-- Status: run in Studio 2026-11-27 on the CP1 greyboxes; digVolume's square branch 2026-11-29. The pit-floor
-- exception: run in Studio 2026-12-02 (every check passes with the bottom cap; self-test 1b found).

local Checks = {}

local function skipped(inst: Instance, root: Instance): boolean
	local node: Instance? = inst
	while node and node ~= root do
		if node:GetAttribute("TestOnly") == true or node.Name == "_Test" then
			return true
		end
		node = node.Parent
	end
	return false
end

-- The corners that span a part's shape (a wedge has six).
local function corners(p: BasePart): { Vector3 }
	local s = p.Size / 2
	local cf = p.CFrame
	local list = {}
	if p:IsA("WedgePart") then
		for _, x in { -1, 1 } do
			table.insert(list, cf * Vector3.new(x * s.X, -s.Y, -s.Z))
			table.insert(list, cf * Vector3.new(x * s.X, -s.Y, s.Z))
			table.insert(list, cf * Vector3.new(x * s.X, s.Y, s.Z))
		end
	else
		for _, x in { -1, 1 } do
			for _, y in { -1, 1 } do
				for _, z in { -1, 1 } do
					table.insert(list, cf * Vector3.new(x * s.X, y * s.Y, z * s.Z))
				end
			end
		end
	end
	return list
end

local function cross(o: Vector2, a: Vector2, b: Vector2): number
	return (a.X - o.X) * (b.Y - o.Y) - (a.Y - o.Y) * (b.X - o.X)
end

-- Convex hull of 2D points (monotone chain), counter-clockwise.
local function hull(points: { Vector2 }): { Vector2 }
	table.sort(points, function(a, b)
		return if a.X == b.X then a.Y < b.Y else a.X < b.X
	end)
	local lower: { Vector2 } = {}
	for _, p in points do
		while #lower >= 2 and cross(lower[#lower - 1], lower[#lower], p) <= 0 do
			table.remove(lower)
		end
		table.insert(lower, p)
	end
	local upper: { Vector2 } = {}
	for i = #points, 1, -1 do
		local p = points[i]
		while #upper >= 2 and cross(upper[#upper - 1], upper[#upper], p) <= 0 do
			table.remove(upper)
		end
		table.insert(upper, p)
	end
	table.remove(lower)
	table.remove(upper)
	for _, p in upper do
		table.insert(lower, p)
	end
	return lower
end

-- Distance from point q to a convex polygon; 0 when q is inside it.
local function distanceToPolygon(poly: { Vector2 }, q: Vector2): number
	if #poly == 1 then
		return (poly[1] - q).Magnitude
	end
	local inside = #poly >= 3
	local best = math.huge
	for i = 1, #poly do
		local a, b = poly[i], poly[i % #poly + 1]
		if cross(a, b, q) < 0 then
			inside = false
		end
		local ab = b - a
		local t = if ab.Magnitude > 0 then math.clamp((q - a):Dot(ab) / ab:Dot(ab), 0, 1) else 0
		best = math.min(best, (a + ab * t - q).Magnitude)
	end
	return if inside then 0 else best
end

-- How close a part's footprint comes to the pit axis, and its lowest and highest point.
function Checks.footprint(p: BasePart, axis: Vector3): (number, number, number)
	local lo, hi = math.huge, -math.huge
	local flat: { Vector2 } = {}
	for _, c in corners(p) do
		lo = math.min(lo, c.Y)
		hi = math.max(hi, c.Y)
		table.insert(flat, Vector2.new(c.X, c.Z))
	end
	local q = Vector2.new(axis.X, axis.Z)
	if p:IsA("Part") and (p.Shape == Enum.PartType.Cylinder or p.Shape == Enum.PartType.Ball) then
		local upright = p.Shape == Enum.PartType.Ball or math.abs(p.CFrame.XVector.Y) > 0.999
		if upright then
			local radius = math.min(p.Size.Y, p.Size.Z) / 2
			return math.max(0, (Vector2.new(p.Position.X, p.Position.Z) - q).Magnitude - radius), lo, hi
		end
	end
	return distanceToPolygon(hull(flat), q), lo, hi
end

-- The pit's floor under the deepest built band (SharedBuild's bottom cap, Max 2026-12-02) may span the pit: a part is
-- let through when it, or a parent up to `root`, carries the attribute PitFloor and its top is no higher than the
-- deepest built band's bottom (the last DigVolume's bottom) plus PIT_FLOOR_TOLERANCE. Anything higher still counts.
local PIT_FLOOR_TOLERANCE = 0.1 -- studs: the cap's glowing cracks stand 0.05 proud of its top, so their faces never share a plane

function Checks.pitFloorTop(cfg: any): number
	return cfg.ORIGIN.Y - cfg.SURFACE_THICKNESS - cfg.BuiltBiomes * cfg.BIOME_HEIGHT
end

local function pitFloor(inst: Instance, root: Instance, hi: number, cfg: any): boolean
	if hi > Checks.pitFloorTop(cfg) + PIT_FLOOR_TOLERANCE then
		return false
	end
	local node: Instance? = inst
	while node and node ~= root do
		if node:GetAttribute("PitFloor") == true then
			return true
		end
		node = node.Parent
	end
	return false
end

-- Parts that reach inside the dig cylinder below the dig floor's start level (the pit's floor under the deepest
-- built band excepted, see pitFloor).
function Checks.digCylinder(root: Instance, cfg: any): (number, { string })
	local axis = cfg.ORIGIN
	local limit = cfg.ORIGIN.Y - cfg.DIG_START_DEPTH
	local count, list = 0, {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not skipped(d, root) then
			local near, lo, hi = Checks.footprint(d, axis)
			if near < cfg.PIT_RADIUS - 0.01 and lo < limit - 0.01 and not pitFloor(d, root, hi, cfg) then
				count += 1
				if #list < 10 then
					table.insert(list, string.format("%s (%.2f studs from the axis, needs %.2f)", d:GetFullName(), near, cfg.PIT_RADIUS))
				end
			end
		end
	end
	return count, list
end

-- Does a convex polygon (counter-clockwise or clockwise) overlap the open square of half-size `half` round `c`?
local function overlapsSquare(poly: { Vector2 }, c: Vector2, half: number): boolean
	local square = { c + Vector2.new(-half, -half), c + Vector2.new(half, -half), c + Vector2.new(half, half), c + Vector2.new(-half, half) }
	local function separated(axis: Vector2): boolean
		local minA, maxA, minB, maxB = math.huge, -math.huge, math.huge, -math.huge
		for _, p in poly do
			local v = p:Dot(axis)
			minA, maxA = math.min(minA, v), math.max(maxA, v)
		end
		for _, p in square do
			local v = p:Dot(axis)
			minB, maxB = math.min(minB, v), math.max(maxB, v)
		end
		return maxA <= minB or maxB <= minA
	end
	if separated(Vector2.new(1, 0)) or separated(Vector2.new(0, 1)) then
		return false
	end
	for i = 1, #poly do
		local edge = poly[i % #poly + 1] - poly[i]
		if edge.Magnitude > 1e-6 and separated(Vector2.new(-edge.Y, edge.X).Unit) then
			return false
		end
	end
	return true
end

-- Parts that reach inside the dig volume below the dig floor's start level. A round pit's volume is the cylinder
-- (Checks.digCylinder); a square pit's is the whole square prism, corners included. Round parts are tested by
-- the hull of their bounding box, which can only over-report.
function Checks.digVolume(root: Instance, cfg: any): (number, { string })
	if cfg.PIT_SHAPE ~= "square" then
		return Checks.digCylinder(root, cfg)
	end
	local centre = Vector2.new(cfg.ORIGIN.X, cfg.ORIGIN.Z)
	local limit = cfg.ORIGIN.Y - cfg.DIG_START_DEPTH
	local count, list = 0, {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not skipped(d, root) then
			local lo = math.huge
			local flat: { Vector2 } = {}
			for _, c in corners(d) do
				lo = math.min(lo, c.Y)
				table.insert(flat, Vector2.new(c.X, c.Z))
			end
			if lo < limit - 0.01 and overlapsSquare(hull(flat), centre, cfg.PIT_RADIUS - 0.01) then
				count += 1
				if #list < 10 then
					table.insert(list, d:GetFullName())
				end
			end
		end
	end
	return count, list
end

function Checks.unanchored(root: Instance): (number, { string })
	local count, list = 0, {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and not d.Anchored and not skipped(d, root) then
			count += 1
			if #list < 10 then
				table.insert(list, d:GetFullName())
			end
		end
	end
	return count, list
end

function Checks.count(root: Instance): (number, number)
	local parts, all = 0, 0
	for _, d in root:GetDescendants() do
		all += 1
		if d:IsA("BasePart") then
			parts += 1
		end
	end
	return parts, all
end

return Checks
