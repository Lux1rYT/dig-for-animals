--!strict
-- Biome 1, Blossom Valley (BIOME_BIBLE.md): a sunny garden valley of blush-stone terraces where every tree is in
-- bloom and lanterns hang in the air. The shell, the landing and the markers come from BiomeBuild; this file dresses
-- them: the Great Blossom Tree (lead: a forked trunk under one dense, lobed canopy of rounded blocky clumps, with paper
-- lanterns and a glow inside it), the Lantern Pagoda, the Moon Bridge Gate (an open moon ring over the east fall's
-- stream and a moon bridge in front of it) and the Waterwheel House (its wheel beside it under a spout), three
-- waterfalls (the mill's from a rock cleft high on the backdrop) and a vine curtain; on the back wall a cliff house
-- beside three places' heroes, a recessed niche behind each secondary hero, lit alcoves and stairs, and rock buttresses
-- in the gaps between the places; a ceiling of four clusters on visible ropes (the Moon Gate's big lantern, three
-- blossom balls) and two root masses; groves of blossom trees lining the ledges and story groups of kit props in five
-- places with quiet ground between them, and three on the middle cliff; a tea pavilion and a giant stone lantern at
-- north; four compass pieces in the top floor's strip; three rows of silhouettes on the backdrop, a few clouds and
-- falling petals.
-- Frames: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z towards the pit.
-- Every stud and colour comes from WorldConfig.B01 (ConfigB01.luau), WorldConfig.Shared and the bible's palette.
-- One folder, one seed: regenerating this biome touches nothing else (nothing here is random any more).
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Phase 3 (research/phase3/fix_b01_b02_spec_v002.md): the lead as clumps (P2), places (P6), ceiling clusters (P7),
-- option A (P8), polish (P10). Fix round 2 (research/phase3/impl/FIX2_BRIEF.md; the cp3 review's B01-01 to B01-16,
-- XB-01, XB-03, XB-09, XB-11): ConfigB01.luau's header says what changed and why. Its code review's second pass: no two
-- faces of different looks in one plane (the lead's Heart, the grove crowns, the lip foam, the moon bridge), the gate's
-- niche open where the fall's sheet runs, the far silhouettes fitted to the polygon backdrop, calmer cliff houses.
-- Fix round 3 (research/phase3/impl/FIX3_BRIEF.md, the cp3a council): a compass piece per direction in the top floor's
-- strip, every part tagged Element "compass" and Direction (S the tree's crown, moved out and up; E the pagoda lantern;
-- N the golden gate beside the landing; W the waterwheel on the balcony), the cliffs recoloured a deep rose over the
-- palette's cliff (deepWall), the paper lanterns a glowing box between a cap and a base (half as many, half the size),
-- and three story groups on the bare middle cliff. ConfigB01.luau's header says what changed and why. The review of its
-- first build: deepWall asserts it recoloured at least one cliff; the waterwheel's pier reaches the axle's top.
-- Status: run in Studio 2026-12-02 (fix round 3 with its review's fixes: biome 1 rebuilt from this file by 08:38: 2,877 parts; every world check passes, self-test 7 of 7; compass pieces measured from the capture camera).
-- Ran before: fix round 3's first version, built by the world session on 2026-12-02 (2,877 parts, every B01 check
-- passes); in Studio 2026-12-01 (fix round 2: rebuilt from this file at 23:53: 3,005 parts; every world check passes, self-test 7 of 7).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B1 = {}

-- The Blender prop kit's swap (ConfigB01.props, gen/BiomeProps.luau), or nil while it is off. Required here and not at
-- the top of the file: the module is only needed, and only has to be loaded, while the swap is on.
local function swapOf(B: any): any
	if not (B.props and B.props.use) then
		return nil
	end
	local module = (script.Parent :: Instance):FindFirstChild("BiomeProps")
	assert(module and module:IsA("ModuleScript"), "ConfigB01.props.use is on, but there is no BiomeProps module beside Biome01: load art/world/gen/BiomeProps.luau (Dev.MODULES)")
	return (require :: any)(module)
end

local emitter = Biome.emitter

-- ---------------------------------------------------------------------------------------------------------- helpers

-- The largest distance from the pit's axis at which a flat piece square to `angle`, reaching `half` studs either side
-- of its middle along the ring, keeps its back face `proud` studs or more in front of the polygon wall whose apothem is
-- `ring` at both ends (Kit.frame at an apothem is on the wall only in the middle of a side: towards a corner the next
-- side comes nearer). Each side facing the piece bounds it; the piece is inside the wall where it is inside every side.
local function flatOut(cfg: any, angle: number, ring: number, half: number, proud: number): number
	local step = 360 / cfg.PIT_SIDES
	local best = ring - proud
	for i = 0, cfg.PIT_SIDES - 1 do
		local off = math.rad(angle - i * step)
		local c = math.cos(off)
		if c > 0 then
			for _, s in { -half, half } do
				best = math.min(best, (ring - proud + s * math.sin(off)) / c)
			end
		end
	end
	return best
end

-- A paper lantern on a cord, hanging from `top`: `P` gives the cord's thickness (`string`) and the cap, body and base
-- sizes (B01-09: every hanging piece hangs on a visible maroon rope). Fix round 3 (the cp3a council: round 2's wide
-- caps over a narrow body and a tassel read as "upside-down spinning tops"): the glowing body is the widest part, a box
-- between a smaller cap and base, and nothing points down.
local function paperLantern(parent: Instance, top: CFrame, length: number, P: any, C: any)
	Kit.box(parent, "Rope", Vector3.new(P.string, length, P.string), top * CFrame.new(0, -length / 2, 0), { color = C.rope })
	local y = -length
	Kit.box(parent, "LanternCap", P.cap, top * CFrame.new(0, y - P.cap.Y / 2, 0), { color = C.roof })
	y -= P.cap.Y
	local body = Kit.box(parent, "Lantern", P.body, top * CFrame.new(0, y - P.body.Y / 2, 0), { color = C.glowNeon, material = Enum.Material.Neon })
	body:SetAttribute("Element", "hanging")
	y -= P.body.Y
	Kit.box(parent, "LanternBase", P.base, top * CFrame.new(0, y - P.base.Y / 2, 0), { color = C.roof })
end

-- Fix round 3 (FIX3_BRIEF Rule 1): every part of a compass piece carries Element "compass" and its Direction, so the
-- world session can measure the pieces from the top floor (BandTests.views).
local function compassTag(part: BasePart, direction: string)
	part:SetAttribute("Element", "compass")
	part:SetAttribute("Direction", direction)
end

local function compassModel(m: Model, direction: string)
	m:SetAttribute("Compass", direction)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			compassTag(p, direction)
		end
	end
end

-- A rounded blocky clump: stacked layers, each two crossed slabs with cut corners, so it reads round from every side
-- and stepped from the side. Every slab is Foliage, and carries `element` when one is given ("lead" on the lead), and
-- `direction` with it on a compass piece (the lead's crown is compass S). `c` is { name, along, bottom, towards the pit,
-- width along the ring, depth across it }; `layers` bottom first, each { inset, height, corner cut, colour key }.
local function clump(m: Model, base: CFrame, c: any, layers: { any }, C: any, element: string?, direction: string?)
	local name: string, x: number, y: number, z: number, width: number, depth: number = c[1], c[2], c[3], c[4], c[5], c[6]
	for i, layer in layers do
		local inset: number, h: number, cut: number, key: string = layer[1], layer[2], layer[3], layer[4]
		local w, d = width - inset * 2, depth - inset * 2
		for s, size in { Vector3.new(w, h, d - cut * 2), Vector3.new(w - cut * 2, h, d) } do
			local p = Kit.box(m, `{name}{i}{if s == 1 then "A" else "B"}`, size, base * CFrame.new(x, y + h / 2, z), { color = C[key] })
			p:SetAttribute("Foliage", true)
			if element then
				p:SetAttribute("Element", element)
			end
			if direction then
				p:SetAttribute("Direction", direction)
			end
		end
		y += h
	end
end

-- A blocky wheel in the XY plane of `centre`: four bars and four corner blocks, two spokes.
local function wheel(parent: Instance, centre: CFrame, W: any, rimLook: any, spokeLook: any)
	local r, rim = W.wheel / 2, W.wheelRim
	local span = r * 2 - rim * 2 - W.wheelCorner
	for _, s in { -1, 1 } do
		Kit.box(parent, "WheelRim", Vector3.new(span, rim, W.wheelDepth), centre * CFrame.new(0, s * (r - rim / 2), 0), rimLook)
		Kit.box(parent, "WheelRim", Vector3.new(rim, span, W.wheelDepth), centre * CFrame.new(s * (r - rim / 2), 0, 0), rimLook)
		for _, s2 in { -1, 1 } do
			local off = r - rim - W.wheelCorner / 2 + W.wheelCornerOut
			Kit.box(parent, "WheelRim", Vector3.new(W.wheelCorner, W.wheelCorner, W.wheelDepth), centre * CFrame.new(s * off, s2 * off, 0), rimLook)
		end
	end
	Kit.box(parent, "WheelSpoke", Vector3.new(r * 2 - rim * 2, W.spoke, W.wheelDepth / 2), centre, spokeLook)
	Kit.box(parent, "WheelSpoke", Vector3.new(W.spoke, r * 2 - rim * 2, W.wheelDepth / 2), centre, spokeLook)
end

-- Drops down a sheet of water of this height: an unseen plate at its top emits them. fall.drops.lifetime holds shares
-- of the time a drop takes to fall the whole height, so the short-lived ones end part of the way down and the drops do
-- not run the sheet as even dashes (CP2 review R2:49, R3:80).
local function drops(B: any, C: any, m: Instance, cf: CFrame, width: number, height: number)
	local F = B.fall
	local plate = Kit.box(m, "DropSource", Vector3.new(width - F.dropInset, F.dropPlate, F.sheet), cf, { color = C.foam, transparency = 1 })
	local spec = table.clone(F.drops)
	local speed = (spec.speed[1] + spec.speed[2]) / 2
	spec.lifetime = { height / speed * F.drops.lifetime[1], height / speed * F.drops.lifetime[2] }
	emitter(plate, B.texture.square, spec, "Bottom", C.foam, C.fall, "Drops")
end

-- ---------------------------------------------------------------------------------------------------------- heroes

-- The Great Blossom Tree (fix round 2, B01-01, B01-10, XB-03, XB-09): a trunk from the lower terrace that forks under one
-- dense, lobed canopy of rounded clumps. From the bottom floor no ceiling shows between the clumps and the canopy covers
-- the trunk's top third; the glow sits inside the canopy, not on a slab over it. Fix round 3 (Rule 1, S): the crown, the
-- part the top floor sees, is the S compass piece, set back to rings 83-126 and up to a stud under the ceiling, with a
-- Neon glow in the notch at its front instead of the twig lanterns.
local function lead(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.lead, ctx.colors, ctx.L
	local foot = L.terraces[T.terrace].floor - L.bottom -- the terrace's floor in band y (8 with option A, 12 with B)
	local m = Art.model("GreatBlossomTree", "lead_great_blossom_tree", B.name)
	m:SetAttribute("Landmark", "lead")
	-- the audit reads the ground under the middle of a model's box: the tree's box (rings 76 to 119) has its middle at ring
	-- 97.5, just over the middle terrace's edge (ring 96), so once that terrace went to the level line +42.667 the audit read
	-- 36% buried (2026-12-05, final stop depths; it was under 35% at 36). The root stands on the deck (measured 0.0 on 0.0).
	m:SetAttribute("LF_AllowBury", true)
	local base = Kit.frame(cfg, T.angle, T.out, L.bottom) -- heights below are band y
	local function box(name: string, size: Vector3, x: number, y: number, z: number, color: Color3): Part
		local p = Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), { color = color })
		p:SetAttribute("Element", "leadTrunk") -- measured apart from the canopy (BandTests)
		return p
	end
	box("Root", T.rootFlare, 0, foot, 0, C.trunkB)
	local seg: Vector3 = T.trunk
	local k = 0
	while foot + k * seg.Y < T.trunkTop do
		local y = foot + k * seg.Y
		box("Trunk", Vector3.new(seg.X, math.min(seg.Y, T.trunkTop - y), seg.Z), 0, y, 0, if k % 2 == 0 then C.trunkA else C.trunkB)
		k += 1
	end
	-- each branch runs from the trunk's face to under its clump; the limbs fork at the trunk's top and reach the clumps
	-- behind and in front of the trunk, so nothing floats
	for _, b in T.branches do
		box("Branch", Vector3.new(b[3], T.branch, T.branch), b[1], b[2], b[4], C.trunkB)
	end
	for _, l in T.limbs do
		box("Limb", l[4], l[1], l[2], l[3], C.trunkB)
	end
	local byName: { [string]: any } = {}
	for _, c in T.clumps do
		clump(m, base, c, T.layers[c[7]], C, "lead")
		byName[c[1]] = c
	end
	-- the crown: the S compass piece (its slabs Element "compass", Direction "S"), and its Neon accent in the notch at
	-- its front, where the middle of the top floor's S look sees it
	for _, c in T.crown do
		clump(m, base, c, T.layers[c[7]], C, "compass", "S")
		byName[c[1]] = c
	end
	local cg = T.crownGlow
	local glowSize: Vector3 = cg[4]
	compassTag(Kit.box(m, "CrownGlow", glowSize, base * CFrame.new(cg[1], cg[2] + glowSize.Y / 2, cg[3]), { color = C.glowNeon, material = Enum.Material.Neon }), "S")
	-- paper lanterns under the clumps (each rope starts inside its clump's lowest layer)
	for _, l in T.lanterns do
		paperLantern(m, base * CFrame.new(l[2], byName[l[1]][3], l[3]), l[4], B.lanterns, C)
	end
	-- the glow inside the canopy: Neon cores in the gaps between its tiers, lit by the light under the crown
	for _, g in T.cores do
		local size: Vector3 = g[4]
		local p = Kit.box(m, "Core", size, base * CFrame.new(g[1], g[2] + size.Y / 2, g[3]), { color = C.glowNeon, material = Enum.Material.Neon })
		p:SetAttribute("Element", "lead")
	end
	Art.pivotBottom(m, Kit.frame(cfg, T.angle, T.out, L.terraces[T.terrace].floor))
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, T.light.out), T.light, C.glow, C.glowNeon).Name = "LeadLight"
end

