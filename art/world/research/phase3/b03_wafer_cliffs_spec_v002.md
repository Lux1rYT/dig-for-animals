# Wafer Cliffs (biome 3): build spec v002

Date: 2026-12-01. For the world session (Phase 3, stage 4: biomes 3 and 4). Status: a design spec, revised after the adversarial critique (`b03_wafer_cliffs_spec_critique_v001.md`). Not built, not rendered. Section 18 lists what changed from v001.

Scope: biome 3 only (folder `B03_WaferCliffs`, key `WaferCliffs`, seed 303, soft tile). The surface hub is not touched. Names stay placeholders (Max, CP2 decision 5).

Labels: **Computed** = worked out with Python from the generators' own formulas (scripts in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b03v2\`: `colours_v2.py` colours, `geo.py` and `lead_views.py` sightlines, `firstsight.py` and `middle.py` views, `bandtests.py` shares, `kit.py` and `world.py` footprints and overlaps, `checks2.py` ceiling clearances, `falls.py` foam and sources, `drips.py` drip counts). **Decided** = Max's. **Proposed** = mine. **Max decides** = needs his yes before the build. Nothing here was run in Studio.

Conventions (as in Biome01 and Biome02):
- Angles: 0 = north (-Z), clockwise. A **ring** is the apothem of the 24-gon (side `i` is centred on `i * 15` degrees; its flat face is ±12.64 studs at ring 96 and ±21.06 at ring 160).
- **Band height** = studs above the band's bottom. World y = -400 + band height. The ceiling is at band 120 (world -280), the band's top at 128 (world -272).
- `Kit.frame(cfg, angle, ring, y, along)`: +X runs clockwise along the ring, +Z points at the pit.
- Test floors (`Shots.floors`, index 3): top band 104 (world -296), middle band 60 (world -340), bottom band 4 (world -396). The landing deck's top is band 104.
- The camera of the views: 12.07 behind the head, 7.74 above the floor, a level look pitched -3.56 degrees, 70-degree vertical FOV, 1358 x 753 frames (phones 667 x 375).

---

## 0. The main choices in short

1. **Profile: the plateau sits at +72, not the bible's +92.** It has 48 studs of headroom. The three smaller landmarks (44 studs) stand on it and their tops reach the top floor's first sight. The cake wall on ring 96 is 64 studs (band 8 to 72), still the tallest and closest wall of biomes 1 to 4 (Max decides, section 2).
2. **The lead stands at 210 on the lower terrace, oblong along the ring.** The Layer Cake Tower has five tiers, 64 to 24 wide, all backed at ring 88. White and candy-blue tiers alternate (white T1, T3, T5; blue T2, T4). The tier tops are set by the views: T5's icing top (band 94) is 9 studs under the top floor's sightline, so no tier shows there as a bar; T3's icing top (band 58) is 1.4 under the middle floor's sightline, so the middle floor sees T4 and T5 whole and no T3 sliver. Three striped candles (14/18/14 tall) with 4x4x4 amber Neon flames carry the first sight (14.2 x 9.9 degrees).
3. **Value ladder.** Pure white `#FFFFFF` is on the lead only (side face 0.917 in the ambient model). Every other icing, the plates and the dispenser's dome drop to `#EBDFCE` (0.835) and vanilla to `#E9DABF` (0.821). An icing band laid over the plateau's lip carries the middle floor's eye line in `icingWarm`. The palette cap `#FFF6F0` (0.898) still ties the hero at the bottom floor's horizon: the bible change to `#F3E6D4` (0.855) is asked of Max before the build.
4. **Five places, one tall silhouette per quadrant, empty ground between.** Landing (N), Dispenser Yard (E, 98), Cake Court (S, the lead), Lolly Lawn (W, 280), Fountain Steps (NW, 330). Lower-terrace dressing is one group per place; the empty arcs are 31, 20, 28 and 48 degrees. Four candy canes stand in the gaps (46, 128, 256, 306) and hook toward their nearest hero.
5. **Ceiling pieces in clusters of 5, 3, 3 and 1.** NE: pour A, crook 46 and three clouds. SE: crook 128, a small pour and pour B. SW: a small pour, pour C and crook 256. NW: crook 306. The nearest is 23 studs from the candles.
6. **Everything on the 2-stud grid.** Hero, flow, wall and kit sizes are multiples of 2 (details of 1 stud or less excepted). Every story-group item is at scale 1; large variants are their own kit rows.
7. **Budget estimate:** about 1,564 parts, 1,870 instances, 5 PointLights and 15 emitters. That is 19% of the mobile instance cap and below both built biomes.

---

## 1. What I read

- **Maps:** `map_findings.md`, `map_framework.md`, `map_bible.md`, `map_b01.md`, `map_b02.md` and `map_vault.md` (scratchpad).
- **Spec and critique:** `b03_wafer_cliffs_spec_v001.md` and `b03_wafer_cliffs_spec_critique_v001.md` in full; `fix_b01_b02_spec_v001.md` sections 9 to 14 (its framework edits land first) and the grep hits of its critique.
- **Code:** `BiomeBuild.luau`, `Kit.luau`, `Art.luau`, `BiomeAmbience.luau` and `BandTests.luau` in full; `Biome02.luau` (helpers 1-65, falls and pillars 126-174, heroes 178-381, wallDetail 385-426, ceiling 430-480, far, floating, spots and build 485-575); `WorldConfig.luau` (Tile 401-408, Shared 913-965, the B02 block 1237-1572); `BiomePalette.luau` (entries 1-4); `Shots.luau` 14-133; `ShotList.luau` 40-134; `View.luau` 1-80; `WorldChecks.propOverlaps` (118-178).
- **Pictures:** `research/phase3/screens/P3_floorcheck_b01_top_level_S.jpg` (the new 2-stud floor and the first-sight strip).

**State found on 2026-12-01 (17:20):**
- `BiomePalette[3]` digBase is (145, 111, 89) = `#916F59` and digAlternate (123, 94, 76) = `#7B5E4C` (Decided). Its cap is still (255, 246, 240) = `#FFF6F0`.
- `Config.Tile.digSquare = 2`; `Shots.floor` lays 2-stud squares on the world grid with an edge ring.
- `_load.luau:15` and `Dev.MODULES` already list `Biome03`.
- `WorldConfig.luau` is being edited by two sessions. Today `Config.BuiltBiomes` is at line 974, `Config.B02` closes at 1572 and `function Config.square` is at 1574. Anchor edits by key, not by line (section 15.4).

---

## 2. The profile, and why (bible missing item 1; Max decides)

**The bible's section:** lower terrace +8 (rings 64-96), cake wall on ring 96 from +8 to +92, plateau +92 (96-160) with 28 studs under the ceiling. Heroes of 50-60 studs do not fit on it.

**Options weighed (Computed against the views):**
- **Heroes on the 32-deep lower terrace.** Rejected. The middle floor's sightline is band 57-59 over rings 70-96, so a 55-stud hero at band 8 shows only its top 5-10 studs from the middle floor and nothing from the top floor.
- **Plateau at +64.** Rejected: lower terrace +8, a wall to +64 and a shelf at +64 is Crystal Falls' section exactly.
- **Plateau at +72 (chosen).** 48 studs of headroom. Heroes of 44 end at band 116 (4 under the ceiling). The top floor's sightline over the plateau is band 98-100 at rings 104-120, so each plateau hero shows its top 16-17 studs in the first sight. The middle floor's camera (band 67.74) sits 4.3 studs under the plateau's top, so it sees every plateau hero from its feet (band 72.1-72.8). The plateau's top surface is never seen from a test floor; it is seen from the landing (section 16).

**Terraces (config):** `{ floor = 8, inner = 64, outer = 96 }`, `{ floor = 72, inner = 96, outer = 160 }`. The backdrop on ring 160 runs from band 72 to 120 (48 studs).

**Unlike Crystal Falls above:**

| | Crystal Falls (B02) | Wafer Cliffs (B03) |
|---|---|---|
| Lower terrace | +8, rings 64-128 (64 deep) | +8, rings 64-96 (32 deep) |
| Main wall | ring 128 (and the far wall at 160) | ring 96, band 8-72 (64 studs) |
| Upper level | shelf +64, rings 128-160 (32 deep) | plateau +72, rings 96-160 (64 deep) |
| From the bottom floor | wall about 20 degrees tall at 140 studs | cake wall 31.4 degrees tall at 108 studs (Computed) |

The proportions are inverted: Crystal Falls is a wide floor with a narrow shelf; Wafer Cliffs is a narrow floor under a tall, close wall with a wide flat top. The main-wall rings differ (160 against 96), which is the bible's border rule (BIOME_BIBLE.md:53).

**Unlike Glow Circuit below:** its plan is three even 48-stud steps (+4, +52, +100). Wafer Cliffs is one tall wall and one flat top.

**The cake wall is the tallest and closest of biomes 1-4:** Blossom Valley 52 studs on ring 128; Crystal Falls 56 on ring 128; Glow Circuit (planned) 48 on ring 96; Wafer Cliffs 64 on ring 96.

The heroes shrink from the bible's 50-60 to 44. The lead is band 8 to 118, 110 studs: 2.5 times the next tallest (the rule's minimum is 1.5).

**What each floor sees (Computed):**

| Floor (band) | Sightline over the floor's edge at ring 66 / 96 / 128 / 160 | What that floor sees |
|---|---|---|
| Top (104) | 103.8 / 100.7 / 97.4 / 94.2 | The strip under the ceiling: the lead's candles and flames (no tier), the three plateau heroes' tops, the four crooks, five pours in three clusters, three clouds, the far skyline's tops and the backdrop's top 26 studs. Nothing of the cake wall. |
| Middle (60) | 59.8 / 56.7 / 53.4 / 50.2 | The cake wall's top 15 studs (wafer, the high alcoves, the icing band and its drips at eye level), the lead's T4 (blue, all but its foot), T5 (white) and candles, the three plateau heroes from their feet, the far silhouettes, the backdrop above band 75 and the ceiling. |
| Bottom (4) | the lower terrace's lip (band 8) | The lower terrace, the whole cake wall, doors and alcoves, the falls with foam and basins, the lead's T1-T3 in the level look. The rest in the raised look. |

---

## 3. The five places

There is one tall silhouette per quadrant, and the ground between places stays empty. The pillars, pours, balloons and spots live in the gaps, above the ground or on the wall.

| Place | Angles | On the plateau (band 72) | On the cake wall (ring 96) | On the lower terrace (band 8) | Air and ceiling |
|---|---|---|---|---|---|
| **Landing** (N) | 348-12 | none | layers and drips | nothing within 12.5 degrees of north (the deck is above) | none |
| **Dispenser Yard** (E) | 54-118 | Sweet Dispenser 98; PlateauDecor 76; fall 3's CocoaMug 60 | fall 3 at 60; mid alcove 72; high alcove 105 | GumdropGarden 86 | clouds 58, 64, 74 (the NE five) |
| **Cake Court** (S) | 157-259 | PlateauDecor 186; fall 2's CocoaPot 165 | fall 2 at 165 | Layer Cake Tower 210 (183-237); LipFence 174; CupcakeCorner 247 | small pour 234, pour C 248 (the SW three) |
| **Lolly Lawn** (W) | 266-304 | Checker Lollies 280; PlateauDecor 298 | door 285 with the mid alcove 285 over it | DoorStep 285 | none |
| **Fountain Steps** (NW) | 309-345 | Chocolate Fountain 330 | fall 1 at 330; high alcove 316 | basin 1 | none |

**Gaps (empty ground):**
- **NE (12-54):** pillar 46, door 30, spot 30, three balloons (20-34), pour A at 24.
- **SE (118-157):** pillar 128, door 135, spot 146, mid alcove 150; overhead crook 128, small pour 138 and pour B 152.
- **SW (259-279):** pillar 256, spot 260.
- **W-NW (294-322):** pillar 306, spot 310.

**Lower-terrace footprints (Computed, `world.py`):** fall 3 52-68; GumdropGarden 74-94; pillar 128 125-131; spot 146; fall 2 157-173; LipFence 162-183; the lead 183-237; CupcakeCorner 237-259 (pillar 256 inside it); spot 260; DoorStep 279-294; pillar 306 303-309; spot 310; fall 1 322-338. **Empty arcs:** 94-125 (31 degrees), 259-279 (20, a spot only), 294-322 (28, a pillar foot and a spot) and 338-26 across north (48, a spot and a door).

**First sight per compass view** (Computed; top floor, 1358 x 753, x and rows from the top left; the strip is rows 290-400, the trim and plates rows 226-284):

| Look | What is in the strip, left to right |
|---|---|
| N | crook 306 (x 57-237), **fountain top** (x 363-446), landing deck (x 573-785, row 398), pour A (x 810-960), crook 46 (x 1121-1305), clouds 58 and 64 at the right edge |
| E | crook 46 (x 226-363), clouds 58/64/74 (x 354-572), E plate (x 619-739, rows 226-284), **dispenser top** (x 698-797, rows 324-398), crook 128 (x 931-1051), small pour 138 (x 1092-1236), pour B (x 1263 on) |
| S | crook 128 (left edge), small pour 138 (x 217-340), pour B (x 356-510), S plate (x 619-739), **the lead's candles and flames** (x 863-1032, rows 299-405), small pour 234 (x 1178-1353) |
| W | the candles (left edge), small pour 234 (x 298-405), pour C (x 418-565), crook 256 (x 550-642), W plate (x 619-739), **lollies** L2/L1/L3 (x 656-883, rows 325-401), crook 306 (x 996-1134), fountain top (right edge) |

On a phone (667 x 375) the S view puts the candle group at x 425-509, rows 149-202 (84 x 53 px).

**Sizes of each identity piece from the top floor (Computed, direct look):**

| Piece | Angle | Seen band | Degrees (wide x tall) | Phone px |
|---|---|---|---|---|
| Lead: three candles and flames | 210 | 102.8-118 | 14.2 x 9.9 | 76 x 53 |
| Dispenser top | 98 | 99.4-116 | 10.4 x 7.8 | 56 x 42 |
| Lolly L1 head | 280 | 98.9-116 | 9.1 x 7.8 | 49 x 42 |
| Fountain top (top tray and finial) | 330 | 100-116 | 7.0 x 7.9 | 37 x 42 |
| Each crook | | 102-120 | 9.5 x 10.7 | 51 x 57 |
| Big pour / small pour | | 104-120 / 108-120 | 13.7 x 11.0 / 8.2 x 8.2 | 74 x 59 / 44 x 44 |
| CottonCloud 64 / small clouds | | | 10.1 x 7.6 / 5.4-5.7 x 3.8-4.6 | 54 x 41 / about 30 x 22 |

All four heroes' pieces are above the 3-5 degree landmark rule. The lead's candle group is the largest of the four. The big pours are as large, but pale and unsaturated: the candles carry the only pure white, the candy blue and the only flames in the view (open item 9).

**The lead from the top floor in detail:** middle candle seen 102.8-112 (9.2 studs, 6.0 degrees), side candles 102.8-108 (5.2 studs), each flame 4 x 4 (2.6 degrees, 14 px on a phone), each tip 2 x 2. No tier, icing or drip is visible: T5's icing top (band 94) is 9 studs under the sightline (102.9-103.1 over rings 73-74).

---

## 4. Colours, the value ladder and what glows (bible missing items 3, 4, 7, 8)

**Palette roles (BiomePalette[3], generated; not changed here except the cap ask):**
- **Wall (cliff):** `#F3CC8E`, the wafer: L 0.865, C 0.090, side face 0.797.
- **Dark square:** `#CFAD79`.
- **Cap:** `#FFF6F0` (L 0.978, side 0.898). **Max decides:** `#F3E6D4` (L 0.930, side 0.855) before the build (section 4.3).
- **Accent (pop):** `#2F7BFF`, candy blue (C 0.210).
- **Glow:** `#9A5CFF` (Neon part `#643CA6`). Only the landing's DeckGlow and lamp use it, through the framework.
- **Backdrop:** back3/back4/back5 `#FFD9A8` `#F5BE8A` `#D99A6A` (side faces 0.835 / 0.775 / 0.681). back1 and back2 are unused.
- **Dig floor (Decided):** `#916F59` / `#7B5E4C`, 2-stud squares.
- **Ore:** `#2F7BFF`, Neon part `#2662CC` (measured render `#0194FE`).

**Secondary colours (B03.colors; Computed Oklab L / C / hue; relative luminance; "side" = the colour times the WaferCliffs Ambient (236,226,212) in linear light, which is what every wall and tier side shows with the sun overhead):**

