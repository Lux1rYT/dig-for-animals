--!strict
-- Biome 9, Cheddar Moon (BIOME_BIBLE.md; research/phase3/b09_cheddar_moon_spec_v002.md): inside a giant hole in a hollow
-- moon made of cheese. Built for the Shovel Drop's views (the fall, and the stop pose looking south at the animal). The
-- shell, the landing and the markers come from BiomeBuild (one floor, the hole floor, at +0.4 from the pit edge to ring
-- 128; the cheese wall is the backdrop on ring 128, levels I and II yellow, level III a step darker); this file dresses it:
--   the lead     the Great Wedge at 180 (frame ring 74): a cream triangle face, its tall end at 148, a flat top at +116,
--                one WedgePart slope at 55 degrees down to 222; the summit with a mouse house, a moonglow lantern and two
--                lookout mice (level I), the slope's row of three mouse houses (level II), the Big Hole (level III), rind
--                porches on the level lines;
--   the hero     the Hole Hotel at 234: three studded holey blocks with tops on the level lines, the top one Round;
--   the break    the moon's broken side, painted deep blue on the wall (stepped, wider going up), stars and one far
--                cheese moon; holes, mouse houses, ladders and masts on the wall where a camera looks;
--   the ceiling  the sky patch behind the summit, round holes, a sagging cheese string with a lantern and the moon
--                lamp (round 2: a big lantern hung on a V of strings right of the animal at level I);
--   the rest     the Big Stretch (flow), floor dimples, crumbs, twinkles, dust and glints.
-- Every round is a stepped voxel round (the world session's ruling 3 of 2026-12-09): centred boxes, ConfigB09.round.
-- The Shovel Drop's rules (spec v002 section 3; ConfigB09's header): the cut rule, rule 1 and rule 2 as biomes 6 to 8,
-- Round for the Hotel's top block. B9.cutRisks lists what breaks them; B9.build asserts its cut and hung halves.
-- Frames as Biome08: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z toward the pit; frames
-- here sit at the band's bottom, so their Y is band studs. Every model pivots at its lowest point (Art.pivotBottom).
-- Every stud and colour comes from WorldConfig.B09 (ConfigB09.luau), WorldConfig.Shared and the bible's palette.
-- Placement fractions of a part's own size (halves) stay in code; every other stud comes from the config.
-- Nothing moves by script: crumbs, twinkles, dust, glints and drips are particles.
-- Status: written 2026-12-11 from spec v002; built 2026-12-11 (all checks pass). Fix round 1 (2026-12-11,
-- research/phase3/b09_fix1_changes_v001.md): rounds with width, height and a named outline; holes as recesses (a lit
-- lip, a dark top and a lit back inside); the bigger summit; the wall paint from explicit lists with three lit houses;
-- the ceiling holes kept clear of the sky patch. Reviewed, not run (no Luau compiler on this PC; Studio not opened).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B9 = {}

local NEON = Enum.Material.Neon
local UP = Vector3.yAxis
local GLOWING = { windowNeon = true, starNeon = true, glowNeon = true } -- Neon keys
local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local NAME = "Cheddar Moon"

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

