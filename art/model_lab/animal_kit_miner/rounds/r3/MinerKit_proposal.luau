--[[
	MinerKit_proposal.luau
	REVIEWED, NOT RUN.

	A look proposal for the owner of art/animals_stud: a "Miner" outfit any stud animal can wear (a hard hat with a
	lamp, a neckerchief, a pack with a bedroll). It is the Luau twin of art/model_lab/animal_kit_miner/miner_kit.py,
	written the way roblox/StudAnimals describes kit pieces: look tables with a `kind` (VariantConfig) and one
	`kits.<kind>(ctx, look)` function each (Addons.luau). Nothing in art/animals_stud was changed; take it or leave it.

	What was checked, and how: only the Python twin. It was built in headless Blender through the pipeline's own
	studlib_dfa.py on the Fox, the Mole, the T-Rex and (held out, nothing tuned for it) the Bunny: sheets in
	out/sheet_<Name>.png, numbers in out/miner_kit_numbers.json and out/numbers_print.txt, counts in counts.txt. This
	file was read against Addons.luau, Variants.luau and VariantConfig.luau as they were on 2026-12-05 and was never
	loaded in Studio: expect typos.

	Boxes (Python, Normal tier): Fox 15 (hat 4: its dome is lowered for the ears, no ridge), T-Rex 16 (hat 5,
	neckerchief 3, pack 8), Mole 6 and Bunny 6 (compact: hat 5 and a collar band), against a budget of 24 boxes.

	ROUND 3 (fixes after a blind review; every rule reads the animal's boxes, keys, size and rarity, never its name):
	  F1  the dome never stands on a tall head feature (an ear, a horn): it fits between them, or in front of or behind
	      them; and every such feature's tip stays `show` studs above the hat's top (the dome is lowered, no ridge).
	  F2  an ORNAMENT (a glow part on the head, or a head-top part on the head's own bone in another colour family than
	      the head box: a gold crown, a jewel, a crest) is never covered: the dome, the brim and the lamp keep clear.
	  F3  a COMPACT animal (trunk top lower above the ground than the trunk is wide, or under 3.5 studs long at the
	      Normal tier) wears a smaller hat and only a slim collar band: no drape, no pack (Outfits.Miner.compact).
	  F4  the brim reaches over an eye only if every sight line from the eye to a camera up to 35 degrees above it passes
	      the brim's edge first; it is lifted above the eyes only where it reaches over one; when eyes look out of the
	      head's front face the lamp stays behind that face and the dome steps back.
	  F5  the lens is Neon only from Rare up (lens.neonFrom, read against ctx.rarity = data.Rarity); below Rare it is
	      the same colour, SmoothPlastic.

	WHERE EACH PART WOULD GO
	  1. OUTFITS (below)          -> VariantConfig.luau, a new table beside Mutations (it recolours nothing).
	  2. the helpers and kits.*   -> Addons.luau, below kits.eclipse. They use Addons' own locals: rgb, under, isLimb,
	                                 piece, kits, Addons.anchor. Positions are in the Root part's space, as there:
	                                 +Y up, the nose toward -Z, the tail toward +Z.
	  3. the notes at the end     -> what Variants.luau and Addons.measure would need. None of it is written.

	DIFFERENCES FROM THE PYTHON TWIN (so the two are not taken as proven equal)
	  * Luau measures the BUILT model, so the head scale, the true size and the size tier are already in the numbers.
	    Python works on the design size and converts. The shares are the same.
	  * The floors (MODELLING_GUIDE rule 19: 0.25 a shape, 0.4 a mark) and the 0.05 sink and clearances are design
	    studs. Here they are multiplied by ctx.scale, which Variants would have to set (design studs -> studs as built).
	    Without it they are taken as 1.
	  * hardhat.show and compact.small are studs at the Normal tier (as Python's game studs). Here they are multiplied
	    (show) or divided (small) by ctx.tierScale, the size tier's scale (Normal = 1), which Variants would set.
	  * Python sorts head pieces by how they were made (kit.limb, a spike) and reads each box's exact corners; here a
	    part's centre and half size (p.c, p.h) are taken as its box in the Root's space, as the rest of Addons does.
	  * A colour is picked against the host part's CURRENT colour, so a mutation's recolour is taken into account
	    (Python only knows the bare animal).
	  * A slanted neck is found by the part's CFrame; Python finds it by how the box was made (kit.limb).
]]

-- =====================================================================================================================
-- 1. VariantConfig.luau:  Outfits = { Miner = { addons = { ... } } }
--    W, D = width and depth of the anchor box; L = length of the back box; H = the pack's visible height.
--    colors = the first colour that differs from what it sits on by minChange or more, else the one that differs most
--    (as minChange + alts on a mutation). wholeBone = compare with every body colour that covers 2% or more of the
--    boxes on the anchor's bone, not only with the anchor box (a red cloth among the T-Rex's red back plates turns blue).
-- =====================================================================================================================
local CLOTH = { colors = { { 224, 57, 47 }, { 47, 127, 224 } }, minChange = 0.25, wholeBone = true, on = "back" }

local OUTFITS = {
	Miner = {
		addons = {
			{
				kind = "hardhat",
				color = { colors = { { 255, 204, 31 }, { 244, 241, 234 } }, minChange = 0.15, on = "head" },
				trim = 0.86, -- brim and ridge: the hat's colour, this much darker (smooth; the dome has studs)
				fit = 0.90, -- dome: x W and x D of the head box, when it is centred
				height = 0.22, -- dome: x W, above the brim; never taller than it is wide
				grow = 1.3, -- own head-top pieces rising up to grow x height are swallowed (a brow bump); taller ones (ears) pierce
				clear = 0.05, -- the dome keeps this far from a piercing feature, twice this from an ornament
				minDepth = 0.25, -- in front of / behind the features only if that leaves at least minDepth x D; else no hat
				show = 0.55, -- every piercing feature's tip stays this many studs (Normal tier) above the hat's top: 0.5 + 0.05
				brim = { side = 0.07, front = 0.12, back = 0.04, thickness = 0.08, eyeGap = 0.04, maxLift = 0.4 },
				ridge = { width = 0.20, widthDome = 0.40, height = 0.07, inset = 0.04 },
				-- lamp: width x W but at most widthDome x the dome's width; height x the dome's own height; with eyes on
				-- the head's front face the lamp and lens take at most `room` of the depth behind that face
				lamp = { width = 0.40, widthDome = 0.90, height = 0.95, depth = 0.16, room = 0.35, color = { 52, 58, 70 } },
				-- the lens: Neon from neonFrom up (GameConfig.RarityOrder), else SmoothPlastic in the same colour
				lens = { width = 0.80, height = 0.72, proud = 0.04, proudMin = 0.06, color = { 255, 242, 166 }, neonFrom = "Rare" },
			},
			{
				kind = "neckerchief",
				color = CLOTH,
				fold = 0.80, -- the triangle's point: the cloth's colour, this much darker
				length = 0.22, -- collar: the first length x L of the back box (no neck box)
				thickness = 0.06, -- x W, proud of the outermost box
				down = 0.70, -- how far down the flank the collar hangs
				neckFrom = 0.25, neckTo = 0.65, -- collar on a slanted neck box: this stretch of its length
				drape = { length = 0.16, width = 0.66 }, -- the triangle's wide step: behind the collar; down the throat on a neck
				tip = { length = 0.10, width = 0.34 },
			},
			{
				kind = "pack",
				color = { colors = { { 168, 115, 63 }, { 107, 68, 38 }, { 79, 106, 140 } }, minChange = 0.25, on = "back" },
				pocket = 0.78, -- pockets: the pack's colour, this much darker (smooth; the pack has studs)
				cloth = CLOTH, -- the bedroll takes the neckerchief's colour
				strap = { 58, 42, 32 },
				width = 0.72, length = 0.46, lengthMax = 1.10, height = 0.40, over = 0.6,
				start = 0.50, finish = 0.97, grow = 1.5, support = 0.5,
				side = { thickness = 0.11, length = 0.55, from = 0.10, to = 0.60 },
				rear = { thickness = 0.10, width = 0.60, from = 0.25, to = 0.75 },
				bedroll = { length = 1.30, thick = 0.24 },
				bands = { width = 0.12, at = 0.30, proud = 0.06 },
				girth = { width = 0.13, thickness = 0.03, down = 0.70 },
			},
		},
		-- F3: a COMPACT animal: the back anchor's top stands lower above the ground than low x its width, or its longest
		-- side is under `small` studs at the Normal tier. It skips the kinds in `skip` and takes `set`'s numbers.
		-- (On the Mole the hat alone took about 0.11 of the body colour's share in the hero view, even a small pack 0.06.)
		compact = {
			low = 1.0,
			small = 3.5,
			skip = { pack = true },
			set = {
				hardhat = { fit = 0.70, height = 0.16, brim = { side = 0.03, back = 0.03, thickness = 0.06 } },
				neckerchief = { length = 0.14, down = 0.35, drape = false },
			},
		},
		-- optional, off: a detail piece (the triangle's point, the pockets, the bedroll's bands) whose longest side would be
		-- under this many studs is left out. With 0.5 the Fox keeps 9 boxes, the T-Rex 16 (Python, Normal tier).
		minPiece = nil,
	},
}

-- =====================================================================================================================
-- 2. Addons.luau
-- =====================================================================================================================
local EYE_KEYS = { EY = true, IR = true, WH = true, SH = true, PU = true } -- as Variants.luau
local OUTFIT_OPTS = { shadow = true } -- every piece: piece() tags it "Addon", so Addons.measure and clearEyes already treat it right

local function differs(a: Color3, b: Color3): number
	return math.sqrt(((a.R - b.R) ^ 2 + (a.G - b.G) ^ 2 + (a.B - b.B) ^ 2) / 3)
end

local function darker(c: Color3, v: number): Color3
	local h, s, val = c:ToHSV()
	return Color3.fromHSV(h, math.min(1, s * 1.06), math.clamp(val * v, 0, 1))
end

-- the colour of one role on this animal; the same spec table always gives the same colour (neckerchief and bedroll)
local function roleColor(ctx, spec): Color3
	ctx.outfit = ctx.outfit or {}
	if ctx.outfit[spec] then
		return ctx.outfit[spec]
	end
	local e = Addons.anchor(ctx, spec.on)
	local hosts = {}
	if e then
		table.insert(hosts, e.part.Color)
		if spec.wholeBone then
			local area, total = {}, 0
			for _, p in ctx.parts do
				if p.role == "body" and p.bone == e.bone then
					local a = 8 * (p.h.X * p.h.Y + p.h.Y * p.h.Z + p.h.X * p.h.Z)
					local slot = area[p.part.Name] or { a = 0, color = p.part.Color }
					slot.a += a
					area[p.part.Name] = slot
					total += a
				end
			end
			for _, slot in area do
				if slot.a >= 0.02 * total then
					table.insert(hosts, slot.color)
				end
			end
		end
	end
	local best, bestD = nil, -1
	for _, c in spec.colors do
		local col, d = rgb(c), math.huge
		for _, h in hosts do
			d = math.min(d, differs(col, h))
		end
		if d >= spec.minChange then
			best = col
			break
		end
		if d > bestD then
			best, bestD = col, d
		end
	end
	ctx.outfit[spec] = best
	return best
end

-- an axis-aligned piece from two corners
local function block(ctx, host: BasePart, lo: Vector3, hi: Vector3, color: Color3, material: string?, studs: boolean, name: string)
	return piece(ctx, host, CFrame.new((lo + hi) / 2), hi - lo, color, material, { studs = studs, shadow = true, name = name })
end

local function overlap(a0: number, a1: number, b0: number, b1: number): number
	return math.min(a1, b1) - math.max(a0, b0)
end

-- The outermost half-width and the highest top of the trunk over a stretch z0..z1 of its length (outerTop and outerSide
-- over a range). A box counts if it covers `share` of the stretch. Far-out parts (wings) are not a side; a top must be
-- at least 0.3 of the back box wide and stand on what is below it (bottom up, so a loaf's second cap counts).
local function outerOver(ctx, e, z0: number, z1: number, share: number?)
	local list = table.clone(ctx.parts)
	table.sort(list, function(a, b)
		return a.c.Y - a.h.Y < b.c.Y - b.h.Y
	end)
	local side, top = e.h.X, e.c.Y + e.h.Y
	for _, p in list do
		if p.role == "body" and not under(ctx, p.bone, "head") and overlap(p.c.Z - p.h.Z, p.c.Z + p.h.Z, z0, z1) >= (share or 0.3) * (z1 - z0) then
			local reach = math.max(p.c.X + p.h.X - e.c.X, e.c.X - (p.c.X - p.h.X))
			if reach <= 1.35 * e.h.X and overlap(p.c.Y - p.h.Y, p.c.Y + p.h.Y, e.c.Y - e.h.Y, e.c.Y + e.h.Y) > 0.05 then
				side = math.max(side, reach)
			end
			if not isLimb(ctx, p.bone) and math.abs(p.c.X - e.c.X) < p.h.X and p.h.X >= 0.3 * e.h.X and p.c.Y + p.h.Y > top and p.c.Y - p.h.Y <= top + 0.05 then
				top = p.c.Y + p.h.Y
			end
		end
	end
	return side, top
end

-- a colour key's family: the key without its trailing digits (F1..F4 are one family, as tones('F', hex) makes them)
local function family(name: string): string
	return (string.gsub(name, "%d+$", ""))
end

-- F5: GameConfig.RarityOrder (mirrored here; Addons may require GameConfig instead). ctx.rarity = data.Rarity.
local RARITY_ORDER = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Divine", "Celestial" }
local function rarityRank(r: string?): number
	for i, v in RARITY_ORDER do
		if v == r then
			return i
		end
	end
	return 1 -- unknown or missing: taken as Common, so no Neon
end

-- F3: COMPACT, from the animal's own measurements (the bare parts in ctx.parts; Addon parts are not measured)
local function isCompact(ctx, rule): boolean
	local e = Addons.anchor(ctx, "back")
	if not e or not rule then
		return false
	end
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in ctx.parts do
		lo, hi = lo:Min(p.c - p.h), hi:Max(p.c + p.h)
	end
	local size = hi - lo
	local up = e.c.Y + e.h.Y - lo.Y
	local longest = math.max(size.X, size.Y, size.Z) / (ctx.tierScale or 1)
	return up < rule.low * e.h.X * 2 or longest < rule.small
end

local function merged(a, b)
	local out = table.clone(a)
	for k, v in b do
		if type(v) == "table" and type(out[k]) == "table" then
			out[k] = merged(out[k], v)
		else
			out[k] = v
		end
	end
	return out
end

-- the outfit's looks for this animal: a compact one skips compact.skip's kinds and takes compact.set's numbers;
-- every look gets the outfit's minPiece. Usage: Addons.kit(ctx, (Addons.outfitLooks(ctx, Config.Outfits.Miner)))
function Addons.outfitLooks(ctx, outfit)
	local compact = isCompact(ctx, outfit.compact)
	local looks = {}
	for _, look in outfit.addons do
		if compact and outfit.compact.skip[look.kind] then
			continue
		end
		local over = compact and outfit.compact.set[look.kind]
		local l = if over then merged(look, over) else table.clone(look)
		l.minPiece = outfit.minPiece
		table.insert(looks, l)
	end
	return looks, compact
end

-- The animal's own pieces on top of the head box (bottom in its upper half, top above its top, inside its footprint),
-- grouped: everything on one sub-bone of the head (an ear, a horn) is one feature, each piece on the head's own bone is
-- one. kind: "ornament" (a glow part, or a part on the head's own bone in another colour family than the head box),
-- "pierce" (rises more than grow x dh0 above base), "swallow" (the rest: a brow bump in the head's colour).
local function headFeatures(ctx, e, base: number, dh0: number, grow: number)
	local s = ctx.scale or 1
	local x0, x1, z0, z1 = e.c.X - e.h.X, e.c.X + e.h.X, e.c.Z - e.h.Z, e.c.Z + e.h.Z
	local bottom, top = e.c.Y - e.h.Y, e.c.Y + e.h.Y
	local own = family(e.part.Name)
	local groups, out = {}, {}
	for _, p in ctx.parts do
		if p ~= e and (p.role == "body" or p.role == "glow") and not EYE_KEYS[p.part.Name] and under(ctx, p.bone, "head") then
			local px0, px1, pz0, pz1 = p.c.X - p.h.X, p.c.X + p.h.X, p.c.Z - p.h.Z, p.c.Z + p.h.Z
			local pb, pt = p.c.Y - p.h.Y, p.c.Y + p.h.Y
			if pt > top + 0.02 * s and pb >= bottom + 0.5 * (top - bottom)
				and overlap(px0, px1, x0, x1) > 0.02 * s and overlap(pz0, pz1, z0, z1) > 0.02 * s then
				local key = if p.bone == e.bone then p.index else p.bone
				local g = groups[key]
				if not g then
					g = { bone = p.bone, x0 = math.huge, x1 = -math.huge, z0 = math.huge, z1 = -math.huge, top = -math.huge, bottom = math.huge, ornament = false }
					groups[key] = g
					table.insert(out, g)
				end
				g.x0, g.x1, g.z0, g.z1 = math.min(g.x0, px0), math.max(g.x1, px1), math.min(g.z0, pz0), math.max(g.z1, pz1)
				g.top, g.bottom = math.max(g.top, pt), math.min(g.bottom, pb)
				if p.role == "glow" or (p.bone == e.bone and family(p.part.Name) ~= own) then
					g.ornament = true
				end
			end
		end
	end
	for _, g in out do
		g.rise = g.top - base
		g.kind = if g.ornament then "ornament" elseif g.rise > grow * dh0 then "pierce" else "swallow"
	end
	return out
end

-- A hard hat on the head box: a dome with studs, a brim and a ridge a tone darker, a dark lamp on the front of the dome
-- and its lens. The dome keeps clear of ears, horns and ornaments (F1, F2); the brim and the lamp keep off the eyes'
-- sight lines (F4); the lens is Neon only from Rare up (F5).
function kits.hardhat(ctx, look)
	local e = Addons.anchor(ctx, "head")
	if not e then
		return
	end
	local s = ctx.scale or 1
	local sink, eps = 0.05 * s, 1e-6
	local W, D = e.h.X * 2, e.h.Z * 2
	local x0, x1 = e.c.X - e.h.X, e.c.X + e.h.X
	local front, back = e.c.Z - e.h.Z, e.c.Z + e.h.Z
	local cx, cz = e.c.X, e.c.Z
	local top = e.c.Y + e.h.Y
	local dh0, clear = look.height * W, look.clear * s
	local color = roleColor(ctx, look.color)
	local trim = darker(color, look.trim or 0.86)
	local tp = math.tan(math.rad(35)) -- the plot cameras' steepest pitch
	local b = look.brim

	local eyes = {}
	for _, p in ctx.parts do
		if EYE_KEYS[p.part.Name] and under(ctx, p.bone, "head") then
			table.insert(eyes, { x0 = p.c.X - p.h.X, x1 = p.c.X + p.h.X, z0 = p.c.Z - p.h.Z, z1 = p.c.Z + p.h.Z, top = p.c.Y + p.h.Y })
		end
	end
	-- F4: over an eye that pokes out of a face of the head box the brim overhangs that face only if every sight line from
	-- the eye to a camera up to 35 degrees above it passes the brim's edge first; else it stops 0.05 short of that face.
	-- r = { x0, x1, z0, z1 } of the brim.
	local function eyeCut(by: number, r)
		local bx0, bx1, bz0, bz1 = r[1], r[2], r[3], r[4]
		for _, a in eyes do
			local g = by - a.top
			if a.z0 < front + sink and overlap(a.x0, a.x1, bx0, bx1) > 0 and bz0 < front then -- pokes out of the front face
				local run = math.max(bx1 - a.x0, a.x1 - bx0)
				bz0 = math.max(bz0, front - (if g >= run * tp then (front - a.z0) + g / tp else -sink))
			end
			for _, sgn in { 1, -1 } do -- pokes out of a side face
				local outX = if sgn > 0 then a.x1 - x1 else x0 - a.x0
				local edge = if sgn > 0 then bx1 - x1 else x0 - bx0
				if outX > -sink and overlap(a.z0, a.z1, bz0, bz1) > 0 and edge > 0 then
					local run = math.max(bz1 - a.z0, a.z1 - bz0)
					local reach = if g >= run * tp then outX + g / tp else -sink
					if sgn > 0 then
						bx1 = math.min(bx1, x1 + reach)
					else
						bx0 = math.max(bx0, x0 - reach)
					end
				end
			end
		end
		return { bx0, bx1, bz0, bz1 }
	end
	local function overEye(r): boolean
		for _, a in eyes do
			if overlap(a.x0, a.x1, r[1], r[2]) > eps and overlap(a.z0, a.z1, r[3], r[4]) > eps then
				return true
			end
		end
		return false
	end

	-- 1. the brim's height: on the head box's top (sunk), lifted eyeGap x W above the eyes only where it reaches over one
	local rect0 = { x0 - b.side * W, x1 + b.side * W, front - b.front * W, back + b.back * W }
	local by, bt = top - sink, math.max(0.25 * s, b.thickness * W)
	if #eyes > 0 then
		local lifted = by
		for _, a in eyes do
			lifted = math.max(lifted, a.top + b.eyeGap * W)
		end
		if overEye(eyeCut(lifted, rect0)) then
			by = lifted
		end
	end
	local hasBrim = by <= top + b.maxLift * dh0 -- eyes on top of the head: no brim
	if not hasBrim then
		by, bt = top - sink, 0
	end
	local base = by + bt -- the dome's visible height is measured from here

	-- 2. where the dome may stand: clear of ornaments and of tall features (F1, F2)
	local feats = headFeatures(ctx, e, base, dh0, look.grow)
	local hx = look.fit * W / 2
	local fz0, fz1 = cz - look.fit * D / 2, cz + look.fit * D / 2
	local function gap(g): number -- an ornament also cuts the brim (clear from it), so the dome keeps a lip of clear more
		return if g.kind == "ornament" then 2 * clear else clear
	end
	local blocking = {}
	for _, g in feats do
		if g.kind ~= "swallow" and overlap(g.x0, g.x1, cx - hx, cx + hx) > -gap(g) and overlap(g.z0, g.z1, fz0, fz1) > -gap(g) then
			table.insert(blocking, g)
		end
	end
	local dx0, dx1, dz0, dz1 = cx - hx, cx + hx, fz0, fz1
	if #blocking > 0 then
		local hb, frontEnd, backStart = hx, math.huge, -math.huge
		for _, g in blocking do
			if g.x0 >= cx then
				hb = math.min(hb, g.x0 - gap(g) - cx)
			elseif g.x1 <= cx then
				hb = math.min(hb, cx - g.x1 - gap(g))
			else
				hb = 0 -- a feature on the middle line
			end
			frontEnd, backStart = math.min(frontEnd, g.z0 - gap(g)), math.max(backStart, g.z1 + gap(g))
		end
		local df, db = frontEnd - fz0, fz1 - backStart
		if 2 * hb >= look.height * W then -- between them: leaves it at least as wide as it is tall
			dx0, dx1 = cx - hb, cx + hb
		elseif math.max(df, db) >= look.minDepth * D then -- in front of them or behind them, whichever is deeper
			if df >= db then
				dz1 = frontEnd
			else
				dz0 = backStart
			end
		else
			return -- no free room on the head top: no hat
		end
	end
	local dhb = math.min(dh0, dx1 - dx0) -- never taller than it is wide
	local dh = dhb
	for _, g in feats do
		if g.kind == "swallow" and g.rise > 0.02 * s and overlap(g.x0, g.x1, dx0, dx1) > 0.02 * s and overlap(g.z0, g.z1, dz0, dz1) > 0.02 * s then
			dh = math.max(dh, g.rise + sink)
		end
	end
	-- F1: every tall feature's tip stays at least look.show studs (Normal tier) above the hat's top; the ridge is then left out
	local tip = math.huge
	for _, g in feats do
		if g.kind == "pierce" then
			tip = math.min(tip, g.top)
		end
	end
	local capped = false
	if tip < math.huge then
		local cap = tip - look.show * (ctx.tierScale or 1) - base
		if dh > cap then
			capped = true
			dh = math.max(0.25 * s, cap)
			dhb = math.min(dhb, dh)
		end
	end
	local domeTop = base + dh

	-- 3. the brim: overhangs, cut clear of ornaments on the side that keeps the most of it, kept off the eyes' sight lines
	local r = table.clone(rect0)
	for _, g in feats do
		if g.kind == "ornament" and g.bottom < by + bt and overlap(g.x0, g.x1, r[1], r[2]) > -clear and overlap(g.z0, g.z1, r[3], r[4]) > -clear then
			local bestArea, k, v = -math.huge, nil, nil
			local function try(area: number, kk: number, vv: number)
				if area > bestArea then
					bestArea, k, v = area, kk, vv
				end
			end
			if g.x0 - clear >= dx1 - eps then try((g.x0 - clear - r[1]) * (r[4] - r[3]), 2, g.x0 - clear) end
			if g.x1 + clear <= dx0 + eps then try((r[2] - g.x1 - clear) * (r[4] - r[3]), 1, g.x1 + clear) end
			if g.z0 - clear >= dz1 - eps then try((r[2] - r[1]) * (g.z0 - clear - r[3]), 4, g.z0 - clear) end
			if g.z1 + clear <= dz0 + eps then try((r[2] - r[1]) * (r[4] - g.z1 - clear), 3, g.z1 + clear) end
			if k == 1 or k == 3 then
				r[k] = math.max(r[k], v)
			elseif k == 2 or k == 4 then
				r[k] = math.min(r[k], v)
			end
		end
	end
	r = eyeCut(by, r)

	-- 4. the lamp: on the brim against the dome's front, clear of the eyes' sight lines and of the features (F2, F4)
	local dcx = (dx0 + dx1) / 2
	local l, n = look.lamp, look.lens
	local lw, lh, ld = math.min(l.width * W, l.widthDome * (dx1 - dx0)), l.height * dhb, l.depth * W
	local ep = math.max(n.proudMin * s, n.proud * W)
	local ly = base - sink
	local eyesOut = false
	for _, a in eyes do
		eyesOut = eyesOut or a.z0 < front - 1e-3
	end
	if eyesOut then -- eyes look out of the head box's front face: the lamp stays behind it, the dome steps back
		local frontLimit = front + 2 * sink -- the lens's front
		local tot = math.min(ld + ep, l.room * (dz1 - frontLimit))
		if tot < ld + ep - eps then
			ep = n.proudMin * s
			ld = tot - ep
		end
		dz0 = math.max(dz0, frontLimit + ld + ep)
	end
	local room = math.huge
	for _, g in feats do
		if g.kind ~= "swallow" and g.z1 <= dz0 + eps and overlap(g.x0, g.x1, dcx - lw / 2, dcx + lw / 2) > 0 and g.top > ly and g.bottom < ly + lh then
			room = math.min(room, dz0 - g.z1 - clear)
		end
	end
	if ld + ep > room then
		ep = n.proudMin * s
		ld = room - ep
	end

	block(ctx, e.part, Vector3.new(dx0, top - sink, dz0), Vector3.new(dx1, domeTop, dz1), color, "Plastic", true, "MinerHat")
	if hasBrim then
		block(ctx, e.part, Vector3.new(r[1], by, r[3]), Vector3.new(r[2], by + bt, r[4]), trim, "Plastic", false, "MinerBrim")
	end
	if not capped then
		local rd = look.ridge
		local rw = math.max(0.4 * s, math.min(rd.width * W, rd.widthDome * (dx1 - dx0)))
		local rh, inset = math.max(0.25 * s, rd.height * W), rd.inset * W
		block(ctx, e.part, Vector3.new(dcx - rw / 2, domeTop - sink, dz0 + inset), Vector3.new(dcx + rw / 2, domeTop + rh, dz1 - inset), trim, "Plastic", false, "MinerRidge")
	end
	if ld >= 0.25 * s then -- else left out: no room before an ornament
		block(ctx, e.part, Vector3.new(dcx - lw / 2, ly, dz0 - ld), Vector3.new(dcx + lw / 2, ly + lh, dz0 + sink), rgb(l.color), "Plastic", false, "MinerLamp")
		local ew, eh = n.width * lw, n.height * lh
		local neon = n.neonFrom ~= nil and rarityRank(ctx.rarity) >= rarityRank(n.neonFrom)
		block(ctx, e.part, Vector3.new(dcx - ew / 2, ly + lh / 2 - eh / 2, dz0 - ld - ep), Vector3.new(dcx + ew / 2, ly + lh / 2 + eh / 2, dz0 - ld + sink),
			rgb(n.color), if neon then "Neon" else "SmoothPlastic", false, "MinerLens")
	end
end

-- the eight corners of a part, in the Root part's space
local function cornersOf(ctx, p)
	local rel = ctx.rootCF:ToObjectSpace(p.part.CFrame)
	local h = p.part.Size / 2
	local out = {}
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				table.insert(out, rel * Vector3.new(sx * h.X, sy * h.Y, sz * h.Z))
			end
		end
	end
	return out
end

-- A neckerchief: ONE box a little bigger than what it wraps (a sleeve), and a triangle of two steps (none on a compact
-- animal: look.drape = false).
-- No slanted neck box: the sleeve wraps the front of the back box and the triangle lies on the back behind it.
-- A slanted neck box on neck1 (the T-Rex): the sleeve wraps the neck, turned with it, and the triangle hangs down the throat.
function kits.neckerchief(ctx, look)
	local e = Addons.anchor(ctx, "back")
	if not e then
		return
	end
	local s = ctx.scale or 1
	local sink = 0.05 * s
	local color = roleColor(ctx, look.color)
	local fold = darker(color, look.fold or 0.8)
	local minPiece = look.minPiece

	-- the biggest slanted box on the first neck bone: its long side (local Z, how kit.limb is exported) lies in the YZ plane
	local neck, neckRel, neckVolume = nil, nil, 0
	for _, p in ctx.parts do
		if p.role == "body" and p.bone == "neck1" then
			local rel = ctx.rootCF:ToObjectSpace(p.part.CFrame)
			local z = rel.ZVector
			local size = p.part.Size
			if math.abs(z.X) < 1e-3 and math.abs(z.Y) > 0.05 and math.abs(z.Y) < 0.999 and size.X * size.Y * size.Z > neckVolume then
				neck, neckRel, neckVolume = p, rel, size.X * size.Y * size.Z
			end
		end
	end

	if not neck then
		local W, L = e.h.X * 2, e.h.Z * 2
		local t = math.max(0.12 * s, look.thickness * W)
		local front = e.c.Z - e.h.Z
		local z0, z1 = front - 0.03 * s, front + look.length * L
		local side, top = outerOver(ctx, e, z0, z1)
		local low = e.c.Y + e.h.Y - look.down * e.h.Y * 2
		block(ctx, e.part, Vector3.new(e.c.X - side - t, low, z0), Vector3.new(e.c.X + side + t, top + t, z1), color, "Plastic", false, "MinerCollar")
		if not look.drape then -- compact (F3): the collar band only
			return
		end
		local d0, d1 = z1 - 0.02 * s, z1 + math.max(0.4 * s, look.drape.length * L)
		local _, dtop = outerOver(ctx, e, d0, d1)
		local dw = look.drape.width * W
		block(ctx, e.part, Vector3.new(e.c.X - dw / 2, dtop - sink, d0), Vector3.new(e.c.X + dw / 2, dtop + t, d1), color, "Plastic", false, "MinerDrape")
		local t1 = d1 + math.max(0.4 * s, look.tip.length * L)
		local tw = look.tip.width * W
		if not minPiece or math.max(tw, t1 - d1) >= minPiece then
			local _, ttop = outerOver(ctx, e, d1, t1)
			block(ctx, e.part, Vector3.new(e.c.X - tw / 2, ttop - sink, d1), Vector3.new(e.c.X + tw / 2, ttop + t * 0.8, t1), fold, "Plastic", false, "MinerDrapeTip")
		end
		return
	end

	-- the neck's own frame: X = across, along = toward the head (up), dorsal = its upper side
	local along = neckRel.ZVector
	if along.Y < 0 then
		along = -along
	end
	local dorsal = Vector3.new(0, -along.Z, along.Y)
	local half = neck.part.Size / 2
	local base = neckRel.Position - along * half.Z
	local Ln = half.Z * 2
	-- how far the neck's own boxes reach across and to both sides over a stretch of its length
	local function extent(s0: number, s1: number)
		local xm, d0, d1 = half.X, math.huge, -math.huge
		for _, p in ctx.parts do
			if p.role == "body" and p.bone == neck.bone then
				local a0, a1, px, pd0, pd1 = math.huge, -math.huge, 0, math.huge, -math.huge
				for _, c in cornersOf(ctx, p) do
					local v = c - base
					a0, a1 = math.min(a0, v:Dot(along)), math.max(a1, v:Dot(along))
					px = math.max(px, math.abs(v.X))
					pd0, pd1 = math.min(pd0, v:Dot(dorsal)), math.max(pd1, v:Dot(dorsal))
				end
				if overlap(a0, a1, s0, s1) >= 0.3 * (s1 - s0) then
					xm, d0, d1 = math.max(xm, px), math.min(d0, pd0), math.max(d1, pd1)
				end
			end
		end
		return xm, d0, d1
	end
	local function put(name: string, col: Color3, halfX: number, d0: number, d1: number, s0: number, s1: number)
		local pos = base + along * ((s0 + s1) / 2) + dorsal * ((d0 + d1) / 2)
		local cf = CFrame.fromMatrix(pos, Vector3.xAxis, dorsal) -- its Z axis ends up along the neck
		piece(ctx, neck.part, cf, Vector3.new(2 * halfX, d1 - d0, s1 - s0), col, "Plastic", { studs = false, shadow = true, name = name })
	end
	local s0, s1 = look.neckFrom * Ln, look.neckTo * Ln
	local xm, d0, d1 = extent(s0, s1)
	local Wn = 2 * xm
	local t = math.max(0.12 * s, look.thickness * Wn)
	put("MinerCollar", color, xm + t, d0 - t, d1 + t, s0, s1)
	if not look.drape then -- compact (F3): the collar band only
		return
	end
	local b0 = s0 - math.max(0.4 * s, look.drape.length * Ln)
	local _, e0 = extent(b0, s0)
	put("MinerDrape", color, look.drape.width * Wn / 2, e0 - t, e0 + sink, b0, s0 + 0.02 * s)
	local c0 = b0 - math.max(0.4 * s, look.tip.length * Ln)
	if not minPiece or math.max(look.tip.width * Wn, b0 - c0) >= minPiece then
		local _, f0 = extent(c0, b0)
		put("MinerDrapeTip", fold, look.tip.width * Wn / 2, f0 - t * 0.8, f0 + sink, c0, b0)
	end
end

-- A pack on the back box: the pack (studs), a pocket on each side and one behind (a tone darker), a bedroll across the
-- top in the cloth's colour with two dark bands, and one dark box round the trunk under it: the strap that holds it.
function kits.pack(ctx, look)
	local e = Addons.anchor(ctx, "back")
	if not e then
		return
	end
	local s = ctx.scale or 1
	local sink = 0.05 * s
	local W, L = e.h.X * 2, e.h.Z * 2
	local top = e.c.Y + e.h.Y
	local color = roleColor(ctx, look.color)
	local pocket = darker(color, look.pocket or 0.78)
	local cloth = roleColor(ctx, look.cloth)
	local strap = rgb(look.strap)
	local minPiece = look.minPiece
	local pw = look.width * W
	local pl = math.min(look.length * L, look.lengthMax * pw)
	local zc = e.c.Z - e.h.Z + (look.start + look.finish) / 2 * L
	local z0, z1 = zc - pl / 2, zc + pl / 2
	local x0, x1 = e.c.X - pw / 2, e.c.X + pw / 2

	-- what the pack stands on, and the animal's own back pieces under it (a row of plates): swallowed if they rise no more
	-- than grow x height above the back box, else they pierce it
	local support, tops = top, {}
	for _, p in ctx.parts do
		if p ~= e and (p.role == "body" or p.role == "glow") and not isLimb(ctx, p.bone) then
			local ox = overlap(p.c.X - p.h.X, p.c.X + p.h.X, x0, x1)
			local ptop = p.c.Y + p.h.Y
			if ox > 0.02 * s and overlap(p.c.Z - p.h.Z, p.c.Z + p.h.Z, z0, z1) > 0.02 * s and ptop > top + 0.02 * s then
				table.insert(tops, ptop)
				if p.role == "body" and ox >= look.support * pw then
					support = math.max(support, ptop)
				end
			end
		end
	end
	local ph0 = look.height * W
	local ptop = math.max(top + ph0, support + look.over * ph0)
	local first = ptop
	for _, y in tops do
		if y > first + 0.02 * s and y - top <= look.grow * ph0 then
			ptop = math.max(ptop, y + sink)
		end
	end
	local H = ptop - top

	block(ctx, e.part, Vector3.new(x0, top - sink, z0), Vector3.new(x1, ptop, z1), color, "Plastic", true, "MinerPack")
	local sd = look.side
	local st, sl = math.max(0.25 * s, sd.thickness * W), sd.length * pl
	if not minPiece or math.max(sl, (sd.to - sd.from) * H) >= minPiece then
		for _, sx in { -1, 1 } do
			local a, b = e.c.X + sx * (pw / 2 - sink), e.c.X + sx * (pw / 2 + st)
			block(ctx, e.part, Vector3.new(math.min(a, b), top + sd.from * H, zc - sl / 2), Vector3.new(math.max(a, b), top + sd.to * H, zc + sl / 2), pocket, "Plastic", false, "MinerPocket")
		end
	end
	local rr = look.rear
	local rt = math.max(0.25 * s, rr.thickness * W)
	if not minPiece or math.max(rr.width * pw, (rr.to - rr.from) * H) >= minPiece then
		block(ctx, e.part, Vector3.new(e.c.X - rr.width * pw / 2, top + rr.from * H, z1 - sink), Vector3.new(e.c.X + rr.width * pw / 2, top + rr.to * H, z1 + rt), pocket, "Plastic", false, "MinerPocket")
	end
	local br = look.bedroll
	local bl, bd = br.length * pw, math.max(0.4 * s, br.thick * W)
	block(ctx, e.part, Vector3.new(e.c.X - bl / 2, ptop - sink, zc - bd / 2), Vector3.new(e.c.X + bl / 2, ptop - sink + bd, zc + bd / 2), cloth, "Plastic", false, "MinerBedroll")
	local bn = look.bands
	local qw, qp = math.max(0.4 * s, bn.width * W), math.max(0.06 * s, bn.proud * bd)
	if not minPiece or bd + 2 * qp >= minPiece then
		for _, sx in { -1, 1 } do
			local qx = e.c.X + sx * bn.at * pw
			block(ctx, e.part, Vector3.new(qx - qw / 2, ptop + 0.02 * s, zc - bd / 2 - qp), Vector3.new(qx + qw / 2, ptop - sink + bd + qp, zc + bd / 2 + qp), strap, "Plastic", false, "MinerBand")
		end
	end
	local g = look.girth
	local gw, gt = math.max(0.4 * s, g.width * L), math.max(0.1 * s, g.thickness * W)
	local side = outerOver(ctx, e, zc - gw / 2, zc + gw / 2)
	block(ctx, e.part, Vector3.new(e.c.X - side - gt, top - g.down * e.h.Y * 2, zc - gw / 2), Vector3.new(e.c.X + side + gt, top + 0.07 * s, zc + gw / 2), strap, "Plastic", false, "MinerGirth")
end

-- =====================================================================================================================
-- 3. What the rest of the pipeline would need (none of it written)
-- =====================================================================================================================
--  * Variants.build(data, cframe, name, { outfit = "Miner" }) and Variants.apply: build the outfit AFTER the size tier's
--    pieces and the mutation's recolour and kit, with
--        Addons.kit(ctx, (Addons.outfitLooks(ctx, Config.Outfits.Miner)))
--    on a fresh Addons.measure + roles + Addons.ready. outfitLooks applies Outfits.Miner.compact (F3) and copies
--    Outfits.Miner.minPiece into each look. piece() tags every part "Addon", so Addons.measure skips them, clearEyes
--    covers them, and Addons.clear(model, "Addon") in Variants.apply removes them with the mutation's own parts: apply
--    has to build the outfit again (keep the outfit's name in a model attribute, e.g. Outfit = "Miner").
--  * Before the kit runs, set on ctx (both build and apply hold `data`):
--      ctx.rarity    = data.Rarity (the animal's Data module; Catalog has it as `rarity`): the lens is Neon only from
--                      lens.neonFrom = "Rare" up in GameConfig.RarityOrder (F5). Missing: taken as Common, no Neon.
--      ctx.scale     = design studs -> studs as built (Variants.trueSize(data).scale times the tier's scale).
--      ctx.tierScale = the size tier's own scale (Normal = 1), so hardhat.show and compact.small stay Normal-tier studs.
--  * The animal's own glow parts must carry role "glow" in ctx.parts (data.Glow keys), as Addons.roles gives them now:
--    the hat reads them as ornaments (F2).
--  * A mutation's crown and a hard hat both want the head top (Golden + Miner): the hat treats an Addon crown as nothing
--    (Addons.measure skips Addon parts), so one has to give way. Not solved here.
--  * Not changed by round 3: the pack still swallows the animal's own back pieces that rise no more than grow x its
--    height (on the T-Rex three glowing back-plate tips, GS, go inside it). The ornament rule (F2) is for the head only.
--  * GameConfig has no outfit ids: like VariantConfig.Proposed, this is a look only.
--  * Not covered: an upright neck built from straight boxes (a giraffe) gets the collar round the front of its trunk,
--    not round its neck; an animal with no head bone uses Addons.anchor's fallback and was not tried.

return OUTFITS