| Key | Hex | L | C | h | lum | side | Used for |
|---|---|---|---|---|---|---|---|
| icing | `#FFFFFF` | 1.000 | 0.000 | - | 1.000 | 0.917 | **the lead only:** white tiers, icing on blue tiers, candle bands |
| plate | `#EBDFCE` | 0.909 | 0.026 | 77 | 0.749 | 0.835 | the five nameplates (light plates) |
| icingWarm | `#EBDFCE` | 0.909 | 0.026 | 77 | 0.749 | 0.835 | the icing band and wall drips, ceiling pours, the dispenser's dome, cupcake icing, sprinkle patches, lolly-tree swirls |
| vanilla | `#E9DABF` | 0.893 | 0.040 | 82 | 0.712 | 0.821 | cane cream, lolly checker and sticks, dispenser posts and panel, mugs, the pot, fountain bowl, column, trays and finial, macaroon filling |
| lemon | `#EADB9A` | 0.889 | 0.085 | 97 | 0.705 | 0.818 | 2-stud parts only: sugar tops, the cupcake drop, one dispenser cube, sprinkles (it sits 0.037 from the wafer) |
| flossLight | `#DCE9FB` | 0.930 | 0.028 | 257 | 0.805 | 0.851 | cotton candy tops |
| skyLight | `#D0E0F8` | 0.902 | 0.037 | 258 | 0.735 | 0.825 | sugar tops |
| apricotLight | `#FACEA6` | 0.880 | 0.072 | 64 | 0.672 | 0.811 | sugar tops |
| floss | `#C4DCF8` | 0.886 | 0.047 | 252 | 0.697 | 0.810 | cotton candy |
| sky | `#A9C6F0` | 0.820 | 0.067 | 258 | 0.551 | 0.748 | gumdrops, lollipop-tree heads, macaroons, balloons |
| apricot | `#E9B48C` | 0.809 | 0.082 | 58 | 0.519 | 0.746 | gumdrops, macaroons, a balloon, sprinkles |
| popLight | `#8DB8FF` | 0.779 | 0.112 | 260 | 0.472 | 0.709 | rock candy (the ore's hint, beside an animal spot) |
| ceiling | `#D9AE78` | 0.777 | 0.086 | 72 | 0.464 | 0.717 | sponge: the slab's underside with the soft tile |
| biscuit | `#D4A066` | 0.742 | 0.097 | 68 | 0.401 | 0.686 | cookies, door and alcove frames, cane feet, lolly bases, cupcake tops, basin walls, a macaroon |
| caramel | `#BE8048` | 0.652 | 0.105 | 61 | 0.269 | 0.604 | the middle filling layer, the trim's bottom stripe, the dispenser cabinet, cupcake wrappers, mug rims, fountain bands, the balloons' sweets |
| milkChoc | `#8C6046` | 0.529 | 0.069 | 51 | 0.144 | 0.490 | fall edges, dashes, lip rolls and foam, basin surfaces, cocoa, **the alcove and door recesses** |
| choc | `#684838` | 0.433 | 0.051 | 48 | 0.079 | 0.400 | two filling layers, cane stripes, fall sheets, the trim's top stripe, the cake board, tray tops, curtains, alcove panels |
| plateText | `#684838` | | | | 0.079 | | the plates' text (0.477 from the plate) |
| recess | `#8C6046` | 0.529 | | | 0.144 | 0.490 | = milkChoc (critique S20) |
| flame | `#FFC233` | 0.847 | 0.161 | 83 | 0.601 | | particles and the lead's light colour only, never a part |
| flameNeon | `Color3.new(0.58, 0.4412, 0.116)` = `#94711E` | 0.568 | 0.105 | 84 | 0.181 | | the candle flames and tips as Neon parts |

`lemonLight` is gone: its sugar tops are `lemon` now.

### 4.1 The ladder

Side faces, lightest first: hero white **0.917**; cap 0.898 (0.855 if Max agrees); flossLight 0.851 (cloud tops, 0.066 under the hero); plate and icingWarm 0.835 (0.082 under); back3 0.835; skyLight 0.825; vanilla 0.821; lemon 0.818; wafer 0.797; back4 0.775; sky 0.748; ceiling sponge 0.717; back5 0.681; caramel 0.604; pop 0.549; milkChoc 0.490; choc 0.400. Every non-palette colour sits at least 0.06 under the hero, the step `palette_check` rule 1 calls visible; only the palette cap does not (below).

- **Top floor:** no full-width light band. The trim is choc, wafer and caramel (no `icingWarm` stripe), so the band right above the strip is mid to dark.
- **Middle floor:** the eye line is the icing band laid over the plateau's lip (section 6), in `icingWarm` (0.835), whatever the cap does. The lead's T4 crosses that band in candy blue (0.549), so the tower's edge never merges with the wall top. T5 (white) is seen mostly against back4 and back5 (0.775 and 0.681; Computed: its outline lands on band 84-120 of the backdrop, back3 only below 88).
- **Bottom floor:** the lower terrace's lip (Cliff1 and Cap1 at ring 64, band 4-8) is the floor's horizon, in the palette cap. A choc board line (band 8-10) separates it from the white T1 above. Only the bible change fixes the lip's value (section 4.3).
- **Pure white** is on the lead only: tiers, icing slabs and candle bands. The lollies' checker and sticks, the dispenser's posts and panel are vanilla.
- **Not changed:** the Shared landing rails (250,246,235), side 0.893, at north only.

### 4.2 Saturation

Chroma 0.21 (the candy blue) appears only on:
- the lead (tiers T2 and T4, icing on T1/T3/T5, candle bands, dots), the lollies' checker and stick stripes, the dispenser's candy, dial and knob, the fountain's finial top (heroes);
- the animal spots (interactables);
- the RockCandy's crystal (the ore's hint).

Balloon sweets are caramel with vanilla twists (decor, not rewards). Lemon and apricot are at C 0.085 and 0.082, under the wall's 0.090 (critique S7). The flames are the only Neon in view besides the rock candy's 1-stud glint.

### 4.3 Rules checked (Computed)

- **Pink (hue 330-25 with C ≥ 0.08):** none. Chocolate is at hue 48 but C 0.05; apricot at hue 58.
- **Near-black (lum < 0.07):** none. `choc` is lifted from (99,68,52), lum 0.070 on the line, to (104,72,56), lum 0.079 (critique S20). The darkest colour is now 0.079.
- **Chocolate against the new floor:** `choc` is 0.137 from `#916F59` in Oklab (0.074 from the dark square). It never meets the floor on screen: the lip (cap) and the board stand between them.
- **milkChoc is 0.043 from the floor.** It is used on the wall, the falls and in basins behind biscuit rims, never next to the floor on screen.
- **The cap ask (Max decides, before the build, not after):** `#F3E6D4`, L 0.930, side 0.855. It passes rule 4 (cap ≥ wall + 0.05 = 0.915). The critique computed B02's and B04's accents at 0.206 and 0.201 from it. Steps: edit biome 3's cap in `bible_data_v002.json`, run `python -I bible_build.py` in `art/world`, re-sync `BiomePalette` into Studio, re-run `palette_check` and the rendered cap check. Without it the bottom floor's horizon lip ties the hero (0.898 against 0.917). The cap also colours the alcove ledges and the plateau's top, which the landing sees.

### 4.4 What glows (bible missing item 4)

- **The three candle flames and tips.** Neon part `flameNeon` = `#FFC233 x 0.58`. This is Star Side's measured chart row: in the close view under the surface preset it rendered `#FFB900` (`close_final_check.txt` line 10, `near_star_glow058_8.csv`).
- **One RockCandy glint** (`oreNeon`, the ore's own Neon part), in the DoorStep group.
- **The landing's DeckGlow, stop and lamp** (framework).

**Two open points on the flame (critique S8), both before the build:**
1. **A capture.** The chart row was measured under the hub's daytime preset; `render_check_v001.md` (Limits) says the underground ambience and bloom change how Neon reads. Take one capture of a candle under the WaferCliffs preset. If the flame lands more than 15 degrees off hue 83, use x 0.5.
2. **Max decides the rule-10 pair.** `#FFB900` is 0.113 from Blossom Valley's rendered glow `#E68F00`, with a 13.4-degree hue gap: the pair `palette_check` rule 10 flags for glows two places apart (under 30 degrees and under 0.15). The flame is a secondary colour, so the checker does not run on it. Options: keep the amber (recommended: three small flames against Blossom Valley's full orange trim ring; the two never share a frame), or use Comet Nugget's measured row, `#FFD84A x 0.65` rendering `#FEF200` (0.250 away, 38.4 degrees: passes), a lemon-yellow flame near the clip.

**Why the violet palette glow stays off the candles:** an amber palette glow would fail rule 10 against Blossom Valley's `#FFC65A`. So the flame stays a secondary colour on the hero. The trim has no Neon stripe.

---

## 5. The shell and the ceiling (framework; config only)

| Element | Where | Size | Colour | Parts (est.) |
|---|---|---|---|---|
| Ceiling slab | rings 66-168, band 120-128 | 8 thick | `ceiling` (sponge) with the soft tile on its underside (`ceilingTile = true`) | 76 |
| Trim ring | ring 64, band 120-128, 2 deep | stripes, top first: 2 `choc`, 4 `cliff` with the soft tile, 2 `caramel` (critique M2) | no Neon | 108 (the lowest stripe as `Art.band`, +42: critique S12) |
| Nameplates | sides 6, 12, 18 (E, S, W) on the trim, plus the two landing signs | 16.85 x 8 and 10.4 x 6 | `plate` `#EBDFCE` with "WAFER CLIFFS" in `plateText` | 3 + 2 |
| Cliff 1 + Cap 1 | ring 64, band 0-4 cliff, 4-8 cap (the lower terrace's lip) | | `cliff`, `cap` | 101 |
| Cliff 2 (the cake wall) | ring 96, band 8-68, 8 thick, tiled: the wafer | | `cliff` | 24 |
| Cap 2 (the plateau) | rings 95-160, band 68-72 | | `cap` (its lip is covered by the icing band, section 6) | 72 |
| Backdrop | ring 160, band 72-120, top first: 14 `back5` (caramel, behind the first sight), 18 `back4` tiled, 16 `back3` tiled | | palette keys, list form | 72 |
| Landing | north, deck top band 104 | Shared | Shared.landingColors | 25 |

**The ceiling is sponge with five icing pours, not white all over.** A white ceiling would be the largest light area in every raised view and lighter than the hero, Blossom Valley's failure (ceiling 0.88 above the blossom's 0.79).

**Nameplates stay on sides 6, 12, 18 (critique S15 not applied).** Computed: in the S view the plate sits over open strip (pour B ends at x 510, the candles start at x 863). In the E and W views it sits 40 and 76 px above the dispenser and the lollies (rows 226-284 against 324 and 360) and overlaps them sideways by 41 and 71 px. Sides 5 or 7 put the E plate over cloud 74 or the dispenser's right half instead; sides 17 or 19 put the W plate over crook 256 or lolly L1. The plate is now 0.082 under the hero. Nothing reads the `Facing` attribute (BiomeBuild.luau:53 only writes it), so a move is a one-line change if the blind review flags it.

---

## 6. The cake wall: layers, icing band, drips, doors and alcoves (bible missing item 6; "alcoves with 8-12 spots")

**Layers.** Facings laid in front of the wafer (`Art.ringFace`, thickness 1, 24 sides each, 96 parts):

| Band | Height | Face ring | Colour | What it is |
|---|---|---|---|---|
| 8-20 | 12 | 96 | wafer (cliff, tiled) | the doors |
| 20-24 | 4 | 95 | `choc` | filling |
| 24-36 | 12 | 96 | wafer | the middle alcoves |
| 36-40 | 4 | 95 | `caramel` | filling |
| 40-52 | 12 | 96 | wafer | the falls' dashes |
| 52-56 | 4 | 95 | `choc` | filling (just under the middle floor's sightline) |
| 56-68 | 12 | 96 | wafer | the high alcoves (seen from the middle floor) |
| **68-72** | 4 | **94** | **`icingWarm`** | **the icing band:** laid one stud in front of the cap's lip (ring 95), so the middle floor's eye line is non-hero icing whatever the bible cap is (Proposed; it serves critique M2) |

**Drips.** Blocks on the wafer face, hanging under each layer:
- Positions are whole studs from the side's middle: an even split per side, plus a seeded integer jitter of -1, 0 or +1 (`rng:NextInteger`, seed 303), clamped to ±floor(12.64 − width/2) so no drip passes a corner (critique S5).
- Every fourth placed drip is 4 wide and ends in a 2 x 2 tip.
- Lengths are 2, 4, 6 or 8 only (critique M5).
- The top row is 2 deep (rings 94-96), flush with the icing band's face; the others are 1 deep (95-96), flush with the filling faces.

| Row hangs from | Colour | Per side | Sides | Lengths in turn | Placed (Computed) | Parts |
|---|---|---|---|---|---|---|
| band 68 (the icing band) | icingWarm | 5 | every side | 4, 8, 2, 6 | 76 (19 wide) | 95 |
| 52 | choc | 3 | every 2nd | 2, 6, 4 | 21 (5 wide) | 26 |
| 36 | caramel | 3 | every 3rd | 4, 2, 6 | 16 (4 wide) | 20 |
| 20 | choc | 3 | every 2nd | 2, 4, 6 | 21 (5 wide) | 26 |

No drips: within 8 studs of a fall's middle; within 9 studs of an alcove's middle (critique S5: a 4-wide drip then stays clear of the 12-wide arch); between 190 and 230 degrees (behind the lead). Counted without the jitter; it can flip one or two.

Both models carry `LF_AllowFloat` (as Biome02's veins, Biome02.luau:390) and `LF_AllowOverlap` (they are facings that doors, falls, lip rolls and the lead's surroundings touch).

**Doors and alcoves.** There are 8. Each uses `Biome.alcove` (BiomeBuild.luau:409-424) on `Biome.onWall(cfg, angle, 96, 0, ledgeTop)`, plus two biscuit jambs and a knob (doors) or a dark inner panel (alcoves), Biome03's own. Sizes (critique M5, S20):
- recess 8 x 8 x 0.6 (`recess` = milkChoc, L 0.529: no longer a flat dark box)
- ledge 10 x **2** x 3 (`cap`)
- arch 12 x 2 x 2 (`biscuit`); jambs 2 x 8 x 2 (`biscuit`)
- doors: a knob 2 x 2 x 1 (`biscuit`), 2 along and 4 above the ledge top
- alcoves: a panel 4 x 4 x 0.4 (`choc`) at the recess's middle
- spot 3 x 0.3 x 3 (`pop`)

6 parts and 1 spot each.

| Row | Angles | Ledge top (above the lower terrace / band) | Ledge sits on | Arch ends at | Seen from |
|---|---|---|---|---|---|
| Biscuit doors | 30, 135, 285 | 2 / band 10 | the terrace | band 20 (touches the choc layer) | bottom floor at eye height: 6.4 x 6.4 deg (34 x 34 px on a phone); the close views |
| Middle row | 72, 150, 285 | 18 / band 26 | the choc layer (20-24) | band 36 (touches the caramel layer) | bottom floor: 6.3 x 6.2 deg |
| High row | 105, 316 | 50 / band 58 | the choc layer (52-56) | band 68 (touches the icing band) | middle floor, just under its eye: 6.4 x 6.0 deg; bottom raised |

**Every alcove sits on a side's flat face (critique M1).** Doors 30, 135 and 285, the middle alcove 150 and the high alcove 105 are at side centres. The middle alcove 72 and the high alcove 316 are 3 and 1 degrees off centre; their 12-wide arches end 11.0 and 7.7 studs from the middle, inside the 12.64 half side. `wallDetail` asserts it (section 15).

**Animal spots:** 8 alcove spots plus 4 terrace spots at 30, 146, 260 and 310 (ring 72) make 12. The check wants 8-12. Spot 30 stays 22 studs in front of door 30; spot 298 moves to 310 (critique M4).

**Clearances (Computed, `world.py`):** each alcove is at least 12 degrees from a fall's middle; no door ledge, jamb or arch overlaps a group, basin or pillar foot (0 overlapping pairs).

---

## 7. The four heroes

### 7a. Lead: the Layer Cake Tower (bible missing item 2)

**Placement:** angle **210** (the middle of side 14), ring 80, on the lower terrace (band 8): `Kit.frame(cfg, 210, 80, band 8)`.

**Footprint against a 32-deep terrace (Computed, `lead.py`):**
- Oblong along the ring; every tier is backed at ring 88, fronts step back 2 per tier. No tier overhangs the one below (critique S11).
- The worst back corner on the neighbouring sides' planes (`back·cos15 + (w/2)·sin15`) keeps these clearances to the face behind it: board 1.49 (wafer 96), T1 1.72 (filling 95), T2 3.01, T3 4.30, T4 4.60 (icing band 94). T4's top part, T5 and the candles stand above the plateau's top.
- The nearest parts to the pit's axis are the board and T1's icing at ring 65.
- A notch in the cake mass stays rejected: `Biome.shell` builds Cliff 2 as a full ring (BiomeBuild.luau:125).

| Part | Width along | Rings | Band | Body colour | Icing (2 thick, +1 front and sides, 1 short of the back) |
|---|---|---|---|---|---|
| Board | 66 | 65-89 | 8-10 | choc | – |
| T1 | 64 | 66-88 | 10-26 (+26-28) | **icing (white)** | pop, blue drips, a row of 8 blue dots |
| T2 | 54 | 68-88 | 28-42 (+42-44) | pop | white, white drips |
| T3 | 44 | 70-88 | 44-56 (+56-58) | **white** | pop, blue drips, 5 dots |
| T4 | 34 | 72-88 | 58-74 (+74-76) | pop | white, white drips |
| T5 | 24 | 74-88 | 76-92 (+92-94) | **white** | pop, blue drips, 3 dots |
| Candles | 6 x 6 at along -8, 0, +8, ring 79 (76-82) | | -8 and +8: 94-108; middle: 94-112 | 2-stud bands from the bottom: white / blue alternating, white at both ends | – |
| Flames | 4 x 4 x 4 + 2 x 2 x 2 tip, Neon `flameNeon` on each | | sides 108-112 + 112-114; middle 112-116 + 116-118 (2 under the ceiling) | | |

**Drips and dots (critique S6, centred):**
- Front drips: 2 wide x 1 deep, `x = (k − (n+1)/2) · 4` with n = floor(w / 4): 16, 13, 11, 8 and 6 per tier.
- Two side drips down each side.
- Lengths cycle 6, 2, 8, 4, cut to the body height minus 2 on blue tiers and minus 6 on white tiers.
- The white tiers carry candy-blue dots (2 x 2 x 0.5) every 8, `x = (k − (n+1)/2) · 8`, with their bottom 2 above the tier's foot. The cut keeps every drip 2 studs above the dots.

**Height:** band 8 to 118 = 110 studs. The cake's top (T5's icing) is band 94.