-- A bar from world point a to world point b, `w` on the horizontal axis square to it and `h` on the other (critique
-- v001 minor 5: for a bar lying in a wall's plane, `w` is its depth and `h` its width on the wall).
local function bar(parent: Instance, name: string, a: Vector3, b: Vector3, w: number, h: number, lk: any): Part
	return Kit.box(parent, name, Vector3.new(w, h, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), lk)
end

local function snap(x: number, step: number): number
	return math.max(step, math.round(x / step) * step)
end

-- A stepped voxel round `w` wide and `h` tall in the X-Y plane of `f` (facing +Z), from z0 to z1: centred boxes whose
-- corners step round the ellipse, in the outline B.round.shapes[shape] or, without one, two, three or four boxes by
-- size. Same colour, same front plane: their overlaps never show.
local function round(parent: Instance, name: string, f: CFrame, w: number, h: number, z0: number, z1: number, lk: any, B: any, shape: string?): { Part }
	local R = B.round
	local small = math.min(w, h)
	local key: string = shape or (if small < R.mid then "two" elseif small < R.big then "three" else "four")
	local shares = R.shapes[key]
	assert(shares, `biome {NAME}: no round outline '{key}'`)
	local made: { Part } = {}
	for _, s in shares do
		local bw, bh = snap(w * s[1], R.snap), snap(h * s[2], R.snap)
		table.insert(made, Kit.box(parent, name, Vector3.new(bw, bh, z1 - z0), f * CFrame.new(0, 0, (z0 + z1) / 2), lk))
	end
	return made
end

-- A hole `w` wide and `h` tall on a face frame (its +Z out of the face), read as a recess lit from above (B.hole, fix
-- 2): the lip round in `lipKey` (lighter than the face); the inside, set higher, so the lip is a thin line at the top
-- and a lit sill at the bottom; on the inside the shadow round (the darkest) and the lit back, the shadow's boxes again
-- with their tops cut down, so a lighter crescent shows at the bottom and the dark stays at the top. A house (`windows`
-- 1 or 2) adds a door on the inside's foot and lit windows beside it, each asserted inside the inside. Every part
-- CutOK. Returns the parts, the door's foot (up in the face frame) and the windows' frames (empty without a house).
local function hole(parent: Instance, face: CFrame, w: number, h: number, shape: string?, windows: number, lipKey: string, B: any, C: any): ({ BasePart }, number, { CFrame })
	local H, R = B.hole, B.round
	local made: { BasePart } = {}
	for _, p in round(parent, "HoleLip", face, w, h, 0, H.lip, look(C, lipKey), B, shape) do
		table.insert(made, p)
	end
	local lift = h * H.lift
	local inner = face * CFrame.new(0, lift, 0)
	local shadow = round(parent, "HoleShadow", inner, w * H.inner, h * H.inner, 0, H.shadowProud, look(C, "holeDeep"), B, shape)
	local tall = 0
	for _, p in shadow do
		table.insert(made, p)
		tall = math.max(tall, p.Size.Y)
	end
	-- the lit back: each shadow box from its bottom up to `cut` under its top
	local cut = snap(tall * H.shadow, R.snap)
	local back = look(C, "holeBack")
	for _, p in shadow do
		local hw, hh = p.Size.X / 2, p.Size.Y / 2
		if (hh - cut) + hh >= R.snap - 0.001 then
			table.insert(made, span(parent, "HoleBack", inner, -hw, hw, -hh, hh - cut, 0, H.backProud, back))
		end
	end
	local foot = lift - tall / 2
	local lit: { CFrame } = {}
	if windows > 0 then
		local function inInside(x: number, y: number): boolean -- (x, y) from the hole's centre
			for _, p in shadow do
				if math.abs(x) <= p.Size.X / 2 + 0.001 and math.abs(y - lift) <= p.Size.Y / 2 + 0.001 then
					return true
				end
			end
			return false
		end
		local dw, dh = w * H.door[1] / 2, h * H.door[2]
		for _, c in { { -dw, foot }, { dw, foot }, { -dw, foot + dh }, { dw, foot + dh } } do
			assert(inInside(c[1], c[2]), `biome {NAME}: a door leaves its hole's inside ({w} by {h})`)
		end
		table.insert(made, span(parent, "Door", face, -dw, dw, foot, foot + dh, 0, H.houseProud, look(C, "pop")))
		local W = H.window
		local ws, wx, wy = w * W.size / 2, w * W.along, lift + h * W.up
		local xs: { number } = if windows == 1 then { wx } else { -wx, wx }
		for _, x in xs do
			assert(x - ws >= dw - 0.001 or x + ws <= -dw + 0.001 or wy - ws >= foot + dh - 0.001, `biome {NAME}: a window overlaps its door ({w} by {h})`)
			for _, c in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
				assert(inInside(x + c[1] * ws, wy + c[2] * ws), `biome {NAME}: a window leaves its hole's inside ({w} by {h})`)
			end
			table.insert(made, span(parent, "Window", face, x - ws, x + ws, wy - ws, wy + ws, 0, H.houseProud, look(C, "windowNeon")))
			table.insert(lit, face * CFrame.new(x, wy, H.houseProud))
		end
	end
	mark(made, "CutOK", true)
	return made, foot, lit
end

-- A rope ladder (paint) on a face frame from `from` up to `to`: two rails and rungs. Every part CutOK.
local function ladder(parent: Instance, face: CFrame, along: number, from: number, to: number, proud: number, B: any, C: any): { BasePart }
	assert(to > from, `biome {NAME}: a ladder has no height`)
	local Ld = B.ladder
	local lk = look(C, "ropeBlue")
	local hr = Ld.rail / 2
	local made: { BasePart } = {}
	for _, s in { -1, 1 } do
		local x = along + s * Ld.apart / 2
		table.insert(made, span(parent, "LadderRail", face, x - hr, x + hr, from, to, 0, proud, lk))
	end
	local hw, hh = Ld.rung[1] / 2, Ld.rung[2] / 2
	local y = from + Ld.every / 2
	while y + hh <= to do
		table.insert(made, span(parent, "LadderRung", face, along - hw, along + hw, y - hh, y + hh, 0, proud, lk))
		y += Ld.every
	end
	mark(made, "CutOK", true)
	return made
end

-- A moonglow lantern standing at `bottom` on the frame `f` (Y up), centred on (along, inn): base, frame body, two
-- crossed Neon panes, cap and hook, all `scale` times B.lantern (1 without it); `paneDeep`, if given, replaces the panes'
-- depth (B.lantern.pane[2]) before the scale. Returns the hook's top.
local function lantern(parent: Instance, f: CFrame, along: number, inn: number, bottom: number, B: any, C: any, scale: number?, paneDeep: number?): number
	local Ln = B.lantern
	local k = scale or 1
	local pw, pd = Ln.pane[1], paneDeep or Ln.pane[2]
	local frame, pane = look(C, "lanternFrame"), look(C, "glowNeon")
	local function box(name: string, w: number, d: number, y0: number, y1: number, lk: any)
		span(parent, name, f, along - k * w / 2, along + k * w / 2, y0, y1, inn - k * d / 2, inn + k * d / 2, lk)
	end
	local y = bottom
	box("LanternBase", Ln.base[1], Ln.base[1], y, y + k * Ln.base[2], frame)
	y += k * Ln.base[2]
	local bodyTop = y + k * Ln.body[2]
	box("LanternBody", Ln.body[1], Ln.body[1], y, bodyTop, frame)
	local p0 = y + k * Ln.paneLift
	box("LanternPane", pw, pd, p0, p0 + k * Ln.pane[3], pane)
	box("LanternPane", pd, pw, p0, p0 + k * Ln.pane[3], pane)
	box("LanternCap", Ln.cap[1], Ln.cap[1], bodyTop, bodyTop + k * Ln.cap[2], frame)
	local top = bodyTop + k * Ln.cap[2]
	box("LanternHook", Ln.hook, Ln.hook, top, top + k * Ln.hook, frame)
	return top + k * Ln.hook
end

-- A sitting mouse on the frame `f` (Y up) at `bottom`, its head toward +Z: a studded body and head, two ears beside the
-- head's top, a tail. Returns its top.
local function mouse(parent: Instance, f: CFrame, along: number, inn: number, bottom: number, B: any, C: any): number
	local M = B.mouse
	local fur, ear = look(C, "mouse"), look(C, "mouseEar")
	local bx, by, bz = M.body[1], M.body[2], M.body[3]
	studs(span(parent, "MouseBody", f, along - bx / 2, along + bx / 2, bottom, bottom + by, inn - bz / 2, inn + bz / 2, fur))
	local hs, hl = M.head[1], M.head[2]
	local hz = inn + bz / 2
	local headTop = bottom + hl + hs
	studs(span(parent, "MouseHead", f, along - hs / 2, along + hs / 2, bottom + hl, headTop, hz - hs / 2, hz + hs / 2, fur))
	local ew, eh, et = M.ear[1], M.ear[2], M.ear[3]
	local top = headTop + et -- the ears stand a hair over the head
	for _, s in { -1, 1 } do
		local x = along + s * hs / 2
		span(parent, "MouseEar", f, x - ew / 2, x + ew / 2, top - eh, top, hz - et / 2, hz + et / 2, ear)
	end
	local tw, tl = M.tail[1], M.tail[2]
	local back = inn - bz / 2
	span(parent, "MouseTail", f, along - tw / 2, along + tw / 2, bottom + tw, bottom + 2 * tw, back - tl, back, ear)
	return top
end

local function atomic(B: any, m: Model)
	if B.atomic[m.Name] then
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	end
end

-- ---------------------------------------------------------------------------------------------------------- walls

-- Pieces from x0 to x1 along a side, measured from the side's middle, must stay on that flat side (`margin` inside its
-- corners: B.wallMargin for paint; 0 for the break, which runs from corner to corner).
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

-- An unseen host cube for an emitter that has no part of its own.
local function host(parent: Instance, B: any, C: any, name: string, at: Vector3): Part
	local h = Kit.box(parent, name, Vector3.new(B.host, B.host, B.host), CFrame.new(at), { color = C.cap, transparency = 1 })
	h:SetAttribute("LF_AllowFloat", true)
	h:SetAttribute("LF_AllowOverlap", true)
	return h
end

-- A landmark light from its spec { name, at, range, brightness, color }; its bulb is unseen and its nearest point stays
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

-- ---------------------------------------------------------------------------------------------------------- the lead

