# Fix spec: Blossom Valley and Crystal Falls (Phase 3, stage 2), v002

Date: 2026-12-01. For the world session (`PHASE3_PLAN.md`, stage 2). Status: **spec only**. Nothing in the repo or in Studio was changed to write it. This version applies the critique `fix_b01_b02_spec_critique_v001.md` to `fix_b01_b02_spec_v001.md`. Section 15 lists what changed.

Scope: the CP2 fix list P1 to P10 for biomes 1 and 2, as Max decided on 2026-12-01. The surface hub is out of scope. Every build change stays in the world session's files: `Biome01`, `Biome02`, `BiomeBuild`, `SharedBuild`, and the `Tile`, `Shared`, `B01` and `B02` blocks of `WorldConfig`. Nothing here touches `Art`, `HubBuild`, `HubTests` or the Hub block. Two items need the bible (`bible_data_v002.json` → `bible_build.py`), so they wait for Max: the cap colour (section 5.4) and the cross-section, if the lower terrace drops (section 8).

Labels: **Computed** (Python on the code's own formulas; scripts in the scratchpad folder `p3v2`, built on the critique's camera model `critique/geom.py` and on `p3spec`), **Measured** (from CP2 files), **Seen** (I looked at the CP2 picture), **Doc** (stated in a file).