**Why these tier heights (critique S1, applied with my numbers):**
- **Top floor:** T5's icing top (94) is 9 studs under the sightline, so no tier, icing or drip shows as a bar on the floor's horizon (the R3:63 read). The first sight is the three candles and flames (section 3). The critique's own heights (18/16/16/14/12) end the cake at band 96; mine end at 94 and also clear the middle floor (next point).
- **Middle floor:** T3's icing top (58) is 1.4 studs under the middle floor's sightline (59.4 at ring 70), so T3 is hidden and no 44-wide sliver shows. T4 shows 59.2-74 and its icing to 76 (the body 10.1 x 22.9 deg; 54 x 122 px on a phone), T5 76-92 and its icing to 94 (10.3 x 15.6 deg), the candles whole. T4 is the widest form the middle floor can see whole.
- **Bottom floor:** the readable mass 25-45 above the floor (band 29-49) is T2 (blue, 28-44 with its white icing) and T3's foot. T2 measures 9.2 x 35.9 deg (49 x 192 px on a phone); T1 11.6 x 44.4 deg.
- **Colours:** T4 is blue, so where it crosses the icing band at the middle floor's eye line (band 68-72) it contrasts (side 0.549 against 0.835). That answers the critique's M2 point about T3's white icing merging with the white lip. It also answers S19: T5 (white) is seen against back4 and back5 (0.14 to 0.24 darker), so no backing silhouette is needed.
- **No flat mass 5-11 under the ceiling (band 109-115):** above band 94 there are only the candles and flames.

**Light:** a PointLight inside the middle flame (band 114): range 40, brightness 1, colour (255, 196, 120), Shadows off. The 1-stud bulb (`flameNeon`) hides in the flame.

