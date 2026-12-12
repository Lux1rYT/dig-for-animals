--!strict
-- Biome 10, Void Isles (BIOME_BIBLE.md; research/phase3/b10_void_isles_spec_v002.md): the last biome, a dark violet
-- void under the cheese moon, with pale moonstone isles floating in it. Built for the Shovel Drop's views (the fall,
-- and the stop pose looking south at the animal). The shell, the landing and the markers come from BiomeBuild (one
-- floor at +0.4 from the pit edge out to ring 160, and the sky as the backdrop on ring 160 in four bands: no wall at
-- ring 128, open void with isles in it); this file dresses it:
--   the lead     the Tumbledown Steps at 180 (frame ring 88): a spiral, one form per level (spec v002 6, critique M3):
--                III a built stair of solid treads round a pale newel, the warm lantern hung under the II/III landing;
--                II pale slabs with violet undersides and hung amethyst prisms round the cool light pillar (Beams),
--                a warm lantern under the I/II landing (fix round 2);
--                I the Summit Isle, a thick stepped mass (+103 to +116.5, fix round 1), the moon lantern hung under it
--                (big and warm since fix round 2);
--   the heroes   Obelisk Row at 226, the Amethyst Heart at 154, the Root Arch between 218 and 238, the Moon
--                Lighthouse at 151.5 (fix round 2: level I's landmark);
--   the rest     three small isles, ten drifting cubes, seven rubble pieces by the pit (fix round 1), the sky's paint
--                on ring 160 (stars, far isles, the studded nebula, the far tower), the ceiling (the moon's rind right
--                of the animal, voxel star cubes and cross tiles), two root chains, star-dust falls and motes.
-- Every round is a stepped voxel round (biome 9's ruling 3) and carries Across = its smaller size (critique B1).
-- The Shovel Drop's rules (spec v002 section 3; ConfigB10's header): the cut rule everywhere; floating bodies carry
-- Afloat and follow the cut rule only (the world session's ruling 1 of 2026-12-11); thin parts only where no stop
-- reaches; paint 0.6 proud or less is CutOK. B10.cutRisks lists what breaks the rules; B10.build asserts its cut and
-- hung halves.
-- Frames as Biome08 and Biome09: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z toward the
-- pit; frames here sit at the band's bottom, so their Y is band studs. Every model pivots at its lowest point.
-- Every stud and colour comes from WorldConfig.B10 (ConfigB10.luau), WorldConfig.Shared and the bible's palette.
-- Placement fractions of a part's own size (halves) stay in code; every other stud comes from the config.
-- Nothing moves by script: dust, motes, twinkles, sparkles and glints are particles; the pillars are Beams.
-- Status: written 2026-12-11 from spec v002. Reviewed, not run (no Luau compiler on this PC; Studio not opened): the
-- first Dev.run("biome", 10) is the compile check. Fix round 1 of 2026-12-11
-- (research/phase3/b10_fix1_changes_v001.md): level III's stair turned east, clear of the stand-in; the Summit made
-- big; the nebula and the stars stepped and studded; the rubble added. Reviewed, not run. Fix round 2 of 2026-12-11
-- (research/phase3/b10_fix2_changes_v001.md): the Moon Lighthouse; the Summit narrowed with the big warm moon
-- lantern under its lip; a warm lantern under the I/II landing; the landings off-centre, clear of the stand-in; every
-- third star cyan. Reviewed, not run.

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B10 = {}

local NEON = Enum.Material.Neon
local UP = Vector3.yAxis
-- Neon keys (critique minor 5; coolNeon fix round 2)
local GLOWING = { paleNeon = true, warmNeon = true, coolNeon = true, glowNeon = true, oreNeon = true }
local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local NAME = "Void Isles"
local FLAT = CFrame.Angles(math.rad(-90), 0, 0) -- a round lying flat: its +Z points up, its Y to the frame's -Z
local DOWN = CFrame.Angles(math.rad(90), 0, 0) -- a round facing down: its +Z points down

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

-- Marks a part or a list of parts with an attribute; returns what it was given.
local function mark(x: any, name: string, value: any): any
	local list = if typeof(x) == "Instance" then { x } else x
	for _, p in list do
		p:SetAttribute(name, value)
	end
	return x
end

-- Plastic with studs on every face (brief v5 point 8).
local function studs(p: BasePart): BasePart
	p.Material = Enum.Material.Plastic
	for _, f in FACES do
		(p :: any)[f] = Enum.SurfaceType.Studs
	end
	return p
end

-- A box from x0 to x1, y0 to y1 and z0 to z1 of the frame `f`.
local function span(parent: Instance, name: string, f: CFrame, x0: number, x1: number, y0: number, y1: number, z0: number, z1: number, lk: any): Part
	assert(x1 > x0 and y1 > y0 and z1 > z0, `biome {NAME}: '{name}' has no size`)
	return Kit.box(parent, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0), f * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), lk)
end

local function snap(x: number, step: number): number
	return math.max(step, math.round(x / step) * step)
end

-- The boxes { width, height } of a stepped voxel round `w` by `h`: the outline B.round.shapes[shape] or, without one,
-- two, three or four boxes by size, each snapped to `step` studs (B.round.snap without one).
local function outline(B: any, w: number, h: number, shape: string?, step: number?): { { number } }
	local R = B.round
	local small = math.min(w, h)
	local key: string = shape or (if small < R.mid then "two" elseif small < R.big then "three" else "four")
	local shares = R.shapes[key]
	assert(shares, `biome {NAME}: no round outline '{key}'`)
	local s0: number = step or R.snap
	local list: { { number } } = {}
	for _, s in shares do
		table.insert(list, { snap(w * s[1], s0), snap(h * s[2], s0) })
	end
	return list
end

-- A stepped voxel round `w` wide and `h` tall in the X-Y plane of `f` (facing +Z), from z0 to z1: centred boxes, same
-- colour, same front plane, so their overlaps never show. Every box carries Across = min(w, h), as Biome08's octagon()
-- (critique B1: without it the cut rule judged each box by its own narrow side). `step` as outline().
local function round(parent: Instance, name: string, f: CFrame, w: number, h: number, z0: number, z1: number, lk: any, B: any, shape: string?, step: number?): { Part }
	local made: { Part } = {}
	for _, b in outline(B, w, h, shape, step) do
		local p = Kit.box(parent, name, Vector3.new(b[1], b[2], z1 - z0), f * CFrame.new(0, 0, (z0 + z1) / 2), lk)
		p:SetAttribute("Across", math.min(w, h))
		table.insert(made, p)
	end
	return made
end

-- Is a box `2 hx` by `2 hy` centred (x, y) from a round's centre wholly inside one of the round's boxes?
local function inRound(B: any, w: number, h: number, x: number, y: number, hx: number, hy: number): boolean
	for _, b in outline(B, w, h) do
		if math.abs(x) + hx <= b[1] / 2 + 0.001 and math.abs(y) + hy <= b[2] / 2 + 0.001 then
			return true
		end
	end
	return false
end

-- Does a box from (x - hx, y - hy) to (x + hx, y + hy) touch any of a round's boxes?
local function meetsRound(B: any, w: number, h: number, x: number, y: number, hx: number, hy: number): boolean
	for _, b in outline(B, w, h) do
		if math.abs(x) < b[1] / 2 + hx - 0.001 and math.abs(y) < b[2] / 2 + hy - 0.001 then
			return true
		end
	end
	return false
end

-- Does y0 to y1 cross any level's stop range?
local function crosses(B: any, y0: number, y1: number): boolean
	for _, s in B.drop.stops do
		if y0 < s[2] and y1 > s[1] then
			return true
		end
	end
	return false
end

-- Flat stepped tiers on `f`, centred (along, inn): rows { width, depth, bottom, top, colour key }, the first studded.
-- A tier whose heights cross a stop range is 6 or more across both ways (critique B1, asserted).
local function tiers(parent: Instance, B: any, C: any, f: CFrame, along: number, inn: number, rows: { any }, name: string): { Part }
	local made: { Part } = {}
	local at = f * CFrame.new(along, 0, inn) * FLAT
	for i, r in rows do
		assert(r[4] > r[3], `biome {NAME}: {name} tier {i} has no height`)
		if crosses(B, r[3], r[4]) then
			assert(math.min(r[1], r[2]) >= B.drop.thin - 0.001, `biome {NAME}: {name} tier {i} is {math.min(r[1], r[2])} across over a stop range`)
		end
		for _, p in round(parent, name, at, r[1], r[2], r[3], r[4], look(C, r[5]), B) do
			if i == 1 then
				studs(p)
			end
			table.insert(made, p)
		end
	end
	return made
end

-- A box on the lead's spiral: from r0 to r1 out from the axis at `theta` (degrees from +Z toward +X), `w` across,
-- from y0 to y1.
local function radial(parent: Instance, name: string, f: CFrame, theta: number, r0: number, r1: number, w: number, y0: number, y1: number, lk: any): Part
	local t = math.rad(theta)
	local r = (r0 + r1) / 2
	return Kit.box(parent, name, Vector3.new(w, y1 - y0, r1 - r0), f * CFrame.new(r * math.sin(t), (y0 + y1) / 2, r * math.cos(t)) * CFrame.Angles(0, t, 0), lk)
end

