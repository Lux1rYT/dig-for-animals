--!strict
-- Biome 6, Ember Core (BIOME_BIBLE.md; research/phase3/b06_ember_core_spec_v003.md): the foundry at the planet's core,
-- built for the Shovel Drop's views (the fall, and the stop pose looking south at the animal). The shell, the landing
-- and the markers come from BiomeBuild; this file dresses them:
--   the lead     the Great Crucible at 180, three sections: high (level I) an iron crucible hung on chains under the
--                ceiling, its cream molten top, two spouts and pour heads; mid (levels II and I) the twin lavafalls from
--                the pour heads to the lava ring and their splashes; low (level III) the Lavafall Dam on the black wall,
--                three sluices under gates, a cream sill and a hot crest, three pools on the cinder floor;
--   the heroes   the Obsidian Crown (218) on the lava ring; the Ember Bridge (146 to 160) over it, its deck in the +83.3
--                to +86.3 window; the Spare Ladle (228) and a cage lantern (152) hung on level I's flanks;
--   the walls    wall III (ring 96) the black wall: glowing cracks, cooled drapes, six spills from the lava ring, two
--                basalt colonnades; wall II (ring 128) the foundry wall: straps, valve bays, vent bays, cracks, drapes;
--                the backdrop (ring 160, BiomeBuild) carries the Ember Line;
--   the floors   I the cinder floor (vent plates, cinder patches, slag pools, all flat); II the lava ring (plain lava,
--                veins, crust plates, bubbles) and the lava isle; III the spire field and four smoke stacks;
--   the ceiling  stalactites, counterweights on chains, glowing fissures with ash crusts, smoke sheets and falling ash.
-- The Shovel Drop's rules (spec v003 section 3; ConfigB06's header): the cut rule (as biome 5), rule 1 (floor props end
-- 1.3 or less over their floor or leave the stop window) and rule 2, the edge rule (no horizontal edge 0.3 to 8 studs
-- over any stop inside that level's dirt, unless it is flat paint, 0.6 or less proud of the wall). B6.cutRisks lists
-- what breaks them. Attributes it reads: CutOK (a flat strip on a body; the cut takes it with the body), EdgeOK (the
-- edge is hidden inside another part), Hung (hung from the ceiling, outside the Floating folder), Across (an octagon's
-- width across the flats; its boxes are narrower).
-- Octagons: four boxes D long and D tan 22.5 wide, turned 0, 45, 90 and 135 degrees about one axis: a regular octagon D
-- across the flats (spec v003 7.1). Chains: links of boxes, alternating 90 degrees.
-- Frames as Biome05: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z toward the pit;
-- Biome.onWall puts a piece on a wall's flat face; fits() asserts that a wall piece stays on one flat side of the
-- 24-gon. Frames here sit at the band's bottom, so their Y is band studs.
-- Every stud and colour comes from WorldConfig.B06 (ConfigB06.luau), WorldConfig.Shared and the bible's palette.
-- Placement fractions of a part's own size (halves) stay in code; every other stud comes from the config.
-- Nothing moves by script: falls and lava are still parts; sparks, embers, smoke and ash are particles.
-- Status: written 2026-12-07 from spec v003; reviewed, not run (no Luau compiler on this PC; Studio not opened).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B6 = {}

local NEON = Enum.Material.Neon
local UP = Vector3.yAxis
local TAN = math.tan(math.rad(22.5)) -- an octagon's box: D long, D x TAN wide
local GLOWING = { glowNeon = true, oreNeon = true, cream = true } -- the colour keys that are Neon parts
local NAME = "Ember Core"

-- ---------------------------------------------------------------------------------------------------------- parts

-- A look in one of the biome's colour keys (its own or the palette's, as Biome.colors gives them); Neon for the glows.
local function look(C: any, key: string): any
	local c = C[key]
	assert(typeof(c) == "Color3", `biome {NAME}: no colour '{key}'`)
	return { color = c, material = if GLOWING[key] then NEON else nil }
end

local function flag(p: BasePart, name: string): BasePart
	p:SetAttribute(name, true)
	return p
end

local function ball(parent: Instance, name: string, at: Vector3, d: number, lk: any): Part
	local p = Kit.box(parent, name, Vector3.new(d, d, d), CFrame.new(at), lk)
	p.Shape = Enum.PartType.Ball
	return p
end

-- A box from x0 to x1, y0 to y1 and z0 to z1 of the frame `f`.
local function span(parent: Instance, name: string, f: CFrame, x0: number, x1: number, y0: number, y1: number, z0: number, z1: number, lk: any): Part
	assert(x1 > x0 and y1 > y0 and z1 > z0, `biome {NAME}: '{name}' has no size`)
	return Kit.box(parent, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0), f * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), lk)
end

-- A regular octagon `d` across the flats on the Y axis of `f`, from y0 to y1: four boxes, each with Across = d.
local function octagon(parent: Instance, name: string, f: CFrame, d: number, y0: number, y1: number, lk: any): { Part }
	assert(y1 > y0, `biome {NAME}: octagon '{name}' has no height`)
	local made: { Part } = {}
	for k = 0, 3 do
		local p = Kit.box(parent, name, Vector3.new(d, y1 - y0, d * TAN), f * CFrame.new(0, (y0 + y1) / 2, 0) * CFrame.Angles(0, math.rad(45 * k), 0), lk)
		p:SetAttribute("Across", d)
		table.insert(made, p)
	end
	return made
end

-- The frame on flat j (0 to 7) of an octagon on `f`'s Y axis: flat j faces 45 j degrees from `f`'s +X toward its +Z
-- (flats 0 and 4 face +X and -X). The frame's +Z points out of the flat, its +X runs along it, its origin is on the flat
-- at `apothem`, at `f`'s height.
local function flatOf(f: CFrame, j: number, apothem: number): CFrame
	return f * CFrame.Angles(0, math.rad(90 - 45 * j), 0) * CFrame.new(0, 0, apothem)
end

