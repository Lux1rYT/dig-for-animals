--!strict
-- Biome 8, Star Side (BIOME_BIBLE.md; research/phase3/b08_star_side_spec_v002.md): open space under the far side's sky.
-- Built for the Shovel Drop's views (the fall, and the stop pose looking south at the animal). The shell, the landing
-- and the markers come from BiomeBuild (one floor, the Launch Rock, at +0.4 from the pit edge to ring 160; space on
-- ring 160 in three bands, one per level); this file dresses them:
--   the lead     the Launch Rocket at 180, ring 82, three stages with their joints on the level lines: the lower stage
--                with two flared fins, a hatch and a porthole ring (level III); the II/III collar, the main stage with a
--                round window (level II); the I/II collar, the capsule, the windowed nose collar and the stepped cone to
--                +118 (level I; the nose is Hung, the world session's ruling of 2026-12-08);
--   the heroes   the Wheel Station (158, level II), the Asteroid Base (232, level II), the Dish Field (228, level III), a
--                satellite hung at level I (156) and the ringed planet painted on space (225);
--   the space    stars, the level I nebula, the level II nebula band, dust strips, the far asteroid belt, two comets and
--                the tether, flat paint on ring 160; Neon stars and six studded cloud banks under the ceiling;
--   the air      nine studded asteroids, the Ring Station necklace on the II/III line, craters on the floor.
-- The Shovel Drop's rules (spec v002 section 3; ConfigB08's header): the cut rule, rule 1 and rule 2 as biomes 6 and 7,
-- with the rulings Round, Foliage, Afloat (bodies floating in open air skip rule 2; the cut rule holds) and the nose as
-- Hung. B8.cutRisks lists what breaks them; B8.build asserts its cut and hung halves (B.assertCut).
-- Frames as Biome07: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z toward the pit; frames
-- here sit at the band's bottom, so their Y is band studs. Every model pivots at its lowest point (Art.pivotBottom).
-- Every stud and colour comes from WorldConfig.B08 (ConfigB08.luau), WorldConfig.Shared and the bible's palette.
-- Placement fractions of a part's own size (halves) stay in code; every other stud comes from the config.
-- Nothing moves by script: the wheel is still; twinkles, vapour, glints and dust are particles.
-- Status: written 2026-12-08 from spec v002; reviewed, not run (no Luau compiler on this PC; Studio not opened).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B8 = {}

local NEON = Enum.Material.Neon
local UP = Vector3.yAxis
local TAN = math.tan(math.rad(22.5)) -- an octagon's box: D long, D x TAN wide
local GLOWING = { aquaNeon = true, starNeon = true, glowNeon = true } -- Neon keys
local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local NAME = "Star Side"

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

-- Plastic with studs on every face (brief v5 point 8: organic shapes as level studded boxes).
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

-- The same octagon standing in the X-Y plane of `f` (facing +Z), from z0 to z1.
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
-- (flat 2 faces +Z, the pit). The frame's +Z points out of the flat, its +X runs along it, its origin is on the flat.
local function flatOf(f: CFrame, j: number, apothem: number): CFrame
	return f * CFrame.Angles(0, math.rad(90 - 45 * j), 0) * CFrame.new(0, 0, apothem)
end