-- A prism `across` square and `len` long from the point `at` (frame `f`, Y up), turned `tilt` degrees about the
-- horizontal axis square to `dir` (degrees from +Z toward +X): standing (its top leans out toward `dir`) or hanging
-- (its bottom swings out toward `dir`). An optional tip in `tipLk`, the last `tipLen` studs. Round when tilted
-- B.drop.roundTilt or more (no face within that of level).
local function prism(parent: Instance, name: string, f: CFrame, at: Vector3, dir: number, len: number, across: number, tilt: number, lk: any, tipLk: any?, tipLen: number, hang: boolean, B: any): { Part }
	local d = math.rad(dir)
	local axis = Vector3.new(math.cos(d), 0, -math.sin(d))
	local sign = if hang then -1 else 1
	local base = f * CFrame.new(at) * CFrame.fromAxisAngle(axis, sign * math.rad(tilt))
	if tilt > 0 then
		local out = f:VectorToWorldSpace(Vector3.new(math.sin(d), 0, math.cos(d)))
		assert(sign * base.UpVector:Dot(out) > 0, `biome {NAME}: a prism leans the wrong way`)
	end
	local made: { Part } = {}
	local body = if tipLk then len - tipLen else len
	local s = if hang then -1 else 1 -- a hanging prism runs down its -Y
	table.insert(made, Kit.box(parent, name, Vector3.new(across, body, across), base * CFrame.new(0, s * body / 2, 0), lk))
	if tipLk then
		table.insert(made, Kit.box(parent, name .. "Tip", Vector3.new(across, tipLen, across), base * CFrame.new(0, s * (body + tipLen / 2), 0), tipLk))
	end
	if tilt >= B.drop.roundTilt then
		mark(made, "Round", true)
	end
	return made
end