-- A chain from `base` (its bottom, on `base`'s Y axis) `length` studs up: links Ch.link long, Ch.width by Ch.thick,
-- every second one turned 90 degrees. The length must be a whole number of links.
local function chain(parent: Instance, name: string, base: CFrame, length: number, Ch: any, lk: any): { Part }
	local n = math.round(length / Ch.link)
	assert(n >= 1 and math.abs(n * Ch.link - length) < 0.1, `biome {NAME}: chain '{name}' is {length} studs, not a whole number of {Ch.link}-stud links`)
	local made: { Part } = {}
	for k = 1, n do
		local turn = if k % 2 == 0 then math.rad(90) else 0
		table.insert(made, Kit.box(parent, name, Vector3.new(Ch.width, Ch.link, Ch.thick), base * CFrame.new(0, (k - 0.5) * Ch.link, 0) * CFrame.Angles(0, turn, 0), lk))
	end
	return made
end

-- Round rows (ConfigB06's header) into `parent`, standing on the frame `base`.
local function rows(parent: Instance, base: CFrame, list: { any }, C: any): { BasePart }
	local made: { BasePart } = {}
	for _, r in list do
		local name: string, shape: string, a: number, b: number, c: number = r[1], r[2], r[3], r[4], r[5]
		local x: number, y: number, z: number, key: string = r[6], r[7], r[8], r[9]
		local o = r[10] or {}
		local lk = look(C, key)
		local p: BasePart
		if shape == "ball" then
			p = ball(parent, name, (base * CFrame.new(x, y + a / 2, z)).Position, a, lk)
		else
			assert(shape == "box", `biome {NAME}: row '{name}' has no shape '{shape}'`)
			p = Kit.box(parent, name, Vector3.new(a, b, c), base * CFrame.new(x, y + b / 2, z), lk)
		end
		if o.cutOK then
			p:SetAttribute("CutOK", true)
		end
		table.insert(made, p)
	end
	return made
end

-- ReplicatedStorage.WorldKit.EmberCore: the floor I models Biome.groups clones.
local function roundKit(B: any, C: any): Folder
	local folder = Art.kitFolder(B.key)
	local names = {}
	for n in B.kit do
		table.insert(names, n)
	end
	table.sort(names)
	for _, n in names do
		local m = Art.model(n, n, B.name)
		rows(m, CFrame.identity, B.kit[n], C)
		Art.pivotBottom(m, CFrame.identity)
		m.Parent = folder
	end
	return folder
end

-- The lead and the two heroes stream in whole (B.atomic, by name).
local function atomic(B: any, m: Model)
	if B.atomic[m.Name] then
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	end
end

-- ---------------------------------------------------------------------------------------------------------- walls

-- The flat side of the 24-gon that faces `angle`, and how far along it the direction `angle` meets the wall `ring`.
local function sideOf(cfg: any, angle: number, ring: number): (number, number)
	local step = 360 / cfg.PIT_SIDES
	local side = math.round(angle / step) * step
	return side, ring * math.tan(math.rad(angle - side))
end

-- A wall piece `width` wide at `angle` (`along` further on) must stay on one flat side (Biome04's rule).
local function fits(cfg: any, B: any, angle: number, ring: number, width: number, what: string, along: number?)
	local _, at = sideOf(cfg, angle, ring)
	assert(math.abs(at + (along or 0)) + width / 2 <= Kit.halfSide(cfg, ring) - B.wallMargin + 0.001, `biome {B.name}: {what} at {angle} degrees crosses a corner of the ring {ring}`)
end

-- The same for pieces from x0 to x1 along a side, measured from the side's middle.
local function fitsSpan(cfg: any, B: any, ring: number, x0: number, x1: number, what: string)
	assert(math.max(math.abs(x0), math.abs(x1)) <= Kit.halfSide(cfg, ring) - B.wallMargin + 0.001, `biome {B.name}: {what} crosses a corner of the ring {ring}`)
end

-- Walls III (terrace 2's cliff) and II (terrace 3's cliff): ring, foot, the cap's top (band studs) and the cliff's top.
local function walls(cfg: any, ctx: any): any
	local T, L = ctx.L.terraces, ctx.L
	local cap = cfg.Shared.capThickness
	return {
		III = { ring = T[2].inner, foot = T[1].floor - L.bottom, top = T[2].floor - L.bottom, cliffTop = T[2].floor - L.bottom - cap },
		II = { ring = T[3].inner, foot = T[2].floor - L.bottom, top = T[3].floor - L.bottom, cliffTop = T[3].floor - L.bottom - cap },
	}
end

-- One model per flat side of a wall, made on first use; `finish` pivots and parents them.
local function sideModels(cfg: any, B: any, ctx: any, prefix: string, kit: string, ring: number): ((number) -> Model, (Instance) -> ())
	local models: { [number]: Model } = {}
	local function get(side: number): Model
		local m = models[side]
		if not m then
			m = Art.model(string.format("%s_%03d", prefix, side), kit, B.name)
			m:SetAttribute("LF_AllowFloat", true) -- on its wall
			m:SetAttribute("LF_AllowBury", true) -- flat paint under the terrace above: the audit's ray from above meets that terrace's cap first (run 2026-12-07)
			models[side] = m
		end
		return m
	end
	local function finish(parent: Instance)
		for side, m in models do
			Art.pivotBottom(m, Biome.onWall(cfg, side, ring, 0, ctx.L.bottom))
			m.Parent = parent
		end
	end
	return get, finish
end

-- A glowing crack up the wall face `face` (a frame at the side's middle, Y in band studs) from `foot` to `top`:
-- vertical runs of seeded heights (Cr.steps), each joined to the next by a level jog of Cr.jog, first toward the side's
-- middle and then back, so it stays between x0 and x0 -+ jog. No two pieces overlap. Returns its along range.
local function crack(parent: Instance, face: CFrame, x0: number, foot: number, top: number, Cr: any, rng: Random, lk: any): (number, number)
	local w = Cr.width
	local dir = if x0 > 0 then -1 else 1
	local x, y = x0, foot
	local lo, hi = x0, x0
	while y < top - 0.01 do
		local y1 = math.min(y + Cr.steps[rng:NextInteger(1, #Cr.steps)], top)
		span(parent, "Crack", face, x - w / 2, x + w / 2, y, y1, 0, Cr.proud, lk)
		if y1 + w >= top - 0.01 then
			break
		end
		local nx = x + dir * Cr.jog
		span(parent, "CrackJog", face, math.min(x, nx) - w / 2, math.max(x, nx) + w / 2, y1, y1 + w, 0, Cr.proud, lk)
		x, y, dir = nx, y1 + w, -dir
		lo, hi = math.min(lo, x), math.max(hi, x)
	end
	return lo - w / 2, hi + w / 2
end

-- A cooled drape hanging from `top` on the wall face `face`: a slab `w` wide and `h` tall, a step Dr.step tall and
-- Dr.stepIn narrower each side under it, a crack down its middle and an ember stud (a ball half in the wall) under each
-- end of the slab. All of it 0.6 or less proud: flat paint (rule 2).
local function drape(parent: Instance, face: CFrame, x: number, w: number, h: number, top: number, Dr: any, C: any)
	local rock = look(C, Dr.color)
	local y1 = top - h
	span(parent, "Drape", face, x - w / 2, x + w / 2, y1, top, 0, Dr.proud, rock)
	local sw = w / 2 - Dr.stepIn
	span(parent, "DrapeStep", face, x - sw, x + sw, y1 - Dr.step, y1, 0, Dr.proud, rock)
	span(parent, "DrapeCrack", face, x - Dr.crack / 2, x + Dr.crack / 2, y1 - Dr.step, top, Dr.proud, Dr.proud + Dr.crackProud, look(C, "glowNeon"))
	for _, s in { -1, 1 } do
		ball(parent, "EmberStud", (face * CFrame.new(x + s * (w / 2 - Dr.studIn), y1 - Dr.stud / 2, 0)).Position, Dr.stud, look(C, "oreNeon"))
	end
end

-- ---------------------------------------------------------------------------------------------------------- effects

-- An emitter of the spec B.particles[key] on `h`. Rising particles (emitted up, or spread over 90 degrees) must end
-- B.smokeClear or more under the ceiling: host + lifetime x speed (+ half an upward acceleration x lifetime squared)
-- + half the end size.
local function emit(h: BasePart, B: any, ctx: any, key: string, texture: string, direction: string): ParticleEmitter
	local E = B.particles[key]
	assert(E, `biome {B.name}: no particle spec '{key}'`)
	if direction == "Top" or E.spread > 90 then
		local t = E.lifetime[2]
		local up = if E.accel then math.max(E.accel.Y, 0) else 0
		local rise = h.Position.Y + t * E.speed[2] + up * t * t / 2 + E.size[2] / 2
		assert(rise <= ctx.smokeTop + 0.01, `biome {B.name}: {key} at {h:GetFullName()} rises {string.format("%.2f", rise - ctx.smokeTop)} studs too high`)
	end
	local C = ctx.colors
	return Biome.emitter(h, B.texture[texture], E, direction, C[E.colors[1]], C[E.colors[2]], key)
end

-- An unseen host cube for an emitter that has no part of its own.
local function host(parent: Instance, B: any, C: any, name: string, at: Vector3): Part
	local h = Kit.box(parent, name, Vector3.new(B.host, B.host, B.host), CFrame.new(at), { color = C.cap, transparency = 1 })
	h:SetAttribute("LF_AllowFloat", true)
	h:SetAttribute("LF_AllowOverlap", true)
	return h
end

-- A landmark light from its spec { name, at, range, brightness, color }; its bulb is unseen (rule 7: the light comes
-- from inside a hero, no bulb blooms).
local function lamp(ctx: any, at: Vector3, spec: any): Part
	local color = ctx.colors[spec.color]
	assert(typeof(color) == "Color3", `biome {NAME}: no light colour '{tostring(spec.color)}'`)
	local bulb = Biome.light(ctx.lights, CFrame.new(at), spec, color, ctx.colors.glowNeon)
	bulb.Name = spec.name
	bulb.Transparency = 1
	return bulb
end

-- An animal spot (a marker pad) whose bottom is on `cf`.
local function spot(B: any, C: any, markers: Instance, name: string, cf: CFrame, where: string)
	local A = B.alcove
	local s = Kit.box(markers, name, A.spot, cf * CFrame.new(0, A.spot.Y / 2, 0), look(C, A.spotColor))
	s:SetAttribute("Biome", B.index)
	s:SetAttribute("Where", where)
	s:SetAttribute("LF_AllowFloat", true)
	s:SetAttribute("LF_AllowOverlap", true)
	Art.tag(s, "AnimalSpot")
end

-- ---------------------------------------------------------------------------------------------------------- the lead

local function lead(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.lead, ctx.colors, ctx.L
	local ceil = L.ceiling - L.bottom
	local frame = Kit.frame(cfg, T.angle, T.ring, L.bottom)
	local m = Art.model("GreatCrucible", "great_crucible", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- its high section hangs from the ceiling
	m:SetAttribute("LF_AllowBury", true) -- it stands on two floors and hangs under the ceiling: the audit measures from one floor
	local function at(a: number, u: number, i: number): Vector3
		return (frame * CFrame.new(a, u, i)).Position
	end
	local section = "high"
	local function mark(x: any): any
		local list = if typeof(x) == "Instance" then { x } else x
		for _, p in list do
			p:SetAttribute("Element", "lead")
			p:SetAttribute("Section", section)
			if section == "high" then
				p:SetAttribute("Hung", true) -- B6.cutRisks: at hangFloor or higher, chunky under hangThin
			end
		end
		return x
	end
	local function cut(x: any): any -- CutOK on a part or a list of parts
		local list = if typeof(x) == "Instance" then { x } else x
		for _, p in list do
			p:SetAttribute("CutOK", true)
		end
		return x
	end
	local function ends(s: number, a: number, b: number): (number, number) -- the range s * a to s * b, in order
		return math.min(s * a, s * b), math.max(s * a, s * b)
	end
	local iron, ironLight, glow, cream = look(C, "iron"), look(C, "ironLight"), look(C, "glowNeon"), look(C, "cream")

	-- High: the crucible, its molten top, merlons, spouts, pour heads and chains; every part Hung, at +101 or higher
	local H = T.high
	local belly, rim = H.tiers[3], H.tiers[4]
	assert(belly[1] == "Belly" and rim[1] == "Rim", `biome {B.name}: lead.high.tiers must end Belly, Rim`)
	for _, t in H.tiers do
		mark(octagon(m, t[1], frame, t[2], t[3], t[4], look(C, t[5])))
	end
	local HB = H.hotBand
	mark(cut(octagon(m, "HotBand", frame, HB.across, HB.bottom, HB.top, look(C, HB.color))))
	local Cr = H.cracks
	for j = 0, 7 do
		local f = flatOf(frame, j, belly[2] / 2)
		local s = if j % 2 == 0 then 1 else -1
		for k, run in { Cr.lower, Cr.upper } do
			local x = s * (if k == 1 then -Cr.step / 2 else Cr.step / 2)
			mark(cut(span(m, "BellyCrack", f, x - Cr.width / 2, x + Cr.width / 2, run[1], run[2], 0, Cr.proud, glow)))
		end
	end
	local Rv = H.rivets
	for j = 0, 7 do
		if j % 4 ~= 0 then -- flats 0 and 4 carry the spouts
			local f = flatOf(frame, j, rim[2] / 2)
			for _, x in Rv.along do
				mark(Kit.box(m, "Rivet", Vector3.new(Rv.size, Rv.size, Rv.size), f * CFrame.new(x, Rv.y, 0), ironLight))
			end
		end
	end
	local MT = H.moltenTop
	mark(octagon(m, "MoltenTop", frame, MT.across, MT.bottom, MT.top, cream))
	local Me = H.merlons
	for _, j in Me.flats do
		local f = flatOf(frame, j, rim[2] / 2)
		local top = rim[4] + Me.size.Y
		mark(span(m, "Merlon", f, -Me.size.X / 2, Me.size.X / 2, rim[4], top, -Me.size.Z, 0, ironLight))
		local base = f * CFrame.new(0, top, -Me.size.Z / 2)
		local length = ceil - H.plate.Y - top
		mark(chain(m, "Chain", base, length, H.chain, iron))
		mark(Kit.box(m, "CeilingPlate", H.plate, base * CFrame.new(0, length + H.plate.Y / 2, 0), iron))
	end
	local Sp, Hd, Mo = H.spout, H.head, H.mouth
	for _, s in { -1, 1 } do
		local x0, x1 = ends(s, Sp.from, Sp.to)
		mark(span(m, "Spout", frame, x0, x1, Sp.bottom, Sp.top, Sp.inFrom, Sp.inTo, iron))
		local mid = (Sp.inFrom + Sp.inTo) / 2
		mark(cut(span(m, "SpoutGlow", frame, x0, x1, Sp.top, Sp.top + Sp.stripProud, mid - Sp.strip / 2, mid + Sp.strip / 2, glow)))
		local h0, h1 = ends(s, Hd.from, Hd.to)
		mark(span(m, "PourHead", frame, h0, h1, Hd.bottom, Hd.top, Hd.inFrom, Hd.inTo, iron))
		local hx, hz = s * (Hd.from + Hd.to) / 2, (Hd.inFrom + Hd.inTo) / 2
		mark(cut(span(m, "Mouth", frame, hx - Mo.width / 2, hx + Mo.width / 2, Mo.bottom, Mo.top, Hd.inTo, Hd.inTo + Mo.proud, glow)))
		local c0 = Hd.inTo + Mo.proud
		mark(cut(span(m, "MouthCore", frame, hx - Mo.core / 2, hx + Mo.core / 2, Mo.coreBottom, Mo.coreTop, c0, c0 + Mo.coreProud, cream)))
		local length = ceil - H.plate.Y - Hd.top
		mark(chain(m, "Chain", frame * CFrame.new(hx, Hd.top, hz), length, H.chain, iron))
		mark(Kit.box(m, "CeilingPlate", H.plate, frame * CFrame.new(hx, ceil - H.plate.Y / 2, hz), iron))
		emit(host(m, B, C, "PourHost", at(hx, T.pourHost.up, Hd.inTo + T.pourHost.out)), B, ctx, "pourSparks", "sparkle", "Bottom")
	end
	emit(host(m, B, C, "MoltenHost", at(0, T.moltenHost.up, 0)), B, ctx, "moltenSmoke", "smoke", "Top")

	-- Middle: the twin falls (6 x 6, their tops inside the pour heads), cream cores, crust bands, splashes
	section = "mid"
	local M = T.mid
	local F, Co, Bn, Sl = M.fall, M.core, M.bands, M.splash
	local crust, lava, hot, ore = look(C, Bn.color), look(C, "lava"), look(C, "hot"), look(C, "oreNeon")
	for _, s in { -1, 1 } do
		local x0, x1 = ends(s, F.from, F.to)
		local fx, fz = s * (F.from + F.to) / 2, (F.inFrom + F.inTo) / 2
		mark(flag(span(m, "Lavafall", frame, x0, x1, F.bottom, F.top, F.inFrom, F.inTo, glow), "EdgeOK")) -- its top is inside the pour head
		mark(cut(span(m, "FallCore", frame, fx - Co.width / 2, fx + Co.width / 2, F.bottom, Co.top, F.inTo, F.inTo + Co.proud, cream)))
		local wide = (F.to - F.from) + 2 * Bn.proud
		for _, y in Bn.at do
			mark(cut(Kit.box(m, "CrustBand", Vector3.new(wide, Bn.height, wide), frame * CFrame.new(fx, y + Bn.height / 2, fz), crust)))
		end
		local foot = frame * CFrame.new(fx, 0, fz)
		mark(octagon(m, "SplashLava", foot, Sl.lava, F.bottom, Sl.lavaTop, lava))
		mark(octagon(m, "SplashHot", foot, Sl.hot, Sl.lavaTop, Sl.hotTop, hot))
		for _, e in Sl.embers do
			mark(ball(m, "SplashEmber", (foot * CFrame.new(s * e[1], Sl.lavaTop, e[2])).Position, Sl.ember, ore))
		end
		emit(host(m, B, C, "SplashHost", (foot * CFrame.new(0, M.splashHost.up, M.splashHost.out)).Position), B, ctx, "splash", "sparkle", "Top")
	end
	-- the pour stream (fix round 1): from the dam's crest to the crucible's foot, on the axis, with a cream core facing the pit
	local St = M.stream
	if St then
		local hw = St.width / 2
		mark(cut(flag(span(m, "PourStream", frame, -hw, hw, St.bottom, St.top, -hw, hw, glow), "EdgeOK")))
		mark(cut(span(m, "PourStreamCore", frame, -St.core / 2, St.core / 2, St.bottom, St.top, hw, hw + St.coreProud, cream)))
	end

	-- Low: the Lavafall Dam, its insets on the face (all 0.2 proud, CutOK) and its pools
	section = "low"
	local Lo = T.low
	local Dm = Lo.dam
	mark(span(m, "Dam", frame, Dm.from, Dm.to, Dm.bottom, Dm.top, Dm.inFrom, Dm.inTo, look(C, Dm.color)))
	local face = Dm.inTo
	local function inset(name: string, x: number, w: number, y0: number, y1: number, z0: number, z1: number, key: string)
		mark(cut(span(m, name, frame, x - w / 2, x + w / 2, y0, y1, face + z0, face + z1, look(C, key))))
	end
	local Su, G, Gm, Si, Cs, Wh, Po = Lo.sluices, Lo.gates, Lo.mouths, Lo.sill, Lo.crest, Lo.wheels, Lo.pools
	for _, x in Su.at do
		inset("Sluice", x, Su.width, Su.bottom, Su.top, 0, Su.proud, "glowNeon")
		inset("SluiceCore", x, Su.core, Su.bottom, Su.top, Su.proud, Su.proud + Su.coreProud, "cream")
		inset("Gate", x, G.width, G.bottom, G.top, 0, G.proud, G.color)
		inset("GateMouth", x, Gm.width, Gm.bottom, Gm.top, G.proud, G.proud + Gm.proud, "glowNeon")
		local c0 = G.proud + Gm.proud
		inset("GateMouthCore", x, Gm.core, Gm.coreBottom, Gm.coreTop, c0, c0 + Gm.coreProud, "cream")
		local pool = frame * CFrame.new(x, 0, face + Po.out)
		mark(octagon(m, "PoolLava", pool, Po.lava, Dm.bottom, Po.lavaTop, lava))
		mark(octagon(m, "PoolHot", pool, Po.hot, Po.lavaTop, Po.hotTop, glow))
		emit(host(m, B, C, "PoolHost", at(x, Lo.poolHost.up, face + Lo.poolHost.out)), B, ctx, "splash", "sparkle", "Top")
	end
	local mid, width = (Dm.from + Dm.to) / 2, Dm.to - Dm.from
	inset("Sill", mid, width, Si.bottom, Si.top, 0, Si.proud, Si.color)
	inset("Crest", mid, width, Cs.bottom, Cs.top, 0, Cs.proud, Cs.color)
	for _, x in Wh.at do
		inset("ValvePlate", x, Wh.plate, Wh.bottom, Wh.top, 0, Wh.proud, "iron")
		local hy = (Wh.bottom + Wh.top) / 2
		inset("ValveHub", x, Wh.hub, hy - Wh.hub / 2, hy + Wh.hub / 2, Wh.proud, 2 * Wh.proud, "ironLight")
	end

	for _, l in T.lights do
		lamp(ctx, at(l.at[1], l.at[2], l.at[3]), l)
	end
	Art.pivotBottom(m, frame)
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- heroes

-- The Obsidian Crown on the lava ring: an island, a pool with a hot spot, seven square spikes turned to the middle.
local function crown(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local K, C, L = B.crown, ctx.colors, ctx.L
	local frame = Kit.frame(cfg, K.angle, K.ring, L.bottom)
	local m = Art.model("ObsidianCrown", "obsidian_crown", B.name)
	local I, Pl, Hs, S = K.island, K.pool, K.hotSpot, K.spikes
	octagon(m, "Island", frame, I.across, I.bottom, I.top, look(C, I.color))
	octagon(m, "Pool", frame, Pl.across, Pl.bottom, Pl.top, look(C, Pl.color))
	for _, p in octagon(m, "HotSpot", frame, Hs.across, Hs.bottom, Hs.top, look(C, Hs.color)) do
		p:SetAttribute("CutOK", true) -- a glow 0.1 over the pool: the cut at the first level II stop takes it with the pool
	end
	local obsidian, sheen = look(C, "obsidian"), look(C, S.sheen.color)
	local h = S.size / 2
	for k = 1, S.count do
		local phi = S.start + 360 * (k - 1) / S.count -- degrees from the frame's +Z (the pit) toward +X
		local snap = phi - 90 * math.round(phi / 90) -- a square faces the middle at every quarter turn
		local r = math.rad(phi)
		local base = frame * CFrame.new(S.radius * math.sin(r), 0, S.radius * math.cos(r)) * CFrame.Angles(0, math.rad(snap), 0)
		local tall = S.tall[k] == true
		local bodyTop = if tall then S.tallSteps.body else S.short.body
		span(m, "Spike", base, -h, h, S.bottom, bodyTop, -h, h, obsidian)
		flag(span(m, "Sheen", base, -S.sheen.width / 2, S.sheen.width / 2, S.bottom, bodyTop, h, h + S.sheen.proud, sheen), "CutOK")
		if tall then
			local St = S.tallSteps
			span(m, "SpikeTip", base, -St.tip / 2, St.tip / 2, bodyTop, St.tipTop, -St.tip / 2, St.tip / 2, obsidian)
			span(m, "SpikePoint", base, -St.point / 2, St.point / 2, St.tipTop, St.pointTop, -St.point / 2, St.point / 2, obsidian)
			assert(St.pointTop <= L.ceiling - L.bottom - B.clear, `biome {B.name}: the crown's spikes reach the ceiling`)
		else
			local Sh = S.short
			span(m, "SpikeTip", base, -Sh.tip / 2, Sh.tip / 2, bodyTop, Sh.tipTop, -Sh.tip / 2, Sh.tip / 2, obsidian)
		end
	end
	lamp(ctx, (frame * CFrame.new(K.light.at[1], K.light.at[2], K.light.at[3])).Position, K.light)
	emit(host(m, B, C, "EmberHost", (frame * CFrame.new(0, K.host.up, 0)).Position), B, ctx, "crownEmbers", "sparkle", "Top")
	spot(B, C, markers, "AnimalSpot_CrownRim", frame * CFrame.new(K.spot.along, I.top, K.spot.out), "crown")
	Art.pivotBottom(m, frame * CFrame.new(0, I.bottom, 0))
	atomic(B, m)
	m.Parent = parent
end

-- The Ember Bridge: two piers on the lava ring, a deck in the +83.3 to +86.3 window broken in the middle (a jagged
-- gap), parapets on its main pieces, ember drips under the broken ends.
local function bridge(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local Br, C, L = B.bridge, ctx.colors, ctx.L
	local a = Kit.at(cfg, Br.piers[1], Br.ring, L.bottom)
	local b = Kit.at(cfg, Br.piers[2], Br.ring, L.bottom)
	local frame = CFrame.fromMatrix((a + b) / 2, (b - a).Unit, UP) -- +X from the first pier to the second, +Z toward the pit
	local half = (b - a).Magnitude / 2
	local m = Art.model("EmberBridge", "ember_bridge", B.name)
	local P, Dk, Pa = Br.pier, Br.deck, Br.parapet
	local stone, parapet, ore = look(C, Dk.color), look(C, Pa.color), look(C, "oreNeon")
	local reach, g = half + Dk.over, Dk.gap / 2
	for _, s in { -1, 1 } do
		local px = s * half
		span(m, "Pier", frame, px - P.size / 2, px + P.size / 2, P.bottom, P.top, -P.size / 2, P.size / 2, look(C, P.color))
		local x0, x1 = math.min(s * (g + Dk.jag), s * reach), math.max(s * (g + Dk.jag), s * reach)
		span(m, "Deck", frame, x0, x1, Dk.bottom, Dk.top, -Dk.width / 2, Dk.width / 2, stone)
		local j0, j1 = math.min(s * g, s * (g + Dk.jag)), math.max(s * g, s * (g + Dk.jag))
		local off = -s * (Dk.width - Dk.jagWidth) / 2 -- the -X end's jag toward the pit, the +X end's away
		span(m, "DeckJag", frame, j0, j1, Dk.bottom, Dk.top, off - Dk.jagWidth / 2, off + Dk.jagWidth / 2, stone)
		for _, z in { -1, 1 } do
			local zc = z * (Dk.width - Pa.width) / 2
			span(m, "Parapet", frame, x0, x1, Dk.top, Pa.top, zc - Pa.width / 2, zc + Pa.width / 2, parapet)
		end
		for _, d in Br.drips.list do
			ball(m, "Drip", (frame * CFrame.new(s * d[1], Dk.bottom - Br.drips.d / 2, s * d[2])).Position, Br.drips.d, ore)
		end
	end
	lamp(ctx, (frame * CFrame.new(Br.light.at[1], Br.light.at[2], Br.light.at[3])).Position, Br.light)
	spot(B, C, markers, "AnimalSpot_BridgeDeck", frame * CFrame.new(Br.spot.along, Dk.top, Br.spot.out), "bridge")
	Art.pivotBottom(m, frame * CFrame.new(0, P.bottom, 0))
	atomic(B, m)
	m.Parent = parent
end

-- Level I's flanks, hung: the Spare Ladle and the cage lantern (the Floating folder).
local function flanks(cfg: any, B: any, ctx: any, parent: Instance)
	local C, L = ctx.colors, ctx.L
	local ceil = L.ceiling - L.bottom
	local Ch = B.lead.high.chain
	local iron, ironLight = look(C, "iron"), look(C, "ironLight")
	-- the ladle
	local Ld = B.ladle
	local frame = Kit.frame(cfg, Ld.angle, Ld.ring, L.bottom)
	local m = Art.model("SpareLadle", "spare_ladle", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- hung from the ceiling
	octagon(m, "Body", frame, Ld.body.across, Ld.body.bottom, Ld.body.top, look(C, Ld.body.color))
	octagon(m, "Rim", frame, Ld.rim.across, Ld.rim.bottom, Ld.rim.top, look(C, Ld.rim.color))
	local Lp = Ld.lip
	local lipTop = Ld.rim.bottom + Lp.size.Y
	span(m, "Lip", frame, -Lp.size.X / 2, Lp.size.X / 2, Ld.rim.bottom, lipTop, Lp.from, Lp.from + Lp.size.Z, look(C, Lp.color))
	ball(m, "Ember", (frame * CFrame.new(0, lipTop + Ld.ember / 2, Lp.from + Lp.size.Z - Ld.ember * 0.75)).Position, Ld.ember, look(C, "oreNeon"))
	local Lg = Ld.lugs
	for _, s in { -1, 1 } do
		local x = s * Lg.along
		span(m, "Lug", frame, x - Lg.size / 2, x + Lg.size / 2, Ld.rim.top, Lg.top, -Lg.size / 2, Lg.size / 2, ironLight)
		chain(m, "Chain", frame * CFrame.new(x, Lg.top, 0), ceil - Ld.plate.Y - Lg.top, Ch, iron)
		Kit.box(m, "CeilingPlate", Ld.plate, frame * CFrame.new(x, ceil - Ld.plate.Y / 2, 0), iron)
	end
	lamp(ctx, (frame * CFrame.new(Ld.light.at[1], Ld.light.at[2], Ld.light.at[3])).Position, Ld.light)
	emit(host(m, B, C, "SmokeHost", (frame * CFrame.new(0, Ld.host.up, 0)).Position), B, ctx, "ladleSmoke", "smoke", "Top")
	Art.pivotBottom(m, frame * CFrame.new(0, Ld.body.bottom, 0))
	m.Parent = parent
	-- the lantern
	local Ln = B.lantern
	frame = Kit.frame(cfg, Ln.angle, Ln.ring, L.bottom)
	local n = Art.model("CageLantern", "cage_lantern", B.name)
	n:SetAttribute("LF_AllowFloat", true) -- hung from the ceiling
	local Fl, Bs, Bu, Cp = Ln.floor, Ln.bars, Ln.bulb, Ln.cap
	local floorTop = Fl.bottom + Fl.height
	span(n, "Floor", frame, -Fl.size / 2, Fl.size / 2, Fl.bottom, floorTop, -Fl.size / 2, Fl.size / 2, iron)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local x, z = sx * Bs.inset, sz * Bs.inset
			span(n, "Bar", frame, x - Bs.size / 2, x + Bs.size / 2, floorTop, Bs.top, z - Bs.size / 2, z + Bs.size / 2, iron)
		end
	end
	Kit.box(n, "Bulb", Vector3.new(Bu.size, Bu.size, Bu.size), frame * CFrame.new(0, Bu.centre, 0), look(C, "cream"))
	span(n, "Cap", frame, -Cp.size / 2, Cp.size / 2, Cp.bottom, Cp.top, -Cp.size / 2, Cp.size / 2, iron)
	chain(n, "Chain", frame * CFrame.new(0, Cp.top, 0), ceil - Ln.plate.Y - Cp.top, Ch, iron)
	Kit.box(n, "CeilingPlate", Ln.plate, frame * CFrame.new(0, ceil - Ln.plate.Y / 2, 0), iron)
	lamp(ctx, (frame * CFrame.new(Ln.light.at[1], Ln.light.at[2], Ln.light.at[3])).Position, Ln.light)
	Art.pivotBottom(n, frame * CFrame.new(0, Fl.bottom, 0))
	n.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- walls

-- Wall III, the black wall: cracks, drapes, the six spills, the two colonnades.
local function wallThree(cfg: any, B: any, ctx: any, parent: Instance)
	local W3, C, L, D = B.wallThree, ctx.colors, ctx.L, B.drop
	local W = walls(cfg, ctx).III
	local ring = W.ring
	local glow, cream = look(C, "glowNeon"), look(C, "cream")
	local get, finish = sideModels(cfg, B, ctx, "BlackWall", "black_wall", ring)
	local function face(side: number, along: number?): CFrame
		return Biome.onWall(cfg, side, ring, 0, L.bottom, along)
	end
	for n, c in W3.cracks do
		local x0, x1 = crack(get(c[1]), face(c[1]), c[2], W.foot, c[3], W3.crack, Random.new(B.seed + n), glow)
		fitsSpan(cfg, B, ring, x0, x1, `wall III crack {n}`)
	end
	for n, d in W3.drapes do
		fitsSpan(cfg, B, ring, d[2] - d[3] / 2, d[2] + d[3] / 2, `wall III drape {n}`)
		drape(get(d[1]), face(d[1]), d[2], d[3], d[4], W.cliffTop, W3.drape, C)
	end
	-- the spills: on the cliff, on the cap's face (capOverhang in front), over the lip back to the lava ring
	local Sp = W3.spill
	local over = cfg.Shared.capOverhang
	local lavaTop = W.top + B.lava.rise
	local hw, cw = Sp.width / 2, Sp.core / 2
	local front, core = Sp.proud, Sp.proud + Sp.coreProud
	for n, a in W3.spills do
		local side, along = sideOf(cfg, a, ring)
		fits(cfg, B, a, ring, Sp.width, `wall III spill {n}`)
		local p = get(side)
		local cliff = face(side, along)
		local capFace = Biome.onWall(cfg, side, ring, over, L.bottom, along)
		local back = -(Sp.back - (ring - over)) -- the lava ring's inner edge, in the cap face's frame
		span(p, "Spill", cliff, -hw, hw, W.foot, W.cliffTop, 0, front, glow)
		span(p, "SpillCore", cliff, -cw, cw, W.foot, W.cliffTop, front, core, cream)
		span(p, "Spill", capFace, -hw, hw, W.cliffTop, W.top, 0, front, glow)
		span(p, "SpillCore", capFace, -cw, cw, W.cliffTop, W.top, front, core, cream)
		span(p, "SpillLip", capFace, -hw, hw, W.top, lavaTop, back, front, glow)
		span(p, "SpillCore", capFace, -cw, cw, W.top, lavaTop, front, core, cream)
		span(p, "SpillCore", capFace, -cw, cw, lavaTop, lavaTop + Sp.coreProud, back, core, cream)
	end
	finish(parent)
	-- the colonnades: columns against the wall, tops in the +40.7 to +44 window (asserted: rule 2), a 1-stud ash top on
	-- each (the slag's top edge is under it: EdgeOK on both)
	local Co = W3.colonnade
	for n, cn in W3.colonnades do
		local f = face(cn.angle)
		local m = Art.model(`Colonnade{n}`, "basalt_colonnade", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- against its wall
		for k, col in cn.columns do
			local x, w, d, top = col[1], col[2], col[3], col[4]
			local key = if Co.alt and k % 2 == 0 then Co.alt else Co.color
			assert(top >= D.edges[1][2] + D.wallStuds - 0.001 and top <= D.edges[2][1] + D.minStep + 0.001, `biome {B.name}: colonnade {n} column {k} ends at +{top}, inside an edge window (rule 2)`)
			fits(cfg, B, cn.angle, ring, w, `colonnade {n} column {k}`, x)
			flag(span(m, "Column", f, x - w / 2, x + w / 2, W.foot, top - Co.topHeight, 0, d, look(C, key)), "EdgeOK")
			local Se = Co.seam
			if Se then -- a flat Neon seam up the column's face (vertical, 0.2 proud: paint under rule 2)
				local s = flag(span(m, "ColumnSeam", f, x - Se.width / 2, x + Se.width / 2, W.foot + Se.foot, top - Co.topHeight - Se.gap, d, d + Se.proud, look(C, "glowNeon")), "EdgeOK")
				s:SetAttribute("CutOK", true)
			end
			flag(span(m, "ColumnTop", f, x - w / 2, x + w / 2, top - Co.topHeight, top, 0, d, look(C, Co.top)), "EdgeOK")
		end
		Art.pivotBottom(m, f * CFrame.new(0, W.foot, 0))
		m.Parent = parent
	end
end

-- Wall II, the foundry wall: cracks, drapes, straps with rivets, valve bays, vent bays.
local function wallTwo(cfg: any, B: any, ctx: any, parent: Instance)
	local W2, C, L = B.wallTwo, ctx.colors, ctx.L
	local W = walls(cfg, ctx).II
	local ring = W.ring
	local glow, iron, ironLight = look(C, "glowNeon"), look(C, "iron"), look(C, "ironLight")
	local get, finish = sideModels(cfg, B, ctx, "FoundryWall", "foundry_wall", ring)
	local function face(side: number, along: number?): CFrame
		return Biome.onWall(cfg, side, ring, 0, L.bottom, along)
	end
	for n, c in W2.cracks do
		local x0, x1 = crack(get(c[1]), face(c[1]), c[2], W.foot, c[3], W2.crack, Random.new(B.seed + 100 + n), glow)
		fitsSpan(cfg, B, ring, x0, x1, `wall II crack {n}`)
	end
	for n, d in W2.drapes do
		fitsSpan(cfg, B, ring, d[2] - d[3] / 2, d[2] + d[3] / 2, `wall II drape {n}`)
		drape(get(d[1]), face(d[1]), d[2], d[3], d[4], W.cliffTop, W2.drape, C)
	end
	local St = W2.straps
	fitsSpan(cfg, B, ring, -St.width / 2, St.width / 2, "wall II's straps")
	for _, side in St.sides do
		local p, f = get(side), face(side)
		for _, y in St.at do
			span(p, "Strap", f, -St.width / 2, St.width / 2, y, y + St.height, 0, St.proud, look(C, St.color))
			for _, x in St.rivets do
				ball(p, "Rivet", (f * CFrame.new(x, y + St.height / 2, St.proud)).Position, St.rivet, ironLight)
			end
		end
	end
	finish(parent)
	local VB = W2.valveBays
	local Pp, Bd, Pq, Wh, Ga = VB.pipe, VB.bands, VB.plaque, VB.wheel, VB.gauge
	for n, a in VB.at do
		local side, along = sideOf(cfg, a, ring)
		fits(cfg, B, a, ring, VB.width, `valve bay {n}`)
		local f = face(side, along)
		local m = Art.model(`ValveBay{n}`, "valve_bay", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- on its wall
		for _, s in { -1, 1 } do
			local x = s * Pp.along
			span(m, "Pipe", f, x - Pp.size / 2, x + Pp.size / 2, Pp.bottom, Pp.top, 0, Pp.size, iron)
			for _, y in Bd.at do
				flag(span(m, "PipeBand", f, x - Pp.size / 2 - Bd.proud, x + Pp.size / 2 + Bd.proud, y, y + Bd.height, -Bd.proud, Pp.size + Bd.proud, look(C, Bd.color)), "CutOK")
			end
		end
		span(m, "Plaque", f, -Pq.width / 2, Pq.width / 2, Pq.bottom, Pq.top, 0, Pq.proud, look(C, Pq.color))
		span(m, "Wheel", f, -Wh.size / 2, Wh.size / 2, Wh.bottom, Wh.top, Pq.proud, Pq.proud + Wh.proud, look(C, Wh.color))
		span(m, "Gauge", f, -Ga.size / 2, Ga.size / 2, Ga.bottom, Ga.top, Pq.proud, Pq.proud + Ga.proud, look(C, Ga.color))
		Art.pivotBottom(m, f * CFrame.new(0, Pp.bottom, 0))
		m.Parent = parent
	end
	local VV = W2.ventBays
	local Pl, Sl = VV.plate, VV.slots
	for n, a in VV.at do
		local side, along = sideOf(cfg, a, ring)
		fits(cfg, B, a, ring, Pl.width, `vent bay {n}`)
		local f = face(side, along)
		local m = Art.model(`VentBay{n}`, "vent_bay", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- on its wall
		m:SetAttribute("LF_AllowBury", true) -- on the wall under the terrace above (as the side models)
		span(m, "VentPlate", f, -Pl.width / 2, Pl.width / 2, Pl.bottom, Pl.top, 0, Pl.proud, look(C, Pl.color))
		for _, y in Sl.at do
			span(m, "VentSlot", f, -Sl.width / 2, Sl.width / 2, y, y + Sl.height, Pl.proud, Pl.proud + Sl.proud, glow)
		end
		Art.pivotBottom(m, f * CFrame.new(0, Pl.bottom, 0))
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- floors

-- Floor III: the spire field and the smoke stacks.
local function spireField(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C, L = B.spireField, ctx.colors, ctx.L
	local y0 = L.terraces[3].floor - L.bottom
	local limit = L.ceiling - L.bottom - B.clear
	local rock, ore = look(C, S.color or "cliff"), look(C, "oreNeon")
	local hb = S.body / 2
	for n, sp in S.spires do
		local kind: string = sp[3]
		local pointTop = S.pointTop[kind]
		assert(pointTop, `biome {B.name}: spire {n} has no kind '{kind}'`)
		local base = Kit.frame(cfg, sp[1], sp[2], L.bottom)
		local m = Art.model(`Spire{n}`, "ember_spire", B.name)
		span(m, "Body", base, -hb, hb, y0, S.bodyTop, -hb, hb, rock)
		local y = S.bodyTop
		for _, st in S.steps do
			span(m, "Step", base, -st[1] / 2, st[1] / 2, y, st[2], -st[1] / 2, st[1] / 2, rock)
			y = st[2]
		end
		local tip = if S.glowTip and S.glowTip[kind] then look(C, "oreNeon") else rock -- fix round 1: glowing tips
		span(m, "Point", base, -S.point / 2, S.point / 2, y, pointTop, -S.point / 2, S.point / 2, tip)
		local top = pointTop
		if kind == "ball" then
			ball(m, "Ember", (base * CFrame.new(0, pointTop + S.ball / 2, 0)).Position, S.ball, ore)
			top += S.ball
		end
		assert(top <= limit + 0.001, `biome {B.name}: spire {n} ends at +{top}, over +{limit}`)
		Art.pivotBottom(m, base * CFrame.new(0, y0, 0))
		m.Parent = parent
	end
	local Sk = S.stack
	for n, st in S.stacks do
		local base = Kit.frame(cfg, st[1], st[2], L.bottom)
		local m = Art.model(`SmokeStack{n}`, "smoke_stack", B.name)
		span(m, "Stack", base, -Sk.body / 2, Sk.body / 2, y0, Sk.top, -Sk.body / 2, Sk.body / 2, rock)
		span(m, "StackCap", base, -Sk.cap / 2, Sk.cap / 2, Sk.top, Sk.capTop, -Sk.cap / 2, Sk.cap / 2, look(C, "ash"))
		emit(host(m, B, C, "SmokeHost", (base * CFrame.new(0, Sk.host, 0)).Position), B, ctx, "stackSmoke", "smoke", "Top")
		Art.pivotBottom(m, base * CFrame.new(0, y0, 0))
		m.Parent = parent
	end
end

-- Floor II: the lava ring (plain panels, veins, crust plates, bubbles) and its ember hosts.
local function lavaRing(cfg: any, B: any, ctx: any, parent: Instance)
	local Lv, C, L = B.lava, ctx.colors, ctx.L
	local floor = L.terraces[2].floor
	local top = floor - L.bottom + Lv.rise -- band studs
	local m = Art.model("LavaRing", "lava_ring", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- a ring round the pit: its bounding box's middle is over the pit
	m:SetAttribute("LF_AllowOverlap", true) -- the lava is a floor layer: the falls, the crown, the bridge and the isle stand in it
	Kit.ringSolid(m, cfg, "Lava", Lv.inner, Lv.outer, floor + Lv.rise, Lv.rise, look(C, "lava"))
	local rng = Random.new(B.seed)
	local V = Lv.vein
	local glow = look(C, "glowNeon")
	local w = V.width / 2
	for i = 0, cfg.PIT_SIDES - 1 do
		local f = Kit.frame(cfg, Kit.sideAngle(cfg, i), 0, L.bottom) -- on the axis: a point at ring r of this side is z = -r
		local x0 = rng:NextInteger(V.from, V.to)
		local x1 = x0 + V.jog
		local r1, r2, r3 = V.rings[1], V.rings[2], V.rings[3]
		span(m, "Vein", f, x0 - w, x0 + w, top, top + V.proud, -(r2 - w), -r1, glow)
		span(m, "Vein", f, x0 - w, x1 + w, top, top + V.proud, -(r2 + w), -(r2 - w), glow)
		span(m, "Vein", f, x1 - w, x1 + w, top, top + V.proud, -r3, -(r2 + w), glow)
	end
	local Pl = Lv.plates
	local plate = look(C, Pl.color)
	for _ = 1, Pl.count do
		local a, r = rng:NextNumber(0, 360), rng:NextNumber(Pl.rings[1], Pl.rings[2])
		local sx, sz = rng:NextInteger(Pl.size[1], Pl.size[2]), rng:NextInteger(Pl.size[1], Pl.size[2])
		local yaw = rng:NextNumber(0, 90)
		Kit.box(m, "Crust", Vector3.new(sx, Pl.proud, sz), Kit.frame(cfg, a, r, L.bottom + top + Pl.proud / 2) * CFrame.Angles(0, math.rad(yaw), 0), plate)
	end
	local Bb = Lv.bubbles
	local bubble = look(C, Bb.color)
	for _ = 1, Bb.count do
		local a, r = rng:NextNumber(0, 360), rng:NextNumber(Bb.rings[1], Bb.rings[2])
		ball(m, "Bubble", Kit.at(cfg, a, r, L.bottom + top), rng:NextNumber(Bb.d[1], Bb.d[2]), bubble)
	end
	for n, h in Lv.hosts do
		emit(host(m, B, C, `EmberHost{n}`, Kit.at(cfg, h[1], h[2], L.bottom + Lv.hostUp)), B, ctx, "lavaEmbers", "sparkle", "Top")
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, 0, floor))
	m.Parent = parent
end

-- Floor I: the story groups (flat kit models) and two spark hosts over the vent plates.
local function floorOne(cfg: any, B: any, ctx: any, kit: Instance, props: Instance, flow: Instance)
	local L = ctx.L
	Biome.groups(cfg, B, ctx, kit, props)
	local m = Art.model("VentSparks", "vent_sparks", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- unseen hosts over the vents
	for n, v in B.vents do
		emit(host(m, B, ctx.colors, `SparkHost{n}`, Kit.at(cfg, v[1], v[2], L.bottom + B.ventUp)), B, ctx, "ventSparks", "sparkle", "Top")
	end
	Art.pivotBottom(m, Kit.frame(cfg, B.vents[1][1], B.vents[1][2], L.terraces[1].floor))
	m.Parent = flow
end

-- The animal spots: two alcoves, the cinder and spire pads, the lava isle (CrownRim and BridgeDeck come with their
-- heroes): 11 in all.
local function animalSpots(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local C, L = ctx.colors, ctx.L
	local W = walls(cfg, ctx)
	for n, a in B.alcoves do
		local wall = if a[1] == 3 then W.III else W.II
		local ledgeTop = L.bottom + B.alcoveLedge[if a[1] == 3 then 1 else 2]
		fits(cfg, B, a[2], wall.ring, B.alcove.ledge.X, `alcove {n}`)
		Biome.alcove(B, ctx, parent, markers, n, Biome.onWall(cfg, a[2], wall.ring, 0, ledgeTop))
	end
	for _, s in B.spots do
		spot(B, C, markers, `AnimalSpot_{s.name}`, Kit.frame(cfg, s.angle, s.ring, L.terraces[s.floor].floor), if s.floor == 3 then "spires" else "cinders")
	end
	local Is = B.isle
	local base = Kit.frame(cfg, Is.angle, Is.ring, L.bottom)
	local y0 = L.terraces[2].floor - L.bottom
	local m = Art.model("LavaIsle", "lava_isle", B.name)
	octagon(m, "Isle", base, Is.across, y0, Is.top, look(C, Is.color))
	Art.pivotBottom(m, base * CFrame.new(0, y0, 0))
	m.Parent = parent
	spot(B, C, markers, "AnimalSpot_LavaIsle", base * CFrame.new(0, Is.top, 0), "isle")
end

-- ---------------------------------------------------------------------------------------------------------- ceiling

-- Stalactites, counterweights on chains, fissures with ash crusts and drips, the smoke and ash hosts. Every hung piece
-- ends at B.hangFloor or higher.
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local Ce, C, L = B.ceiling, ctx.colors, ctx.L
	local ceil = L.ceiling - L.bottom
	local rock, glow, ore, iron, ash = look(C, "cliff"), look(C, "glowNeon"), look(C, "oreNeon"), look(C, "iron"), look(C, "ash")
	local St = Ce.stalactite
	for n, s in Ce.stalactites do
		local base = Kit.frame(cfg, s[1], s[2], L.bottom)
		local tip: number = s[3]
		local lowest = tip - St.glow - St.ball
		assert(lowest >= B.hangFloor - 0.001, `biome {B.name}: stalactite {n} hangs down to +{lowest}`)
		local m = Art.model(`Stalactite{n}`, "stalactite", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- grown from the ceiling
		local y = ceil
		for _, step in St.steps do
			span(m, "Rock", base, -step[1] / 2, step[1] / 2, step[2], y, -step[1] / 2, step[1] / 2, rock)
			y = step[2]
		end
		span(m, "Rock", base, -St.last / 2, St.last / 2, tip, y, -St.last / 2, St.last / 2, rock)
		span(m, "Glow", base, -St.last / 2, St.last / 2, tip - St.glow, tip, -St.last / 2, St.last / 2, glow)
		ball(m, "Ember", (base * CFrame.new(0, tip - St.glow - St.ball / 2, 0)).Position, St.ball, ore)
		Art.pivotBottom(m, base * CFrame.new(0, lowest, 0))
		m.Parent = parent
	end
	local Wt = Ce.weight
	for n, c in Ce.chains do
		local base = Kit.frame(cfg, c[1], c[2], L.bottom)
		local m = Art.model(`Counterweight{n}`, "counterweight", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- hung from the ceiling
		local top = Wt.bottom + Wt.size.Y
		span(m, "Weight", base, -Wt.size.X / 2, Wt.size.X / 2, Wt.bottom, top, -Wt.size.Z / 2, Wt.size.Z / 2, iron)
		chain(m, "Chain", base * CFrame.new(0, top, 0), ceil - Ce.plate.Y - top, B.lead.high.chain, iron)
		Kit.box(m, "CeilingPlate", Ce.plate, base * CFrame.new(0, ceil - Ce.plate.Y / 2, 0), iron)
		Art.pivotBottom(m, base * CFrame.new(0, Wt.bottom, 0))
		m.Parent = parent
	end
	-- fissures: runs between the points (each along or across); a run owns the corner square at its end, so no two
	-- strips overlap; crust plates beside each run longer than twice plateTrim and a stud; drips under the first runs
	local Fi = Ce.fissure
	local hw = Fi.width / 2
	for n, fs in Ce.fissures do
		local base = Kit.frame(cfg, fs.angle, fs.ring, L.bottom)
		local m = Art.model(`Fissure{n}`, "ceiling_fissure", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- set in the ceiling
		local pts = fs.points
		assert(#pts - 1 >= Fi.drips, `biome {B.name}: fissure {n} has fewer runs than drips`)
		-- a box over [a0, a1] along the run's direction and [c0, c1] across it
		local function piece(name: string, alongX: boolean, a0: number, a1: number, c0: number, c1: number, y0: number, lk: any)
			local lo, hi = math.min(a0, a1), math.max(a0, a1)
			if alongX then
				span(m, name, base, lo, hi, y0, ceil, c0, c1, lk)
			else
				span(m, name, base, c0, c1, y0, ceil, lo, hi, lk)
			end
		end
		for k = 1, #pts - 1 do
			local p, q = pts[k], pts[k + 1]
			local dx, dz = q[1] - p[1], q[2] - p[2]
			assert((dx == 0) ~= (dz == 0), `biome {B.name}: fissure {n} run {k} must run along or across`)
			local alongX = dz == 0
			local u = if alongX then math.sign(dx) else math.sign(dz)
			local start = if alongX then p[1] else p[2]
			local cross = if alongX then p[2] else p[1]
			local len = math.abs(dx) + math.abs(dz)
			local s0 = if k == 1 then -hw else hw -- after the first run the corner square belongs to the run before
			piece("Fissure", alongX, start + u * s0, start + u * (len + hw), cross - hw, cross + hw, ceil - Fi.thick, glow)
			if len - 2 * Fi.plateTrim >= 1 then
				for _, side in { -1, 1 } do
					local c = cross + side * (hw + Fi.plate / 2)
					piece("Crust", alongX, start + u * Fi.plateTrim, start + u * (len - Fi.plateTrim), c - Fi.plate / 2, c + Fi.plate / 2, ceil - Fi.plateThick, ash)
				end
			end
			if k <= Fi.drips then
				local mx, mz = (p[1] + q[1]) / 2, (p[2] + q[2]) / 2
				ball(m, "Drip", (base * CFrame.new(mx, ceil - Fi.thick - Fi.drip / 2, mz)).Position, Fi.drip, ore)
			end
		end
		Art.pivotBottom(m, base * CFrame.new(0, ceil - Fi.thick - Fi.drip, 0))
		m.Parent = parent
	end
	-- the smoke sheets and the falling ash: unseen hosts
	local m = Art.model("CeilingHaze", "ceiling_haze", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	for n, s in Ce.smoke.list do
		emit(host(m, B, C, `SmokeHost{n}`, Kit.at(cfg, s[1], s[2], L.bottom + Ce.smoke.up)), B, ctx, "ceilingSmoke", "smoke", "Top")
	end
	for n, s in Ce.ash.list do
		emit(host(m, B, C, `AshHost{n}`, Kit.at(cfg, s[1], s[2], L.bottom + Ce.ash.up)), B, ctx, "ashFall", "sparkle", "Bottom")
	end
	Art.pivotBottom(m, Kit.frame(cfg, Ce.smoke.list[1][1], Ce.smoke.list[1][2], L.bottom + Ce.smoke.up))
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- checks

-- Dev check, prints nothing and changes nothing (spec v003 sections 3.2 to 3.4). Lists:
--   the cut rule   a part in Heroes, Props, Flow or Lights that is not a ball, under B.drop.thin across (its Across, or
--                  its smaller horizontal size), spans a level's stop heights inside that level's dirt reach and is not
--                  wall-mounted (its far side within wallGap of a cliff that stands at those heights), unless CutOK;
--   the edge rule  the same folders: a part whose top or bottom is between a level's first stop + minStep and its last
--                  stop + wallStuds (FloorEdges' rounded stops, B.drop.edges) inside that level's reach, and that stands
--                  more than B.drop.flat proud of the face the dirt meets there (the wall; within the cap's height, the
--                  cap's face), unless a ball, CutOK or EdgeOK;
--   hung pieces    every part in Floating and every part with Hung: its lowest point under B.hangFloor, or under
--                  B.hangThin while under thin across and not a ball or CutOK.
-- Parts with Transparency 0.9 or more (hosts, bulbs) are skipped.
function B6.cutRisks(root: Instance, cfg: any): { string }
	local B = cfg.B06
	local D = B.drop
	local Sh = cfg.Shared
	local EPS = 0.01 -- the check's float tolerance: touching a range's end is not crossing it
	local LEVELS = { "III", "II", "I" } -- the game's names for D.stops, D.edges and D.reach (deepest first)
	local bottom = Biome.layout(cfg, B).bottom
	local step = 360 / cfg.PIT_SIDES
	local out: { string } = {}
	local function corners(p: BasePart): { Vector3 }
		local h = p.Size / 2
		local list: { Vector3 } = {}
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					table.insert(list, p.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)) - cfg.ORIGIN)
				end
			end
		end
		return list
	end
	local function bounds(p: BasePart): (number, number, number, number)
		local lo, hi, near, far = math.huge, -math.huge, math.huge, 0
		for _, c in corners(p) do
			lo, hi = math.min(lo, c.Y - bottom), math.max(hi, c.Y - bottom)
			local r = math.sqrt(c.X * c.X + c.Z * c.Z)
			near, far = math.min(near, r), math.max(far, r)
		end
		return lo, hi, near, far
	end
	-- how far the part stands in front of a wall face at apothem `face`: the face less the least distance any corner
	-- has from the axis, measured square to the flat side in front of which that corner stands
	local function proud(p: BasePart, face: number): number
		local least = math.huge
		for _, c in corners(p) do
			local side = math.rad(math.round(math.deg(math.atan2(c.X, -c.Z)) / step) * step)
			least = math.min(least, c.X * math.sin(side) - c.Z * math.cos(side))
		end
		return face - least
	end
	local function across(p: BasePart): number
		local given = p:GetAttribute("Across")
		if typeof(given) == "number" then
			return given
		end
		local cf = p.CFrame
		local axes = { { cf.XVector, p.Size.X }, { cf.YVector, p.Size.Y }, { cf.ZVector, p.Size.Z } }
		local upIndex, best = 1, -1
		for i, ax in axes do
			local d = math.abs((ax[1] :: Vector3):Dot(UP))
			if d > best then
				best, upIndex = d, i
			end
		end
		local m = math.huge
		for i, ax in axes do
			if i ~= upIndex then
				m = math.min(m, ax[2] :: number)
			end
		end
		return m
	end
	local function check(d: BasePart, hung: boolean)
		if d.Transparency >= 0.9 then
			return
		end
		local isBall = d:IsA("Part") and (d :: any).Shape == Enum.PartType.Ball
		local cutOK = d:GetAttribute("CutOK") == true
		local lo, hi, near, far = bounds(d)
		if hung then
			if lo < B.hangFloor - EPS then
				table.insert(out, string.format("%s hangs down to +%.2f (hangFloor +%g)", d:GetFullName(), lo, B.hangFloor))
			elseif lo < B.hangThin - EPS and not isBall and not cutOK and across(d) < D.thin - EPS then
				table.insert(out, string.format("%s is %.2f across at +%.2f, under hangThin +%g", d:GetFullName(), across(d), lo, B.hangThin))
			end
			return
		end
		if isBall or cutOK then
			return
		end
		if across(d) < D.thin - EPS then
			for k, s in D.stops do
				local a, b = math.max(lo, s[1]), math.min(hi, s[2])
				if a < b - EPS and near < D.reach[k] then
					local mounted = false
					for _, w in D.walls do
						if far >= w[1] - D.wallGap and a >= w[2] - EPS and b <= w[3] + EPS then
							mounted = true
						end
					end
					if not mounted then
						table.insert(out, string.format("%s crosses level %s's stops at +%.1f to +%.1f", d:GetFullName(), LEVELS[k], a, b))
						break
					end
				end
			end
		end
		if d:GetAttribute("EdgeOK") == true then
			return
		end
		for k, E in D.edges do
			if near < D.reach[k] then
				local from, to = E[1] + D.minStep + EPS, E[2] + D.wallStuds - EPS
				local edge: number? = nil
				if lo > from and lo < to then
					edge = lo
				elseif hi > from and hi < to then
					edge = hi
				end
				if edge then
					local w = D.walls[k]
					local face = w[1]
					if k < #D.walls and lo >= w[3] - Sh.capThickness - EPS then
						face -= Sh.capOverhang -- on the cap's face
					end
					local pr = proud(d, face)
					if pr > D.flat + EPS then
						table.insert(out, string.format("%s has an edge at +%.2f over level %s's stops, %.2f proud", d:GetFullName(), edge, LEVELS[k], pr))
						break
					end
				end
			end
		end
	end
	for _, folderName in { "Heroes", "Props", "Flow", "Lights", "Floating" } do
		local folder = root:FindFirstChild(folderName)
		if folder then
			for _, d in folder:GetDescendants() do
				if d:IsA("BasePart") then
					check(d, folderName == "Floating" or d:GetAttribute("Hung") == true)
				end
			end
		end
	end
	return out
end

-- ---------------------------------------------------------------------------------------------------------- build

-- Returns the biome's folder and its marker folder (for World._Markers), not parented. B.heroesOnly builds the shell,
-- the landing, the lead, the two heroes and the two hung flanks only (a greybox for the views before the dressing).
function B6.build(cfg: any): (Folder, Folder)
	local B = cfg.B06
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	ctx.smokeTop = cfg.ORIGIN.Y + ctx.L.ceiling - B.smokeClear -- a world height (emit compares host positions)
	Biome.landing(cfg, B, root, ctx)
	local kit = roundKit(B, ctx.colors)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	lead(cfg, B, ctx, heroes)
	crown(cfg, B, ctx, heroes, markers)
	bridge(cfg, B, ctx, heroes, markers)
	flanks(cfg, B, ctx, float)
	if not B.heroesOnly then
		wallThree(cfg, B, ctx, props)
		wallTwo(cfg, B, ctx, props)
		spireField(cfg, B, ctx, props)
		lavaRing(cfg, B, ctx, flow)
		floorOne(cfg, B, ctx, kit, props, flow)
		animalSpots(cfg, B, ctx, props, markers)
		ceiling(cfg, B, ctx, float)
	end
	for _, bulb in ctx.lights:GetChildren() do
		bulb:SetAttribute("LF_AllowFloat", true)
		bulb:SetAttribute("LF_AllowOverlap", true)
	end
	-- the budget (ruling R6): lights (the landing's included) and emitters
	local lights, emitters = 0, 0
	for _, d in root:GetDescendants() do
		if d:IsA("Light") then
			lights += 1
		elseif d:IsA("ParticleEmitter") then
			emitters += 1
		end
	end
	assert(lights <= B.limits.lights, `biome {B.name}: {lights} lights, over {B.limits.lights}`)
	assert(emitters <= B.limits.emitters, `biome {B.name}: {emitters} emitters, over {B.limits.emitters}`)
	return root, Biome.markers(cfg, B, ctx)
end

return B6