local function pagoda(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.pagoda, ctx.colors, ctx.L
	local floor = L.terraces[T.terrace].floor
	local m = Art.model("LanternPagoda", "hero_lantern_pagoda", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, T.angle, T.out, floor)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
	end
	box("Base", T.base, 0, 0, 0, { color = C.stoneDark })
	local lanternTier: { [number]: boolean } = {}
	for _, k in T.lanternTiers do
		lanternTier[k] = true
	end
	local y = T.base.Y
	for k, w in T.tiers do
		box("Body" .. k, Vector3.new(w, T.body, w), 0, y, 0, { color = C.wall }):SetAttribute("Element", "hero")
		if k == 1 then
			box("Door", T.door, 0, y, w / 2 + T.door.Z / 2, { color = C.roof })
		else
			box("Window" .. k, T.window, 0, y + (T.body - T.window.Y) / 2, w / 2 + T.window.Z / 2, { color = C.glowNeon, material = Enum.Material.Neon })
		end
		y += T.body
		local rw = w + T.roofOver * 2
		box("Roof" .. k, Vector3.new(rw, T.roof, rw), 0, y, 0, { color = C[T.roofColor] }):SetAttribute("Element", "hero")
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local cx, cz = sx * (rw / 2 - T.tip.X / 2), sz * (rw / 2 - T.tip.Z / 2)
				box("RoofTip", T.tip, cx, y + T.roof, cz, { color = C.roofLight })
				if lanternTier[k] then
					box("Lantern", T.lantern, cx, y - T.lantern.Y, cz, { color = C.glowNeon, material = Enum.Material.Neon })
				end
			end
		end
		y += T.roof
	end
	for i, s in T.spire do
		box("Spire" .. i, s, 0, y, 0, if i == #T.spire then { color = C.glowNeon, material = Enum.Material.Neon } else { color = C.roofLight })
		y += s.Y
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, T.tiers[1] / 2 + T.light.out), T.light, C.glow, C.glowNeon).Name = "PagodaLight"
end

