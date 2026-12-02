--!strict
-- Biome 2, Crystal Falls (BIOME_BIBLE.md): a cool, dark cavern forest where giant pastel crystals grow from floor to
-- ceiling and the water glows. The shell, the landing and the markers come from BiomeBuild; this file dresses them:
-- the Glimmer Crown (lead: an upside-down crown hanging from the ceiling, a shaft of light through its strands into
-- a pool), the Twin Falls Arch, the Geode Hall and the Crystal Organ, the Crystal Wings hung beside the landing,
-- crystal pillars from the lower terrace to the ceiling, three more glowing waterfalls, veins, crystals, crystal
-- groups on ledges and framed alcoves on both walls, clusters of hanging crystals near the rim, story groups of kit
-- props in five places with quiet ground between them, trees, outcrops and a lit beacon in the gaps, crystal spires on
-- the far wall's haze and drifting motes (how many of each since fix round 3: ConfigB02).
-- Phase 3 (research/phase3/fix_b01_b02_spec_v002.md): five places (P6), light pillar tops (P3), clusters instead of
-- leaf slabs and glowing sticks (P7), calmer particles (P10).
-- Phase 3 fix round 2 (CP3 review, research/phase3/impl/FIX2_BRIEF.md; findings B02-01 to B02-18, XB-01, XB-06,
-- XB-07, XB-08, XB-13): no tan anywhere; crystal points on the crown's band and crystal stems to the ceiling; every
-- direction of the top floor's strip dressed (the heroes rise into it, the falls pour past it from crystal spouts,
-- hanging clusters fill it); faceted pillars with crystal tips that run into the ceiling; tapered hanging crystals
-- with glowing cores; a bigger rough geode with a crystal rim and a glowing heart; a lavender arch with a crystal
-- keystone; falls in two-tone stripes through notches into chunky foam, a light at every foot; veins, outcrops and
-- trees on the lower cliff and terrace; framed alcoves; crystal spires on a darker far wall.
-- Fix round 2, after its code review: every 45-degree diamond turn reads the config's `diamond`; the twin falls keep
-- the whole splash (on the grid); the pillar tips take sides from the config, not shares; the far spires stand on the
-- wall's face; every alcove frame is checked against its wall's top (the shelf's cap overhangs the lower wall).
-- Phase 3 fix round 3 (research/phase3/impl/FIX3_BRIEF.md, council cp3a_council_v001.md: from the top floor no
-- landmark showed and the four directions looked alike). Rule 1, four compass pieces in the top floor's strip, each its
-- own silhouette and colour, every part tagged Element "compass" with its Direction: S the Glimmer Crown, moved to 180,
-- wider and lighter, with a crown's row of points on its top rim (lead); E a burst of mint crystals out of Geode Hall's
-- top (geode); W the Twin Falls Arch, moved to 270 and raised so its opening shows in the strip, in pale ice-blue
-- stone (arch); N the Crystal Wings hung beside the landing on two cables, a gem on each wing (wings). Rule 2: three
-- crystal groups on rock ledges on the bare walls (wallGroups). The thinning (a pillar, the tallest leaning shards,
-- veins, alcove frames, dragonflies, hanging clusters) is the config's. Revised after the world session's first build
-- and review (2026-12-02): wall group 3 clear of the organ, the wings' cables and gems where the capture camera sees
-- them, the gate out of Wafer Cliffs' candy blue.
-- Frames: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z towards the pit.
-- Every stud and colour comes from WorldConfig.B02 (ConfigB02.luau), WorldConfig.Shared and the bible's palette.
-- One folder, one seed: regenerating this biome touches nothing else. Nothing is random any more (every piece is
-- placed by the config); the folder keeps its Seed attribute.
-- Nothing here moves by script: the organ does not light up pipe by pipe and nothing flies.
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Status: run in Studio 2026-12-02 (fix round 3 with its review's fixes: biome 2 rebuilt from this file by 08:38: 2,382 parts; every world check passes, self-test 7 of 7; compass pieces measured from the capture camera).
-- Fix round 3's first version was built by the world session on 2026-12-02 (2,376 parts, 2,854 instances, no error;
-- one prop overlap, the organ and wall group 3); this revision answers that build and its review.
-- Before it: run in Studio 2026-12-01 (fix round 2: rebuilt from this file at 23:53: 2,631 parts; every world check passes, self-test 7 of 7).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B2 = {}

local NEON = Enum.Material.Neon

local function yaw(deg: number): CFrame
	return CFrame.Angles(0, math.rad(deg), 0)
end

-- Offsets in a round thing's own frame: direction 0 faces the pit (+Z), 90 is clockwise along the ring (+X).
local function polar(deg: number, r: number): (number, number)
	return math.sin(math.rad(deg)) * r, math.cos(math.rad(deg)) * r
end

local function cube(side: number): Vector3
	return Vector3.new(side, side, side)
end

-- The highest point of a box of this size at `cf`, in studs above ORIGIN (as the layout's heights are).
local function topOf(cfg: any, cf: CFrame, size: Vector3): number
	local up = cf:VectorToObjectSpace(Vector3.yAxis)
	return cf.Position.Y - cfg.ORIGIN.Y + (math.abs(up.X) * size.X + math.abs(up.Y) * size.Y + math.abs(up.Z) * size.Z) / 2
end

-- The two walls: 1 is the wall under the shelf (its foot is the lower terrace), 2 the far wall (its foot is the shelf).
local function wallOf(B: any, ctx: any, which: number): (number, number)
	local L = ctx.L
	if which == 1 then
		return L.terraces[2].inner, L.terraces[1].floor
	end
	return B.backdrop.ring, L.terraces[2].floor
end

-- Where a wall's open face ends at the top: the lower wall at the shelf's cap (which overhangs it), the far wall at the
-- ceiling.
local function wallTop(cfg: any, ctx: any, which: number): number
	local L = ctx.L
	if which == 1 then
		return L.terraces[2].floor - cfg.Shared.capThickness
	end
	return L.ceiling
end

-- The biome's two glows in turn: its glow colour and its ore colour, as Neon part colours.
local function glowOf(C: any, n: number): Color3
	return if n % 2 == 1 then C.glowNeon else C.oreNeon
end

-- A pastel's darker twin ("lilac" gives lilacDark).
local function darkOf(C: any, key: string): Color3
	local dark = C[key .. "Dark"]
	assert(dark, `Crystal Falls: no colour '{key}Dark'`)
	return dark
end

-- A part of a compass piece (FIX3_BRIEF Rule 1): the world session measures every part with Element "compass" from the
-- top floor, by its Direction ("N", "E", "S" or "W").
local function compass(p: BasePart, direction: string): BasePart
	p:SetAttribute("Element", "compass")
	p:SetAttribute("Direction", direction)
	return p
end

-- An upright square block split along the diagonal through its (-X, +Z) corner into two wedges: its +Z face in
-- `light`, its -X face in `dark` (CP3 review B02-03: a light and a dark face, so a crystal reads as faceted under the
-- even ambient light). `cf` is the block's middle, turned about Y only; turned by the diamond turn on a frame whose +Z
-- faces the pit, that corner faces the pit and the split runs down its edge.
local function faceSplit(m: Instance, name: string, side: number, height: number, cf: CFrame, light: Color3, dark: Color3): { BasePart }
	local h = side / 2
	local function corner(x: number, z: number): Vector3
		return (cf * CFrame.new(x, 0, z)).Position
	end
	local p0, p1, p2, p3 = corner(-h, h), corner(h, h), corner(h, -h), corner(-h, -h)
	local top = cf.Position.Y + height / 2
	return {
		Kit.triangle(m, name, p0, p1, p2, top, height, { color = light }),
		Kit.triangle(m, name, p0, p3, p2, top, height, { color = dark }),
	}
end

-- A crystal hanging from `top` (the middle of its top, on the underside of what holds it): steps that narrow downwards
-- to a glowing point, turned by the diamond turn, light and dark in turn, with a glowing core down the corner of the
-- first step that faces the pit (XB-13: flat-faced boxes read as banners). `big` takes the three-step shape.
local function hangCrystal(m: Instance, top: CFrame, length: number, key: string, big: boolean?, B: any, C: any, n: number)
	local K = B.crystal
	local sides: { number } = if big then K.bigSides else K.sides
	local shares: { number } = if big then K.bigShares else K.shares
	local at = top * yaw(B.diamond)
	local down = 0
	for i, side in sides do
		local h = length * shares[i]
		Kit.box(m, "Crystal", Vector3.new(side, h, side), at * CFrame.new(0, -down - h / 2, 0), { color = if i % 2 == 1 then C[key] else darkOf(C, key) }):SetAttribute("Element", "hanging")
		if i == 1 then
			Kit.box(m, "CrystalCore", Vector3.new(K.core, h * K.coreShare, K.core), at * CFrame.new(-side / 2, -h / 2, side / 2), { color = glowOf(C, n), material = NEON })
		end
		down += h
	end
	Kit.box(m, "CrystalTip", cube(K.tip), at * CFrame.new(0, -down - K.tip / 2, 0), { color = glowOf(C, n + 1), material = NEON })
end

-- ---------------------------------------------------------------------------------------------------------- water

local function water(C: any): any
	return { color = C.waterNeon, material = NEON } -- dimmer than glowNeon: full glow clipped the falls to flat cyan bars (CP2 review)
end

-- A sheet of falling water as vertical stripes side by side (CP3 review B02-09: one glowing bar with two pale lines read
-- as a capped glass tube): glowing water and, a little in front of it, paler ribbons. `cf` is the sheet's middle.
local function ribbon(m: Instance, name: string, F: any, C: any, width: number, height: number, cf: CFrame)
	local x = -width / 2
	for _, s in F.stripes do
		local w = width * s[1]
		local neon: boolean = s[3]
		local look: any = { color = C[s[2]], material = if neon then NEON else nil }
		Kit.box(m, name, Vector3.new(w, height, F.sheet), cf * CFrame.new(x + w / 2, 0, if neon then 0 else F.stripeProud), look):SetAttribute("Element", "flow")
		x += w
	end
end

-- Chunky foam at the foot of a sheet (B02-09: a flat pale slab read as a cap): `at(along, out, y)` is the frame of a
-- block's middle `along` studs beside the sheet's middle, `out` studs in front of it, `y` above the ground it stands
-- on. The same blocks at every foot, on the grid (a narrower sheet's splash spreads a little past its sides). Returns
-- the middle block (it carries the mist).
local function splash(m: Instance, F: any, C: any, at: (number, number, number) -> CFrame): Part
	local first: Part? = nil
	for _, s in F.splash do
		local size: Vector3 = s[3]
		local p = Kit.box(m, "Splash", size, at(s[1], s[2], size.Y / 2), { color = C[s[4]] })
		first = first or p
	end
	assert(first, "Crystal Falls: fall.splash is empty")
	return first
end

-- Drops down a sheet of water of this height: an unseen plate at its top emits them. The config's lifetime is a pair
-- of shares of the time a drop takes to fall the whole sheet, so the drops end along its lower part, not all at its
-- foot (CP2 review: drops of one length read as dashes).
local function drops(B: any, C: any, m: Instance, cf: CFrame, width: number, height: number)
	local F = B.fall
	local plate = Kit.box(m, "DropSource", Vector3.new(width - F.dropInset, F.dropPlate, F.sheet), cf, { color = C.foam, transparency = 1 })
	local spec = table.clone(F.drops)
	local speed = (spec.speed[1] + spec.speed[2]) / 2
	local fallTime = height / speed
	spec.lifetime = { fallTime * F.drops.lifetime[1], fallTime * F.drops.lifetime[2] }
	Biome.emitter(plate, B.texture.square, spec, "Bottom", C.foam, C.glow, "Drops")
end

-- The upper half of a waterfall (B02-01, B02-09): out from under a crystal spout under the ceiling, down the far wall
-- past the top floor's eye, onto the shelf into chunky foam and across it to the ring `streamTo`.
local function upperFall(cfg: any, B: any, ctx: any, m: Instance, angle: number, streamTo: number)
	local F, C, L = B.fall, ctx.colors, ctx.L
	local S = F.spout
	local shelf = L.terraces[2]
	local wall = B.backdrop.ring
	local top = L.ceiling - S.rock.Y -- the water leaves the spout here
	local height = top - shelf.floor
	local function at(out: number, y: number, along: number?): CFrame
		return Kit.frame(cfg, angle, out, y, along)
	end
	-- the spout: a dark rock against the wall under the ceiling, crystals hanging from the ceiling either side of it
	Kit.box(m, "Spout", S.rock, at(wall - S.rock.Z / 2, L.ceiling - S.rock.Y / 2), { color = C.rockDark })
	for i, c in S.crystals do
		hangCrystal(m, at(wall - S.crystalOut, L.ceiling, c[1]), c[2], c[3], false, B, C, i)
	end
	ribbon(m, "SheetUpper", F, C, F.width, height, at(wall - F.sheet / 2, shelf.floor + height / 2))
	splash(m, F, C, function(along: number, out: number, y: number): CFrame
		return at(wall - F.sheet - out, shelf.floor + y, along)
	end)
	Kit.box(m, "Stream", Vector3.new(F.width, F.stream, wall - streamTo), at((wall + streamTo) / 2, shelf.floor + F.stream / 2), water(C))
	for _, sx in { -1, 1 } do
		Kit.box(m, "Rock", F.rock, at(wall - F.rock.Z / 2, shelf.floor + F.rock.Y / 2, sx * F.rockAt), { color = if sx < 0 then C.rock else C.rockDark })
	end
	drops(B, C, m, at(wall - F.sheet - F.dropPlate, top - F.dropPlate / 2), F.width, height)
end

-- The lower half: over the shelf's lip and down the wall under it to the lower terrace, into chunky foam. With `notch`,
-- two rocks on the lip either side of the pour, so the water leaves the shelf through a notch (B02-09: a pale ring
-- capped the lip). Returns the foam block that carries the mist.
local function lowerFall(cfg: any, B: any, ctx: any, m: Instance, angle: number, along: number, width: number, notch: boolean): Part
	local F, C, L, Sh = B.fall, ctx.colors, ctx.L, cfg.Shared
	local low, shelf = L.terraces[1], L.terraces[2]
	local lip = shelf.inner - Sh.capOverhang
	local height = shelf.floor - low.floor
	local function at(out: number, y: number, dx: number?): CFrame
		return Kit.frame(cfg, angle, out, y, along + (dx or 0))
	end
	ribbon(m, "SheetLower", F, C, width, height, at(lip - F.sheet / 2, low.floor + height / 2))
	if notch then
		for _, sx in { -1, 1 } do
			Kit.box(m, "LipRock", F.lipRock, at(lip + F.lipRock.Z / 2, shelf.floor + F.lipRock.Y / 2, sx * (width / 2 + F.lipRock.X / 2)), { color = if sx < 0 then C.rockDark else C.rock })
		end
	end
	local foot = splash(m, F, C, function(dx: number, out: number, y: number): CFrame
		return at(lip - F.sheet - out, low.floor + F.pool.Y + y, dx)
	end)
	drops(B, C, m, at(lip - F.sheet - F.dropPlate, shelf.floor - F.dropPlate / 2), width, height)
	return foot
end

-- A glowing pool on the lower terrace with a darker middle, two rim rocks and sparkles over it. Returns its surface
-- and its first rim rock (a light can sit inside it).
local function pool(cfg: any, B: any, ctx: any, m: Instance, angle: number, out: number, size: Vector3): (Part, Part)
	local F, C, L = B.fall, ctx.colors, ctx.L
	local floor = L.terraces[1].floor
	local function at(o: number, y: number, along: number?): CFrame
		return Kit.frame(cfg, angle, o, y, along)
	end
	local surface = Kit.box(m, "Pool", size, at(out, floor + size.Y / 2), water(C))
	Kit.box(m, "PoolDeep", Vector3.new(size.X * F.deepShare, size.Y, size.Z * F.deepShare), at(out, floor + size.Y / 2 + F.deepLift), { color = C.waterDeep })
	local rocks: { Part } = {}
	for _, sx in { -1, 1 } do
		table.insert(rocks, Kit.box(m, "Rock", F.rock, at(out, floor + F.rock.Y / 2, sx * (size.X / 2 + F.rock.X / 4)), { color = if sx < 0 then C.rockDark else C.rock }))
	end
	Biome.emitter(surface, B.texture.sparkle, F.sparkle, "Top", C.glow, C.pop, "Sparkles")
	return surface, rocks[1]
end

-- ---------------------------------------------------------------------------------------------------------- flow

-- Free-standing crystal pillars from the lower terrace to the ceiling (three since fix round 3): a turned, tapering shaft of faceted blocks
-- (a light face and a dark face, B02-03), shards leaning against its foot, glowing blocks in the corner that faces the
-- pit, and a crystal tip that narrows into the ceiling with a small collar of crystals round it (B02-12: the rock root
-- read as a pitched roof on a tower).
local function pillars(cfg: any, B: any, ctx: any, parent: Instance)
	local P, C, L = B.pillar, ctx.colors, ctx.L
	local floor = L.terraces[1].floor
	local height = L.ceiling - floor
	local tipHeight = 0
	for _, t in P.tip do
		tipHeight += t[2]
	end
	local seg = (height - tipHeight) / P.segments
	for n, p in B.pillars do
		local m = Art.model(`CrystalPillar{n}`, "crystal_pillar", B.name)
		m:SetAttribute("Flow", "pillar")
		local base = Kit.frame(cfg, p.angle, p.ring, floor)
		local light: Color3, dark: Color3 = C[p.color], C[p.dark]
		local k0 = p.scale or 1 -- each pillar its own thickness (four alike read as one quarter copied four times)
		Kit.box(m, "Foot", Vector3.new(P.foot.X * k0, P.foot.Y, P.foot.Z * k0), base * CFrame.new(0, P.foot.Y / 2, 0) * yaw(B.diamond), { color = C.rockDark })
		-- the stack, { bottom, top, side, turn } per block: the shaft's segments, each a little narrower and turned a
		-- little further, then the tip's steps up to the ceiling (their sides on the grid, not scaled with the pillar)
		local stack: { { number } } = {}
		local y, side, turn = 0, P.shaft * k0, B.diamond
		for _ = 1, P.segments do
			table.insert(stack, { y, y + seg, side, turn })
			y += seg
			side *= P.taper
			turn += P.twist
		end
		for _, t in P.tip do
			table.insert(stack, { y, y + t[2], t[1], turn })
			y += t[2]
			turn += P.twist
		end
		for _, b in stack do
			for _, w in faceSplit(m, "Shaft", b[3], b[2] - b[1], base * CFrame.new(0, (b[1] + b[2]) / 2, 0) * yaw(b[4]), light, dark) do
				w:SetAttribute("Element", "pillar")
			end
		end
		for i, s in P.shards do
			local rot = CFrame.Angles(math.rad(s[6]), math.rad(i * P.shardTurn), math.rad(s[5]))
			Biome.leaning(m, "Shard", Vector3.new(s[1] * k0, s[2] * k0, s[1] * k0), base * CFrame.new(s[3] * k0, 0, s[4] * k0), rot, { color = if i % 2 == 1 then dark else light }):SetAttribute("Element", "pillar")
		end
		for i, h in P.glints do
			local b = stack[#stack]
			for _, s in stack do
				if h >= s[1] and h < s[2] then
					b = s
				end
			end
			-- the block's corner that faces the pit: (-X, +Z) in its own turned frame
			Kit.box(m, "Glint", cube(P.glint), base * CFrame.new(0, h, 0) * yaw(b[4]) * CFrame.new(-b[3] / 2, 0, b[3] / 2), { color = glowOf(C, i), material = NEON })
		end
		for i, c in P.collar do
			local len = c[3] * k0
			Kit.box(m, "Collar", Vector3.new(P.collarSide, len, P.collarSide), base * CFrame.new(c[1] * k0, height - len / 2, c[2] * k0) * yaw(B.diamond), { color = if i % 2 == 1 then light else dark })
		end
		Art.pivotBottom(m, base)
		m.Parent = parent
	end
end

-- The free waterfalls: each with a light in its pool's rim rock (B02-17).
local function falls(cfg: any, B: any, ctx: any, parent: Instance)
	local F, C, L, Sh = B.fall, ctx.colors, ctx.L, cfg.Shared
	local lip = L.terraces[2].inner - Sh.capOverhang
	for n, angle in B.falls do
		local m = Art.model(`Waterfall{n}`, "waterfall", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		m:SetAttribute("LF_AllowBury", true) -- it stands on two terraces: the audit measures from the upper one
		m:SetAttribute("Flow", "waterfall")
		upperFall(cfg, B, ctx, m, angle, lip)
		local foot = lowerFall(cfg, B, ctx, m, angle, 0, F.width, true)
		Biome.emitter(foot, B.texture.smoke, F.mist, "Top", C.foam, C.foam, "Mist")
		local _, rock = pool(cfg, B, ctx, m, angle, F.poolOut, F.pool)
		Art.pivotBottom(m, Kit.frame(cfg, angle, F.poolOut, L.terraces[1].floor))
		m.Parent = parent
		Biome.light(ctx.lights, rock.CFrame, F.light, C.glow, C.glowNeon).Name = "FallLight"
	end
end

-- ---------------------------------------------------------------------------------------------------------- heroes

local function lead(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L, D = B.lead, ctx.colors, ctx.L, B.diamond
	local floor = L.terraces[1].floor
	local m = Art.model("GlimmerCrown", "lead_glimmer_crown", B.name)
	m:SetAttribute("Landmark", "lead")
	local top = Kit.frame(cfg, T.angle, T.ring, L.ceiling)
	-- a block hanging under the ceiling: `down` is how far its top is below the ceiling, (x, z) its place in the crown
	local function hang(name: string, size: Vector3, x: number, down: number, z: number, look: any, turn: number?): Part
		return Kit.box(m, name, size, top * CFrame.new(x, -down - size.Y / 2, z) * yaw(turn or 0), look)
	end
	local step = 360 / T.sides
	local apothem = T.across / 2 - T.bandThickness / 2
	local corner = apothem / math.cos(math.pi / T.sides)
	local sideLength = T.across * math.tan(math.pi / T.sides)
	local bandBottom = T.chain + T.bandHeight
	local rimTop = T.chain - T.rim -- the top rim's top, under the ceiling
	-- three short crystal stems from the ceiling to the top rim, each with a darker collar at the ceiling (CP3 review
	-- B02-04: pale plates on chains read as grey saucers). Fix round 3: the stems, the rims, the band with its jewels and
	-- the crest are the S compass piece, the crown as the top floor sees it; the points and strands under it stay "lead".
	local dir: string = T.direction
	local S = T.stem
	local stemAt: { [number]: boolean } = {}
	for _, deg in S.at do
		local x, z = polar(deg, apothem)
		compass(hang("StemCollar", S.collar, x, 0, z, { color = darkOf(C, S.key) }, deg), dir)
		compass(hang("Stem", Vector3.new(S.side, rimTop, S.side), x, 0, z, { color = C[S.key] }, deg + D), dir)
		stemAt[deg] = true
	end
	-- a crown's point standing on the top rim at (px, pz): steps up from the rim, then a glowing tip, never nearer the
	-- ceiling than T.clear (fix round 3: a big one on every corner and a small one over every jewel, so that from the top
	-- floor the outline is a crown's row of points)
	local function point(name: string, P: any, px: number, pz: number, turn: number, n: number)
		local up = rimTop
		for _, s in P.steps do -- { side, height, colour key }
			up -= s[2]
			compass(hang(name, Vector3.new(s[1], s[2], s[1]), px, up, pz, { color = C[s[3]] }, turn), dir)
		end
		assert(up - P.tip >= T.clear, `Crystal Falls: the crown's {name} comes {T.clear - (up - P.tip)} studs too near the ceiling; shorten it`)
		compass(hang(name .. "Tip", cube(P.tip), px, up - P.tip, pz, { color = glowOf(C, n), material = NEON }, turn), dir)
	end
	-- the band: an octagon of blocks with pale rims, a jewel on every side and a point hanging from every corner. It
	-- hangs at the top floor's eye; the crest's points rise over it and the hanging points below it.
	for k = 0, T.sides - 1 do
		local deg = k * step
		local x, z = polar(deg, apothem)
		compass(hang("Band", Vector3.new(sideLength, T.bandHeight, T.bandThickness), x, T.chain, z, { color = C.crown }, deg), dir)
		local rim = Vector3.new(sideLength + T.rimOver, T.rim, T.bandThickness + T.rimOver * 2)
		compass(hang("BandRim", rim, x, rimTop, z, { color = C.crownRim }, deg), dir)
		compass(hang("BandRim", rim, x, bandBottom, z, { color = C.crownRim }, deg), dir)
		local jx, jz = polar(deg, T.across / 2 + T.jewel.Z / 2)
		-- a diamond, not a square (square lights made the band read as a bus or a screen at first sight)
		compass(Kit.box(m, "Jewel", T.jewel, top * CFrame.new(jx, -(T.chain + T.bandHeight / 2), jz) * yaw(deg) * CFrame.Angles(0, 0, math.rad(D)), { color = glowOf(C, k), material = NEON }), dir)
		local cx, cz = polar(deg + step / 2, corner)
		local down = bandBottom + T.rim
		for i, p in T.point do
			hang("Point", p, cx, down, cz, { color = if i == 1 then C.lilac else C.crownRim }, deg + step / 2 + D):SetAttribute("Element", "lead")
			down += p.Y
		end
		hang("PointTip", cube(T.pointTip), cx, down, cz, { color = glowOf(C, k + 1), material = NEON }, deg + step / 2 + D)
		-- the crest (B02-04, XB-08, fix round 3): a crown's point on this corner of the top rim, a small one over this
		-- side's jewel unless a stem stands there
		point("Crest", T.crest, cx, cz, deg + step / 2 + D, k)
		if not stemAt[deg] then
			point("CrestSmall", T.crestSmall, x, z, deg + D, k + 1)
		end
	end
	for k = 0, T.sides / 2 - 1 do
		hang("Spoke", Vector3.new(T.across - T.bandThickness, T.spoke, T.spoke), 0, bandBottom - T.spoke, 0, { color = C.crown }, k * step)
	end
	hang("Hub", T.hub, 0, bandBottom - T.hub.Y / 2, 0, { color = C.crownRim }, step / 2)
	-- the strands: a thread with crystals and glowing beads, ending in a long pale crystal with a glowing point
	local pastels: { string } = B.pastels
	for n, s in T.strands do
		local x, z = polar(s[1], s[2])
		local ends: number, side: number = s[3], s[4]
		local turn = n * T.strandTurn
		local thread = ends - T.tip - bandBottom
		hang("Thread", Vector3.new(T.thread, thread, T.thread), x, bandBottom, z, { color = C.iceDark })
		for i = 1, math.floor(thread / T.crystalEvery) do
			local down = bandBottom + (i - 1) * T.crystalEvery + T.crystalGap
			hang("Crystal", Vector3.new(side, T.crystal, side), x, down, z, { color = C[pastels[(i + n) % #pastels + 1]] }, turn + D):SetAttribute("Element", "lead")
			hang("Bead", cube(side * T.bead), x, down + T.crystal + T.beadGap, z, { color = glowOf(C, i + n), material = NEON }, turn)
		end
		hang("StrandTip", Vector3.new(side * T.tipWide, T.tip, side * T.tipWide), x, ends - T.tip, z, { color = C.crownRim }, turn + D):SetAttribute("Element", "lead")
		hang("StrandGlow", cube(side * T.tipGlow), x, ends, z, { color = glowOf(C, n), material = NEON }, turn)
	end
	-- the shaft of light: from the band down through the strands into a glowing pool on the terrace
	hang("Beam", Vector3.new(T.beam, L.ceiling - floor - bandBottom - T.pool.Y, T.beam), 0, bandBottom, 0, { color = C.beam, material = NEON, transparency = T.beamTransparency }, D)
	local ground = Kit.frame(cfg, T.angle, T.ring, floor)
	local surface = Kit.box(m, "Pool", T.pool, ground * CFrame.new(0, T.pool.Y / 2, 0), water(C))
	Kit.box(m, "PoolDeep", Vector3.new(T.pool.X * T.poolDeep, T.pool.Y, T.pool.Z * T.poolDeep), ground * CFrame.new(0, T.pool.Y / 2 + B.fall.deepLift, 0), { color = C.waterDeep })
	for i, st in T.poolStones do
		Kit.box(m, "PoolStone", Vector3.new(st[3], st[4], st[3]), ground * CFrame.new(st[1], st[4] / 2, st[2]) * yaw(i * T.strandTurn), { color = if i % 2 == 1 then C.rock else C.rockDark })
	end
	for i, lily in T.poolLilies do
		Kit.box(m, "Lily", Vector3.new(lily[3], T.lily, lily[3]), ground * CFrame.new(lily[1], T.pool.Y + T.lily / 2, lily[2]) * yaw(i * T.strandTurn), { color = C.lily })
	end
	Biome.emitter(surface, B.texture.sparkle, B.fall.sparkle, "Top", C.glow, C.pop, "Sparkles")
	Art.pivotBottom(m, ground)
	m.Parent = parent
	Biome.light(ctx.lights, top * CFrame.new(0, -bandBottom - T.light.below, 0), T.light, C.glow, C.glowNeon).Name = "LeadLight"
end

-- The Twin Falls Arch (CP3 review B02-08: dark teal on the dark teal wall lost its outline and read as a gate frame):
-- lavender stone piers, an opening that steps in under the beam, a pale cap, and a big faceted crystal keystone
-- through the beam that hangs into the opening and rises into the top floor's strip; a light pool on the shelf under it.
-- Fix round 3: the W compass piece, at 270, in blue stone, raised so the top of its opening shows in the strip.
local function arch(cfg: any, B: any, ctx: any, parent: Instance)
	local T, F, C, L, Sh, D = B.arch, B.fall, ctx.colors, ctx.L, cfg.Shared, B.diamond
	local low, shelf = L.terraces[1], L.terraces[2]
	local lip = shelf.inner - Sh.capOverhang
	local m = Art.model("TwinFallsArch", "hero_twin_falls_arch", B.name)
	m:SetAttribute("Landmark", "hero")
	m:SetAttribute("LF_AllowFloat", true)
	m:SetAttribute("LF_AllowBury", true) -- the arch stands on the shelf, its falls end on the lower terrace: the audit measures from the shelf
	local base = Kit.frame(cfg, T.angle, T.ring, shelf.floor)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any, turn: number?): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z) * yaw(turn or 0), look)
	end
	local function trim(width: number, x: number, y: number, z: number): Part
		return box("Trim", Vector3.new(width, T.trim, T.trim), x, y - T.trim / 2, z, { color = C.glowNeon, material = NEON })
	end
	-- fix round 3: the top pier blocks (from T.compassPier up), the corbels, the beam, its cap, the keystone and the
	-- glowing lines on them are the W compass piece, the parts the top floor's strip shows; the lower piers stay "hero"
	local dir: string = T.direction
	for _, sx in { -1, 1 } do
		local y = 0
		for i, s in T.pier do
			local pier = box("Pier", s, sx * T.pierSide, y, 0, { color = if i % 2 == 1 then C.archA else C.archB })
			-- the glowing line up the pier's inner edge, on the side that faces the pit
			local line = box("Trim", Vector3.new(T.trim, s.Y, T.trim), sx * (T.pierSide - s.X / 2), y, s.Z / 2, { color = C.glowNeon, material = NEON })
			if i >= T.compassPier then
				compass(pier, dir)
				compass(line, dir)
			else
				pier:SetAttribute("Element", "hero")
			end
			y += s.Y
		end
		for _, c in T.corbels do -- { along, width, underside, height }
			compass(box("Corbel", Vector3.new(c[2], c[4], T.depth), sx * c[1], c[3], 0, { color = C.archB }), dir)
			compass(trim(c[2], sx * c[1], c[3], T.depth / 2), dir)
		end
	end
	local Bm = T.beam -- { width, underside, height }
	compass(box("Beam", Vector3.new(Bm[1], Bm[3], T.depth), 0, Bm[2], 0, { color = C.archA }), dir)
	compass(box("Cap", Vector3.new(Bm[1] + T.capOver * 2, T.cap, T.depth + T.capOver * 2), 0, Bm[2] + Bm[3], 0, { color = C.archCap }), dir)
	local inner = T.corbels[#T.corbels]
	compass(trim((inner[1] - inner[2] / 2) * 2, 0, Bm[2], T.depth / 2), dir)
	-- the keystone: faceted crystal steps through the beam, a glowing core down the corner that faces the pit, a glowing tip
	local K = T.keystone
	for _, s in K.steps do -- { side, from, to }
		for _, w in faceSplit(m, "Keystone", s[1], s[3] - s[2], base * CFrame.new(0, (s[2] + s[3]) / 2, 0) * yaw(D), C[K.key], darkOf(C, K.key)) do
			compass(w, dir)
		end
	end
	local first, last = K.steps[1], K.steps[#K.steps]
	compass(Kit.box(m, "KeystoneCore", Vector3.new(K.core, first[3] - first[2], K.core), base * CFrame.new(0, (first[2] + first[3]) / 2, 0) * yaw(D) * CFrame.new(-first[1] / 2, 0, first[1] / 2), { color = glowOf(C, 2), material = NEON }), dir)
	compass(box("KeystoneTip", cube(K.tip), 0, last[3], 0, { color = glowOf(C, 1), material = NEON }, D), dir)
	box("ArchPool", T.under, 0, 0, 0, water(C)) -- the light pool on the shelf in the opening
	-- the arch's own waterfall (the fourth): down the far wall, under the arch, into a basin at the shelf's lip, round a
	-- rock and over the lip in two falls
	upperFall(cfg, B, ctx, m, T.angle, lip + T.basin.Z)
	local function at(out: number, y: number, along: number?): CFrame
		return Kit.frame(cfg, T.angle, out, y, along)
	end
	Kit.box(m, "Basin", T.basin, at(lip + T.basin.Z / 2, shelf.floor + T.basin.Y / 2), water(C))
	local splitter = Kit.box(m, "Splitter", T.splitter, at(lip + T.splitter.Z / 2, shelf.floor + T.splitter.Y / 2), { color = C.rockDark })
	Kit.box(m, "SplitterCrystal", T.splitterCrystal, at(lip + T.splitter.Z / 2, shelf.floor + T.splitter.Y + T.splitterCrystal.Y / 2) * yaw(D), { color = C.lilac })
	for _, sx in { -1, 1 } do
		local foot = lowerFall(cfg, B, ctx, m, T.angle, sx * T.twin, T.twinWidth, false)
		Biome.emitter(foot, B.texture.smoke, F.mist, "Top", C.foam, C.foam, "Mist")
	end
	local _, rock = pool(cfg, B, ctx, m, T.angle, T.poolOut, T.pool)
	Art.pivotBottom(m, at(T.poolOut, low.floor))
	m.Parent = parent
	Biome.light(ctx.lights, splitter.CFrame, T.light, C.glow, C.glowNeon).Name = "ArchLight"
	Biome.light(ctx.lights, rock.CFrame, F.light, C.glow, C.glowNeon).Name = "ArchPoolLight"
end

-- Geode Hall (CP3 review B02-07: a small smooth mid-blue beehive): a big cracked geode on the shelf, its front on the
-- lip. A rough shell in two slate tones (lighter than the dark haze behind it) whose halves reach out and step forward
-- unevenly, a wide opening lined in dark violet, a jagged rim of pastel crystals leaning out of it, saturated violet and
-- magenta crystals inside round a glowing heart (the light is in it), and a crest of crystals on top in the top
-- floor's strip. Fix round 3: the E compass piece; a burst of mint crystals out of its top replaces the top layer and
-- the crest.
local function geode(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L, D = B.geode, ctx.colors, ctx.L, B.diamond
	local m = Art.model("GeodeHall", "hero_geode_hall", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, T.angle, T.ring, L.terraces[2].floor)
	-- per layer: { bottom, top, half the opening, the lining's face, the left half's face, the right half's face }
	-- Fix round 3: the top layer belongs to the E compass piece with the burst on it (the strip shows both); the layers
	-- under it stay "hero".
	local dir: string = T.direction
	local layers: { { number } } = {}
	local y = 0
	for k, layer in T.layers do
		local w: number, h: number = layer[1], layer[2]
		local d = w * T.depth
		local open: number = T.opening[k]
		local jag: { number } = T.jag[k]
		local faces: { number } = {}
		local top = k == #T.layers
		for i, sx in { -1, 1 } do
			local half = (w - open) / 2 + jag[i]
			local z = sx * jag[3] / 2
			local shell = Kit.box(m, "Shell", Vector3.new(half, h, d), base * CFrame.new(sx * (open / 2 + half / 2), y + h / 2, z), { color = if (k + i) % 2 == 0 then C.geodeA else C.geodeB })
			if top then
				compass(shell, dir)
			else
				shell:SetAttribute("Element", "hero")
			end
			faces[i] = d / 2 + z
		end
		local lining = Kit.box(m, "Lining", Vector3.new(open, h, d - T.inset), base * CFrame.new(0, y + h / 2, -T.inset / 2), { color = C.geodeLining })
		local druse = Kit.box(m, "Druse", cube(T.druse), base * CFrame.new(((k % 3) - 1) * open / 4, y + h / 2, d / 2 - T.inset) * yaw(D), { color = glowOf(C, k), material = NEON })
		if top then
			compass(lining, dir)
			compass(druse, dir)
		end
		layers[k] = { y, y + h, open / 2, d / 2 - T.inset, faces[1], faces[2] }
		y += h
	end
	local function layerAt(height: number): { number }
		local found = layers[#layers]
		for _, l in layers do
			if height >= l[1] and height < l[2] then
				found = l
			end
		end
		return found
	end
	-- the jagged rim: at both edges of the opening in every layer a pastel crystal leaning out of it and towards the pit
	local R = T.rim
	for k, ly in layers do
		for i, sx in { -1, 1 } do
			local len: number = R.teeth[k][i]
			if len > 0 then
				local key: string = R.keys[(k + i) % #R.keys + 1]
				local cf = base * CFrame.new(sx * ly[3], (ly[1] + ly[2]) / 2, ly[4 + i] - R.sunk) * CFrame.Angles(math.rad(R.out), 0, math.rad(-sx * R.lean))
				Kit.box(m, "RimCrystal", Vector3.new(R.side, len, R.side), cf * CFrame.new(0, len / 2, 0) * yaw(D), { color = C[key] }):SetAttribute("Element", "hero")
				if (k + i) % 2 == 0 then
					Kit.box(m, "RimTip", cube(R.side * R.tip), cf * CFrame.new(0, len, 0) * yaw(D), { color = glowOf(C, k + i), material = NEON })
				end
			end
		end
	end
	-- the crystals inside: on the lining, leaning out of the opening
	for i, s in T.crystals do
		local ly = layerAt(s[2])
		local cf = base * CFrame.new(s[1], s[2], ly[4] - T.sunk) * CFrame.Angles(math.rad(T.lean), 0, math.rad(s[5]))
		Kit.box(m, "Crystal", Vector3.new(s[4], s[3], s[4]), cf * CFrame.new(0, s[3] / 2, 0) * yaw(D), { color = if i % 2 == 1 then C.geodeViolet else C.geodeMagenta }):SetAttribute("Element", "hero")
		Kit.box(m, "CrystalTip", cube(s[4] * T.tip), cf * CFrame.new(0, s[3], 0) * yaw(D), { color = glowOf(C, i), material = NEON })
	end
	-- the burst on the top layer (fix round 3, the E compass piece; it replaces a crest of three small crystals): mint
	-- crystals in a fan, each leaning out of the middle and a little towards the pit, with a glowing tip, none nearer the
	-- ceiling than T.clear
	local Bu = T.burst
	local topY = layers[#layers][2]
	for i, c in Bu.crystals do -- { along, towards the pit, side, length, lean (degrees, + clockwise), colour key }
		local side: number, length: number = c[3], c[4]
		local tip = side * Bu.tip
		local cf = base * CFrame.new(c[1], topY - Bu.sunk, c[2]) * CFrame.Angles(math.rad(Bu.pitch), 0, math.rad(-c[5]))
		compass(Kit.box(m, "Burst", Vector3.new(side, length, side), cf * CFrame.new(0, length / 2, 0) * yaw(D), { color = C[c[6]] }), dir)
		local tipCf = cf * CFrame.new(0, length + tip / 2, 0) * yaw(D)
		assert(topOf(cfg, tipCf, cube(tip)) <= L.ceiling - T.clear, `Crystal Falls: the geode's burst crystal {i} comes nearer the ceiling than {T.clear}; shorten it`)
		compass(Kit.box(m, "BurstTip", cube(tip), tipCf, { color = glowOf(C, i), material = NEON }), dir)
	end
	-- the glowing heart in the opening, against the lining, with the light inside it
	local heart = base * CFrame.new(0, T.heartAt, layerAt(T.heartAt)[4] + T.heart / 2) * yaw(D)
	Kit.box(m, "Heart", cube(T.heart), heart, { color = C.geodeGlow, material = NEON })
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, heart, T.light, C.pop, C.oreNeon).Name = "GeodeLight"
end

local function organ(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.organ, ctx.colors, ctx.L
	local m = Art.model("CrystalOrgan", "hero_crystal_organ", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, T.angle, T.ring, L.terraces[1].floor)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any, turn: number?): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z) * yaw(turn or 0), look)
	end
	box("Plinth", T.plinth, 0, 0, 0, { color = C.stoneDark })
	box("PlinthTop", T.plinthTop, 0, T.plinth.Y, 0, { color = C.stone })
	local y0 = T.plinth.Y + T.plinthTop.Y
	local pitch = T.pipe + T.gap
	for i, h in T.pipes do
		local x = (i - (#T.pipes + 1) / 2) * pitch
		local key: string = B.pastels[(i - 1) % #B.pastels + 1]
		local footHeight = h * T.lowShare
		local wide = T.pipe * T.upperWide
		box("PipeFoot", Vector3.new(T.pipe, footHeight, T.pipe), x, y0, 0, { color = darkOf(C, key) }):SetAttribute("Element", "hero")
		box("Pipe", Vector3.new(wide, h - footHeight, wide), x, y0 + footHeight, 0, { color = C[key] }):SetAttribute("Element", "hero")
		box("PipeTip", cube(T.tip), x, y0 + h, 0, { color = glowOf(C, i), material = NEON }, B.diamond)
		box("PipeMouth", T.mouth, x, y0 + T.mouthAt, T.pipe / 2, { color = glowOf(C, i), material = NEON })
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, T.pipe / 2 + T.light.out), T.light, C.glow, C.glowNeon).Name = "OrganLight"
end

-- ---------------------------------------------------------------------------------------------------------- walls

local function wallDetail(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local C, L = ctx.colors, ctx.L
	-- crystal veins (B02-05): stepped glowing lines down the walls, their bars joined where they step aside
	local V = B.vein
	local vm = Art.model("CrystalVeins", "wall_vein", B.name)
	vm:SetAttribute("LF_AllowFloat", true)
	for _, v in B.veins do
		local ring, foot = wallOf(B, ctx, v[2])
		local look = { color = C[v[3]], material = NEON }
		local bars: { { number } } = v[4]
		for k, b in bars do
			Kit.box(vm, "Vein", Vector3.new(V.width, b[2] - b[3], V.depth), Biome.onWall(cfg, v[1], ring, V.depth / 2, foot + (b[2] + b[3]) / 2, b[1]), look)
			local nxt = bars[k + 1]
			if nxt and nxt[1] ~= b[1] then
				local x0 = math.min(b[1], nxt[1]) - V.width / 2
				local x1 = math.max(b[1], nxt[1]) + V.width / 2
				Kit.box(vm, "Vein", Vector3.new(x1 - x0, V.width, V.depth), Biome.onWall(cfg, v[1], ring, V.depth / 2, foot + b[3], (x0 + x1) / 2), look)
			end
		end
	end
	Art.pivotBottom(vm, Kit.frame(cfg, 0, L.terraces[2].inner, L.terraces[1].floor))
	vm.Parent = parent
	-- crystals that grow out of the walls: three shards fanned round the wall's normal, the longest with a glowing tip
	local W = B.wallCrystal
	for n, w in B.wallCrystals do
		local ring, foot = wallOf(B, ctx, w[2])
		local key: string = w[4]
		local face = Biome.onWall(cfg, w[1], ring, 0, foot + w[3])
		local m = Art.model(`WallCrystal{n}`, "wall_crystal", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		-- the rock the shards grow from, on the wall's face (without it they seemed to hover in front of the wall)
		Kit.box(m, "Socket", W.socket, face * CFrame.new(0, 0, W.socket.Z / 2), { color = C.rock })
		for i, s in W.shards do
			local cf = face * CFrame.Angles(0, 0, math.rad(s[3])) * CFrame.Angles(math.rad(W.lean), 0, 0)
			Kit.box(m, "Shard", Vector3.new(s[1], s[2], s[1]), cf * CFrame.new(0, s[2] / 2 - W.sunk, 0), { color = if i == 1 then C[key] else darkOf(C, key) })
			if i == 1 then
				Kit.box(m, "ShardTip", cube(s[1] * W.tip), cf * CFrame.new(0, s[2] - W.sunk, 0), { color = glowOf(C, n), material = NEON })
			end
		end
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
	-- alcoves at several heights on both walls: each ledge holds an animal spot. Round each a pastel crystal frame,
	-- a glowing gem on its lintel and a faint glow under the arch inside (B02-13: blank dark squares read as screens)
	local A = B.alcove
	local Fr = A.frame
	for n, a in B.alcoves do
		local ring, foot = wallOf(B, ctx, a[2])
		local frameTop = foot + a[3] + A.recess.Y + A.arch.Y + Fr.lintel
		-- the frame stands Fr.depth in front of the wall, so its lintel must stay under where the wall's face ends (the
		-- lower wall's top is the shelf's cap, which overhangs it: a lintel above it runs into the cap)
		assert(frameTop <= wallTop(cfg, ctx, a[2]), `Crystal Falls: alcove {n} at {a[1]} reaches {frameTop - wallTop(cfg, ctx, a[2])} studs over its wall's top; lower its ledge`)
		local face = Biome.onWall(cfg, a[1], ring, 0, foot + a[3])
		local m = Biome.alcove(B, ctx, parent, markers, n, face)
		local key: string = B.pastels[n % #B.pastels + 1]
		local postHeight = A.ledge.Y + A.recess.Y + A.arch.Y
		local lintelAt = A.recess.Y + A.arch.Y + Fr.lintel / 2
		for _, sx in { -1, 1 } do
			Kit.box(m, "FramePost", Vector3.new(Fr.post, postHeight, Fr.depth), face * CFrame.new(sx * (A.ledge.X / 2 + Fr.post / 2), postHeight / 2 - A.ledge.Y, Fr.depth / 2), { color = C[key] })
		end
		Kit.box(m, "FrameLintel", Vector3.new(A.ledge.X + Fr.post * 2, Fr.lintel, Fr.depth), face * CFrame.new(0, lintelAt, Fr.depth / 2), { color = darkOf(C, key) })
		Kit.box(m, "FrameGem", Fr.gem, face * CFrame.new(0, lintelAt, Fr.depth + Fr.gem.Z / 2) * CFrame.Angles(0, 0, math.rad(B.diamond)), { color = glowOf(C, n), material = NEON })
		Kit.box(m, "InnerGlow", Vector3.new(A.recess.X - Fr.glowInset * 2, Fr.glow, Fr.glowDepth), face * CFrame.new(0, A.recess.Y - Fr.glow / 2, A.recess.Z + Fr.glowDepth / 2), { color = C.recessGlow, material = NEON })
		Art.pivotBottom(m, face)
	end
end

-- Crystal groups on the bare walls (fix round 3, FIX3_BRIEF Rule 2): on a rock ledge mounted on a wall's face, over a
-- smaller rock so it reads as an outcrop of the wall, one big crystal, two middle and two small lean out of the wall,
-- light and dark in turn, the big one with a glowing tip. Each stays under its wall's top.
local function wallGroups(cfg: any, B: any, ctx: any, parent: Instance)
	local G, C = B.wallGroup, ctx.colors
	for n, g in B.wallGroups do -- { angle, wall, the ledge's top above the wall's foot, { colour key, colour key } }
		local ring, foot = wallOf(B, ctx, g[2])
		local face = Biome.onWall(cfg, g[1], ring, 0, foot + g[3])
		local keys: { string } = g[4]
		local m = Art.model(`WallGroup{n}`, "wall_crystal_group", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- it is mounted on the wall's face
		Kit.box(m, "Ledge", G.ledge, face * CFrame.new(0, -G.ledge.Y / 2, G.ledge.Z / 2), { color = C.rock })
		Kit.box(m, "LedgeFoot", G.foot, face * CFrame.new(0, -G.ledge.Y - G.foot.Y / 2, G.foot.Z / 2), { color = C.rockDark })
		local high = -math.huge
		for i, c in G.crystals do -- { along, out from the wall, side, length, lean (degrees, + clockwise), colour (1 or 2) }
			local side: number, length: number = c[3], c[4]
			local key: string = keys[c[6]]
			local cf = face * CFrame.new(c[1], -G.sunk, c[2]) * CFrame.Angles(math.rad(G.pitch), 0, math.rad(-c[5]))
			local body = cf * CFrame.new(0, length / 2, 0) * yaw(B.diamond)
			Kit.box(m, "Crystal", Vector3.new(side, length, side), body, { color = if i % 2 == 1 then C[key] else darkOf(C, key) })
			high = math.max(high, topOf(cfg, body, Vector3.new(side, length, side)))
			if i == 1 then
				local tip = side * G.tip
				local tipCf = cf * CFrame.new(0, length + tip / 2, 0) * yaw(B.diamond)
				Kit.box(m, "CrystalTip", cube(tip), tipCf, { color = glowOf(C, n), material = NEON })
				high = math.max(high, topOf(cfg, tipCf, cube(tip)))
			end
		end
		local limit = wallTop(cfg, ctx, g[2])
		assert(high <= limit, `Crystal Falls: crystal group {n} at {g[1]} reaches {high - limit} studs over its wall's top; lower its ledge`)
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- compass

-- The N compass piece (fix round 3, FIX3_BRIEF Rule 1): the Crystal Wings, hung from the ceiling on two crystal cables
-- beside the landing, facing the pit. A bar across the top, and under it rows of crystal that touch, spread both ways
-- and get shorter downwards, the bar and each row pointed at both ends; a glowing gem on each wing. The landing's west
-- posts stand in front of its middle as the top floor sees it, so the gems and cables sit off the middle (ConfigB02).
local function wings(cfg: any, B: any, ctx: any, parent: Instance)
	local W, C, L, D = B.compass.north, ctx.colors, ctx.L, B.diamond
	local dir: string = W.direction
	local m = Art.model("CrystalWings", "compass_crystal_wings", B.name)
	m:SetAttribute("Landmark", "compass")
	m:SetAttribute("LF_AllowFloat", true) -- it hangs on its cables
	local Bar = W.bar
	local rows: { { number } } = W.rows
	local span = Bar.height + #rows * W.feather -- from the bar's top to the last row's bottom
	local mid = Kit.frame(cfg, W.angle, W.ring, L.ceiling - W.below - span / 2) -- the wings' middle
	local barY = span / 2 - Bar.height / 2
	local tipLook = { color = C[W.tipKey] }
	local function point(x: number, y: number)
		compass(Kit.box(m, "FeatherTip", cube(W.tip), mid * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, math.rad(D)), tipLook), dir)
	end
	compass(Kit.box(m, "WingBar", Vector3.new(Bar.half * 2, Bar.height, Bar.depth), mid * CFrame.new(0, barY, 0), { color = C[W.barKey] }), dir)
	for _, sx in { -1, 1 } do
		point(sx * Bar.half, barY)
	end
	local rowY: { number } = {}
	for i, r in rows do
		local inner: number, outer: number = r[1], r[2]
		local y = span / 2 - Bar.height - W.feather / 2 - (i - 1) * W.feather
		rowY[i] = y
		local look = { color = C[W.keys[(i - 1) % #W.keys + 1]] }
		for _, sx in { -1, 1 } do
			compass(Kit.box(m, "Feather", Vector3.new(outer - inner, W.feather, W.depth), mid * CFrame.new(sx * (inner + outer) / 2, y, 0), look), dir)
			point(sx * outer, y)
		end
	end
	-- a glowing gem on each wing's front, where the top floor's capture camera sees it (a landing post stands in front of
	-- the middle)
	for _, g in W.gems do -- { studs along from the middle, row }
		local y = rowY[g[2]]
		assert(y, `Crystal Falls: the wings have no row {g[2]} for a gem`)
		compass(Kit.box(m, "Gem", W.gem, mid * CFrame.new(g[1], y, W.depth / 2 + W.gem.Z / 2) * CFrame.Angles(0, 0, math.rad(D)), { color = C.glowNeon, material = NEON }), dir)
	end
	-- the crystal cables from the bar's top to the ceiling
	for _, x in W.cables do
		compass(Kit.box(m, "Cable", Vector3.new(W.cable, W.below, W.cable), mid * CFrame.new(x, span / 2 + W.below / 2, 0), { color = C[W.cableKey] }), dir)
	end
	Art.pivotBottom(m, mid)
	m.Parent = parent
	-- the light in the bar's middle (its bulb is hidden inside the bar)
	Biome.light(ctx.lights, mid * CFrame.new(0, barY, 0), W.light, C.glow, C.glowNeon).Name = "WingsLight"
end

-- ---------------------------------------------------------------------------------------------------------- ceiling

-- Clusters of hanging crystals near the rim (B02-10, B02-01, XB-13): each grows from a rock plate under the ceiling;
-- every crystal narrows downwards to a glowing point (hangCrystal).
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local C, L = ctx.colors, ctx.L
	for _, h in B.hangers do
		local m = Art.model(`HangingCrystals_{h[1]}`, "hanging_crystal", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local top = Kit.frame(cfg, h[2], h[3], L.ceiling)
		local root: Vector3 = h[4]
		Kit.box(m, "Root", root, top * CFrame.new(0, -root.Y / 2, 0), { color = C.stalA })
		for i, c in h[5] do
			hangCrystal(m, Kit.frame(cfg, h[2], h[3] + c[2], L.ceiling - root.Y, c[1]), c[3], c[4], c[5], B, C, i)
		end
		Art.pivotBottom(m, top)
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- far, floating, spots

-- Crystal spires on the far wall's rock top, against the dark haze (B02-06): narrow steps to a point, a shorter
-- companion beside each, a glowing glint on some tips. Every block stands on the wall's face, R.gap in front of it.
local function far(cfg: any, B: any, ctx: any, parent: Instance)
	local R, C, L = B.far, ctx.colors, ctx.L
	local ring = B.backdrop.ring
	local foot = L.terraces[2].floor + B.rockTop
	local m = Art.model("FarSpires", "far_silhouette", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	local function spire(angle: number, along: number, height: number, width: number): number
		local h = height / R.steps
		local w, y = width, foot
		for _ = 1, R.steps do
			Kit.box(m, "Spire", Vector3.new(w, h, R.thickness), Biome.onWall(cfg, angle, ring, R.thickness / 2 + R.gap, y + h / 2, along), { color = C.spireNear })
			y += h
			w *= R.shrink
		end
		return y
	end
	for i, s in R.spires do
		local companion: { number } = s[4]
		spire(s[1], companion[1], companion[2], companion[3])
		local tipY = spire(s[1], 0, s[2], s[3])
		if s[5] then
			assert(tipY + R.glint <= L.ceiling, `Crystal Falls: far spire {i} at {s[1]} puts its glint into the ceiling; make it shorter`)
			Kit.box(m, "Glint", cube(R.glint), Biome.onWall(cfg, s[1], ring, R.glint / 2 + R.gap, tipY + R.glint / 2), { color = glowOf(C, i), material = NEON })
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, ring, foot))
	m.Parent = parent
end

local function floating(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local C, L = ctx.colors, ctx.L
	for n, d in B.dragonflies do
		local m = Art.place(kit, "Dragonfly", Kit.frame(cfg, d[1], d[2], L.bottom + d[3]) * yaw(d[4]), parent, d[5])
		m.Name = `Dragonfly{n}`
		m:SetAttribute("LF_AllowFloat", true)
	end
	-- drifting motes: one unseen emitter plate per place they drift over, low over the lower terrace
	local M = B.motes
	for n, angle in M.angles do
		local plate = Kit.box(parent, `Motes{n}`, M.plate, Kit.frame(cfg, angle, M.ring, L.terraces[1].floor + M.above), { color = C.glow, transparency = 1 })
		plate:SetAttribute("LF_AllowFloat", true)
		plate:SetAttribute("LF_AllowOverlap", true) -- an unseen plate: things stand in it
		Biome.emitter(plate, B.texture.sparkle, M, "Top", C.glow, C.pop, "Motes")
	end
end

local function spots(cfg: any, B: any, ctx: any, markers: Instance)
	local C, L = ctx.colors, ctx.L
	local A = B.alcove
	for n, angle in B.animalSpots do
		local spot = Kit.box(markers, `AnimalSpot_Terrace{n}`, A.spot, Kit.frame(cfg, angle, B.animalSpotOut, L.terraces[1].floor + A.spot.Y / 2), { color = C[A.spotColor] })
		spot:SetAttribute("Biome", B.index)
		spot:SetAttribute("Where", "lower terrace")
		spot:SetAttribute("LF_AllowOverlap", true)
		Art.tag(spot, "AnimalSpot")
	end
end

-- ---------------------------------------------------------------------------------------------------------- build

-- Returns the biome's folder and its marker folder (for World._Markers), not parented.
function B2.build(cfg: any): (Folder, Folder)
	local B = cfg.B02
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	Biome.landing(cfg, B, root, ctx)
	local kit = Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	lead(cfg, B, ctx, heroes)
	arch(cfg, B, ctx, heroes)
	geode(cfg, B, ctx, heroes)
	organ(cfg, B, ctx, heroes)
	wings(cfg, B, ctx, heroes)
	pillars(cfg, B, ctx, flow)
	falls(cfg, B, ctx, flow)
	wallDetail(cfg, B, ctx, props, markers)
	wallGroups(cfg, B, ctx, props)
	Biome.groups(cfg, B, ctx, kit, props)
	-- the beacon's light, inside its big crystal (XB-06: from the rim it pools on the terrace round the cluster)
	local beacon = B.beacon
	Biome.light(ctx.lights, Kit.frame(cfg, beacon.angle, beacon.ring, ctx.L.terraces[1].floor + beacon.light.at), beacon.light, ctx.colors.pop, ctx.colors.oreNeon).Name = "BeaconLight"
	far(cfg, B, ctx, props)
	ceiling(cfg, B, ctx, float)
	floating(cfg, B, ctx, kit, float)
	spots(cfg, B, ctx, markers)
	for _, bulb in ctx.lights:GetChildren() do
		bulb:SetAttribute("LF_AllowFloat", true)
		bulb:SetAttribute("LF_AllowOverlap", true)
	end
	return root, Biome.markers(cfg, B, ctx)
end

return B2
