--!strict
-- What every biome has in common (WORLD_BRIEF section 7): the shell (ceiling slab, transition band with nameplates,
-- cliffs with our tile, terrace caps, backdrop bands), the landing ledge at north, and its markers (dig volume, pit
-- boundary panels). A biome's own generator (Biome01.luau, ...) calls these and then dresses the result.
-- The interface: a biome fills the ring from PIT_RADIUS to PIT_RADIUS + GALLERY_DEPTH and BIOME_HEIGHT studs of
-- height; nothing reaches inside PIT_RADIUS; the top TRANSITION_HEIGHT studs are the trim ring; the elevator notch
-- and the landing are at north; one folder, one generator, one seed.
-- Every stud and colour comes from WorldConfig (Shared, B01, B02, ...) and BiomePalette (generated from the bible).
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Phase 3 (research/phase3/fix_b01_b02_spec_v002.md, for every biome): the trim's lowest stripe is built as an exact
-- band and the name plates' corners beside it are closed (P9); emitters take an optional `sizeJitter` (P10). New and
-- optional: `capTopTile`, the terraces whose cap tops also get our tile (P10, R4:102). A biome that sets neither
-- option builds as before, except that for every biome the trim's lowest stripe is now exact pieces (a box and two
-- corner triangles per side, the same boxes as before) and six plate-coloured triangles close the corners beside the
-- three name plates: +42 + 6 parts per biome, no config needed.
-- Phase 3 fix round 2 (research/phase3/impl/FIX2_BRIEF.md, "Shared change"; review_p3 XB-01, XB-06, XB-12, B03-14,
-- B04-03, B04-10, B04-17). New and optional, and a biome without them builds as before: `capTop` with `capLip` (the
-- caps' tops in a calmer colour beside a lip along each pit edge, in the cap colour or `capLipColor`, Neon with
-- `capLipNeon`), `ledgeShade` (a dark band at the foot of every cap's pit face) and `landingColors` (the biome's own
-- landing colours; a deck in its own colour takes the biome's own tile on top too); see the terraces and
-- Biome.landing. They reach a biome's terrace caps and its landing, nothing else: the ledges of B03-05 and B03-12 are
-- Biome03's cake-wall layers (ConfigB03 `wall`), not caps, and Biome03 builds their lips and shade bands itself.
-- For every biome: each landing rail bar runs into the hanging posts at its ends; the side bars also rest on upright
-- square posts (Shared.landingRailPost thick), the back bar on none, since the landing view looks over it (B03-14);
-- the name plates' text keeps a 2% margin (was 8%), so it is larger (XB-12, B04-17). New Shared keys it reads:
-- landingRailPost (always) and capLip (for a biome with capTop that gives no capLip of its own).
-- Status: run in Studio 2026-12-01 (fix round 2, corrected after its code review: the four biomes rebuilt from it at
-- 23:53; every world check passes, self-test 7 of 7).

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Palette = require(script.Parent.BiomePalette) :: any

local Biome = {}

-- Heights (relative to ORIGIN) and rings of a biome.
function Biome.layout(cfg: any, B: any): any
	local top = -cfg.SURFACE_THICKNESS - (B.index - 1) * cfg.BIOME_HEIGHT
	local bottom = top - cfg.BIOME_HEIGHT
	local ceiling = top - cfg.TRANSITION_HEIGHT
	local terraces = {}
	for i, t in B.terraces do
		terraces[i] = { floor = bottom + t.floor, inner = t.inner, outer = t.outer }
	end
	return { index = B.index, top = top, bottom = bottom, ceiling = ceiling, open = ceiling - bottom, terraces = terraces, back = cfg.PIT_RADIUS + cfg.GALLERY_DEPTH }
end

-- The biome's colours: the bible's palette under fixed keys, and the biome's own prop colours.
function Biome.colors(cfg: any, B: any): (any, any)
	local p = Palette[B.index]
	local c = table.clone(B.colors)
	c.cliff = p.cliff
	c.cap = p.cap
	c.pop = p.accent -- the accent this biome owns
	c.glow = p.glow
	c.glowNeon = p.glowPart -- the glow as a Neon part colour (measured scale)
	c.second = p.second
	c.digBase = p.digBase
	c.digAlternate = p.digAlternate
	c.oreNeon = p.orePart
	for i, col in p.backdrop do
		c["back" .. i] = col
	end
	return c, p
end

-- A colour that a fix round 2 key of a biome's config names: one of the biome's colour keys (its own or the palette's,
-- as Biome.colors gives them) or a Color3.
local function colorOf(B: any, C: any, value: any, what: string): Color3
	if typeof(value) == "Color3" then
		return value
	end
	local c = if type(value) == "string" then C[value] else nil
	assert(typeof(c) == "Color3", `biome {B.name}: no colour '{tostring(value)}' for {what}`)
	return c
end

-- The biome's name on a plate. The text keeps 2% of the face free round it (8% until fix round 2: on a phone the
-- names read small, XB-12); TextScaled makes it as large as the rest of the face allows.
local function nameplate(part: BasePart, face: string, B: any, C: any, where: string)
	Art.sign(part, face, string.upper(B.name), { color = C.plateText, font = Enum.Font.GothamBlack, pad = 0.02, name = "Nameplate" })
	part:SetAttribute("Biome", B.index)
	part:SetAttribute("BiomeName", B.name)
	part:SetAttribute("Facing", where)
	Art.tag(part, "BiomeNameplate")