-- The Moon Bridge Gate (B01-06: a cream disc with a cross read as a wheel or a porthole and echoed the waterwheel): two
-- light stone towers with a lit block on each, a stepped arch, an open maroon moon ring with a cream step round its
-- opening and nothing inside (the fall's sheet and the glow show through), and a stepped moon bridge in front of it
-- over the stream, its arch facing the pit.
local function gate(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.gate, ctx.colors, ctx.L
	local floor = L.terraces[T.terrace].floor
	local m = Art.model("MoonBridgeGate", "hero_moon_bridge_gate", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, T.angle, T.out, floor)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
	end
	for _, sx in { -1, 1 } do
		local y = 0
		for i, s in T.tower do
			local block = box("Tower", s, sx * T.towerSide, y, 0, { color = if i % 2 == 1 then C.stoneLight else C.stone })
			block:SetAttribute("Element", "hero")
			for _, face in { "Front", "Back", "Left", "Right" } do
				Art.tileWall(cfg, block, face, ctx.strong) -- our tile on every side (CP2 review R5:128: untextured taupe)
			end
			y += s.Y
		end
		box("TowerCap", T.towerCap, sx * T.towerSide, y, 0, { color = C.moss })
		y += T.towerCap.Y
		local lamp = T.towerLamp
		box("TowerLamp", lamp.body, sx * T.towerSide, y, 0, { color = C.glowNeon, material = Enum.Material.Neon })
		box("TowerLampRoof", lamp.roof, sx * T.towerSide, y + lamp.body.Y, 0, { color = C.roof })
	end
	for _, a in T.arch do
		box("Arch", Vector3.new(a[2], a[4], T.archDepth), a[1], a[3], 0, { color = C.stoneLight }):SetAttribute("Element", "hero")
		for _, sz in { -1, 1 } do
			box("RailPost", T.railPost, a[1], a[3] + a[4], sz * (T.archDepth / 2 - T.railPost.Z / 2), { color = C.roof })
		end
	end
	local R = T.ring
	for _, r in R.outer do
		box("MoonRing", Vector3.new(r[3], r[4], R.depth), r[1], T.moonAt + r[2] - r[4] / 2, 0, { color = C.roof }):SetAttribute("Element", "hero")
	end
	for _, r in R.step do -- its back flush with the ring's back, so its front stands (depth - stepDepth) behind the ring's front
		box("MoonStep", Vector3.new(r[3], r[4], R.stepDepth), r[1], T.moonAt + r[2] - r[4] / 2, (R.stepDepth - R.depth) / 2, { color = C.moon })
	end
	local Br = T.bridge
	local line = Br.depth / 2 - Br.postIn - Br.post.Z / 2 -- the rails and posts stand on one line each side, the posts thicker
	for _, s in Br.steps do -- { along, bottom, width }
		box("BridgeDeck", Vector3.new(s[3], Br.deck, Br.depth), s[1], s[2], Br.out, { color = C.wood }):SetAttribute("Element", "hero")
		for _, sz in { -1, 1 } do
			box("BridgeRail", Vector3.new(s[3], Br.rail, Br.rail), s[1], s[2] + Br.deck + Br.railUp, Br.out + sz * line, { color = C.paper })
		end
	end
	for _, p in Br.posts do -- { along, height from the terrace }
		for _, sz in { -1, 1 } do
			box("BridgePost", Vector3.new(Br.post.X, p[2], Br.post.Z), p[1], 0, Br.out + sz * line, { color = C.roof })
		end
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, R.depth / 2 + T.light.out), T.light, C.glow, C.glowNeon).Name = "GateLight"
end