local function wedge(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local T, C, L, E = B.lead, ctx.colors, ctx.L, B.effects
	local f = Kit.frame(cfg, T.angle, T.ring, L.bottom)
	local m = Art.model("GreatWedge", "great_wedge", B.name)
	local section = "body"
	local function part(x: any): any -- every part: Element and Section
		mark(x, "Element", "lead")
		return mark(x, "Section", section)
	end
	local function at(a: number, u: number, i: number): Vector3
		return (f * CFrame.new(a, u, i)).Position
	end
	local cream, rind, shade = look(C, "wedge"), look(C, "rind"), look(C, "wedgeShade")
	local tanS = math.tan(math.rad(T.slope))
	local function slopeAt(up: number): number -- the slope's along at a height
		return T.topRight + (T.top - up) / tanS
	end
	local ceil = L.ceiling - L.bottom
	assert(T.top <= ceil - B.clear + 0.001, `biome {B.name}: the wedge's top at +{T.top} must end {B.clear} under the ceiling`)

	-- the body: the tall block and one WedgePart slope (no step: no horizontal edge in any band)
	part(studs(span(m, "TallBlock", f, T.tallEnd, T.topRight, -T.bury, T.top, -T.depth, 0, cream)))
	local foot = slopeAt(-T.bury)
	local w = Instance.new("WedgePart")
	w.Name = "Slope"
	w.Anchored = true -- WedgePart's defaults are unanchored and collidable (critique v001 minor 5)
	w.CanCollide = false
	w.CanTouch = false
	w.CanQuery = false
	w.CastShadow = false
	w.Color = cream.color
	w.Size = Vector3.new(T.depth, T.top + T.bury, foot - T.topRight)
	-- local +Z is the frame's -X, so the full-height side (Kit: the right angle at local -Y, +Z) stands at along topRight
	w.CFrame = CFrame.fromMatrix(at((T.topRight + foot) / 2, (T.top - T.bury) / 2, -T.depth / 2), f.ZVector, f.YVector)
	local corner = w.CFrame * Vector3.new(0, w.Size.Y / 2, w.Size.Z / 2)
	assert((corner - at(T.topRight, T.top, -T.depth / 2)).Magnitude < 0.01, `biome {B.name}: the wedge's slope is turned the wrong way`)
	studs(w)
	w.Parent = m
	part(w)

	-- the rind outline (paint)
	local R = T.rind
	local rp = R.proud
	part(flag(span(m, "RindTop", f, T.tallEnd, T.topRight, R.top, T.top, 0, rp, rind), "CutOK"))
	part(flag(span(m, "RindTallEnd", f, T.tallEnd, R.tallTo, R.base[2], R.top, 0, rp, rind), "CutOK"))
	part(flag(span(m, "RindBase", f, T.tallEnd, R.base[3], R.base[1], R.base[2], 0, rp, rind), "CutOK"))
	local s, c = math.sin(math.rad(T.slope)), math.cos(math.rad(T.slope))
	local function onSlope(up: number): Vector3 -- the strip's centre line, R.inset inside the slope line
		return at(slopeAt(up) - s * R.inset, up - c * R.inset, rp / 2)
	end
	part(flag(bar(m, "RindSlope", onSlope(R.slopeFrom), onSlope(R.slopeTo), rp, R.width, rind), "CutOK"))

	-- relief (round 2, paint): the stepped shade band along the slope, each step's outer corner `inset` inside the slope
	-- line at the step's top (so no step leaves the face; the slope's rind covers the cream between the steps), and the
	-- rind ribs on the level lines from the tall end's rind to under the slope's rind
	local Ed = T.edge
	assert(Ed.proud < T.ribProud and Ed.proud < B.hole.lip and T.ribProud < rp, `biome {B.name}: the wedge's relief must sit under its rind and lips`)
	assert(Ed.step / tanS + Ed.inset <= (R.inset + R.width / 2) / s - 0.001, `biome {B.name}: the slope's rind must cover the cream between the shade steps`)
	local y = Ed.from
	while y < Ed.to - 0.001 do
		local y1 = math.min(y + Ed.step, Ed.to)
		local right = slopeAt(y1) - Ed.inset
		part(flag(span(m, "EdgeShade", f, math.max(R.tallTo, right - Ed.width), right, y, y1, 0, Ed.proud, shade), "CutOK"))
		y = y1
	end
	for _, r in T.ribs do
		assert(r[1] >= R.base[2] and r[2] <= R.top, `biome {B.name}: a rib must lie between the wedge's rind bands`)
		part(flag(span(m, "RindRib", f, R.tallTo, slopeAt(r[2]) - 0.25, r[1], r[2], 0, T.ribProud, rind), "CutOK"))
	end

	-- the holes { along, up, width, height, outline, windows, section }, every one inside the rind bands (critique v001
	-- minor 1) and clear of the ribs; hole 0 is the Big Hole, the biggest mouse house
	local Mg = T.margin
	local doors: { [number]: number } = {}
	local windows: { [number]: CFrame } = {}
	local function cutHole(n: number, h: any)
		section = h[7]
		local along, up, hw, hh = h[1], h[2], h[3] / 2, h[4] / 2
		assert(along - hw >= Mg.left - 0.001 and up + hh <= Mg.top + 0.001 and up - hh >= Mg.bottom - 0.001, `biome {B.name}: wedge hole {n} leaves the wedge's face`)
		assert(along + hw <= slopeAt(up + hh) - Mg.slope + 0.001, `biome {B.name}: wedge hole {n} crosses the wedge's slope`)
		for _, r in T.ribs do
			assert(up + hh <= r[1] + 0.001 or up - hh >= r[2] - 0.001, `biome {B.name}: wedge hole {n} crosses a rib`)
		end
		local made, doorFoot, lit = hole(m, f * CFrame.new(along, up, 0), h[3], h[4], h[5], h[6], "lipWedge", B, C)
		part(made)
		doors[n] = up + doorFoot
		if #lit > 0 then
			windows[n] = lit[1]
		end
	end
	cutHole(0, T.bigHole)
	for n, h in T.holes do
		cutHole(n, h)
	end

	-- the porches on the level lines (rind slabs, each with a spot) and the ladders to the doors
	local D = B.drop
	for k, p in T.porches do
		section = p[5]
		assert(within(B, p[3]) and within(B, p[4]), `biome {B.name}: porch {k} must sit in a rule 1 window`)
		part(span(m, "Porch", f, p[1], p[2], p[3], p[4], 0, T.porchOut, rind))
		local mid = (p[1] + p[2]) / 2
		spot(B, C, markers, `AnimalSpot_WedgePorch{if p[5] == "low" then "II" else "I"}`, f * CFrame.new(mid, p[4], T.porchOut / 2), "wedge")
		emit(host(m, B, C, `DustHost{k}`, at(mid, p[4] + E.dust.up, T.porchOut + E.dust.out)), B, ctx, "dust", "smoke", "Front")
	end
	for k, l in T.ladders do
		section = if l[2] < D.edges[1][2] then "low" else "mid"
		local to = doors[l[3]]
		assert(to, `biome {B.name}: ladder {k} leads to no door`)
		part(ladder(m, f, l[1], l[2], to, T.ladderProud, B, C))
	end

	-- the summit: the big moonglow lantern on its arm (the arm lies on the top and reaches out over the face) and three
	-- lookout mice on the top edge (fix 3)
	section = "high"
	local Ln, A = T.lantern, T.lantern.arm
	assert(math.abs(A[1] - T.top) < 0.001, `biome {B.name}: the lantern's arm must lie on the wedge's top`)
	part(span(m, "LanternArm", f, Ln.along - A[3], Ln.along + A[3], A[1], A[2], -A[4], Ln.inn + Ln.scale * B.lantern.cap[1] / 2, look(C, "lanternFrame")))
	local hook = lantern(m, f, Ln.along, Ln.inn, Ln.bottom, B, C, Ln.scale)
	assert(hook >= A[1] and hook <= A[2] + 0.001, `biome {B.name}: the lantern's hook must reach its arm`)
	assert(within(B, Ln.bottom) and within(B, hook), `biome {B.name}: the summit lantern must sit in a rule 1 window`)
	for _, a in T.mice do
		local top = mouse(m, f, a, T.mouseIn, T.top, B, C)
		assert(top <= ceil - B.clear + 0.001, `biome {B.name}: a mouse on the summit ends over +{ceil - B.clear}`)
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Element") == nil then
			part(d) -- the lantern's and the mice's parts
		end
	end

	for _, l in T.lights do
		lamp(cfg, B, ctx, at(l.at[1], l.at[2], l.at[3]), l)
	end
	local Pn, k = B.lantern.pane, Ln.scale
	emit(host(m, B, C, "LanternGlintHost", at(Ln.along, Ln.bottom + k * (B.lantern.base[2] + B.lantern.paneLift + Pn[3] / 2), Ln.inn + k * Pn[1] / 2 + E.glint.out)), B, ctx, "glint", "sparkle", "Front")
	for _, n in { 0, 5 } do -- the Big Hole's window and the middle house of the row
		local wf = windows[n]
		assert(wf, `biome {B.name}: no window on hole {n}`)
		emit(host(m, B, C, `WindowGlintHost{n}`, (wf * CFrame.new(0, 0, E.glint.out)).Position), B, ctx, "glint", "sparkle", "Front")
	end
	Art.pivotBottom(m, f)
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- the hero