-- A lantern on the frame `f` (Y up) from the spec Ln (ConfigB10.moonLantern, warmLantern, warmLanternII or the
-- lighthouse's lamp), from Ln.bottom up: an optional stand or finial, a plate, four corner posts round a Neon pane, a
-- plate, a cap and an optional chain up to Ln.chainTo; the frame in Ln.frameKey (lanternFrame without one). Returns the
-- pane's middle height and the lantern's top.
local function lantern(parent: Instance, f: CFrame, Ln: any, C: any): (number, number)
	local frame = look(C, Ln.frameKey or "lanternFrame")
	local along, inn = Ln.along, Ln.inn
	local function box(name: string, w: number, y0: number, y1: number, lk: any)
		span(parent, name, f, along - w / 2, along + w / 2, y0, y1, inn - w / 2, inn + w / 2, lk)
	end
	local y: number = Ln.bottom
	if Ln.stand then
		box("LanternStand", Ln.stand[1], y, y + Ln.stand[2], frame)
		y += Ln.stand[2]
	end
	if Ln.finial then
		box("LanternFinial", Ln.finial[1], y, y + Ln.finial[2], frame)
		y += Ln.finial[2]
	end
	local pw, pt = Ln.plate[1], Ln.plate[2]
	box("LanternPlate", pw, y, y + pt, frame)
	y += pt
	local paneTop = y + Ln.pane[2]
	local c, hp = pw / 2 - Ln.post / 2, Ln.post / 2
	for _, s in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
		span(parent, "LanternPost", f, along + s[1] * c - hp, along + s[1] * c + hp, y, paneTop, inn + s[2] * c - hp, inn + s[2] * c + hp, frame)
	end
	box("LanternPane", Ln.pane[1], y, paneTop, look(C, Ln.paneKey))
	local mid = (y + paneTop) / 2
	y = paneTop
	box("LanternPlate", pw, y, y + pt, frame)
	y += pt
	box("LanternCap", Ln.cap[1], y, y + Ln.cap[2], frame)
	y += Ln.cap[2]
	if Ln.chainTo then
		assert(Ln.chainTo > y, `biome {NAME}: a lantern's chain has no length`)
		box("LanternChain", Ln.chain, y, Ln.chainTo, frame)
		y = Ln.chainTo
	end
	return mid, y
end

local function atomic(B: any, m: Model)
	if B.atomic[m.Name] then
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	end
end

-- A floating body (biome 8): Afloat on the model and every part (the edge rule skips them; the cut rule does not).
local function afloat(m: Model)
	m:SetAttribute("Afloat", true)
	m:SetAttribute("LF_AllowFloat", true)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d:SetAttribute("Afloat", true)
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------- walls

-- Pieces from x0 to x1 along a side, measured from the side's middle, must stay on that flat side.
local function fitsSpan(cfg: any, ring: number, margin: number, x0: number, x1: number, what: string)
	assert(math.max(math.abs(x0), math.abs(x1)) <= Kit.halfSide(cfg, ring) - margin + 0.001, `biome {NAME}: {what} crosses a corner of the ring {ring}`)
end

-- A seeded position for a piece `half` wide either side, drawn so the piece stays in lo to hi.
local function draw(rng: Random, lo: number, hi: number, half: number): number
	assert(hi - lo >= 2 * half - 0.001, `biome {NAME}: a piece {2 * half} wide does not fit in {lo} to {hi}`)
	if hi - lo - 2 * half < 0.001 then
		return (lo + hi) / 2
	end
	return rng:NextNumber(lo + half, hi - half)
end

local function within(B: any, y: number): boolean
	for _, w in B.windows do
		if y >= w[1] - 0.001 and y <= w[2] + 0.001 then
			return true
		end
	end
	return false
end

-- ---------------------------------------------------------------------------------------------------------- effects

-- An emitter of the spec B.particles[key] on `h`. Rising particles (emitted up, or spread over 90 degrees) must end
-- B.smokeClear or more under the ceiling.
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

-- An unseen host cube for an emitter or an attachment that has no part of its own.
local function host(parent: Instance, B: any, C: any, name: string, at: Vector3): Part
	local h = Kit.box(parent, name, Vector3.new(B.host, B.host, B.host), CFrame.new(at), { color = C.cap, transparency = 1 })
	h:SetAttribute("LF_AllowFloat", true)
	h:SetAttribute("LF_AllowOverlap", true)
	return h
end

-- A landmark light from its spec { name, range, brightness, color }; its bulb is unseen and its nearest point stays
-- B.bulbClear or more from the axis.
local function lamp(cfg: any, B: any, ctx: any, at: Vector3, spec: any): Part
	local color = ctx.colors[spec.color]
	assert(typeof(color) == "Color3", `biome {NAME}: no light colour '{tostring(spec.color)}'`)
	local p = at - cfg.ORIGIN
	local near = math.sqrt(p.X * p.X + p.Z * p.Z) - cfg.Shared.lightBulb * math.sqrt(2) / 2
	assert(near >= B.bulbClear - 0.001, `biome {NAME}: {spec.name}'s bulb comes {string.format("%.2f", near)} from the axis (needs {B.bulbClear})`)
	local bulb = Biome.light(ctx.lights, CFrame.new(at), spec, color, ctx.colors.glowNeon)
	bulb.Name = spec.name
	bulb.Transparency = 1
	return bulb
end

-- A light pillar (ruling 2): two unseen hosts with an attachment each, and B.beams' sleeve and core between them.
-- FaceCamera, so it reads the same from every stop; the pools at the feet carry it in the pass (critique minor 11).
local function pillar(parent: Instance, B: any, C: any, name: string, top: Vector3, bottom: Vector3)
	local a0 = Instance.new("Attachment")
	a0.Name = "Top"
	a0.Parent = host(parent, B, C, name .. "TopHost", top)
	local a1 = Instance.new("Attachment")
	a1.Name = "Bottom"
	a1.Parent = host(parent, B, C, name .. "BottomHost", bottom)
	for _, key in { "sleeve", "core" } do
		local S = B.beams[key]
		local col = C[S.color]
		assert(typeof(col) == "Color3", `biome {NAME}: no beam colour '{tostring(S.color)}'`)
		local b = Instance.new("Beam")
		b.Name = name .. (if key == "sleeve" then "Sleeve" else "Core")
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.Width0 = S.width
		b.Width1 = S.width
		b.Color = ColorSequence.new(col)
		b.Transparency = NumberSequence.new(S.transparency[1], S.transparency[2])
		b.LightEmission = S.emission
		b.LightInfluence = 0
		b.FaceCamera = true
		b.Segments = 1
		b.Texture = ""
		b.Parent = a0.Parent
	end
end

-- A glowing pool (glowNeon round, paint) on a top at (along, inn) of `f`.
local function pool(parent: Instance, B: any, C: any, f: CFrame, along: number, inn: number, top: number)
	local P = B.pools
	mark(round(parent, "Pool", f * CFrame.new(along, 0, inn) * FLAT, P.across, P.across, top, top + P.thick, look(C, "glowNeon"), B), "CutOK", true)
end

-- An animal spot (a marker pad) whose bottom is on `cf`.
local function spot(B: any, C: any, markers: Instance, name: string, cf: CFrame, where: string)
	local S = B.spot
	local s = Kit.box(markers, name, S.size, cf * CFrame.new(0, S.size.Y / 2, 0), look(C, S.color))
	s:SetAttribute("Biome", B.index)
	s:SetAttribute("Where", where)
	s:SetAttribute("LF_AllowFloat", true)
	s:SetAttribute("LF_AllowOverlap", true)
	Art.tag(s, "AnimalSpot")
end

-- Grass patches { along, in, width, depth } on a top at `top` of `f` (critique B1: flat, CutOK and Foliage), each
-- inside the top tier `t` { width, depth } centred (ca, ci) (asserted).
local function tufts(parent: Instance, B: any, C: any, f: CFrame, list: { any }, ca: number, ci: number, t: any, top: number, what: string)
	local Tf = B.tuft
	for n, g in list do
		assert(inRound(B, t[1], t[2], g[1] - ca, g[2] - ci, g[3] / 2, g[4] / 2), `biome {NAME}: {what}'s tuft {n} leaves its top`)
		local p = studs(span(parent, "Tuft", f, g[1] - g[3] / 2, g[1] + g[3] / 2, top, top + Tf.height, g[2] - g[4] / 2, g[2] + g[4] / 2, look(C, Tf.key)))
		flag(p, "CutOK")
		flag(p, "Foliage")
	end
end

-- A spot on a top tier `t` centred (ca, ci): the pad inside the tier (asserted).
local function spotOn(B: any, C: any, markers: Instance, f: CFrame, name: string, along: number, inn: number, ca: number, ci: number, t: any, top: number, where: string)
	local h = B.spot.size.X / 2
	assert(inRound(B, t[1], t[2], along - ca, inn - ci, h, h), `biome {NAME}: the spot {name} leaves its top`)
	spot(B, C, markers, `AnimalSpot_{name}`, f * CFrame.new(along, top, inn), where)
end

-- ---------------------------------------------------------------------------------------------------------- the lead

-- The Tumbledown Steps: the spiral round the frame's origin, one section per level (spec v002 6; critique M3).
local function steps(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local T, C, L, E, D = B.lead, ctx.colors, ctx.L, B.effects, B.drop
	local f = Kit.frame(cfg, T.angle, T.ring, L.bottom)
	local m = Art.model("TumbledownSteps", "tumbledown_steps", B.name)
	local ceil = L.ceiling - L.bottom
	local function at(a: number, u: number, i: number): Vector3
		return (f * CFrame.new(a, u, i)).Position
	end
	-- every part built since the last call gets Element "lead" and this Section
	local function close(section: string)
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d:GetAttribute("Section") == nil then
				d:SetAttribute("Element", "lead")
				d:SetAttribute("Section", section)
			end
		end
	end
	-- every corner of a spiral box keeps B.pitClear from the axis (the dig cylinder)
	local function clearOfPit(theta: number, r0: number, r1: number, w: number, what: string)
		local t = math.rad(theta)
		for _, r in { r0, r1 } do
			for _, s in { -w / 2, w / 2 } do
				local a, i = r * math.sin(t) + s * math.cos(t), r * math.cos(t) - s * math.sin(t)
				assert(math.sqrt(a * a + (T.ring - i) ^ 2) >= B.pitClear - 0.001, `biome {B.name}: {what} at theta {theta} reaches into the dig cylinder`)
			end
		end
	end
	-- the spiral's boxes { theta, top, r0, r1, width, height } for the clash tests
	local boxes: { any } = {}
	local Tr, S = T.treads, T.slab
	for _, t in Tr.list do
		table.insert(boxes, { t[1], t[2], Tr.r0, Tr.r1, Tr.width, Tr.height })
	end
	for _, s in T.slabs do
		table.insert(boxes, { s[1], s[2], S.r0, S.r1, S.width, S.top + S.under })
	end
	-- does a box `2 half` square at (a, i) from y0 to y1 meet a tread or a slab?
	local function hitsSpiral(a: number, i: number, half: number, y0: number, y1: number): boolean
		for _, b in boxes do
			local t = math.rad(b[1])
			local r, w = a * math.sin(t) + i * math.cos(t), a * math.cos(t) - i * math.sin(t)
			local spread = half * (math.abs(math.sin(t)) + math.abs(math.cos(t)))
			if r > b[3] - spread and r < b[4] + spread and math.abs(w) < b[5] / 2 + spread and y0 < b[2] and y1 > b[2] - b[6] then
				return true
			end
		end
		return false
	end

	-- Level III: the built stair
	local Ft = T.foot
	local ftop = Ft.tiers[1]
	tiers(m, B, C, f, Ft.along, Ft.inn, Ft.tiers, "FootIsle")
	tufts(m, B, C, f, Ft.tufts, Ft.along, Ft.inn, ftop, ftop[4], "the Foot Isle")
	spotOn(B, C, markers, f, Ft.spot[1], Ft.spot[2], Ft.spot[3], Ft.along, Ft.inn, ftop, ftop[4], "lead")
	local Nw = T.newel
	assert(math.abs(Nw.bottom - ftop[4]) < 0.001, `biome {B.name}: the newel must stand on the Foot Isle`)
	local hn, he = Nw.size / 2, Nw.ends.size / 2
	studs(span(m, "Newel", f, -hn, hn, Nw.bottom, Nw.top, -hn, hn, look(C, Nw.key)))
	studs(span(m, "NewelBase", f, -he, he, Nw.bottom, Nw.bottom + Nw.ends.height, -he, he, look(C, Nw.ends.key)))
	studs(span(m, "NewelCap", f, -he, he, Nw.top - Nw.ends.height, Nw.top, -he, he, look(C, Nw.ends.key)))
	assert(Tr.r0 < hn, `biome {B.name}: the treads must run into the newel (critique M3)`)
	local below = ftop[4]
	for n, t in Tr.list do
		assert(math.abs(t[2] - Tr.height - below) < 0.001, `biome {B.name}: tread {n} must stand on the one before (no gap)`)
		clearOfPit(t[1], Tr.r0, Tr.r1, Tr.width, "a tread")
		studs(radial(m, "Tread", f, t[1], Tr.r0, Tr.r1, Tr.width, t[2] - Tr.height, t[2], look(C, Tr.key)))
		below = t[2]
	end
	-- A warm lantern hung from a landing's front edge in the no-stop window over level `level`'s stops (M3; fix round 2:
	-- one under each landing). Its chain ends inside the landing's stone tier and passes beside the lower tiers, the
	-- cap ends under the landing, and it meets no tread or slab. Returns the pane's middle height.
	local function hangWarm(W: any, Ld: any, level: number, what: string): number
		local stone = Ld.tiers[1]
		local la, li = W.along - (Ld.along or 0), W.inn - (Ld.inn or 0)
		assert(inRound(B, stone[1], stone[2], la, li, W.chain / 2, W.chain / 2), `biome {B.name}: {what}'s chain must meet {Ld.name}`)
		assert(W.chainTo > Ld.top + stone[3] and W.chainTo < Ld.top, `biome {B.name}: {what}'s chain must end inside {Ld.name}'s stone tier`)
		for k = 2, #Ld.tiers do
			local r = Ld.tiers[k]
			assert(not meetsRound(B, r[1], r[2], la, li, W.chain / 2, W.chain / 2), `biome {B.name}: {what}'s chain meets {Ld.name}'s tier {k}`)
		end
		local capTop = W.bottom + W.finial[2] + 2 * W.plate[2] + W.pane[2] + W.cap[2]
		assert(capTop < Ld.top + Ld.tiers[#Ld.tiers][3], `biome {B.name}: {what} must hang under {Ld.name}`)
		local mid, top = lantern(m, f, W, C)
		assert(W.bottom > D.stops[level][2] and top < D.stops[level + 1][1], `biome {B.name}: {what} must hang in the no-stop window`)
		assert(not hitsSpiral(W.along, W.inn, W.plate[1] / 2, W.bottom, top), `biome {B.name}: {what} meets a tread or a slab`)
		return mid
	end
	-- the warm lantern (level III's light, M3), hung from the II/III landing's front edge in the no-stop window
	local W, W2 = B.warmLantern, B.warmLanternII
	local landIII, landII = T.landings[1], T.landings[2]
	local warmMid = hangWarm(W, landIII, 1, "the warm lantern")
	-- A landing centred (Ld.along, Ld.inn) (fix round 2: off the axis, clear of the stand-in); the spiral's axis (pillar
	-- B's hosts, the pool, the newel) stays inside every tier (asserted).
	local function landing(Ld: any)
		local ca, ci = Ld.along or 0, Ld.inn or 0
		local rows: { any } = {}
		for _, r in Ld.tiers do
			table.insert(rows, { r[1], r[2], Ld.top + r[3], Ld.top + r[4], r[5] })
		end
		assert(within(B, Ld.top), `biome {B.name}: {Ld.name}'s top must sit on a level line`)
		assert(ci + math.max(rows[1][1], rows[1][2]) / 2 <= T.ring - B.pitClear, `biome {B.name}: {Ld.name} reaches into the dig cylinder`)
		for k, r in rows do
			assert(inRound(B, r[1], r[2], -ca, -ci, 0, 0), `biome {B.name}: {Ld.name}'s tier {k} leaves the spiral's axis`)
		end
		tiers(m, B, C, f, ca, ci, rows, Ld.name)
		tufts(m, B, C, f, Ld.tufts, ca, ci, rows[1], Ld.top, Ld.name)
		local s = Ld.spot
		assert(not hitsSpiral(s[2], s[3], B.spot.size.X / 2, Ld.top, Ld.top + 5), `biome {B.name}: {Ld.name}'s spot has a slab over it (critique minor 9)`)
		spotOn(B, C, markers, f, s[1], s[2], s[3], ca, ci, rows[1], Ld.top, "lead")
		if Ld.pool then
			local hp = B.pools.across / 2
			assert(inRound(B, rows[1][1], rows[1][2], -ca, -ci, hp, hp), `biome {B.name}: {Ld.name}'s pool leaves its top`)
			pool(m, B, C, f, 0, 0, Ld.top)
		end
	end
	landing(landIII)
	local low = landIII.tiers[#landIII.tiers]
	assert(inRound(B, low[1], low[2], -(landIII.along or 0), -(landIII.inn or 0), he, he), `biome {B.name}: the newel's cap must stay under {landIII.name}`)
	close("III")

	-- Level II: the floating flight round the cool light pillar
	local LS = T.slabLooks
	local bottoms: { [number]: number } = {}
	local function slab(s: any)
		local lk = LS[s[3]]
		assert(lk, `biome {B.name}: no slab look for level {tostring(s[3])}`)
		clearOfPit(s[1], S.r0, S.r1, S.width, "a slab")
		local y = s[2] - S.top
		studs(radial(m, "Slab", f, s[1], S.r0, S.r1, S.width, y, s[2], look(C, lk[1])))
		radial(m, "SlabUnder", f, s[1], S.r0 + S.inset, S.r1 - S.inset, S.width - 2 * S.inset, y - S.under, y, look(C, lk[2]))
		bottoms[s[1]] = y - S.under
	end
	for _, s in T.slabs do
		if s[3] == "II" then
			slab(s)
		end
	end
	local Pr = T.prisms
	assert(Pr.embed >= Pr.across / 2 * math.sin(math.rad(Pr.tilt)), `biome {B.name}: a prism's top must stay inside its slab`)
	for _, p in Pr.list do
		local b = bottoms[p[1]]
		assert(b, `biome {B.name}: no level II slab at theta {p[1]} for a prism`)
		local t = math.rad(p[1])
		assert(Pr.side + Pr.across / 2 <= S.width / 2 - S.inset + 0.001, `biome {B.name}: a level II prism leaves its slab's underside`)
		local top = Vector3.new(Pr.r * math.sin(t) + Pr.side * math.cos(t), b + Pr.embed, Pr.r * math.cos(t) - Pr.side * math.sin(t))
		local made = prism(m, "Prism", f, top, p[1], p[2], Pr.across, Pr.tilt, look(C, p[3]), nil, 0, true, B)
		assert(#made == 1, `biome {B.name}: a level II prism is one box`)
	end
	local Pl = T.pillar
	pillar(m, B, C, "PillarB", at(0, Pl.top + Pl.inside, 0), at(0, Pl.bottom - Pl.inside, 0))
	emit(host(m, B, C, "MotesHostB", at(0, Pl.top - E.motes, 0)), B, ctx, "motes", "sparkle", "Bottom")
	landing(landII)
	-- fix round 2 (fixes 2 and 3): level II's warm accent, the same lantern under the I/II landing
	local warm2Mid = hangWarm(W2, landII, 2, "the level II warm lantern")
	close("II")

	-- Level I: the Summit Isle (critique M1: its underside at `lowest` or higher; fix round 1: +103 to +116.5)
	for _, s in T.slabs do
		if s[3] == "I" then
			slab(s)
		end
	end
	local Sm = T.summit
	local rim = Sm.tiers[1]
	assert(rim[4] <= ceil - B.clear + 0.001, `biome {B.name}: the Summit's rim ends over +{ceil - B.clear}`)
	for i, r in Sm.tiers do
		assert(r[3] >= Sm.lowest - 0.001 and r[4] <= rim[4] + 0.001, `biome {B.name}: the Summit's tier {i} leaves +{Sm.lowest} to the rim's top (critique M1)`)
		assert(Sm.inn + r[2] / 2 <= T.ring - B.pitClear, `biome {B.name}: the Summit's tier {i} reaches into the dig cylinder`)
	end
	-- no slab corner inside a tier at the tier's heights (slab 450 arrives a stud west of the rim)
	for _, b in boxes do
		local t = math.rad(b[1])
		local hw = b[5] / 2
		for _, r in Sm.tiers do
			if b[2] > r[3] and b[2] - b[6] < r[4] then
				for _, rr in { b[3], b[4] } do
					for _, s in { -hw, hw } do
						local a, i = rr * math.sin(t) + s * math.cos(t), rr * math.cos(t) - s * math.sin(t)
						assert(not inRound(B, r[1], r[2], a - Sm.along, i - Sm.inn, 0, 0), `biome {B.name}: the slab at theta {b[1]} runs into the Summit`)
					end
				end
			end
		end
	end
	tiers(m, B, C, f, Sm.along, Sm.inn, Sm.tiers, "Summit")
	-- the hangers: each from the lowest tier over its centre, clear of the tiers under that one and of the slabs
	for n, h in Sm.hangers do
		local kind, a, i, w, bottom, key = h[1], h[2], h[3], h[4], h[5], h[6]
		local from: any = nil
		for k = #Sm.tiers, 1, -1 do
			local r = Sm.tiers[k]
			if inRound(B, r[1], r[2], a - Sm.along, i - Sm.inn, 0, 0) then
				from = r
				break
			end
		end
		assert(from, `biome {B.name}: Summit hanger {n} hangs from no tier`)
		for _, r in Sm.tiers do
			if r[3] < from[3] then
				assert(not meetsRound(B, r[1], r[2], a - Sm.along, i - Sm.inn, w / 2, w / 2), `biome {B.name}: Summit hanger {n} meets a lower tier`)
			end
		end
		local top = from[3] + Sm.embed
		assert(bottom > D.stops[3][2] and bottom < top, `biome {B.name}: Summit hanger {n} must end over +{D.stops[3][2]}`)
		assert(not hitsSpiral(a, i, w / 2, bottom, top), `biome {B.name}: Summit hanger {n} meets a slab`)
		local hw = w / 2
		if kind == "root" then
			assert(bottom >= Sm.lowest - 0.001, `biome {B.name}: Summit root block {n} hangs under +{Sm.lowest}`)
			studs(span(m, "HangingRoot", f, a - hw, a + hw, bottom, top, i - hw, i + hw, look(C, key)))
		else
			local split = bottom + Sm.drip
			assert(split < top and w > 1, `biome {B.name}: Summit drip {n} is too short or too thin`)
			span(m, "Drip", f, a - hw, a + hw, split, top, i - hw, i + hw, look(C, key))
			local tw = hw - 0.5
			span(m, "Drip", f, a - tw, a + tw, bottom, split, i - tw, i + tw, look(C, key))
		end
	end
	-- the moon lantern (fix round 1): hung under the Summit's belly from its tier Ml.from, the chain ending inside that
	-- tier, the lantern clear of the tiers under it and of the slabs, wholly over level I's stops
	local Ml = B.moonLantern
	local hostTier = Sm.tiers[Ml.from]
	assert(hostTier, `biome {B.name}: the moon lantern hangs from no Summit tier`)
	local ma, mi = Ml.along - Sm.along, Ml.inn - Sm.inn
	assert(inRound(B, hostTier[1], hostTier[2], ma, mi, Ml.chain / 2, Ml.chain / 2), `biome {B.name}: the moon lantern's chain must meet the Summit's tier {Ml.from}`)
	assert(Ml.chainTo > hostTier[3] and Ml.chainTo < hostTier[4], `biome {B.name}: the moon lantern's chain must end inside the Summit's tier {Ml.from}`)
	for k = Ml.from + 1, #Sm.tiers do
		local r = Sm.tiers[k]
		assert(not meetsRound(B, r[1], r[2], ma, mi, Ml.plate[1] / 2, Ml.plate[1] / 2), `biome {B.name}: the moon lantern meets the Summit's tier {k}`)
	end
	local moonCap = Ml.bottom + Ml.finial[2] + 2 * Ml.plate[2] + Ml.pane[2] + Ml.cap[2]
	assert(moonCap < hostTier[3], `biome {B.name}: the moon lantern must hang under the Summit's tier {Ml.from}`)
	local moonMid, moonTop = lantern(m, f, Ml, C)
	assert(Ml.bottom > D.stops[3][2] and moonTop <= ceil - B.clear + 0.001, `biome {B.name}: the moon lantern must hang over +{D.stops[3][2]}`)
	assert(not hitsSpiral(Ml.along, Ml.inn, Ml.plate[1] / 2, Ml.bottom, moonTop), `biome {B.name}: the moon lantern meets a slab`)
	close("I")

	-- lights and glints
	for _, l in T.lights do
		local p: Vector3
		if l.at == "moon" then
			p = at(Ml.along, moonMid, Ml.inn)
		elseif l.at == "warm" then
			p = at(W.along, warmMid, W.inn)
		elseif l.at == "warmII" then
			p = at(W2.along, warm2Mid, W2.inn)
		else
			p = at(l.at[1], l.at[2], l.at[3])
		end
		lamp(cfg, B, ctx, p, l)
	end
	-- fix round 2: the moon lantern's glint is warm (its pane is warmNeon now)
	emit(host(m, B, C, "MoonGlintHost", at(Ml.along, moonMid, Ml.inn + Ml.pane[1] / 2 + E.glint.out)), B, ctx, "glintWarm", "sparkle", "Front")
	emit(host(m, B, C, "WarmGlintHost", at(W.along, warmMid, W.inn + W.pane[1] / 2 + E.glint.out)), B, ctx, "glintWarm", "sparkle", "Front")
	emit(host(m, B, C, "WarmGlintHostII", at(W2.along, warm2Mid, W2.inn + W2.pane[1] / 2 + E.glint.out)), B, ctx, "glintWarm", "sparkle", "Front")
	close("I")
	afloat(m)
	Art.pivotBottom(m, f)
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- the heroes

-- Obelisk Row: an island with its top on the I/II line, three obelisks with corner strips, caps, specks and a crystal
-- block over each tip; pillar 2 from the island's tip to a floor host and pool inside the model (critique minor 11).
local function obeliskRow(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local O, C, L, E = B.obelisks, ctx.colors, ctx.L, B.effects
	local f = Kit.frame(cfg, O.angle, O.ring, L.bottom)
	local m = Art.model("ObeliskRow", "obelisk_row", B.name)
	local ceil = L.ceiling - L.bottom
	local function at(a: number, u: number, i: number): Vector3
		return (f * CFrame.new(a, u, i)).Position
	end
	local isle = O.island[1]
	local top = isle[4]
	assert(within(B, top), `biome {B.name}: the obelisk island's top must sit on the I/II line`)
	tiers(m, B, C, f, 0, 0, O.island, "Island")
	tufts(m, B, C, f, O.tufts, 0, 0, isle, top, "the obelisk island")
	spotOn(B, C, markers, f, O.spot[1], O.spot[2], O.spot[3], 0, 0, isle, top, "obelisks")
	local Bs, Cl, Sf, Cp, St, Bk = O.base, O.collar, O.shaft, O.cap, O.strip, O.block
	local i = O.inn
	local hb, h = Bs.size / 2, Sf.size / 2
	assert(St.proud <= B.drop.flat and Cl.proud <= B.drop.flat, `biome {B.name}: the obelisks' strips and collars are paint (0.6 proud or less)`)
	for n, o in O.list do
		local a, tip = o[1], o[2]
		assert(inRound(B, isle[1], isle[2], a, i, hb, hb), `biome {B.name}: obelisk {n}'s base leaves the island`)
		assert(within(B, tip) and tip + Bk.gap + Bk.size <= ceil - B.clear + 0.001, `biome {B.name}: obelisk {n}'s tip or block leaves rule 1's top window`)
		local b1 = top + Bs.height
		local capFrom = tip - Cp.height
		studs(span(m, "Base", f, a - hb, a + hb, top, b1, i - hb, i + hb, look(C, Bs.key)))
		local c = hb + Cl.proud
		flag(span(m, "Collar", f, a - c, a + c, b1 - Cl.from, b1 - Cl.to, i - c, i + c, look(C, Cl.key)), "CutOK")
		studs(span(m, "Shaft", f, a - h, a + h, b1, capFrom, i - h, i + h, look(C, Sf.key)))
		span(m, "Cap", f, a - h, a + h, capFrom, tip, i - h, i + h, look(C, Cp.key)) -- the tip's top studs (minor 4)
		-- corner strips (M4: 1.5 wide on each face, `proud` out), from the base's top to the cap
		local inner, outer = h - St.width, h + St.proud
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local x0, x1 = if sx > 0 then a + inner else a - outer, if sx > 0 then a + outer else a - inner
				local z0, z1 = if sz > 0 then i + inner else i - outer, if sz > 0 then i + outer else i - inner
				flag(span(m, "CornerStrip", f, x0, x1, b1, capFrom, z0, z1, look(C, St.key)), "CutOK")
			end
		end
		-- the specks on the pit face, between the strips; the last hosts the glint
		local list = O.specks[n]
		for k, s in list do
			local up, dx, z = s[1], s[2], s[3]
			assert(math.abs(dx) + z / 2 <= inner + 0.001 and up - z / 2 >= b1 and up + z / 2 <= capFrom, `biome {B.name}: obelisk {n}'s speck {k} leaves its face`)
			flag(span(m, "Speck", f, a + dx - z / 2, a + dx + z / 2, up - z / 2, up + z / 2, i + h, i + h + O.speckProud, look(C, "oreNeon")), "CutOK")
			if k == #list then
				emit(host(m, B, C, `SpeckHost{n}`, at(a + dx, up, i + h + E.glint.out)), B, ctx, "specks", "sparkle", "Front")
			end
		end
		studs(Kit.box(m, "Block", Vector3.new(Bk.size, Bk.size, Bk.size), f * CFrame.new(a, tip + Bk.gap + Bk.size / 2, i) * CFrame.Angles(0, math.rad(Bk.yaw), 0), look(C, Bk.key)))
	end
	local l = O.light
	lamp(cfg, B, ctx, at(l.at[1], l.at[2], l.at[3]), l)
	local P = O.pillar
	assert(math.abs(P.bottom - B.terraces[1].floor) < 0.001 and math.abs(P.top - O.island[#O.island][3]) < 0.001, `biome {B.name}: pillar 2 runs from the island's tip to the floor`)
	pillar(m, B, C, "Pillar2", at(0, P.top + P.inside, 0), at(0, P.bottom - P.inside, 0))
	pool(m, B, C, f, 0, 0, P.bottom)
	emit(host(m, B, C, "MotesHost2", at(0, P.top - E.motes, 0)), B, ctx, "motes", "sparkle", "Bottom")
	afloat(m)
	Art.pivotBottom(m, f)
	atomic(B, m)
	m.Parent = parent
end

-- The Amethyst Heart: seven prisms leaning out from the cluster's axis (crystalDeep only on the back, M4), the core,
-- six shards in the no-stop window, HeartLight at the core; pillar 3 from the centre prism's foot to a floor host and
-- pool inside the model.
local function heart(cfg: any, B: any, ctx: any, parent: Instance)
	local H, C, L, E = B.heart, ctx.colors, ctx.L, B.effects
	local f = Kit.frame(cfg, H.angle, H.ring, L.bottom)
	local m = Art.model("AmethystHeart", "amethyst_heart", B.name)
	local function at(a: number, u: number, i: number): Vector3
		return (f * CFrame.new(a, u, i)).Position
	end
	for n, p in H.prisms do
		local d = math.rad(p[1])
		local back = math.cos(d) < -0.001 -- turned away from the camera (and the pit)
		assert((p[7] == "crystalDeep") == back, `biome {B.name}: Heart prism {n}: crystalDeep goes on the back only (critique M4)`)
		local tipLk = if p[8] then look(C, p[8]) else nil
		prism(m, "Prism", f, Vector3.new(p[2] * math.sin(d), p[3], p[2] * math.cos(d)), p[1], p[4], p[5], p[6], look(C, p[7]), tipLk, H.tip, false, B)
	end
	local Cr = H.core
	Kit.box(m, "Core", Vector3.new(Cr.size, Cr.size, Cr.size), f * CFrame.new(0, Cr.up, 0) * CFrame.Angles(math.rad(Cr.turn[1]), 0, math.rad(Cr.turn[2])), look(C, "glowNeon"))
	local Sh = H.shards
	for _, s in Sh.list do
		local d = math.rad(s[1])
		local axis = Vector3.new(math.cos(d), 0, -math.sin(d))
		Kit.box(m, "Shard", Sh.size, f * CFrame.new(Sh.radius * math.sin(d), s[2], Sh.radius * math.cos(d)) * CFrame.fromAxisAngle(axis, math.rad(Sh.tilt)), look(C, "crystalLit"))
	end
	local l = H.light
	lamp(cfg, B, ctx, at(l.at[1], l.at[2], l.at[3]), l)
	local P = H.pillar
	assert(math.abs(P.bottom - B.terraces[1].floor) < 0.001, `biome {B.name}: pillar 3 ends on the floor`)
	pillar(m, B, C, "Pillar3", at(0, P.top + P.inside, 0), at(0, P.bottom - P.inside, 0))
	pool(m, B, C, f, 0, 0, P.bottom)
	emit(host(m, B, C, "MotesHost3", at(0, P.top - E.motes, 0)), B, ctx, "motes", "sparkle", "Bottom")
	for n, up in H.sparkles do
		emit(host(m, B, C, `SparkleHost{n}`, at(0, up, 0)), B, ctx, "sparkles", "sparkle", "Front")
	end
	afloat(m)
	Art.pivotBottom(m, f)
	atomic(B, m)
	m.Parent = parent
end

-- The Root Arch: two isles with tops on the II/III line and a sagging arch of root blocks between them, each a root
-- body under a lighter rootRim band (M4, ruling 5).
local function rootArch(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local R, C, L = B.rootArch, ctx.colors, ctx.L
	local m = Art.model("RootArch", "root_arch", B.name)
	local frames: { CFrame } = {}
	local t1 = R.tiers[1]
	assert(within(B, t1[4]), `biome {B.name}: the Root Arch's isles must have their tops on the II/III line`)
	for n, isle in R.isles do
		local f = Kit.frame(cfg, isle.angle, isle.ring, L.bottom)
		frames[n] = f
		tiers(m, B, C, f, 0, 0, R.tiers, isle.name)
		tufts(m, B, C, f, R.tufts, 0, 0, t1, t1[4], isle.name)
		spotOn(B, C, markers, f, isle.name, R.spot[1], R.spot[2], 0, 0, t1, t1[4], "arch")
	end
	local Rt = R.roots
	assert(#Rt.yaw == Rt.count, `biome {B.name}: the Root Arch needs one yaw per block`)
	local a, b = frames[1].Position, frames[2].Position
	local u = Vector3.new(b.X - a.X, 0, b.Z - a.Z).Unit
	local p0, p1 = a + u * Rt.inset, b - u * Rt.inset
	assert((p1 - p0).Magnitude / (Rt.count - 1) <= Rt.size.X + 0.001, `biome {B.name}: the Root Arch's blocks must touch`)
	local sy, rim = Rt.size.Y, Rt.rim
	local lowest = math.huge
	for k = 0, Rt.count - 1 do
		local t = k / (Rt.count - 1)
		local yc = Rt.low + (Rt.ends - Rt.low) * (2 * t - 1) ^ 2
		lowest = math.min(lowest, yc)
		local p = p0:Lerp(p1, t)
		local c = Vector3.new(p.X, a.Y + yc, p.Z)
		local cf = CFrame.lookAt(c, c + u) * CFrame.Angles(0, math.rad(Rt.yaw[k + 1]), 0)
		studs(Kit.box(m, "Root", Vector3.new(Rt.size.X, sy - rim, Rt.size.Z), cf * CFrame.new(0, -rim / 2, 0), look(C, "root")))
		Kit.box(m, "RootRim", Vector3.new(Rt.size.X, rim, Rt.size.Z), cf * CFrame.new(0, (sy - rim) / 2, 0), look(C, "rootRim"))
	end
	local l = R.light
	local mid = p0:Lerp(p1, 0.5)
	lamp(cfg, B, ctx, Vector3.new(mid.X, a.Y + lowest - sy / 2 - l.under, mid.Z), l)
	afloat(m)
	Art.pivotBottom(m, frames[1])
	m.Parent = parent
end

-- The Moon Lighthouse (fix round 2, fix 1: level I's landmark, a shape a kid names): a floating isle, a tower of
-- stacked stepped rounds (moonstone and beacon-red bands, studded), a gallery, the lamp room (the lantern helper: a
-- warm Neon pane in a pale frame), a stepped red roof and a pale Neon tip, LighthouseLight at the pane's middle and a
-- warm glint in front of it. Asserted: the tower stands on the isle, each row on the one under it; the tip ends at
-- the ceiling's margin or under it; every part over a stop range is B.drop.thin or more across; every corner keeps
-- B.pitClear from the axis. Afloat (it floats in open air: the cut rule only, ruling 1).
local function lighthouse(cfg: any, B: any, ctx: any, parent: Instance)
	local Lh, C, L, E = B.lighthouse, ctx.colors, ctx.L, B.effects
	local f = Kit.frame(cfg, Lh.angle, Lh.ring, L.bottom)
	local m = Art.model("MoonLighthouse", "moon_lighthouse", B.name)
	local ceil = L.ceiling - L.bottom
	local function at(a: number, u: number, i: number): Vector3
		return (f * CFrame.new(a, u, i)).Position
	end
	-- the isle, and the tower's foot wholly on its top tier
	local Is = Lh.isle
	local top = Is.tiers[1]
	tiers(m, B, C, f, Is.along, Is.inn, Is.tiers, "LighthouseIsle")
	local foot = Lh.tower[1]
	for _, b in outline(B, foot[1], foot[1], Lh.shape) do
		assert(inRound(B, top[1], top[2], -Is.along, -Is.inn, b[1] / 2, b[2] / 2), `biome {B.name}: the lighthouse's foot leaves its isle`)
	end
	-- stacked rounds on the axis { width, bottom, top, colour }, each on the one under it, studded
	local y: number = top[4]
	local function stack(name: string, w: number, y0: number, y1: number, key: string, shape: string?, plain: boolean?)
		assert(math.abs(y0 - y) < 0.001 and y1 > y0, `biome {B.name}: the lighthouse's {name} must stand on the part under it`)
		assert(not crosses(B, y0, y1) or w >= B.drop.thin - 0.001, `biome {B.name}: the lighthouse's {name} is {w} across over a stop range`)
		for _, p in round(m, name, f * FLAT, w, w, y0, y1, look(C, key), B, shape) do
			if not plain then
				studs(p)
			end
		end
		y = y1
	end
	for _, r in Lh.tower do
		stack("Tower", r[1], r[2], r[3], r[4], Lh.shape)
	end
	local G = Lh.gallery
	stack("Gallery", G[1], G[2], G[3], G[4], Lh.shape)
	-- the lamp room
	local Lp = Lh.lamp
	assert(math.abs(Lp.bottom - y) < 0.001 and Lp.along == 0 and Lp.inn == 0, `biome {B.name}: the lighthouse's lamp must stand on the gallery, on the axis`)
	local lampMid, lampTop = lantern(m, f, Lp, C)
	y = lampTop
	-- the roof (stepped rounds, the outline by size under 4 across) and the tip (Neon: no studs)
	for _, r in Lh.roof do
		stack("Roof", r[1], y, y + r[2], r[3], if r[1] >= 4 then Lh.shape else nil)
	end
	local Tp = Lh.tip
	stack("Tip", Tp[1], y, y + Tp[2], Tp[3], nil, true)
	assert(y <= ceil - B.clear + 0.001, `biome {B.name}: the lighthouse ends over +{ceil - B.clear}`)
	-- every corner B.pitClear or more from the axis (the dig cylinder)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local hs = d.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local c = d.CFrame:PointToWorldSpace(Vector3.new(sx * hs.X, sy * hs.Y, sz * hs.Z)) - cfg.ORIGIN
						assert(math.sqrt(c.X * c.X + c.Z * c.Z) >= B.pitClear - 0.001, `biome {B.name}: the lighthouse's {d.Name} reaches into the dig cylinder`)
					end
				end
			end
		end
	end
	lamp(cfg, B, ctx, at(0, lampMid, 0), Lh.light)
	emit(host(m, B, C, "LighthouseGlintHost", at(0, lampMid, Lp.pane[1] / 2 + E.glint.out)), B, ctx, "glintWarm", "sparkle", "Front")
	afloat(m)
	Art.pivotBottom(m, f)
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- props

-- The small isles: tiers top down, every one 6 or more across (critique B1), a spot and tufts.
local function isles(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local C, L = ctx.colors, ctx.L
	for _, s in B.isles do
		local f = Kit.frame(cfg, s.angle, s.ring, L.bottom)
		local m = Art.model(s.name, "isle", B.name)
		local rows: { any } = {}
		local y = s.top
		for k, t in s.tiers do
			assert(math.min(t[1], t[2]) >= B.drop.thin - 0.001, `biome {B.name}: {s.name}'s tier {k} is under {B.drop.thin} across`)
			table.insert(rows, { t[1], t[2], y - t[3], y, t[4] })
			y -= t[3]
		end
		tiers(m, B, C, f, 0, 0, rows, "Tier")
		tufts(m, B, C, f, s.tufts, 0, 0, rows[1], s.top, s.name)
		spotOn(B, C, markers, f, s.name, s.spot[1], s.spot[2], 0, 0, rows[1], s.top, "isle")
		afloat(m)
		Art.pivotBottom(m, f * CFrame.new(0, y, 0))
		m.Parent = parent
	end
end

-- The drifting cubes, each wholly in a no-stop window (asserted).
local function cubes(cfg: any, B: any, ctx: any, parent: Instance)
	local C, L = ctx.colors, ctx.L
	local m = Art.model("DriftCubes", "drift_cubes", B.name)
	local origin = cfg.ORIGIN.Y + L.bottom
	for n, c in B.cubes do
		local z = c[4]
		local cf = Kit.frame(cfg, c[1], c[2], L.bottom + c[3]) * CFrame.Angles(0, math.rad(c[6]), 0) * CFrame.Angles(math.rad(c[7]), 0, math.rad(c[7] / 2))
		local p = studs(Kit.box(m, "Cube", Vector3.new(z, z, z), cf, look(C, c[5])))
		local lo, hi = math.huge, -math.huge
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local y = p.CFrame:PointToWorldSpace(Vector3.new(sx, sy, sz) * z / 2).Y - origin
					lo, hi = math.min(lo, y), math.max(hi, y)
				end
			end
		end
		assert(not crosses(B, lo, hi) and hi <= L.ceiling - L.bottom - B.clear + 0.001, `biome {B.name}: cube {n} runs from +{lo} to +{hi}, across a stop range`)
	end
	afloat(m)
	Art.pivotBottom(m, Kit.frame(cfg, B.cubes[1][1], B.cubes[1][2], L.bottom))
	m.Parent = parent
end

-- The rubble (fix round 1, fix 4): moonstone pieces just outside the dig cylinder, one model per piece, each a stepped
-- voxel round (Across = its smaller size) `depth` thick, studded, Afloat; 6 or more across every way, every corner
-- B.pitClear or more from the axis and over the floor (asserted).
local function rubble(cfg: any, B: any, ctx: any, parent: Instance)
	local C, L = ctx.colors, ctx.L
	local floor = B.terraces[1].floor
	for n, e in B.rubble do
		local angle, ring, up, w, h, d, key, yaw, tilt = e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8], e[9]
		assert(math.min(w, h, d) >= B.drop.thin - 0.001, `biome {B.name}: rubble piece {n} is under {B.drop.thin} across`)
		local f = Kit.frame(cfg, angle, ring, L.bottom + up) * CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(tilt), 0, 0)
		local m = Art.model(`Rubble_{n}`, "rubble", B.name)
		for _, p in round(m, "Rubble", f, w, h, -d / 2, d / 2, look(C, key), B) do
			studs(p)
			local hs = p.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local c = p.CFrame:PointToWorldSpace(Vector3.new(sx * hs.X, sy * hs.Y, sz * hs.Z)) - cfg.ORIGIN
						assert(math.sqrt(c.X * c.X + c.Z * c.Z) >= B.pitClear - 0.001, `biome {B.name}: rubble piece {n} reaches into the dig cylinder`)
						assert(c.Y - L.bottom > floor, `biome {B.name}: rubble piece {n} goes under the floor`)
					end
				end
			end
		end
		afloat(m)
		Art.pivotBottom(m, Kit.frame(cfg, angle, ring, L.bottom))
		m.Parent = parent
	end
end

-- The sky's paint on ring 160 (one model per side, wall-mounted): stars (no 1 x 1, critique M2), far isles, the nebula,
-- the far tower. Depths in ConfigB10.sky's header: a star under anything is hidden.
local function sky(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C, L = B.sky, ctx.colors, ctx.L
	local ring = B.backdrop.ring
	local hs = Kit.halfSide(cfg, ring) - B.wallMargin
	local ceil = L.ceiling - L.bottom
	local floorTop = B.terraces[1].floor
	local models: { [number]: Model } = {}
	local function modelFor(side: number): Model
		local m = models[side]
		if not m then
			m = Art.model(string.format("Sky_%03d", side), "sky_paint", B.name)
			m:SetAttribute("LF_AllowFloat", true) -- paint on the sky
			m:SetAttribute("LF_AllowBury", true)
			models[side] = m
		end
		return m
	end
	local function face(side: number): CFrame
		return Biome.onWall(cfg, side, ring, 0, L.bottom)
	end
	-- stars: `high` of them on level I's band, the rest below; 2 x 2, 3 x 3 and crosses; every St.cool-th one cyan (fix
	-- round 2: the cool break in the violet; the draws, so the places, are round 1's)
	local St = S.stars
	local pale, cool = look(C, "paleNeon"), look(C, "coolNeon")
	for _, side in S.sides do
		local m, fc = modelFor(side), face(side)
		local rng = Random.new(B.seed + side)
		local nHigh = math.round(St.per * St.high)
		for n = 1, St.per do
			local star = if n % St.cool == 0 then cool else pale
			local lo: number = if n <= nHigh then St.highFrom else floorTop + St.floor
			local hi: number = if n <= nHigh then ceil - St.margin else St.highFrom
			if rng:NextNumber() < St.crosses then
				local cw, ct = St.cross[1], St.cross[2]
				local x, y = draw(rng, -hs, hs, cw / 2), draw(rng, lo, hi, cw / 2)
				span(m, "Star", fc, x - cw / 2, x + cw / 2, y - ct / 2, y + ct / 2, 0, St.proud, star)
				span(m, "Star", fc, x - ct / 2, x + ct / 2, y - cw / 2, y + cw / 2, 0, St.proud, star)
			else
				local z = St.sizes[rng:NextInteger(1, #St.sizes)]
				local x, y = draw(rng, -hs, hs, z / 2), draw(rng, lo, hi, z / 2)
				span(m, "Star", fc, x - z / 2, x + z / 2, y - z / 2, y + z / 2, 0, St.proud, star)
			end
		end
	end
	-- far isles: stepped, widest on top, the top step's upper part a rim line
	local FI = S.farIsles
	for n, e in FI.list do
		local side, along, up, w = e[1], e[2], e[3], e[4]
		fitsSpan(cfg, ring, B.wallMargin, along - w / 2, along + w / 2, `far isle {n}`)
		local m, fc = modelFor(side), face(side)
		local y = up - FI.rim.height
		span(m, "FarIsleRim", fc, along - w / 2, along + w / 2, y, up, 0, FI.rim.proud, look(C, FI.rim.key))
		for k, st in FI.steps do
			local sw = snap(w * st[1], 0.5)
			local h = if k == 1 then st[2] - FI.rim.height else st[2]
			span(m, "FarIsle", fc, along - sw / 2, along + sw / 2, y - h, y, 0, FI.proud, look(C, FI.key))
			y -= h
		end
		assert(y >= floorTop and up <= ceil, `biome {B.name}: far isle {n} leaves the sky`)
	end
	-- the nebula: three stepped voxel tiers per blob, each box studded (fix round 1: the Skeptic's W3)
	local Nb = S.nebula
	for n, e in Nb.list do
		local side, along, up, w, h = e[1], e[2], e[3], e[4], e[5]
		fitsSpan(cfg, ring, B.wallMargin, along - w / 2, along + w / 2, `nebula {n}`)
		assert(up - h / 2 >= floorTop and up + h / 2 <= ceil, `biome {B.name}: nebula {n} leaves the sky`)
		local m, fc = modelFor(side), face(side) * CFrame.new(along, up, 0)
		local scales: { number } = { 1, Nb.lit, Nb.glow }
		local keys: { string } = { "nebula", "nebulaLit", "nebulaGlow" }
		for k = 1, 3 do
			for _, p in round(m, "Nebula", fc, w * scales[k], h * scales[k], 0, Nb.proud[k], look(C, keys[k]), B, nil, Nb.step) do
				studs(p)
			end
		end
	end
	-- the far tower
	local Tw = S.tower
	local m, fc = modelFor(Tw.side), face(Tw.side)
	for k, r in Tw.rows do
		fitsSpan(cfg, ring, B.wallMargin, Tw.along - r[1] / 2, Tw.along + r[1] / 2, "the far tower")
		if k > 1 then
			assert(math.abs(r[2] - Tw.rows[k - 1][3]) < 0.001, `biome {B.name}: the far tower's rows must stack`)
		end
		span(m, "Tower", fc, Tw.along - r[1] / 2, Tw.along + r[1] / 2, r[2], r[3], 0, Tw.proud, look(C, Tw.key))
	end
	assert(Tw.rows[#Tw.rows][3] <= ceil - B.clear + 0.001, `biome {B.name}: the far tower ends over +{ceil - B.clear}`)
	local body, crown = Tw.rows[1], Tw.rows[2]
	local rimLk = look(C, Tw.rim.key)
	span(m, "TowerRim", fc, Tw.along - crown[1] / 2, Tw.along + crown[1] / 2, crown[3] - Tw.rim.line, crown[3], 0, Tw.rim.proud, rimLk)
	span(m, "TowerRim", fc, Tw.along - body[1] / 2, Tw.along - body[1] / 2 + Tw.rim.strip, body[2], body[3], 0, Tw.rim.proud, rimLk)
	local ww, wh = Tw.window[1] / 2, Tw.window[2] / 2
	for k, w in Tw.windows do
		local x = Tw.along + w[1]
		assert(x - ww >= Tw.along - body[1] / 2 + Tw.rim.strip and x + ww <= Tw.along + body[1] / 2 and w[2] - wh >= body[2] and w[2] + wh <= body[3], `biome {B.name}: tower window {k} leaves the body`)
		span(m, "TowerWindow", fc, x - ww, x + ww, w[2] - wh, w[2] + wh, 0, Tw.rim.proud, look(C, w[3]))
	end
	for side, mm in models do
		Art.pivotBottom(mm, face(side))
		mm.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- the ceiling

-- A plan point (studs from the axis, as Kit.at's X and Z) at an angle and a ring.
local function plan(a: number, r: number): Vector2
	local t = math.rad(a)
	return Vector2.new(math.sin(t) * r, -math.cos(t) * r)
end

-- The moon's rind on sides from..to (Art.band with a spec function: ruling 4, critique minor 7) and its warm holes;
-- the stars: hanging cubes over rings near..far (critique M2: vertical faces toward the camera) and flat tiles further
-- out, seeded, none in the rind's span, none within keepOut of a chain's anchor, none within `apart` of another.
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local Cg, C, L = B.ceiling, ctx.colors, ctx.L
	local Rd = Cg.rind
	local m = Art.model("Rind", "rind", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- under the ceiling
	Art.band(m, cfg, "Rind", Rd.inner, Rd.outer, L.ceiling, Rd.thick, look(C, Rd.key), function(i: number): any
		local a = Kit.sideAngle(cfg, i)
		return if a >= Rd.from - 0.001 and a <= Rd.to + 0.001 then "full" else "skip"
	end)
	for n, h in Cg.holes.list do
		local a, r, d = h[1], h[2], h[3]
		assert(a >= Rd.from and a <= Rd.to and r - d / 2 >= Rd.inner and r + d / 2 <= Rd.outer, `biome {B.name}: rind hole {n} leaves the rind`)
		round(m, "RindHole", Kit.frame(cfg, a, r, L.ceiling - Rd.thick) * DOWN, d, d, 0, Cg.holes.drop, look(C, "warmNeon"), B)
	end
	Art.pivotBottom(m, Kit.frame(cfg, Rd.from, Rd.inner, L.ceiling - Rd.thick - Cg.holes.drop))
	m.Parent = parent

	local sm = Art.model("CeilingStars", "ceiling_stars", B.name)
	sm:SetAttribute("LF_AllowFloat", true) -- under the ceiling
	local anchors: { Vector2 } = {}
	for _, c in B.chains.list do
		table.insert(anchors, plan(c[1], c[2]))
	end
	local placed: { { any } } = {}
	local rng = Random.new(B.seed + 5000)
	local starLk = look(C, "paleNeon")
	-- is a star `half` round at the plan point p over the Summit's top tier, or within Cg.summitClear of it? (fix round
	-- 1: the rim is at +116.5 and a cube hangs to +116.7)
	local T, Sm = B.lead, B.lead.summit
	local origin = plan(T.angle, T.ring)
	local ta = math.rad(T.angle)
	local alongAxis, innAxis = Vector2.new(math.cos(ta), math.sin(ta)), Vector2.new(-math.sin(ta), math.cos(ta))
	local rimTier = Sm.tiers[1]
	local function overSummit(p: Vector2, half: number): boolean
		local d = p - origin
		local a, i = d:Dot(alongAxis) - Sm.along, d:Dot(innAxis) - Sm.inn
		local pad = half + Cg.summitClear
		return math.abs(a) < rimTier[1] / 2 + pad and math.abs(i) < rimTier[2] / 2 + pad
	end
	-- fix round 2: nor within the lighthouse's starClear of its axis (its roof and tip reach +118)
	local Lh = B.lighthouse
	local lighthouseAt = plan(Lh.angle, Lh.ring)
	local function nearLighthouse(p: Vector2, half: number): boolean
		return (p - lighthouseAt).Magnitude < Lh.starClear + half
	end
	local function scatter(Sp: any, avoidSummit: boolean, make: (number, number, number) -> ())
		local n, tries = 0, 0
		while n < Sp.count and tries < Sp.tries do
			tries += 1
			local z = Sp.sizes[rng:NextInteger(1, #Sp.sizes)]
			local half = z * math.sqrt(2) / 2
			local a = rng:NextNumber(Sp.from, Sp.to)
			local r = rng:NextNumber(Sp.near + half, Sp.far - half)
			local p = plan(a, r)
			local ok = not (a > Rd.from - 2 and a < Rd.to + 2 and r - half < Rd.outer + 1)
			ok = ok and not (avoidSummit and (overSummit(p, half) or nearLighthouse(p, half)))
			for _, q in anchors do
				ok = ok and (p - q).Magnitude >= Cg.keepOut + half
			end
			for _, q in placed do
				ok = ok and (p - q[1]).Magnitude >= q[2] + half + Sp.apart
			end
			if ok then
				n += 1
				table.insert(placed, { p, half })
				make(a, r, z)
			end
		end
		assert(n == Sp.count, `biome {B.name}: only {n} of {Sp.count} ceiling stars fit`)
	end
	-- a voxel star (fix round 1): three Neon bars `z` long and `t` thick crossing at the frame's origin; every Cg.cool-th
	-- cube and tile cyan (fix round 2: the cool break in the violet)
	local Cs, Tl = Cg.cubes, Cg.tiles
	local coolLk = look(C, "coolNeon")
	local cubesMade, tilesMade = 0, 0
	scatter(Cs, true, function(a: number, r: number, z: number)
		cubesMade += 1
		local lk = if cubesMade % Cg.cool == 0 then coolLk else starLk
		local cf = Kit.frame(cfg, a, r, L.bottom + Cs.top - z / 2) * CFrame.Angles(0, math.rad(rng:NextNumber(0, 90)), 0)
		local t = snap(z * Cs.bar, 0.5)
		for _, s in { Vector3.new(z, t, t), Vector3.new(t, z, t), Vector3.new(t, t, z) } do
			Kit.box(sm, "StarCube", s, cf, lk)
		end
	end)
	-- a flat cross (fix round 1): two Neon bars `z` long and `t` wide under the ceiling
	scatter(Tl, false, function(a: number, r: number, z: number)
		tilesMade += 1
		local lk = if tilesMade % Cg.cool == 0 then coolLk else starLk
		local cf = Kit.frame(cfg, a, r, L.ceiling - Tl.thick / 2)
		local t = snap(z * Tl.bar, 0.5)
		Kit.box(sm, "StarTile", Vector3.new(z, Tl.thick, t), cf, lk)
		Kit.box(sm, "StarTile", Vector3.new(t, Tl.thick, z), cf, lk)
	end)
	assert(Cs.top <= L.ceiling - L.bottom and Cs.top - Cs.sizes[#Cs.sizes] >= B.hangThin, `biome {B.name}: the star cubes must hang over +{B.hangThin}`)
	Art.pivotBottom(sm, Kit.frame(cfg, Cs.from, Cs.near, L.bottom + Cs.top - Cs.sizes[#Cs.sizes]))
	sm.Parent = parent
end

-- The root chains (hung): a strand from the ceiling, then blocks stacked with no gap down to `bottom` (critique M1 and
-- minor 6: the strand is the only thin part, over hangThin).
local function chains(cfg: any, B: any, ctx: any, parent: Instance)
	local Ch, C, L = B.chains, ctx.colors, ctx.L
	local ceil = L.ceiling - L.bottom
	local Bl, Sd = Ch.blocks, Ch.strand
	local h = (Sd.from - Ch.bottom) / #Bl.keys
	assert(Ch.bottom >= B.hangFloor and Sd.from >= B.hangThin and Bl.size >= B.drop.thin, `biome {B.name}: the root chains break the hung rule`)
	for _, c in Ch.list do
		local f = Kit.frame(cfg, c[1], c[2], L.bottom)
		local m = Art.model(string.format("Chain_%03d", c[1]), "root_chain", B.name)
		local s = Sd.across / 2
		span(m, "Strand", f, -s, s, Sd.from, ceil, -s, s, look(C, "root"))
		for i, key in Bl.keys do
			local y1 = Sd.from - (i - 1) * h
			studs(Kit.box(m, "RootBlock", Vector3.new(Bl.size, h, Bl.size), f * CFrame.new(0, y1 - h / 2, 0) * CFrame.Angles(0, math.rad(Bl.yaw[i]), 0), look(C, key)))
		end
		afloat(m)
		Art.pivotBottom(m, f * CFrame.new(0, Ch.bottom, 0))
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- flow

-- The air: two star-dust falls, sky twinkles and slow motes off the ceiling.
local function air(cfg: any, B: any, ctx: any, parent: Instance)
	local E, C, L = B.effects, ctx.colors, ctx.L
	local m = Art.model("Air", "air", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- unseen hosts
	for n, d in E.dust.list do
		for k, up in E.dust.ups do
			emit(host(m, B, C, `DustHost{n}_{k}`, Kit.at(cfg, d[1], d[2], L.bottom + up)), B, ctx, "dust", "sparkle", "Bottom")
		end
	end
	local Tw = E.twinkles
	for n, t in Tw.list do
		emit(host(m, B, C, `TwinkleHost{n}`, Kit.at(cfg, t[1], Tw.ring, L.bottom + t[2])), B, ctx, "twinkle", "sparkle", "Front")
	end
	local Hz = E.haze
	for n, h in Hz.list do
		emit(host(m, B, C, `HazeHost{n}`, Kit.at(cfg, h[1], h[2], L.bottom + Hz.up)), B, ctx, "haze", "smoke", "Bottom")
	end
	Art.pivotBottom(m, Kit.frame(cfg, E.dust.list[1][1], E.dust.list[1][2], L.bottom))
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- checks

-- Dev check, prints nothing and changes nothing (spec v002 section 3). As B8.cutRisks and B9.cutRisks, over Heroes,
-- Props, Flow, Lights and Floating:
--   the cut rule   a part that is not a ball or CutOK, under B.drop.thin across, spans a level's stop heights inside
--                  that level's dirt reach and is not wall-mounted (Afloat does not exempt it: ruling 1);
--   the edge rule  a part whose top or bottom is between a level's first stop + minStep and its last stop + wallStuds
--                  inside that level's reach, more than B.drop.flat proud of the wall the dirt meets there, unless a
--                  ball, a cylinder, CutOK, EdgeOK, Foliage, Afloat (with drop.afloat), or Round with no face within
--                  drop.roundTilt degrees of level;
--   hung pieces    every part in Floating and every part with Hung: its lowest point under B.hangFloor, or under
--                  B.hangThin while under thin across and not a ball or CutOK.
-- Parts with Transparency 0.9 or more (hosts, bulbs) are skipped. `opts.cutOnly` leaves the edge rule out (B10.build's
-- assert).
function B10.cutRisks(root: Instance, cfg: any, opts: any?): { string }
	local B = cfg.B10
	local D = B.drop
	local EPS = 0.01
	local LEVELS = { "III", "II", "I" }
	local edgesToo = not (opts ~= nil and opts.cutOnly == true)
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
	-- how far the part stands in front of a wall face at apothem `face`, square to the flat side each corner faces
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
	-- the least angle, in degrees, between any of the part's faces and level (0: a face lies level)
	local function levelTilt(p: BasePart): number
		local cf = p.CFrame
		local least = 90
		for _, v in { cf.XVector, cf.YVector, cf.ZVector } do
			least = math.min(least, math.deg(math.acos(math.clamp(math.abs(v:Dot(UP)), 0, 1))))
		end
		return least
	end
	local function check(d: BasePart, hung: boolean)
		if d.Transparency >= 0.9 then
			return
		end
		local shape = if d:IsA("Part") then (d :: any).Shape else nil
		local isBall = shape == Enum.PartType.Ball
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
		if not edgesToo or d:GetAttribute("EdgeOK") == true or shape == Enum.PartType.Cylinder then
			return
		end
		if d:GetAttribute("Round") == true and levelTilt(d) >= D.roundTilt - EPS then
			return
		end
		if d:GetAttribute("Foliage") == true then
			return
		end
		if D.afloat and d:GetAttribute("Afloat") == true then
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
					local pr = proud(d, D.walls[k][1])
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

-- Dev report, not asserted (spec v002 3.7; WorldChecks' propOverlaps is the gate): pairs of models in Heroes, Props
-- and Floating whose world boxes come closer than B.apart, with the gap (each drifting cube on its own; the sky's
-- paint, the rind and the ceiling stars left out). A gap under 0 means the boxes overlap (which a leaning or stepped
-- piece can do with air between its parts).
function B10.clearances(root: Instance, cfg: any): { string }
	local B = cfg.B10
	local SKIP = { sky_paint = true, rind = true, ceiling_stars = true }
	local items: { any } = {}
	local function add(name: string, parts: { Instance })
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, d in parts do
			if d:IsA("BasePart") and d.Transparency < 0.9 then
				local h = d.Size / 2
				for _, sx in { -1, 1 } do
					for _, sy in { -1, 1 } do
						for _, sz in { -1, 1 } do
							local c = d.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z))
							lo, hi = lo:Min(c), hi:Max(c)
						end
					end
				end
			end
		end
		if lo.X < math.huge then
			table.insert(items, { name, lo, hi })
		end
	end
	for _, folderName in { "Heroes", "Props", "Floating" } do
		local folder = root:FindFirstChild(folderName)
		if folder then
			for _, m in folder:GetChildren() do
				local kit = m:GetAttribute("Kit")
				if m:IsA("Model") and not SKIP[kit] then
					if kit == "drift_cubes" then
						for _, p in m:GetChildren() do
							if p:IsA("BasePart") then
								add(`{p:GetFullName()} at {tostring(p.Position)}`, { p })
							end
						end
					else
						add(m:GetFullName(), m:GetDescendants())
					end
				end
			end
		end
	end
	local out: { string } = {}
	for i = 1, #items do
		for j = i + 1, #items do
			local a, b = items[i], items[j]
			local gap = math.max(b[2].X - a[3].X, a[2].X - b[3].X, b[2].Y - a[3].Y, a[2].Y - b[3].Y, b[2].Z - a[3].Z, a[2].Z - b[3].Z)
			if gap < B.apart then
				table.insert(out, string.format("%s and %s: %.2f apart", a[1], b[1], gap))
			end
		end
	end
	return out
end

-- ---------------------------------------------------------------------------------------------------------- build

-- Returns the biome's folder and its marker folder (for World._Markers), not parented. B.heroesOnly builds the shell,
-- the landing, the lead and the four heroes only (a greybox for the views before the dressing; the fourth, the
-- lighthouse, since fix round 2).
function B10.build(cfg: any): (Folder, Folder)
	local B = cfg.B10
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	ctx.smokeTop = cfg.ORIGIN.Y + ctx.L.ceiling - B.smokeClear -- a world height (emit compares host positions)
	Biome.landing(cfg, B, root, ctx)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	steps(cfg, B, ctx, heroes, markers)
	obeliskRow(cfg, B, ctx, heroes, markers)
	heart(cfg, B, ctx, heroes)
	rootArch(cfg, B, ctx, heroes, markers)
	lighthouse(cfg, B, ctx, heroes)
	if not B.heroesOnly then
		isles(cfg, B, ctx, props, markers)
		cubes(cfg, B, ctx, props)
		rubble(cfg, B, ctx, props)
		sky(cfg, B, ctx, props)
		ceiling(cfg, B, ctx, float)
		chains(cfg, B, ctx, float)
		air(cfg, B, ctx, flow)
	end
	for _, bulb in ctx.lights:GetChildren() do
		bulb:SetAttribute("LF_AllowFloat", true)
		bulb:SetAttribute("LF_AllowOverlap", true)
	end
	-- the budget (ruling R5): lights (the landing's included) and emitters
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
	-- the cut rule and the hung rule (critique B1: the first Dev.run must not stop here)
	if B.assertCut then
		local found = B10.cutRisks(root, cfg, { cutOnly = true })
		assert(#found == 0, `biome {B.name}: {#found} cut or hung risks, first: {found[1]}`)
	end
	return root, Biome.markers(cfg, B, ctx)
end

return B10
