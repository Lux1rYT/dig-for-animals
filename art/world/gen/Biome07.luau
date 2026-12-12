--!strict
-- Biome 7, Upside Outback (BIOME_BIBLE.md; research/phase3/b07_upside_outback_spec_v002.md): the far side of the world,
-- upside down. Sunny bushland hangs from the ceiling; below it open sky, and the terraces are white clouds. Built for
-- the Shovel Drop's views (the fall, and the stop pose looking south at the animal). The shell, the landing and the
-- markers come from BiomeBuild (two terraces: the cloud deck at +0.4 and the cloud bank at +42.667, whose cliff on ring
-- 112 is the cloud wall, untiled; the sky on ring 160); this file dresses them:
--   the lead     the Topsy Windmill at 180, three sections: high (level I) the tower's root, braces, the stock tank
--                between the legs and a lamp globe under it; mid (level II) the platform on the I/II line, the head post,
--                the head and an 8-blade wheel (+40.75 to +85.75); low (level III) a warm sun shaft (an opaque core in a
--                see-through sleeve) from a glowing gap in the cloud deck up to the wheel's rim;
--   the heroes   the Bottle Tree (226) through all three levels with its own sun shaft; the Roof-Down Homestead (152)
--                and the ute (240) hung in level I; the Hanging Mesa (146), its rim on the I/II line; the sun and seven
--                flat cloud banks painted on the sky;
--   the walls    the cloud wall (ring 112): billows painted 0.4 proud, a darker column behind each sun shaft, an alcove;
--   the floors   puff clusters on the cloud bank, flat shadows on the cloud deck (kit models, Biome.groups);
--   the land     gum clumps, fences with budgies, a drum mailbox, the red-earth track, the windmill's pipe, tufts.
-- The Shovel Drop's rules (spec v002 section 3; ConfigB07's header): the cut rule, rule 1 and rule 2 as biome 6, with
-- the world session's ruling of 2026-12-08 for parts marked Round (the wheel): rule 2 passes them when none of their
-- faces lies within drop.roundTilt degrees of level. B7.cutRisks lists what breaks the rules. Attributes it reads:
-- CutOK, EdgeOK, Hung, Across, Round, Sleeve (the shafts' see-through sleeves, out of the checks).
-- Frames as Biome06: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z toward the pit;
-- frames here sit at the band's bottom, so their Y is band studs. Every model pivots at its lowest point
-- (Art.pivotBottom), hung ones included (critique v001 B1).
-- Every stud and colour comes from WorldConfig.B07 (ConfigB07.luau), WorldConfig.Shared and the bible's palette.
-- Placement fractions of a part's own size (halves) stay in code; every other stud comes from the config.
-- Nothing moves by script: the wheel is still; motes, glints, leaves and wisps are particles.
-- Status: written 2026-12-08 from spec v002; reviewed, not run (no Luau compiler on this PC; Studio not opened).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B7 = {}

local NEON = Enum.Material.Neon
local UP = Vector3.yAxis
local TAN = math.tan(math.rad(22.5)) -- an octagon's box: D long, D x TAN wide
local GLOWING = { glowNeon = true, sunEdge = true, horizonGlow = true, sunNeon = true, sunCore = true, shaftGlow = true } -- Neon keys
local NAME = "Upside Outback"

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

-- The same octagon standing in the X-Y plane of `f` (facing +Z, toward the pit on a wall frame), from z0 to z1.
local function disc(parent: Instance, name: string, f: CFrame, d: number, z0: number, z1: number, lk: any): { Part }
	assert(z1 > z0, `biome {NAME}: disc '{name}' has no depth`)
	local made: { Part } = {}
	for k = 0, 3 do
		local p = Kit.box(parent, name, Vector3.new(d, d * TAN, z1 - z0), f * CFrame.new(0, 0, (z0 + z1) / 2) * CFrame.Angles(0, 0, math.rad(45 * k)), lk)
		p:SetAttribute("Across", d)
		table.insert(made, p)
	end
	return made
end

-- The frame on flat j (0 to 7) of an octagon on `f`'s Y axis: flat j faces 45 j degrees from `f`'s +X toward its +Z
-- (flat 2 faces +Z). The frame's +Z points out of the flat, its +X runs along it, its origin is on the flat.
local function flatOf(f: CFrame, j: number, apothem: number): CFrame
	return f * CFrame.Angles(0, math.rad(90 - 45 * j), 0) * CFrame.new(0, 0, apothem)
end

-- A square bar `w` across from world point a to world point b, its square side kept square to `side`.
local function between(parent: Instance, name: string, a: Vector3, b: Vector3, w: number, side: Vector3, lk: any): Part
	local y = (b - a).Unit
	local x = (side - y * side:Dot(y)).Unit
	return Kit.box(parent, name, Vector3.new(w, (b - a).Magnitude, w), CFrame.fromMatrix((a + b) / 2, x, y), lk)
end

-- A level bar from world point a to world point b (at one height), `w` wide and `h` tall.
local function bar(parent: Instance, name: string, a: Vector3, b: Vector3, w: number, h: number, lk: any): Part
	return Kit.box(parent, name, Vector3.new(w, h, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), lk)
end

-- Marks a part or a list of parts with an attribute; returns what it was given.
local function mark(x: any, name: string, value: any): any
	local list = if typeof(x) == "Instance" then { x } else x
	for _, p in list do
		p:SetAttribute(name, value)
	end
	return x
end

-- Round rows (ConfigB07's header) into `parent`, standing on the frame `base`.
local function rows(parent: Instance, base: CFrame, list: { any }, C: any): { BasePart }
	local made: { BasePart } = {}
	for _, r in list do
		local name: string, shape: string, a: number, b: number, c: number = r[1], r[2], r[3], r[4], r[5]
		local x: number, y: number, z: number, key: string = r[6], r[7], r[8], r[9]
		assert(shape == "box", `biome {NAME}: row '{name}' has no shape '{shape}'`)
		table.insert(made, Kit.box(parent, name, Vector3.new(a, b, c), base * CFrame.new(x, y + b / 2, z), look(C, key)))
	end
	return made
end

-- ReplicatedStorage.WorldKit.UpsideOutback: the floor models Biome.groups clones.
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

-- A wall piece `width` wide at `angle` (`along` further on) must stay on one flat side.
local function fits(cfg: any, B: any, angle: number, ring: number, width: number, what: string, along: number?)
	local _, at = sideOf(cfg, angle, ring)
	assert(math.abs(at + (along or 0)) + width / 2 <= Kit.halfSide(cfg, ring) - B.wallMargin + 0.001, `biome {B.name}: {what} at {angle} degrees crosses a corner of the ring {ring}`)
end

-- The same for pieces from x0 to x1 along a side, measured from the side's middle.
local function fitsSpan(cfg: any, B: any, ring: number, x0: number, x1: number, what: string)
	assert(math.max(math.abs(x0), math.abs(x1)) <= Kit.halfSide(cfg, ring) - B.wallMargin + 0.001, `biome {B.name}: {what} crosses a corner of the ring {ring}`)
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

-- A landmark light from its spec { name, at, range, brightness, color }; its bulb is unseen.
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

-- A budgie hanging upside down, its feet at the world point `top` (under a rail).
local function budgie(parent: Instance, B: any, C: any, top: Vector3)
	local Bg = B.ceiling.budgie
	Kit.box(parent, "Budgie", Bg.body, CFrame.new(top - Vector3.new(0, Bg.body.Y / 2, 0)), look(C, "pop"))
	Kit.box(parent, "BudgieHead", Vector3.new(Bg.head, Bg.head, Bg.head), CFrame.new(top - Vector3.new(0, Bg.body.Y + Bg.head / 2, 0)), look(C, "cap"))
end

-- ---------------------------------------------------------------------------------------------------------- the lead

local function lead(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local T, C, L, D = B.lead, ctx.colors, ctx.L, B.drop
	local ceil = L.ceiling - L.bottom
	local frame = Kit.frame(cfg, T.angle, T.ring, L.bottom)
	local m = Art.model("TopsyWindmill", "topsy_windmill", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- it hangs from the land overhead
	local function at(a: number, u: number, i: number): Vector3
		return (frame * CFrame.new(a, u, i)).Position
	end
	local section = "high"
	local function part(x: any): any -- every part: Element and Section
		mark(x, "Element", "lead")
		return mark(x, "Section", section)
	end
	local W = T.tower
	local tower = look(C, "tower")

	-- High: footing plates, legs, foot plates, braces, the stock tank and the globe (only the tank and the globe Hung:
	-- the legs reach the platform; critique v001 minor 4)
	local Lg = W.legs
	local function offset(y: number): number -- the legs' centres (+-offset along and in) at height y
		return Lg.foot + (Lg.root - Lg.foot) * (y - Lg.footY) / (Lg.rootY - Lg.footY)
	end
	local Fp, Pl = W.footPlate, W.plates
	for _, sa in { -1, 1 } do
		for _, si in { -1, 1 } do
			part(Kit.box(m, "FootingPlate", Pl.size, frame * CFrame.new(sa * Lg.root, ceil - Pl.size.Y / 2, si * Lg.root), tower))
			part(between(m, "Leg", at(sa * Lg.foot, Lg.footY, si * Lg.foot), at(sa * Lg.root, Lg.rootY, si * Lg.root), Lg.width, frame.RightVector, tower))
			local h = Fp.size / 2
			part(span(m, "FootPlate", frame, sa * Lg.foot - h, sa * Lg.foot + h, Fp.bottom, Fp.top, si * Lg.foot - h, si * Lg.foot + h, tower))
		end
	end
	local Br = W.braceRing
	local o = offset((Br.bottom + Br.top) / 2)
	local hb = Br.size / 2
	for _, s in { -1, 1 } do
		part(span(m, "Brace", frame, -o, o, Br.bottom, Br.top, s * o - hb, s * o + hb, tower)) -- front and back
		part(span(m, "Brace", frame, s * o - hb, s * o + hb, Br.bottom, Br.top, -o, o, tower)) -- east and west
	end
	local Xb = W.xBraces
	local o0, o1 = offset(Xb.bottom), offset(Xb.top)
	for _, s in { -1, 1 } do
		for _, d in { -1, 1 } do
			part(between(m, "XBrace", at(-d * o0, Xb.bottom, s * o0), at(d * o1, Xb.top, s * o1), Xb.size, frame.LookVector, tower))
			part(between(m, "XBrace", at(s * o0, Xb.bottom, -d * o0), at(s * o1, Xb.top, d * o1), Xb.size, frame.RightVector, tower))
		end
	end
	local Tk = T.tank
	local tank = look(C, "tank")
	part(mark(octagon(m, "Tank", frame, Tk.across, Tk.bottom, Tk.top, tank), "Hung", true))
	part(mark(octagon(m, "TankLid", frame, Tk.lid.across, Tk.lid.bottom, Tk.bottom, look(C, "tankLid")), "Hung", true))
	part(mark(octagon(m, "TankBand", frame, Tk.band.across, Tk.band.bottom, Tk.band.top, look(C, "tankBand")), "Hung", true))
	local St, Lp = Tk.strip, Tk.lamp
	for j = 0, 7 do
		local f = flatOf(frame, j, Tk.across / 2)
		part(mark(mark(span(m, "Corrugation", f, -St.width / 2, St.width / 2, Tk.bottom, Tk.top, 0, St.proud, look(C, "tankLid")), "CutOK", true), "Hung", true))
	end
	part(mark(mark(span(m, "TankLamp", flatOf(frame, 2, Tk.across / 2), -Lp.width / 2, Lp.width / 2, Lp.bottom, Lp.top, St.proud, St.proud + Lp.proud, look(C, "glowNeon")), "CutOK", true), "Hung", true))
	part(mark(ball(m, "Globe", at(0, T.globe.centre, 0), T.globe.size, look(C, "glowNeon")), "Hung", true))

	-- Middle: the platform on the I/II line, the head post with its ladder, the head and the wheel
	section = "mid"
	local Dk, R = W.deck, W.rails
	part(span(m, "Deck", frame, -Dk.along, Dk.along, Dk.bottom, Dk.top, -Dk.inn, Dk.inn, tower))
	local hp = R.post / 2
	for _, p in { { -1, -1 }, { 0, -1 }, { 1, -1 }, { -1, 0 }, { 1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 } } do
		local x, z = p[1] * R.along, p[2] * R.inn
		part(span(m, "RailPost", frame, x - hp, x + hp, Dk.top, R.top, z - hp, z + hp, tower))
	end
	local hr = R.bar / 2
	for _, s in { -1, 1 } do
		part(span(m, "RailBar", frame, -R.along - hr, R.along + hr, R.top - R.bar, R.top, s * R.inn - hr, s * R.inn + hr, tower))
		part(span(m, "RailBar", frame, s * R.along - hr, s * R.along + hr, R.top - R.bar, R.top, -R.inn + hr, R.inn - hr, tower))
	end
	local Lm = W.lamp
	local hl = Lm.size / 2
	part(span(m, "PlatformLamp", frame, Lm.at[1] - hl, Lm.at[1] + hl, Dk.top, Dk.top + Lm.size, Lm.at[2] - hl, Lm.at[2] + hl, look(C, "glowNeon")))
	assert(Dk.top + Lm.size <= R.top + 0.001 and R.top <= D.stops[3][1] + 0.001, `biome {B.name}: the platform must end by the lowest level I stop`)
	local Po = W.post
	part(mark(span(m, "HeadPost", frame, -Po.size / 2, Po.size / 2, Po.bottom, Po.top, Po.inn - Po.size / 2, Po.inn + Po.size / 2, tower), "EdgeOK", true)) -- its foot is inside the head
	local Ld = W.ladder
	local face = Po.inn + Po.size / 2
	local white = look(C, "tip")
	for _, s in { -1, 1 } do
		part(mark(span(m, "LadderRail", frame, s * Ld.railAlong - Ld.rail / 2, s * Ld.railAlong + Ld.rail / 2, Ld.bottom, Po.top, face, face + Ld.proud, white), "CutOK", true))
	end
	local y = Ld.bottom + Ld.every
	while y < Po.top - Ld.every / 2 do
		part(mark(span(m, "LadderRung", frame, -Ld.rung / 2, Ld.rung / 2, y - Ld.rungHeight / 2, y + Ld.rungHeight / 2, face, face + Ld.proud, white), "CutOK", true))
		y += Ld.every
	end
	local Wh, Hd = T.wheel, W.head
	local head = Kit.box(m, "Head", Vector3.new(Hd.length, Hd.across, Hd.across), frame * CFrame.new(0, Wh.hub, (Hd.inFrom + Hd.inTo) / 2) * CFrame.Angles(0, math.rad(90), 0), tower)
	head.Shape = Enum.PartType.Cylinder -- its axis is its X: along the axle (in)
	head.Size = Vector3.new(Hd.length, Hd.across, Hd.across) -- again after the shape, as Kit.cylinder sets them
	part(mark(head, "Round", true))
	-- the wheel: 8 blades (green, white tips), a 12-piece rim (dark green), a white hub; every piece Round
	local wf = frame * CFrame.new(0, Wh.hub, Wh.centreIn)
	local green, rimLook = look(C, "wheel"), look(C, "rim")
	for k = 0, Wh.blades - 1 do
		local r = wf * CFrame.Angles(0, 0, math.rad(Wh.bladeStart + 360 * k / Wh.blades))
		part(mark(Kit.box(m, "Blade", Vector3.new(Wh.tipFrom - Wh.bladeFrom, Wh.bladeWidth, Wh.depth), r * CFrame.new((Wh.bladeFrom + Wh.tipFrom) / 2, 0, 0), green), "Round", true))
		part(mark(Kit.box(m, "BladeTip", Vector3.new(Wh.tipTo - Wh.tipFrom, Wh.bladeWidth, Wh.depth), r * CFrame.new((Wh.tipFrom + Wh.tipTo) / 2, 0, 0), white), "Round", true))
	end
	local chord = 2 * Wh.outer * math.tan(math.pi / Wh.rimPieces)
	for k = 0, Wh.rimPieces - 1 do
		local phi = 360 * k / Wh.rimPieces
		local t = if math.abs(phi - 90) < 0.01 then Wh.rimTop elseif math.abs(phi - 270) < 0.01 then Wh.rimBottom else Wh.rim
		local p = Kit.box(m, "Rim", Vector3.new(t, chord, Wh.depth), wf * CFrame.Angles(0, 0, math.rad(phi)) * CFrame.new(Wh.outer - t / 2, 0, 0), rimLook)
		part(mark(p, "Round", true))
		if math.abs(math.sin(math.rad(phi))) < 0.01 then
			p:SetAttribute("EdgeOK", true) -- an upright piece: its level ends are inside the pieces either side
		end
	end
	part(ball(m, "Hub", (wf * CFrame.new(0, 0, Wh.depth / 2)).Position, Wh.hubSize, look(C, "hubWhite")))
	-- the wheel's top and bottom in the windows (spec v002 3.5): the top piece wholly in +83.3 to +86.333, the bottom
	-- piece's top flush with the deepest level II stop and its bottom over level III's band
	local top, bottom = Wh.hub + Wh.outer, Wh.hub - Wh.outer
	assert(top - Wh.rimTop >= D.edges[2][2] + D.wallStuds - 0.01 and top <= D.stops[3][1] + 0.001, `biome {B.name}: the wheel's top piece must sit in the I/II window`)
	assert(bottom >= D.edges[1][2] + D.wallStuds - 0.01 and bottom + Wh.rimBottom <= D.stops[2][1] + D.minStep, `biome {B.name}: the wheel's bottom piece must sit in the II/III window`)

	-- Low: the sun shaft (an opaque core, a see-through sleeve) from the cloud deck to the wheel's bottom piece, its gap
	section = "low"
	local Sf, G = T.shaft, T.gap
	local leadCore = mark(span(m, "SunShaftCore", frame, -Sf.core / 2, Sf.core / 2, Sf.bottom, bottom, Sf.inn - Sf.core / 2, Sf.inn + Sf.core / 2, look(C, "sunCore")), "EdgeOK", true) -- its top meets the rim
	leadCore:SetAttribute("CutOK", true) -- design pass: a thin bright filament now (the dirt cuts a strip)
	part(leadCore)
	local sleeve = span(m, "SunShaft", frame, -Sf.sleeve[1] / 2, Sf.sleeve[1] / 2, Sf.bottom, bottom, Sf.inn - Sf.sleeve[2] / 2, Sf.inn + Sf.sleeve[2] / 2, look(C, "shaftGlow"))
	sleeve.Transparency = Sf.transparency
	part(mark(sleeve, "Sleeve", true))
	part(span(m, "SunGap", frame, -G.along / 2, G.along / 2, Sf.bottom, Sf.bottom + G.height, Sf.inn - G.inn / 2, Sf.inn + G.inn / 2, look(C, "sunCore")))

	for _, l in T.lights do
		lamp(ctx, at(l.at[1], l.at[2], l.at[3]), l)
	end
	local E = B.effects
	local front = Sf.inn + Sf.sleeve[2] / 2
	emit(host(m, B, C, "MoteHost", at(0, E.shaftMotes.up, front + E.shaftMotes.out)), B, ctx, "shaftMotes", "sparkle", "Top")
	emit(host(m, B, C, "GlintHost", at(0, E.shaftGlints.up, front + E.shaftGlints.out)), B, ctx, "shaftGlints", "sparkle", "Top")
	emit(host(m, B, C, "HubGlintHost", at(0, Wh.hub, Wh.centreIn + Wh.depth / 2 + Wh.hubSize / 2 + E.hubGlint.out)), B, ctx, "hubGlint", "sparkle", "Front")
	spot(B, C, markers, "AnimalSpot_WindmillDeck", frame * CFrame.new(T.deckSpot[1], Dk.top, T.deckSpot[2]), "windmill")
	Art.pivotBottom(m, frame)
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- heroes

-- The Bottle Tree: octagon trunk from the ground down, a crown of balls, its own sun shaft.
local function tree(cfg: any, B: any, ctx: any, parent: Instance)
	local Tr, C, L = B.tree, ctx.colors, ctx.L
	local frame = Kit.frame(cfg, Tr.angle, Tr.ring, L.bottom)
	local m = Art.model("BottleTree", "bottle_tree", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- it hangs from the land
	local bark = look(C, "bark")
	for _, t in Tr.trunk do
		local o = octagon(m, "Trunk", frame, t[1], t[2], t[3], bark)
		if t[4] == true then
			mark(o, "EdgeOK", true) -- the neck: its bottom is inside the big crown ball
		end
	end
	for k, b in Tr.crown do
		if Tr.crownStuds then -- last pass: a level studded box (Plastic, Studs on every face), Foliage
			local c = Kit.box(m, "Crown", Vector3.new(b[1], b[1], b[1]) * 0.8, frame * CFrame.new(b[2], b[3], b[4]), { color = C[b[5]], material = Enum.Material.Plastic })
			for _, f in { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" } do
				(c :: any)[f] = Enum.SurfaceType.Studs
			end
			c:SetAttribute("Foliage", true)
		elseif Tr.crownVoxel then -- design pass: a cube turned 45 degrees about the along axis, each a different yaw (Round)
			local cf = frame * CFrame.new(b[2], b[3], b[4]) * CFrame.Angles(0, math.rad((k * 37) % 90), 0) * CFrame.Angles(math.rad(45), 0, 0)
			local c = Kit.box(m, "Crown", Vector3.new(b[1], b[1], b[1]) * 0.8, cf, look(C, b[5]))
			c:SetAttribute("Round", true)
		else
			ball(m, "Crown", (frame * CFrame.new(b[2], b[3], b[4])).Position, b[1], look(C, b[5]))
		end
	end
	local S = Tr.shaft
	flag(flag(span(m, "SunShaftCore", frame, -S.core / 2, S.core / 2, S.bottom, S.coreTop, -S.core / 2, S.core / 2, look(C, "sunCore")), "EdgeOK"), "CutOK") -- its top inside the two low balls; design pass: thin, CutOK
	local sleeve = span(m, "SunShaft", frame, -S.sleeve / 2, S.sleeve / 2, S.bottom, S.sleeveTop, -S.sleeve / 2, S.sleeve / 2, look(C, "shaftGlow"))
	sleeve.Transparency = S.transparency
	flag(sleeve, "Sleeve")
	span(m, "SunGap", frame, -S.gap / 2, S.gap / 2, S.bottom, S.bottom + S.gapHeight, -S.gap / 2, S.gap / 2, look(C, "sunCore"))
	for _, l in Tr.lights do
		lamp(ctx, (frame * CFrame.new(l.at[1], l.at[2], l.at[3])).Position, l)
	end
	local E = B.effects
	emit(host(m, B, C, "MoteHost", (frame * CFrame.new(0, E.shaftMotes.up, S.sleeve / 2 + E.shaftMotes.out)).Position), B, ctx, "shaftMotes", "sparkle", "Top")
	emit(host(m, B, C, "GlintHost", (frame * CFrame.new(0, E.shaftGlints.up, S.sleeve / 2 + E.shaftGlints.out)).Position), B, ctx, "shaftGlints", "sparkle", "Top")
	Art.pivotBottom(m, frame)
	atomic(B, m)
	m.Parent = parent
end

-- The Roof-Down Homestead: stumps into the ground, the deck, white walls, the veranda, the roof stepped down, a
-- chimney, the rainwater tank on its out side, lamps, budgies on the rail. Every part Hung.
local function homestead(cfg: any, B: any, ctx: any, parent: Instance)
	local Hs, C, L = B.homestead, ctx.colors, ctx.L
	local ceil = L.ceiling - L.bottom
	local f = Kit.frame(cfg, Hs.angle, Hs.ring, L.bottom)
	local m = Art.model("RoofDownHomestead", "roof_down_homestead", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- it hangs from the land
	local function box(name: string, x0: number, x1: number, y0: number, y1: number, z0: number, z1: number, key: string): Part
		return span(m, name, f, x0, x1, y0, y1, z0, z1, look(C, key))
	end
	local Su, Dk, Wa = Hs.stumps, Hs.deck, Hs.walls
	for _, s in Su.at do
		box("Stump", s[1] - Su.size / 2, s[1] + Su.size / 2, Su.bottom, ceil, s[2] - Su.size / 2, s[2] + Su.size / 2, "tower")
	end
	box("Deck", -Dk.along, Dk.along, Dk.bottom, Dk.top, -Dk.inn, Dk.inn, "veranda")
	box("Walls", -Wa.along, Wa.along, Wa.bottom, Wa.top, -Wa.inn, Wa.inn, "hubWhite")
	local Wi, Dr = Hs.windows, Hs.door
	for _, x in Wi.front do
		box("Window", x - Wi.width / 2, x + Wi.width / 2, Wi.bottom, Wi.top, Wa.inn, Wa.inn + Wi.proud, "trimGreen")
	end
	for _, s in { -1, 1 } do
		local x0 = if s > 0 then Wa.along else -Wa.along - Wi.proud
		box("Window", x0, x0 + Wi.proud, Wi.bottom, Wi.top, Wi.side - Wi.width / 2, Wi.side + Wi.width / 2, "trimGreen")
	end
	box("Door", -Dr.width / 2, Dr.width / 2, Dr.bottom, Dr.top, Wa.inn, Wa.inn + Wi.proud, "trimGreen")
	local Ps = Hs.posts
	for _, p in Ps.at do
		box("VerandaPost", p[1] - Ps.size / 2, p[1] + Ps.size / 2, Ps.bottom, Dk.bottom, p[2] - Ps.size / 2, p[2] + Ps.size / 2, "hubWhite")
	end
	-- the rail: the front from the corner posts to the door posts, and the two sides
	local Rl = Hs.rail
	local hr = Rl.size / 2
	local fz = Ps.at[3][2] -- the front posts' line
	box("Rail", Ps.at[3][1], Ps.at[4][1], Rl.y - hr, Rl.y + hr, fz - hr, fz + hr, "trimGreen")
	box("Rail", Ps.at[5][1], Ps.at[6][1], Rl.y - hr, Rl.y + hr, fz - hr, fz + hr, "trimGreen")
	for _, s in { -1, 1 } do
		local x = s * Ps.at[2][1]
		box("Rail", x - hr, x + hr, Rl.y - hr, Rl.y + hr, Ps.at[2][2], fz, "trimGreen")
	end
	local Vr = Hs.verandaRoof
	box("VerandaRoof", -Vr.along, Vr.along, Vr.bottom, Vr.top, -Vr.inn, Vr.inn, "roof")
	for _, r in Hs.roof do
		box("Roof", -r[1] / 2, r[1] / 2, r[3], r[4], -r[2] / 2, r[2] / 2, "roof")
	end
	local Ch = Hs.chimney
	box("Chimney", Ch.along - Ch.size / 2, Ch.along + Ch.size / 2, Ch.bottom, Ch.top, Ch.inn - Ch.size / 2, Ch.inn + Ch.size / 2, "tower")
	local Rt = Hs.rainTank
	local tf = f * CFrame.new(0, 0, Rt.inn)
	octagon(m, "RainTank", tf, Rt.across, Rt.bottom, Rt.top, look(C, "tank"))
	octagon(m, "RainTankCone", tf, Rt.cone, Rt.coneBottom, Rt.bottom, look(C, "roof"))
	local La = Hs.lamps
	for _, p in La.at do
		ball(m, "VerandaLamp", (f * CFrame.new(p[1], La.y, p[2])).Position, La.size, look(C, "glowNeon"))
	end
	for _, x in Hs.budgies do
		budgie(m, B, C, (f * CFrame.new(x, Rl.y - hr, fz)).Position)
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d:SetAttribute("Hung", true)
		end
	end
	lamp(ctx, (f * CFrame.new(Hs.light.at[1], Hs.light.at[2], Hs.light.at[3])).Position, Hs.light)
	Art.pivotBottom(m, f)
	atomic(B, m)
	m.Parent = parent
end

-- The Hanging Mesa: a flat-topped hill turned over, sandstone (tiled) with red-earth runnels, a pale rim on the I/II
-- line and a lamp ball in it.
local function mesa(cfg: any, B: any, ctx: any, parent: Instance)
	local Ms, C, L = B.mesa, ctx.colors, ctx.L
	local f = Kit.frame(cfg, Ms.angle, Ms.ring, L.bottom)
	local m = Art.model("HangingMesa", "hanging_mesa", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- it hangs from the land
	local Rm, Bd, So = Ms.rim, Ms.body, Ms.shoulder
	span(m, "Rim", f, -Rm.along, Rm.along, Rm.bottom, Rm.top, -Rm.inn, Rm.inn, look(C, "mesaRim"))
	local stone = look(C, "cliff")
	for _, p in { span(m, "Body", f, -Bd.along, Bd.along, Rm.top, Bd.top, -Bd.inn, Bd.inn, stone), span(m, "Shoulder", f, -So.along, So.along, Bd.top, So.top, -So.inn, So.inn, stone) } do
		for _, face in { "Back", "Left", "Right" } do -- the pit-facing face (+Z) and the two sides
			Art.tileWall(cfg, p, face, false)
		end
	end
	local Rn = Ms.runnels
	local earth = look(C, "track")
	local hw = Rn.width / 2
	for _, x in Rn.front do
		flag(span(m, "Runnel", f, x - hw, x + hw, Rm.top, Bd.top, Bd.inn, Bd.inn + Rn.proud, earth), "CutOK")
	end
	for _, s in { -1, 1 } do
		local x0 = if s > 0 then Bd.along else -Bd.along - Rn.proud
		for _, z in Rn.side do
			flag(span(m, "Runnel", f, x0, x0 + Rn.proud, Rm.top, Bd.top, z - hw, z + hw, earth), "CutOK")
		end
	end
	ball(m, "Lamp", (f * CFrame.new(0, Rm.bottom, 0)).Position, Ms.lamp, look(C, "glowNeon"))
	lamp(ctx, (f * CFrame.new(Ms.light.at[1], Ms.light.at[2], Ms.light.at[3])).Position, Ms.light)
	Art.pivotBottom(m, f)
	m.Parent = parent
end

-- The upside-down ute, nose toward the pit: tyres on the ground overhead, body, stripe, cab, glass, tray, headlights.
-- Every part Hung.
local function ute(cfg: any, B: any, ctx: any, parent: Instance)
	local U, C, L = B.ute, ctx.colors, ctx.L
	local f = Kit.frame(cfg, U.angle, U.ring, L.bottom)
	local m = Art.model("Ute", "upside_down_ute", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- it hangs from the land
	local Ty, Bo, Sr, Cb, Gl, Tr, Hl = U.tyres, U.body, U.stripe, U.cab, U.glass, U.tray, U.headlights
	for _, p in Ty.at do
		Kit.box(m, "Tyre", Ty.size, f * CFrame.new(p[1], Ty.bottom + Ty.size.Y / 2, p[2]), look(C, "tyre"))
	end
	span(m, "Body", f, -Bo.along, Bo.along, Bo.bottom, Bo.top, Bo.inFrom, Bo.inTo, look(C, "ute"))
	for _, s in { -1, 1 } do
		local x0 = if s > 0 then Bo.along else -Bo.along - Sr.proud
		span(m, "Stripe", f, x0, x0 + Sr.proud, Sr.bottom, Sr.top, Bo.inFrom, Bo.inTo, look(C, "tip"))
	end
	span(m, "Cab", f, -Bo.along, Bo.along, Cb.bottom, Cb.top, Cb.inFrom, Cb.inTo, look(C, "ute"))
	local glass = look(C, "uteGlass")
	flag(span(m, "Windscreen", f, -Gl.front, Gl.front, Gl.bottom, Gl.top, Cb.inTo, Cb.inTo + Gl.proud, glass), "CutOK")
	for _, s in { -1, 1 } do
		local x0 = if s > 0 then Bo.along else -Bo.along - Gl.proud
		flag(span(m, "SideWindow", f, x0, x0 + Gl.proud, Gl.bottom, Gl.top, Gl.sideFrom, Gl.sideTo, glass), "CutOK")
	end
	local tb = Tr.bar
	for _, s in { -1, 1 } do
		span(m, "TrayRim", f, s * Bo.along - tb / 2, s * Bo.along + tb / 2, Tr.bottom, Tr.top, Bo.inFrom, Cb.inFrom, look(C, "ute"))
	end
	span(m, "TrayRim", f, -Bo.along + tb / 2, Bo.along - tb / 2, Tr.bottom, Tr.top, Bo.inFrom, Bo.inFrom + tb, look(C, "ute"))
	for _, x in Hl.at do
		flag(span(m, "Headlight", f, x - Hl.width / 2, x + Hl.width / 2, Hl.bottom, Hl.top, Bo.inTo, Bo.inTo + Hl.proud, look(C, "glowNeon")), "CutOK")
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d:SetAttribute("Hung", true)
		end
	end
	Art.pivotBottom(m, f)
	m.Parent = parent
end

-- The sun (a Neon disc in a plain ring) and the flat cloud banks on the sky (ring 160): flat paint.
local function sky(cfg: any, B: any, ctx: any, parent: Instance)
	local Sn, C, L = B.sun, ctx.colors, ctx.L
	local ring = B.backdrop.ring
	fits(cfg, B, Sn.side, ring, Sn.ring, "the sun's ring")
	local f = Biome.onWall(cfg, Sn.side, ring, 0, L.bottom + Sn.centre)
	local m = Art.model("Sun", "sky_sun", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- painted on the sky
	disc(m, "SunRing", f, Sn.ring, 0, Sn.ringProud, look(C, "sunRing"))
	disc(m, "SunDisc", f, Sn.disc, 0, Sn.discProud, look(C, "sunNeon"))
	for _, s in { -1, 1 } do
		emit(host(m, B, C, "GlitterHost", Kit.at(cfg, Sn.side, Sn.glitter.ring, L.bottom + Sn.centre, s * Sn.glitter.along)), B, ctx, "sunGlitter", "sparkle", "Front")
	end
	Art.pivotBottom(m, f)
	m.Parent = parent
	local Sc = B.skyClouds
	local wide = Sc.blocks[1][1]
	for n, c in Sc.list do
		fits(cfg, B, c[1], ring, wide, `sky cloud {n}`)
		local cf = Biome.onWall(cfg, c[1], ring, 0, L.bottom)
		local cm = Art.model(`SkyCloud{n}`, "sky_cloud", B.name)
		cm:SetAttribute("LF_AllowFloat", true) -- painted on the sky
		local y: number = c[2]
		span(cm, "CloudShade", cf, -wide / 2, wide / 2, y - Sc.shade, y, 0, Sc.proud, look(C, "cloudShade"))
		for _, b in Sc.blocks do
			span(cm, "Cloud", cf, -b[1] / 2, b[1] / 2, y, y + b[2], 0, Sc.proud, look(C, "cloud"))
			y += b[2]
		end
		Art.pivotBottom(cm, cf)
		cm.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- walls

-- The cloud wall (terrace 2's cliff, untiled by BiomeBuild): per side two stepped billows painted 0.4 proud, or the
-- darker backing column behind a sun shaft (0.6 proud). One model per side.
local function cloudWall(cfg: any, B: any, ctx: any, parent: Instance)
	local Cw, C, L = B.cloudWall, ctx.colors, ctx.L
	local T2 = L.terraces[2]
	local ring = T2.inner
	local foot = L.terraces[1].floor - L.bottom
	local cliffTop = T2.floor - L.bottom - cfg.Shared.capThickness
	local backing: { [number]: boolean } = {}
	for _, s in Cw.backing.sides do
		backing[s] = true
	end
	local alcoveSides: { [number]: boolean } = {}
	for _, a in B.alcoves do
		local s = sideOf(cfg, a[2], ring)
		alcoveSides[s] = true
	end
	local deep, shade = look(C, Cw.baseColor or "cloudDeep"), look(C, Cw.color or "cloudShade")
	local backLook = look(C, Cw.backing.color or "cloudDeep") -- fix round 1
	local steps = 0
	for _, st in Cw.steps do
		steps += st[2]
	end
	for i = 0, cfg.PIT_SIDES - 1 do
		local side = Kit.sideAngle(cfg, i)
		local m = Art.model(string.format("CloudWall_%03d", side), "cloud_wall", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- on its wall
		m:SetAttribute("LF_AllowBury", true) -- under the cloud bank's lip: the audit's ray from above meets the lip first
		local face = Biome.onWall(cfg, side, ring, 0, L.bottom)
		if backing[side] then
			local w = Cw.backing.width
			fitsSpan(cfg, B, ring, -w / 2, w / 2, `the cloud wall's backing at {side}`)
			span(m, "Backing", face, -w / 2, w / 2, foot, cliffTop, 0, Cw.backing.proud, backLook)
		else
			local rng = Random.new(B.seed + i)
			local pair = if alcoveSides[side] then Cw.alcoveHeights else Cw.heights[rng:NextInteger(1, #Cw.heights)]
			for _, y0 in pair do
				local x = rng:NextNumber(-Cw.along, Cw.along)
				local hw = Cw.base[1] / 2
				fitsSpan(cfg, B, ring, x - hw, x + hw, `a billow at {side}`)
				assert(y0 >= foot and y0 + Cw.base[2] + steps <= cliffTop, `biome {B.name}: a billow at {side} leaves the cloud wall`)
				span(m, "BillowBase", face, x - hw, x + hw, y0, y0 + Cw.base[2], 0, Cw.proud, deep)
				local y = y0 + Cw.base[2]
				for _, st in Cw.steps do
					span(m, "Billow", face, x - st[1] / 2, x + st[1] / 2, y, y + st[2], 0, Cw.proud, shade)
					y += st[2]
				end
			end
		end
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
end

-- The animal spots: the alcove on the cloud wall, the pads on the cloud deck and the cloud bank (the windmill's deck
-- spot comes with the lead): 9 in all.
local function animalSpots(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local C, L = ctx.colors, ctx.L
	for n, a in B.alcoves do
		local t = L.terraces[a[1]] -- alcoves = { { terrace, angle } }: the terrace whose cliff carries it
		fits(cfg, B, a[2], t.inner, B.alcove.ledge.X, `alcove {n}`)
		Biome.alcove(B, ctx, parent, markers, n, Biome.onWall(cfg, a[2], t.inner, 0, L.bottom + B.alcoveLedge))
	end
	for _, s in B.spots do
		spot(B, C, markers, `AnimalSpot_{s.name}`, Kit.frame(cfg, s.angle, s.ring, L.terraces[s.floor].floor), if s.floor == 2 then "cloudbank" else "clouddeck")
	end
end

-- ---------------------------------------------------------------------------------------------------------- the land

-- One gum clump: three gums (white trunk, two branches, a stepped crown), two tufts at their roots, a snagged puff on
-- some. Every part at +101 or higher; under +110 only crown blocks 6 or more across.
local function gumClump(cfg: any, B: any, ctx: any, parent: Instance, n: number, angle: number, ring: number)
	local G, C, L = B.ceiling.gums, ctx.colors, ctx.L
	local ceil = L.ceiling - L.bottom
	local base = Kit.frame(cfg, angle, ring, L.bottom)
	local m = Art.model(`GumClump{n}`, "gum_clump", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- it hangs from the land
	local trunk, leaf = look(C, "gumTrunk"), look(C, "gumLeaf")
	local Bh = G.branch
	local tilt = math.rad(Bh.tilt)
	local hv = (Bh.length * math.cos(tilt) + Bh.width * math.sin(tilt)) / 2 -- the branch's half height, tilted
	local hh = (Bh.length * math.sin(tilt) + Bh.width * math.cos(tilt)) / 2 -- and its half width
	assert(Bh.low >= B.hangThin - 0.001, `biome {B.name}: the gum branches must stay at +{B.hangThin} or higher`)
	local ht = G.trunk.size / 2
	for k, g in G.gums do
		local gf = base * CFrame.new(g[1], 0, g[2]) * CFrame.Angles(0, math.rad(g[3]), 0)
		local crownTop = G.trunk.bottom - g[4]
		span(m, "Trunk", gf, -ht, ht, crownTop, ceil, -ht, ht, trunk)
		for _, s in { -1, 1 } do
			Kit.box(m, "Branch", Vector3.new(Bh.width, Bh.length, Bh.width), gf * CFrame.new(s * (ht + hh - Bh.into), Bh.low + hv, 0) * CFrame.Angles(0, 0, s * tilt), trunk)
		end
		local y = crownTop
		for _, c in G.crown do
			span(m, "Crown", gf, c[4] - c[1] / 2, c[4] + c[1] / 2, y - c[2], y, c[5] - c[3] / 2, c[5] + c[3] / 2, leaf)
			y -= c[2]
		end
		assert(y >= B.hangFloor - 0.001, `biome {B.name}: gum clump {n} hangs down to +{y}`)
		local P = G.puffs
		if k == 1 and P.on[n] then
			span(m, "SnaggedPuff", gf, P.at[1] - P.size.X / 2, P.at[1] + P.size.X / 2, crownTop - P.drop - P.size.Y, crownTop - P.drop, P.at[2] - P.size.Z / 2, P.at[2] + P.size.Z / 2, look(C, "cloud"))
		end
	end
	for _, t in G.tufts do
		span(m, "Tuft", base, t[5] - t[2] / 2, t[5] + t[2] / 2, ceil - t[3], ceil, t[6] - t[4] / 2, t[6] + t[4] / 2, look(C, t[1]))
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
end

-- The fences (posts pointing down, two rails, budgies under the lower rail), the drum mailbox, the red-earth track, the
-- windmill's pipe and the tufts beside the homestead.
local function landDressing(cfg: any, B: any, ctx: any, parent: Instance)
	local Ce, C, L = B.ceiling, ctx.colors, ctx.L
	local ceil = L.ceiling - L.bottom
	local wood = look(C, "tower")
	for n, c in Ce.gums.clumps do
		gumClump(cfg, B, ctx, parent, n, c[1], c[2])
	end
	local F = Ce.fences
	for n, run in F.runs do
		local a = Kit.at(cfg, run[1], run[3], L.bottom)
		local b = Kit.at(cfg, run[2], run[3], L.bottom)
		local m = Art.model(`Fence{n}`, "fence_run", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- it hangs from the land
		local P = F.post
		for k = 0, F.posts - 1 do
			local p = a:Lerp(b, k / (F.posts - 1))
			Kit.box(m, "Post", Vector3.new(P.size, ceil - P.bottom, P.size), CFrame.new(p + Vector3.new(0, (P.bottom + ceil) / 2, 0)), wood)
		end
		for _, y in F.rails.y do
			bar(m, "Rail", a + Vector3.new(0, y, 0), b + Vector3.new(0, y, 0), F.rails.size, F.rails.size, wood)
		end
		local low = F.rails.y[1] - F.rails.size / 2
		for _, t in F.budgies do
			budgie(m, B, C, a:Lerp(b, t / (F.posts - 1)) + Vector3.new(0, low, 0))
		end
		Art.pivotBottom(m, CFrame.lookAt(a, b))
		m.Parent = parent
	end
	local Mb = Ce.mailbox
	local mf = Kit.frame(cfg, Mb.angle, Mb.ring, L.bottom)
	local mm = Art.model("Mailbox", "drum_mailbox", B.name)
	mm:SetAttribute("LF_AllowFloat", true) -- it hangs from the land
	local hp = Mb.post.size / 2
	span(mm, "Post", mf, -hp, hp, Mb.post.bottom, ceil, -hp, hp, wood)
	local Dm = Mb.drum
	span(mm, "Drum", mf, -Dm.X / 2, Dm.X / 2, Mb.drumBottom, Mb.drumBottom + Dm.Y, -Dm.Z / 2, Dm.Z / 2, look(C, "hubWhite"))
	span(mm, "Flap", mf, -Dm.X / 2, Dm.X / 2, Mb.drumBottom + Dm.Y / 2 - Mb.flap / 2, Mb.drumBottom + Dm.Y / 2 + Mb.flap / 2, Dm.Z / 2, Dm.Z / 2 + Mb.flapProud, look(C, "pop"))
	Art.pivotBottom(mm, mf)
	mm.Parent = parent
	-- the track: paint strips under the slab, each run stretched by half its width so the bends close
	local Tk = Ce.track
	local tm = Art.model("Track", "red_earth_track", B.name)
	tm:SetAttribute("LF_AllowFloat", true)
	tm:SetAttribute("LF_AllowOverlap", true) -- paint on the land: gum trunks and posts stand through it
	for k = 1, #Tk.points - 1 do
		local p, q = Tk.points[k], Tk.points[k + 1]
		local a = Kit.at(cfg, p[1], p[2], L.ceiling - Tk.thick / 2)
		local b = Kit.at(cfg, q[1], q[2], L.ceiling - Tk.thick / 2)
		local u = (b - a).Unit * Tk.width / 2
		bar(tm, "Track", a - u, b + u, Tk.width, Tk.thick, look(C, "track"))
	end
	Art.pivotBottom(tm, Kit.frame(cfg, Tk.points[1][1], Tk.points[1][2], L.ceiling))
	tm.Parent = parent
	-- the windmill's pipe from the stock tank to the homestead's rainwater tank
	local Pp = Ce.pipe
	local pm = Art.model("WindmillPipe", "windmill_pipe", B.name)
	pm:SetAttribute("LF_AllowFloat", true)
	pm:SetAttribute("LF_AllowOverlap", true) -- its ends sink into the windmill and the homestead (critique v001 B2)
	for k = 1, #Pp.points - 1 do
		local p, q = Pp.points[k], Pp.points[k + 1]
		local a = Kit.at(cfg, p[1], p[2], L.bottom + Pp.y)
		local b = Kit.at(cfg, q[1], q[2], L.bottom + Pp.y)
		local u = (b - a).Unit * Pp.size / 2
		bar(pm, "Pipe", a - u, b + u, Pp.size, Pp.size, wood)
	end
	Art.pivotBottom(pm, Kit.frame(cfg, Pp.points[1][1], Pp.points[1][2], L.bottom))
	pm.Parent = parent
	-- the tufts beside the homestead
	local um = Art.model("Tufts", "tufts", B.name)
	um:SetAttribute("LF_AllowFloat", true)
	local tuft = Ce.gums.tufts
	for _, t in Ce.tufts do
		local spec = if t[3] == tuft[1][1] then tuft[1] else tuft[2]
		local tf = Kit.frame(cfg, t[1], t[2], L.bottom)
		span(um, "Tuft", tf, -spec[2] / 2, spec[2] / 2, ceil - spec[3], ceil, -spec[4] / 2, spec[4] / 2, look(C, t[3]))
	end
	Art.pivotBottom(um, Kit.frame(cfg, Ce.tufts[1][1], Ce.tufts[1][2], L.bottom))
	um.Parent = parent
end

-- The air: gum leaves drifting up toward the land, wisps at the cloud bank's edge and on the cloud deck.
local function air(cfg: any, B: any, ctx: any, parent: Instance)
	local E, C, L = B.effects, ctx.colors, ctx.L
	local m = Art.model("Air", "air", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- unseen hosts
	for n, h in E.leaves.list do
		emit(host(m, B, C, `LeafHost{n}`, Kit.at(cfg, h[1], h[2], L.bottom + E.leaves.up)), B, ctx, "leaves", "sparkle", "Top")
	end
	for n, a in E.wisps.list do
		emit(host(m, B, C, `WispHost{n}`, Kit.at(cfg, a, E.wisps.ring, L.bottom + E.wisps.up)), B, ctx, "wisps", "smoke", "Top")
	end
	for n, a in E.deckWisps.list do
		emit(host(m, B, C, `DeckWispHost{n}`, Kit.at(cfg, a, E.deckWisps.ring, L.bottom + E.deckWisps.up)), B, ctx, "wisps", "smoke", "Top")
	end
	Art.pivotBottom(m, Kit.frame(cfg, E.wisps.list[1], E.wisps.ring, L.bottom + E.deckWisps.up))
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- checks

-- Dev check, prints nothing and changes nothing (spec v002 sections 3.2 to 3.5). As B6.cutRisks, over Heroes, Props,
-- Flow, Lights and Floating:
--   the cut rule   a part that is not a ball or CutOK, under B.drop.thin across, spans a level's stop heights inside
--                  that level's dirt reach and is not wall-mounted;
--   the edge rule  a part whose top or bottom is between a level's first stop + minStep and its last stop + wallStuds
--                  inside that level's reach, more than B.drop.flat proud of the face the dirt meets there (the wall; in
--                  level III within the cap's height, drop.capFace), unless a ball, a cylinder, CutOK, EdgeOK, or Round
--                  with no face within drop.roundTilt degrees of level (the world session's ruling, 2026-12-08);
--   hung pieces    every part in Floating and every part with Hung: its lowest point under B.hangFloor, or under
--                  B.hangThin while under thin across and not a ball or CutOK.
-- Parts with Transparency 0.9 or more (hosts, bulbs) and the shafts' sleeves (Sleeve) are skipped.
function B7.cutRisks(root: Instance, cfg: any): { string }
	local B = cfg.B07
	local D = B.drop
	local Sh = cfg.Shared
	local EPS = 0.01
	local LEVELS = { "III", "II", "I" }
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
	-- how far the part stands in front of a wall face at apothem `face`, measured square to the flat side in front of
	-- which each corner stands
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
		if d.Transparency >= 0.9 or d:GetAttribute("Sleeve") == true then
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
		if d:GetAttribute("EdgeOK") == true or shape == Enum.PartType.Cylinder then
			return
		end
		if d:GetAttribute("Round") == true and levelTilt(d) >= D.roundTilt - EPS then
			return
		end
		-- the world session's ruling of 2026-12-08 (Max's last pass on biome 7): foliage hanging in open air (the bottle tree's
		-- crown) is not a wall band or a floor edge; rule 2 does not apply to it (the cut rule still does)
		if d:GetAttribute("Foliage") == true then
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
					local capFace = D.capFace[k]
					if capFace and lo >= w[3] - Sh.capThickness - EPS then
						face = capFace -- on the cap's face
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
-- the landing, the lead and the heroes only (a greybox for the views before the dressing).
function B7.build(cfg: any): (Folder, Folder)
	local B = cfg.B07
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
	lead(cfg, B, ctx, heroes, markers)
	tree(cfg, B, ctx, heroes)
	homestead(cfg, B, ctx, heroes)
	if B.mesa and B.mesa.enabled ~= false then -- design pass: the mesa can be left out
		mesa(cfg, B, ctx, heroes)
	end
	ute(cfg, B, ctx, heroes)
	if not B.heroesOnly then
		cloudWall(cfg, B, ctx, props)
		Biome.groups(cfg, B, ctx, kit, props)
		sky(cfg, B, ctx, props)
		animalSpots(cfg, B, ctx, props, markers)
		landDressing(cfg, B, ctx, float)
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
	return root, Biome.markers(cfg, B, ctx)
end

return B7
