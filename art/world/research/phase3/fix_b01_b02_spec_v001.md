# Fix spec: Blossom Valley and Crystal Falls (Phase 3, stage 2), v001

Date: 2026-12-01. For the world session (`PHASE3_PLAN.md`, stage 2). Status: **spec only**. Nothing in the repo or in Studio was changed to write it.

Scope: the CP2 fix list P1 to P10 for biomes 1 and 2, as Max decided on 2026-12-01. The surface hub is out of scope. Every change below stays in the world session's files (`PHASE3_PLAN.md`, "Split"): `Biome01`, `Biome02`, `BiomeBuild`, `SharedBuild`, and the `Tile`, `Shared`, `B01` and `B02` blocks of `WorldConfig`. It does not touch `Art`, `HubBuild`, `HubTests` or the Hub block of `WorldConfig` (the stands session's).

Labels: **Computed** (Python on the code's own formulas; scripts in the scratchpad folder `p3spec`), **Measured** (from CP2 files), **Seen** (I looked at the CP2 picture), **Doc** (stated in a file).

Line anchors:
- `Biome01`, `Biome02`, `BiomeBuild`, `SharedBuild` are unchanged since 2026-11-30 15:19, so their line numbers are firm.
- `WorldConfig` is being edited by both sessions today. Its line numbers below are as read at 16:01 on 2026-12-01. Find each block by its key (for example `Config.B01.lead`), not by the number.
- Shot numbers (#21 and so on) are the CP2 shot indices in `shots.json` (`Dev.actions.cp2shot(n)`).

---

## 0. In short

| # | Change | Main numbers (Computed) |
|---|---|---|
| P1 | Floors: already applied in stage 1 (palette, `Tile.digSquare = 2`, the test floor's 24-sided edge). Three small follow-ups. | Crystal Falls' floor is still under the near-black line (luminance 0.036). |
| P2 | The Great Blossom Tree becomes a trunk with five rounded clumps: a low clump, a mid clump and a three-lobed dome. | Dome band 102-116, 61 wide, 8.8° tall from the top floor (83 px desktop, 41 px phone). Canopy seen from the top floor 58% (CP2: 20%). |
| P3 | First sight from the top floor: one identity piece per quadrant inside the 4-16-under strip. | Blossom Valley: N landing, E pagoda lanterns, S dome, W a high spring on the 290° fall. Crystal Falls: the crown raised to show its points (seen 64%), light pillar tops, crystal clusters over the falls. |
| P5 | Blossom Valley's value ladder by config: darker, cooler ceiling and backdrop; pale blossoms everywhere except the hero; the hero gets four colours no other part uses. | Hero top L 0.964 is the lightest large mass; ceiling 0.878 → 0.809; backdrop 0.96-0.78 → 0.87-0.72. |
| P6 | Five places per biome with empty ground between; story groups 31 → 15 (B01) and 36 → 17 (B02), 3 or 5 per place, 3 or 5 props per group. | B01 −403 parts, B02 −689 parts. |
| P7 | Ceiling dressing in clusters of 3 and 5 at places: B01 blossom clumps on stems with lanterns; B02 rock stalactites and hanging crystal clusters over the falls and beside the crown. | B01 ceiling 115 → 92 parts; B02 106 → 53. |
| P8 | Close view: Blossom Valley's lower terrace drops from +12 to +8; a lip garden (B01) or shore (B02) at ring 70 in every place. | The close view's eye (band 8.5) now sees across the lower terrace. |
| P9 | Crystal Falls' Neon stripe: 1 stud, half glow (measured render `#00DA79`, not clipped), and the lowest stripe built as an exact band so its corners close. | +64 parts (B02), +42 (B01 gets the closed corners too). |
| P4 | Light nameplates (B02 required, B01 optional); a next-biome marker panel in the notch over the last 12 studs of each band. | +2 parts in Shared. |
| P10 | Falls streaks and the high spring, particle jitter, square paper windows, lit alcoves, gate and mill fixes, flat dragonfly wings, lighter geode, rose → peach (pink rule), near-black fixes. | |

Budget after all of it (estimate, section 13): Blossom Valley about 1,508 parts and 1,880 instances, 5 lights, 17 emitters; Crystal Falls about 1,805 parts and 2,212 instances, 5 lights, 18 emitters. Both are far under the phone budget (10,000 instances, 12 lights, 40 emitters).

---

## 1. Geometry this spec uses (Computed)

**Band coordinates.** Heights are studs above the band's bottom ("band y"), as the `B01` and `B02` headers say. Ceiling 120; trim ring 120-128.

| | Blossom Valley | Crystal Falls |
|---|---|---|
| Band bottom (world y) | -144 | -272 |
| Top / middle / bottom test floor (band) | 104 / 60 / 4 | 104 / 60 / 4 |
| Default camera above the floor | 7.74 (head 4.5) | 7.74 (head 4.5) |
| Terraces (floor, rings) | T1 12 → **8** (P8), 64-96; T2 36, 96-128; T3 88, 128-160 | T1 8, 64-128; shelf 64, 128-160 |

**What the floor hides.** Studs below the floor's top at which the floor's edge cuts the view, by ring. Camera = the default camera on the look axis; Head = the `BandTests` eye at the pit centre.

| Ring | 66 | 70 | 78 | 86 | 96 | 104 | 112 | 128 | 140 | 160 |
|---|---|---|---|---|---|---|---|---|---|---|
| Camera | 0.2 | 0.6 | 1.4 | 2.2 | 3.3 | 4.1 | 4.9 | 6.5 | 7.7 | 9.8 |
| Head | 0.1 | 0.4 | 1.0 | 1.5 | 2.2 | 2.8 | 3.4 | 4.5 | 5.3 | 6.8 |

So from the top floor (band 104) a piece at ring 70 is seen above band 103.4, and one at ring 160 above band 94.2. The level frame's top edge reaches band 72 at ring 86 from the bottom floor, and band 128 from the middle floor.

**Measures used for targets.**
- "Seen %" is the `BandTests.views` share: the pit-facing face area of parts with an `Element` attribute in line of sight from the head at the pit centre (only the shell and the floor block). My model of it gives the CP2 numbers back: Blossom Valley lead 19.5 / 69.1 / 99.5% (Measured 20 / 69 / 100) and the Glimmer Crown 56.9% (Measured 57).
- Angular size is from the default camera (pitch -3.56°, 70° vertical field, 753-px frame; phone 375 px). The vault's landmark rule: 3-5° where needed; under 2° is a speck on a phone.

---

## 2. P1. Dig floors (decision 2): applied in stage 1; three follow-ups

**Answers:** R5:120, R5:126, AD lines 12/13, PA 36, Sk 54/56, R2:40.

**Already done today (Doc, read 15:44-15:48):**

| What | Where | Value |
|---|---|---|
| Palettes | `BiomePalette.luau` L15-16 (B01), L31-32 (B02); bible L82, L147 | B01 digBase (121,98,102) `#796266`, alternate (103,83,87); B02 (41,56,54) `#293836`, alternate (30,41,40) |
| Finer squares | `WorldConfig` `Config.Tile.digSquare = 2` (L407) | 2-stud squares; a 4-stud dig cell holds 2 × 2 |
| Test floor | `Shots.luau` L44-76 | Round disc with the tile at period 4 on the world grid, plus `TestFloorEdge`: a 24-sided `Kit.ringSolid` from ring 62.25 to 63.98, sunk 0.05 under the disc's top, filling the corners |

The edge ring is untextured. It shows only in the 24 corner crescents outside the disc (0.23 studs wide at a side's middle, 0.78 at a corner). That reads as a thin plain rim. It is the "24-sided disc matching the wall" in effect; I see no need to rebuild it.

**Follow-ups:**
1. **Crystal Falls' floor is under the near-black line.** `#293836` has luminance 0.036, and its tile's dark squares (30,41,40) 0.020. The hard rule asks for about 0.07. Max decided the colour, so this spec does not change it. Stage 1's rendered check decides. If it reads black on #50, #66 or #71, the cheapest fix is more ambient in `BiomeAmbience.presets.CrystalFalls` (Ambient 150,168,188 → 170,186,204). Dug sides will be near-black either way; that is for the scripting handoff (a light on the player).
2. **The plug of the partly dug test** (`BandTests.plug`, L90) is still plain digBase with no tile. It shows only from inside the hole (#75, #76, #99). Leave it.
3. **For the scripting handoff:** a real dig block carries the biome's overlay on its top face at `StudsPerTile = 2 × Tile.digSquare = 4`, offsets 0. One image per 4-stud cell then lands on the world grid by itself. The block colour is digBase; the darker squares come from the overlay. (`Swatch.paletteWalls` L353-360 still alternates base and alternate per block, the old look.)

**Views:** #21 #50 #42 #71 #94 #97, plus #33 #66 #95 #98 #82 #86. **Parts:** 0 in the biomes.

---

## 3. P2. Blossom Valley's lead tree as rounded blocky clumps (decision 4)

**Answers:** R4:93 and R4:94 (first sight: a flat bar), R4:96 (camera jammed under flat planes), R5:117 (bottom floor sees a trunk and two plates), R4:100 (the hero's pink shared with the ceiling), AD lines 7 and 14 ("a recognisable cherry silhouette with a trunk and 3 distinct canopy blobs; add a backlight glow").

**Kept (decision 4):** angle 190, out 86, terrace 1, top just under the ceiling (old tuft top at band 116.6; new dome top at band 116, 4 under the ceiling). The keep-outs round the tree stay (P7 moves them into the cluster lists).

### 3.1 Design (all sizes on the 2-stud grid; heights in band y)

The tree's frame is `Kit.frame(cfg, 190, 86, band bottom)`: x along the ring (clockwise), z towards the pit. Nothing comes nearer the axis than ring 70 (z ≤ 16).

| Piece | Along x | Band y | z (to pit) | Width × depth | Layers (bottom first) | Parts |
|---|---|---|---|---|---|---|
| Root | 0 | T1 floor (8) | 0 | 16 × 4 × 16 | trunkB | 1 |
| Trunk | 0 | T1 floor to 102 | 0 | 10 × 8 × 10 segments, alternating trunkA / trunkB | | 12 |
| Low clump | -15 | 38-48 | 0 | 30 × 24 | L10 | 8 |
| Mid clump | +13 | 64-72 | +2 | 24 × 20 | L8 | 8 |
| Dome, left lobe | -21 | 104-114 | 0 | 22 × 28 | L10 | 8 |
| Dome, centre lobe | 0 | 102-116 | 0 | 30 × 32 | L14 | 10 |
| Dome, right lobe | +21 | 102-112 | -1 | 22 × 26 | L10 | 8 |
| Branches (4) | -11 / +10 / -16 / +16 | 34-38 / 60-64 / 100-104 / 98-102 | 0 | lengths 12 / 10 / 14 / 14, 4 thick | trunkB | 4 |
| Lanterns (5) | see config | hang from the dome and mid clump | | body 4 × 4 × 4 | `paperLantern` | 25 |
| Backlight `SkyGlow` | ring 114 | 119-120 (under the ceiling) | | stepped round, 28 across | Neon `skyGlow` | 3 |

Each clump layer is two crossed slabs with cut corners (the wall windows' trick, B1 L281-285), so it reads round from every side and stepped from the side.
- L8: under (inset 3, 2 tall), body (0, 2), light (2, 2), top (5, 2); cut 3.
- L10: under (4, 2), body (0, 4), light (2, 2), top (6, 2); cut 4.
- L14: under (4, 2), body (0, 6, cut 5), light (2, 2, cut 5), light (5, 2), top (9, 2, cut 3).

Colours: under = `leadUnder`, body = `leadBody`, light = `leadLight`, top = `leadTop` (P5). Light tops, darker undersides, and a pink no other part uses.

The front outline of the dome is three stepped lobes, 61 studs wide (old top crown: 60), centre higher (116) than left (114) and right (112). From the side it is a 14-stud stepped mound that crosses both eye lines (camera 111.74, head 108.5), so the top floor sees an outline, not a bar.

**Backlight.** A stepped round Neon disc set into the ceiling behind the dome (ring 100-128, angle 190 ± 7°): slabs 28 × 1 × 12, 20 × 1 × 22, 12 × 1 × 28. From the bottom and middle raised views (#38, #30) it sits behind and above the dome's top edge; from the top floor it is a thin glowing line over the dome. Colour `skyGlow` (120,110,86): Neon roughly doubles it to about (240,220,172), under clipping. **It needs a Neon chart row before adoption** (`render_check_v001.md` L106: any new glow colour needs one). The real light `LeadLight` moves to band 96, 8 in front of the trunk (range 40, brightness 1.0), so it lights the dome's underside and the ceiling round it.

### 3.2 What each floor sees (Computed)

| From | What shows | Size |
|---|---|---|
| Top floor, S look | The dome above band 103.4 | 8.8° tall (83 px desktop, 41 px phone), 40.8° wide |
| Middle floor, S look | The whole dome (band 102-116) and the mid clump | dome 7.8° tall; mid clump 5.2° |
| Bottom floor, S look | Trunk from band 8, the low clump (34-44 above the bottom floor) | low clump 5.9° tall, 19.8° wide |

`BandTests` shares (Computed, my model; the trunk, root and branches get `Element = "leadTrunk"`, the clumps `Element = "lead"`):

| | Top | Middle | Bottom |
|---|---|---|---|
| CP2 (trunk + crowns, one element) | 19.5% | 69.1% | 99.5% |
| New, canopy (`lead`) | **58%** | 76% | 100% |
| New, trunk counted in (the CP2 definition) | 36% | 63% | 100% |

The 50% target holds for the canopy. Counted the CP2 way it cannot: a standing tree shows at most its top 13-16 studs from the top floor, and the trunk alone is 940 of the 2,000 studs² CP2 measured. The two-element tagging makes the share say what a player sees on entry. Report both numbers on the re-shoot.

### 3.3 Config: replaces `Config.B01.lead` (WorldConfig L1068-1087)

```lua
	-- the Great Blossom Tree (decision 4, 2026-12-01): a trunk from the lower terrace and five rounded clumps; its dome
	-- crosses the top floor's eye line, its low clump is what the bottom floor sees. Heights are studs above the BAND's bottom.
	lead = {
		angle = 190, out = 86, terrace = 1,
		trunk = Vector3.new(10, 8, 10), -- one trunk segment; segments alternate two browns from the terrace up to trunkTop
		trunkTop = 102, -- the dome's underside
		rootFlare = Vector3.new(16, 4, 16),
		branch = 4, -- a branch's thickness
		branches = { { -11, 34, 12, 0 }, { 10, 60, 10, 0 }, { -16, 100, 14, 0 }, { 16, 98, 14, 0 } }, -- { along, bottom, length, towards the pit }
		layers = { -- a clump's layers, bottom first: { inset, height, corner cut, colour key }
			L8 = { { 3, 2, 3, "leadUnder" }, { 0, 2, 3, "leadBody" }, { 2, 2, 3, "leadLight" }, { 5, 2, 3, "leadTop" } },
			L10 = { { 4, 2, 4, "leadUnder" }, { 0, 4, 4, "leadBody" }, { 2, 2, 4, "leadLight" }, { 6, 2, 4, "leadTop" } },
			L14 = { { 4, 2, 4, "leadUnder" }, { 0, 6, 5, "leadBody" }, { 2, 2, 5, "leadLight" }, { 5, 2, 4, "leadLight" }, { 9, 2, 3, "leadTop" } },
		},
		clumps = { -- { name, along, bottom, towards the pit, width along the ring, depth across it, layers }; none nearer the axis than ring 70
			{ "LowClump", -15, 38, 0, 30, 24, "L10" },
			{ "MidClump", 13, 64, 2, 24, 20, "L8" },
			{ "DomeLeft", -21, 104, 0, 22, 28, "L10" },
			{ "DomeCentre", 0, 102, 0, 30, 32, "L14" },
			{ "DomeRight", 21, 102, -1, 22, 26, "L10" },
		},
		lanterns = { -- { clump, along, towards the pit, cord }: paper lanterns under the dome and the mid clump
			{ "DomeCentre", -6, 10, 6 }, { "DomeCentre", 8, 8, 10 }, { "DomeLeft", -22, 6, 8 }, { "DomeRight", 22, 4, 12 }, { "MidClump", 14, 6, 6 },
		},
		skyGlow = { ring = 114, thickness = 1, slabs = { { 28, 12 }, { 20, 22 }, { 12, 28 } } }, -- the backlight in the ceiling behind the dome
		light = { range = 40, brightness = 1, at = 96, out = 8 }, -- band y, studs in front of the trunk
	},
```

### 3.4 Code: replaces `lead()` (Biome01 L51-89)

```lua
-- A rounded blocky clump: stacked layers, each two crossed slabs with cut corners (as the wall windows), so it reads
-- round from every side. Returns nothing; every slab is part of the lead (Element "lead", Foliage).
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
	local foot = L.terraces[T.terrace].floor - L.bottom -- the terrace's floor in band y
	local m = Art.model("GreatBlossomTree", "lead_great_blossom_tree", B.name)
	m:SetAttribute("Landmark", "lead")
	local base = Kit.frame(cfg, T.angle, T.out, L.bottom) -- heights below are band y
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any): Part
		local p = Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z), look)
		p:SetAttribute("Element", "leadTrunk") -- measured apart from the canopy (BandTests): a standing trunk is never seen from the top floor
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
		local c = byName[l[1]]
		paperLantern(m, base * CFrame.new(l[2], c[3], l[3]), l[4], B.lanterns, C)
	end
	-- the backlight: a stepped round glow set into the ceiling behind the dome (CP2 council, AD line 14)
	local G = T.skyGlow
	for _, s in G.slabs do
		Kit.box(m, "SkyGlow", Vector3.new(s[1], G.thickness, s[2]), Kit.frame(cfg, T.angle, G.ring, L.ceiling - G.thickness / 2), { color = C.skyGlow, material = Enum.Material.Neon })
	end
	Art.pivotBottom(m, Kit.frame(cfg, T.angle, T.out, L.terraces[T.terrace].floor))
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, T.light.at, T.light.out), T.light, C.glow, C.glowNeon).Name = "LeadLight"
end
```

The `paperLantern` helper (L23-31) stays; the lantern sizes change with `B01.lanterns` (P7). The model's lowest part is the root on the terrace, so the floating audit holds. The Blender export of the old lead (`art/world/blender/export/*.json`) goes stale.

**Views:** #21 #30 #38 #84 (council), plus #22 #29 #37 #41 #45 #83 #93. **Parts:** 69 → 87 (+18). Lights 1 (moved). Emitters 0.

---

## 4. P3. First sight from the top floor (both biomes)

**Answers:** R4:93, R4:94, R4:99 (B01's four top views interchangeable), R3:60, R3:63, R3:64, R3:65 (B02's four top views near copies), Sk line 55, `CP2_REPORT.md` L114-117.

**The limit (Computed).** From the top floor everything visible lies between the floor's sightline and the ceiling: at most about 15% of the frame. Sk's "30 to 50% of frame height" cannot happen there without a camera change. So each quadrant gets one identity piece inside the strip: big, bright and shaped, 4-16 studs under the ceiling, mostly at rings 64-90. The heroes on terrace 2 (pagoda top band 92, gate 83.6, mill 71) cannot clear the horizon (band 100-101 at their rings) without about +20 studs, which would break the bible's rule that the lead is 1.5 times the next tallest. So the E and W quadrants of Blossom Valley show their place through the ceiling cluster (P7) and a high spring instead.

### 4.1 Blossom Valley: one piece per look

| Look | Identity piece | Where | Size from the top floor (Computed) |
|---|---|---|---|
| N | The landing (deck, rails, lamp) and the rail | as built | deck and rails 2.4° tall, 22° wide |
| E | **Pagoda lanterns**: three square Neon lanterns in the Pagoda Hill cluster (P7) | angles 54-76, rings 67-92, bodies 6-12 under the ceiling | body 4.2° tall (20 px phone), whole lantern 8.3° |
| S | **The dome** (P2) | 190, rings 70-102 | 8.8° tall, 40.8° wide |
| W | **A high spring on the 290° fall**: the water now leaves a stone lip at band 112 on the backdrop and falls to the balcony | 290, ring 158.4 | sheet and lip 7.3° tall (34 px phone), 3.4° wide |

Plus the blossom-clump clusters of P7 at Pagoda Hill, Moon Gate Falls and Mill Falls, none at north or round the tree. Each top-floor look now differs.

**High spring (W): config, added to `Config.B01.fall` (L1144-1161):**

```lua
		high = { angles = { 290 }, top = 112, spring = Vector3.new(14, 4, 3), springFoam = Vector3.new(10, 1.4, 2.4) }, -- the mill's fall starts high on the backdrop, so the W look from the top floor has a landmark
```

**Code, in `falls()` (Biome01 L205-242), after the `FoamLow` box (L224):**

```lua
		-- the mill's fall leaves a stone lip high on the backdrop and runs across the balcony to the source (first sight, W)
		local H = F.high
		if H and table.find(H.angles, angle) then
			local wall, yTop = B.backdrop.ring, L.bottom + H.top
			Kit.box(m, "SpringHigh", H.spring, at(wall - H.spring.Z / 2, yTop + H.spring.Y / 2), { color = C.stone })
			Kit.box(m, "SpringFoamHigh", H.springFoam, at(wall - H.spring.Z - H.springFoam.Z / 2, yTop - H.springFoam.Y / 2), { color = C.foam })
			Kit.box(m, "SheetHigh", Vector3.new(F.width, yTop - back.floor, F.sheet), at(wall - F.sheet / 2, (yTop + back.floor) / 2), { color = C.fall }):SetAttribute("Element", "flow")
			local highFoot = Kit.box(m, "FoamHighFoot", F.foam, at(wall - F.sheet - F.foam.Z / 2, back.floor + F.foam.Y / 2), { color = C.foam })
			local streamFrom = lipBack + F.source.Z
			Kit.box(m, "StreamHigh", Vector3.new(F.width, F.stream, wall - F.sheet - streamFrom), at((wall - F.sheet + streamFrom) / 2, back.floor + F.stream / 2), { color = C.water })
			local plate = Kit.box(m, "DropSource", Vector3.new(F.width - F.dropInset, F.dropPlate, F.sheet), at(wall - F.sheet - F.dropPlate, yTop - F.dropPlate / 2), { color = C.foam, transparency = 1 })
			local d = table.clone(F.drops)
			local speed = (d.speed[1] + d.speed[2]) / 2
			d.lifetime = { (yTop - back.floor) / speed * 0.85, (yTop - back.floor) / speed }
			emitter(plate, B.texture.square, d, "Bottom", C.foam, C.fall, "Drops")
			emitter(highFoot, B.texture.smoke, F.mist, "Top", C.foam, C.foam, "Mist")
		end
```

Clear of the far mountains at 268 (257-279) and 306 (297-315), and of the Balcony group at 262. **Parts +6, emitters +2.**

### 4.2 Crystal Falls: one piece per look

| Look | Identity piece | Size from the top floor (Computed) |
|---|---|---|
| N | Pillar 30 with a **light lilac top**; the Organ stalactite cluster over the organ (326) | pillar top 10.1° tall; stalactites 9.9° |
| E | Pillar 112, light aqua top; Geode Hall's top; the geode stalactites (100) | pillar 9.9°; geode 3.5° |
| S | **The Glimmer Crown raised** (below); pillar 214, light peach top | crown band 4.8°, its first points 3.6° more |
| W | Twin Falls Arch keystone; pillar 287, light ice top; the crystal cluster over the arch's spring | arch 6.7°; pillar 9.9° |

**Glimmer Crown.** Today the band hangs 7-15 under the ceiling, exactly at the eye line, and the points hang below the floor's sightline: a box with lights (R3:63, "a bus or a TV"). Raise it so the hanging points show:

| `Config.B02.lead` key (L1372-1416) | Old | New |
|---|---|---|
| `chain` (L1374) | 7 | 3 (band 3-11 under, band y 109-117) |
| `chainLinks` (L1378) | 2 | 1 (one link fits a 3-stud chain) |
| `crest` (L1387) | `{ height = 4, side = 2.6, tip = 1.6 }` | removed (no room over the band) |
| `halo` | (none) | `{ thickness = 1, slabs = { { 48, 20 }, { 20, 48 }, { 40, 40 } } }`: a pale stepped plate on the ceiling the chains hang from |
| `strands` (L1392-1397) | | unchanged ends; each strand starts 4 higher, so 6 strands gain a crystal |

The first row of points (5 × 7 × 5, lilac) now hangs at band 101-108, above the sightline: the outline is a band with eight teeth below it, an upside-down crown. The first crystal of every strand shows between them. Seen from the top floor (Computed): **64%** (CP2 57%; with the band lowered to 13 under instead it would drop to 40%). The band still lies 3-11 under, inside the eye-line zone, but it now has vertical relief (the lesson's first option).

**Code, Biome02 `lead()`:** wrap the crest loop (L223-230) in `if T.crest then ... end`, and after the chains (L195) add:

```lua
	-- a pale halo on the ceiling that the chains hang from, so the crown is visibly held (CP2 review R2:38)
	if T.halo then
		for _, s in T.halo.slabs do
			hang("Halo", Vector3.new(s[1], T.halo.thickness, s[2]), 0, 0, 0, { color = C.crownRim }, 22.5)
		end
	end
```

The beam, the light (`-bandBottom - light.below`) and the jewels follow the band by themselves.

**Pillar tops.** `pillars()` (Biome02 L126-157):
- L140 makes the top segment dark. New: `{ color = if (P.segments - k) % 2 == 0 then light else dark }`, so the top segment is the light pastel and the foot dark.
- `pillar.glints` (L1364) `{ 20, 48, 76, 100 }` → `{ 20, 48, 76, 104 }`: the top glint moves to 8 under the ceiling, inside the strip.
- The leaf collar (L153; `pillar.collar` 16 × 3 × 16, L1366) becomes a rock root and three crystals (P7 code below).

**Views:** #21 #50 (council), plus #17 #19 #23 #46 #48 #52 #82 #86 and the raised #51. **Parts:** B01 +6 (spring); B02 crown −8 crests and tips, −3 links, +3 halo, +12 strand crystals and beads = **+4**.

---

## 5. P5. Blossom Valley's value ladder (config only)

**Answers:** AD lines 10 and 14 ("darken or cool the walls and ceiling by 2-3 value steps"), PA line 30, R5:116, R4:100, R4:101, map finding 0.3 (cap 0.89 and ceiling 0.88 lighter than the hero's 0.79).

**Rule applied:** the hero's top is the lightest large mass; the hero holds the strongest pink; ceiling, backdrop and caps sit below it; pale blossoms everywhere else.

**Ladder (Oklab L, Computed):** leadTop 0.964 > blossomC 0.918, leadLight 0.912 > cap (palette) 0.890 > blossomA 0.871, haze1 0.870 > leadBody 0.842 > haze2 0.825 > ceiling 0.809 > cliff (palette) 0.795 > haze3 0.775 > haze4 0.721 > leadUnder 0.635 > digBase 0.520. Chroma: leadUnder 0.163 is the highest in the biome after the accent; the cap's 0.148 is under it. Small whites stay lighter (foam 0.988, moon 0.956, paper windows 0.951): they are small.

**Changes in `Config.B01.colors` (L978-1009):**

| Key | Line | Old | New | L old → new | Why |
|---|---|---|---|---|---|
| `ceiling` | 979 | (236,208,196) | (206,186,196) | 0.878 → 0.809, hue 45 → 346 | darker and cooler |
| `plate` | 981 | (86,44,66) | (250,236,220) | 0.356 → 0.950 | light plate (P4) |
| `plateText` | 982 | (255,241,207) | (92,48,70) | | dark text on it |
| `blossomA` | 983 | (255,150,190) | (240,200,212) | 0.794 → 0.871, C 0.133 → 0.048 | pale: kit trees, ceiling clumps, vines |
| `blossomB` | 984 | (246,112,166) | (222,172,190) | 0.720 → 0.795, C 0.173 → 0.063 | |
| `blossomC` | 985 | (255,196,218) | (246,220,228) | 0.879 → 0.918 | |
| `stone` | 988 | (196,180,172) | (214,188,182) | 0.781 → 0.816 | warmer blush stone (R5:128 "muddy grey") |
| `stoneDark` | 989 | (146,128,130) | (172,146,150) | 0.617 → 0.685 | |
| `wall` | 992 | (255,244,224) | (240,226,214) | 0.970 → 0.921 | pagoda and mill walls under the hero |
| `recess` | 1004 | (104,56,78) | (150,96,116) | 0.408 → 0.554 | lit alcoves (P10) |
| `cloud` | 1006 | (255,255,255) | (236,226,230) | 1.000 → 0.922 | under the hero |
| `far1` | 1007 | (231,160,180) (= back4: step 1 was invisible) | (150,116,150) | 0.780 → 0.604 | 0.12 darker than the band it stands on |
| `far2` | 1008 | (181,132,184) | (170,138,172) | 0.679 → 0.674 | 0.10 darker than haze3 |
| new `leadTop` | | | (255,238,244) | 0.964 | the hero's top layer |
| new `leadLight` | | | (255,212,230) | 0.912 | |
| new `leadBody` | | | (255,176,210) | 0.842, C 0.101 | |
| new `leadUnder` | | | (210,90,148) | 0.635, C 0.163 | the hero's strongest pink |
| new `skyGlow` | | | (120,110,86) | Neon | the backlight (needs a chart row) |
| new `trimMid` | | | (170,198,150) | 0.793, C 0.072 | the trim's middle stripe (was the lime cap, C 0.148) |
| new `haze1`..`haze4` | | | (226,206,212), (214,190,202), (200,172,192), (184,154,180) | 0.870 / 0.825 / 0.775 / 0.721 | the backdrop, cooler and two to three steps darker |
| new `paper` | | | (255,236,206) | 0.951 | paper windows (P10) |

No other part may use the four `lead*` keys.

**Other B01 keys:**
- `backdrop` (L975) `{ ring = 160, bands = 4 }` → `{ ring = 160, bands = { { 8, "haze1" }, { 8, "haze2" }, { 8, "haze3" }, { 8, "haze4" } } }`. The bands sum to 32 (ceiling 120 − balcony 88), so the assert at BiomeBuild L175 holds. The palette's back1-back5 stay in the bible.
- `trim` (L976): `{ 4, "cap", tile = true }` → `{ 4, "trimMid", tile = true }`.
- `petals.colorA/colorB` (L1212-1216): (255,170,205) / (255,214,230) → (244,200,214) / (255,232,240).
- The accent on big areas becomes `roofLight`: the kit's `BannerPole` banner (L1051) and the wall banners (Biome01 L337). Small pops (tassels, one flower, cushions, footbridge posts) stay.

**Not by config (Max decides):** the palette's cap (178,240,136) and cliff (230,169,182) live in the bible. With the hero's underside holding the top chroma, the cap no longer outranks the hero, so I do not ask for it. If the rendered check still shows the lime caps as the loudest colour, the bible change would be cap (166,214,140), C 0.148 → about 0.11, then `bible_build.py` and `palette_check` (rule 4: cap ≥ wall + 0.05).

**Check before moving on:** sample #21, #30 and #38 (the `render_check_v001` method). Pass: the hero's top layer is the lightest large patch and its underside the most saturated; ceiling and backdrop under the hero's light layer.

**Views:** #38 #30 #84 (council), plus #21 #45. **Parts:** 0.

---

## 6. P6. Three to five places per biome

**Answers:** R5:125 (the same four props at even spacing), R4:99, R2:46, R3:65, R3:84, AD lines 8 and 17, PA lines 32 and 35, Sk lines 53 and 57. The "every 15 degrees" comment at `B01.placements` (L1192-1193) and the even spreads in code go.

**Rules used:** one hero per place; 3 story groups per place (5 in the hero's place); 3 or 5 props per group; empty ground between places; animal spots stay in the gaps (`B01.animalSpots` L1201, `B02.animalSpots` L1540).

### 6.1 Blossom Valley places

| Place | Angles | Heroes and flow | Groups (group, angle, ring, terrace) |
|---|---|---|---|
| Landing | 348-12 | landing, rail | Balcony 0, 141, 3 |
| Pagoda Hill | 35-79 | pagoda 55, wall stairs 70, ceiling cluster | Garden 42, 81, 1; Balcony 60, 141, 3; LipGarden 50, 70, 1 |
| Moon Gate Falls | 106-146 | gate 125, **fall moved 90 → 125** | PondSide 142, 80, 1; Balcony 140, 141, 3; LipGarden 118, 70, 1 |
| Great Blossom Tree | 158-215 | lead 190, vines 160 | Bridge 166, 80, 1; Tea 174, 113, 2; Balcony 168, 141, 3; Balcony 212, 141, 3; LipGarden 182, 70, 1 |
| Mill Falls | 228-300 | mill 290, falls 235 and 290 (high spring) | Bridge 262, 80, 1; Balcony 262, 141, 3; LipGarden 272, 70, 1 |

Empty ground: 12-35, 79-106, 146-158, 215-228, 300-348.

**Fall 90 → 125:** `B01.falls` (L1143) `{ 90, 235, 290 }` → `{ 125, 235, 290 }`. The stream now runs across the middle terrace through the Moon Bridge Gate's arch (between the towers at ±10, under the moon's bottom at 5 above the terrace), the upper sheet stands behind the gate, and the pond lies in front of it. The bridge finally spans water. No part of the gate meets the fall (Computed: arch undersides 26-31 above the terrace, towers 10-24 along, moon frame 3-23 above the terrace; the stream is 0.5 thick on the floor, ±5 along).

**Groups (`B01.groups` L1184-1191): 3 or 5 props each.**

```lua
		PondSide = { { "StoneLantern", -9, 2, 180, 1 }, { "BoulderStack", 10, 4, 200, 1 }, { "FlowerPatch", -4, -5, 20, 1 }, { "SteppingStones", 0, -8, 180, 1 }, { "BambooFence", 12, -4, 160, 0.8 } },
		Garden = { { "BlossomTreeS", 0, 3, 40, 1 }, { "StoneLantern", 6, -3, 180, 1 }, { "FlowerPatch", -6, -4, 60, 1 }, { "BoulderStack", -9, 5, 110, 0.8 }, { "FlowerPatch", 9, 4, 200, 0.9 } },
		Bridge = { { "Pond", 0, 0, 180, 1 }, { "Footbridge", 0, 0, 180, 1 }, { "StoneLantern", 10, -4, 180, 1 }, { "BlossomTreeS", -11, 5, 220, 1.1 }, { "SteppingStones", 0, -10, 180, 1 } },
		-- Orchard is no longer placed; Tea and Balcony keep their five props
		LipGarden = { { "FlowerPatch", 0, 0, 0, 1 }, { "StoneLantern", 6, 1, 180, 1 }, { "SteppingStones", -7, 2, 90, 0.8 } }, -- at the lower terrace's lip (P8): nothing nearer the axis than ring 65.8
```

**Placements (`B01.placements` L1194-1200), replacing all 31:**

```lua
	-- Where the groups go: { group, angle, ring, terrace }. Five places, each with its hero, empty ground between them
	-- (CP2 council: the even rhythm made every direction look the same). Gaps: 12-35, 79-106, 146-158, 215-228, 300-348.
	placements = {
		{ "Balcony", 0, 141, 3 }, -- the Landing
		{ "Garden", 42, 81, 1 }, { "Balcony", 60, 141, 3 }, { "LipGarden", 50, 70, 1 }, -- Pagoda Hill
		{ "PondSide", 142, 80, 1 }, { "Balcony", 140, 141, 3 }, { "LipGarden", 118, 70, 1 }, -- Moon Gate Falls
		{ "Bridge", 166, 80, 1 }, { "Tea", 174, 113, 2 }, { "Balcony", 168, 141, 3 }, { "Balcony", 212, 141, 3 }, { "LipGarden", 182, 70, 1 }, -- Great Blossom Tree
		{ "Bridge", 262, 80, 1 }, { "Balcony", 262, 141, 3 }, { "LipGarden", 272, 70, 1 }, -- Mill Falls
	},
```

Clearances checked (Computed, plan footprints): PondSide 142 against the 125 fall's pond (ends 132.4°; nearest prop at 134.5°); Bridge 166 against the tree's root (184.7°) and low clump (starts at band 38; the Bridge's tallest prop ends at band 22); Tea 174 at rings 105-121 against the low clump's outer edge at ring 98; Bridge 262 between the ponds at 242.4° and 282.6°.

**Wall lists (config):**

| Key | Line | Old | New |
|---|---|---|---|
| `windows.angles` | 1165 | `{ 15, 40, 108, 142, 175, 212, 272, 310, 332, 350 }` | `{ 32, 46, 112, 138, 174, 244, 300 }` (7; P10 changes their look) |
| `banners` | 1173 | `every = 30, offset = 7` (10 banners) | `angles = { 40, 108, 142, 248, 304 }` (5); all at least 13° from a fall or the vines |
| `clouds` | 1211 | `{ 30,108,86 }, { 150,112,72 }, { 265,106,94 }` | `{ 95, 108, 84 }, { 222, 110, 92 }, { 322, 106, 96 }` (one per gap; none over the S look's sign) |
| `petals` | 1212-1216 | `angles = { 45, 135, 225, 315 }`, one size | `plates = { { 55, 90, 114, Vector3.new(50, 1, 40) }, { 190, 86, 100, Vector3.new(40, 1, 28) }, { 272, 90, 114, Vector3.new(50, 1, 40) } }`: { angle, ring, band y, size }; the 190 plate sits under the dome, so petals fall from the tree |
| `alcoves`, `wallStairs`, `animalSpots`, `far` | | | unchanged (checked against the new lists) |

**Code:**
- Banners (Biome01 L326-341): replace the `while angle < 360` loop with `for _, angle in N.angles do` and keep the body; drop the `clear` test. The banner body (L337) and the kit's `BannerPole` banner (WorldConfig L1051) change from `pop` to `roofLight` (P5).
- Petals (Biome01 L422-428), one plate per entry:

```lua
	for n, p in P.plates do -- { angle, ring, band y, size }
		local plate = Kit.box(parent, `Petals{n}`, p[4], Kit.frame(cfg, p[1], p[2], L.bottom + p[3]), { color = C.blossomC, transparency = 1 })
		plate:SetAttribute("LF_AllowFloat", true)
		emitter(plate, B.texture.square, P, "Bottom", P.colorA, P.colorB, "Petals")
	end
```

- Bible: the B01 "As built" note lists the falls at 90, 235 and 290; it becomes 125, 235 and 290, the 290 fall starting high on the backdrop.

### 6.2 Crystal Falls places

| Place | Angles | Heroes and flow | Groups (group, angle, ring, terrace) |
|---|---|---|---|
| Organ Landing | 312-12 | organ 330, landing | Meadow 322, 80, 1; Forest 334, 142, 2; Shore 318, 70, 1 |
| North Falls | 28-62 | pillar 30, fall 45 | PoolSide 58, 82, 1; Thicket 58, 142, 2; Shore 50, 70, 1 |
| Geode Hall | 80-120 | geode 90, pillar 112 | Cluster 96, 78, 1; Forest 110, 142, 2; Shore 102, 70, 1 |
| Crown Pool | 145-218 | crown 165, fall 195, pillar 214 | Meadow 152, 80, 1; Grove 182, 110, 1; PoolSide 204, 82, 1; Forest 174, 142, 2; Shore 178, 70, 1 |
| Twin Falls Arch | 238-296 | arch 255, pillar 287 | Cluster 246, 78, 1; Thicket 280, 142, 2; Shore 270, 70, 1 |

Empty ground: 12-28, 62-80, 120-145, 218-238, 296-312. Nothing on the inner ring within 12.5° of north (the L1532 rule).

**Groups (`B02.groups` L1524-1531):**

```lua
		Meadow = { { "GlowFlowers", 0, 0, 0, 1.2 }, { "TealFern", 6, 3, 40, 1.2 }, { "CrystalSmall", -3, 6.5, 70, 1.2 }, { "GlowFlowers", 8, -6, 90, 1 }, { "CrystalLantern", -10, -2, 180, 1 } }, -- five props (one fern fewer)
		Thicket = { { "TealTreeM", -7, 4, 150, 1.15 }, { "TealTreeM", 8, 2, 20, 0.9 }, { "CrystalSmall", 0, -9, 60, 1.5 }, { "CrystalLarge", -15, -7, 300, 0.9 }, { "GlowFlowers", 9, -10, 0, 1.2 } }, -- five props
		Shore = { { "GlowFlowers", 0, 1, 0, 1 }, { "CrystalSmall", 6, 2, 40, 1.2 }, { "TealFern", -6, 2, 200, 1 } }, -- at the lower terrace's lip (P8): nothing nearer the axis than ring 68.7
		-- PoolSide, Cluster, Grove and Forest keep their five props
```

**Placements (`B02.placements` L1532-1539), replacing all 36:**

```lua
	placements = { -- { group, angle, ring, terrace }; five places, empty ground between; nothing within 12.5 degrees of north on the inner ring
		{ "Meadow", 322, 80, 1 }, { "Forest", 334, 142, 2 }, { "Shore", 318, 70, 1 }, -- Organ Landing
		{ "PoolSide", 58, 82, 1 }, { "Thicket", 58, 142, 2 }, { "Shore", 50, 70, 1 }, -- North Falls
		{ "Cluster", 96, 78, 1 }, { "Forest", 110, 142, 2 }, { "Shore", 102, 70, 1 }, -- Geode Hall
		{ "Meadow", 152, 80, 1 }, { "Grove", 182, 110, 1 }, { "PoolSide", 204, 82, 1 }, { "Forest", 174, 142, 2 }, { "Shore", 178, 70, 1 }, -- Crown Pool
		{ "Cluster", 246, 78, 1 }, { "Thicket", 280, 142, 2 }, { "Shore", 270, 70, 1 }, -- Twin Falls Arch
	},
```

Clearances checked (Computed): Shore 50 clears the animal spot at 37.5; PoolSide 58's stepping crystals clear Shore 50; Grove 182 ends at 187.7° against the 195 fall's pool at 189°; Forest 110 starts 8.8° from the geode's edge; PoolSide 204's props end at ring 91 against pillar 214's foot at ring 96.5.

**Wall and air lists (config):**

| Key | Line | New |
|---|---|---|
| `wallCrystals` | 1494-1498 | 17, by place: Organ `{ 322,2,18,"ice" }, { 334,2,26,"lilac" }, { 346,2,14,"aqua" }`; North Falls `{ 36,1,30,"lilac" }, { 56,1,20,"aqua" }, { 50,2,24,"ice" }`; Geode `{ 86,1,44,"peach" }, { 104,1,30,"aqua" }, { 116,2,14,"lilac" }`; Crown Pool `{ 152,1,36,"lilac" }, { 184,1,38,"peach" }, { 212,1,24,"ice" }, { 158,2,22,"aqua" }, { 176,2,12,"lilac" }`; Arch `{ 262,1,36,"ice" }, { 276,1,44,"peach" }, { 290,2,26,"aqua" }` |
| `veins` | 1487-1491 | keep `{ 12 }, { 100 }, { 187 }, { 268.5 }, { 288 }, { 350 }, { 359 }`; move `{ 68,1,22,8,"oreNeon",-1 }` → angle 52, `{ 142,1,20,8,"oreNeon",-1 }` → 170, `{ 225,1,8,9,"glowNeon",1 }` → 240 |
| `dragonflies` | 1542-1544 | 7: `{ 40,88,30,40,1.4 }, { 150,90,30,300,1.5 }, { 176,96,44,10,1.6 }, { 200,86,26,200,1.4 }, { 248,92,34,120,1.5 }, { 268,84,52,250,1.6 }, { 292,98,28,80,1.4 }` |
| `motes.angles` | 1546 | `{ 75, 165, 255, 345 }` → `{ 45, 175, 265 }` |
| `alcoves`, `animalSpots`, `far` | | unchanged |

If the overlap check flags any wall piece, move it 4° along its wall.

**Views:** #36 #57 (council), plus #35 #64 #33 #66 and all twelve level views of each biome. **Parts:** B01 groups 766 → 363 (−403; models 144 → 67, folders 31 → 15), windows −12, banners −10, petals −1. B02 groups 1,122 → 433 (−689; models 192 → 75, folders 36 → 17), wall crystals −5, dragonflies −6, motes −1.

---

## 7. P7. Ceiling dressing: clustered, themed, attached

**Answers:** R5:116 and R4:92 (flat boards at tilts in the hero's pinks, no ropes), R2:43 and R3:67 (B02's leaf slabs read as empty frames), R3:84 (crystals sprinkled evenly), AD line 11, PA line 35. The even spreads in code (B1 L353-356 and L370-373; B2 L445 and L462) go.

### 7.1 Blossom Valley: blossom clumps on stems, with lanterns

Three clusters, each 5 items; none at north (±22°) and none within 20 studs of the dome (the nearest item is 43 studs from it). Every item hangs 2-16 under the ceiling at rings 67-96, so it sits in the first-sight strip and crosses the eye line (8.26 under).

**Config: replaces `canopy` (L1175-1179) and `lanterns` (L1180-1181):**

```lua
	-- The ceiling: three clusters of pale blossom clumps on stems, with lanterns, one per place (CP2: a ceiling of flat
	-- boards spread evenly read as debris). Every piece hangs 2 to 16 studs under the ceiling at rings 67 to 96.
	clumps = { -- hanging clumps: width, depth, stem thickness, layers TOP first { inset, height, corner cut, colour key }
		S = { 12, 12, 2, { { 3, 2, 3, "blossomC" }, { 0, 4, 3, "blossomA" }, { 3, 2, 3, "blossomB" } } },
		M = { 16, 16, 2, { { 3, 2, 4, "blossomC" }, { 0, 4, 4, "blossomA" }, { 3, 2, 4, "blossomB" } } },
		L = { 20, 20, 2, { { 4, 2, 5, "blossomC" }, { 0, 6, 5, "blossomA" }, { 4, 2, 5, "blossomB" } } },
	},
	lanterns = { string = 1, body = Vector3.new(4, 4, 4), cap = Vector3.new(6, 1, 6), tassel = Vector3.new(1, 2, 1) }, -- paper lanterns (here and on the lead)
	pagodaLantern = { cord = 1, knob = Vector3.new(2, 2, 2), roof = Vector3.new(8, 2, 8), body = Vector3.new(4, 6, 4), plate = Vector3.new(6, 1, 6), tassel = Vector3.new(1, 2, 1) },
	ceilingClusters = { -- { place, angle, ring, items { kind, studs along, studs outward, stem or cord } }; 1 stud apart or more in plan
		{ "PagodaHill", 55, 80, { { "M", -14, 4, 2 }, { "L", 14, 6, 3 }, { "pagodaLantern", 0, -9, 2 }, { "pagodaLantern", -1, 8, 2 }, { "pagodaLantern", 29, -6, 3 } } },
		{ "MoonGate", 125, 78, { { "M", -10, 6, 2 }, { "S", 12, -2, 2 }, { "lantern", 2, 8, 3 }, { "lantern", -22, -6, 2 }, { "lantern", 24, 8, 4 } } },
		{ "MillFalls", 272, 80, { { "L", -24, 6, 3 }, { "M", 0, -2, 2 }, { "S", 24, 8, 2 }, { "lantern", -10, 10, 3 }, { "lantern", 12, -8, 2 } } },
	},
```

Heights (Computed): clumps S and M 2-10 under, L 3-13 under; paper lanterns body 3-9 under (cord 2-4); pagoda lanterns body 6-12 under, tassel to 15-16 under. Rings: nearest 67 (pagoda lantern at -9 outward). Plan gaps: at least 1 stud between items (checked per cluster).

**Code: replaces `ceiling()` (Biome01 L348-381); `B1.build` L471 drops the `rng` argument:**

```lua
-- A clump hanging from `top` (layers top first), so it reads round from below and stepped from the side.
local function hangingClump(m: Model, top: CFrame, k: any, C: any)
	local width: number, depth: number, y = k[1], k[2], 0
	for i, layer in k[4] do
		local inset: number, h: number, cut: number, key: string = layer[1], layer[2], layer[3], layer[4]
		local w, d = width - inset * 2, depth - inset * 2
		for _, size in { Vector3.new(w, h, d - cut * 2), Vector3.new(w - cut * 2, h, d) } do
			Kit.box(m, "Clump" .. i, size, top * CFrame.new(0, -y - h / 2, 0), { color = C[key] }):SetAttribute("Foliage", true)
		end
		y += h
	end
end

-- A square pagoda lantern on a cord: knob, roof, glowing body, plate, tassel.
local function pagodaLantern(m: Model, top: CFrame, cord: number, P: any, C: any)
	local y = 0
	local function add(name: string, size: Vector3, look: any): Part
		local p = Kit.box(m, name, size, top * CFrame.new(0, -y - size.Y / 2, 0), look)
		y += size.Y
		return p
	end
	add("Cord", Vector3.new(P.cord, cord, P.cord), { color = C.trunkB })
	add("Knob", P.knob, { color = C.roofLight })
	add("Roof", P.roof, { color = C.roof })
	add("Lantern", P.body, { color = C.glowNeon, material = Enum.Material.Neon }):SetAttribute("Element", "hanging")
	add("Plate", P.plate, { color = C.roof })
	add("Tassel", P.tassel, { color = C.gold })
end

local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local C, L = ctx.colors, ctx.L
	for _, cl in B.ceilingClusters do
		local place: string, angle: number, ring: number = cl[1], cl[2], cl[3]
		local m = Art.model(`CeilingCluster_{place}`, "ceiling_cluster", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		for _, item in cl[4] do
			local top = Kit.frame(cfg, angle, ring + item[3], L.ceiling, item[2])
			if item[1] == "pagodaLantern" then
				pagodaLantern(m, top, item[4], B.pagodaLantern, C)
			elseif item[1] == "lantern" then
				paperLantern(m, top, item[4], B.lanterns, C)
			else
				local k = B.clumps[item[1]]
				Kit.box(m, "Stem", Vector3.new(k[3], item[4], k[3]), top * CFrame.new(0, -item[4] / 2, 0), { color = C.trunkB })
				hangingClump(m, top * CFrame.new(0, -item[4], 0), k, C)
			end
		end
		Art.pivotBottom(m, Kit.frame(cfg, angle, ring, L.ceiling))
		m.Parent = parent
	end
end
```

`paperLantern` (L23-31) already gives a body `Element = "hanging"`; the clumps carry none, so the `hanging` share counts lanterns only, as at CP2. **Parts:** 10 boards (20) and 19 lanterns (95) = 115 → 7 clumps (49) + 3 pagoda lanterns (18) + 5 paper lanterns (25) = **92 (−23)**; models 2 → 3.

### 7.2 Crystal Falls: rock stalactites and hanging crystal clusters

Three stalactite clusters (3 each) and four crystal clusters (3 or 5) replace the 15 leaf slabs and 19 crystal sticks. The crystal clusters hang over the three springs and beside the crown, at least 20 studs clear of its silhouette (nearest: 28 studs). Their glow is `trimGlow` (P9), so the crown's clipped jewels stay the brightest glow in the biome.

**Config: replaces `canopy` (L1512-1516) and `hanging` (L1517-1522); new colour keys in `B02.colors`:**

```lua
		stalA = Color3.fromRGB(70, 108, 120), -- stalactite rock: a step lighter than the ceiling (L 0.51 against 0.44), so it reads against it
		stalB = Color3.fromRGB(56, 92, 106),
	...
	-- The ceiling: rock stalactites in threes and crystals hanging in threes and fives over the springs and beside the
	-- Glimmer Crown (CP2: leaf slabs read as empty frames; crystals were sprinkled evenly). 2 to 16 studs under the ceiling.
	stalactite = { blocks = { 6, 4, 2 }, tip = 2, turn = 23 }, -- the blocks' sides, top first; a glowing tip on some
	stalactites = { -- { place, angle, ring, root size, items { along, outward, { block heights, top first }, tip } }
		{ "Organ", 326, 86, Vector3.new(16, 2, 16), { { -5, -4, { 4, 4, 4 } }, { 5, 0, { 6, 6, 4 }, true }, { -2, 6, { 4, 2, 2 } } } },
		{ "Geode", 100, 80, Vector3.new(18, 2, 16), { { -6, -3, { 4, 4, 4 } }, { 5, -2, { 6, 6, 4 }, true }, { 0, 5, { 4, 2, 2 } } } },
		{ "Arch", 276, 82, Vector3.new(16, 2, 16), { { -5, 2, { 6, 4, 4 }, true }, { 5, -3, { 4, 4, 2 } }, { 0, 5, { 4, 2, 2 } } } },
	},
	crystalClusters = { -- { place, angle, ring, root size, items { along, outward, length, colour key } }; 2-stud crystals turned 45 degrees
		{ "NorthFalls", 45, 150, Vector3.new(10, 2, 10), { { 0, 0, 12, "trimGlow" }, { -3, 3, 8, "lilac" }, { 3, -3, 9, "aqua" }, { -3, -3, 6, "ice" }, { 3, 3, 7, "peach" } } },
		{ "CrownWest", 136, 92, Vector3.new(8, 2, 8), { { 0, 0, 12, "trimGlow" }, { -3, 2, 8, "lilac" }, { 3, -2, 9, "ice" } } },
		{ "SouthFall", 195, 150, Vector3.new(8, 2, 8), { { 0, 0, 11, "trimGlow" }, { 3, 2, 8, "peach" }, { -3, -2, 6, "aqua" } } },
		{ "ArchFall", 255, 154, Vector3.new(10, 2, 10), { { 0, 0, 12, "trimGlow" }, { -3, 3, 8, "ice" }, { 3, -3, 9, "lilac" }, { -3, -3, 6, "aqua" }, { 3, 3, 7, "peach" } } },
	},
	pillar root (inside `pillar`, replacing `collar` L1366):
		root = Vector3.new(18, 2, 18), -- rock where the shaft meets the ceiling (was a leaf collar)
		rootCrystal = 2,
		rootCrystals = { { 7, 2, 6 }, { -6, 5, 8 }, { 1, -7, 5 } }, -- { along, towards the pit, length }, in the pillar's own pastel
```

The spring clusters (rings 147-157, band 102-118) hang clear above the springs (band 100-104). The Organ cluster is 34° from north (landing keep-out 22°); the Arch cluster sits outside pillar 287's clear zone (ring 74-90 against 92-128).

**Code: replaces `ceiling()` (Biome02 L430-480); `B2.build` L565 drops `rng`:**

```lua
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local C, L, S = ctx.colors, ctx.L, B.stalactite
	for _, cl in B.stalactites do
		local m = Art.model(`Stalactites_{cl[1]}`, "ceiling_stalactite", B.name)
		m:SetAttribute("LF_AllowFloat", true)
		local top = Kit.frame(cfg, cl[2], cl[3], L.ceiling)
		local root: Vector3 = cl[4]
		Kit.box(m, "Root", root, top * CFrame.new(0, -root.Y / 2, 0), { color = C.rock })
		for i, s in cl[5] do
			local at = Kit.frame(cfg, cl[2], cl[3] + s[2], L.ceiling, s[1]) * yaw(i * S.turn)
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
		for _, c in cl[5] do
			local key: string = c[4]
			local look = if key == "trimGlow" then { color = C.trimGlow, material = NEON } else { color = C[key] }
			Kit.box(m, "Crystal", Vector3.new(2, c[3], 2), Kit.frame(cfg, cl[2], cl[3] + c[2], L.ceiling - root.Y - c[3] / 2, c[1]) * yaw(45), look):SetAttribute("Element", "hanging")
		end
		Art.pivotBottom(m, top)
		m.Parent = parent
	end
end
```

**Pillar root, in `pillars()` replacing L153:**

```lua
		-- a rock root where the shaft meets the ceiling, with three short crystals in the pillar's colours (was a leaf collar)
		Kit.box(m, "Root", P.root, base * CFrame.new(0, height - P.root.Y / 2, 0) * yaw(P.turn), { color = C.stalA })
		for i, c in P.rootCrystals do
			Kit.box(m, "RootCrystal", Vector3.new(P.rootCrystal, c[3], P.rootCrystal), base * CFrame.new(c[1] * k0, height - P.root.Y - c[3] / 2, c[2] * k0) * yaw(45 + i * P.shardTurn), { color = if i == 1 then light else dark })
		end
```

The root crystals stand 7.1-7.8 studs (× scale) from the shaft's axis, outside its top segment's corners (5.7 × scale).

**Bible note:** the B02 entry says "Dark teal leaf slabs" for the ceiling; add an "As built" line (rock stalactites) when this lands.

**Views:** #38 #30 #67 (council), plus #44 #73 #32 #55. **Parts:** B02 ceiling 106 → 53 (stalactites 33, crystal clusters 20; **−53**); models 2 → 7. Pillar roots 4 → 16 (**+12**).

---

## 8. P8. The close view and the floor seam

**Answers:** R5:119 (#42: three quarters bare wall; "the 8-stud ledge hides everything behind it"), R5:126 (seam; done in stage 1), R5:117, R3:73.

**Blossom Valley's lower terrace drops 4 studs.** `B01.terraces[1]` (L971) `{ floor = 12, inner = 64, outer = 96 }` → `{ floor = 8, inner = 64, outer = 96 }`.
- The bottom floor (band 4) then faces a 4-stud ledge, as in Crystal Falls (#71 reads well).
- The close view's eye (band 8.5) is 0.5 above the lip and looks across the lower terrace; the default camera (band 11.74) sees its props at eye height.
- What moves by itself: Cliff 1 becomes band 0-4 (hidden under the bottom floor); Cliff 2 becomes 24 tall (band 8-32); the lower falls' sheets become 28 tall; ponds, spots, groups and the tree's root sit at band 8; the two alcoves on cliff 2 move to band 14.
- The tree's dome keeps band 102-116 (P2 uses band y), so the tree measures 108 from its new root instead of 104. **The bible's cross-section says +12: Max's OK needed**, then an "As built" note.

**Detail at eye height in every place:** the `LipGarden` (B01) and `Shore` (B02) groups at ring 70 (P6 lists). The close view looks south (180), so the hero place has one at 182 (B01) and 178 (B02), 8-14 studs from the camera. Nothing comes nearer the axis than ring 65.8.

**Not done:** a footing ring overlapping the floor by 1-2 studs (map P8). Anything inside ring 64 below the surface breaks the dig-cylinder rule (`Checks.digCylinder`); the test floor's 24-sided edge closes the seam instead, and the real dig floor's edge is in the scripting handoff (`PHASE3_PLAN.md`).

**Views:** #42 #71 (council), plus #41 #70 and B01's bottom views #33-#40. **Parts:** in P6's counts (5 LipGardens, 80 parts; 5 Shores, 75 parts).

---

## 9. P9. Crystal Falls' Neon ring

**Answers:** R3:68 (clipped flat cyan, the largest brightest shape), R2:51 and R3:83 (notches at the joints), R4:107 (Blossom Valley's orange ring has the same notches).

**Config:** `B02.trim` (L1250):

```lua
	trim = { { 2, "trimDark" }, { 4, "cap", tile = true }, { 1, "trimDark" }, { 1, "trimGlow", neon = true } }, -- a 1-stud glow line at half strength (CP2: the 2-stud full glow clipped)
```

and in `B02.colors`: `trimGlow = Color3.fromRGB(38, 120, 92)` (the glow at x0.5; the measured chart gives `#00DA79`, under clipping, 7-10° off its hue; `render_check_v001.md` L33). Re-measure it under the Crystal Falls preset: the chart was taken under the surface preset.

**Code: closed corners for the lowest stripe.** BiomeBuild L94-109, the trim loop. Art.ringFace leaves a wedge open behind every corner, which shows as a notch on the lowest stripe's underside. `Art.band` (an existing function; Art is not edited) builds a box and two corner triangles per side with no gap:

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

This applies to both biomes. **Views:** #59 #67 #50 (council), plus #74 #58. **Parts:** B02 +22 boxes (a fourth stripe) +42 triangles = **+64**; B01 **+42**.

---

## 10. P4. Orientation: light plates and a next-biome marker

**Answers:** W2 (all three seats), R2:47 and R3:70 (the plate renders black), PA line 34 ("a glowing marker at the next biome's depth on the rail"), R3:82 (a light leak in the shaft slot).

**Plates (config).**
- `B02.colors.plate` (L1256) (10,34,40), luminance 0.014 → (214,238,232), L 0.93. `plateText` (L1257) (190,255,236) → (22,66,70). The trim's three plates and the two landing signs use these keys.
- `B01.colors.plate`/`plateText` → (250,236,220) / (92,48,70) (P5 table). Optional, for one look across biomes.
- The names still cannot be read on a phone at this size (`CP2_REPORT.md` L207). The real name display is a scripted banner on entering a band: scripting handoff.

**Next-biome marker (SharedBuild).** A glowing panel in the notch, behind the rails, over the last 12 studs of each built band, in the glow colour of the biome below. A player sees it from the bottom floor when the next biome is about to open (Computed: 5.6° tall from the bottom floor's N look). It also backs the open slot there (R3:82). A marker at the border itself would be under the dig floor, where nobody sees it.

Config, in `Config.Shared` (after `railColors`, L948):

```lua
	nextMarker = { size = Vector3.new(8, 12, 0.4), out = 5.75, scale = 0.75 }, -- a glowing panel behind the rails over a band's last 12 studs, in the next biome's glow (x scale: not clipped)
```

Code, in `Shared.build` (SharedBuild L15-70), after the ties (L37), with `local Palette = require(script.Parent.BiomePalette) :: any` at the top:

```lua
	-- the next biome's marker: over the last studs of every built band, the glow colour of the biome below it (CP2
	-- council: nothing said what lies deeper). It stands behind the ties and backs the notch's slot there.
	local NM = Sh.nextMarker
	for i = 2, cfg.BuiltBiomes + 1 do
		local p = Palette[i]
		if p then
			local border = -cfg.SURFACE_THICKNESS - (i - 1) * cfg.BIOME_HEIGHT -- the top of biome i
			local g: Color3 = p.glowPart
			local panel = Kit.box(rail, `NextMarker{i}`, NM.size, Kit.frame(cfg, 0, R + NM.out, border + NM.size.Y / 2), { color = Color3.new(g.R * NM.scale, g.G * NM.scale, g.B * NM.scale), material = Enum.Material.Neon })
			panel:SetAttribute("NextBiome", i)
		end
	end
```

With two biomes built: `NextMarker2` at world y -144 to -132 (Crystal Falls' glow x0.49 ≈ `trimGlow`, measured `#00DA79`), `NextMarker3` at -272 to -260 (Wafer Cliffs' glow at x0.49, about `#4801F5` on the chart: check it). Ring 69.55-69.95: behind the ties (68.9-69.5), inside the notch (to 70). The surface section (the hub's) gets none.

`rulerColors.tick` and `.plate` (L947) (52,48,44), luminance 0.030 → (86,80,74), 0.082 (near-black rule; the ticks and plates are all in the biome bands).

**Views:** #85 #89 #87 (phone N), #33 #62 (bottom level N). **Parts:** Shared +2.

---

## 11. P10. Polish worth doing

| Item | Finding | Change | Where | Parts |
|---|---|---|---|---|
| Falls read as water | R4:108, R3:61, R2:44 | Two foam streaks (1 × H × 0.4) on every sheet, at along -2.5 and +2. B01 `fall.streak = Vector3.new(1, 0, 0.4)`, `fall.streaks = { -2.5, 2 }`; code after SheetUpper and SheetLower (B1 L217, L221) and in `upperFall`/`lowerFall` (B2 L80, L99). B02's lower falls already end in pools on the lower terrace (band 8), above the bottom floor | B01 L1144; B02 L1467 | B01 +14, B02 +14 |
| Particles as dashes | R2:49, R3:80 | `Biome.emitter` (BiomeBuild L390): `local j = E.sizeJitter or 0; e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, E.size[1], E.size[1] * j), NumberSequenceKeypoint.new(1, E.size[2], E.size[2] * j) })`. Drops: `speed = { 13, 20 }`, `spread = 10`, `spin = 30`, `sizeJitter = 0.35`, lifetime `{ h / speed * 0.85, h / speed }` (B1 L236, B2 L63). Mist `spin = 40`, `sizeJitter = 0.3`. Sparkle `sizeJitter = 0.5`. Motes `speed = { 0.3, 1.6 }`, `spin = 60`, `sizeJitter = 0.5`. Petals `speed = { 0.8, 2.6 }`, `spin = 80`, `sizeJitter = 0.4` | B01 L1158-1159, L1212; B02 L1481-1483, L1545 | 0 |
| Coin windows | R4:106 | Square paper windows: frame 6 × 6 × 0.8 `roof`, pane 4.4 × 4.4 × 0.4 `paper` (not Neon), two bars 0.6 `roof` in a cross. `windows = { angles = { ... }, at = { 34, 22, 40 }, frame = Vector3.new(6, 6, 0.8), pane = Vector3.new(4.4, 4.4, 0.4), bar = 0.6 }`; code replaces B1 L277-286 | B01 L1165 | in P6 (7 × 4) |
| Dark "windows" (the alcoves) | R5:127 | `recess` lighter (P5) and an `AlcoveLamp` 2 × 2 × 2 Neon `glowNeon` on each ledge, 2.8 along from the spot: `alcove.lamp = Vector3.new(2, 2, 2)`; one `Kit.box` after the arch (B1 L300) | B01 L1170 | +8 |
| Gate pillars and disc | R5:128 | Tile the tower blocks: `for _, face in { "Front", "Back", "Left", "Right" } do Art.tileWall(cfg, part, face, false) end` after B1 L148. Two moon bars (1 × 14 and 14 × 1, `roof`) in front of the disc. `gate.moonAt` 13 → 18 (the moon still fits under the arch blocks: 10-26 against undersides 26-31); `gate.light.at` 13 → 28, so the bulb no longer dots the disc | B01 L1103-1119 | +2 (+24 textures) |
| Moon window under the horizon | R4:97 | `moonAt` 18: from the middle floor the moon shows 3.2° instead of 0.8° (Computed) | | |
| Waterwheel hidden | R4:103 | Overshot wheel: `mill.wheelAt` 12 → 30 and a flume from the fall's sheet to the wheel's top: `mill.flume = { size = Vector3.new(4, 2, 0), length = 21 }`; code after the axle (B1 L197): a `Flume` box (woodDark) and a `FlumeWater` box (water), ending 0.1 in front of the sheet. From the middle floor the wheel shows 10.4° (was 1.5°) | B01 L1120-1140 | +2 |
| V-shaped dragonflies | R2:45 | Flat wings on the grid: `Body` 1 × 1 × 4; wings `{ "Wing", 4, 1, 2, ±2.6, 0, -1, "aqua" }` and `{ "Wing", 4, 1, 2, ±2.6, 0, 1.2, "lilac" }`, no `rot` | B02 kit L1341-1345 | 0 |
| Geode as dark as the wall | R3:74 | `geodeA` (64,100,112) → (96,128,146); `geodeB` (48,80,92) → (78,108,128): 0.16 lighter than the wall in Oklab (was 0.06) | B02 L1277-1278 | 0 |
| Pink in Crystal Falls | hard rule (pink hues 330-25° with chroma ≥ 0.08 are biome 1's) | `rose` (255,186,216) is h 351, C 0.088; `roseDark` C 0.117; `flowerA` the same. New: `peach` (255,208,176) h 56, `peachDark` (226,160,130) h 45, `flowerA` (214,196,255). Rename every "rose" key: `pastels` (L1252), pillar 214 (L1351), kit shards (L1296, L1300), wall crystals (P6 list) | B02 L1252-1300 | 0 |
| Kit pools brighter than the falls | map B02 D | `Pool.Water` "glowNeon" → "waterNeon" | B02 L1314 | 0 |
| Near-black in Crystal Falls | map B02 D | `recess` (46,42,96), luminance 0.031 → (76,72,138), 0.080. Backdrop's lowest band: `{ 12, "back5", tile = true }` → `{ 12, "rockFoot", tile = true }` with `rockFoot = Color3.fromRGB(30, 88, 100)` (0.031 → 0.082) | B02 L1248, L1284 | 0 |
| Terrace ground flat lime | R4:102 | Optional: our soft tile on the cap tops, `Art.tileWall`-style along each side. The checker turns 15° at every side joint; test on one terrace first | BiomeBuild L145-147 | 0 (+~70 textures) |
| Sun blob in the up view | R5:130 | Deferred. The sun must stay overhead (underground rule); hiding the disc needs a `sky` group in the presets and AmbienceTools, and the Sky object is shared with the hub | | |
| Two identical signs at the stop | R3:81 | Optional: the right landing sign becomes "next: <name>" and loses its `BiomeNameplate` tag; `WorldChecks.biomeMarkers` then wants 4, not 5 | BiomeBuild L243-248; WorldChecks L35 | 0 |

---

## 12. What this spec could not settle

1. **The 50% "lead seen" target.** Met for the canopy (58%), not for the CP2 definition with the trunk (36%), which no standing ~100-stud tree can reach from the top floor. Max or the council should accept the canopy definition.
2. **Crystal Falls' floor** (`#293836`, decided) has luminance 0.036 and dark squares at 0.020, under the 0.07 near-black line. Stage 1's rendered check decides; the fallback is ambient light, and dug sides need a player light (scripting).
3. **Blossom Valley's lower terrace at +8** changes the bible's cross-section (+12). It needs Max's OK. Without it the close view stays mostly wall; the tree still works (heights are band y).
4. **The pagoda, gate and mill stay under the top floor's horizon.** Raising them 20 studs breaks the lead's 1.5× rule, so the E and W first sight rests on the pagoda lanterns and the high spring. Max may prefer a raised pagoda (a 24-stud stone platform would show its top two tiers, 8° from the top floor).
5. **New Neon colours need chart rows:** `skyGlow` (120,110,86) and Wafer Cliffs' marker colour. `trimGlow` is on the chart (x0.5 → `#00DA79`) but under the surface preset only.
6. **R3:64** (Blossom Valley's tree dominating Crystal Falls' raised views) is not fully answered. A stalactite fringe at the pit edge would have to sit inside ring 64 or repeat every few degrees. The tree's saturated undersides may show more from below; check #51 and #59, and if Blossom Valley still dominates, lower `leadUnder` to (196,104,146) (C about 0.12).
7. **Density.** Halving the props concentrates them; if the re-shoot reads sparse, give Pagoda Hill, Moon Gate Falls and Mill Falls (B01) or the four non-hero places (B02) five groups each, still inside the places.
8. **Overlaps** are checked in plan from config numbers, not in Studio. `Dev.run("overlaps", ...)` decides.
9. **Hub items** the council tied to the score (the "???" rows, empty flats, pink path, stall hues, stock sky) are outside this spec.

---

## 13. Order to apply

Each step ends with `Dev.run("biome", 1)`, `Dev.run("biome", 2)`, `Dev.run("checks", true)` and the overlap check for the biome touched.

1. **Colours and plates (config only):** P5 table, B02 plates, rose → peach, geode, recess, rockFoot, Shared ruler colours, `trimMid`. Re-shoot #21 #30 #38 #50 #59 #67 and sample the value ladder. Make the Neon chart rows for `skyGlow` and the marker colours now.
2. **BiomeBuild:** the trim's lowest stripe as a band (P9) with B02's new `trim` and `trimGlow`; the emitter's size jitter (P10).
3. **B01 lower terrace to +8** (P8), if Max agrees. Rebuild B01 and look at #42 and #37.
4. **The lead tree** (P2), with its lanterns and the backlight.
5. **Places** (P6): groups, placements, wall and air lists for both biomes, the 90 → 125 fall, LipGardens and Shores (P8).
6. **Ceilings and first sight** (P7, P3): B01 clusters and pagoda lanterns; B02 stalactites, crystal clusters, pillar tops and roots; the raised crown with its halo; the high spring at 290.
7. **Next-biome marker** (P4): `Dev.run("shared")`.
8. **Polish** (P10): streaks, windows, alcove lamps, gate, mill, dragonflies, kit pools.
9. **Measure:** `BandTests.views(cfg, 1)` and `(cfg, 2)`. Targets: B01 `lead` ≥ 50% from the top floor (expected 58%), B02 `lead` ≥ 50% (expected 64%), `hanging` seen from the top floor, `hero` > 0% in both. Then the CP2 council set plus the fix views (sections 2-11), phone shots judged at 667 × 375, and the collision audit in the evidence (Sk's gate 3).

---

## 14. Budget (estimate, Computed from the part counts above; `Dev.biome` reports the real ones)

| Area | Parts | Instances | Point lights | Emitters | Textures |
|---|---|---|---|---|---|
| Blossom Valley, CP2 (Measured) | 1,865 | 2,304 | 5 | 16 | 197 |
| Blossom Valley, after | **≈ 1,508** (−357) | **≈ 1,880** (−424) | 5 | 17 | 221 |
| Crystal Falls, CP2 (Measured) | 2,465 | 3,006 | 5 | 19 | 221 |
| Crystal Falls, after | **≈ 1,805** (−660) | **≈ 2,212** (−794) | 5 | 18 | 221 |
| Shared, CP2 → after | 58 → 60 | 68 → 70 | 0 | 0 | 0 |
| Built world (with the hub at CP2) | 8,002 → ≈ 6,987 | 9,755 → ≈ 8,539 | | | |
| Phone limit per biome | | 10,000 | 12 | 40 | none |

Blossom Valley parts by change: lead +18; groups −403; ceiling −23; high spring +6; trim corners +42; windows −12; banners −10; alcove lamps +8; gate +2; mill +2; streaks +14; petals −1. Instances also: models −76, folders −16, textures +24, emitters +1.

Crystal Falls parts by change: crown +4; groups −689; ceiling −53; pillar roots +12; trim +64; wall crystals −5; dragonflies −6; motes −1; streaks +14. Instances also: models −114, folders −19, emitters −1.

No light is added, none casts shadows, and every new decor part keeps `Kit.box`'s defaults (CanCollide, CanTouch and CanQuery off). Every new part stays at ring 65 or more below the surface.

---

Sources read for this spec: the scratchpad maps (`map_findings`, `map_framework`, `map_bible`, `map_b01`, `map_b02`, `map_vault`); `WorldConfig.luau` (L1-60, L384-413, L860-1558), `Biome01.luau`, `Biome02.luau`, `BiomeBuild.luau`, `Kit.luau`, `Art.luau`, `Shots.luau`, `SharedBuild.luau`, `BandTests.luau`, `View.luau`, `BiomeAmbience.luau`, `BiomePalette.luau` L1-70 (all in full unless lines are given); `BIOME_BIBLE.md` L1-192; `render_check_v001.md`; `CP2_REPORT.md` L1-60 and L100-135; `cp2_review_v001.md` L36-131; `PHASE3_PLAN.md`; `shots.json` (index list). Pictures seen: #21, #50, #38, #30, #59, #67, #42, #71, #36, #57.
