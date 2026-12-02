--!strict
-- Biome 3, Wafer Cliffs (BIOME_BIBLE.md; research/phase3/b03_wafer_cliffs_spec_v002.md; fix round 2:
-- research/phase3/impl/FIX2_BRIEF.md, review_p3 B03-01 to B03-14, XB-01, XB-02, XB-06, XB-11): a bakery canyon. A tall
-- wall of stacked wafer and cake layers stands close to the pit, icing drips off every layer and chocolate runs down it.
-- The shell, the landing and the markers come from BiomeBuild (with the round-2 keys capTop, ledgeShade and
-- landingColors); this file dresses them as four places, each with its own cake-wall layers and its own candy colour:
--   Fountain Terrace (N, beside the landing): the Chocolate Fountain, four bowls with gold Neon rims, its chocolate
--     running on down a stepped cascade into a basin; the Sugar Gate in the landing's sightline; a chocolate corner.
--   Sweet Shop (E): the Sweet Dispenser, a candy-red gumball machine with glowing gumballs and two jars of glowing
--     sweets, over a striped shop front on the lower terrace; a twin chocolate fall.
--   Cake Court (S): the Layer Cake Tower (lead: five iced tiers, three tall candles with Neon flames, cores and lights),
--     a wide chocolate curtain, a glowing candy jar on the counter, cupcakes.
--   Lolly Garden (W): the Checker Lollies, four giant lollipops with glowing checker cells, and a garden of lollipops.
-- Between them: four red and white J-hooked candy canes, wafer-cookie chandeliers on licorice ropes, wafer blocks on the
-- backdrop, and an icing ledge with drips under the ceiling all round. The candy accent family (candy red, mint, candy
-- blue) leads on the heroes, the interactables and the rewards, each place with a colour of its own, and the sweets on
-- the terraces wear it; the wall stays chocolate, caramel and wafer, but for one drip in three under the icing band in its
-- place's accent colour. Every cake-wall layer is a step of three tones: a lighter lip, its body, a dark under-strip.
-- Fix round 2's code review (fix2_problems_b03): the layers' under-strips, the accent drips, the feet's footColor, the
-- basins' rim colour, the fountain's bowl colours, the dispenser's jars on its plinth, the lollies' corner cut and light,
-- each icing-ledge drip tested at its own angle, and no magic numbers left (dropsBowl, sideDripPhase, cornerCut).
-- Frames: Kit.frame(cfg, angle, ring, y, along) has +X clockwise along the ring and +Z towards the pit.
-- Every stud and colour comes from WorldConfig.B03 (ConfigB03.luau), WorldConfig.Shared and the bible's palette.
-- One folder, one seed: regenerating this biome touches nothing else. The seed only jitters the cake wall's drips.
-- Nothing here moves by script: the flames, the chocolate and the sweets move by particles only.
-- Placement fractions of a part's own size (halves, quarters) stay in code; every other stud comes from the config.
-- Status: run in Studio 2026-12-01 (fix round 2: rebuilt from this file at 23:53: 2,342 parts; every world check passes, self-test 7 of 7). The first build had 1,570
-- parts.

local Kit = require(script.Parent.Kit)
local Art = require(script.Parent.Art)
local Biome = require(script.Parent.BiomeBuild)

local B3 = {}

local NEON = Enum.Material.Neon

local function cube(side: number): Vector3
	return Vector3.new(side, side, side)
end