-- The Hole Hotel: three studded blocks with their tops on the level lines, the top one set on a slant (Round), cream
-- rims, mouse flats, a mast, two spots.
local function hotel(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local Ht, C, L, E = B.hotel, ctx.colors, ctx.L, B.effects
	local h = Kit.frame(cfg, Ht.angle, Ht.ring, L.bottom)
	local m = Art.model("HoleHotel", "hole_hotel", B.name)
	local gold, rimLook = look(C, "hotel"), look(C, "hotelRim")
	local Lo, Mi, Tp, Rm = Ht.low, Ht.mid, Ht.top, Ht.rim
	for _, y in { Lo[4], Mi[4] } do
		assert(within(B, y), `biome {B.name}: a Hotel block's top at +{y} must sit in a rule 1 window`)
	end
	studs(span(m, "LowBlock", h, Lo[1], Lo[2], Lo[3], Lo[4], Lo[5], Lo[6], gold))
	studs(span(m, "MidBlock", h, Mi[1], Mi[2], Mi[3], Mi[4], Mi[5], Mi[6], gold))
	local tf = h * CFrame.new(0, Mi[4], Tp.inn) * CFrame.Angles(0, 0, -math.rad(Tp.tilt)) -- its bottom face's centre
	local top = studs(Kit.box(m, "TopBlock", Tp.size, tf * CFrame.new(0, Tp.size.Y / 2, 0), gold))
	top:SetAttribute("Round", true)
	-- the top block rests on the mid block: its low corner inside it, its high corner under the ceiling's margin
	local lowY, highY, lowX = math.huge, -math.huge, 0
	for _, sx in { -1, 1 } do
		for _, sy in { 0, 1 } do
			local p = h:PointToObjectSpace(tf * Vector3.new(sx * Tp.size.X / 2, sy * Tp.size.Y, 0))
			if p.Y < lowY then
				lowY, lowX = p.Y, p.X
			end
			highY = math.max(highY, p.Y)
		end
	end
	assert(lowY >= Mi[3] and math.abs(lowX) <= Mi[2] + 0.001, `biome {B.name}: the Hotel's top block must rest on its mid block`)
	assert(highY <= L.ceiling - L.bottom - B.clear + 0.001, `biome {B.name}: the Hotel's top block must end {B.clear} under the ceiling`)

	-- the rims (paint, the lighter rim of brief v5 point 9)
	local floor = L.terraces[1].floor - L.bottom
	local w, lip, rp = Rm.width, Rm.lip, Rm.proud
	local rims: { BasePart } = {}
	for _, b in { { Lo, floor }, { Mi, Mi[3] } } do
		local r, y0 = b[1], b[2]
		table.insert(rims, span(m, "Rim", h, r[1], r[1] + w, y0, r[4], r[6], r[6] + rp, rimLook))
		table.insert(rims, span(m, "Rim", h, r[2] - w, r[2], y0, r[4], r[6], r[6] + rp, rimLook))
		table.insert(rims, span(m, "Rim", h, r[1], r[2], r[4] - lip, r[4], r[6], r[6] + rp, rimLook))
	end
	local tface = tf * CFrame.new(0, 0, Tp.size.Z / 2)
	local tx, ty = Tp.size.X / 2, Tp.size.Y
	table.insert(rims, span(m, "Rim", tface, -tx, -tx + w, 0, ty, 0, rp, rimLook))
	table.insert(rims, span(m, "Rim", tface, tx - w, tx, 0, ty, 0, rp, rimLook))
	table.insert(rims, span(m, "Rim", tface, -tx, tx, ty - lip, ty, 0, rp, rimLook))
	table.insert(rims, span(m, "Rim", tface, -tx, tx, 0, lip, 0, rp, rimLook))
	mark(rims, "CutOK", true)

	-- the mouse flats { along, up, width, height, outline, windows }, each inside its face's rims and lip
	local faces = { low = h * CFrame.new(0, 0, Lo[6]), mid = h * CFrame.new(0, 0, Mi[6]), top = tface }
	local inside = { -- { along from, along to, up from, up to } on each face
		low = { Lo[1] + w, Lo[2] - w, floor, Lo[4] - lip },
		mid = { Mi[1] + w, Mi[2] - w, Mi[3], Mi[4] - lip },
		top = { -tx + w, tx - w, lip, ty - lip },
	}
	local topWindow: CFrame? = nil
	for key, list in Ht.holes do
		local box = inside[key]
		assert(box, `biome {B.name}: the Hotel has no face '{key}'`)
		for n, hl in list do
			local hw, hh = hl[3] / 2, hl[4] / 2
			assert(hl[1] - hw >= box[1] - 0.001 and hl[1] + hw <= box[2] + 0.001 and hl[2] - hh >= box[3] - 0.001 and hl[2] + hh <= box[4] + 0.001, `biome {B.name}: Hotel hole {key} {n} leaves its face`)
			local _, _, lit = hole(m, faces[key] * CFrame.new(hl[1], hl[2], 0), hl[3], hl[4], hl[5], hl[6], "lipHotel", B, C)
			if key == "top" and #lit > 0 then
				topWindow = lit[1]
			end
		end
	end

	-- the mast on the top block's high side (upright), its foot inside the block
	local Ms = Ht.mast
	local p1, p2 = h:PointToObjectSpace(tf * Vector3.new(-tx, ty, 0)), h:PointToObjectSpace(tf * Vector3.new(tx, ty, 0))
	local surface = p1.Y + (p2.Y - p1.Y) * (Ms.along - p1.X) / (p2.X - p1.X)
	assert(Ms.bottom <= surface - Ms.size and Ms.top > surface, `biome {B.name}: the Hotel's mast must stand in its top block`)
	assert(Ms.top + Ms.tip[2] <= L.ceiling - L.bottom - B.clear + 0.001, `biome {B.name}: the Hotel's mast must end {B.clear} under the ceiling`)
	local hm, ht = Ms.size / 2, Ms.tip[1] / 2
	span(m, "Mast", h, Ms.along - hm, Ms.along + hm, Ms.bottom, Ms.top, Ms.inn - hm, Ms.inn + hm, look(C, "rind"))
	span(m, "MastTip", h, Ms.along - ht, Ms.along + ht, Ms.top, Ms.top + Ms.tip[2], Ms.inn - ht, Ms.inn + ht, look(C, "pop"))

	-- spots, lights, dust over the ledge and the balcony, a glint at the top flat's window
	for n, s in Ht.spots do
		spot(B, C, markers, `AnimalSpot_{s[1]}`, h * CFrame.new(s[2], s[3], s[4]), "hotel")
		emit(host(m, B, C, `DustHost{n}`, (h * CFrame.new(s[2], s[3] + E.dust.up, s[4] + E.dust.out)).Position), B, ctx, "dust", "smoke", "Front")
	end
	for _, l in Ht.lights do
		lamp(cfg, B, ctx, (h * CFrame.new(l.at[1], l.at[2], l.at[3])).Position, l)
	end
	assert(topWindow, `biome {B.name}: the Hotel's top block needs a lit flat`)
	emit(host(m, B, C, "WindowGlintHost", ((topWindow :: CFrame) * CFrame.new(0, 0, E.glint.out)).Position), B, ctx, "glint", "sparkle", "Front")
	Art.pivotBottom(m, h)
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- the wall

-- The moon's broken side, painted on the wall: each strip split at the side corners into one box per side (the break
-- runs from corner to corner), the rind lip under it, Neon stars in it, the far cheese moon. One model per side.
-- Depths (critique v001 B1): base 0.2, stars 0.25, the moon 0.35, its craters 0.45: a star under the moon is hidden.
local function breakSide(cfg: any, B: any, ctx: any, parent: Instance)
	local Bk, C, L = B.breakSide, ctx.colors, ctx.L
	local ring = B.backdrop.ring
	local step = 360 / cfg.PIT_SIDES
	local models: { [number]: Model } = {}
	local rngs: { [number]: Random } = {}
	local function modelFor(side: number): Model
		local m = models[side]
		if not m then
			m = Art.model(string.format("Break_%03d", side), "break_paint", B.name)
			m:SetAttribute("LF_AllowFloat", true) -- paint on the wall
			m:SetAttribute("LF_AllowBury", true)
			models[side] = m
			rngs[side] = Random.new(B.seed + side)
		end
		return m
	end
	local function faceOf(side: number): CFrame
		return Biome.onWall(cfg, side, ring, 0, L.bottom)
	end
	-- one box per side from angle a0 to a1, heights y0 to y1; calls `each(side, face, x0, x1)` for every box
	local function boxes(y0: number, y1: number, a0: number, a1: number, proud: number, key: string, name: string, each: ((number, CFrame, number, number) -> ())?)
		for i = 0, cfg.PIT_SIDES - 1 do
			local side = i * step
			local lo, hi = math.max(a0, side - step / 2), math.min(a1, side + step / 2)
			if hi - lo > 0.01 then
				local x0, x1 = ring * math.tan(math.rad(lo - side)), ring * math.tan(math.rad(hi - side))
				fitsSpan(cfg, ring, 0, x0, x1, `{name} at {side}`)
				local face = faceOf(side)
				span(modelFor(side), name, face, x0, x1, y0, y1, 0, proud, look(C, key))
				if each then
					each(side, face, x0, x1)
				end
			end
		end
	end
	local St = Bk.stars
	for _, s in Bk.strips do
		local y0, y1 = s[1], s[2]
		boxes(y0, y1, s[3], s[4], Bk.proud, s[5], "Break", function(side: number, face: CFrame, x0: number, x1: number)
			if x1 - x0 < St.minWidth or y1 - y0 < St.cross[1] then
				return
			end
			local rng = rngs[side]
			local m = models[side]
			for _ = 1, math.floor((x1 - x0) * (y1 - y0) / St.per) do
				local roll = rng:NextNumber()
				if roll < St.mid then
					local z = if roll < St.small then St.sizes[1] else St.sizes[2]
					local x, y = draw(rng, x0, x1, z / 2), draw(rng, y0, y1, z / 2)
					span(m, "Star", face, x - z / 2, x + z / 2, y - z / 2, y + z / 2, 0, St.proud, look(C, "starNeon"))
				else
					local cw, ct = St.cross[1], St.cross[2]
					local x, y = draw(rng, x0, x1, cw / 2), draw(rng, y0, y1, cw / 2)
					span(m, "Star", face, x - cw / 2, x + cw / 2, y - ct / 2, y + ct / 2, 0, St.proud, look(C, "starNeon"))
					span(m, "Star", face, x - ct / 2, x + ct / 2, y - cw / 2, y + cw / 2, 0, St.proud, look(C, "starNeon"))
				end
			end
		end)
	end
	local Lp = Bk.lip
	local lowest = math.huge
	for _, s in Bk.strips do
		lowest = math.min(lowest, s[1])
	end
	boxes(lowest - Lp.height, lowest, Lp.from, Lp.to, Lp.proud, "rind", "BreakLip", nil)
	-- the far cheese moon on its side
	local Mo = Bk.moon
	local side = math.round(Mo.angle / step) * step
	local along = ring * math.tan(math.rad(Mo.angle - side))
	fitsSpan(cfg, ring, B.wallMargin, along - Mo.across / 2, along + Mo.across / 2, "the far moon")
	local mf = Biome.onWall(cfg, Mo.angle, ring, 0, L.bottom + Mo.up)
	local m = modelFor(side)
	round(m, "FarMoon", mf, Mo.across, Mo.across, 0, Mo.proud, look(C, "moonFar"), B)
	for _, c in Mo.craters do
		round(m, "Crater", mf * CFrame.new(c[1], c[2], 0), c[3], c[3], 0, Mo.craterProud, look(C, "moonFarShade"), B)
	end
	for s, mm in models do
		Art.pivotBottom(mm, faceOf(s))
		mm.Parent = parent
	end
