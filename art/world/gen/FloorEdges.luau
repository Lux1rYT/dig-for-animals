--!strict
-- FloorEdges: does the game's dirt floor at a stop run into a wall, or end at a low curb? (world session, 2026-12-05)
-- Max (through the master chat, 2026-12-05): "create so u cant see the edge of the "mud" floor/circle on the different
-- levels on each biome ... Make it connect to the biomes "wall" so it looks good and u just dont see the edge."
-- At a stop the game draws dirt at the stop height out to the first wall (src/Shared/GroundFill.luau, GameConfig
-- GroundFill). Where that first wall is a terrace whose top is only a little above the dirt, the dirt ends at a low step
-- all along the terrace's ring: from the fall and from the stop it reads as the edge of a mud circle. A terrace whose top
-- is at least `wallStuds` above the dirt reads as a wall; one under the dirt is covered.
-- This scan mirrors GroundFill's rays (`rays` level rays from the pit's edge at the dirt plus `probe`, going on through
-- see-through parts and parts narrower than `minWallWidth`), then looks at the surface just past each ray's hit: a top
-- between `minStep` and `wallStuds` above the dirt is a low step. A height is flagged when at least `minRays` rays find
-- one. Read-only: it builds nothing.
-- Status: ran 2026-12-05 as an execute_luau prototype on biomes 1-5; this module: reviewed, not run (2026-12-05).

local Workspace = game:GetService("Workspace")

local FloorEdges = {}

-- GroundFill's numbers (GameConfig.GroundFill, read 2026-12-05) and the scan's own.
FloorEdges.P = { rays = 120, probe = 0.6, minWallWidth = 6, maxRadius = 190, minStep = 0.3, wallStuds = 8, minRays = 6, look = 1.5, from = 40 }

-- The stop ranges per level, band-relative, shallowest first. Final rule (Max, 2026-12-05: "lets do first level";
-- GameConfig.Drop.reach, src/Shared/Pure/DropMath.reach): a stop lands `firstLevelStuds` (20) under level I's top, the
-- crust ceiling at +120, and `intoStuds` (10) under the top line of levels II and III (+85.333, +42.667); with a head
-- start it goes down to 1 over the level's bottom line. `FloorEdges.levels()` reads both numbers from
-- ReplicatedStorage.Game.GameConfig when DropShots.install has put it there, else uses these defaults.
-- `LEVELS_WIDE` is every level at 10 (level I from +110). The earlier trial (intoStuds 20 everywhere) was
-- { { 100, 86.3 }, { 65.3, 43.7 }, { 22.7, 1 } }.
FloorEdges.TOPS = { 120, 128 * 2 / 3, 128 / 3 }
FloorEdges.BOTTOMS = { 86.3, 43.7, 1 }
FloorEdges.LEVELS = { { 100, 86.3 }, { 75.3, 43.7 }, { 32.7, 1 } }
FloorEdges.LEVELS_WIDE = { { 110, 86.3 }, { 75.3, 43.7 }, { 32.7, 1 } }

-- The stop ranges from the game's numbers (defaults: firstLevelStuds 20, intoStuds 10).
function FloorEdges.levels(): { { number } }
	local into, first = 10, 20
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Game")
	local mod = folder and folder:FindFirstChild("GameConfig")
	if mod and mod:IsA("ModuleScript") then
		local ok, GC = pcall(require, mod)
		local R = if ok and type(GC) == "table" and GC.Drop then GC.Drop.reach else nil
		if R then
			into = R.intoStuds or into
			first = R.firstLevelStuds or into
		end
	end
	local out = {}
	for i, top in FloorEdges.TOPS do
		local d = if i == 1 then first else into
		out[i] = { math.floor((top - d) * 10 + 0.5) / 10, FloorEdges.BOTTOMS[i] }
	end
	return out
end

local function skippable(p: Instance): boolean
	if not p:IsA("BasePart") then
		return true
	end
	if p.Transparency >= 0.9 then
		return true
	end
	return math.max(p.Size.X, p.Size.Z) < FloorEdges.P.minWallWidth
end

-- The first wall along a level ray, as GroundFill finds it: distance from the axis, the part, the point.
local function firstWall(params: RaycastParams, centre: Vector3, origin: Vector3, dir: Vector3, travelled: number): (number?, BasePart?, Vector3?)
	local P = FloorEdges.P
	for _ = 1, 24 do
		local hit = Workspace:Raycast(origin, dir * (P.maxRadius - travelled), params)
		if not hit then
			return nil, nil, nil
		end
		local reach = (Vector3.new(hit.Position.X, 0, hit.Position.Z) - Vector3.new(centre.X, 0, centre.Z)).Magnitude
		if skippable(hit.Instance) then
			origin = hit.Position + dir * 0.05
			travelled = reach + 0.05
		else
			return reach, hit.Instance :: BasePart, hit.Position
		end
	end
	return nil, nil, nil
end

-- One dirt height (world y): how many rays end at a low step, and the names of what they hit.
function FloorEdges.at(cfg: any, y: number): (number, { string })
	local P = FloorEdges.P
	local o = cfg.ORIGIN
	local world = Workspace:FindFirstChild("World")
	assert(world, "FloorEdges: Workspace.World is missing")
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { world }
	local low, names, seen = 0, {}, {}
	for i = 0, P.rays - 1 do
		local a = math.rad(i * 360 / P.rays)
		local dir = Vector3.new(math.sin(a), 0, -math.cos(a))
		local origin = Vector3.new(o.X, y + P.probe, o.Z) + dir * (cfg.PIT_RADIUS - 1)
		local reach, part, point = firstWall(params, o, origin, dir, cfg.PIT_RADIUS - 1)
		if reach and part and point then
			local top = Workspace:Raycast(Vector3.new(point.X, y + P.from, point.Z) + dir * P.look, Vector3.new(0, -(P.from + 5), 0), params)
			local step = if top then top.Position.Y - y else nil
			if step and step > P.minStep and step < P.wallStuds then
				low += 1
				local base = (part.Name:gsub("_%d+", ""))
				if not seen[base] then
					seen[base] = true
					table.insert(names, base)
				end
			end
		end
	end
	return low, names
end

-- Biome `index`: every stud of every level's stop range. Returns the flagged heights per level and a summary line.
function FloorEdges.biome(cfg: any, index: number, wide: boolean?): ({ { { h: number, rays: number, names: { string } } } }, string)
	local levels = if wide then FloorEdges.LEVELS_WIDE else FloorEdges.levels()
	local bottom = cfg.ORIGIN.Y - cfg.SURFACE_THICKNESS - index * cfg.BIOME_HEIGHT
	local out = {}
	local parts = {}
	for li, r in levels do
		local flagged = {}
		local h = r[1]
		while h >= r[2] - 0.01 do
			local rays, names = FloorEdges.at(cfg, bottom + h)
			if rays >= FloorEdges.P.minRays then
				table.insert(flagged, { h = h, rays = rays, names = names })
			end
			h -= 1
		end
		out[li] = flagged
		if #flagged == 0 then
			table.insert(parts, `L{li} clear`)
		else
			table.insert(parts, string.format("L%d low step at +%.1f to +%.1f (%s)", li, flagged[#flagged].h, flagged[1].h, table.concat(flagged[1].names, "/")))
		end
		task.wait()
	end
	return out, string.format("B%02d: %s", index, table.concat(parts, "; "))
end

return FloorEdges
