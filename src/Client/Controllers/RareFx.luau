--!strict
-- Dig for Animals: RareFx (client)
-- Install: StarterPlayerScripts/Client/Controllers/RareFx (ModuleScript)
--
-- Rare-find reveals and auras, drawn with FxKit and tuned in RareFxConfig. The pattern comes from the RNG-aura clips
-- Max sent on 2026-11-30: the rarer the roll, the bigger and longer the reveal, and a rare one keeps an aura.
--   RareFx.OneIn(animal) -> number           "1 in N" of this exact find (species chance x special traits)
--   RareFx.TierOf(oneIn) -> tier?            the reveal tier (RareFxConfig.Tiers), nil below the first
--   RareFx.ThemeOf(animal) -> (name, theme)  mutation's theme, else species', else rarity's
--   RareFx.Reveal(animal, at, opts) -> handle
--        at     where the animal stands (its feet), e.g. its den
--        opts   model     the animal's part; the caller shows it in opts.onImpact (the hit), the aura follows it
--               toward    unit vector from the den toward the viewer (default: toward the camera)
--               name, nameColour   the title's name line (the reveal card's display name)
--               onImpact  called at the hit: at once for small tiers, after the build-up for the cut-scenes
--               focus     false = the cut-scene leaves the camera alone
--        handle.tier, handle.oneIn, handle.impactAt (seconds to the hit), handle.seconds (whole length),
--        handle.Skip() (a click, a tap or the dig key does it too during a cut-scene)
--   RareFx.Aura(target, animal, level?, opts?) -> handle with Destroy() and SetVisible(on)
--        a persistent aura on a part or model; it ends by itself when the target leaves the world.
-- Cosmetic only: it plays the server's result and decides nothing (vault: "Genre Playbook - RNG and Collection Games").
-- Status: run in Studio 2026-11-30 on a test stage: odds and tiers; Great to Impossible auras; Amazing and Incredible
-- reveals seen on frozen frames. Not seen: Nice and Impossible reveals, the Neon, Frost, Earth and Sky themes, the camera
-- focus, the real shaft, a phone. Not wired into the game.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Odds = require(Shared:WaitForChild("Odds")) :: any
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local C = require(GameShared:WaitForChild("RareFxConfig")) :: any
local FxKit = require(script.Parent:WaitForChild("FxKit"))
local FxVoxel = require(script.Parent:WaitForChild("FxVoxel"))

local RareFx = {}

local UP = Vector3.new(0, 1, 0)
local L = C.AuraLimits
local V = C.Voxel
local VOXEL = C.Look == "Voxel" -- stud/voxel pieces (round 2) instead of round 1's smooth ones
local rng = Random.new()

-- In the voxel look, smooth star sprites become square pixels.
local function pixel(texture: string): string
	if VOXEL and (texture == "star4" or texture == "star8" or texture == C.Kit.sparkleTexture or texture == C.Kit.streakTexture) then
		return FxVoxel.SQUARE
	end
	return texture
end

---------------------------------------------------------------------------------------------------------------------
-- Odds, tier, theme
---------------------------------------------------------------------------------------------------------------------

local function traitOneIn(list: { any }, id: string): number
	local total, weight = 0, 0
	for _, row in list do
		total += row.weight
		if row.id == id then
			weight = row.weight
		end
	end
	return if weight > 0 then total / weight else 1
end

-- The species' share in its layer at no luck: a fallback when the server sent no chance.
local function baseSpeciesOneIn(species: string): number
	for _, layer in GameConfig.Biomes do
		local total, weight = 0, 0
		for _, tier in layer.tiers do
			total += tier.weight
			for _, a in tier.animals do
				if a.id == species then
					weight = tier.weight
				end
			end
		end
		if weight > 0 then
			return total / weight
		end
	end
	return 1
end

function RareFx.OneIn(animal: { [string]: any }): number
	local useLuck = not C.TierFromBaseOdds and type(animal.p) == "number" and animal.p > 0
	local n = if useLuck then 1 / animal.p else baseSpeciesOneIn(animal.species)
	if type(animal.mutation) == "string" and animal.mutation ~= "None" and animal.mutation ~= "" then
		n *= traitOneIn(GameConfig.Mutations, animal.mutation)
	end
	if type(animal.size) == "string" and C.TraitSizes[animal.size] then
		n *= traitOneIn(GameConfig.Sizes, animal.size)
	end
	return n
end

-- The tier for a "1 in N", raised to the rarity's floor (RareFxConfig.MinTierByRarity) when a rarity is given.
function RareFx.TierOf(oneIn: number, rarity: string?): { [string]: any }?
	local found = 0
	for i = #C.Tiers, 1, -1 do
		if oneIn >= C.Tiers[i].from then
			found = i
			break
		end
	end
	local floor = rarity and C.MinTierByRarity[rarity]
	if floor then
		for i, tier in C.Tiers do
			if tier.id == floor and i > found then
				found = i
			end
		end
	end
	return if found > 0 then C.Tiers[found] else nil
end

local function rarityOf(animal: { [string]: any }): string?
	local def = GameConfig.Animals[animal.species]
	return animal.rarity or (def and def.rarity)
end

function RareFx.ThemeOf(animal: { [string]: any }): (string, { [string]: any })
	local name = (animal.mutation and C.ThemeByMutation[animal.mutation])
		or C.ThemeBySpecies[animal.species]
		or C.ThemeByRarity[animal.rarity or (GameConfig.Animals[animal.species] and GameConfig.Animals[animal.species].rarity) or "Common"]
		or "Sky"
	return name, C.Themes[name] or C.Themes.Sky
end

local function rainbowColours(): { Color3 }
	local list = {}
	for _, c in C.Rainbow do
		table.insert(list, FxKit.rgb(c))
	end
	return list