end

-- The wall paint's rectangles on one side { x0, x1, y0, y1, hole index, what }: each hole, and its ladder or mast.
-- A ladder's top is the door's foot; the snapped inside moves it a quarter stud at most, so its rectangle is a quarter
-- stud longer at each end.
local function wallRects(B: any, list: { any }): { any }
	local W, H, Ld = B.wallPaint, B.hole, B.ladder
	local rects: { any } = {}
	for n, e in list do
		local a, u, w, h = e[1], e[2], e[3], e[4]
		table.insert(rects, { a - w / 2, a + w / 2, u - h / 2, u + h / 2, n, "hole" })
		if e[7] == "ladder" then
			local lh = Ld.apart / 2 + Ld.rail / 2
			local foot = u + h * H.lift - h * H.inner / 2
			table.insert(rects, { a - lh, a + lh, foot - W.ladder - 0.25, foot + 0.25, n, "ladder" })
		elseif e[7] == "mast" then
			local Ms = W.mast
			local y0 = u + h / 2 + Ms.gap
			table.insert(rects, { a - Ms.tip[1] / 2, a + Ms.tip[1] / 2, y0, y0 + Ms.height + Ms.tip[2], n, "mast" })
		end
	end
	return rects
end

-- At build start, from the config alone (critique v001 B2: nothing is seeded): every hole, ladder and mast on its flat
-- side (wallMargin inside the corners) and between the floor and the ceiling, no two overlapping (a house's own
-- ladder or mast excepted), and none under the painted break or its lip; every dark rind band (round 2) clear of the
-- break and its lip on its whole side, and under the lips.
local function checkWall(cfg: any, B: any)
	local W, Bk = B.wallPaint, B.breakSide
	local ring = B.backdrop.ring
	local lim = Kit.halfSide(cfg, ring) - B.wallMargin
	local L = Biome.layout(cfg, B)
	local floorTop, ceil = L.terraces[1].floor - L.bottom, L.ceiling - L.bottom
	local strips: { any } = table.clone(Bk.strips)
	local lowest = math.huge
	for _, s in Bk.strips do
		lowest = math.min(lowest, s[1])
	end
	table.insert(strips, { lowest - Bk.lip.height, lowest, Bk.lip.from, Bk.lip.to })
	for side, list in W.sides do
		local rects = wallRects(B, list)
		for _, r in rects do
			local what = `{r[6]} {r[5]} on side {side}`
			assert(r[1] >= -lim - 0.001 and r[2] <= lim + 0.001, `biome {B.name}: wall {what} crosses a corner`)
			assert(r[3] >= floorTop + W.margin - 0.001 and r[4] <= ceil - W.margin + 0.001, `biome {B.name}: wall {what} leaves the wall's height`)
			local a0, a1 = side + math.deg(math.atan(r[1] / ring)), side + math.deg(math.atan(r[2] / ring))
			for _, s in strips do
				local crosses = s[3] < a1 and s[4] > a0
				local clear = s[1] >= r[4] - 0.001 or s[2] <= r[3] + 0.001
				assert(not crosses or clear, `biome {B.name}: the break covers wall {what}`)
			end
		end
		for i = 1, #rects do
			for j = i + 1, #rects do
				local p, q = rects[i], rects[j]
				if p[5] ~= q[5] then
					local apart = p[2] <= q[1] + 0.001 or q[2] <= p[1] + 0.001 or p[4] <= q[3] + 0.001 or q[4] <= p[3] + 0.001
					assert(apart, `biome {B.name}: wall {p[6]} {p[5]} and {q[6]} {q[5]} overlap on side {side}`)
				end
			end
		end
	end
	local WB = B.wallBands
	assert(WB.proud < B.hole.lip, `biome {B.name}: the wall's rind bands must sit under the holes' lips`)
	local half = 180 / cfg.PIT_SIDES
	for _, side in WB.sides do
		for _, b in WB.list do
			assert(b[1] >= floorTop + W.margin - 0.001 and b[2] <= ceil - W.margin + 0.001, `biome {B.name}: a rind band on side {side} leaves the wall's height`)
			for _, s in strips do
				local crosses = s[3] < side + half and s[4] > side - half
				local clear = s[1] >= b[2] - 0.001 or s[2] <= b[1] + 0.001
				assert(not crosses or clear, `biome {B.name}: the break covers the rind band at +{b[1]} on side {side}`)
			end
		end
	end