-- Two crossed boxes on one frame, w x h x d and d x h x w: a round thing on the grid (Biome01's window frames).
local function crossed(m: Instance, name: string, w: number, h: number, d: number, cf: CFrame, look: any)
	Kit.box(m, name, Vector3.new(w, h, d), cf, look)
	Kit.box(m, name, Vector3.new(d, h, w), cf, look)
end

-- As many places as fit `pitch` apart in `width`, symmetric about its middle (a tier's drips and dots; critique S6).
local function row(width: number, pitch: number): { number }
	local n = width // pitch
	local out: { number } = {}
	for k = 1, n do
		table.insert(out, (k - (n + 1) / 2) * pitch)
	end
	return out
end

-- The side (0 to PIT_SIDES - 1) whose middle is nearest `angle`, and how far `angle` lies along that side's flat face at
-- the apothem `ring`, from its middle (clockwise).
local function sideOf(cfg: any, angle: number, ring: number): (number, number)
	local step = 360 / cfg.PIT_SIDES
	local k = math.round(angle / step)
	return k % cfg.PIT_SIDES, ring * math.tan(math.rad(angle - k * step))
end

-- Is `angle` inside the arc { from, to } (degrees, clockwise from `from`)?
local function inArc(angle: number, arc: { number }): boolean
	return (angle - arc[1]) % 360 <= (arc[2] - arc[1]) % 360
end

-- The look of a part in candy colour `key`, or in that colour's Neon part colour (B.neon) when `lit`.
local function candyLook(B: any, C: any, key: string, lit: boolean?): any
	if lit then
		local n = B.neon[key]
		assert(n and C[n], `biome {B.name}: no Neon colour for '{key}' (B.neon)`)
		return { color = C[n], material = NEON }
	end
	assert(C[key], `biome {B.name}: no colour '{key}'`)
	return { color = C[key] }
end

-- ---------------------------------------------------------------------------------------------------------- the cake wall

-- Which place (B.wall.sectors) each side of the ring belongs to; every side to exactly one.
local function wallSectors(cfg: any, B: any): { [number]: any }
	local of: { [number]: any } = {}
	for _, s in B.wall.sectors do
		for _, side in s.sides do
			assert(of[side] == nil, `biome {B.name}: side {side} is in two places of wall.sectors`)
			of[side] = s
		end
	end
	for side = 0, cfg.PIT_SIDES - 1 do
		assert(of[side] ~= nil, `biome {B.name}: side {side} is in no place of wall.sectors`)
	end
	return of
end

-- Where the wall's facings open, as { from, to } stretches along a side from its middle: the icing band on every side where
-- chocolate pours over the plateau's lip (a notch, B03-06), and on the cascade's side each layer of its place where the
-- cascade's step stands in for it. Returns the icing band's cuts by side, the layers' cuts by layer, and the cascade's side.
local function wallCuts(cfg: any, B: any, sectors: { [number]: any }): ({ [number]: { any } }, { [number]: { any } }, number)
	local F, K, ring = B.fall, B.cascade, B.terraces[2].inner
	local icing: { [number]: { any } } = {}
	local function cut(side: number, along: number, reach: number)
		icing[side] = icing[side] or {}
		table.insert(icing[side], { along - reach, along + reach })
	end
	for _, f in B.falls do
		local side, along = sideOf(cfg, f.angle, ring)
		local reach = 0
		for _, x in f.streams do
			reach = math.max(reach, math.abs(x) + f.widths[1] / 2)
		end
		cut(side, along, reach + F.notch)
	end
	local cside, calong = sideOf(cfg, B.fountain.angle, ring)
	cut(cside, calong, K.widths[1] / 2 + F.notch)
	for _, list in icing do
		table.sort(list, function(a: any, b: any): boolean
			return a[1] < b[1]
		end)
	end
	local count = #sectors[cside].layers
	assert(#K.steps == count and #K.widths == count + 1, `biome {B.name}: the cascade needs a step for each of its place's {count} layers and a sheet more`)
	local layers: { [number]: { any } } = {}
	for k, s in K.steps do -- the steps top first, the layers bottom first
		layers[count - k + 1] = { { calong - s.width / 2, calong + s.width / 2 } }
	end
	return icing, layers, cside
end

-- The cake wall's facings (Art.ringFace) and drips. Per place, each filling layer is a step of three tones, so the layers
-- read as ledges, not stripes painted on the wall (B03-05, B03-12), and change from place to place (B03-02): a lip on top in
-- a lighter colour standing `lipOver` in front of the body, the body `proud` in front of the wafer, and right under the
-- body a dark under-strip on the wafer (milk chocolate under caramel, the wafer in deep shade under chocolate). All round:
-- the icing band over the plateau's lip, notched where a fall pours, with its own under-strip. Drips hang under the icing
-- band (one in `accentEvery` in its place's accent colour, XB-02) and under every layer in its colour: a drip's place
-- along its side is whole studs from an even spacing plus a seeded jitter, clamped to the side (critique S5); it ends
-- `gap` over the layer or ground below it (or is left out), and none hangs near a fall, an alcove, the lead or the Sweet
-- Shop.
local function cakeWall(cfg: any, B: any, ctx: any, parent: Instance, rng: Random, sectors: { [number]: any })
	local C, L, W = ctx.colors, ctx.L, B.wall
	local ring = L.terraces[2].inner -- the wafer's face (96)
	local icingCuts, layerCuts, cside = wallCuts(cfg, B, sectors)
	local m = Art.model("CakeLayers", "cake_layers", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	m:SetAttribute("LF_AllowOverlap", true) -- a facing: the doors, the falls and the cascade's steps touch it
	local U, I = W.under, W.icing
	assert(U.proud < W.proud, `biome {B.name}: a layer's under-strip must stand behind its body (wall.under.proud under wall.proud)`)
	-- one ring of facing: its pit-side face on ring `front`, `depth` deep, from band y0 up `h`, on the sides `spec` gives
	local function facing(name: string, front: number, depth: number, y0: number, h: number, color: Color3, spec: (number) -> any)
		Art.ringFace(m, cfg, name, front, L.bottom + y0 + h, h, depth, { color = color }, spec)
	end
	local function colour(key: string, what: string): Color3
		assert(C[key], `biome {B.name}: no colour '{key}' for {what}`)
		return C[key]
	end
	for _, s in W.sectors do
		for k, l in s.layers do
			local bottom: number, height: number, body: string, lip: string, under: string = l[1], l[2], l[3], l[4], l[5]
			local function mine(side: number): boolean
				return sectors[side] == s
			end
			local function solid(side: number): any -- the body and the lip, open where the cascade's step stands
				if not mine(side) then
					return "skip"
				end
				return if side == cside and sectors[cside] == s and layerCuts[k] then layerCuts[k] else "full"
			end
			local what = `{s.name} layer {k}`
			facing(`{s.name}Layer{k}`, ring - W.proud, W.proud, bottom, height - W.lip, colour(body, what), solid)
			facing(`{s.name}Lip{k}`, ring - W.proud - W.lipOver, W.proud + W.lipOver, bottom + height - W.lip, W.lip, colour(lip, what .. "'s lip"), solid)
			-- the dark under-strip runs on behind the cascade's steps: they stand in front of it
			facing(`{s.name}Under{k}`, ring - U.proud, U.proud, bottom - U.height, U.height, colour(under, what .. "'s under-strip"), function(side: number): any
				return if mine(side) then "full" else "skip"
			end)
		end
	end
	facing("IcingBand", I.face, ring - cfg.Shared.capOverhang - I.face, I.bottom, I.height, C[I.color], function(side: number): any
		return icingCuts[side] or "full"
	end)
	facing("IcingUnder", ring - U.proud, U.proud, I.bottom - U.height, U.height, colour(U.icing, "the icing band's under-strip"), function(): any
		return "full"
	end)
	Art.pivotBottom(m, Kit.frame(cfg, 0, ring - W.proud, L.bottom))
	m.Parent = parent
	-- the drips
	local D, X = B.drip, B.dripClear
	local half = Kit.halfSide(cfg, ring)
	local function near(angle: number, at: number, studs: number): boolean
		return math.rad(Biome.angleGap(angle, at)) * ring < studs
	end
	local function clear(angle: number): boolean
		for _, arc in X.arcs do
			if inArc(angle, arc) then
				return false
			end
		end
		if near(angle, B.fountain.angle, X.fall) then -- the cascade
			return false
		end
		for _, f in B.falls do
			if near(angle, f.angle, X.fall) then
				return false
			end
		end
		for _, a in B.alcoves do
			if near(angle, a[1], X.alcove) then
				return false
			end
		end
		return true
	end
	local dm = Art.model("CakeDrips", "icing_drip", B.name)
	dm:SetAttribute("LF_AllowFloat", true)
	dm:SetAttribute("LF_AllowOverlap", true)
	local n = 0 -- drips placed so far: every wideEvery-th is wide and ends in a tip
	local DI, DL = B.drips.icing, B.drips.layer
	local accents = 0 -- icing-band drips hung so far: every DI.accentEvery-th is in its place's accent colour
	-- `perSide` drips on side `side`, `depth` deep, from band `from` down into `room` studs of free wall, in `color`, or (when
	-- `accent` is given) every DI.accentEvery-th one hung in `accent`
	local function hang(side: number, from: number, room: number, perSide: number, depth: number, lengths: { number }, color: Color3, accent: Color3?)
		local sideAngle = Kit.sideAngle(cfg, side)
		for k = 1, perSide do
			local wide = (n + 1) % D.wideEvery == 0
			local w = if wide then D.wide else D.width
			local limit = math.floor(half - w / 2)
			local along = math.clamp(math.round((k - (perSide + 1) / 2) * half * 2 / perSide) + rng:NextInteger(-D.jitter, D.jitter), -limit, limit)
			if clear((sideAngle + math.deg(math.atan2(along, ring))) % 360) then
				n += 1
				local tip = if wide then D.tip else 0
				local length = math.min(lengths[(n + side) % #lengths + 1], room - D.gap - tip)
				if length >= D.shortest then
					local look = { color = color }
					if accent then
						accents += 1
						if accents % DI.accentEvery == 0 then
							look = { color = accent }
						end
					end
					-- on the wafer's face, flush with the facing it hangs from
					local function at(y: number): CFrame
						return Kit.frame(cfg, sideAngle, ring - depth / 2, L.bottom + y, along)
					end
					Kit.box(dm, "Drip", Vector3.new(w, length, depth), at(from - length / 2), look)
					if wide then
						Kit.box(dm, "DripTip", Vector3.new(D.tip, D.tip, depth), at(from - length - D.tip / 2), look)
					end
				end
			end
		end
	end
	for side = 0, cfg.PIT_SIDES - 1 do
		local place = sectors[side]
		local layers = place.layers
		local top = layers[#layers] -- the place's top layer: the icing band's drips end over its lip
		hang(side, I.bottom, I.bottom - (top[1] + top[2]), DI.perSide, DI.depth, DI.lengths, C[I.color], colour(place.accent, `the {place.name} place's accent`))
		for k, l in layers do
			if (side + k) % DL.every == 0 then -- staggered: neighbouring layers drip on alternate sides
				local below: number = if k > 1 then layers[k - 1][1] + layers[k - 1][2] else B.terraces[1].floor
				hang(side, l[1], l[1] - below, DL.perSide, DL.depth, DL.lengths, C[l[3]])
			end
		end
	end
	Art.pivotBottom(dm, Kit.frame(cfg, 0, ring, L.terraces[1].floor))
	dm.Parent = parent
end

-- Biscuit doors at the cake wall's foot and alcoves on the layers: Biome.alcove (recess, ledge, arch and the ledge's animal
-- spot), then two biscuit jambs and a knob (doors) or a dark inner panel (alcoves). Each one sits on its side's flat face
-- (critique M1), its ledge on its layer (or the terrace), its arch under the layer above (or the icing band).
local function wallDetail(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance, sectors: { [number]: any })
	local C, L, A = ctx.colors, ctx.L, B.alcove
	local ring = L.terraces[2].inner -- the wafer's face (96)
	local half = Kit.halfSide(cfg, ring)
	for n, a in B.alcoves do
		local angle: number, on: number = a[1], a[2]
		local side, along = sideOf(cfg, angle, ring)
		assert(math.abs(along) + A.arch.X / 2 <= half, `biome {B.name}: alcove {n} at {angle} degrees runs past its side's corner`)
		local layers = sectors[side].layers
		local y: number -- the ledge's top, above the band's bottom
		if on == 0 then
			y = B.terraces[1].floor + A.doorLift
		else
			local l = layers[on]
			assert(l, `biome {B.name}: alcove {n} sits on layer {on}, but its place has {#layers}`)
			y = l[1] + l[2] + A.ledge.Y
		end
		local above: number = if layers[on + 1] then layers[on + 1][1] else B.wall.icing.bottom
		assert(y + A.recess.Y + A.arch.Y <= above, `biome {B.name}: alcove {n}'s arch runs into the layer above it`)
		local face = Biome.onWall(cfg, angle, ring, 0, L.bottom + y)
		local m = Biome.alcove(B, ctx, parent, markers, n, face)
		for _, sx in { -1, 1 } do
			Kit.box(m, "Jamb", A.jamb, face * CFrame.new(sx * (A.recess.X + A.jamb.X) / 2, A.jamb.Y / 2, A.jamb.Z / 2), { color = C[A.archColor] })
		end
		if on == 0 then
			Kit.box(m, "Knob", A.knob, face * CFrame.new(A.knobAt.X, A.knobAt.Y, A.recess.Z + A.knob.Z / 2), { color = C[A.archColor] })
		else
			Kit.box(m, "Panel", A.panel, face * CFrame.new(0, A.recess.Y / 2, A.recess.Z + A.panel.Z / 2), { color = C.choc })
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------- flow

-- A sheet of chocolate down the cake wall at `along` on the side through `angle`: `w` wide, from band y0 up to y1, its
-- pit-side face on ring `front`; one milk-chocolate streak down a narrow sheet, two down a wide one (B03-06).
local function sheet(cfg: any, B: any, ctx: any, m: Instance, angle: number, front: number, along: number, w: number, y0: number, y1: number)
	local F, C, L = B.fall, ctx.colors, ctx.L
	local h, mid = y1 - y0, L.bottom + (y0 + y1) / 2
	Kit.box(m, "Sheet", Vector3.new(w, h, F.sheet), Biome.onWall(cfg, angle, front + F.sheet / 2, 0, mid, along), { color = C.choc }):SetAttribute("Element", "flow")
	local streaks = if w >= F.twoStreaks then { -w / 4, w / 4 } else { 0 }
	for _, x in streaks do
		Kit.box(m, "Streak", Vector3.new(F.streak.X, h, F.streak.Y), Biome.onWall(cfg, angle, front - F.streak.Y / 2, 0, mid, along + x), { color = C.milkChoc })
	end
end

-- A basin at a fall's foot on the lower terrace, `size` = width x depth from the wafer: a cream rim (F.rimColor) on three
-- sides (the wafer is its back) and inside it a pool of chocolate `rim - pool` studs under the rim's top, a warm
-- SurfaceLight on the pool (B03-05, B03-06: the basins read as flat slabs).
local function basin(cfg: any, B: any, ctx: any, m: Instance, angle: number, size: Vector2)
	local F, C, L = B.fall, ctx.colors, ctx.L
	local wall, low = L.terraces[2].inner, L.terraces[1].floor
	local width, depth, t = size.X, size.Y, F.rimWall
	local front = wall - depth -- the rim's pit side
	local inner = (front + t + wall) / 2 -- the middle of the pool and the side rims, in depth
	local function at(r: number, h: number, along: number): CFrame
		return Biome.onWall(cfg, angle, r, 0, low + h / 2, along)
	end
	assert(C[F.rimColor], `biome {B.name}: no colour '{tostring(F.rimColor)}' for the basins' rims (fall.rimColor)`)
	local rim = { color = C[F.rimColor] }
	Kit.box(m, "BasinRim", Vector3.new(width, F.rim, t), at(front + t / 2, F.rim, 0), rim)
	for _, sx in { -1, 1 } do
		Kit.box(m, "BasinRim", Vector3.new(t, F.rim, depth - t), at(inner, F.rim, sx * (width - t) / 2), rim)
	end
	local pool = Kit.box(m, "Pool", Vector3.new(width - t * 2, F.pool, depth - t), at(inner, F.pool, 0), { color = C.choc })
	pool:SetAttribute("Element", "flow")
	local Lt = F.light
	local light = Instance.new("SurfaceLight")
	light.Face = Enum.NormalId.Top
	light.Range = Lt.range
	light.Brightness = Lt.brightness
	light.Angle = Lt.angle
	light.Color = Lt.color
	light.Shadows = false
	light.Parent = pool
end

-- The splash at a sheet's foot in its pool: a milk-chocolate slab across the sheet, `crown.over` wider each side, a spike at
-- each of its ends and one bulging out of the sheet's foot (B03-06). Returns the slab (the splash emitter's host).
local function crown(cfg: any, B: any, ctx: any, m: Instance, angle: number, front: number, along: number, w: number): Part
	local F, C, L = B.fall, ctx.colors, ctx.L
	local S = F.crown
	local y = L.terraces[1].floor + F.pool -- the pool's top
	local middle = front + F.sheet / 2 -- the slab's middle in depth: the sheet's
	local foam = { color = C.milkChoc }
	local slab = Kit.box(m, "Splash", Vector3.new(w + S.over * 2, S.height, S.depth), Biome.onWall(cfg, angle, middle, 0, y + S.height / 2, along), foam)
	local up = y + S.height + S.spike / 2
	for _, sx in { -1, 1 } do
		Kit.box(m, "SplashSpike", cube(S.spike), Biome.onWall(cfg, angle, middle, 0, up, along + sx * (w / 2 + S.over - S.spike / 2)), foam)
	end
	Kit.box(m, "SplashSpike", cube(S.spike), Biome.onWall(cfg, angle, middle - S.depth / 2 + S.spike / 2, 0, up, along), foam)
	return slab
end

-- Drops down a sheet from an unseen plate at `cf` (in front of the sheet's head): a drop lives as long as it takes to fall
-- `h` studs.
local function drops(B: any, ctx: any, m: Instance, cf: CFrame, w: number, h: number)
	local F, C = B.fall, ctx.colors
	local plate = Kit.box(m, "DropSource", Vector3.new(w - F.dropInset, F.dropPlate, F.sheet), cf, { color = C.milkChoc, transparency = 1 })
	local spec = table.clone(F.drops)
	local mean = (spec.speed[1] + spec.speed[2]) / 2
	spec.lifetime = { h / mean, h / mean }
	Biome.emitter(plate, B.texture.square, spec, "Bottom", C.choc, C.milkChoc, "Drops")
end

-- Falls 2 and 3 (B.falls; B03-02, B03-06): chocolate from a puddle on the plateau runs over the lip in a milk-chocolate
-- tongue per stream, through the icing band's notch, down the cake wall in front of the layers' lips (each stream in two
-- pieces, the lower one wider), into a rimmed basin with a splash at every stream's foot. A twin fall has two streams, a
-- curtain one wide one.
local function falls(cfg: any, B: any, ctx: any, parent: Instance)
	local F, C, L = B.fall, ctx.colors, ctx.L
	local plateau, low = B.terraces[2].floor, B.terraces[1].floor -- band heights
	for _, f in B.falls do
		local m = Art.model(f.name, "chocolate_fall", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		m:SetAttribute("LF_AllowBury", true) -- it stands on two terraces: the audit measures from the upper one
		m:SetAttribute("Flow", "chocolate_fall")
		m:SetAttribute("Form", f.form)
		-- chocolate lying on the plateau from ring r0 back to ring r1
		local function lying(name: string, w: number, r0: number, r1: number, along: number, color: Color3)
			Kit.box(m, name, Vector3.new(w, F.tongue, r1 - r0), Biome.onWall(cfg, f.angle, (r0 + r1) / 2, 0, L.bottom + plateau + F.tongue / 2, along), { color = color })
		end
		lying("Puddle", f.puddle.X, F.back, F.back + f.puddle.Y, 0, C.choc)
		basin(cfg, B, ctx, m, f.angle, f.basin)
		local splash: Part? = nil
		for _, x in f.streams do
			lying("Tongue", f.widths[1], F.lip, F.back, x, C.milkChoc)
			sheet(cfg, B, ctx, m, f.angle, F.front, x, f.widths[1], f.split, plateau)
			sheet(cfg, B, ctx, m, f.angle, F.front, x, f.widths[2], low + F.pool, f.split)
			local slab = crown(cfg, B, ctx, m, f.angle, F.front, x, f.widths[2])
			splash = splash or slab
			drops(B, ctx, m, Biome.onWall(cfg, f.angle, F.front - F.sheet / 2, 0, L.bottom + plateau - F.dropPlate / 2, x), f.widths[1], plateau - low - F.pool)
		end
		Biome.emitter(splash :: Part, B.texture.square, F.splash, "Top", C.choc, C.milkChoc, "Splash")
		Art.pivotBottom(m, Kit.frame(cfg, f.angle, L.terraces[2].inner - f.basin.Y / 2, L.terraces[1].floor))
		m.Parent = parent
	end
end

-- Fall 1, the stepped cascade (B.cascade; B03-02), into the fountain's model: a milk-chocolate tongue from the bowl's spout
-- (ring `spout`) over the plateau's lip, then a sheet down to each of three chocolate steps that stand in for the place's
-- layers here, each further out than the one above (a milk-chocolate top), every sheet wider than the one above it, the
-- last into a rimmed basin with a splash.
local function cascade(cfg: any, B: any, ctx: any, m: Instance, sectors: { [number]: any }, spout: number)
	local K, F, C, L = B.cascade, B.fall, ctx.colors, ctx.L
	local angle = B.fountain.angle
	local wall = L.terraces[2].inner
	local plateau, low = B.terraces[2].floor, B.terraces[1].floor -- band heights
	local layers = sectors[(sideOf(cfg, angle, wall))].layers
	local function at(r: number, y: number): CFrame
		return Biome.onWall(cfg, angle, r, 0, L.bottom + y)
	end
	Kit.box(m, "Tongue", Vector3.new(K.widths[1], F.tongue, spout - F.lip), at((F.lip + spout) / 2, plateau + F.tongue / 2), { color = C.milkChoc })
	local front = F.front -- the first sheet's face, as falls 2 and 3
	local top = plateau -- the band the next sheet pours from
	for k, s in K.steps do
		local l = layers[#layers - k + 1]
		local bottom: number, height: number = l[1], l[2]
		local face = wall - s.proud
		sheet(cfg, B, ctx, m, angle, front, 0, K.widths[k], bottom + height, top)
		Kit.box(m, "Step", Vector3.new(s.width, height - B.wall.lip, s.proud), at(face + s.proud / 2, bottom + (height - B.wall.lip) / 2), { color = C.choc }):SetAttribute("Element", "flow")
		Kit.box(m, "StepTop", Vector3.new(s.width, B.wall.lip, s.proud), at(face + s.proud / 2, bottom + height - B.wall.lip / 2), { color = C.milkChoc })
		front = face - F.sheet
		top = bottom + height
	end
	local last: number = K.widths[#K.widths]
	sheet(cfg, B, ctx, m, angle, front, 0, last, low + F.pool, top)
	basin(cfg, B, ctx, m, angle, K.basin)
	Biome.emitter(crown(cfg, B, ctx, m, angle, front, 0, last), B.texture.square, F.splash, "Top", C.choc, C.milkChoc, "Splash")
	drops(B, ctx, m, at(front - F.sheet / 2, top - F.dropPlate / 2), last, top - low - F.pool)
end

-- Four candy canes from the lower terrace to the ceiling (B.pillars): a chocolate cookie foot (footColor), a stem in 2-stud
-- sugar and red stripes (XB-02) up to band `top`, and a lopsided J hook (B03-03): a bar along the ring that touches the
-- ceiling and a short leg of two blocks, bent towards the nearest hero; its stripes go on from the stem's.
local function pillars(cfg: any, B: any, ctx: any, parent: Instance)
	local P, C, L = B.pillar, ctx.colors, ctx.L
	local floor = L.terraces[1].floor
	local stripes = { C[P.stripes[1]], C[P.stripes[2]] }
	for n, p in B.pillars do
		local m = Art.model(`CandyCane{n}`, "candy_cane_pillar", B.name)
		m:SetAttribute("Flow", "pillar")
		local base = Kit.frame(cfg, p.angle, p.ring, floor)
		crossed(m, "Foot", P.foot.X, P.foot.Y, P.foot.Z, base * CFrame.new(0, P.foot.Y / 2, 0), { color = C[B.footColor] })
		local top = L.bottom + P.top - floor -- the stem's top in the cane's frame
		local y, k = P.foot.Y, 0
		while y < top - 0.01 do
			k += 1
			local h = math.min(P.stripe, top - y)
			Kit.box(m, "Stem", Vector3.new(P.stem, h, P.stem), base * CFrame.new(0, y + h / 2, 0), { color = stripes[(k - 1) % #stripes + 1] }):SetAttribute("Element", "pillar")
			y += h
		end
		for i, b in P.hook do
			local along: number, bottom: number, w: number, h: number = b[1] * p.curl, b[2], b[3], b[4]
			Kit.box(m, "Hook", Vector3.new(w, h, P.stem), base * CFrame.new(along, L.bottom + bottom - floor + h / 2, 0), { color = stripes[(k + i - 1) % #stripes + 1] }):SetAttribute("Element", "pillar")
		end
		Art.pivotBottom(m, base)
		m.Parent = parent
	end
end

-- ---------------------------------------------------------------------------------------------------------- heroes

-- The Layer Cake Tower: a chocolate board and five iced tiers in front of the cake wall, white and candy blue in turn,
-- oblong along the ring and all backed at the same ring; drips under every icing, dots on the white tiers; three tall
-- striped candles on the top tier, each with a Neon flame, a paler Neon core rising out of it and a warm light (all the top
-- floor sees of it). A slab is given by its rings (front nearer the pit); in the lead's frame z = T.ring - ring.
local function lead(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.lead, ctx.colors, ctx.L
	local m = Art.model("LayerCakeTower", "lead_layer_cake_tower", B.name)
	m:SetAttribute("Landmark", "lead")
	local base = Kit.frame(cfg, T.angle, T.ring, L.terraces[T.terrace].floor)
	local function slab(name: string, width: number, front: number, back: number, y: number, h: number, color: Color3): Part
		local p = Kit.box(m, name, Vector3.new(width, h, back - front), base * CFrame.new(0, y + h / 2, T.ring - (front + back) / 2), { color = color })
		p:SetAttribute("Element", "lead")
		return p
	end
	local over, dripWidth = T.icingOver, T.dripWidth
	slab("Board", T.board.width, T.board.front, T.board.back, 0, T.board.height, C.choc)
	local y = T.board.height
	local topIcing: Part? = nil
	for k, t in T.tiers do
		local w: number, front: number, back: number, h: number, body: string, icing: string = t[1], t[2], t[3], t[4], t[5], t[6]
		slab("Tier" .. k, w, front, back, y, h, C[body])
		topIcing = slab("Icing" .. k, w + over * 2, front - over, back - T.icingShort, y + h, T.icing, C[icing])
		local dotted = body == "icing" -- the white tiers carry candy-blue dots near their foot
		local cut = if dotted then T.dripCutDotted else T.dripCut -- so every drip ends above the dots
		local face = T.ring - front -- the body's front face
		-- drips under the icing's overhang, as deep as it: down the front ...
		for i, x in row(w, T.dripEvery) do
			local len = math.min(T.drips[(i + k) % #T.drips + 1], h - cut)
			Kit.box(m, "Drip", Vector3.new(dripWidth, len, over), base * CFrame.new(x, y + h - len / 2, face + over / 2), { color = C[icing] })
		end
		-- ... and down both sides
		for _, sx in { -1, 1 } do
			for j = 1, T.sideDrips do
				local len = math.min(T.drips[(j + k + T.sideDripPhase) % #T.drips + 1], h - cut)
				local z = T.ring - (front + (back - front) * j / (T.sideDrips + 1))
				Kit.box(m, "Drip", Vector3.new(over, len, dripWidth), base * CFrame.new(sx * (w / 2 + over / 2), y + h - len / 2, z), { color = C[icing] })
			end
		end
		if dotted then
			for _, x in row(w, T.dotEvery) do
				Kit.box(m, "Dot", T.dot, base * CFrame.new(x, y + T.dotAt + T.dot.Y / 2, face + T.dot.Z / 2), { color = C.pop })
			end
		end
		y += h + T.icing
	end
	-- the candles: 2-stud bands from the bottom, white and blue in turn, a Neon flame on each with a paler Neon core rising
	-- out of it (B03-03, B03-05: squat tea lights with flat flames)
	local zc = T.ring - T.candleRing
	local flames: { Part } = {}
	for _, c in T.candles do
		local x: number, h: number = c[1], c[2]
		for b = 0, h // T.candleBand - 1 do
			Kit.box(m, "Candle", Vector3.new(T.candle, T.candleBand, T.candle), base * CFrame.new(x, y + (b + 0.5) * T.candleBand, zc), { color = if b % 2 == 0 then C.icing else C.pop }):SetAttribute("Element", "leadTop")
		end
		local f = Kit.box(m, "Flame", T.flame, base * CFrame.new(x, y + h + T.flame.Y / 2, zc), { color = C.flameNeon, material = NEON })
		f:SetAttribute("Element", "leadTop")
		Kit.box(m, "FlameCore", T.core, base * CFrame.new(x, y + h + T.coreAt + T.core.Y / 2, zc), { color = C.flameCore, material = NEON }):SetAttribute("Element", "leadTop")
		table.insert(flames, f)
	end
	-- sugar sparkle on the top icing
	Biome.emitter(topIcing :: Part, B.texture.sparkle, T.sparkle, "Top", C.icing, C.popLight, "Sparkle")
	Art.pivotBottom(m, base)
	m.Parent = parent
	for n, f in flames do -- a warm light in every flame; the bulb hides in it
		Biome.light(ctx.lights, f.CFrame, T.light, T.light.color, C.flameNeon).Name = `LeadLight{n}`
	end
end

-- The Sweet Dispenser on the plateau's lip (B.dispenser; B03-01, XB-02): a candy-red gumball machine on a chocolate plinth,
-- a vanilla panel with a lit candy window on its face, a crank with a glowing knob, a chocolate chute; on a sugar neck an
-- open cage of four posts and a red frame, piled with gumballs (some Neon); a stepped red lid and a Neon knob; two tall jars
-- of glowing sweets at the ends of the plinth, so the machine reads as one piece from across the pit.
local function dispenser(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.dispenser, ctx.colors, ctx.L
	local m = Art.model("SweetDispenser", "hero_sweet_dispenser", B.name)
	m:SetAttribute("Landmark", "hero")
	local base = Kit.frame(cfg, T.angle, T.ring, L.terraces[2].floor)
	-- a block standing at (x, y, z) in the dispenser's frame (+Z towards the pit)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		local p = Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
		p:SetAttribute("Element", "hero")
		return p
	end
	local red, sugar, choc = { color = C.candyRed }, { color = C.sugar }, { color = C.choc }
	box("Plinth", T.plinth, 0, 0, 0, choc)
	local y = T.plinth.Y
	box("Cabinet", T.cabinet, 0, y, 0, red)
	local face = T.cabinet.Z / 2 -- the cabinet's face towards the pit
	box("Panel", T.panel, T.panelAt.X, y + T.panelAt.Y, face + T.panel.Z / 2, { color = C.vanilla })
	box("Window", T.window, T.panelAt.X, y + T.panelAt.Y + T.windowAt, face + T.panel.Z + T.window.Z / 2, { color = C.oreNeon, material = NEON })
	local chute = box("Chute", T.chute, 0, y, face + T.chute.Z / 2, choc)
	box("Crank", T.crank, T.crankAt.X, y + T.crankAt.Y, face + T.crank.Z / 2, choc)
	box("CrankKnob", T.knob, T.crankAt.X, y + T.crankAt.Y + (T.crank.Y - T.knob.Y) / 2, face + T.crank.Z + T.knob.Z / 2, { color = C.mintNeon, material = NEON })
	y += T.cabinet.Y
	box("Neck", T.neck, 0, y, 0, sugar)
	y += T.neck.Y
	-- the open cage: four corner posts and a frame on them, the gumballs piled on its floor
	local floor = y
	local px, pz = (T.cage.X - T.post) / 2, (T.cage.Y - T.post) / 2
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			box("Post", Vector3.new(T.post, T.cageHeight, T.post), sx * px, floor, sz * pz, sugar)
		end
	end
	for _, g in T.gumballs do
		box("Gumball", cube(T.gumball), g[1], floor + g[2], g[3], candyLook(B, C, g[4], g[5]))
	end
	y = floor + T.cageHeight
	box("CageTop", Vector3.new(T.cage.X, T.cageTop, T.cage.Y), 0, y, 0, red)
	y += T.cageTop
	-- the stepped lid and the glowing knob (band 118: the top floor's first sight)
	for _, s in T.lid do
		box("Lid", s, 0, y, 0, red)
		y += s.Y
	end
	box("Knob", T.top, 0, y, 0, { color = C.oreNeon, material = NEON })
	-- the two jars on the plinth's ends, clear of the cabinet
	local J = T.jars
	assert(J.along - J.base.X / 2 > T.cabinet.X / 2 and J.along + J.base.X / 2 <= T.plinth.X / 2 and J.base.Z <= T.plinth.Z, `biome {B.name}: the dispenser's jars must stand on its plinth, clear of its cabinet`)
	for _, sx in { -1, 1 } do
		local x = sx * J.along
		box("JarBase", J.base, x, T.plinth.Y, 0, { color = C[B.footColor] })
		box("Jar", J.body, x, T.plinth.Y + J.base.Y, 0, { color = C.skyLight })
		box("JarLabel", J.label, x, T.plinth.Y + J.base.Y + J.labelAt, 0, red)
		local rim = T.plinth.Y + J.base.Y + J.body.Y
		box("JarRim", J.rim, x, rim, 0, red)
		for _, s in J.sweets do
			box("JarSweet", cube(J.sweet), x + s[1], rim + J.rim.Y + s[2], s[3], candyLook(B, C, s[4], true))
		end
	end
	Biome.emitter(chute, B.texture.square, T.sweets, "Back", C.candyRed, C.mint, "Sweets") -- sweets pop out towards the pit
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, T.light.out), T.light, T.light.color, C.oreNeon).Name = "DispenserLight" -- inside the pile
end

-- The Checker Lollies on the plateau's lip (B.lollies; B03-01): four giant lollipops of four sizes, each a chocolate base
-- (footColor), a striped stick and a head of cubes in a candy checker with its corners left out (a stepped disc facing the
-- pit); the coloured cells round the head's middle are Neon (B03-05). The light sits in the tallest head, its bulb in that
-- head's first checker colour as Neon.
local function lollies(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.lollies, ctx.colors, ctx.L
	local plateau = L.terraces[2].floor
	local m = Art.model("CheckerLollies", "hero_checker_lollies", B.name)
	m:SetAttribute("Landmark", "hero")
	local lampAt, tallest, lampKey = CFrame.identity, -math.huge, ""
	for _, pop in T.pops do
		local along: number, ring: number, top: number, cells: number, checker: { string } = pop[1], pop[2], pop[3], pop[4], pop[5]
		local base = Kit.frame(cfg, T.angle, ring, plateau, along)
		local function box(name: string, size: Vector3, x: number, y: number, look: any)
			Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, 0), look):SetAttribute("Element", "hero")
		end
		box("Base", T.base, 0, 0, { color = C[B.footColor] })
		-- the stick's stripes up to the head: it stops under the head, as its faces would lie on the cells' faces and flicker
		local head = top - cells * T.cell
		local y, k = T.base.Y, 0
		while y < head - 0.01 do
			k += 1
			local h = math.min(T.stripe, head - y)
			box("Stick", Vector3.new(T.stick, h, T.stick), 0, y, { color = C[T.stickColors[(k - 1) % #T.stickColors + 1]] })
			y += h
		end
		local cut = if cells >= T.round then T.cornerCut.large else T.cornerCut.small -- a cell is left out when it lies this close to a corner (in cells)
		local mid = (cells - 1) / 2
		for i = 0, cells - 1 do
			for j = 0, cells - 1 do
				if math.min(i, cells - 1 - i) + math.min(j, cells - 1 - j) > cut then
					local key = checker[(i + j) % #checker + 1]
					local lit = B.neon[key] ~= nil and math.max(math.abs(i - mid), math.abs(j - mid)) <= T.glow
					box("Head", cube(T.cell), (i - mid) * T.cell, head + j * T.cell, candyLook(B, C, key, lit))
				end
			end
		end
		if top > tallest then
			tallest, lampAt, lampKey = top, base * CFrame.new(0, head + cells * T.cell / 2, 0), checker[1] -- the middle of the tallest head
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, T.angle, T.pops[1][2], plateau))
	m.Parent = parent
	Biome.light(ctx.lights, lampAt, T.light, T.light.color, candyLook(B, C, lampKey, true).color).Name = "LolliesLight"
end

-- The Chocolate Fountain on the plateau's lip (B.fountain; B03-01: no fountain could be found): four bowls stacked on
-- chocolate columns, each smaller and higher, in their own colours (the bottom one milk chocolate, so it stands off the
-- backdrop behind it; the upper ones cream), gold Neon rims on their top edges (XB-02); the bottom bowl hollow with a
-- spout in its front wall, chocolate tops set into the solid bowls; chocolate curtains down every solid bowl's front and
-- sides into the bowl below; a cherry on top. Then the cascade (fall 1) from the spout down the cake wall.
local function fountain(cfg: any, B: any, ctx: any, parent: Instance, sectors: { [number]: any })
	local T, C, L = B.fountain, ctx.colors, ctx.L
	local m = Art.model("ChocolateFountain", "hero_chocolate_fountain", B.name)
	m:SetAttribute("Landmark", "hero")
	m:SetAttribute("LF_AllowFloat", true)
	m:SetAttribute("LF_AllowBury", true) -- it stands on the plateau and its cascade ends on the lower terrace: the audit measures from the plateau
	local base = Kit.frame(cfg, T.angle, T.ring, L.terraces[2].floor)
	-- a block standing at (x, y, z) in the fountain's frame (+Z towards the pit)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any, element: string?): Part
		local p = Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
		if element then
			p:SetAttribute("Element", element)
		end
		return p
	end
	local choc, gold = { color = C.choc }, { color = C.goldNeon, material = NEON }
	local function bowlLook(k: number): any -- bowl k's own colour (the bowls' fifth field)
		local key = T.bowls[k][5]
		assert(C[key], `biome {B.name}: no colour '{tostring(key)}' for the fountain's bowl {k}`)
		return { color = C[key] }
	end
	-- the bottom bowl: a back wall, two side walls, the front wall in two pieces either side of the spout, a rim on each
	local b1 = T.bowls[1]
	local W1: number, D1: number, y1: number, H1: number, wall: number = b1[1], b1[2], b1[3], b1[4], T.wall
	local bottomLook = bowlLook(1)
	local function walled(size: Vector3, x: number, z: number)
		box("Bowl", size, x, y1, z, bottomLook, "hero")
		box("Rim", Vector3.new(size.X, T.rim, size.Z), x, y1 + H1, z, gold, "hero")
	end
	walled(Vector3.new(W1, H1, wall), 0, -(D1 - wall) / 2)
	local piece = (W1 - T.spout) / 2
	for _, sx in { -1, 1 } do
		walled(Vector3.new(wall, H1, D1 - wall * 2), sx * (W1 - wall) / 2, 0)
		walled(Vector3.new(piece, H1, wall), sx * (T.spout + piece) / 2, (D1 - wall) / 2)
	end
	local pool = H1 - T.surface -- the bottom bowl's chocolate, under its walls' tops
	box("BowlChocolate", Vector3.new(W1 - wall * 2, pool, D1 - wall * 2), 0, y1, 0, choc, "hero")
	box("Spout", Vector3.new(T.spout, T.spoutFill, wall), 0, y1, (D1 - wall) / 2, choc, "flow")
	-- the solid bowls, the columns under them and the curtains down them
	local below = y1 + pool -- what a column or curtain stands on: the bottom bowl's chocolate, then each bowl's top
	local within, rimmed = Vector2.new(W1 - wall * 2, D1 - wall * 2), 0 -- the area a curtain must land in, less a rim
	for k = 2, #T.bowls do
		local b = T.bowls[k]
		local w: number, d: number, y0: number, h: number = b[1], b[2], b[3], b[4]
		assert(w / 2 + T.curtain <= within.X / 2 - rimmed and d / 2 + T.curtain <= within.Y / 2 - rimmed, `biome {B.name}: the fountain's bowl {k} pours outside the bowl under it`)
		local col: number = T.columns[k - 1]
		box("Column", Vector3.new(col, y0 - below, col), 0, below, 0, { color = C.milkChoc }, "hero")
		box("Bowl", Vector3.new(w, h, d), 0, y0, 0, bowlLook(k), "hero")
		box("BowlChocolate", Vector3.new(w - T.inset * 2, T.surface, d - T.inset * 2), 0, y0 + h - T.surface + T.chocLift, 0, choc, "hero")
		-- the gold rim round the top edge: front and back, then the sides between them
		for _, sz in { -1, 1 } do
			box("Rim", Vector3.new(w, T.rim, T.rim), 0, y0 + h, sz * (d - T.rim) / 2, gold, "hero")
		end
		for _, sx in { -1, 1 } do
			box("Rim", Vector3.new(T.rim, T.rim, d - T.rim * 2), sx * (w - T.rim) / 2, y0 + h, 0, gold, "hero")
		end
		-- curtains from the top edge down the front and both sides to the chocolate below
		local drop = y0 + h - below
		box("Curtain", Vector3.new(w - T.curtainShort, drop, T.curtain), 0, below, (d + T.curtain) / 2, choc, "flow")
		for _, sx in { -1, 1 } do
			box("Curtain", Vector3.new(T.curtain, drop, d - T.curtainShort), sx * (w + T.curtain) / 2, below, 0, choc, "flow")
		end
		below = y0 + h
		within, rimmed = Vector2.new(w, d), T.rim
	end
	box("Cherry", T.cherry, 0, below, 0, { color = C.candyRed }, "hero")
	box("CherryStem", T.stem, 0, below + T.cherry.Y, 0, choc)
	-- drops down bowl dropsBowl's front curtain, from an unseen plate (a curtain thick) in front of the curtain's head
	assert(T.dropsBowl >= 2 and T.dropsBowl <= #T.bowls, `biome {B.name}: fountain.dropsBowl must be a bowl with a front curtain (2 to {#T.bowls})`)
	local F, bd = B.fall, T.bowls[T.dropsBowl]
	local curtainFace = bd[2] / 2 + T.curtain -- the front curtain's pit-side face
	local plate = Kit.box(m, "DropSource", Vector3.new(bd[1] - T.curtainShort - F.dropInset, F.dropPlate, T.curtain), base * CFrame.new(0, bd[3] + bd[4] - F.dropPlate / 2, curtainFace + T.curtain / 2), { color = C.milkChoc, transparency = 1 })
	Biome.emitter(plate, B.texture.square, T.drops, "Bottom", C.choc, C.milkChoc, "Drops")
	cascade(cfg, B, ctx, m, sectors, T.ring - D1 / 2) -- fall 1, from the spout's face over the lip
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, 0), T.light, T.light.color, C.goldNeon).Name = "FountainLight" -- inside the second column
end

-- The Sugar Gate on the plateau at north (B.gate; XB-11, B03-14): in the landing's sightline, two candy canes on chocolate
-- cookie feet (footColor), striped in 2-stud bands, whose J hooks turn towards each other over an icing lintel with
-- candy-blue and cream drips.
local function gate(cfg: any, B: any, ctx: any, parent: Instance)
	local G, C, L = B.gate, ctx.colors, ctx.L
	local m = Art.model("SugarGate", "arrival_sugar_gate", B.name)
	m:SetAttribute("Landmark", "arrival")
	local base = Kit.frame(cfg, G.angle, G.ring, L.terraces[2].floor)
	local stripes = { C[G.stripes[1]], C[G.stripes[2]] }
	local function box(name: string, size: Vector3, x: number, y: number, color: Color3)
		Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, 0), { color = color }):SetAttribute("Element", "hero")
	end
	for _, sx in { -1, 1 } do
		local x = sx * G.half
		crossed(m, "Foot", G.foot.X, G.foot.Y, G.foot.Z, base * CFrame.new(x, G.foot.Y / 2, 0), { color = C[B.footColor] })
		local k = 0
		for y = G.foot.Y, G.top - G.stripe, G.stripe do
			k += 1
			box("Stem", Vector3.new(G.stem, G.stripe, G.stem), x, y, stripes[(k - 1) % #stripes + 1])
		end
		for i, b in G.hook do -- inward: towards the gate's middle
			box("Hook", Vector3.new(b[3], b[4], G.stem), x - sx * b[1], b[2], stripes[(k + i - 1) % #stripes + 1])
		end
	end
	box("Lintel", G.lintel, 0, G.lintelAt, C.icingWarm)
	for _, d in G.drips do
		box("Drip", Vector3.new(G.drip, d[2], G.lintel.Z), d[1], G.lintelAt - d[2], C[d[3]])
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
end

-- ---------------------------------------------------------------------------------------------------------- ceiling, backdrop, spots

-- Wafer-cookie chandeliers (B.chandeliers; B03-03, B03-04), hanging into the top floor's first sight: a chocolate rosette
-- flush with the ceiling (where the rope joins it), a rope of chocolate and red licorice links, a red crown, a wafer tray
-- with our tile, a gumball on a short rope under each corner and a Neon gumball under the middle; sugar sprinkles fall from
-- an unseen plate under it. Everything hangs from its rope; nothing floats.
local function chandeliers(cfg: any, B: any, ctx: any, parent: Instance)
	local H, C, L = B.chandelier, ctx.colors, ctx.L
	for n, ch in B.chandeliers do
		local m = Art.model(`Chandelier{n}`, "wafer_chandelier", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local top = Kit.frame(cfg, ch.angle, ch.ring, L.ceiling)
		-- a block whose top is `down` studs under the ceiling
		local function hang(name: string, size: Vector3, x: number, down: number, z: number, look: any): Part
			local p = Kit.box(m, name, size, top * CFrame.new(x, -down - size.Y / 2, z), look)
			p:SetAttribute("Element", "hanging")
			return p
		end
		local down = 0
		hang("Rosette", H.rosette, 0, down, 0, { color = C.choc })
		down += H.rosette.Y
		for k = 1, H.links do
			hang("Rope", Vector3.new(H.rope, H.link, H.rope), 0, down, 0, { color = if k % 2 == 1 then C.choc else C.candyRed })
			down += H.link
		end
		hang("Crown", H.crown, 0, down, 0, { color = C.candyRed })
		down += H.crown.Y
		local tray = hang("Tray", H.tray, 0, down, 0, { color = C.cliff })
		Art.tile(cfg, tray, "Top", ctx.strong)
		Art.tile(cfg, tray, "Bottom", ctx.strong)
		down += H.tray.Y
		for i, s in { { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } } do
			local x, z = s[1] * H.corner, s[2] * H.corner
			hang("PendantRope", Vector3.new(H.pendantRope, H.pendantLength, H.pendantRope), x, down, z, { color = C.choc })
			hang("Gumball", cube(H.ball), x, down + H.pendantLength, z, candyLook(B, C, H.balls[(i - 1) % #H.balls + 1]))
		end
		hang("CentreRope", Vector3.new(H.centreRope, H.centreLength, H.centreRope), 0, down, 0, { color = C.choc })
		hang("GlowBall", cube(H.glowBall), 0, down + H.centreLength, 0, { color = C[ch.glow], material = NEON })
		local low = down + H.centreLength + H.glowBall
		local plate = Kit.box(m, "SprinkleSource", H.plate, top * CFrame.new(0, -low - H.below - H.plate.Y / 2, 0), { color = C.icingWarm, transparency = 1 })
		for _, pair in B.sprinkles.pairs do
			Biome.emitter(plate, B.texture.square, B.sprinkles, "Bottom", C[pair[1]], C[pair[2]], "Sprinkles")
		end
		Art.pivotBottom(m, top)
		m.Parent = parent
	end
end

-- The icing ledge under the ceiling all round the backdrop (B.icingLedge; B03-03: the top floor saw a plain caramel band
-- there): a cream ring of exact pieces (its underside is seen) and drips down the backdrop from it, candy blue and cream in
-- turn. A drip is left out when its own angle (at its middle) lies in one of the `clear` arcs, the backdrop behind the
-- lead's candles as the top floor sees them (a side's middle alone let a candy-blue drip stand beside the candles).
local function icingLedge(cfg: any, B: any, ctx: any, parent: Instance)
	local I, C, L = B.icingLedge, ctx.colors, ctx.L
	local D = I.drips
	local ring = B.backdrop.ring
	local m = Art.model("IcingLedge", "icing_ledge", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	m:SetAttribute("LF_AllowOverlap", true)
	Art.band(m, cfg, "Ledge", I.inner, ring, L.ceiling, I.height, { color = C[I.color] }, function(): any
		return "full"
	end)
	local half = Kit.halfSide(cfg, I.inner)
	local under = L.ceiling - I.height
	local mid = (I.inner + ring) / 2 -- the drips' middles, in depth
	local function clear(angle: number): boolean
		for _, arc in I.clear do
			if inArc(angle, arc) then
				return false
			end
		end
		return true
	end
	local n = 0 -- drips hung so far: the widths, lengths and colours run on in turn
	for side = 0, cfg.PIT_SIDES - 1 do
		local angle = Kit.sideAngle(cfg, side)
		for k = 1, D.perSide do
			local along = (k - (D.perSide + 1) / 2) * half * 2 / D.perSide
			if clear((angle + math.deg(math.atan2(along, mid))) % 360) then
				n += 1
				local w = if n % D.wideEvery == 0 then D.wide else D.width
				local len: number = D.lengths[(n - 1) % #D.lengths + 1]
				Kit.box(m, "Drip", Vector3.new(w, len, ring - I.inner), Kit.frame(cfg, angle, mid, under - len / 2, along), { color = C[D.colors[(n - 1) % #D.colors + 1]] }):SetAttribute("Element", "hanging")
			end
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, I.inner, under))
	m.Parent = parent
end

-- Wafer blocks on the plateau against the backdrop, in the gaps (B.far; B03-08: flat cut-outs read as cardboard): blocks
-- `depth` deep with our tile on their faces, a cream filling set in between them, an icing cap overhanging the front and
-- the sides with two drips under its front; each on its side's flat face.
local function far(cfg: any, B: any, ctx: any, parent: Instance)
	local R, C, L = B.far, ctx.colors, ctx.L
	local ring = B.backdrop.ring
	local half = Kit.halfSide(cfg, ring)
	local floor = L.terraces[#L.terraces].floor
	local m = Art.model("FarWafers", "far_wafer", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- one model all round the ring: its box's corners lie off the plateau
	for n, s in R.items do
		local angle: number, width: number, blocks: number = s[1], s[2], s[3]
		local _, along = sideOf(cfg, angle, ring)
		assert(math.abs(along) + width / 2 + R.capOver <= half, `biome {B.name}: far wafer {n} at {angle} degrees runs past its side's corner`)
		-- a box `depth` deep with its back on the backdrop, or (proud) its middle this far in front of the backdrop
		local function back(depth: number, y: number, x: number?): CFrame
			return Biome.onWall(cfg, angle, ring, depth / 2, y, x)
		end
		local y = floor
		for b = 1, blocks do
			local p = Kit.box(m, "Wafer", Vector3.new(width, R.block, R.depth), back(R.depth, y + R.block / 2), { color = C[R.color] })
			Art.tileWall(cfg, p, "Back", ctx.strong)
			y += R.block
			if b < blocks then
				Kit.box(m, "Filling", Vector3.new(width - R.fillingInset * 2, R.filling, R.depth - R.fillingInset), back(R.depth - R.fillingInset, y + R.filling / 2), { color = C.icingWarm })
				y += R.filling
			end
		end
		Kit.box(m, "Cap", Vector3.new(width + R.capOver * 2, R.cap, R.depth + R.capOver), back(R.depth + R.capOver, y + R.cap / 2), { color = C.icingWarm })
		for _, d in R.drips do
			Kit.box(m, "Drip", Vector3.new(R.drip, d[2], R.capOver), Biome.onWall(cfg, angle, ring, R.depth + R.capOver / 2, y - d[2] / 2, d[1]), { color = C.icingWarm })
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, ring, floor))
	m.Parent = parent
end

-- The four animal spots on the lower terrace: 2-stud candy-blue pads, blocks rather than bars (B03-10: the 0.3 and 1-stud
-- pads read as slivers at the lip).
local function spots(cfg: any, B: any, ctx: any, markers: Instance)
	local C, L = ctx.colors, ctx.L
	for n, angle in B.animalSpots do
		local spot = Kit.box(markers, `AnimalSpot_Terrace{n}`, B.terraceSpot, Kit.frame(cfg, angle, B.animalSpotOut, L.terraces[1].floor + B.terraceSpot.Y / 2), { color = C[B.alcove.spotColor] })
		spot:SetAttribute("Biome", B.index)
		spot:SetAttribute("Where", "lower terrace")
		spot:SetAttribute("LF_AllowOverlap", true)
		Art.tag(spot, "AnimalSpot")
	end
end

-- ---------------------------------------------------------------------------------------------------------- build

-- Returns the biome's folder and its marker folder (for World._Markers), not parented.
function B3.build(cfg: any): (Folder, Folder)
	local B = cfg.B03
	local rng = Random.new(B.seed)
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	assert(ctx.colors[B.footColor], `biome {B.name}: no colour '{tostring(B.footColor)}' for the feet and bases (footColor)`)
	Biome.landing(cfg, B, root, ctx)
	local kit = Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	local sectors = wallSectors(cfg, B)
	lead(cfg, B, ctx, heroes)
	dispenser(cfg, B, ctx, heroes)
	lollies(cfg, B, ctx, heroes)
	fountain(cfg, B, ctx, heroes, sectors)
	gate(cfg, B, ctx, heroes)
	pillars(cfg, B, ctx, flow)
	falls(cfg, B, ctx, flow)
	cakeWall(cfg, B, ctx, props, rng, sectors)
	wallDetail(cfg, B, ctx, props, markers, sectors)
	Biome.groups(cfg, B, ctx, kit, props)
	far(cfg, B, ctx, props)
	icingLedge(cfg, B, ctx, props)
	chandeliers(cfg, B, ctx, float)
	spots(cfg, B, ctx, markers)
	for _, bulb in ctx.lights:GetChildren() do
		bulb:SetAttribute("LF_AllowFloat", true)
		bulb:SetAttribute("LF_AllowOverlap", true)
	end
	return root, Biome.markers(cfg, B, ctx)
end

return B3