end

-- Position and size of a part or a model.
local function bounds(target: Instance): (CFrame, Vector3)
	if target:IsA("BasePart") then
		return target.CFrame, target.Size
	elseif target:IsA("Model") then
		return target:GetBoundingBox()
	end
	return CFrame.new(), Vector3.new(3, 3, 3)
end

-- Where a circle goes: on the ground under the animal when the camera looks down on it, standing behind it (facing
-- the camera) when the camera looks across, as the dive camera does; tilted in between (RareFxConfig.AuraLimits).
-- Returns the frame and how flat it lies (0 standing .. 1 on the ground); a standing circle draws no fill, only lines
-- (seen 2026-11-30: an upright filled circle read as a soap bubble).
local function circleFrame(centre: Vector3, feet: Vector3, depth: number, toward: Vector3, radius: number): (CFrame, number)
	local camera = Workspace.CurrentCamera
	local k = 1
	if camera then
		local toCam = camera.CFrame.Position - centre
		if toCam.Magnitude > 1e-3 then
			local elevation = math.deg(math.asin(math.clamp(toCam.Unit.Y, -1, 1)))
			k = FxKit.ease((elevation - L.groundFrom) / (L.groundAt - L.groundFrom))
		end
	end
	local normal = (toward * (1 - k) + UP * k).Unit
	local behind = centre - toward * depth
	-- Standing up, the circle rests on the floor like a gate behind the animal instead of sinking into it
	-- (seen 2026-11-30: a centred circle was cut in half by the floor).
	local rest = feet.Y + radius * 0.94 - behind.Y
	if rest > 0 then
		behind += UP * rest
	end
	local onGround = feet + UP * C.Kit.circleLift
	return FxKit.facing(behind:Lerp(onGround, k), normal), k
end

local function flatToward(from: Vector3): Vector3
	local camera = Workspace.CurrentCamera
	if camera then
		local d = camera.CFrame.Position - from
		d = Vector3.new(d.X, 0, d.Z)
		if d.Magnitude > 1e-3 then
			return d.Unit
		end
	end
	return Vector3.new(0, 0, -1)
end

---------------------------------------------------------------------------------------------------------------------
-- Aura
---------------------------------------------------------------------------------------------------------------------

export type AuraHandle = { Destroy: () -> (), SetVisible: (on: boolean) -> () }

-- How a mote texture moves: up (light things) or down (snow, leaves).
local FALLING = { snow = true, leaf = true, petal = true }

