--!strict
-- Biome 5, Sudsy Springs (BIOME_BIBLE.md; research/phase3/b05_sudsy_springs_spec_v002.md): a giant's mint-tiled bathhouse
-- kept warm by the lava below, built for the Shovel Drop's views (the fall 10 above the shovel, 14 north of the axis,
-- 37.6 degrees down; the stop pose looking south at the animal). The shell, the landing and the markers come from
-- BiomeBuild; this file dresses them:
--   the lead     the Overflowing Tub at 180: a violet tub on ball feet with a rolled white rim, and a heap of white foam
--                balls in three sections (low over the rim, the widest lobes in the middle, the crown to +116), lilac
--                crease balls where lobes meet on the pit side, three violet bath bombs (plain violet with a white glint
--                since fix round 1; as Neon they rendered hot pink); since fix round 1 a front to the crown and foam that
--                reaches the ceiling, so the lead fills the level I stops, and a warm light under the tub;
--   the heroes   the Bottle Huddle on the shelf (134 to 158) with a tipped bottle pouring a violet soap fall down the soap
--                steps; the Great Plug (156) chained to its steaming drain (134, the one warm light); the Big Tap (206) in
--                an arch of the arcade and its three-step cascade down every level;
--   the walls    wall III (ring 128) the soap steps, courses of rounded soap bars; wall II (ring 144) story groups on
--                round-edged ledges; wall I (ring 160) an arcade of arches with far halls painted in their heads; two
--                warm pipes up all three; portholes and bath mats with the animal spots;
--   the ceiling  skylights, shower heads and foam puffs, every hung piece ending at hangFloor (+111) or higher.
-- The client's dirt at a stop cuts everything below it inside the first wall (Shared/GroundFill), so the lead is built
-- of balls (a cut ball is a dome: foam rising out of the ground) and nothing thin stands free across a stop height;
-- B5.cutRisks lists what breaks that. No dressing answers queries (Kit's default), so the dirt runs through it to the
-- shell. The lead and the three heroes are Atomic models (B.atomic), so a fast fall shows each whole or not at all.
-- Frames: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z toward the pit. Biome.onWall puts
-- a piece on a wall's flat face, and fits() asserts that it stays on one flat side of the 24-gon. Roblox cylinders run
-- along their X axis: UPRIGHT turns that axis up, INTO turns it along a frame's Z (into or out of a wall).
-- Every stud and colour comes from WorldConfig.B05 (ConfigB05.luau), WorldConfig.Shared and the bible's palette.
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Nothing here moves by script: falls and foam are still parts, steam and bubbles are particles.
-- Status: reviewed, not run (2026-12-02): CP3b. The sample ran and passed every check 2026-12-05. Fix round 1
-- (2026-12-05, ConfigB05's header lists it): reviewed, not run. The old file: versions/Biome05_pre_fix1_2026-12-05.luau.

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B5 = {}

local NEON = Enum.Material.Neon
local UP = Vector3.yAxis
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- a cylinder's axis (its X) turned up
local INTO = CFrame.Angles(0, math.rad(90), 0) -- a cylinder's axis along its frame's Z

-- ---------------------------------------------------------------------------------------------------------- parts

-- A look in one of the biome's colour keys (its own or the palette's, as Biome.colors gives them).
local function look(C: any, key: string, neon: boolean?): any
	local c = C[key]
	assert(typeof(c) == "Color3", `biome Sudsy Springs: no colour '{key}'`)
	return { color = c, material = if neon then NEON else nil }
end

local function ball(parent: Instance, name: string, at: Vector3, d: number, lk: any): Part
	local p = Kit.box(parent, name, Vector3.new(d, d, d), CFrame.new(at), lk)
	p.Shape = Enum.PartType.Ball
	return p
end

-- A cylinder along `cf`'s X axis, `length` long.
local function rod(parent: Instance, name: string, cf: CFrame, length: number, d: number, lk: any): Part
	local p = Kit.box(parent, name, Vector3.new(length, d, d), cf, lk)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- An upright cylinder standing on `base` (its bottom centre; `base`'s own Y is up).
local function post(parent: Instance, name: string, base: CFrame, height: number, d: number, lk: any): Part
	return rod(parent, name, base * CFrame.new(0, height / 2, 0) * UPRIGHT, height, d, lk)
end

-- A disc on a wall: a cylinder whose axis points out of the face frame `face`, from `from` to `to` studs proud, its
-- middle at (along, y) of the face.
local function disc(parent: Instance, name: string, face: CFrame, along: number, y: number, d: number, from: number, to: number, lk: any): Part
	return rod(parent, name, face * CFrame.new(along, y, (from + to) / 2) * INTO, to - from, d, lk)
end

-- A cylinder between two points that are not straight above each other.
local function between(parent: Instance, name: string, a: Vector3, b: Vector3, d: number, lk: any): Part
	return rod(parent, name, CFrame.lookAt((a + b) / 2, b) * INTO, (b - a).Magnitude, d, lk)
end

-- Round rows (see ConfigB05's header) into `parent`, standing on the frame `base`.
local function rows(parent: Instance, base: CFrame, list: { any }, C: any): { BasePart }
	local made: { BasePart } = {}
	for _, r in list do
		local name: string, shape: string, a: number, b: number, c: number = r[1], r[2], r[3], r[4], r[5]
		local x: number, y: number, z: number, key: string = r[6], r[7], r[8], r[9]
		local o = r[10] or {}
		local lk = look(C, key, o.neon)
		local p: BasePart
		if shape == "ball" then
			p = ball(parent, name, (base * CFrame.new(x, y + a / 2, z)).Position, a, lk)
		elseif shape == "cyl" then
			local axis = o.axis or "y"
			if axis == "y" then
				p = rod(parent, name, base * CFrame.new(x, y + a / 2, z) * UPRIGHT, a, b, lk)
			elseif axis == "x" then
				p = rod(parent, name, base * CFrame.new(x, y + b / 2, z), a, b, lk)
			else
				p = rod(parent, name, base * CFrame.new(x, y + b / 2, z) * INTO, a, b, lk)
			end
		else
			assert(shape == "box", `biome Sudsy Springs: row '{name}' has no shape '{shape}'`)
			p = Kit.box(parent, name, Vector3.new(a, b, c), base * CFrame.new(x, y + b / 2, z), lk)
		end
		if o.cutOK then
			p:SetAttribute("CutOK", true) -- a flat or attached detail (B5.cutRisks skips it)
		end
		table.insert(made, p)
	end
	return made
end

-- ReplicatedStorage.WorldKit.SudsySprings: the prop models Biome.groups clones, built from round rows.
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

-- The lead and the three heroes stream in whole (the world session's decision: these four only).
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
	assert(math.abs(at + (along or 0)) + width / 2 <= Kit.halfSide(cfg, ring) - B.wallMargin, `biome {B.name}: {what} at {angle} degrees crosses a corner of the ring {ring}`)
end

-- The three walls: III the soap steps (terrace 2's cliff), II the tile wall (terrace 3's cliff), I the backdrop. Each
-- with its ring, its foot and its top (world heights).
local function walls(B: any, ctx: any): any
	local T = ctx.L.terraces
	return {
		III = { ring = T[2].inner, foot = T[1].floor, top = T[2].floor },
		II = { ring = T[3].inner, foot = T[2].floor, top = T[3].floor },
		I = { ring = B.backdrop.ring, foot = T[3].floor, top = ctx.L.ceiling },
	}
end

-- ---------------------------------------------------------------------------------------------------------- effects

-- An emitter of the spec B.particles[key] on `host`.
local function emit(host: BasePart, B: any, C: any, key: string, texture: string, direction: string): ParticleEmitter
	local E = B.particles[key]
	assert(E, `biome {B.name}: no particle spec '{key}'`)
	return Biome.emitter(host, B.texture[texture], E, direction, C[E.colors[1]], C[E.colors[2]], key)
end

-- An unseen host cube for an emitter that has no part of its own.
local function host(parent: Instance, B: any, C: any, name: string, at: Vector3): Part
	local h = Kit.box(parent, name, Vector3.new(B.host, B.host, B.host), CFrame.new(at), { color = C.cap, transparency = 1 })
	h:SetAttribute("LF_AllowFloat", true)
	h:SetAttribute("LF_AllowOverlap", true)
	return h
end

-- A landmark light whose bulb is hidden inside the part it sits in (no bulb blooms).
local function lamp(ctx: any, name: string, at: Vector3, spec: any, color: Color3): Part
	local bulb = Biome.light(ctx.lights, CFrame.new(at), spec, color, ctx.colors.glowNeon)
	bulb.Name = name
	return bulb
end

-- ---------------------------------------------------------------------------------------------------------- the lead

local function lead(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.lead, ctx.colors, ctx.L
	local frame = Kit.frame(cfg, T.angle, T.ring, L.bottom)
	local m = Art.model("OverflowingTub", "overflowing_tub", B.name)
	local function at(a: number, u: number, i: number): Vector3
		return (frame * CFrame.new(a, u, i)).Position
	end
	local function mark(p: BasePart, section: string)
		p:SetAttribute("Element", "lead")
		p:SetAttribute("Section", section)
	end
	local violet, white = look(C, "pop"), look(C, "cap")
	-- the tub: ball feet, a body of a box between two upright cylinders, a flat white top with rolled edges
	for n, f in T.feet do
		mark(ball(m, `Foot{n}`, at(f[1], f[2], f[3]), T.foot, violet), "low")
	end
	local Bd, R = T.body, T.rim
	local bh, by = Bd.top - Bd.bottom, (Bd.top + Bd.bottom) / 2
	local rh, ry = R.top - R.bottom, (R.top + R.bottom) / 2
	mark(Kit.box(m, "Body", Vector3.new(Bd.length, bh, Bd.width), frame * CFrame.new(0, by, 0), violet), "low")
	mark(Kit.box(m, "RimTop", Vector3.new(Bd.length, rh, R.width), frame * CFrame.new(0, ry, 0), white), "low")
	for _, sx in { -1, 1 } do
		local x = sx * Bd.length / 2
		mark(rod(m, "BodyEnd", frame * CFrame.new(x, by, 0) * UPRIGHT, bh, Bd.width, violet), "low")
		mark(rod(m, "RimEnd", frame * CFrame.new(x, ry, 0) * UPRIGHT, rh, R.width, white), "low")
		mark(rod(m, "RimRoll", frame * CFrame.new(0, ry, sx * R.rollRadius), Bd.length, R.roll, white), "low")
		-- the end's rolled half ring: chords between points on rollRadius round the end's axis, a ball on every point
		local pts: { Vector3 } = {}
		for k = 0, R.endSegments do
			local th = math.rad(180 * k / R.endSegments)
			table.insert(pts, at(x + sx * R.rollRadius * math.sin(th), ry, R.rollRadius * math.cos(th)))
		end
		for k, p in pts do
			mark(ball(m, "RimJoint", p, R.roll, white), "low")
			if k < #pts then
				mark(between(m, "RimChord", p, pts[k + 1], R.roll, white), "low")
			end
		end
	end
	-- the heap of foam balls, one section per level
	local sets: { { any } } = { { T.low, "low", "Low" }, { T.drips, "low", "Drip" }, { T.spill, "low", "Spill" }, { T.mid, "mid", "Mid" }, { T.high, "high", "Crown" }, { T.front, "high", "Front" } }
	for _, set in sets do
		for n, b in set[1] do
			mark(ball(m, `Foam{set[3]}{n}`, at(b[1], b[2], b[3]), b[4], white), set[2])
		end
	end
	-- the foam that reaches the ceiling (fix round 1): each ball's top ceilingSink into the slab
	local ceilingUp = L.ceiling - L.bottom
	for n, b in T.ceilingFoam do
		mark(ball(m, `FoamCeiling{n}`, at(b[1], ceilingUp + T.ceilingSink - b[3] / 2, b[2]), b[3], white), "high")
	end
	for n, b in T.crease do
		mark(ball(m, `Crease{n}`, at(b[1], b[2], b[3]), b[4], look(C, "foamShade")), b[5])
	end
	for n, b in T.bubbles do
		mark(ball(m, `Bubble{n}`, at(b[1], b[2], b[3]), b[4], white), b[5])
	end
	-- the bath bombs (plain violet since fix round 1: as Neon they rendered hot pink), each with a white glint, fizzing;
	-- the lights hide inside two of them
	local G = T.bombGlint
	local gdir = frame:VectorToWorldSpace(G.dir.Unit)
	local bombs: { Part } = {}
	for n, b in T.bombs do
		local p = ball(m, `BathBomb{n}`, at(b[1], b[2], b[3]), b[4], violet)
		mark(p, b[5])
		mark(ball(m, `BombGlint{n}`, p.Position + gdir * (G.out * b[4] / 2), G.size * b[4], look(C, G.color)), b[5])
		emit(p, B, C, "fizz", "sparkle", "Top")
		bombs[n] = p
	end
	for _, l in T.lights do
		lamp(ctx, "LeadLight", bombs[l.bomb].Position, l, C[l.color])
	end
	-- the warm light under the tub (fix round 1), its bulb inside the body's bottom
	lamp(ctx, "TubUnderLight", at(0, T.underLight.up, 0), T.underLight, C.warmLight)
	for n, h in T.bubbleHosts do
		emit(host(m, B, C, `BubbleHost{n}`, at(h[1], h[2], h[3])), B, C, "heapBubbles", "sparkle", "Top")
	end
	emit(host(m, B, C, "SteamHost", at(T.steamHost[1], T.steamHost[2], T.steamHost[3])), B, C, "foamSteam", "smoke", "Top")
	emit(host(m, B, C, "TubSteamHost", at(T.tubSteamHost[1], T.tubSteamHost[2], T.tubSteamHost[3])), B, C, "poolSteam", "smoke", "Top")
	Art.pivotBottom(m, frame)
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- heroes

-- The Bottle Huddle on the shelf, its tipped bottle, the soap fall down wall III and the puddle on the deck.
local function huddle(cfg: any, B: any, ctx: any, parent: Instance)
	local H, C = B.huddle, ctx.colors
	local W = walls(B, ctx)
	local shelf = W.II.foot
	local m = Art.model("BottleHuddle", "bottle_huddle", B.name)
	m:SetAttribute("LF_AllowBury", true) -- it stands on the shelf and its soap fall ends on the deck: the audit measures from one floor
	local lightIn: BasePart? = nil
	for n, bt in H.bottles do
		local base = Kit.frame(cfg, bt.angle, H.ring, shelf)
		local lk, capLook = look(C, bt.color), look(C, bt.capColor)
		local h1 = bt.height - H.capRise -- the shoulder's centre
		post(m, `Bottle{n}`, base, h1, H.body, lk)
		ball(m, `Shoulder{n}`, (base * CFrame.new(0, h1, 0)).Position, H.body, lk)
		post(m, `Neck{n}`, base * CFrame.new(0, h1 + H.neck.from, 0), H.neck.height, H.neck.d, lk)
		if bt.cap == "dome" then
			local dome = ball(m, `Cap{n}`, (base * CFrame.new(0, h1 + H.dome.at, 0)).Position, H.dome.d, capLook)
			if lightIn == nil and bt.color == "pop" then
				lightIn = dome
			end
		else
			local P = H.pump
			Kit.box(m, `Pump{n}`, P.size, base * CFrame.new(0, h1 + P.at + P.size.Y / 2, 0), capLook)
			ball(m, `Nozzle{n}`, (base * CFrame.new(0, h1 + P.at + P.size.Y / 2, P.size.Z / 2)).Position, P.nozzle, capLook)
		end
		local label = disc(m, `Label{n}`, base, 0, h1 * H.label.at, H.label.d, H.body / 2 - H.label.proud / 2, H.body / 2 + H.label.proud / 2, look(C, "cliff"))
		label:SetAttribute("CutOK", true) -- a flat label on the bottle: the cut takes it with the body
	end
	-- the tipped bottle, lying radially on the shelf with its neck over the lip
	local tp = H.tipped
	local tl = look(C, tp.color)
	local axisY = shelf + H.body / 2
	local function on(ring: number): Vector3
		return Kit.at(cfg, tp.angle, ring, axisY)
	end
	between(m, "TippedBody", on(tp.base), on(tp.shoulder), H.body, tl)
	ball(m, "TippedShoulder", on(tp.shoulder), H.body, tl)
	between(m, "TippedNeck", on(tp.neckFrom), on(tp.mouth), tp.neck, tl)
	-- the soap fall on wall III's face, into the puddle
	local S = H.soapFall
	fits(cfg, B, tp.angle, W.III.ring, S.width, "the soap fall")
	local face = Biome.onWall(cfg, tp.angle, W.III.ring, 0, W.III.foot)
	local fh = ctx.L.bottom + S.top - W.III.foot
	local fall = Kit.box(m, "SoapFall", Vector3.new(S.width, fh, S.thickness), face * CFrame.new(0, fh / 2, S.out), tl)
	fall:SetAttribute("CutOK", true) -- its top stands free over the shelf's lip at the deepest level II stops: a pour into the ground (spec 3.2)
	local Pd = H.puddle
	local puddleBase = Kit.frame(cfg, tp.angle, Pd.ring, W.III.foot)
	post(m, "Puddle", puddleBase, Pd.thickness, Pd.d, tl)
	for n, sb in H.soapBubbles do
		ball(m, `SoapBubble{n}`, (puddleBase * CFrame.new(sb[1], Pd.thickness, 0)).Position, sb[2], look(C, "softWhite"))
	end
	if lightIn then
		lamp(ctx, "HuddleLight", lightIn.Position, H.light, C.glow)
	end
	Art.pivotBottom(m, Kit.frame(cfg, tp.angle, H.ring, shelf))
	atomic(B, m)
	m.Parent = parent
end

-- A round pool against a wall: a rim, its water, foam or domes; returns the pool's base frame (on the floor, at its
-- middle). `face` is a frame on the wall's face at the pool's floor.
local function pool(m: Model, C: any, face: CFrame, Pl: any, name: string): CFrame
	local base = face * CFrame.new(0, 0, Pl.out)
	post(m, name .. "Rim", base, Pl.rim, Pl.d, look(C, "softWhite"))
	post(m, name .. "Water", base, Pl.water, Pl.d - Pl.rim, look(C, "poolWater"))
	return base
end

-- The Big Tap in its arch, its stream, the gallery basin, wall II's fall, the shelf pool, wall III's fall, the deck pool.
local function tapAndCascade(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.tap, ctx.colors, ctx.L
	local W = walls(B, ctx)
	local a = T.angle
	local m = Art.model("BigTap", "big_tap", B.name)
	m:SetAttribute("LF_AllowBury", true) -- from the deck pool to the handles under the ceiling: the audit measures from the shelf
	local white, water, core = look(C, "softWhite"), look(C, "water"), look(C, "glowPlain")
	-- the tap, proud of the arch's piers and opening
	fits(cfg, B, a, W.I.ring, T.flange.d, "the tap's flange")
	local f1 = Biome.onWall(cfg, a, W.I.ring, 0, L.bottom)
	disc(m, "Flange", f1, 0, T.y, T.flange.d, T.flange.from, T.flange.to, look(C, "paleLilac"))
	disc(m, "Body", f1, 0, T.y, T.body.d, T.flange.to, T.body.to, white)
	local Hd = T.handles
	for n, sx in { -1, 1 } do
		local stem = f1 * CFrame.new(sx * Hd.along, T.y + T.body.d / 2, Hd.out)
		post(m, "HandleStem", stem, Hd.stem.height, Hd.stem.d, white)
		ball(m, "Handle", (stem * CFrame.new(0, Hd.stem.height + Hd.ball / 2, 0)).Position, Hd.ball, look(C, Hd.colors[n]))
	end
	local Sp = T.spout
	ball(m, "SpoutElbow", (f1 * CFrame.new(0, T.y, Sp.out)).Position, Sp.elbow, white)
	post(m, "Spout", f1 * CFrame.new(0, Sp.mouth, Sp.out), T.y - Sp.mouth, Sp.d, white)
	-- the gallery basin and the stream into it
	local Bs = T.basin
	local fg = Biome.onWall(cfg, a, W.I.ring, 0, W.I.foot)
	local basin = pool(m, C, fg, Bs, "Basin")
	for n, f in Bs.foam do
		ball(m, `BasinFoam{n}`, (basin * CFrame.new(f[1], Bs.water, -Bs.d / 4)).Position, f[2], look(C, "cap"))
	end
	lamp(ctx, "BasinLight", (basin * CFrame.new(0, Bs.water / 2, 0)).Position, T.lights.basin, C.glow)
	local St = T.stream
	local sTop, sBottom = L.bottom + Sp.mouth, W.I.foot + Bs.water
	local sh = sTop - sBottom
	local stream = Kit.box(m, "Stream", Vector3.new(St.width, sh, St.depth), f1 * CFrame.new(0, Sp.mouth - sh / 2, Sp.out), water)
	local streamCore = Kit.box(m, "StreamCore", Vector3.new(St.core, sh, St.coreProud), f1 * CFrame.new(0, Sp.mouth - sh / 2, Sp.out + St.depth / 2 + St.coreProud / 2), core)
	stream:SetAttribute("CutOK", true) -- level I stops between +89 and +97 cut it: water running into the ground (spec 3.2)
	streamCore:SetAttribute("CutOK", true)
	-- the two falls, each from its floor (its foot behind the rim of its pool, whose back touches the wall) to lipGap
	-- under its lip's top, with foam at the top and the pool at the foot
	local Fl = T.fall
	local function fall(wall: any, name: string, footPool: any): CFrame
		fits(cfg, B, a, wall.ring, Fl.width, name)
		local face = Biome.onWall(cfg, a, wall.ring, 0, wall.foot)
		local top = wall.top - Fl.lipGap - wall.foot
		Kit.box(m, name, Vector3.new(Fl.width, top, Fl.thickness), face * CFrame.new(0, top / 2, Fl.thickness / 2), water)
		Kit.box(m, name .. "Core", Vector3.new(Fl.core, top, Fl.coreProud), face * CFrame.new(0, top / 2, Fl.thickness + Fl.coreProud / 2), core)
		for _, k in T.foamAlong do
			ball(m, name .. "Foam", (face * CFrame.new(k, top + T.fallFoam.up, T.fallFoam.out)).Position, T.foam, look(C, "cap"))
		end
		local base = pool(m, C, face, footPool, name .. "Pool")
		emit(host(m, B, C, name .. "SplashHost", (face * CFrame.new(0, footPool.water + T.hostUp, Fl.thickness)).Position), B, C, "splash", "sparkle", "Top")
		emit(host(m, B, C, name .. "SteamHost", (base * CFrame.new(0, footPool.water + T.hostUp, 0)).Position), B, C, "poolSteam", "smoke", "Top")
		emit(host(m, B, C, name .. "BubbleHost", (base * CFrame.new(0, footPool.water, 0)).Position), B, C, "poolBubbles", "sparkle", "Top")
		return base
	end
	local shelfPool = fall(W.II, "FallII", T.shelfPool)
	for _, k in T.foamAlong do
		ball(m, "ShelfPoolFoam", (shelfPool * CFrame.new(k, T.shelfPool.water, -T.shelfPool.d / 4)).Position, T.foam, look(C, "cap"))
	end
	lamp(ctx, "ShelfPoolLight", (shelfPool * CFrame.new(0, T.shelfPool.water / 2, 0)).Position, T.lights.shelfPool, C.glow)
	local deckPool = fall(W.III, "FallIII", T.deckPool)
	for n, dm in T.domes do
		ball(m, `PoolDome{n}`, (deckPool * CFrame.new(dm[1], T.domeUp, 0)).Position, dm[2], look(C, "softWhite"))
	end
	emit(host(m, B, C, "BasinSteamHost", (basin * CFrame.new(0, Bs.water + T.hostUp, 0)).Position), B, C, "poolSteam", "smoke", "Top")
	Art.pivotBottom(m, Kit.frame(cfg, a, W.III.ring, W.III.foot))
	atomic(B, m)
	m.Parent = parent
end

-- The Great Plug, tilted beside its drain, the ball chain between them, the drain with its warm light and steam.
local function plugAndDrain(cfg: any, B: any, ctx: any, parent: Instance)
	local P, D, C = B.plug, B.drain, ctx.colors
	local deck = ctx.L.terraces[1].floor
	local m = Art.model("GreatPlug", "great_plug", B.name)
	local violet = look(C, "pop")
	local tilt = math.rad(P.tilt)
	-- leaning outward, raised so the lowest point of its tilted bottom rim touches the deck
	local base = Kit.frame(cfg, P.angle, P.ring, deck + P.lower.d / 2 * math.sin(tilt)) * CFrame.Angles(-tilt, 0, 0)
	post(m, "PlugLower", base, P.lower.height, P.lower.d, violet)
	post(m, "PlugUpper", base * CFrame.new(0, P.lower.height, 0), P.upper.height, P.upper.d, violet)
	local top = P.lower.height + P.upper.height
	-- the handle: two balls on the top and a thick bar through their tops (everything 6 across or round)
	local Hd = P.handle
	for _, sx in { -1, 1 } do
		ball(m, "HandleKnob", (base * CFrame.new(sx * Hd.gap / 2, top + Hd.ball / 2, 0)).Position, Hd.ball, violet)
	end
	rod(m, "HandleBar", base * CFrame.new(0, top + Hd.ball, 0), Hd.bar.length, Hd.bar.d, violet)
	-- the drain: a white rim, a teal grate on it, round holes
	local dbase = Kit.frame(cfg, D.angle, D.ring, deck)
	post(m, "DrainRim", dbase, D.rim.height, D.rim.d, look(C, "softWhite"))
	post(m, "DrainGrate", dbase, D.grate.height, D.grate.d, look(C, "teal"))
	local holeLook = look(C, "ledgeShade")
	local holes = { post(m, "DrainHole", dbase * CFrame.new(0, D.grate.height, 0), D.holes.height, D.holes.d, holeLook) }
	for k = 1, D.holes.count do
		local th = math.rad(360 * k / D.holes.count)
		table.insert(holes, post(m, "DrainHole", dbase * CFrame.new(D.holes.radius * math.cos(th), D.grate.height, D.holes.radius * math.sin(th)), D.holes.height, D.holes.d, holeLook))
	end
	for _, h in holes do
		h:SetAttribute("CutOK", true) -- flat on the grate
	end
	lamp(ctx, "DrainLight", (dbase * CFrame.new(0, D.light.up, 0)).Position, D.light, C.warmLight)
	emit(host(m, B, C, "PlumeHost", (dbase * CFrame.new(0, D.grate.height + B.host / 2, 0)).Position), B, C, "plume", "smoke", "Top")
	emit(host(m, B, C, "PlumeLowHost", (dbase * CFrame.new(0, D.grate.height + B.host, 0)).Position), B, C, "plumeLow", "smoke", "Top")
	-- the chain on the deck, from the plug's foot to the drain's rim in a slack curve
	local K = P.chain
	local pc, dc = Kit.at(cfg, P.angle, P.ring, deck), Kit.at(cfg, D.angle, D.ring, deck)
	local dir = (dc - pc).Unit
	local from, to = pc + dir * (P.lower.d / 2), dc - dir * (D.rim.d / 2)
	local mid = (from + to) / 2 + Vector3.new(-dir.Z, 0, dir.X) * K.sag
	local n = math.max(math.floor((to - from).Magnitude / K.step), 1)
	for k = 0, n do
		local t = k / n
		local p = from:Lerp(mid, t):Lerp(mid:Lerp(to, t), t)
		ball(m, "ChainBall", p + UP * (K.d / 2), K.d, look(C, "softWhite"))
	end
	Art.pivotBottom(m, Kit.frame(cfg, P.angle, P.ring, deck))
	atomic(B, m)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- walls

-- Wall III, the soap steps: courses of rounded soap bars, one model per side.
local function soapWall(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C = B.soapWall, ctx.colors
	local W = walls(B, ctx)
	local endD = S.bar.Y
	local function side(angle: number, along: number, boxLength: number, staggered: boolean)
		local m = Art.model(`SoapCourses{angle}`, "soap_courses", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- set on wall III's face
		local face = Biome.onWall(cfg, angle, W.III.ring, 0, ctx.L.bottom)
		for k, bottom in S.courses do
			local off = if staggered then (if k % 2 == 1 then -S.stagger else S.stagger) else 0
			fits(cfg, B, angle, W.III.ring, boxLength + endD, `soap course {k}`, along + off)
			local cols = if S.colorsBySide ~= nil and S.colorsBySide[angle] ~= nil then S.colorsBySide[angle] else S.colors -- fix round 1
			local lk = look(C, cols[(k + angle // 15) % 2 + 1])
			local yc = bottom + S.bar.Y / 2
			Kit.box(m, "Bar", Vector3.new(boxLength, S.bar.Y, S.bar.Z), face * CFrame.new(along + off, yc, S.bar.Z / 2), lk)
			for _, sx in { -1, 1 } do
				disc(m, "BarEnd", face, along + off + sx * boxLength / 2, yc, endD, 0, S.bar.Z, lk)
			end
		end
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
	for _, s in S.sides do
		side(s, 0, S.bar.X, true)
	end
	for _, s in S.short do
		side(s[1], s[2], S.shortBar, false)
	end
end

-- Wall II's story groups: round rows on a frame at the ledge's top, on one flat side each.
local function wallGroups(cfg: any, B: any, ctx: any, parent: Instance)
	local W = walls(B, ctx)
	for n, g in B.wallGroups do
		local set = B.wallSets[g[1]]
		assert(set, `biome {B.name}: no wall set '{g[1]}' (Config.B05.wallSets)`)
		fits(cfg, B, g[2], W.II.ring, set.width, `wall group {n}`)
		local face = Biome.onWall(cfg, g[2], W.II.ring, 0, ctx.L.bottom + (g[3] or B.ledgeY)) -- g[3]: the group's own ledge (fix round 1)
		local m = Art.model(`{g[1]}{n}`, "wall_group", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- on a ledge on wall II
		rows(m, face, set.rows, ctx.colors)
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
end

-- Wall I, the arcade: one arch at the middle of every side of the backdrop.
local function arcade(cfg: any, B: any, ctx: any, parent: Instance)
	local A, C = B.arcade, ctx.colors
	local W = walls(B, ctx)
	local K = A.colors
	local spring = ctx.L.bottom + A.spring - W.I.foot -- the heads' centre over the gallery floor
	for i = 0, cfg.PIT_SIDES - 1 do
		local angle = i * 360 / cfg.PIT_SIDES
		fits(cfg, B, angle, W.I.ring, 2 * A.pier.along + A.pier.width, "an arch")
		local face = Biome.onWall(cfg, angle, W.I.ring, 0, W.I.foot)
		local m = Art.model(`Arch{angle}`, "arch", B.name)
		for _, sx in { -1, 1 } do
			Kit.box(m, "Pier", Vector3.new(A.pier.width, spring, A.pier.proud), face * CFrame.new(sx * A.pier.along, spring / 2, A.pier.proud / 2), look(C, K.pier))
		end
		disc(m, "Moulding", face, 0, spring, A.moulding.d, 0, A.moulding.proud, look(C, K.moulding))
		disc(m, "Sky", face, 0, spring, A.sky.d, 0, A.sky.proud, look(C, K.sky))
		disc(m, "FarDome", face, 0, spring, A.dome.d, 0, A.dome.proud, look(C, K.dome))
		for _, sx in { -1, 1 } do
			disc(m, "SmallDome", face, sx * A.smallDome.along, spring, A.smallDome.d, 0, A.smallDome.proud, look(C, K.smallDome))
		end
		Kit.box(m, "Opening", Vector3.new(A.opening.width, spring, A.opening.proud), face * CFrame.new(0, spring / 2, A.opening.proud / 2), look(C, K.opening))
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
end

-- The heated towel rail on an arch: a rail in front of the arch's head, held by two brackets from the backdrop's face
-- just outside the moulding, a violet towel and its fold.
local function towelRail(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C = B.towelRail, ctx.colors
	local W = walls(B, ctx)
	fits(cfg, B, T.angle, W.I.ring, T.rail.length + T.holder.X, "the towel rail")
	local face = Biome.onWall(cfg, T.angle, W.I.ring, 0, ctx.L.bottom)
	local m = Art.model("TowelRail", "towel_rail", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- on brackets from the backdrop
	local white, tl = look(C, "softWhite"), look(C, T.color)
	rod(m, "Rail", face * CFrame.new(0, T.y, T.rail.out), T.rail.length, T.rail.d, white)
	for _, sx in { -1, 1 } do
		Kit.box(m, "Holder", T.holder, face * CFrame.new(sx * T.holderAlong, T.y, T.holder.Z / 2), white)
	end
	Kit.box(m, "Towel", T.towel, face * CFrame.new(0, T.y - T.towel.Y / 2, T.rail.out), tl)
	Kit.box(m, "Fold", T.fold, face * CFrame.new(0, T.y - T.fold.Y / 2, T.rail.out + T.towel.Z / 2 + T.fold.Z / 2), tl)
	-- fix round 1: white stripes across the towel, proud of both faces, so it reads as a towel and not a slab
	local St = T.stripes
	for _, below in St.at do
		Kit.box(m, "Stripe", Vector3.new(T.towel.X + 2 * St.proud, St.height, T.towel.Z + 2 * St.proud), face * CFrame.new(0, T.y - below, T.rail.out), look(C, St.color))
	end
	Art.pivotBottom(m, face)
	m.Parent = parent
end

-- The animal spots: round portholes with ledges on walls III and II, round bath mats on the gallery.
local function animalSpots(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local Pt, C = B.porthole, ctx.colors
	local W = walls(B, ctx)
	local function spot(name: string, cf: CFrame, where: string)
		local s = Kit.box(markers, name, B.spot, cf * CFrame.new(0, B.spot.Y / 2, 0), look(C, B.spotColor))
		s:SetAttribute("Biome", B.index)
		s:SetAttribute("Where", where)
		s:SetAttribute("LF_AllowFloat", true)
		s:SetAttribute("LF_AllowOverlap", true)
		Art.tag(s, "AnimalSpot")
	end
	local white = look(C, "softWhite")
	for n, a in B.alcoves do
		local wall = if a[1] == 3 then W.III else W.II
		local ledgeTop = ctx.L.bottom + B.alcoveLedge[if a[1] == 3 then 1 else 2]
		fits(cfg, B, a[2], wall.ring, Pt.ring, `porthole {n}`)
		local face = Biome.onWall(cfg, a[2], wall.ring, 0, ledgeTop)
		local m = Art.model(`Porthole{n}`, "porthole", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- set on its wall
		disc(m, "Ring", face, 0, Pt.above, Pt.ring, 0, Pt.ringProud, white)
		disc(m, "Recess", face, 0, Pt.above, Pt.recess, 0, Pt.recessProud, look(C, "ledgeShade"))
		Kit.box(m, "Ledge", Pt.ledge, face * CFrame.new(0, -Pt.ledge.Y / 2, Pt.ledge.Z / 2), white)
		for _, sx in { -1, 1 } do
			post(m, "LedgeEnd", face * CFrame.new(sx * Pt.ledge.X / 2, -Pt.ledge.Y, Pt.ledge.Z / 2), Pt.ledge.Y, Pt.ledge.Z, white)
		end
		Art.pivotBottom(m, face)
		m.Parent = parent
		spot(`AnimalSpot_Porthole{n}`, face * CFrame.new(0, 0, Pt.ledge.Z / 2), "alcove")
	end
	for n, angle in B.mats do
		local base = Kit.frame(cfg, angle, B.matRing, ctx.L.terraces[3].floor)
		local m = Art.model(`BathMat{n}`, "bath_mat", B.name)
		post(m, "Mat", base, B.mat.height, B.mat.d, look(C, "paleLilac"))
		Art.pivotBottom(m, base)
		m.Parent = parent
		spot(`AnimalSpot_Mat{n}`, base * CFrame.new(0, B.mat.height, 0), "gallery")
	end
end

-- Two warm pipes up all three walls, stepping over the shelf and the gallery; on the gallery each jogs along to climb
-- the backdrop between two arches. Mint joint balls at the bends, steam at the two upper ones.
local function pipes(cfg: any, B: any, ctx: any, parent: Instance)
	local Pp, C = B.pipe, ctx.colors
	local W = walls(B, ctx)
	local white, joint = look(C, "softWhite"), look(C, "cliff")
	for n, pd in B.pipes do
		local a, jog = pd.angle, pd.jog
		fits(cfg, B, a, W.I.ring, Pp.d, `pipe {n}`, jog)
		local m = Art.model(`WarmPipe{n}`, "warm_pipe", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- up the walls
		m:SetAttribute("LF_AllowBury", true) -- from the deck to the ceiling: the audit measures it from the shelf (35.3% under)
		local shelfY, galleryY = W.II.foot + Pp.runUp, W.I.foot + Pp.galleryUp
		local rIII, rII, rI, rJog = W.III.ring - Pp.outIII, W.II.ring - Pp.outII, W.I.ring - Pp.outI, W.I.ring - Pp.jogOut
		local j1, j2 = Kit.at(cfg, a, rIII, shelfY), Kit.at(cfg, a, rII, shelfY)
		local j3, j4 = Kit.at(cfg, a, rII, galleryY), Kit.at(cfg, a, rJog, galleryY)
		local j5, j6 = Kit.at(cfg, a, rJog, galleryY, jog), Kit.at(cfg, a, rI, galleryY, jog)
		post(m, "LegIII", CFrame.new(Kit.at(cfg, a, rIII, W.III.foot)), shelfY - W.III.foot, Pp.d, white)
		between(m, "RunShelf", j1, j2, Pp.d, white)
		post(m, "LegII", CFrame.new(j2), galleryY - shelfY, Pp.d, white)
		between(m, "RunGallery", j3, j4, Pp.d, white)
		between(m, "RunJog", j4, j5, Pp.d, white)
		between(m, "RunBack", j5, j6, Pp.d, white)
		post(m, "LegI", CFrame.new(j6), ctx.L.ceiling - galleryY, Pp.d, white)
		for k, j in { j1, j2, j3, j4, j5, j6 } do
			ball(m, `Joint{k}`, j, Pp.joint, joint)
		end
		emit(host(m, B, C, "SteamHost", j3), B, C, "pipeSteam", "smoke", "Top")
		emit(host(m, B, C, "SteamHost", j6), B, C, "pipeSteam", "smoke", "Top")
		Art.pivotBottom(m, Kit.frame(cfg, a, rIII, W.III.foot))
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- ceiling

-- Skylights flush under the slab, shower heads on short pipes, foam puffs grown from the slab; every hung piece ends at
-- B.hangFloor or higher.
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local C, L = ctx.colors, ctx.L
	local white = look(C, "softWhite")
	local lowest = L.bottom + B.hangFloor
	local Sk = B.skylight
	for n, s in B.skylights do
		local top = Kit.frame(cfg, s[1], s[2], L.ceiling)
		local m = Art.model(`Skylight{n}`, "skylight", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- set in the ceiling
		post(m, "Rim", top * CFrame.new(0, -Sk.rim.height, 0), Sk.rim.height, Sk.rim.d, white)
		post(m, "Glow", top * CFrame.new(0, -Sk.rim.height - Sk.glow.height, 0), Sk.glow.height, Sk.glow.d, look(C, "glowNeon", true))
		Art.pivotBottom(m, top)
		m.Parent = parent
	end
	local SH = B.showerHead
	for n, h in B.showerHeads do
		local kind = SH[h[3]]
		assert(kind, `biome {B.name}: no shower head kind '{h[3]}'`)
		local tilt = math.rad(kind.tilt)
		local extent = kind.d * math.sin(tilt) + SH.thickness * math.cos(tilt)
		local yc = lowest + extent / 2
		local head = Kit.frame(cfg, h[1], h[2], yc) * CFrame.Angles(-tilt, 0, 0) -- its face turned toward the pit
		local m = Art.model(`ShowerHead{n}`, "shower_head", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- on its pipe from the ceiling
		rod(m, "Head", head * UPRIGHT, SH.thickness, kind.d, if h[3] == "teal" then look(C, "teal") else white)
		post(m, "Pipe", CFrame.new(Kit.at(cfg, h[1], h[2], yc)), L.ceiling - yc, SH.pipe, white)
		ball(m, "Joint", (head * CFrame.new(0, SH.thickness / 2, 0)).Position, SH.joint, white)
		local face = head * CFrame.new(0, -SH.thickness / 2, 0)
		if kind.holes then
			local holeLook = look(C, "glowPlain")
			post(m, "Hole", face * CFrame.new(0, -SH.holeDepth, 0), SH.holeDepth, kind.hole, holeLook)
			for k = 1, kind.holes do
				local th = math.rad(360 * k / kind.holes)
				post(m, "Hole", face * CFrame.new(kind.holeRadius * math.cos(th), -SH.holeDepth, kind.holeRadius * math.sin(th)), SH.holeDepth, kind.hole, holeLook)
			end
		end
		emit(host(m, B, C, "DropHost", (face * CFrame.new(0, -B.host, 0)).Position), B, C, "droplets", "sparkle", "Bottom")
		Art.pivotBottom(m, Kit.frame(cfg, h[1], h[2], lowest))
		m.Parent = parent
	end
	local FP = B.foamPuff
	for n, p in B.foamPuffs do
		local mid = Kit.frame(cfg, p[1], p[2], L.ceiling + FP.sink - FP.ball / 2)
		local m = Art.model(`FoamPuff{n}`, "foam_puff", B.name)
		m:SetAttribute("LF_AllowFloat", true) -- grown from the ceiling
		for k = 1, FP.count do
			ball(m, "Puff", (mid * CFrame.new((k - (FP.count + 1) / 2) * FP.spread, 0, 0)).Position, FP.ball, look(C, "cap"))
		end
		if p[3] then
			-- plain violet with a white glint since fix round 1 (as Neon it rendered hot pink), as the lead's bombs
			local G = B.lead.bombGlint
			local bomb = ball(m, "BathBomb", (mid * CFrame.new(0, 0, FP.ball / 2)).Position, FP.bomb, look(C, "pop"))
			ball(m, "BombGlint", bomb.Position + mid:VectorToWorldSpace(G.dir.Unit) * (G.out * FP.bomb / 2), G.size * FP.bomb, look(C, G.color))
			emit(bomb, B, C, "fizz", "sparkle", "Bottom")
		end
		Art.pivotBottom(m, mid)
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- checks

-- Dev check, prints nothing and changes nothing (spec v002 3.2): parts that break the cut rule. A part that is not a
-- ball, thinner than B.drop.thin across (its own smaller horizontal size), that spans a level's stop heights inside that
-- level's dirt reach, and is not wall-mounted (its far side within wallGap of a cliff that stands at those heights),
-- unless it carries CutOK; and every hung part whose lowest point is under B.hangFloor.
function B5.cutRisks(root: Instance, cfg: any): { string }
	local B = cfg.B05
	local D = B.drop
	local EPS = 0.01 -- the check's float tolerance: touching a stop range's end or the 6-stud line is not crossing it
	local LEVELS = { "III", "II", "I" } -- the game's names for the stop ranges in D.stops (deck first)
	local bottom = Biome.layout(cfg, B).bottom
	local out: { string } = {}
	local function bounds(p: BasePart): (number, number, number, number)
		local h = p.Size / 2
		local lo, hi, near, far = math.huge, -math.huge, math.huge, 0
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = p.CFrame:PointToWorldSpace(Vector3.new(sx * h.X, sy * h.Y, sz * h.Z)) - cfg.ORIGIN
					lo, hi = math.min(lo, c.Y - bottom), math.max(hi, c.Y - bottom)
					local r = math.sqrt(c.X * c.X + c.Z * c.Z)
					near, far = math.min(near, r), math.max(far, r)
				end
			end
		end
		return lo, hi, near, far
	end
	local function across(p: BasePart): number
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
	for _, folderName in { "Heroes", "Props", "Flow" } do
		local folder = root:FindFirstChild(folderName)
		if folder then
			for _, d in folder:GetDescendants() do
				if d:IsA("BasePart") and d.Transparency < 0.9 and d:GetAttribute("CutOK") ~= true and not (d:IsA("Part") and (d :: any).Shape == Enum.PartType.Ball) and across(d) < D.thin - EPS then
					local lo, hi, near, far = bounds(d)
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
			end
		end
	end
	local float = root:FindFirstChild("Floating")
	if float then
		for _, d in float:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.9 then
				local lo = bounds(d)
				if lo < B.hangFloor - EPS then
					table.insert(out, string.format("%s hangs down to +%.2f", d:GetFullName(), lo))
				end
			end
		end
	end
	return out
end

-- ---------------------------------------------------------------------------------------------------------- build

-- Returns the biome's folder and its marker folder (for World._Markers), not parented. B.heroesOnly builds the shell,
-- the landing, the lead and the three heroes only (a greybox for the views before the dressing).
function B5.build(cfg: any): (Folder, Folder)
	local B = cfg.B05
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	Biome.landing(cfg, B, root, ctx)
	local kit = roundKit(B, ctx.colors)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	lead(cfg, B, ctx, heroes)
	huddle(cfg, B, ctx, heroes)
	tapAndCascade(cfg, B, ctx, heroes)
	plugAndDrain(cfg, B, ctx, heroes)
	if not B.heroesOnly then
		soapWall(cfg, B, ctx, props)
		wallGroups(cfg, B, ctx, props)
		arcade(cfg, B, ctx, props)
		towelRail(cfg, B, ctx, props)
		Biome.groups(cfg, B, ctx, kit, props)
		animalSpots(cfg, B, ctx, props, markers)
		pipes(cfg, B, ctx, flow)
		ceiling(cfg, B, ctx, float)
	end
	for _, bulb in ctx.lights:GetChildren() do
		bulb:SetAttribute("LF_AllowFloat", true)
		bulb:SetAttribute("LF_AllowOverlap", true)
	end
	return root, Biome.markers(cfg, B, ctx)
end

return B5
