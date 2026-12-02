# Wafer Cliffs (biome 3): build spec v001

Date: 2026-12-01. For the world session (Phase 3, stage 4: biomes 3 and 4). Status: a design spec, not built, not rendered. To be checked by an adversarial critic before the build (PHASE3_PLAN stage 4).

Scope: biome 3 only (folder `B03_WaferCliffs`, key `WaferCliffs`, seed 303, soft tile). The surface hub is not touched. Names stay placeholders (Max, CP2 decision 5).

Labels: **Computed** = worked out with Python from the generators' own formulas (scripts in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b03spec\`: `col.py` colours, `geo.py` and `views.py` sightlines, `final.py` and `compass.py` first sight, `groups2.py` and `world.py` footprints and overlaps). **Decided** = Max's. **Proposed** = mine. Nothing here was run in Studio.

Conventions (as in Biome01 and Biome02):
- Angles: 0 = north (-Z), clockwise. A **ring** is the apothem of the 24-gon (side `i` is centred on `i * 15` degrees).
- **Band height** = studs above the band's bottom. World y = -400 + band height. The ceiling is at band 120 (world -280), the band's top at 128 (world -272).
- `Kit.frame(cfg, angle, ring, y, along)`: +X runs clockwise along the ring, +Z points at the pit.
- Test floors (`Shots.floors`, index 3): top band 104 (world -296), middle band 60 (world -340), bottom band 4 (world -396). The landing deck's top is band 104.

---

## 0. The main choices in short