-- The Waterwheel House (B01-12: the wheel in front of the house hid its front, and the fall cut through it): a house 1.5
-- times round 1's with a deep maroon roof overhang, its door and lit windows facing the pit; the wheel beside its
-- fall-side wall over the stream, on an axle in a stone pier tied to the house by a beam; a spout from the fall's upper
-- sheet over the wheel's top, so the water lands on the paddles, and a sheet from the lowest paddle to the stream.
local function mill(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.mill, ctx.colors, ctx.L
	local floor = L.terraces[T.terrace].floor
	local m = Art.model("WaterwheelHouse", "hero_waterwheel_house", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, T.angle, T.out, floor, T.side)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
	end
	box("Base", T.base, 0, 0, 0, { color = C.stoneDark }):SetAttribute("Element", "hero")
	box("Body", T.body, 0, T.base.Y, 0, { color = C.wall }):SetAttribute("Element", "hero")
	local front = T.body.Z / 2
	box("Door", T.door, T.doorAt, T.base.Y, front + T.door.Z / 2, { color = C.roof })
	for _, w in T.windows do
		box("Window", T.window, w[1], T.base.Y + w[2], front + T.window.Z / 2, { color = C.glowNeon, material = Enum.Material.Neon })
	end
	local y = T.base.Y + T.body.Y
	for i, r in T.roof do
		box("Roof" .. i, r, 0, y, 0, { color = if i == #T.roof then C.roofLight else C.roof }):SetAttribute("Element", "hero")
		y += r.Y
	end
	-- the wheel; it does not turn (no scripts)
	local wx, wz = T.wheelSide, T.wheelOut
	local centre = base * CFrame.new(wx, T.wheelAt, wz)
	wheel(m, centre, T, { color = C.wood }, { color = C.woodDark })
	local r = T.wheel / 2
	for _, p in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
		local size = if p[1] == 0 then Vector3.new(T.paddle.X, T.paddle.Y, T.paddle.Z) else Vector3.new(T.paddle.Y, T.paddle.X, T.paddle.Z)
		Kit.box(m, "Paddle", size, centre * CFrame.new(p[1] * r, p[2] * r, 0), { color = C.woodDark })
	end
	-- the pier behind the wheel, as tall as the spout's foot; the axle from the pier to the wheel's front; the beam
	local Fl = T.flume
	local wheelTop = T.wheelAt + r + T.paddle.Y / 2 -- over the top paddle
	local spout = wheelTop + Fl.drop -- the flume's foot
	local pz = wz - T.pierBack
	box("Pier", Vector3.new(T.pier.X, spout, T.pier.Z), wx, 0, pz, { color = C.stone })
	local zFront, zPier = wz + T.wheelDepth / 2, pz + T.pier.Z / 2
	Kit.box(m, "Axle", Vector3.new(T.spoke, T.spoke, zFront - zPier), base * CFrame.new(wx, T.wheelAt, (zFront + zPier) / 2), { color = C.woodDark })
	local houseSide, pierSide = T.body.X / 2, wx - T.pier.X / 2
	Kit.box(m, "Beam", Vector3.new(pierSide - houseSide, T.beam, T.beam), base * CFrame.new((houseSide + pierSide) / 2, T.wheelAt, pz), { color = C.woodDark })
	-- the spout: a flume from the fall's upper sheet to over the wheel's middle, and the water falling from it onto the
	-- top paddle; under the lowest paddle a sheet runs down to the stream
	local sheetFront = L.terraces[3].inner - cfg.Shared.capOverhang - B.fall.sheet -- the fall's upper sheet, its pit side (a ring)
	local zFar = T.out - sheetFront + Fl.gap -- in the house's frame +Z points at the pit
	local length = wz - zFar
	local x = wx + Fl.side -- over the wheel, inside the stream's width
	Kit.box(m, "Flume", Vector3.new(Fl.width, Fl.height, length), base * CFrame.new(x, spout + Fl.height / 2, zFar + length / 2), { color = C.woodDark })
	Kit.box(m, "FlumeWater", Vector3.new(Fl.width - Fl.wall * 2, Fl.water, length), base * CFrame.new(x, spout + Fl.height + Fl.water / 2, zFar + length / 2), { color = C.water })
	Kit.box(m, "SpoutWater", Vector3.new(Fl.width - Fl.wall * 2, Fl.drop, B.fall.sheet), base * CFrame.new(x, wheelTop + Fl.drop / 2, wz), { color = C.fall }):SetAttribute("Element", "flow")
	local foot = T.wheelAt - r - T.paddle.Y / 2 -- under the lowest paddle
	local stream = B.fall.stream
	Kit.box(m, "WheelWater", Vector3.new(Fl.width, foot - stream, B.fall.sheet), base * CFrame.new(x, (foot + stream) / 2, wz), { color = C.fall }):SetAttribute("Element", "flow")
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, T.base.Z / 2 + T.light.out), T.light, C.glow, C.glowNeon).Name = "MillLight"
end

-- ---------------------------------------------------------------------------------------------------------- flow

local function falls(cfg: any, B: any, ctx: any, parent: Instance)
	local F, C, L, Sh = B.fall, ctx.colors, ctx.L, cfg.Shared
	local low, mid, back = L.terraces[1], L.terraces[2], L.terraces[3]
	local lipBack, lipMid = back.inner - Sh.capOverhang, mid.inner - Sh.capOverhang
	for n, angle in B.falls do
		local m = Art.model(`Waterfall{n}`, "waterfall", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		-- the audit reads the ground under the middle of a model's box: a fall steps down three terraces, so that middle is
		-- on the middle terrace, 41% up the fall once the deck went to the level line (2026-12-05; was 35% at deck 8). The pond
		-- sits on the deck (measured -144.00 on -144.00), so nothing is sunk.
		m:SetAttribute("LF_AllowBury", true)
		m:SetAttribute("Flow", "waterfall")
		local function at(out: number, y: number, along: number?): CFrame
			return Kit.frame(cfg, angle, out, y, along)
		end
		-- foam streaks down a sheet whose pit-side face is on the ring `face`, so it reads as water (CP2 review R4:108)
		local function streaks(face: number, yTop: number, yFoot: number)
			for _, along in F.streaks do
				Kit.box(m, "Streak", Vector3.new(F.streak.X, yTop - yFoot, F.streak.Z), at(face - F.streak.Z / 2, (yTop + yFoot) / 2, along), { color = C.foam })
			end
		end
		Kit.box(m, "Source", F.source, at(lipBack + F.source.Z / 2, back.floor + F.source.Y / 2), { color = C.water })
		Kit.box(m, "SheetUpper", Vector3.new(F.width, back.floor - mid.floor, F.sheet), at(lipBack - F.sheet / 2, (back.floor + mid.floor) / 2), { color = C.fall }):SetAttribute("Element", "flow")
		streaks(lipBack - F.sheet, back.floor, mid.floor)
		Kit.box(m, "FoamTop", F.foam, at(lipBack, back.floor + F.foam.Y / 4), { color = C.foam })
		local foamMid = Kit.box(m, "FoamMid", F.foam, at(lipBack - F.foam.Z / 2, mid.floor + F.foam.Y / 2), { color = C.foam })
		-- a low stone basin round the upper sheet's foot, open at its front for the stream (B01-14)
		local Ba = F.basin
		for _, sx in { -1, 1 } do
			Kit.box(m, "BasinRim", Ba.rim, at(lipBack - Ba.rim.Z / 2, mid.floor + Ba.rim.Y / 2, sx * (F.foam.X / 2 + Ba.rim.X / 2)), { color = C.stone })
			Kit.box(m, "BasinFront", Ba.front, at(lipBack - Ba.rim.Z - Ba.front.Z / 2, mid.floor + Ba.front.Y / 2, sx * Ba.frontAt), { color = C.stoneDark })
		end
		Kit.box(m, "Stream", Vector3.new(F.width, F.stream, lipBack - lipMid), at((lipBack + lipMid) / 2, mid.floor + F.stream / 2), { color = C.water })
		-- where the stream goes over the lip (B01-14): wider than the stream, its front and underside lipFoamProud out of
		-- the stream's, so none of its faces lies in one of the stream's planes (they flickered)
		Kit.box(m, "LipFoam", F.lipFoam, at(lipMid - F.lipFoamProud + F.lipFoam.Z / 2, mid.floor - F.lipFoamProud + F.lipFoam.Y / 2), { color = C.foam })
		Kit.box(m, "SheetLower", Vector3.new(F.width, mid.floor - low.floor, F.sheet), at(lipMid - F.sheet / 2, (mid.floor + low.floor) / 2), { color = C.fall }):SetAttribute("Element", "flow")
		streaks(lipMid - F.sheet, mid.floor, low.floor)
		Kit.box(m, "Pond", F.pond, at(F.pondOut, low.floor + F.pond.Y / 2), { color = C.water })
		Kit.box(m, "PondDeep", Vector3.new(F.pond.X * F.deepShare, F.pond.Y, F.pond.Z * F.deepShare), at(F.pondOut, low.floor + F.pond.Y / 2 + F.deepLift), { color = C.waterDeep })
		local foamLow = Kit.box(m, "FoamLow", F.foam, at(lipMid - F.foam.Z / 2, low.floor + F.pond.Y + F.foam.Y / 2), { color = C.foam })
		-- the mill's fall leaves a rock cleft high on the backdrop (B01-14: the wooden sluice read as a framed glass door):
		-- a stone lip over the sheet between stacked rocks, down to the balcony and across it to the source
		local H = F.high
		if H and table.find(H.angles, angle) then
			local wall, yTop = B.backdrop.ring, L.bottom + H.top
			Kit.box(m, "SpringHigh", H.spring, at(wall - H.spring.Z / 2, yTop + H.spring.Y / 2), { color = C.stone })
			for _, sx in { -1, 1 } do
				local y = back.floor
				for k = 1, #H.rocks do
					local r = H.rocks[if sx < 0 then k else #H.rocks + 1 - k] -- { height, width, depth }
					Kit.box(m, "CleftRock", Vector3.new(r[2], r[1], r[3]), at(wall - r[3] / 2, y + r[1] / 2, sx * (H.width / 2 + r[2] / 2)), { color = if k % 2 == 1 then C.stoneDark else C.stone })
					y += r[1]
				end
			end
			Kit.box(m, "SpringFoamHigh", H.springFoam, at(wall - H.spring.Z - H.springFoam.Z / 2, yTop - H.springFoam.Y / 2), { color = C.foam })
			Kit.box(m, "SheetHigh", Vector3.new(H.width, yTop - back.floor, F.sheet), at(wall - F.sheet / 2, (yTop + back.floor) / 2), { color = C.fall }):SetAttribute("Element", "flow")
			streaks(wall - F.sheet, yTop, back.floor)
			local highFoot = Kit.box(m, "FoamHighFoot", F.foam, at(wall - F.sheet - F.foam.Z / 2, back.floor + F.foam.Y / 2), { color = C.foam })
			local streamFrom = lipBack + F.source.Z -- the source pool's far edge
			Kit.box(m, "StreamHigh", Vector3.new(F.width, F.stream, wall - F.sheet - streamFrom), at((wall - F.sheet + streamFrom) / 2, back.floor + F.stream / 2), { color = C.water })
			drops(B, C, m, at(wall - F.sheet - F.dropPlate, yTop - F.dropPlate / 2), H.width, yTop - back.floor)
			emitter(highFoot, B.texture.smoke, F.mist, "Top", C.foam, C.foam, "Mist")
		end
		for _, sx in { -1, 1 } do
			-- the rocks either side of the sheet's top stand rockBack behind the lip, on the cap (the source pool's front is
			-- the lip: one plane flickered)
			Kit.box(m, "Rock", F.rock, at(lipBack + F.rockBack + F.rock.Z / 2, back.floor + F.rock.Y / 2, sx * (F.width / 2 + F.rock.X / 2)), { color = if sx < 0 then C.stone else C.stoneDark })
			Kit.box(m, "Rock", F.rock, at(F.pondOut, low.floor + F.rock.Y / 2, sx * (F.pond.X / 2 + F.rock.X / 4)), { color = if sx < 0 then C.stoneDark else C.stone })
		end
		-- motion without scripts: mist where the water lands, drops down both sheets
		emitter(foamMid, B.texture.smoke, F.mist, "Top", C.foam, C.foam, "Mist")
		emitter(foamLow, B.texture.smoke, F.mist, "Top", C.foam, C.foam, "Mist")
		drops(B, C, m, at(lipBack - F.sheet - F.dropPlate, back.floor - F.dropPlate / 2), F.width, back.floor - mid.floor)
		drops(B, C, m, at(lipMid - F.sheet - F.dropPlate, mid.floor - F.dropPlate / 2), F.width, mid.floor - low.floor)
		Art.pivotBottom(m, at(F.pondOut, low.floor))
		m.Parent = parent
	end
end

local function vines(cfg: any, B: any, ctx: any, parent: Instance)
	local V, C, L, Sh = B.vines, ctx.colors, ctx.L, cfg.Shared
	local mid, back = L.terraces[2], L.terraces[3]
	local m = Art.model("VineCurtain", "vine_curtain", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	m:SetAttribute("Flow", "vines")
	local top = back.floor - Sh.capThickness
	local height = top - mid.floor
	local out = back.inner - V.proud - V.strip.Z / 2
	local pinks = { C.blossomA, C.blossomC, C.blossomB }
	for k = 1, V.strips do
		local along = (k - (V.strips + 1) / 2) * V.gap
		local drop = height - ((k * 7) % 5) * V.ragged
		Kit.box(m, "Vine", Vector3.new(V.strip.X, drop, V.strip.Z), Kit.frame(cfg, V.angle, out, top - drop / 2, along), { color = C.vine }):SetAttribute("Element", "flow")
		local count = math.floor(drop / V.blossomEvery)
		for b = 1, count do
			local side = if (b + k) % 2 == 0 then 1 else -1
			Kit.box(m, "VineBlossom", V.blossom, Kit.frame(cfg, V.angle, out - V.strip.Z / 2 - V.blossom.Z / 2, top - b * V.blossomEvery + V.blossomEvery / 2, along + side * V.strip.X / 4), { color = pinks[(b + k) % #pinks + 1] })
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, V.angle, out, mid.floor))
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- wall

-- The back wall's set pieces (B01-07, B01-08): cliff houses, niches behind the heroes, rock buttresses in the gaps,
-- lit alcoves (each holds an animal spot) and stepped stairs. Every flat piece is fitted to the polygon wall (flatOut).
local function wallDetail(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local C, L = ctx.colors, ctx.L
	local mid, back = L.terraces[2], L.terraces[3]
	-- a cliff house beside a place's hero: a stone foundation, a cream front with a door and three lit windows in a row,
	-- a roof with a ridge and a plain banner hung from each of its ends (instead of single windows and banners). Its roof,
	-- banners and door are calm (houseRoof, stoneDark, woodDark): the maroon and gold stay on the heroes (B01-08)
	local H = B.house
	for n, angle in B.houses do
		local m = Art.model(`CliffHouse{n}`, "cliff_house", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local half = math.max(H.roof.X, H.foundation.X, H.bannerAt * 2 + H.banner.X) / 2
		local out = flatOut(cfg, angle, back.inner, half, H.proud) -- the wall side of every piece
		local function box(name: string, size: Vector3, x: number, y: number, from: number, look: any): Part
			-- `from`: how far in front of the wall side the piece's back face stands
			return Kit.box(m, name, size, Kit.frame(cfg, angle, out - from - size.Z / 2, y + size.Y / 2, x), look)
		end
		local y = mid.floor
		box("Foundation", H.foundation, 0, y, 0, { color = C.stone })
		y += H.foundation.Y
		box("Front", H.front, 0, y, 0, { color = C.wall })
		box("Door", H.door, 0, y, H.front.Z, { color = C.woodDark })
		for _, wx in H.windows do
			box("Window", H.window, wx, y + H.windowAt, H.front.Z, { color = C.glowNeon, material = Enum.Material.Neon })
		end
		y += H.front.Y
		box("Roof", H.roof, 0, y, 0, { color = C.houseRoof })
		box("Ridge", H.ridge, 0, y + H.roof.Y, 0, { color = C.stoneDark })
		for _, sx in { -1, 1 } do
			box("Banner", H.banner, sx * H.bannerAt, y - H.banner.Y, 0, { color = C.houseRoof })
		end
		Art.pivotBottom(m, Kit.frame(cfg, angle, out, mid.floor))
		m.Parent = parent
	end
	-- a recessed niche behind each secondary hero: a dark panel between stone pilasters under a lintel. A niche behind a
	-- waterfall (the gate's) leaves the fall's width open in its panel and lintel: fitted to the wall, they stand inside
	-- the fall's upper sheet, which hides that stretch anyway
	local N = B.niche
	for n, e in B.niches do
		local angle: number, half: number = e[1], e[2]
		local y0, y1 = L.bottom + e[3], L.bottom + e[4]
		local m = Art.model(`HeroNiche{n}`, "wall_niche", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local outer = half + N.pilaster.X + N.lintelOver
		local out = flatOut(cfg, angle, back.inner, outer, N.proud)
		local open = if table.find(B.falls, angle) then B.fall.width / 2 else 0 -- the stretch either side of the middle left open
		local function across(name: string, reach: number, height: number, depth: number, y: number, color: Color3)
			local stretches = if open > 0 then { { -reach, -open }, { open, reach } } else { { -reach, reach } }
			for _, st in stretches do
				Kit.box(m, name, Vector3.new(st[2] - st[1], height, depth), Kit.frame(cfg, angle, out - depth / 2, y, (st[1] + st[2]) / 2), { color = color })
			end
		end
		across("NichePanel", half, y1 - y0, N.depth, (y0 + y1) / 2, C.niche)
		for _, sx in { -1, 1 } do
			Kit.box(m, "Pilaster", Vector3.new(N.pilaster.X, y1 - y0, N.pilaster.Z), Kit.frame(cfg, angle, out - N.pilaster.Z / 2, (y0 + y1) / 2, sx * (half + N.pilaster.X / 2)), { color = C.stone })
		end
		across("Lintel", outer, N.lintel, N.lintelDepth, y1 + N.lintel / 2, C.stoneLight)
		Art.pivotBottom(m, Kit.frame(cfg, angle, out, y0))
		m.Parent = parent
	end
	-- rock buttresses in the gaps between places: stepped blocks from a cliff's foot to over the cap above it, mossy on top
	local Bu = B.buttress
	for n, e in B.buttresses do
		local angle: number, ti: number = e[1], e[2]
		local blocks: { any } = Bu[ti]
		local m = Art.model(`Buttress{n}`, "wall_buttress", B.name)
		local foot = L.terraces[ti - 1].floor
		local out = flatOut(cfg, angle, L.terraces[ti].inner, blocks[1][1] / 2, 0)
		local y = foot
		for _, b in blocks do
			Kit.box(m, "Rock", Vector3.new(b[1], b[2], b[3]), Kit.frame(cfg, angle, out - b[3] / 2, y + b[2] / 2), { color = C[b[4]] })
			y += b[2]
		end
		local last = blocks[#blocks]
		Kit.box(m, "Moss", Vector3.new(last[1], Bu.moss, last[3]), Kit.frame(cfg, angle, out - last[3] / 2, y + Bu.moss / 2), { color = C.moss })
		Art.pivotBottom(m, Kit.frame(cfg, angle, out, foot))
		m.Parent = parent
	end
	-- alcoves: a lit recess, a ledge and an arch; each ledge holds an animal spot and a small lamp
	local A = B.alcove
	for n, a in B.alcoves do
		local angle: number, ti: number, up: number = a[1], a[2], a[3]
		local out = flatOut(cfg, angle, L.terraces[ti].inner, A.ledge.X / 2, 0)
		local foot = L.terraces[ti - 1].floor
		local m = Art.model(`Alcove{n}`, "wall_alcove", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local y = foot + up
		Kit.box(m, "Recess", A.recess, Kit.frame(cfg, angle, out - A.recess.Z / 2, y + A.recess.Y / 2), { color = C.recess })
		Kit.box(m, "Ledge", A.ledge, Kit.frame(cfg, angle, out - A.ledge.Z / 2, y - A.ledge.Y / 2), { color = C.cap })
		Kit.box(m, "Arch", A.arch, Kit.frame(cfg, angle, out - A.arch.Z / 2, y + A.recess.Y + A.arch.Y / 2), { color = C.stone })
		-- a lamp beside the spot, so the alcove reads lit, not as a dark window (CP2 review R5:127)
		Kit.box(m, "AlcoveLamp", A.lamp, Kit.frame(cfg, angle, out - A.ledge.Z / 2, y + A.lamp.Y / 2, A.lampAt), { color = C.glowNeon, material = Enum.Material.Neon })
		Art.pivotBottom(m, Kit.frame(cfg, angle, out - A.ledge.Z / 2, y - A.ledge.Y))
		m.Parent = parent
		local spot = Kit.box(markers, `AnimalSpot_Alcove{n}`, A.spot, Kit.frame(cfg, angle, out - A.ledge.Z / 2, y + A.spot.Y / 2), { color = C.moss })
		spot:SetAttribute("Biome", B.index)
		spot:SetAttribute("Where", "alcove")
		spot:SetAttribute("LF_AllowFloat", true)
		Art.tag(spot, "AnimalSpot")
	end
	-- stepped stairs carved up the back wall
	local S = B.wallStair
	for n, st in B.wallStairs do
		local m = Art.model(`WallStair{n}`, "wall_stair", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		for k = 1, st.steps do
			local along = (k - (st.steps + 1) / 2) * S.run
			local y = mid.floor + st.from + (k - 1) * S.rise
			Kit.box(m, "Step", S.step, Kit.frame(cfg, st.angle, back.inner - S.step.Z / 2, y + S.step.Y / 2, along), { color = if k % 2 == 1 then C.stone else C.stoneDark })
		end
		Art.pivotBottom(m, Kit.frame(cfg, st.angle, back.inner - S.step.Z / 2, mid.floor + st.from))
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- ceiling

-- A blossom puff on a rope: a saturated body over a deep pink underside, each two crossed slabs with cut corners.
local function puff(m: Model, top: CFrame, rope: number, P: any, C: any, ropeWidth: number)
	Kit.box(m, "Rope", Vector3.new(ropeWidth, rope, ropeWidth), top * CFrame.new(0, -rope / 2, 0), { color = C.rope })
	local s: Vector3 = P.size
	local at = top * CFrame.new(0, -rope - s.Y / 2, 0)
	for _, size in { Vector3.new(s.X, s.Y, s.Z - P.cut * 2), Vector3.new(s.X - P.cut * 2, s.Y, s.Z) } do
		Kit.box(m, "Puff", size, at, { color = C[P.color] }):SetAttribute("Foliage", true)
	end
	local u = Vector3.new(s.X - P.underInset * 2, P.underHeight, s.Z - P.underInset * 2)
	local under = top * CFrame.new(0, -rope - s.Y - P.underHeight / 2, 0)
	for _, size in { Vector3.new(u.X, u.Y, u.Z - P.cut * 2), Vector3.new(u.X - P.cut * 2, u.Y, u.Z) } do
		Kit.box(m, "PuffUnder", size, under, { color = C[P.under] }):SetAttribute("Foliage", true)
	end
end

-- The ceiling (B01-02, B01-09): clusters (B01.ceilingClusters), each item on a visible maroon rope: a big kit lantern
-- of a place's own shape or a big blossom ball high in the top floor's first-sight strip, blossom puffs and paper
-- lanterns hanging at staggered drops under them; and root masses in the gaps between places, which break the ceiling's
-- radial strips. Fix round 3: four clusters of seven, with seven paper lanterns of fifteen (the compass pieces carry
-- the four looks now).
local function ceiling(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local C, L, P = ctx.colors, ctx.L, B.lanterns
	local ballHeight = 0
	for _, layer in B.ball.layers do
		ballHeight += layer[2]
	end
	for _, cl in B.ceilingClusters do
		local place: string, angle: number, ring: number = cl[1], cl[2], cl[3]
		local m = Art.model(`CeilingCluster_{place}`, "ceiling_cluster", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		for _, item in cl[4] do
			local kind: string, rope: number = item[1], item[4]
			local top = Kit.frame(cfg, angle, ring + item[3], L.ceiling, item[2])
			if kind == "puff" then
				puff(m, top, rope, B.puff, C, P.string)
			elseif kind == "lantern" then
				paperLantern(m, top, rope, P, C)
			else
				Kit.box(m, "Rope", Vector3.new(P.string, rope, P.string), top * CFrame.new(0, -rope / 2, 0), { color = C.rope })
				if kind == "ball" then -- a big blossom ball: the lead's layered clump in the kit trees' colours
					clump(m, top, { "Ball", 0, -rope - ballHeight, 0, B.ball.width, B.ball.width }, B.ball.layers, C, nil)
				else -- a big lantern from the kit; its paper and glow count as "hanging" for BandTests
					local template = kit:FindFirstChild(kind)
					assert(template and template:IsA("Model"), `biome {B.name}: no kit model '{kind}' for the ceiling cluster {place}`)
					local _, size = (template :: Model):GetBoundingBox()
					local lantern = Art.place(kit, kind, top * CFrame.new(0, -rope - size.Y, 0), m)
					for _, p in lantern:GetDescendants() do
						if p:IsA("BasePart") and (p.Name == "Body" or p.Name == "Glow") then
							p:SetAttribute("Element", "hanging")
						end
					end
				end
			end
		end
		Art.pivotBottom(m, Kit.frame(cfg, angle, ring, L.ceiling))
		m.Parent = parent
	end
	-- root masses in the gaps between places (B01-09: they break the ceiling's radial strips): a root plate on the
	-- ceiling and strands of the garden's roots hanging from it
	local R = B.ceilingRoot
	for n, e in B.ceilingRoots do
		local angle: number, ring: number = e[1], e[2]
		local m = Art.model(`CeilingRoots{n}`, "ceiling_roots", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		Kit.box(m, "RootPlate", R.plate, Kit.frame(cfg, angle, ring, L.ceiling - R.plate.Y / 2), { color = C.trunkA })
		for _, r in R.strands do -- { along, outward, length }, under the plate
			Kit.box(m, "Root", Vector3.new(R.strand, r[3], R.strand), Kit.frame(cfg, angle, ring + r[2], L.ceiling - R.plate.Y - r[3] / 2, r[1]), { color = C.trunkB })
		end
		Art.pivotBottom(m, Kit.frame(cfg, angle, ring, L.ceiling))
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- north

-- The north place (B01-04, XB-11): a lantern-lit tea pavilion on the balcony in the middle of the landing's view, a
-- tea table under its stacked roofs, a small lantern under each eave and stepping stones from the balcony's lip; and a
-- giant stone lantern on the middle terrace at north-west, beside the elevator. The lantern trees and planters around
-- the pavilion are the TeaGarden story group.
local function north(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local T, C, L = B.pavilion, ctx.colors, ctx.L
	local floor = L.terraces[T.terrace].floor
	local m = Art.model("TeaPavilion", "tea_pavilion", B.name)
	local base = Kit.frame(cfg, T.angle, T.out, floor)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
	end
	box("Platform", T.platform, 0, 0, 0, { color = C.stoneLight })
	local y = T.platform.Y
	box("Floor", T.floor, 0, y, 0, { color = C.wood })
	y += T.floor.Y
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			box("Post", T.post, sx * T.postAt.X, y, sz * T.postAt.Y, { color = C.roof })
		end
	end
	local eaves = y + T.post.Y
	local roofY = eaves
	for i, r in T.roofs do
		box("Roof" .. i, r, 0, roofY, 0, { color = if i == #T.roofs then C.roofLight else C.roof })
		roofY += r.Y
	end
	box("Knob", T.knob, 0, roofY, 0, { color = C.gold })
	local r1: Vector3 = T.roofs[1]
	local function corner(sx: number, sz: number): (number, number)
		return sx * (r1.X / 2 - T.tip.X / 2), sz * (r1.Z / 2 - T.tip.Z / 2)
	end
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local cx, cz = corner(sx, sz)
			box("RoofTip", T.tip, cx, eaves + r1.Y, cz, { color = C.roofLight })
		end
	end
	for _, k in T.lanternCorners do -- fix round 3: lanterns under the two corners towards the landing only
		local cx, cz = corner(k[1], k[2])
		paperLantern(m, base * CFrame.new(cx, eaves, cz), T.lanternCord, B.smallLanterns, C)
	end
	Art.place(kit, "TeaTable", base * CFrame.new(0, y, 0), m)
	for _, s in T.path do -- { along, towards the pit }
		box("PathStone", T.pathStone, s[1], 0, s[2], { color = C.stone })
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, y + T.light.at, 0), T.light, C.glow, C.glowNeon).Name = "PavilionLight"
	-- the giant stone lantern: its own kit model (G.scale, if a config gives one, scales it); its light a little in front
	-- of the lit box
	local G = B.giantLantern
	local gm = Art.place(kit, G.kit, Kit.frame(cfg, G.angle, G.out, L.terraces[G.terrace].floor) * CFrame.Angles(0, math.rad(G.yaw), 0), parent, G.scale)
	gm.Name = "GiantLantern"
	local glow = gm:FindFirstChild("Light")
	assert(glow and glow:IsA("BasePart"), `biome {B.name}: the kit model '{G.kit}' has no part 'Light'`)
	Biome.light(ctx.lights, (glow :: BasePart).CFrame * CFrame.new(0, 0, -G.light.out), G.light, C.glow, C.glowNeon).Name = "GiantLanternLight"
end

-- ---------------------------------------------------------------------------------------------------------- compass

-- Fix round 3, Rule 1 (FIX3_BRIEF): the top floor sees the biome as a strip about 20 studs tall between the floor's edge
-- and the ceiling, and its four looks were alike. One big piece per direction stands in that strip, each with its own
-- silhouette, dominant colour and Neon accent (B01.compass; S is the lead's crown): every part is tagged by
-- compassModel. Numbers in ConfigB01.compass.

-- E, the pagoda lantern: the Lantern Pagoda's roof tiers as a big lantern hung from the ceiling on a rope, square tiers
-- bottom first (bodies and crimson roofs with turned-up tips), a Neon band round its second body. It hangs: LF_AllowFloat.
local function pagodaLantern(cfg: any, B: any, ctx: any, parent: Instance)
	local P, C, L = B.compass.E, ctx.colors, ctx.L
	local m = Art.model("CompassE_PagodaLantern", "compass_pagoda_lantern", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	local top = L.ceiling - P.hang
	local base = Kit.frame(cfg, P.angle, P.ring, top) -- y 0 is the lantern's top, under the rope
	Kit.box(m, "Rope", Vector3.new(P.rope, P.hang, P.rope), base * CFrame.new(0, P.hang / 2, 0), { color = C.rope })
	local height = 0
	for _, t in P.tiers do
		height += t[3]
	end
	local y = -height
	for i, t in P.tiers do
		local name: string, w: number, h: number, key: string = t[1], t[2], t[3], t[4]
		Kit.box(m, name, Vector3.new(w, h, w), base * CFrame.new(0, y + h / 2, 0), { color = C[key] })
		if i == P.glow.tier then
			local gw = w + P.glow.proud * 2
			Kit.box(m, "Glow", Vector3.new(gw, P.glow.height, gw), base * CFrame.new(0, y + h / 2, 0), { color = C.glowNeon, material = Enum.Material.Neon })
		end
		if t.tips then
			for _, sx in { -1, 1 } do
				for _, sz in { -1, 1 } do
					Kit.box(m, "RoofTip", P.tip, base * CFrame.new(sx * (w / 2 - P.tip.X / 2), y + h + P.tip.Y / 2, sz * (w / 2 - P.tip.Z / 2)), { color = C[P.tipColor] })
				end
			end
		end
		y += h
	end
	compassModel(m, "E")
	Art.pivotBottom(m, base)
	m.Parent = parent
end

-- N, the golden gate: a torii on the balcony beside the landing, two posts under a tie beam, a lit lintel and a top beam
-- with turned-up ends. From the pit the landing's right posts fall in its opening.
local function torii(cfg: any, B: any, ctx: any, parent: Instance)
	local P, C, L = B.compass.N, ctx.colors, ctx.L
	local m = Art.model("CompassN_GoldenGate", "compass_torii", B.name)
	local base = Kit.frame(cfg, P.angle, P.ring, L.terraces[P.terrace].floor)
	local look = { color = C[P.color] }
	local function box(name: string, size: Vector3, x: number, y: number, part: any?)
		Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, 0), part or look)
	end
	for _, sx in { -1, 1 } do
		box("Post", P.post, sx * P.postAt, 0)
	end
	box("Nuki", P.nuki, 0, P.nukiAt)
	local postTop = P.post.Y
	local strutFoot = P.nukiAt + P.nuki.Y
	box("Strut", Vector3.new(P.strut.X, postTop - strutFoot, P.strut.Z), 0, strutFoot)
	box("Shimaki", P.shimaki, 0, postTop, { color = C.glowNeon, material = Enum.Material.Neon })
	local beam = postTop + P.shimaki.Y
	box("Kasagi", P.kasagi, 0, beam)
	for _, sx in { -1, 1 } do
		box("KasagiTip", P.tip, sx * (P.kasagi.X / 2 - P.tip.X / 2), beam + P.kasagi.Y)
	end
	compassModel(m, "N")
	Art.pivotBottom(m, base)
	m.Parent = parent
end

-- W, the waterwheel: the mill's wheel (wheel(), its four paddles) on an axle from a stone pier behind it, a lit hub, a
-- spring rock beside it and a flume from the rock over the top paddle; at the flume's end a spout turns the water out
-- over the wheel's pit side, and a sheet falls from it into a pool on the balcony.
local function waterwheel(cfg: any, B: any, ctx: any, parent: Instance)
	local P, C, L = B.compass.W, ctx.colors, ctx.L
	local m = Art.model("CompassW_Waterwheel", "compass_waterwheel", B.name)
	local base = Kit.frame(cfg, P.angle, P.ring, L.terraces[P.terrace].floor)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any)
		Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
	end
	local wx, wy = P.wheelAt, P.wheelUp
	local centre = base * CFrame.new(wx, wy, 0)
	wheel(m, centre, P, { color = C[P.rimColor] }, { color = C.woodDark })
	local r = P.wheel / 2
	for _, p in { { 0, 1 }, { 0, -1 }, { 1, 0 }, { -1, 0 } } do
		local size = if p[1] == 0 then P.paddle else Vector3.new(P.paddle.Y, P.paddle.X, P.paddle.Z)
		Kit.box(m, "Paddle", size, centre * CFrame.new(p[1] * r, p[2] * r, 0), { color = C.woodDark })
	end
	-- the hub on the spokes' front (the spokes are half the wheel's depth), the axle from the pier's front into it
	Kit.box(m, "Hub", P.hub, centre * CFrame.new(0, 0, P.wheelDepth / 4 + P.hub.Z / 2), { color = C.glowNeon, material = Enum.Material.Neon })
	local pz = -P.pierBack
	box("Pier", Vector3.new(P.pier.X, wy + P.axle / 2, P.pier.Z), wx, 0, pz, { color = C.stone }) -- up to the axle's top, so the whole axle's end meets it
	local zFront, zPier = P.wheelDepth / 2, pz + P.pier.Z / 2
	Kit.box(m, "Axle", Vector3.new(P.axle, P.axle, zFront - zPier), base * CFrame.new(wx, wy, (zFront + zPier) / 2), { color = C.woodDark })
	-- the spring rock, stacked blocks bottom first
	local y = 0
	for k, b in P.rocks do -- { width, height, depth }
		box("SpringRock", Vector3.new(b[1], b[2], b[3]), P.rockAt, y, P.rockBack, { color = if k % 2 == 1 then C.stoneDark else C.stone })
		y += b[2]
	end
	-- the flume from the rock's top block to past the wheel's middle, on the top paddle; the spout at its end reaches
	-- out over the paddles' front, and the sheet falls from it to the pool
	local F, S = P.flume, P.spill
	local foot = wy + r + P.paddle.Y / 2 -- the top paddle's top: the flume's foot
	local x0, x1 = P.rockAt + P.rocks[#P.rocks][1] / 2, wx + F.reach
	box("Flume", Vector3.new(x1 - x0, F.height, F.width), (x0 + x1) / 2, foot, 0, { color = C.woodDark })
	local sz = P.paddle.Z / 2 + S.gap + S.thick / 2 -- the sheet's middle, in front of the paddles
	local spoutBack, spoutFront = -F.width / 2, sz + S.thick / 2
	box("Spout", Vector3.new(S.width, F.height, spoutFront - spoutBack), wx + S.at, foot, (spoutBack + spoutFront) / 2, { color = C.woodDark })
	box("Spill", Vector3.new(S.width, foot - P.pool.Y, S.thick), wx + S.at, P.pool.Y, sz, { color = C.fall })
	box("Pool", P.pool, wx, 0, P.poolBack, { color = C.water })
	compassModel(m, "W")
	Art.pivotBottom(m, base)
	m.Parent = parent
end

-- The deep wall (fix round 3, the cp3a council: "flat pink on pink"): the shell's cliffs take B.wallColor, a deep calm
-- rose a clear value step under the tree, over the palette's cliff (as Biome04's wallFallback recolours its cliffs).
-- Their tile stays; only the colour under it changes. It finds the cliffs by BiomeBuild's Element tags ("cliff1" to
-- "cliff3") and fails loudly when it finds none (a renamed tag would otherwise leave the palette's wall in place).
local function deepWall(B: any, ctx: any)
	local wall: Color3 = ctx.colors[B.wallColor]
	assert(wall, `biome {B.name}: no colour '{tostring(B.wallColor)}' for wallColor`)
	ctx.colors.cliff = wall
	local recoloured = 0
	for _, p in ctx.shell:GetDescendants() do
		local e = p:GetAttribute("Element")
		if p:IsA("BasePart") and typeof(e) == "string" and string.match(e, "^cliff") then
			p.Color = wall
			recoloured += 1
		end
	end
	assert(recoloured > 0, `biome {B.name}: deepWall found no shell part tagged Element "cliff..." to recolour`)
end

-- ---------------------------------------------------------------------------------------------------------- far, floating, spots

-- Silhouettes on the backdrop in three rows (B01-05, XB-03): stepped hills, far pagodas and blossom trees; the front row
-- deep plum and lowest, the back row tallest and lightest, so the backdrop reads in layers that fade with distance.
-- Each shape is flat, square to its angle, at its row's ring, or nearer where its widest slab would cross the polygon
-- backdrop (flatOut, far.proud): a wide slab between two sides' middles reached up to a stud into the wall. All the
-- slabs of one shape share its ring, so they stay one flat cut-out.
local function far(cfg: any, B: any, ctx: any, parent: Instance)
	local R, C, L = B.far, ctx.colors, ctx.L
	local back = L.terraces[#L.terraces]
	local m = Art.model("FarSilhouettes", "far_silhouette", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	local widest = math.max(R.tree.trunkWidth, table.unpack(R.tree.layers)) -- a far tree's widest slab, as a share of its width
	for _, s in R.shapes do -- { row, kind, angle, width, height above the balcony }
		local row = R.rows[s[1]]
		local kind: string, angle: number, width: number, height: number = s[2], s[3], s[4], s[5]
		local half = width / 2 * (if kind == "pagoda" then R.pagoda.roofOver elseif kind == "tree" then widest else 1)
		local ring = math.min(row[1], flatOut(cfg, angle, B.backdrop.ring, half, R.proud) - R.thickness / 2)
		local function slab(name: string, w: number, y: number, h: number)
			Kit.box(m, name, Vector3.new(w, h, R.thickness), Kit.frame(cfg, angle, ring, y + h / 2), { color = C[row[2]] })
		end
		local y = back.floor
		if kind == "hill" then
			local w, h = width, height / R.hill.steps
			for _ = 1, R.hill.steps do
				slab("Hill", w, y, h)
				y += h
				w *= R.hill.shrink
			end
		elseif kind == "pagoda" then
			local P = R.pagoda
			local tier = height / P.tiers
			for t = 1, P.tiers do
				local w = width * (1 - (t - 1) / (P.tiers + 1))
				slab("FarPagoda", w, y, tier * P.bodyShare)
				slab("FarPagodaRoof", w * P.roofOver, y + tier * P.bodyShare, tier * (1 - P.bodyShare))
				y += tier
			end
		else -- a blossom tree: a trunk and a rounded crown
			local T = R.tree
			local trunk = height * T.trunkHeight
			slab("FarTrunk", width * T.trunkWidth, y, trunk)
			y += trunk
			local h = (height - trunk) / #T.layers
			for _, share in T.layers do
				slab("FarCrown", width * share, y, h)
				y += h
			end
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, R.rows[1][1], back.floor))
	m.Parent = parent
end

local function floating(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local C, L = ctx.colors, ctx.L
	for n, c in B.clouds do
		local m = Art.place(kit, "Cloud", Kit.frame(cfg, c[1], c[2], L.bottom + c[3]), parent)
		m.Name = `Cloud{n}`
		m:SetAttribute("LF_AllowFloat", true)
	end
	-- falling petals: an unseen emitter plate over two places and one under the tree's canopy, in the open (inside the
	-- crown the clumps hid nearly half of the petals' time)
	local P = B.petals
	for n, p in P.plates do -- { angle, ring, band y, size }
		local plate = Kit.box(parent, `Petals{n}`, p[4], Kit.frame(cfg, p[1], p[2], L.bottom + p[3]), { color = C.blossomC, transparency = 1 })
		plate:SetAttribute("LF_AllowFloat", true)
		emitter(plate, B.texture.square, P, "Bottom", P.colorA, P.colorB, "Petals")
	end
end

local function spots(cfg: any, B: any, ctx: any, markers: Instance)
	local C, L = ctx.colors, ctx.L
	local A = B.alcove
	for n, angle in B.animalSpots do
		local spot = Kit.box(markers, `AnimalSpot_Terrace{n}`, A.spot, Kit.frame(cfg, angle, B.animalSpotOut, L.terraces[1].floor + A.spot.Y / 2), { color = C.moss })
		spot:SetAttribute("Biome", B.index)
		spot:SetAttribute("Where", "lower terrace")
		spot:SetAttribute("LF_AllowOverlap", true)
		Art.tag(spot, "AnimalSpot")
	end
end

-- ---------------------------------------------------------------------------------------------------------- build

-- Returns the biome's folder and its marker folder (for World._Markers), not parented.
function B1.build(cfg: any): (Folder, Folder)
	local B = cfg.B01
	local swap = swapOf(B)
	if swap then
		B = swap.config(B)
	end
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	deepWall(B, ctx)
	Biome.landing(cfg, B, root, ctx)
	local kit = if swap then swap.kit(cfg, B, ctx.colors) else Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	if swap then
		swap.lead(cfg, B, ctx, heroes)
	else
		lead(cfg, B, ctx, heroes)
	end
	pagoda(cfg, B, ctx, heroes)
	gate(cfg, B, ctx, heroes)
	mill(cfg, B, ctx, heroes)
	falls(cfg, B, ctx, flow)
	vines(cfg, B, ctx, flow)
	wallDetail(cfg, B, ctx, props, markers)
	Biome.groups(cfg, B, ctx, kit, props)
	north(cfg, B, ctx, kit, props)
	far(cfg, B, ctx, props)
	ceiling(cfg, B, ctx, kit, float)
	pagodaLantern(cfg, B, ctx, float) -- the compass pieces (S is the lead's crown): the hanging one with the ceiling's ...
	torii(cfg, B, ctx, props) -- ... the standing ones with the props, so the audit looks at each
	waterwheel(cfg, B, ctx, props)
	floating(cfg, B, ctx, kit, float)
	spots(cfg, B, ctx, markers)
	for _, bulb in ctx.lights:GetChildren() do
		bulb:SetAttribute("LF_AllowFloat", true)
		bulb:SetAttribute("LF_AllowOverlap", true)
	end
	return root, Biome.markers(cfg, B, ctx)
end

return B1
