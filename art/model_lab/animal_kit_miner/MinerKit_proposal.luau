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

	Boxes (Python, Normal tier, round 4): Fox 19 (hat 8: brim 3 and dome 3 round the ears, lamp, lens; no ridge, F1;
	neckerchief 3, pack 8), Mole 6 (compact: hat 5 and a collar band), T-Rex 20 (hat 5, neckerchief 3, two saddlebags
	12), Bunny 10 (compact: hat 9 with ear holes, collar), against a budget of 24 boxes.

	ROUND 3 (fixes after a blind review; every rule reads the animal's boxes, keys, size and rarity, never its name):
	  F1  the dome never stands on a tall head feature (an ear, a horn): it fits between them, or in front of or behind
	      them; and every such feature's tip stays `show` studs above the hat's top (the dome is lowered, no ridge).
	  F2  an ORNAMENT (a glow part on the head, or a head-top part on the head's own bone in another colour family than
	      the head box: a gold crown, a jewel, a crest) is never covered: the dome, the brim and the lamp keep clear.
	  F3  a COMPACT animal (trunk top lower above the ground than the trunk is wide, or under 3.5 studs long at the
	      Normal tier) wears only a slim collar band: no drape, no pack (Outfits.Miner.compact). Round 4: the hat is
	      no longer made smaller on a compact animal (H1).
	  F4  the brim reaches over an eye only if every sight line from the eye to a camera up to 35 degrees above it passes
	      the brim's edge first; it is lifted above the eyes only where it reaches over one; when eyes look out of the
	      head's front face the lamp stays behind that face and the dome steps back.
	  F5  the lens is Neon only from Rare up (lens.neonFrom, read against ctx.rarity = data.Rarity); below Rare it is
	      the same colour, SmoothPlastic.

	ROUND 4 (Max: "Round 4: hat shape"; round 3's fit rules had shrunk the hat until it no longer read as a hard hat):
	  H1  ONE HAT FAMILY: dome width DW = dome.width x the head box's width, rise = dome.rise x DW, the brim's peak,
	      sides, back and thickness shares of DW, the same on every animal (compact ones too). Fit rules only MOVE the
	      hat along the head, cut HOLES for ears and horns (the footprint + 2 clear in the dome, + clear in the brim)
	      and lower the rise / narrow the dome down to the floors (dome >= 0.55 W, rise >= 0.20 DW, peak >= 0.17 DW and
	      >= 0.375, sides and back >= 0.25, brim >= 0.10 thick). The lamp sits on the dome front, centred; high on the
	      front where the brim's lamp would not be seen. Search: sizes, depths, places along the head (every step,
	      from the middle out), peaks; the first hat passing every check in the first colour wins.
	  H2  the hat's and the brim's colour are tested against EVERY own part within color.near (0.5) of them, not only
	      the head box (the yellow hat next to the T-Rex's gold crown was 0.07 from it); the hat may hide at most
	      limits.ornFront of an ornament from the front, 3/4 and side, limits.ornBack from behind (sight lines; a view
	      showing under limits.sliver of the ornament's best view counts that share instead).
	  H3  the brim sits ON the head's own top parts (a loaf's cap), sunk, so none pokes through; strips between holes
	      are one sink longer and 0.03 thicker than the bands they join; the dome sinks less than the brim is thick.
	  H4  F4 is measured with sight lines at yaws 0, +-40, +-60, +-90, +-140, +-160 and pitches 16-35 (limits.eye):
	      what the BRIM hides of the eyes, as the target words it (an eye's top seen over the forehead from behind is
	      hidden by any dome, so the dome does not steer it).
	  H1  the look: the dome's front is one whole full-width band (holes only behind it) and at least
	      limits.domeSeen of the dome stays in sight of the front and 3/4 views past the animal's own parts (round 4's
	      first try hid the Fox's hat behind its ears and passed every number; the second cut its front with ear holes).
	      Where only the look can pass, the eyes' tops seen from behind give way (the Fox; reported as a conflict).
	  H6  a piece without studs is SmoothPlastic (block()); the Neon lens casts no shadow.
	  H7  ornaments on the back where the pack would go: the pack becomes two saddlebags on the flanks, wholly under
	      the back's top (saddlebags()).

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
	  * Python's last step moves any kit face that still lands in another box's plane out by 0.012 (miner_kit._unplane);
	    this file does not (its pieces are placed by the same rules, so the planes should already differ; unchecked).
	  * The sight lines use coarser grids here (eyes 8 x 8, ornaments 6 x 6, lens 6 x 6 a face) than in Python
	    (10, 8, 8) to keep the cost down; the limits are the same.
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
				-- H2: the first colour that differs by minChange from every own part within `near` (design studs x
				-- ctx.scale) of the dome, and whose brim shade (trim) does so for the brim's neighbours; else the one
				-- that differs most. White is the second option: a yellow hat beside a gold crown reads as one gold mass.
				color = { colors = { { 255, 204, 31 }, { 244, 241, 234 } }, minChange = 0.15, near = 0.5, on = "head" },
				trim = 0.94, -- brim and ridge: the hat's colour, this much darker (smooth; the dome has studs)
				-- H1 the hat family. dome: width and widthMin x W (the head box's width); rise and riseMin x DW above the
				-- brim's top; the depths tried (x DW, deepest first); holes may take at most holesMax of its top; the
				-- places along the head are `step` apart (design studs)
				dome = { width = 0.64, widthMin = 0.55, rise = 0.24, riseMin = 0.20, depths = { 0.80, 0.70, 0.60, 0.50, 0.40 }, holesMax = 0.5, step = 0.05 },
				grow = 1.3, -- own head-top parts rising more than grow x the family hat's height pierce (an ear); lower ones are swallowed
				clear = 0.05, -- holes are a part's footprint + 2 clear in the dome, + clear in the brim; the brim stops clear short of an ornament
				show = 0.505, -- every piercing part's tip stays this many studs (Normal tier) above the hat's top (F1)
				-- brim: overhang past the DOME, x DW (front = the peak, frontMin the shortest it may be cut to); thickness x DW
				-- but at least thicknessMin; over an eye it is lifted eyeGap x W above it
				brim = { front = 0.20, frontMin = 0.17, side = 0.12, back = 0.10, thickness = 0.045, thicknessMin = 0.10, eyeGap = 0.04 },
				ridge = { width = 0.16, height = 0.07, inset = 0.06 }, -- x DW; left out where it would break F1
				lamp = { width = 0.36, height = 0.75, depth = 0.16, color = { 52, 58, 70 } }, -- width, depth x DW; height x the rise
				-- the lens: Neon from neonFrom up (GameConfig.RarityOrder), else SmoothPlastic in the same colour
				lens = { width = 0.75, height = 0.70, proud = 0.03, proudMin = 0.06, color = { 255, 242, 166 }, neonFrom = "Rare" },
				-- the sight-line limits the placement keeps (a margin under the targets 5 %, 10 %, 25 %)
				limits = { eye = 0.04, ornFront = 0.08, ornBack = 0.22, lensSeen = 0.5, domeSeen = 0.5, sliver = 0.25 },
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
				bag = 0.18, -- a saddlebag's thickness off the flank, x W (ornaments on the back: saddlebags(), H7)
			},
		},
		-- F3: a COMPACT animal: the back anchor's top stands lower above the ground than low x its width, or its longest
		-- side is under `small` studs at the Normal tier. It skips the kinds in `skip` and takes `set`'s numbers.
		-- (On the Mole even a small pack took 0.06 of the body colour's share in the hero view.) Round 4: no hardhat entry
		-- in `set` any more: the hat is one family on every animal (H1).
		compact = {
			low = 1.0,
			small = 3.5,
			skip = { pack = true },
			set = {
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

-- an axis-aligned piece from two corners. H6: a piece with studs is Plastic, one without SmoothPlastic (as Python's
-- A.smooth); only "Neon" is passed through. shadow = false for the Neon lens.
local function block(ctx, host: BasePart, lo: Vector3, hi: Vector3, color: Color3, material: string?, studs: boolean, name: string, shadow: boolean?)
	local mat = if material == "Neon" then "Neon" elseif studs then "Plastic" else "SmoothPlastic"
	return piece(ctx, host, CFrame.new((lo + hi) / 2), hi - lo, color, mat, { studs = studs, shadow = if shadow == nil then true else shadow, name = name })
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
					g = { bone = p.bone, x0 = math.huge, x1 = -math.huge, z0 = math.huge, z1 = -math.huge, top = -math.huge, bottom = math.huge, ornament = false, members = {} }
					groups[key] = g
					table.insert(out, g)
				end
				g.x0, g.x1, g.z0, g.z1 = math.min(g.x0, px0), math.max(g.x1, px1), math.min(g.z0, pz0), math.max(g.z1, pz1)
				g.top, g.bottom = math.max(g.top, pt), math.min(g.bottom, pb)
				table.insert(g.members, p)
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

-- ---------------------------------------------------------------------------------------------------------------------
-- Sight lines (round 4, H2/H4/H1 d). A plot camera at (yaw, pitch) looks along -d; d points from the animal to the
-- camera, in the Root's space (+Y up, nose toward -Z). Ortho, as Python's numpy twin (miner_kit.sight / hidden).
-- ---------------------------------------------------------------------------------------------------------------------
local FRONT_YAWS = { 0, -40, 40, -60, 60, -90, 90 }
local BACK_YAWS = { 140, -140, 160, -160 }
local PITCHES = { 16, 25, 30, 35 }

local function viewDir(yaw: number, pitch: number): Vector3
	local y, p = math.rad(yaw), math.rad(pitch)
	return Vector3.new(math.sin(y) * math.cos(p), math.sin(p), -math.cos(y) * math.cos(p))
end

-- a part of the animal as an oriented box in the Root's space
local function obbOf(ctx, p)
	local rel = ctx.rootCF:ToObjectSpace(p.part.CFrame)
	return { c = rel.Position, ax = { rel.RightVector, rel.UpVector, rel.LookVector }, h = p.part.Size / 2, lo = p.c - p.h, hi = p.c + p.h }
end

-- a kit box from two corners (axis-aligned in the Root's space)
local function boxOf(lo: Vector3, hi: Vector3)
	return { c = (lo + hi) / 2, ax = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }, h = (hi - lo) / 2, lo = lo, hi = hi }
end

-- does the ray o + t d (t > 0) meet the box? (the slab test)
local function rayHits(o: Vector3, d: Vector3, b): boolean
	local rel = o - b.c
	local t0, t1 = 0, math.huge
	local hs = { b.h.X, b.h.Y, b.h.Z }
	for i = 1, 3 do
		local e, f, h = rel:Dot(b.ax[i]), d:Dot(b.ax[i]), hs[i]
		if math.abs(f) < 1e-9 then
			if math.abs(e) > h then
				return false
			end
		else
			local a, c = (-h - e) / f, (h - e) / f
			if a > c then
				a, c = c, a
			end
			t0, t1 = math.max(t0, a), math.min(t1, c)
			if t0 > t1 then
				return false
			end
		end
	end
	return t1 > 1e-9
end

local function anyHit(o: Vector3, d: Vector3, list): boolean
	for _, b in list do
		if rayHits(o, d, b) then
			return true
		end
	end
	return false
end

-- points a hair outside the faces of the boxes that face the camera (grid x grid a face), and the area each stands for
local function surface(list, d: Vector3, grid: number)
	local out = {}
	for _, b in list do
		local hs = { b.h.X, b.h.Y, b.h.Z }
		for i = 1, 3 do
			local j, k = if i == 1 then 2 else 1, if i == 3 then 2 else 3
			for _, sg in { -1, 1 } do
				local n = b.ax[i] * sg
				local f = n:Dot(d)
				if f >= 0.02 then
					local w = f * 4 * hs[j] * hs[k] / (grid * grid)
					for u = 1, grid do
						for v = 1, grid do
							local uu, vv = (u - 0.5) / grid * 2 - 1, (v - 0.5) / grid * 2 - 1
							table.insert(out, { pos = b.c + n * (hs[i] + 1e-3) + b.ax[j] * (uu * hs[j]) + b.ax[k] * (vv * hs[k]), w = w })
						end
					end
				end
			end
		end
	end
	return out
end

-- once per animal: per view, the points of each target group (the eyes; one ornament) the bare animal shows that camera
local function sightTable(groups, blockers, grid: number)
	local S = { views = {}, best = {}, n = #groups }
	for g = 1, #groups do
		S.best[g] = 0
	end
	for _, pitch in PITCHES do
		for _, list in { FRONT_YAWS, BACK_YAWS } do
			for _, yaw in list do
				local d = viewDir(yaw, pitch)
				local view = { yaw = yaw, pitch = pitch, back = list == BACK_YAWS, d = d, pts = {}, seen = {} }
				for g, targets in groups do
					view.seen[g] = 0
					for _, pt in surface(targets, d, grid) do
						if not anyHit(pt.pos, d, blockers) then
							pt.g = g
							table.insert(view.pts, pt)
							view.seen[g] += pt.w
						end
					end
					S.best[g] = math.max(S.best[g], view.seen[g])
				end
				table.insert(S.views, view)
			end
		end
	end
	return S
end

-- per group: the worst share of what a camera shows that the kit boxes hide, front/3-4/side views and back views.
-- sliver (ornaments): a view showing less than sliver x the group's best view counts that much instead (strict = 0).
local function worstHidden(S, kit, sliver: number)
	local front, back = {}, {}
	for g = 1, S.n do
		front[g], back[g] = 0, 0
	end
	for _, view in S.views do
		local hid = {}
		for _, pt in view.pts do
			if anyHit(pt.pos, view.d, kit) then
				hid[pt.g] = (hid[pt.g] or 0) + pt.w
			end
		end
		for g, h in hid do
			local share = h / math.max(view.seen[g], sliver * S.best[g], 1e-9)
			if view.back then
				back[g] = math.max(back[g], share)
			else
				front[g] = math.max(front[g], share)
			end
		end
	end
	return front, back
end

-- the share of the targets' camera-facing area a camera sees past the blockers, worst of the front and 3/4 views
local function seenShare(targets, blockers): number
	local worst = 1
	for _, pitch in PITCHES do
		for _, yaw in { 0, -40, 40 } do
			local d, tot, seen = viewDir(yaw, pitch), 0, 0
			for _, pt in surface(targets, d, 6) do
				tot += pt.w
				if not anyHit(pt.pos, d, blockers) then
					seen += pt.w
				end
			end
			if tot > 1e-9 then
				worst = math.min(worst, seen / tot)
			end
		end
	end
	return worst
end

local function gapOf(a, b): number -- the distance between two boxes given as { lo, hi } (0 if they touch)
	local d = (a.lo - b.hi):Max(b.lo - a.hi):Max(Vector3.zero)
	return d.Magnitude
end

-- H2 / H7: the animal's ornaments, in groups. On the head: headFeatures' ornaments (a crown, a jewel, a crest). On the
-- body: every glow part (eye parts left out) and every part on the back anchor's own bone in another colour family than
-- the back anchor that rises FLOOR or more above its top (a back plate; a neck rising above the back is not one).
-- Parts that touch (within 0.03) are one group: a plate and its glowing tip.
local function ornaments(ctx)
	local s = ctx.scale or 1
	if ctx.ornaments then
		return ctx.ornaments
	end
	local head, back = Addons.anchor(ctx, "head"), Addons.anchor(ctx, "back")
	local picked = {}
	if head then
		local top = head.c.Y + head.h.Y
		for _, g in headFeatures(ctx, head, top, 1, 1e9) do
			if g.kind == "ornament" then
				for _, p in g.members do
					picked[p] = true
				end
			end
		end
	end
	for _, p in ctx.parts do
		if not EYE_KEYS[p.part.Name] and p.role == "glow" then
			picked[p] = true
		elseif back and p ~= back and p.role == "body" and p.bone == back.bone and family(p.part.Name) ~= family(back.part.Name)
			and p.c.Y + p.h.Y >= back.c.Y + back.h.Y + 0.25 * s then
			picked[p] = true
		end
	end
	local groups = {}
	for p in picked do
		local box = obbOf(ctx, p)
		local hit, rest = {}, {}
		for _, g in groups do
			local touch = false
			for _, m in g.members do
				if gapOf(m, box) <= 0.03 * s then
					touch = true
					break
				end
			end
			table.insert(if touch then hit else rest, g)
		end
		local merged = { members = { box }, head = under(ctx, p.bone, "head"), lo = box.lo, hi = box.hi }
		for _, g in hit do
			for _, m in g.members do
				table.insert(merged.members, m)
			end
			merged.head = merged.head or g.head
			merged.lo, merged.hi = merged.lo:Min(g.lo), merged.hi:Max(g.hi)
		end
		table.insert(rest, merged)
		groups = rest
	end
	ctx.ornaments = groups
	return groups
end

-- once per animal: the sight tables of the eyes and of the ornaments, and the blockers (body and glow parts)
local function sights(ctx)
	if ctx.sights then
		return ctx.sights
	end
	local blockers, eyes = {}, {}
	for _, p in ctx.parts do
		if p.role == "body" or p.role == "glow" then
			table.insert(blockers, obbOf(ctx, p))
		end
		if EYE_KEYS[p.part.Name] then
			table.insert(eyes, obbOf(ctx, p))
		end
	end
	local orns = ornaments(ctx)
	local lists = {}
	for _, g in orns do
		table.insert(lists, g.members)
	end
	ctx.sights = { own = blockers, eye = sightTable({ eyes }, blockers, 8), orn = sightTable(lists, blockers, 6), orns = orns }
	return ctx.sights
end

-- ---------------------------------------------------------------------------------------------------------------------
-- THE HARD HAT (round 4: one family, H1). DW = the dome's width = dome.width x W (the head box's width); the rise above
-- the brim, the depth, the brim's peak, sides, back and thickness are shares of DW. Fit rules may only move the hat
-- along the head, cut holes for ears and horns, and lower the rise / narrow the dome down to the floors (dome >= 0.55
-- x W, rise >= 0.20 x DW, peak >= 0.17 x DW and >= 0.375, sides and back >= 0.25, brim >= 0.10 thick).
-- ---------------------------------------------------------------------------------------------------------------------

-- a slab x0..x1, z0..z1 (plan), y0..y1 (height) with rectangular holes, as boxes: a band in front of the holes, a band
-- behind them, strips across the holes' stretch between and beside them. A strip reaches sink into each band, stops
-- 0.02 short of the slab's outer edge and spans sy0..sy1 in height (not the bands' y0..y1): no two faces in one plane
-- (H3). A piece under FLOOR in plan is left out (a notch).
local function plateBoxes(x0, x1, z0, z1, y0, y1, holes, sy0, sy1, s)
	local F, sink = 0.25 * s, 0.05 * s
	local hs = {}
	for _, h in holes do
		local c = { math.max(x0, h[1]), math.min(x1, h[2]), math.max(z0, h[3]), math.min(z1, h[4]) }
		if c[2] - c[1] > 1e-6 and c[4] - c[3] > 1e-6 then
			table.insert(hs, c)
		end
	end
	if #hs == 0 then
		return { { lo = Vector3.new(x0, y0, z0), hi = Vector3.new(x1, y1, z1) } }
	end
	table.sort(hs, function(a, b)
		return a[1] < b[1]
	end)
	local hz0, hz1 = math.huge, -math.huge
	for _, h in hs do
		hz0, hz1 = math.min(hz0, h[3]), math.max(hz1, h[4])
	end
	local out = {}
	local front, back = hz0 - z0 >= F, z1 - hz1 >= F
	if front then
		table.insert(out, { lo = Vector3.new(x0, y0, z0), hi = Vector3.new(x1, y1, hz0) })
	end
	if back then
		table.insert(out, { lo = Vector3.new(x0, y0, hz1), hi = Vector3.new(x1, y1, z1) })
	end
	local sz0, sz1 = if front then hz0 - sink else z0, if back then hz1 + sink else z1
	local free, cur = {}, x0
	for _, h in hs do
		if h[1] > cur then
			table.insert(free, { cur, h[1] })
		end
		cur = math.max(cur, h[2])
	end
	if cur < x1 then
		table.insert(free, { cur, x1 })
	end
	for _, f in free do
		local a, b = f[1], f[2]
		if front or back then
			if math.abs(a - x0) < 1e-9 then a += 0.02 * s end
			if math.abs(b - x1) < 1e-9 then b -= 0.02 * s end
		end
		if b - a >= F and sz1 - sz0 >= F then
			table.insert(out, { lo = Vector3.new(a, sy0, sz0), hi = Vector3.new(b, sy1, sz1) })
		end
	end
	return out
end

local function planOverlap(a, b, m: number): boolean -- a, b = { x0, x1, z0, z1 }
	return math.min(overlap(a[1], a[2], b[1], b[2]), overlap(a[3], a[4], b[3], b[4])) > m
end

-- what the hat rules need to know about the head
local function headFacts(ctx, look)
	local s = ctx.scale or 1
	local e = Addons.anchor(ctx, "head")
	if not e then
		return nil
	end
	local W = e.h.X * 2
	local top = e.c.Y + e.h.Y
	-- a feature PIERCES when it rises above the head box more than grow x the family hat's height (brim + rise at the
	-- family width): a hat of that size would bury it (an ear, a horn); lower ones are swallowed (a loaf's cap)
	local dh0 = (look.brim.thickness + look.dome.rise) * look.dome.width * W
	local feats = headFeatures(ctx, e, top, dh0, look.grow)
	local member, swallow, pierce = {}, {}, {}
	for _, g in feats do
		if g.kind == "swallow" then
			table.insert(swallow, g)
		elseif g.kind == "pierce" then
			table.insert(pierce, g)
		end
		if g.kind ~= "ornament" then
			for _, p in g.members do
				member[p] = true
			end
		end
	end
	local obst, eyes = {}, {}
	for _, p in ctx.parts do
		if p ~= e and not member[p] then
			table.insert(obst, { lo = p.c - p.h, hi = p.c + p.h, name = p.part.Name })
		end
		if EYE_KEYS[p.part.Name] and under(ctx, p.bone, "head") then
			table.insert(eyes, { p.c.X - p.h.X, p.c.X + p.h.X, p.c.Z - p.h.Z, p.c.Z + p.h.Z, top = p.c.Y + p.h.Y })
		end
	end
	return { e = e, W = W, s = s, tier = ctx.tierScale or 1, cx = e.c.X, cz = e.c.Z, z0 = e.c.Z - e.h.Z, z1 = e.c.Z + e.h.Z, top = top, swallow = swallow,
		pierce = pierce, obst = obst, eyes = eyes }
end

local function boxesOverlap(a, lo: Vector3, hi: Vector3, m: number): boolean
	local o = a.hi:Min(hi) - a.lo:Max(lo)
	return math.min(o.X, o.Y, o.Z) > m
end

-- one hat of the family at one place: dome DW wide, `rise` above the brim, dd deep from dz0 back, a peak `peak` long.
-- -> { boxes = { { lo, hi, role } }, facts } or nil, why not
local function hatBuild(H, look, DW: number, rise: number, dz0: number, dd: number, peak: number, ridge: boolean, lampUp: boolean)
	local s, b = H.s, look.brim
	local sink, clear, eps, F = 0.05 * s, look.clear * s, 1e-6, 0.25 * s
	local cx = H.cx
	local dx0, dx1, dz1 = cx - DW / 2, cx + DW / 2, dz0 + dd
	local side, backO = math.max(F, b.side * DW), math.max(F, b.back * DW)
	local bt = math.max(b.thicknessMin * s, b.thickness * DW)
	local r = { dx0 - side, dx1 + side, dz0 - peak, dz1 + backO }
	-- 1. the brim's underside on the highest swallowed piece under it, sunk (H3: none pokes through it); lifted over an eye
	local by = H.top
	for _, g in H.swallow do
		if planOverlap({ g.x0, g.x1, g.z0, g.z1 }, r, 0.02 * s) then
			by = math.max(by, g.top)
		end
	end
	by -= sink
	for _, a in H.eyes do
		if planOverlap(a, r, eps) then
			by = math.max(by, a.top + b.eyeGap * H.W)
		end
	end
	local base = by + bt
	local top = base + rise
	local dy0 = base - math.min(sink, 0.4 * bt) -- the dome sinks less than the brim is thick: no plane shared with the cap
	-- 2. holes for the piercing features: + 2 clear in the dome, + clear in the brim
	local dho, bho, holeArea = {}, {}, 0
	for _, g in H.pierce do
		local dh = { g.x0 - 2 * clear, g.x1 + 2 * clear, g.z0 - 2 * clear, g.z1 + 2 * clear }
		table.insert(dho, dh)
		table.insert(bho, { g.x0 - clear, g.x1 + clear, g.z0 - clear, g.z1 + clear })
		holeArea += math.max(0, overlap(dh[1], dh[2], dx0, dx1)) * math.max(0, overlap(dh[3], dh[4], dz0, dz1))
	end
	if holeArea > look.dome.holesMax * DW * dd then
		return nil, "holes"
	end
	-- the look: a hard hat reads by its dome's front, a full-width face over the peak; holes may cut the dome only
	-- behind a whole front band at least F deep (a dome whose ear holes reach its front reads as a box)
	local hz0 = dz1
	for _, h in dho do
		if overlap(h[1], h[2], dx0, dx1) > 1e-6 and overlap(h[3], h[4], dz0, dz1) > 1e-6 then
			hz0 = math.min(hz0, math.max(dz0, h[3]))
		end
	end
	local frontWhole = hz0 - dz0 >= F - eps
	-- 3. the brim cut `clear` short of every other piece in its way, on the side that keeps the most, never into the dome
	for _, a in H.obst do
		if overlap(a.lo.Y, a.hi.Y, by - 0.03 * s, base + 0.03 * s) > 0
			and planOverlap({ a.lo.X, a.hi.X, a.lo.Z, a.hi.Z }, { r[1] - clear, r[2] + clear, r[3] - clear, r[4] + clear }, 0) then
			local bestArea, k, v = -math.huge, nil, nil
			local function try(area: number, kk: number, vv: number)
				if area > bestArea then
					bestArea, k, v = area, kk, vv
				end
			end
			if a.lo.X - clear >= dx1 - eps then try((a.lo.X - clear - r[1]) * (r[4] - r[3]), 2, a.lo.X - clear) end
			if a.hi.X + clear <= dx0 + eps then try((r[2] - a.hi.X - clear) * (r[4] - r[3]), 1, a.hi.X + clear) end
			if a.lo.Z - clear >= dz1 - eps then try((r[2] - r[1]) * (a.lo.Z - clear - r[3]), 4, a.lo.Z - clear) end
			if a.hi.Z + clear <= dz0 + eps then try((r[2] - r[1]) * (r[4] - a.hi.Z - clear), 3, a.hi.Z + clear) end
			if not k then
				return nil, "over the dome"
			end
			if k == 1 or k == 3 then
				r[k] = math.max(r[k], v)
			else
				r[k] = math.min(r[k], v)
			end
		end
	end
	if dz0 - r[3] < math.max(1.5 * F, b.frontMin * DW) - eps or math.min(dx0 - r[1], r[2] - dx1, r[4] - dz1) < F - eps then
		return nil, "brim floors"
	end
	-- 4. the dome runs into no own piece but the piercing ones (they pass through its holes)
	local dlo, dhi = Vector3.new(dx0, dy0, dz0), Vector3.new(dx1, top + 0.01 * s, dz1)
	for _, a in H.obst do
		if boxesOverlap(a, dlo, dhi, 0.005 * s) then
			return nil, "in the dome"
		end
	end
	local out = {}
	local brim = plateBoxes(r[1], r[2], r[3], r[4], by, base, bho, by - 0.03 * s, base + 0.03 * s, s)
	local dome = plateBoxes(dx0, dx1, dz0, dz1, dy0, top, dho, dy0 + 0.02 * s, top - sink, s)
	if #brim == 0 or #dome == 0 then
		return nil, "holes leave nothing"
	end
	for _, q in brim do
		table.insert(out, { lo = q.lo, hi = q.hi, role = "trim", name = "MinerBrim" })
	end
	for _, q in dome do
		table.insert(out, { lo = q.lo, hi = q.hi, role = "hat", name = "MinerHat" })
	end
	local hatTop = top
	-- 5. the ridge, inside the dome's solid middle
	local rd = look.ridge
	local hasRidge = false
	if ridge then
		local rw, rh, inset = math.max(0.4 * s, rd.width * DW), math.max(F, rd.height * DW), rd.inset * DW
		local lim = DW / 2
		for _, h in dho do
			if overlap(h[3], h[4], dz0 + inset, dz1 - inset) > 0 then
				lim = math.min(lim, if h[1] >= cx then h[1] - cx elseif h[2] <= cx then cx - h[2] else 0)
			end
		end
		if 2 * (lim - 0.02 * s) >= 0.4 * s then
			rw = math.min(rw, 2 * (lim - 0.02 * s))
			table.insert(out, { lo = Vector3.new(cx - rw / 2, top - sink - 0.02 * s, dz0 + inset), hi = Vector3.new(cx + rw / 2, top + rh, dz1 - inset), role = "trim", name = "MinerRidge" })
			hatTop, hasRidge = top + rh, true
		end
	end
	-- 6. the lamp: on the peak against the dome's front, centred, sunk into the dome; never in front of a hole; with
	--    lampUp high on the dome's front (its top sink under the dome's top)
	local l, n = look.lamp, look.lens
	local lw, lh, ld = math.max(0.4 * s, l.width * DW), math.max(F + 0.06 * s, l.height * rise), math.max(F, l.depth * DW)
	local ep = math.max(n.proudMin * s, n.proud * DW)
	local room = dz0 - r[3] - 0.02 * s
	if ld + ep > room then
		ep = n.proudMin * s
		ld = room - ep
	end
	if ld < F - eps then
		return nil, "no room for the lamp"
	end
	local lx0, lx1 = cx - lw / 2, cx + lw / 2
	local function covers(list, za: number, zb: number): boolean
		for _, q in list do
			if q.lo.X <= lx0 + eps and q.hi.X >= lx1 - eps and q.lo.Z <= za + eps and q.hi.Z >= zb - eps then
				return true
			end
		end
		return false
	end
	if not covers(dome, dz0, dz0 + sink) or not covers(brim, dz0 - ld - ep, dz0) then
		return nil, "lamp off the hat"
	end
	local ly = if lampUp then math.max(base - 0.03 * s, top - sink - lh) else base - 0.03 * s
	local llo, lhi = Vector3.new(lx0, ly, dz0 - ld), Vector3.new(lx1, ly + lh, dz0 + sink)
	local ew, eh = math.max(F, n.width * lw), math.min(lh - 0.04 * s, math.max(F, n.height * lh))
	local elo, ehi = Vector3.new(cx - ew / 2, ly + lh / 2 - eh / 2, dz0 - ld - ep), Vector3.new(cx + ew / 2, ly + lh / 2 + eh / 2, dz0 - ld + sink)
	for _, a in H.obst do
		if boxesOverlap(a, llo, lhi, 0.005 * s) or boxesOverlap(a, elo, ehi, 0.005 * s) then
			return nil, "in the lamp"
		end
	end
	table.insert(out, { lo = llo, hi = lhi, role = "lamp", name = "MinerLamp" })
	table.insert(out, { lo = elo, hi = ehi, role = "lens", name = "MinerLens" })
	hatTop = math.max(hatTop, ly + lh)
	-- 7. F1: every piercing tip stands `show` studs (Normal tier) above the hat's highest point
	for _, g in H.pierce do
		if g.top - hatTop < look.show * H.tier - eps then
			return nil, "F1"
		end
	end
	return { boxes = out, ridge = hasRidge, lampUp = lampUp, frontWhole = frontWhole }
end

-- the sight-line checks of one hat: the brim off the eyes (F4), ornaments (H2), the lens (H1 d) and the dome in
-- sight (the look) -> how far past the limits
local function hatChecks(S, cand, lim): number
	local kit, lensB, block, brimB, domeB = {}, {}, table.clone(S.own), {}, {}
	for _, q in cand.boxes do
		local bx = boxOf(q.lo, q.hi)
		table.insert(kit, bx)
		if q.role == "lens" then
			table.insert(lensB, bx)
		elseif q.role ~= "lamp" then
			table.insert(block, bx)
		end
		if q.name == "MinerBrim" then
			table.insert(brimB, bx)
		elseif q.name == "MinerHat" then
			table.insert(domeB, bx)
		end
	end
	local excess = 0
	-- F4 as worded: what the BRIM hides of the eyes, strict (no sliver floor); an eye's top seen over the forehead
	-- from behind is hidden by any dome, so the dome does not steer this
	local ef, eb = worstHidden(S.eye, brimB, 0)
	local eyeFront = false
	for g = 1, S.eye.n do
		excess += 10 * math.max(0, math.max(ef[g], eb[g]) - lim.eye)
		eyeFront = eyeFront or ef[g] > lim.eye
	end
	local of, ob = worstHidden(S.orn, kit, lim.sliver)
	for g = 1, S.orn.n do
		excess += math.max(0, of[g] - lim.ornFront) + math.max(0, ob[g] - lim.ornBack)
	end
	excess += math.max(0, lim.lensSeen - seenShare(lensB, block))
	-- the look: a dome the animal itself hides (behind ears or a crown) passes every number and is not seen
	local domeShort = math.max(0, lim.domeSeen - seenShare(domeB, S.own))
	excess += 10 * domeShort
	return excess, domeShort, eyeFront
end

-- a < b for two lists of numbers compared item by item (the fallback's ranking)
local function lexLess(a, b): boolean
	for i = 1, #a do
		if a[i] ~= b[i] then
			return a[i] < b[i]
		end
	end
	return false
end

-- H2: the first hat colour whose dome colour and brim shade both differ by minChange from every own part within
-- `near` of them (and the head box); else the general fallback: the option whose nearer miss is largest
local function hatColour(ctx, look, cand, H)
	local best, bestD, bestI = nil, -1, 0
	for i, c in look.color.colors do
		local col = rgb(c)
		local tr = darker(col, look.trim)
		local d = math.min(differs(col, H.e.part.Color), differs(tr, H.e.part.Color))
		for _, p in ctx.parts do
			local pl = { lo = p.c - p.h, hi = p.c + p.h }
			for _, q in cand.boxes do
				if (q.role == "hat" or q.role == "trim") and gapOf(pl, q) <= look.color.near * H.s then
					d = math.min(d, differs(if q.role == "hat" then col else tr, p.part.Color))
				end
			end
		end
		if d >= look.color.minChange then
			return col, tr, i
		end
		if d > bestD then
			best, bestD, bestI = col, d, i
		end
	end
	return best, darker(best, look.trim), bestI
end

-- The hard hat. Sizes: the family first, then a lower rise, then a narrower dome, down to the floors; at each size the
-- depths deepest first and the places along the head (every step) from the middle outward; at each place the family
-- peak, then the shortest. The first hat that passes every check in the first colour is taken; else the first that
-- passes in the fallback colour at that size; a pass needs the look too (a whole dome front, the dome in sight). If
-- none passes at all, the hard-hat look first: the look, then the eyes from the front, 3/4 and side, then the first
-- colour, then the least excess, then the size (the clash would be reported by the Python twin).
function kits.hardhat(ctx, look)
	local H = headFacts(ctx, look)
	if not H then
		return
	end
	local S = sights(ctx)
	local s, F, eps = H.s, 0.25 * H.s, 1e-9
	local dm, b = look.dome, look.brim
	local sizes = {}
	for _, w in { dm.width, (2 * dm.width + dm.widthMin) / 3, (dm.width + 2 * dm.widthMin) / 3, dm.widthMin } do
		for _, h in { dm.rise, (dm.rise + dm.riseMin) / 2, dm.riseMin } do
			table.insert(sizes, { w, h })
		end
	end
	local pick, bestFail = nil, nil
	for si, size in sizes do
		local DW = size[1] * H.W
		local rise = math.max(F, size[2] * DW)
		local grey = nil
		for _, ds in dm.depths do
			local dd = math.max(F, ds * DW)
			local lo, hi = H.z0, H.z1 + F - dd
			if hi >= lo then
				local st = dm.step * s
				local k0 = math.ceil((lo + dd / 2 - H.cz) / st - 1e-9)
				local k1 = math.floor((hi + dd / 2 - H.cz) / st + 1e-9)
				local ks = {}
				for k = k0, k1 do
					table.insert(ks, k)
				end
				table.sort(ks, function(a, c)
					return if math.abs(a) == math.abs(c) then a < c else math.abs(a) < math.abs(c)
				end)
				for _, k in ks do
					local dz0 = H.cz + k * st - dd / 2
					for _, peak in { math.max(1.5 * F, b.front * DW), math.max(1.5 * F, b.frontMin * DW) } do
						local cand, why = hatBuild(H, look, DW, rise, dz0, dd, peak, true, false)
						if not cand and why == "F1" then
							cand = hatBuild(H, look, DW, rise, dz0, dd, peak, false, false)
						end
						if cand then
							local ex, short, eyeF = hatChecks(S, cand, look.limits)
							if ex > eps then -- H1 d: the lamp high on the dome's front if that is better
								local c2 = hatBuild(H, look, DW, rise, dz0, dd, peak, cand.ridge, true)
								if c2 then
									local ex2, short2, eyeF2 = hatChecks(S, c2, look.limits)
									if ex2 < ex then
										cand, ex, short, eyeF = c2, ex2, short2, eyeF2
									end
								end
							end
							local seen = cand.frontWhole and short <= eps -- the look
							local col, tr, ci = hatColour(ctx, look, cand, H)
							cand.color, cand.trim = col, tr
							if ex <= eps and seen then
								if ci == 1 then
									pick = cand
									break
								end
								grey = grey or cand
								break
							end
							-- the hard-hat look first (a whole dome front in sight), then the eyes from the front, 3/4 and
							-- side, then yellow, then the least excess, then the family size
							local key = { if seen then 0 else 1, if eyeF then 1 else 0, ci, ex, si }
							if not bestFail or lexLess(key, bestFail.key) then
								bestFail = { key = key, cand = cand }
							end
						end
					end
					if pick then break end
				end
			end
			if pick then break end
		end
		pick = pick or grey
		if pick then break end
	end
	pick = pick or (bestFail and bestFail.cand)
	if not pick then
		return -- no hat of the family fits this head
	end
	-- the parts: the dome has studs (Plastic), every other piece is SmoothPlastic; the lens is Neon from neonFrom up and
	-- then casts no shadow (H6)
	local neon = look.lens.neonFrom ~= nil and rarityRank(ctx.rarity) >= rarityRank(look.lens.neonFrom)
	for _, q in pick.boxes do
		if q.role == "hat" then
			block(ctx, H.e.part, q.lo, q.hi, pick.color, "Plastic", true, q.name)
		elseif q.role == "trim" then
			block(ctx, H.e.part, q.lo, q.hi, pick.trim, "SmoothPlastic", false, q.name)
		elseif q.role == "lamp" then
			block(ctx, H.e.part, q.lo, q.hi, rgb(look.lamp.color), "SmoothPlastic", false, q.name)
		else
			block(ctx, H.e.part, q.lo, q.hi, rgb(look.lens.color), if neon then "Neon" else "SmoothPlastic", false, q.name, not neon)
		end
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
		block(ctx, e.part, Vector3.new(e.c.X - side - t, low, z0), Vector3.new(e.c.X + side + t, top + t, z1), color, "SmoothPlastic", false, "MinerCollar")
		if not look.drape then -- compact (F3): the collar band only
			return
		end
		local d0, d1 = z1 - 0.02 * s, z1 + math.max(0.4 * s, look.drape.length * L)
		local _, dtop = outerOver(ctx, e, d0, d1)
		local dw = look.drape.width * W
		block(ctx, e.part, Vector3.new(e.c.X - dw / 2, dtop - sink, d0), Vector3.new(e.c.X + dw / 2, dtop + t, d1), color, "SmoothPlastic", false, "MinerDrape")
		local t1 = d1 + math.max(0.4 * s, look.tip.length * L)
		local tw = look.tip.width * W
		if not minPiece or math.max(tw, t1 - d1) >= minPiece then
			local _, ttop = outerOver(ctx, e, d1, t1)
			block(ctx, e.part, Vector3.new(e.c.X - tw / 2, ttop - sink, d1), Vector3.new(e.c.X + tw / 2, ttop + t * 0.8, t1), fold, "SmoothPlastic", false, "MinerDrapeTip")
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
		piece(ctx, neck.part, cf, Vector3.new(2 * halfX, d1 - d0, s1 - s0), col, "SmoothPlastic", { studs = false, shadow = true, name = name })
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
		put("MinerDrapeTip", fold, look.tip.width * Wn / 2, f0 - t * 0.8, f0 + 0.6 * sink, c0, b0 + sink) -- sunk into the drape, no shared plane (H3)
	end
end

-- H7 / H2 (round 4): ornaments stand on the back where the pack would go (a row of back plates). A pack on the back beside
-- them hides them from the side and from behind, so the pack becomes two SADDLEBAGS hanging on the flanks with every part
-- of them under the back box's top: no camera above the horizon sees an ornament on the back through them, and nothing
-- crosses the back (no girth). Each bag: the bag (studs), a pocket low on its outer face, one on its rear face, the
-- bedroll rolled lengthwise along its outer top edge, two bands round it. The bags slide along the back box (nearest to
-- the pack's own place first) until no limb is in their way; else shorter (to 0.8), lower (to half), else none.
local function saddlebags(ctx, look, e)
	local s = ctx.scale or 1
	local sink, clear, F = 0.05 * s, 0.05 * s, 0.25 * s
	local W, L = e.h.X * 2, e.h.Z * 2
	local top = e.c.Y + e.h.Y
	local color = roleColor(ctx, look.color)
	local pocket = darker(color, look.pocket or 0.78)
	local cloth = roleColor(ctx, look.cloth)
	local strap = rgb(look.strap)
	local pw = look.width * W
	local pl = math.min(look.length * L, look.lengthMax * pw)
	local bt = math.max(F, look.bag * W) -- the bag's thickness off the flank
	local bd = math.max(0.4 * s, look.bedroll.thick * W * 0.5) -- a thinner bedroll than on a pack (half)
	local qw, qp = math.max(0.4 * s, look.bands.width * W * 0.5), math.max(0.06 * s, look.bands.proud * bd)
	local rt, st = math.max(F, look.rear.thickness * W * 0.5), math.max(F, look.side.thickness * W * 0.5)
	local ytop = top - clear - qp -- the bands round the bedroll stay under the back's top too
	local want = e.c.Z - e.h.Z + (look.start + look.finish) / 2 * L - pl / 2
	local limbs = {}
	for _, p in ctx.parts do
		if p.role ~= "detail" and isLimb(ctx, p.bone) then
			table.insert(limbs, { lo = p.c - p.h, hi = p.c + p.h })
		end
	end
	local step = 0.05 * s
	for _, hs in { 1, 0.75, 0.5 } do
		for _, ls in { 1, 0.9, 0.8 } do
			local bh, len = look.height * W * hs, pl * ls
			local ybot = ytop - bh
			local zmin = e.c.Z - e.h.Z
			local zmax = math.max(zmin, e.c.Z + e.h.Z - len)
			local spots = {}
			for k = -math.ceil(L / step) - 1, math.ceil(L / step) + 1 do
				table.insert(spots, math.clamp(want + k * step, zmin, zmax))
			end
			table.sort(spots, function(a, b)
				local da, db = math.abs(a - want), math.abs(b - want)
				if math.abs(da - db) < 1e-9 then
					return a < b -- of two equally near, the one nearer the head
				end
				return da < db
			end)
			for _, z0 in spots do
				local z1 = z0 + len
				local side = outerOver(ctx, e, z0, z1)
				local free = true
				for _, l in limbs do
					for _, sx in { 1, -1 } do
						local xa, xb = e.c.X + sx * (side - sink), e.c.X + sx * (side + bt + bd + qp)
						local lo = Vector3.new(math.min(xa, xb) - clear, ybot - clear, z0 - clear)
						local hi = Vector3.new(math.max(xa, xb) + clear, ytop + qp, z1 + rt + clear)
						if boxesOverlap(l, lo, hi, 0) then
							free = false
						end
					end
				end
				if free then
					local zc = (z0 + z1) / 2
					local function bx(a: number, b: number, y0: number, y1: number, za: number, zb: number, col: Color3, studs: boolean, name: string)
						block(ctx, e.part, Vector3.new(math.min(a, b), y0, za), Vector3.new(math.max(a, b), y1, zb), col, nil, studs, name)
					end
					for _, sx in { 1, -1 } do
						local xin, xout = e.c.X + sx * (side - sink), e.c.X + sx * (side + bt)
						bx(xin, xout, ybot, ytop, z0, z1, color, true, "MinerBag")
						local py1 = math.min(look.side.to, (bh - bd) / bh - 0.05) -- the outer pocket stays under the bedroll
						local sl = look.side.length * len
						bx(xout - sx * sink, xout + sx * st, ybot + look.side.from * bh, ybot + py1 * bh, zc - sl / 2, zc + sl / 2, pocket, false, "MinerPocket")
						local mx = (xin + xout) / 2
						bx(mx - look.rear.width * bt / 2, mx + look.rear.width * bt / 2, ybot + look.rear.from * bh, ybot + look.rear.to * bh, z1 - sink, z1 + rt, pocket, false, "MinerPocket")
						bx(xout - sx * sink, xout - sx * sink + sx * bd, ytop - bd - 0.02 * s, ytop - 0.02 * s, z0 + 0.02 * s, z1 - 0.02 * s, cloth, false, "MinerBedroll")
						for _, k in { 1, -1 } do
							local qz = zc + k * look.bands.at * len
							bx(xout - sx * 2 * sink, xout - sx * sink + sx * (bd + qp), ytop - bd - 0.02 * s - qp, ytop - 0.02 * s + qp, qz - qw / 2, qz + qw / 2, strap, false, "MinerBand")
						end
					end
					return
				end
			end
		end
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
	-- H7 / H2: an ornament on the back in the pack's footprint -> two saddlebags on the flanks instead
	for _, g in ornaments(ctx) do
		if not g.head and g.hi.Y > top + 0.02 * s and planOverlap({ g.lo.X, g.hi.X, g.lo.Z, g.hi.Z }, { x0 - 0.05 * s, x1 + 0.05 * s, z0 - 0.05 * s, z1 + 0.05 * s }, 0) then
			return saddlebags(ctx, look, e)
		end
	end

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
			block(ctx, e.part, Vector3.new(math.min(a, b), top + sd.from * H, zc - sl / 2), Vector3.new(math.max(a, b), top + sd.to * H, zc + sl / 2), pocket, "SmoothPlastic", false, "MinerPocket")
		end
	end
	local rr = look.rear
	local rt = math.max(0.25 * s, rr.thickness * W)
	if not minPiece or math.max(rr.width * pw, (rr.to - rr.from) * H) >= minPiece then
		block(ctx, e.part, Vector3.new(e.c.X - rr.width * pw / 2, top + rr.from * H, z1 - sink), Vector3.new(e.c.X + rr.width * pw / 2, top + rr.to * H, z1 + rt), pocket, "SmoothPlastic", false, "MinerPocket")
	end
	local br = look.bedroll
	local bl, bd = br.length * pw, math.max(0.4 * s, br.thick * W)
	block(ctx, e.part, Vector3.new(e.c.X - bl / 2, ptop - sink, zc - bd / 2), Vector3.new(e.c.X + bl / 2, ptop - sink + bd, zc + bd / 2), cloth, "SmoothPlastic", false, "MinerBedroll")
	local bn = look.bands
	local qw, qp = math.max(0.4 * s, bn.width * W), math.max(0.06 * s, bn.proud * bd)
	if not minPiece or bd + 2 * qp >= minPiece then
		for _, sx in { -1, 1 } do
			local qx = e.c.X + sx * bn.at * pw
			block(ctx, e.part, Vector3.new(qx - qw / 2, ptop + 0.02 * s, zc - bd / 2 - qp), Vector3.new(qx + qw / 2, ptop - sink + bd + qp, zc + bd / 2 + qp), strap, "SmoothPlastic", false, "MinerBand")
		end
	end
	local g = look.girth
	local gw, gt = math.max(0.4 * s, g.width * L), math.max(0.1 * s, g.thickness * W)
	local side = outerOver(ctx, e, zc - gw / 2, zc + gw / 2)
	block(ctx, e.part, Vector3.new(e.c.X - side - gt, top - g.down * e.h.Y * 2, zc - gw / 2), Vector3.new(e.c.X + side + gt, top + 0.07 * s, zc + gw / 2), strap, "SmoothPlastic", false, "MinerGirth")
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
--  * Round 4 (H7): the pack no longer swallows ornaments: with an ornament on the back in its footprint (the T-Rex's
--    plates and their glowing tips) it becomes two saddlebags on the flanks, wholly under the back's top.
--  * The sight lines (sights(), once per animal on ctx.sights) cost a few thousand ray tests per hat tried; on a big
--    model with many ornaments the search may want a cap on the places tried (not measured in Studio).
--  * ctx.rootCF must be the Root part's CFrame (cornersOf already needs it).
--  * GameConfig has no outfit ids: like VariantConfig.Proposed, this is a look only.
--  * Not covered: an upright neck built from straight boxes (a giraffe) gets the collar round the front of its trunk,
--    not round its neck; an animal with no head bone uses Addons.anchor's fallback and was not tried.

return OUTFITS
