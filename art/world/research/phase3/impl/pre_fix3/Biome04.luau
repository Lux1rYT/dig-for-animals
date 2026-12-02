--!strict
-- Biome 4, Glow Circuit (BIOME_BIBLE.md; research/phase3/b04_glow_circuit_spec_v002.md): a buried toy machine city of
-- chunky dark blocks with lit windows, screens and humming lights, in three city levels (the street, the rooftops and
-- the skyline deck) under a circuit-board ceiling. The shell, the landing and the markers come from BiomeBuild; this
-- file dresses them: the Ring Reactor (lead: three open square rings with gaps between them, a Neon core in the
-- lowest, a flat stepped cap on the stack and the top ring hung from a board on the ceiling by two cables), the
-- Signal Stack, the Drone Dock and the Screen Gate on the rooftops, two light columns by the elevator rail, a fall of
-- glowing squares, four light strips from the ceiling to the street, cyan lines on every ledge, towers and low
-- building fronts on both walls (window clusters inside the five places, dark in the gaps), a lit front behind the
-- landing, alcoves on three walls, circuit boards with glow traces and short cable bundles on the ceiling (the first
-- thing a digger sees), drones, hoops and lit cubes hung on cables, story groups of kit props, a far city on the
-- backdrop and rising light squares.
-- Fix round 2 (research/phase3/impl/FIX2_BRIEF.md; review findings B04-01 to B04-17, XB-01, XB-06, XB-08):
--   heroes   the secondary heroes are lighter than the wall with one Neon accent each and a signature piece in the top
--            floor's strip (the Signal Stack's amber beacon, the Dock's top pad with drones, the Gate's screen top); the
--            Reactor reads as open stacked rings (litRing: Neon inner faces; a static Neon core that survives quality 1);
--   ledges   a Neon cyan line on every cap's edge (ledges(), over BiomeBuild's capTop, capLip and ledgeShade: calm
--            checkered tops, mid-blue fronts), so from the rim the band is a dark ring traced with cyan;
--   city     windows come in 2 x 2 amber clusters, the towers have cyan corner lines on their tops and varied crowns,
--            the shell takes the soft tile while the fronts keep the strong one (two checker pairs);
--   places   the W and NW streets have their own groups (a drone repair bay, a screen yard), the landing looks over a lit
--            front with a parked drone, light pools at the Reactor, the fall, the Gate and two window clusters;
--   ceiling  hung pieces are level and hang on cables, their lowest points 8 or more above the deck.
-- Fix round 2, second pass (the code review of the first): the secondary heroes are about 8 studs wider (15% or more
-- of the frame width in their quadrant's bottom raised view; the Dock's floors and shelves in the heroes' colour); the
-- Reactor has a lit sill on the street that the rim sees down the shaft (XB-06); every light's bulb sits on a part,
-- on a face, under a ledge or on a short bracket (seated, bracketed); the rising squares start in front of the cap.
-- Shape language: open square frames and routed lines (straight, turning at right angles); nothing round. Glow only
-- on edges and in sparse lit points, at most a sixth of any object (flows, lit frames and lines lying on a surface
-- carry GlowExempt; B4.glowShares checks the rest), and two parallel glow lines on one wall at least 16 studs apart
-- (asserted while the fronts are built).
-- Frames: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z towards the pit. Biome.onWall
-- puts a piece on a wall's flat face, and fits() asserts that it stays on one flat side of the 24-gon.
-- Every stud and colour comes from WorldConfig.B04 (ConfigB04.luau), WorldConfig.Shared and the bible's palette.
-- One folder, one seed (it picks only which window clusters of the towers and the fronts are lit): regenerating this
-- biome touches nothing else (and rebuilds ReplicatedStorage.WorldKit.GlowCircuit, as every biome rebuilds its kit).
-- Nothing here moves by script: a light that blinks is a still particle that lives a moment, the drones hang still,
-- the fall is a fixed pattern of lit drops with squares falling over it.
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Status: run in Studio 2026-12-01 (fix round 2: rebuilt from this file at 23:53: 2,819 parts; every world check passes, self-test 7 of 7).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B4 = {}

local NEON = Enum.Material.Neon
local FACE_PIT = 180 -- a kit model's front is -Z: turned this many degrees in a Kit.frame, it faces the pit

local function yaw(deg: number): CFrame
	return CFrame.Angles(0, math.rad(deg), 0)
end

local function cube(side: number): Vector3
	return Vector3.new(side, side, side)
end

-- A Neon look in one of the biome's Neon part colours.
local function neon(C: any, key: string): any
	return { color = C[key], material = NEON }
end

-- A part that a placed kit model must have (its rows in the config name it).
local function partOf(m: Instance, name: string): BasePart
	local p = m:FindFirstChild(name)
	assert(p and p:IsA("BasePart"), `{m:GetFullName()} has no part '{name}' (see its rows in WorldConfig.B04.kit)`)
	return p :: BasePart
end

-- ---------------------------------------------------------------------------------------------------------- walls

-- The flat side of the 24-gon that faces `angle`, and how far along it the direction `angle` meets the wall whose
-- apothem is `ring` (Biome.onWall's own arithmetic).
local function sideOf(cfg: any, angle: number, ring: number): (number, number)
	local step = 360 / cfg.PIT_SIDES
	local side = math.round(angle / step) * step
	return side, ring * math.tan(math.rad(angle - side))
end

-- A wall piece this wide at `angle` (`along` further on) must stay on one flat side: Biome.onWall does not check it,
-- and past a corner a piece runs into the next side's face (critique M6). With B.wallMargin a cornice one stud wider
-- than its slab still ends at the corner at most.
local function fits(cfg: any, B: any, angle: number, ring: number, width: number, what: string, along: number?)
	local _, at = sideOf(cfg, angle, ring)
	assert(math.abs(at + (along or 0)) + width / 2 <= Kit.halfSide(cfg, ring) - B.wallMargin, `biome {B.name}: {what} at {angle} degrees crosses a corner of the ring {ring}`)
end

-- The direction from the axis of a vertical line `x` studs along a wall piece at `angle` on the wall at `ring`.
local function lineAngle(cfg: any, angle: number, ring: number, x: number): number
	local side, at = sideOf(cfg, angle, ring)
	return side + math.deg(math.atan((at + x) / ring))
end

-- How far from the axis, in the direction `angle`, the flat face of the wall whose apothem is `ring` lies.
local function faceOut(cfg: any, angle: number, ring: number): number
	local side = sideOf(cfg, angle, ring)
	return ring / math.cos(math.rad(angle - side))
end

-- The three walls: 1 is ring 96 (its foot the street), 2 is ring 128 (its foot the rooftops), 3 the backdrop (the deck).
local function wallOf(B: any, ctx: any, which: number): (number, number)
	local T = ctx.L.terraces
	if which == 3 then
		return B.backdrop.ring, T[3].floor
	end
	return T[which + 1].inner, T[which].floor
end

-- ---------------------------------------------------------------------------------------------------------- particles

-- Biome.emitter turns every particle a random 0 to 360 degrees: light squares stay nearly square here (E.turn). Its
-- size spread is E.sizeJitter (BiomeBuild); E.colors names the two colours.
local function emit(host: BasePart, texture: string, E: any, direction: string, C: any, kind: string): ParticleEmitter
	local e = Biome.emitter(host, texture, E, direction, C[E.colors[1]], C[E.colors[2]], kind)
	if E.turn then
		e.Rotation = NumberRange.new(E.turn[1], E.turn[2])
	end
	return e
end

-- A light that blinks without a script: a still particle that lives a moment, on its own unseen cube at the light's
-- centre (an emitter spawns over its host's whole box: on a 2 x 2 window a 2.2-stud particle jumped by up to a stud).
local function blink(at: CFrame, parent: Instance, B: any, C: any, key: string, size: number, rate: number, life: { number }?, kind: string): ParticleEmitter
	local host = Kit.box(parent, kind .. "Host", cube(B.blinkHost), at, { color = C[key], transparency = 1 })
	host:SetAttribute("LF_AllowOverlap", true)
	host:SetAttribute("LF_AllowFloat", true)
	local E = table.clone(B.blink)
	E.rate, E.size, E.colors = rate, { size, size }, { key, key }
	if life then
		E.lifetime = life
	end
	return emit(host, B.texture.square, E, "Front", C, kind)
end

-- ---------------------------------------------------------------------------------------------------------- lights

-- A landmark light (B04-08) whose bulb sits on a part (FIX2 lesson 4: nothing reads as floating; the bulb is an opaque
-- Neon cube, WorldConfig.Shared.lightBulb studs). `at` is the bulb's middle, half a bulb off the face it sits on or
-- under the ledge it hangs from; the callers place it so.
local function seated(ctx: any, name: string, at: CFrame, spec: any, color: Color3, bulb: Color3): Part
	local p = Biome.light(ctx.lights, at, spec, color, bulb)
	p.Name = name
	return p
end

-- A light that pools on a face: its bulb on a short bracket out of the face (`face` a frame on it, +Z out of it), an
-- arm B.bracket.arm studs square with the bulb B.bracket.reach studs out on its end. Both go in the Lights folder.
local function bracketed(cfg: any, B: any, ctx: any, name: string, face: CFrame, spec: any, color: Color3, bulb: Color3): Part
	local K = B.bracket
	Kit.box(ctx.lights, name .. "Bracket", Vector3.new(K.arm, K.arm, K.reach), face * CFrame.new(0, 0, K.reach / 2), { color = ctx.colors.metal })
	return seated(ctx, name, face * CFrame.new(0, 0, K.reach + cfg.Shared.lightBulb / 2), spec, color, bulb)
end

-- ---------------------------------------------------------------------------------------------------------- shapes

-- Kit models made from another model's rows, raised on a block (critique M5: the rooftop's lip hid all but 1 of the
-- parked drone's 4.4 studs from the middle floor). B.kitLift[name] = { source, lift, block row }.
local function liftedKit(B: any): any
	local defs = table.clone(B.kit)
	for name, l in B.kitLift do
		local rows = { l[3] }
		for _, r in B.kit[l[1]] do
			local copy = table.clone(r)
			copy[6] += l[2]
			table.insert(rows, copy)
		end
		defs[name] = rows
	end
	return defs
end

-- A square ring standing in the plane that faces the pit: `centre` is its middle (+X along the ring, +Y up, +Z towards
-- the pit). Four bars of the full outer length overlap at the corners (no notches at the joints).
local function squareRing(m: Instance, name: string, centre: CFrame, outer: number, bar: number, depth: number, look: any, element: string?)
	for k = 0, 3 do
		local side = centre * CFrame.Angles(0, 0, math.rad(90 * k))
		local b = Kit.box(m, name, Vector3.new(outer, bar, depth), side * CFrame.new(0, (outer - bar) / 2, 0), look)
		if element then
			b:SetAttribute("Element", element)
		end
	end
end

-- A square ring lit on the inside (B04-04): a body ring `bar - lit` wide round a Neon ring `lit` wide, so its inner
-- edge glows on the face the pit sees and its inner faces glow all through its depth, at every graphics quality.
local function litRing(m: Instance, name: string, centre: CFrame, outer: number, bar: number, lit: number, depth: number, body: any, glow: any, element: string?)
	squareRing(m, name, centre, outer, bar - lit, depth, body, element)
	squareRing(m, name .. "Glow", centre, outer - (bar - lit) * 2, lit, depth, glow, element)
end

-- A vertical cable `H.cable` square from `bottom` (a point, relative to ORIGIN) up to `top` (a height), in the
-- cable colour: what every hung piece hangs from (FIX2 lesson 4: nothing reads as floating).
local function cable(m: Instance, cfg: any, H: any, C: any, bottom: Vector3, top: number): Part
	local length = top - bottom.Y
	local at = cfg.ORIGIN + Vector3.new(bottom.X, bottom.Y + length / 2, bottom.Z)
	local p = Kit.box(m, "Cable", Vector3.new(H.cable, length, H.cable), CFrame.new(at), { color = C[H.color] })
	p:SetAttribute("Element", "hanging")
	return p
end

-- How high a hung piece's cable reaches at (angle, ring): the ceiling, or the underside of a circuit board over it.
local function hangTop(cfg: any, B: any, L: any, angle: number, ring: number): number
	local p = Kit.at(cfg, angle, ring, 0)
	for _, b in B.boards do
		local d = p - Kit.at(cfg, b[1], b[2], 0)
		if math.abs(d:Dot(Kit.tangent(b[1]))) <= b[3] / 2 and math.abs(d:Dot(Kit.dir(b[1]))) <= b[4] / 2 then
			return L.ceiling - B.board.thickness
		end
	end
	return L.ceiling
end

-- ---------------------------------------------------------------------------------------------------------- windows

-- One window cluster (B04-11): `rows` rows of two Neon amber windows F.window apart by F.clusterGap, round `cf` (a
-- frame on a face, at the cluster's middle; the windows stand on the face, +Z).
local function cluster(m: Instance, cf: CFrame, F: any, C: any, rows: number)
	local sx = (F.window.X + F.clusterGap) / 2
	local sy = if rows > 1 then (F.window.Y + F.clusterGap) / 2 else 0
	for _, x in { -1, 1 } do
		for _, y in (if rows > 1 then { -1, 1 } else { 0 }) do
			Kit.box(m, "Window", F.window, cf * CFrame.new(x * sx, y * sy, F.window.Z / 2), neon(C, "windowNeon"))
		end
	end
end

-- The cluster grid of a front `w` wide and `h` tall: columns F.clusterEvery apart (at least one), rows every
-- F.clusterEvery from F.clusterFirst while a cluster stays F.headroom under the top. Returns the column count and the
-- rows' middles.
local function clusterGrid(w: number, h: number, F: any): (number, { number })
	local half = F.window.Y + F.clusterGap / 2
	local rows = {}
	local y = F.clusterFirst
	while y + half + F.headroom <= h do
		table.insert(rows, y)
		y += F.clusterEvery
	end
	return math.max(1, math.floor(w / F.clusterEvery)), rows
end

-- `n` window clusters on a front's pit face (`face` at its foot, the face `z` in front of it), at most as many as
-- keep the front's glow (with its edge line, if it has one) under F.glowCap, picked by `rng` from one colour of a
-- checkerboard over the cluster grid (the colour with more cells), so no two clusters touch side by side or one over
-- the other. Unlit cells get no part.
local function clusters(m: Instance, face: CFrame, z: number, w: number, h: number, n: number, edge: boolean, F: any, C: any, rng: Random)
	local lit = F.window.X * F.window.Y * 4
	n = math.min(n, math.floor((w * h * F.glowCap - (if edge then F.edge.X * h else 0)) / lit))
	if n <= 0 then
		return
	end
	local cols, rows = clusterGrid(w, h, F)
	local pools: { { { number } } } = { {}, {} }
	for r = 1, #rows do
		for c = 1, cols do
			table.insert(pools[(c + r) % 2 + 1], { c, r })
		end
	end
	local pool = pools[1]
	if #pools[2] > #pools[1] or (#pools[2] == #pools[1] and rng:NextInteger(1, 2) == 2) then
		pool = pools[2]
	end
	for i = #pool, 2, -1 do
		local j = rng:NextInteger(1, i)
		pool[i], pool[j] = pool[j], pool[i]
	end
	for i = 1, math.min(n, #pool) do
		local c, r = pool[i][1], pool[i][2]
		cluster(m, face * CFrame.new((c - (cols + 1) / 2) * F.clusterEvery, rows[r], z), F, C, 2)
	end
end

-- ---------------------------------------------------------------------------------------------------------- heroes

local function reactor(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local T, C, L = B.lead, ctx.colors, ctx.L
	local street = L.terraces[1].floor
	local m = Art.model("RingReactor", "lead_ring_reactor", B.name)
	m:SetAttribute("Landmark", "lead")
	local base = Kit.frame(cfg, T.angle, T.ring, street)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
	end
	local glow = neon(C, "glowNeon")
	local body = { color = C.reactor }
	-- the plinth: two steps with the strong tile on their pit faces, cooling fins and amber sockets at the bottom floor's
	-- eye height, and a Neon cyan strip along the high step's top front edge (close view, B04-15)
	local y = 0
	for i, s in T.plinth do
		local step = box("Plinth", s, 0, y, 0, { color = if i == 1 then C.metalDark else C.metal })
		Art.tileWall(cfg, step, "Back", true)
		y += s.Y
	end
	local low, high = T.plinth[1], T.plinth[2]
	for _, x in T.fins do
		box("Fin", T.fin, x, (low.Y - T.fin.Y) / 2, low.Z / 2 + T.fin.Z / 2, { color = C.metalDark })
	end
	for _, x in T.ports do
		box("Port", T.port, x, low.Y + (high.Y - T.port.Y) / 2, high.Z / 2 + T.port.Z / 2, neon(C, "windowNeon"))
	end
	box("PlinthEdge", Vector3.new(high.X, T.plinthEdge, T.plinthEdge), 0, y - T.plinthEdge, high.Z / 2 + T.plinthEdge / 2, glow)
	-- the sill (XB-06): a lit square frame lying on the street in front of the plinth, a Neon cyan frame on a navy plate:
	-- the piece of the Reactor that the surface rim sees down the open shaft
	local Si = T.sill
	local sill = Kit.frame(cfg, T.angle, Si.out, street)
	Kit.box(m, "Sill", Si.size, sill * CFrame.new(0, Si.size.Y / 2, 0), { color = C.metalDark })
	local lineY = Si.size.Y + Si.lineThick / 2
	for _, s in { -1, 1 } do
		Kit.box(m, "SillLine", Vector3.new(Si.size.X, Si.lineThick, Si.line), sill * CFrame.new(0, lineY, s * (Si.size.Z / 2 - Si.line / 2)), glow)
		Kit.box(m, "SillLine", Vector3.new(Si.line, Si.lineThick, Si.size.Z - Si.line * 2), sill * CFrame.new(s * (Si.size.X / 2 - Si.line / 2), lineY, 0), glow)
	end
	-- R1 and R2 (B04-04): open rings with a gap between them, each a body in the Reactor's colour round a Neon inner
	-- ring; clamps on their lower corners, proud of every face they meet, amber status lights on R1's
	for i, r in T.rings do
		local outer, bar, bottom, lit = r[1], r[2], r[3], r[4]
		local centre = base * CFrame.new(0, bottom + outer / 2, 0)
		litRing(m, "Ring" .. i, centre, outer, bar, lit, T.depth, body, glow, "lead")
		local at = outer / 2 - T.clamp / 2 + T.clampProud
		for _, sx in { -1, 1 } do
			local c = Kit.box(m, "Clamp", Vector3.new(T.clamp, T.clamp, T.depth + T.clampProud * 2), centre * CFrame.new(sx * at, -at, 0), { color = C.metalDark })
			if i == T.statusRing then
				Kit.box(m, "Status", T.status, c.CFrame * CFrame.new(0, 0, T.depth / 2 + T.clampProud + T.status.Z / 2), neon(C, "windowNeon"))
			end
		end
	end
	local r1, r2 = T.rings[1], T.rings[2]
	-- the core: a static Neon block on R1's bottom bar, the brightest glow of the biome at every graphics quality (no
	-- particle or light needed), under a pale cap
	local coreY = r1[3] + r1[2]
	box("Core", T.core, 0, coreY, 0, neon(C, "coreNeon")):SetAttribute("Element", "lead")
	box("CoreCap", T.coreCap, 0, coreY + T.core.Y, 0, { color = C.metalLight })
	-- close-view detail on R1's bottom bar (B04-15): two inset panels with vent slots and a bolt at each corner
	local barFront = T.depth / 2
	local panelY = r1[3] + (r1[2] - r1[4] - T.panel.Y) / 2 -- centred on the bar's body, under its Neon edge
	for _, x in T.panels do
		box("Panel", T.panel, x, panelY, barFront + T.panel.Z / 2, { color = C.metalDark })
		local front = barFront + T.panel.Z + T.slot.Z / 2
		for k = 1, T.slots do
			box("Vent", T.slot, x, panelY + T.panel.Y / 2 + (k - (T.slots + 1) / 2) * T.slotEvery - T.slot.Y / 2, front, { color = C.glass })
		end
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				box("Bolt", cube(T.bolt), x + sx * (T.panel.X / 2 - T.bolt), panelY + T.panel.Y / 2 + sy * (T.panel.Y / 2 - T.bolt) - T.bolt / 2, barFront + T.panel.Z + T.bolt / 2, { color = C.metalLight })
			end
		end
	end
	-- conduits across the gap between R1 and R2 (two thin ones at the sides, so the gap reads)
	local from = r1[3] + r1[1]
	for _, c in T.conduits do
		box("Conduit", Vector3.new(c[2], r2[3] - from, c[2]), c[1], from, 0, { color = C.metal })
	end
	-- the stack's flat stepped cap on R2 (B04-04: it replaces the pitched roof R3's diamond made)
	local capY = r2[3] + r2[1]
	for _, s in T.cap do
		box("Cap", s, 0, capY, 0, { color = C.metalDark }):SetAttribute("Element", "lead")
		capY += s.Y
	end
	-- the rising squares start in front of the core and of the stack's cap, so they rise in front of the rings and pass
	-- the cap (inside the bars they were hidden; in front of the core only, half of them ran into the cap's front)
	local deepest = T.core.Z
	for _, s in T.cap do
		deepest = math.max(deepest, s.Z)
	end
	local plate = box("RisePlate", T.risePlate, 0, coreY + T.core.Y + T.coreCap.Y, deepest / 2 + T.risePlate.Z / 2, { color = C.glow, transparency = 1 })
	plate:SetAttribute("LF_AllowOverlap", true)
	-- R3 (B04-02, B04-04, XB-08): upright, facing the pit at the top floor's eye, hung from the Reactor's own board by two
	-- cables over its side bars, a gap over the stack's cap
	local R3 = T.top
	local ceilingAt = Kit.frame(cfg, T.angle, T.ring, L.ceiling)
	local centre = ceilingAt * CFrame.new(0, -R3.drop - R3.outer / 2, 0)
	litRing(m, "TopRing", centre, R3.outer, R3.bar, R3.lit, T.depth, body, glow, "leadTop")
	local under = -T.board.Y -- the board's underside, from the ceiling
	local length = R3.drop + under - T.cableClamp.Y
	for _, sx in { -1, 1 } do
		local x = sx * (R3.outer / 2 - R3.bar / 2)
		Kit.box(m, "Cable", Vector3.new(T.cable, length, T.cable), ceilingAt * CFrame.new(x, -R3.drop + length / 2, 0), { color = C.metalLight }):SetAttribute("Element", "hanging")
		Kit.box(m, "CableClamp", T.cableClamp, ceilingAt * CFrame.new(x, under - T.cableClamp.Y / 2, 0), { color = C.metalDark })
	end
	-- the board R3 hangs from (no other ceiling piece within 20 studs), with a hub and a cross of glow traces from it
	-- (collinear in pairs, so no two parallel lines) and a pad under each end
	Kit.box(m, "Board", T.board, ceilingAt * CFrame.new(0, -T.board.Y / 2, 0), { color = C.board })
	local hub = Kit.box(m, "Hub", T.hub, ceilingAt * CFrame.new(0, under - T.hub.Y / 2, 0), { color = C.metalDark })
	local traceY = under - T.boardTraceThick / 2
	local padY = under - T.boardTraceThick - T.boardPad.Y / 2
	local runAlong, runAcross = T.boardRuns[1], T.boardRuns[2]
	for _, s in { -1, 1 } do
		local x0, z0 = T.hub.X / 2, T.hub.Z / 2
		Kit.box(m, "BoardTrace", Vector3.new(runAlong, T.boardTraceThick, T.boardTrace), ceilingAt * CFrame.new(s * (x0 + runAlong / 2), traceY, 0), neon(C, "traceNeon"))
		Kit.box(m, "BoardTrace", Vector3.new(T.boardTrace, T.boardTraceThick, runAcross), ceilingAt * CFrame.new(0, traceY, s * (z0 + runAcross / 2)), neon(C, "traceNeon"))
		Kit.box(m, "BoardPad", T.boardPad, ceilingAt * CFrame.new(s * (x0 + runAlong), padY, 0), { color = C.metalLight })
		Kit.box(m, "BoardPad", T.boardPad, ceilingAt * CFrame.new(0, padY, s * (z0 + runAcross)), { color = C.metalLight })
	end
	for _, along in T.posts do
		Art.place(kit, "LightPost", Kit.frame(cfg, T.angle, T.postOut, street, along) * yaw(T.postYaw), m)
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	-- light pools (B04-08), each bulb on a part: the core's on the core's pit face (it lights the plinth and the street),
	-- R2's on R2's bottom bar in its opening, R3's on R3's bottom bar
	local LT, bulb = T.light, cfg.Shared.lightBulb
	seated(ctx, "ReactorCoreLight", base * CFrame.new(0, coreY + T.core.Y / 2, T.core.Z / 2 + bulb / 2), LT.core, C.glow, C.glowNeon)
	seated(ctx, "ReactorRingLight", base * CFrame.new(0, r2[3] + r2[2] + bulb / 2, 0), LT.ring, C.glow, C.glowNeon)
	seated(ctx, "ReactorTopLight", centre * CFrame.new(0, R3.bar - R3.outer / 2 + bulb / 2, 0), LT.top, C.glow, C.glowNeon)
	emit(plate, B.texture.square, T.rise, "Top", C, "ReactorRise")
	emit(hub, B.texture.sparkle, T.sparks, "Bottom", C, "ReactorSparks")
end

-- The Signal Stack (B04-01): three stacks of server cubes in the heroes' light colour on a dark base, amber window
-- clusters and blinking windows, an open rack under one cube, a dish and an antenna on the side stacks, and over the
-- tallest stack an amber beacon on a mast that rises into the top floor's strip (B04-02). Its one accent is amber.
local function signalStack(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.signal, ctx.colors, ctx.L
	local m = Art.model("SignalStack", "hero_signal_stack", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, T.angle, T.ring, L.terraces[2].floor)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
	end
	box("Base", T.base, 0, 0, 0, { color = C.metalDark }):SetAttribute("Element", "hero")
	for _, x in T.doors do
		box("Door", T.door, x, 0, T.base.Z / 2 + T.door.Z / 2, { color = C.glass })
	end
	for _, c in T.cubes do
		box("Cube", c[1], c[2], c[3], 0, { color = C[c[4]] }):SetAttribute("Element", "hero")
	end
	-- the open rack: four posts carry one cube over the cube under it
	local R = T.rack
	local over = T.cubes[R.cube]
	for _, x in R.posts do
		for _, sz in { -1, 1 } do
			box("RackPost", R.post, over[2] + x, over[3] - R.post.Y, sz * R.inset, { color = C.metalDark })
		end
	end
	-- window clusters and blinking windows on the cubes' pit faces: { cube, studs along, up } from a face's middle
	local function onFace(k: number, x: number, y: number): CFrame
		local c = T.cubes[k]
		local s: Vector3 = c[1]
		return base * CFrame.new(c[2] + x, c[3] + s.Y / 2 + y, s.Z / 2)
	end
	for _, w in T.clusters do
		cluster(m, onFace(w[1], w[2], w[3]), B.facade, C, 2)
	end
	for _, w in T.blink do
		local at = onFace(w[1], w[2], w[3]) * CFrame.new(0, 0, T.window.Z / 2)
		Kit.box(m, "Window", T.window, at, { color = C.glass })
		blink(at, m, B, C, T.blinkColor, T.blinkSize, w[4], nil, "SignalBlink")
	end
	-- the beacon mast on the top cube: the stack's marker in the top floor's strip
	local topCube = T.cubes[T.beaconOn]
	local mastFoot = topCube[3] + topCube[1].Y
	box("Mast", T.mast, topCube[2], mastFoot, 0, { color = C.metalLight }):SetAttribute("Element", "heroTop")
	local beaconAt = base * CFrame.new(topCube[2], mastFoot + T.mast.Y + T.beacon / 2, 0)
	Kit.box(m, "Beacon", cube(T.beacon), beaconAt, neon(C, "windowNeon")):SetAttribute("Element", "heroTop")
	blink(beaconAt, m, B, C, T.blinkColor, T.beacon, T.beaconBlink, nil, "SignalBeacon")
	-- a dish of stepped slabs turned towards the pit on another stack, a horn and an amber tip
	local dishCube = T.cubes[T.dishOn]
	local dishFoot = dishCube[3] + dishCube[1].Y
	box("DishMast", T.dishMast, dishCube[2], dishFoot, 0, { color = C.metalLight })
	local dish = base * CFrame.new(dishCube[2], dishFoot + T.dishMast.Y, 0) * yaw(FACE_PIT) * CFrame.Angles(math.rad(-T.dishTilt), 0, 0)
	local up = 0
	for _, s in T.dish do
		Kit.box(m, "Dish", s, dish * CFrame.new(0, up + s.Y / 2, 0), { color = C.dish })
		up += s.Y
	end
	Kit.box(m, "Horn", T.horn, dish * CFrame.new(0, up + T.horn.Y / 2, 0), { color = C.metalLight })
	Kit.box(m, "Tip", cube(T.tip), dish * CFrame.new(0, up + T.horn.Y + T.tip / 2, 0), neon(C, "windowNeon"))
	-- an antenna with cross bars on the third stack
	local antCube = T.cubes[T.antennaOn]
	local antFoot = antCube[3] + antCube[1].Y
	box("Antenna", T.antenna, antCube[2], antFoot, 0, { color = C.metalLight })
	for _, b in T.antennaBars do
		box("AntennaBar", b[1], antCube[2], antFoot + b[2], 0, { color = C.metal })
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	-- its amber pool: the bulb on a short bracket out of one cube's pit face, between that cube's window clusters
	bracketed(cfg, B, ctx, "SignalLight", onFace(T.light.cube, 0, T.light.up), T.light, T.light.color, C.windowNeon)
end

-- The Drone Dock (B04-01): an open tower in the heroes' light colour, its floors and deep landing shelves on alternating
-- sides in that colour too (as dark plates they barely read against the wall), and on its top a wide pad with drones
-- parked on it and amber landing lights at its corners: the Dock's marker in the top floor's strip (B04-02). Its one
-- accent is amber.
local function droneDock(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local D, C, L = B.dock, ctx.colors, ctx.L
	local m = Art.model("DroneDock", "hero_drone_dock", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, D.angle, D.ring, L.terraces[2].floor)
	local amber = neon(C, "windowNeon")
	-- an open tower: four corner posts and open floors
	local corner = D.frame / 2 - D.post / 2
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Kit.box(m, "Post", Vector3.new(D.post, D.height, D.post), base * CFrame.new(sx * corner, D.height / 2, sz * corner), { color = C.heroBody }):SetAttribute("Element", "hero")
		end
	end
	for _, top in D.floors do
		Kit.box(m, "Floor", Vector3.new(D.frame, D.floor, D.frame), base * CFrame.new(0, top - D.floor / 2, 0), { color = C.heroBody })
	end
	-- landing shelves on alternating sides (0 towards the pit, 90 clockwise, 270 counter-clockwise), each on a beam under
	-- its inner half and with an amber line on its outer edge
	local shelfTop = {}
	for k, s in D.shelves do
		local f = base * yaw(s[2])
		local out = D.frame / 2 + D.shelf.Z / 2
		Kit.box(m, "Shelf", D.shelf, f * CFrame.new(0, s[1] - D.shelf.Y / 2, out), { color = C.heroBody })
		Kit.box(m, "Bracket", D.bracket, f * CFrame.new(0, s[1] - D.shelf.Y - D.bracket.Y / 2, D.frame / 2 + D.bracket.Z / 2), { color = C.metal })
		Kit.box(m, "ShelfLight", D.edgeLight, f * CFrame.new(0, s[1] - D.shelf.Y / 2, D.frame / 2 + D.shelf.Z + D.edgeLight.Z / 2), amber)
		shelfTop[k] = f * CFrame.new(0, s[1], out)
	end
	-- the wide top pad over the tower, amber landing lights at its corners, drones parked on it
	Kit.box(m, "Pad", D.pad, base * CFrame.new(0, D.height - D.pad.Y / 2, 0), { color = C.heroBody }):SetAttribute("Element", "heroTop")
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Kit.box(m, "PadLight", D.padLight, base * CFrame.new(sx * (D.pad.X / 2 - D.padLight.X / 2), D.height + D.padLight.Y / 2, sz * (D.pad.Z / 2 - D.padLight.Z / 2)), amber)
		end
	end
	for n, d in D.padDrones do
		local drone = Art.place(kit, "Drone", base * CFrame.new(d[1], D.height, d[2]) * yaw(d[3]), m, d[4])
		drone.Name = `PadDrone{n}`
		partOf(drone, "Body"):SetAttribute("Element", "heroTop")
	end
	-- a mast and a beacon in the middle of the pad
	Kit.box(m, "Mast", D.mast, base * CFrame.new(0, D.height + D.mast.Y / 2, 0), { color = C.metalLight }):SetAttribute("Element", "heroTop")
	local beaconAt = base * CFrame.new(0, D.height + D.mast.Y + D.beacon / 2, 0)
	Kit.box(m, "Beacon", cube(D.beacon), beaconAt, amber):SetAttribute("Element", "heroTop")
	local Bk = B.blinks.dock
	blink(beaconAt, m, B, C, Bk[4], Bk[1], Bk[2], Bk[3], "DockBeacon")
	-- drones on the shelves: one parked, one lifting off another with a wash of squares under it
	for n, d in D.drones do
		local drone = Art.place(kit, "Drone", shelfTop[d[1]] * CFrame.new(0, d[2], 0) * yaw(d[3]), m)
		drone.Name = `DockDrone{n}`
		if d[2] > 0 then
			emit(partOf(drone, "Body"), B.texture.square, B.wash, "Bottom", C, "DockWash")
		end
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	-- its light pool: the bulb under one floor's pit edge, between the front posts
	local bulb = cfg.Shared.lightBulb
	seated(ctx, "DockLight", base * CFrame.new(0, D.floors[D.light.under] - D.floor - bulb / 2, D.frame / 2 - bulb / 2), D.light, C.glow, C.glowNeon)
end

-- The Screen Gate (B04-01): two pylons in the heroes' light colour joined by a header, and between them a screen that
-- fills the opening (it read as the wall lit cyan): big lit squares showing two chevrons pointing down at the pit and
-- a dim third one under them. Capped towers with cyan beacons and the screen's top row rise into the top floor's
-- strip (B04-02). Its one accent is cyan.
local function screenGate(cfg: any, B: any, ctx: any, parent: Instance)
	local G, C, L = B.gate, ctx.colors, ctx.L
	local m = Art.model("ScreenGate", "hero_screen_gate", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, G.angle, G.ring, L.terraces[2].floor)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
	end
	local lit = neon(C, "pixelNeon")
	local capY = G.pylon.Y + G.header.Y
	for _, sx in { -1, 1 } do
		local x = sx * G.pylonSide
		box("Foot", G.foot, x, 0, 0, { color = C.metalDark })
		box("Pylon", G.pylon, x, 0, 0, { color = C.heroBody }):SetAttribute("Element", "hero")
		box("Cap", G.cap, x, capY, 0, { color = C.metalLight }):SetAttribute("Element", "heroTop")
		box("Antenna", G.antenna, x, capY + G.cap.Y, 0, { color = C.metalLight }):SetAttribute("Element", "heroTop")
		box("Beacon", cube(G.beacon), x, capY + G.cap.Y + G.antenna.Y, 0, lit):SetAttribute("Element", "heroTop")
	end
	box("Header", G.header, 0, G.pylon.Y, 0, { color = C.metalDark }):SetAttribute("Element", "heroTop")
	-- the screen, set back from the pylons' pit faces, and its picture (pixels counted from the top left as seen from
	-- the pit), blinks on the lower chevron's tip
	local screenZ = G.pylon.Z / 2 - G.inset - G.screen.Z / 2
	box("Screen", G.screen, 0, G.screenAt, screenZ, { color = C.screenOff }):SetAttribute("Element", "hero")
	local cols = math.floor(G.screen.X / G.cell)
	local front = screenZ + G.screen.Z / 2 + G.pixel.Z / 2
	local function pixel(col: number, row: number): CFrame
		return base * CFrame.new((col - (cols + 1) / 2) * G.cell, G.screenAt + G.screen.Y - (row - 0.5) * G.cell, front)
	end
	for _, p in G.picture do
		Kit.box(m, "Pixel", G.pixel, pixel(p[1], p[2]), lit)
	end
	for _, p in G.trail do
		Kit.box(m, "Pixel", G.pixel, pixel(p[1], p[2]), { color = C.screenDim })
	end
	for _, b in G.blink do
		blink(pixel(b[1], b[2]), m, B, C, G.blinkColor, G.blinkSize, b[3], G.blinkLife, "GateBlink")
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	-- the cyan pool under the lintel: the bulb under the header's pit edge, in front of the screen
	local bulb = cfg.Shared.lightBulb
	seated(ctx, "GateLight", base * CFrame.new(0, G.pylon.Y - bulb / 2, G.header.Z / 2 - bulb / 2), G.light, C.glow, C.glowNeon)
end

-- ---------------------------------------------------------------------------------------------------------- flow

-- Two see-through glowing columns either side of the elevator rail, from the street to the ceiling.
local function columns(cfg: any, B: any, ctx: any, parent: Instance)
	local K, C, L = B.columns, ctx.colors, ctx.L
	local street = L.terraces[1].floor
	local beam = L.ceiling - street - K.base.Y - K.cap.Y
	for n, sx in { -1, 1 } do
		local m = Art.model(`LightColumn{n}`, "light_column", B.name)
		m:SetAttribute("Flow", "column")
		local at = Kit.frame(cfg, K.angle, K.ring, street, sx * K.along)
		local foot = Kit.box(m, "Base", K.base, at * CFrame.new(0, K.base.Y / 2, 0), { color = C.metalDark })
		local b = Kit.box(m, "Beam", Vector3.new(K.beam, beam, K.beam), at * CFrame.new(0, K.base.Y + beam / 2, 0), { color = C.glowNeon, material = NEON, transparency = K.transparency })
		b:SetAttribute("Element", "flow")
		b:SetAttribute("LF_AllowOverlap", true)
		for _, h in K.collars do
			Kit.box(m, "Collar", K.collar, Kit.frame(cfg, K.angle, K.ring, L.bottom + h, sx * K.along), { color = C.metalDark })
		end
		Kit.box(m, "Cap", K.cap, at * CFrame.new(0, K.base.Y + beam + K.cap.Y / 2, 0), { color = C.metalDark })
		Art.pivotBottom(m, at)
		m.Parent = parent
		emit(foot, B.texture.square, K.rise, "Top", C, "ColumnRise")
	end
end

-- The square fall: a machine on the skyline deck pours glowing squares down the wall under it, across the rooftops in
-- a trough and down the next wall into a collector on the street (never to the dig floor). A cyan light pool at the
-- collector lights the wall round the fall (B04-08).
local function squareFall(cfg: any, B: any, ctx: any, parent: Instance)
	local F, C, L, Sh = B.squareFall, ctx.colors, ctx.L, cfg.Shared
	local T = L.terraces
	local street, roof, deck = T[1].floor, T[2].floor, T[3].floor
	local lipRoof, lipDeck = T[2].inner - Sh.capOverhang, T[3].inner - Sh.capOverhang
	local S = F.strip
	local m = Art.model("SquareFall", "square_fall", B.name)
	m:SetAttribute("Flow", "squarefall")
	m:SetAttribute("LF_AllowFloat", true)
	m:SetAttribute("LF_AllowBury", true) -- it runs over three floors: the audit measures from the highest
	m:SetAttribute("GlowExempt", true) -- a flow: 30 percent of each strip is lit (G1)
	local function at(ring: number, y: number, along: number?): CFrame
		return Kit.frame(cfg, F.angle, ring, y, along)
	end
	-- the source on the skyline deck, just behind its lip: a machine with a hood and a lit slot on its pit face
	local spoutAt = at(T[3].inner + F.spout.Z / 2, deck)
	Kit.box(m, "Spout", F.spout, spoutAt * CFrame.new(0, F.spout.Y / 2, 0), { color = C.metalDark })
	Kit.box(m, "Hood", F.hood, spoutAt * CFrame.new(0, F.spout.Y + F.hood.Y / 2, 0), { color = C.metal })
	Kit.box(m, "Slot", F.slot, spoutAt * CFrame.new(0, F.slotAt + F.slot.Y / 2, F.spout.Z / 2 + F.slot.Z / 2), neon(C, "fallA"))
	-- a dark screen strip down a wall in front of its cap's lip, with lit drops banded by height and a dim square above
	-- each (the frozen frame of a fall), and an unseen plate at its top that drops falling squares in front of it
	local function panel(name: string, lip: number, top: number, bottom: number, pattern: { { number } }, kind: string)
		fits(cfg, B, F.angle, lip, S.width, "the square fall")
		local h = top - bottom
		local front = S.proud + S.thickness -- the strip's face, in front of the lip
		local strip = Kit.box(m, name, Vector3.new(S.width, h, S.thickness), Biome.onWall(cfg, F.angle, lip, S.proud + S.thickness / 2, bottom + h / 2), { color = C.screenOff })
		strip:SetAttribute("Element", "flow")
		local perBand = math.floor(h / F.cell) / #F.bands
		local tall = F.drop.Y / F.cell -- a drop's rows
		for col, starts in pattern do
			local x = (col - (F.columns + 1) / 2) * F.cell
			for _, r in starts do
				local middle = r + (tall - 1) / 2
				local key = F.bands[math.clamp(math.ceil(middle / perBand), 1, #F.bands)]
				local dropTop = top - (r - 1) * F.cell
				Kit.box(m, "Drop", F.drop, Biome.onWall(cfg, F.angle, lip, front + F.drop.Z / 2, dropTop - F.drop.Y / 2, x), neon(C, key))
				if r > 1 then
					Kit.box(m, "Trail", F.trailSquare, Biome.onWall(cfg, F.angle, lip, front + F.trailSquare.Z / 2, dropTop + F.trailSquare.Y / 2, x), { color = C.fallTrail })
				end
			end
		end
		local plate = Kit.box(m, "DropSource", Vector3.new(S.width - F.dropInset, F.dropPlate, F.sheet), Biome.onWall(cfg, F.angle, lip, front + F.sheet / 2, top - F.dropPlate / 2), { color = C.foam, transparency = 1 })
		local spec = table.clone(F.drops)
		local speed = (spec.speed[1] + spec.speed[2]) / 2
		spec.lifetime = { h / speed, h / speed }
		emit(plate, B.texture.square, spec, "Bottom", C, kind)
	end
	panel("UpperStrip", lipDeck, deck, roof, F.upper, "FallUpper")
	panel("LowerStrip", lipRoof, roof, street, F.lower, "FallLower")
	-- the trough across the rooftops, from the upper strip to the rooftop's lip (hidden from all three floors; it keeps the
	-- fall continuous): a floor, two rails, lit squares
	local Tr = F.trough
	local from, to = lipRoof, lipDeck - S.proud
	local mid, len = (from + to) / 2, to - from
	Kit.box(m, "TroughFloor", Vector3.new(Tr.width, Tr.floor, len), at(mid, roof + Tr.floor / 2), { color = C.screenOff })
	for _, sx in { -1, 1 } do
		Kit.box(m, "TroughRail", Vector3.new(Tr.rail, Tr.rail, len), at(mid, roof + Tr.floor + Tr.rail / 2, sx * (Tr.width / 2 - Tr.rail / 2)), { color = C.metalDark })
	end
	for _, d in Tr.squares do
		Kit.box(m, "TroughSquare", F.litSquare, at(T[3].inner - d, roof + Tr.floor + F.litSquare.Y / 2), neon(C, "fallB"))
	end
	-- the collector on the street at the lower strip's foot: a basin with a dark inner plate, lit squares on it and foam
	-- along the strip's foot; the squares splash out of it
	local basinAt = at(lipRoof - S.proud - S.thickness - F.basin.Z / 2, street)
	Kit.box(m, "Basin", F.basin, basinAt * CFrame.new(0, F.basin.Y / 2, 0), { color = C.metalDark })
	local inner = Kit.box(m, "BasinInner", F.inner, basinAt * CFrame.new(0, F.basin.Y + F.inner.Y / 2, 0), { color = C.screenOff })
	for k, s in F.basinSquares do
		Kit.box(m, "BasinSquare", F.litSquare, basinAt * CFrame.new(s[1], F.basin.Y + F.inner.Y + F.litSquare.Y / 2, s[2]), neon(C, F.bands[(k - 1) % #F.bands + 1]))
	end
	for _, x in F.foams do
		Kit.box(m, "Foam", F.foam, basinAt * CFrame.new(x, F.basin.Y + F.foam.Y / 2, -(F.basin.Z / 2 - F.foam.Z / 2)), { color = C.foam })
	end
	Art.pivotBottom(m, basinAt)
	m.Parent = parent
	emit(inner, B.texture.square, F.splash, "Top", C, "FallSplash")
	-- the cyan pool round the fall: the bulb on the basin's pit-side rim, clear of the inner plate and its squares
	local bulb = cfg.Shared.lightBulb
	seated(ctx, "FallLight", basinAt * CFrame.new(0, F.basin.Y + bulb / 2, F.basin.Z / 2 - bulb / 2), F.light, C.glow, C.glowNeon)
end

-- A light strip: one trace S.width wide from the ceiling to the street, turning at right angles. Upright runs lie on
-- the wall faces and step out round each cap's lip (up its pit face, a step under its overhang, a pad on the cliff just
-- under it); flat runs lie on the floors. s.deck, s.roof and s.street jog along the ring halfway across that level, a
-- pad at each turn; s.tee ends the street run in a bar along the ring (S4's fork put two lines 6 apart; critique M7).
local function strips(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C, L, Sh = B.strip, ctx.colors, ctx.L, cfg.Shared
	local T = L.terraces
	local street, roof, deck = T[1].floor, T[2].floor, T[3].floor
	local back = B.backdrop.ring
	local look, padLook = neon(C, "traceNeon"), { color = C.metalLight }
	for n, s in B.strips do
		local m = Art.model(`LightStrip{n}`, "light_strip", B.name)
		m:SetAttribute("Flow", "strip")
		m:SetAttribute("LF_AllowFloat", true)
		m:SetAttribute("LF_AllowBury", true) -- it lies on three floors and three walls
		m:SetAttribute("GlowExempt", true) -- a line on a surface: it counts against the wall it lies on (G1)
		local what = `light strip {n}`
		-- an upright run on the face of the wall (or lip) whose apothem is `ring`, from yBottom to yTop
		local function upright(ring: number, yTop: number, yBottom: number, along: number)
			local h = yTop - yBottom
			Kit.box(m, "Strip", Vector3.new(S.width, h, S.proud), Biome.onWall(cfg, s.angle, ring, S.proud / 2, yBottom + h / 2, along), look):SetAttribute("Element", "flow")
		end
		-- a flat run on the floor at `y`, from one distance from the axis to another
		local function run(y: number, out0: number, out1: number, along: number)
			Kit.box(m, "Strip", Vector3.new(S.width, S.proud, math.abs(out1 - out0)), Kit.frame(cfg, s.angle, (out0 + out1) / 2, y + S.proud / 2, along), look)
		end
		local function pad(out: number, y: number, along: number)
			Kit.box(m, "Pad", S.pad, Kit.frame(cfg, s.angle, out, y + S.pad.Y / 2, along), padLook)
		end
		-- a level: a run across it, jogging `shift` studs along the ring halfway (a pad at each turn); returns the new along
		local function level(y: number, out0: number, out1: number, along: number, shift: number): number
			if shift == 0 then
				run(y, out0, out1, along)
				return along
			end
			local mid = (out0 + out1) / 2
			run(y, out0, mid, along)
			pad(mid, y, along)
			Kit.box(m, "Strip", Vector3.new(math.abs(shift) + S.width, S.proud, S.width), Kit.frame(cfg, s.angle, mid, y + S.proud / 2, along + shift / 2), look)
			pad(mid, y, along + shift)
			run(y, mid, out1, along + shift)
			return along + shift
		end
		-- a cap's lip, its floor at `y` and its cliff on the ring `inner`: up the lip's pit face to the top of the run on
		-- the floor (so the corner closes), a step under the overhang to the cliff, a pad on the cliff just under the lip
		local function lip(inner: number, y: number, along: number)
			fits(cfg, B, s.angle, inner, S.lipPad.X, what, along)
			local under = y - Sh.capThickness
			upright(inner - Sh.capOverhang, y + S.proud, under, along)
			local depth = Sh.capOverhang + S.proud
			Kit.box(m, "Strip", Vector3.new(S.width, S.proud, depth), Biome.onWall(cfg, s.angle, inner, depth / 2, under - S.proud / 2, along), look)
			Kit.box(m, "Pad", S.lipPad, Biome.onWall(cfg, s.angle, inner, S.lipPad.Z / 2, under - S.lipPad.Y / 2, along), padLook)
		end
		-- 1 down the backdrop from the ceiling to the deck, a pad at its foot
		local along = 0
		fits(cfg, B, s.angle, back, S.pad.X, what, along)
		upright(back, L.ceiling, deck, along)
		Kit.box(m, "Pad", S.pad, Biome.onWall(cfg, s.angle, back, S.pad.Z / 2, deck + S.pad.Y / 2, along), padLook)
		-- 2 across the deck and over its lip, down the ring-128 cliff to the rooftops
		along = level(deck, faceOut(cfg, s.angle, back), faceOut(cfg, s.angle, T[3].inner - Sh.capOverhang), along, s.deck)
		lip(T[3].inner, deck, along)
		upright(T[3].inner, deck - Sh.capThickness, roof, along)
		-- 3 across the rooftops and over their lip, down the ring-96 cliff to the street
		along = level(roof, faceOut(cfg, s.angle, T[3].inner), faceOut(cfg, s.angle, T[2].inner - Sh.capOverhang), along, s.roof)
		lip(T[2].inner, roof, along)
		upright(T[2].inner, roof - Sh.capThickness, street, along)
		-- 4 across the street towards the pit: an end pad, or a T (a bar along the ring, a pad at each end)
		along = level(street, faceOut(cfg, s.angle, T[2].inner), S.endRing, along, s.street)
		if s.tee then
			Kit.box(m, "Strip", Vector3.new(s.tee, S.proud, S.width), Kit.frame(cfg, s.angle, S.endRing, street + S.proud / 2, along), look)
			for _, sx in { -1, 1 } do
				pad(S.endRing, street, along + sx * s.tee / 2)
			end
		else
			pad(S.endRing, street, along)
		end
		-- the strip's upright runs are glow lines on both walls (the 16-stud rule for the fronts)
		table.insert(ctx.glowLines[1], s.angle)
		table.insert(ctx.glowLines[2], s.angle)
		Art.pivotBottom(m, Kit.frame(cfg, s.angle, T[1].inner, street))
		m.Parent = parent
	end
end

-- The caps' edges (B04-03, XB-01, XB-06). BiomeBuild gives every terrace a calm checkered top (B.capTop), a lip in the
-- palette's pale cap colour along its pit edge (B.capLip) and a mid-blue band under the cap's lit top layer
-- (B.ledgeShade). Here a Neon cyan line covers each lip and the lit layer of the cap's pit face: from below every
-- ledge is a mid-blue step traced with cyan (the pale fronts were the two brightest bands of every view), from the rim
-- the band is a dark ring traced with cyan. On the street (the pit edge) the line lies on the lip only, since nothing
-- may stand in front of ring 64, and the elevator notch stays open.
local function ledges(cfg: any, B: any, ctx: any, parent: Instance)
	local E, C, L, Sh = B.ledge, ctx.colors, ctx.L, cfg.Shared
	assert(B.ledgeShade and B.capLip, `biome {B.name}: the ledge lines cover the lip and the lit layer above ledgeShade; set capLip and ledgeShade`)
	local m = Art.model("LedgeLines", "ledge_line", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- they hang on the caps' faces
	m:SetAttribute("LF_AllowBury", true) -- a line sinks into the lip it covers
	m:SetAttribute("LF_AllowOverlap", true) -- lines on a surface: the strips and the fall cross them
	m:SetAttribute("GlowExempt", true) -- a line on a surface: it counts against the cap (G1)
	local line = neon(C, E.color)
	local notch = { { -Sh.notchWidth / 2, Sh.notchWidth / 2 } }
	local lip: number = B.capLip
	local down = Sh.capThickness - B.ledgeShade.height -- the cap's lit layer, over the shade band
	for i, t in L.terraces do
		local top = t.floor
		if i == 1 then
			Art.band(m, cfg, "Lip1", t.inner, t.inner + lip, top + E.up, E.up, line, function(side: number): any
				return if side == 0 then notch else "full"
			end)
		else
			local face = t.inner - Sh.capOverhang -- the cap's pit face
			Art.band(m, cfg, "Lip" .. i, face - E.proud, face + lip, top + E.up, E.up + down, line, function(): any
				return "full"
			end)
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, L.terraces[1].inner, L.terraces[1].floor))
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- walls

-- A front on a wall: a facade slab F.proud thick with our strong tile (the brighter of the two checker pairs: the
-- shell has the soft one, B04-05), a cornice, and (on side `edge`) one lit edge line, whose direction goes into
-- ctx.glowLines[which]; with `check`, it must stay F.glowGap from every glow line already on that wall (G3, asserted).
-- Returns the frame on the wall's face at the front's foot.
local function front(cfg: any, B: any, ctx: any, m: Instance, angle: number, which: number, w: number, h: number, edge: number?, check: boolean, what: string): CFrame
	local F, C = B.facade, ctx.colors
	local ring, foot = wallOf(B, ctx, which)
	fits(cfg, B, angle, ring, w, what)
	local face = Biome.onWall(cfg, angle, ring, 0, foot)
	local slab = Kit.box(m, "Front", Vector3.new(w, h, F.proud), face * CFrame.new(0, h / 2, F.proud / 2), { color = C.facade })
	Art.tileWall(cfg, slab, "Back", true)
	Kit.box(m, "Cornice", Vector3.new(w + F.cornice.X, F.cornice.Y, F.cornice.Z), face * CFrame.new(0, h + F.cornice.Y / 2, F.cornice.Z / 2), { color = C.metalDark })
	if edge then
		local x = edge * (w / 2 - F.edge.X / 2)
		local a = lineAngle(cfg, angle, ring, x)
		if check then
			for _, other in ctx.glowLines[which] do
				assert(Biome.angleGap(a, other) * math.pi / 180 * ring >= F.glowGap, `biome {B.name}: the glow line of {what} is under {F.glowGap} studs from another on its wall`)
			end
		end
		table.insert(ctx.glowLines[which], a)
		Kit.box(m, "Edge", Vector3.new(F.edge.X, h, F.edge.Z), face * CFrame.new(x, h / 2, F.proud + F.edge.Z / 2), neon(C, "traceNeon"))
	end
	return face
end

-- A tower's crown on its top's cap (B04-05: varied, so the skyline reads as a city). `at` is the cap's top middle,
-- facing the pit. Returns the frame of its beacon (or tip), for a blink.
local function crown(m: Instance, at: CFrame, kind: string, antenna: number, B: any, C: any): CFrame
	local K, F = B.crowns[kind], B.facade
	assert(K, `biome {B.name}: no tower crown '{kind}'`)
	local amber = neon(C, "windowNeon")
	if kind == "antenna" then
		Kit.box(m, "Antenna", Vector3.new(F.antenna, antenna, F.antenna), at * CFrame.new(0, antenna / 2, 0), { color = C.metalLight })
		local beacon = at * CFrame.new(0, antenna + F.beacon / 2, 0)
		Kit.box(m, "Beacon", cube(F.beacon), beacon, amber)
		return beacon
	elseif kind == "dish" then
		Kit.box(m, "Neck", K.neck, at * CFrame.new(0, K.neck.Y / 2, 0), { color = C.metal })
		local dish = at * CFrame.new(0, K.neck.Y, 0) * yaw(FACE_PIT) * CFrame.Angles(math.rad(-K.tilt), 0, 0)
		local up = 0
		for _, s in K.slabs do
			Kit.box(m, "Dish", s, dish * CFrame.new(0, up + s.Y / 2, 0), { color = C.dish })
			up += s.Y
		end
		local tip = dish * CFrame.new(0, up + K.tip / 2, 0)
		Kit.box(m, "Tip", cube(K.tip), tip, amber)
		return tip
	end
	-- "steps" (a beacon on two stepped slabs) and "spire" (a cyan tip on a tapering mast)
	local y = 0
	for _, s in K.steps do
		Kit.box(m, "Step", s, at * CFrame.new(0, y + s.Y / 2, 0), { color = C.metalDark })
		y += s.Y
	end
	local size = if kind == "spire" then K.tip else K.beacon
	local tip = at * CFrame.new(0, y + size / 2, 0)
	Kit.box(m, if kind == "spire" then "Tip" else "Beacon", cube(size), tip, if kind == "spire" then neon(C, "traceNeon") else amber)
	return tip
end

-- A tower: a front on wall 1, a front on wall 2 and a top on the deck, three models each standing on its own floor; it
-- reads as one building stepping back through the three levels. Window clusters on both fronts, a pair of windows and a
-- cyan corner line on the top (on the fronts' lit side), a crown; one tower's street front gets an amber light pool.
local function towers(cfg: any, B: any, ctx: any, parent: Instance, rng: Random)
	local F, C, L = B.facade, ctx.colors, ctx.L
	local deck = L.terraces[3].floor
	local TL = B.towerLight
	for n, t in B.towers do
		local angle, w, top, antenna, edge, kind, want = t[1], t[2], t[5], t[6], t[7], t[8], t[9]
		for which, h in { t[3], t[4] } do
			local m = Art.model(`Tower{n}_{if which == 1 then "Street" else "Roof"}`, "tower_front", B.name)
			local face = front(cfg, B, ctx, m, angle, which, w, h, edge, false, `tower {n}`)
			clusters(m, face, F.proud, w, h, want[which], edge ~= nil, F, C, rng)
			Art.pivotBottom(m, face)
			m.Parent = parent
			if n == TL.tower and which == 1 then
				-- on a short bracket out of the front's middle, between its two columns of window clusters
				bracketed(cfg, B, ctx, "TowerLight", face * CFrame.new(0, TL.up, F.proud), TL, TL.color, C.windowNeon)
			end
		end
		-- the top on the skyline deck, F.topBack behind the deck's edge: a block, a cap, a pair of windows, the cyan corner
		-- line, a crown (its beacon blinking on the towers in B.beacons, each on its own host cube)
		local m = Art.model(`Tower{n}_Top`, "tower_top", B.name)
		local face = Biome.onWall(cfg, angle, L.terraces[3].inner, -F.topBack, deck) -- the top's pit face, at the deck
		Kit.box(m, "Top", top, face * CFrame.new(0, top.Y / 2, -top.Z / 2), { color = C.facade })
		Kit.box(m, "TopCap", Vector3.new(top.X - F.topCap.inset, F.topCap.height, top.Z - F.topCap.inset), face * CFrame.new(0, top.Y + F.topCap.height / 2, -top.Z / 2), { color = C.metalDark })
		cluster(m, face * CFrame.new(0, top.Y / 2, 0), F, C, 1)
		Kit.box(m, "Edge", Vector3.new(F.topEdge, top.Y, F.edge.Z), face * CFrame.new(edge * (top.X / 2 - F.topEdge / 2), top.Y / 2, F.edge.Z / 2), neon(C, "traceNeon"))
		local beacon = crown(m, face * CFrame.new(0, top.Y + F.topCap.height, -top.Z / 2), kind, antenna, B, C)
		local k = table.find(B.beacons, n)
		if k then
			local Bt = B.blinks.tower
			blink(beacon, m, B, C, Bt[4], Bt[1], Bt[2][k], Bt[3], "TowerBeacon")
		end
		Art.pivotBottom(m, face)
		m.Parent = parent
	end
end

-- The city on the walls between the towers (critique M4): low fronts with the towers' look and no top, window clusters
-- only inside the five places. A front with an edge side gets one glow line up that edge, asserted F.glowGap from every
-- other line on its wall (the strips', the towers' and the arrival front's lines are in ctx.glowLines already).
local function fronts(cfg: any, B: any, ctx: any, parent: Instance, rng: Random)
	local F, C = B.facade, ctx.colors
	local m = Art.model("WallFronts", "wall_front", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- they stand on two floors and lean on two walls
	for n, f in B.fronts do
		local w, h = f[3], f[4]
		local face = front(cfg, B, ctx, m, f[1], f[2], w, h, f[6], true, `front {n}`)
		clusters(m, face, F.proud, w, h, f[5], f[6] ~= nil, F, C, rng)
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, ctx.L.terraces[2].inner, ctx.L.terraces[1].floor))
	m.Parent = parent
end

-- What the landing's back rail looks over (B04-13): a lit front on the rooftops' wall right behind the deck, with amber
-- window clusters, a screen showing a cyan paw and an amber light pool; a drone parked in front of it is a story group
-- (ArrivalPad). Its edge line is checked against the wall's other lines like a low front's.
local function arrival(cfg: any, B: any, ctx: any, parent: Instance)
	local A, F, C = B.arrival, B.facade, ctx.colors
	local m = Art.model("ArrivalFront", "arrival_front", B.name)
	local face = front(cfg, B, ctx, m, A.angle, A.wall, A.width, A.height, A.edge, true, "the arrival front")
	for _, c in A.clusters do
		cluster(m, face * CFrame.new(c[1], c[2], F.proud), F, C, 2)
	end
	local S = A.screen
	local at = face * CFrame.new(S.at.X, S.at.Y, F.proud)
	Kit.box(m, "ScreenFrame", S.frame, at * CFrame.new(0, 0, S.frame.Z / 2), { color = C.metalDark })
	Kit.box(m, "Screen", S.size, at * CFrame.new(0, 0, S.frame.Z + S.size.Z / 2), { color = C.screenOff })
	local z = S.frame.Z + S.size.Z + S.pixel.Z / 2
	for _, p in S.picture do
		Kit.box(m, "Pixel", S.pixel, at * CFrame.new((p[1] - (S.cols + 1) / 2) * S.cell, ((S.rows + 1) / 2 - p[2]) * S.cell, z), neon(C, "pixelNeon"))
	end
	Art.pivotBottom(m, face)
	m.Parent = parent
	-- an amber pool over the clusters and the parked drone: the bulb under the screen frame's bottom edge, against the front
	local bulb = cfg.Shared.lightBulb
	seated(ctx, "ArrivalLight", face * CFrame.new(S.at.X, S.at.Y - S.frame.Y / 2 - bulb / 2, F.proud + bulb / 2), A.light, A.light.color, C.windowNeon)
end

-- Alcoves on three walls (each ledge holds an animal spot), an amber lamp under every arch. On the backdrop an alcove
-- sits in a building front on the deck, not in the far city's sky (critique S7).
local function wallDetail(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local A, F, C = B.alcove, B.facade, ctx.colors
	for n, a in B.alcoves do
		local angle, which, up = a[1], a[2], a[3]
		local ring, foot = wallOf(B, ctx, which)
		local proud = 0
		if which == 3 then
			local D = A.deckFront
			fits(cfg, B, angle, ring, D.X, `deck front {n}`)
			local m = Art.model(`DeckFront{n}`, "deck_front", B.name)
			local face = Biome.onWall(cfg, angle, ring, 0, foot)
			local slab = Kit.box(m, "Front", D, face * CFrame.new(0, D.Y / 2, D.Z / 2), { color = C.facade })
			Art.tileWall(cfg, slab, "Back", true)
			local cornice = Kit.box(m, "Cornice", Vector3.new(D.X + F.cornice.X, F.cornice.Y, F.cornice.Z), face * CFrame.new(0, D.Y + F.cornice.Y / 2, F.cornice.Z / 2), { color = C.metalDark })
			cornice:SetAttribute("LF_AllowOverlap", true) -- the alcove's arch tucks under it
			Art.pivotBottom(m, face)
			m.Parent = parent
			proud = D.Z
		else
			fits(cfg, B, angle, ring, A.ledge.X, `alcove {n}`)
		end
		local face = Biome.onWall(cfg, angle, ring, proud, foot + up)
		local m = Biome.alcove(B, ctx, parent, markers, n, face)
		Kit.box(m, "Lamp", A.lamp, face * CFrame.new(0, A.recess.Y - A.lamp.Y / 2, A.recess.Z + A.lamp.Z / 2), neon(C, "windowNeon"))
	end
end

-- An amber lamp on each of the landing deck's four hang posts, over the rail (B04-10; the deck itself takes this biome's
-- landingColors: a navy deck): a collar round each back post; on each near post a lamp on its notch side, since its
-- outer side stands against a light column's beam (a collar sank into the beam). Loose lamps in the Lights folder,
-- like the light bulbs. The posts' places are BiomeBuild.landing's.
local function landingLamps(cfg: any, B: any, ctx: any)
	local Sh, D, C, L = cfg.Shared, B.landingDress, ctx.colors, ctx.L
	local deck = L.ceiling - Sh.landingBelowCeiling
	local post = Sh.landingPost
	local hangX = Sh.landingWidth / 2 - post / 2 -- the posts' middles, either side of the notch
	local amber = neon(C, "windowNeon")
	for _, sx in { -1, 1 } do
		Kit.box(ctx.lights, "LandingLamp", D.collar, Kit.frame(cfg, 0, cfg.PIT_RADIUS + Sh.landingDepth - post / 2, deck + D.up, sx * hangX), amber)
		Kit.box(ctx.lights, "LandingLamp", D.lamp, Kit.frame(cfg, 0, cfg.PIT_RADIUS + post, deck + D.up, sx * (hangX - post / 2 - D.lamp.X / 2)), amber)
	end
end

-- ---------------------------------------------------------------------------------------------------------- ceiling

-- Circuit boards (one L of glow trace each, two pads, a chip), glow traces on the slab from seven of them to the trim,
-- and short cable bundles hanging from them, all from the config's lists (no rng). Pads hang under the trace they end,
-- so no two faces lie in one plane.
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local K, Tr, U, C, L, Sh = B.board, B.trace, B.bundle, ctx.colors, ctx.L, cfg.Shared
	local traceLook, padLook = neon(C, "traceNeon"), { color = C.metalLight }
	local under = L.ceiling - K.thickness -- the boards' undersides
	local feeds: { [number]: number } = {} -- board -> the along of the slab trace it feeds
	for _, t in B.traces do
		feeds[t[1]] = t[2]
	end
	for k, b in B.boards do
		local w, d = b[3], b[4]
		local m = Art.model(`Board{k}`, "circuit_board", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local f = Kit.frame(cfg, b[1], b[2], L.ceiling)
		Kit.box(m, "Board", Vector3.new(w, K.thickness, d), f * CFrame.new(0, -K.thickness / 2, 0), { color = C.board })
		-- the L: along the ring behind the middle, then across towards the pit (to the pit edge where a slab trace goes on)
		local zBack = -K.behind * d
		local xStart: number, xCorner: number, zEnd: number = -K.along * w / 2, K.along * w / 2, zBack + K.across * d
		local feed = feeds[k]
		if feed then
			xStart, xCorner, zEnd = (if feed >= 0 then -1 else 1) * K.along * w / 2, feed, d / 2
		end
		local dir = if xCorner >= xStart then 1 else -1
		local x1 = xCorner + dir * K.trace / 2 -- half a trace past the corner, so the turn closes
		local traceY, padY = -K.thickness - K.traceThick / 2, -K.thickness - K.traceThick - K.pad.Y / 2
		Kit.box(m, "Trace", Vector3.new(math.abs(x1 - xStart), K.traceThick, K.trace), f * CFrame.new((xStart + x1) / 2, traceY, zBack), traceLook)
		Kit.box(m, "Trace", Vector3.new(K.trace, K.traceThick, zEnd - zBack), f * CFrame.new(xCorner, traceY, (zBack + zEnd) / 2), traceLook)
		Kit.box(m, "Pad", K.pad, f * CFrame.new(xStart, padY, zBack), padLook)
		Kit.box(m, "Pad", K.pad, f * CFrame.new(xCorner, padY, zBack), padLook)
		Kit.box(m, "Chip", K.chip, f * CFrame.new(b[5], -K.thickness - K.chip.Y / 2, b[6]), { color = C.chip })
		Art.pivotBottom(m, f)
		m.Parent = parent
	end
	-- slab traces: from a board's pit edge, in its frame, towards the pit to the slab's inner edge, where they meet the
	-- trim's glow line: straight, or in to the jog ring, along the ring, and in again
	local inner = cfg.PIT_RADIUS + Sh.trimDepth
	for k, t in B.traces do
		local b = B.boards[t[1]]
		local ring, d = b[2], b[4]
		local m = Art.model(`SlabTrace{k}`, "slab_trace", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		m:SetAttribute("GlowExempt", true) -- a line on the slab: it counts against the slab (G1)
		local f = Kit.frame(cfg, b[1], ring, L.ceiling)
		local traceY, padY = -Tr.thick / 2, -Tr.thick - Tr.pad.Y / 2
		local function radial(x: number, z0: number, z1: number)
			Kit.box(m, "Trace", Vector3.new(Tr.width, Tr.thick, math.abs(z1 - z0)), f * CFrame.new(x, traceY, (z0 + z1) / 2), traceLook)
		end
		local x, zStart, zEnd = t[2], d / 2, ring - inner
		if t[3] then
			local zJog, x1 = ring - t[3], t[2] + t[4]
			radial(x, zStart, zJog)
			Kit.box(m, "Trace", Vector3.new(math.abs(t[4]) + Tr.width, Tr.thick, Tr.width), f * CFrame.new((x + x1) / 2, traceY, zJog), traceLook)
			Kit.box(m, "Pad", Tr.pad, f * CFrame.new(x, padY, zJog), padLook)
			Kit.box(m, "Pad", Tr.pad, f * CFrame.new(x1, padY, zJog), padLook)
			radial(x1, zJog, zEnd)
			x = x1
		else
			radial(x, zStart, zEnd)
		end
		Kit.box(m, "Pad", Tr.pad, f * CFrame.new(x, padY, zEnd), padLook)
		Art.pivotBottom(m, f)
		m.Parent = parent
	end
	-- cable bundles hanging from the boards: a clamp, short straight cables of different lengths (their plugs 8 or more
	-- above the deck, B04-12), each with a plug and a lit tip, and on kind B a squared loop (down, across, up)
	for k, b in B.bundles do
		local kind = U.kinds[b[3]]
		local clamp: Vector3 = kind.clamp or U.clamp
		local m = Art.model(`Bundle{k}`, "cable_bundle", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local f = Kit.frame(cfg, b[1], b[2], under)
		Kit.box(m, "Clamp", clamp, f * CFrame.new(0, -clamp.Y / 2, 0), { color = C.metalDark })
		for i, c in kind.cables do
			local length, x, z, side = c[1], c[2], c[3], c[4]
			Kit.box(m, "Cable", Vector3.new(side, length, side), f * CFrame.new(x, -clamp.Y - length / 2, z), { color = C[c[5]] }):SetAttribute("Element", "hanging")
			Kit.box(m, "Plug", U.plug, f * CFrame.new(x, -clamp.Y - length - U.plug.Y / 2, z), { color = C.metalDark })
			Kit.box(m, "PlugTip", U.tip, f * CFrame.new(x, -clamp.Y - length - U.plug.Y - U.tip.Y / 2, z), neon(C, U.tips[(i - 1) % #U.tips + 1]))
		end
		local loop = kind.loop
		if loop then
			local down, across, side, lx, lz = loop[1], loop[2], loop[3], loop[5], loop[6]
			local look = { color = C[loop[4]] }
			for _, sx in { -1, 1 } do
				Kit.box(m, "Cable", Vector3.new(side, down, side), f * CFrame.new(lx + sx * (across - side) / 2, -clamp.Y - down / 2, lz), look):SetAttribute("Element", "hanging")
			end
			Kit.box(m, "Cable", Vector3.new(across, side, side), f * CFrame.new(lx, -clamp.Y - down - side / 2, lz), look):SetAttribute("Element", "hanging")
		end
		Art.pivotBottom(m, f)
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- far, hung, spots

-- The far city on the backdrop's horizon band: stepped tower outlines standing on the deck's line, with rows of small
-- amber windows (every second slot lit, only lit ones built). None behind the Reactor.
local function far(cfg: any, B: any, ctx: any, parent: Instance)
	local R, C, L = B.far, ctx.colors, ctx.L
	local deck = L.terraces[3].floor
	local ring = B.backdrop.ring
	local m = Art.model("FarCity", "far_silhouette", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	local out = R.gap + R.thickness / 2
	local windowOut = R.gap * 2 + R.thickness + R.window.Z / 2
	for k, t in R.towers do
		local angle, width, height = t[1], t[2], t[3]
		fits(cfg, B, angle, ring, width, `far tower {k}`)
		local h = height / R.steps
		local widths = {}
		local w, y = width, deck
		for s = 1, R.steps do
			Kit.box(m, "FarTower", Vector3.new(w, h, R.thickness), Biome.onWall(cfg, angle, ring, out, y + h / 2), { color = C.farTower })
			widths[s] = w
			y += h
			w *= R.shrink
		end
		for r, row in R.windowRows do
			local step = math.clamp(math.ceil(row / h), 1, R.steps)
			local slots = math.max(1, math.floor(widths[step] / R.windowEvery))
			for i = 1, slots do
				if ((i - 1) + (r - 1) + (k - 1)) % 2 == 0 then
					Kit.box(m, "FarWindow", R.window, Biome.onWall(cfg, angle, ring, windowOut, deck + row, (i - (slots + 1) / 2) * R.windowEvery), neon(C, "windowNeon"))
				end
			end
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, ring, deck))
	m.Parent = parent
end

-- The pieces under the ceiling (B04-12): fewer, level, each on a visible cable (FIX2 lesson 4), their lowest points 8
-- or more above the deck so the top floor does not see them drop onto its props: drones (each with a blink at its eye),
-- a line of shrinking hoops out of the Drone Dock with Neon inner edges, lit server cubes over Server Row with sparkles
-- among them, and rising light squares over the street at three places.
local function hung(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local C, L, H = ctx.colors, ctx.L, B.hang
	local Bd = B.blinks.drone
	for n, d in B.drones do
		local foot = Kit.frame(cfg, d[1], d[2], L.bottom + d[3]) * yaw(d[4])
		local m = Art.place(kit, "Drone", foot, parent, d[5])
		m.Name = `Drone{n}`
		m:SetAttribute("LF_AllowFloat", true)
		local body, arm = partOf(m, "Body"), partOf(m, "Arm")
		body:SetAttribute("Element", "floating")
		-- the cable from the arms' crossing over the body straight up
		local hook = Vector3.new(body.Position.X, arm.Position.Y + arm.Size.Y / 2, body.Position.Z) - cfg.ORIGIN
		cable(m, cfg, H, C, hook, hangTop(cfg, B, L, d[1], d[2]))
		Art.pivotBottom(m, foot)
		if Bd[2][n] then
			blink(partOf(m, "Eye").CFrame, m, B, C, Bd[4][n], Bd[1], Bd[2][n], Bd[3], "DroneBlink")
		end
	end
	local Hp = B.hoop
	for n, h in B.hoops do
		local m = Art.model(`Hoop{n}`, "hoop", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		m:SetAttribute("GlowExempt", true) -- a lit frame: its inner edge is one line all round
		local topY = L.bottom + h[3]
		litRing(m, "Hoop", Kit.frame(cfg, h[1], h[2], topY - h[4] / 2), h[4], Hp.bar, Hp.lit, Hp.depth, { color = C.drone }, neon(C, "traceNeon"))
		cable(m, cfg, H, C, Kit.at(cfg, h[1], h[2], topY) - cfg.ORIGIN, hangTop(cfg, B, L, h[1], h[2]))
		Art.pivotBottom(m, Kit.frame(cfg, h[1], h[2], topY - h[4]))
		m.Parent = parent
	end
	local Q = B.cube
	local sum = Vector3.zero
	for n, q in B.cubes do
		local m = Art.model(`Cube{n}`, "data_cube", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		-- the belt sits inside the cube but for a rim Q.beltOver / 2 deep (about 12 percent of what the pit sees), and
		-- glowShares' measure would count its whole face
		m:SetAttribute("GlowExempt", true)
		local bottom = L.bottom + q[3]
		local at = Kit.frame(cfg, q[1], q[2], bottom + q[4] / 2)
		Kit.box(m, "Cube", cube(q[4]), at, { color = C.screenDim }):SetAttribute("Element", "floating")
		Kit.box(m, "Belt", Vector3.new(q[4] + Q.beltOver, Q.belt, q[4] + Q.beltOver), at, neon(C, "traceNeon"))
		cable(m, cfg, H, C, Kit.at(cfg, q[1], q[2], bottom + q[4]) - cfg.ORIGIN, hangTop(cfg, B, L, q[1], q[2]))
		Art.pivotBottom(m, Kit.frame(cfg, q[1], q[2], bottom))
		m.Parent = parent
		sum += at.Position - cfg.ORIGIN
	end
	local mid = sum / #B.cubes
	local plate = Kit.box(parent, "CubeSparkles", Q.plate, Kit.frame(cfg, math.deg(math.atan2(mid.X, -mid.Z)), Vector2.new(mid.X, mid.Z).Magnitude, mid.Y), { color = C.glow, transparency = 1 })
	plate:SetAttribute("LF_AllowFloat", true)
	plate:SetAttribute("LF_AllowOverlap", true) -- an unseen plate: the cubes stand in it
	emit(plate, B.texture.sparkle, Q.sparkle, "Top", C, "CubeSparkle")
	-- rising light squares over the street at three places, from unseen plates
	local M = B.motes
	for n, angle in M.angles do
		local mote = Kit.box(parent, `Motes{n}`, M.plate, Kit.frame(cfg, angle, M.ring, L.terraces[1].floor + M.above), { color = C.glow, transparency = 1 })
		mote:SetAttribute("LF_AllowFloat", true)
		mote:SetAttribute("LF_AllowOverlap", true) -- an unseen plate: props stand in it
		emit(mote, B.texture.square, M, "Top", C, "StreetMotes")
	end
end

-- Four more animal spots on the street, where the light strips end.
local function spots(cfg: any, B: any, ctx: any, markers: Instance)
	local C, L, A = ctx.colors, ctx.L, B.alcove
	for n, angle in B.animalSpots do
		local spot = Kit.box(markers, `AnimalSpot_Street{n}`, A.spot, Kit.frame(cfg, angle, B.animalSpotOut, L.terraces[1].floor + A.spot.Y / 2), { color = C[A.spotColor] })
		spot:SetAttribute("Biome", B.index)
		spot:SetAttribute("Where", "lower terrace")
		spot:SetAttribute("LF_AllowOverlap", true)
		Art.tag(spot, "AnimalSpot")
	end
end

-- Element = "roofProp" on the named parts of every story-group item on the rooftops (BandTests, critique M5).
local function tagRoofProps(B: any, props: Instance)
	local names: { [string]: boolean } = {}
	for _, n in B.roofPropParts do
		names[n] = true
	end
	for n, place in B.placements do
		if place[4] == 2 then
			local folder = props:FindFirstChild(string.format("%02d_%s_%d", n, place[1], place[2]))
			if folder then
				for _, p in folder:GetDescendants() do
					if p:IsA("BasePart") and names[p.Name] then
						p:SetAttribute("Element", "roofProp")
					end
				end
			end
		end
	end
end

-- The wall fallback (Max, 2026-12-01): the biome is built with the bible's wall (the palette's cliff); with
-- B.wallFallback the cliffs and every facade part take B.fallback's colours, in one switch. It runs before the kit is
-- built, so the kit's facade parts follow.
local function wallFallback(B: any, ctx: any)
	if not B.wallFallback then
		return
	end
	ctx.colors.cliff = B.fallback.cliff
	ctx.colors.facade = B.fallback.facade
	for _, p in ctx.shell:GetDescendants() do
		local e = p:GetAttribute("Element")
		if p:IsA("BasePart") and typeof(e) == "string" and string.match(e, "^cliff") then
			p.Color = B.fallback.cliff
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------- checks

-- Dev check, prints nothing and changes nothing: the Neon share of every model's area as the pit sees it (each part's
-- box projected on the direction from it to an eye on the pit's axis at the middle of the band's shell, G1's measure:
-- the front of a hero, the underside of a ceiling board; overlaps are not taken out), listing the models over a sixth
-- (the bible's "not this"). Flows, lit frames and lines on a surface carry GlowExempt; the light columns' beams are
-- skipped by their transparency. `origin` is WorldConfig.ORIGIN (default the world's origin).
-- require(WorldGen.Biome04).glowShares(workspace.World.Biomes.B04_GlowCircuit) must return an empty list.
function B4.glowShares(root: Instance, origin: Vector3?): { string }
	local o = origin or Vector3.zero
	local function reach(p: BasePart, axis: Vector3): number -- half the part's extent along `axis`
		local cf, s = p.CFrame, p.Size
		return (math.abs(cf.XVector:Dot(axis)) * s.X + math.abs(cf.YVector:Dot(axis)) * s.Y + math.abs(cf.ZVector:Dot(axis)) * s.Z) / 2
	end
	local low, high = math.huge, -math.huge
	for _, p in (root:FindFirstChild("Shell") or root):GetDescendants() do
		if p:IsA("BasePart") then
			low = math.min(low, p.Position.Y - reach(p, Vector3.yAxis))
			high = math.max(high, p.Position.Y + reach(p, Vector3.yAxis))
		end
	end
	local eye = Vector3.new(o.X, if low < high then (low + high) / 2 else o.Y, o.Z)
	local out = {}
	for _, m in root:GetDescendants() do
		if m:IsA("Model") and not (m.Parent and m.Parent:IsA("Model")) and not m:GetAttribute("GlowExempt") then
			local all, lit = 0, 0
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 0.5 then
					local toEye = eye - p.Position
					if toEye.Magnitude > 0 then
						local n = toEye.Unit
						local cf, s = p.CFrame, p.Size
						local a = math.abs(cf.XVector:Dot(n)) * s.Y * s.Z + math.abs(cf.YVector:Dot(n)) * s.X * s.Z + math.abs(cf.ZVector:Dot(n)) * s.X * s.Y
						all += a
						if p.Material == NEON then
							lit += a
						end
					end
				end
			end
			if all > 0 and lit / all > 1 / 6 then
				table.insert(out, string.format("%s %.0f%%", m:GetFullName(), lit / all * 100))
			end
		end
	end
	return out
end

-- ---------------------------------------------------------------------------------------------------------- build

-- Returns the biome's folder and its marker folder (for World._Markers), not parented. B.heroesOnly builds the shell,
-- the landing and the four landmarks only (the greybox for BandTests before the dressing; spec 21.1).
function B4.build(cfg: any): (Folder, Folder)
	local B = cfg.B04
	local rng = Random.new(B.seed)
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	wallFallback(B, ctx)
	Biome.landing(cfg, B, root, ctx)
	local kit = Art.buildKit(cfg, B.key, liftedKit(B), ctx.colors, B.name)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	ctx.glowLines = { {}, {} } -- the glow lines on walls 1 and 2, as directions from the axis (the 16-stud rule)
	reactor(cfg, B, ctx, kit, heroes)
	signalStack(cfg, B, ctx, heroes)
	droneDock(cfg, B, ctx, kit, heroes)
	screenGate(cfg, B, ctx, heroes)
	if not B.heroesOnly then
		columns(cfg, B, ctx, flow)
		squareFall(cfg, B, ctx, flow)
		strips(cfg, B, ctx, flow)
		ledges(cfg, B, ctx, flow)
		towers(cfg, B, ctx, props, rng)
		arrival(cfg, B, ctx, props)
		fronts(cfg, B, ctx, props, rng)
		wallDetail(cfg, B, ctx, props, markers)
		Biome.groups(cfg, B, ctx, kit, props)
		tagRoofProps(B, props)
		far(cfg, B, ctx, props)
		landingLamps(cfg, B, ctx)
		ceiling(cfg, B, ctx, float)
		hung(cfg, B, ctx, kit, float)
		spots(cfg, B, ctx, markers)
	end
	for _, bulb in ctx.lights:GetChildren() do
		bulb:SetAttribute("LF_AllowFloat", true)
		bulb:SetAttribute("LF_AllowOverlap", true)
	end
	return root, Biome.markers(cfg, B, ctx)
end

return B4
