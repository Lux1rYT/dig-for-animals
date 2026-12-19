--!strict
-- Dig for Animals: FxVoxel (client)
-- Install: StarterPlayerScripts/Client/Controllers/FxVoxel (ModuleScript)
--
-- Stud and voxel pieces for the effects (round 2 of the rare-find VFX, 2026-11-30). Max is remodelling every animal
-- as a stud/voxel creature ("tweak the look first"), so the effects are built from the same toy bricks:
--   brick(size, colour, dark, parent)        a studded brick or plate with a dark edge; place(cf, scale) moves it
--   tileRing(cf, radius, palette, parent)    a ring of studded tiles with chase lights running round (a brick magic
--                                            circle); pops in tile by tile
--   cubeHoop(radius, count, size, ...)       a ring of cubes welded to one root: turning it is one CFrame write
--   star(at, size, colour, dark, parent)     a 3D pixel star (a plus of cubes) that pops and spins away
--   brickBurst(at, colours, ...)             studded bricks thrown out that bounce on the floor and shrink away
--   cubeShock(cf, r0, r1, seconds, ...)      a ring of cubes flying outward along the ground (or standing up)
-- Everything moves on FxKit's effect clock (so a frozen frame is exact), is client-only, never collides, never
-- queried, casts no shadow, and cleans itself up. Settings: RareFxConfig.Voxel.
-- Status: run in Studio 2026-11-30 on a test stage: tile rings, cube hoops, pixel stars, brick bursts and cube shocks
-- seen on frozen frames in auras, a cut-scene and the shovel equip. Not wired into the game.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local Config = require(GameShared:WaitForChild("RareFxConfig")) :: any
local FxKit = require(script.Parent:WaitForChild("FxKit"))

local FxVoxel = {}

local V = Config.Voxel
local UP = Vector3.new(0, 1, 0)
local rng = Random.new()

-- The square particle that ships with every Roblox client (no upload): pixel sparkles and blocky streaks.
FxVoxel.SQUARE = "rbxasset://textures/particles/SquareParticle.png"

---------------------------------------------------------------------------------------------------------------------
-- Brick
---------------------------------------------------------------------------------------------------------------------

export type Brick = {
	body: Part,
	place: (cf: CFrame, scale: number?) -> (),
	fade: (transparency: number) -> (),
	destroy: () -> (),
}

-- A studded brick: a block with round studs on its top face (one per stud of width and depth) and a dark edge.
function FxVoxel.brick(size: Vector3, colour: Color3, dark: Color3, parent: Instance, neon: boolean?): Brick
	local body = FxKit.cube(1, colour, dark, parent, neon)
	body.Size = size
	local nx = math.max(1, math.floor(size.X + 0.5))
	local nz = math.max(1, math.floor(size.Z + 0.5))
	local diameter = math.min(size.X / nx, size.Z / nz) * V.studShare
	local height = diameter * 0.32
	local studs = {}
	for i = 1, nx do
		for j = 1, nz do
			local stud = FxKit.part({
				Name = "Stud",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(height, diameter, diameter),
				Color = body.Color,
				Material = body.Material,
			}, parent)
			local offset = CFrame.new((i - (nx + 1) / 2) * size.X / nx, size.Y / 2 + height / 2, (j - (nz + 1) / 2) * size.Z / nz)
				* CFrame.Angles(0, 0, math.rad(90))
			table.insert(studs, { part = stud, offset = offset, size = stud.Size })
		end
	end
	return {
		body = body,
		place = function(cf: CFrame, scale: number?)
			local s = scale or 1
			if s ~= 1 then
				body.Size = size * math.max(0.02, s)
			elseif body.Size ~= size then
				body.Size = size
			end
			body.CFrame = cf
			for _, stud in studs do
				stud.part.Size = stud.size * math.max(0.02, s)
				local o = stud.offset
				stud.part.CFrame = cf * (CFrame.new(o.Position * s) * o.Rotation)
			end
		end,
		fade = function(transparency: number)
			body.Transparency = transparency
			local box = body:FindFirstChildOfClass("SelectionBox")
			if box then
				box.Transparency = transparency
			end
			for _, stud in studs do
				stud.part.Transparency = transparency
			end
		end,
		destroy = function()
			body:Destroy()
			for _, stud in studs do
				stud.part:Destroy()
			end
		end,
	}
end

---------------------------------------------------------------------------------------------------------------------
-- Tile ring: a brick magic circle with chase lights
---------------------------------------------------------------------------------------------------------------------

export type TileRing = {
	place: (cf: CFrame) -> (),
	step: (dt: number) -> (),
	set: (alpha: number) -> (),
	destroy: () -> (),
}