-- A plate from world point a to world point b (its Y), `thick` along `axis` (its X, made square to Y) and `wide` along
-- Z = X x Y (critique v001 M4: the fins' 6 faces the pit, their 12 lies in the along-up plane).
local function plate(parent: Instance, name: string, a: Vector3, b: Vector3, thick: number, wide: number, axis: Vector3, lk: any): Part
	local y = (b - a).Unit
	local x = (axis - y * axis:Dot(y)).Unit
	return Kit.box(parent, name, Vector3.new(thick, (b - a).Magnitude, wide), CFrame.fromMatrix((a + b) / 2, x, y), lk)
end

-- A level bar from world point a to world point b (at one height), `w` wide and `h` tall.
local function bar(parent: Instance, name: string, a: Vector3, b: Vector3, w: number, h: number, lk: any): Part
	return Kit.box(parent, name, Vector3.new(w, h, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), lk)
end

-- Box rows { along, in, size along, size in, bottom, top, colour key } on the frame `f`, studded when asked.
local function tiers(parent: Instance, f: CFrame, list: { any }, C: any, studded: boolean, name: string): { BasePart }
	local made: { BasePart } = {}
	for _, r in list do
		local p = span(parent, name, f, r[1] - r[3] / 2, r[1] + r[3] / 2, r[5], r[6], r[2] - r[4] / 2, r[2] + r[4] / 2, look(C, r[7]))
		table.insert(made, if studded then studs(p) else p)
	end
	return made
end

-- Kit rows (ConfigB08's header) into `parent`, standing on the frame `base`.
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

-- ReplicatedStorage.WorldKit.StarSide: the asteroid models, studded.
local function roundKit(B: any, C: any): Folder
	local folder = Art.kitFolder(B.key)
	local names = {}
	for n in B.kit do
		table.insert(names, n)
	end
	table.sort(names)
	for _, n in names do
		local m = Art.model(n, n, B.name)
		for _, p in rows(m, CFrame.identity, B.kit[n], C) do
			studs(p)
		end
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

-- A body floating in open air (the world session's ruling of 2026-12-08): Afloat on the model and on every part (the
-- checks read parts), and LF_AllowFloat for the audit.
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
local function fitsSpan(cfg: any, B: any, ring: number, x0: number, x1: number, what: string)
	assert(math.max(math.abs(x0), math.abs(x1)) <= Kit.halfSide(cfg, ring) - B.wallMargin + 0.001, `biome {B.name}: {what} crosses a corner of the ring {ring}`)
end

-- A seeded position for a piece `half` wide either side, drawn so the piece stays in lo to hi (critique v001 B5).
local function draw(rng: Random, lo: number, hi: number, half: number): number
	assert(hi - lo >= 2 * half - 0.001, `biome {NAME}: a piece {2 * half} wide does not fit in {lo} to {hi}`)
	return rng:NextNumber(lo + half, hi - half)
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
-- B.bulbClear or more from the axis (critique v001 B2: the dig cylinder).
local function lamp(cfg: any, B: any, ctx: any, at: Vector3, spec: any): Part
	local color = ctx.colors[spec.color]
	assert(typeof(color) == "Color3", `biome {NAME}: no light colour '{tostring(spec.color)}'`)
	local p = at - cfg.ORIGIN
	local near = math.sqrt(p.X * p.X + p.Z * p.Z) - cfg.Shared.lightBulb * math.sqrt(2) / 2 -- the bulb (Biome.light's cube), turned any way
	assert(near >= B.bulbClear - 0.001, `biome {NAME}: {spec.name}'s bulb comes {string.format("%.2f", near)} from the axis (needs {B.bulbClear})`)
	local bulb = Biome.light(ctx.lights, CFrame.new(at), spec, color, ctx.colors.glowNeon)
	bulb.Name = spec.name
	bulb.Transparency = 1
	return bulb
end

-- An animal spot (a marker pad) whose bottom is on `cf` (critique v001 minor 1: B.spot, not B.alcove).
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

local function rocket(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L, D, E = B.lead, ctx.colors, ctx.L, B.drop, B.effects
	local frame = Kit.frame(cfg, T.angle, T.ring, L.bottom)
	local m = Art.model("LaunchRocket", "launch_rocket", B.name)
	local function at(a: number, u: number, i: number): Vector3
		return (frame * CFrame.new(a, u, i)).Position
	end
	local section = "low"
	local function part(x: any): any -- every part: Element and Section
		mark(x, "Element", "lead")
		return mark(x, "Section", section)
	end
	local hull, dark, aqua, finLook = look(C, "hull"), look(C, "cliff"), look(C, "aquaNeon"), look(C, "fin")
	-- three portholes on the flats facing the pit and +-45 of an octagon `apothem` from the axis
	local function ports(apothem: number, spec: any, hung: boolean)
		for _, j in { 1, 2, 3 } do
			local p = part(mark(disc(m, "Porthole", flatOf(frame, j, apothem) * CFrame.new(0, spec.centre, 0), spec.across, 0, spec.proud, aqua), "CutOK", true))
			if hung then
				mark(p, "Hung", true)
			end
		end
	end

	-- Low: the lower stage (its ends in the floor's cap and the collar), the band, the hatch, the porthole ring, the fins
	local Lo = T.lower
	part(mark(octagon(m, "LowerStage", frame, Lo[1], Lo[2], Lo[3], hull), "EdgeOK", true))
	local Ht, Pn = T.hatch, T.hatch.panel
	local hf = flatOf(frame, 2, Lo[1] / 2)
	part(flag(span(m, "Hatch", hf, -Ht.width / 2, Ht.width / 2, Ht.bottom, Ht.top, 0, Ht.proud, dark), "CutOK"))
	part(flag(span(m, "HatchPanel", hf, -Pn.width / 2, Pn.width / 2, Pn.bottom, Pn.top, Ht.proud, Ht.proud + Pn.proud, finLook), "CutOK"))
	ports(Lo[1] / 2, T.portRing, false)
	local F, Fe = T.fins, T.finEdge
	local inAxis = -frame.LookVector -- Kit.frame's -Z points away from the pit
	for _, s in { -1, 1 } do
		local a, b = at(s * F.top[1], F.top[2], 0), at(s * F.foot[1], F.foot[2], 0)
		local fin = part(mark(plate(m, "Fin", a, b, F.thick, F.wide, inAxis, finLook), "Round", true))
		-- Z = X x Y points outward for the west fin (s = 1) and inward for the east one: the outer edge is at s x Z
		local edge = Kit.box(m, "FinEdge", Vector3.new(Fe.proud, (b - a).Magnitude, Fe.width), fin.CFrame * CFrame.new(F.thick / 2 + Fe.proud / 2, 0, s * (F.wide / 2 - Fe.width / 2)), aqua)
		part(flag(edge, "CutOK"))
	end
	part(mark(plate(m, "BackFin", at(0, F.top[2], -F.top[1]), at(0, F.foot[2], -F.foot[1]), F.thick, F.wide, frame.RightVector, finLook), "Round", true))
	for _, bd in T.bands do -- 0.4 proud of the 32 octagons (CutOK)
		part(mark(octagon(m, "Band", frame, T.bandAcross, bd[1], bd[2], dark), "CutOK", true))
	end

	-- Mid: the collars on the level lines, the main stage, the round window
	section = "mid"
	for k, c in T.collars do
		assert(c[1] >= D.edges[k][2] + D.wallStuds - 0.01 and c[2] <= D.stops[k + 1][1] + 0.001, `biome {B.name}: collar {k} must sit in its level line's window`)
		part(octagon(m, "Collar", frame, T.collarAcross, c[1], c[2], dark))
		local mid, hs = (c[1] + c[2]) / 2, T.collarStrip.height / 2
		part(mark(octagon(m, "CollarStrip", frame, T.collarStrip.across, mid - hs, mid + hs, aqua), "CutOK", true))
	end
	local Mn, W = T.main, T.window
	part(mark(octagon(m, "MainStage", frame, Mn[1], Mn[2], Mn[3], hull), "EdgeOK", true))
	local wf = flatOf(frame, 2, Mn[1] / 2) * CFrame.new(0, W.centre, 0)
	part(mark(disc(m, "WindowFrame", wf, W.frame, 0, W.frameProud, dark), "CutOK", true))
	part(mark(disc(m, "Window", wf, W.across, 0, W.proud, aqua), "CutOK", true))

	-- High: the capsule and its portholes; the nose, Hung (ruling 2): the window collar, its portholes and band, the
	-- cone, the tip at +118 (critique M3)
	section = "high"
	local Cp = T.capsule
	part(mark(octagon(m, "Capsule", frame, Cp[1], Cp[2], Cp[3], hull), "EdgeOK", true))
	ports(Cp[1] / 2, T.portholes, false)
	local Nc, Nb = T.noseCollar, T.noseBand
	assert(Nc[2] >= B.hangFloor - 0.001, `biome {B.name}: the nose must start at +{B.hangFloor} or higher`)
	part(mark(octagon(m, "NoseCollar", frame, Nc[1], Nc[2], Nc[3], hull), "Hung", true))
	ports(Nc[1] / 2, T.nosePorts, true)
	part(mark(mark(octagon(m, "NoseBand", frame, Nb.across, Nb.bottom, Nb.top, dark), "CutOK", true), "Hung", true))
	local top = Nc[3]
	for _, c in T.cone do
		assert(c[2] >= B.hangThin - 0.001 or c[1] >= D.thin, `biome {B.name}: a cone tier under +{B.hangThin} must be {D.thin} or more across`)
		part(mark(octagon(m, "Cone", frame, c[1], c[2], c[3], look(C, c[4])), "Hung", true))
		top = math.max(top, c[3])
	end
	local ceil = L.ceiling - L.bottom
	assert(top <= ceil - B.clear + 0.001, `biome {B.name}: the rocket's tip at +{top} must end {B.clear} under the ceiling`)

	for _, l in T.lights do
		lamp(cfg, B, ctx, at(l.at[1], l.at[2], l.at[3]), l)
	end
	local V = E.vapour
	for n, ft in V.feet do
		emit(host(m, B, C, `VapourHost{n}`, at(ft[1], ft[2], ft[3])), B, ctx, "vapour", "smoke", "Top")
	end
	emit(host(m, B, C, "VapourHostFlat", (flatOf(frame, V.flat, Lo[1] / 2) * CFrame.new(0, V.up, V.out)).Position), B, ctx, "vapour", "smoke", "Top")
	emit(host(m, B, C, "NoseGlintHost", at(0, E.noseGlint.up, E.noseGlint.inn)), B, ctx, "glint", "sparkle", "Front")
	emit(host(m, B, C, "WindowGlintHost", at(0, W.centre, E.windowGlint.inn)), B, ctx, "glint", "sparkle", "Front")
	Art.pivotBottom(m, frame)
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- heroes

-- The Wheel Station: 8 modules round a hub, 4 spokes, solar paint and window dots; every part Round (turned 22.5 + 45k
-- degrees) and Afloat.
local function wheel(cfg: any, B: any, ctx: any, parent: Instance)
	local W, C, L = B.wheel, ctx.colors, ctx.L
	local frame = Kit.frame(cfg, W.angle, W.ring, L.bottom)
	local wf = frame * CFrame.new(0, W.centre, 0)
	local m = Art.model("WheelStation", "wheel_station", B.name)
	local Md, P, Wn, S = W.modules, W.panel, W.windows, W.spokes
	local face = Md.size.Z / 2
	for k = 0, Md.count - 1 do
		local r = wf * CFrame.Angles(0, 0, math.rad(W.start + 360 * k / Md.count))
		Kit.box(m, "Module", Md.size, r * CFrame.new(Md.radius, 0, 0), look(C, "station"))
		flag(Kit.box(m, "SolarPanel", Vector3.new(P.radial, P.tangential, P.proud), r * CFrame.new(Md.radius, 0, face + P.proud / 2), look(C, "panel")), "CutOK")
		if k % Wn.every == 0 then
			flag(Kit.box(m, "WindowDot", Vector3.new(Wn.size, Wn.size, Wn.proud), r * CFrame.new(Wn.radius, 0, face + Wn.proud / 2), look(C, "aquaNeon")), "CutOK")
		end
	end
	for k = 0, S.count - 1 do
		local r = wf * CFrame.Angles(0, 0, math.rad(W.start + 360 * k / S.count))
		Kit.box(m, "Spoke", Vector3.new(S.to - S.from, S.size, S.size), r * CFrame.new((S.from + S.to) / 2, 0, 0), look(C, "metal"))
	end
	local hub = wf * CFrame.Angles(0, 0, math.rad(W.start))
	disc(m, "Hub", hub, W.hub.across, -W.hub.deep / 2, W.hub.deep / 2, look(C, "station"))
	mark(disc(m, "HubRing", hub, W.hubRing.across, W.hub.deep / 2, W.hub.deep / 2 + W.hubRing.proud, look(C, "aquaNeon")), "CutOK", true)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d:SetAttribute("Round", true)
		end
	end
	lamp(cfg, B, ctx, (frame * CFrame.new(W.light.at[1], W.light.at[2], W.light.at[3])).Position, W.light)
	emit(host(m, B, C, "HubGlintHost", (wf * CFrame.new(0, 0, B.effects.hubGlint.inn)).Position), B, ctx, "glint", "sparkle", "Front")
	afloat(m)
	Art.pivotBottom(m, frame)
	atomic(B, m)
	m.Parent = parent
end

-- The Asteroid Base: a studded rock, stepped domes with lit windows, tubes, a mast with a lamp; Afloat.
local function base(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local Bs, C, L, E = B.base, ctx.colors, ctx.L, B.effects
	local f = Kit.frame(cfg, Bs.angle, Bs.ring, L.bottom)
	local m = Art.model("AsteroidBase", "asteroid_base", B.name)
	tiers(m, f, Bs.rock, C, true, "Rock")
	tiers(m, f, Bs.domes, C, false, "Dome")
	local hw = Bs.windowSize.width / 2
	for _, w in Bs.windows do
		flag(span(m, "DomeWindow", f, w[1] - hw, w[1] + hw, w[3], w[4], w[2], w[2] + Bs.windowSize.proud, look(C, "aquaNeon")), "CutOK")
	end
	for _, t in Bs.tubes do
		span(m, "Tube", f, t[1] - t[3] / 2, t[1] + t[3] / 2, t[5], t[6], t[2] - t[4] / 2, t[2] + t[4] / 2, look(C, "metal"))
	end
	local Ms = Bs.mast
	for _, piece in { { Ms.chunky, "metal", "Mast" }, { Ms.thin, "metal", "MastTip" }, { Ms.lamp, "aquaNeon", "MastLamp" } } do
		local spec, h = piece[1], piece[1][1] / 2
		span(m, piece[3], f, Ms.at[1] - h, Ms.at[1] + h, spec[2], spec[3], Ms.at[2] - h, Ms.at[2] + h, look(C, piece[2]))
	end
	lamp(cfg, B, ctx, (f * CFrame.new(Bs.light.at[1], Bs.light.at[2], Bs.light.at[3])).Position, Bs.light)
	emit(host(m, B, C, "MastBlinkHost", (f * CFrame.new(Ms.at[1], E.mastBlink.up, Ms.at[2] + E.mastBlink.inn)).Position), B, ctx, "blink", "sparkle", "Front")
	afloat(m)
	spot(B, C, markers, "AnimalSpot_BaseDeck", f * CFrame.new(Bs.spot[1], Bs.rock[#Bs.rock][6], Bs.spot[2]), "asteroid")
	Art.pivotBottom(m, f)
	atomic(B, m)
	m.Parent = parent
end

-- The Dish Field: a studded rock and five dishes facing the pit, tilted up; every dish part in +33 to +43.5, where no
-- stop falls; Afloat.
local function dishField(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local Df, C, L, E = B.dishField, ctx.colors, ctx.L, B.effects
	local f = Kit.frame(cfg, Df.angle, Df.ring, L.bottom)
	local m = Art.model("DishField", "dish_field", B.name)
	tiers(m, f, Df.rock, C, true, "Rock")
	local tilt = CFrame.Angles(math.rad(-Df.tilt), 0, 0) -- the dish's +Z (its face) turned up
	local St, Fd, In = Df.stand, Df.feed, Df.inner
	local hs, hf, ht = St.size / 2, Fd.size / 2, Fd.tip / 2
	for _, d in Df.dishes do
		local df = f * CFrame.new(d[2], d[3], d[4]) * tilt
		disc(m, "Dish", df, d[1], -Df.deep / 2, Df.deep / 2, look(C, "dish"))
		disc(m, "DishInner", df, d[1] * In.share, In.from, In.to, look(C, "dishShade"))
		span(m, "Feed", df, -hf, hf, -hf, hf, In.to, Fd.to, look(C, "metal"))
		span(m, "FeedTip", df, -ht, ht, -ht, ht, Fd.to, Fd.to + Fd.tip, look(C, "aquaNeon"))
		span(m, "Stand", f, d[2] - hs, d[2] + hs, St.bottom, d[3] - St.below, d[4] - St.back - hs, d[4] - St.back + hs, look(C, "metal"))
	end
	lamp(cfg, B, ctx, (f * CFrame.new(Df.light.at[1], Df.light.at[2], Df.light.at[3])).Position, Df.light)
	emit(host(m, B, C, "SignalHost", (f * CFrame.new(0, E.signal.up, E.signal.inn)).Position), B, ctx, "signal", "sparkle", "Front")
	afloat(m)
	spot(B, C, markers, "AnimalSpot_DishRock", f * CFrame.new(Df.spot[1], Df.rock[#Df.rock][6], Df.spot[2]), "asteroid")
	Art.pivotBottom(m, f)
	m.Parent = parent
end

-- The satellite, hung at level I (Floating): a body, two solar wings with aqua cells, a small dish, a blinker.
local function satellite(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C, L, E = B.satellite, ctx.colors, ctx.L, B.effects
	local f = Kit.frame(cfg, S.angle, S.ring, L.bottom)
	local m = Art.model("Satellite", "satellite", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- it floats under the ceiling
	local Bd, Wg = S.body, S.wings
	span(m, "Body", f, -Bd[1] / 2, Bd[1] / 2, Bd[3], Bd[4], -Bd[2] / 2, Bd[2] / 2, look(C, "station"))
	local ht = Wg.thick / 2
	for _, s in { -1, 1 } do
		local x0, x1 = if s < 0 then -Wg.to else Wg.from, if s < 0 then -Wg.from else Wg.to
		span(m, "Wing", f, x0, x1, Wg.bottom, Wg.top, -ht, ht, look(C, "panel"))
		for _, c in S.cells do
			span(m, "Cell", f, x0, x1, c[1], c[2], ht, ht + Wg.cellProud, look(C, "aquaNeon"))
		end
	end
	disc(m, "SatDish", f * CFrame.new(0, S.dish.centre, 0), S.dish.across, S.dish.from, S.dish.to, look(C, "dish"))
	local Bl = S.blinker
	local hb = Bl.size / 2
	span(m, "Blinker", f, -hb, hb, Bl.bottom, Bl.top, -hb, hb, look(C, "aquaNeon"))
	lamp(cfg, B, ctx, (f * CFrame.new(S.light.at[1], S.light.at[2], S.light.at[3])).Position, S.light)
	emit(host(m, B, C, "BlinkHost", (f * CFrame.new(0, (Bl.bottom + Bl.top) / 2, hb + E.satBlink.inn)).Position), B, ctx, "blink", "sparkle", "Front")
	Art.pivotBottom(m, f)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- the ceiling

-- Six cloud banks near the pit edge, studded, Foliage on every part (critique v001 B4), each with an aqua edge.
local function clouds(cfg: any, B: any, ctx: any, parent: Instance)
	local Cl, C, L = B.clouds, ctx.colors, ctx.L
	local U, Lw = Cl.upper, Cl.lower
	for n, a in Cl.angles do
		local f = Kit.frame(cfg, a, Cl.ring, L.bottom)
		local m = Art.model(`CloudBank{n}`, "cloud_bank", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- under the ceiling
		studs(span(m, "Cloud", f, -U[1] / 2, U[1] / 2, U[3], U[4], -U[2] / 2, U[2] / 2, look(C, "cloud")))
		studs(span(m, "CloudShade", f, -Lw[1] / 2, Lw[1] / 2, Lw[3], Lw[4], -Lw[2] / 2, Lw[2] / 2, look(C, "cloudShade")))
		span(m, "CloudEdge", f, -Lw[1] / 2, Lw[1] / 2, Lw[3], Lw[3] + Cl.edge.height, Lw[2] / 2, Lw[2] / 2 + Cl.edge.proud, look(C, "aquaNeon"))
		m:SetAttribute("Foliage", true)
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d:SetAttribute("Foliage", true)
			end
		end
		Art.pivotBottom(m, f)
		m.Parent = parent
	end
end

-- Neon star tiles under the ceiling, seeded (critique v001 M1: 3 and 4 studs, so they read at a grazing angle).
local function ceilingStars(cfg: any, B: any, ctx: any, parent: Instance)
	local Cs, C, L = B.ceilingStars, ctx.colors, ctx.L
	local rng = Random.new(B.seed + 1000)
	local m = Art.model("CeilingStars", "ceiling_stars", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- paint on the ceiling
	local y = L.ceiling - Cs.thick / 2
	local n = 0
	for _, g in Cs.groups do
		for _ = 1, g.count do
			n += 1
			local s = Cs.sizes[(n % #Cs.sizes) + 1]
			local a = rng:NextNumber(Cs.angles[1], Cs.angles[2])
			local r = draw(rng, g.from, g.to, s / 2)
			Kit.box(m, "Star", Vector3.new(s, Cs.thick, s), Kit.frame(cfg, a, r, y), look(C, "starNeon"))
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, Cs.angles[1], Cs.groups[1].from, L.ceiling - Cs.thick))
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- space

-- The ringed planet on one side's paint model: stepped studded strips, two bands, a shaded crescent, a turned ring.
local function planet(cfg: any, B: any, ctx: any, m: Model, face: CFrame, ring: number)
	local P, C = B.planet, ctx.colors
	local Pr = P.proud
	for _, s in P.strips do
		fitsSpan(cfg, B, ring, -s[3] / 2, s[3] / 2, "the planet")
		studs(span(m, "Planet", face, -s[3] / 2, s[3] / 2, s[1], s[2], 0, Pr.disc, look(C, "planet")))
	end
	for _, b in P.bands do
		local mid = (b[1] + b[2]) / 2
		for _, s in P.strips do
			if mid >= s[1] and mid < s[2] then
				local hw = s[3] / 2 - P.bandInset
				span(m, "PlanetBand", face, -hw, hw, b[1], b[2], 0, Pr.band, look(C, "planetBand"))
			end
		end
	end
	for k = P.shade.from, P.shade.to do
		local s = P.strips[k]
		span(m, "PlanetShade", face, -s[3] / 2, -s[3] / 2 + P.shade.width, s[1], s[2], 0, Pr.shade, look(C, "planetShade"))
	end
	local R = P.ring
	local turn = math.rad(R.turn)
	local hx = R.length / 2 * math.cos(turn) + R.height / 2 * math.sin(turn)
	fitsSpan(cfg, B, ring, -hx, hx, "the planet's ring")
	Kit.box(m, "PlanetRing", Vector3.new(R.length, R.height, Pr.ring), face * CFrame.new(0, R.centre, Pr.ring / 2) * CFrame.Angles(0, 0, turn), look(C, "planetRing"))
end

-- Space: per side of the seen arc one paint model on ring 160 (stars, the nebulas, dust, the far belt; the planet and the
-- comets on their sides). Every seeded piece is drawn inside its side (critique v001 B5); depths as ConfigB08.space.
local function space(cfg: any, B: any, ctx: any, parent: Instance)
	local Sp, C, L, E = B.space, ctx.colors, ctx.L, B.effects
	local ring = B.backdrop.ring
	local lim = Kit.halfSide(cfg, ring) - B.wallMargin
	for _, side in Sp.sides do
		local face = Biome.onWall(cfg, side, ring, 0, L.bottom)
		local m = Art.model(string.format("Space_%03d", side), "space_paint", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- painted on space
		m:SetAttribute("LF_AllowBury", true)
		local rng = Random.new(B.seed + side)
		local function paint(name: string, x0: number, x1: number, y0: number, y1: number, proud: number, key: string): Part
			fitsSpan(cfg, B, ring, x0, x1, `{name} at {side}`)
			return span(m, name, face, x0, x1, y0, y1, 0, proud, look(C, key))
		end
		-- stars (critique v001 M6): 2 x 2, 3 x 3 and crosses
		local St = Sp.stars
		for _, band in St.bands do
			for _ = 1, band[3] do
				local roll = rng:NextNumber()
				local aquaStar = rng:NextInteger(1, St.aquaEvery) == 1
				local key, proud = if aquaStar then "aquaNeon" else "starNeon", if aquaStar then St.aquaProud else St.proud
				if roll < St.mid then
					local s = if roll < St.small then St.sizes[1] else St.sizes[2]
					local x, y = draw(rng, -lim, lim, s / 2), draw(rng, band[1], band[2], s / 2)
					paint("Star", x - s / 2, x + s / 2, y - s / 2, y + s / 2, proud, key)
				else
					local w, t = St.cross[1], St.cross[2]
					local x, y = draw(rng, -lim, lim, w / 2), draw(rng, band[1], band[2], w / 2)
					paint("Star", x - w / 2, x + w / 2, y - t / 2, y + t / 2, proud, key)
					paint("Star", x - t / 2, x + t / 2, y - w / 2, y + w / 2, proud, key)
				end
			end
		end
		-- the level I nebula (ruling 3, critique v001 M1)
		local N1, range = Sp.nebulaI, Sp.nebulaI.sides[side]
		if range then
			local x0, x1 = range[1], range[2]
			paint("Nebula", x0, x1, N1.base[1], N1.base[2], N1.proud[1], "nebula")
			for k = 1, N1.bumpsAbove + N1.bumpsBelow do
				local w = rng:NextInteger(N1.bumpWidth[1], N1.bumpWidth[2])
				local x = draw(rng, x0, x1, w / 2)
				if k <= N1.bumpsAbove then
					local h = rng:NextInteger(N1.above[1], N1.above[2])
					paint("NebulaBump", x - w / 2, x + w / 2, N1.base[2] - h, N1.base[2] + h, N1.proud[2], "nebulaLit")
				else
					local h = rng:NextInteger(N1.below[1], N1.below[2])
					paint("NebulaBump", x - w / 2, x + w / 2, N1.base[1] - h, N1.base[1] + h, N1.proud[2], "nebulaLit")
				end
			end
			for _ = 1, N1.cores do
				local w = rng:NextInteger(N1.coreWidth[1], N1.coreWidth[2])
				local h = rng:NextInteger(N1.coreHeight[1], N1.coreHeight[2])
				local x, y = draw(rng, x0, x1, w / 2), draw(rng, N1.base[1], N1.base[2], h / 2)
				paint("NebulaCore", x - w / 2, x + w / 2, y - h / 2, y + h / 2, N1.proud[3], "nebulaGlow")
			end
		end
		-- the level II nebula band, +75.333 to +85.333
		local N2 = Sp.nebulaII
		paint("NebulaBand", -lim, lim, N2.base[1], N2.base[2], N2.proud[1], "nebula")
		for _ = 1, N2.bumps do
			local w = rng:NextInteger(N2.bumpWidth[1], N2.bumpWidth[2])
			local h = rng:NextInteger(N2.bumpHeight[1], N2.bumpHeight[2])
			local x = draw(rng, -lim, lim, w / 2)
			paint("NebulaBump", x - w / 2, x + w / 2, N2.base[2] - h, math.min(N2.top, N2.base[2] + h), N2.proud[2], "nebulaLit")
		end
		-- dust strips, turned (critique v001 M6)
		local Du = Sp.dust
		for _, band in Du.bands do
			for k = 1, Du.perBand do
				local len = rng:NextInteger(Du.length[1], Du.length[2])
				local turn = math.rad(rng:NextNumber(Du.turn[1], Du.turn[2])) * (if rng:NextNumber() < 0.5 then -1 else 1)
				local hx = len / 2 * math.abs(math.cos(turn)) + Du.thick / 2 * math.abs(math.sin(turn))
				local hy = len / 2 * math.abs(math.sin(turn)) + Du.thick / 2 * math.abs(math.cos(turn))
				local x, y = draw(rng, -lim, lim, hx), draw(rng, band[1], band[2], hy)
				fitsSpan(cfg, B, ring, x - hx, x + hx, `dust at {side}`)
				Kit.box(m, "Dust", Vector3.new(len, Du.thick, Du.proud), face * CFrame.new(x, y, Du.proud / 2) * CFrame.Angles(0, 0, turn), look(C, Du.colors[(k % #Du.colors) + 1]))
			end
		end
		-- the far asteroid belt, +32.667 to +42.667
		local Fb = Sp.farBelt
		for _ = 1, Fb.rocks do
			local w = 2 * rng:NextInteger(Fb.width[1] / 2, Fb.width[2] / 2)
			local h = rng:NextInteger(Fb.base[1], Fb.base[2])
			local y0 = rng:NextNumber(Fb.bottom[1], Fb.bottom[2])
			local x = draw(rng, -lim, lim, w / 2)
			paint("FarRock", x - w / 2, x + w / 2, y0, y0 + h, Fb.proud[1], "second")
			paint("FarRock", x - w / 2 + Fb.inset, x + w / 2 - Fb.inset, y0 + h, math.min(Fb.top, y0 + h + Fb.topHeight), Fb.proud[2], "cliff")
		end
		if side == B.planet.side then
			planet(cfg, B, ctx, m, face, ring)
		end
		-- the comets on this side: a head and a stepped tail toward `tail` (extents asserted by paint())
		local Co = B.comets
		for _, c in Co.list do
			if c.side == side then
				for k, blk in Co.blocks do
					local t = k / #Co.blocks
					local x = c.head[1] + (c.tail[1] - c.head[1]) * t
					local y = c.head[2] + (c.tail[2] - c.head[2]) * t
					paint("CometTail", x - blk[1] / 2, x + blk[1] / 2, y - blk[2] / 2, y + blk[2] / 2, if k <= #Co.blocks / 2 then Co.proud.near else Co.proud.far, blk[3])
				end
				local h = Co.head / 2
				paint("CometHead", c.head[1] - h, c.head[1] + h, c.head[2] - h, c.head[2] + h, Co.proud.head, "starNeon")
				local at = Biome.onWall(cfg, side, ring, E.cometDust.out, L.bottom + c.head[2], c.head[1]).Position
				emit(host(m, B, C, "CometDustHost", at), B, ctx, "cometDust", "sparkle", "Front")
			end
		end
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
end

-- The tether: a metal strip the band's height with aqua beads, on side 120 (in the fall's arc only).
local function tether(cfg: any, B: any, ctx: any, parent: Instance)
	local Te, C, L = B.tether, ctx.colors, ctx.L
	local ring = B.backdrop.ring
	local face = Biome.onWall(cfg, Te.side, ring, 0, L.bottom)
	local m = Art.model("Tether", "tether", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- painted on space
	m:SetAttribute("LF_AllowBury", true)
	local floor = L.terraces[1].floor - L.bottom
	local h, b = Te.width / 2, Te.bead / 2
	span(m, "Tether", face, -h, h, floor, Te.top, 0, Te.proud, look(C, "metal"))
	local y = floor + Te.every
	while y + b <= Te.top do
		span(m, "Bead", face, -b, b, y - b, y + b, 0, Te.beadProud, look(C, "aquaNeon"))
		y += Te.every
	end
	Art.pivotBottom(m, face)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- the air

-- The asteroids (Props, critique v001 minor 5): kit clones, seeded yaw, Afloat, clear of the rocket's fins (asserted).
local function asteroids(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance, markers: Instance)
	local A, C, L = B.asteroids, ctx.colors, ctx.L
	local rng = Random.new(B.seed + 2000)
	local axis = Kit.at(cfg, B.lead.angle, B.lead.ring, 0)
	for _, a in A.list do
		local name: string, angle: number, ring: number, bottom: number, kitName: string, hasSpot: boolean = a[1], a[2], a[3], a[4], a[5], a[6]
		local c = Kit.at(cfg, angle, ring, 0)
		local gap = Vector3.new(c.X - axis.X, 0, c.Z - axis.Z).Magnitude - A.halfDiagonal[kitName]
		assert(gap >= B.finReach, `biome {B.name}: asteroid {name} comes {string.format("%.1f", gap)} from the rocket's axis (needs {B.finReach})`)
		local f = Kit.frame(cfg, angle, ring, L.bottom + bottom)
		local m = Art.place(kit, kitName, f * CFrame.Angles(0, rng:NextNumber(0, 2 * math.pi), 0), parent)
		m.Name = `Asteroid_{name}`
		afloat(m)
		if hasSpot then
			spot(B, C, markers, `AnimalSpot_Rock{name}`, f * CFrame.new(0, A.height[kitName], 0), "asteroid")
		end
	end
end

-- The Ring Station necklace on the II/III line: modules with solar paint and a lit window, cables between neighbours.
local function ringStation(cfg: any, B: any, ctx: any, parent: Instance)
	local R, C, L, D = B.ringStation, ctx.colors, ctx.L, B.drop
	assert(R.bottom >= D.edges[1][2] + D.wallStuds - 0.01 and R.top + R.panel <= D.stops[2][1] + 0.001, `biome {B.name}: the Ring Station must sit in the II/III window`)
	local m = Art.model("RingStation", "ring_station", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- it floats on the II/III line
	local hx, hz, inset = R.size[1] / 2, R.size[2] / 2, R.panelInset
	local have: { [number]: boolean } = {}
	for _, a in R.angles do
		have[a] = true
		local f = Kit.frame(cfg, a, R.ring, L.bottom)
		span(m, "Module", f, -hx, hx, R.bottom, R.top, -hz, hz, look(C, "station"))
		flag(span(m, "ModulePanel", f, -hx + inset, hx - inset, R.top, R.top + R.panel, -hz + inset, hz - inset, look(C, "panel")), "CutOK")
		local W = R.window
		flag(span(m, "ModuleWindow", f, -W.width / 2, W.width / 2, W.bottom, W.top, hz, hz + W.proud, look(C, "aquaNeon")), "CutOK")
	end
	local Cb = R.cable
	for _, a in R.angles do
		local b = (a + Cb.step) % 360
		if have[b] then
			local p = Kit.at(cfg, a, R.ring, L.bottom + Cb.y, hx)
			local q = Kit.at(cfg, b, R.ring, L.bottom + Cb.y, -hx)
			flag(bar(m, "Cable", p, q, Cb.size, Cb.size, look(C, "metal")), "LF_AllowOverlap")
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, R.angles[1], R.ring, L.bottom + R.bottom))
	m.Parent = parent
end

-- The floor: craters (flat paint, none under the fins: critique v001 minor 6) and three spots.
local function floor(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local Cr, C, L = B.craters, ctx.colors, ctx.L
	local top = L.terraces[1].floor
	local m = Art.model("Craters", "craters", B.name)
	local o, i = Cr.outer / 2, Cr.inner / 2
	for _, c in Cr.list do
		local f = Kit.frame(cfg, c[1], c[2], top)
		span(m, "Crater", f, -o, o, 0, Cr.thick, -o, o, look(C, "second"))
		span(m, "CraterFloor", f, -i, i, Cr.thick, 2 * Cr.thick, -i, i, look(C, "cliff"))
	end
	Art.pivotBottom(m, Kit.frame(cfg, Cr.list[1][1], Cr.list[1][2], top))
	m.Parent = parent
	for _, s in B.floorSpots do
		spot(B, C, markers, `AnimalSpot_{s[1]}`, Kit.frame(cfg, s[2], s[3], top), "floor")
	end
end

-- The air: star twinkles on space, sparkles under the cloud banks, dust by three rocks.
local function air(cfg: any, B: any, ctx: any, parent: Instance)
	local E, C, L = B.effects, ctx.colors, ctx.L
	local m = Art.model("Air", "air", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- unseen hosts
	for n, t in E.twinkle.list do
		emit(host(m, B, C, `TwinkleHost{n}`, Kit.at(cfg, t[1], E.twinkle.ring, L.bottom + t[2])), B, ctx, "twinkle", "sparkle", "Front")
	end
	local Cs = E.cloudSparkle
	for n, a in Cs.angles do
		emit(host(m, B, C, `CloudSparkleHost{n}`, Kit.at(cfg, a, Cs.ring, L.bottom + Cs.up)), B, ctx, "cloudSparkle", "sparkle", "Bottom")
	end
	for n, r in E.rockDust do
		emit(host(m, B, C, `RockDustHost{n}`, Kit.at(cfg, r[1], r[2], L.bottom + r[3])), B, ctx, "rockDust", "sparkle", "Front")
	end
	Art.pivotBottom(m, Kit.frame(cfg, E.twinkle.list[1][1], E.twinkle.ring, L.bottom))
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- checks

-- Dev check, prints nothing and changes nothing (spec v002 sections 3.2 to 3.6). As B7.cutRisks, over Heroes, Props,
-- Flow, Lights and Floating:
--   the cut rule   a part that is not a ball or CutOK, under B.drop.thin across, spans a level's stop heights inside
--                  that level's dirt reach and is not wall-mounted;
--   the edge rule  a part whose top or bottom is between a level's first stop + minStep and its last stop + wallStuds
--                  inside that level's reach, more than B.drop.flat proud of the wall the dirt meets there, unless a
--                  ball, a cylinder, CutOK, EdgeOK, Foliage, Afloat (with drop.afloat), or Round with no face within
--                  drop.roundTilt degrees of level;
--   hung pieces    every part in Floating and every part with Hung: its lowest point under B.hangFloor, or under
--                  B.hangThin while under thin across and not a ball or CutOK.
-- Parts with Transparency 0.9 or more (hosts, bulbs) are skipped. `opts.cutOnly` leaves the edge rule out (B8.build's
-- assert).
function B8.cutRisks(root: Instance, cfg: any, opts: any?): { string }
	local B = cfg.B08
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
		if d:GetAttribute("Foliage") == true then -- biome 7's ruling: foliage hanging in open air
			return
		end
		if D.afloat and d:GetAttribute("Afloat") == true then -- the world session's ruling of 2026-12-08: a body in open air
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
-- the landing, the lead and the heroes only (a greybox for the views before the dressing).
function B8.build(cfg: any): (Folder, Folder)
	local B = cfg.B08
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
	rocket(cfg, B, ctx, heroes)
	wheel(cfg, B, ctx, heroes)
	base(cfg, B, ctx, heroes, markers)
	dishField(cfg, B, ctx, heroes, markers)
	satellite(cfg, B, ctx, float)
	if not B.heroesOnly then
		clouds(cfg, B, ctx, float)
		ceilingStars(cfg, B, ctx, float)
		space(cfg, B, ctx, props)
		tether(cfg, B, ctx, props)
		asteroids(cfg, B, ctx, kit, props, markers)
		ringStation(cfg, B, ctx, flow)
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
	-- the cut rule and the hung rule (critique v001 B3: assert across >= thin where a stop can cut)
	if B.assertCut then
		local found = B8.cutRisks(root, cfg, { cutOnly = true })
		assert(#found == 0, `biome {B.name}: {#found} cut or hung risks, first: {found[1]}`)
	end
	return root, Biome.markers(cfg, B, ctx)
end

return B8