function RareFx.Aura(target: Instance, animal: { [string]: any }, level: string?, opts: { [string]: any }?): AuraHandle
	local o = opts or {}
	local chosen = level
	if not chosen then
		local tier = RareFx.TierOf(RareFx.OneIn(animal), rarityOf(animal))
		chosen = if tier then C.Reveal[tier.id].aura else nil
	end
	local a = if chosen then C.Aura[chosen] else nil
	if not a then
		return { Destroy = function() end, SetVisible = function(_: boolean) end }
	end
	local _, theme = RareFx.ThemeOf(animal)
	local pal = FxKit.palette(theme)
	local rainbow = pal.rainbow
	local rainbowList = rainbowColours()

	local root = Instance.new("Model")
	root.Name = "RareAura"
	root.Parent = FxKit.Folder()
	local cf0, size = bounds(target)
	local reach = math.max(size.X, size.Y, size.Z)
	local s = math.clamp(reach / 3.5, 0.8, 2.4)
	local foot = math.clamp(math.max(size.X, size.Z) * 0.5 + 0.5, L.minFootprint, L.maxFootprint)
	local anchor = FxKit.anchor(cf0, root)

	-- Ground or backdrop circle.
	local circleRadius = math.max(foot, reach * 0.55) * a.circle
	local circle = if a.circle > 0 then FxKit.circle(CFrame.new(cf0.Position), circleRadius, pal, { star = a.star, ticks = 16 }, root) else nil
	if circle then
		circle.set(0)
	end
	-- Voxel look: a ring of studded tiles with chase lights just outside the circle (a brick magic circle).
	local tiles = if VOXEL and circle then FxVoxel.tileRing(CFrame.new(cf0.Position), circleRadius + V.tile * 0.35 * s, pal, root, { scale = math.clamp(s * 0.8, 0.8, 1.6) }) else nil
	if tiles then
		tiles.set(0)
	end
	local lastFrame: CFrame? = nil

	-- Hoops round the body: nearly flat (so they never cross the face), low first. Smooth look: a bright ring over a
	-- darker one with a bead running along it. Voxel look: a ring of cubes. Seen 2026-11-30: steep gyroscope rings
	-- read as wire bubbles and hid the animal.
	local orbits = {}
	local hoops = { { 0.12, 1.18, 7 }, { 0.42, 1.04, -11 }, { 0.86, 0.78, 9 } } -- height share, radius share, tilt
	local ringColours = { pal.hot, pal.main, pal.accent }
	for i = 1, a.orbit do
		local hoop = hoops[i]
		local r = math.max(foot, size.X * 0.5 + 0.4) * hoop[2]
		local entry: { [string]: any } = { r = r, y = (hoop[1] - 0.5) * size.Y, tilt = math.rad(hoop[3]), yaw = i * 1.3, speed = math.rad(L.spin.orbit * (if i % 2 == 0 then -0.7 else 1)), beadSpeed = 1.9 - i * 0.3, phase = i * 2.1 }
		if VOXEL then
			local colours = if rainbow then rainbowList else { ringColours[i], pal.hot, ringColours[i] }
			entry.hoop = FxVoxel.cubeHoop(r, V.hoopCubes[i] or 10, V.hoopCube * s, colours, pal.dark, root)
		else
			local width = 0.16 * s
			entry.under = FxKit.ringAdorn(anchor, r + width * 0.3, width * 1.6, pal.dark, 0.35)
			entry.ring = FxKit.ringAdorn(anchor, r, width, ringColours[i], 0.05)
			entry.bead = FxKit.make("SphereHandleAdornment", { Adornee = anchor, Radius = 0.2 * s, Color3 = pal.hot, AlwaysOnTop = false, ZIndex = 2 }, anchor)
		end
		table.insert(orbits, entry)
	end

	-- Voxel cubes orbiting (the voxel look, instead of the clips' crystals and hourglasses).
	local cubes = {}
	-- (none in the voxel look: its hoops are cubes already, see RareFxConfig.Voxel.hoopCubes)
	local cubeCount = if VOXEL then 0 else a.cubes + (if rainbow and a.cubes > 0 then 4 else 0)
	for i = 1, cubeCount do
		local colour = if rainbow then rainbowList[(i - 1) % #rainbowList + 1] else ({ pal.main, pal.accent, pal.hot })[(i - 1) % 3 + 1]
		local edge = rng:NextNumber(L.cubeSize[1], L.cubeSize[2]) * s
		local cube = FxKit.cube(edge, colour, pal.dark, root, i % 2 == 0)
		cube.Size = Vector3.one * 0.02
		table.insert(cubes, { part = cube, size = edge, phase = (i - 1) / math.max(1, cubeCount) * math.pi * 2, h = (rng:NextNumber() - 0.5) * size.Y * 0.7, r = foot * rng:NextNumber(0.95, 1.2), spin = Vector3.new(rng:NextNumber(-2, 2), rng:NextNumber(-2, 2), 0), speed = rng:NextNumber(0.7, 1.1) })
	end

	-- Particles: the theme's motes, white-hot twinkles, rising streaks from the ground.
	local emitters: { ParticleEmitter } = {}
	local body = FxKit.host(cf0, Vector3.new(size.X * 1.5, size.Y * 1.1, size.Z * 1.5), root)
	if a.motes > 0 then
		local falling = FALLING[theme.mote] == true
		table.insert(emitters, FxKit.emitter(body, {
			texture = pixel(theme.mote),
			color = { pal.main, pal.hot },
			rate = a.motes,
			life = { 1.4, 2.2 },
			speed = { 0.3, 0.9 },
			spread = 180,
			accel = Vector3.new(0, if falling then -1.2 else 1.1, 0),
			drag = 0.6,
			rot = { 0, 360 },
			spin = { -60, 60 },
			size = { { 0, 0 }, { 0.2, 0.42 * s }, { 0.8, 0.36 * s }, { 1, 0 } },
			le = 0.25,
			bright = 1.05,
		}))
	end
	if a.sparkle > 0 then
		table.insert(emitters, FxKit.emitter(body, {
			texture = pixel(C.Kit.sparkleTexture),
			color = pal.hot,
			rate = a.sparkle,
			life = { 0.45, 0.75 },
			rot = { if VOXEL then 45 else 0, if VOXEL then 45 else 0 },
			spin = { 60, 140 },
			size = { { 0, 0 }, { 0.35, 0.75 * s }, { 1, 0 } },
			le = 0.7,
			bright = 1.6,
			z = 1,
		}))
	end
	local ground = FxKit.host(CFrame.new(cf0.Position - Vector3.new(0, size.Y * 0.5, 0)), Vector3.new(foot * 1.6, 0.1, foot * 1.6), root)
	if a.streaks > 0 then
		table.insert(emitters, FxKit.emitter(ground, {
			texture = pixel(C.Kit.streakTexture),
			color = { pal.hot, pal.main },
			rate = a.streaks,
			life = { 0.55, 0.85 },
			speed = { 5, 8 },
			orient = Enum.ParticleOrientation.VelocityParallel,
			squash = 2.2,
			size = { { 0, 0.32 * s }, { 1, 0.08 * s } },
			alpha = { { 0, 0.2 }, { 0.7, 0.35 }, { 1, 1 } },
		}))
	end

	-- The theme's centrepiece.
	local motif: ((t: number, centre: Vector3, toward: Vector3) -> ())? = nil
	if a.motif then
		local kind = theme.motif
		if kind == "halo" then
			local haloAnchor = FxKit.anchor(cf0, root)
			local hr = math.max(0.6, math.min(size.X, size.Z) * 0.34)
			-- smooth: three flat rings; voxel: a ring of cubes (moved with the anchor below)
			local haloHoop = if VOXEL then FxVoxel.cubeHoop(hr, 10, 0.26 * s, { pal.hot, pal.main }, pal.dark, root) else nil
			if not haloHoop then
				FxKit.ringAdorn(haloAnchor, hr + 0.06 * s, 0.24 * s, pal.dark, 0.15, CFrame.new(0, -0.02, 0))
				FxKit.ringAdorn(haloAnchor, hr, 0.16 * s, pal.hot, 0)
				FxKit.ringAdorn(haloAnchor, hr - 0.05 * s, 0.06 * s, pal.main, 0, CFrame.new(0, 0.02, 0))
			end
			local rays = {}
			for i = 1, 8 do
				local ray = FxKit.cube(0.18 * s, if i % 2 == 0 then pal.main else pal.hot, pal.dark, root, true)
				ray.Size = Vector3.new(0.14, 0.14, 0.5) * s
				table.insert(rays, ray)
			end
			motif = function(t: number, centre: Vector3, _toward: Vector3)
				local top = centre + Vector3.new(0, size.Y * 0.5 + 0.55 * s + math.sin(t * 2.1) * 0.12 * s, 0)
				local turn = CFrame.Angles(0, t * 0.8, 0)
				haloAnchor.CFrame = CFrame.new(top) * turn
				if haloHoop then
					haloHoop.place(CFrame.new(top) * turn)
				end
				for i, ray in rays do
					local ang = (i - 1) / #rays * math.pi * 2
					local out = turn:VectorToWorldSpace(Vector3.new(math.cos(ang), 0, math.sin(ang)))
					local pos = top + out * (hr + 0.45 * s)
					ray.CFrame = CFrame.lookAt(pos, pos + out + Vector3.new(0, 0.35, 0))
				end
			end
		elseif kind == "wings" then
			-- Two wings behind the animal, each a fan of blocky feather planks (white-hot at the root, the main colour,
			-- accent tips) that beats slowly. Seen 2026-11-30: wings of single cubes read as a pile of boxes.
			local feathers = { { 62, 1.0, "hot" }, { 44, 1.35, "main" }, { 26, 1.6, "main" }, { 8, 1.7, "accent" }, { -10, 1.45, "accent" } }
			local span = math.max(size.X, size.Y) * 0.42
			local wings = {}
			for _, side in { -1, 1 } do
				for _, f in feathers do
					local colour = if f[3] == "hot" then pal.hot elseif f[3] == "accent" then pal.accent else pal.main
					local plank = FxKit.cube(1, colour, pal.dark, root, f[3] == "main")
					plank.Size = Vector3.new(span * f[2], 0.34 * s, 0.22 * s)
					table.insert(wings, { part = plank, side = side, angle = math.rad(f[1]), length = span * f[2] })
				end
			end
			motif = function(t: number, centre: Vector3, toward: Vector3)
				local right = UP:Cross(toward)
				right = if right.Magnitude > 1e-3 then right.Unit else Vector3.new(1, 0, 0)
				local beat = math.sin(t * 2.3) * math.rad(14)
				for _, w in wings do
					local pivot = centre - toward * (size.Z * 0.3) + right * (w.side * size.X * 0.18) + UP * (size.Y * 0.2)
					-- the feather's direction: out to its side, raised by its fan angle, the whole fan beating
					local out = right * w.side
					local dir = (out * math.cos(w.angle + beat) + UP * math.sin(w.angle + beat)).Unit
					local mid = pivot + dir * (w.length * 0.5) - toward * 0.25
					w.part.CFrame = CFrame.fromMatrix(mid, dir, dir:Cross(toward).Unit * -w.side)
				end
			end
		elseif kind == "shards" then
			local shards = {}
			for i = 1, 5 do
				local shard = FxKit.part({ Name = "Shard", Size = Vector3.new(0.34, 0.95, 0.34) * s, Color = if i % 2 == 0 then pal.accent else pal.main, Material = Enum.Material.SmoothPlastic }, root)
				FxKit.make("SelectionBox", { Adornee = shard, Color3 = pal.dark, LineThickness = 0.03 * s, SurfaceTransparency = 0.55, SurfaceColor3 = pal.hot }, shard)
				table.insert(shards, { part = shard, phase = (i - 1) / 5 * math.pi * 2 })
			end
			motif = function(t: number, centre: Vector3, _toward: Vector3)
				for i, sh in shards do
					local ang = sh.phase + t * 0.9
					local pos = centre + Vector3.new(math.cos(ang) * foot * 1.05, math.sin(t * 1.7 + i) * 0.35 * s + size.Y * 0.1, math.sin(ang) * foot * 1.05)
					sh.part.CFrame = CFrame.new(pos) * CFrame.Angles(0, t * 1.4 + i, 0) * CFrame.Angles(0, math.rad(45), math.rad(12))
				end
			end
		elseif kind == "planets" then
			local planets = {}
			local defs = { { 0.55, pal.accent, 0.95, 1.1 }, { 0.82, pal.main, 1.3, -0.7 }, { 0.45, pal.hot, 1.6, 0.85 } }
			for i, d in defs do
				-- smooth: a ball; voxel: a studded block that tumbles slowly (a little brick world)
				local edge = d[1] * s
				local planet = if VOXEL
					then FxVoxel.brick(Vector3.one * edge, d[2], pal.dark, root, i == 3)
					else nil
				local ball = if planet then planet.body else FxKit.part({ Name = "Planet", Shape = Enum.PartType.Ball, Size = Vector3.one * edge, Color = d[2], Material = Enum.Material.SmoothPlastic }, root)
				if not planet then
					FxKit.make("SelectionBox", { Adornee = ball, Color3 = pal.dark, LineThickness = 0.02, SurfaceTransparency = 1, Transparency = 0.6 }, ball)
				end
				if i == 2 then
					FxKit.ringAdorn(ball, edge * 0.95, 0.12 * s, pal.hot, 0.1, CFrame.Angles(math.rad(25), 0, math.rad(15)))
				end
				table.insert(planets, { part = ball, brick = planet, r = foot * d[3], speed = d[4], phase = i * 2.2, h = (i - 2) * 0.45 * s })
			end
			motif = function(t: number, centre: Vector3, _toward: Vector3)
				for _, p in planets do
					local ang = p.phase + t * p.speed
					local cf = CFrame.new(centre + Vector3.new(math.cos(ang) * p.r, p.h + math.sin(ang * 2) * 0.2, math.sin(ang) * p.r))
					if p.brick then
						p.brick.place(cf * CFrame.Angles(t * 0.6, t * 0.9, 0))
					else
						p.part.CFrame = cf
					end
				end
			end
		elseif kind == "bolts" then
			local nextBolt = 0
			motif = function(t: number, centre: Vector3, toward: Vector3)
				if t < nextBolt then
					return
				end
				nextBolt = t + rng:NextNumber(0.35, 0.8)
				local function point(): Vector3
					local v = rng:NextUnitVector()
					if v:Dot(toward) < 0 then
						v -= toward * 2 * v:Dot(toward)
					end
					return centre + v * reach * 0.62
				end
				FxKit.bolt(point(), point(), pal, root, 0.12 * s)
			end
		end
		-- "rainbow" has no centrepiece of its own: its cubes and circle carry the colours.
	end

	-- A soft pillar above the very rarest: it starts over the head and stays narrow, so it never washes over the animal.
	local pillarLift = size.Y * 0.5 + 0.8 * s
	local pillar = if a.pillar then FxKit.pillar(cf0.Position + Vector3.new(0, pillarLift, 0), pal, 44, math.max(1.2, foot * 0.55), root) else nil
	-- Voxel look: square pixels float up inside the pillar.
	local pillarHost = if pillar and VOXEL then FxKit.host(CFrame.new(cf0.Position + Vector3.new(0, pillarLift, 0)), Vector3.new(foot * 0.4, 0.2, foot * 0.4), root) else nil
	if pillarHost then
		table.insert(emitters, FxKit.emitter(pillarHost, {
			texture = FxVoxel.SQUARE,
			color = { pal.hot, pal.main },
			rate = 6,
			life = { 1.4, 2 },
			speed = { 7, 11 },
			rot = { 45, 45 },
			size = { { 0, 0 }, { 0.15, 0.38 * s }, { 1, 0.1 * s } },
			le = 0.8,
			bright = 1.4,
		}))
	end
	-- Voxel look: 3D pixel stars pop round the animal now and then.
	local nextStar = rng:NextNumber(0.2, 0.8)
	-- Rim on the animal.
	local rim = if a.rim then FxKit.rim(target, pal.main, 0.25, root) else nil

	-- Every frame: follow the target, turn and spin, sleep when far.
	local alive, asleep, hidden = true, false, false
	local t = 0
	local fadeIn = 0
	local function setAsleep(on: boolean)
		if on == asleep then
			return
		end
		asleep = on
		root.Parent = if on or hidden then nil else FxKit.Folder()
	end
	FxKit.animate(function(dt: number): boolean
		if not alive then
			return false
		end
		if not target.Parent then
			alive = false
			root:Destroy()
			return false
		end
		local camera = Workspace.CurrentCamera
		local cf, sz = bounds(target)
		local centre = cf.Position
		if camera then
			local distance = (camera.CFrame.Position - centre).Magnitude
			if asleep and distance <= L.wakeWithin then
				setAsleep(false)
			elseif not asleep and distance > L.sleepBeyond then
				setAsleep(true)
			end
		end
		if asleep or hidden then
			return true
		end
		t += dt
		-- opts.delay: the aura waits (a reveal's own circle is still showing), then fades in.
		fadeIn = math.clamp((t - (o.delay or 0)) / 0.45, 0, 1)
		local toward = flatToward(centre)
		anchor.CFrame = CFrame.new(centre)
		local feet = centre - Vector3.new(0, sz.Y * 0.5, 0)
		body.CFrame = CFrame.new(centre)
		ground.CFrame = CFrame.new(feet)
		-- The circle lies on the ground when the camera looks down on the animal and stands behind it (facing the
		-- camera) when the camera looks across, as in the shaft; in between it tilts smoothly.
		if circle then
			-- 0.3 studs further back than a reveal's own circle, and 0.03 lower on the ground, so they never fight.
			local frame, flat = circleFrame(centre, feet - Vector3.new(0, 0.03, 0), math.max(0.6, sz.Z * 0.5 + 0.3) + 0.3, toward, circleRadius)
			circle.part.CFrame = frame
			circle.spin(dt, L.spin)
			local breathe = 0.85 + 0.15 * math.sin(t * L.breathe)
			circle.set(fadeIn * breathe, flat)
			if rainbow then
				circle.tint(Color3.fromHSV((t * 0.12) % 1, 0.55, 1))
			end
			if tiles then
				-- move the tiles only when the circle moved or turned (each move rewrites every tile)
				local last = lastFrame
				if not last or (last.Position - frame.Position).Magnitude > 0.02 or last.UpVector:Dot(frame.UpVector) < 0.9999 then
					lastFrame = frame
					tiles.place(frame)
				end
				tiles.step(dt)
				tiles.set(fadeIn)
			end
		end
		for _, orbit in orbits do
			local yaw = orbit.yaw + t * orbit.speed
			local frame = CFrame.new(0, orbit.y, 0) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(orbit.tilt, 0, 0)
			if orbit.hoop then
				-- the cube ring grows in with the aura's fade-in by riding up from below the animal
				orbit.hoop.place(CFrame.new(centre) * CFrame.new(0, -(1 - FxKit.easeBack(fadeIn)) * sz.Y * 0.5, 0) * frame)
			else
				orbit.ring.CFrame = frame * CFrame.Angles(math.rad(90), 0, 0)
				orbit.under.CFrame = frame * CFrame.new(0, -0.04, 0) * CFrame.Angles(math.rad(90), 0, 0)
				local b = orbit.phase + t * orbit.beadSpeed
				orbit.bead.CFrame = frame * CFrame.new(math.cos(b) * orbit.r, 0, math.sin(b) * orbit.r)
				orbit.ring.Transparency = 1 - 0.95 * fadeIn
				orbit.under.Transparency = 1 - 0.65 * fadeIn
				orbit.bead.Transparency = 1 - fadeIn
			end
		end
		if VOXEL and a.sparkle > 0 and fadeIn >= 1 and t >= nextStar then
			nextStar = t + rng:NextNumber(V.stars[1], V.stars[2]) * 3 / a.sparkle
			local spot = centre + Vector3.new(rng:NextNumber(-1, 1) * foot, rng:NextNumber(-0.2, 0.6) * sz.Y, rng:NextNumber(-1, 1) * foot)
			FxVoxel.star(spot, 0.2 * s, if rng:NextNumber() < 0.5 then pal.hot else pal.accent, pal.dark, root)
		end
		for _, cube in cubes do
			local ang = cube.phase + t * cube.speed
			local pos = centre + Vector3.new(math.cos(ang) * cube.r, cube.h + math.sin(t * 1.6 + cube.phase) * 0.25 * s, math.sin(ang) * cube.r)
			cube.part.Size = Vector3.one * math.max(0.02, cube.size * FxKit.easeBack(fadeIn))
			cube.part.CFrame = CFrame.new(pos) * CFrame.Angles(t * cube.spin.X, t * cube.spin.Y, 0)
		end
		if motif then
			motif(t, centre, toward)
		end
		if pillar then
			pillar.anchor.CFrame = CFrame.new(centre + Vector3.new(0, pillarLift, 0))
			pillar.set(1, 0.55 + 0.15 * math.sin(t * 1.3))
		end
		if rim then
			rim.OutlineTransparency = 0.2 + 0.15 * (0.5 + 0.5 * math.sin(t * L.breathe))
		end
		return true
	end)

	return {
		Destroy = function()
			alive = false
			root:Destroy()
		end,
		SetVisible = function(on: boolean)
			hidden = not on
			root.Parent = if hidden or asleep then nil else FxKit.Folder()
		end,
	}
end

---------------------------------------------------------------------------------------------------------------------
-- Reveal
---------------------------------------------------------------------------------------------------------------------

export type RevealHandle = { tier: { [string]: any }?, oneIn: number, impactAt: number, seconds: number, Skip: () -> () }

function RareFx.Reveal(animal: { [string]: any }, at: Vector3, opts: { [string]: any }?): RevealHandle
	local o = opts or {}
	local n = RareFx.OneIn(animal)
	local tier = RareFx.TierOf(n, rarityOf(animal))
	local handle: RevealHandle = { tier = tier, oneIn = n, impactAt = 0, seconds = 0, Skip = function() end }
	local onImpact: (() -> ())? = o.onImpact
	if not tier then
		if onImpact then
			onImpact()
		end
		return handle
	end
	local r = C.Reveal[tier.id]
	local _, theme = RareFx.ThemeOf(animal)
	local pal = FxKit.palette(theme)
	local model: Instance? = o.model
	-- A part or a whole model (the stud/voxel animals may be models of many parts).
	local size = if model then select(2, bounds(model)) else Vector3.new(3.2, 3.2, 3.2)
	local reach = math.max(size.X, size.Y, size.Z)
	-- Big showpieces get bigger effects, but only so far (seen 2026-11-30: a 13-stud dragon's rings filled the screen).
	local scale = r.scale * math.clamp(reach / 3.5, 0.85, 1.6)
	local ring = math.clamp(reach * 0.6, 2.5, 7) -- the reveal's ring size, before the tier's scale
	local centre = at + Vector3.new(0, size.Y * 0.5, 0)
	local toward: Vector3 = o.toward or flatToward(centre)
	local _, viewFlat = circleFrame(centre, at, 1, toward, 1) -- 1 = the camera looks down on the den, 0 = across
	local cinematic = r.cinematic == true
	local cin = C.Cinematic
	local gather = if cinematic then cin.gather else 0
	local hold = if cinematic then (cin.hold[tier.id] or 2) else 0
	local circleHold = math.max(1.4, r.streaks or 0)
	local seconds = gather + math.max(hold, circleHold, r.pillar or 0) + 1.2
	handle.impactAt = gather
	handle.seconds = seconds
	local important = r.cinematic == true or (r.pillar ~= nil)
	local g = FxKit.group("Reveal_" .. tier.id, seconds + 2, important)
	if not g then
		if onImpact then
			onImpact()
		end
		return handle
	end
	local group = g :: Model
	local screen = if cinematic or r.edge or tier.id == "Amazing" then FxKit.screen() else nil

	-- The backdrop circle behind the animal, facing the viewer (in the shaft a ground circle would be seen edge-on).
	local revealRadius = math.clamp(reach * 0.5 * (r.circle or 0), 2.4, 14)
	local circle: FxKit.Circle? = nil
	local tiles: FxVoxel.TileRing? = nil
	local circleFlat = 1
	if r.circle then
		local frame, flat = circleFrame(centre, at, math.max(0.6, size.Z * 0.5 + 0.3), toward, revealRadius)
		circleFlat = flat
		circle = FxKit.circle(frame, revealRadius, pal, { star = if cinematic then 8 else 5, ticks = 16 }, group)
		if VOXEL then
			-- the brick ring rises tile by tile: during the build-up of a cut-scene, at once otherwise
			tiles = FxVoxel.tileRing(frame, revealRadius + V.tile * 0.35, pal, group, { scale = math.clamp(scale * 0.7, 0.8, 1.6), popSeconds = if cinematic then gather * 0.85 else V.popSeconds })
		end
	end
	local circleT, circleAlpha, circleScale, circleSpin = 0, 0, 0.25, 3
	if circle then
		circle.set(0)
		circle.scale.Scale = 0.25
	end

	-- Build-up layers (cut-scenes only).
	local converge: ParticleEmitter? = nil
	local core: Part? = nil
	if cinematic then
		local radius = ring * 1.3 * r.scale
		local sphere = FxKit.host(CFrame.new(centre), Vector3.one * radius * 2, group)
		converge = FxKit.emitter(sphere, {
			texture = pixel(C.Kit.streakTexture),
			color = { pal.hot, pal.main },
			rate = 70,
			life = { 0.55, 0.65 },
			speed = { radius / 0.6, radius / 0.6 },
			shape = Enum.ParticleEmitterShape.Sphere,
			inward = true,
			style = Enum.ParticleEmitterShapeStyle.Surface,
			orient = Enum.ParticleOrientation.VelocityParallel,
			squash = 1.6,
			size = { { 0, 0.35 * scale }, { 1, 0.12 * scale } },
			alpha = { { 0, 1 }, { 0.25, 0.1 }, { 1, 0.3 } },
		})
		-- the core that swells before the hit: a ball, or in the voxel look a spinning Neon cube
		core = FxKit.part({ Name = "Core", Shape = if VOXEL then Enum.PartType.Block else Enum.PartType.Ball, Material = Enum.Material.Neon, Color = FxKit.neonColor(pal.hot):Lerp(pal.hot, 0.5), Size = Vector3.one * 0.2, CFrame = CFrame.new(centre) }, group)
		FxKit.shock(FxKit.facing(centre, toward), ring * 1.5 * r.scale, 0.5, gather, pal, group, 0.45 * scale)
		if screen then
			if cin.hideHud then
				screen.hud(false)
			end
			screen.bars(true, 0.35)
			screen.edge(Color3.new(0, 0, 0), 0.45, 0.35)
		end
		FxKit.grade(true, 0.35)
	end
	local focus = if cinematic and o.focus ~= false then FxKit.focus(centre, math.clamp(reach * cin.cameraSpan[1], cin.cameraSpan[2], cin.cameraSpan[3]), cin.cameraIn) else nil

	-- The hit.
	local streaks: ParticleEmitter? = nil
	local pillar: FxKit.Pillar? = nil
	local title: FxKit.Title? = nil
	local function impact()
		local front = centre + toward * (reach * 0.55)
		FxKit.flash(front, pal, math.min(3.4 * scale, reach * 0.5), group) -- vault: a small flash, ahead of the body
		FxKit.burst(centre, pal, r.burst or 10, scale, group, toward, if VOXEL then FxVoxel.SQUARE else nil)
		if VOXEL then
			-- a big white-hot pixel star on the hit, and smaller ones round it
			FxVoxel.star(front, 0.32 * scale, pal.hot, pal.dark, group, 0.5, toward)
			for k = 1, if cinematic then 4 else 2 do
				local spot = centre + toward * 0.5 + Vector3.new(rng:NextNumber(-1, 1) * reach * 0.6, rng:NextNumber(0, 1) * reach * 0.5, rng:NextNumber(-1, 1) * reach * 0.3)
				task.delay(0.05 * k, function()
					if group.Parent then
						FxVoxel.star(spot, 0.16 * scale, if k % 2 == 0 then pal.accent else pal.hot, pal.dark, group, 0.4, toward)
					end
				end)
			end
		end
		-- Shock rings stand round the animal when the camera looks across, and run along the ground when it looks down
		-- (seen 2026-11-30: standing rings were cut into arches by the floor). Voxel look: rings of cubes over one thin
		-- smooth ring.
		local ringFrame = if viewFlat >= 0.5 then CFrame.new(at + UP * 0.12) else FxKit.facing(centre - toward * 0.2, toward)
		for i = 1, r.shock or 1 do
			task.delay((i - 1) * 0.1, function()
				if not group.Parent then
					return
				end
				local r1 = (ring + 1.8 * i) * r.scale
				if not VOXEL or i == 1 then
					FxKit.shock(ringFrame, ring * 0.4, r1, 0.5 + 0.08 * i, pal, group, if VOXEL then 0.3 * scale else nil)
				end
				if VOXEL then
					FxVoxel.cubeShock(ringFrame, ring * 0.4, r1, 0.55 + 0.08 * i, pal, group, V.shockCubes + 4 * (i - 1), 0.32 * scale)
				end
			end)
		end
		if tier.id ~= "Nice" then
			local colours = if pal.rainbow then rainbowColours() else { pal.main, pal.hot, pal.accent }
			if VOXEL then
				-- studded bricks that land and bounce on the floor the animal stands on
				FxVoxel.brickBurst(centre, colours, pal.dark, if cinematic then 18 else 10, scale, group, toward, at.Y)
			else
				FxKit.cubeBurst(centre, colours, pal.dark, if cinematic then 16 else 9, scale, group, toward)
			end
		end
		if r.streaks then
			local disc = FxKit.host(CFrame.new(at), Vector3.new(reach * 1.4, 0.1, reach * 1.4), group)
			streaks = FxKit.emitter(disc, {
				texture = pixel(C.Kit.streakTexture),
				color = { pal.hot, pal.main },
				rate = 26,
				life = { 0.45, 0.75 },
				speed = { 9 * scale, 15 * scale },
				orient = Enum.ParticleOrientation.VelocityParallel,
				squash = 2.4,
				size = { { 0, 0.45 * scale }, { 1, 0.1 * scale } },
				alpha = { { 0, 0.1 }, { 0.75, 0.3 }, { 1, 1 } },
			})
		end
		if r.pillar then
			local p = FxKit.pillar(at, pal, 70, 3.4 * scale, group)
			pillar = p
			FxKit.over(0.14, function(x: number)
				p.set(FxKit.easeOut(x) * 1.25, 1)
			end, function()
				FxKit.over(0.3, function(x: number)
					p.set(1.25 - 0.25 * x, 1)
				end)
			end)
		end
		if r.shake then
			FxKit.shake(r.shake)
		end
		if screen and r.edge then
			screen.edge(pal.main, 0.55, 0.08)
			task.delay(0.35, function()
				if cinematic then
					screen.edge(Color3.new(0, 0, 0), 0.4, 0.5)
				else
					screen.edge(pal.main, 0, 0.6)
				end
			end)
		end
		if cinematic and screen then
			screen.flash(Color3.new(1, 1, 1), cin.flash, 0.85)
			if tier.id == "Impossible" then
				task.delay(0.16, function()
					screen.flash(pal.accent, cin.flash * 1.5, 0.5)
				end)
			end
		end
		local c = core
		if c then
			c:Destroy()
		end
		local cv = converge
		if cv then
			cv.Enabled = false
		end
		if onImpact then
			task.spawn(onImpact)
		end
		-- One outline per animal: the aura's when its level has one, else a short white-hot one for the reveal.
		local auraLevel = if r.aura then C.Aura[r.aura] else nil
		if model and r.rim and not (auraLevel and auraLevel.rim) then
			local rim = FxKit.rim(model, pal.hot, 0, group)
			if rim then
				FxKit.over(0.6, function(x: number)
					rim.OutlineTransparency = 0.25 * x
				end)
			end
		end
		if model and r.aura then
			-- The aura's own circle waits until the reveal's circle has faded.
			RareFx.Aura(model, animal, r.aura, { delay = if r.circle then circleHold - 0.2 else 0 })
		end
		if screen and (cinematic or tier.id == "Amazing") then
			title = screen.title({
				word = tier.word,
				odds = Odds.OneIn(1 / n),
				name = o.name or "",
				nameColour = o.nameColour,
				palette = pal,
				rainbow = r.rainbowTitle == true,
				position = if cinematic then UDim2.fromScale(0.5, 0.3) else UDim2.fromScale(0.5, 0.31),
				size = if cinematic then UDim2.fromScale(0.92, 0.34) else UDim2.fromScale(0.7, 0.2),
			})
		end
		circleSpin = 6
	end

	local function outro(seconds: number)
		local tt = title
		if tt then
			tt.out(0.3)
			title = nil
		end
		if cinematic then
			if screen then
				screen.bars(false, seconds)
				screen.edge(Color3.new(0, 0, 0), 0, seconds)
				screen.hud(true)
			end
			FxKit.grade(false, seconds)
			if focus then
				focus.release(cin.cameraOut)
			end
		end
		local st = streaks
		if st then
			st.Enabled = false
		end
	end

	-- The timeline: one clock, events at fixed times; Skip() moves the hit and the end earlier.
	local t = 0
	local impactAt = gather
	local outroAt = if cinematic then gather + hold else 1.8 -- the end of a cut-scene, or of the Amazing banner
	local impacted, outroDone = false, false
	local pillarEnd = gather + (r.pillar or 0)
	local circleEnd = gather + circleHold
	local skipConnection: RBXScriptConnection? = nil
	handle.Skip = function()
		if outroDone then
			return
		end
		impactAt = math.min(impactAt, t)
		outroAt = math.min(outroAt, math.max(t, impactAt) + cin.skipHold)
		pillarEnd = math.min(pillarEnd, outroAt)
		circleEnd = math.min(circleEnd, outroAt)
	end
	if cinematic then
		local keys = {}
		for _, name in cin.skipKeys do
			keys[name] = true
		end
		skipConnection = UserInputService.InputBegan:Connect(function(input: InputObject)
			local kind = input.UserInputType
			if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or keys[input.KeyCode.Name] then
				handle.Skip()
			end
		end)
	end
	local pillarClosing = false
	FxKit.animate(function(dt: number): boolean
		if not group.Parent then
			-- Cleared early (a reset or FxKit.clear): give back everything a cut-scene took.
			if skipConnection then
				skipConnection:Disconnect()
			end
			if cinematic and not outroDone then
				outroDone = true
				outro(0.2)
			end
			return false
		end
		t += dt
		-- build-up: the core swells, the circle draws itself in
		local c = core
		if c and not impacted then
			local p = FxKit.ease(t / math.max(gather, 0.01))
			c.Size = Vector3.one * (0.2 + 1.5 * scale * p * p) * (1 + 0.08 * math.sin(t * 30))
			c.CFrame = CFrame.new(centre) * CFrame.Angles(t * 2.6, t * 3.4, 0)
		end
		if circle then
			circleT += dt
			local drawIn = if cinematic then FxKit.ease(circleT / (gather * 0.85)) else FxKit.easeBack(circleT / 0.35)
			circleScale = 0.25 + 0.75 * drawIn
			if t >= circleEnd then
				circleAlpha = math.max(0, circleAlpha - dt / 0.45)
			else
				circleAlpha = math.min(1, circleAlpha + dt / 0.2)
			end
			circleSpin = math.max(1, circleSpin - dt * 4)
			circle.scale.Scale = circleScale
			circle.set(circleAlpha, circleFlat)
			local tr = tiles
			if tr then
				tr.step(dt)
				tr.set(circleAlpha)
			end
			circle.spin(dt, { circle = L.spin.circle * circleSpin, star = L.spin.star * circleSpin, ticks = L.spin.ticks * circleSpin })
		end
		if not impacted and t >= impactAt then
			impacted = true
			impact()
		end
		local p = pillar
		if p and not pillarClosing and t >= pillarEnd then
			pillarClosing = true
			FxKit.over(0.5, function(x: number)
				p.set(1 - x, 1 - x)
			end)
		end
		if impacted and not outroDone and t >= outroAt then
			outroDone = true
			if skipConnection then
				skipConnection:Disconnect()
			end
			outro(cin.outro)
		end
		if t >= seconds then
			group:Destroy()
			return false
		end
		return true
	end)
	return handle
end

return RareFx