-- cf: centre and normal (UpVector; studs point that way). Tiles alternate the main and accent colours; a few run
-- white-hot and Neon round the ring like chase lights. Pops in tile by tile over popSeconds.
function FxVoxel.tileRing(cf: CFrame, radius: number, pal: FxKit.Palette, parent: Instance, opts: { [string]: any }?): TileRing
	local o = opts or {}
	local tile = V.tile * (o.scale or 1)
	local count = math.max(V.minTiles, math.floor(2 * math.pi * radius / (tile * 1.18)))
	local tiles = {}
	for i = 1, count do
		local colour = if pal.rainbow then FxKit.rgb(Config.Rainbow[(i - 1) % #Config.Rainbow + 1]) elseif i % 4 == 0 then pal.accent else pal.main
		local b = FxVoxel.brick(Vector3.new(tile, tile * 0.36, tile), colour, pal.dark, parent)
		table.insert(tiles, { brick = b, colour = colour, angle = (i - 1) / count * math.pi * 2, lit = false })
	end
	local frame = cf
	local age = 0
	local pop = o.popSeconds or V.popSeconds
	local alpha = 1
	local chase = 0
	local function layout()
		for i, t in tiles do
			-- each tile rises out of the ground in turn, overshooting a little
			local born = (i - 1) / #tiles * pop * 0.7
			local p = math.clamp((age - born) / (pop * 0.3), 0, 1)
			local s = FxKit.easeBack(p)
			local pos = CFrame.Angles(0, t.angle, 0) * CFrame.new(0, (s - 1) * tile * 0.8, -radius)
			t.brick.place(frame * pos, math.max(0.02, s))
		end
	end
	layout()
	return {
		place = function(newCf: CFrame)
			frame = newCf
			layout()
		end,
		step = function(dt: number)
			age += dt
			if age <= pop + 0.1 then
				layout()
			end
			-- chase lights: every `chaseGap`-th tile is lit, the pattern runs round
			chase = (chase + dt * V.chaseSpeed) % #tiles
			for i, t in tiles do
				local lit = ((i - 1 + math.floor(chase)) % V.chaseGap) == 0
				if lit ~= t.lit then
					t.lit = lit
					t.brick.body.Color = if lit then FxKit.neonColor(pal.hot):Lerp(pal.hot, 0.35) else t.colour
					t.brick.body.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
				end
			end
		end,
		set = function(a: number)
			if math.abs(a - alpha) < 0.01 then
				return
			end
			alpha = a
			for _, t in tiles do
				t.brick.fade(1 - a)
			end
		end,
		destroy = function()
			for _, t in tiles do
				t.brick.destroy()
			end
		end,
	}
end

---------------------------------------------------------------------------------------------------------------------
-- Cube hoop: a ring of cubes welded to one anchored root, so turning the whole hoop is one CFrame write
---------------------------------------------------------------------------------------------------------------------

export type CubeHoop = { root: Part, place: (cf: CFrame) -> (), destroy: () -> () }

function FxVoxel.cubeHoop(radius: number, count: number, size: number, colours: { Color3 }, dark: Color3, parent: Instance): CubeHoop
	local root = FxKit.anchor(CFrame.new(), parent)
	root.Name = "HoopRoot"
	for i = 1, count do
		local a = (i - 1) / count * math.pi * 2
		local cube = FxKit.cube(size, colours[(i - 1) % #colours + 1], dark, parent, i % 2 == 0)
		cube.CFrame = root.CFrame * CFrame.new(math.cos(a) * radius, 0, math.sin(a) * radius) * CFrame.Angles(0, -a, math.rad(45))
		cube.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = cube
		weld.Parent = cube
		cube.Anchored = false -- only after the weld, so it never drops for a frame
	end
	return {
		root = root,
		place = function(cf: CFrame)
			root.CFrame = cf
		end,
		destroy = function()
			root:Destroy()
		end,
	}
end

---------------------------------------------------------------------------------------------------------------------
-- Pixel star: a plus of cubes that pops up, turns 90 degrees and shrinks away
---------------------------------------------------------------------------------------------------------------------

function FxVoxel.star(at: Vector3, size: number, colour: Color3, dark: Color3, parent: Instance, life: number?, facing: Vector3?)
	local seconds = life or V.starSeconds
	local cubes = {}
	local arms = { Vector3.zero, Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, -1, 0) }
	for i, arm in arms do
		local cube = FxKit.cube(size, if i == 1 then colour:Lerp(Color3.new(1, 1, 1), 0.5) else colour, dark, parent, true)
		table.insert(cubes, { part = cube, arm = arm })
	end
	local camera = Workspace.CurrentCamera
	local look = facing or (if camera then (camera.CFrame.Position - at).Unit else Vector3.new(0, 0, -1))
	local base = CFrame.lookAt(at, at + look)
	FxKit.over(seconds, function(p: number)
		local s = if p < 0.35 then FxKit.easeBack(p / 0.35) else 1 - FxKit.ease((p - 0.35) / 0.65)
		local turn = base * CFrame.Angles(0, 0, p * math.pi * 0.5)
		for _, c in cubes do
			c.part.Size = Vector3.one * math.max(0.02, size * s)
			c.part.CFrame = turn * CFrame.new(c.arm * size * s)
		end
	end, function()
		for _, c in cubes do
			c.part:Destroy()
		end
	end)
end

---------------------------------------------------------------------------------------------------------------------
-- Brick burst: studded bricks thrown out that land, bounce and shrink away (toy confetti)
---------------------------------------------------------------------------------------------------------------------

local function floorBelow(at: Vector3): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { FxKit.Folder() }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	params.IgnoreWater = true
	local hit = Workspace:Raycast(at + UP * 1.5, Vector3.new(0, -40, 0), params)
	-- 2026-12-19: the props' unseen collision boxes (the world's SolidPass, attribute SolidPass) are not a floor; bricks
	-- landed in mid-air on one. Look past them (a few at most stand under one point).
	for _ = 1, 4 do
		if not (hit and hit.Instance:GetAttribute("SolidPass") ~= nil) then
			break
		end
		params:AddToFilter(hit.Instance)
		hit = Workspace:Raycast(at + UP * 1.5, Vector3.new(0, -40, 0), params)
	end
	return if hit then hit.Position.Y else at.Y - 2
end

function FxVoxel.brickBurst(at: Vector3, colours: { Color3 }, dark: Color3, count: number, scale: number, parent: Instance, toward: Vector3?, floorY: number?)
	local floor = floorY or floorBelow(at)
	local bias = toward or Vector3.zero
	local bricks = {}
	for i = 1, count do
		local long = i % 3 == 0
		local size = (if long then Vector3.new(2, 0.6, 1) else Vector3.new(1, 0.6, 1)) * V.brickScale * scale * rng:NextNumber(0.85, 1.15)
		local b = FxVoxel.brick(size, colours[(i - 1) % #colours + 1], dark, parent, i % 4 == 0)
		local dir = rng:NextUnitVector() + bias * 0.6 + UP * 1.2
		dir = if dir.Magnitude > 1e-3 then dir.Unit else UP
		table.insert(bricks, {
			brick = b,
			half = size.Y * 0.5,
			pos = at,
			v = dir * rng:NextNumber(V.burstSpeed[1], V.burstSpeed[2]) * scale,
			rot = CFrame.Angles(rng:NextNumber(0, 6.3), rng:NextNumber(0, 6.3), rng:NextNumber(0, 6.3)),
			spin = Vector3.new(rng:NextNumber(-10, 10), rng:NextNumber(-10, 10), rng:NextNumber(-10, 10)),
			landed = 0,
		})
	end
	local t = 0
	local life = V.burstLife
	local gravity = V.gravity * scale
	FxKit.animate(function(dt: number): boolean
		t += dt
		local shrink = 1 - FxKit.ease((t - life * 0.65) / (life * 0.35))
		for _, b in bricks do
			b.v -= UP * gravity * dt
			b.pos += b.v * dt
			if b.pos.Y - b.half < floor then
				b.pos = Vector3.new(b.pos.X, floor + b.half, b.pos.Z)
				if b.v.Y < 0 then
					b.landed += 1
					b.v = Vector3.new(b.v.X * 0.6, -b.v.Y * V.bounce, b.v.Z * 0.6)
					b.spin *= 0.5
					-- after a bounce or two it settles flat on the floor, the way a brick lands
					if b.landed >= 2 then
						local _, yaw, _ = b.rot:ToEulerAnglesYXZ()
						b.rot = CFrame.Angles(0, yaw, 0)
						b.spin = Vector3.zero
					end
				end
			end
			b.rot = b.rot * CFrame.Angles(b.spin.X * dt, b.spin.Y * dt, b.spin.Z * dt)
			b.brick.place(CFrame.new(b.pos) * b.rot, math.max(0.02, shrink))
		end
		if t >= life then
			for _, b in bricks do
				b.brick.destroy()
			end
			return false
		end
		return true
	end)
end

---------------------------------------------------------------------------------------------------------------------
-- Cube shock: a ring of cubes flying outward, turning and shrinking (the voxel shock wave)
---------------------------------------------------------------------------------------------------------------------

function FxVoxel.cubeShock(cf: CFrame, r0: number, r1: number, seconds: number, pal: FxKit.Palette, parent: Instance, count: number?, size: number?)
	local n = count or V.shockCubes
	local edge = size or math.max(0.3, r1 * 0.07)
	local cubes = {}
	for i = 1, n do
		local colour = if i % 2 == 0 then pal.hot elseif pal.rainbow then FxKit.rgb(Config.Rainbow[(i - 1) % #Config.Rainbow + 1]) else pal.main
		table.insert(cubes, { part = FxKit.cube(edge, colour, pal.dark, parent, i % 2 == 0), angle = (i - 1) / n * math.pi * 2 })
	end
	FxKit.over(seconds, function(p: number)
		local e = FxKit.easeOut(p)
		local r = r0 + (r1 - r0) * e
		local s = math.max(0.02, edge * (1 - p) ^ 0.7)
		for _, c in cubes do
			c.part.Size = Vector3.one * s
			c.part.CFrame = cf * CFrame.Angles(0, c.angle, 0) * CFrame.new(0, 0, -r) * CFrame.Angles(p * 4, p * 3, 0)
		end
	end, function()
		for _, c in cubes do
			c.part:Destroy()
		end
	end)
end

return FxVoxel