end

-- The shell into `root` (folders Shell, Terraces, TransitionBand). Returns the context the dressing works with.
function Biome.shell(cfg: any, B: any, root: Instance): any
	local Sh = cfg.Shared
	Biome.bulb = Sh.lightBulb -- the size of every landmark light's bulb (Biome.light)
	local L = Biome.layout(cfg, B)
	local C, P = Biome.colors(cfg, B)
	local R = cfg.PIT_RADIUS
	local strong = B.strongTile == true
	local notch = { { -Sh.notchWidth / 2, Sh.notchWidth / 2 } }
	local notchBack = R + Sh.notchDepth
	local shell = Kit.folder(root, "Shell")
	local terraces = Kit.folder(root, "Terraces")
	local trim = Kit.folder(root, "TransitionBand")
	local function north(value: any, other: any): (number) -> any
		return function(i: number): any
			return if i == 0 then value else other
		end
	end
	-- the slab: its underside is this biome's ceiling; the elevator notch passes through it at north
	local slab = { color = C.ceiling, query = true }
	local slabInner, slabOuter = R + Sh.trimDepth, L.back + Sh.slabReach
	for _, e in Art.band(shell, cfg, "Slab", slabInner, slabOuter, L.top, cfg.TRANSITION_HEIGHT, slab, north("skip", "full")) do
		-- the ceiling: our tile on the slab's underside where the biome asks for it (CP2 review: a flat ceiling read as a void)
		if B.ceilingTile and e.part:IsA("Part") then
			Art.tile(cfg, e.part, "Bottom", strong)
		end
	end
	Art.band(shell, cfg, "SlabNotchIn", slabInner, notchBack, L.top, cfg.TRANSITION_HEIGHT, slab, north(notch, "skip"))
	Art.band(shell, cfg, "SlabNotchOut", notchBack, slabOuter, L.top, cfg.TRANSITION_HEIGHT, slab, north("full", "skip"))
	-- the transition band's trim ring, in stripes, top first; on the name sides one plate carries the biome's name
	local nameSide: { [number]: boolean } = {}
	for _, s in B.nameSides do
		nameSide[s] = true
	end
	local u = Art.ringTileU(cfg, R)
	local half = Kit.halfSide(cfg, R)
	local function trimSpec(i: number): any
		if nameSide[i] then
			return "skip"
		end
		return if i == 0 then notch else "full"
	end
	local y = L.top
	for n, stripe in B.trim do
		local h: number, key: string = stripe[1], stripe[2]
		assert(C[key], `biome {B.name}: no colour '{key}' for trim stripe {n}`)
		local look = { color = C[key], material = if stripe.neon then Enum.Material.Neon else nil, collide = true }
		-- the lowest stripe's underside is seen from below: exact pieces (a box and two corner triangles per side), so
		-- its corners close; Art.ringFace leaves a wedge open behind every corner, which showed as a notch in the line
		-- (CP2 review R2:51, R3:83, R4:107). The stripes above keep ringFace: the band hides their wedges.
		local made = if n == #B.trim
			then Art.band(trim, cfg, "Trim" .. n, R, R + Sh.trimDepth, y, h, look, trimSpec)
			else Art.ringFace(trim, cfg, "Trim" .. n, R, y, h, Sh.trimDepth, look, trimSpec)
		for _, e in made do
			if stripe.tile then
				Art.tileWall(cfg, e.part, "Back", strong, u, e.from + half)
			end
		end
		y -= h
	end
	assert(math.abs(y - L.ceiling) < 0.01, `biome {B.name}: the trim stripes must add up to TRANSITION_HEIGHT`)
	-- the name sides' half of the lowest stripe's corners, in the plate's colour: the band skips the name sides, so at
	-- the six corners beside the three plates only the stripe's half of the wedge was closed (critique S17)
	local lowest: number = B.trim[#B.trim][1]
	Art.band(trim, cfg, "NameplateCorners", R, R + Sh.trimDepth, L.ceiling + lowest, lowest, { color = C.plate, collide = true }, function(i: number): any
		return if nameSide[i] then "corners" else "skip"
	end)
	local facing = { [0] = "N", [cfg.PIT_SIDES / 4] = "E", [cfg.PIT_SIDES / 2] = "S", [cfg.PIT_SIDES * 3 / 4] = "W" }
	for _, e in Art.ringFace(trim, cfg, "Nameplate", R, L.top, cfg.TRANSITION_HEIGHT, Sh.trimDepth, { color = C.plate, collide = true }, function(i: number): any
		return if nameSide[i] then "full" else "skip"
	end) do
		nameplate(e.part, "Back", B, C, facing[e.side] or tostring(e.side))
	end
	-- terraces: a cliff with our tile and a brighter cap on each; the pit-edge cliff and cap keep the notch open
	-- Optional (`B.capTopTile`, a list of terrace indices; CP2 review R4:102, the ground read as flat colour): those caps'
	-- tops get our tile too, one texture per side's box: U along the side from its clockwise end on the ring tile's
	-- width (so the checker closes round the ring and turns 15 degrees at every joint), V outward from the cap's inner
	-- edge. The corner triangles between the boxes stay plain. Without the key no top is tiled.
	-- Optional, fix round 2 (FIX2_BRIEF "Shared change"; review_p3 XB-01, XB-06, B04-03): each one absent builds as
	-- before. They shape the terrace caps only; a ledge a biome builds on its walls (Biome03's cake layers) is its own.
	--   capTop = "<colour key>"   the caps' tops in this calmer colour (a Color3 works too). A lip `capLip` studs wide
	--                             (Shared.capLip if the biome gives none) along each cap's pit edge keeps the cap colour,
	--                             and with it the cap's pit face and our tile there; lip and top are two rings side by
	--                             side, the lip's outer edge the top's inner edge (no overlap, no two faces in one plane).
	--                             The lip starts at the cap's pit face, on an inner terrace capOverhang in front of the
	--                             cliff, so it is capLip wide on every terrace (Biome04's ledge lines cover exactly that).
	--                             capTopTile then tiles the calm top only: V outward from the lip, U on the ring at the
	--                             lip's outer edge.
	--   capLipColor = "<colour key>", capLipNeon = true   with capTop only: the lip in this colour instead of the cap's
	--                             (a Color3 works too), and in Neon, a lit edge with no tile on its face (XB-01 asks for
	--                             a Neon cyan lip in the dark bands).
	--   ledgeShade = { height = <studs>, color = "<colour key>" }   the lowest `height` studs of every cap are a ring of
	--                             their own in this colour (or a Color3), under the rest of the cap: each cap's pit face is
	--                             a lit strip at the top over a dark band, and the overhang's underside is dark too, so the
	--                             ledge reads as a step with a shaded front. `height` stays under Shared.capThickness (the
	--                             cap keeps a lit layer on top); the band carries no tile.
	-- Their colour keys are read here, when the shell is built: a biome that recolours its palette after Biome.shell (as
	-- Biome04's wallFallback does with "cliff") gives these keys colours of their own.
	local topTiled: { [number]: boolean } = {}
	for _, ti in B.capTopTile or {} do
		topTiled[ti] = true
	end
	local calm: Color3? = if B.capTop ~= nil then colorOf(B, C, B.capTop, "capTop") else nil
	local lip = B.capLip or Sh.capLip -- the lip's width, with capTop
	if calm then
		assert(typeof(lip) == "number" and lip > 0, `biome {B.name}: capTop needs a lip over 0 studs wide (capLip, or Shared.capLip)`)
	end
	assert(calm or (B.capLipColor == nil and not B.capLipNeon), `biome {B.name}: capLipColor and capLipNeon change the lip, which only capTop builds`)
	local lipColor: Color3 = if B.capLipColor ~= nil then colorOf(B, C, B.capLipColor, "capLipColor") else C.cap
	local lipNeon = B.capLipNeon == true
	local shade: { height: number, color: Color3 }? = nil
	if B.ledgeShade ~= nil then
		local S = B.ledgeShade
		assert(typeof(S.height) == "number" and S.height > 0 and S.height < Sh.capThickness, `biome {B.name}: ledgeShade.height must be over 0 and under Shared.capThickness ({Sh.capThickness}), so a lit layer stays on the cap`)
		shade = { height = S.height, color = colorOf(B, C, S.color, "ledgeShade.color") }
	end
	local lit = Sh.capThickness - (if shade then shade.height else 0) -- the cap's top layer, over the shade
	local period = cfg.Tile.square * 2
	local below = L.bottom
	for i, t in L.terraces do
		local capTop = t.floor
		local cliffTop = capTop - Sh.capThickness
		local pitEdge = i == 1
		if cliffTop - below > 0.01 then
			local uu, hh = Art.ringTileU(cfg, t.inner), Kit.halfSide(cfg, t.inner)
			-- B.cliffColors[i] (optional, a colour key or Color3) gives terrace i's cliff its own colour (Sudsy Springs' darker
			-- wall III, 2026-12-05); without it every cliff is the palette's cliff, as before
			local cliffColor: Color3 = if B.cliffColors ~= nil and B.cliffColors[i] ~= nil then colorOf(B, C, B.cliffColors[i], `cliffColors[{i}]`) else C.cliff
			-- B.untiledCliffs[i] (optional, 2026-12-08, Upside Outback's cloud wall: no checker on the clouds) leaves terrace
			-- i's cliff without our tile; without it every cliff is tiled, as before
			local tiled = not (B.untiledCliffs ~= nil and B.untiledCliffs[i] == true)
			for _, e in Art.ringFace(shell, cfg, "Cliff" .. i, t.inner, cliffTop, cliffTop - below, Sh.cliffThickness, { color = cliffColor, collide = pitEdge, query = true }, if pitEdge then north(notch, "full") else nil) do
				e.part:SetAttribute("Element", "cliff" .. i)
				if tiled then
					Art.tileWall(cfg, e.part, "Back", strong, uu, e.from + hh)
				end
			end
		end
		local capInner = if pitEdge then t.inner else t.inner - Sh.capOverhang
		-- One ring of this cap from apothem r0 to r1, `height` studs down from yTop. At the pit edge the notch stays open
		-- at north: the other sides are one band, north a band cut round the notch out to notchBack and a whole band
		-- behind it. Returns the boxes as { part, side, from, to, inner }, `inner` the apothem of the box's pit-side face.
		local function capRing(name: string, r0: number, r1: number, yTop: number, height: number, color: Color3, material: Enum.Material?): { any }
			local look = { color = color, material = material, collide = pitEdge, query = true }
			local made = {}
			-- (2026-12-19, biome floor flicker fix, Research/Biome review 2026-12-19/flicker) no cap reaches under the biome's
			-- bottom: there its pit face shared the next biome's trim ring plane (streaks on the pit wall at every seam)
			height = math.min(height, yTop - L.bottom)
			if height <= 0.01 then
				return made
			end
			local function add(list: { any }, inner: number)
				for _, e in list do
					e.inner = inner
					table.insert(made, e)
				end
			end
			if not pitEdge then
				add(Art.band(terraces, cfg, name, r0, r1, yTop, height, look, function(): any
					return "full"
				end), r0)
				return made
			end
			add(Art.band(terraces, cfg, name, r0, r1, yTop, height, look, north("skip", "full")), r0)
			if r0 < notchBack - 0.01 then
				add(Art.band(terraces, cfg, name .. "NotchIn", r0, math.min(r1, notchBack), yTop, height, look, north(notch, "skip")), r0)
			end
			if r1 > notchBack + 0.01 then
				local from = math.max(r0, notchBack)
				add(Art.band(terraces, cfg, name .. "NotchOut", from, r1, yTop, height, look, north("full", "skip")), from)
			end
			return made
		end
		-- the lit layer: one ring in the cap colour, or with capTop the lip and the calm top beside it; then the shade
		local front: { any } -- the lit layer's boxes; those on capInner carry the cap's pit face
		local tops: { any } -- the boxes whose tops capTopTile tiles, from the ring `topFrom` outward
		local topFrom = capInner
		if calm then
			topFrom = capInner + lip
			assert(topFrom < t.outer - 0.01, `biome {B.name}: capLip ({lip}) must be under the depth of terrace {i}`)
			front = capRing("Cap" .. i .. "Lip", capInner, topFrom, capTop, lit, lipColor, if lipNeon then Enum.Material.Neon else nil)
			tops = capRing("Cap" .. i, topFrom, t.outer, capTop, lit, calm)
		else
			front = capRing("Cap" .. i, capInner, t.outer, capTop, lit, C.cap)
			tops = front
		end
		if shade then
			capRing("Cap" .. i .. "Shade", capInner, t.outer, capTop - lit, shade.height, shade.color)
		end
		if not lipNeon then -- a Neon lip is a lit edge: no tile on its face
			local uc, hc = Art.ringTileU(cfg, capInner), Kit.halfSide(cfg, capInner)
			for _, e in front do
				if math.abs(e.inner - capInner) < 0.01 then
					Art.tileWall(cfg, e.part, "Back", strong, uc, e.from + hc)
				end
			end
		end
		if topTiled[i] then
			-- the top face's pattern starts at the box's +X (clockwise), +Z (pit-side) corner; U runs to -X, V outward
			local ut, ht = Art.ringTileU(cfg, topFrom), Kit.halfSide(cfg, topFrom)
			for _, e in tops do
				Art.tile(cfg, e.part, "Top", strong, ut, (ht - e.to) % ut, (e.inner - topFrom) % period, period)
			end
		end
		below = capTop
	end
	-- the backdrop: flat colour bands from the last terrace to the ceiling. `bands` is a number (the palette's
	-- colours, equal heights) or a list of { height, colour key, tile = true, neon = true }. `neon` (2026-12-07, biome 6's
	-- Ember Line) makes the band a Neon part.
	local last = L.terraces[#L.terraces]
	local bd = B.backdrop
	local list = {}
	if typeof(bd.bands) == "number" then
		local h = (L.ceiling - last.floor) / bd.bands
		for k = 1, bd.bands do
			table.insert(list, { h, "back" .. k })
		end
	else
		list = bd.bands
	end
	local yb = L.ceiling
	local ub, hb = Art.ringTileU(cfg, bd.ring), Kit.halfSide(cfg, bd.ring)
	for k, entry in list do
		assert(C[entry[2]], `biome {B.name}: no colour '{entry[2]}' for backdrop band {k}`)
		for _, e in Art.ringFace(shell, cfg, "Backdrop" .. k, bd.ring, yb, entry[1], Sh.cliffThickness, { color = C[entry[2]], material = if entry.neon then Enum.Material.Neon else nil, query = true }) do
			e.part:SetAttribute("Element", "backdrop")
			if entry.tile then
				Art.tileWall(cfg, e.part, "Back", strong, ub, e.from + hb)
			end
		end
		yb -= entry[1]
	end
	assert(math.abs(yb - last.floor) < 0.01, `biome {B.name}: the backdrop bands must reach from the ceiling to the last terrace`)
	-- the shell is this biome's ground for the toolkit's audit
	for _, folder in { shell, terraces, trim } do
		for _, d in folder:GetDescendants() do
			if d:IsA("BasePart") then
				Art.tag(d, "LF_Ground")
			end
		end
	end
	return { L = L, colors = C, palette = P, strong = strong, shell = shell, terraces = terraces, trim = trim }
end

-- The landing ledge: a deck hung under the ceiling at north, either side of the elevator notch, with railings, the
-- biome's name twice over its opening to the pit, the elevator stop marker and room for a vendor.
-- Its colours are Config.Shared.landingColors, each one replaced where the biome's optional `landingColors` names it
-- (fix round 2, B04-10: { deck = ..., trim = ..., post = ..., rail = ... }, each a Color3 or one of the biome's colour
-- keys; any of the shared keys may be given, the rest stay shared). A deck in the biome's own colour carries the
-- biome's own tile on top as well as underneath (the soft tile read nearly flat on a dark deck); the shared deck keeps
-- the soft tile on top.
function Biome.landing(cfg: any, B: any, root: Instance, ctx: any): Folder
	local Sh, C, L = cfg.Shared, ctx.colors, ctx.L
	local LC = table.clone(Sh.landingColors)
	for key, value in B.landingColors or {} do
		assert(Sh.landingColors[key] ~= nil, `biome {B.name}: landingColors.{tostring(key)} is not one of Shared.landingColors (deck, trim, post, rail, stop, vendor)`)
		LC[key] = colorOf(B, C, value, `landingColors.{tostring(key)}`)
	end
	local ownDeck = B.landingColors ~= nil and B.landingColors.deck ~= nil
	local R = cfg.PIT_RADIUS
	local folder = Kit.folder(root, "Landing")
	local top = L.ceiling - Sh.landingBelowCeiling
	local w, d, th = Sh.landingWidth, Sh.landingDepth, Sh.landingThickness
	local nw, nd = Sh.notchWidth, Sh.notchDepth
	local function piece(name: string, x0: number, x1: number, o0: number, o1: number)
		local p = Kit.box(folder, name, Vector3.new(x1 - x0, th, o1 - o0), Kit.frame(cfg, 0, R + (o0 + o1) / 2, top - th / 2, (x0 + x1) / 2), { color = LC.deck, collide = true })
		Art.tile(cfg, p, "Top", ownDeck and ctx.strong)
		Art.tile(cfg, p, "Bottom", ctx.strong) -- the underside is what a digger sees (CP2 review: a plain brown box)
		Art.tag(p, "LF_Ground")
	end
	piece("DeckLeft", -w / 2, -nw / 2, 0, d)
	piece("DeckRight", nw / 2, w / 2, 0, d)
	piece("DeckBack", -nw / 2, nw / 2, nd, d)
	-- a glowing strip under the deck's edge over the pit, so the elevator stop reads from the dig floor (CP2 review)
	local glow = Sh.landingGlow
	for _, seg in { { -w / 2, -nw / 2 }, { nw / 2, w / 2 } } do
		local strip = Kit.box(folder, "DeckGlow", Vector3.new(seg[2] - seg[1], glow, glow), Kit.frame(cfg, 0, R + glow / 2, top - th - glow / 2, (seg[1] + seg[2]) / 2), { color = C.glowNeon, material = Enum.Material.Neon })
		strip:SetAttribute("LF_AllowFloat", true) -- it hangs under the deck
	end
	Kit.box(folder, "DeckTrim", Vector3.new(w, th / 2, th / 2), Kit.frame(cfg, 0, R + d + th / 4, top - th / 4), { color = LC.trim }):SetAttribute("LF_AllowFloat", true)
	-- the four posts it hangs from, at its corners
	local post = Sh.landingPost
	local hang = Sh.landingBelowCeiling
	local hangX = w / 2 - post / 2 -- their middles, either side of the notch ...
	local hangOut = { post, d - post / 2 } -- ... and behind the pit wall: near the pit and at the back
	for _, sx in { -1, 1 } do
		for _, out in hangOut do
			local p = Kit.box(folder, "HangPost", Vector3.new(post, hang, post), Kit.frame(cfg, 0, R + out, top + hang / 2, sx * hangX), { color = LC.post, collide = true })
			p:SetAttribute("LF_AllowOverlap", true)
		end
	end
	-- railings: the two sides and the back; the front is open to the pit. Each bar runs from one hanging post's middle to
	-- the next, so the hanging posts hold its ends, on a line half a rail post in from the deck's edge. The side bars also
	-- rest on upright square posts, railPost studs thick, with their outer faces on the deck's edge, as tall as
	-- Shared.landingRail (so the bar lies half sunk in their tops): evenly over the clear stretch between the hanging
	-- posts, about every landingRailEvery studs, always an odd number of gaps (a rail's middle is open), each post's
	-- middle on a whole stud. The back bar has no posts between its hanging posts: the landing view looks over it 45
	-- degrees down, which leans every upright in its frame (B03-14 read the 0.6-stud posts there as diagonal braces; four
	-- 2-stud posts there would cover about 19.5% of the landing_N frame). The side posts and the hanging posts stand
	-- outside that frame.
	local rail = Sh.landingRail
	local railPost = Sh.landingRailPost
	assert(typeof(railPost) == "number" and railPost > 0, "Config.Shared.landingRailPost (the landing side rails' square posts, in studs) is missing")
	local railLook = { color = LC.rail, collide = true }
	local function railing(name: string, alongX: boolean, line: number, from: number, to: number, posts: boolean)
		-- alongX: the bar runs across (the back rail) at `line` studs behind the pit wall, else in depth (a side) at
		-- `line` studs clockwise of the notch's middle; from and to are its ends along its length
		local function frame(along: number, y: number): CFrame
			return if alongX then Kit.frame(cfg, 0, R + line, y, along) else Kit.frame(cfg, 0, R + along, y, line)
		end
		local len = to - from
		local bar = Kit.box(folder, name, if alongX then Vector3.new(len, rail.X, rail.Z) else Vector3.new(rail.X, rail.X, len), frame((from + to) / 2, top + rail.Y), railLook)
		bar:SetAttribute("LF_AllowOverlap", true) -- a rail lies on its own posts and runs into the hanging posts
		bar:SetAttribute("LF_AllowFloat", true)
		if not posts then
			return
		end
		local a, b = from + post / 2, to - post / 2 -- the clear stretch between the hanging posts
		local gaps = math.max(1, 2 * math.round(((b - a) / Sh.landingRailEvery - 1) / 2) + 1)
		local gap = (b - a - (gaps - 1) * railPost) / gaps
		for k = 1, gaps - 1 do
			local at = math.round(a + k * gap + (k - 0.5) * railPost)
			local p = Kit.box(folder, name .. "Post", Vector3.new(railPost, rail.Y, railPost), frame(at, top + rail.Y / 2), railLook)
			p:SetAttribute("LF_Collide", true)
			p:SetAttribute("LF_AllowOverlap", true)
		end
	end
	local sideX = w / 2 - railPost / 2
	railing("RailLeft", false, -sideX, hangOut[1], hangOut[2], true)
	railing("RailRight", false, sideX, hangOut[1], hangOut[2], true)
	railing("RailBack", true, d - railPost / 2, -hangX, hangX, false)
	-- the north nameplates: the biome's name either side of the rail, above the opening
	local sign = Sh.landingSign
	for _, sx in { -1, 1 } do
		local plate = Kit.box(folder, if sx < 0 then "NameSignLeft" else "NameSignRight", sign, Kit.frame(cfg, 0, R + Sh.landingSignOut, L.ceiling - Sh.landingSignDrop - sign.Y / 2, sx * Sh.landingSignSide), { color = C.plate })
		plate:SetAttribute("LF_AllowFloat", true)
		nameplate(plate, "Back", B, C, "N")
	end
	-- markers: where the elevator stops, and where a vendor could stand
	local stop = Kit.box(folder, "ElevatorStop", Sh.stopPad, Kit.frame(cfg, 0, R + Sh.stopOut, top + Sh.stopPad.Y / 2), { color = LC.stop, material = Enum.Material.Neon })
	stop:SetAttribute("Biome", B.index)
	stop:SetAttribute("BiomeName", B.name)
	stop:SetAttribute("LF_AllowOverlap", true)
	Art.tag(stop, "ElevatorStop")
	Art.tag(stop, "BiomeLanding")
	local vendor = Kit.box(folder, "VendorSpot", Sh.vendorPad, Kit.frame(cfg, 0, R + Sh.vendorAt.Y, top + Sh.vendorPad.Y / 2, Sh.vendorAt.X), { color = LC.vendor })
	vendor:SetAttribute("Biome", B.index)
	vendor:SetAttribute("Marker", "LandingVendor")
	vendor:SetAttribute("LF_AllowOverlap", true)
	-- one real light under the ceiling
	local lamp = Kit.box(folder, "Lamp", Vector3.new(post, post, post), Kit.frame(cfg, 0, R + d / 2, L.ceiling - post / 2), { color = C.glowNeon, material = Enum.Material.Neon })
	lamp:SetAttribute("LF_AllowFloat", true)
	local light = Instance.new("PointLight")
	light.Range = Sh.landingLight.range
	light.Brightness = Sh.landingLight.brightness
	light.Color = Sh.landingLight.color
	light.Shadows = false
	light.Parent = lamp
	return folder
end

-- The biome's markers for World._Markers: the dig volume of its band and the pit boundary panels (invisible
-- collision on the pit wall's line wherever the gallery is open; open at the landing's doors and at the notch).
function Biome.markers(cfg: any, B: any, ctx: any): Folder
	local Sh, L = cfg.Shared, ctx.L
	local R = cfg.PIT_RADIUS
	local folder = Kit.folder(nil, B.folder)
	folder:SetAttribute("Biome", B.index)
	local volume = Kit.cylinder(folder, cfg, "DigVolume", R, L.top, L.top - L.bottom, { color = ctx.colors.digBase, transparency = 1 })
	volume:SetAttribute("Biome", B.index)
	volume:SetAttribute("BiomeName", B.name)
	volume:SetAttribute("Top", L.top)
	volume:SetAttribute("Bottom", L.bottom)
	volume:SetAttribute("Radius", R)
	volume:SetAttribute("Sides", cfg.PIT_SIDES)
	Art.tag(volume, "DigVolume")
	local half = Kit.halfSide(cfg, R)
	local notch = { -Sh.notchWidth / 2, Sh.notchWidth / 2 }
	local low = L.terraces[1].floor
	local deck = L.ceiling - Sh.landingBelowCeiling
	local doorTop = deck + Sh.landingDoor
	local look = { color = ctx.colors.cap, transparency = 1, collide = true }
	local function panels(name: string, yTop: number, yBottom: number, spec: (number) -> any)
		if yTop - yBottom < 0.01 then
			return
		end
		for _, e in Art.ringFace(folder, cfg, name, R, yTop, yTop - yBottom, Sh.panelThickness, look, spec) do
			e.part:SetAttribute("Biome", B.index)
			Art.tag(e.part, "PitBoundary")
		end
	end
	-- every side but north: one panel from the lower terrace to the ceiling
	panels("PitBoundary", L.ceiling, low, function(i: number): any
		return if i == 0 then "skip" else "full"
	end)
	-- north: closed below the landing's deck (the notch stays open), open across the doors, closed above them
	panels("PitBoundaryNorthLow", deck - Sh.landingThickness, low, function(i: number): any
		return if i == 0 then { notch } else "skip"
	end)
	panels("PitBoundaryNorthHigh", L.ceiling, doorTop, function(i: number): any
		return if i == 0 then { notch } else "skip"
	end)
	folder:SetAttribute("DoorHalfWidth", half)
	return folder
end

-- A PointLight in a small block of a landmark (real lights only on hero landmarks; no shadows).
function Biome.light(parent: Instance, cf: CFrame, spec: any, color: Color3, neon: Color3): Part
	assert(Biome.bulb, "Biome.shell sets the light bulb's size (Shared.lightBulb) before any light is built")
	local bulb = Kit.box(parent, "LightBulb", Vector3.new(Biome.bulb, Biome.bulb, Biome.bulb), cf, { color = neon, material = Enum.Material.Neon })
	local light = Instance.new("PointLight")
	light.Range = spec.range
	light.Brightness = spec.brightness
	light.Color = color
	light.Shadows = false
	light.Parent = bulb
	return bulb
end

-- Story groups of kit props on a terrace: `groups[name]` lists { kit model, studs along the ring, studs outward,
-- yaw, scale }; `placements` lists { group, angle, ring, terrace }.
function Biome.groups(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	for n, place in B.placements do
		local name: string, angle: number, ring: number, terrace: number = place[1], place[2], place[3], place[4]
		local list = B.groups[name]
		assert(list, `biome {B.name}: no prop group '{name}'`)
		local floor = ctx.L.terraces[terrace].floor
		local folder = Kit.folder(parent, string.format("%02d_%s_%d", n, name, angle))
		for _, item in list do
			local cf = Kit.frame(cfg, angle, ring + item[3], floor, item[2]) * CFrame.Angles(0, math.rad(item[4]), 0)
			Art.place(kit, item[1], cf, folder, item[5])
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------- helpers

-- Degrees between two directions.
function Biome.angleGap(a: number, b: number): number
	return math.abs((a - b + 540) % 360 - 180)
end

-- Is (angle, ring) inside one of the keep-out entries { angle, degrees either side, ring below, ring from? }?
function Biome.avoided(list: { any }, angle: number, ring: number): boolean
	for _, a in list do
		if Biome.angleGap(angle, a[1]) < a[2] and ring < a[3] and ring >= (a[4] or 0) then
			return true
		end
	end
	return false
end

-- A frame on the flat face of the ring wall whose apothem is `ring`, in the direction `angle`, `proud` studs in
-- front of the face: +Z points at the pit, +X runs clockwise along the face. (Kit.frame at an apothem is on the face
-- only in the middle of a side; towards a corner it stands up to 0.9% of the ring in front of it, turned up to 7.5
-- degrees.)
function Biome.onWall(cfg: any, angle: number, ring: number, proud: number, y: number, along: number?): CFrame
	local step = 360 / cfg.PIT_SIDES
	local side = math.round(angle / step) * step
	return Kit.frame(cfg, side, ring - proud, y, ring * math.tan(math.rad(angle - side)) + (along or 0))
end

-- A box standing on the plane of `foot`, leaning by `rot`: its lowest corner touches the plane, its middle is above
-- the foot.
function Biome.leaning(parent: Instance, name: string, size: Vector3, foot: CFrame, rot: CFrame, look: any): Part
	local up = rot:VectorToObjectSpace(Vector3.yAxis)
	local reach = (math.abs(up.X) * size.X + math.abs(up.Y) * size.Y + math.abs(up.Z) * size.Z) / 2
	return Kit.box(parent, name, size, foot * CFrame.new(0, reach, 0) * rot, look)
end

-- A particle emitter on `host` from a spec { rate, lifetime, speed, size, transparency, fade, spread, accel?, spin?,
-- emission?, sizeJitter? }. Motion without scripts; the host is tagged so a later client script can put far ones to
-- sleep. `sizeJitter` lets each particle's size vary by that share of the size either way (an envelope on both
-- keypoints), so drops and motes stop reading as even dashes (CP2 review R2:49, R3:80); without it, sizes only ramp.
function Biome.emitter(host: BasePart, texture: string, E: any, direction: string, colorA: Color3, colorB: Color3, kind: string): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = kind
	e.Texture = texture
	e.Rate = E.rate
	e.Lifetime = NumberRange.new(E.lifetime[1], E.lifetime[2])
	e.Speed = NumberRange.new(E.speed[1], E.speed[2])
	local j: number = E.sizeJitter or 0
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, E.size[1], E.size[1] * j), NumberSequenceKeypoint.new(1, E.size[2], E.size[2] * j) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(E.fade, E.transparency[1]), NumberSequenceKeypoint.new(1 - E.fade, E.transparency[2]), NumberSequenceKeypoint.new(1, 1) })
	e.Color = ColorSequence.new(colorA, colorB)
	e.LightEmission = E.emission or 0
	e.LightInfluence = 0
	e.SpreadAngle = Vector2.new(E.spread, E.spread)
	e.EmissionDirection = (Enum.NormalId :: any)[direction]
	e.Acceleration = E.accel or Vector3.zero
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-(E.spin or 0), E.spin or 0)
	e.Parent = host
	host:SetAttribute("Effect", kind)
	Art.tag(host, "AmbientEffect")
	return e
end

-- An alcove on a wall: a dark recess, a ledge and an arch over it; the ledge holds an animal spot (a marker).
-- `face` is a frame on the wall's face at the ledge's top (Biome.onWall with proud 0). The biome's `alcove` table
-- gives the sizes and the colour keys archColor and spotColor.
function Biome.alcove(B: any, ctx: any, parent: Instance, markers: Instance, n: number, face: CFrame): Model
	local A, C = B.alcove, ctx.colors
	local m = Art.model(`Alcove{n}`, "wall_alcove", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	Kit.box(m, "Recess", A.recess, face * CFrame.new(0, A.recess.Y / 2, A.recess.Z / 2), { color = C.recess })
	Kit.box(m, "Ledge", A.ledge, face * CFrame.new(0, -A.ledge.Y / 2, A.ledge.Z / 2), { color = C.cap })
	Kit.box(m, "Arch", A.arch, face * CFrame.new(0, A.recess.Y + A.arch.Y / 2, A.arch.Z / 2), { color = C[A.archColor] })
	Art.pivotBottom(m, face * CFrame.new(0, -A.ledge.Y, A.ledge.Z / 2))
	m.Parent = parent
	local spot = Kit.box(markers, `AnimalSpot_Alcove{n}`, A.spot, face * CFrame.new(0, A.spot.Y / 2, A.ledge.Z / 2), { color = C[A.spotColor] })
	spot:SetAttribute("Biome", B.index)
	spot:SetAttribute("Where", "alcove")
	spot:SetAttribute("LF_AllowFloat", true)
	Art.tag(spot, "AnimalSpot")
	return m
end

return Biome