1. **Profile: the plateau drops from +92 to +72.** It gets 48 studs of headroom (the bible's +92 had 28). The three smaller landmarks (36 to 44 studs) stand on it, and their tops reach the top floor's first sight. The cake wall on ring 96 is 64 studs (band 8 to 72). It is still the tallest and closest wall of biomes 1 to 4. Section 2 says why and how it differs from its neighbours.
2. **The lead stands at 210 degrees on the lower terrace, oblong along the ring.** The Layer Cake Tower has five tiers, 64 to 24 studs wide and 22 to 20 deep, set back from the pit and clear of the cake wall's 24-gon. Its tiers alternate candy blue and pure white, with icing drips in the other colour. Three white-and-blue candles carry amber Neon flames, 1 to 8 studs under the ceiling. It is the only pure white, the only candy-blue mass and the only flame in the biome.
3. **Value ladder.** The hero's white is at L 1.00. Everything else steps down: the cap (palette) and icing at 0.97-0.98, the wafer wall 0.87, the sponge ceiling 0.78, caramel 0.65, the floor 0.57, chocolate 0.42. The ceiling is sponge with three icing pours, not white all over. The backdrop runs caramel at the top (behind the first sight) to cream at its foot.
4. **Five places, one tall silhouette per quadrant, empty ground between.** Landing (N), Dispenser Yard (E, 98), Cake Court (S, the lead at 210), Lolly Lawn (W, 280), Fountain Steps (NW, 330). Four candy-cane pillars stand in the gaps (46, 128, 256, 306), never 90 degrees apart. Their crooks hook the ceiling.
5. **Budget estimate:** about 1,630 parts, about 1,960 instances, 5 PointLights, 16 emitters, about 205 textures. That is about 20% of the mobile instance cap and below Blossom Valley (2,304 instances).

---

## 1. What I read

- **Maps:** `map_findings.md`, `map_framework.md`, `map_bible.md`, `map_b01.md`, `map_b02.md` and `map_vault.md` (scratchpad).
- **Code:** `WorldConfig.luau`, `Biome01.luau`, `Biome02.luau`, `BiomeBuild.luau`, `Kit.luau`, `Art.luau`, `BiomeAmbience.luau`, `BiomePalette.luau`, `Shots.luau`, `BandTests.luau` and `ShotList.luau` (40-124). Also `LihFolkWorld.auditWorld` (560-689), and `_load.luau` and `Dev.luau` (lists and the biome action).
- **Bible and research:** `BIOME_BIBLE.md` (1-320 and 695-786), `CP2_REPORT.md` (1-40), `PHASE3_PLAN.md`, `render_check_v001.md`, and `research/render/close_final_check.txt` and `near_star_glow058_8.csv`.
- **CP2 pictures:** b01/b02 top_level_S, b01_bottom_raised_S, b02_middle_raised_S, b01_bottom_close_S and b02_bottom_level_S.

**Current state found on 2026-12-01, 16:01. The world session had already done these:**
- `BiomePalette[3]` digBase is (145, 111, 89) = `#916F59` and digAlternate (123, 94, 76).
- `Config.Tile.digSquare = 2`.
- `Shots.floor` lays 2-stud squares on the world grid and has an edge ring.
- `_load.luau:15` and `Dev.MODULES` (Dev.luau:15-17) already list `Biome03` and `Biome04`.
- `Config.BuiltBiomes` is at `WorldConfig.luau:960`; B02 ends at line 1558 and `Config.square` starts at 1560.

---

## 2. The profile (bible missing item 1), and why

**The bible's section** is: lower terrace +8 (rings 64-96), cake wall on ring 96 from +8 to +92, plateau +92 (96-160) with 28 studs under the ceiling. Heroes of 50-60 studs do not fit on that plateau.

**Options I weighed (Computed against the views):**
- **Heroes on the 32-deep lower terrace.** Rejected. The middle floor's sightline sits at band 57-59 over rings 70-96, so a 55-stud hero standing at band 8 shows only its top 5-10 studs from the middle floor. From the top floor (sightline band 100-103) it shows nothing. Three quadrants would have no landmark above the bottom floor.
- **Plateau at +64.** Rejected: lower terrace +8, a wall to +64, a shelf at +64 and a 56-stud backdrop is Crystal Falls' section exactly.
- **Plateau at +72 (chosen).** 48 studs of headroom. Heroes up to 44 tall end at band 116 (4 under the ceiling). The top floor's sightline over the plateau is band 97-99 at rings 108-126, so each hero shows its top 15-17 studs in the first-sight strip. The middle floor's camera (band 67.74) is 0.3 to 4.3 studs under the plateau's lip, so it sees every hero from its feet (band 72.4 up). The plateau's top surface is never seen from the pit, so it needs only tall things.

**Terraces (config):** `{ floor = 8, inner = 64, outer = 96 }`, `{ floor = 72, inner = 96, outer = 160 }`. The backdrop on ring 160 runs from band 72 to 120 (48 studs).

**Unlike Crystal Falls above, and why:**

| | Crystal Falls (B02) | Wafer Cliffs (B03) |
|---|---|---|
| Lower terrace | +8, rings 64-128 (64 deep) | +8, rings 64-96 (32 deep) |
| Main wall | ring 128 (and the far wall at 160) | ring 96, band 8-72 (64 studs) |
| Upper level | shelf +64, rings 128-160 (32 deep) | plateau +72, rings 96-160 (64 deep) |
| From the bottom floor | wall about 20 degrees tall at 140 studs | cake wall 31 degrees tall at 108 studs (Computed) |

The proportions are inverted. Crystal Falls is a wide floor with a narrow shelf. Wafer Cliffs is a narrow floor under a tall, close wall with a wide flat top. The main-wall rings differ (160 against 96), which is the bible's border rule (BIOME_BIBLE.md:53).

**Unlike Glow Circuit below:** Glow Circuit's plan is three even 48-stud steps (+4, +52, +100; walls on rings 96 and 128) like city blocks. Wafer Cliffs is one tall wall and one flat top. Glow Circuit's ring-96 wall is a 48-stud lower step under a 32-deep roof. Ours is a 64-stud wall under a 64-deep plateau.

**The cake wall is still the tallest and closest of biomes 1-4:**
- Blossom Valley: 52 studs on ring 128.
- Crystal Falls: 56 studs on ring 128.
- Glow Circuit (planned): 48 studs on ring 96.

The heroes shrink from the bible's 50-60 to 36-44. The lead's ratio becomes 111 / 44 = 2.5, against the rule's minimum of 1.5.

**What each floor sees (Computed: the default camera 12.07 behind the head, 7.74 above the floor, a level look pitched -3.56 degrees, 70-degree FOV):**

| Floor (band) | Sightline over the floor's edge, band height at ring 66 / 96 / 128 / 160 | What that floor sees |
|---|---|---|
| Top (104) | 103.8 / 100.7 / 97.4 / 94.2 | The strip under the ceiling: the lead's candles, the three heroes' tops, the pillar crooks, the icing pours, the cotton candy and the backdrop's top 26 studs. Nothing of the cake wall. |
| Middle (60) | 59.8 / 56.7 / 53.4 / 50.2 | The cake wall's top 15 studs (wafer, high alcoves, the white lip at eye level), the lead's tiers 3-5 and candles, all three heroes from their feet, the backdrop above band 81, and the ceiling. |
| Bottom (4) | the lower terrace's lip (band 8) hides below about band 8 | The lower terrace, the whole cake wall (31 degrees tall), doors and alcoves, the falls, the lead's tiers 1-3 in the level look. Everything else in the raised look. |

---

## 3. The five places

There is one tall silhouette per quadrant, and the ground between places stays empty. The pillars, pours, balloons and spots live in the gaps, above the ground or on the wall.

| Place | Angles | On the plateau (band 72) | On the cake wall (ring 96) | On the lower terrace (band 8) | Air and ceiling |
|---|---|---|---|---|---|
| **Landing** (N) | 348-12 | none | layers and drips | nothing within 12.5 degrees of north (the deck is above) | none |
| **Dispenser Yard** (E) | 54-118 | Sweet Dispenser 98; PlateauDecor 76; fall 3's CocoaMug 60 | fall 3 at 60; mid alcove 72; high alcove 112 | GumdropGarden 86; LollyGrove 106 | cotton candy ×3 (54-71) |
| **Cake Court** (S) | 160-256 | PlateauDecor 186; fall 2's ChocolateBlock 165 | fall 2 at 165 | Layer Cake Tower 210 (184-236); LipFence 174; CupcakeCorner 247 | pour C 246 (36 degrees from the candles); none within 20 studs of the candles |
| **Lolly Lawn** (W) | 258-304 | Checker Lollies 280; PlateauDecor 298 | mid alcove 286; door 292 | LollyGrove 268; DoorStep 292 | none |
| **Fountain Steps** (NW) | 309-345 | Chocolate Fountain 330 | fall 1 at 330; high alcove 316 | CocoaPatch 316; basin 1 | none |

**Gaps (empty ground):**
- **NE (12-54):** pillar 46, door 40, spot 30, balloons ×3, pour A at 24.
- **SE (118-160):** pillar 128, door 140, mid alcove 150, spot 146, balloons ×3, pour B at 150.
- **Between the Cake Court and the Lolly Lawn:** pillar 256, spot 260.
- **W-NW:** pillar 306, spot 298.

**First sight per compass view** (Computed; 1358×753 frame, x and y in pixels from the top left; the strip is y ≈ 290-400; the lead's own piece is the largest):

| Look | What is in the strip, left to right |
|---|---|
| N | crook 306 (x140), **Fountain finial** (x403), landing deck (x679), pour A (x884), crook 46 (x1096), cloud (x1283) |
| E | crook 46 (x195), three clouds (x343-517), E plate on the trim (x679, y255), **Dispenser top** (x748), crook 128 (x1078) |
| S | crook 128 (x173), pour B (x414), S plate (x679, y255), **Lead's candles** (x943: the right third) |
| W | pour C (x474), crook 256 (x590), W plate (x679, y255), **Lollies** L2/L1/L3 (x688-847), crook 306 (x1053) |

**Sizes of each identity piece from the top floor (Computed):**

| Piece | Angle | Phone (375 px tall) |
|---|---|---|
| Lead (T5 icing, candles, flames) | 10.1 × 17.4 deg | 54 × 93 px |
| Dispenser top | 7.8 × 10.6 deg | 42 × 57 px |
| Lolly L1 head | 7.7 × 9.1 deg | 41 × 49 px |
| Fountain top | 8.0 × 14.8 deg | 43 × 79 px |
| Each crook | 10.7 deg tall, about 8 deg wide | |

All of them are above the 3-5 degree landmark rule. The lead's piece is the largest, with the S view's right-third composition (x943 of 1358).

---

## 4. Colours, the value ladder and what glows (bible missing items 3, 4, 7, 8)

**Palette roles (BiomePalette[3], generated; not changed here):**
- **Wall (cliff):** `#F3CC8E`, the wafer.
- **Dark square:** `#CFAD79`.
- **Cap:** `#FFF6F0`, used as icing.
- **Accent (pop):** `#2F7BFF`, candy blue.
- **Glow:** `#9A5CFF` (Neon part `#643CA6`). Only the landing's DeckGlow uses it, through the framework.
- **Backdrop:** back1-5 `#FFF8E8` `#FFEBC8` `#FFD9A8` `#F5BE8A` `#D99A6A`.
- **Dig floor:** `#916F59` / `#7B5E4C`.
- **Ore:** `#2F7BFF`, Neon part `#2662CC`.

**Secondary colours (B03.colors; Computed Oklab L / C / hue; relative luminance):**

| Key | Hex | L | C | h | lum | Used for |
|---|---|---|---|---|---|---|
| icing | `#FFFFFF` | 1.000 | 0.000 | - | 1.000 | the hero only: white tiers, icing on blue tiers, candles, lolly checker, dispenser posts |
| plate | `#FFF8EE` | 0.982 | 0.015 | 77 | 0.946 | the five nameplates (light plates) |
| icingWarm | `#FCF2E6` | 0.966 | 0.019 | 73 | 0.899 | wall drips under the cap, ceiling pours, the trim's bottom stripe, sprinkle patches |
| vanilla | `#FBF1DF` | 0.961 | 0.026 | 82 | 0.887 | candy-cane cream, lolly sticks (kit), mugs, fountain trays, sweet twists |
| lemonLight | `#FAECB0` | 0.940 | 0.078 | 97 | 0.834 | sugar tops |
| flossLight | `#DCE9FB` | 0.930 | 0.028 | 257 | 0.805 | cotton candy tops |
| skyLight | `#D0E0F8` | 0.902 | 0.037 | 258 | 0.735 | sugar tops |
| floss | `#C4DCF8` | 0.886 | 0.047 | 252 | 0.697 | cotton candy |
| lemon | `#F0D878` | 0.882 | 0.120 | 96 | 0.690 | small accents only (it sits 0.046 from the wall) |
| apricotLight | `#FACEA6` | 0.880 | 0.072 | 64 | 0.672 | sugar tops |
| sky | `#A9C6F0` | 0.820 | 0.067 | 258 | 0.551 | gumdrops, lollipop-tree heads, macaroons (pale; not the candy blue) |
| apricot | `#F2A868` | 0.790 | 0.119 | 61 | 0.479 | gumdrops, macaroons |
| popLight | `#8DB8FF` | 0.779 | 0.112 | 260 | 0.472 | rock candy (the ore's look, beside an animal spot) |
| ceiling | `#D9AE78` | 0.777 | 0.086 | 72 | 0.464 | sponge: the slab's underside with the soft tile |
| biscuit | `#D4A066` | 0.742 | 0.097 | 68 | 0.401 | cookies, door frames, pillar feet, lolly bases, cupcake tops |
| caramel | `#BE8048` | 0.652 | 0.105 | 61 | 0.269 | the middle filling layer, the dispenser cabinet, cupcake wrappers, stick stripes |
| milkChoc | `#8C6046` | 0.529 | 0.069 | 51 | 0.144 | the falls' edges, dashes and foam, basin surfaces, bar squares |
| choc | `#634434` | 0.417 | 0.050 | 48 | 0.070 | two filling layers, cane stripes, fall sheets, the trim's top stripe, the cake board, plate text |
| recess | `#634434` | 0.417 | 0.050 | 48 | 0.070 | the inside of every door and alcove |
| flame | `#FFC233` | 0.847 | 0.161 | 83 | 0.601 | the intended flame: particles and the lead's light colour only, never a part |
| flameNeon | `Color3.new(0.58, 0.4412, 0.116)` ≈ `#94711E` | 0.569 | 0.105 | 84 | 0.182 | the candle flames as Neon parts |

**The ladder in the S view.** Pure white is the hero's alone. The cap (0.978) and the non-hero icing (0.966) are a hair darker. The wafer wall is 0.865, the sponge ceiling 0.777 and the backdrop's top band 0.737, behind the candles. Caramel and chocolate give the darks: the wall's three filling layers, the falls and the cane stripes.

**Saturation.** Chroma 0.21 (the candy blue) appears only on:
- the hero tiers, candles and checker heads;
- the dispenser's candy and knob;
- the animal spots (pop);
- the wrapped sweets (rewards);
- the RockCandy's crystal (ore hint).

Every big area is at chroma 0.09 or less. The flames are the only Neon in view.

**Rules checked (Computed):**
- **Pink (hue 330-25 with C ≥ 0.08):** none. Chocolate is at hue 48 but only C 0.05.
- **Near-black (lum < 0.07):** none. `choc` sits exactly on the line (0.070).
- **Chocolate against the new floor:** chocolate is 0.153 under the floor (0.570). The bible map asked for "below about L 0.40" against the old floor (0.614). The near-black line (L 0.412) wins over that hint by 0.005. Against the darker new floor the separation is still 0.15, the on-screen margin the floor search used.
- **milkChoc is only 0.043 from the floor.** It appears only on the falls and in basins behind the white terrace lip, never next to the floor on screen.

**What glows (bible missing item 4):**
- **The three candle flames.** Neon part `flameNeon` = `#FFC233 × 0.58`. This is Star Side's measured chart row: in the close view it rendered `#FFB900`, 2 degrees off (`close_final_check.txt` line 10, `near_star_glow058_8.csv`). No new Neon chart row is needed, but see open item 1.
- **One RockCandy glint** (`oreNeon`, the ore's own Neon part).
- **The landing's DeckGlow and ElevatorStop** (framework).

**Why the violet palette glow stays off the candles.** Changing the palette glow to amber would fail palette_check rule 10: Blossom Valley's glow `#FFC65A` is two places up and within 30 degrees of hue. So the flame stays a secondary colour on the hero only. The trim has no Neon stripe (section 5).

---

## 5. The shell and the ceiling (framework; config only)

| Element | Where | Size | Colour | Parts (est.) |
|---|---|---|---|---|
| Ceiling slab | rings 66-168, band 120-128 | 8 thick | `ceiling` (sponge) with the soft tile on its underside (`ceilingTile = true`) | ~76 |
| Trim ring | ring 64, band 120-128, 2 deep | stripes, top first: 2 `choc`, 4 `cliff` with the soft tile (a wafer stripe), 2 `icingWarm` | no Neon: the change from Crystal Falls' dark teal is already a light switch | ~66 |
| Nameplates | sides 6, 12, 18 (E, S, W) on the trim, plus the two landing signs | 16.85 × 8 and 10.4 × 6 | `plate` `#FFF8EE` with "WAFER CLIFFS" in `choc` | 5 |
| Cliff 1 + cap 1 | ring 64, band 0-4 cliff, 4-8 cap (white icing lip, tiled) | | `cliff`, `cap` | ~101 |
| Cliff 2 (the cake wall) | ring 96, band 8-68, 8 thick, tiled: the wafer | | `cliff` | 24 |
| Cap 2 (the plateau) | rings 95-160, band 68-72; its tiled lip is the cake's icing top | | `cap` | 72 |
| Backdrop | ring 160, band 72-120, top first: 14 `back5` (caramel, behind the first sight), 18 `back4` tiled, 16 `back3` tiled | | palette keys, list form | 72 |
| Landing | north, deck top band 104 | Shared | Shared.landingColors | ~25 |

**The ceiling is sponge with three icing pours, not white all over.** A white ceiling would be the largest light area in every raised view and lighter than the hero. That is Blossom Valley's failure (ceiling 0.88 above the blossom's 0.79). The bible's "white icing with drips" lives in the clustered pours (section 9) and in the cake wall's top.

---

## 6. The cake wall: layers, drips, doors and alcoves (bible missing items 6 and "alcoves with 8-12 spots")

**Layers.** These are filling layers laid 1 stud proud of the wafer (Art.ringFace at ring 95, thickness 1, 24 sides each, 72 parts):

| Band | Height | Colour |
|---|---|---|
| 8-20 | 12 | wafer (cliff, tiled); the doors |
| 20-24 | 4 | `choc` |
| 24-36 | 12 | wafer; the middle alcoves |
| 36-40 | 4 | `caramel` |
| 40-52 | 12 | wafer; the falls' dashes |
| 52-56 | 4 | `choc` (just under the middle floor's sightline) |
| 56-68 | 12 | wafer; the high alcoves (seen from the middle floor) |
| 68-72 | 4 | the plateau's cap lip: white icing (palette) |

**Drips.** These are 2 × L × 1 blocks on the wafer face (rings 95-96), hanging from the bottom of each layer:
- Every fourth drip is 4 wide with a 2 × 2 × 1 tip.
- Positions are evenly split per side, plus a seeded jitter of ±1 (rng 303). Lengths cycle per row.

| Row hangs from | Colour | Per side | Sides | Lengths | Est. parts |
|---|---|---|---|---|---|
| band 68 (the icing top) | icingWarm | 5 | every side | 3, 6, 2, 8, 4, 5, 2, 7 | ~120 |
| 52 | choc | 3 | every 2nd | 2, 5, 3, 6 | ~37 |
| 36 | caramel | 3 | every 3rd | 2, 4, 3 | ~25 |
| 20 | choc | 3 | every 2nd | 2, 5, 3, 4 | ~37 |

No drips:
- within 8 studs of a fall's middle;
- within 7 studs of an alcove's middle;
- between 190 and 230 degrees (behind the lead).

Both models carry `LF_AllowFloat` (as Biome02's veins do, Biome02.luau:390). They also carry `LF_AllowOverlap`, which is new here: they are facings that doors, falls and the lead's back corners touch.

**Doors and alcoves.** There are 8. Each uses `Biome.alcove` (BiomeBuild.luau:409-424) on `Biome.onWall(cfg, angle, 96, 0, ledgeTop)`, plus two biscuit jambs (Biome03's own). Sizes:
- recess 8 × 8 × 0.6 (`recess` = choc)
- ledge 10 × 1 × 3 (`cap`)
- arch 12 × 2 × 2 (`biscuit`)
- jambs 2 × 8 × 2 (`biscuit`)
- spot 3 × 0.3 × 3 (`pop`)

5 parts and 1 spot each.

| Row | Angles | Ledge top (band) | Recess | Seen from |
|---|---|---|---|---|
| Biscuit doors | 40, 140, 292 | 9.5 | 9.5-17.5 | bottom floor, at eye height; the close views |
| Middle row | 72, 150, 286 | 26 | 26-34 | bottom floor (5.7 × 6.3 deg) |
| High row | 112, 316 | 57.5 | 57.5-65.5 | middle floor, just under its eye (5.7 × 6.3 deg); bottom raised |

**Animal spots:** 8 alcove spots plus 4 terrace spots at 30, 146, 260 and 298 (ring 72, in the gaps) make 12. The check wants 8-12.

**Clearances checked:** each alcove is at least 12 degrees from a fall's middle and clear of pillars and groups in front (`world.py`). Door 292 has the DoorStep group at its foot.

---

## 7. The four heroes

### 7a. Lead: the Layer Cake Tower (bible missing item 2)

**Placement:** angle **210** (the middle of side 14, so the cake wall behind it is flat for ±12.6 studs), on the lower terrace (band 8), frame `Kit.frame(cfg, 210, 80, band 8)`.

**Footprint against a 32-deep terrace:**
- The base is oblong along the ring: 66 along × 22 deep, rings 65-87.
- The tiers' backs step out (88, 90, 92, 94, 94) and stay at least 0.5 studs in front of the wall's next-side planes and of the layer faces at ring 95. Computed: worst corner clearance 0.46, at T3 against the choc layer.
- Fronts step back 2 per tier from ring 66, so no part comes nearer the pit's axis than 65.
- A notch in the cake mass was rejected: `Biome.shell` builds Cliff 2 as a full ring (BiomeBuild.luau:125 passes no spec for i > 1). A bay would also hide the tower's sides.

| Part | Width along | Rings | Band | Body colour | Icing (2 thick, +1 front and sides, 1 short of the back) |
|---|---|---|---|---|---|
| Board | 66 | 65-87 | 8-10 | choc | – |
| T1 | 64 | 66-88 | 10-30 (+icing 30-32) | pop | icing (white), white drips |
| T2 | 54 | 68-90 | 32-50 (+50-52) | icing (white) | pop icing, blue drips, 6 blue dots |
| T3 | 44 | 70-92 | 52-70 (+70-72) | pop | white |
| T4 | 34 | 72-94 | 72-88 (+88-90) | icing | pop, 4 blue dots |
| T5 | 24 | 74-94 | 90-104 (+104-106) | pop | white (Element `leadTop`) |
| Candles | 6 × 6 at along -8, 0, +8, ring 79 | 76-82 | sides 106-112, middle 106-114 | 2-stud bands: icing / pop alternating from the bottom | – |
| Flames | 4×3×4 + 2×2×2 Neon `flameNeon` on each | | sides 112-117, middle 114-119 (1 under the ceiling) | | |

**Drips** are 2 wide × 1 deep, one every 5 studs across each tier's front (13, 11, 9, 7, 5), plus 2 down each side. Lengths cycle 6, 3, 8, 4, 7, 2, 5, cut to the tier's height minus 2.

**Height:** band 8 to 119 = 111 studs. The cake's top is band 106.

**Lessons applied:**
- **A readable mass 25-45 above the bottom floor:** T2 (band 32-52, white with blue drips). From the bottom floor it measures 12.5 × 35 deg, 67 × 188 px on a phone.
- **The widest form the middle floor sees:** T3 (44 wide, 28.7 deg across). The middle floor sees band 59.4 and up at ring 70.
- **No flat mass 5-11 under the ceiling** (band 109-115): the top slab is at 104-106 (14-16 under), and above it there are only candles and flames.

**Light:** a PointLight inside the middle flame: range 40, brightness 1, colour (255, 196, 120), Shadows off. The bulb is hidden in the flame.

**Emitters:**
- `Embers` on the middle flame.
- `Sparkle` (sugar sparkle) on T5's icing.

**Element tags:**
- `lead`: the board, the bodies, and the icing of T1-T4.
- `leadTop`: T5's icing, the candles and the flames.

BandTests reports both (View.samples takes any Element value; View.luau:39-42).

**Parts:** about 102, plus 1 bulb.

### 7b. Sweet Dispenser (E)

**Placement:** angle 98 (clear of the E nameplate at 90), ring 118, on the plateau. It is 22 wide and 44 tall (band 72-116).

**Parts, bottom to top:**
- **Feet:** 4 × (4×2×4) `choc` at ±8 along, ±6 across.
- **Cabinet:** 20×12×16 `caramel` (band 74-86).
- **Front panel:** 14×8×1 `icing`.
- **Coin dial:** 6×6×1 `pop` with a 2×2×2 `choc` knob.
- **Chute:** an 8×2×4 `choc` tray reaching toward the pit.
- **Cage:**
  - a base ring 22×2×18 `choc` (band 86-88);
  - 4 corner posts 2×16×2 `icing`;
  - a top ring 22×2×18 `choc` (band 104-106).
- **Candy pile:** 13 cubes of 4 in `pop`, `vanilla` and one `lemon`, stepped 4-3-2-1 toward the pit.
- **Stepped dome:** 18×2×14, 12×2×10, 6×2×6 `icingWarm` (band 106-112).
- **Knob:** 4×4×4 `pop` (band 112-116).

**No glass (bible missing item 11):** the open cage shows the candy, with no transparency on phones.

**Light** inside the pile: range 30, brightness 0.6, (225, 235, 255).

**Emitter `Sweets`:** candy squares popping from the chute and falling into the tray (rate 0.7, gravity -40).

**Seen:**
- from the top floor, its top 16 studs (7.8 × 10.6 deg);
- from the middle floor, the whole of it (19.8 deg tall);
- from the bottom floor, raised.

**The trap zone:** the dome is stepped, so there is no flat bar at 109-115.

**Parts:** about 35, Element `hero`.

### 7c. Checker Lollies (W)

**Placement:** angle 280 (clear of the W nameplate at 270), on the plateau. Three lollipops. Each head is 4-stud cubes in a `pop` / `icing` checker with its corner cells left out (a stepped disc). Each stick is 4×4 in 4-stud stripes of `icing` and `pop`, on a cookie base of 8×2×8 `biscuit`.

| Pop | Along | Ring | Stick | Head (cells) | Head band | Turn | From the top floor |
|---|---|---|---|---|---|---|---|
| L1 | 0 | 116 | 24 (band 74-98) | 5×5 − 4 = 21 cells, 20 wide | 96-116 | 0 | 17 of 20 studs (7.7 × 9.1 deg) |
| L2 | -17 | 108 | 20 | 4×4 − 4 = 12, 16 wide | 92-108 | -12 | half |
| L3 | +20 | 126 | 12 | 12, 16 wide | 84-100 | +10 | a sliver; whole from the middle floor |

Each head is overlapped by 2 studs at its stick's top.

**Light:** inside L1's head: range 30, brightness 0.6, (230, 238, 255).

**Parts:** about 61, Element `hero`. The heads are vertical discs, so there is no flat bar.

### 7d. Chocolate Fountain (NW)

**Placement:** angle 330 (the middle of side 22), ring 110, on the plateau. It is 28 wide and 44 tall (band 72-116).

**Parts:**
- **Bowl:** 28×4×28 with walls 2 thick in `vanilla`. The front wall stands on the plateau's lip (ring 96) and is open for 8 studs (the spout). Inside: a 24×1×24 `milkChoc` surface.
- **Column:** 6×31×6 `vanilla`, with a caramel 8×2×8 band under each tray.
- **Middle tray:** 20 square, band 90-93 (`vanilla` rim, `choc` top).
- **Top tray:** 14 square, band 104-107 (13-16 under the ceiling: not in the trap zone).
- **Finial:** 8×3×8 and 4×3×4 `vanilla`, then a 4×3×4 `pop` top (band 107-116).
- **Curtains:** `choc` sheets, 1 thick, on the pit side from each tray's front edge down to the one below. They are 10×11 and 14×14.
- **Fall 1:** pours from the spout over the lip, down the cake wall into basin 1 (section 8).

**Light:** inside the column: range 30, brightness 0.6, (255, 214, 160).

**Emitter `Drops`:** on an unseen plate under the top tray.

**Seen:**
- from the top floor, the top tray, a curtain and the finial (8 × 14.8 deg);
- from the middle floor, the whole of it.

**Parts:** about 17, plus fall 1's 18. Element `hero` (trays, column) and `flow` (curtains).

---

## 8. Flow: three chocolate falls and four candy-cane pillars

### Falls (bible missing items 6 and "three chocolate falls with basins")

**Where:** at the middle of a side, so the sheet lies flat on the wall:

| Fall | Angle | Source |
|---|---|---|
| 1 | 330 | the fountain's spout |
| 2 | 165 | a `ChocolateBlock` kit clone at ring 101 on the plateau |
| 3 | 60 | a `CocoaMug` at ring 101, with a 4×9×0.5 `choc` overflow strip down its front |

**Each fall, top to bottom:**
1. **Source lip:** a milk-chocolate roll 12×4×3 `milkChoc` over the plateau's white lip (rings 93-96, band 70-74).
2. **Sheet:** ring 93.8-95, band 8-72 (64 tall). A 6-wide `choc` centre strip with two 2-wide `milkChoc` edges, 0.2 proud.
3. **Colour banding:** four `milkChoc` dashes, 2×4×0.4, at bands 60, 46, 32 and 18, alternating ±1 along. It is not Neon, so nothing clips.
4. **Foot foam:** a 14×2×3 `milkChoc` splash plus a 4×2×4 blob.
5. **Basin on the lower terrace:** 22 along × 14 deep × 3 tall, rings 81-95.
   - Walls 2 thick in `biscuit`: front and two sides. The back is the cake wall.
   - Surface: 18×0.5×12 `milkChoc`.
   - Deep middle: 10×0.6×6 `choc`.
   - It never reaches the dig floor: the terrace lip at ring 64 is 17 studs away.
6. **Emitters:**
   - `Drops`: choc to milkChoc squares down the sheet; speed 10-19, so they do not run as even dashes.
   - `Splash`: up and back down with gravity -30 at the foot.

**Models:** `LF_AllowFloat` and `LF_AllowBury`, as Biome02's falls have (Biome02.luau:164-165).

**Seen:**
- from the bottom floor, full height (31.6 × 5.2 deg);
- from the middle floor, the top 15 studs and the source.

**Parts:** about 18 each, plus the source (7).

### Candy-cane pillars (bible missing item: "four full-height candy-cane pillars")

**Where:** four canes standing on the lower terrace at ring 86: 46 (crook bends anticlockwise), 128, 256 and 306 (clockwise). The gaps between them are 82, 128, 50 and 100 degrees. Each crook bends away from its nearest landmark.

**Each cane:**
- **Foot:** a cookie of two crossed 10×2×6 `biscuit` slabs (band 8-10).
- **Stem:** 4×4, from band 8 to 104, in 24 stripes 4 tall, alternating `vanilla` and `choc`. These are the stripes without pink: chocolate on vanilla is a value contrast, not a saturated one.
- **Crook:** 4-deep blocks, alternating colours. The fourth block touches the ceiling, so the cane hooks it (bible: "candy canes hanging like hooks"). The crook is 14 wide and 18 tall.

| Crook block | Along (× curl) | Band | Width |
|---|---|---|---|
| 1 | 0 | 104-108 | 4 |
| 2 | 1 | 108-112 | 4 |
| 3 | 3 | 112-116 | 4 |
| 4 (apex) | 6 | 116-120 | 6 |
| 5 | 9 | 112-116 | 4 |
| 6 | 10 | 108-112 | 4 |
| 7 | 10 | 104-108 | 4 |
| tip | 10 | 102-104 | 2 × 2 |

**Why a crook:** the crook bends along the ring, so the pit centre sees the J in profile, not end-on. From the top floor it is 10.7 deg tall: a first-sight frame piece in every view.

**Parts:** 34 each, 136 in all, Element `pillar`.

---

## 9. Ceiling pieces and floating pieces (bible missing item 6)

**Icing pours** (`icingWarm`). There are three, clustered, flush with the ceiling (visibly attached):

| Pour | Angle | Ring | Drips | Drip bottoms |
|---|---|---|---|---|
| A | 24 | 78 | 5 | 6-14 under the ceiling |
| B | 150 | 80 | 3 | 8-14 under |
| C | 246 | 78 | 5 | 6-14 under |

**Each pour:**
- **Blob:** two crossed slabs (20×2×14 and 14×2×20), 0-2 under the ceiling, plus a 10×2×10 lump 2-4 under.
- **Drips** are `{along, toward the pit, width, length}`:
  - A: {-7, 4, 2, 8}, {-3, 6, 4, 12}, {2, 5, 2, 6}, {6, 3, 4, 14}, {8, -2, 2, 10}
  - B: {-5, 4, 4, 12}, {1, 6, 2, 8}, {6, 3, 4, 14}
  - C: A mirrored
- A 4-wide drip ends in a 2×2×2 tip.

**Clearances:**
- The drips sit at rings 72-76, inside the 64-90 first-sight zone.
- Pour C is 36 degrees (49 studs) from the lead's candles.
- Pour A is 7 degrees clear of the landing's posts.
- Element `hanging` on the drips.

**Parts:** about 28.

**Sprinkles.** An unseen 16×1×12 plate hangs 5 under each pour, with two emitters each (lemon to apricot, sky to icingWarm): 6 emitters.

**Cotton candy** (`CottonCloud` kit, `floss` / `flossLight`): one cluster of three over the Dispenser Yard. Each is `{angle, ring, bottom band, yaw, scale}`:
- {62, 84, 104, 20, 1.1}
- {71, 90, 108, 200, 0.8}
- {54, 94, 100, 110, 0.7}

They top out at band 117 or lower. The clouds are stepped blobs, not bars. `LF_AllowFloat`.

**Balloon sweets** (`BalloonSweet` kit: a candy-blue wrapped sweet on a string under a stepped balloon; the generator recolours the balloon). There are two clusters of three over the empty ground. Each is `{angle, ring, bottom band, yaw, balloon}`:
- {26, 78, 70, 0, lemon}, {34, 84, 76, 40, sky}, {20, 86, 66, 300, apricot}
- {136, 78, 72, 20, apricot}, {144, 84, 66, 200, lemon}, {140, 88, 78, 90, sky}

They top out at band 100 or lower:
- From the top floor they stay hidden under the sightline, so they add nothing to the first sight.
- From the middle floor they hang at eye level (11.8 deg tall).

**Far silhouettes.** These are on the backdrop at ring 160, 1 stud thick, 0.1 proud, in `back5`. They stand in front of `back3` and `back4` (Oklab 0.17 and 0.10 apart) and top out under the `back5` band.

| Kind | Angles (base width) | Steps (tall, width × 0.7 each) | Top |
|---|---|---|---|
| Wafer stack | 18 (16), 136 (14), 168 (12), 232 (18) | 12, 10, 8 | band 102 |
| Cake | 34 (20), 152 (22), 244 (20) | 14, 10 | band 96 |

They come in three groups (NE, SE-S, SW). None is within 15 degrees of a hero.

---

## 10. The prop kit (ReplicatedStorage.WorldKit.WaferCliffs)

**Conventions:**
- Round sweets are stepped: each tier is two crossed slabs (w × (d−2) and (w−2) × d), the trick of Biome01.luau:281-282.
- Discs are a cell grid without corners, or three crossed slabs. Balloons and clouds are three or four offset boxes.
- Sizes are on the 2-stud grid. The exceptions are details of 1 stud or less: sprinkles, chips, strings.

| Model | Footprint (along × across) | Height | Parts | Colours |
|---|---|---|---|---|
| Gumdrop | 8 × 8 | 7 | 5 | sky, skyLight |
| GumdropApricot | 8 × 8 | 7 | 5 | apricot, apricotLight |
| GumdropTrio | 16 × 14 | 4 | 9 | lemon, apricot, sky (+ lights) |
| LollipopTree | 10 × 4 | 18 | 9 | biscuit, vanilla/caramel stick, sky head, icingWarm swirls |
| CandyCanePost | 5 × 2 | 12 | 7 | vanilla, choc |
| WaferFence | 10 × 3 | 6 | 3 (+2 textures) | cliff with the soft tile, vanilla filling |
| SprinklePatch | 8 × 6 | 1.2 | 6 | icingWarm, lemon, apricot, sky, choc |
| CookieStones | 20 × 7 | 1.6 | 9 | biscuit, choc chips |
| MacaroonStack | 6 × 6 | 15 | 15 | apricot, sky, lemon shells, vanilla filling |
| RockCandy | 6 × 4 | 8 | 5 | biscuit, pop, popLight, oreNeon glint |
| Cupcake | 10 × 10 | 15 | 8 | caramel wrapper, biscuit top, icingWarm swirl, lemon drop |
| ChocolateBlock | 12 × 8 | 3.4 | 7 | choc bar, choc/milkChoc squares |
| CocoaMug | 12 × 10 | 10.4 | 7 | vanilla, caramel rim, milkChoc cocoa |
| CottonCloud | 14 × 12 | 12 | 4 | floss, flossLight |
| BalloonSweet | 8 × 6 | 22 | 8 | pop sweet, vanilla twists, choc string, balloon (recoloured) |

**Story groups.** Every group has an odd count (3 or 5). Items are `{model, along, outward, yaw, scale}`; outward is away from the pit. Overlap-checked with rotated boxes shrunk by 0.25, as `propOverlaps` does (`groups2.py`, `world.py`: 0 overlaps).

| Group | Items |
|---|---|
| GumdropGarden (5) | Gumdrop (-11, 5, 0, 1.2), GumdropApricot (8, 6, 0, 1), GumdropTrio (1, -7, 0, 1), LollipopTree (-1, 11, 180, 1), SprinklePatch (-12, -6, 90, 1) |
| LollyGrove (3) | LollipopTree (-7, 5, 180, 1.2), LollipopTree (7, 2, 180, 0.9), GumdropTrio (0, -7, 0, 0.8) |
| CupcakeCorner (5) | Cupcake (-8, 1, 0, 1.2), Cupcake (6, -3, 0, 0.9), MacaroonStack (2, 7, 0, 1), SprinklePatch (-6, -9, 0, 1), CandyCanePost (10, -8, 180, 1) |
| LipFence (3) | WaferFence (-10, 0, 180, 1), WaferFence (6, 0, 180, 1), CandyCanePost (-2, 0, 180, 1) |
| DoorStep (3) | RockCandy (-6, 2, 0, 1), CookieStones (2, -4, 0, 0.8), GumdropTrio (6, 4, 180, 0.6) |
| CocoaPatch (3) | ChocolateBlock (-4, 2, 0, 0.7), CookieStones (3, -5, 0, 0.7), MacaroonStack (5, 3, 0, 1) |
| PlateauDecor (3) | Cupcake (-10, 0, 0, 1.6), MacaroonStack (4, -3, 0, 1.4), LollipopTree (5, 9, 180, 1.4) |

**Placements.** There are 10, holding 34 kit models and about 300 parts. Each is `{group, angle, ring, terrace}`. The resulting rings were Computed, and no item comes nearer the pit's axis than 66.

| Placement | Rings |
|---|---|
| GumdropGarden 86, 80, 1 | 66-93 |
| LollyGrove 106, 82, 1 | |
| PlateauDecor 76, 108, 2 | 100-120 |
| LipFence 174, 69, 1 | 67.5-70.5: the T1 lip, eye height in the bottom close view at S |
| CupcakeCorner 247, 79, 1 | |
| PlateauDecor 186, 108, 2 | |
| LollyGrove 268, 82, 1 | |
| DoorStep 292, 84, 1 | |
| PlateauDecor 298, 108, 2 | |
| CocoaPatch 316, 74, 1 | |

**Clearances:** every T1 group is at least 1.3 studs from the lead, the basins, the pillar feet and the door ledges.

**Plateau decor tops out at band 97 or lower:**
- It stays hidden from the top floor, so the first sight stays clean.
- It is seen whole from the middle floor.

**The close view (lesson 13).** The bottom close shot at S (8 studs from the wall, eye at band 8.5) frames three things:
- the white lip;
- the LipFence at eye height (band 8-14);
- basin 2 and fall 2 on the left, with the lead's board corner on the right.

---

## 11. Particles (16 emitters; the cap is 40)

| Emitter | Host | Rate | Lifetime | Speed | Size (envelope) | Other |
|---|---|---|---|---|---|---|
| Drops ×3 (falls) | unseen plate at each sheet's top | 6 | height ÷ mean speed | 10-19 | 0.8→0.5 (±0.25) | spread 4, spin 30, choc→milkChoc, square texture |
| Splash ×3 | each fall's foot foam | 5 | 0.6-1.1 | 4-9 | 0.7→0.3 (±0.2) | spread 55, accel (0, -30, 0), spin 180 |
| Drops (fountain) | unseen plate under the top tray | 4 | 0.9 | 10-16 | 0.7→0.4 (±0.2) | |
| Sweets | dispenser chute, face Back (toward the pit) | 0.7 | 0.7-1.0 | 4-7 | 1.2 (±0.3) | accel (0, -40, 0), spin 200, pop→lemon |
| Embers | lead's middle flame, Top | 3 | 0.8-1.4 | 1.5-3 | 0.4→0.1 (±0.1) | accel (0, 1, 0), emission 1, flame→icing |
| Sparkle | lead's T5 icing, Top | 2 | 1.5-3 | 0.3-0.8 | 0.5→0.15 (±0.15) | sparkle texture, emission 1, icing→popLight |
| Sprinkles ×6 | 2 per pour plate, Bottom | 3 | 9-13 | 1.5-3.5 | 0.7→0.4 (±0.25) | accel (0.4, -0.7, 0.2), spin 120, spread 30 |

Every emitter has random rotation (0-360, already in Biome.emitter) and a speed range. The size **envelope** needs the small BiomeBuild change in section 15.4. Without it, sizes only ramp over a particle's life.

---

## 12. Ambience preset (BiomeAmbience.presets.WaferCliffs)

This starts from the vault's "Bright cartoon" and follows the underground rule:
- GlobalShadows off, ClockTime 12 at latitude 23.5.
- A high warm ambient carries the cream walls.

There is a little more bloom than Blossom Valley: threshold 1.0, against its 1.1. Under that threshold only the sunlit icing tops and the Neon flames bloom. The cream walls' sides are lit by ambient alone and stay under the threshold.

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

**Order:** BiomeAmbience.luau:17 becomes `{ "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs" }`. Add `"GlowCircuit"` with biome 4. Then run `Dev.run("ambienceInstall")`.

---

## 13. Budget estimate

| Section | Parts (est.) |
|---|---|
| Shell (slab, trim + 3 plates, cliffs 1-2, caps 1-2, backdrop) | 414 |
| Landing (framework) | 25 |
| Cake layers | 72 |
| Wall drips (4 rows) | 220 |
| Layer Cake Tower | 102 |
| Sweet Dispenser | 35 |
| Checker Lollies | 61 |
| Chocolate Fountain + fall 1 | 35 |
| Falls 2 and 3 + sources | 52 |
| Candy-cane pillars | 136 |
| Alcoves (8, with jambs) + 12 spots | 52 |
| Story groups (10 placements, 34 models) | 300 |
| Far silhouettes | 18 |
| Pours + sprinkle plates | 31 |
| Clouds + balloons | 60 |
| Light bulbs | 4 |
| **Total parts** | **≈ 1,620** |

**Instances** ≈ parts + about 205 textures + 16 emitters + 5 PointLights + about 95 models and folders + 10 GUI objects ≈ **1,950**.

**Against the caps:** instances 10,000 (about 20% used); lights 12 (5 used); shadow lights 3 (0 used); emitters 40 (16 used).

| Biome | Parts | Instances |
|---|---|---|
| Blossom Valley | 1,865 | 2,304 |
| Crystal Falls | 2,465 | 3,006 |
| Wafer Cliffs (est.) | ≈ 1,620 | ≈ 1,950 |

**Cost notes:**
- There is no transparency and no MeshPart.
- Every decor part is non-colliding (Kit.box's default). Players never reach the terraces; the pit boundary panels stop them.
- There is headroom to add groups if the blind review finds the places sparse.

---

## 14. WorldConfig: the B03 section (insert after B02's end at WorldConfig.luau:1558, before `Config.square` at 1560)

Also change `Config.BuiltBiomes = 2` (WorldConfig.luau:960) to 3 when B03 is built (to 4 with B04). That rebuilds the rail and ruler to band -400 with `Dev.run("shared")`.

```lua
-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 3: WAFER CLIFFS (BIOME_BIBLE.md; palette from BiomePalette[3]). A bakery canyon: a tall wall of stacked wafer and
-- cake layers close to the pit, icing dripping off every layer, chocolate running down; the Layer Cake Tower stands in
-- front of it and three sweet machines stand on the cake's flat top. Vertical stacks; round sweets are stepped blocks
-- (two crossed slabs per tier). Cream, caramel and chocolate; candy blue only on the heroes, the animal spots and the
-- sweets (rewards); the hero carries the only pure white and the only flames.
-- Changed against the bible's cross-section (research/phase3/b03_wafer_cliffs_spec_v001.md): the plateau is at +72, not
-- +92, so it has 48 studs under the ceiling and the three smaller landmarks (36 to 44 studs, not 50 to 60) stand on it
-- and reach into the top floor's first sight; the cake wall is 64 studs, still the tallest and closest wall of biomes
-- 1 to 4. The ceiling is sponge with three icing pours, not white all over (the hero is the lightest thing in view).
-- The backdrop runs caramel at the top (behind the first sight) to cream at its foot. Things that stand against the
-- cake wall are at multiples of 15 degrees or use BiomeBuild.onWall.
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
	trim = { { 2, "choc" }, { 4, "cliff", tile = true }, { 2, "icingWarm" } }, -- a cake's edge: chocolate, wafer, icing (no Neon in a bright biome)
	nameSides = { 6, 12, 18 },
	colors = {
		ceiling = Color3.fromRGB(217, 174, 120), -- sponge, L 0.78: a step darker than the wafer wall (0.87), with the soft tile
		plate = Color3.fromRGB(255, 248, 238), -- light plates (Crystal Falls' dark plate rendered black)
		plateText = Color3.fromRGB(99, 68, 52),
		icing = Color3.fromRGB(255, 255, 255), -- the hero's icing only: the lightest thing in the biome
		icingWarm = Color3.fromRGB(252, 242, 230), -- every other icing: wall drips, ceiling pours, the trim, sprinkle patches
		vanilla = Color3.fromRGB(251, 241, 223), -- candy canes' cream, mugs, trays, sweet wrappers' twists
		choc = Color3.fromRGB(99, 68, 52), -- L 0.417, luminance 0.070 (the near-black line), 0.15 under the dig floor
		milkChoc = Color3.fromRGB(140, 96, 70), -- the falls' edges, dashes and foam, basin surfaces
		caramel = Color3.fromRGB(190, 128, 72),
		biscuit = Color3.fromRGB(212, 160, 102), -- cookies, door frames, cane feet, lolly bases
		lemon = Color3.fromRGB(240, 216, 120), -- small accents only: it sits 0.05 from the wall in Oklab
		lemonLight = Color3.fromRGB(250, 236, 176),
		apricot = Color3.fromRGB(242, 168, 104),
		apricotLight = Color3.fromRGB(250, 206, 166),
		sky = Color3.fromRGB(169, 198, 240), -- pale blue sweets (not the candy blue, which stays on the heroes)
		skyLight = Color3.fromRGB(208, 224, 248),
		popLight = Color3.fromRGB(141, 184, 255), -- rock candy beside an animal spot (it hints at the ore)
		floss = Color3.fromRGB(196, 220, 248), -- cotton candy
		flossLight = Color3.fromRGB(220, 233, 251),
		flame = Color3.fromRGB(255, 194, 51), -- the intended flame: particles and the lead's light only, never a part
		flameNeon = Color3.new(0.58, 0.4412, 0.116), -- flame x 0.58 as a Neon part: rendered #FFB900 (Star Side's chart row, close view)
		recess = Color3.fromRGB(99, 68, 52), -- the inside of the cake behind every door and alcove
	},
	-- The prop kit (ReplicatedStorage.WorldKit.WaferCliffs). Round sweets are stepped: two crossed slabs per tier.
	kit = {
		Gumdrop = { -- 8 across, 7 tall
			{ "Drop", 8, 3, 6, 0, 0, 0, "sky" }, { "Drop", 6, 3, 8, 0, 0, 0, "sky" },
			{ "Drop", 6, 2, 4, 0, 3, 0, "sky" }, { "Drop", 4, 2, 6, 0, 3, 0, "sky" }, { "Sugar", 2, 2, 2, 0, 5, 0, "skyLight" },
		},
		GumdropApricot = {
			{ "Drop", 8, 3, 6, 0, 0, 0, "apricot" }, { "Drop", 6, 3, 8, 0, 0, 0, "apricot" },
			{ "Drop", 6, 2, 4, 0, 3, 0, "apricot" }, { "Drop", 4, 2, 6, 0, 3, 0, "apricot" }, { "Sugar", 2, 2, 2, 0, 5, 0, "apricotLight" },
		},
		GumdropTrio = { -- three small gumdrops, 16 x 14, 4 tall
			{ "Drop", 6, 2, 4, -5, 0, -3, "lemon" }, { "Drop", 4, 2, 6, -5, 0, -3, "lemon" }, { "Sugar", 2, 2, 2, -5, 2, -3, "lemonLight" },
			{ "Drop", 6, 2, 4, 5, 0, -3, "apricot" }, { "Drop", 4, 2, 6, 5, 0, -3, "apricot" }, { "Sugar", 2, 2, 2, 5, 2, -3, "apricotLight" },
			{ "Drop", 6, 2, 4, 0, 0, 5, "sky" }, { "Drop", 4, 2, 6, 0, 0, 5, "sky" }, { "Sugar", 2, 2, 2, 0, 2, 5, "skyLight" },
		},
		LollipopTree = { -- 18 tall: a striped stick, a stepped round head 10 across facing front and back, two icing swirls
			{ "Base", 4, 1, 4, 0, 0, 0, "biscuit" },
			{ "Stick", 2, 4, 2, 0, 1, 0, "vanilla" }, { "Stick", 2, 4, 2, 0, 5, 0, "caramel" }, { "Stick", 2, 2, 2, 0, 9, 0, "vanilla" },
			{ "Head", 10, 6, 2, 0, 10, 0, "sky" }, { "Head", 6, 10, 2, 0, 8, 0, "sky" }, { "Head", 8, 8, 2, 0, 9, 0, "sky" },
			{ "Swirl", 2, 2, 2.4, 2, 14, 0, "icingWarm" }, { "Swirl", 2, 2, 2.4, -2, 11, 0, "icingWarm" },
		},
		CandyCanePost = { -- 12 tall, chocolate and vanilla stripes, a hook at the top
			{ "Stem", 2, 2, 2, 0, 0, 0, "vanilla" }, { "Stem", 2, 2, 2, 0, 2, 0, "choc" }, { "Stem", 2, 2, 2, 0, 4, 0, "vanilla" },
			{ "Stem", 2, 2, 2, 0, 6, 0, "choc" }, { "Stem", 2, 2, 2, 0, 8, 0, "vanilla" },
			{ "Hook", 4, 2, 2, 1, 10, 0, "choc" }, { "Hook", 2, 2, 2, 3, 8, 0, "vanilla" },
		},
		WaferFence = { -- a standing wafer biscuit, 10 long, 6 tall: two wafer sheets with our tile and a cream filling
			{ "Wafer", 10, 6, 1, 0, 0, -1, "cliff", { tile = "soft", faces = { "Front" } } },
			{ "Cream", 10, 5, 1, 0, 0.5, 0, "vanilla" },
			{ "Wafer", 10, 6, 1, 0, 0, 1, "cliff", { tile = "soft", faces = { "Back" } } },
		},
		SprinklePatch = { -- a puddle of icing with chunky sprinkles, 8 x 6
			{ "Icing", 6, 0.6, 6, 0, 0, 0, "icingWarm" }, { "Icing", 8, 0.4, 4, 0, 0, 0, "icingWarm" },
			{ "Sprinkle", 2, 0.6, 1, -1.5, 0.6, -1, "lemon" }, { "Sprinkle", 1, 0.6, 2, 1.5, 0.6, -1.5, "apricot" },
			{ "Sprinkle", 2, 0.6, 1, 1, 0.6, 1.5, "sky" }, { "Sprinkle", 1, 0.6, 2, -2, 0.6, 1.5, "choc" },
		},
		CookieStones = { -- three cookies to step on, 20 x 7
			{ "Cookie", 6, 1, 4, -7, 0, 1, "biscuit" }, { "Cookie", 4, 1, 6, -7, 0, 1, "biscuit" }, { "Chip", 1, 0.6, 1, -6, 1, 0, "choc" },
			{ "Cookie", 6, 1, 4, 0, 0, -1, "biscuit" }, { "Cookie", 4, 1, 6, 0, 0, -1, "biscuit" }, { "Chip", 1, 0.6, 1, 1, 1, -2, "choc" },
			{ "Cookie", 6, 1, 4, 7, 0, 0.5, "biscuit" }, { "Cookie", 4, 1, 6, 7, 0, 0.5, "biscuit" }, { "Chip", 1, 0.6, 1, 6, 1, 1, "choc" },
		},
		MacaroonStack = { -- three macaroons, 6 across, 15 tall; the filling's corners show between the crossed shells
			{ "Shell", 6, 2, 4, 0, 0, 0, "apricot" }, { "Shell", 4, 2, 6, 0, 0, 0, "apricot" }, { "Filling", 6, 1, 6, 0, 2, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 3, 0, "apricot" }, { "Shell", 4, 2, 6, 0, 3, 0, "apricot" },
			{ "Shell", 6, 2, 4, 0, 5, 0, "sky" }, { "Shell", 4, 2, 6, 0, 5, 0, "sky" }, { "Filling", 6, 1, 6, 0, 7, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 8, 0, "sky" }, { "Shell", 4, 2, 6, 0, 8, 0, "sky" },
			{ "Shell", 6, 2, 4, 0, 10, 0, "lemon" }, { "Shell", 4, 2, 6, 0, 10, 0, "lemon" }, { "Filling", 6, 1, 6, 0, 12, 0, "vanilla" },
			{ "Shell", 6, 2, 4, 0, 13, 0, "lemon" }, { "Shell", 4, 2, 6, 0, 13, 0, "lemon" },
		},
		RockCandy = { -- blue rock candy on a biscuit, the ore's look; only beside an animal spot (a reward hint), 8 tall
			{ "Base", 6, 1, 4, 0, 0, 0, "biscuit" },
			{ "Crystal", 2, 6, 2, 0, 1, 0, "pop", { rot = { 0, 45, 0 } } }, { "Crystal", 2, 4, 2, 2, 1, 0.6, "popLight", { rot = { 0, 45, 0 } } },
			{ "Crystal", 2, 3, 2, -2, 1, -0.6, "popLight", { rot = { 0, 45, 0 } } },
			{ "Glint", 1, 1, 1, 0, 7, 0, "oreNeon", { neon = true, rot = { 0, 45, 0 } } },
		},
		Cupcake = { -- 10 across, 15 tall: a ribbed caramel wrapper, a biscuit top, a stepped icing swirl, a lemon drop
			{ "Wrapper", 8, 5, 6, 0, 0, 0, "caramel" }, { "Wrapper", 6, 5, 8, 0, 0, 0, "caramel" },
			{ "Cake", 10, 2, 8, 0, 5, 0, "biscuit" }, { "Cake", 8, 2, 10, 0, 5, 0, "biscuit" },
			{ "Icing", 8, 2, 8, 0, 7, 0, "icingWarm" }, { "Icing", 6, 2, 6, 0, 9, 0, "icingWarm" }, { "Icing", 4, 2, 4, 0, 11, 0, "icingWarm" },
			{ "Drop", 2, 2, 2, 0, 13, 0, "lemon" },
		},
		ChocolateBlock = { -- a chunk of a plain chocolate bar (no brand), 12 x 8, 3.4 tall: six squares in two browns
			{ "Bar", 12, 2, 8, 0, 0, 0, "choc" },
			{ "Square", 3.6, 1.4, 3.6, -4, 2, -2, "milkChoc" }, { "Square", 3.6, 1.4, 3.6, 0, 2, -2, "choc" }, { "Square", 3.6, 1.4, 3.6, 4, 2, -2, "milkChoc" },
			{ "Square", 3.6, 1.4, 3.6, -4, 2, 2, "choc" }, { "Square", 3.6, 1.4, 3.6, 0, 2, 2, "milkChoc" }, { "Square", 3.6, 1.4, 3.6, 4, 2, 2, "choc" },
		},
		CocoaMug = { -- a vanilla mug of cocoa, 12 x 10, 10.4 tall; fall 3 overflows its front rim
			{ "Mug", 10, 9, 8, 0, 0, 0, "vanilla" }, { "Mug", 8, 9, 10, 0, 0, 0, "vanilla" },
			{ "Rim", 10, 1, 8, 0, 9, 0, "caramel" }, { "Rim", 8, 1, 10, 0, 9, 0, "caramel" }, { "Cocoa", 6, 1, 6, 0, 9.4, 0, "milkChoc" },
			{ "Handle", 2, 6, 2, 6, 2, 0, "vanilla" }, { "Handle", 2, 2, 2, 5, 7, 0, "vanilla" },
		},
		CottonCloud = { -- cotton candy, 14 x 12, 12 tall
			{ "Floss", 14, 6, 10, 0, 0, 0, "floss" }, { "Floss", 10, 4, 12, 2, 4, 1, "floss" },
			{ "Floss", 8, 4, 8, -3, 6, -1, "flossLight" }, { "Floss", 6, 2, 6, 1, 10, 1, "flossLight" },
		},
		BalloonSweet = { -- a wrapped sweet on a balloon, 22 tall; floating() recolours the parts named Balloon and Knot
			{ "Twist", 2, 3, 2, -3, 0, 0, "vanilla" }, { "Sweet", 4, 3, 4, 0, 0, 0, "pop" }, { "Twist", 2, 3, 2, 3, 0, 0, "vanilla" },
			{ "String", 0.4, 10, 0.4, 0, 3, 0, "choc" }, { "Knot", 2, 1, 2, 0, 13, 0, "lemon" },
			{ "Balloon", 6, 8, 4, 0, 14, 0, "lemon" }, { "Balloon", 4, 8, 6, 0, 14, 0, "lemon" }, { "Balloon", 6, 6, 6, 0, 15, 0, "lemon" },
		},
	},
	-- The cake wall (the wafer cliff on ring 96): three filling layers laid one stud proud of the wafer, and drips under the
	-- plateau's icing and under every layer.
	layers = { { 20, 4, "choc" }, { 36, 4, "caramel" }, { 52, 4, "choc" } }, -- { bottom above the band's bottom, height, colour }
	layerProud = 1,
	drips = { -- { hangs from (above the band's bottom), colour, drips per side, on every nth side, lengths in turn }
		{ from = 68, color = "icingWarm", perSide = 5, every = 1, lengths = { 3, 6, 2, 8, 4, 5, 2, 7 } }, -- under the plateau's icing
		{ from = 52, color = "choc", perSide = 3, every = 2, lengths = { 2, 5, 3, 6 } },
		{ from = 36, color = "caramel", perSide = 3, every = 3, lengths = { 2, 4, 3 } },
		{ from = 20, color = "choc", perSide = 3, every = 2, lengths = { 2, 5, 3, 4 } },
	},
	drip = { width = 2, wide = 4, wideEvery = 4, depth = 1, tip = Vector3.new(2, 2, 1), jitter = 1 }, -- every fourth drip is 4 wide with a tip
	dripClear = { fall = 8, alcove = 7, lead = { 190, 230 } }, -- no drips this many studs either side of a fall's or an alcove's middle, nor behind the lead
	-- The lead landmark: the Layer Cake Tower, five iced tiers on a chocolate board in front of the cake wall, three striped
	-- candles with Neon flames 1 to 8 studs under the ceiling (the first sight). Oblong along the ring: the lower terrace
	-- is 32 deep.
	lead = {
		angle = 210, ring = 80, terrace = 1, -- 210 is the middle of a side: the cake wall behind it is flat for 12.6 studs either side
		board = { width = 66, front = 65, back = 87, height = 2 },
		tiers = { -- { width along the ring, front ring, back ring, body height, body colour, icing colour }
			{ 64, 66, 88, 20, "pop", "icing" },
			{ 54, 68, 90, 18, "icing", "pop" },
			{ 44, 70, 92, 18, "pop", "icing" },
			{ 34, 72, 94, 16, "icing", "pop" },
			{ 24, 74, 94, 14, "pop", "icing" }, -- backs stay 0.5 studs or more off the wall's 24-gon and the layers' faces
		},
		icing = 2, -- each tier's icing slab: this thick, one stud wider than the body at both sides and the front, one short of its back
		drips = { 6, 3, 8, 4, 7, 2, 5 }, -- drip lengths down a tier's front, in turn (cut to the tier's height minus 2)
		dripEvery = 5, dripWidth = 2, sideDrips = 2,
		dot = Vector3.new(2, 2, 0.5), dotEvery = 8, -- candy-blue dots across the white tiers' fronts, half-way up
		candles = { { -8, 6 }, { 0, 8 }, { 8, 6 } }, -- { studs along, height }; 6 x 6, in 2-stud bands from the bottom: icing, pop, ...
		candle = 6, candleBand = 2, candleRing = 79,
		flame = { Vector3.new(4, 3, 4), Vector3.new(2, 2, 2) }, -- a stepped flame on every candle, both parts Neon flameNeon
		light = { range = 40, brightness = 1, color = Color3.fromRGB(255, 196, 120) }, -- inside the middle flame
		embers = { rate = 3, lifetime = { 0.8, 1.4 }, speed = { 1.5, 3 }, size = { 0.4, 0.1 }, envelope = 0.1, transparency = { 0, 0.3 }, fade = 0.1, spread = 20, accel = Vector3.new(0, 1, 0), spin = 90, emission = 1 },
		sparkle = { rate = 2, lifetime = { 1.5, 3 }, speed = { 0.3, 0.8 }, size = { 0.5, 0.15 }, envelope = 0.15, transparency = { 0, 0.3 }, fade = 0.2, spread = 70, accel = Vector3.new(0, 0.3, 0), spin = 90, emission = 1 },
	},
	-- The three smaller landmarks stand on the plateau, one per quarter; their tops (band 116) show in the top floor's first sight.
	dispenser = { -- the Sweet Dispenser: a caramel cabinet, an open cage piled with blue and cream candy, a stepped dome, a knob (no glass)
		angle = 98, ring = 118,
		foot = Vector3.new(4, 2, 4), footAt = Vector2.new(8, 6), -- four feet, this far along and across from the middle
		cabinet = Vector3.new(20, 12, 16), panel = Vector3.new(14, 8, 1), dial = Vector3.new(6, 6, 1), dialKnob = Vector3.new(2, 2, 2),
		chute = Vector3.new(8, 2, 4), -- the tray the sweets drop into, sticking out towards the pit
		cageRing = Vector3.new(22, 2, 18), post = 2, cageHeight = 16, -- a base ring, four corner posts, a top ring
		candy = 4, -- the pile: { studs along, bottom above the cage floor, studs towards the pit, colour }
		pile = {
			{ -6, 0, 4, "pop" }, { -2, 0, 4, "vanilla" }, { 2, 0, 4, "pop" }, { 6, 0, 4, "vanilla" },
			{ -6, 0, -2, "vanilla" }, { 0, 0, -2, "pop" }, { 6, 0, -2, "lemon" },
			{ -4, 4, 2, "pop" }, { 0, 4, 2, "vanilla" }, { 4, 4, 2, "pop" },
			{ -2, 8, 0, "vanilla" }, { 2, 8, 0, "pop" }, { 0, 12, -1, "pop" },
		},
		dome = { Vector3.new(18, 2, 14), Vector3.new(12, 2, 10), Vector3.new(6, 2, 6) },
		top = Vector3.new(4, 4, 4),
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(225, 235, 255), at = 22 }, -- inside the pile
		sweets = { rate = 0.7, lifetime = { 0.7, 1 }, speed = { 4, 7 }, size = { 1.2, 1.2 }, envelope = 0.3, transparency = { 0, 0 }, fade = 0.02, spread = 25, accel = Vector3.new(0, -40, 0), spin = 200 },
	},
	lollies = { -- the Checker Lollies: three giant lollipops, heads of 4-stud cubes in a blue and white checker, corners left out
		angle = 280,
		pops = { -- { studs along, ring, stick height, cells across, turn }
			{ 0, 116, 24, 5, 0 }, { -17, 108, 20, 4, -12 }, { 20, 126, 12, 4, 10 },
		},
		cell = 4, stick = 4, stripe = 4, base = Vector3.new(8, 2, 8), sink = 2, -- the head starts this far below the stick's top
		checker = { "pop", "icing" }, stickColors = { "icing", "pop" },
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(230, 238, 255) }, -- inside the tall head
	},
	fountain = { -- the Chocolate Fountain: a bowl on the plateau's lip, a column, two trays; chocolate runs tray to tray and over the cake wall (fall 1)
		angle = 330, ring = 110, -- the middle of a side; the bowl's front wall stands on the lip
		bowl = Vector3.new(28, 4, 28), wall = 2, spout = 8, -- four walls 2 thick; the front one is open for `spout` studs
		column = Vector3.new(6, 31, 6), band = Vector3.new(8, 2, 8), -- a vanilla column with a caramel band under each tray
		trays = { { 20, 18, 3 }, { 14, 32, 3 } }, -- { side, underside above the plateau, thickness }
		finial = { Vector3.new(8, 3, 8), Vector3.new(4, 3, 4), Vector3.new(4, 3, 4) }, -- vanilla, vanilla, candy blue
		curtain = 1, -- chocolate sheets from each tray's front edge to the one below, on the side that faces the pit
		light = { range = 30, brightness = 0.6, color = Color3.fromRGB(255, 214, 160), at = 20 }, -- inside the column
		drops = { rate = 4, lifetime = { 0.9, 0.9 }, speed = { 10, 16 }, size = { 0.7, 0.4 }, envelope = 0.2, transparency = { 0, 0.3 }, fade = 0.05, spread = 4, spin = 30 },
	},
	-- Flow features: four candy canes on the lower terrace, their crooks hooked over the ceiling, one in each gap between
	-- the places (never 90 degrees apart); each crook bends along the ring, away from the nearest landmark.
	pillars = { { angle = 46, ring = 86, curl = -1 }, { angle = 128, ring = 86, curl = 1 }, { angle = 256, ring = 86, curl = 1 }, { angle = 306, ring = 86, curl = 1 } },
	pillar = {
		stem = 4, stripe = 4, top = 104, -- a 4 x 4 stem in 4-stud stripes, vanilla and chocolate, from the terrace up to `top`
		foot = Vector3.new(10, 2, 6), -- a cookie of two crossed slabs at its foot
		crook = { -- 4-deep blocks: { studs along (times curl), bottom above the band's bottom, width along, height }; the fourth touches the ceiling
			{ 0, 104, 4, 4 }, { 1, 108, 4, 4 }, { 3, 112, 4, 4 }, { 6, 116, 6, 4 }, { 9, 112, 4, 4 }, { 10, 108, 4, 4 }, { 10, 104, 4, 4 }, { 10, 102, 2, 2 },
		},
	},
	-- Three chocolate falls down the cake wall into basins on the lower terrace (the first is the Chocolate Fountain's): a
	-- milk-chocolate roll at the plateau's lip, a dark sheet with milk-chocolate edges and dashes, a splash, a basin.
	falls = { { angle = 60, source = "CocoaMug" }, { angle = 165, source = "ChocolateBlock" } }, -- both at the middle of a side
	fall = {
		width = 10, edge = 2, sheet = 1.2, edgeProud = 0.2, -- the sheet stands in front of the layers' faces (ring 95)
		lip = Vector3.new(12, 4, 3), -- the roll over the plateau's lip (the source lip)
		highlights = { { 60, -1 }, { 46, 1 }, { 32, -1 }, { 18, 1 } }, highlight = Vector3.new(2, 4, 0.4), -- { bottom above the band's bottom, studs along }
		foot = Vector3.new(14, 2, 3), footBlob = Vector3.new(4, 2, 4),
		basin = Vector3.new(22, 3, 14), basinWall = 2, basinRing = 88, surface = 0.5, deep = Vector3.new(10, 0.6, 6), deepLift = 0.04,
		sourceRing = 101, overflow = Vector3.new(4, 9, 0.5), -- the source model's middle on the plateau; the mug's overflow strip
		dropPlate = 0.4,
		drops = { rate = 6, lifetime = { 3, 3 }, speed = { 10, 19 }, size = { 0.8, 0.5 }, envelope = 0.25, transparency = { 0, 0.3 }, fade = 0.05, spread = 4, spin = 30 },
		splash = { rate = 5, lifetime = { 0.6, 1.1 }, speed = { 4, 9 }, size = { 0.7, 0.3 }, envelope = 0.2, transparency = { 0, 0.2 }, fade = 0.1, spread = 55, accel = Vector3.new(0, -30, 0), spin = 180 },
	},
	-- Biscuit doors at the cake wall's foot and two rows of alcoves above them; each ledge holds an animal spot.
	alcoves = { -- { angle, height of the ledge's top above the lower terrace }
		{ 40, 1.5 }, { 140, 1.5 }, { 292, 1.5 }, -- doors (seen at eye height from the bottom floor)
		{ 72, 18 }, { 150, 18 }, { 286, 18 }, -- the middle row
		{ 112, 49.5 }, { 316, 49.5 }, -- the high row, just under the middle floor's eye
	},
	alcove = { recess = Vector3.new(8, 8, 0.6), ledge = Vector3.new(10, 1, 3), arch = Vector3.new(12, 2, 2), jamb = Vector3.new(2, 8, 2),
		spot = Vector3.new(3, 0.3, 3), archColor = "biscuit", spotColor = "pop" },
	-- The ceiling: sponge with our tile and three pours of icing, clustered, their drips hanging into the top floor's first
	-- sight (6 to 14 studs down); none within 20 studs of the lead's candles, none over the landing.
	pours = { -- drips: { studs along, studs towards the pit, width, length below the ceiling }
		{ angle = 24, ring = 78, drips = { { -7, 4, 2, 8 }, { -3, 6, 4, 12 }, { 2, 5, 2, 6 }, { 6, 3, 4, 14 }, { 8, -2, 2, 10 } } },
		{ angle = 150, ring = 80, drips = { { -5, 4, 4, 12 }, { 1, 6, 2, 8 }, { 6, 3, 4, 14 } } },
		{ angle = 246, ring = 78, drips = { { 7, 4, 2, 8 }, { 3, 6, 4, 12 }, { -2, 5, 2, 6 }, { -6, 3, 4, 14 }, { -8, -2, 2, 10 } } },
	},
	pour = { blob = { Vector3.new(20, 2, 14), Vector3.new(14, 2, 20) }, lump = Vector3.new(10, 2, 10), tip = Vector3.new(2, 2, 2) },
	sprinkles = { below = 5, plate = Vector3.new(16, 1, 12), -- an unseen plate under each pour, two emitters each
		rate = 3, lifetime = { 9, 13 }, speed = { 1.5, 3.5 }, size = { 0.7, 0.4 }, envelope = 0.25, transparency = { 0, 0.2 }, fade = 0.08, spread = 30,
		accel = Vector3.new(0.4, -0.7, 0.2), spin = 120, pairs = { { "lemon", "apricot" }, { "sky", "icingWarm" } } },
	-- Floating: cotton candy within 20 studs of the ceiling (one cluster over the Dispenser Yard) and wrapped sweets on
	-- balloons over the empty ground. { angle, ring, bottom above the band's bottom, yaw, scale or balloon colour }
	clouds = { { 62, 84, 104, 20, 1.1 }, { 71, 90, 108, 200, 0.8 }, { 54, 94, 100, 110, 0.7 } },
	balloons = {
		{ 26, 78, 70, 0, "lemon" }, { 34, 84, 76, 40, "sky" }, { 20, 86, 66, 300, "apricot" },
		{ 136, 78, 72, 20, "apricot" }, { 144, 84, 66, 200, "lemon" }, { 140, 88, 78, 90, "sky" },
	},
	-- Props on the terraces, as story groups: { kit model, studs along the ring, studs outward, yaw, scale }. Yaw 180 faces the pit.
	groups = {
		GumdropGarden = { { "Gumdrop", -11, 5, 0, 1.2 }, { "GumdropApricot", 8, 6, 0, 1 }, { "GumdropTrio", 1, -7, 0, 1 }, { "LollipopTree", -1, 11, 180, 1 }, { "SprinklePatch", -12, -6, 90, 1 } },
		LollyGrove = { { "LollipopTree", -7, 5, 180, 1.2 }, { "LollipopTree", 7, 2, 180, 0.9 }, { "GumdropTrio", 0, -7, 0, 0.8 } },
		CupcakeCorner = { { "Cupcake", -8, 1, 0, 1.2 }, { "Cupcake", 6, -3, 0, 0.9 }, { "MacaroonStack", 2, 7, 0, 1 }, { "SprinklePatch", -6, -9, 0, 1 }, { "CandyCanePost", 10, -8, 180, 1 } },
		LipFence = { { "WaferFence", -10, 0, 180, 1 }, { "WaferFence", 6, 0, 180, 1 }, { "CandyCanePost", -2, 0, 180, 1 } },
		DoorStep = { { "RockCandy", -6, 2, 0, 1 }, { "CookieStones", 2, -4, 0, 0.8 }, { "GumdropTrio", 6, 4, 180, 0.6 } },
		CocoaPatch = { { "ChocolateBlock", -4, 2, 0, 0.7 }, { "CookieStones", 3, -5, 0, 0.7 }, { "MacaroonStack", 5, 3, 0, 1 } },
		PlateauDecor = { { "Cupcake", -10, 0, 0, 1.6 }, { "MacaroonStack", 4, -3, 0, 1.4 }, { "LollipopTree", 5, 9, 180, 1.4 } },
	},
	-- Where the groups go: { group, angle, ring, terrace }. Five places with empty ground between them; nothing under the
	-- landing (within 12.5 degrees of north on the lower terrace).
	placements = {
		{ "GumdropGarden", 86, 80, 1 }, { "LollyGrove", 106, 82, 1 }, { "PlateauDecor", 76, 108, 2 }, -- Dispenser Yard
		{ "LipFence", 174, 69, 1 }, { "CupcakeCorner", 247, 79, 1 }, { "PlateauDecor", 186, 108, 2 }, -- Cake Court
		{ "LollyGrove", 268, 82, 1 }, { "DoorStep", 292, 84, 1 }, { "PlateauDecor", 298, 108, 2 }, -- Lolly Lawn
		{ "CocoaPatch", 316, 74, 1 }, -- Fountain Steps
	},
	animalSpots = { 30, 146, 260, 298 }, -- four more animal spots on the lower terrace, in the gaps between the places ...
	animalSpotOut = 72, -- ... this far from the pit's axis
	-- Silhouettes on the backdrop, one stud in front, in back5: they top out under the back5 band, in front of back3 and back4.
	far = {
		items = { { 18, 16, "stack" }, { 34, 20, "cake" }, { 136, 14, "stack" }, { 152, 22, "cake" }, { 168, 12, "stack" }, { 232, 18, "stack" }, { 244, 20, "cake" } }, -- { angle, base width, kind }
		stack = { 12, 10, 8 }, cake = { 14, 10 }, shrink = 0.7, thickness = 1, gap = 0.1, color = "back5",
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
```

---

## 15. Biome03.luau: outline and sketches

The skeleton is Biome02's (Biome02.luau:1-575): one table `B3` with `B3.build(cfg)`, returning `(root, markers)`.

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
| `crossed(m, name, w, h, d, cf, look)` | 2 parts | Biome01.luau:281-282 | the stepped-corner convention: one box w × h × d and one d × h × w on the same frame (the cane's cookie foot: 10 × 2 × 6 and 6 × 2 × 10) |
| `cakeWall(cfg, B, ctx, props, rng)` | Props: models `CakeLayers`, `CakeDrips` | Art.ringFace (Art.luau:121-145); Biome02 veins (385-399) | `LF_AllowFloat` + `LF_AllowOverlap` on both |
| `lead(cfg, B, ctx, heroes)` | Heroes: `LayerCakeTower` (kit `lead_layer_cake_tower`); Lights: `LeadLight` | Biome01 lead (51-89) | Elements `lead` / `leadTop` |
| `dispenser(...)`, `lollies(...)`, `fountain(...)` | Heroes: `SweetDispenser`, `CheckerLollies`, `ChocolateFountain`; one light each | Biome02 arch/geode/organ (264-381) | the fountain calls `chocoFall` for fall 1; `LF_AllowFloat` + `LF_AllowBury` on the fountain |
| `chocoFall(cfg, B, ctx, m, angle)` | into the caller's model: lip roll, 3 sheet strips, 4 dashes, foot foam, basin, 2 emitters | Biome02 upperFall/lowerFall/pool (69-120) | sheet frames from `Biome.onWall(cfg, angle, 95, sheet/2, y)` |
| `falls(cfg, B, ctx, kit, flow)` | Flow: `ChocolateFall2`, `ChocolateFall3` with their source clones | Biome02 falls (159-174) | `Art.place(kit, f.source, ...)` at `fall.sourceRing`; the mug's overflow strip |
| `pillars(cfg, B, ctx, flow)` | Flow: `CandyCane1-4` | Biome02 pillars (126-157) | stripes and crook from config; `curl` mirrors `along` |
| `wallDetail(cfg, B, ctx, props, markers)` | Props: `Alcove1-8` (+2 jambs each); Markers: `AnimalSpot_Alcove1-8` | Biome02 wallDetail (421-425) | `Biome.alcove(B, ctx, props, markers, n, Biome.onWall(cfg, a[1], ring, 0, floor + a[2]))`, then the jambs into the returned model |
| `ceiling(cfg, B, ctx, floating)` | Floating: `IcingPours` (one model) + 3 sprinkle plates | Biome02 ceiling (430-480) | placed by list, not spread by count (no "every 15 degrees"); `LF_AllowFloat` |
| `far(cfg, B, ctx, props)` | Props: `FarCakes` | Biome02 far (485-506) | `Biome.onWall(cfg, angle, 160, gap + thickness/2, y)` |
| `floating(cfg, B, ctx, kit, floating)` | Floating: `Cloud1-3`, `Balloon1-6` | Biome02 floating (508-523) | recolours `Balloon` and `Knot` parts per entry |
| `spots(cfg, B, ctx, markers)` | Markers: `AnimalSpot_Terrace1-4` | Biome02 spots (525-535) | colour `C[B.alcove.spotColor]` |
| `B3.build(cfg)` | root `B03_WaferCliffs` | Biome02 build (540-573) | `rng = Random.new(303)` for the drips only |

### 15.2 Sketches of the new parts (Luau, in the generators' style)

```lua
-- The cake wall's facing: filling layers one stud proud of the wafer, and drips under the plateau's icing and every layer.
local function cakeWall(cfg: any, B: any, ctx: any, parent: Instance, rng: Random)
	local C, L = ctx.colors, ctx.L
	local ring = L.terraces[2].inner -- 96: the wafer's face
	local face = ring - B.layerProud
	local layers = Art.model("CakeLayers", "cake_layers", B.name)
	layers:SetAttribute("LF_AllowFloat", true)
	layers:SetAttribute("LF_AllowOverlap", true) -- a facing: doors, falls and drips touch it
	for k, l in B.layers do
		Art.ringFace(layers, cfg, "Layer" .. k, face, L.bottom + l[1] + l[2], l[2], B.layerProud, { color = C[l[3]] })
	end
	Art.pivotBottom(layers, Kit.frame(cfg, 0, face, L.bottom + B.layers[1][1]))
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
				local along = (k - (row.perSide + 1) / 2) * (half * 2 / row.perSide) + rng:NextNumber(-D.jitter, D.jitter)
				if clear((sideAngle + math.deg(math.atan2(along, ring))) % 360) then
					n += 1
					local length: number = row.lengths[(n + side) % #row.lengths + 1]
					local wide = n % D.wideEvery == 0
					local top = L.bottom + row.from
					local at = function(y: number): CFrame
						return Kit.frame(cfg, sideAngle, ring - D.depth / 2, y, along) -- on the flat face of this side
					end
					Kit.box(dm, "Drip", Vector3.new(if wide then D.wide else D.width, length, D.depth), at(top - length / 2), { color = C[row.color] })
					if wide then
						Kit.box(dm, "DripTip", D.tip, at(top - length - D.tip.Y / 2), { color = C[row.color] })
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
	local function slab(name: string, width: number, front: number, back: number, y: number, h: number, look: any, element: string?): Part
		local p = Kit.box(m, name, Vector3.new(width, h, back - front), base * CFrame.new(0, y + h / 2, T.ring - (front + back) / 2), look)
		if element then
			p:SetAttribute("Element", element)
		end
		return p
	end
	slab("Board", T.board.width, T.board.front, T.board.back, 0, T.board.height, { color = C.choc }, "lead")
	local y = T.board.height
	local topIcing: Part? = nil
	for k, t in T.tiers do
		local w: number, front: number, back: number, h: number, body: string, icing: string = t[1], t[2], t[3], t[4], t[5], t[6]
		local last = k == #T.tiers
		slab("Tier" .. k, w, front, back, y, h, { color = C[body] }, "lead")
		local ic = slab("Icing" .. k, w + 2, front - 1, back - 1, y + h, T.icing, { color = C[icing] }, if last then "leadTop" else "lead")
		if last then
			topIcing = ic
		end
		local z = T.ring - front + 0.5 -- in the icing's one-stud overhang
		for i = 0, math.floor((w - T.dripWidth) / T.dripEvery) do
			local len = math.min(T.drips[(i + k) % #T.drips + 1], h - 2)
			Kit.box(m, "Drip", Vector3.new(T.dripWidth, len, 1), base * CFrame.new(-w / 2 + T.dripWidth / 2 + i * T.dripEvery, y + h - len / 2, z), { color = C[icing] })
		end
		for _, sx in { -1, 1 } do
			for j = 1, T.sideDrips do
				local len = math.min(T.drips[(j + k + 3) % #T.drips + 1], h - 2)
				local zs = T.ring - (front + (back - front) * j / (T.sideDrips + 1))
				Kit.box(m, "Drip", Vector3.new(1, len, T.dripWidth), base * CFrame.new(sx * (w / 2 + 0.5), y + h - len / 2, zs), { color = C[icing] })
			end
		end
		if body == "icing" then -- candy-blue dots on the white tiers
			for x = -w / 2 + T.dotEvery / 2, w / 2 - T.dotEvery / 2, T.dotEvery do
				Kit.box(m, "Dot", T.dot, base * CFrame.new(x, y + h / 2, T.ring - front + T.dot.Z / 2), { color = C.pop })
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
		Kit.box(m, "FlameTip", T.flame[2], base * CFrame.new(x, y + h + T.flame[1].Y + T.flame[2].Y / 2, zc), { color = C.flameNeon, material = NEON })
		if x == 0 then
			middle = f
		end
	end
	Biome.emitter(middle :: Part, B.texture.sparkle, T.embers, "Top", C.flame, C.icing, "Embers")
	Biome.emitter(topIcing :: Part, B.texture.sparkle, T.sparkle, "Top", C.icing, C.popLight, "Sparkle")
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, (middle :: Part).CFrame, T.light, T.light.color, C.flameNeon).Name = "LeadLight" -- the bulb hides in the flame
end

-- A candy cane: a cookie foot, a striped stem, a crook bent along the ring that hooks the ceiling.
local function pillars(cfg: any, B: any, ctx: any, parent: Instance)
	local P, C, L = B.pillar, ctx.colors, ctx.L
	local floor = L.terraces[1].floor
	local stripes = { C.vanilla, C.choc }
	for n, p in B.pillars do
		local m = Art.model(`CandyCane{n}`, "candy_cane_pillar", B.name)
		m:SetAttribute("Flow", "pillar")
		local base = Kit.frame(cfg, p.angle, p.ring, floor)
		crossed(m, "Foot", P.foot.X, P.foot.Y, P.foot.Z, base * CFrame.new(0, P.foot.Y / 2, 0), { color = C.biscuit }) -- 10 x 2 x 6 crossed with 6 x 2 x 10
		local k = 0
		for y = 0, P.top - (floor - L.bottom) - P.stripe, P.stripe do
			k += 1
			Kit.box(m, "Stem", Vector3.new(P.stem, P.stripe, P.stem), base * CFrame.new(0, y + P.stripe / 2, 0), { color = stripes[(k - 1) % 2 + 1] }):SetAttribute("Element", "pillar")
		end
		for i, b in P.crook do
			local along: number, bottom: number, w: number, h: number = b[1] * p.curl, b[2], b[3], b[4]
			Kit.box(m, "Crook", Vector3.new(w, h, P.stem), base * CFrame.new(along, bottom - (floor - L.bottom) + h / 2, 0), { color = stripes[(k + i - 1) % 2 + 1] }):SetAttribute("Element", "pillar")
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
		return Biome.onWall(cfg, angle, wall - B.layerProud, proud, y, along) -- on the flat face, in front of the layers
	end
	Kit.box(m, "LipRoll", F.lip, on(F.lip.Z / 2 - 1, lip), { color = C.milkChoc }) -- reaches 1 stud back over the lip
	local h = lip - low
	Kit.box(m, "Sheet", Vector3.new(F.width - F.edge * 2, h, F.sheet), on(F.sheet / 2, low + h / 2), { color = C.choc }):SetAttribute("Element", "flow")
	for _, sx in { -1, 1 } do
		Kit.box(m, "SheetEdge", Vector3.new(F.edge, h, F.sheet), on(F.sheet / 2 + F.edgeProud, low + h / 2, sx * (F.width - F.edge) / 2), { color = C.milkChoc })
	end
	for _, d in F.highlights do
		Kit.box(m, "Dash", F.highlight, on(F.sheet + F.highlight.Z / 2, L.bottom + d[1] + F.highlight.Y / 2, d[2]), { color = C.milkChoc })
	end
	local foot = Kit.box(m, "FootFoam", F.foot, on(F.sheet + F.foot.Z / 2, low + F.foot.Y / 2), { color = C.milkChoc })
	-- the basin: a biscuit wall at the front and both sides, the cake wall behind, a surface and a darker middle
	local at = function(ring: number, y: number, along: number?): CFrame
		return Kit.frame(cfg, angle, ring, y, along)
	end
	local Bs, front = F.basin, F.basinRing - F.basin.Z / 2
	Kit.box(m, "BasinWall", Vector3.new(Bs.X, Bs.Y, F.basinWall), at(front + F.basinWall / 2, low + Bs.Y / 2), { color = C.biscuit })
	for _, sx in { -1, 1 } do
		Kit.box(m, "BasinWall", Vector3.new(F.basinWall, Bs.Y, Bs.Z - F.basinWall), at(F.basinRing + F.basinWall / 2, low + Bs.Y / 2, sx * (Bs.X - F.basinWall) / 2), { color = C.biscuit })
	end
	Kit.box(m, "Basin", Vector3.new(Bs.X - F.basinWall * 2, F.surface, Bs.Z - F.basinWall), at(F.basinRing + F.basinWall / 2, low + F.surface / 2), { color = C.milkChoc })
	Kit.box(m, "BasinDeep", F.deep, at(F.basinRing, low + F.surface / 2 + F.deepLift), { color = C.choc })
	local plate = Kit.box(m, "DropSource", Vector3.new(F.width - 1, F.dropPlate, F.sheet), on(F.sheet + F.dropPlate, lip - F.dropPlate / 2), { color = C.milkChoc, transparency = 1 })
	local spec = table.clone(F.drops)
	local mean = (spec.speed[1] + spec.speed[2]) / 2
	spec.lifetime = { h / mean, h / mean }
	Biome.emitter(plate, B.texture.square, spec, "Bottom", C.choc, C.milkChoc, "Drops")
	Biome.emitter(foot, B.texture.square, F.splash, "Top", C.choc, C.milkChoc, "Splash")
end

-- The ceiling's icing pours: crossed slabs flush with the ceiling, a lump, drips (a 4-wide drip ends in a tip), and an
-- unseen sprinkle plate under each.
local function ceiling(cfg: any, B: any, ctx: any, parent: Instance)
	local Pr, S, C, L = B.pour, B.sprinkles, ctx.colors, ctx.L
	local m = Art.model("IcingPours", "icing_pour", B.name)
	m:SetAttribute("LF_AllowFloat", true)
	for n, p in B.pours do
		local top = Kit.frame(cfg, p.angle, p.ring, L.ceiling)
		for _, s in Pr.blob do
			Kit.box(m, "Pour", s, top * CFrame.new(0, -s.Y / 2, 0), { color = C.icingWarm })
		end
		Kit.box(m, "PourLump", Pr.lump, top * CFrame.new(0, -Pr.blob[1].Y - Pr.lump.Y / 2, 0), { color = C.icingWarm })
		for _, d in p.drips do
			local along: number, towards: number, w: number, len: number = d[1], d[2], d[3], d[4]
			local tip = if w > Pr.tip.X then Pr.tip.Y else 0
			Kit.box(m, "Drip", Vector3.new(w, len - tip, w), top * CFrame.new(along, -(len - tip) / 2, towards), { color = C.icingWarm }):SetAttribute("Element", "hanging")
			if tip > 0 then
				Kit.box(m, "DripTip", Pr.tip, top * CFrame.new(along, -len + tip / 2, towards), { color = C.icingWarm })
			end
		end
		local plate = Kit.box(parent, `Sprinkles{n}`, S.plate, top * CFrame.new(0, -S.below, 0), { color = C.icingWarm, transparency = 1 })
		plate:SetAttribute("LF_AllowFloat", true)
		plate:SetAttribute("LF_AllowOverlap", true)
		for _, pair in S.pairs do
			Biome.emitter(plate, B.texture.square, S, "Bottom", C[pair[1]], C[pair[2]], "Sprinkles")
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, B.pours[1].ring, L.ceiling - 14))
	m.Parent = parent
end
```

**The remaining functions follow sections 7-9 with the same calls.**
- **`dispenser`:** a box helper `box(name, size, x, y, z, look)` in the hero's frame, as in Biome02.luau:273-275. The pile loop puts `cube(T.candy)` at `{x, cageFloor + y, z}`.
- **`lollies`:** for each pop, a frame `Kit.frame(cfg, angle, ring, plateau, along) * yaw(turn)`. Stick stripes every 4 studs. Head cells for `i, j` in `0..cells-1`, skipping the four corners, coloured `checker[(i + j) % 2 + 1]`.
- **`fountain`:** builds the bowl walls (the front one split around the spout), the column, the trays and finial, and the curtains. Then `chocoFall(cfg, B, ctx, m, T.angle)`.
- **`falls`:** for each `B.falls` entry, `Art.place(kit, f.source, Kit.frame(cfg, f.angle, F.sourceRing, plateau) * yaw(180), m)`. Then `chocoFall`. For the mug, add its overflow strip on the mug's pit-facing face.

### 15.3 `B3.build`, in order (Biome02.luau:540-573)

1. `B = cfg.B03`; `rng = Random.new(B.seed)`.
2. The root folder `B03_WaferCliffs`, with the attributes Biome, BiomeName and Seed.
3. `ctx = Biome.shell(cfg, B, root)`.
4. `Biome.landing(cfg, B, root, ctx)`.
5. `kit = Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)`.
6. Folders Heroes, Props, Flow, Floating and Markers, and `ctx.lights`.
7. Heroes:
   - `lead(cfg, B, ctx, heroes)`
   - `dispenser(cfg, B, ctx, heroes)`
   - `lollies(cfg, B, ctx, heroes)`
   - `fountain(cfg, B, ctx, heroes)`
8. Flow:
   - `pillars(cfg, B, ctx, flow)`
   - `falls(cfg, B, ctx, kit, flow)`
9. Props:
   - `cakeWall(cfg, B, ctx, props, rng)`
   - `wallDetail(cfg, B, ctx, props, markers)`
   - `Biome.groups(cfg, B, ctx, kit, props)`
   - `far(cfg, B, ctx, props)`
10. Floating:
    - `ceiling(cfg, B, ctx, float)`
    - `floating(cfg, B, ctx, kit, float)`
11. Markers: `spots(cfg, B, ctx, markers)`.
12. Every bulb gets `LF_AllowFloat` and `LF_AllowOverlap`.
13. `return root, Biome.markers(cfg, B, ctx)`.

### 15.4 Other file changes

| File:line | Change | Why |
|---|---|---|
| `BiomeBuild.luau:390` (`Biome.emitter`) | `e.Size = if E.envelope then NumberSequence.new({ NumberSequenceKeypoint.new(0, E.size[1], E.envelope), NumberSequenceKeypoint.new(1, E.size[2], E.envelope) }) else NumberSequence.new(E.size[1], E.size[2])` | Each particle gets its own size (CP2 lesson: vary speed, rotation and size). It is optional, so Biomes 1 and 2 are unchanged. |
| `WorldConfig.luau:960` | `Config.BuiltBiomes = 3` | rail, ruler, depth plates, checks and shots reach band -400 |
| `WorldConfig.luau:1558/1560` | insert `Config.B03` (section 14) between B02's end and `Config.square` | |
| `WorldConfig.luau:390` | the comment that lists only B01 and B02 | stale |
| `BiomeAmbience.luau:17` and after `:75` | the order entry and `presets.WaferCliffs` (section 12) | without them `Tools.apply(nil)` errors below band -272 |
| `_load.luau:15`, `Dev.luau:15-17` | none: both already list `Biome03` | Run `_load` once before the first `Dev.run("biome", 3)`, so Dev reloads with the new list. |
| `ShotList.luau:76-117` | Recommended: add the b03 shots in a loop at the end of the list (after line 122) rather than raising the three loops. | The current loops renumber every shot from index 75 on, against the file's own append-at-the-end rule (lines 118-120). This is the world session's call. |
| `Hub.mapRows` (WorldConfig, the hub section) | `discovered = true` for Wafer Cliffs | Out of scope: the hub belongs to the stands session. Listed so it is not forgotten. |

---

## 16. Checks and acceptance targets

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
- **Audit:** 0 issues. The allow attributes are listed per model above:
  - layers, drips, pours, clouds, balloons, alcoves and far: `LF_AllowFloat`;
  - falls and the fountain: Float + Bury;
  - layers and drips: Overlap.
- **Props:** 0 overlap pairs. `world.py` predicts 0 for the footprints.
- **Markers:** BiomeNameplate 5, ElevatorStop 1, BiomeLanding 1, AnimalSpot 12, DigVolume 1, PitBoundary 27.
- **Dig cylinder:** 0. The nearest dressing to the axis is the lead's board at ring 65 and the LipFence at 67.5.

**Targets for `BandTests.views` (eye at the pit centre, 4.5 above the floor; shell occlusion only):**

| Floor | Target |
|---|---|
| Top | `leadTop` ≥ 80%; `hero` ≥ 25%; `hanging` ≥ 90%; `pillar` > 0 (the crooks) |
| Middle | `lead` ≥ 30%; `hero` ≥ 85%; `cliff2` and `flow` ≥ 20% |
| Bottom | `lead` ≥ 90%; `flow` ≥ 90%; `cliff2` ≥ 95% |

"Lead ≥ 50% from the top floor", as asked of Blossom Valley, is not reachable for a lead standing on the lowest terrace: the top floor sees about the top 15 of its 111 studs. That is why `leadTop` exists.

**Pictures to check by eye** (the CP2 lesson 14 process):
- b03_top_level S/E/W/N (first sight; compare with section 3's table) and phone_b03_top_level_S.
- b03_middle_level_S and W (the plateau heroes on the horizon).
- b03_bottom_raised_S (the whole lead in front of the layered wall).
- b03_bottom_close_S (the LipFence at eye height).
- b03_bottom_raised_S_quality1 (the blue/white banding of the tiers should hold).
- A greyscale pass of the S views: the hero should be the lightest and the flames the brightest.

---

## 17. Open items, risks and what I could not resolve

1. **The flame colour is borrowed, not measured here.** `#FFC233 × 0.58` rendered `#FFB900` under the hub's daytime preset (Star Side's row). Under WaferCliffs' bloom 1.0 it may shift toward yellow. Check one capture of the candles. If it is more than 15 degrees off hue 83, use × 0.5 (`#7F6119`, measured `#E58900`).
2. **The hero is the lightest only by a hair against the cap.** The palette's cap `#FFF6F0` (L 0.978) and the hero's white (1.00) both clip to white on sunlit tops. The hero leads on saturation and glow, not on lightness alone. If the re-score wants more, the bible's cap could become a creamier `#F8EAD8` (L about 0.94, still ≥ wall + 0.05). That is a bible change, so Max decides.
3. **The palette's violet glow has no use in this biome** except the landing's DeckGlow (framework). Moving the palette glow to amber fails palette_check rule 10 against Blossom Valley, two places up. Left as it is; flagged for the next palette pass.
4. **The heroes are smaller than the bible's** (36-44, not 50-60) and the plateau is lower (+72, not +92). Both are changes to the bible's entry 3, to be written into its "As built" note after the build.
5. **No rendered check yet.** All colours are model values. The new floor's on-screen gap (0.155) is predicted by the bible map, not measured. milkChoc is 0.043 from the floor in Oklab but is never next to it on screen.
6. **Crystal Falls above shows through the open pit.** Its glowing strands at 165 degrees may appear at the top of Wafer's raised S views, the way Blossom Valley's tree dominated Crystal Falls' (R3:64). Wafer's lead is lit, saturated and much larger in those frames, but check b03_middle_raised_S.
7. **The particle size envelope** needs the optional BiomeBuild change (15.4). Without it, sizes only ramp.
8. **ShotList renumbering** (15.4) and the hub's map row are other owners' calls.
9. **Not compared with the reference game's candy zone** (frames 3-5 missing). The names are placeholders. No branded sweets: the chocolate bar is a plain segmented block and the dispenser is generic.
10. **The SW gap is narrow.** About 2 degrees of empty ground lie between the CupcakeCorner (ends at 256) and the Lolly Lawn (starts at 258), marked only by pillar 256. If the review reads the S and W views as one crowd, move the CupcakeCorner into the Cake Court's left side (around 180-185) and keep 238-258 empty.