**Emitter:** `Sparkle` (the bible's "sugar sparkle on the icing") on T5's icing, Top. Resized to size 1.6 → 0.6 with `sizeJitter` 0.3, rate 3 (critique S9: at 0.5 it was under 2 px on a phone). `Embers` is dropped: at speed 1.5-3 from band 117 it reached the ceiling within 3 studs.

**Element tags:** `lead` = the board, the bodies and all five icing slabs; `leadTop` = the candle bands, flames and tips. BandTests reports both (View.samples takes any Element value; View.luau:39-42).

**Parts:** 130, plus 1 bulb (board 1, tiers 5, icing 5, front drips 54, side drips 20, dots 16, candle bands 23, flames 3, tips 3).

### 7b. Sweet Dispenser (E)

**Placement:** angle 98 (clear of the E plate's middle at 90), ring 118, on the plateau. 22 wide, 44 tall (band 72-116).

**Parts, bottom to top (all sizes on the grid):**
- **Feet:** 4 x (4 x 2 x 4) `choc` at ±8 along, ±6 across.
- **Cabinet:** 20 x 12 x 16 `caramel` (band 74-86).
- **Front panel:** 14 x 8 x 1 **`vanilla`** (was `icing`: critique M2).
- **Coin dial:** 6 x 6 x 1 `pop` with a 2 x 2 x 2 `choc` knob.
- **Chute:** an 8 x 2 x 4 `choc` tray reaching toward the pit.
- **Cage:** a base 22 x 2 x 18 `choc` (band 86-88); 4 corner posts 2 x 16 x 2 **`vanilla`**; a top 22 x 2 x 18 `choc` (band 104-106).
- **Candy pile:** 13 cubes of 4 in `pop`, `vanilla` and one `lemon`, stepped 7-3-2-1 toward the pit (the top cube now at z 0, not -1).
- **Stepped dome:** 18 x 2 x 14, 12 x 2 x 10, 6 x 2 x 6 `icingWarm` (band 106-112).
- **Knob:** 4 x 4 x 4 `pop` (band 112-116).

**No glass (bible missing item 11):** the open cage shows the candy, with no transparency on phones.

**Light** inside the pile (22 above the plateau, 2 toward the pit): range 30, brightness 0.6, (225, 235, 255).

**Emitter `Sweets`:** candy squares popping from the chute into the tray (rate 0.7, gravity -40, `sizeJitter` 0.25).

**Seen:** from the top floor, its top 16.6 studs (10.4 x 7.8 deg); from the middle floor, the whole of it (10.1 x 19.4 deg); from the bottom floor raised, 79.9-116 (8.5 x 11.3 deg).

**Parts:** 32, Element `hero`.

### 7c. Checker Lollies (W)

**Placement:** angle 280 (clear of the W plate's middle at 270), on the plateau. Three lollipops. Each head is 4-stud cubes in a `pop` / **`vanilla`** checker with its corner cells left out (a stepped disc). Each stick is 4 x 4 in 4-stud stripes of **`vanilla`** and `pop`, on an 8 x 2 x 8 `biscuit` base. The head starts 2 below its stick's top.

| Pop | Along | Ring | Stick | Head (cells) | Head band | Turn | From the top floor |
|---|---|---|---|---|---|---|---|
| L1 | 0 | 116 | 24 (band 74-98) | 5 x 5 − 4 = 21 cells, 20 wide | 96-116 | 0 | 17.1 of 20 studs (9.1 x 7.8 deg) |
| L2 | **-16** | 108 | 20 | 12 cells, 16 wide | 92-108 | -12 | 8.4 of 16 (7.6 x 4.0 deg) |
| L3 | +20 | 126 | **16** (was 12) | 12 cells, 16 wide | **88-104** | +10 | 6.3 of 16 (6.6 x 2.6 deg) |

- L2 moves from along -17 to -16 so its base lands on the grid.
- L3's stick grows from 12 to 16, so it shows 6.3 studs instead of a 2.4-stud sliver from the top floor.
- From the middle floor all three are whole (L1 8.9 x 18.7 deg).

**Light:** inside L1's head: range 30, brightness 0.6, (230, 238, 255).

**Parts:** 63 (L1 28, L2 18, L3 17), Element `hero`. The heads are vertical discs, so there is no flat bar.

### 7d. Chocolate Fountain (NW)

**Placement:** angle 330 (the middle of side 22), ring 110, on the plateau. 28 wide, 44 tall (band 72-116). Sizes on the grid (critique M5).

**Parts:**
- **Bowl:** 28 x 4 x 28 (band 72-76), walls 2 thick in `vanilla`. The front wall stands at ring 96 and is open for 8 studs (the spout). Inside: a 24 x 1 x 24 `milkChoc` surface (band 75-76).
- **Column:** 6 x **32** x 6 `vanilla` (band 72-104), with a `caramel` 8 x 2 x 8 band under each tray (88-90 and 102-104).
- **Middle tray:** 20 square, **2 thick**, band 90-92: a `vanilla` slab with a 16 x 2 x 16 `choc` top set flush into it.
- **Top tray:** 14 square, band **104-106** (14-16 under the ceiling, out of the trap zone): `vanilla` with a 10 x 2 x 10 `choc` top.
- **Finial:** **8 x 4 x 8** and **4 x 4 x 4** `vanilla`, then a **4 x 2 x 4** `pop` top (band 106-116).
- **Curtains:** `choc` sheets, 1 thick, on the pit side from each tray's front edge down to the one below: 10 x 12 (band 92-104, ring 102-103) and 14 x 14 (band 76-90, ring 99-100).
- **Fall 1:** pours from the spout over the lip, down the cake wall into basin 1 (section 8).

**Light:** inside the column (20 above the plateau): range 30, brightness 0.6, (255, 214, 160).

**Emitter `Drops`:** on an unseen plate under the top tray (`sizeJitter` 0.3).

**Seen:** from the top floor, the top tray, the upper curtain and the finial (7.0 x 7.9 deg); from the middle floor, the whole of it (14.3 x 21.7 deg).

**Parts:** 19, plus fall 1's 16. Element `hero` (bowl, column, trays, finial) and `flow` (curtains).

---

## 8. Flow: three chocolate falls and four candy-cane pillars

### Falls (bible missing item 6; "three chocolate falls with basins")

**Where:** at the middle of a side, so the sheet lies flat on the wall:

| Fall | Angle | Source |
|---|---|---|
| 1 | 330 | the fountain's spout |
| 2 | 165 | a **`CocoaPot`** lying on its side on the plateau, its mouth at the lip (centre ring 103, front ring 96.5), with a 4 x 2 x 2 `milkChoc` spill from its mouth onto the lip roll (critique S17) |
| 3 | 60 | a `CocoaMug` (centre ring 101, front ring 96), with a 4 x 8 x 0.5 `choc` overflow strip down its front from its rim (band 82) to the lip roll (band 74) |

**The sources from below (Computed, `falls.py`):** the pot shows 7.3 studs above the lip roll from the bottom floor and 9.7 from the middle floor; the mug 6.6 and 8.8. (v001's chocolate bar showed 2.3 and 3.3.)

**Each fall, top to bottom (critique M3 and M5):**
1. **Source lip:** a milk-chocolate roll 12 x 4 x **4** `milkChoc` over the plateau's edge (rings 92-96, band 70-74).
2. **Sheet:** rings 93.8-95, band 8-72 (64 tall). A 6-wide `choc` centre strip with two 2-wide `milkChoc` edges, 0.2 proud. It stands in front of the icing band at its top.
3. **Colour banding:** four `milkChoc` dashes, 2 x 4 x 0.4, at bands 60, 46, 32 and 18, alternating ±1 along. Not Neon, so nothing clips.
4. **Foot foam:** 14 x **4** x **4** `milkChoc` (band 8-12, rings 89.8-93.8), with a 4 x 4 x 4 **blob built on it** (band 12-16). v001's config held the blob but its code never built it.
5. **Basin on the lower terrace:** 22 along x 14 deep x **2** tall, rings 81-95.
   - Walls 2 thick in `biscuit` (band 8-10): front and two sides. The back is the cake wall.
   - Surface 18 x **1** x 12 `milkChoc` (band 8-9: the chocolate sits 1 under the rim).
   - Deep middle 10 x 0.6 x 6 `choc`, centred at `low + surface − deep.Y/2 + deepLift` (its top 0.04 above the surface; v001's `low + surface/2 + deepLift` buried it).
   - It never reaches the dig floor: the terrace lip at ring 64 is 17 studs away.
6. **Emitters:**
   - `Drops`: choc to milkChoc squares down the sheet; speed 10-19, `sizeJitter` 0.3, so they do not run as even dashes.
   - `Splash` on the foam's top: speed **8-12** with gravity -30 (rises 1.1-2.4 studs), `sizeJitter` 0.3.

**Seen (Computed):** from the bottom floor the foam shows 2.1 studs over the rim and the blob whole (v001: hidden); from the bottom close view 1.5 and the blob whole; the sheet 31.7 x 5.2 deg. From the middle floor, the sheet's top 15 studs and the source.

**Models:** `LF_AllowFloat` and `LF_AllowBury`, as Biome02's falls (Biome02.luau:164-165). The source clone carries `LF_AllowOverlap` (the spill and the lip roll touch it).

**Parts:** 16 per fall, plus the pot (6) and spill (1), the mug (8) and strip (1).

### Candy-cane pillars (bible missing item: "four full-height candy-cane pillars")

**Where:** four canes on the lower terrace at ring 86: 46, 128, 256 and 306. The gaps between them are 82, 128, 50 and 100 degrees (never 90 apart).

**Which way each crook bends (critique S4).** Rule: **each crook bends toward its nearest hero by angle.**

| Pillar | Nearest hero | Curl | Hook end |
|---|---|---|---|
| 46 | dispenser 98 (52 degrees) | +1 (clockwise) | 55 |
| 128 | dispenser 98 (30) | -1 | 119 |
| 256 | lollies 280 (24) | +1 | 265 |
| 306 | fountain 330 (24; the lollies are 26) | +1 | 315 |

In the E view, crooks 46 and 128 bracket the dispenser. In the W view, crook 256 points at the lollies, with 14 px of strip between its hook and L2's head.

**Each cane:**
- **Foot:** two crossed 10 x 2 x 6 `biscuit` slabs (band 8-10).
- **Stem:** 4 x 4, band 8 to 104, in 24 stripes 4 tall, alternating `vanilla` and `choc` (value contrast, no pink).
- **Crook (critique M5):** 4-deep blocks `{ along (x curl), bottom, width, height }`: `{0,104,4,4}, {2,108,4,4}, {4,112,4,4}, {8,116,8,4}, {12,112,4,4}, {12,108,4,4}, {12,104,4,4}`. Every block joins the next. The crook is 16 wide; the apex touches the ceiling (the cane hooks it); the hanging end reaches band 104. The colours continue the stripes.

**Why a crook:** it bends along the ring, so the pit centre sees the J in profile. From the top floor it is 9.5 x 10.7 deg: a first-sight frame piece in every view.

**Parts:** 33 each, 132 in all, Element `pillar`.

---

## 9. Ceiling pieces and floating pieces (bible missing item 6)

**Icing pours** (`icingWarm`), flush with the ceiling (visibly attached), **in clusters (critique S3):**

| Pour | Angle | Ring | Size | Drips `{along, towards the pit, width, length below the ceiling}` | Cluster |
|---|---|---|---|---|---|
| A | 24 | 78 | big | {-7,3,2,8}, {-4,6,4,12}, {1,5,2,6}, {6,2,4,14}, {9,-3,2,10} | NE five: pour A, crook 46, clouds 58/64/74 |
| D | 138 | 78 | small | {-3,1,2,6}, {2,2,4,10} | SE three: crook 128, pour D, pour B |
| B | 152 | 80 | big | {-6,4,4,12}, {1,5,2,8}, {6,2,4,14} | |
| E | 234 | 78 | small | {3,1,2,6}, {-2,2,4,10}, {1,-3,2,8} | SW three: pour E, pour C, crook 256 |
| C | 248 | 78 | big | A mirrored: {7,3,2,8}, {4,6,4,12}, {-1,5,2,6}, {-6,2,4,14}, {-9,-3,2,10} | |

Crook 306 stands alone over the W-NW gap (a cluster of 1).

**Each pour:**
- **Big:** two crossed slabs 20 x 2 x 14 and 14 x 2 x 20 (0-2 under the ceiling) and a 10 x 2 x 10 lump (2-4 under).
- **Small:** 12 x 2 x 8 and 8 x 2 x 12, and a 6 x 2 x 6 lump.
- A 4-wide drip ends in a 2 x 2 x 2 tip.
- Drip positions are on the grid: 2-wide drips at odd offsets, 4-wide at even ones.

**Clearances (Computed, `checks2.py`):**
- The drips sit at rings 69-78, inside the 64-90 first-sight zone; their bottoms are 6-14 under the ceiling.
- The nearest pour part to the candle group is pour E at 23.2 studs (28.8 from the candles' middle); pour C at 36.2. Both clear the 20-stud rule.
- Pours D-B and E-C are 2.1 and 2.4 studs apart (they read as pairs within their clusters); pour C is 4.4 from crook 256.
- Pour A is 7 degrees clear of the landing's posts.
- Element `hanging` on the drips.

**Parts:** 41 (A 10, D 6, B 8, E 7, C 10).

**Sprinkles.** An unseen 16 x 1 x 12 plate hangs 5 under each big pour, with two emitters each (lemon to apricot, sky to icingWarm, `sizeJitter` 0.35): 3 plates, 6 emitters.

**Cotton candy** (kit models at scale 1, critique S13), the NE cluster's three clouds. Each is `{angle, ring, bottom band, yaw, model}`:
- {64, 84, 104, 20, CottonCloud} (16 x 12, 12 tall)
- {74, 92, 108, 200, CottonCloudSmall} (10 x 8, 8 tall)
- {58, 98, 100, 110, CottonCloudSmall}

They top out at band 116 or lower. They moved from 62/71/54 so the turned crook 46 clears them (3.8-3.9 studs; v001's cloud at 54 would have overlapped its hook). `LF_AllowFloat`.

**Balloon sweets** (`BalloonSweet` kit: a **caramel** wrapped sweet with vanilla twists on a string under a stepped balloon; the generator recolours the balloon and its knot). **One cluster of three over the NE gap** (critique S16: the SE trio is dropped, −24 parts). Each is `{angle, ring, bottom band, yaw, balloon}`:
- {26, 78, 70, 0, sky}
- {34, 84, 76, 40, apricot}
- {20, 86, 66, 300, sky}

Lemon is no longer used on balloons (0.037 from the wafer behind them). They top out at band 98 or lower: hidden from the top floor, at eye level from the middle floor.

**Far silhouettes** on the backdrop at ring 160, 1 stud thick, 0.1 proud, in `back5`, in front of `back3` and `back4`. They use fixed steps on the grid (critique M5):
- stack: steps 12, 10, 8 tall; widths base, −4, −8; top band 102
- cake: steps 16 and 12 tall; widths base, −8; top band 100

| Kind | Angles (base width) |
|---|---|
| Stack | 18 (16), 136 (14), 168 (12), **225** (18; was 232) |
| Cake | **33** (20; was 34), 152 (22), **243** (20; was 244) |

- **Corners (critique M1):** every item now fits its side's flat face (half side 21.06 at ring 160). The worst cases are cakes 33 and 243 at 18.39; v001's stack 232 ran 7.58 past its corner. `far` asserts it.
- They come in three groups (NE, SE-S, SW). None is nearer than 15 degrees to a hero.
- From the top floor they show 5.8-7.8 studs above the far horizon (band 94.2); from the middle floor 4.6-7.3 deg wide.

---

## 10. The prop kit (ReplicatedStorage.WorldKit.WaferCliffs)

**Conventions (critique M5, S13):**
- Round sweets are stepped: each tier is two crossed slabs (w x (d−2) and (w−2) x d), the trick of Biome01.luau:281-282.
- **Every size is a multiple of 2 and every bottom an even height.** The exceptions are details of 1 stud or less: sprinkles, chips, cookies, the string, cocoa, swirls and the glint (`kit.py` reports no other part off the grid).
- **Every placed item is at scale 1.** The large sizes are their own kit rows. Scaling a 2-stud part by 1.2 makes it 2.4.

| Model | Footprint (along x across) | Height | Parts | Colours |
|---|---|---|---|---|
| Gumdrop | 8 x 8 | 8 | 5 | sky, skyLight |
| GumdropApricot | 8 x 8 | 8 | 5 | apricot, apricotLight |
| GumdropLarge (new) | 12 x 12 | 12 | 5 | sky, skyLight |
| GumdropTrio | 16 x 14 | 4 | 9 | vanilla with a lemon top, apricot, sky |
| LollipopTree | 10 x 4 | 20 | 8 | biscuit, vanilla/caramel stick, sky head, icingWarm swirls |
| LollipopTreeLarge (new) | 12 x 6 | 24 | 8 | the same |
| CandyCanePost | 5 x 2 | 12 | 7 | vanilla, choc |
| WaferFence | 10 x 3 | 6 | 3 (+2 textures) | cliff with the soft tile, vanilla cream (8 x 4) |
| SprinklePatch | 8 x 6 | 1.2 | 6 | icingWarm, lemon, apricot, sky, choc |
| CookieStones | 20 x 8 | 1.6 | 9 | biscuit, choc chips |
| MacaroonStack | 6 x 6 | 18 | 15 | apricot, sky and biscuit shells, vanilla filling |
| MacaroonTower (new) | 8 x 8 | 24 | 20 | apricot, sky, biscuit, apricot |
| RockCandy | 6 x 4 | 9 | 5 | biscuit, pop, popLight, oreNeon glint |
| Cupcake | 10 x 10 | 14 | 8 | caramel wrapper, biscuit top, icingWarm swirl, lemon drop |
| CupcakeLarge (new) | 14 x 14 | 20 | 10 | the same, five icing steps |
| CocoaMug | 14 x 10 | 11 | 8 | vanilla, caramel rim, milkChoc cocoa, a looped handle |
| CocoaPot (new) | 10 x 13 | 12 | 6 | vanilla, milkChoc mouth, biscuit chocks |
| CottonCloud | 16 x 12 | 12 | 4 | floss, flossLight |
| CottonCloudSmall (new) | 10 x 8 | 8 | 3 | floss, flossLight |
| BalloonSweet | 8 x 6 | 22 | 8 | caramel sweet, vanilla twists, choc string, balloon (recoloured) |

`ChocolateBlock` is removed (its two uses are gone). 20 models, 152 parts in ReplicatedStorage (not counted in the biome).

**Story groups.** Every group has an odd count (3 or 5). Items are `{model, along, outward, yaw, scale}`; outward is away from the pit.

| Group | Items |
|---|---|
| GumdropGarden (5) | GumdropLarge (-11, 5, 0, 1), GumdropApricot (8, 6, 0, 1), GumdropTrio (1, -7, 0, 1), LollipopTree (-1, 11, 180, 1), SprinklePatch (-12, -6, 90, 1) |
| LipFence (3) | WaferFence (-10, 0, 180, 1), WaferFence (6, 0, 180, 1), CandyCanePost (-2, 0, 180, 1) |
| CupcakeCorner (5) | Cupcake (-8, 1, 0, 1), Gumdrop (6, -3, 0, 1), MacaroonStack (2, 7, 0, 1), SprinklePatch (-6, -9, 0, 1), CandyCanePost (10, -8, 180, 1) |
| DoorStep (3) | RockCandy (-6, 2, 0, 1), CookieStones (2, -4, 0, 1), Gumdrop (6, 4, 180, 1) |
| PlateauDecor (3) | CupcakeLarge (-10, 0, 0, 1), MacaroonTower (4, -3, 0, 1), LollipopTreeLarge (5, 9, 180, 1) |

`LollyGrove` and `CocoaPatch` are removed (critique M4).

**Placements (critique M4: one lower-terrace group per place).** There are 7, holding 21 kit models and 220 parts. Each is `{group, angle, ring, terrace}`:

| Placement | Place |
|---|---|
| GumdropGarden 86, 80, 1 | Dispenser Yard |
| PlateauDecor 76, 108, 2 | Dispenser Yard |
| LipFence 174, 69, 1 (rings 67.5-70.5: the T1 lip, eye height in the bottom close view) | Cake Court |
| CupcakeCorner 247, 79, 1 | Cake Court |
| PlateauDecor 186, 108, 2 | Cake Court |
| DoorStep 285, 82, 1 (at the door and the alcove over it; its gumdrop ends 3 studs short of the door's ledge) | Lolly Lawn |
| PlateauDecor 298, 108, 2 | Lolly Lawn |

Removed: LollyGrove 106 (the critique's option, so 94-125 is open ground in the east), LollyGrove 268, CocoaPatch 316.

**Checked (Computed, `world.py`; boxes shrunk 0.3 as `propOverlaps` does, WorldChecks.luau:120-178):**
- 0 overlapping pairs among the lead, falls, sources, heroes, pillars, alcoves, groups, spots, clouds, balloons and pours.
- The nearest part to the axis is at ring 65 (the board) and the nearest group item at 66.0 (GumdropTrio).
- **Plateau decor tops out at band 96 or lower.** It is hidden from the top floor (sightline 98.6-99.5 over rings 108-117) and seen whole from the middle floor.

**The close view (lesson 13).** The bottom close shot at S (8 studs from the pit wall, eye at band 8.5) frames:
- the lip;
- the LipFence at eye height (band 8-20, 18.5 x 8.6 deg from the bottom floor);
- basin 2 and fall 2 on the left, with the foam showing 1.5 studs over the rim and the blob whole;
- T1's white face with blue drips on the right.

---

## 11. Particles (15 emitters; the cap is 40)

Sizes vary per particle through `sizeJitter`, the relative envelope that the B01/B02 fix spec adds to `Biome.emitter` (its P10, BiomeBuild.luau:390), which lands before this biome (critique M6). This spec makes no BiomeBuild change.

| Emitter | Host | Rate | Lifetime | Speed | Size | sizeJitter | Other |
|---|---|---|---|---|---|---|---|
| Drops x3 (falls) | unseen plate at each sheet's top | 6 | height ÷ mean speed | 10-19 | 0.8 → 0.5 | 0.3 | spread 4, spin 30, choc → milkChoc, square texture |
| Splash x3 | each fall's foot foam, Top | 5 | 0.6-1.1 | **8-12** | 0.7 → 0.3 | 0.3 | spread 55, accel (0, -30, 0), spin 180 |
| Drops (fountain) | unseen plate under the top tray | 4 | 0.9 | 10-16 | 0.7 → 0.4 | 0.3 | spread 4, spin 30 |
| Sweets | dispenser chute, Back (toward the pit) | 0.7 | 0.7-1.0 | 4-7 | 1.2 | 0.25 | accel (0, -40, 0), spin 200, pop → lemon |
| Sparkle | the lead's T5 icing, Top | 3 | 1.5-3 | 0.3-0.8 | **1.6 → 0.6** | 0.3 | sparkle texture, emission 1, icing → popLight |
| Sprinkles x6 | 2 per big-pour plate, Bottom | 3 | 9-13 | 1.5-3.5 | 0.7 → 0.4 | 0.35 | accel (0.4, -0.7, 0.2), spin 120, spread 30 |

Every emitter has random rotation (0-360, already in `Biome.emitter`) and a speed range. If the fix spec's P10 has not landed when B03 is built, `sizeJitter` is ignored and sizes only ramp (no error).

---

## 12. Ambience preset (BiomeAmbience.presets.WaferCliffs)

This starts from the vault's "Bright cartoon" and follows the underground rule (BiomeAmbience.luau:8-12):
- GlobalShadows off, ClockTime 12 at latitude 23.5.
- A high warm ambient carries the cream walls.

There is a little more bloom than Blossom Valley: threshold 1.0, against its 1.1. Under that threshold only the sunlit tops and the Neon flames bloom; side faces get ambient light only and stay under it. Check the landing shot for bloom on the plateau's sunlit cap top (section 16); the fallback is threshold 1.1.

```lua
	WaferCliffs = { -- the vault's "Bright cartoon" under the underground rule: no global shadows, the sun straight overhead and a
		-- high warm ambient that carries the cream walls; thin caramel haze (a thick light haze would wash the far wall to
		-- cream); a little more bloom than Blossom Valley, so the hero's sunlit icing and the candle flames glow
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1,
			Ambient = Color3.fromRGB(236, 226, 212),
			OutdoorAmbient = Color3.fromRGB(236, 226, 212),
			ColorShift_Top = Color3.fromRGB(255, 240, 215),
			ColorShift_Bottom = Color3.fromRGB(70, 52, 40), -- warm: the sponge ceiling's underside stays sponge, not violet
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0, -- no gloss ("no glossy realistic food")
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.22, Offset = 0.05, Color = Color3.fromRGB(240, 214, 180), Decay = Color3.fromRGB(196, 140, 96), Glare = 0, Haze = 0.6 },
		grade = { Brightness = 0, Contrast = 0.08, Saturation = 0.05, TintColor = Color3.fromRGB(255, 250, 242) }, -- calmer than Blossom's 0.1: the floor and props stay calm
		bloom = { Intensity = 0.6, Size = 28, Threshold = 1 },
	},
```

**Order:** `Ambience.order` (BiomeAmbience.luau:17) becomes `{ "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs" }`; add `"GlowCircuit"` with biome 4. The preset goes after `CrystalFalls` (which closes at line 75). Then run `Dev.run("ambienceInstall")`.

---

## 13. Budget estimate

| Section | Parts (est.) |
|---|---|
| Shell (slab 76, trim 108, plates 3, cliffs and caps 197, backdrop 72) | 456 |
| Landing (framework) | 25 |
| Cake layers and the icing band | 96 |
| Wall drips (4 rows) | 167 |
| Layer Cake Tower | 130 |
| Sweet Dispenser | 32 |
| Checker Lollies | 63 |
| Chocolate Fountain + fall 1 | 35 |
| Falls 2 and 3 + pot, mug, spill and strip | 48 |
| Candy-cane pillars | 132 |
| Alcoves (8 x 6) + 12 spots | 60 |
| Story groups (7 placements, 21 models) | 220 |
| Far silhouettes | 18 |
| Pours (5) + sprinkle plates (3) | 44 |
| Clouds (3) + balloons (3) | 34 |
| Light bulbs | 4 |
| **Total parts** | **≈ 1,564** |

**Instances** ≈ parts + about 200 textures + 15 emitters + 5 PointLights + about 75 models and folders + 10 GUI objects ≈ **1,870**.

**Against the caps:** instances 10,000 (19% used); lights 12 (5 used); shadow lights 3 (0 used); emitters 40 (15 used).

| Biome | Parts | Instances |
|---|---|---|
| Blossom Valley (CP2, measured / after the fix spec, est.) | 1,865 / ≈ 1,508 | 2,304 / ≈ 1,880 |
| Crystal Falls (CP2, measured / after the fix spec, est.) | 2,465 / ≈ 1,805 | 3,006 / ≈ 2,212 |
| Wafer Cliffs (est.) | ≈ 1,564 | ≈ 1,870 |

**Cost notes:**
- No transparency except the unseen emitter plates, and no MeshPart.
- Every decor part is non-colliding (Kit.box's default); only the shell's walkable pieces collide.
- There is headroom to add groups if the blind review finds a place sparse (open item 8).

---

## 14. WorldConfig: the B03 section

**Where:** after the closing brace of `Config.B02` and before `function Config.square` (today lines 1572 and 1574; anchor by key, critique S11). Also set `Config.BuiltBiomes = 3` on its own line (today line 974) when B03 is built (4 with B04); `Dev.run("shared")` then rebuilds the rail and ruler to band -400.

```lua
-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 3: WAFER CLIFFS (BIOME_BIBLE.md; palette from BiomePalette[3]). A bakery canyon: a tall wall of stacked wafer and
-- cake layers close to the pit, icing dripping off every layer, chocolate running down; the Layer Cake Tower stands in
-- front of it and three sweet machines stand on the cake's flat top. Vertical stacks; round sweets are stepped blocks
-- (two crossed slabs per tier); every size is a multiple of 2 studs and every story-group item stands at scale 1.
-- Cream, caramel and chocolate; candy blue only on the heroes, the animal spots and the rock candy; the Layer Cake Tower
-- carries the only pure white and the only flames.
-- Changed against the bible's cross-section (research/phase3/b03_wafer_cliffs_spec_v002.md; Max confirms before the
-- build): the plateau is at +72, not +92, so the three smaller landmarks (44 studs, not 50 to 60) stand on it and reach
-- into the top floor's first sight; the cake wall is 64 studs, still the tallest and closest wall of biomes 1 to 4. The
-- ceiling is sponge with five icing pours in clusters, not white all over; the backdrop runs caramel at the top.
-- Things that stand against the cake wall are at multiples of 15 degrees or are put on the flat face with
-- BiomeBuild.onWall, and wallDetail and far assert that each one fits on its side.
-- NOT COMPARED with the reference game's candy zone (frames 3 to 5 never arrived); name and theme are placeholders.
-- ---------------------------------------------------------------------------------------------------------------------
Config.B03 = {
	index = 3,
	key = "WaferCliffs",
	name = "Wafer Cliffs",
	folder = "B03_WaferCliffs",
	seed = 303, -- used only for the jitter of the cake wall's drips
	strongTile = false, -- the soft tile, for a bright wall (BiomePalette[3].tile = "soft")
	ceilingTile = true, -- the sponge underside carries our tile
	terraces = {
		{ floor = 8, inner = 64, outer = 96 }, -- lower terrace: gumdrop gardens, chocolate basins, the Layer Cake Tower, animal spots
		{ floor = 72, inner = 96, outer = 160 }, -- the plateau, the cake's flat top: the three smaller landmarks (48 studs of headroom)
	},
	-- the far wall, top first: caramel under the ceiling (what the first sight sees behind the candles), wafer bands below
	backdrop = { ring = 160, bands = { { 14, "back5" }, { 18, "back4", tile = true }, { 16, "back3", tile = true } } },
	trim = { { 2, "choc" }, { 4, "cliff", tile = true }, { 2, "caramel" } }, -- a cake's edge; no white stripe over the first sight, no Neon
	nameSides = { 6, 12, 18 },
	colors = {
		ceiling = Color3.fromRGB(217, 174, 120), -- sponge, L 0.78: a step darker than the wafer wall (0.87), with the soft tile
		plate = Color3.fromRGB(235, 223, 206), -- a light plate, 0.082 under the hero's white in side light
		plateText = Color3.fromRGB(104, 72, 56),
		icing = Color3.fromRGB(255, 255, 255), -- the Layer Cake Tower only: the lightest thing in the biome
		icingWarm = Color3.fromRGB(235, 223, 206), -- every other icing: the icing band, wall drips, pours, the dispenser's dome, cupcakes
		vanilla = Color3.fromRGB(233, 218, 191), -- canes' cream, lolly checker and sticks, dispenser posts and panel, mugs, the fountain
		choc = Color3.fromRGB(104, 72, 56), -- luminance 0.079 (above the near-black line), 0.137 from the dig floor
		milkChoc = Color3.fromRGB(140, 96, 70), -- the falls' edges, dashes, rolls and foam, basin surfaces, cocoa, recesses
		caramel = Color3.fromRGB(190, 128, 72),
		biscuit = Color3.fromRGB(212, 160, 102), -- cookies, door and alcove frames, cane feet, lolly bases, basin walls
		lemon = Color3.fromRGB(234, 219, 154), -- 2-stud parts only: it sits 0.037 from the wafer
		apricot = Color3.fromRGB(233, 180, 140), -- C 0.082, under the wall's 0.090
		apricotLight = Color3.fromRGB(250, 206, 166),
		sky = Color3.fromRGB(169, 198, 240), -- pale blue sweets (not the candy blue, which stays on the heroes)
		skyLight = Color3.fromRGB(208, 224, 248),
		popLight = Color3.fromRGB(141, 184, 255), -- rock candy beside an animal spot (it hints at the ore)
		floss = Color3.fromRGB(196, 220, 248), -- cotton candy
		flossLight = Color3.fromRGB(220, 233, 251),
		flame = Color3.fromRGB(255, 194, 51), -- the intended flame: particles and the lead's light only, never a part
		flameNeon = Color3.new(0.58, 0.4412, 0.116), -- flame x 0.58 as a Neon part: rendered #FFB900 (Star Side's chart row, close view)
		recess = Color3.fromRGB(140, 96, 70), -- milk chocolate behind every door and alcove (a near-black recess read as a hole)
	},
	-- The prop kit (ReplicatedStorage.WorldKit.WaferCliffs). Round sweets are stepped: two crossed slabs per tier. Sizes are
	-- multiples of 2 and bottoms even, except details of a stud or less; large sizes are their own models, never a scale.
	kit = {
		Gumdrop = { -- 8 across, 8 tall
			{ "Drop", 8, 4, 6, 0, 0, 0, "sky" }, { "Drop", 6, 4, 8, 0, 0, 0, "sky" },
			{ "Drop", 6, 2, 4, 0, 4, 0, "sky" }, { "Drop", 4, 2, 6, 0, 4, 0, "sky" }, { "Sugar", 2, 2, 2, 0, 6, 0, "skyLight" },
		},
		GumdropApricot = {
			{ "Drop", 8, 4, 6, 0, 0, 0, "apricot" }, { "Drop", 6, 4, 8, 0, 0, 0, "apricot" },
			{ "Drop", 6, 2, 4, 0, 4, 0, "apricot" }, { "Drop", 4, 2, 6, 0, 4, 0, "apricot" }, { "Sugar", 2, 2, 2, 0, 6, 0, "apricotLight" },
		},
		GumdropLarge = { -- 12 across, 12 tall
			{ "Drop", 12, 6, 8, 0, 0, 0, "sky" }, { "Drop", 8, 6, 12, 0, 0, 0, "sky" },
			{ "Drop", 8, 4, 6, 0, 6, 0, "sky" }, { "Drop", 6, 4, 8, 0, 6, 0, "sky" }, { "Sugar", 4, 2, 4, 0, 10, 0, "skyLight" },
		},
		GumdropTrio = { -- three small gumdrops, 16 x 14, 4 tall
			{ "Drop", 6, 2, 4, -5, 0, -3, "vanilla" }, { "Drop", 4, 2, 6, -5, 0, -3, "vanilla" }, { "Sugar", 2, 2, 2, -5, 2, -3, "lemon" },
			{ "Drop", 6, 2, 4, 5, 0, -3, "apricot" }, { "Drop", 4, 2, 6, 5, 0, -3, "apricot" }, { "Sugar", 2, 2, 2, 5, 2, -3, "apricotLight" },
			{ "Drop", 6, 2, 4, 0, 0, 5, "sky" }, { "Drop", 4, 2, 6, 0, 0, 5, "sky" }, { "Sugar", 2, 2, 2, 0, 2, 5, "skyLight" },
		},
		LollipopTree = { -- 20 tall: a striped stick, a stepped round head 10 across facing front and back, two icing swirls
			{ "Base", 4, 2, 4, 0, 0, 0, "biscuit" },
			{ "Stick", 2, 4, 2, 0, 2, 0, "vanilla" }, { "Stick", 2, 4, 2, 0, 6, 0, "caramel" }, { "Stick", 2, 2, 2, 0, 10, 0, "vanilla" },
			{ "Head", 10, 6, 2, 0, 12, 0, "sky" }, { "Head", 6, 10, 2, 0, 10, 0, "sky" },
			{ "Swirl", 2, 2, 1, 2, 16, -1.5, "icingWarm" }, { "Swirl", 2, 2, 1, -2, 12, -1.5, "icingWarm" },
		},
		LollipopTreeLarge = { -- 24 tall, a head 12 across (the plateau's size)
			{ "Base", 6, 2, 6, 0, 0, 0, "biscuit" },
			{ "Stick", 2, 4, 2, 0, 2, 0, "vanilla" }, { "Stick", 2, 4, 2, 0, 6, 0, "caramel" }, { "Stick", 2, 4, 2, 0, 10, 0, "vanilla" },
			{ "Head", 12, 8, 2, 0, 14, 0, "sky" }, { "Head", 8, 12, 2, 0, 12, 0, "sky" },
			{ "Swirl", 2, 2, 1, 2, 18, -1.5, "icingWarm" }, { "Swirl", 2, 2, 1, -2, 14, -1.5, "icingWarm" },
		},
		CandyCanePost = { -- 12 tall, chocolate and vanilla stripes, a hook at the top
			{ "Stem", 2, 2, 2, 0, 0, 0, "vanilla" }, { "Stem", 2, 2, 2, 0, 2, 0, "choc" }, { "Stem", 2, 2, 2, 0, 4, 0, "vanilla" },
			{ "Stem", 2, 2, 2, 0, 6, 0, "choc" }, { "Stem", 2, 2, 2, 0, 8, 0, "vanilla" },
			{ "Hook", 4, 2, 2, 1, 10, 0, "choc" }, { "Hook", 2, 2, 2, 3, 8, 0, "vanilla" },
		},
		WaferFence = { -- a standing wafer biscuit, 10 long, 6 tall: two wafer sheets with our tile and a cream filling set in at the ends
			{ "Wafer", 10, 6, 1, 0, 0, -1, "cliff", { tile = "soft", faces = { "Front" } } },
			{ "Cream", 8, 4, 1, 0, 2, 0, "vanilla" },
			{ "Wafer", 10, 6, 1, 0, 0, 1, "cliff", { tile = "soft", faces = { "Back" } } },
		},
		SprinklePatch = { -- a puddle of icing with chunky sprinkles, 8 x 6 (details under a stud)
			{ "Icing", 6, 0.6, 6, 0, 0, 0, "icingWarm" }, { "Icing", 8, 0.4, 4, 0, 0, 0, "icingWarm" },
			{ "Sprinkle", 2, 0.6, 1, -1.5, 0.6, -1, "lemon" }, { "Sprinkle", 1, 0.6, 2, 1.5, 0.6, -1.5, "apricot" },
			{ "Sprinkle", 2, 0.6, 1, 1, 0.6, 1.5, "sky" }, { "Sprinkle", 1, 0.6, 2, -2, 0.6, 1.5, "choc" },
		},
		CookieStones = { -- three cookies to step on, 20 x 8 (1-stud details)
			{ "Cookie", 6, 1, 4, -7, 0, 1, "biscuit" }, { "Cookie", 4, 1, 6, -7, 0, 1, "biscuit" }, { "Chip", 1, 0.6, 1, -6, 1, 0, "choc" },
			{ "Cookie", 6, 1, 4, 0, 0, -1, "biscuit" }, { "Cookie", 4, 1, 6, 0, 0, -1, "biscuit" }, { "Chip", 1, 0.6, 1, 1, 1, -2, "choc" },
			{ "Cookie", 6, 1, 4, 7, 0, 0, "biscuit" }, { "Cookie", 4, 1, 6, 7, 0, 0, "biscuit" }, { "Chip", 1, 0.6, 1, 6, 1, 1, "choc" },
		},
		MacaroonStack = { -- three macaroons, 6 across, 18 tall; the filling's corners show between the crossed shells
			{ "Shell", 6, 2, 4, 0, 0, 0, "apricot" }, { "Shell", 4, 2, 6, 0, 0, 0, "apricot" }, { "Filling", 6, 2, 6, 0, 2, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 4, 0, "apricot" }, { "Shell", 4, 2, 6, 0, 4, 0, "apricot" },
			{ "Shell", 6, 2, 4, 0, 6, 0, "sky" }, { "Shell", 4, 2, 6, 0, 6, 0, "sky" }, { "Filling", 6, 2, 6, 0, 8, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 10, 0, "sky" }, { "Shell", 4, 2, 6, 0, 10, 0, "sky" },
			{ "Shell", 6, 2, 4, 0, 12, 0, "biscuit" }, { "Shell", 4, 2, 6, 0, 12, 0, "biscuit" }, { "Filling", 6, 2, 6, 0, 14, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 16, 0, "biscuit" }, { "Shell", 4, 2, 6, 0, 16, 0, "biscuit" },
		},
		MacaroonTower = { -- four macaroons, 8 across, 24 tall (the plateau's size)
			{ "Shell", 8, 2, 6, 0, 0, 0, "apricot" }, { "Shell", 6, 2, 8, 0, 0, 0, "apricot" }, { "Filling", 8, 2, 8, 0, 2, 0, "vanilla" },
			{ "Shell", 8, 2, 6, 0, 4, 0, "apricot" }, { "Shell", 6, 2, 8, 0, 4, 0, "apricot" },
			{ "Shell", 8, 2, 6, 0, 6, 0, "sky" }, { "Shell", 6, 2, 8, 0, 6, 0, "sky" }, { "Filling", 8, 2, 8, 0, 8, 0, "vanilla" },
			{ "Shell", 8, 2, 6, 0, 10, 0, "sky" }, { "Shell", 6, 2, 8, 0, 10, 0, "sky" },
			{ "Shell", 8, 2, 6, 0, 12, 0, "biscuit" }, { "Shell", 6, 2, 8, 0, 12, 0, "biscuit" }, { "Filling", 8, 2, 8, 0, 14, 0, "vanilla" },
			{ "Shell", 8, 2, 6, 0, 16, 0, "biscuit" }, { "Shell", 6, 2, 8, 0, 16, 0, "biscuit" },
			{ "Shell", 8, 2, 6, 0, 18, 0, "apricot" }, { "Shell", 6, 2, 8, 0, 18, 0, "apricot" }, { "Filling", 8, 2, 8, 0, 20, 0, "vanilla" },
			{ "Shell", 8, 2, 6, 0, 22, 0, "apricot" }, { "Shell", 6, 2, 8, 0, 22, 0, "apricot" },
		},
		RockCandy = { -- blue rock candy on a biscuit, the ore's look; only beside an animal spot (a reward hint), 9 tall
			{ "Base", 6, 2, 4, 0, 0, 0, "biscuit" },
			{ "Crystal", 2, 6, 2, 0, 2, 0, "pop", { rot = { 0, 45, 0 } } }, { "Crystal", 2, 4, 2, 2, 2, 0, "popLight", { rot = { 0, 45, 0 } } },
			{ "Crystal", 2, 2, 2, -2, 2, 0, "popLight", { rot = { 0, 45, 0 } } },
			{ "Glint", 1, 1, 1, 0, 8, 0, "oreNeon", { neon = true, rot = { 0, 45, 0 } } },
		},
		Cupcake = { -- 10 across, 14 tall: a ribbed caramel wrapper, a biscuit top, a stepped icing swirl, a lemon drop
			{ "Wrapper", 8, 4, 6, 0, 0, 0, "caramel" }, { "Wrapper", 6, 4, 8, 0, 0, 0, "caramel" },
			{ "Cake", 10, 2, 8, 0, 4, 0, "biscuit" }, { "Cake", 8, 2, 10, 0, 4, 0, "biscuit" },
			{ "Icing", 8, 2, 8, 0, 6, 0, "icingWarm" }, { "Icing", 6, 2, 6, 0, 8, 0, "icingWarm" }, { "Icing", 4, 2, 4, 0, 10, 0, "icingWarm" },
			{ "Drop", 2, 2, 2, 0, 12, 0, "lemon" },
		},
		CupcakeLarge = { -- 14 across, 20 tall (the plateau's size)
			{ "Wrapper", 12, 6, 8, 0, 0, 0, "caramel" }, { "Wrapper", 8, 6, 12, 0, 0, 0, "caramel" },
			{ "Cake", 14, 2, 10, 0, 6, 0, "biscuit" }, { "Cake", 10, 2, 14, 0, 6, 0, "biscuit" },
			{ "Icing", 12, 2, 12, 0, 8, 0, "icingWarm" }, { "Icing", 10, 2, 10, 0, 10, 0, "icingWarm" }, { "Icing", 8, 2, 8, 0, 12, 0, "icingWarm" },
			{ "Icing", 6, 2, 6, 0, 14, 0, "icingWarm" }, { "Icing", 4, 2, 4, 0, 16, 0, "icingWarm" }, { "Drop", 2, 2, 2, 0, 18, 0, "lemon" },
		},
		CocoaMug = { -- a vanilla mug of cocoa, 14 x 10, 11 tall; fall 3 overflows its front rim
			{ "Mug", 10, 8, 8, 0, 0, 0, "vanilla" }, { "Mug", 8, 8, 10, 0, 0, 0, "vanilla" },
			{ "Rim", 10, 2, 8, 0, 8, 0, "caramel" }, { "Rim", 8, 2, 10, 0, 8, 0, "caramel" }, { "Cocoa", 6, 1, 6, 0, 10, 0, "milkChoc" },
			{ "Handle", 4, 2, 2, 7, 2, 0, "vanilla" }, { "Handle", 4, 2, 2, 7, 6, 0, "vanilla" }, { "Handle", 2, 2, 2, 8, 4, 0, "vanilla" },
		},
		CocoaPot = { -- a pot of melted chocolate lying on its side, its mouth at the front (fall 2's source), 10 x 13, 12 tall
			{ "Pot", 10, 6, 12, 0, 2, 0, "vanilla" }, { "Pot", 6, 10, 12, 0, 0, 0, "vanilla" },
			{ "Cocoa", 6, 6, 1, 0, 2, -6.5, "milkChoc" }, { "Handle", 2, 2, 6, 0, 10, 0, "vanilla" },
			{ "Chock", 2, 2, 4, -4, 0, 2, "biscuit" }, { "Chock", 2, 2, 4, 4, 0, 2, "biscuit" },
		},
		CottonCloud = { -- cotton candy, 16 x 12, 12 tall
			{ "Floss", 16, 4, 10, 0, 0, 0, "floss" }, { "Floss", 12, 4, 12, 2, 4, 0, "floss" },
			{ "Floss", 8, 4, 8, -4, 4, 0, "flossLight" }, { "Floss", 8, 4, 8, 2, 8, 0, "flossLight" },
		},
		CottonCloudSmall = { -- 10 x 8, 8 tall
			{ "Floss", 10, 4, 8, 0, 0, 0, "floss" }, { "Floss", 6, 4, 6, 2, 4, 0, "flossLight" }, { "Floss", 4, 2, 4, -2, 4, 0, "floss" },
		},
		BalloonSweet = { -- a wrapped sweet on a balloon, 22 tall; floating() recolours the parts named Balloon and Knot
			{ "Twist", 2, 2, 2, -3, 0, 0, "vanilla" }, { "Sweet", 4, 2, 4, 0, 0, 0, "caramel" }, { "Twist", 2, 2, 2, 3, 0, 0, "vanilla" },
			{ "String", 0.4, 10, 0.4, 0, 2, 0, "choc" }, { "Knot", 2, 2, 2, 0, 12, 0, "sky" },
			{ "Balloon", 6, 8, 4, 0, 14, 0, "sky" }, { "Balloon", 4, 8, 6, 0, 14, 0, "sky" }, { "Balloon", 6, 4, 6, 0, 16, 0, "sky" },
		},
	},
	-- The cake wall (the wafer cliff on ring 96): three filling layers one stud proud of the wafer and an icing band one
	-- stud proud of the plateau's lip, with drips under each.
	layers = { -- { bottom above the band's bottom, height, colour, face = the ring of its front (default 96 - layerProud) }
		{ 20, 4, "choc" }, { 36, 4, "caramel" }, { 52, 4, "choc" },
		{ 68, 4, "icingWarm", face = 94 }, -- over the cap's lip (ring 95): the middle floor's eye line is non-hero icing
	},
	layerProud = 1,
	drips = { -- { hangs from (above the band's bottom), colour, drips per side, on every nth side, depth, lengths in turn }
		{ from = 68, color = "icingWarm", perSide = 5, every = 1, depth = 2, lengths = { 4, 8, 2, 6 } }, -- flush with the icing band
		{ from = 52, color = "choc", perSide = 3, every = 2, depth = 1, lengths = { 2, 6, 4 } },
		{ from = 36, color = "caramel", perSide = 3, every = 3, depth = 1, lengths = { 4, 2, 6 } },
		{ from = 20, color = "choc", perSide = 3, every = 2, depth = 1, lengths = { 2, 4, 6 } },
	},
	drip = { width = 2, wide = 4, wideEvery = 4, tip = 2, jitter = 1 }, -- every fourth drip is 4 wide with a 2 x 2 tip; jitter in whole studs
	dripClear = { fall = 8, alcove = 9, lead = { 190, 230 } }, -- no drips this many studs either side of a fall's or an alcove's middle, nor behind the lead
	-- The lead landmark: the Layer Cake Tower, five iced tiers on a chocolate board in front of the cake wall, three striped
	-- candles with Neon flames 2 to 10 studs under the ceiling (the first sight). Oblong along the ring (the lower terrace is
	-- 32 deep). T5's top hides under the top floor's sightline and T3's under the middle floor's, so no tier shows as a bar.
	lead = {
		angle = 210, ring = 80, terrace = 1, -- 210 is the middle of a side: the cake wall behind it is flat for 12.6 studs either side
		board = { width = 66, front = 65, back = 89, height = 2 },
		tiers = { -- { width along the ring, front ring, back ring, body height, body colour, icing colour }
			{ 64, 66, 88, 16, "icing", "pop" },
			{ 54, 68, 88, 14, "pop", "icing" },
			{ 44, 70, 88, 12, "icing", "pop" },
			{ 34, 72, 88, 16, "pop", "icing" },
			{ 24, 74, 88, 16, "icing", "pop" }, -- all backed at ring 88: 1.49 studs or more off every face behind them
		},
		icing = 2, -- each tier's icing slab: this thick, one stud wider than the body at both sides and the front, one short of its back
		drips = { 6, 2, 8, 4 }, -- drip lengths down a tier's front, in turn
		dripEvery = 4, dripWidth = 2, sideDrips = 2,
		dripCut = 2, dripCutDotted = 6, -- a drip is at most the body's height minus this (more on the dotted white tiers)
		dot = Vector3.new(2, 2, 0.5), dotEvery = 8, dotAt = 2, -- candy-blue dots on the white tiers, their bottom this far above the tier's foot
		candles = { { -8, 14 }, { 0, 18 }, { 8, 14 } }, -- { studs along, height }; 6 x 6, in 2-stud bands from the bottom: icing, pop, ...
		candle = 6, candleBand = 2, candleRing = 79,
		flame = { Vector3.new(4, 4, 4), Vector3.new(2, 2, 2) }, -- a stepped flame on every candle, both parts Neon flameNeon
		light = { range = 40, brightness = 1, color = Color3.fromRGB(255, 196, 120) }, -- inside the middle flame
		sparkle = { rate = 3, lifetime = { 1.5, 3 }, speed = { 0.3, 0.8 }, size = { 1.6, 0.6 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.2, spread = 70, accel = Vector3.new(0, 0.3, 0), spin = 90, emission = 1 },
	},
	-- The three smaller landmarks stand on the plateau; their tops (band 116) show in the top floor's first sight.
	dispenser = { -- the Sweet Dispenser: a caramel cabinet, an open cage piled with blue and cream candy, a stepped dome, a knob (no glass)
		angle = 98, ring = 118,
		foot = Vector3.new(4, 2, 4), footAt = Vector2.new(8, 6), -- four feet, this far along and across from the middle
		cabinet = Vector3.new(20, 12, 16), panel = Vector3.new(14, 8, 1), dial = Vector3.new(6, 6, 1), dialKnob = Vector3.new(2, 2, 2),
		chute = Vector3.new(8, 2, 4), -- the tray the sweets drop into, sticking out towards the pit
		cageRing = Vector3.new(22, 2, 18), post = 2, cageHeight = 16, -- a base, four corner posts, a top
		candy = 4, -- the pile: { studs along, bottom above the cage floor, studs towards the pit, colour }
		pile = {
			{ -6, 0, 4, "pop" }, { -2, 0, 4, "vanilla" }, { 2, 0, 4, "pop" }, { 6, 0, 4, "vanilla" },
			{ -6, 0, -2, "vanilla" }, { 0, 0, -2, "pop" }, { 6, 0, -2, "lemon" },
			{ -4, 4, 2, "pop" }, { 0, 4, 2, "vanilla" }, { 4, 4, 2, "pop" },
			{ -2, 8, 0, "vanilla" }, { 2, 8, 0, "pop" }, { 0, 12, 0, "pop" },
		},
		dome = { Vector3.new(18, 2, 14), Vector3.new(12, 2, 10), Vector3.new(6, 2, 6) },
		top = Vector3.new(4, 4, 4),
		colors = { foot = "choc", cabinet = "caramel", panel = "vanilla", dial = "pop", knob = "choc", chute = "choc", cage = "choc", post = "vanilla", dome = "icingWarm", top = "pop" },
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(225, 235, 255), at = 22, out = 2 }, -- inside the pile
		sweets = { rate = 0.7, lifetime = { 0.7, 1 }, speed = { 4, 7 }, size = { 1.2, 1.2 }, sizeJitter = 0.25, transparency = { 0, 0 }, fade = 0.02, spread = 25, accel = Vector3.new(0, -40, 0), spin = 200 },
	},
	lollies = { -- the Checker Lollies: three giant lollipops, heads of 4-stud cubes in a blue and vanilla checker, corners left out
		angle = 280,
		pops = { -- { studs along, ring, stick height, cells across, turn }
			{ 0, 116, 24, 5, 0 }, { -16, 108, 20, 4, -12 }, { 20, 126, 16, 4, 10 },
		},
		cell = 4, stick = 4, stripe = 4, base = Vector3.new(8, 2, 8), sink = 2, -- the head starts this far below the stick's top
		checker = { "pop", "vanilla" }, stickColors = { "vanilla", "pop" },
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(230, 238, 255) }, -- inside the tall head
	},
	fountain = { -- the Chocolate Fountain: a bowl at the plateau's lip, a column, two trays; chocolate runs tray to tray and over the cake wall (fall 1)
		angle = 330, ring = 110, -- the middle of a side; the bowl's front wall stands at ring 96
		bowl = Vector3.new(28, 4, 28), wall = 2, spout = 8, surface = 1, -- four walls 2 thick; the front one is open for `spout` studs
		column = Vector3.new(6, 32, 6), band = Vector3.new(8, 2, 8), -- a vanilla column with a caramel band under each tray
		trays = { { 20, 18, 2 }, { 14, 32, 2 } }, -- { side, underside above the plateau, thickness }
		trayInset = 2, -- each tray's chocolate top is this much smaller each side, flush with the tray's top
		finial = { Vector3.new(8, 4, 8), Vector3.new(4, 4, 4), Vector3.new(4, 2, 4) }, -- vanilla, vanilla, candy blue
		curtain = 1, -- chocolate sheets from each tray's front edge to the one below, on the side that faces the pit
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(255, 214, 160), at = 20 }, -- inside the column
		drops = { rate = 4, lifetime = { 0.9, 0.9 }, speed = { 10, 16 }, size = { 0.7, 0.4 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.05, spread = 4, spin = 30 },
	},
	-- Flow features: four candy canes on the lower terrace, their crooks hooked over the ceiling, one in each gap between
	-- the places (never 90 degrees apart); each crook bends along the ring toward its nearest hero.
	pillars = { { angle = 46, ring = 86, curl = 1 }, { angle = 128, ring = 86, curl = -1 }, { angle = 256, ring = 86, curl = 1 }, { angle = 306, ring = 86, curl = 1 } },
	pillar = {
		stem = 4, stripe = 4, top = 104, -- a 4 x 4 stem in 4-stud stripes, vanilla and chocolate, from the terrace up to `top`
		foot = Vector3.new(10, 2, 6), -- a cookie of two crossed slabs at its foot
		crook = { -- 4-deep blocks: { studs along (times curl), bottom above the band's bottom, width along, height }; the fourth touches the ceiling
			{ 0, 104, 4, 4 }, { 2, 108, 4, 4 }, { 4, 112, 4, 4 }, { 8, 116, 8, 4 }, { 12, 112, 4, 4 }, { 12, 108, 4, 4 }, { 12, 104, 4, 4 },
		},
	},
	-- Three chocolate falls down the cake wall into basins on the lower terrace (the first is the Chocolate Fountain's): a
	-- milk-chocolate roll at the plateau's lip, a dark sheet with milk-chocolate edges and dashes, foam with a blob, a basin.
	falls = { -- both at the middle of a side; the source's middle is `ring` on the plateau, turned to face the pit
		{ angle = 60, source = "CocoaMug", ring = 101, overflow = Vector3.new(4, 8, 0.5), overflowColor = "choc" }, -- a strip down the mug's front
		{ angle = 165, source = "CocoaPot", ring = 103, overflow = Vector3.new(4, 2, 2), overflowColor = "milkChoc" }, -- a spill from the pot's mouth
	},
	fall = {
		width = 10, edge = 2, sheet = 1.2, edgeProud = 0.2, -- the sheet stands in front of the layers' faces (ring 95)
		lip = Vector3.new(12, 4, 4), -- the roll over the plateau's lip (the source lip), rings 92-96
		highlights = { { 60, -1 }, { 46, 1 }, { 32, -1 }, { 18, 1 } }, highlight = Vector3.new(2, 4, 0.4), -- { bottom above the band's bottom, studs along }
		foot = Vector3.new(14, 4, 4), footBlob = Vector3.new(4, 4, 4), -- the foam stands 2 over the basin's rim; the blob sits on it
		basin = Vector3.new(22, 2, 14), basinWall = 2, basinRing = 88, surface = 1, deep = Vector3.new(10, 0.6, 6), deepLift = 0.04,
		dropPlate = 0.4,
		drops = { rate = 6, lifetime = { 3, 3 }, speed = { 10, 19 }, size = { 0.8, 0.5 }, sizeJitter = 0.3, transparency = { 0, 0.3 }, fade = 0.05, spread = 4, spin = 30 },
		splash = { rate = 5, lifetime = { 0.6, 1.1 }, speed = { 8, 12 }, size = { 0.7, 0.3 }, sizeJitter = 0.3, transparency = { 0, 0.2 }, fade = 0.1, spread = 55, accel = Vector3.new(0, -30, 0), spin = 180 },
	},
	-- Biscuit doors at the cake wall's foot and two rows of alcoves above them; each ledge holds an animal spot. Every one
	-- sits on its side's flat face (wallDetail asserts it).
	alcoves = { -- { angle, height of the ledge's top above the lower terrace, door = true for the biscuit doors }
		{ 30, 2, door = true }, { 135, 2, door = true }, { 285, 2, door = true }, -- doors: the ledge on the terrace, the arch touching the choc layer
		{ 72, 18 }, { 150, 18 }, { 285, 18 }, -- the middle row: ledges on the choc layer at 20-24
		{ 105, 50 }, { 316, 50 }, -- the high row, just under the middle floor's eye: ledges on the choc layer at 52-56
	},
	alcove = { recess = Vector3.new(8, 8, 0.6), ledge = Vector3.new(10, 2, 3), arch = Vector3.new(12, 2, 2), jamb = Vector3.new(2, 8, 2),
		knob = Vector3.new(2, 2, 1), knobAt = Vector2.new(2, 4), panel = Vector3.new(4, 4, 0.4),
		spot = Vector3.new(3, 0.3, 3), archColor = "biscuit", spotColor = "pop" },
	-- The ceiling: sponge with our tile and five pours of icing in three clusters, their drips hanging into the top floor's
	-- first sight (6 to 14 studs down); none within 20 studs of the lead's candles, none over the landing.
	pours = { -- drips: { studs along, studs towards the pit, width, length below the ceiling }
		{ angle = 24, ring = 78, size = "big", drips = { { -7, 3, 2, 8 }, { -4, 6, 4, 12 }, { 1, 5, 2, 6 }, { 6, 2, 4, 14 }, { 9, -3, 2, 10 } } },
		{ angle = 138, ring = 78, size = "small", drips = { { -3, 1, 2, 6 }, { 2, 2, 4, 10 } } },
		{ angle = 152, ring = 80, size = "big", drips = { { -6, 4, 4, 12 }, { 1, 5, 2, 8 }, { 6, 2, 4, 14 } } },
		{ angle = 234, ring = 78, size = "small", drips = { { 3, 1, 2, 6 }, { -2, 2, 4, 10 }, { 1, -3, 2, 8 } } },
		{ angle = 248, ring = 78, size = "big", drips = { { 7, 3, 2, 8 }, { 4, 6, 4, 12 }, { -1, 5, 2, 6 }, { -6, 2, 4, 14 }, { -9, -3, 2, 10 } } },
	},
	pour = {
		big = { blob = { Vector3.new(20, 2, 14), Vector3.new(14, 2, 20) }, lump = Vector3.new(10, 2, 10) },
		small = { blob = { Vector3.new(12, 2, 8), Vector3.new(8, 2, 12) }, lump = Vector3.new(6, 2, 6) },
		tip = Vector3.new(2, 2, 2), -- a 4-wide drip ends in this tip
	},
	sprinkles = { below = 5, plate = Vector3.new(16, 1, 12), under = "big", -- an unseen plate under each big pour, two emitters each
		rate = 3, lifetime = { 9, 13 }, speed = { 1.5, 3.5 }, size = { 0.7, 0.4 }, sizeJitter = 0.35, transparency = { 0, 0.2 }, fade = 0.08, spread = 30,
		accel = Vector3.new(0.4, -0.7, 0.2), spin = 120, pairs = { { "lemon", "apricot" }, { "sky", "icingWarm" } } },
	-- Floating: cotton candy within 20 studs of the ceiling (one cluster over the Dispenser Yard) and wrapped sweets on
	-- balloons over the NE gap.
	clouds = { -- { angle, ring, bottom above the band's bottom, yaw, kit model }
		{ 64, 84, 104, 20, "CottonCloud" }, { 74, 92, 108, 200, "CottonCloudSmall" }, { 58, 98, 100, 110, "CottonCloudSmall" },
	},
	balloons = { -- { angle, ring, bottom above the band's bottom, yaw, balloon colour }
		{ 26, 78, 70, 0, "sky" }, { 34, 84, 76, 40, "apricot" }, { 20, 86, 66, 300, "sky" },
	},
	-- Props on the terraces, as story groups: { kit model, studs along the ring, studs outward, yaw, scale }. Yaw 180 faces
	-- the pit. Every scale is 1 (a scaled 2-stud part leaves the grid); the large sizes are their own kit models.
	groups = {
		GumdropGarden = { { "GumdropLarge", -11, 5, 0, 1 }, { "GumdropApricot", 8, 6, 0, 1 }, { "GumdropTrio", 1, -7, 0, 1 }, { "LollipopTree", -1, 11, 180, 1 }, { "SprinklePatch", -12, -6, 90, 1 } },
		LipFence = { { "WaferFence", -10, 0, 180, 1 }, { "WaferFence", 6, 0, 180, 1 }, { "CandyCanePost", -2, 0, 180, 1 } },
		CupcakeCorner = { { "Cupcake", -8, 1, 0, 1 }, { "Gumdrop", 6, -3, 0, 1 }, { "MacaroonStack", 2, 7, 0, 1 }, { "SprinklePatch", -6, -9, 0, 1 }, { "CandyCanePost", 10, -8, 180, 1 } },
		DoorStep = { { "RockCandy", -6, 2, 0, 1 }, { "CookieStones", 2, -4, 0, 1 }, { "Gumdrop", 6, 4, 180, 1 } },
		PlateauDecor = { { "CupcakeLarge", -10, 0, 0, 1 }, { "MacaroonTower", 4, -3, 0, 1 }, { "LollipopTreeLarge", 5, 9, 180, 1 } },
	},
	-- Where the groups go: { group, angle, ring, terrace }. One lower-terrace group per place, empty ground between them;
	-- nothing under the landing (within 12.5 degrees of north on the lower terrace).
	placements = {
		{ "GumdropGarden", 86, 80, 1 }, { "PlateauDecor", 76, 108, 2 }, -- Dispenser Yard
		{ "LipFence", 174, 69, 1 }, { "CupcakeCorner", 247, 79, 1 }, { "PlateauDecor", 186, 108, 2 }, -- Cake Court
		{ "DoorStep", 285, 82, 1 }, { "PlateauDecor", 298, 108, 2 }, -- Lolly Lawn
	},
	animalSpots = { 30, 146, 260, 310 }, -- four more animal spots on the lower terrace, in the gaps between the places ...
	animalSpotOut = 72, -- ... this far from the pit's axis
	-- Silhouettes on the backdrop, one stud in front, in back5: they top out under the back5 band, in front of back3 and back4.
	far = {
		items = { { 18, 16, "stack" }, { 33, 20, "cake" }, { 136, 14, "stack" }, { 152, 22, "cake" }, { 168, 12, "stack" }, { 225, 18, "stack" }, { 243, 20, "cake" } }, -- { angle, base width, kind }
		stack = { { 12, 0 }, { 10, 4 }, { 8, 8 } }, -- steps: { height, width less than the base }
		cake = { { 16, 0 }, { 12, 8 } },
		thickness = 1, gap = 0.1, color = "back5",
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
```

---

## 15. Biome03.luau: outline and sketches

The skeleton is Biome02's (Biome02.luau:1-575): one table `B3` with `B3.build(cfg)`, returning `(root, markers)`, and the helpers `yaw` and `cube` (Biome02.luau:24-35) and `local NEON = Enum.Material.Neon` (:22).

**The framework calls it makes:**
- `Biome.shell`, `Biome.landing` and `Art.buildKit`;
- `Kit.folder` for Heroes, Props, Flow, Floating, Markers and Lights;
- `Biome.groups`, `Biome.alcove`, `Biome.onWall`, `Biome.light`, `Biome.emitter`, `Biome.angleGap` and `Biome.markers`;
- `Art.model`, `Art.pivotBottom`, `Art.ringFace` and `Art.place`;
- `Kit.box`, `Kit.frame`, `Kit.halfSide` and `Kit.sideAngle`.

### 15.1 Functions and what each builds

| Function | Builds into | Pattern copied from | Notes |
|---|---|---|---|
| `yaw`, `cube` | – | Biome02.luau:24-35 | |
| `crossed(m, name, w, h, d, cf, look)` | 2 parts | Biome01.luau:281-282 | one box w x h x d and one d x h x w on the same frame (the cane's cookie foot) |
| `cakeWall(cfg, B, ctx, props, rng)` | Props: `CakeLayers`, `CakeDrips` | Art.ringFace (Art.luau:121-145); Biome02 veins (:385-399) | `LF_AllowFloat` + `LF_AllowOverlap` on both; integer jitter and the corner clamp |
| `lead(cfg, B, ctx, heroes)` | Heroes: `LayerCakeTower` (kit `lead_layer_cake_tower`); Lights: `LeadLight` | Biome02 lead (:178-262), Biome01 lead (:51-89) | Elements `lead` / `leadTop`; centred rows |
| `dispenser(...)`, `lollies(...)`, `fountain(...)` | Heroes: `SweetDispenser`, `CheckerLollies`, `ChocolateFountain`; one light each | Biome02 arch/geode/organ (:264-381) | the fountain calls `chocoFall` for fall 1; `LF_AllowFloat` + `LF_AllowBury` on the fountain |
| `chocoFall(cfg, B, ctx, m, angle)` | into the caller's model: lip roll, 3 sheet strips, 4 dashes, foam, blob, basin, 2 emitters | Biome02 upperFall/lowerFall/pool (:69-120) | sheet frames from `Biome.onWall(cfg, angle, 95, proud, y)` |
| `falls(cfg, B, ctx, kit, flow)` | Flow: `ChocolateFall2`, `ChocolateFall3` with their source clones | Biome02 falls (:159-174) | `Art.place` of the pot or mug, then the spill or strip |
| `pillars(cfg, B, ctx, flow)` | Flow: `CandyCane1-4` | Biome02 pillars (:126-157) | stripes and crook from config; `curl` mirrors `along` |
| `wallDetail(cfg, B, ctx, props, markers)` | Props: `Alcove1-8` (+ jambs, knob or panel); Markers: `AnimalSpot_Alcove1-8` | Biome02 wallDetail (:421-425) | asserts the corner fit (critique M1) |
| `ceiling(cfg, B, ctx, floating)` | Floating: `IcingPours` (one model) + 3 sprinkle plates | Biome02 ceiling (:430-480) | placed by list, not spread by count; `LF_AllowFloat` |
| `far(cfg, B, ctx, props)` | Props: `FarCakes` | Biome02 far (:485-506) | fixed steps; asserts the corner fit |
| `floating(cfg, B, ctx, kit, floating)` | Floating: `Cloud1-3`, `Balloon1-3` | Biome02 floating (:508-523) | clouds by kit name at scale 1; recolours `Balloon` and `Knot` |
| `spots(cfg, B, ctx, markers)` | Markers: `AnimalSpot_Terrace1-4` | Biome02 spots (:525-535) | colour `C[B.alcove.spotColor]` |
| `B3.build(cfg)` | root `B03_WaferCliffs` | Biome02 build (:540-573) | `rng = Random.new(303)` for the drips only |

### 15.2 Sketches of the new parts (Luau, in the generators' style)

```lua
-- The cake wall's facing: filling layers one stud proud of the wafer, an icing band one stud proud of the plateau's lip,
-- and drips under each. A drip's place along its side is whole studs from the side's middle, clamped to the flat face.
local function cakeWall(cfg: any, B: any, ctx: any, parent: Instance, rng: Random)
	local C, L = ctx.colors, ctx.L
	local ring = L.terraces[2].inner -- 96: the wafer's face
	local layers = Art.model("CakeLayers", "cake_layers", B.name)
	layers:SetAttribute("LF_AllowFloat", true)
	layers:SetAttribute("LF_AllowOverlap", true) -- a facing: doors, falls and the lip rolls touch it
	for k, l in B.layers do
		Art.ringFace(layers, cfg, "Layer" .. k, l.face or ring - B.layerProud, L.bottom + l[1] + l[2], l[2], B.layerProud, { color = C[l[3]] })
	end
	Art.pivotBottom(layers, Kit.frame(cfg, 0, ring - B.layerProud, L.bottom + B.layers[1][1]))
	layers.Parent = parent
	local D, X = B.drip, B.dripClear
	local half = Kit.halfSide(cfg, ring)
	local function clear(angle: number): boolean
		if angle >= X.lead[1] and angle <= X.lead[2] then
			return false
		end
		local function near(a: number, studs: number): boolean
			return math.rad(Biome.angleGap(angle, a)) * ring < studs
		end
		if near(B.fountain.angle, X.fall) then
			return false
		end
		for _, f in B.falls do
			if near(f.angle, X.fall) then
				return false
			end
		end
		for _, a in B.alcoves do
			if near(a[1], X.alcove) then
				return false
			end
		end
		return true
	end
	local dm = Art.model("CakeDrips", "icing_drip", B.name)
	dm:SetAttribute("LF_AllowFloat", true)
	dm:SetAttribute("LF_AllowOverlap", true)
	local n = 0
	for _, row in B.drips do
		for side = 0, cfg.PIT_SIDES - 1, row.every do
			local sideAngle = Kit.sideAngle(cfg, side)
			for k = 1, row.perSide do
				local wide = (n + 1) % D.wideEvery == 0
				local w = if wide then D.wide else D.width
				local limit = math.floor(half - w / 2) -- the drip never passes the side's corner (critique S5)
				local along = math.clamp(math.round((k - (row.perSide + 1) / 2) * half * 2 / row.perSide) + rng:NextInteger(-D.jitter, D.jitter), -limit, limit)
				if clear((sideAngle + math.deg(math.atan2(along, ring))) % 360) then
					n += 1
					local length: number = row.lengths[(n + side) % #row.lengths + 1]
					local top = L.bottom + row.from
					local function at(y: number): CFrame
						return Kit.frame(cfg, sideAngle, ring - row.depth / 2, y, along) -- flush with the facing above it
					end
					Kit.box(dm, "Drip", Vector3.new(w, length, row.depth), at(top - length / 2), { color = C[row.color] })
					if wide then
						Kit.box(dm, "DripTip", Vector3.new(D.tip, D.tip, row.depth), at(top - length - D.tip / 2), { color = C[row.color] })
					end
				end
			end
		end
	end
	Art.pivotBottom(dm, Kit.frame(cfg, 0, ring, L.terraces[1].floor))
	dm.Parent = parent
end

-- The Layer Cake Tower. Boxes are given by rings (front nearer the pit) in the lead's frame, where z = T.ring - ring.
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
	-- n things `pitch` apart, symmetric about the tier's middle (critique S6)
	local function row(width: number, pitch: number): { number }
		local n, out = math.floor(width / pitch), {}
		for k = 1, n do
			table.insert(out, (k - (n + 1) / 2) * pitch)
		end
		return out
	end
	slab("Board", T.board.width, T.board.front, T.board.back, 0, T.board.height, C.choc)
	local y = T.board.height
	local topIcing: Part? = nil
	for k, t in T.tiers do
		local w: number, front: number, back: number, h: number, body: string, icing: string = t[1], t[2], t[3], t[4], t[5], t[6]
		slab("Tier" .. k, w, front, back, y, h, C[body])
		topIcing = slab("Icing" .. k, w + 2, front - 1, back - 1, y + h, T.icing, C[icing])
		local dotted = body == "icing" -- the white tiers carry candy-blue dots near their foot
		local cut = if dotted then T.dripCutDotted else T.dripCut -- so every drip ends 2 studs above the dots
		for i, x in row(w, T.dripEvery) do
			local len = math.min(T.drips[(i + k) % #T.drips + 1], h - cut)
			Kit.box(m, "Drip", Vector3.new(T.dripWidth, len, 1), base * CFrame.new(x, y + h - len / 2, T.ring - front + 0.5), { color = C[icing] })
		end
		for _, sx in { -1, 1 } do
			for j = 1, T.sideDrips do
				local len = math.min(T.drips[(j + k + 3) % #T.drips + 1], h - cut)
				local zs = T.ring - (front + (back - front) * j / (T.sideDrips + 1))
				Kit.box(m, "Drip", Vector3.new(1, len, T.dripWidth), base * CFrame.new(sx * (w / 2 + 0.5), y + h - len / 2, zs), { color = C[icing] })
			end
		end
		if dotted then
			for _, x in row(w, T.dotEvery) do
				Kit.box(m, "Dot", T.dot, base * CFrame.new(x, y + T.dotAt + T.dot.Y / 2, T.ring - front + T.dot.Z / 2), { color = C.pop })
			end
		end
		y += h + T.icing
	end
	local zc = T.ring - T.candleRing
	local middle: Part? = nil
	for _, c in T.candles do
		local x: number, h: number = c[1], c[2]
		for b = 0, h // T.candleBand - 1 do
			Kit.box(m, "Candle", Vector3.new(T.candle, T.candleBand, T.candle), base * CFrame.new(x, y + (b + 0.5) * T.candleBand, zc), { color = if b % 2 == 0 then C.icing else C.pop }):SetAttribute("Element", "leadTop")
		end
		local f = Kit.box(m, "Flame", T.flame[1], base * CFrame.new(x, y + h + T.flame[1].Y / 2, zc), { color = C.flameNeon, material = NEON })
		f:SetAttribute("Element", "leadTop")
		Kit.box(m, "FlameTip", T.flame[2], base * CFrame.new(x, y + h + T.flame[1].Y + T.flame[2].Y / 2, zc), { color = C.flameNeon, material = NEON }):SetAttribute("Element", "leadTop")
		if x == 0 then
			middle = f
		end
	end
	Biome.emitter(topIcing :: Part, B.texture.sparkle, T.sparkle, "Top", C.icing, C.popLight, "Sparkle")
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, (middle :: Part).CFrame, T.light, T.light.color, C.flameNeon).Name = "LeadLight" -- the bulb hides in the flame
end

-- A candy cane: a cookie foot, a striped stem, a crook bent along the ring that hooks the ceiling.
local function pillars(cfg: any, B: any, ctx: any, parent: Instance)
	local P, C, L = B.pillar, ctx.colors, ctx.L
	local floor = L.terraces[1].floor
	local lift = floor - L.bottom
	local stripes = { C.vanilla, C.choc }
	for n, p in B.pillars do
		local m = Art.model(`CandyCane{n}`, "candy_cane_pillar", B.name)
		m:SetAttribute("Flow", "pillar")
		local base = Kit.frame(cfg, p.angle, p.ring, floor)
		crossed(m, "Foot", P.foot.X, P.foot.Y, P.foot.Z, base * CFrame.new(0, P.foot.Y / 2, 0), { color = C.biscuit })
		local k = 0
		for y = 0, P.top - lift - P.stripe, P.stripe do
			k += 1
			Kit.box(m, "Stem", Vector3.new(P.stem, P.stripe, P.stem), base * CFrame.new(0, y + P.stripe / 2, 0), { color = stripes[(k - 1) % 2 + 1] }):SetAttribute("Element", "pillar")
		end
		for i, b in P.crook do
			local along: number, bottom: number, w: number, h: number = b[1] * p.curl, b[2], b[3], b[4]
			Kit.box(m, "Crook", Vector3.new(w, h, P.stem), base * CFrame.new(along, bottom - lift + h / 2, 0), { color = stripes[(k + i - 1) % 2 + 1] }):SetAttribute("Element", "pillar")
		end
		Art.pivotBottom(m, base)
		m.Parent = parent
	end
end

-- A chocolate fall at the middle of a side, from the plateau's lip down the cake wall into a basin (Biome02.luau:69-120).
local function chocoFall(cfg: any, B: any, ctx: any, m: Instance, angle: number)
	local F, C, L = B.fall, ctx.colors, ctx.L
	local wall = L.terraces[2].inner -- 96
	local lip, low = L.terraces[2].floor, L.terraces[1].floor -- band 72 and 8
	local function on(proud: number, y: number, along: number?): CFrame
		return Biome.onWall(cfg, angle, wall - B.layerProud, proud, y, along) -- on the flat face, in front of the filling layers
	end
	Kit.box(m, "LipRoll", F.lip, on(F.lip.Z / 2 - 1, lip), { color = C.milkChoc }) -- rings 92-96, band 70-74
	local h = lip - low
	Kit.box(m, "Sheet", Vector3.new(F.width - F.edge * 2, h, F.sheet), on(F.sheet / 2, low + h / 2), { color = C.choc }):SetAttribute("Element", "flow")
	for _, sx in { -1, 1 } do
		Kit.box(m, "SheetEdge", Vector3.new(F.edge, h, F.sheet), on(F.sheet / 2 + F.edgeProud, low + h / 2, sx * (F.width - F.edge) / 2), { color = C.milkChoc })
	end
	for _, d in F.highlights do
		Kit.box(m, "Dash", F.highlight, on(F.sheet + F.highlight.Z / 2, L.bottom + d[1] + F.highlight.Y / 2, d[2]), { color = C.milkChoc })
	end
	local foot = Kit.box(m, "FootFoam", F.foot, on(F.sheet + F.foot.Z / 2, low + F.foot.Y / 2), { color = C.milkChoc })
	Kit.box(m, "FootBlob", F.footBlob, on(F.sheet + F.foot.Z / 2, low + F.foot.Y + F.footBlob.Y / 2), { color = C.milkChoc }) -- v001 never built it
	-- the basin: a biscuit wall at the front and both sides, the cake wall behind, a surface under the rim and a darker middle
	local function at(ring: number, y: number, along: number?): CFrame
		return Kit.frame(cfg, angle, ring, y, along)
	end
	local Bs, front = F.basin, F.basinRing - F.basin.Z / 2
	Kit.box(m, "BasinWall", Vector3.new(Bs.X, Bs.Y, F.basinWall), at(front + F.basinWall / 2, low + Bs.Y / 2), { color = C.biscuit })
	for _, sx in { -1, 1 } do
		Kit.box(m, "BasinWall", Vector3.new(F.basinWall, Bs.Y, Bs.Z - F.basinWall), at(F.basinRing + F.basinWall / 2, low + Bs.Y / 2, sx * (Bs.X - F.basinWall) / 2), { color = C.biscuit })
	end
	Kit.box(m, "Basin", Vector3.new(Bs.X - F.basinWall * 2, F.surface, Bs.Z - F.basinWall), at(F.basinRing + F.basinWall / 2, low + F.surface / 2), { color = C.milkChoc })
	Kit.box(m, "BasinDeep", F.deep, at(F.basinRing, low + F.surface - F.deep.Y / 2 + F.deepLift), { color = C.choc }) -- its top just over the surface (critique M3)
	local plate = Kit.box(m, "DropSource", Vector3.new(F.width - 1, F.dropPlate, F.sheet), on(F.sheet + F.dropPlate, lip - F.dropPlate / 2), { color = C.milkChoc, transparency = 1 })
	local spec = table.clone(F.drops)
	local mean = (spec.speed[1] + spec.speed[2]) / 2
	spec.lifetime = { h / mean, h / mean }
	Biome.emitter(plate, B.texture.square, spec, "Bottom", C.choc, C.milkChoc, "Drops")
	Biome.emitter(foot, B.texture.square, F.splash, "Top", C.choc, C.milkChoc, "Splash")
end

-- Falls 2 and 3: the source on the plateau (turned to face the pit), its spill or overflow strip, then the fall.
local function falls(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local F, C, L = B.fall, ctx.colors, ctx.L
	local plateau = L.terraces[2].floor
	for n, f in B.falls do
		local m = Art.model(`ChocolateFall{n + 1}`, "chocolate_fall", B.name) -- fall 1 is the fountain's
		m:SetAttribute("LF_AllowFloat", true)
		m:SetAttribute("LF_AllowBury", true) -- it stands on two terraces: the audit measures from the upper one
		m:SetAttribute("Flow", "chocolate_fall")
		local src = Art.place(kit, f.source, Kit.frame(cfg, f.angle, f.ring, plateau) * yaw(180), m)
		src:SetAttribute("LF_AllowOverlap", true) -- the spill and the lip roll touch it
		local _, size = src:GetBoundingBox()
		local front = f.ring - size.Z / 2 -- the source's pit-facing face (mug 96, pot 96.5)
		local o: Vector3 = f.overflow
		Kit.box(m, "Overflow", o, Kit.frame(cfg, f.angle, front - o.Z / 2, plateau + F.lip.Y / 2 + o.Y / 2), { color = C[f.overflowColor] }) -- from the lip roll's top (band 74) up
		chocoFall(cfg, B, ctx, m, f.angle)
		Art.pivotBottom(m, Kit.frame(cfg, f.angle, F.basinRing, L.terraces[1].floor))
		m.Parent = parent
	end
end

-- Doors and alcoves on the cake wall: Biome.alcove, then biscuit jambs and a knob (doors) or a dark panel (alcoves).
local function wallDetail(cfg: any, B: any, ctx: any, parent: Instance, markers: Instance)
	local C, L, A = ctx.colors, ctx.L, B.alcove
	local ring = L.terraces[2].inner
	local half = Kit.halfSide(cfg, ring)
	local step = 360 / cfg.PIT_SIDES
	for n, a in B.alcoves do
		local angle: number = a[1]
		local along = ring * math.tan(math.rad(angle - math.round(angle / step) * step))
		assert(math.abs(along) + A.arch.X / 2 <= half, `biome {B.name}: alcove {n} at {angle} degrees runs past its side's corner`)
		local face = Biome.onWall(cfg, angle, ring, 0, L.terraces[1].floor + a[2])
		local m = Biome.alcove(B, ctx, parent, markers, n, face)
		for _, sx in { -1, 1 } do
			Kit.box(m, "Jamb", A.jamb, face * CFrame.new(sx * (A.recess.X + A.jamb.X) / 2, A.jamb.Y / 2, A.jamb.Z / 2), { color = C[A.archColor] })
		end
		if a.door then
			Kit.box(m, "Knob", A.knob, face * CFrame.new(A.knobAt.X, A.knobAt.Y, A.recess.Z + A.knob.Z / 2), { color = C[A.archColor] })
		else
			Kit.box(m, "Panel", A.panel, face * CFrame.new(0, A.recess.Y / 2, A.recess.Z + A.panel.Z / 2), { color = C.choc })
		end
	end
end

-- The ceiling's icing pours: crossed slabs flush with the ceiling, a lump, drips (a 4-wide drip ends in a tip), and an
-- unseen sprinkle plate under each big pour.
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local Pr, S, C, L = B.pour, B.sprinkles, ctx.colors, ctx.L
	local m = Art.model("IcingPours", "icing_pour", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	local plates = 0
	for _, p in B.pours do
		local kind = Pr[p.size]
		local top = Kit.frame(cfg, p.angle, p.ring, L.ceiling)
		for _, s in kind.blob do
			Kit.box(m, "Pour", s, top * CFrame.new(0, -s.Y / 2, 0), { color = C.icingWarm })
		end
		Kit.box(m, "PourLump", kind.lump, top * CFrame.new(0, -kind.blob[1].Y - kind.lump.Y / 2, 0), { color = C.icingWarm })
		for _, d in p.drips do
			local along: number, towards: number, w: number, len: number = d[1], d[2], d[3], d[4]
			local tip = if w > Pr.tip.X then Pr.tip.Y else 0
			Kit.box(m, "Drip", Vector3.new(w, len - tip, w), top * CFrame.new(along, -(len - tip) / 2, towards), { color = C.icingWarm }):SetAttribute("Element", "hanging")
			if tip > 0 then
				Kit.box(m, "DripTip", Pr.tip, top * CFrame.new(along, -len + tip / 2, towards), { color = C.icingWarm })
			end
		end
		if p.size == S.under then
			plates += 1
			local plate = Kit.box(parent, `Sprinkles{plates}`, S.plate, top * CFrame.new(0, -S.below, 0), { color = C.icingWarm, transparency = 1 })
			plate:SetAttribute("LF_AllowFloat", true)
			plate:SetAttribute("LF_AllowOverlap", true)
			for _, pair in S.pairs do
				Biome.emitter(plate, B.texture.square, S, "Bottom", C[pair[1]], C[pair[2]], "Sprinkles")
			end
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, B.pours[1].ring, L.ceiling - 14))
	m.Parent = parent
end

-- Flat stepped silhouettes on the backdrop: stacks of wafers and two-tier cakes, each on its side's flat face.
local function far(cfg: any, B: any, ctx: any, parent: Instance)
	local R, C, L = B.far, ctx.colors, ctx.L
	local ring = B.backdrop.ring
	local half = Kit.halfSide(cfg, ring)
	local step = 360 / cfg.PIT_SIDES
	local m = Art.model("FarCakes", "far_silhouette", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	for n, s in R.items do
		local angle: number, width: number, kind: string = s[1], s[2], s[3]
		local along = ring * math.tan(math.rad(angle - math.round(angle / step) * step))
		assert(math.abs(along) + width / 2 <= half, `biome {B.name}: far silhouette {n} at {angle} degrees runs past its side's corner`)
		local y = L.terraces[2].floor
		for _, st in R[kind] do
			local h: number, less: number = st[1], st[2]
			Kit.box(m, "Far", Vector3.new(width - less, h, R.thickness), Biome.onWall(cfg, angle, ring, R.gap + R.thickness / 2, y + h / 2), { color = C[R.color] })
			y += h
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, ring, L.terraces[2].floor))
	m.Parent = parent
end

-- Clouds (kit models at scale 1) and balloon sweets, whose balloons and knots take each entry's colour.
local function floating(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local C, L = ctx.colors, ctx.L
	for n, c in B.clouds do
		local m = Art.place(kit, c[5], Kit.frame(cfg, c[1], c[2], L.bottom + c[3]) * yaw(c[4]), parent)
		m.Name = `Cloud{n}`
		m:SetAttribute("LF_AllowFloat", true)
	end
	for n, b in B.balloons do
		local m = Art.place(kit, "BalloonSweet", Kit.frame(cfg, b[1], b[2], L.bottom + b[3]) * yaw(b[4]), parent)
		m.Name = `Balloon{n}`
		m:SetAttribute("LF_AllowFloat", true)
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and (p.Name == "Balloon" or p.Name == "Knot") then
				p.Color = C[b[5]]
			end
		end
	end
end
```

**The remaining functions follow sections 7 and 8 with the same calls:**
- **`dispenser`:** a box helper `box(name, size, x, y, z, look)` in the hero's frame, as in Biome02.luau:273-275. Every part takes `C[T.colors.<part>]`; the pile loop puts `cube(T.candy)` at `{x, cageFloor + y, z}`. The light is at `base * CFrame.new(0, T.light.at, T.light.out)` with an `oreNeon` bulb; the `Sweets` emitter is on the chute, `Back`.
- **`lollies`:** for each pop, a frame `Kit.frame(cfg, angle, ring, plateau, along) * yaw(turn)`. Stick stripes every 4 studs from the base's top, in `stickColors` in turn. Head cells for `i, j` in `0..cells-1`, skipping the four corners, coloured `checker[(i + j) % 2 + 1]`, starting `sink` below the stick's top.
- **`fountain`:** the bowl's back and side walls, the front wall in two pieces either side of the spout, the `surface` plate; the column; for each tray, a caramel band under it, a vanilla slab and a `choc` top `trayInset` smaller each side, flush with the slab's top; the three finial blocks; the two curtains from each tray's front edge down to the one below; then `chocoFall(cfg, B, ctx, m, T.angle)`.

### 15.3 `B3.build`, in order (Biome02.luau:540-573)

1. `B = cfg.B03`; `rng = Random.new(B.seed)`.
2. The root folder `B03_WaferCliffs`, with the attributes Biome, BiomeName and Seed.
3. `ctx = Biome.shell(cfg, B, root)`.
4. `Biome.landing(cfg, B, root, ctx)`.
5. `kit = Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)`.
6. Folders Heroes, Props, Flow, Floating and Markers, and `ctx.lights`.
7. Heroes: `lead`, `dispenser`, `lollies`, `fountain`.
8. Flow: `pillars`, `falls(cfg, B, ctx, kit, flow)`.
9. Props: `cakeWall(cfg, B, ctx, props, rng)`, `wallDetail(cfg, B, ctx, props, markers)`, `Biome.groups(cfg, B, ctx, kit, props)`, `far(cfg, B, ctx, props)`.
10. Floating: `ceiling(cfg, B, ctx, float)`, `floating(cfg, B, ctx, kit, float)`.
11. Markers: `spots(cfg, B, ctx, markers)`.
12. Every bulb gets `LF_AllowFloat` and `LF_AllowOverlap`.
13. `return root, Biome.markers(cfg, B, ctx)`.

### 15.4 Other file changes

| File (anchor) | Change | Why |
|---|---|---|
| `BiomeBuild.luau:390` (`Biome.emitter`) | **None here.** B03 uses `sizeJitter`, which the B01/B02 fix spec's P10 adds to this line. Build B03 after that edit lands. | One edit to the line, not two (critique M6) |
| `WorldConfig.luau`, the line `Config.BuiltBiomes = 2` (today 974) | `= 3` when B03 is built | rail, ruler, depth plates, checks and shots reach band -400 |
| `WorldConfig.luau`, after the closing brace of `Config.B02`, before `function Config.square` (today 1572/1574) | insert `Config.B03` (section 14) | |
| `WorldConfig.luau`, the "THE REAL BUILD" header (today 386-396) | the sentence that lists `Config.B01, Config.B02` gets `Config.B03` | stale comment |
| `BiomeAmbience.luau:17` and after the `CrystalFalls` preset (closes at :75) | the order entry and `presets.WaferCliffs` (section 12) | without them `Tools.apply(nil)` errors below band -272 |
| `_load.luau:15`, `Dev.luau:15-17` | none: both already list `Biome03` | Run `_load` once before the first `Dev.run("biome", 3)`, so Dev reloads with the new list. |
| `Shots.luau` (`Shots.pose`, after "rimDown", :120-123) | Recommended (critique S18): a `"landing"` pose, the player camera of a character at the deck's back (`landingBack = 4` studs from its back edge) facing north, its look lowered `landingDown = 23` studs at 40 ahead (about 30 degrees) | no shot shows where every player arrives |
| `ShotList.luau` (after the last `add`, today :122) | Append the b03 shots after the list's end rather than raising the three loops (they would renumber every shot from 75 on, against the file's rule at :118-120), plus `add({ file = "b03_landing_N", about = "biome 3, the player camera on the landing deck facing north and down at the plateau (the arrival view)", pose = "landing", index = 3, level = "top", angle = 0 })` | the world session's call |
| `SharedBuild.luau` (the fix spec's next-biome marker, its P4) | **Max decides:** `NextMarker3` announces Wafer Cliffs in its palette glow (violet, x 0.75, not on the Neon chart), a colour the biome shows only at the landing. Recommended: for biome 3 use the palette's `orePart` (`#2662CC`, measured `#0194FE`, the candy blue it is known by) | critique S12 |
| `WorldChecks.luau:35` | none: BiomeNameplate stays 5. If the fix spec's optional "next: <name>" landing sign is taken, it becomes 4 for every biome. | critique S12 |
| `bible_data_v002.json` → `python -I bible_build.py` | **Max decides, before the build:** cap `#F3E6D4` for biome 3 (section 4.3); the cross-section changes of section 17 | critique M2, S14 |
| `Hub.mapRows` (WorldConfig, the hub section) | `discovered = true` for Wafer Cliffs | Out of scope: the hub belongs to the stands session. Listed so it is not forgotten. |

---

## 16. Checks and acceptance targets

**Before the build:** Max's answers on the cap, the cross-section changes and the flame pair (section 17, items 1-3); one capture of a candle flame under the WaferCliffs preset (section 4.4).

**Run order (map_framework section 3F):**
1. `Dev.run("biome", 3)`
2. `("shared")`
3. `("ambienceInstall")`
4. `("checks", true)`
5. `("overlaps", "B03_WaferCliffs")`
6. `BandTests.views(cfg, 3)`
7. `BandTests.partlyDug(cfg, 3)`

**Must pass (WorldChecks):**
- **Budget (mobile):** no warnings.
- **Audit:** 0 issues. The allow attributes:
  - layers, drips, pours, clouds, balloons, alcoves and far: `LF_AllowFloat`;
  - falls and the fountain: Float + Bury;
  - layers, drips, sprinkle plates and the fall sources: Overlap.
- **Props:** 0 overlap pairs. `world.py` predicts 0 with the 0.3 shrink.
- **Markers:** BiomeNameplate 5, ElevatorStop 1, BiomeLanding 1, AnimalSpot 12, DigVolume 1, PitBoundary 27.
- **Dig cylinder:** 0. The nearest dressing to the axis is the lead's board at ring 65, then GumdropTrio at 66.0 and the LipFence at 67.5.
- **The asserts:** every alcove and far silhouette fits its side (the build stops if one does not).

**Targets for `BandTests.views` (eye at the pit centre, 4.5 above the floor; shell occlusion only; Computed estimates in brackets):**

| Floor | Target |
|---|---|
| Top | **`lead` + `leadTop` together: report it** (≈ 4%; the CP2 "lead ≥ 50%" target is waived for a stepped mound on the lowest terrace: Max confirms, critique S2); `leadTop` ≥ 45% (≈ 52%); `hero` ≥ 25% (≈ 32%); `hanging` ≥ 90%; `pillar` > 0 |
| Middle | `lead` + `leadTop` ≥ 30% (≈ 32%: lead 26%, leadTop 100%); `hero` ≥ 85% (≈ 98%); `cliff2` ≥ **15%** (critique S10: at most 10.3 of 60 studs show, 17%); `flow` ≥ 20% |
| Bottom | `lead` ≥ 90% (100%); `flow` ≥ 90%; `cliff2` ≥ 95% |

The top floor sees only the candles and flames of the lead: about 175 of its 4,164 sampled square studs. That is by design (section 7a), and `leadTop` is an extra line, not the headline.

**Pictures to check by eye** (the CP2 lesson 14 process):
- b03_top_level S/E/W/N (first sight; compare with section 3's table) and phone_b03_top_level_S at 667 x 375. In W, check the 14 px between crook 256's hook and lolly L2.
- b03_middle_level_S and W (T4 blue across the icing band; T5 against back4 and back5; the plateau heroes on the horizon).
- b03_bottom_level_S (T1-T3 and the board line over the lip) and b03_bottom_raised_S (the whole lead in front of the layered wall).
- b03_bottom_close_S (the LipFence at eye height, fall 2's foam and blob over the rim).
- b03_bottom_raised_S_quality1 (the blue and white banding of the tiers should hold).
- **b03_landing_N** (new, critique S18): from the deck's back rail, looking north and down at the plateau's top (cap colour, 32 studs below) and the lower terrace (96 below). Check it for a bare, blooming cap floor (open item 6).
- A greyscale pass of the S views: the hero should be the lightest and the flames the brightest.

---

## 17. Open items, decisions for Max, risks

**Decisions for Max before the build (critique S14; list them in the CP3a request, not in an "as built" note):**
1. **Cross-section and entry 3 changes:**
   - the plateau at +72, not +92 (the cake wall 64 studs, not 84);
   - landmarks of 44, not 50-60; the lead 110 studs;
   - the lead's top tier 24 wide with three candles, not 12 wide;
   - a sponge ceiling with five icing pours in clusters, not "a ceiling of white icing with long drips";
   - standing canes whose crooks hook the ceiling, not "giant candy canes hanging down";
   - the backdrop caramel at the top, cream at the foot (the bible: cream to caramel);
   - the dispenser's open cage, not a glass cube.
2. **The cap:** `#FFF6F0` → `#F3E6D4` (section 4.3).
3. **The flame:** the amber `#FFB900` is a rule-10 pair with Blossom Valley's `#E68F00`; keep it, or use Comet Nugget's row (`#FFD84A x 0.65` → `#FEF200`). And the capture under the WaferCliffs preset (section 4.4).
4. **The next-biome marker colour** for Wafer Cliffs (section 15.4).
5. **The 50% top-floor lead target** is waived for this lead (section 16).

**Risks and what I could not resolve:**
6. **The landing's view and bloom.** The plateau's top (rings 96-160, the cap colour, sunlit) is seen only from the landing, 32 studs below the deck, and it is bare near north. With bloom threshold 1.0 its sunlit top may bloom. If b03_landing_N reads as a bare white floor: (a) the cap change helps; (b) raise the threshold to 1.1; (c) add one `PlateauDecor` at 20, ring 120 (38 parts).
7. **No rendered check yet.** All values come from the colour model; side faces are part colour x Ambient in linear light, without bloom, haze or the tile. The new floor's on-screen gap (0.155) is predicted by the bible map, not measured.
8. **Density.** Lower-terrace dressing is now one group per place, and the plateau has three PlateauDecor groups. If the blind review reads a place as sparse, add a 3-item group inside that place (never in the gaps). Fountain Steps has no lower-terrace group: its basin and fall are its ground piece.
9. **The S view's balance.** The big pours (13.7 x 11.0 deg) are as large as the candle group (14.2 x 9.9 deg) from the top floor; the lead wins on value, saturation and glow, not size. If the review reads pour B or E as the S view's subject, shrink the big blobs to 16 x 12 (each about 11 degrees wide).
10. **Crystal Falls above shows through the open pit.** Its glowing strands at 165 may appear at the top of Wafer's raised S views, the way Blossom Valley's tree dominated Crystal Falls' (R3:64). Check b03_middle_raised_S.
11. **sizeJitter needs the fix spec's P10.** Without it, particle sizes only ramp (no error).
12. **ShotList renumbering**, the `landing` pose and the hub's map row are other owners' calls.
13. **Not compared with the reference game's candy zone** (frames 3-5 missing). Names are placeholders. No branded sweets: the mug and pot are plain, the dispenser is generic.
14. **Counted without Studio.** The drip jitter (`Random.new(303)`) was not reproduced; it can move a drip by a stud and flip one or two at a clearance edge.

---

## 18. Changes from v001

**MUST FIX (all applied):**
- **M1 corners:** doors 40/140/292 → 30/135/285, DoorStep to 285, middle alcove 286 → 285, high alcove 112 → 105; far stack 232 → 225, cakes 34/244 → 33/243; asserts in `wallDetail` and `far`.
- **M2 value ladder:** `icingWarm` and `plate` → `#EBDFCE`, `vanilla` → `#E9DABF`; trim → choc / wafer / caramel; lollies' checker and sticks and the dispenser's posts and panel → vanilla; pure white on the lead only; the cap `#F3E6D4` put to Max before the build. **Added:** an `icingWarm` icing band over the plateau's lip, so the middle floor's eye line no longer depends on the cap; T4 is blue where it crosses that band.
- **M3 falls' feet:** basin 2 tall, foam 14 x 4 x 4 with the blob built on it, splash 8-12, BasinDeep's formula fixed. The surface is 1 thick, not the critique's 1.5, to stay on the grid; the foam still shows 2.1 / 1.5 studs.
- **M4 empty ground:** LollyGrove 268, CocoaPatch 316 and (the option) LollyGrove 106 removed; spot 298 → 310. Empty arcs of 31, 20, 28 and 48 degrees.
- **M5 the grid:** flames 4x4x4 + 2x2x2; fountain trays 2 thick, finial 8x4x8 / 4x4x4 / 4x2x4, column 32; lip roll 12x4x4; mug strip 4x8x0.5; alcove ledges 10x2x3 at 2/18/50; the cane crook as given; lead drips centred every 4; lengths 2-8 even; far steps fixed.
- **M6 particles:** no BiomeBuild row; `sizeJitter` everywhere.

**SHOULD FIX:**
- **Applied:** S1 (in my own numbers: tiers 16/14/12/16/16, T5 top 94, T3 top 58, candles 14/18/14 with the critique's tips 114/118/114); S2; S3 (two small pours make the SE and SW threes); S4 (one rule: toward the nearest hero, so 46 and 128 flip); S5; S6 (and dots near the foot so drips never cross them); S7 (balloon sweets caramel, lemon and apricot dulled, lemon on 2-stud parts only); S9 (Embers dropped, Sparkle resized); S10; S11; S12 (+42 trim parts; the marker colour to Max); S13 (kit on the grid, every scale 1, five new variant models, ChocolateBlock removed); S14; S16 (SE balloons dropped); S17 (the CocoaPot source); S18 (a landing shot); S20 (recess milkChoc, door knobs, alcove panels, choc lifted to 0.079).
- **Not applied:** S15 (the plates stay on 6, 12, 18; reasons in section 5); S19 (no backing silhouette: the colour swap answers it, section 7a); S8 is not settled here, it needs a capture and Max (section 4.4).

**Other changes:** clouds moved to 58/64/74 to clear crook 46; L2 to along -16 and L3's stick to 16; the dispenser's top cube to z 0; the totals are now one number (≈ 1,564 parts, ≈ 1,870 instances, 15 emitters).