end

-- Wall paint where a camera looks (critique v001 M3), from B.wallPaint.sides (fix 2 and 4): each hole in the wall's lip
-- colour, a ladder under a house's door or a mast over it; one model per side. Then the warm lights at the lit houses
-- (B.wallLights, fix 1 and 4).
local function wallPaint(cfg: any, B: any, ctx: any, parent: Instance)
	local W, C, L = B.wallPaint, ctx.colors, ctx.L
	local ring = B.backdrop.ring
	for side, list in W.sides do
		local face = Biome.onWall(cfg, side, ring, 0, L.bottom)
		local m = Art.model(string.format("Wall_%03d", side), "wall_paint", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- paint on the wall
		m:SetAttribute("LF_AllowBury", true)
		for _, e in list do
			local a, u = e[1], e[2]
			local _, foot = hole(m, face * CFrame.new(a, u, 0), e[3], e[4], e[5], e[6], "lipWall", B, C)
			if e[7] == "ladder" then
				assert(e[6] > 0, `biome {B.name}: a ladder on side {side} leads to a hole with no door`)
				ladder(m, face, a, u + foot - W.ladder, u + foot, W.ladderProud, B, C)
			elseif e[7] == "mast" then
				local Ms = W.mast
				local y0 = u + e[4] / 2 + Ms.gap
				local mw, tw = Ms.width / 2, Ms.tip[1] / 2
				flag(span(m, "Mast", face, a - mw, a + mw, y0, y0 + Ms.height, 0, Ms.proud, look(C, "rind")), "CutOK")
				flag(span(m, "MastTip", face, a - tw, a + tw, y0 + Ms.height, y0 + Ms.height + Ms.tip[2], 0, Ms.tipProud, look(C, "pop")), "CutOK")
			end
		end
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
	-- the dark rind bands on the level lines (round 2), each across its side's whole width
	local WB = B.wallBands
	local bands = Art.model("WallBands", "wall_bands", B.name)
	bands:SetAttribute("LF_AllowFloat", true) -- paint on the wall
	bands:SetAttribute("LF_AllowBury", true)
	local hs = Kit.halfSide(cfg, ring)
	for _, side in WB.sides do
		local face = Biome.onWall(cfg, side, ring, 0, L.bottom)
		for _, b in WB.list do
			flag(span(bands, "RindBand", face, -hs, hs, b[1], b[2], 0, WB.proud, look(C, WB.color)), "CutOK")
		end
	end
	Art.pivotBottom(bands, Biome.onWall(cfg, WB.sides[1], ring, 0, L.bottom))
	bands.Parent = parent
	for _, l in B.wallLights do
		local p = l.at
		lamp(cfg, B, ctx, (Biome.onWall(cfg, p[1], ring, 0, L.bottom) * CFrame.new(p[2], p[3], p[4])).Position, l)
	end
end

-- ---------------------------------------------------------------------------------------------------------- the ceiling

-- The sky patch behind the summit: strips across the frame at P.angle (a point `out` studs from the axis toward it is
-- at z = -out), every corner between rings near and far (asserted), and Neon stars under it.
local function skyPatch(cfg: any, B: any, ctx: any, parent: Instance)
	local P, C, L, CH = B.skyPatch, ctx.colors, ctx.L, B.ceilingHoles
	local m = Art.model("SkyPatch", "sky_patch", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- paint on the ceiling
	local f = Kit.frame(cfg, P.angle, 0, L.ceiling - P.thick / 2)
	for _, s in P.strips do
		local r0, r1, hw = s[1], s[2], s[3]
		assert(r0 >= CH.near - 0.001 and math.sqrt(r1 * r1 + hw * hw) <= CH.far + 0.001, `biome {B.name}: a sky patch strip leaves rings {CH.near} to {CH.far}`)
		Kit.box(m, "SkyPatch", Vector3.new(2 * hw, P.thick, r1 - r0), f * CFrame.new(0, 0, -(r0 + r1) / 2), look(C, "skyHole"))
	end
	local St = P.stars
	local rng = Random.new(B.seed + 3000)
	for n = 1, St.count do
		local z = St.sizes[(n % #St.sizes) + 1]
		local s = P.strips[rng:NextInteger(1, #P.strips)]
		local x = draw(rng, -s[3] + St.inset, s[3] - St.inset, z / 2)
		local out = draw(rng, s[1] + St.inset, s[2] - St.inset, z / 2)
		Kit.box(m, "Star", Vector3.new(z, St.thick, z), f * CFrame.new(x, -(P.thick + St.thick) / 2, -out), look(C, "starNeon"))
	end
	Art.pivotBottom(m, Kit.frame(cfg, P.angle, P.strips[1][1], L.ceiling - P.thick - St.thick))
	m.Parent = parent
end

-- Round holes in the crust: a rim round (the wall's lit lip) and a sky round facing down, every corner between rings
-- near and far (critique v001 M2: clear of the dig cylinder and the trim, in front of the wall) and clear of the sky
-- patch's strips (fix 1: the holes on the left share the ceiling with it).
local function ceilingHoles(cfg: any, B: any, ctx: any, parent: Instance)
	local CH, C, L, P = B.ceilingHoles, ctx.colors, ctx.L, B.skyPatch
	local m = Art.model("CeilingHoles", "ceiling_holes", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- paint on the ceiling
	local down = CFrame.Angles(math.rad(90), 0, 0) -- the round's +Z points down
	for n, h in CH.list do
		local a, r, d = h[1], h[2], h[3]
		local outer = d + CH.rimExtra
		local reach = B.round.reach * outer
		assert(r - reach >= CH.near - 0.001 and r + reach <= CH.far + 0.001, `biome {B.name}: ceiling hole {n} reaches outside rings {CH.near} to {CH.far}`)
		local turn = math.rad(a - P.angle)
		local x, out = r * math.sin(turn), r * math.cos(turn) -- in the sky patch's frame
		for _, s in P.strips do
			local apart = x + reach <= -s[3] or x - reach >= s[3] or out + reach <= s[1] or out - reach >= s[2]
			assert(apart, `biome {B.name}: ceiling hole {n} overlaps the sky patch`)
		end
		local f = Kit.frame(cfg, a, r, L.ceiling) * down
		round(m, "CeilingHoleRim", f, outer, outer, 0, CH.rim, look(C, "lipWall"), B)
		round(m, "CeilingHole", f, d, d, 0, CH.sky, look(C, "skyHole"), B)
	end
	Art.pivotBottom(m, Kit.frame(cfg, CH.list[1][1], CH.list[1][2], L.ceiling - CH.sky))
	m.Parent = parent
end

-- Sagging cheese strings under the crust, each with a moonglow lantern threaded on its low bar; a mouse climbs one.
-- Every part at +110 or higher (hung, thin allowed). Round 2: a string may carry the moon lamp instead (`scale`, `bottom`,
-- `paneDeep`, `vee`, `light`): a big lantern hung from two strings in a V, down to +104.5; under hangThin every part is
-- thin (6) or more across (asserted here; B9.cutRisks checks it again), its whole width outside bulbClear.
local function strings(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C, L, E = B.strings, ctx.colors, ctx.L, B.effects
	local ceil = L.ceiling - L.bottom
	for n, s in S.list do
		local f = Kit.frame(cfg, s.angle, s.ring, L.bottom)
		local m = Art.model(string.format("String_%03d", s.angle), "cheese_string", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- it hangs from the crust
		local k = s.scale or 1
		local bottom: number = s.bottom or S.lanternBottom
		local Ln = B.lantern
		local wide = k * math.max(Ln.base[1], Ln.cap[1])
		assert(bottom >= B.hangFloor, `biome {B.name}: string {n}'s lantern hangs under +{B.hangFloor}`)
		assert(s.ring - wide / 2 >= B.bulbClear, `biome {B.name}: string {n}'s lantern comes inside ring {B.bulbClear}`)
		if bottom < B.hangThin then
			local thinnest = k * math.min(Ln.base[1], Ln.body[1], s.paneDeep or Ln.pane[2])
			assert(thinnest >= B.drop.thin - 0.001, `biome {B.name}: string {n}'s lantern is {thinnest} across under +{B.hangThin}`)
			assert(bottom + k * (Ln.base[2] + Ln.body[2]) >= B.hangThin, `biome {B.name}: string {n}'s lantern's cap and hook must sit over +{B.hangThin}`)
		end
		local hook = lantern(m, f, 0, 0, bottom, B, C, k, s.paneDeep)
		local pts = if s.vee then { { -s.vee[1], s.vee[2] }, { 0, hook }, { s.vee[1], s.vee[2] } } else S.points
		for i = 1, #pts - 1 do
			local a, b = (f * CFrame.new(pts[i][1], pts[i][2], 0)).Position, (f * CFrame.new(pts[i + 1][1], pts[i + 1][2], 0)).Position
			bar(m, "CheeseString", a, b, S.thick, S.thick, look(C, "string"))
		end
		if n == S.climber.list then
			local top = mouse(m, f, S.climber.along, 0, S.climber.bottom, B, C)
			assert(top <= ceil, `biome {B.name}: the climbing mouse must stay under the ceiling`)
		end
		if s.light then
			local paneMid = bottom + k * (Ln.base[2] + Ln.paneLift + Ln.pane[3] / 2)
			lamp(cfg, B, ctx, (f * CFrame.new(0, paneMid, 0)).Position, s.light)
			emit(host(m, B, C, "LampGlintHost", (f * CFrame.new(0, paneMid, k * Ln.pane[1] / 2 + E.glint.out)).Position), B, ctx, "glint", "sparkle", "Front")
		end
		Art.pivotBottom(m, f * CFrame.new(0, bottom, 0))
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- flow

-- The Big Stretch: a studded puddle, three ropes of melted cheese to an hourglass waist and up into a studded lump on
-- the crust; every rope end inside the puddle, another rope or the slab (EdgeOK).
local function bigStretch(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C, L, E = B.bigStretch, ctx.colors, ctx.L, B.effects
	local f = Kit.frame(cfg, S.angle, S.ring, L.bottom)
	local m = Art.model("BigStretch", "big_stretch", B.name)
	m:SetAttribute("LF_AllowBury", true) -- its ropes run into the slab
	local P = S.puddle
	assert(within(B, P[4]), `biome {B.name}: the Big Stretch's puddle must stay under +1.3`)
	studs(span(m, "Puddle", f, P[1], P[2], P[3], P[4], P[5], P[6], look(C, "cliff")))
	local cheese = look(C, "string")
	local function at(p: any): Vector3
		return (f * CFrame.new(p[1], p[2], p[3])).Position
	end
	for _, r in S.ropes do
		local foot, waist, top = at(r[1]), at(r[2]), at(r[3])
		flag(bar(m, "Rope", foot, waist + (waist - foot).Unit * S.overlap, S.rope, S.rope, cheese), "EdgeOK")
		flag(bar(m, "Rope", top, waist + (waist - top).Unit * S.overlap, S.rope, S.rope, cheese), "EdgeOK")
	end
	for _, t in S.lump do
		studs(span(m, "Lump", f, t[1], t[2], t[3], t[4], t[5], t[6], look(C, t[7])))
	end
	for n, sx in { -1, 1 } do
		emit(host(m, B, C, `DripHost{n}`, (f * CFrame.new(sx * S.rope / 2, E.drip.up, 0)).Position), B, ctx, "drip", "sparkle", "Bottom")
	end
	Art.pivotBottom(m, f)
	m.Parent = parent
end

-- The floor: dimples (stepped rounds, flat paint) and five spots.
local function floor(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local Dm, C, L = B.dimples, ctx.colors, ctx.L
	local top = L.terraces[1].floor
	assert(within(B, top - L.bottom + Dm.thick), `biome {B.name}: the dimples must stay under +1.3`)
	local m = Art.model("Dimples", "dimples", B.name)
	local flat = CFrame.Angles(math.rad(-90), 0, 0) -- the round's +Z points up
	for _, d in Dm.list do
		round(m, "Dimple", Kit.frame(cfg, d[1], d[2], top) * flat, d[3], d[3], 0, Dm.thick, look(C, "dimple"), B)
	end
	Art.pivotBottom(m, Kit.frame(cfg, Dm.list[1][1], Dm.list[1][2], top))
	m.Parent = parent
	for _, s in B.floorSpots do
		spot(B, C, markers, `AnimalSpot_{s[1]}`, Kit.frame(cfg, s[2], s[3], top), "floor")
	end
end

-- The air: cheese crumbs drifting up, star twinkles on the break and under the sky patch.
local function air(cfg: any, B: any, ctx: any, parent: Instance)
	local E, C, L = B.effects, ctx.colors, ctx.L
	local m = Art.model("Air", "air", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- unseen hosts
	local Cr, Bt, Pt = E.crumbs, E.breakTwinkle, E.patchTwinkle
	for n, c in Cr.list do
		emit(host(m, B, C, `CrumbHost{n}`, Kit.at(cfg, c[1], Cr.ring, L.bottom + c[2])), B, ctx, "crumbs", "sparkle", "Top")
	end
	for n, t in Bt.list do
		emit(host(m, B, C, `TwinkleHost{n}`, Kit.at(cfg, t[1], Bt.ring, L.bottom + t[2])), B, ctx, "twinkle", "sparkle", "Front")
	end
	for n, t in Pt.list do
		emit(host(m, B, C, `PatchTwinkleHost{n}`, Kit.at(cfg, t[1], t[2], L.bottom + Pt.up)), B, ctx, "patch", "sparkle", "Bottom")
	end
	Art.pivotBottom(m, Kit.frame(cfg, Cr.list[1][1], Cr.ring, L.bottom))
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- checks

-- Dev check, prints nothing and changes nothing (spec v002 section 3). As B8.cutRisks, over Heroes, Props, Flow, Lights
-- and Floating:
--   the cut rule   a part that is not a ball or CutOK, under B.drop.thin across, spans a level's stop heights inside
--                  that level's dirt reach and is not wall-mounted;
--   the edge rule  a part whose top or bottom is between a level's first stop + minStep and its last stop + wallStuds
--                  inside that level's reach, more than B.drop.flat proud of the wall the dirt meets there, unless a
--                  ball, a cylinder, CutOK, EdgeOK, Foliage, Afloat (with drop.afloat), or Round with no face within
--                  drop.roundTilt degrees of level;
--   hung pieces    every part in Floating and every part with Hung: its lowest point under B.hangFloor, or under
--                  B.hangThin while under thin across and not a ball or CutOK.
-- Parts with Transparency 0.9 or more (hosts, bulbs) are skipped. `opts.cutOnly` leaves the edge rule out (B9.build's
-- assert).
function B9.cutRisks(root: Instance, cfg: any, opts: any?): { string }
	local B = cfg.B09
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

-- ---------------------------------------------------------------------------------------------------------- build

-- Returns the biome's folder and its marker folder (for World._Markers), not parented. B.heroesOnly builds the shell,
-- the landing, the lead and the hero only (a greybox for the views before the dressing).
function B9.build(cfg: any): (Folder, Folder)
	local B = cfg.B09
	checkWall(cfg, B) -- from the config alone, before anything is built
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
	wedge(cfg, B, ctx, heroes, markers)
	hotel(cfg, B, ctx, heroes, markers)
	if not B.heroesOnly then
		breakSide(cfg, B, ctx, props)
		wallPaint(cfg, B, ctx, props)
		skyPatch(cfg, B, ctx, float)
		ceilingHoles(cfg, B, ctx, float)
		strings(cfg, B, ctx, float)
		bigStretch(cfg, B, ctx, flow)
		floor(cfg, B, ctx, props, markers)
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
	-- the cut rule and the hung rule
	if B.assertCut then
		local found = B9.cutRisks(root, cfg, { cutOnly = true })
		assert(#found == 0, `biome {B.name}: {#found} cut or hung risks, first: {found[1]}`)
	end
	return root, Biome.markers(cfg, B, ctx)
end

return B9