Line anchors:
- `Biome01`, `Biome02`, `BiomeBuild`, `SharedBuild`, `Art` and `Kit` are unchanged since 2026-11-30, so their line numbers are firm.
- `WorldConfig` is edited by two sessions. Its numbers below are as read at 17:20 on 2026-12-01 (file saved 17:06). In the B01, B02 and Shared blocks they are 14 higher than v001's. Find each block by its key (for example `Config.B01.lead`), not by the number.
- Shot numbers (#21 and so on) are the CP2 shot indices in `shots.json` (`Dev.actions.cp2shot(n)`).

---

## 0. In short

| # | Change | Main numbers (Computed) |
|---|---|---|
| P1 | Floors: done in stage 1. Crystal Falls' floor is under the near-black line. If the render reads black, two floor options go to Max (no ambient raise). | `#293836` luminance 0.036; darker squares 0.020 |
| P2 | The Great Blossom Tree: a trunk and five rounded clumps. Only the centre dome rises into the top floor's view. The side lobes hang lower, the mid clump sits above the middle floor's eye, and a glow is set in the ceiling in front of the dome. | Top floor: one dome 19.8° × 7.7°, 2.6:1 (CP2: 42.8° × 7.7°, 5.6:1). Middle floor: a three-lobed crown 41.5° × 19.0°. Bottom floor: the low clump 19.0° × 7.8°. |
| P3 | First sight from the top floor: one identity piece per look. | N landing. E pagoda lantern 10.5° × 11.2°. S the dome. W mill lantern 9.2° × 6.6° and the sluice spring 7.3° × 6.1°. Crystal Falls: the crown's band sits above the eye, its points hang below it (5.4° each). |
| P5 | Blossom Valley's value ladder: the hero is the lightest large mass, with a value step against everything behind it. | Dome faces 0.15-0.23 above the haze and ceiling. Ceiling 0.878 → 0.746. Haze 0.64-0.77. |
| P6 | Five places per biome. Story groups 31 → 15 (B01) and 36 → 17 (B02). Three tall balconies, three low ones. Far mountains in three ranges. | B01 groups −424 parts, B02 −689. Overlap check: 0 pairs. |
| P7 | Ceilings. B01: per place one big lantern of its own shape (pagoda, moon, mill), two one-layer blossom puffs, two paper lanterns. B02: rock stalactites and all-pastel crystal clusters with small glowing tips. | B01 ceiling 115 → 85 parts; B02 106 → 57 |
| P8 | Close view: option A (Blossom Valley's lower terrace +12 → +8, low lip gardens) or option B (keep +12, tall lip gardens). Max decides. | A adds 3.9% of #50's frame of Blossom Valley to Crystal Falls' first sight (18.3% → 22.2%) |
| P9 | Both Neon rings: a 1-stud glow stripe at x0.5; the lowest stripe built as an exact band; the six corners beside the name plates closed. | B01 +70 parts, B02 +70 |
| P4 | Plates: Crystal Falls mid-dark (56,104,110) with light text; Blossom Valley's dark plate lifted to (124,66,92). A next-biome marker per band, its glow scale set per biome. | Text contrast 5.8:1 and 6.7:1 |
| P10 | Falls streaks, particle jitter, square paper windows with 1-stud bars, lit alcoves, gate tiles and bars, an overshot mill wheel at 22 with water, flat dragonfly wings, lighter geode, rose → peach, near-black fixes. | |

Budget (section 14): Blossom Valley about 1,507 parts, 1,876 instances, 5 lights, 17 emitters. Crystal Falls about 1,822 parts, 2,229 instances, 5 lights, 18 emitters. Both are far under the phone budget (10,000 instances, 12 lights, 40 emitters).

Max decides (section 12): option A or B for the lower terrace, the cap colour, an optional raised pagoda, and Crystal Falls' floor (only if the render reads black).

---

## 1. Geometry this spec uses (Computed)

**Band coordinates.** Heights are studs above the band's bottom ("band y"), as the `B01` and `B02` headers say. Ceiling 120; trim ring 120-128.

| | Blossom Valley | Crystal Falls |
|---|---|---|
| Band bottom (world y) | -144 | -272 |
| Top / middle / bottom test floor (band) | 104 / 60 / 4 | 104 / 60 / 4 |
| Default camera above the floor | 7.74 (head 4.5) | 7.74 (head 4.5) |
| Terraces (floor, rings) | T1 12 (option A: 8), 64-96; T2 36, 96-128; T3 88, 128-160 | T1 8, 64-128; shelf 64, 128-160 |

**What the floor hides.** Studs below the floor's top at which the floor's edge cuts the view, by ring. Camera = the default camera on the look axis; Head = the `BandTests` eye at the pit centre.

| Ring | 66 | 70 | 78 | 86 | 96 | 104 | 112 | 128 | 140 | 160 |
|---|---|---|---|---|---|---|---|---|---|---|
| Camera | 0.2 | 0.6 | 1.4 | 2.2 | 3.3 | 4.1 | 4.9 | 6.5 | 7.7 | 9.8 |
| Head | 0.1 | 0.4 | 1.0 | 1.5 | 2.2 | 2.8 | 3.4 | 4.5 | 5.3 | 6.8 |

So from the top floor (band 104) a piece at ring 70 is seen above band 103.4, and one at ring 160 above band 94.2.

**How sizes are measured.**
- Silhouettes use the critique's camera model (`Shots.player`: camera 12.07 behind the head and 3.24 above it, level look pitched -3.56°, 70° vertical field). Every face of every box is sampled, and the floor disc hides what lies below its edge. Widths are true azimuth. (The saved `critique/geom.py` multiplies the azimuth by the frame's aspect, so its printed widths are too wide. The critique's own text values are right; mine agree with them.)
- Pixels are for the 753-px desktop frame and the 375-px phone frame.
- "Seen %" is the `BandTests.views` share: pit-facing faces with an `Element`, in line of sight from the head at the pit centre, with only the shell and the floor block blocking rays. It counts area, not the read, so it is reported but is no longer a pass mark.
- The vault's landmark rule: 3-5° where it is needed; under 2° is a speck on a phone.

---

## 2. P1. Dig floors: done in stage 1; follow-ups

**Answers:** R5:120, R5:126, AD lines 12/13, PA 36, Sk 54/56, R2:40; critique S10, S18.

**Already done today (Doc, read 15:44-15:48):**

| What | Where | Value |
|---|---|---|
| Palettes | `BiomePalette.luau` L15-16 (B01), L31-32 (B02); bible L82, L147 | B01 digBase (121,98,102) `#796266`, alternate (103,83,87); B02 (41,56,54) `#293836`, alternate (30,41,40) |
| Finer squares | `WorldConfig` `Config.Tile.digSquare = 2` (L407) | 2-stud squares; a 4-stud dig cell holds 2 × 2 |
| Test floor | `Shots.luau` L44-76 | Round disc with the tile at period 4 on the world grid, plus `TestFloorEdge`, a 24-sided ring from 62.25 to 63.98, sunk 0.05 under the disc's top, filling the corners |

The edge ring is untextured and shows only in the 24 corner crescents (0.23 studs wide mid-side, 0.78 at a corner). It reads as a thin plain rim. No rebuild is needed.

**Follow-ups:**
1. **Crystal Falls' floor is under the near-black line.** `#293836` has luminance 0.036. Its darker squares are 0.020 under the strong tile (0.027 under the soft tile). Max decided the colour; the stage-1 render (#50, #66, #71) shows whether it reads black. If it does, **do not raise** `BiomeAmbience.presets.CrystalFalls.Ambient`: (170,186,204) would lift every wall and wear away "dark but tinted" (PA line 31). Put two floor options to Max instead:
   - keep `#293836` and accept a near-black floor (dug sides then need a light on the player: scripting handoff);
   - a floor lighter than the wall, such as `#5A706E` (90,112,110): luminance 0.149, 0.106 from the wall in Oklab (palette rule 3 passes), darker squares at x0.74 luminance 0.080.
2. **Crystal Falls' tiled darker squares** (critique S18). Under the strong tile the darker squares of `rockFoot` (0.044), the ceiling (0.048) and the cliff (`second`, 0.045) stay under 0.07. Sample them in the same render and report them beside the floor.
3. **The plug of the partly dug test** (`BandTests.plug`, L90) is still plain digBase with no tile. It shows only from inside the hole (#75, #76, #99). Leave it.
4. **For the scripting handoff:** a real dig block carries the biome's overlay on its top face at `StudsPerTile = 2 × Tile.digSquare = 4`, offsets 0. One image per 4-stud cell then lands on the world grid by itself. The block colour is digBase; the darker squares come from the overlay. (`Swatch.paletteWalls` L353-360 still alternates base and alternate per block, the old look.)

**Views:** #21 #50 #42 #71 #94 #97, plus #33 #66 #95 #98 #82 #86. **Parts:** 0 in the biomes.

---

## 3. P2. Blossom Valley's lead tree as rounded blocky clumps (decision 4)

**Answers:** R4:93 and R4:94 (first sight: a flat bar), R4:96 (camera jammed under flat planes), R5:117 (bottom floor sees a trunk and two plates), R4:100 (the hero's pink shared with the ceiling), AD lines 7 and 14 ("a recognisable cherry silhouette with a trunk and 3 distinct canopy blobs; add a backlight glow"); critique M1, M3, S2.

**Kept (decision 4):** angle 190, out 86, terrace 1, the top just under the ceiling (the CP2 tuft top was band 116.6; the new dome top is band 116, 4 under the ceiling).

### 3.1 Design (2-stud grid; heights in band y)

The tree's frame is `Kit.frame(cfg, 190, 86, band bottom)`: x along the ring (clockwise), z towards the pit. Nothing comes nearer the axis than ring 70 (z ≤ 16).

| Piece | Along x | Band y | z (to pit) | Width × depth | Layers (bottom first) | Parts |
|---|---|---|---|---|---|---|
| Root | 0 | T1 floor, 4 tall (8 with option A, 12 with B) | 0 | 16 × 16 | trunkB | 1 |
| Trunk | 0 | T1 floor to 102 | 0 | 10 × 10, 8-stud segments, trunkA / trunkB | | 12 |
| Low clump | -15 | 38-48 | 0 | 30 × 24 | L10 | 8 |
| Mid clump | +13 | 76-84 | +2 | 24 × 20 | L8 | 8 |
| Dome, left lobe | -22 | 88-98 | 0 | 22 × 28 | L10 | 8 |
| Dome, centre lobe | 0 | 102-116 | 0 | 30 × 32 | L14 | 10 |
| Dome, right lobe | +22 | 90-100 | -1 | 22 × 26 | L10 | 8 |
| Branches (4) | -11 / +10 / -13 / +13 | 34-38 / 72-76 / 84-88 / 86-90 | 0 | lengths 12 / 10 / 16 / 16, 4 × 4 | trunkB | 4 |
| Paper lanterns (5) | see config | under the centre lobe (2), the left lobe, the mid clump, the low clump | | body 4 × 4 × 4 | `paperLantern` | 25 |
| Sky glow | ring 76 | 119-120 (set into the ceiling) | | slabs 36 × 8 and 28 × 12 | Neon `skyGlow` | 2 |

Total 86 parts (CP2: 69).

Each clump layer is two crossed slabs with cut corners, so it reads round from every side and stepped from the side:
- L8: under (inset 3, 2 tall), body (0, 2), light (2, 2), top (5, 2); cut 3.
- L10: under (4, 2), body (0, 4), light (2, 2), top (6, 2); cut 4.
- L14: under (4, 2), body (0, 6, cut 5), light (2, 2, cut 5), light (5, 2), top (9, 2, cut 3).

Colours: under = `leadUnder`, body = `leadBody`, light = `leadLight`, top = `leadTop` (section 5). Light tops, darker undersides, and a pink no other part uses. The three dome lobes span 66 studs along the ring (−33 to +33); the centre lobe is 30 wide.

Every branch runs from the trunk's face (x = ±5) to under its clump's lowest layer, so nothing floats. Every lantern cord starts inside its clump's lowest layer.

**Why the side lobes hang at 88 and 90 (critique M1).** v001 put the lobes at band 102-114 beside the centre lobe. From the top floor that made a 39.8° × 8.0° band on the horizon: the same 5:1 bar as CP2's crown (42.8° × 7.7°). The critique asked for the lobes at 92 and 94. At 94 the right lobe's top (104) is still above the floor's sightline at its ring, so from the top floor it shows as a 2.0°-tall sliver (11 px on a phone) along the floor line on both sides of the dome. At 88 and 90 (tops 98 and 100) nothing of the side lobes shows from the top floor, and the middle floor sees a taller crown (41.5° × 19.0° against 41.5° × 17.2°).

**Why the mid clump sits at 76-84 (critique S2).** At 64-72 it straddled the middle floor's camera (band 67.74): its front face spanned −2.5° to +2.8° and its 24-wide body was seen exactly side-on, as a bar. At 76-84 it is seen from below at +5.4° to +10.6°, so its underside and steps show.

**Sky glow (critique M3).** v001's backlight at ring 114 sat behind the dome. Ray tests from each camera through the new tree's boxes give:

| Glow | Top floor | Middle level | Middle raised (#30) | Bottom raised (#38) |
|---|---|---|---|---|
| v001: ring 114, three slabs | 100% | 0% | 0% | 2% |
| v002: ring 76 (rings 70-82), two slabs | 100% | 100% | 100% | 79% |

From the top floor it is a thin warm line 0.7° above the dome (4 px on a phone). From below it is a lit patch of ceiling over the tree's front. Neon roughly doubles `skyGlow` (120,110,86) to about (240,220,172), L 0.90: under clipping and under the dome's light layers. **It needs a Neon chart row before adoption** (`render_check_v001.md` L106: any new glow colour needs one).

The real light `LeadLight` moves to band 96, 8 studs in front of the trunk (range 40, brightness 1.0). It lights the dome's underside and the lobes round it. It touches no part: the centre lanterns hang at along −6 and +7, the lobes start at along ±11.

### 3.2 What each floor sees (Computed)

| From | What shows | Size |
|---|---|---|
| Top floor, S level (#21) | the centre lobe only, above band 103.4 | **19.8° × 7.7°** (106 × 41 px on a phone), 2.6:1, top edge stepped over 3.4° |
| Top floor, S raised | the centre lobe | 22.5° × 9.7° |
| Middle floor, S level | the three lobes as one crown; the mid clump below it | crown 41.5° × 19.0° (2.2:1); mid clump 15.2° × 5.4°, seen from below |
| Middle floor, S raised (#30) | the whole canopy | 40.0° × 21.7° |
| Bottom floor, S level | trunk from the terrace; the low clump 34-44 above the floor | low clump 19.0° × 7.8° (102 × 42 px on a phone) |
| Bottom floor, S raised (#38) | the whole canopy | 32.0° × 34.5° |

The numbers are the same with option B (+12): every clump is placed in band y.

`BandTests` shares (Computed, my model; the trunk, root and branches carry `Element = "leadTrunk"`, the clumps `Element = "lead"`):

| | Top | Middle | Bottom |
|---|---|---|---|
| CP2 (trunk + crowns, one element) | 19.5% | 69.1% | 99.5% |
| v002, canopy (`lead`) | 29% | 76% | 100% |
| v002, trunk counted in (the CP2 definition) | 19% | 64% | 100% |

The top-floor share falls from v001's 58% because the side lobes are hidden on purpose. `BandTests` does not let decor block rays, so faces inside a clump count too; the share does not measure the read. Report both numbers on the re-shoot.

**Acceptance (replaces "lead ≥ 50% from the top floor").** A capture check on #21: one dome, 3:1 or narrower, that differs from the band behind it by ΔL ≥ 0.15. Sample the dome's faces and the haze or ceiling just beside them with the `render_check_v001` method. Model values (section 5.1): body against haze2 +0.154 and haze3 +0.198; light against haze1 +0.161; top against haze1 +0.202 and the ceiling +0.227. Computed aspect: 2.6:1.

### 3.3 Config: replaces `Config.B01.lead` (WorldConfig L1082-1101)

```lua
	-- the Great Blossom Tree (decision 4, 2026-12-01): a trunk from the lower terrace and five rounded clumps. Only the
	-- centre dome rises into the top floor's view (one dome, not a bar); the side lobes hang lower, so the middle floor
	-- sees a three-lobed crown; the low clump is what the bottom floor sees. Heights are studs above the BAND's bottom.
	lead = {
		angle = 190, out = 86, terrace = 1,
		trunk = Vector3.new(10, 8, 10), -- one trunk segment; segments alternate two browns from the terrace up to trunkTop
		trunkTop = 102, -- the centre dome's underside
		rootFlare = Vector3.new(16, 4, 16),
		branch = 4, -- a branch's thickness
		branches = { { -11, 34, 12, 0 }, { 10, 72, 10, 0 }, { -13, 84, 16, 0 }, { 13, 86, 16, 0 } }, -- { along, bottom, length, towards the pit }: each from the trunk's face to under its clump
		layers = { -- a clump's layers, bottom first: { inset, height, corner cut, colour key }
			L8 = { { 3, 2, 3, "leadUnder" }, { 0, 2, 3, "leadBody" }, { 2, 2, 3, "leadLight" }, { 5, 2, 3, "leadTop" } },
			L10 = { { 4, 2, 4, "leadUnder" }, { 0, 4, 4, "leadBody" }, { 2, 2, 4, "leadLight" }, { 6, 2, 4, "leadTop" } },
			L14 = { { 4, 2, 4, "leadUnder" }, { 0, 6, 5, "leadBody" }, { 2, 2, 5, "leadLight" }, { 5, 2, 4, "leadLight" }, { 9, 2, 3, "leadTop" } },
		},
		clumps = { -- { name, along, bottom, towards the pit, width along the ring, depth across it, layers }; none nearer the axis than ring 70
			{ "LowClump", -15, 38, 0, 30, 24, "L10" },
			{ "MidClump", 13, 76, 2, 24, 20, "L8" }, -- above the middle floor's eye (67.74), so it is seen from below, not side-on
			{ "DomeLeft", -22, 88, 0, 22, 28, "L10" }, -- the side lobes stay under the top floor's sightline
			{ "DomeCentre", 0, 102, 0, 30, 32, "L14" },
			{ "DomeRight", 22, 90, -1, 22, 26, "L10" },
		},
		lanterns = { -- { clump, along, towards the pit, cord }: paper lanterns, each cord inside its clump's lowest layer
			{ "DomeCentre", -6, 10, 6 }, { "DomeCentre", 7, 9, 10 }, { "DomeLeft", -22, 6, 4 }, { "MidClump", 14, 6, 4 }, { "LowClump", -20, 4, 4 },
		},
		skyGlow = { ring = 76, thickness = 1, slabs = { { 36, 8 }, { 28, 12 } } }, -- a glow set into the ceiling in front of the dome's top (rings 70-82)
		light = { range = 40, brightness = 1, at = 96, out = 8 }, -- band y, studs in front of the trunk
	},
```

### 3.4 Code: replaces `lead()` (Biome01 L51-89)

```lua
-- A rounded blocky clump: stacked layers, each two crossed slabs with cut corners, so it reads round from every side
-- and stepped from the side. Every slab is part of the lead (Element "lead", Foliage).
local function clump(m: Model, base: CFrame, c: any, layers: { any }, C: any)
	local name: string, x: number, y: number, z: number, width: number, depth: number = c[1], c[2], c[3], c[4], c[5], c[6]
	for i, layer in layers do
		local inset: number, h: number, cut: number, key: string = layer[1], layer[2], layer[3], layer[4]
		local w, d = width - inset * 2, depth - inset * 2
		for s, size in { Vector3.new(w, h, d - cut * 2), Vector3.new(w - cut * 2, h, d) } do
			local p = Kit.box(m, `{name}{i}{if s == 1 then "A" else "B"}`, size, base * CFrame.new(x, y + h / 2, z), { color = C[key] })
			p:SetAttribute("Element", "lead")
			p:SetAttribute("Foliage", true)
		end
		y += h
	end
end

local function lead(cfg: any, B: any, ctx: any, parent: Instance)
	local T, C, L = B.lead, ctx.colors, ctx.L
	local foot = L.terraces[T.terrace].floor - L.bottom -- the terrace's floor in band y (8 with option A, 12 with B)
	local m = Art.model("GreatBlossomTree", "lead_great_blossom_tree", B.name)
	m:SetAttribute("Landmark", "lead")
	local base = Kit.frame(cfg, T.angle, T.out, L.bottom) -- heights below are band y
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		local p = Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
		p:SetAttribute("Element", "leadTrunk") -- measured apart from the canopy (BandTests)
		return p
	end
	box("Root", T.rootFlare, 0, foot, 0, { color = C.trunkB })
	local seg, k = T.trunk, 0
	while foot + k * seg.Y < T.trunkTop do
		local y = foot + k * seg.Y
		box("Trunk", Vector3.new(seg.X, math.min(seg.Y, T.trunkTop - y), seg.Z), 0, y, 0, { color = if k % 2 == 0 then C.trunkA else C.trunkB })
		k += 1
	end
	for _, b in T.branches do
		box("Branch", Vector3.new(b[3], T.branch, T.branch), b[1], b[2], b[4], { color = C.trunkB })
	end
	local byName = {}
	for _, c in T.clumps do
		clump(m, base, c, T.layers[c[7]], C)
		byName[c[1]] = c
	end
	for _, l in T.lanterns do
		paperLantern(m, base * CFrame.new(l[2], byName[l[1]][3], l[3]), l[4], B.lanterns, C)
	end
	-- a warm glow set into the ceiling in front of the dome's top, seen from every floor's raised view (critique M3)
	local G = T.skyGlow
	for _, s in G.slabs do
		Kit.box(m, "SkyGlow", Vector3.new(s[1], G.thickness, s[2]), Kit.frame(cfg, T.angle, G.ring, L.ceiling - G.thickness / 2), { color = C.skyGlow, material = Enum.Material.Neon })
	end
	Art.pivotBottom(m, Kit.frame(cfg, T.angle, T.out, L.terraces[T.terrace].floor))
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, T.light.out), T.light, C.glow, C.glowNeon).Name = "LeadLight"
end
```

The `paperLantern` helper (L23-31) stays; its sizes change with `B01.lanterns` (section 7.1). The model's lowest part is the root on the terrace, so the floating audit holds. The Blender export of the old lead (`art/world/blender/export/*.json`) goes stale.

**Views:** #21 #30 #38 #84 (council), plus #22 #29 #37 #41 #45 #83 #93. **Parts:** 69 → 86 (+17). Lights 1 (moved). Emitters 0.

---

## 4. P3. First sight from the top floor (both biomes)

**Answers:** R4:93, R4:94, R4:99 (B01's four top views interchangeable), R3:60, R3:63, R3:64, R3:65 (B02's four top views near copies), Sk line 55, `CP2_REPORT.md` L114-117; critique M7, S1, S6.

**The limit (Computed).** From the top floor everything visible lies between the floor's sightline and the ceiling: at most about 15% of the frame. Sk's "30 to 50% of frame height" cannot happen there without a camera change. So each look gets one identity piece inside the strip: big, light or glowing, and shaped, 4-16 studs under the ceiling at rings 64-90. The heroes on terrace 2 (pagoda top band 92, gate 83.6, mill 71) sit under the horizon (band 99-101 at their rings). Raising them is a Max item (section 12.4).

### 4.1 Blossom Valley: one piece per look

| Look | Identity piece | Where | Size from the top floor (Computed) |
|---|---|---|---|
| N | the landing (deck, rails, lamp) | as built | deck and rails 2.4° tall, 22° wide |
| E | **the pagoda lantern** (Pagoda Hill cluster); the moon lantern 47° to its right | 70°, ring 78, 1-16 under the ceiling | 10.5° × 11.2° (56 × 60 px on a phone); its body 5.4° × 5.4° |
| S | **the dome** (P2) | 190, rings 70-102 | 19.8° × 7.7° |
| W | **the mill lantern** (Mill Falls cluster) and **the sluice spring** on the 290 fall | 272, ring 80; 290, ring 158.4 | lantern 9.2° × 6.6°; spring 7.3° × 6.1° (39 × 33 px on a phone) |

Each look now has its own shape: a deck; a square roofed lantern; a round dome; a square cage lantern beside a framed fall. The moon lantern (125°) is in two looks: 30° right of centre in E, and at the frame's left edge (48°) in S.

**The sluice spring (W; critique M7.3).** The mill's fall at 290 starts high on the backdrop. A 14-wide sheet (v001: 10) runs between two 2 × 24 × 2 posts under an 18 × 4 × 3 lip, all in `woodDark`: a wooden sluice for the mill. The sheet (`fall`, L 0.872) sits 0.10 above haze1 behind it and 0.44 above the posts. Width from the W look 6.1° (v001: 4.7°).

Why `woodDark` and not the critique's `stoneDark`: stoneDark (172,146,150) has L 0.685, within ±0.045 of the three haze bands behind the posts (haze2 0.730, haze3 0.686, haze4 0.640), so the frame would vanish into the backdrop. woodDark (112,68,62) has L 0.436 (luminance 0.079): 0.20-0.34 under those bands, so the frame reads.

Config, added to `Config.B01.fall` (L1158-1175):

```lua
		high = { angles = { 290 }, top = 112, width = 14, spring = Vector3.new(18, 4, 3), springFoam = Vector3.new(14, 1.4, 2.4), post = Vector3.new(2, 24, 2) }, -- the mill's fall leaves a wooden sluice high on the backdrop (first sight, W)
```

Code, in `falls()` (Biome01 L205-242), after the `FoamLow` box (L224):

```lua
		-- the mill's fall leaves a wooden sluice high on the backdrop: a lip on two posts with the sheet between them,
		-- down to the balcony and across it to the source (first sight, W; critique M7.3)
		local H = F.high
		if H and table.find(H.angles, angle) then
			local wall, yTop = B.backdrop.ring, L.bottom + H.top
			Kit.box(m, "SpringHigh", H.spring, at(wall - H.spring.Z / 2, yTop + H.spring.Y / 2), { color = C.woodDark })
			for _, sx in { -1, 1 } do
				Kit.box(m, "SluicePost", H.post, at(wall - H.post.Z / 2, back.floor + H.post.Y / 2, sx * (H.width / 2 + H.post.X / 2)), { color = C.woodDark })
			end
			Kit.box(m, "SpringFoamHigh", H.springFoam, at(wall - H.spring.Z - H.springFoam.Z / 2, yTop - H.springFoam.Y / 2), { color = C.foam })
			Kit.box(m, "SheetHigh", Vector3.new(H.width, yTop - back.floor, F.sheet), at(wall - F.sheet / 2, (yTop + back.floor) / 2), { color = C.fall }):SetAttribute("Element", "flow")
			for _, along in F.streaks do
				Kit.box(m, "Streak", Vector3.new(F.streak.X, yTop - back.floor, F.streak.Z), at(wall - F.sheet - F.streak.Z / 2, (yTop + back.floor) / 2, along), { color = C.foam })
			end
			local highFoot = Kit.box(m, "FoamHighFoot", F.foam, at(wall - F.sheet - F.foam.Z / 2, back.floor + F.foam.Y / 2), { color = C.foam })
			local streamFrom = lipBack + F.source.Z
			Kit.box(m, "StreamHigh", Vector3.new(F.width, F.stream, wall - F.sheet - streamFrom), at((wall - F.sheet + streamFrom) / 2, back.floor + F.stream / 2), { color = C.water })
			local plate = Kit.box(m, "DropSource", Vector3.new(H.width - F.dropInset, F.dropPlate, F.sheet), at(wall - F.sheet - F.dropPlate, yTop - F.dropPlate / 2), { color = C.foam, transparency = 1 })
			local d = table.clone(F.drops)
			local speed = (d.speed[1] + d.speed[2]) / 2
			d.lifetime = { (yTop - back.floor) / speed * 0.85, (yTop - back.floor) / speed }
			emitter(plate, B.texture.square, d, "Bottom", C.foam, C.fall, "Drops")
			emitter(highFoot, B.texture.smoke, F.mist, "Top", C.foam, C.foam, "Mist")
		end
```

The foam (12 wide) fits between the posts (inner faces at ±7). The sluice is clear of the far ranges at 262 (253-271°) and 278 (274-282°), and of the Balcony group at 262 (257-271°). At 290° the backdrop's face lies 0.6 studs behind the sluice (290 is 5° off a side's middle, like the CP2 falls at 235 and 290); the gap is edge-on from the pit. **Parts +10** (lip, 2 posts, foam, sheet, 2 streaks, foot foam, stream, drop plate), **emitters +2**.

### 4.2 Crystal Falls: one piece per look

| Look | Identity piece | Size from the top floor (Computed) |
|---|---|---|
| N | Pillar 30 with a **light lilac top**; the Organ stalactite cluster over the organ (326); the NorthFalls crystal cluster over the 45 spring | pillar top 10.1° tall; stalactites 9.9°; crystal cluster 5.0° × 5.8° |
| E | Pillar 112, light aqua top; Geode Hall's top; the Geode stalactites (100) | pillar 9.9°; geode 3.5° |
| S | **The Glimmer Crown**, its band above the eye, its points below; pillar 214, light peach top | band and rims 23.6° × 4.2°; each first point 5.4° tall (v001: 3.1°) |
| W | Twin Falls Arch keystone; pillar 287, light ice top; the ArchFall crystal cluster over the arch's spring | arch 6.7°; pillar 9.9° |

**Glimmer Crown (critique S1, S6).** At CP2 the band hung 7-15 under the ceiling, across the eye line, and its points hung below the floor's sightline: a box with lights (R3:63, "a bus or a TV"). Now:
- The chains are 3 long. The band is 5 tall at 3-8 under the ceiling (band y 112-117): wholly above the top floor's eye (8.26 under). Its pale rims sit at 2-3 and 8-9 under.
- The points are 6 × 10 × 6 (9-19 under) and 4 × 6 × 4, with a 2-stud glowing tip. From the top floor the first point of each corner shows 9 of its 10 studs below the band.
- The jewels are 3 × 3 × 1 diamonds (4.24 tall), which fit the 5-stud band.
- So the outline is a thin band with eight teeth, an upside-down crown: vertical shapes lead it.
- Each chain hangs from a 6 × 1 × 6 pale anchor plate on the ceiling. No halo: a 48-stud pale plate on the dark ceiling (about 1,900 studs² at L 0.93) would read as a light blob from below (R5:130).

| `Config.B02.lead` key (L1386-1430) | CP2 | v002 |
|---|---|---|
| `chain` (L1388) | 7 | 3 |
| `chainLinks` (L1392) | 2 | 0 (no room for a link on a 3-stud chain under its anchor plate) |
| `bandHeight` (L1396) | 8 | 5 |
| `jewel` (L1400) | (4, 4, 1.2) | (3, 3, 1) |
| `crest` (L1401) | `{ height = 4, side = 2.6, tip = 1.6 }` | removed (no room over the band) |
| `point` (L1402) | (5, 7, 5), (3.4, 5, 3.4) | (6, 10, 6), (4, 6, 4) |
| `pointTip` (L1403) | 2.2 | 2 |
| `anchor` (new) | | `Vector3.new(6, 1, 6)` |
| `strands` (L1406-1411) | | unchanged ends; the band's bottom rises from 15 to 8 under, so the strands gain 11 crystals and 11 beads |

Seen from the top floor (Computed, `BandTests` model): **59%** (CP2 56%, measured 57%; v001 64%). The share fell because the band is smaller; the outline improved (first points 3.1° → 5.4° tall). The first crystal of every strand hangs at 9-14 under, between the points.

**Code, Biome02 `lead()` (L178-262):**
- In the chain loop (L189-195), before the chain box:

```lua
		hang("Anchor", T.anchor, x, 0, z, { color = C.crownRim }, T.chainTurn + k * 120) -- a pale plate where each chain meets the ceiling (critique S6)
```

- Wrap the crest loop (L223-230) in `if T.crest then ... end`.
- The beam, the light (`-bandBottom - light.below`), the hub, the spokes and the jewels follow the band by themselves.

**Pillar tops.** `pillars()` (Biome02 L126-157):
- L140 makes the top segment dark. New: `{ color = if (P.segments - k) % 2 == 0 then light else dark }`, so the top segment is the light pastel and the foot dark.
- `pillar.glints` (L1378) `{ 20, 48, 76, 100 }` → `{ 20, 48, 76, 104 }`: the top glint moves to 8 under the ceiling, inside the strip.
- The leaf collar (L153; `pillar.collar` 16 × 3 × 16, L1380) becomes a rock root with three crystals (section 7.2).

**Views:** #21 #50 (council), plus #17 #19 #23 #46 #48 #52 #82 #86 and the raised #51. **Parts:** B01 +10 (sluice spring); B02 crown −6 links, +3 anchors, −8 crests and tips, +22 strand crystals and beads = **+11**.

---

## 5. P5. Blossom Valley's value ladder (config only)

**Answers:** AD lines 10 and 14 ("darken or cool the walls and ceiling by 2-3 value steps"), PA line 30, R5:116, R4:100, R4:101, map finding 0.3; critique M2, M9, S11.

**Rule applied:** the hero's faces are the lightest large masses and sit at least 0.15 above whatever is behind them. Ceiling, backdrop, kit blossoms and buildings sit at least 0.04 under the hero's body. The hero's underside holds the strongest pink. Nothing is near-black (luminance ≥ 0.07).

### 5.1 The ladder (Oklab L, Computed)

leadTop 0.973 > leadLight 0.932 > (the dome as the top floor sees it, area-weighted, 0.915) > moon 0.913 > paper 0.888 > leadBody 0.884 > blossomC 0.840 > wall 0.835 > cloud 0.832 > blossomA 0.820 > stone 0.816 > cliff (palette) 0.795 > trimMid 0.793 > haze1 0.771 > ceiling 0.746 > blossomB 0.743 > haze2 0.730 > leadUnder 0.702 > haze3 0.686 > stoneDark 0.685 > haze4 0.640 > far2 0.590 > far1 0.541 > digBase 0.520 > trunkA 0.474 > plate 0.459 > woodDark 0.436 > roof 0.429 > trunkB 0.420.

- The cap (palette, 0.890) is above leadBody: section 5.4.
- Small whites stay lighter (foam 0.988, the falls' foam pieces): they are small.
- Chroma: leadUnder 0.115 is the strongest pink after the accent (small pops only). Kit blossoms 0.042-0.063; haze 0.036-0.048; ceiling 0.028.

**Against the background.** The critique's table (M2), recomputed with these colours:

| Dome face | L | Band behind it from the top floor | L | ΔL |
|---|---|---|---|---|
| leadBody | 0.884 | haze2 / haze3 | 0.730 / 0.686 | +0.154 / +0.198 |
| leadLight | 0.932 | haze1 / haze2 | 0.771 / 0.730 | +0.161 / +0.202 |
| leadTop | 0.973 | haze1 / ceiling | 0.771 / 0.746 | +0.202 / +0.227 |

CP2: the crown (0.794) against back2 (0.921), a step of −0.13. v001: +0.02 to +0.10.

### 5.2 Changes in `Config.B01.colors` (L992-1023)

| Key | Line | Old | New | L old → new | Why |
|---|---|---|---|---|---|
| `ceiling` | 993 | (236,208,196) | (186,166,178) | 0.878 → 0.746, hue 45 → 341 | darker and cooler; under haze1 and the hero. The ceiling puffs (blossomA 0.820) read against it at +0.074. Darker squares (soft tile) 0.662. |
| `plate` | 995 | (86,44,66) | (124,66,92) | luminance 0.042 → 0.090 | over the near-black line; a dark plate stays (section 10) |
| `plateText` | 996 | (255,241,207) | unchanged | | contrast 6.7:1 |
| `blossomA` | 997 | (255,150,190) | (226,182,198) | 0.794 → 0.820, C 0.133 → 0.055 | pale: kit trees, ceiling puffs, vines |
| `blossomB` | 998 | (246,112,166) | (204,156,176) | 0.720 → 0.743, C 0.173 → 0.063 | |
| `blossomC` | 999 | (255,196,218) | (226,192,204) | 0.879 → 0.840 | 0.044 under leadBody |
| `trunkA` | 1000 | (110,68,62) | (124,78,70) | 0.434 → 0.474 | keeps the trunk's two browns apart (ΔL 0.054; it would be 0.014 after trunkB's lift) |
| `trunkB` | 1001 | (88,52,50) | (106,64,60) | luminance 0.048 → 0.071 | near-black (critique M9); roots, branches, strings, stems |
| `stone` | 1002 | (196,180,172) | (214,188,182) | 0.781 → 0.816 | warmer blush stone (R5:128 "muddy grey") |
| `stoneDark` | 1003 | (146,128,130) | (172,146,150) | 0.617 → 0.685 | |
| `roof` | 1004 | (92,48,70) | (112,60,86) | luminance 0.048 → 0.073 | near-black (M9); lantern caps, window frames, roofs |
| `wall` | 1006 | (255,244,224) | (212,198,188) | 0.970 → 0.835 | pagoda and mill walls under the hero |
| `recess` | 1018 | (104,56,78) | (150,96,116) | 0.408 → 0.554 | lit alcoves (P10) |
| `moon` | 1019 | (255,240,196) | (244,224,182) | 0.956 → 0.913 | the gate's moon is a large patch at the edge of #30 and #38: under the dome's light layers |
| `cloud` | 1020 | (255,255,255) | (208,196,202) | 1.000 → 0.832 | under the hero |
| `far1` | 1021 | (231,160,180) (= back4: step 1 was invisible) | (128,100,128) | 0.780 → 0.541 | 0.10 under haze4, the band its first step stands on |
| `far2` | 1022 | (181,132,184) | (142,114,146) | 0.679 → 0.590 | 0.10 under haze3 |
| new `leadTop` | | | (255,242,247) | 0.973 | the hero's top layer |
| new `leadLight` | | | (255,222,236) | 0.932 | |
| new `leadBody` | | | (255,198,222) | 0.884, C 0.071 | |
| new `leadUnder` | | | (214,128,166) | 0.702, C 0.115 | the hero's strongest pink |
| new `skyGlow` | | | (120,110,86) | Neon | the glow over the tree (needs a chart row) |
| new `trimMid` | | | (170,198,150) | 0.793, C 0.072 | the trim's middle stripe (was the lime cap, C 0.148) |
| new `haze1`..`haze4` | | | (198,172,186), (186,158,176), (172,144,166), (158,130,154) | 0.771 / 0.730 / 0.686 / 0.640 | the backdrop, two to three steps under CP2's |
| new `paper` | | | (238,214,184) | 0.888 | paper windows and the big lanterns' bodies: about the hero's body, under its light layers |

No other part may use the four `lead*` keys. L 0.64 and above keeps B01's "not this: no dark shrine mood".

**Why the ceiling goes below the critique's "keep 0.809".** The critique lowers blossomA to 0.820. Against a 0.809 ceiling that is ΔL +0.011 (Oklab distance 0.031), so the ceiling puffs of section 7.1 would vanish from every raised view. Making the puffs darker does not work either: blossomB (0.743) matches the ceiling's own tile squares (0.717). At (186,166,178), L 0.746, the puffs stand +0.074 above the ceiling and +0.158 above its darker squares, and the dome's top gains contrast (+0.227 instead of +0.164).

### 5.3 Other B01 keys

- `backdrop` (L989) `{ ring = 160, bands = 4 }` → `{ ring = 160, bands = { { 8, "haze1" }, { 8, "haze2" }, { 8, "haze3" }, { 8, "haze4" } } }`. The bands sum to 32 (ceiling 120 − balcony 88), so the assert at BiomeBuild L175 holds. The palette's back1-back5 stay in the bible.
- `trim` (L990): the 1-stud form (section 9).
- `petals.colorA/colorB` (L1229): (255,170,205) / (255,214,230) → (244,200,214) / (255,232,240).
- The accent on big areas becomes `roofLight`: the kit's `BannerPole` banner (L1065) and the wall banners (Biome01 L337). Small pops (tassels, one flower, cushions, footbridge posts) stay.

### 5.4 Not by config: the cap (Max decides now; critique S11)

The palette's cap (178,240,136), L 0.890, C 0.148, lives in the bible. It colours every terrace lip, the lower terrace's ground and the alcove ledges. With the hero's underside now at C 0.115, the lime cap is the most saturated large colour in Blossom Valley, and it is lighter than the hero's body.

Proposed: **cap (176,222,150)**, L 0.851, C 0.108, +0.055 over the cliff. Palette rule 4 needs +0.05. (v001's conditional (166,214,140) gave only +0.029 and failed the rule.) Route: `bible_data_v002.json` → `python -I bible_build.py` → `palette_check` → re-sync `BiomePalette` into Studio. The cap is not in the top floor's view (the floor hides every cap from there), so first sight does not wait on it.

**Check before moving on:** sample #21, #30 and #38 with the `render_check_v001` method. Pass: the dome's faces at least 0.15 above their background; the hero the lightest large patch (the moon disc, the big lanterns and the walls under it); the ceiling and the backdrop under the hero's light layer.

**Views:** #38 #30 #84 (council), plus #21 #45. **Parts:** 0.

---

## 6. P6. Three to five places per biome

**Answers:** R5:125 (the same four props at even spacing), R4:99, R2:46, R3:65, R3:84, AD lines 8 and 17, PA lines 32 and 35, Sk lines 53 and 57; critique M1 (balcony), M4, S8. The "every 15 degrees" comment at `B01.placements` (L1206-1207) and the even spreads in code go.

**Rules used:** one hero per place; 3 story groups per place (5 in the hero's place); 3 or 5 props per group; empty ground between places; animal spots stay in the gaps (`B01.animalSpots` L1215, `B02.animalSpots` L1554).

### 6.1 Blossom Valley places

| Place | Angles | Heroes and flow | Groups (group, angle, ring, terrace) |
|---|---|---|---|
| Landing | 348-12 | landing, rail | BalconyLow 0, 141, 3 |
| Pagoda Hill | 35-79 | pagoda 55, wall stairs 70, the pagoda lantern cluster | Garden 42, 81, 1; Balcony 60, 141, 3; LipGarden 50, 70, 1 |
| Moon Gate Falls | 106-146 | gate 125, **fall moved 90 → 125**, the moon lantern cluster | PondSide 142, 80, 1; Balcony 140, 141, 3; LipGarden 118, 70, 1 |
| Great Blossom Tree | 158-215 | lead 190, vines 160 | Bridge 166, 80, 1; Tea 174, 113, 2; BalconyLow 168, 141, 3; BalconyLow 212, 141, 3; LipGarden 182, 70, 1 |
| Mill Falls | 228-300 | mill 290, falls 235 and 290 (sluice spring), the mill lantern cluster | Bridge 262, 80, 1; Balcony 262, 141, 3; LipGarden 272, 70, 1 |

Empty ground: 12-35, 79-106, 146-158, 215-228, 300-348.

**The balcony (critique M1, S8).** The balcony's props are the part of the story groups the top floor sees. At CP2 and in v001, six Balcony groups put flat 20 × 3.4 crowns 4-14 under the ceiling, in the eye-line zone. The two at 168 and 212 framed the dome: a BlossomTreeL crown at az −19° to −12° against the dome's left edge, and one at +21.5° to +29° rising 1.6° above the right lobe. Now:
- three tall `Balcony` groups (60, 140, 262), none within 30° of the tree, with BlossomTreeL and BlossomTreeM at scale 0.8. Their crowns reach band 110.6, under the top floor's eye (111.74). (At 1.05 the M tree's crowns reached 113.2, taller than the scaled L tree.)
- three `BalconyLow` groups (0, 168, 212): a tea table, a stone lantern and a bamboo fence, nothing above band 96.1. The floor's sightline at ring 135-141 (band 96.3-96.8) hides them from the top floor. The dome stands alone in the S look.

**Fall 90 → 125:** `B01.falls` (L1157) `{ 90, 235, 290 }` → `{ 125, 235, 290 }`. The stream now runs across the middle terrace through the Moon Bridge Gate's arch (between the towers at ±10, under the moon's frame), the upper sheet stands behind the gate, and the pond lies in front of it. The bridge finally spans water. No part of the gate meets the fall: the stream is 0.5 thick on the floor, ±5 along; with `moonAt` 18 it passes 7.5 studs under the moon frame, and the frame clears arch block 2 by 1 stud.

**Groups (`B01.groups` L1198-1205): 3 or 5 props each.**

```lua
		PondSide = { { "StoneLantern", -9, 2, 180, 1 }, { "BoulderStack", 10, 4, 200, 1 }, { "FlowerPatch", -4, -5, 20, 1 }, { "SteppingStones", 0, -8, 180, 1 }, { "BambooFence", 12, -4, 160, 0.8 } },
		Garden = { { "BlossomTreeS", 0, 3, 40, 1 }, { "StoneLantern", 6, -3, 180, 1 }, { "FlowerPatch", -6, -4, 60, 1 }, { "BoulderStack", -9, 5, 110, 0.8 }, { "FlowerPatch", 9, 4, 200, 0.9 } },
		Bridge = { { "Pond", 0, 0, 180, 1 }, { "Footbridge", 0, 0, 180, 1 }, { "StoneLantern", 10, -4, 180, 1 }, { "BlossomTreeS", -11, 5, 220, 1.1 }, { "SteppingStones", 0, -10, 180, 1 } },
		-- Orchard is no longer placed; Tea keeps its five props
		Balcony = { { "BlossomTreeL", -12, 1, 80, 0.8 }, { "BlossomTreeM", 10, 4, 200, 0.8 }, { "BannerPole", 1, -10, 180, 1 }, { "StoneLantern", -8, -11, 180, 1 }, { "BlossomTreeS", 21, -8, 300, 1.1 } }, -- crowns under the top floor's eye (critique S8)
		BalconyLow = { { "TeaTable", 0, -4, 180, 1 }, { "StoneLantern", 9, -6, 180, 1 }, { "BambooFence", -9, 4, 180, 1 } }, -- nothing above band 96: hidden from the top floor (critique M1)
		LipGarden = { { "FlowerPatch", 0, 0, 0, 1 }, { "StoneLantern", 6, 1, 180, 1 }, { "SteppingStones", -7, 2, 90, 0.8 } }, -- option A (+8): at the lower terrace's lip; nothing nearer the axis than ring 65.8
		LipGardenTall = { { "BlossomTreeS", 6, 4, 40, 1 }, { "StoneLantern", -5, 1, 180, 1 }, { "BambooFence", -13, 2, 90, 0.8 } }, -- option B (+12): tops over the 8-stud ledge
```

**Placements (`B01.placements` L1208-1214), replacing all 31:**

```lua
	-- Where the groups go: { group, angle, ring, terrace }. Five places, each with its hero, empty ground between them
	-- (CP2 council: the even rhythm made every direction look the same). Gaps: 12-35, 79-106, 146-158, 215-228, 300-348.
	-- Option B (lower terrace kept at +12): the four "LipGarden" entries become "LipGardenTall".
	placements = {
		{ "BalconyLow", 0, 141, 3 }, -- the Landing
		{ "Garden", 42, 81, 1 }, { "Balcony", 60, 141, 3 }, { "LipGarden", 50, 70, 1 }, -- Pagoda Hill
		{ "PondSide", 142, 80, 1 }, { "Balcony", 140, 141, 3 }, { "LipGarden", 118, 70, 1 }, -- Moon Gate Falls
		{ "Bridge", 166, 80, 1 }, { "Tea", 174, 113, 2 }, { "BalconyLow", 168, 141, 3 }, { "BalconyLow", 212, 141, 3 }, { "LipGarden", 182, 70, 1 }, -- Great Blossom Tree
		{ "Bridge", 262, 80, 1 }, { "Balcony", 262, 141, 3 }, { "LipGarden", 272, 70, 1 }, -- Mill Falls
	},
```

**Clearances (Computed with the `WorldChecks.propOverlaps` rule:** part against part between units, 0.3 shrink, parts with a side ≤ 0.6 ignored, Foliage against Foliage skipped; kit rows copied from `WorldConfig`; the tree's root and trunk, the 125/235/290 falls' pond rocks and foams, the gate's towers, the pagoda's base and the mill's base added as boxes): **0 pairs** for option A and 0 for option B. A first layout of `LipGardenTall` (tree at along −6) hit the Bridge's pond at 262; mirroring it cleared that.

**Wall and air lists (config):**

| Key | Line | Old | New |
|---|---|---|---|
| `windows` | 1179-1180 | 10 round windows | `angles = { 32, 46, 112, 138, 174, 244, 300 }` (7), square paper windows (section 11) |
| `banners` | 1187 | `every = 30, offset = 7` (10) | `angles = { 40, 108, 142, 248, 304 }` (5), all at least 13° from a fall or the vines |
| `clouds` | 1225 | `{ 30,108,86 }, { 150,112,72 }, { 265,106,94 }` | `{ 95, 108, 84 }, { 222, 110, 92 }, { 322, 106, 96 }` (one per gap; none over the S look's sign) |
| `petals` | 1226-1230 | `angles = { 45, 135, 225, 315 }`, one size | `plates = { { 55, 90, 114, Vector3.new(50, 1, 40) }, { 190, 86, 100, Vector3.new(20, 1, 24) }, { 272, 90, 114, Vector3.new(50, 1, 40) } }`: { angle, ring, band y, size }; the 190 plate sits under the centre lobe, between the side lobes, so petals fall from the tree |
| `far.mountains` | 1219-1221 | 10, every 30-40° | 9 in three ranges (below) |
| `alcoves`, `wallStairs`, `animalSpots` | | | unchanged (checked against the new lists) |

**Far mountains in three ranges (critique S8).** None behind the tree (the dome stands on plain haze) and none behind the landing:

```lua
		mountains = { -- { angle, width, height above the balcony }: three ranges behind three places; none behind the tree or the landing
			{ 38, 40, 14 }, { 50, 24, 20 }, { 74, 40, 16 }, -- Pagoda Hill: the far pagoda at 62 stands in the gap
			{ 112, 44, 14 }, { 128, 40, 21 }, { 142, 32, 12 }, -- Moon Gate Falls
			{ 234, 36, 13 }, { 262, 48, 19 }, { 278, 24, 14 }, -- Mill Falls: the far pagoda at 248 in the gap; the sluice at 290 stays clear
		},
```

All mountain slabs share one ring, so no two may overlap (they would flicker). Gaps between neighbours: 0.5-4.5°. The far pagodas (62, 248) stand alone in gaps. Parts 30 → 27.

**Code:**
- Banners (Biome01 L322-343): replace the `while angle < 360` loop with `for _, angle in N.angles do` and keep the body; drop the `clear` test. The banner body (L337) and the kit's `BannerPole` banner (WorldConfig L1065) change from `pop` to `roofLight` (P5).
- Petals (Biome01 L422-428), one plate per entry:

```lua
	for n, p in P.plates do -- { angle, ring, band y, size }
		local plate = Kit.box(parent, `Petals{n}`, p[4], Kit.frame(cfg, p[1], p[2], L.bottom + p[3]), { color = C.blossomC, transparency = 1 })
		plate:SetAttribute("LF_AllowFloat", true)
		emitter(plate, B.texture.square, P, "Bottom", P.colorA, P.colorB, "Petals")
	end
```

- Bible: the B01 "As built" note lists the falls at 90, 235 and 290; it becomes 125, 235 and 290, the 290 fall starting from a sluice high on the backdrop.

### 6.2 Crystal Falls places

| Place | Angles | Heroes and flow | Groups (group, angle, ring, terrace) |
|---|---|---|---|
| Organ Landing | 312-12 | organ 330, landing | Meadow 322, 80, 1; Forest 334, 142, 2; Shore 318, 70, 1 |
| North Falls | 28-62 | pillar 30, fall 45 | PoolSide 58, 82, 1; Thicket 58, 142, 2; Shore **44**, 70, 1 |
| Geode Hall | 80-120 | geode 90, pillar 112 | Cluster 96, 78, 1; Forest 110, 142, 2; Shore **110**, 70, 1 |
| Crown Pool | 145-218 | crown 165, fall 195, pillar 214 | Meadow 152, 80, 1; Grove 182, 110, 1; PoolSide 204, 82, 1; Forest 174, 142, 2; Shore 178, 70, 1 |
| Twin Falls Arch | 238-296 | arch 255, pillar 287 | Cluster 246, 78, 1; Thicket 280, 142, 2; Shore 270, 70, 1 |

Empty ground: 12-28, 62-80, 120-145, 218-238, 296-312. Nothing on the inner ring within 12.5° of north (the L1546 rule).

**Overlaps (critique M4).** v001's Shore 50 overlapped PoolSide 58: PoolSide's GlowFlowers and SteppingCrystals against Shore's CrystalSmall, centres 1.9 apart (v001 claimed they cleared; they did not). Shore 102 overlapped Cluster 96 (two CrystalSmalls). Shore 50 → 44 and Shore 102 → 110 give **0 pairs** with the same rule, also against the falls' pool rocks and foams, the pillars' feet and shafts, the crown's pool stones and the organ's plinth. The terrace animal spot moves `B02.animalSpots` 37.5 → **20**: in the 12-28 gap, clear of Shore 44's fern.

**Groups (`B02.groups` L1538-1545):**

```lua
		Meadow = { { "GlowFlowers", 0, 0, 0, 1.2 }, { "TealFern", 6, 3, 40, 1.2 }, { "CrystalSmall", -3, 6.5, 70, 1.2 }, { "GlowFlowers", 8, -6, 90, 1 }, { "CrystalLantern", -10, -2, 180, 1 } }, -- five props (one fern fewer)
		Thicket = { { "TealTreeM", -7, 4, 150, 1.15 }, { "TealTreeM", 8, 2, 20, 0.9 }, { "CrystalSmall", 0, -9, 60, 1.5 }, { "CrystalLarge", -15, -7, 300, 0.9 }, { "GlowFlowers", 9, -10, 0, 1.2 } }, -- five props
		Shore = { { "GlowFlowers", 0, 1, 0, 1 }, { "CrystalSmall", 6, 2, 40, 1.2 }, { "TealFern", -6, 2, 200, 1 } }, -- at the lower terrace's lip (P8): nothing nearer the axis than ring 68.7
		-- PoolSide, Cluster, Grove and Forest keep their five props
```

**Placements (`B02.placements` L1546-1553), replacing all 36:**

```lua
	placements = { -- { group, angle, ring, terrace }; five places, empty ground between; nothing within 12.5 degrees of north on the inner ring
		{ "Meadow", 322, 80, 1 }, { "Forest", 334, 142, 2 }, { "Shore", 318, 70, 1 }, -- Organ Landing
		{ "PoolSide", 58, 82, 1 }, { "Thicket", 58, 142, 2 }, { "Shore", 44, 70, 1 }, -- North Falls
		{ "Cluster", 96, 78, 1 }, { "Forest", 110, 142, 2 }, { "Shore", 110, 70, 1 }, -- Geode Hall
		{ "Meadow", 152, 80, 1 }, { "Grove", 182, 110, 1 }, { "PoolSide", 204, 82, 1 }, { "Forest", 174, 142, 2 }, { "Shore", 178, 70, 1 }, -- Crown Pool
		{ "Cluster", 246, 78, 1 }, { "Thicket", 280, 142, 2 }, { "Shore", 270, 70, 1 }, -- Twin Falls Arch
	},
	animalSpots = { 20, 126, 234, 287.5 }, -- on the lower terrace, in the gaps
```

Other clearances (Computed): Grove 182 ends at 187.7° against the 195 fall's pool at 189°; Forest 110 starts 8.8° from the geode's edge; PoolSide 204's props end at ring 91 against pillar 214's foot at ring 96.5.

**Wall and air lists (config):**

| Key | Line | New |
|---|---|---|
| `wallCrystals` | 1508-1512 | 17, by place: Organ `{ 322,2,18,"ice" }, { 334,2,26,"lilac" }, { 346,2,14,"aqua" }`; North Falls `{ 36,1,30,"lilac" }, { 56,1,20,"aqua" }, { 50,2,24,"ice" }`; Geode `{ 86,1,44,"peach" }, { 104,1,30,"aqua" }, { 116,2,14,"lilac" }`; Crown Pool `{ 152,1,36,"lilac" }, { 184,1,38,"peach" }, { 212,1,24,"ice" }, { 158,2,22,"aqua" }, { 176,2,12,"lilac" }`; Arch `{ 262,1,36,"ice" }, { 276,1,44,"peach" }, { 290,2,26,"aqua" }` |
| `veins` | 1501-1505 | keep `{ 12 }, { 100 }, { 187 }, { 268.5 }, { 288 }, { 350 }, { 359 }`; move `{ 68,1,22,8,"oreNeon",-1 }` → angle 52, `{ 142,1,20,8,"oreNeon",-1 }` → 170, `{ 225,1,8,9,"glowNeon",1 }` → 240 |
| `dragonflies` | 1556-1558 | 7: `{ 40,88,30,40,1.4 }, { 150,90,30,300,1.5 }, { 176,96,44,10,1.6 }, { 200,86,26,200,1.4 }, { 248,92,34,120,1.5 }, { 268,84,52,250,1.6 }, { 292,98,28,80,1.4 }` |
| `motes.angles` | 1560 | `{ 75, 165, 255, 345 }` → `{ 45, 175, 265 }` |
| `alcoves`, `far` | | unchanged |

If the overlap check flags any wall piece, move it 4° along its wall.

**Views:** #36 #57 (council), plus #35 #64 #33 #66 and all twelve level views of each biome. **Parts:** B01 groups 766 → 342 (−424; models 144 → 61, folders 31 → 15), windows −12, banners −10, petals −1, far mountains −3. B02 groups 1,122 → 433 (−689; models 192 → 75, folders 36 → 17), wall crystals −5, dragonflies −6, motes −1.

---

## 7. P7. Ceiling dressing: clustered, themed, attached

**Answers:** R5:116 and R4:92 (flat boards at tilts in the hero's pinks, no ropes), R2:43 and R3:67 (B02's leaf slabs read as empty frames), R3:84 (crystals sprinkled evenly), AD line 11, PA line 35; critique M7, S3, S4, S5. The even spreads in code (B1 L353-356 and L370-373; B2 L445 and L462) go.

### 7.1 Blossom Valley: one big lantern per place, blossom puffs, paper lanterns

v001's ceiling clumps were the hero's own shape in pale pink, and they were the biggest pieces of the E and W looks (clump L 14.1° × 6.6°). So three looks read "pink blossom mass", and R4:99 and R4:100 stayed open. Now each cluster has:
- **one big lantern** in its place's own shape: a square pagoda lantern with a wide roof and turned-up tips (Pagoda Hill); a round stepped paper lantern 12 across (Moon Gate); a square cage lantern in dark wood (Mill Falls). Each is 14-15 tall on a 1-2 stud cord, so it reaches 16 under the ceiling: wholly inside the first-sight strip. They are kit models, so Blender meshes can replace them later like the other props.
- **two blossom puffs**: one layer, 8 × 4 × 8 with 2-stud corner cuts, on a 2 × 2 stem, in `blossomA`. No ceiling piece repeats the lead's layered clumps.
- **two paper lanterns** (the lead's lanterns: 4 × 4 × 4 Neon bodies).

Five items per cluster, three clusters, none at north and none within 60° of the tree. Every item hangs from ring 66 or more and is at least 1 stud from its neighbours in plan (Computed: minimum gap 1.0, 1.0 and 2.0).

| Cluster (anchor) | Angles | Rings | Big lantern from the top floor (Computed) |
|---|---|---|---|
| PagodaHill (70°, ring 78) | 54-85 | 66-91 | 10.5° × 11.2° in the E look (az −17°) |
| MoonGate (125°, ring 78) | 111-138 | 66-93 | 9.7° × 8.4° in the E look (az +30°); 10.1° × 8.6° at the S look's left edge (az −48°) |
| MillFalls (272°, ring 80) | 258-286 | 67-94 | 9.2° × 6.6° in the W look (az +2°) |

Puffs: 5.2° × 2.6° each. Paper lanterns: 2.5° × 2.5°.

Values: the lanterns' paper (0.888) stands 0.14 above the ceiling and 0.12 above haze1; the puffs (0.820) 0.074 above the ceiling. Glow: one 1-stud Neon band per big lantern (`glowNeon`, x0.5, on the chart), about 12% of its body's sides and under 10% of the whole lantern: under a sixth.

**Config: replaces `canopy` (L1189-1193) and `lanterns` (L1194-1195):**

```lua
	-- The ceiling (CP2: flat boards spread evenly read as debris; v001's clumps copied the lead's shape): one cluster per
	-- place, each a big lantern of the place's own shape (kit models), two one-layer blossom puffs and two paper lanterns.
	-- Every piece hangs 0 to 16 studs under the ceiling at rings 66 to 94: the top floor's first-sight strip.
	lanterns = { string = 1, body = Vector3.new(4, 4, 4), cap = Vector3.new(6, 1, 6), tassel = Vector3.new(1, 2, 1) }, -- paper lanterns (here and on the lead)
	puff = { size = Vector3.new(8, 4, 8), cut = 2, stem = 2, color = "blossomA" }, -- one layer: two crossed slabs on a stem
	ceilingClusters = { -- { place, angle, ring, items { kind, studs along, studs outward, cord or stem } }; a kind is a kit lantern, "puff" or "lantern"; 1 stud apart or more in plan
		{ "PagodaHill", 70, 78, { { "PagodaLantern", 0, 0, 1 }, { "puff", -18, 4, 4 }, { "puff", 17, -2, 2 }, { "lantern", -12, -9, 3 }, { "lantern", 12, 10, 5 } } },
		{ "MoonGate", 125, 78, { { "MoonLantern", 0, 0, 2 }, { "puff", -15, 2, 2 }, { "puff", 14, 6, 4 }, { "lantern", 10, -9, 3 }, { "lantern", -10, 12, 5 } } },
		{ "MillFalls", 272, 80, { { "MillLantern", 0, 0, 2 }, { "puff", -16, 4, 2 }, { "puff", 15, -3, 4 }, { "lantern", -7, -10, 3 }, { "lantern", 7, 11, 5 } } },
	},
```

**Config: added to `B01.kit` (L1026-1080), block rows { name, sx, sy, sz, x, y (bottom), z, colour key, opts }:**

```lua
		-- the three places' big ceiling lanterns (hung by Biome01.ceiling, bottom first)
		PagodaLantern = { -- square, under a wide roof with turned-up tips: Pagoda Hill. 15 tall
			{ "Tassel", 2, 1, 2, 0, 0, 0, "gold" }, { "Plate", 12, 2, 12, 0, 1, 0, "roof" },
			{ "Body", 8, 3, 8, 0, 3, 0, "paper" }, { "Glow", 8, 1, 8, 0, 6, 0, "glowNeon", { neon = true } }, { "Body", 8, 4, 8, 0, 7, 0, "paper" },
			{ "Roof", 16, 2, 16, 0, 11, 0, "roof" }, { "RoofTip", 2, 1, 2, -7, 13, -7, "roofLight" }, { "RoofTip", 2, 1, 2, 7, 13, -7, "roofLight" },
			{ "RoofTip", 2, 1, 2, -7, 13, 7, "roofLight" }, { "RoofTip", 2, 1, 2, 7, 13, 7, "roofLight" }, { "Knob", 2, 2, 2, 0, 13, 0, "roofLight" },
		},
		MoonLantern = { -- round and stepped, 12 across (layers of two crossed slabs): Moon Gate Falls. 14 tall
			{ "Tassel", 2, 1, 2, 0, 0, 0, "gold" }, { "Cap", 4, 1, 4, 0, 1, 0, "roof" },
			{ "Body", 8, 2, 4, 0, 2, 0, "paper" }, { "Body", 4, 2, 8, 0, 2, 0, "paper" },
			{ "Body", 12, 3, 6, 0, 4, 0, "paper" }, { "Body", 6, 3, 12, 0, 4, 0, "paper" },
			{ "Glow", 12, 1, 6, 0, 7, 0, "glowNeon", { neon = true } }, { "Glow", 6, 1, 12, 0, 7, 0, "glowNeon", { neon = true } },
			{ "Body", 12, 3, 6, 0, 8, 0, "paper" }, { "Body", 6, 3, 12, 0, 8, 0, "paper" },
			{ "Body", 8, 2, 4, 0, 11, 0, "paper" }, { "Body", 4, 2, 8, 0, 11, 0, "paper" }, { "Cap", 4, 1, 4, 0, 13, 0, "roof" },
		},
		MillLantern = { -- a square cage in dark wood: Mill Falls. 14 tall
			{ "Base", 10, 2, 10, 0, 0, 0, "woodDark" }, { "Body", 8, 3, 8, 0, 2, 0, "paper" }, { "Glow", 8, 1, 8, 0, 5, 0, "glowNeon", { neon = true } },
			{ "Body", 8, 4, 8, 0, 6, 0, "paper" }, { "Post", 1, 8, 1, -4.5, 2, -4.5, "woodDark" }, { "Post", 1, 8, 1, 4.5, 2, -4.5, "woodDark" },
			{ "Post", 1, 8, 1, -4.5, 2, 4.5, "woodDark" }, { "Post", 1, 8, 1, 4.5, 2, 4.5, "woodDark" }, { "Cap", 10, 2, 10, 0, 10, 0, "woodDark" },
			{ "Hook", 2, 2, 2, 0, 12, 0, "woodDark" },
		},
```

**Code: replaces `ceiling()` (Biome01 L348-381). `B1.build` L471 becomes `ceiling(cfg, B, ctx, kit, float)`; L448's `rng` has no other user and goes (the folder keeps its `Seed` attribute):**

```lua
-- A blossom puff on a stem: one layer, two crossed slabs with cut corners (critique M7: no ceiling piece repeats the
-- lead's layered clumps). Foliage, so puffs may touch other foliage in the props check.
local function puff(m: Model, top: CFrame, stem: number, P: any, C: any)
	local s: Vector3 = P.size
	Kit.box(m, "Stem", Vector3.new(P.stem, stem, P.stem), top * CFrame.new(0, -stem / 2, 0), { color = C.trunkB })
	local at = top * CFrame.new(0, -stem - s.Y / 2, 0)
	for _, size in { Vector3.new(s.X, s.Y, s.Z - P.cut * 2), Vector3.new(s.X - P.cut * 2, s.Y, s.Z) } do
		Kit.box(m, "Puff", size, at, { color = C[P.color] }):SetAttribute("Foliage", true)
	end
end

-- The ceiling: one cluster per place (B01.ceilingClusters): a big kit lantern on a cord, blossom puffs and paper lanterns.
local function ceiling(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local C, L, P = ctx.colors, ctx.L, B.lanterns
	for _, cl in B.ceilingClusters do
		local place: string, angle: number, ring: number = cl[1], cl[2], cl[3]
		local m = Art.model(`CeilingCluster_{place}`, "ceiling_cluster", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		for _, item in cl[4] do
			local kind: string, cord: number = item[1], item[4]
			local top = Kit.frame(cfg, angle, ring + item[3], L.ceiling, item[2])
			if kind == "puff" then
				puff(m, top, cord, B.puff, C)
			elseif kind == "lantern" then
				paperLantern(m, top, cord, P, C)
			else -- a big lantern from the kit on a cord; its paper and glow count as "hanging" for BandTests
				Kit.box(m, "Cord", Vector3.new(P.string, cord, P.string), top * CFrame.new(0, -cord / 2, 0), { color = C.trunkB })
				local template = kit:FindFirstChild(kind) :: Model
				local _, size = template:GetBoundingBox()
				local lantern = Art.place(kit, kind, top * CFrame.new(0, -cord - size.Y, 0), m)
				for _, p in lantern:GetDescendants() do
					if p:IsA("BasePart") and (p.Name == "Body" or p.Name == "Glow") then
						p:SetAttribute("Element", "hanging")
					end
				end
			end
		end
		Art.pivotBottom(m, Kit.frame(cfg, angle, ring, L.ceiling))
		m.Parent = parent
	end
end
```

`paperLantern` (L23-31) already gives its body `Element = "hanging"`; the puffs carry none. The three kit lanterns also add 34 parts to `ReplicatedStorage.WorldKit.BlossomValley` (outside the biome's budget). **Parts:** 10 boards (20) and 19 lanterns (95) = 115 → 3 big lanterns (34) + 3 cords + 6 puffs (18) + 6 paper lanterns (30) = **85 (−30)**; models 2 → 6 (3 clusters, 3 lanterns inside them).

### 7.2 Crystal Falls: rock stalactites and hanging crystal clusters

Three stalactite clusters (3 each) and four crystal clusters (3 or 5) replace the 15 leaf slabs and 19 crystal sticks. The crystal clusters hang over the three springs and beside the crown.
- **All crystals are pastel**, with one 2 × 2 × 2 glowing tip under the longest (critique S3). v001's Neon crystal was the longest of each cluster, about 27% of its faces; the dark-biome rule allows about a sixth. A tip is about 2%. The crown's clipped jewels stay the brightest glow in the biome.
- **Crystals are 4 thick** (critique S4). At 2 thick and ring 150 they were 0.7° wide (4 px on a phone); at 4 they are 1.4° each, and a five-crystal cluster is 5.0° × 5.8°. The clusters stay over the springs (rings 143-159), where they frame what the top floor sees at ring 160.
- **Stalactites are turned 0° or 45°** (critique S5), the crystals' diamond convention; 23°, 46° and 69° read as scatter.
- The cluster beside the crown moves 136° → **133°** and is named **CrownEast** (it is east of the crown at 165°). With its 14 × 14 root it stays 22 studs clear of the crown's silhouette (points included, radius 23.2); at 136° it would be 17.

**Config: replaces `canopy` (L1526-1530) and `hanging` (L1531-1536); new colour keys in `B02.colors`:**

```lua
		stalA = Color3.fromRGB(70, 108, 120), -- stalactite rock: a step lighter than the ceiling (L 0.51 against 0.44), so it reads against it
		stalB = Color3.fromRGB(56, 92, 106),
	...
	-- The ceiling: rock stalactites in threes, and pastel crystals hanging in threes and fives over the three springs and
	-- beside the Glimmer Crown (CP2: leaf slabs read as empty frames; crystals were sprinkled evenly). 2 to 18 studs under.
	stalactite = { blocks = { 6, 4, 2 }, tip = 2, turns = { 0, 45, 0 } }, -- the blocks' sides, top first; a glowing tip on some; turned 0 or 45 degrees
	stalactites = { -- { place, angle, ring, root size, items { along, outward, { block heights, top first }, tip } }
		{ "Organ", 326, 86, Vector3.new(16, 2, 16), { { -5, -4, { 4, 4, 4 } }, { 5, 0, { 6, 6, 4 }, true }, { -2, 6, { 4, 2, 2 } } } },
		{ "Geode", 100, 80, Vector3.new(18, 2, 16), { { -6, -3, { 4, 4, 4 } }, { 5, -2, { 6, 6, 4 }, true }, { 0, 5, { 4, 2, 2 } } } },
		{ "Arch", 276, 82, Vector3.new(16, 2, 16), { { -5, 2, { 6, 4, 4 }, true }, { 5, -3, { 4, 4, 2 } }, { 0, 5, { 4, 2, 2 } } } },
	},
	crystal = { side = 4, tip = 2 }, -- hanging crystals 4 thick, turned 45 degrees; a glowing tip under the first (longest) one
	crystalClusters = { -- { place, angle, ring, root size, items { along, outward, length, colour key } }: all pastel; the first is the longest
		{ "NorthFalls", 45, 150, Vector3.new(14, 2, 14), { { 0, 0, 12, "lilac" }, { -4, 4, 8, "aqua" }, { 4, -4, 9, "ice" }, { -4, -4, 6, "peach" }, { 4, 4, 7, "aqua" } } },
		{ "CrownEast", 133, 92, Vector3.new(14, 2, 14), { { 0, 0, 12, "lilac" }, { -4, 3, 8, "ice" }, { 4, -3, 9, "aqua" } } },
		{ "SouthFall", 195, 150, Vector3.new(14, 2, 14), { { 0, 0, 11, "peach" }, { 4, 3, 8, "lilac" }, { -4, -3, 6, "aqua" } } },
		{ "ArchFall", 255, 152, Vector3.new(14, 2, 14), { { 0, 0, 12, "ice" }, { -4, 4, 8, "lilac" }, { 4, -4, 9, "peach" }, { -4, -4, 6, "aqua" }, { 4, 4, 7, "lilac" } } },
	},
	pillar root (inside `pillar`, replacing `collar` L1380):
		root = Vector3.new(18, 2, 18), -- rock where the shaft meets the ceiling (was a leaf collar); its width times the pillar's scale
		rootCrystal = 2,
		rootCrystals = { { 7, 2, 6 }, { -6, 5, 8 }, { 1, -7, 5 } }, -- { along, towards the pit, length } times the scale; turned 45 degrees, in the pillar's own pastel
```

Checks (Computed): the spring clusters (band 102-118) hang clear above the springs (band 100-104 at rings 157-160); every crystal stays inside its 14 × 14 root, and neighbouring crystals stay apart (turned 45°, 4 apart along both axes). ArchFall moves to ring 152 so its root ends at ring 159, short of the far wall. The Organ cluster is 34° from north (landing keep-out 22°); the Arch cluster (rings 70-94) is clear of pillar 287's root (rings 98-122).

**Code: replaces `ceiling()` (Biome02 L430-480); `B2.build` L565 becomes `ceiling(cfg, B, ctx, float)` and L542's `rng` goes:**

```lua
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local C, L, S, K = ctx.colors, ctx.L, B.stalactite, B.crystal
	for _, cl in B.stalactites do
		local m = Art.model(`Stalactites_{cl[1]}`, "ceiling_stalactite", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local top = Kit.frame(cfg, cl[2], cl[3], L.ceiling)
		local root: Vector3 = cl[4]
		Kit.box(m, "Root", root, top * CFrame.new(0, -root.Y / 2, 0), { color = C.rock })
		for i, s in cl[5] do
			-- turned 0 or 45 degrees, the crystals' diamond convention (critique S5)
			local at = Kit.frame(cfg, cl[2], cl[3] + s[2], L.ceiling, s[1]) * yaw(S.turns[(i - 1) % #S.turns + 1])
			local down = root.Y
			for k, h in s[3] do
				Kit.box(m, "Stalactite", Vector3.new(S.blocks[k], h, S.blocks[k]), at * CFrame.new(0, -down - h / 2, 0), { color = if k % 2 == 1 then C.stalA else C.stalB }):SetAttribute("Element", "hanging")
				down += h
			end
			if s[4] then
				Kit.box(m, "StalactiteTip", cube(S.tip), at * CFrame.new(0, -down - S.tip / 2, 0) * yaw(45), { color = C.trimGlow, material = NEON })
			end
		end
		Art.pivotBottom(m, top)
		m.Parent = parent
	end
	for _, cl in B.crystalClusters do
		local m = Art.model(`HangingCrystals_{cl[1]}`, "hanging_crystal", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local top = Kit.frame(cfg, cl[2], cl[3], L.ceiling)
		local root: Vector3 = cl[4]
		Kit.box(m, "Root", root, top * CFrame.new(0, -root.Y / 2, 0), { color = C.rock })
		for i, c in cl[5] do
			local at = Kit.frame(cfg, cl[2], cl[3] + c[2], L.ceiling - root.Y, c[1]) * yaw(45)
			Kit.box(m, "Crystal", Vector3.new(K.side, c[3], K.side), at * CFrame.new(0, -c[3] / 2, 0), { color = C[c[4]] }):SetAttribute("Element", "hanging")
			if i == 1 then -- one small glowing tip under the longest crystal: glow on about 2% of the cluster (critique S3)
				Kit.box(m, "CrystalTip", cube(K.tip), at * CFrame.new(0, -c[3] - K.tip / 2, 0), { color = C.trimGlow, material = NEON })
			end
		end
		Art.pivotBottom(m, top)
		m.Parent = parent
	end
end
```

**Pillar root, in `pillars()` replacing L153:**

```lua
		-- a rock root where the shaft meets the ceiling, with three short crystals in the pillar's colours (was a leaf collar)
		Kit.box(m, "Root", Vector3.new(P.root.X * k0, P.root.Y, P.root.Z * k0), base * CFrame.new(0, height - P.root.Y / 2, 0) * yaw(P.turn), { color = C.stalA })
		for i, c in P.rootCrystals do
			Kit.box(m, "RootCrystal", Vector3.new(P.rootCrystal, c[3], P.rootCrystal), base * CFrame.new(c[1] * k0, height - P.root.Y - c[3] / 2, c[2] * k0) * yaw(45), { color = if i == 1 then light else dark })
		end
```

The root crystals stand 7.1-7.8 studs (× scale) from the shaft's axis, clear of its top segment, and inside the scaled root.

**Bible note:** the B02 entry says "Dark teal leaf slabs" for the ceiling; add an "As built" line (rock stalactites, pastel crystal clusters) when this lands.

**Views:** #38 #30 #67 (council), plus #44 #73 #32 #55. **Parts:** B02 ceiling 106 → 57 (stalactites 33, crystal clusters 24; **−49**); models 2 → 7. Pillar roots 4 → 16 (**+12**).

---

## 8. P8. The close view: Max chooses A or B

**Answers:** R5:119 (#42: three quarters bare wall; "the 8-stud ledge hides everything behind it"), R5:126 (seam; done in stage 1), R5:117, R3:73; and its cost to R3:60 (high: Crystal Falls "a thin strip between Blossom Valley above and the floor below"); critique M5.

**Option A: Blossom Valley's lower terrace drops 4 studs.** `B01.terraces[1]` (L985) `{ floor = 12, inner = 64, outer = 96 }` → `{ floor = 8, inner = 64, outer = 96 }`.
- The bottom floor (band 4) then faces a 4-stud ledge, as in Crystal Falls (#71 reads well). The close view's eye (band 8.5) is 0.5 above the lip and sees across the lower terrace, its props from their bases up.
- What moves by itself: Cliff 1 becomes band 0-4 (hidden under the bottom floor); Cliff 2 becomes 24 tall (band 8-32); the lower falls' sheets become 28 tall; ponds, spots, groups and the tree's root sit at band 8; the two alcoves on cliff 2 move to band 14. The dome keeps band 102-116, so the tree measures 108 from its new root instead of 104.
- **Cost (Computed): Crystal Falls' first sight.** From Crystal Falls' top floor, level S (#50), the view enters Blossom Valley's gallery above its lower-terrace lip at ring 64. At +12 that starts at +20.4° and fills **18.3%** of the frame; at +8 it starts at +17.7° and fills **22.2%**. The LipGarden at 182 then shows over that lip in the middle of #50: its stone lantern's top 6 studs, 3.8° tall, beside the tree's root.
- **The bible's cross-section says +12**, so A needs Max's OK and then an "As built" note.
- With A, re-shoot #50, #51 and #59 next to #42.

**Option B: keep +12, with tall lip gardens.** The close eye (band 8.5) stands 8 studs from an 8-stud ledge, so it sees props at ring 70 only above band 14.6. The `LipGardenTall` group (a BlossomTreeS with its crown to 14.2 above the terrace, a StoneLantern to 8.1, a BambooFence to 5.2) puts its tops over the ledge.
- No bible change; Crystal Falls' #50 keeps 18.3%.
- But the close view keeps an 8-stud ledge in the lower three quarters of its frame, and the tall props show only in its top strip (a stone lantern at ring 71 reaches the frame's top edge). R5:119 is only partly answered. The tall lip garden at 182 also shows in #50 (the tree's crown about 4.6° tall over the lip).

**Recommendation:** A, because it is the only option that answers R5:119 in a council shot (#42). Its cost is 3.9% of #50's frame. If Max wants Crystal Falls' first sight protected first, B. Without an answer, build B: it changes nothing Max owns, and A stays a one-line config change plus the bible note.

**Detail at eye height in every place:** the `LipGarden` (B01) and `Shore` (B02) groups at ring 70 (section 6). The close view looks south (180), so the hero place has one at 182 (B01) and 178 (B02), 8-14 studs from the camera. Nothing comes nearer the axis than ring 65.8.

**Not done:** a footing ring overlapping the floor by 1-2 studs (map P8). Anything inside ring 64 below the surface breaks the dig-cylinder rule (`Checks.digCylinder`); the test floor's 24-sided edge closes the seam instead, and the real dig floor's edge is in the scripting handoff (`PHASE3_PLAN.md`).

**Views:** #42 #71 (council), plus #41 #70 and B01's bottom views #33-#40; with A also #50 #51 #59. **Parts:** in section 6's counts (4 LipGardens, 64 parts with A or B; 5 Shores, 75 parts).

---

## 9. P9. The Neon rings (both biomes)

**Answers:** R3:68 (clipped flat cyan, the largest brightest shape), R2:51 and R3:83 (notches at the joints), R4:107 (Blossom Valley's orange ring has the same notches), lesson 6, PA line 30; critique M6, S17.

**Config.** Both biomes take the 1-stud form: a 1-stud glow at x0.5 under a 1-stud dark line.

```lua
	-- B01 (L990): the orange ring rendered #E68F00 (Oklab C 0.159), 2 studs tall round the whole pit in every top-floor
	-- look: the most saturated shape in view. Now 1 stud (critique M6). glowNeon is the palette's glow at x0.5 (on the chart).
	trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "glowNeon", neon = true } },

	-- B02 (L1264): a 1-stud glow line at half strength (CP2: the 2-stud full glow clipped)
	trim = { { 2, "trimDark" }, { 4, "cap", tile = true }, { 1, "trimDark" }, { 1, "trimGlow", neon = true } },
```

And in `B02.colors`: `trimGlow = Color3.fromRGB(38, 120, 92)`, the glow at x0.5. The measured chart gives `#00DA79`, under clipping, 7-10° off its hue (`render_check_v001.md` L33). Re-measure it under the Crystal Falls preset: the chart was taken under the surface preset.

**Code: closed corners for the lowest stripe.** BiomeBuild L94-109, the trim loop. `Art.ringFace` leaves a wedge open behind every corner, which shows as a notch on the lowest stripe's underside. `Art.band` (an existing function; Art is not edited) builds a box and two corner triangles per side with no gap:

```lua
	for n, stripe in B.trim do
		local h: number, key: string = stripe[1], stripe[2]
		assert(C[key], `biome {B.name}: no colour '{key}' for trim stripe {n}`)
		local look = { color = C[key], material = if stripe.neon then Enum.Material.Neon else nil, collide = true }
		local function spec(i: number): any
			if nameSide[i] then
				return "skip"
			end
			return if i == 0 then notch else "full"
		end
		-- the lowest stripe's underside is seen from below: exact pieces, so its corners close (CP2 review R2:51, R3:83, R4:107)
		local made = if n == #B.trim
			then Art.band(trim, cfg, "Trim" .. n, R, R + Sh.trimDepth, y, h, look, spec)
			else Art.ringFace(trim, cfg, "Trim" .. n, R, y, h, Sh.trimDepth, look, spec)
		for _, e in made do
			if stripe.tile then
				Art.tileWall(cfg, e.part, "Back", strong, u, e.from + half)
			end
		end
		y -= h
	end
```

**The six corners beside the name plates (critique S17).** The band skips the name sides, so at the six corners next to the three plates only the stripe's half of the wedge closes. After the assert (L110), close the plates' half with their own triangles:

```lua
	-- the name sides' half of the lowest stripe's corners, in the plate's colour (Art.band skips the name sides)
	local lowest: number = B.trim[#B.trim][1]
	Art.band(trim, cfg, "NameplateCorners", R, R + Sh.trimDepth, L.ceiling + lowest, lowest, { color = C.plate, collide = true }, function(i: number): any
		return if nameSide[i] then "corners" else "skip"
	end)
```

This applies to both biomes. **Views:** #59 #67 #50 #21 (council), plus #74 #58. **Parts per biome:** +22 boxes (the fourth stripe) +42 corner triangles +6 plate corners = **+70**.

---

## 10. P4. Orientation: plates and a next-biome marker

**Answers:** W2 (all three seats), R2:47 and R3:70 (the plate renders black), PA line 34 ("a glowing marker at the next biome's depth on the rail"), R3:82 (a light leak in the shaft slot); critique M8, S7.

**Plates (config; critique M8).** A light plate would be the lightest large shape at first sight in both biomes. Crystal Falls' S plate is 12.8° × 5.8° at +6.2° to +12.0°, next to the crown's band (19.1° × 4.7°); at L 0.93 it would outshine every crown part but the 1-stud rims, and in a dark biome the hero must be the brightest thing. In Blossom Valley a 0.950 plate sits straight above the dome in the S look.
- **Crystal Falls:** `B02.colors.plate` (L1270) (10,34,40), luminance 0.014 → **(56,104,110)**, L 0.486, luminance 0.119: over the near-black line and under the crown's band (0.518). `plateText` (L1271) (190,255,236) → **(220,255,245)**. Text contrast 5.8:1. The trim's three plates and the two landing signs use these keys.
- **Blossom Valley:** keep a dark plate and lift it over the near-black line: `plate` (86,44,66), luminance 0.042 → **(124,66,92)**, luminance 0.090; `plateText` stays (255,241,207). Text contrast 6.7:1.
- The names still cannot be read on a phone at this size (`CP2_REPORT.md` L207). The real name display is a scripted banner on entering a band: scripting handoff.

**Next-biome marker (SharedBuild).** A glowing panel in the notch, behind the rails, over the last 12 studs of each built band, in the glow colour of the biome below. A player sees it from the bottom floor when the next biome is about to open (Computed: 5.6° tall from the bottom floor's N look). It also backs the open slot there (R3:82). A marker at the border itself would be under the dig floor, where nobody sees it.

The glow scale is set per biome, so each marker lands on a starred row of the Neon chart (critique S7). A flat 0.75 × `glowPart` put Wafer Cliffs at about x0.49: `#4801F5` on the chart, off its hue and close to the candy-blue accent.

| Next biome | glowPart | Marker scale | Effective | Chart |
|---|---|---|---|---|
| 2 Crystal Falls | glow × 0.65 | 0.75 | ≈ x0.49 | x0.5 `#00DA79`, starred |
| 3 Wafer Cliffs | glow × 0.65 | 1 | x0.65 | `#9D0CFF`, starred |
| 4 Glow Circuit | glow × 0.5 | 1 | x0.5 | `#00CBEB`, starred |
| 5, 7, 9 | placeholder palettes | none | | no marker until their palettes are written |

Config, in `Config.Shared` (after `railColors`, L962):

```lua
	nextMarker = { size = Vector3.new(8, 12, 0.4), out = 5.75, scale = { [2] = 0.75, [3] = 1, [4] = 1 } }, -- a glowing panel behind the rails over a band's last 12 studs, in the next biome's glow; scale x glowPart lands on a starred chart row; no scale, no marker
```

Code, in `Shared.build` (SharedBuild L15-70), after the ties (L33-37) and before `Art.pivotBottom(rail, ...)` (L38), with `local Palette = require(script.Parent.BiomePalette) :: any` after L10:

```lua
	-- the next biome's marker: over the last studs of every built band, the glow colour of the biome below it (CP2
	-- council: nothing said what lies deeper). It stands behind the ties and backs the notch's slot there.
	local NM = Sh.nextMarker
	for i = 2, cfg.BuiltBiomes + 1 do
		local p, k = Palette[i], NM.scale[i]
		if p and k then
			local border = -cfg.SURFACE_THICKNESS - (i - 1) * cfg.BIOME_HEIGHT -- the top of biome i
			local g: Color3 = p.glowPart
			local panel = Kit.box(rail, `NextMarker{i}`, NM.size, Kit.frame(cfg, 0, R + NM.out, border + NM.size.Y / 2), { color = Color3.new(g.R * k, g.G * k, g.B * k), material = Enum.Material.Neon })
			panel:SetAttribute("NextBiome", i)
		end
	end
```

With two biomes built: `NextMarker2` at world y -144 to -132 (Crystal Falls' glow), `NextMarker3` at -272 to -260 (Wafer Cliffs' glow, `#9D0CFF`). Ring 69.55-69.95: behind the ties (68.9-69.5), inside the notch (to 70). The surface section (the hub's) gets none.

`rulerColors.tick` and `.plate` (L961) (52,48,44), luminance 0.030 → (86,80,74), 0.082 (near-black rule; the ticks and plates are all in the biome bands).

**Views:** #85 #89 #87 (phone N), #33 #62 (bottom level N). **Parts:** Shared +2.

---

## 11. P10. Polish worth doing

| Item | Finding | Change | Where | Parts |
|---|---|---|---|---|
| Falls read as water | R4:108, R3:61, R2:44 | Two foam streaks (1 × H × 0.4) on every sheet, at along -2.5 and +2. B01 `fall.streak = Vector3.new(1, 0, 0.4)`, `fall.streaks = { -2.5, 2 }`; code after SheetUpper and SheetLower (B1 L217, L221), in the sluice (section 4.1), and in `upperFall`/`lowerFall` (B2 L80, L99). B02's lower falls already end in pools on the lower terrace (band 8), above the bottom floor | B01 L1158; B02 L1481 | B01 +12 (+2 in the sluice), B02 +14 |
| Particles as dashes | R2:49, R3:80 | `Biome.emitter` (BiomeBuild L390): `local j = E.sizeJitter or 0; e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, E.size[1], E.size[1] * j), NumberSequenceKeypoint.new(1, E.size[2], E.size[2] * j) })`. Drops: `speed = { 13, 20 }`, `spread = 10`, `spin = 30`, `sizeJitter = 0.35`, lifetime `{ h / speed * 0.85, h / speed }` (B1 L236, B2 L63). Mist `spin = 40`, `sizeJitter = 0.3`. Sparkle `sizeJitter = 0.5`. Motes `speed = { 0.3, 1.6 }`, `spin = 60`, `sizeJitter = 0.5`. Petals `speed = { 0.8, 2.6 }`, `spin = 80`, `sizeJitter = 0.4` | B01 L1173-1174, L1228; B02 L1495-1497, L1561 | 0 |
| Coin windows | R4:106, R5:127 | Square paper windows with a cross of **1-stud** bars (critique S13: 0.6 broke "no thin detail"). Config below; code below | B01 L1179-1180 | 7 × 4 = 28 (was 40) |
| Dark "windows" (the alcoves) | R5:127 | `recess` lighter (P5) and an `AlcoveLamp` 2 × 2 × 2 Neon `glowNeon` on each ledge, 2.8 along from the spot: `alcove.lamp = Vector3.new(2, 2, 2)`, `alcove.lampAt = 2.8`; one `Kit.box` after the arch (B1 L300): `Kit.box(m, "AlcoveLamp", A.lamp, Kit.frame(cfg, angle, ring - A.ledge.Z / 2, y + A.lamp.Y / 2, A.lampAt), { color = C.glowNeon, material = Enum.Material.Neon })` | B01 L1184 | +8 |
| Gate pillars and disc | R5:128 | Tile the tower blocks (code below; critique S14: keep the part in a local). Two moon bars (1 × 14 × 1 and 14 × 1 × 1, `roof`) in front of the disc. `gate.moonAt` 13 → 18 (the moon still fits under the arch blocks: 10-26 against undersides 26-31); `gate.light.at` 13 → 28, so the bulb no longer dots the disc. New `gate.moonBar = 1`, `gate.moonBarLength = 14` | B01 L1117-1133 | +2 (+24 textures) |
| Moon window under the horizon | R4:97 | `moonAt` 18: from the middle floor the moon shows 3.2° instead of 0.8° | | |
| Waterwheel hidden, then floating | R4:103; critique S9 | Overshot wheel: `mill.wheelAt` 12 → **22** (band 47-69; 6.5° from the middle floor, was 1.5°). A flume from the fall's upper sheet to the wheel's top, and a 4-wide water sheet from under the lowest paddle to the stream. At v001's 30 the wheel hung on the roof line, 19 studs over the stream with no water leaving it. Config and code below | B01 L1134-1154 | +3 |
| V-shaped dragonflies | R2:45 | Flat wings on the grid; wings at **±2.5** (critique S12: at ±2.6 they left a 0.1 gap to the 1-wide body). Kit rows below | B02 kit L1355-1359 | 0 |
| Geode as dark as the wall | R3:74 | `geodeA` (64,100,112) → (96,128,146); `geodeB` (48,80,92) → (78,108,128): 0.16 lighter than the wall in Oklab (was 0.06) | B02 L1291-1292 | 0 |
| Pink in Crystal Falls | hard rule (pink hues 330-25° with chroma ≥ 0.08 are biome 1's) | `rose` (255,186,216) is h 351, C 0.088; `roseDark` C 0.117; `flowerA` the same. New: `peach` (255,208,176) h 56, `peachDark` (226,160,130) h 45, `flowerA` (214,196,255). Rename every "rose" key: `pastels` (L1266), pillar 214 (L1365), kit shards (L1310, L1314), wall crystals (section 6.2) | B02 L1266-1365 | 0 |
| Kit pools brighter than the falls | map B02 D | `Pool.Water` "glowNeon" → "waterNeon" | B02 L1328 | 0 |
| Near-black in Crystal Falls | map B02 D | `recess` (46,42,96), luminance 0.031 → (76,72,138), 0.080. Backdrop's lowest band: `{ 12, "back5", tile = true }` → `{ 12, "rockFoot", tile = true }` with `rockFoot = Color3.fromRGB(30, 88, 100)` (0.031 → 0.082) | B02 L1262, L1298 | 0 |
| Terrace ground flat lime | R4:102 | Optional: our soft tile on the cap tops, `Art.tileWall`-style along each side. The checker turns 15° at every side joint; test on one terrace first | BiomeBuild L145-147 | 0 (+~70 textures) |
| Sun blob in the up view | R5:130 | Deferred. The sun must stay overhead (underground rule); hiding the disc needs a `sky` group in the presets and AmbienceTools, and the Sky object is shared with the hub | | |
| Two identical signs at the stop | R3:81 | Optional: the right landing sign becomes "next: <name>" and loses its `BiomeNameplate` tag; `WorldChecks.biomeMarkers` then wants 4, not 5 | BiomeBuild L243-248; WorldChecks L35 | 0 |

**Windows, config (`B01.windows`, L1179-1180):**

```lua
	windows = { angles = { 32, 46, 112, 138, 174, 244, 300 }, at = { 34, 22, 40 }, frame = Vector3.new(6, 6, 1), pane = Vector3.new(4, 4, 0.4), bar = Vector3.new(1, 0, 0.4) }, -- square paper windows with a cross of 1-stud bars (CP2: round orange windows read as coins)
```

**Windows, code (replaces Biome01 L273-288).** `Biome.onWall` puts each window on the wall's flat face: at 112° (7° off a side's middle) `Kit.frame` would leave it 1 stud in front of the wall.

```lua
	-- square paper windows with a cross of bars, on the back wall's flat face (CP2 review R4:106, R5:127)
	local W = B.windows
	local wm = Art.model("WallWindows", "wall_window", B.name)
	wm:SetAttribute("LF_AllowFloat", true)
	for n, angle in W.angles do
		local y = mid.floor + W.at[(n - 1) % #W.at + 1]
		local f, g, b = W.frame, W.pane, W.bar
		Kit.box(wm, "Frame", f, Biome.onWall(cfg, angle, back.inner, f.Z / 2, y), { color = C.roof })
		Kit.box(wm, "Pane", g, Biome.onWall(cfg, angle, back.inner, f.Z + g.Z / 2, y), { color = C.paper })
		local barAt = Biome.onWall(cfg, angle, back.inner, f.Z + g.Z + b.Z / 2, y)
		Kit.box(wm, "Bar", Vector3.new(b.X, g.Y, b.Z), barAt, { color = C.roof })
		Kit.box(wm, "Bar", Vector3.new(g.X, b.X, b.Z), barAt, { color = C.roof })
	end
	Art.pivotBottom(wm, Kit.frame(cfg, 0, back.inner, mid.floor))
	wm.Parent = parent
```

**Gate towers, code (replaces Biome01 L145-152):**

```lua
	for _, sx in { -1, 1 } do
		local y = 0
		for i, s in T.tower do
			local block = box("Tower", s, sx * T.towerSide, y, 0, { color = if i % 2 == 1 then C.stone else C.stoneDark })
			block:SetAttribute("Element", "hero")
			for _, face in { "Front", "Back", "Left", "Right" } do
				Art.tileWall(cfg, block, face, false) -- our soft tile on every side (CP2 review R5:128: untextured taupe)
			end
			y += s.Y
		end
		box("TowerCap", T.towerCap, sx * T.towerSide, y, 0, { color = C.moss })
	end
```

and after the moon (L159-162):

```lua
	-- two bars across the moon's face, so the disc reads as a window (R5:128)
	local front = (T.moonDepth + #T.moon * T.moonStep) / 2
	box("MoonBar", Vector3.new(T.moonBar, T.moonBarLength, T.moonBar), 0, T.moonAt - T.moonBarLength / 2, front + T.moonBar / 2, { color = C.roof })
	box("MoonBar", Vector3.new(T.moonBarLength, T.moonBar, T.moonBar), 0, T.moonAt - T.moonBar / 2, front + T.moonBar / 2, { color = C.roof })
```

**Mill, config (`B01.mill`, L1134-1154):**

```lua
		wheelAt = 22, -- its middle above the terrace: its top (33) meets the flume; 6.5 degrees from the middle floor (CP2: 12, 1.5 degrees; v001: 30, a dry wheel on the roof line)
		flume = { width = 4, height = 2, wall = 1, water = 0.5, side = 1.5, gap = 0.1 }, -- a flume from the fall's upper sheet to the wheel's top, and a sheet as wide from the wheel's foot to the stream
```

**Mill, code (after the axle, Biome01 L197):**

```lua
	-- an overshot wheel (CP2 review R4:103): a flume brings water from the fall's upper sheet to the wheel's top, and a
	-- sheet runs from under its lowest paddle to the stream (critique S9: a dry wheel high over the stream read as floating)
	local Fl = T.flume
	local wheelTop = T.wheelAt + T.wheel / 2
	local sheetFront = L.terraces[3].inner - cfg.Shared.capOverhang - B.fall.sheet -- the fall's upper sheet, its pit side (a ring)
	local zFar = T.out - sheetFront + Fl.gap -- in the house's frame +Z points at the pit
	local length = wz - zFar
	local x = T.wheelSide + Fl.side -- over the wheel, inside the stream's width
	Kit.box(m, "Flume", Vector3.new(Fl.width, Fl.height, length), base * CFrame.new(x, wheelTop + Fl.height / 2, zFar + length / 2), { color = C.woodDark })
	Kit.box(m, "FlumeWater", Vector3.new(Fl.width - Fl.wall * 2, Fl.water, length), base * CFrame.new(x, wheelTop + Fl.height + Fl.water / 2, zFar + length / 2), { color = C.water })
	local foot = T.wheelAt - T.wheel / 2 - T.paddle.Y / 2 -- under the lowest paddle
	local stream = B.fall.stream
	Kit.box(m, "WheelWater", Vector3.new(Fl.width, foot - stream, B.fall.sheet), base * CFrame.new(x, (foot + stream) / 2, wz), { color = C.fall }):SetAttribute("Element", "flow")
```

Checks (Computed): the flume is 21.3 long (ring 104.4 to 0.1 in front of the upper sheet at 125.8), at band 69-71, beside the house's three roofs (x 10-14 against their half-widths 9, 6.5 and 3.5). The wheel water runs band 36.5-46.5 at along −3 from the fall's line, inside the stream (±5).

**Dragonfly kit rows (`B02.kit.Dragonfly`, L1355-1359):**

```lua
		Dragonfly = { -- a blocky dragonfly: a body and four flat wings on the grid; it hangs still in the air (no scripts)
			{ "Body", 1, 1, 4, 0, 0, 0, "glowNeon", { neon = true } }, { "Head", 1, 1, 1, 0, 0, -2.5, "lilac" },
			{ "Wing", 4, 1, 2, 2.5, 0, -1, "aqua" }, { "Wing", 4, 1, 2, -2.5, 0, -1, "aqua" },
			{ "Wing", 4, 1, 2, 2.5, 0, 1.2, "lilac" }, { "Wing", 4, 1, 2, -2.5, 0, 1.2, "lilac" },
		},
```

The glowing body is about 13% of the dragonfly's faces (under a sixth).

---

## 12. What this spec could not settle

1. **The lower terrace: option A or B** (section 8). A answers #42 (R5:119) and costs 3.9% of #50's frame (R3:60, high) plus a bible change; B costs nothing Max owns and answers #42 only in part. Max decides.
2. **The cap colour** (section 5.4). Max decides now: (176,222,150), or keep the lime.
3. **Crystal Falls' floor** (section 2). Only if the stage-1 render reads it as black: keep `#293836`, or a floor lighter than the wall such as `#5A706E`. Raising the ambient is off the table.
4. **The pagoda, gate and mill stay under the top floor's horizon.** The lead is 108 tall with option A (104 with B), and the bible wants it 1.5 times the next tallest: the pagoda (56 tall, top band 92) may grow to 72 (A) or 69 (B). Raised 16 studs, only its spire clears the horizon (band about 99 at its ring). A 24-stud platform would make it 80 tall, 1.35 times: that breaks the rule. So the E and W first sight rests on the big lanterns and the sluice; a raised pagoda is optional and gives little.
5. **New Neon colours need chart rows:** `skyGlow` (120,110,86). `trimGlow` is on the chart (x0.5 → `#00DA79`), but under the surface preset only. The markers now use chart values (section 10).
6. **R3:64** (Blossom Valley's tree dominating Crystal Falls' raised views) is not fully answered. The tree's undersides are now C 0.115 (v001: 0.163), which should help. Check #51 and #59. A stalactite fringe at the pit edge would have to sit inside ring 64 or repeat every few degrees.
7. **Density.** Halving the props concentrates them. If the re-shoot reads sparse, give Pagoda Hill, Moon Gate Falls and Mill Falls (B01) or the four non-hero places (B02) five groups each, still inside the places.
8. **Overlaps** are checked in plan from config numbers (0 pairs in both biomes and both options), not in Studio. `Dev.run("overlaps", ...)` decides.
9. **Hub items** the council tied to the score (the "???" rows, empty flats, pink path, stall hues, stock sky) are outside this spec.

---

## 13. Order to apply

Each step ends with `Dev.run("biome", 1)`, `Dev.run("biome", 2)`, `Dev.run("checks", true)` and `Dev.run("overlaps", ...)` for the biome touched.

0. **Max:** option A or B (section 8); the cap (section 5.4). Neither blocks steps 1-2.
1. **Colours and plates (config only):** the B01 table in section 5.2; B02 plates (section 10), rose → peach, geode, recess, rockFoot, trimGlow, stalA/stalB; Shared ruler colours. Re-shoot #21 #30 #38 #50 #59 #67, sample the value ladder (section 5.4's check) and Crystal Falls' floor and darker squares (section 2). Make the Neon chart row for `skyGlow` now; re-measure `trimGlow` under the Crystal Falls preset.
2. **BiomeBuild:** both trims in the 1-stud form, the lowest stripe as a band, the plate corners (section 9); the emitter's size jitter (section 11).
3. **B01 lower terrace:** only with option A. Rebuild B01 and look at #42 and #37, then #50, #51 and #59.
4. **The lead tree** (section 3), with its lanterns, the sky glow and the light. Run the #21 capture check (section 3.2).
5. **Places** (section 6): groups, placements, wall and air lists for both biomes, the 90 → 125 fall, far ranges, LipGardens (or LipGardenTall) and Shores.
6. **Ceilings and first sight** (sections 4 and 7): B01 kit lanterns, puffs and clusters; the sluice spring; B02 stalactites, crystal clusters, pillar tops and roots; the crown with its anchors.
7. **Next-biome marker** (section 10): `Dev.run("shared")`.
8. **Polish** (section 11): streaks, windows, alcove lamps, gate, mill, dragonflies, kit pools.
9. **Measure:** the #21 capture check (one dome, 3:1 or narrower, ΔL ≥ 0.15) and the value check on #30 and #38; `BandTests.views(cfg, 1)` and `(cfg, 2)`, reported (expected: B01 canopy 29 / 76 / 100%, B02 crown 59% from the top floor; `hanging` seen from the top floor; `hero` > 0% in both). Then the CP2 council set plus the fix views (sections 2-11), phone shots judged at 667 × 375, and the collision audit in the evidence (Sk's gate 3).

---

## 14. Budget (estimate, Computed from the part counts above; `Dev.biome` reports the real ones)

| Area | Parts | Instances | Point lights | Emitters | Textures |
|---|---|---|---|---|---|
| Blossom Valley, CP2 (Measured) | 1,865 | 2,304 | 5 | 16 | 197 |
| Blossom Valley, after | **≈ 1,507** (−358) | **≈ 1,876** (−428) | 5 | 17 | 221 |
| Crystal Falls, CP2 (Measured) | 2,465 | 3,006 | 5 | 19 | 221 |
| Crystal Falls, after | **≈ 1,822** (−643) | **≈ 2,229** (−777) | 5 | 18 | 221 |
| Shared, CP2 → after | 58 → 60 | 68 → 70 | 0 | 0 | 0 |
| Built world (with the hub at CP2) | 8,002 → ≈ 7,003 | 9,755 → ≈ 8,550 | | | |
| Phone limit per biome | | 10,000 | 12 | 40 | none |

Blossom Valley parts by change: lead +17; groups −424; ceiling −30; sluice spring +10; trim +70; windows −12; banners −10; alcove lamps +8; gate +2; mill +3; streaks +12; petals −1; far mountains −3. Instances also: models −79 (groups −83, ceiling +4), folders −16, textures +24, emitters +1. The kit gains 3 lantern models (34 parts) in `ReplicatedStorage`, outside the biome.

Crystal Falls parts by change: crown +11; groups −689; ceiling −49; pillar roots +12; trim +70; wall crystals −5; dragonflies −6; motes −1; streaks +14. Instances also: models −114, folders −19, emitters −1.

No light is added, none casts shadows, and every new decor part keeps `Kit.box`'s defaults (CanCollide, CanTouch and CanQuery off). The trim's new pieces collide, as the trim always has. Every new part stays at ring 65 or more below the surface.

---

## 15. Changes from v001

Applied from the critique (`fix_b01_b02_spec_critique_v001.md`):
- **M1, the dome as a bar:** side lobes lowered so the top floor sees one dome (19.8° × 7.7°, 2.6:1; v001 39.8° × 8.0°). I used 88/90, not the critique's 92/94: at 94 the right lobe still showed a 2.0°-tall sliver along the floor line. Branches rerouted to start at the trunk's face (the critique's would have floated 3 studs from it). The right lobe's lantern moved under the low clump (with the mid clump raised it would have hit it). Balconies at 168 and 212 became low groups. The 50% share target became a capture check on #21.
- **M2, the value ladder:** the critique's hero, haze, blossom, wall, cloud and far colours. Also: the ceiling 0.809 → 0.746 (at 0.809 the ceiling puffs sat ΔL 0.011 from it); `paper` 0.951 → 0.888 and the moon 0.956 → 0.913, so the big lanterns and the moon disc stay under the dome's light layers; `trunkA` lifted to keep the trunk's two tones.
- **M3:** the sky glow moved to ring 76 (visible 100 / 100 / 79% from the top, middle raised and bottom raised views; v001's 100 / 0 / 2%).
- **M4:** Crystal Falls Shore 50 → 44, Shore 102 → 110, terrace spot 37.5 → 20 (0 overlap pairs).
- **M5:** the lower terrace became a choice (A or B) with A's cost to #50 (18.3% → 22.2%) and a tall lip garden for B.
- **M6:** Blossom Valley's trim in the 1-stud form.
- **M7:** B01 ceiling rebuilt: one big lantern per place (pagoda, moon, mill) as kit models, one-layer puffs, paper lanterns. The west spring is 14 wide in a sluice frame of `woodDark`, not `stoneDark` (stoneDark sits within ±0.045 of the haze behind it).
- **M8:** Crystal Falls' plate mid-dark (56,104,110); Blossom Valley keeps a dark plate, lifted to (124,66,92). No light plates.
- **M9:** `trunkB` and `roof` lifted over the near-black line.
- **S1-S18:** crown band 5 tall with 6 × 10 points and 3 × 3 jewels (S1); mid clump at 76-84 (S2); pastel crystals with a 2-stud tip (S3); 4-wide crystals at the springs (S4; the move to rings 120-135 was not needed); stalactite turns 0 and 45, and the pillar's root crystals at 45 (S5); anchor plates instead of the halo, and no chain links (S6); marker scale per biome (S7); three tall balconies at scale 0.8 and far mountains in three ranges (S8); mill wheel at 22 with water (S9); two floor options instead of an ambient raise (S10); the cap to Max now at (176,222,150) (S11); wings ±2.5 (S12); 1-stud window bars (S13); the gate's part kept in a local (S14); text fixes (S15: 4 LipGardens and 64 parts, the lobes span 66, CrownEast, and `clumps` gone in favour of `puff`); the 1.5× statement corrected (S16); plate corners closed (S17); the darker-squares check (S18).

Also changed while applying them:
- CrownEast moved 136° → 133° and ArchFall's ring 154 → 152, so the larger roots stay 20 studs clear of the crown and inside the far wall.
- Windows use `Biome.onWall`, so none stands off the wall near a corner.
- The petal plate under the tree shrank to 20 × 24, to fit between the side lobes.
- `WorldConfig` line numbers re-read at 17:20 (14 higher than v001's in the biome blocks).
- Budget: B01 ≈ 1,507 parts / 1,876 instances (v001 1,508 / 1,880); B02 ≈ 1,822 / 2,229 (v001 1,805 / 2,212).

---

Sources read for this spec: v001 and the critique; the scratchpad maps (`map_findings`, `map_framework`, `map_bible`, `map_b01`, `map_b02`, `map_vault`); `WorldConfig.luau` (L396-411, L910-1598, read at 17:20), `Biome01.luau`, `Biome02.luau`, `BiomeBuild.luau`, `Art.luau`, `SharedBuild.luau` (in full), `Kit.luau` L1-130, `Shots.luau` L40-79; `render_check_v001.md`. Scripts: the critique's `geom.py` (camera model, azimuth corrected), `overlaps.py` (rule, with the v002 lists) and `colours.py`; `p3spec/geo.py`, `col.py`, `lead.py`, `crown.py`; mine in `p3v2` (`col2.py`, `col3.py`, `tree2.py`-`tree4.py`, `final_tree.py`, `glow.py`, `sight.py`, `crown2.py`, `crown3.py`, `share2.py`, `clusters.py`, `overlaps2.py`, `count2.py`). Pictures seen: #21, #30, #38, #42, #50, #59.
