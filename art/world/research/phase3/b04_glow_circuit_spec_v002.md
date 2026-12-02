# Biome 4, Glow Circuit: build spec v002

Date: 2026-12-01. Phase 3, stage 4 (`PHASE3_PLAN.md`). Status: the design spec for the builder, revised after the critic (`b04_glow_circuit_spec_critique_v001.md`). Nothing is built. No repo file was changed except this one.

- **Scope:** biome 4 only (bible entry 4, `BIOME_BIBLE.md` lines 255-316). Folder `B04_GlowCircuit`, key `GlowCircuit`, seed 404, strong tile. Band top y −400, ceiling y −408, bottom y −528. The surface hub is out of scope.
- **What changed:** all 8 MUST FIX and all 17 SHOULD FIX items are applied. Five differ from the critic's text in a value or a detail (M1, M2, M3, M4, M5), mostly because the preset now runs at exposure 0 (the critic's own S6 option). Section 23 lists every change and why.
- **Names** (Glow Circuit, Ring Reactor, Signal Stack, Drone Dock, Screen Gate) stay placeholders. Nothing was compared with the reference game (frames 3 to 5 never arrived).
- **Conventions:** heights are studs above the band's bottom ("band", as in B01/B02; world y = −528 + band). Angles: 0 = north, clockwise. A ring is studs from the pit's axis. "Along" is studs clockwise from a frame's middle (Kit.frame +X). "Out" is studs away from the pit.
- **Sources:** the six phase-3 maps, the v001 spec and its critique, `gen/WorldConfig.luau`, `BiomeBuild.luau`, `Biome02.luau`, `Kit.luau`, `Art.luau`, `BiomeAmbience.luau`, `BiomePalette.luau`, `Shots.luau`, `View.luau`, `BandTests.luau`, `BIOME_BIBLE.md`, `research/render_check_v001.md`, `palette_check.py` (run on a copy), the CP2 pictures (`b02_top_level_S`, `b02_middle_raised_W`, `b02_bottom_level_E`), and `fix_b01_b02_spec_v001.md` (its P9 trim change).
- **"Computed"** marks numbers from scripts in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b04v2\`: `light.py` and `preset.py` (the light model), `final_keys.py` (colours), `neon.py` (Neon fit), `walls.py` and `fronts2.py` (wall pieces and corners), `ceiling.py` and `ceiling2.py` (boards and traces), `bandtests.py` (BandTests shares), `views.py` (shot-camera sizes, on the critic's `geoc.py`), `budget2.py`, and `pc\` (a copy of `palette_check.py` run on the wall fallback).
- **Light model** (the critic's, rebuilt and matched to its numbers): a vertical face gets Ambient only; a top face gets Ambient + Brightness × ColorShift_Top; a bottom face gets Ambient + Brightness × ColorShift_Bottom. Rendered = part colour × light × 2^exposure in linear light, no grade, no haze. On Crystal Falls it over-predicts the wall by about 0.03 in Oklab L and under-predicts the floor-to-wall distance (0.035 modelled, 0.067 measured). Every number it gives is a first estimate; section 21 says what to measure.
- **File lines** are as of 17:22. Another session saved `WorldConfig.luau` at 17:06. Re-find every anchor by its text before editing.

---

## 0. The decisions in one screen

1. **Three city levels** keep the bible's profile. The street is at +4 (rings 64-96), the rooftops at +52 (96-128), the skyline deck at +100 (128-160). The walls are rings 96 and 128; the backdrop is ring 160.
2. **Ring Reactor (lead)** stands on the street at 180° and rises from band 4 to the ceiling.
   - R1 (32 across) holds the core. R2 (40 across) is the widest, at the middle floor's eye. R3 (26 across) is turned 45° into a diamond and hangs 8 behind R2 from a ceiling socket and two cables. No horizontal edge comes near the top floor's eye line.
   - **The rings are mid blue-grey (`reactor` #7C8EB2), not pale.** The 1-stud cyan rims then glow against them: rim 0.775, ring face 0.61 (modelled). On pale rings the rims could not glow (critique M1).
3. **The other three landmarks stand on the rooftops** (the deck has only 20 studs of headroom): Signal Stack at 84°, Drone Dock at 252°, Screen Gate at 310°. The Gate's lintel is lowered out of the top floor's view.
4. **Five places with empty ground between them:** the Arrival (N), Server Row (E), Reactor Square (S), the Drone Dock (W), the Screen Gate (NW). Four light strips run in the gaps; each ends at an animal spot. Each place has its own deck group and its own ceiling cluster.
5. **Shape language: open square frames and routed lines.** Rings, gantries, shelves and an arch you can see through. Cables, pipes and traces run straight and turn at right angles. Nothing round, no grid over a surface.
6. **The machine city is on the walls.** Five towers plus 48 low fronts dress 48% of the street wall and 51% of the rooftop wall. Fronts carry lit windows inside the places and are dark in the gaps. Nothing stands behind the Reactor (160-200).
7. **Glow rule.** Glow on edges and in sparse lit patterns, at most a sixth of any object. Two parallel glow lines on one surface stay 16 studs apart ("every two tiles"). Ladder: the core is the brightest glow, the Reactor's rims second, the amber windows at least 0.05 under the rims, everything else lower. The square fall and the light columns are flows and are exempt from the sixth.
8. **Light.** Exposure 0, Ambient (220, 234, 255), Brightness 0.15. The lift goes on walls and floor alike, so the decided floor stays 0.10 from the wall, and the deck's pale cap stays under the rims (critique M3). Exposure 0 keeps the Neon chart valid (critique S6).
9. **Near-blacks are lifted.** Every new part colour has luminance 0.073 or more. Only the bible's wall (0.040) and the decided floor #1D2434 (0.018) stay darker; the ambient lifts them.
10. **Motion without scripts.** Blinks are still particles that live 0.15-0.6 s, each on its own unseen host cube. Drones are posed and banked along a flight path. Cubes are frozen mid-tumble. The fall is a static pattern of lit drops plus falling-square particles.
11. **Amber windows** use `windowNeon` (120, 101, 8). Predicted render #D39200: L 0.71, hue 77°, 0.07 under the rims and 31° from Ember Core's glow. Uncalibrated; section 21.4 measures it.
12. **Budget:** about 1,780 parts and 2,270 instances, 6 PointLights (no shadows), 23 emitters. The mobile caps are 10,000 instances, 12 lights, 40 emitters. B01 and B02 landed at 2,304 and 3,006 instances.

---

## 1. The band, the floors and what each floor sees (computed)

Camera = the shot camera (`Shots.PARAMS`, Shots.luau L16-29): 12.07 studs behind the head and 3.24 above it, so the eye is 7.74 above the floor. The level look pitches −3.56°; the frame runs from −38.56° to +31.44°. 1° is 10.8 px on 1358×753 and 5.4 px on a 667×375 phone.

| Floor | Floor band | Eye band | Floor sightline at ring 66 / 80 / 96 / 112 / 128 / 160 |
|---|---|---|---|
| top | 104 | 111.74 | 103.8 / 102.3 / 100.7 / 99.1 / 97.4 / 94.2 |
| middle | 60 | 67.74 | 59.8 / 58.3 / 56.7 / 55.1 / 53.4 / 50.2 |
| bottom | 4 | 11.74 | 3.8 / 2.3 / 0.7 / −0.9 / −2.6 / −5.8 |

- **The bottom floor is level with the street** (both band 4). Street props stand at the player's eye height.
- **The top floor is 4 studs above the skyline deck.** Tower tops and antennas form its horizon. It sees a strip about 12° tall under the ceiling.
- **The trap zone** is 5 to 11 under the ceiling: band 109-115, round the eye at 111.74. Nothing wide and flat sits there.
- **The middle floor** sees everything above band ~58 at ring 80. The rooftop surface (band 52) is hidden 1.6-4 studs deep behind its floor's edge (ring 126: 53.6; ring 104: 55.9). Rooftop props therefore stand on plinths or near ring 118 (section 11).
- **BandTests' eye** is the head (floor + 4.5) on the axis, not the camera (BandTests.luau L52-54). It sees less of the rooftops: at ring 120 its middle-floor sightline is band 56.0, against the camera's 54.3.

---

## 2. Shape language: open square frames and routed lines

| | Wafer Cliffs (above) | **Glow Circuit** | Sudsy Springs (below) |
|---|---|---|---|
| Masses | tall, narrow, free-standing layer stacks; round-cornered | flat fronts built into the walls, stepping back at each level; hollow frames (rings, gantries, shelves, an arch) | tubs, bottles and soap blocks; rounded |
| Surfaces | cream layers, icing drips | dark navy with the world tile; glow only on edges and in sparse lit points | white-and-mint tiles over every wall |
| Lines | drips (vertical, wavy) | cables, pipes and traces that run straight and turn at 90° (L, U, Z, T) | foam and bubbles |
| Value | bright | dark, with lit points | bright |

Rules for the builder:

1. **Every landmark has an opening you can see through:** the Reactor's three rings, the Dock's open tower, the Gate's arch, the Signal Stack's open rack.
2. **Cables and pipes never curve.** A hanging cable drops straight to a plug or makes a squared U.
3. **"Toy" corners are stepped:** two crossed slabs (B01's round-window trick). Nothing is round.
4. **No glow lattice.** Walls are dark navy blocks with one lit edge here and there and scattered lit windows. This answers the panel's warning that Sudsy Springs' tile walls "repeat Glow Circuit's grid": Glow Circuit must not read as a grid.
5. **The hero's top ring is the only large turned shape** (a diamond 26 across). Small turned parts stay 12 studs or less: three tumbling cubes of 3-4, the dish slabs, the drone arms and the three banked drones. (v001 said "the only diagonal"; that was not true, critique S14.)

---

## 3. Five places and the angle plan

| Place | Arc | What is there (level) |
|---|---|---|
| **Arrival** (N) | 336-40 | Landing (0, shared). Light columns at along ±16 (±13.4°). Tower T5 at 343. Kiosk at 18 (street). The square fall at 30 (deck, walls, street). Drone D3 at 40 (air). Lit fronts on both walls. |
| *gap* | 40-60 | Alcove 41 (ring 96), alcove 44 (ring 128), strip S1 at 48, street spot 42. One dark front (54.7, ring 128). |
| **Server Row** (E) | 60-121 | T1 at 62. RoofVents at 66 (roof). Pylons at 70 (street). Signal Stack at 84 (roof). Corner at 98 (street). T2 at 104 and Dish at 104 (roof). SkyDish at 118 (deck). Three tumbling cubes (air). Five boards, three bundles, two slab traces (ceiling). Lit fronts. |
| *gap* | 121-160 | Alcove 122 (ring 128), strip S2 at 135, alcove 139 in a deck front (ring 158), street spot 135. Dark fronts. |
| **Reactor Square** (S) | 160-200 | The Ring Reactor (street to ceiling) and its ceiling board. Nothing else: no front, far tower, board, prop or drone. |
| *gap* | 200-222 | Strip S3 at 210, street spot 210. Dark fronts. |
| **Drone Dock** (W) | 222-270 | D1 at 222. Alcoves 224 (ring 96) and 226 (ring 128). SkyPad at 226 (deck, a parked drone the top floor sees). T3 at 238 and Pad at 238 (roof). D2 at 240. Pylons at 244 (street). Hoops at 246-250. Dock at 252 (roof). Pad at 266 (roof) and T4 at 267. Three boards, three bundles, two slab traces. Lit fronts. |
| *gap* | 270-284 | Strip S4 at 280, ending in a T on the street; street spot 280. Dark fronts. |
| **Screen Gate** (NW) | 284-322 | Alcove 289 (ring 128). RoofVents at 290 (roof). Corner at 298 (street). Screen Gate at 310 (roof). SkySign at 316 (deck). Three boards, one five-cable bundle, three slab traces. Lit fronts. |
| *gap* | 322-336 | Alcove 326 in a deck front (ring 158). Dark fronts. |

Compass looks from the top floor (each ±51.6° wide):

| Look | What shows |
|---|---|
| N | landing, light columns, T5's top and beacon, the fall's spout, D3 banked |
| E | the Signal Stack's mast and dish, T1 and T2 tops, SkyDish, three cubes, five boards with three bundles, E nameplate |
| S | R3 under the S nameplate, with empty sky for ±30° round it |
| W | the Dock's top and beacon, the hoops, D1 and D2 banked, T3 and T4 tops, SkyPad's parked drone, the Gate's two capped towers, W nameplate |

No two looks are alike, and each has a tall silhouette. The gaps between places are 14-40°, never an even rhythm. The three side places no longer share their deck group or their ceiling triplet (critique S8).

---

## 4. Colours

### 4.1 Palette (BiomePalette[4], generated, unchanged)

| Key | Hex | Oklab L / C / h | Luminance | Used for |
|---|---|---|---|---|
| cliff (wall) | #22366A | 0.346 / 0.094 / 266 | 0.040 | cliffs (BiomeBuild) |
| second | #19284E | 0.286 | 0.023 | the tile's dark square (not a part colour) |
| cap | #9FB8D8 | 0.775 / 0.054 / 255 | 0.466 | terrace floors and lips, alcove ledges |
| pop (accent) | #FFA022 | 0.785 / 0.166 / 66 | 0.465 | animal spot markers only (non-Neon) |
| glow | #29E6FF | 0.849 / 0.141 / 209 | 0.643 | PointLight and particle colour |
| glowNeon | #29E6FF × 0.5 | renders #00CBEB (measured), L 0.775 | – | the Reactor's rims, the light columns |
| digBase / digAlternate | #1D2434 / #151B26 | 0.261 / 0.221 | 0.018 / 0.011 | the test floor (Max's decision), strong overlay at 2-stud squares (`Tile.digSquare`, `Shots.floor` L49-80; already built) |
| back1-5 | #0A1022 … #2A4C9A | 0.178 … 0.436 | 0.006 … 0.080 | **not used** (replaced by sky1-3) |

### 4.2 Value ladder (dark biome: the hero is the brightest glow)

Rendered L, modelled under the section 16 preset (Neon from the chart fit, rims measured):

1. **Glows, brightest first:**
   - `coreNeon` (the Reactor's core slot): predicted #81DDEE, **L 0.85**.
   - `glowNeon` (the Reactor's rims, the light columns): measured #00CBEB, **L 0.775**.
   - `windowNeon` (windows, lamps, beacons, the Gate's chevron): predicted #D39200, **L 0.71**. Rule: at least 0.05 under the rims.
   - `fallA/B/C`: 0.70 / 0.64 / 0.57. `traceNeon` (traces, strips, pips, the trim line): 0.61.
2. **Plain colours, lightest first:** foam 0.74 (top), cap lips 0.73 (deck top 0.738), plate 0.72, dish 0.73, drone 0.69, metalLight 0.68, **reactor rings 0.61**, metal 0.52, crates and vend 0.49-0.51, the rest 0.40-0.47.
3. **Large surfaces:** ceiling 0.40, backdrop 0.40-0.52, walls 0.33 (dark squares 0.27), floor 0.25 (dark squares 0.21).

What this buys:
- **Every rim is 0.17 lighter than the ring face it sits on** (0.775 against 0.607). On v001's pale rings the gap was 0.03.
- **The deck's pale cap top (0.738) stays under the rims.** Under v001's preset it modelled at 0.84, the lightest band in every top-floor look.
- Pale parts (foam, dish) were set a step down so no plain colour reaches the rims.
- The rings are no longer "the lightest plain colour". In a dark biome the hero's claim is its glow: core first, rims second.

Above the trim ring the top floor sees Wafer Cliffs' cream bottom walls. They are brighter than anything here, and that cannot be helped (Blossom Valley sits over Crystal Falls the same way in CP2 #50). The dark trim frames the border as the bible's "light switch".

### 4.3 Secondary colours (keys in `B04.colors`; computed)

"Render" is the modelled Oklab L under the section 16 preset (vertical face unless marked: b = bottom face, t = top face).

| Key | Hex (RGB) | Oklab L / C / h | Lum. | Render | Use |
|---|---|---|---|---|---|
| ceiling | #2E4E7E (46, 78, 126) | 0.424 / 0.089 / 258 | 0.075 | 0.40 b | the slab's underside (strong tile; dark squares 0.041) |
| trimDark | #344C7A (52, 76, 122) | 0.420 / 0.083 / 262 | 0.073 | 0.40 | the trim's dark stripes (S5: was 0.066) |
| trimMid | #466296 (70, 98, 150) | 0.498 / 0.090 / 262 | 0.122 | 0.47 | the trim's tiled stripe |
| plate / plateText | #9CB6DE / #162246 | 0.771 / 0.263 | 0.458 / 0.018 | 0.72 | light plates, dark letters (contrast 7.5:1) |
| sky1 / sky2 / sky3 | #344C7C / #3C5892 / #4A6EB4 | 0.421 / 0.467 / 0.545 | 0.074 / 0.100 / 0.159 | 0.40 / 0.44 / 0.52 | backdrop, top first (M8: were 0.046 / 0.070 / 0.115); sky3's tiled dark squares 0.084 |
| farTower | #344C7C (52, 76, 124) | 0.421 | 0.074 | 0.40 | far silhouettes, standing on sky3 only; 0.124 darker in L |
| board | #2C6880 (44, 104, 128) | 0.488 / 0.072 / 227 | 0.120 | 0.46 b | circuit boards (teal, 0.079 from the slab) |
| chip | #424C6A (66, 76, 106) | 0.421 | 0.074 | 0.40 b | chips under boards |
| metalDark | #3E4E70 (62, 78, 112) | 0.425 | 0.076 | 0.40 | plinths, clamps, rotors, cornices |
| metal | #607498 (96, 116, 152) | 0.557 | 0.172 | 0.52 | posts, conduits, pylons |
| metalLight | #96A8C6 (150, 168, 198) | 0.728 | 0.386 | 0.68 | masts, the Reactor's cables, pads, arches |
| reactor | #7C8EB2 (124, 142, 178) | 0.646 / 0.058 / 264 | 0.268 | 0.61 | the Reactor's three rings (M1) |
| facade | #345088 (52, 80, 136) | 0.438 / 0.099 | 0.082 | 0.42 | tower fronts, low fronts, deck fronts (0.092 from the wall) |
| cableA / B / C | #424E6E / #606C8A / #386C7C | 0.427 / 0.533 / 0.502 | 0.077 / 0.150 / 0.130 | 0.40 / 0.50 / 0.47 | hanging cables (cableA S5: was 0.067) |
| screenOff | #305468 (48, 84, 104) | 0.427 | 0.080 | 0.40 | screens that are off, the fall's strips (S5) |
| screenDim | #487A8E (72, 122, 142) | 0.552 | 0.172 | 0.52 | dim pixels (the Gate's trail), the cubes |
| fallTrail | #3C687E (60, 104, 126) | 0.495 | 0.124 | 0.47 | the dim square above each fall drop (S3; between the strip 0.40 and fallC 0.57) |
| glass | #384C76 (56, 76, 118) | 0.420 | 0.073 | 0.40 | unlit windows, grilles (S5) |
| drone | #96AACC (150, 170, 204) | 0.734 | 0.396 | 0.69 | drone bodies, hoops |
| dish | #A8B6CE (168, 182, 206) | 0.773 | 0.462 | 0.73 t | dish slabs (a step under v001's, below the rims) |
| crateA / crateB | #806650 / #607086 | 0.530 / 0.540 (C 0.047 / 0.040) | 0.147 / 0.158 | 0.49 / 0.51 | crates (warm grey, blue-grey; no pink) |
| vend | #546EA0 (84, 110, 160) | 0.539 | 0.156 | 0.51 | vending cubes |
| pipe | #546280 (84, 98, 128) | 0.496 | 0.122 | 0.47 | pipes |
| recess | #3C4A7A (60, 74, 122) | 0.420 | 0.073 | 0.40 | alcove backs |
| foam | #96BED2 (150, 190, 210) | 0.779 | 0.480 | 0.74 t | pale squares where the fall lands (v001's modelled level with the rims) |

The pink rule holds: no key has hue 330-25° with chroma 0.08 or more (crateA is h 62, C 0.047).

### 4.4 Near-blacks lifted, and what "darkest" now means

| What | Bible / v001 | v002 | Luminance |
|---|---|---|---|
| Backdrop, top band | #0A1022 / sky1 #283C66 | sky1 #344C7C | 0.006 / 0.046 → 0.074 |
| Backdrop, middle | #0F1A38-#152650 / sky2 #304A7E | sky2 #3C5892 | 0.011-0.021 / 0.070 → 0.100 |
| Backdrop, horizon | #1C3470-#2A4C9A / sky3 #3C5EA0 | sky3 #4A6EB4 | 0.039-0.080 / 0.115 → 0.159 |
| Far towers | farTower #283C68 (0.047) | #344C7C, only on sky3 | 0.074 |
| Glass, trimDark, cableA, screenOff | 0.065-0.069 | 0.073-0.080 | S5 |
| **Wall (palette)** | #22366A, dark squares #19284E | unchanged (bible) | 0.040 / 0.023: lifted by the ambient (wall 0.33, dark squares 0.27) |
| **Dig floor (decided)** | #1D2434, dark squares #151B26 | unchanged (Max) | 0.018 / 0.011: lifted by the ambient (0.25 / 0.21) |

**"Darkest so far" by part colour still holds** (wall 0.040 against Crystal Falls' 0.082; floor 0.018 against 0.036). **By render it no longer holds for the walls:** the M3 lift brings Glow Circuit's wall to Crystal Falls' modelled L (0.330 each, each under its own preset). The darkness now comes from the rest of the frame:

| Surface (modelled L) | Crystal Falls | Glow Circuit |
|---|---|---|
| wall / dark squares | 0.330 / 0.269 | 0.330 / 0.273 |
| floor top | 0.334 | **0.250** |
| backdrop, top to bottom | 0.59 / 0.50 / 0.40 / 0.32 / 0.24 | **0.40 / 0.44 / 0.52** |
| ceiling | 0.344 | 0.404 |

So the check in 21.5 compares whole frames, not walls. This is a trade the critic's M3 makes on purpose: CP2 called Crystal Falls' level views murky, and a near-black wall would be worse.

### 4.5 Neon part colours (uncalibrated except glowNeon)

A fit of the CP1 Neon chart (180 channel samples, exposure 0) gives out = 255 × clamp((in − 58) / 75), RMS 6. Section 21.4 measures each row under this biome's preset.

| Key | Part colour | Derivation | Predicted render (exposure 0) | Notes |
|---|---|---|---|---|
| coreNeon | #607B80 (96, 123, 128) | #BFF6FF × 0.5 | #81DDEE, L 0.85, max channel 238 | the brightest glow; no clipping |
| glowNeon | palette | #29E6FF × 0.5 | #00CBEB (measured), L 0.775 | rims, light columns |
| windowNeon | #786508 (120, 101, 8) | dim amber, hue held near 77° | #D39200, L 0.71, C 0.15, hue 77° | 0.07 under the rims; 31° from Ember Core's glow (#FF6D00, 46°) |
| traceNeon | #126570 (18, 101, 112) | glow × 0.44 | #0092B8, L 0.61 | traces, strips, pips, the trim line |
| fallA / B / C | #146E7A / #126773 / #11616B | glow × 0.48 / 0.45 / 0.42 | #00B1DA / #0099C2 / #0085A7, L 0.70 / 0.64 / 0.57 | the fall's three bands (S3: a step brighter than v001's, all under the rims) |

---

## 5. The glow rule and "every two tiles"

- **G1. Share.** On any one object, Neon covers at most a sixth (16.7%) of its pit-facing face area. "Object" means a landmark, a kit model, a tower front, a low front, a board or a bundle. Lines on a surface (a strip, the trim line, a slab trace) count against that surface. **Flows are exempt:** the light columns (see-through beams, transparency 0.75) and the square fall (30% lit drops, critique S3). Their models carry `GlowExempt = true`.
- **G2. Where glow goes:** on edges (rims, one corner of a tower or front, shelf lips, pylon corners, a spout's slot) or in sparse lit points (windows, pixels, pips, plug tips, beacons). Never a whole face, apart from the two flows.
- **G3. "Every two tiles" = 16 studs.** One tile image is 8 studs (2 × 2 squares of 4), so two tiles are 16. Two parallel glow lines on one surface are never closer than 16.
  - On the walls, `fronts()` gives a lit front an edge line only where no tower edge, strip or other front edge lies within 16 studs on that wall (checked in code, section 19).
  - On the ceiling, every board carries **one** L of trace (v001's two-trace boards put parallel runs 12 apart), and the slab traces keep 16 apart (computed).
  - S4's fork (6 apart) is gone: the strip ends in a T (critique M7).
  - Windows sit on 4-stud cells, rows every 8 studs; lit ones never side by side.
- **G4. Ladder:** coreNeon > glowNeon (rims) ≥ windowNeon + 0.05 > everything else. No Neon part is above its chart's clipping scale.
- **G5. No lit plate larger than 4 × 4 lies flat.** Floor traces are 2 wide and 0.4 tall.

**Shares (computed, pit-facing area):**

| Object | Share |
|---|---|
| R1 / R2 / R3 | 13.5% / 14.2% / 12.5% |
| core (slot 8 × 3) | 16.7% (exactly a sixth; `glowShares` flags only above it) |
| whole Reactor | about 10% |
| Signal Stack cubes | 12.5% / 11.9% / 4% |
| Screen Gate | 14.0% |
| Drone Dock | 8.0% |
| a 12 × 40 tower front | 12.5% |
| low fronts | 12% at most (the 12 × 20 fronts with two windows and an edge line) |
| a board with one L | 7-11% |
| hoop | 5% |
| BatteryCube | 16% (the highest; 2 of 3 bars lit) |
| the fall's strips | 30% (exempt flow) |

Section 19 has the build-time check (`B4.glowShares`).

---

## 6. Heroes: levels and positions

| Landmark | Level | Angle / ring | Bands | Height | Seen from the top floor (shot camera, computed) |
|---|---|---|---|---|---|
| Ring Reactor (lead) | street | 180 / 80 (R3 at 88) | 4-116, socket to 120 | 112 | R3 and its cables: 22.2° × 10.2° (118 × 54 px on a phone) |
| Signal Stack | rooftops | 84 / 112 | 52-114 | 62 | mast and dish: 5.8° × 6.8° (31 × 36 px). The base and cubes are below the sightline. |
| Drone Dock | rooftops | 252 / 110 | 52-116 | 64 | posts' tops, top floor, mast and beacon: 5.9° × 7.9° (31 × 42 px) |
| Screen Gate | rooftops | 310 / 112 | 52-116 | 64 | two capped towers with sky between: 22.4° × 7.7° overall, each 3.7° × 7.9° (19 × 42 px) |

The lead is 1.75 times the next tallest (rule: at least 1.5). The skyline deck carries only tower tops, antennas, the deck groups and the fall's spout.

### 6.1 Ring Reactor (lead)

| Part | Size (along × up × across) | Where | Colour | Parts |
|---|---|---|---|---|
| Plinth, low step | 36 × 4 × 20 | band 4-8, ring 70-90 | metalDark | 1 |
| Plinth, high step | 28 × 4 × 14 | band 8-12, ring 73-87 | metal | 1 |
| Cooling fins | 4 × (1 × 3 × 1) | the low step's pit face, along ±12 and ±15, band 4.5-7.5 | metalDark | 4 |
| Ports | 2 × (2 × 2 × 0.4) | the high step's pit face, along ±8, band 9-11 | windowNeon | 2 |
| **R1** | square ring, outer 32, bar 6, depth 6 | band 12-44, plane at ring 77-83 | reactor; rim glowNeon (1 wide, 0.4 thick, round the inner edge) | 8 |
| R1 clamps | 4 cubes of 6 on its outer corners; amber status lights 2 × 2 × 0.4 on the top two | (±16, 12) and (±16, 44) | metalDark / windowNeon | 6 |
| **Core** | 12 × 12 × 12 | on R1's bottom bar, band 18-30, ring 74-86 | metalDark | 1 |
| Core slot | **8 × 3 × 0.4** | its pit face, band 22.5-25.5 (S17: 2 tall was 1.3° from the bottom floor) | **coreNeon** | 1 |
| Core cap | 8 × 4 × 8 | band 30-34 | metalLight | 1 |
| Conduits | 4 × 8 × 4 (middle); 2 × 8 × 2 at along ±8 | band 44-52 | metal | 3 |
| **R2** | square ring, outer 40, bar 6, depth 6 | band 52-92, plane at ring 77-83; middle at band 72 | reactor; rim glowNeon | 8 |
| R2 clamps | **2** cubes of 8 on its bottom corners, each with a status light | (±20, 52) | metalDark / windowNeon | 4 |
| **R3** | square ring, outer 26, bar 6, depth 6, **turned 45°** | plane at ring 85-91. Top corner 4 under the ceiling (band 116); side corners at band 97.6, along ±18.4; bottom corner at band 79.2 (6.8 studs of it inside R2's opening, behind R2) | reactor; rim glowNeon (turned) | 8 |
| R3 corner clamps | 4 cubes of 6, turned 45° | its four corners | metalDark | 4 |
| Socket | 6 × 4 × 6 | the ceiling over R3's top corner, band 116-120 | metalDark | 1 |
| Side cables | 2 × (2 × 18.1 × 2) | from the side clamps' tops (band 101.9) to the ceiling, along ±18.4, ring 88 | metalLight | 2 |
| Cable clamps | 2 × (4 × 2 × 4) | at the ceiling | metalDark | 2 |
| Ceiling board | 44 × 1 × 24 | band 119-120, ring 76-100 | board | 1 |
| Board traces and pads | a cross from the socket: 2 runs of 17 along the ring, 2 of 8 across (1 × 0.4), collinear in pairs; 4 pads 2 × 0.4 × 2 at the ends | the board's underside | traceNeon / metalLight | 8 |
| Rise plate | 8 × 0.4 × 2, unseen | band 34, ring 72-74 (in front of the core, 3 in front of the rings' plane) | – | 1 |
| Light posts | 2 × kit LightPost | along ±24, ring 70, yaw 180 | (kit) | 10 |
| **Total** | | | | **≈ 77 parts**, 2 bulbs, 2 emitters |

Changes against v001: the rings' colour (M1); R2's two top clamps are gone, because from the middle floor they merged with R3's side clamps into one dark lump at 10-12.8° across (S12); the plaza outline is gone, because 0.2-tall traces were 0.15° from the bottom floor and hidden from the other two (S16); the slot is 8 × 3 (S17); the rising squares start in front of the rings (S4).

**Why this shape.**
- **Top floor:** the strip sees only band 101.6-120 at ring 88. There R3 is a peak of two lit bars meeting at a socket, with a cable down each side: 21.5° × 8.2° for the diamond, 22.2° × 10.2° with the cables. No horizontal edge lies between band 102 and 116 (CP2 lesson 2: Crystal Falls' crown band at 7-15 under read as a bar).
- **Middle floor:** R2 from band 58.6 up: 25.3° × 20.6° (135 × 110 px on a phone), R3 inside and above it, 19° tall.
- **Bottom floor:** R1 and the core: 24.1° × 19.3° (129 × 103 px). **The mass 25-45 studs above the floor** (band 29-49): R1's upper half, the core cap, R1's top clamps and the conduits. The slot is 5.3° × 2.0° (28 × 10 px).
- **Close view S** (bottom floor, ring 56): fins, ports and plinth steps at eye height, 14 studs away (lesson 13).
- **You can see through all three:** R1's opening is 20 (the core fills its lower half), R2's 28, R3's 14 on a side.
- **Clearance:** the nearest Reactor parts are the low step's pit face (ring 70) and the light posts' heads (68.4 from the axis, at along ±24). The biome's nearest parts are still the street spots and the columns' bases (66.5); the dig cylinder is 64.

**BandTests expectations** (head eye; R3's bars carry `Element = "leadTop"`, R1, R2 and the core `"lead"`): see 21.2. The lesson "lead seen 50% or more from the top floor" was written for hanging leads. A lead that stands on the street cannot reach it: the top floor's sightline hides everything below band ~102. **Target instead: leadTop at least 30% from the top floor (computed 33%).**

**Lights:**
- ReactorCoreLight: 8 in front of the core's middle (band 24), range 40, brightness 1.2, colour C.glow.
- ReactorTopLight: 3 in front of R3's middle (band 97.6), range 36, brightness 1.0.

**Emitters:** ReactorRise on the rise plate (in front of the rings: in v001 the squares rose inside R1's and R2's bars and died in the slab), ReactorSparks on the socket. Section 14 has the numbers.

### 6.2 Signal Stack (rooftops, 84°, ring 112)

| Part | Size | Where | Colour | Parts |
|---|---|---|---|---|
| Base | 20 × 8 × 16 | band 52-60 | metalDark | 1 |
| Doors | 2 × (4 × 6 × 0.4) | its pit face, along ±5 | glass | 2 |
| Cube 1 | 16 × 12 × 14 | band 60-72, along +2 (−6 to 10) | metal | 1 |
| Open rack | 4 posts 2 × 5 × 2 at along −5 and 3, 5 in front of and behind the middle; a plate 10 × 1 × 12 at along −1 | posts band 72-77, plate 77-78 | metalDark | 5 |
| Cube 2 | 14 × 12 × 12 | band 78-90, along −3 (−10 to 4) | metalDark | 1 |
| Cube 3 | 10 × 10 × 10 | band 90-100, along +1 | metal | 1 |
| Windows | 2 × 2 × 0.4 on 4-stud cells of each cube's pit face. Lit: cube 1 (col 1 row 2), (4, 1), (3, 3); cube 2 (2, 1), (3, 3); cube 3 (1, 2). Blink windows (glass): (1: 2, 1), (2: 1, 2), (3: 2, 1) | rows from the top | windowNeon / glass | 9 |
| Blink hosts | 3 unseen cubes of 0.2 at the blink windows' centres | | – | 3 |
| Edge lines | 2 × (1 × 12 × 0.4) | cube 1's left and cube 2's right pit-facing corner | traceNeon | 2 |
| Mast | 2 × 8 × 2 | band 100-108 | metalLight | 1 |
| Dish | 3 stepped slabs 12 × 1 × 12, 9 × 1 × 9, 5 × 1 × 5, turned 40° to the pit, centred near band 108; horn 1 × 4 × 1; tip 1 × 1 × 1 | top at band ~114 | dish / metalLight / windowNeon | 5 |
| **Total** | | | | **≈ 31 parts**, 1 bulb, 3 emitters |

- **The rack (S12):** the posts now stand where cube 1 (along −6 to 10) and cube 2 (along −10 to 4) overlap (−6 to 4), one stud in. Each post carries cube 2; in v001 two posts carried nothing and cube 2 overhung by 4.
- **Shape:** the cubes sit off-centre (+2, −3, +1 along) with the open rack between the first two. It reads as offset boxes with a gap, not Wafer Cliffs' centred layer stack.
- **The dish** is turned 40°, so the top floor sees its face, not an edge, at the eye line.
- **Views:** top floor 5.8° × 6.8° (mast and dish; v001 said 9.2° wide, S17); middle floor the cubes 7.9° × 19.3°; bottom floor 21.5° tall.
- **Light:** SignalLight 30 above the rooftop and 10 towards the pit, range 34, brightness 0.9, colour (255, 176, 96).

### 6.3 Drone Dock (rooftops, 252°, ring 110)

| Part | Size | Where | Colour | Parts |
|---|---|---|---|---|
| Tower posts | 4 × (2 × 56 × 2) at the corners of a 12 × 12 square | band 52-108 | metal | 4 |
| Floors | 4 × (12 × 1 × 12), open between | tops at band 66, 80, 94, 108 | metalDark | 4 |
| Shelves | 4 × (10 × 1 × 10), cantilevered | tops at band 64 (pit side), 78 (clockwise), 92 (pit side), 106 (counter-clockwise) | metalDark | 4 |
| Brackets | 4 × (2 × 3 × 2) under the shelves | | metal | 4 |
| Shelf lights | 4 × (10 × 0.6 × 0.6) | each shelf's outer edge | traceNeon | 4 |
| Mast, beacon | 2 × 6 × 2; 2 × 2 × 2 | band 108-114, 114-116 | metalLight / windowNeon | 2 |
| Beacon blink host | 0.2 cube at the beacon's centre | | – | 1 |
| Drones | kit Drone × 2: parked on shelf 1 (yaw 20), lifting 3 over shelf 3 (yaw 300) | | (kit) | 20 |
| **Total** | | | | **≈ 43 parts**, 1 bulb, 2 emitters (beacon blink, wash) |

- **Views:** top floor 5.9° × 7.9°; middle floor 27.3° tall.
- **The top shelf** (band 106) and the top floor (band 107-108) sit 12-14 under the ceiling, just under the trap zone; each is 10-12 wide and 1 thick, a lip on an open frame, not a mass.
- **Light:** DockLight 34 above the rooftop and 9 towards the pit, range 36, brightness 0.9.

### 6.4 Screen Gate (rooftops, 310°, ring 112)

| Part | Size | Where | Colour | Parts |
|---|---|---|---|---|
| Feet | 2 × (10 × 2 × 10) | band 52-54, along ±20 | metalDark | 2 |
| Pylons | 2 × (8 × 52 × 8) | band 52-104, along ±20 | metal | 2 |
| Pylon edge lines | 2 × (1 × 28 × 0.4) | each pylon's inner pit-facing corner, band 52-80 | traceNeon | 2 |
| Lintel | 48 × 16 × 8 | **band 80-96** (S2: was 88-104) | metalDark | 1 |
| Screen | 40 × 12 × 0.4 | the lintel's pit face, band 82-94 | screenOff | 1 |
| Chevron pixels | 10 × (3.6 × 3.6 × 0.4) on a 10 × 3 grid of 4-stud cells. Row 1: cols 1, 2, 9, 10. Row 2: 3, 4, 7, 8. Row 3: 5, 6 | a down-pointing chevron; row centres at band 92, 88, 84 | windowNeon | 10 |
| Trail pixels | 4 × (3.6 × 3.6 × 0.4): (3, 1), (8, 1), (5, 2), (6, 2) | above the chevron's arms | screenDim | 4 |
| Caps | 2 × (6 × 8 × 6) | on the pylons, band 104-112 | metalLight | 2 |
| Antennas | 2 × (2 × 4 × 2) | band 112-116 (S13: were 1 wide) | metalLight | 2 |
| Blink hosts | 2 cubes of 0.2 at cells (5, 3) and (6, 3) | | – | 2 |
| **Total** | | | | **≈ 28 parts**, 1 bulb, 2 emitters |

- **Top floor (S2):** the lintel (band 80-96) is out of sight. The top floor sees two capped towers with sky between them: 22.4° × 7.7° overall, each tower 3.7° × 7.9°. In v001 the lintel's top 4.5 studs were a 22.6° × 2.1° bar just above the floor's edge, the "band on the horizon" of CP2 R3:63.
- **Middle floor:** the whole screen at 6.7-12.2° up, 19.0° × 5.5° (101 × 29 px); the arch's opening (32 × 28, band 52-80) 15.2° × 11.6° shows the ring-128 wall through it.
- **The chevron** points down at the pit: a playful "dig deeper". Option for Max: a pixel Blinktail Fox face with the same cell budget.
- **Light:** GateLight 30 above the rooftop (band 82, at the screen) and 6 towards the pit, range 34, brightness 0.8.

---

## 7. Flow features

### 7.1 Two light columns by the elevator rail

- **Where:** along ±16 from north's middle, ring 67 (66-68), from the street to the ceiling.
- **Parts each:** base 4 × 4 × 4 (band 4-8, ring 65-69, metalDark); beam 2 × 110 × 2 (band 8-118, glowNeon, transparency 0.75, `LF_AllowOverlap`); collars 3 × 1 × 3 at band 36 and 68 (metalDark); cap 2 × 2 × 2 (band 118-120, metalDark). 5 parts each, plus one rising-squares emitter on the base.
- **Why ±16:** the landing's name signs fill along 4.4-14.8 at band 113-119 and the depth plates 4.2-11.2; columns at ±6 would vanish behind them. At ±16 they frame the deck (edge at 15) and the rail, at ±13.4° from the pit's centre.
- **Views:** top floor two lit lines 1.4° × 10.4° either side of the landing; middle floor 38.6° tall; bottom floor the full height.
- **Clearances (computed):** the hang posts at 13.4-15 touch without overlap; the base's inner corner is 66.5 from the axis; the columns pass behind the north pit-boundary panels (ring 64-65) and do not pierce the deck.
- **Particles (fixed):** v001's ColumnRise lived 14-18 s at 6-8 studs/s, up to 144 studs of travel from band 8. That passes the ceiling (band 120) and the 8-stud slab and comes out on Wafer Cliffs' lower terrace. Lifetime is now 11-13.5 s: at most 108 studs, to band 116.

### 7.2 The square fall (north wall, 30°)

It sits at 30°, off the rail: at 0° the rail's yellow rack would cover a 10-wide fall exactly, and at 15° the right light column would stand in front of it.

| Piece | Size | Where | Colour | Parts |
|---|---|---|---|---|
| Spout (the source lip) | 12 × 8 × 8; hood 14 × 2 × 10; slot 8 × 1 × 0.6 on its pit face | on the deck at its lip, band 100-108 (hood 108-110), ring 128-136; slot at band 100.5-101.5 | metalDark / metal / fallA | 3 |
| Upper strip | 10 × 48 × 1 | band 52-100, 0.4 in front of the deck's lip (ring 125.6-126.6) | screenOff | 1 |
| Upper drops | 12 drops of 2 × 6 × 0.6 (three squares tall, one part), 3 per column, in 4 columns at along −3, −1, 1, 3; a 2 × 2 × 0.6 trail square above each | rows of 2 studs from the top; a drop's band by its middle row: rows 1-8 fallA, 9-16 fallB, 17-24 fallC | fallA/B/C / fallTrail | 24 |
| Trough | 2 rails 1 × 1 × 31.6; floor 8 × 0.4 × 31.6; 3 lit squares 2 × 0.4 × 2 | across the rooftop (ring 95-126.6, band 52-53.4) | metalDark / screenOff / fallB | 6 |
| Lower strip | 10 × 48 × 1 | band 4-52, 0.4 in front of the rooftop's lip (ring 93.6-94.6) | screenOff | 1 |
| Lower drops | 12 drops, 12 trail squares | as above | fallA/B/C / fallTrail | 24 |
| Collector (the basin) | 14 × 2 × 10 box; inner plate 10 × 0.4 × 6; 5 lit squares 2 × 0.4 × 2; 4 foam squares 2 × 1 × 2 along the strip's foot | street, band 4-6, ring 83.6-93.6 | metalDark / screenOff / fallA-C / foam | 11 |
| Emitter plates | an unseen plate at the slot and one at the rooftop's lip (drops); the splash uses the collector's inner plate | | – | 2 |
| **Total** | | | | **≈ 72 parts**, 3 emitters |

**Drop pattern** (S3; per column, the first row of each drop, counted from the top; the trail square is the row above it):
- upper: col 1: 3, 12, 19; col 2: 7, 15, 22; col 3: 2, 10, 17; col 4: 5, 14, 21.
- lower: col 1: 6, 13, 21; col 2: 2, 10, 18; col 3: 5, 14, 20; col 4: 3, 9, 17.
- No row holds more than two lit drops, and no two columns repeat a rhythm.

- **Why (S3):** v001's 2-stud squares lit 13% of each strip; at 90-140 studs a square was 4-5 px on a phone, and the screenDim trail rendered as light as the lowest band. Drops now light 30% of each strip (144 of 480 studs²), in three brighter bands (0.70 / 0.64 / 0.57), with a trail at 0.47 between them and the strip (0.40). A drop is 0.8-1.1° × 2.5-3.1° (4-5 × 13-16 px).
- **Flow, so exempt from G1** like the light columns (`GlowExempt = true` on the model).
- **It never reaches the dig floor:** the collector's front is at ring 83.6.
- **The trough** is hidden from all three floors (critique M5). It stays for continuity (the fall must run from the spout to the basin), but its emitter (FallSlide) is gone.
- **Views:** middle floor the upper strip 4.2° × 19.0° (22 × 101 px); bottom floor the lower strip 5.4° × 25.0° (29 × 134 px); top floor the spout only.

### 7.3 Four light strips (ceiling to street)

Each strip is a trace 2 wide (traceNeon, 0.4 proud). A pad 4 × 0.6 × 4 (metalLight) sits at every jog, at the backdrop's foot and at the street end; a pad 4 × 4 × 0.6 stands on the cliff face just under each cap's lip.

| Strip | Angle | Route | Ends at |
|---|---|---|---|
| S1 | 48 | straight down the backdrop, across the deck, down the ring-128 wall, across the rooftops, down the ring-96 wall; on the street it jogs 8 counter-clockwise | animal spot at 42 |
| S2 | 135 | straight all the way | spot 135 |
| S3 | 210 | jogs 12 counter-clockwise halfway across the deck and 12 back on the rooftops (a Z) | spot 210 |
| S4 | 280 | straight; on the street it ends in a **T**: a bar 12 long along the ring at ring 74, a pad at each end (M7) | spot 280, in front of the bar's middle |

**Segments (S11: on the cliff faces, stepping round each lip):**
- backdrop: band 100-120 at ring 159.6 (20);
- deck run: band 100-100.4 from ring 159.6 to the deck's lip at 127 (with the deck jog);
- the deck's lip: down its pit face at ring 126.6, band 96-100 (4); a step 2 × 0.4 × 1.4 under the cap's 1-stud overhang (ring 126.6-128, band 95.6-96); an upright pad on the cliff at band 92-96;
- ring-128 cliff: band 52-96 at ring 127.6 (44);
- rooftop run: band 52-52.4 from ring 127.6 to the rooftop's lip at 95 (with the roof jog);
- the rooftop's lip: down its pit face at ring 94.6, band 48-52 (4); a step under the overhang (ring 94.6-96, band 47.6-48); an upright pad on the cliff at band 44-48;
- ring-96 cliff: band 4-48 at ring 95.6 (44);
- street run from ring 95.6 to ring 74 (with the street jog), then an end pad at ring 72-76, or S4's T.

In v001 the upright runs stood 0.4 in front of the cap lips, so 44 studs of each run floated 1.4 in front of the cliff (critique S11).

- **14-22 parts each (S2 14, S4 16, S1 18, S3 22): 70 in all.**
- **Views:** top floor the backdrop run, 0.7° × 6.7° (a lit line on the skyline); middle floor the ring-128 run, 0.8° × 17.3°; bottom floor the ring-96 run, 1.1° × 22.7°. Every compass look from every floor holds at least one strip.
- **Lesson 7 (each direction different):** the four routes differ (L, straight, Z, T).
- **G3:** S4 is one line now; its T's arms are in line with each other.

---

## 8. Walls

### 8.1 Towers of the machine city

Each tower is three models at one angle: a front on the street's wall (ring 96), a front on the rooftops' wall (ring 128) and a top on the skyline deck. It reads as one building stepping back through three levels ("towers start on the street and pass through all three levels").

| Tower | Angle | Width | Street front (band) | Rooftop front (band) | Top w × h × d (band) | Antenna (to band) | Lit edge |
|---|---|---|---|---|---|---|---|
| T1 | **62** | 16 | 4-48 | 52-88 | 12 × 10 × 12 (100-110) | 7 (117), beacon to 119 | left |
| T2 | 104 | 12 | 4-40 | 52-96 | 10 × 12 × 10 (100-112) | – | right |
| T3 | 238 | 14 | 4-44 | 52-92 | 12 × 8 × 12 (100-108) | 6 (114), beacon to 116 | left |
| T4 | **267** | 12 | 4-48 | 52-84 | 8 × 12 × 10 (100-112) | 5 (117), beacon to 119 | right |
| T5 | **343** | 12 | 4-44 | 52-92 | 10 × 8 × 10 (100-108) | 6 (114), beacon to 116 | left |

- T1, T4 and T5 moved 1-3° so each front stays on one flat side of the 24-gon (critique M6, section 8.4).
- **A front:** a slab `width × height × 2`, 2 proud of its wall, in facade with the strong tile on its pit face (`Art.tileWall`); a cornice `(width + 1) × 1 × 2.6` (metalDark) on top; one lit edge 1 wide (traceNeon) up the named edge; windows 2 × 2 × 0.4 (windowNeon) on 4-stud cells in rows every 8 studs (window middles at 6, 14, 22, 30, 38 above the foot), about a third lit, never side by side, picked by `Random(404)`. Unlit cells get no part.
- **A top:** the block in facade, its pit face 2 behind the deck's lip (ring 130); a cap 2 smaller and 1 tall (metalDark); two lit windows; an antenna **2 × h × 2** (metalLight; S13) with a beacon **2 × 2 × 2** (windowNeon). T1's and T4's antennas are one shorter than v001's so the bigger beacon still ends at band 119, 1 under the ceiling. Beacon blink emitters go on T1 and T3, each on a 0.2 host cube.
- **Count:** about 23 parts per tower, 115 in all, plus 10 Textures.
- **Views:** T1's street front from the bottom floor 22.8° tall; T2's rooftop front from the middle floor 5.0° × 17.4°; T1's top and antenna from the top floor 4.8° × 7.6° (25 × 40 px).
- **Glow:** 12.5% on a 12 × 40 front. **No tower stands behind the Reactor (160-200).**

### 8.2 Low fronts between the towers (critique M4)

v001 dressed 17% of the street wall and 15% of the rooftop wall. The rest, 83-85%, was bare palette wall, 30-40% of every middle and bottom view: CP2's "three-quarters bare wall" again. The bible asks for "a buried toy machine city of chunky dark blocks".

**48 low fronts** (20 on ring 96, 28 on ring 128) stand between the towers. Same look as a tower front (facade slab 2 proud, strong tile, cornice, windows), no top.
- **Lit only inside the five places; dark in the gaps; none behind the Reactor (160-200).** The critic's list lit seven fronts that stand in gaps (122.6, 274.7, 283.9 on ring 96; 54.7, 219.9, 273.3, 283.6 on ring 128); they are dark here.
- **Each stays on one flat side of the 24-gon, at least 1 stud from every other wall piece** (towers, alcoves, strips, the fall), checked by `walls.py`. No two neighbours have the same height.
- **Edge lines:** 13 lit fronts at least 12 wide and 20 tall get one edge line (traceNeon, 1 wide, full height) on the named side, where no other glow line on that wall lies within 16 studs (G3). Five on ring 96, eight on ring 128 (computed); `fronts()` asserts the gap.
- **Coverage:** with the towers, alcoves, strips and fall, **48% of ring 96 and 51% of ring 128.** Places are about two-thirds covered, gaps about a third.
- **Count:** 96 slabs and cornices, 48 lit windows, 13 edge lines: **about 157 parts** and 48 Textures.
- **Views:** a 16 × 36 front on ring 96 from the bottom floor 8.6° × 19.0° (46 × 102 px); a 12 × 32 front on ring 128 from the middle floor 5.0° × 12.5°. A window is 0.8-1.1° (4-5 px): lit points, not shapes.
- **Glow:** 12% at most (a 12 × 20 front with two windows and an edge line).

The list (angle, wall 1 = ring 96 / 2 = ring 128, width, height above the wall's foot, lit windows, edge side) is in section 18 (`fronts`).

### 8.3 Alcoves (8) and street spots (4): 12 animal spots

The alcoves use `Biome.alcove` (BiomeBuild L409-424) with B02's sizes: recess 8 × 7 × 0.6 (recess); ledge 9.4 × 1 × 3.2 (cap); arch 9.4 × 1.4 × 1 (metalLight); spot 3 × 0.3 × 3 (pop). Biome04 adds a lamp under each arch: 4 × 0.6 × 0.4, windowNeon.

| # | Angle | Wall (foot) | Ledge band | Floor it serves |
|---|---|---|---|---|
| 1 | **41** | ring 96 (street, 4) | 10 | bottom (eye 11.74): 5.0° × 5.0° |
| 2 | 224 | ring 96 | 34 | bottom (raised look) |
| 3 | **44** | ring 128 (rooftops, 52) | 58 | middle, below the eye |
| 4 | 122 | ring 128 | 82 | middle, above the eye |
| 5 | 226 | ring 128 | 70 | middle (eye 67.74): 3.8° × 3.4° |
| 6 | **289** | ring 128 | 70 | middle |
| 7 | **139** | ring 160, **in a deck front** (face at ring 158) | 108 | top (head 108.5) |
| 8 | 326 | ring 160, **in a deck front** | 108 | top |

- Alcoves 1, 3, 6 and 7 moved 1-8° so they stay on one flat side (M6).
- **Deck fronts (S7):** alcoves 7 and 8 sat on the backdrop among the far-city outlines: a pale arch and ledge said "near wall" where the far city said "far away". Each now sits in a building front on the deck: facade 14 × 16 × 2, band 100-116, ring 158-160, strong tile, with a cornice 15 × 1 × 2.6 (metalDark). The alcove's face is the front's face (`Biome.onWall` with proud 2). From the top floor a deck front is 4.7° × 5.4° (25 × 28 px). 2 parts and a Texture each.
- **Three walls and six heights,** so at any depth some spots sit just above eye level.
- **Street spots:** at 42, 135, 210 and 280, ring 68 (66.5-69.5), each where a light strip ends. The glowing line leads the eye to the animal, and the spots sit in the quiet gaps.
- **The count is 12** (WorldChecks wants 8-12).

### 8.4 The corner rule (critique M6)

`Biome.onWall` (BiomeBuild L367-371) puts a piece on the nearest flat side, at along = ring × tan(angle − side). It does not check the piece's width. Past a corner the piece runs into the next side's face. Every wall piece in Biome04 calls `fits()` (section 19) with its slab's width: towers, low fronts, deck fronts, alcoves (9.4), far towers, strips (their 4-wide pads) and the fall's strips. With a 0.5 margin, a cornice one stud wider still ends at the corner at most.

Moves (computed; half a side is 12.64 at ring 96, 16.85 at 128, 21.06 at 160):

| Piece | v001 angle | Past the corner | v002 angle | Fit (along) |
|---|---|---|---|---|
| Alcove 3 (ring 128) | 52 | 3.56 | 44 | −6.9…2.5 |
| Alcove 6 (ring 128) | 292 | 3.56 | 289 | 4.3…13.7 |
| Alcove 7 (ring 160) | 142 | 3.28 | 139 (deck front at ring 158: 4.1…18.1) | 6.5…15.9 |
| Alcove 1 (ring 96) | 40 | 0.46 | 41 | −11.4…−2.0 |
| Far tower (ring 160, 10 wide) | 8 | 3.58 | 12 | −13.4…−3.4 |
| Far tower (ring 160, 8 wide) | 216 | inside the 0.5 margin | 215 | 10.0…18.0 |
| T1 street / roof (16 wide) | 64 | 2.07 / 0.10 | 62 | −4.7…11.4 / −3.5…12.5 |
| T5 street / roof (12 wide) | 340 | 1.76 / 0.35 | 343 | −9.4…2.7 / −10.5…1.5 |
| T4 street (12 wide) | 266 | 0.07 | 267 | −11.0…1.0 |

---

## 9. Ceiling: circuit boards, slab traces and cable bundles

- **The slab:** the ceiling colour with the strong tile (`ceilingTile = true`).
- **Three clusters, each its own shape (S8):** Server Row has five boards including one 28 × 16; the Drone Dock three boards of 16 × 12, 20 × 20 and 24 × 12; the Screen Gate three boards and one five-cable bundle. v001 used the same 20/24/20 triplet three times.
- **Keep-outs:** nothing over the landing (0 ± 22° inside ring 100). Nothing within 20 studs of the Reactor: its own board is its only ceiling piece, and the nearest other ceiling piece (the bundle at 230) is about 70 studs from R3.

**Boards** (angle, ring, width along × depth across). Each is a plate 1 thick (band 119-120) with one L of trace (traceNeon, 1 wide, 0.4 thick), 2 pads 2 × 0.4 × 2 (metalLight) at the L's start and corner, and a chip 4 × 1.6 × 4 (chip) under it: 6 parts.

| Cluster | Boards |
|---|---|
| Server Row (E) | 1 (64, 80, 16 × 12), 2 (84, 80, 16 × 12), 3 (74, 100, 28 × 16), 4 (104, 90, 20 × 14), 5 (122, 80, 16 × 12) |
| Drone Dock (W) | 6 (232, 80, 16 × 12), 7 (248, 98, 20 × 20), 8 (264, 82, 24 × 12) |
| Screen Gate (NW) | 9 (292, 80, 20 × 14), 10 (308, 100, 24 × 16), 11 (320, 82, 16 × 12) |

- **The L:** a run along the ring 0.3 of the depth behind the board's middle, then a run across towards the pit. On a board that feeds a slab trace, the along-run goes from its far end (0.35 of the width) to the trace's along, and the across-run reaches the board's pit edge, where the slab trace continues it. On the other boards the along-run covers 0.7 of the width and the across-run 0.6 of the depth.
- No two boards overlap (computed).

**Slab traces (S10).** Seven glow traces on the slab's underside, from a board's pit edge to the slab's inner edge (ring 66), where they meet the trim's own glow line. traceNeon 1 wide, 0.4 proud; one 2 × 0.4 × 2 pad (metalLight) at each turn and at the end.

| Trace | From board | Along | Route | Ends at (ring 66) |
|---|---|---|---|---|
| 1 | 3 | 0 | straight, 26 | 74° |
| 2 | 4 | 0 | 7 in, a jog of −6 at ring 76, 10 in | 98.8° |
| 3 | 7 | 0 | 12 in, a jog of −6 at ring 76, 10 in | 242.8° |
| 4 | 8 | +6 | straight, 10 | 269.2° |
| 5 | 9 | −6 | straight, 7 | 286.8° |
| 6 | 10 | 0 | 14 in, a jog of −4 at ring 78, 12 in | 304.5° |
| 7 | 11 | +4 | straight, 10 | 323.5° |

- **Checked (computed):** no slab trace crosses a board; the nearest other board edge is 5 studs away (trace 1 passes between boards 1 and 2); no two traces come within 16 studs; none enters the landing keep-out or the Reactor's arc.
- **What they do:** from the middle and bottom floors' raised views and the up views (the ceiling at 16-54° up) the boards read as a connected circuit that runs out to the trim. From the top floor the ceiling is a 3.4°-tall strip, so the traces there are small ticks; first sight from the top floor is carried by the bundles and R3.
- **26 parts.** The board coverage is still about 4% of the ceiling; the traces, not more boards, carry the circuit look.

**Bundles,** each hanging from a board (angle, ring, kind):

| Cluster | Bundles |
|---|---|
| E | (64, 80, C) on board 1, (84, 80, A) on board 2, (122, 80, B) on board 5 |
| W | (230, 80, A) and (236, 82, C) on board 6, (268, 82, B) on board 8 |
| NW | (294, 80, D) on board 9 |

- **Kinds** (cable length under the clamp): A: three cables of 8, 13 and 6. B: two of 14 and 10, plus a squared loop 12 down, 6 across, 12 up. C: four of 16, 11, 7 and 13. **D (new): five of 15, 9, 12, 6 and 14 on a clamp 12 × 2 × 4.**
- **Parts:** clamp 8 × 2 × 4 (metalDark); cables 1.6-2 square (cableA/B/C); a plug 2.4 × 2 × 2.4 (metalDark) on each cable's end, with a tip 1 × 0.6 × 1 under it (traceNeon and windowNeon by turns).
- **Drops** (clamp, cable and plug): 10-19 studs. Bottoms at band 101-110: the bundles cross the eye line as vertical masses. The loop's bottom bar (6 × 1.6) is at band 104.4, below the trap zone, and short. Lengths differ inside every cluster.
- **NW's one bundle hangs at 294, not over the Gate:** a bundle at 308 would have filled the sky between the Gate's two towers.
- **Clearances (computed, centre to centre):** a bundle is at least 11.6 studs from a cube and 12 from a drone. Cube 3 moved from 118/74 to 114/72: at 118 it stood about a stud from the B bundle under board 5 (122, 80).
- **Views:** a 20-stud bundle at ring 80 is 3.7° × 10.9° from the top floor (20 × 58 px); the D bundle 6.2° × 10.9°.
- **Counts:** 11 boards (66 parts), 7 slab traces (26), 7 bundles (82): **174 parts.**

---

## 10. Floating

- **Drones** (kit Drone, "a body and four slabs"), within 20 studs of the ceiling, each with a blink emitter on a host cube at its eye. **Banked and pitched (S1):** seen level, a flat drone was a 40 × 14 px dash centred on the eye line. Banked 24° and pitched 8°, the rotor plane shows about 5 studs tall.
  - D1 (222, ring 84, band 110, yaw 300, scale 1.4, roll 24, pitch 8) and D2 (240, 94, 112, yaw 30, 1.3, roll −24, pitch 8): leaving the Dock.
  - D3 (40, 76, 108, yaw 200, 1.4, roll 24, pitch −8): coming in at the Arrival.
  - From the top floor, banked, D1 is 7.1° × 5.2° (38 × 27 px) and D3 7.8° × 5.6° (41 × 30 px); level they were 2.7-2.9° tall. With the two at the Dock and the three parked on RoofPads, there are 8 drones in all.
- **Hoops:** three square rings, bar 2, 1 deep, in drone colour, facing the pit, each lit only at its 4 outer corners (pips 1 × 1 × 1.2, traceNeon): (250, ring 98, middle band **106**, outer 12), (248, 88, 106, 10), (246, 78, 108, 8). Hoop 1 rose 2 studs: at band 104 it touched the lifting drone's rotors (top at band 98; S12). The line of shrinking frames out of the Dock reads as a tunnel and echoes the Reactor. From the top floor hoop 1 is 6.2° × 6.0°. 8 parts each.
- **Tumbling cubes** (the bible's "slowly turning cubes"): (92, ring 76, band 104, side 4), (100, 82, 110, side 3), (**114, 72**, 100, side 4).
  - Each is screenDim, frozen mid-tumble at (20°, 30°, 0) with a lit belt round its middle (traceNeon, 0.6 tall, 0.2 wider than the cube). v001's (35°, 45°) stood them on a corner, as small diamonds echoing R3 in the E look (S14).
  - One sparkle emitter sits on an unseen plate among them.
- **Street motes:** three unseen plates 40 × 1 × 24 at band 8, ring 80, at 84, 252 and 310: rising light squares (the bible's particle).

---

## 11. Terraces: prop kit and story groups

### 11.1 Kit (ReplicatedStorage.WorldKit.GlowCircuit)

Rows are in section 18. The front is −Z; yaw 180 faces the pit. Poles, masts, skids and arms are now 2 (or 1 for drone parts) wide: a 1-stud pole at 100 studs was 3 px on a phone (S13).

| Model | Size w × h × d | Parts | Glow | Notes |
|---|---|---|---|---|
| LightPost | 3 × 11 × 7.5 | 5 | amber lamp under the head | pole 2 |
| CablePylon | 12 × 17 × 4 | 7 | pip on top | three 2-stud insulators on a cross arm |
| VentBlock | 6 × 5.4 × 6 | 5 | – | cross fan on top, grille at the front |
| **VentTall** | 6 × 9.4 × 6 | 6 | – | a VentBlock on a 4-stud base (M5) |
| ScreenSign | 8 × 12 × 2 | 7 | two pixels (11%) | stepped-corner screen, posts 2 |
| BatteryCube | 4 × 7 × 4 | 5 | 2 of 3 charge bars (16%) | toy battery |
| Antenna | 4 × 15 × 3 | 6 | amber beacon 2 | mast 2, three cross bars |
| PipeRun | 12 × 8.5 × 11 | 7 | – | up, forward, sideways: elbows, never bends |
| HoverPad | 10 × 1.4 × 10 | 9 | 4 corner pips (4%) | kept in the kit; placed only inside PadDrone and RoofPad |
| CrateStack | 8.6 × 8 × 4.4 | 5 | – | three crates, straps |
| SatelliteDish | 8 × ~10 × 8 | 7 | amber tip | neck 2, stepped slabs turned 40° |
| VendingCube | 4 × 6 × 3 | 6 | amber sign, two buttons (11%) | street |
| Drone | 8.6 × 3.4 × 8.6 | 10 | eye (traceNeon) | skids and arms 1 |
| PadDrone | 10 × 4.4 × 10 | 19 | pips and eye | a HoverPad with a parked Drone |
| RoofBox | 8 × 15 × 6 | 5 | window, beacon 2 | deck block, mast 2 |
| **RoofPad** | 10 × 10.4 × 10 | 20 | as PadDrone | a PadDrone on a 6-stud facade plinth (M5) |

**Lifted models (M5).** `VentTall` and `RoofPad` are built in code from another model's rows, raised, on a block (`B04.kitLift`, sketch in section 19), so the config does not repeat 19 rows.

### 11.2 Story groups (each 3 or 5 items) and placements

| Group | Items |
|---|---|
| Corner (5) | VendingCube, LightPost, CrateStack, BatteryCube, PipeRun |
| Kiosk (3) | 2 VendingCubes, LightPost |
| Pylons (3) | 2 CablePylons, CrateStack |
| RoofVents (5) | 2 VentTalls, ScreenSign, Antenna, BatteryCube |
| Pad (3) | RoofPad, CrateStack, Antenna |
| Dish (3) | SatelliteDish (× 1.4), VentBlock, PipeRun |
| SkyDish (3) | RoofBox, SatelliteDish (× 1.2), VentBlock (Server Row's deck) |
| SkyPad (3) | RoofPad, RoofBox, Antenna (the Drone Dock's deck: the parked drone the top floor sees) |
| SkySign (3) | RoofBox, ScreenSign (× 1.2), Antenna (the Screen Gate's deck) |

| Place | Placements (group, angle, ring, terrace) |
|---|---|
| Arrival | Kiosk 18/80/1 |
| Server Row | Pylons 70/80/1, Corner 98/80/1, RoofVents 66/**118**/2, Dish 104/110/2, SkyDish 118/146/3 |
| Drone Dock | Pylons 244/80/1, Pad 238/**118**/2, Pad 266/**118**/2, SkyPad 226/146/3 |
| Screen Gate | Corner 298/80/1, RoofVents 290/**118**/2, SkySign 316/146/3 |

**Rooftop props (critique M5).** From the middle floor the floor's edge hides the rooftops up to 2.3-4 studs above them. v001's parked drones showed 1.0-1.2 studs (2-3 px). Now:
- the rooftop groups stand at ring 118, where the camera's sightline is 2.5 studs above the roof, and every item stays at ring 125 or less, clear of the fronts at 126-128;
- the parked drones sit on RoofPads, their bodies at band 60-62: a RoofPad from the middle floor is 4.5° × 3.9° (24 × 20 px), its drone 4.4° × 2.4°;
- the vents are VentTalls: 3.1° × 3.9°.
- **RoofPad stands at yaw 0, not 30:** at yaw 30 its 10 × 10 pad reached ring 126.8, into the tower and low fronts.
- RoofVents' BatteryCube is at along −14, out −2: at (−12, 0) it overlapped a VentTall by about a stud.
- The main body parts of every terrace-2 item (named in `roofPropParts`) carry `Element = "roofProp"` for BandTests (computed: 73% seen from the middle floor).

- **13 placements, 47 kit models, about 320 parts** (B02 had 36 placements, B01 31).
- **No group stands** under the landing (within 12.5° of north on the street) or in Reactor Square (160-200).
- **Clearances** were checked by angle span against every landmark, tower, front, strip and alcove, and inside each group (computed). The tightest pair is RoofVents' ScreenSign and its first VentTall: 0.2 apart in ring (117.2 against 117.4). propOverlaps shrinks each box by 0.3 a side, so it passes.

---

## 12. Backdrop and far city

- **Bands, top first (M8):** sky1 4 (band 116-120), sky2 4 (112-116), sky3 12 (100-112, tiled). The horizon band is the lightest, and its top edge sits at the top floor's eye: a horizon, not a bar.
- **Far towers:** 11 stepped outlines, 1 thick, two steps (the upper 0.6 of the width), in farTower, standing on the deck's line. **Every one is 12 tall or less, so it stands on sky3 only** (at 0.074 luminance a tower against sky2 would have matched it in L, 0.42 against 0.42-0.47). Each is (angle, width, height above the deck): (12, 10, 12), (42, 8, 9), (56, 12, 12), (92, 6, 10), (124, 10, 12), (150, 8, 8), (206, 12, 11), (215, 8, 9), (284, 10, 12), (296, 6, 10), (350, 8, 9).
  - None stands between 165 and 195, behind the Reactor. None overlaps a strip's backdrop run, a tower top or a deck front (checked by angle span).
- **Rows of small amber windows (S13):** 2 × 2 × 0.4 (windowNeon) at rows 3 and 7 above the deck, a slot every 6 studs along each step, about half of them lit (only lit ones are built): 11 windows. v001's 1 × 1 windows at 172 studs were 0.33°, under 2 px; a 2 × 2 window is 0.7° (3 px), a lit point.
- **Count:** 22 outlines and 11 windows: **33 parts.**
- **View:** a 12-tall far tower is 4.0° × 4.0° from the top floor (21 × 21 px).

---

## 13. Static stand-ins for motion (no runtime scripts)

| Bible wants | Stand-in |
|---|---|
| "Blinking amber windows" (Signal Stack) | A fixed lit pattern, plus three unlit windows with a blink each. A blink is a square particle with speed 0 that lives 0.35-0.6 s, on its own 0.2-stud host cube at the window's centre; rates 0.6, 0.9 and 1.3 per second, so they never pulse together. |
| "A screen showing a slow pattern" (Screen Gate) | A fixed pixel chevron with a dim trail above it (the frozen frame of a downward slide), and blinks on the tip's two cells. |
| "Drones leaving and coming back" | Drones posed along a path: parked (on RoofPads and a shelf), lifting off with a wash, banked through the hoops, coming in banked. Each flying drone has a blink. |
| "Slowly turning cubes" | Cubes frozen mid-tumble, with a lit belt and a sparkle emitter. |
| "Drone blink lights" | Blink emitters (section 14). |
| "Rising light squares" | Emitters in front of the Reactor's core, on the light columns' bases and on three street plates. |
| The fall of glowing squares | A fixed pattern of lit drops banded by height, plus falling-square emitters and a splash. |
| "Humming lights" | Nothing (sound is out of scope). |
| The Reactor's rings "turning" | The top ring frozen at 45° against the two upright rings. |

---

## 14. Particles (23 emitters; the cap is 40)

All use `Biome.emitter` (BiomeBuild L383-404), then a local `tune()` that sets a rotation range and a size spread (the shared helper gives 0-360° and one size curve; CP2 found "evenly spaced dashes", lesson 12). Texture: SquareParticle unless noted. LightInfluence 0 for all. Sizes went up (S4): on a phone 1° is 5.4 px, and v001's 0.3-0.8 studs at 90-140 studs were 2-3 px.

| # | Name (host) | Rate | Lifetime | Speed | Size (spread) | Turn | Other |
|---|---|---|---|---|---|---|---|
| 1 | ReactorRise (rise plate, Top) | 5 | **5.5-8** | 6-9 | **1.6 → 0.8** (0.4) | ±10 | spread 8, spin 15, emission 1; at most 72 studs, to band 106 |
| 2 | ReactorSparks (socket, Bottom) | 2 | 0.8-1.4 | 3-6 | **1.0 → 0.4** (0.2) | 0-360 | spread 70, accel (0, −10, 0), sparkle texture |
| 3-5 | SignalBlink ×3 (host cubes, Front) | 0.6 / 0.9 / 1.3 | 0.35-0.6 | 0 | 2.2 | 0 | amber; fade 0.12 |
| 6-7 | GateBlink ×2 (host cubes at cells 5,3 and 6,3) | 0.5 / 0.8 | 0.4-0.6 | 0 | 3.8 | 0 | amber |
| 8 | DockBeacon (host cube) | 0.7 | 0.25-0.4 | 0 | 2.4 | 0 | amber |
| 9 | DockWash (lifting drone's skid, Bottom) | 4 | 1.5-2.5 | 2-4 | **1.4 → 0.6** (0.2) | ±20 | spread 30, emission 0.6 |
| 10-11 | ColumnRise ×2 (column bases, Top) | 3 | **11-13.5** | 6-8 | **1.4 → 0.7** (0.25) | ±8 | spread 4; at most 108 studs, to band 116 (v001's 144 reached biome 3) |
| 12 | FallUpper (plate at the slot, Bottom) | 7 | 48 / 12.5 ≈ 3.8 | 11-14 | **2.2 → 1.6** (0.3) | ±6 | colours fallA → fallC |
| 13 | FallLower (plate at the rooftop's lip, Bottom) | 7 | ≈ 3.8 | 11-14 | **2.2 → 1.6** (0.3) | ±6 | |
| 14 | FallSplash (collector's inner plate, Top) | 9 | 0.6-1.2 | 4-9 | **1.4 → 0.5** (0.3) | 0-360 | spread 40, accel (0, −30, 0), spin 60 |
| 15-17 | DroneBlink ×3 (host cubes at the eyes) | 1.0 / 1.3 / 0.8 | 0.15-0.25 | 0 | **2.0** | 0 | cyan, amber, cyan |
| 18-19 | TowerBeacon ×2 (host cubes, T1 and T3) | 0.6 / 1.1 | 0.25-0.4 | 0 | **2.0** | 0 | amber |
| 20 | CubeSparkle (unseen plate) | 3 | 1.5-2.5 | 0.5-1.5 | **1.2 → 0.4** (0.2) | 0-360 | spread 180, spin 120, sparkle texture |
| 21-23 | StreetMotes ×3 (plates at 84, 252, 310) | 3 | 8-12 | 1.5-3 | **1.6 → 0.8** (0.3) | ±15 | spread 50, accel (0, 0.4, 0), spin 25; at most 65 studs, to band 73 |

- **FallSlide is gone** (S4, M5): its trough is hidden from all three floors, and its squares would have flown 25-36 studs along a 31.6-stud trough, off the rooftop's lip.
- **Blink hosts:** an emitter spawns over its host's whole box; a 2.2 particle on a 2 × 2 window jumped by up to a stud. Every blink now has its own unseen cube of 0.2 (Transparency 1, `LF_AllowOverlap`, `LF_AllowFloat`): 11 host cubes.
- **No particle leaves the band:** the longest rises (ReactorRise, ColumnRise, StreetMotes) end at band 106, 116 and 73 (computed from lifetime × speed).

---

## 15. Lights (6 PointLights, Shadows off, all on heroes; the cap is 12)

| Light | Where | Range | Brightness | Colour |
|---|---|---|---|---|
| ReactorCoreLight | 8 in front of the core, band 24 | 40 | 1.2 | C.glow |
| ReactorTopLight | 3 in front of R3's middle, band 97.6 | 36 | 1.0 | C.glow |
| SignalLight | Signal Stack, 30 up, 10 out | 34 | 0.9 | (255, 176, 96) |
| DockLight | Drone Dock, 34 up, 9 out | 36 | 0.9 | C.glow |
| GateLight | Screen Gate, 30 up (band 82, at the screen), 6 out | 34 | 0.8 | C.glow |
| Lamp | the landing (shared) | 34 | 0.7 | (255, 226, 170) |

---

## 16. Ambience preset (`BiomeAmbience.luau`)

It starts from the vault's "Neon city", with the ambient kept far above it. The underground rule holds: GlobalShadows off, the sun overhead, ambient carries the walls.

**What changed and why (critique M3 and S6):**
- v001 had Brightness 1 with a strong ColorShift_Top. A top light lights the dig floor's top and every cap top, but not the walls. The decided floor (#1D2434) modelled at L 0.29 against the wall's 0.32: a floor-to-wall distance of 0.05, under rule 3's 0.10. The deck's pale cap top modelled at 0.84, lighter than the rims: a pale band under the skyline in every top-floor look.
- The lift now comes from the Ambient, which lights walls and floor alike. Brightness drops to 0.15.
- **Exposure 0, not 0.2 (S6):** the CP1 Neon chart was taken at exposure 0. At +0.2 (× 1.15 in linear light) the core modelled at #88EBFB with a channel at 251, near clipping, and every chart prediction would shift. At 0 the chart holds. Ambient channels stop at 255, so the blue channel cannot make up the 15%; the cost is small (wall 0.330 against 0.332 at the critic's values).
- The critic's M3 values (Ambient (200, 214, 255), Brightness 0.3, exposure 0.2) are the same light at exposure 0.2. The values below reach the same walls at exposure 0 with a lower top light.

**Model under this preset (computed; first estimates):**

| Surface | v001 preset | v002 preset | Target (21.5) |
|---|---|---|---|
| wall, light squares | 0.316 | **0.330** | 0.28-0.34 |
| wall, dark squares | 0.261 | **0.273** | ≥ 0.20 |
| floor top / dark squares | 0.294 / 0.248 | **0.250 / 0.211** | ≥ 0.22 / ≥ 0.16 |
| floor-to-wall distance | 0.052 | **0.102** (CF calibration suggests ~0.13 rendered) | ≥ 0.10 |
| deck cap top | 0.843 | **0.738** (rims 0.775) | ≤ rims − 0.03 |
| ring face (R1-R3) | – | **0.607** (rims 0.775) | rims − ring ≥ 0.15 |
| ceiling | 0.396 | **0.404** | ≥ 0.26 |
| sky1 / sky3 | 0.380 / 0.493 | **0.399 / 0.517** | ≥ 0.22 / ≥ 0.32 |

Insert after the CrystalFalls preset (BiomeAmbience.luau L56-75), and change L17's order (the WaferCliffs entry comes from the biome 3 spec):

```lua
Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit" } -- top to bottom; biome i is order[i + 1]
```

```lua
	GlowCircuit = { -- from the vault's "Neon city", with the ambient far above its (40, 30, 60). Vertical faces see only the
		-- ambient, so the lift is there: the palette's wall (luminance 0.040) models at L 0.33 and its dark squares at 0.27,
		-- the dig floor (#1D2434, a decided colour) at 0.25, 0.10 from the wall (rule 3). The top light is low: at
		-- Brightness 1 it lifted the floor into the walls and made the deck's pale cap brighter than the Ring Reactor's
		-- rims. Exposure 0: the Neon chart was measured at 0, so its renders hold here. Bloom small and tight, so the rings
		-- keep their open middles. Not tuned in Studio yet (spec v002).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 0.15,
			Ambient = Color3.fromRGB(220, 234, 255),
			OutdoorAmbient = Color3.fromRGB(220, 234, 255),
			ColorShift_Top = Color3.fromRGB(110, 130, 180),
			ColorShift_Bottom = Color3.fromRGB(36, 54, 110),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.28, Offset = 0, Color = Color3.fromRGB(64, 88, 148), Decay = Color3.fromRGB(36, 46, 100), Glare = 0, Haze = 1 },
		grade = { Brightness = 0, Contrast = 0.05, Saturation = 0.1, TintColor = Color3.fromRGB(232, 240, 255) },
		bloom = { Intensity = 0.5, Size = 14, Threshold = 1 },
	},
```

- **Against the recipe and CF:** the ambient is about 4.6 times the recipe's in G; contrast 0.05 (CF 0.1; a lower contrast lifts the darks); saturation 0.1 (CF 0.2) to keep the floor calm; bloom 0.5 / 14 / 1 (recipe 1.2 / 36 / 0.9, CF 0.8 / 30 / 1). Size 14 keeps the halo within about 4 studs at the top floor's distance, so R3's 14-stud opening stays open.
- **Order dependency:** `order[5]` needs `WaferCliffs` at `order[4]`, or a placeholder entry, before any GlowCircuit shot.
- **Tuning order:** 1. Ambient (vertical faces see only this), in steps of 10 per channel, keeping the blue bias. 2. Brightness (tops and the floor). 3. Exposure last, and only if the Neon chart is re-run at the new value.

---

## 17. Budget estimate (computed, `budget2.py`)

| Area | Parts |
|---|---|
| Shell (slab 76, trim 91, cliffs 48, caps 220, backdrop 72) | 507 |
| Landing (shared code) | 25 |
| Ring Reactor | 77 |
| Signal Stack / Drone Dock / Screen Gate | 31 / 43 / 28 |
| Light columns / square fall / light strips | 10 / 72 / 70 |
| Towers (5 × 3 models) | 115 |
| **Low fronts (48)** | **157** |
| Alcoves 32, deck fronts 4, spot markers 12 | 48 |
| Ceiling: boards 66, slab traces 26, bundles 82 | 174 |
| Floating: drones 30 + 3 blink hosts, hoops 24, cubes 7 | 64 |
| Far city | 33 |
| Story groups (13) | ~320 |
| Light bulbs 6, emitter plates 3, beacon blink hosts 2 | 11 |
| **Total** | **≈ 1,780 parts** (range 1,600-2,000) |

- **Textures:** about 256 (shell ~190, landing 6, tower fronts 10, low fronts 48, deck fronts 2). **SurfaceGuis and labels:** 10. **Models:** about 170. **Folders:** about 25.
- **Instances:** about **2,270** (range 2,050-2,550): 23% of the mobile cap. That leaves room for the Blender meshes that replace props later.
- **Lights:** 6, with 0 shadow lights. **Emitters:** 23.
- **Against B01 (2,304 instances) and B02 (3,006):** about the same as B01. The walls now carry the city (M4), and the ground still has 13 story groups instead of 31-36, with empty ground between places.

---

## 18. WorldConfig: Config.B04 in full

**Where:** `gen/WorldConfig.luau`. The world session owns this section; use exact-string edits only (`PHASE3_PLAN.md`).
- Insert after Config.B02's closing `}` (L1572 at 17:06: the line after its `texture = {...}`). If Config.B03 exists by then, insert after Config.B03.
- It goes before `function Config.square` (L1574 at 17:06).
- When biome 3 is built, set `Config.BuiltBiomes = 4` (L974 at 17:06).

```lua
-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 4: GLOW CIRCUIT (BIOME_BIBLE.md; palette from BiomePalette[4]). A buried toy machine city of chunky dark blocks
-- with lit windows, screens and humming lights, in three city levels: the street (ring 64 to 96), the rooftops (96 to
-- 128) and the skyline deck (128 to 160), under a circuit-board ceiling. The darkest biome so far by colour, never
-- black: the palette's wall (luminance 0.040) and the dig floor (0.018) are lifted by the preset's ambient, not by
-- their colours; every other part colour is 0.073 or more.
-- Shape language: open square frames and routed lines. Rings, gantries, shelves and an arch you can see through;
-- cables, pipes and glow traces that run straight and turn at right angles; nothing round, no grid over a surface.
-- Glow only on edges and in sparse lit points: at most a sixth of any object (the square fall and the light columns
-- are flows and exempt), and two parallel glow lines on one surface at least 16 studs ("two tiles") apart. Glow
-- ladder: the Reactor's core, then its rims, then the amber windows (at least 0.05 under the rims), then the rest.
-- Five places with empty ground between them: the Arrival (north), Server Row (east), Reactor Square (south), the
-- Drone Dock (west) and the Screen Gate (north-west). The machine city stands on the walls too: towers and low fronts,
-- lit inside the places, dark in the gaps, none behind the Reactor.
-- Changed against the bible: the three smaller landmarks stand on the rooftops (the skyline deck has 20 studs under
-- the ceiling); the Ring Reactor's top ring is turned 45 degrees and hangs behind the middle ring (a flat ring at the
-- top floor's eye line reads as a bar, CP2); its rings are mid blue-grey so their cyan rims glow; the backdrop is
-- lifted (the bible's top bands render black); eight alcoves are added on three walls; the fall of squares is on the
-- north wall's second side (30 degrees), clear of the rail. NOT COMPARED with the reference game's neon zone: frames 3
-- to 5 never arrived. Names stay placeholders. Neon part colours other than glowNeon are uncalibrated (spec v002 21.4).
-- ---------------------------------------------------------------------------------------------------------------------
Config.B04 = {
	index = 4,
	key = "GlowCircuit",
	name = "Glow Circuit",
	folder = "B04_GlowCircuit",
	seed = 404, -- only the lit windows of the towers and the low fronts use it
	strongTile = true, -- the strong tile, for a dark wall
	ceilingTile = true, -- the slab's underside gets our tile (CP2 review: a near-black ceiling read as a void)
	heroesOnly = false, -- true builds the shell and the four landmarks only (BandTests on the greybox before dressing)
	terraces = {
		{ floor = 4, inner = 64, outer = 96 }, -- the street: the Ring Reactor, vending cubes, cable pylons, animal spots (level with the bottom floor)
		{ floor = 52, inner = 96, outer = 128 }, -- the rooftops: three landmarks, vents, screens, parked drones
		{ floor = 100, inner = 128, outer = 160 }, -- the skyline deck: tower tops, antennas, a group per place (20 studs under the ceiling)
	},
	-- the far wall, top first: { height, colour, tile }. Dark navy to a lighter horizon (the bible's bands, lifted); the
	-- far towers are at most 12 tall, so they stand on the horizon band only
	backdrop = { ring = 160, bands = { { 4, "sky1" }, { 4, "sky2" }, { 12, "sky3", tile = true } } },
	trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "traceNeon", neon = true } }, -- a thin, dim glow line on the ceiling's edge (CP2: the 2-stud stripe was the brightest shape)
	nameSides = { 6, 12, 18 },
	colors = {
		ceiling = Color3.fromRGB(46, 78, 126), -- luminance 0.075; its tiled dark squares 0.041
		trimDark = Color3.fromRGB(52, 76, 122), -- 0.073
		trimMid = Color3.fromRGB(70, 98, 150), -- not the light cap: a 4-stud light ring would run round the top of every view
		plate = Color3.fromRGB(156, 182, 222), -- a light plate with dark letters (contrast 7.5:1; a dark plate rendered black in Crystal Falls)
		plateText = Color3.fromRGB(22, 34, 70),
		sky1 = Color3.fromRGB(52, 76, 124), -- the backdrop, top first: luminance 0.074, 0.100, 0.159 (the bible's #0A1022 to #2A4C9A, lifted)
		sky2 = Color3.fromRGB(60, 88, 146),
		sky3 = Color3.fromRGB(74, 110, 180), -- its tiled dark squares 0.084
		farTower = Color3.fromRGB(52, 76, 124), -- far city outlines: 0.124 darker in Oklab L than sky3, the only band they stand on
		board = Color3.fromRGB(44, 104, 128), -- circuit boards under the ceiling: teal, a step lighter than the slab
		chip = Color3.fromRGB(66, 76, 106),
		metalDark = Color3.fromRGB(62, 78, 112),
		metal = Color3.fromRGB(96, 116, 152),
		metalLight = Color3.fromRGB(150, 168, 198),
		reactor = Color3.fromRGB(124, 142, 178), -- the Ring Reactor's rings: mid blue-grey, so the 1-stud cyan rims glow against them (models 0.17 under the rims)
		facade = Color3.fromRGB(52, 80, 136), -- tower and low fronts on the walls, a step lighter than the wall
		cableA = Color3.fromRGB(66, 78, 110),
		cableB = Color3.fromRGB(96, 108, 138),
		cableC = Color3.fromRGB(56, 108, 124),
		screenOff = Color3.fromRGB(48, 84, 104), -- a screen that is off: dark teal glass, not black
		screenDim = Color3.fromRGB(72, 122, 142), -- a dim pixel
		fallTrail = Color3.fromRGB(60, 104, 126), -- the dim square above a fall drop: between the strip and the lowest band
		glass = Color3.fromRGB(56, 76, 118), -- an unlit window
		drone = Color3.fromRGB(150, 170, 204),
		dish = Color3.fromRGB(168, 182, 206), -- the lightest plain colour on a landmark, still under the rims
		crateA = Color3.fromRGB(128, 102, 80),
		crateB = Color3.fromRGB(96, 112, 134),
		vend = Color3.fromRGB(84, 110, 160),
		pipe = Color3.fromRGB(84, 98, 128),
		recess = Color3.fromRGB(60, 74, 122), -- alcove backs: indigo, not black (0.031 rendered as a hole in Crystal Falls)
		foam = Color3.fromRGB(150, 190, 210), -- the pale squares where the square fall lands, under the rims
		-- Neon part colours. Neon roughly doubles a part colour and clips at 255 (research/render_check_v001.md). Only
		-- glowNeon (the palette's) is measured; each one below needs a row in the Neon chart under this biome's preset.
		coreNeon = Color3.fromRGB(96, 123, 128), -- #BFF6FF x 0.5: the Reactor's core, the brightest glow in the biome (predicted #81DDEE)
		traceNeon = Color3.fromRGB(18, 101, 112), -- glow x 0.44: traces, strips, pips, the trim line (predicted #0092B8)
		windowNeon = Color3.fromRGB(120, 101, 8), -- dim amber: windows, lamps, beacons, the Gate's chevron (predicted #D39200, 0.07 under the rims, hue 77)
		fallA = Color3.fromRGB(20, 110, 122), -- glow x 0.48, 0.45, 0.42: the square fall's three bands, none clipped
		fallB = Color3.fromRGB(18, 103, 115),
		fallC = Color3.fromRGB(17, 97, 107),
	},
	-- The prop kit (ReplicatedStorage.WorldKit.GlowCircuit). The front is -Z (yaw 180 faces the pit). Bodies on the
	-- 2-stud grid; poles and masts 2 wide (a 1-stud pole was 3 px on a phone); trims, pips and glass 0.4 to 1 thick.
	-- Turned parts (dish slabs, drone arms) are placed by eye.
	kit = {
		LightPost = { -- a street lamp: an amber light under a head that reaches forward
			{ "Base", 3, 1, 3, 0, 0, 0, "metalDark" }, { "Pole", 2, 10, 2, 0, 1, 0, "metal" }, { "Arm", 2, 1, 4, 0, 10, -2, "metal" },
			{ "Head", 3, 1, 3, 0, 10, -4.5, "metalDark" }, { "Lamp", 2, 0.4, 2, 0, 9.6, -4.5, "windowNeon", { neon = true } },
		},
		CablePylon = { -- a pylon with three insulators on a cross arm and a small light on top
			{ "Foot", 4, 1, 4, 0, 0, 0, "metalDark" }, { "Mast", 2, 15, 2, 0, 1, 0, "metal" }, { "Arm", 12, 1, 2, 0, 14, -1.5, "metalDark" },
			{ "Insulator", 2, 2, 2, -4, 12, -1.5, "cableB" }, { "Insulator", 2, 2, 2, 0, 12, -1.5, "cableB" }, { "Insulator", 2, 2, 2, 4, 12, -1.5, "cableB" },
			{ "Pip", 2, 1, 2, 0, 16, 0, "traceNeon", { neon = true } },
		},
		VentBlock = { -- a rooftop vent: a box, a fan housing and a cross fan, a grille at the front
			{ "Box", 6, 4, 6, 0, 0, 0, "metal" }, { "Housing", 5, 1, 5, 0, 4, 0, "metalDark" },
			{ "Fan", 4, 0.4, 1, 0, 5, 0, "metalLight" }, { "Fan", 1, 0.4, 4, 0, 5, 0, "metalLight" }, { "Grille", 4, 2, 0.4, 0, 1, -3.2, "glass" },
		},
		ScreenSign = { -- a screen with stepped corners (two crossed slabs) on two posts, two lit pixels
			{ "Post", 2, 6, 2, -3, 0, 0, "metalDark" }, { "Post", 2, 6, 2, 3, 0, 0, "metalDark" },
			{ "Frame", 8, 4, 1, 0, 7, 0, "metalDark" }, { "Frame", 6, 6, 1, 0, 6, 0, "metalDark" }, { "Screen", 6, 4, 0.4, 0, 7, -0.7, "screenOff" },
			{ "Pixel", 2, 2, 0.2, -1.5, 8, -1, "traceNeon", { neon = true } }, { "Pixel", 1, 1, 0.2, 1.5, 9, -1, "windowNeon", { neon = true } },
		},
		BatteryCube = { -- a big toy battery with a charge meter: two of three bars lit
			{ "Body", 4, 6, 4, 0, 0, 0, "crateB" }, { "Terminal", 2, 1, 2, 0, 6, 0, "metalLight" },
			{ "Bar", 2.4, 0.8, 0.4, 0, 1.2, -2.2, "traceNeon", { neon = true } }, { "Bar", 2.4, 0.8, 0.4, 0, 2.4, -2.2, "traceNeon", { neon = true } },
			{ "Bar", 2.4, 0.8, 0.4, 0, 3.6, -2.2, "glass" },
		},
		Antenna = { -- a mast with three cross bars and an amber beacon
			{ "Foot", 3, 1, 3, 0, 0, 0, "metalDark" }, { "Mast", 2, 12, 2, 0, 1, 0, "metalLight" },
			{ "Bar", 4, 1, 1, 0, 6, 0, "metal" }, { "Bar", 3, 1, 1, 0, 9, 0, "metal" }, { "Bar", 1, 1, 3, 0, 11, 0, "metal" },
			{ "Beacon", 2, 2, 2, 0, 13, 0, "windowNeon", { neon = true } },
		},
		PipeRun = { -- a pipe routed at right angles: up out of the ground, forward, sideways; elbows, never bends
			{ "Riser", 2, 6, 2, -4, 0, 3, "pipe" }, { "Elbow", 3, 3, 3, -4, 5, 3, "metalDark" }, { "Run", 2, 2, 8, -4, 5.5, -1.5, "pipe" },
			{ "Elbow", 3, 3, 3, -4, 5, -6, "metalDark" }, { "Cross", 8, 2, 2, 0.5, 5.5, -6, "pipe" }, { "Cap", 3, 3, 3, 5.5, 5, -6, "metalDark" },
			{ "Valve", 2, 1, 2, 0.5, 7.5, -6, "metalLight" },
		},
		HoverPad = { -- a landing pad: a dark slab, a pale square ring and four lit corner pips
			{ "Pad", 10, 1, 10, 0, 0, 0, "metalDark" },
			{ "Ring", 8, 0.4, 1, 0, 1, -3.5, "metalLight" }, { "Ring", 8, 0.4, 1, 0, 1, 3.5, "metalLight" }, { "Ring", 1, 0.4, 6, -3.5, 1, 0, "metalLight" }, { "Ring", 1, 0.4, 6, 3.5, 1, 0, "metalLight" },
			{ "Pip", 1, 0.4, 1, -4.5, 1, -4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, -4.5, "traceNeon", { neon = true } },
			{ "Pip", 1, 0.4, 1, -4.5, 1, 4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, 4.5, "traceNeon", { neon = true } },
		},
		CrateStack = { -- three toy crates with straps
			{ "Crate", 4, 4, 4, -2.2, 0, 0, "crateA" }, { "Crate", 4, 4, 4, 2.2, 0, 0.4, "crateB" }, { "Crate", 4, 4, 4, -0.6, 4, 0.2, "crateA" },
			{ "Strap", 4.2, 0.6, 4.2, -2.2, 1.6, 0, "metalDark" }, { "Strap", 4.2, 0.6, 4.2, -0.6, 5.6, 0.2, "metalDark" },
		},
		SatelliteDish = { -- a small dish of stepped slabs turned 40 degrees to the front, a horn and a lit tip
			{ "Base", 4, 2, 4, 0, 0, 0, "metalDark" }, { "Neck", 2, 4, 2, 0, 2, 0, "metal" },
			{ "Dish", 8, 1, 8, 0, 5.4, 0.6, "dish", { rot = { -40, 0, 0 } } }, { "Dish", 6, 1, 6, 0, 6.1, 0.1, "dish", { rot = { -40, 0, 0 } } },
			{ "Dish", 3, 1, 3, 0, 6.8, -0.4, "dish", { rot = { -40, 0, 0 } } }, { "Horn", 1, 3, 1, 0, 7.2, -1, "metalLight", { rot = { -40, 0, 0 } } },
			{ "Tip", 1, 1, 1, 0, 9.4, -2.6, "windowNeon", { neon = true } },
		},
		VendingCube = { -- a vending cube: a dark window, an amber sign, two lit buttons
			{ "Body", 4, 6, 3, 0, 0, 0, "vend" }, { "Glass", 2.4, 3, 0.4, -0.4, 2, -1.6, "glass" }, { "Slot", 2.4, 0.6, 0.4, -0.4, 0.8, -1.6, "metalDark" },
			{ "Sign", 2.4, 0.8, 0.4, -0.4, 5.2, -1.6, "windowNeon", { neon = true } },
			{ "Button", 0.6, 0.6, 0.4, 1.4, 3.4, -1.6, "traceNeon", { neon = true } }, { "Button", 0.6, 0.6, 0.4, 1.4, 2.6, -1.6, "traceNeon", { neon = true } },
		},
		Drone = { -- a toy drone: a body and four rotor slabs on crossed arms, skids, a lit eye at the front
			{ "Skid", 1, 1, 4, -1.6, 0, 0, "metalDark" }, { "Skid", 1, 1, 4, 1.6, 0, 0, "metalDark" }, { "Body", 4, 2, 4, 0, 1, 0, "drone" },
			{ "Arm", 8, 1, 1, 0, 2, 0, "metal", { rot = { 0, 45, 0 } } }, { "Arm", 8, 1, 1, 0, 2, 0, "metal", { rot = { 0, -45, 0 } } },
			{ "Rotor", 3, 0.4, 3, -2.8, 3, -2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 3, -2.8, "metalDark" },
			{ "Rotor", 3, 0.4, 3, -2.8, 3, 2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 3, 2.8, "metalDark" },
			{ "Eye", 2, 0.8, 0.4, 0, 1.6, -2.2, "traceNeon", { neon = true } },
		},
		PadDrone = { -- a hover pad with a drone parked on it (one model, so the drone stands on the pad)
			{ "Pad", 10, 1, 10, 0, 0, 0, "metalDark" },
			{ "Ring", 8, 0.4, 1, 0, 1, -3.5, "metalLight" }, { "Ring", 8, 0.4, 1, 0, 1, 3.5, "metalLight" }, { "Ring", 1, 0.4, 6, -3.5, 1, 0, "metalLight" }, { "Ring", 1, 0.4, 6, 3.5, 1, 0, "metalLight" },
			{ "Pip", 1, 0.4, 1, -4.5, 1, -4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, -4.5, "traceNeon", { neon = true } },
			{ "Pip", 1, 0.4, 1, -4.5, 1, 4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, 4.5, "traceNeon", { neon = true } },
			{ "Skid", 1, 1, 4, -1.6, 1, 0, "metalDark" }, { "Skid", 1, 1, 4, 1.6, 1, 0, "metalDark" }, { "Body", 4, 2, 4, 0, 2, 0, "drone" },
			{ "Arm", 8, 1, 1, 0, 3, 0, "metal", { rot = { 0, 45, 0 } } }, { "Arm", 8, 1, 1, 0, 3, 0, "metal", { rot = { 0, -45, 0 } } },
			{ "Rotor", 3, 0.4, 3, -2.8, 4, -2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 4, -2.8, "metalDark" },
			{ "Rotor", 3, 0.4, 3, -2.8, 4, 2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 4, 2.8, "metalDark" },
			{ "Eye", 2, 0.8, 0.4, 0, 2.6, -2.2, "traceNeon", { neon = true } },
		},
		RoofBox = { -- a small block for the skyline deck: a lit window, a mast and a beacon
			{ "Box", 8, 6, 6, 0, 0, 0, "facade" }, { "Cap", 6, 1, 4, 0, 6, 0, "metalDark" }, { "Window", 2, 2, 0.4, -2, 2, -3.2, "windowNeon", { neon = true } },
			{ "Mast", 2, 6, 2, 2, 7, 1, "metalLight" }, { "Beacon", 2, 2, 2, 2, 13, 1, "windowNeon", { neon = true } },
		},
	},
	-- Kit models made from another model's rows, raised on a block (Biome04's liftedKit): { source model, lift, block row }.
	-- The middle floor's edge hides the rooftops up to 2.3 to 4 studs above them, so rooftop props stand on plinths.
	kitLift = {
		RoofPad = { "PadDrone", 6, { "Plinth", 10, 6, 10, 0, 0, 0, "facade" } }, -- a parked drone the middle floor sees (body at band 60 to 62)
		VentTall = { "VentBlock", 4, { "Base", 6, 4, 6, 0, 0, 0, "metalDark" } },
	},
	-- The lead landmark: the Ring Reactor, three square rings stacked one above another round a short core block, from
	-- the street to the ceiling; you can see through all three. R1 holds the core; R2 is the widest, its middle at the
	-- middle floor's eye; R3 is turned 45 degrees and hangs from a socket in a circuit board on the ceiling by its top
	-- corner and from two cables at its side corners, in a plane behind R2, its bottom corner showing inside R2. No
	-- horizontal edge sits near the top floor's eye line (CP2 lesson 2). The rings are mid blue-grey and their rims glow.
	lead = {
		angle = 180, ring = 80, -- R1 and R2's plane, their middle
		depth = 6, -- every ring's thickness towards the pit
		plinth = { Vector3.new(36, 4, 20), Vector3.new(28, 4, 14) }, -- two steps on the street, bottom first (along, up, across)
		fins = { -15, -12, 12, 15 }, fin = Vector3.new(1, 3, 1), -- cooling fins on the low step's pit face: detail at eye height (close view)
		ports = { -8, 8 }, port = Vector3.new(2, 2, 0.4), -- amber sockets on the high step's pit face
		rings = { -- { outer size, bar width, height of its bottom above the street }
			{ 32, 6, 8 }, -- R1: band 12 to 44
			{ 40, 6, 48 }, -- R2: band 52 to 92
		},
		clamp = { 6, 8 }, -- cube clamps on R1's and R2's outer corners (the joints overlap: no notches)
		clampRows = { { -1, 1 }, { -1 } }, -- which corners get one: R1 bottom and top, R2 bottom only (its top clamps merged with R3's side clamps)
		status = Vector3.new(2, 2, 0.4), -- amber lights on R1's top clamps and R2's bottom clamps
		core = Vector3.new(12, 12, 12), coreCap = Vector3.new(8, 4, 8), slot = Vector3.new(8, 3, 0.4), slotAt = 4.5, -- the slot is a sixth of the core's face
		conduits = { { 0, 4 }, { -8, 2 }, { 8, 2 } }, -- { studs along, side }: pipes from R1's top to R2's bottom
		top = { outer = 26, bar = 6, ring = 88, drop = 4 }, -- R3: a diamond, its plane 8 behind, its top corner this far under the ceiling
		cornerClamp = 6, -- turned cubes on R3's corners
		socket = Vector3.new(6, 4, 6), -- the ceiling socket R3's top corner hangs in
		cable = 2, cableClamp = Vector3.new(4, 2, 4), -- the two cables from R3's side corners to the ceiling
		board = Vector3.new(44, 1, 24), boardTrace = 1, boardTraceThick = 0.4, boardPad = Vector3.new(2, 0.4, 2), -- the board R3 plugs into
		rim = { width = 1, thick = 0.4 }, -- the lit inner edge of every ring: 12 to 14 percent of a ring's face
		posts = { -24, 24 }, postOut = 70, -- two light posts flanking the plinth
		risePlate = Vector3.new(8, 0.4, 2), -- unseen, in front of the core at the cap's height: the squares rise in front of the rings, not inside their bars
		rise = { rate = 5, lifetime = { 5.5, 8 }, speed = { 6, 9 }, size = { 1.6, 0.8 }, sizeSpread = 0.4, transparency = { 0, 0.4 }, fade = 0.1, spread = 8, spin = 15, turn = { -10, 10 }, emission = 1 },
		sparks = { rate = 2, lifetime = { 0.8, 1.4 }, speed = { 3, 6 }, size = { 1, 0.4 }, sizeSpread = 0.2, transparency = { 0, 0.3 }, fade = 0.1, spread = 70, accel = Vector3.new(0, -10, 0), spin = 90, emission = 1 },
		light = { core = { range = 40, brightness = 1.2, out = 8 }, top = { range = 36, brightness = 1, out = 3 } },
	},
	signal = { -- Signal Stack: server cubes stacked off-centre, an open rack between two of them, a dish on a mast
		angle = 84, ring = 112, -- on the rooftops
		base = Vector3.new(20, 8, 16), doors = { -5, 5 }, door = Vector3.new(4, 6, 0.4),
		cubes = { { Vector3.new(16, 12, 14), 2, 8, "metal" }, { Vector3.new(14, 12, 12), -3, 26, "metalDark" }, { Vector3.new(10, 10, 10), 1, 38, "metal" } }, -- { size, studs along, bottom above the rooftop, colour }
		rack = { posts = { -5, 3 }, inset = 5, post = Vector3.new(2, 5, 2), plate = Vector3.new(10, 1, 12), plateAlong = -1 }, -- open posts where cubes 1 and 2 overlap (along -6 to 4): each carries cube 2
		cell = 4, window = Vector3.new(2, 2, 0.4), -- one window per 4-stud square of a cube's pit face
		lit = { { 1, 1, 2 }, { 1, 4, 1 }, { 1, 3, 3 }, { 2, 2, 1 }, { 2, 3, 3 }, { 3, 1, 2 } }, -- { cube, column, row from the top }
		blink = { { 1, 2, 1, 0.6 }, { 2, 1, 2, 0.9 }, { 3, 2, 1, 1.3 } }, blinkSize = 2.2, -- unlit windows that light up now and then: { cube, column, row, per second }
		edges = { { 1, -1 }, { 2, 1 } }, -- a glow line up one pit-facing corner: { cube, side }
		mast = Vector3.new(2, 8, 2),
		dish = { Vector3.new(12, 1, 12), Vector3.new(9, 1, 9), Vector3.new(5, 1, 5) }, dishTilt = 40, dishAt = 56, -- stepped slabs turned towards the pit (no flat mass at the eye line)
		horn = Vector3.new(1, 4, 1), tip = 1,
		light = { range = 34, brightness = 0.9, at = 30, out = 10, color = Color3.fromRGB(255, 176, 96) },
	},
	dock = { -- Drone Dock: an open tower of four posts with landing shelves on alternating sides, drones parked and leaving
		angle = 252, ring = 110,
		frame = 12, post = 2, height = 56, -- four corner posts this far apart (outside to outside), this tall
		floors = { 14, 28, 42, 56 }, floor = 1, -- open floors: their tops above the rooftop
		shelves = { { 12, 0 }, { 26, 90 }, { 40, 0 }, { 54, 270 } }, -- { top above the rooftop, side: 0 towards the pit, 90 clockwise, 270 counter-clockwise }
		shelf = Vector3.new(10, 1, 10), bracket = Vector3.new(2, 3, 2),
		edgeLight = Vector3.new(10, 0.6, 0.6), -- a glow line on each shelf's outer edge
		mast = Vector3.new(2, 6, 2), beacon = 2,
		drones = { { 1, 0, 20 }, { 3, 3, 300 } }, -- { shelf, studs above it, yaw }: one parked, one lifting off
		light = { range = 36, brightness = 0.9, at = 34, out = 9 },
	},
	gate = { -- Screen Gate: an arch on the rooftops; its lintel is a screen of big squares showing a chevron that points down
		angle = 310, ring = 112,
		pylon = Vector3.new(8, 52, 8), pylonSide = 20, foot = Vector3.new(10, 2, 10),
		lintel = Vector3.new(48, 16, 8), lintelAt = 28, -- underside above the rooftop: band 80 to 96, out of the top floor's sight (at 88 to 104 it read as a bar on the horizon)
		cap = Vector3.new(6, 8, 6), antenna = Vector3.new(2, 4, 2), -- on each pylon: two capped towers with sky between them, seen from the top floor
		screen = Vector3.new(40, 12, 0.4), cell = 4, pixel = Vector3.new(3.6, 3.6, 0.4),
		picture = { { 1, 1 }, { 2, 1 }, { 9, 1 }, { 10, 1 }, { 3, 2 }, { 4, 2 }, { 7, 2 }, { 8, 2 }, { 5, 3 }, { 6, 3 } }, -- lit cells { column, row from the top }
		trail = { { 3, 1 }, { 8, 1 }, { 5, 2 }, { 6, 2 } }, -- dim cells above the chevron's arms: a frozen slide
		blink = { { 5, 3, 0.5 }, { 6, 3, 0.8 } }, blinkSize = 3.8, -- { column, row, per second }
		edge = 1, edgeTo = 28, -- a glow line up each pylon's inner pit-facing corner, from the rooftop to the lintel
		light = { range = 34, brightness = 0.8, at = 30, out = 6 },
	},
	-- Flow features: two light columns either side of the elevator rail, the square fall, four light strips.
	columns = { -- see-through glowing columns from the street to the ceiling, framing the landing (outside the dig cylinder)
		along = 16, ring = 67, -- clear of the name signs (to along 14.8), the depth plates (to 11.2) and the deck (to 15)
		beam = 2, transparency = 0.75, base = Vector3.new(4, 4, 4), cap = Vector3.new(2, 2, 2), collar = Vector3.new(3, 1, 3), collars = { 36, 68 },
		rise = { rate = 3, lifetime = { 11, 13.5 }, speed = { 6, 8 }, size = { 1.4, 0.7 }, sizeSpread = 0.25, transparency = { 0.1, 0.5 }, fade = 0.1, spread = 4, spin = 10, turn = { -8, 8 }, emission = 1 }, -- at most 108 studs: under the ceiling
	},
	-- The square fall: glowing squares pour from a machine on the skyline deck down the north wall's second side (30
	-- degrees: at 0 the rail's rack would cover it, at 15 the right light column would), along a trough across the
	-- rooftops and down into a collector on the street, never to the dig floor. A source lip, three bands below
	-- clipping, foam and a basin (CP2 lesson 11). A flow: exempt from the sixth (30 percent lit).
	squareFall = {
		angle = 30,
		spout = Vector3.new(12, 8, 8), hood = Vector3.new(14, 2, 10), slot = Vector3.new(8, 1, 0.6),
		strip = { width = 10, thickness = 1, proud = 0.4 }, -- a dark screen strip this far in front of each cap's lip
		cell = 2, columns = 4, drop = Vector3.new(2, 6, 0.6), trailSquare = Vector3.new(2, 2, 0.6), -- a drop is three squares tall (one part), a dim square above it
		upper = { { 3, 12, 19 }, { 7, 15, 22 }, { 2, 10, 17 }, { 5, 14, 21 } }, -- per column (along -3, -1, 1, 3): the first row of each drop, from the top
		lower = { { 6, 13, 21 }, { 2, 10, 18 }, { 5, 14, 20 }, { 3, 9, 17 } },
		bands = { "fallA", "fallB", "fallC" }, -- by a drop's middle row: rows 1 to 8, 9 to 16, 17 to 24
		trough = { width = 8, rail = 1, squares = { 6, 14, 22 } }, -- lit squares this far from the ring-128 wall
		basin = Vector3.new(14, 2, 10), inner = Vector3.new(10, 0.4, 6), basinSquares = { { -4, -2 }, { 0, 2 }, { 4, -1 }, { -2, 3 }, { 3, 3 } },
		foam = Vector3.new(2, 1, 2), foams = { -5, -2, 2, 5 },
		dropInset = 2, dropPlate = 0.4, sheet = 1, -- the unseen plates the drops start from (as Biome02's drops())
		drops = { rate = 7, lifetime = { 3.8, 3.8 }, speed = { 11, 14 }, size = { 2.2, 1.6 }, sizeSpread = 0.3, transparency = { 0, 0.3 }, fade = 0.05, spread = 3, spin = 0, turn = { -6, 6 }, emission = 1 },
		splash = { rate = 9, lifetime = { 0.6, 1.2 }, speed = { 4, 9 }, size = { 1.4, 0.5 }, sizeSpread = 0.3, transparency = { 0, 0.4 }, fade = 0.1, spread = 40, accel = Vector3.new(0, -30, 0), spin = 60, emission = 1 },
	},
	-- Four light strips from the ceiling to the street: glowing traces that follow the stepped walls and turn at right
	-- angles, each on its own route (so every direction looks different), each ending at an animal spot on the street.
	-- The upright runs lie on the cliff faces and step out round each cap's lip.
	strips = {
		{ angle = 48, deck = 0, roof = 0, street = -8 }, -- jogs along the ring (studs) halfway across that level
		{ angle = 135, deck = 0, roof = 0, street = 0 },
		{ angle = 210, deck = -12, roof = 12, street = 0 },
		{ angle = 280, deck = 0, roof = 0, street = 0, tee = 12 }, -- one line down both walls; on the street it ends in a T (a bar 12 along the ring), the spot in front of its middle
	},
	strip = { width = 2, proud = 0.4, pad = Vector3.new(4, 0.6, 4), lipPad = Vector3.new(4, 4, 0.6), endRing = 74 },
	-- Towers of the machine city: one front on the street's wall (ring 96), one on the rooftops' wall (ring 128) and a
	-- top on the skyline deck, at the same angle, so each reads as one building stepping back through three levels.
	towers = { -- { angle, width, street front height, rooftop front height, top size, antenna height, lit edge (-1 left, 1 right) }
		{ 62, 16, 44, 36, Vector3.new(12, 10, 12), 7, -1 },
		{ 104, 12, 36, 44, Vector3.new(10, 12, 10), 0, 1 },
		{ 238, 14, 40, 40, Vector3.new(12, 8, 12), 6, -1 },
		{ 267, 12, 44, 32, Vector3.new(8, 12, 10), 5, 1 },
		{ 343, 12, 40, 40, Vector3.new(10, 8, 10), 6, -1 },
	},
	facade = { proud = 2, cornice = Vector3.new(1, 1, 2.6), edge = 1, cell = 4, rowEvery = 8, firstRow = 6, window = Vector3.new(2, 2, 0.4), litShare = 0.34, topBack = 2, beacon = 2, antenna = 2, glowGap = 16 },
	beacons = { 1, 3 }, -- the towers whose beacons blink
	-- The city on the walls between the towers: low fronts, the same look as a tower front, no top. { angle, wall (1 =
	-- ring 96, foot the street; 2 = ring 128, foot the rooftops), width, height above the wall's foot, lit windows, edge
	-- line side (-1 left, 1 right; only where no glow line lies within 16 studs) }. Each stays on one flat side of the
	-- 24-gon, 1 stud clear of every other wall piece. Lit only inside the five places; none behind the Reactor.
	fronts = {
		{ -3.1, 1, 12, 28, 2, -1 }, { 4.1, 1, 8, 16, 1 }, { 12.8, 1, 16, 36, 2, 1 }, { 72.2, 1, 12, 20, 2, -1 }, { 85.7, 1, 8, 12, 1 }, { 92.9, 1, 12, 32, 2, 1 },
		{ 115.5, 1, 8, 24, 1 }, { 122.6, 1, 8, 40, 0 }, { 130.7, 1, 8, 28, 0 }, { 146.3, 1, 8, 16, 0 }, { 205.5, 1, 8, 36, 0 }, { 251, 1, 8, 20, 1 },
		{ 258.2, 1, 8, 12, 1 }, { 274.7, 1, 8, 32, 0 }, { 283.9, 1, 8, 24, 0 }, { 289.8, 1, 8, 40, 1 }, { 295.7, 1, 8, 28, 1 }, { 302.9, 1, 8, 16, 1 },
		{ 311.6, 1, 12, 36, 2, 1 }, { 327.2, 1, 12, 20, 0 },
		{ -4.2, 2, 12, 40, 2, -1 }, { 1.2, 2, 8, 12, 1 }, { 11.5, 2, 16, 32, 2, -1 }, { 19.1, 2, 12, 20, 2, -1 }, { 24.9, 2, 8, 24, 1 }, { 35.4, 2, 8, 36, 1 },
		{ 54.7, 2, 8, 16, 0 }, { 71.9, 2, 16, 28, 2, -1 }, { 79.5, 2, 12, 40, 2, -1 }, { 85.4, 2, 8, 12, 1 }, { 90.7, 2, 12, 32, 2, 1 }, { 109.6, 2, 8, 20, 1 },
		{ 114.9, 2, 8, 24, 1 }, { 130.4, 2, 8, 36, 0 }, { 145.6, 2, 12, 16, 0 }, { 205.2, 2, 8, 28, 0 }, { 219.9, 2, 8, 40, 0 }, { 244.3, 2, 8, 12, 1 },
		{ 250.6, 2, 12, 32, 2, 1 }, { 257.8, 2, 8, 20, 1 }, { 273.3, 2, 12, 24, 0 }, { 283.6, 2, 8, 36, 0 }, { 296.5, 2, 16, 16, 2 }, { 304.1, 2, 12, 28, 2, -1 },
		{ 309.9, 2, 8, 40, 1 }, { 315.3, 2, 12, 12, 2 }, { 325.6, 2, 12, 32, 0 }, { 348.6, 2, 8, 20, 1 },
	},
	alcoves = { -- { angle, wall (1 = ring 96, foot the street; 2 = ring 128, foot the rooftops; 3 = ring 160, foot the deck), ledge above its foot }
		{ 41, 1, 6 }, { 224, 1, 30 }, { 44, 2, 6 }, { 122, 2, 30 }, { 226, 2, 18 }, { 289, 2, 18 }, { 139, 3, 8 }, { 326, 3, 8 },
	},
	alcove = { recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3), archColor = "metalLight", spotColor = "pop",
		lamp = Vector3.new(4, 0.6, 0.4), -- an amber lamp under each arch (Biome04's, not Biome.alcove's)
		deckFront = Vector3.new(14, 16, 2) }, -- on the backdrop an alcove sits in a building front on the deck, not in the far city's sky
	-- The circuit-board ceiling: teal boards (one L of glow trace each), glow traces on the slab from three of them to
	-- the trim, and bundles of cables hanging 10 to 19 studs from them, in three clusters over the places; none over the
	-- landing, none within 20 studs of the Ring Reactor. Each cluster has its own shape.
	boards = { -- { angle, ring, width along, depth across }
		{ 64, 80, 16, 12 }, { 84, 80, 16, 12 }, { 74, 100, 28, 16 }, { 104, 90, 20, 14 }, { 122, 80, 16, 12 }, -- Server Row: five
		{ 232, 80, 16, 12 }, { 248, 98, 20, 20 }, { 264, 82, 24, 12 }, -- the Drone Dock: three
		{ 292, 80, 20, 14 }, { 308, 100, 24, 16 }, { 320, 82, 16, 12 }, -- the Screen Gate: three
	},
	board = { thickness = 1, trace = 1, traceThick = 0.4, pad = Vector3.new(2, 0.4, 2), chip = Vector3.new(4, 1.6, 4), along = 0.7, across = 0.6, behind = 0.3 },
	traces = { -- glow traces on the slab from a board's pit edge to the slab's inner edge: { board, studs along, jog ring?, jog? }
		{ 3, 0 }, { 4, 0, 76, -6 }, { 7, 0, 76, -6 }, { 8, 6 }, { 9, -6 }, { 10, 0, 78, -4 }, { 11, 4 },
	},
	trace = { width = 1, thick = 0.4, pad = Vector3.new(2, 0.4, 2) },
	bundles = { -- { angle, ring, kind }: each hangs from a board
		{ 64, 80, "C" }, { 84, 80, "A" }, { 122, 80, "B" },
		{ 230, 80, "A" }, { 236, 82, "C" }, { 268, 82, "B" },
		{ 294, 80, "D" },
	},
	bundle = {
		clamp = Vector3.new(8, 2, 4), plug = Vector3.new(2.4, 2, 2.4), tip = Vector3.new(1, 0.6, 1),
		kinds = { -- cables: { length under the clamp, studs along, studs towards the pit, side, colour }; loop: { down, across, side, colour }
			A = { cables = { { 8, -2, 0, 2, "cableA" }, { 13, 1.5, 0.5, 2, "cableB" }, { 6, 0, -1.5, 1.6, "cableC" } } },
			B = { cables = { { 14, -2.5, 0, 2, "cableA" }, { 10, 2.5, 0, 2, "cableC" } }, loop = { 12, 6, 1.6, "cableB" } },
			C = { cables = { { 16, -3, 0, 2, "cableA" }, { 11, -1, 1, 1.6, "cableB" }, { 7, 1, -1, 2, "cableC" }, { 13, 3, 0, 1.6, "cableA" } } },
			D = { clamp = Vector3.new(12, 2, 4), cables = { { 15, -4, 0, 2, "cableA" }, { 9, -2, 1, 1.6, "cableB" }, { 12, 0, -1, 2, "cableC" }, { 6, 2, 1, 1.6, "cableA" }, { 14, 4, 0, 2, "cableB" } } },
		},
	},
	-- Floating: drones within 20 studs of the ceiling (first sight), banked so their rotors show; a line of hoops out of
	-- the Drone Dock; cubes frozen mid-tumble over Server Row; rising light squares over the street at three places.
	drones = { { 222, 84, 110, 300, 1.4, 24, 8 }, { 240, 94, 112, 30, 1.3, -24, 8 }, { 40, 76, 108, 200, 1.4, 24, -8 } }, -- { angle, ring, height above the band's bottom, yaw, scale, roll, pitch }
	hoops = { { 250, 98, 106, 12 }, { 248, 88, 106, 10 }, { 246, 78, 108, 8 } }, -- { angle, ring, middle's height, outer size }
	hoop = { bar = 2, depth = 1, pip = Vector3.new(1, 1, 1.2) }, -- lit only at its four outer corners
	cubes = { { 92, 76, 104, 4 }, { 100, 82, 110, 3 }, { 114, 72, 100, 4 } }, -- { angle, ring, height, side }
	cube = { tilt = { 20, 30, 0 }, belt = 0.6, beltOver = 0.2, plate = Vector3.new(30, 1, 14), sparkle = { rate = 3, lifetime = { 1.5, 2.5 }, speed = { 0.5, 1.5 }, size = { 1.2, 0.4 }, sizeSpread = 0.2, transparency = { 0, 0.3 }, fade = 0.2, spread = 180, spin = 120, emission = 1 } },
	motes = { angles = { 84, 252, 310 }, ring = 80, plate = Vector3.new(40, 1, 24), above = 4,
		rate = 3, lifetime = { 8, 12 }, speed = { 1.5, 3 }, size = { 1.6, 0.8 }, sizeSpread = 0.3, transparency = { 0.1, 0.5 }, fade = 0.2, spread = 50, accel = Vector3.new(0, 0.4, 0), spin = 25, turn = { -15, 15 }, emission = 1 },
	-- A blink: a light that turns on and off without a script, as a particle that does not move and lives a moment, on
	-- its own unseen host cube at the light's centre (an emitter spawns over its host's whole box).
	blink = { lifetime = { 0.35, 0.6 }, speed = { 0, 0 }, transparency = { 0, 0.15 }, fade = 0.12, spread = 0, spin = 0, turn = { 0, 0 }, emission = 1 },
	blinkHost = 0.2,
	blinks = { drone = { 2, { 1, 1.3, 0.8 }, { 0.15, 0.25 } }, dock = { 2.4, 0.7, { 0.25, 0.4 } }, tower = { 2, { 0.6, 1.1 }, { 0.25, 0.4 } } }, -- { size, rate(s), lifetime }
	wash = { rate = 4, lifetime = { 1.5, 2.5 }, speed = { 2, 4 }, size = { 1.4, 0.6 }, sizeSpread = 0.2, transparency = { 0.2, 0.6 }, fade = 0.1, spread = 30, spin = 30, turn = { -20, 20 }, emission = 0.6 },
	-- Props on the terraces, as story groups (3 or 5 items): { kit model, studs along the ring, studs outward, yaw, scale }.
	groups = {
		Corner = { { "VendingCube", 0, 2, 180, 1 }, { "LightPost", -7, -2, 180, 1 }, { "CrateStack", 7, 3, 160, 1 }, { "BatteryCube", 12, -1, 180, 1 }, { "PipeRun", -12, 5, 180, 1 } },
		Kiosk = { { "VendingCube", -3, 1, 180, 1 }, { "VendingCube", 3, 1, 180, 1 }, { "LightPost", 9, -2, 180, 1 } },
		Pylons = { { "CablePylon", -9, 2, 180, 1 }, { "CablePylon", 9, 3, 180, 1 }, { "CrateStack", 0, 5, 200, 0.9 } },
		RoofVents = { { "VentTall", -7, 3, 0, 1.2 }, { "VentTall", 5, 4, 90, 1 }, { "ScreenSign", 0, -2, 180, 1.2 }, { "Antenna", 11, 0, 0, 1.2 }, { "BatteryCube", -14, -2, 180, 1.4 } },
		Pad = { { "RoofPad", 0, 2, 0, 1 }, { "CrateStack", -10, 4, 180, 1 }, { "Antenna", 9, 4, 0, 1.2 } }, -- yaw 0: at 30 the pad reached ring 126.8, into the fronts
		Dish = { { "SatelliteDish", 0, 2, 180, 1.4 }, { "VentBlock", -9, 5, 0, 1 }, { "PipeRun", 9, 2, 180, 1 } },
		SkyDish = { { "RoofBox", 0, 4, 180, 1 }, { "SatelliteDish", -9, 2, 180, 1.2 }, { "VentBlock", 9, 8, 90, 0.8 } }, -- one deck group per place
		SkyPad = { { "RoofPad", 0, 2, 0, 1 }, { "RoofBox", -11, 6, 180, 1 }, { "Antenna", 10, 6, 0, 1.2 } }, -- the parked drone the top floor sees
		SkySign = { { "RoofBox", 0, 4, 180, 1 }, { "ScreenSign", -9, 0, 180, 1.2 }, { "Antenna", 8, 7, 0, 1.2 } },
	},
	placements = { -- { group, angle, ring, terrace }: only at the five places; nothing under the landing (within 12.5 degrees of
		-- north on the street) and nothing in Reactor Square (160 to 200); rooftop groups at ring 118, where the middle floor sees over the lip
		{ "Kiosk", 18, 80, 1 }, -- the Arrival
		{ "Pylons", 70, 80, 1 }, { "Corner", 98, 80, 1 }, { "RoofVents", 66, 118, 2 }, { "Dish", 104, 110, 2 }, { "SkyDish", 118, 146, 3 }, -- Server Row
		{ "Pylons", 244, 80, 1 }, { "Pad", 238, 118, 2 }, { "Pad", 266, 118, 2 }, { "SkyPad", 226, 146, 3 }, -- the Drone Dock
		{ "Corner", 298, 80, 1 }, { "RoofVents", 290, 118, 2 }, { "SkySign", 316, 146, 3 }, -- the Screen Gate
	},
	roofPropParts = { "Body", "Box", "Screen", "Mast", "Crate" }, -- parts of terrace-2 group items tagged Element = "roofProp" (BandTests)
	animalSpots = { 42, 135, 210, 280 }, -- four more animal spots on the street, where the light strips end ...
	animalSpotOut = 68, -- ... this far from the pit's axis
	-- The far city on the backdrop: stepped tower outlines on the horizon band and rows of small amber windows. None behind the Reactor.
	far = {
		towers = { { 12, 10, 12 }, { 42, 8, 9 }, { 56, 12, 12 }, { 92, 6, 10 }, { 124, 10, 12 }, { 150, 8, 8 }, { 206, 12, 11 }, { 215, 8, 9 }, { 284, 10, 12 }, { 296, 6, 10 }, { 350, 8, 9 } }, -- { angle, width, height above the deck (12 at most: sky3 only) }
		steps = 2, shrink = 0.6, thickness = 1, gap = 0.1,
		window = Vector3.new(2, 2, 0.4), windowRows = { 3, 7 }, windowEvery = 6, -- about every second slot lit (only lit ones are built)
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
```

---

## 19. Biome04.luau: outline and sketches

**New file:** `gen/Biome04.luau`, about 750-850 lines in Biome02's style. It must be exactly `Biome04` (Dev L99 indexes `gen[string.format("Biome%02d", 4)]`). `_load.luau` L15 and `Dev.MODULES` L15-17 already list it.

The header comment follows Biome02 L1-14: what it builds; the frame convention; every stud and colour from WorldConfig.B04; one folder, one seed; **nothing moves by script; blinks are particles.**

### 19.1 File outline

```
local Kit, Art, Biome = require(...Kit), require(...Art), require(...BiomeBuild)
local B4 = {}
local NEON = Enum.Material.Neon
yaw(deg), cube(side)                                        -- as Biome02 L24-35
neon(C, key)                                                -- NEW here (not a Biome02 helper; critique S17)
fits(cfg, angle, ring, width, what)                         -- M6: a wall piece stays on one flat side
wallOf(B, ctx, which) -> ring, foot                          -- 1 = ring 96 / street, 2 = ring 128 / rooftops, 3 = ring 160 / deck
tune(e, E)                                                  -- rotation range and size spread on an emitter
blink(at, parent, B, color, size, rate, lifetime, kind)     -- a still, short-lived particle on its own 0.2 host cube
liftedKit(B) -> defs                                        -- M5: RoofPad and VentTall from PadDrone and VentBlock
squareRing(m, name, centre, outer, bar, depth, turn, look, rim, element)
windows(m, face, w, h, lit, F, C, rng)                      -- lit 4-stud cells, never side by side (towers and fronts)
-- heroes ------------------------------------------------------------------------------------------------
reactor(cfg, B, ctx, kit, parent)          -- 6.1
signalStack(cfg, B, ctx, parent)           -- 6.2
droneDock(cfg, B, ctx, kit, parent)        -- 6.3
screenGate(cfg, B, ctx, parent)            -- 6.4
-- flow --------------------------------------------------------------------------------------------------
columns(cfg, B, ctx, parent)               -- 7.1
squareFall(cfg, B, ctx, parent)            -- 7.2 (panel(), drops(), the trough, the collector)
strips(cfg, B, ctx, parent)                -- 7.3 (records its angles in ctx.glowLines)
-- walls -------------------------------------------------------------------------------------------------
towers(cfg, B, ctx, parent, rng)           -- 8.1 (records its lit edges in ctx.glowLines)
fronts(cfg, B, ctx, parent, rng)           -- 8.2
wallDetail(cfg, B, ctx, parent, markers)   -- 8.3 deck fronts, alcoves via Biome.alcove, a lamp each
-- ceiling -----------------------------------------------------------------------------------------------
ceiling(cfg, B, ctx, parent)               -- 9 boards, slab traces, bundles (from the lists; no rng)
-- far, floating, spots ------------------------------------------------------------------------------------
far(cfg, B, ctx, parent)                   -- 12
floating(cfg, B, ctx, kit, parent)         -- 10 drones (banked), hoops, cubes, motes
tagRoofProps(B, props)                     -- Element = "roofProp" on terrace-2 items' named parts
spots(cfg, B, ctx, markers)                -- 4 street spots (as Biome02 L525-535)
B4.glowShares(root) -> { string }          -- dev check: models over a sixth of Neon (flows exempt)
B4.build(cfg) -> (Folder, Folder)
```

### 19.2 Sketches (key parts)

```lua
local function neon(C: any, key: string): any
	return { color = C[key], material = NEON }
end

-- A wall piece of this width at `angle` on the wall at `ring` must stay on one flat side: Biome.onWall (BiomeBuild
-- L367-371) does not check, and past a corner a piece runs into the next side's face. Pass the slab's width; with the
-- 0.5 margin its cornice (one stud wider) ends at the corner at most (critique M6).
local function fits(cfg: any, angle: number, ring: number, width: number, what: string)
	local step = 360 / cfg.PIT_SIDES
	local along = ring * math.tan(math.rad(angle - math.round(angle / step) * step))
	assert(math.abs(along) + width / 2 <= Kit.halfSide(cfg, ring) - 0.5, `{what} at {angle} crosses a corner of the ring {ring}`)
end

-- The three walls: 1 is ring 96 (its foot the street), 2 is ring 128 (the rooftops), 3 the backdrop (the deck).
local function wallOf(B: any, ctx: any, which: number): (number, number)
	local T = ctx.L.terraces
	if which == 3 then
		return B.backdrop.ring, T[3].floor
	end
	return T[which + 1].inner, T[which].floor
end

-- Biome.emitter (BiomeBuild L383-404) gives every particle a random turn of 0 to 360 degrees and one size curve. Light
-- squares stay nearly square here, and sizes differ per particle (CP2: particles read as evenly spaced dashes).
local function tune(e: ParticleEmitter, E: any): ParticleEmitter
	if E.turn then
		e.Rotation = NumberRange.new(E.turn[1], E.turn[2])
	end
	if E.sizeSpread then
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, E.size[1], E.sizeSpread), NumberSequenceKeypoint.new(1, E.size[2], E.sizeSpread) })
	end
	return e
end

-- A light that blinks without a script: a still particle that lives a moment. It has its own unseen cube at the
-- light's centre, because an emitter spawns over its host's whole box (on a 2 x 2 window a 2.2-stud particle jumped
-- by up to a stud; critique S4).
local function blink(at: CFrame, parent: Instance, B: any, color: Color3, size: number, rate: number, life: { number }?, kind: string): ParticleEmitter
	local host = Kit.box(parent, kind .. "Host", Vector3.new(B.blinkHost, B.blinkHost, B.blinkHost), at, { color = color, transparency = 1 })
	host:SetAttribute("LF_AllowOverlap", true)
	host:SetAttribute("LF_AllowFloat", true)
	local E = table.clone(B.blink)
	E.rate, E.size = rate, { size, size }
	if life then
		E.lifetime = life
	end
	return tune(Biome.emitter(host, B.texture.square, E, "Front", color, color, kind), E)
end

-- Kit models made from another model's rows, raised on a block (critique M5): the rooftop's lip hid all but 1 of the
-- parked drone's 4.4 studs from the middle floor. B.kitLift[name] = { source, lift, block row }.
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
-- the pit); `turn` turns it in that plane (45 makes a diamond). Four bars of the full outer length overlap at the
-- corners (no notches at the joints); a glowing rim runs round the inner edge of the face that looks at the pit.
local function squareRing(m: Model, name: string, centre: CFrame, outer: number, bar: number, depth: number, turn: number, look: any, rim: any?, element: string?)
	local inner = outer - bar * 2
	for k = 0, 3 do
		local side = centre * CFrame.Angles(0, 0, math.rad(turn + 90 * k))
		local b = Kit.box(m, name, Vector3.new(outer, bar, depth), side * CFrame.new(0, (outer - bar) / 2, 0), look)
		if element then
			b:SetAttribute("Element", element)
		end
		if rim then
			Kit.box(m, name .. "Rim", Vector3.new(inner + rim.width * 2, rim.width, rim.thick), side * CFrame.new(0, inner / 2 + rim.width / 2, depth / 2 + rim.thick / 2), rim.look)
		end
	end
end
```

```lua
local function reactor(cfg: any, B: any, ctx: any, kit: Instance, parent: Instance)
	local T, C, L = B.lead, ctx.colors, ctx.L
	local street = L.terraces[1].floor
	local m = Art.model("RingReactor", "lead_ring_reactor", B.name)
	m:SetAttribute("Landmark", "lead")
	local base = Kit.frame(cfg, T.angle, T.ring, street)
	local function box(name: string, size: Vector3, x: number, y: number, z: number, look: any, turn: number?): Part
		return Kit.box(m, name, size, base * CFrame.new(x, y + size.Y / 2, z) * yaw(turn or 0), look)
	end
	local rim = { width = T.rim.width, thick = T.rim.thick, look = neon(C, "glowNeon") }
	-- the plinth, with fins and amber sockets at the bottom floor's eye height (the close view, CP2 lesson 13)
	local y = 0
	for i, s in T.plinth do
		box("Plinth", s, 0, y, 0, { color = if i == 1 then C.metalDark else C.metal })
		y += s.Y
	end
	for _, x in T.fins do
		box("Fin", T.fin, x, (T.plinth[1].Y - T.fin.Y) / 2, T.plinth[1].Z / 2 + T.fin.Z / 2, { color = C.metalDark })
	end
	for _, x in T.ports do
		box("Port", T.port, x, T.plinth[1].Y + (T.plinth[2].Y - T.port.Y) / 2, T.plinth[2].Z / 2 + T.port.Z / 2, neon(C, "windowNeon"))
	end
	-- R1 and R2 (upright, mid blue-grey, cyan rims), with cube clamps on the corners in T.clampRows and amber status
	-- lights on R1's top clamps and R2's bottom clamps (R2 has no top clamps: they merged with R3's side clamps)
	for i, r in T.rings do
		local outer, bar, bottom = r[1], r[2], r[3]
		local centre = base * CFrame.new(0, bottom + outer / 2, 0)
		squareRing(m, "Ring" .. i, centre, outer, bar, T.depth, 0, { color = C.reactor }, rim, "lead")
		for _, sx in { -1, 1 } do
			for _, sy in T.clampRows[i] do
				local c = Kit.box(m, "Clamp", cube(T.clamp[i]), centre * CFrame.new(sx * outer / 2, sy * outer / 2, 0), { color = C.metalDark })
				if (i == 1 and sy > 0) or (i == 2 and sy < 0) then
					Kit.box(m, "Status", T.status, c.CFrame * CFrame.new(0, 0, T.clamp[i] / 2 + T.status.Z / 2), neon(C, "windowNeon"))
				end
			end
		end
	end
	-- the core on R1's bottom bar: a dark block with a white-hot slot (the brightest glow in the biome) and a cap
	local r1, r2 = T.rings[1], T.rings[2]
	local coreY = r1[3] + r1[2]
	box("Core", T.core, 0, coreY, 0, { color = C.metalDark }):SetAttribute("Element", "lead")
	box("CoreSlot", T.slot, 0, coreY + T.slotAt, T.core.Z / 2 + T.slot.Z / 2, neon(C, "coreNeon"))
	box("CoreCap", T.coreCap, 0, coreY + T.core.Y, 0, { color = C.metalLight })
	for _, c in T.conduits do
		local from = r1[3] + r1[1]
		box("Conduit", Vector3.new(c[2], r2[3] - from, c[2]), c[1], from, 0, { color = C.metal })
	end
	-- the rising squares start in front of the core, so they rise in front of the rings (inside the bars they were hidden)
	local plate = box("RisePlate", T.risePlate, 0, coreY + T.core.Y + T.coreCap.Y, T.core.Z / 2 + T.risePlate.Z / 2, { color = C.glow, transparency = 1 })
	plate:SetAttribute("LF_AllowOverlap", true)
	-- R3: turned 45 degrees, its plane behind R2, hung by its top corner from a socket and by its side corners from two
	-- cables; seen from the top floor it is a peak with a cable either side, never a bar at the eye line
	local R3 = T.top
	local half = R3.outer / math.sqrt(2) -- middle to corner
	local ceilingAt = Kit.frame(cfg, T.angle, R3.ring, L.ceiling)
	local centre = ceilingAt * CFrame.new(0, -R3.drop - half, 0)
	squareRing(m, "TopRing", centre, R3.outer, R3.bar, T.depth, 45, { color = C.reactor }, rim, "leadTop")
	for _, p in { { 0, half }, { 0, -half }, { -half, 0 }, { half, 0 } } do
		Kit.box(m, "CornerClamp", cube(T.cornerClamp), centre * CFrame.new(p[1], p[2], 0) * CFrame.Angles(0, 0, math.rad(45)), { color = C.metalDark })
	end
	Kit.box(m, "Socket", T.socket, ceilingAt * CFrame.new(0, -T.socket.Y / 2, 0), { color = C.metalDark })
	local length = R3.drop + half - T.cornerClamp / math.sqrt(2) -- from a side clamp's top to the ceiling
	for _, sx in { -1, 1 } do
		Kit.box(m, "Cable", Vector3.new(T.cable, length, T.cable), ceilingAt * CFrame.new(sx * half, -length / 2, 0), { color = C.metalLight })
		Kit.box(m, "CableClamp", T.cableClamp, ceilingAt * CFrame.new(sx * half, -T.cableClamp.Y / 2, 0), { color = C.metalDark })
	end
	-- the board R3 plugs into (part of the hero: no other ceiling piece within 20 studs); a cross of traces from the
	-- socket to the board's edges (collinear pairs, so no two parallel lines), a pad at each end
	Kit.box(m, "Board", T.board, ceilingAt * CFrame.new(0, -T.board.Y / 2, 0), { color = C.board })
	-- ... four traces T.boardTraceThick under the board and four pads
	for _, along in T.posts do
		Art.place(kit, "LightPost", Kit.frame(cfg, T.angle, T.postOut, street, along) * yaw(180), m)
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, coreY + T.core.Y / 2, T.core.Z / 2 + T.light.core.out), T.light.core, C.glow, C.glowNeon).Name = "ReactorCoreLight"
	Biome.light(ctx.lights, centre * CFrame.new(0, 0, T.depth / 2 + T.light.top.out), T.light.top, C.glow, C.glowNeon).Name = "ReactorTopLight"
	tune(Biome.emitter(plate, B.texture.square, T.rise, "Top", C.glow, Color3.new(1, 1, 1), "ReactorRise"), T.rise)
	tune(Biome.emitter(m:FindFirstChild("Socket") :: BasePart, B.texture.sparkle, T.sparks, "Bottom", C.glow, C.pop, "ReactorSparks"), T.sparks)
end
```

```lua
-- A light strip: one trace S.width wide from the ceiling to the street, turning at right angles. Upright runs lie on
-- the cliff faces (rings 128 and 96) and step out round each cap's lip on its pit face (in v001 they stood 0.4 in front
-- of the lips, so 44 studs of each floated 1.4 in front of the cliff; critique S11). s.deck, s.roof, s.street jog
-- along the ring halfway across that level; s.tee ends the street run in a bar along the ring (S4's fork put two
-- lines 6 apart; critique M7).
local function strips(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C, L, Sh = B.strip, ctx.colors, ctx.L, cfg.Shared
	local T = L.terraces
	local look, padLook = neon(C, "traceNeon"), { color = C.metalLight }
	for n, s in B.strips do
		local m = Art.model(`LightStrip{n}`, "light_strip", B.name)
		m:SetAttribute("Flow", "strip")
		m:SetAttribute("LF_AllowFloat", true)
		m:SetAttribute("LF_AllowBury", true) -- it lies on three floors and three walls
		-- up(ring, yTop, yBottom): an upright run S.proud in front of the face at `ring` (Biome.onWall; fits() with the pad's width)
		-- run(y, fromRing, toRing, along): a flat run on a floor towards the pit; jog(y, ring, a0, a1): a run along the ring
		-- pad(cf) at every jog, at the backdrop's foot and the street end; lipPad on the cliff just under each lip
		-- 1 down the backdrop (ring 160) from the ceiling to the deck
		-- 2 across the deck to its lip (T[3].inner - Sh.capOverhang), jogging s.deck halfway
		-- 3 the deck's lip: up(127, deck, deck - capThickness), a step under the overhang (S.width x S.proud x
		--   (capOverhang + proud)), up(128, deck - capThickness, rooftops), a lipPad under the lip
		-- 4 across the rooftops to their lip, jogging s.roof; 5 the rooftop's lip and up(96, ...) to the street
		-- 6 across the street to S.endRing, jogging s.street; then an end pad, or, with s.tee, a bar s.tee long along
		--   the ring at S.endRing with a pad at each end
		-- every upright run carries Element = "flow"; the strip's angle goes into ctx.glowLines[1] and [2] (G3 for fronts())
		table.insert(ctx.glowLines[1], s.angle)
		table.insert(ctx.glowLines[2], s.angle)
		Art.pivotBottom(m, Kit.frame(cfg, s.angle, T[1].inner, T[1].floor))
		m.Parent = parent
	end
end
```

```lua
-- Windows on a front's pit face: F.cell squares in rows every F.rowEvery from F.firstRow (a row only while the window
-- stays a stud under the top); `lit` of them get a windowNeon part, picked by `rng`, never two side by side.
local function windows(m: Model, face: CFrame, w: number, h: number, lit: number, F: any, C: any, rng: Random)
	-- ...
end

-- A tower: a front on wall 1, a front on wall 2 and a top on the deck: three models, each standing on its own floor.
local function towers(cfg: any, B: any, ctx: any, parent: Instance, rng: Random)
	local F, C = B.facade, ctx.colors
	for n, t in B.towers do
		for which, h in { t[3], t[4] } do
			local ring, foot = wallOf(B, ctx, which)
			fits(cfg, t[1], ring, t[2], `tower {n}`)
			local m = Art.model(`Tower{n}_{if which == 1 then "Street" else "Roof"}`, "tower_front", B.name)
			local face = Biome.onWall(cfg, t[1], ring, 0, foot) -- on the wall's face, at its foot
			local slab = Kit.box(m, "Front", Vector3.new(t[2], h, F.proud), face * CFrame.new(0, h / 2, F.proud / 2), { color = C.facade })
			Art.tileWall(cfg, slab, "Back", true)
			-- cornice; the lit edge on side t[7] (its angle into ctx.glowLines[which]); windows(m, face, t[2], h, about F.litShare of the cells, F, C, rng)
			Art.pivotBottom(m, face)
			m.Parent = parent
		end
		-- the top on the deck: the block F.topBack behind the deck's lip, a cap, two lit windows, an antenna F.antenna
		-- wide and t[6] tall, a beacon F.beacon (blinking on the towers in B.beacons, each on its own host cube)
	end
end

-- The city on the walls between the towers (critique M4): low fronts with the towers' look and no top. A lit front
-- with an edge side gets one glow line up that edge, asserted 16 studs (F.glowGap) from every other line on its wall.
local function fronts(cfg: any, B: any, ctx: any, parent: Instance, rng: Random)
	local F, C = B.facade, ctx.colors
	local m = Art.model("WallFronts", "wall_front", B.name)
	m:SetAttribute("LF_AllowFloat", true) -- they stand on two floors and lean on two walls
	for n, f in B.fronts do
		local angle, which, w, h, lit, edge = f[1], f[2], f[3], f[4], f[5], f[6]
		local ring, foot = wallOf(B, ctx, which)
		fits(cfg, angle, ring, w, `front {n}`)
		local face = Biome.onWall(cfg, angle, ring, 0, foot)
		local slab = Kit.box(m, "Front", Vector3.new(w, h, F.proud), face * CFrame.new(0, h / 2, F.proud / 2), { color = C.facade })
		Art.tileWall(cfg, slab, "Back", true)
		Kit.box(m, "Cornice", Vector3.new(w + F.cornice.X, F.cornice.Y, F.cornice.Z), face * CFrame.new(0, h + F.cornice.Y / 2, F.cornice.Z / 2), { color = C.metalDark })
		windows(m, face, w, h, lit, F, C, rng)
		if edge then
			local x = edge * (w / 2 - F.edge / 2)
			local a = angle + math.deg(x / ring)
			for _, other in ctx.glowLines[which] do
				assert(Biome.angleGap(a, other) * math.pi / 180 * ring >= F.glowGap, `front {n}: its edge line is under {F.glowGap} studs from another`)
			end
			table.insert(ctx.glowLines[which], a)
			Kit.box(m, "Edge", Vector3.new(F.edge, h, 0.4), face * CFrame.new(x, h / 2, F.proud + 0.2), neon(C, "traceNeon"))
		end
	end
	Art.pivotBottom(m, Kit.frame(cfg, 0, ctx.L.terraces[2].inner, ctx.L.terraces[1].floor))
	m.Parent = parent
end
```

```lua
-- Dev check, prints only: the Neon share of every model's faces (largest face of each part, a rough stand-in for what
-- the pit sees). The bible's "not this": glow on more than about a sixth of any object. Flows (the square fall) carry
-- GlowExempt; the light columns' beams are skipped by their transparency.
function B4.glowShares(root: Instance): { string }
	local out = {}
	for _, m in root:GetDescendants() do
		if m:IsA("Model") and not (m.Parent and m.Parent:IsA("Model")) and not m:GetAttribute("GlowExempt") then
			local all, lit = 0, 0
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") and p.Transparency < 0.5 then
					local s = p.Size
					local a = math.max(s.X * s.Y, s.Y * s.Z, s.X * s.Z)
					all += a
					if p.Material == Enum.Material.Neon then
						lit += a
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

-- Element = "roofProp" on the named parts of every story-group item on the rooftops (BandTests, critique M5).
local function tagRoofProps(B: any, props: Instance)
	local names = {}
	for _, n in B.roofPropParts do
		names[n] = true
	end
	for n, place in B.placements do
		if place[4] == 2 then
			local folder = props:FindFirstChild(string.format("%02d_%s_%d", n, place[1], place[2]))
			for _, p in (folder and folder:GetDescendants() or {}) do
				if p:IsA("BasePart") and names[p.Name] then
					p:SetAttribute("Element", "roofProp")
				end
			end
		end
	end
end

function B4.build(cfg: any): (Folder, Folder)
	local B = cfg.B04
	local rng = Random.new(B.seed)
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	Biome.landing(cfg, B, root, ctx)
	local kit = Art.buildKit(cfg, B.key, liftedKit(B), ctx.colors, B.name)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	ctx.glowLines = { {}, {} } -- glow lines on walls 1 and 2, as angles (G3)
	reactor(cfg, B, ctx, kit, heroes)
	signalStack(cfg, B, ctx, heroes)
	droneDock(cfg, B, ctx, kit, heroes)
	screenGate(cfg, B, ctx, heroes)
	if not B.heroesOnly then
		columns(cfg, B, ctx, flow)
		squareFall(cfg, B, ctx, flow)
		strips(cfg, B, ctx, flow)
		towers(cfg, B, ctx, props, rng)
		fronts(cfg, B, ctx, props, rng)
		wallDetail(cfg, B, ctx, props, markers)
		Biome.groups(cfg, B, ctx, kit, props)
		tagRoofProps(B, props)
		far(cfg, B, ctx, props)
		ceiling(cfg, B, ctx, float)
		floating(cfg, B, ctx, kit, float)
		spots(cfg, B, ctx, markers)
	end
	for _, bulb in ctx.lights:GetChildren() do
		bulb:SetAttribute("LF_AllowFloat", true)
		bulb:SetAttribute("LF_AllowOverlap", true)
	end
	return root, Biome.markers(cfg, B, ctx)
end
```

### 19.3 Notes for the other functions (behaviour that is not obvious)

- **signalStack:**
  - `cubes[k]` gives size, along offset, bottom and colour.
  - The rack: posts `rack.post` at along `rack.posts`, `rack.inset` in front of and behind the middle, from cube 1's top to the plate; the plate at along `rack.plateAlong` under cube 2.
  - Windows sit on cells counted from each cube's top-left (seen from the pit). Each blink window is glass with `blink()` at its centre, amber, at its rate.
  - The dish slabs are turned by `CFrame.Angles(math.rad(-dishTilt), 0, 0)` towards the pit, after `yaw(180)` so −Z faces it. Check by eye.
  - Element: base and cubes `"hero"`; mast `"heroTop"`.
- **droneDock:**
  - Shelf k sits on the tower's face given by its side (0 is +Z, 90 is +X, 270 is −X), centred `frame/2 + shelf.Z/2` out, with a bracket under it. The edge light goes on its outer edge.
  - The drones: `Art.place(kit, "Drone", shelfTop * CFrame.new(0, lift, 0) * yaw(y), m)`. The wash emitter goes on the lifting drone's body (Bottom); the beacon's blink on a host cube.
  - Element: posts `"hero"`; mast and beacon `"heroTop"`.
- **screenGate:** pixels at `x = (col − 5.5) · cell`, `y = lintelAt + lintel.Y/2 + screen.Y/2 − (row − 0.5) · cell` above the rooftop, in front of the screen. Lit pixels windowNeon, trail pixels screenDim. Blinks on cells (5, 3) and (6, 3). Element: pylons and lintel `"hero"`; caps and antennas `"heroTop"`.
- **columns:** `Kit.frame(cfg, 0, ring, y, ±along)`. The beam is `{ color = C.glowNeon, material = NEON, transparency = 0.75 }` with `LF_AllowOverlap` and `Element = "flow"`. The rise emitter on the base (Top).
- **squareFall:**
  - Both strips with `Biome.onWall(cfg, 30, ring, proud, y)`, ring 127 and 95 (the cap lips), proud `strip.proud + thickness/2`; `fits()` with the strip's width. Element `"flow"` on both strips.
  - A drop is one part `drop` at column x = (col − 2.5) · cell and its rows; its colour is `bands[ceil(middle row / 8)]`; the trail square sits in the row above.
  - Drop emitters: a local `drops()` as Biome02 L58-65, reading `B.squareFall` (dropInset, dropPlate, sheet), lifetime = height / mean speed.
  - The model carries `LF_AllowFloat`, `LF_AllowBury`, `Flow = "squarefall"` and `GlowExempt = true`.
- **wallDetail:**
  - For an alcove on wall 3, first the deck front: a facade slab `alcove.deckFront` standing on the deck against the backdrop (`Biome.onWall(cfg, a, ring, 0, foot)`, `fits()` with its width), the strong tile, a cornice. Then the alcove on its face: `Biome.onWall(cfg, a, ring, deckFront.Z, foot + h)`.
  - Otherwise `Biome.alcove(B, ctx, props, markers, n, Biome.onWall(cfg, a, ring, 0, foot + h))` after `fits(cfg, a, ring, alcove.ledge.X, ...)`.
  - Then a lamp box under the arch: `face * CFrame.new(0, recess.Y − lamp.Y/2, recess.Z + lamp.Z/2)`, windowNeon.
- **ceiling:**
  - Every board, trace and bundle comes from the config's lists, one model each with `LF_AllowFloat`. Cables carry `Element = "hanging"`.
  - A board's L (section 9): along-run at `behind × depth` outside its middle, then across. For a board in `B.traces`, the along-run ends at the trace's along and the across-run reaches the pit edge. Pads at the L's start and corner.
  - A slab trace starts at its board's pit edge, at its along, and runs in the board's frame towards the pit to `cfg.PIT_RADIUS + cfg.Shared.trimDepth` (ring 66): straight, or in to the jog ring, a jog along the ring, then in again. Pads at the two turns and at the end. 0.4 proud of the slab (band 119.6-120).
  - A bundle's frame is `Kit.frame(cfg, angle, ring, L.ceiling − board.thickness)`, so it hangs from its board. A kind's own `clamp` replaces `bundle.clamp`. A loop is three parts: down, across, up.
- **floating:**
  - Drones: `Art.place(kit, "Drone", Kit.frame(cfg, a, r, L.bottom + y) * yaw(w) * CFrame.Angles(math.rad(pitch), 0, math.rad(roll)), parent, scale)` with `LF_AllowFloat` (critique S1). A blink on a host cube at each eye; `Element = "floating"` on the bodies.
  - Hoops: `squareRing` without a rim, plus four corner pips.
  - Cubes: `CFrame.Angles(math.rad(tilt[1]), math.rad(tilt[2]), 0)`, with a belt box `(side + 0.2) × 0.6 × (side + 0.2)` inside the same turn.
  - Motes: three unseen plates, as Biome02 L516-522.
- **far:** as Biome02 `far()` L485-506, one row standing on the deck's line; `fits()` with each outline's width. Windows `gap·2 + thickness` proud, on slots every `windowEvery` along each step at `windowRows`; only every second slot (by slot, row and tower index) gets a part.

---

## 20. Other files (anchors)

| File | Line (17:22) | Change | Owner |
|---|---|---|---|
| `gen/WorldConfig.luau` | after 1572 (end of Config.B02, or after Config.B03), before 1574 `function Config.square` | add Config.B04 (section 18) | world session; exact-string edits |
| `gen/WorldConfig.luau` | 974 | `Config.BuiltBiomes = 4` once biome 3 is in. This moves the rail, ruler and depth plates, the WorldChecks DepthPlate target (8) and the shot loops | world session |
| `gen/BiomeAmbience.luau` | 17 | order gets `"WaferCliffs", "GlowCircuit"` | world session |
| `gen/BiomeAmbience.luau` | after 75 | the GlowCircuit preset (section 16) | world session |
| `gen/Biome04.luau` | new | section 19 | world session |
| `gen/_load.luau` L15, `gen/Dev.luau` L15-17 | – | already list Biome04: no change | – |
| `gen/BiomeBuild.luau` | 94-109 (the trim loop) | **P9, shared:** the B01/B02 fix spec (`fix_b01_b02_spec_v001.md` section 9) builds the trim's lowest stripe with `Art.band`, so its corners close. Biome 4's 1-stud trim line needs nothing more. If that change does not land, use the joint-block sketch below. | world session |
| `gen/ShotList.luau` | 76, 100, 112 (loops), 118-123 (append rule) | biome 4's 36 shots, appended at the end so old indices stay. Add a top-floor view from the real default camera (−15° at the head) facing S | world session |
| `gen/TestScenes.luau` (`neonChart`) | – | the Neon chart rows of section 21.4 | world session |
| `bible_data_v002.json` | entry 4 | after the build: an "As built" note (rooftop heroes, R3 turned and hung behind R2, mid blue-grey rings, lifted backdrop, low fronts, eight alcoves, fall at 30°, the 16-stud rule, the measured Neon rows). Then `python -I bible_build.py` | world session |

Fallback P9 sketch (BiomeBuild, inside `for n, stripe in B.trim do`, before `y -= h`), only if the shared fix is not in:

```lua
		-- a Neon stripe's pieces meet at the polygon's corners with an open wedge behind each; from below it showed as a
		-- dark notch in the glowing line (CP2: notches at the ring's joints). A small block of the same look fills it.
		if stripe.neon then
			local corner = R / math.cos(math.pi / cfg.PIT_SIDES) -- the polygon's corner, from the axis
			for i = 0, cfg.PIT_SIDES - 1 do
				local a = (i + 0.5) * 360 / cfg.PIT_SIDES
				if not (nameSide[i] or nameSide[(i + 1) % cfg.PIT_SIDES]) then
					Kit.box(trim, "TrimJoint" .. n, Vector3.new(0.6, h, Sh.trimDepth), Kit.frame(cfg, a, corner + Sh.trimDepth / 2, y - h / 2), { color = look.color, material = look.material })
				end
			end
		end
```

---

## 21. Checks and acceptance

### 21.1 Build and the standard checks

Run in this order:
1. **Greybox first (S9):** set `B04.heroesOnly = true`, `Dev.run("biome", 4)`, then `require(WorldGen.BandTests).views(cfg, 4)`. Compare with 21.2 before any dressing. Set it back to false.
2. `Dev.run("biome", 4)`.
3. `Dev.run("shared")` after BuiltBiomes = 4.
4. `Dev.run("ambienceInstall")`.
5. `Dev.run("checks", true)`.
6. `Dev.run("overlaps", "B04_GlowCircuit")`.

They must give:
- **budget PASS** (no warnings);
- **audit PASS:** 0 floating, buried, overlap, pivot or info issues. Hanging and wall pieces carry `LF_AllowFloat`; the strips and the fall also `LF_AllowBury`; the light columns' beams, the unseen plates and the blink host cubes `LF_AllowOverlap`;
- **props PASS:** 0 overlaps;
- **markers PASS:** BiomeNameplate 5, ElevatorStop 1, BiomeLanding 1, AnimalSpot 12, DigVolume 1, PitBoundary 27;
- **digCylinder 0**;
- **no `fits()` assert and no G3 assert** during the build.

### 21.2 BandTests.views(cfg, 4) targets (head eye; computed with `bandtests.py`, which models the floor disc, the cap tops, cap lips and cliffs as the only occluders)

View samples each part's local +Z face (View.luau L39-63). So the dish slabs (turned 40°) count only by their 12 × 1 edge and are left out of every target.

| Element | Parts | Top | Middle | Bottom |
|---|---|---|---|---|
| leadTop | R3's four bars | ≥ 30% (computed 33) | ≥ 95% (100) | ≥ 95% (100) |
| lead | R1's and R2's bars, the core | report (0) | ≥ 30% (36) | ≥ 90% (100) |
| heroTop | the Signal Stack's mast, the Dock's mast and beacon, the Gate's caps and antennas | ≥ 85% (99) | ≥ 95% (100) | ≥ 95% (100) |
| hero | the three rooftop landmarks' bodies (Signal base and cubes, Dock posts, Gate pylons and lintel) | report (4) | ≥ 80% (92) | ≥ 80% (91) |
| roofProp | the named parts of terrace-2 group items | report (0) | ≥ 60% (73) | report (20) |
| hanging | bundle cables | ≥ 90% (99) | 100% | 100% |
| flow | strips' upright runs, the fall's strips, the column beams | ≥ 8% (10) | ≥ 40% (48) | ≥ 75% (82) |
| floating | drone bodies | ≥ 90% | ≥ 90% | ≥ 90% |

v001's "hero ≥ 20% from the top floor" and "flow ≥ 15 / 50 / 85" could not be met (computed 4% and 10 / 48 / 82); the split into hero and heroTop answers critique S9. Read one element's share to about ±10 (View.luau's own note).

### 21.3 Shots, judged at true size

Take biome 4's 36 shots and look at the phone shots at 667 × 375. Pass marks:
- **Top level S:** R3 is a peak with two cables under the S nameplate, its rims the brightest lines in the frame. No horizontal bar between the floor's edge and the trim. R3's outline holds at quality 1.
- **Top level N, E, W:** each shows a different silhouette above the horizon: the landing and columns; the Signal Stack's dish and SkyDish; the Dock's beacon, SkyPad's drone and the Gate's two capped towers. No bar on the horizon (the Gate's lintel is out of sight).
- **Middle level S:** R2 fills the frame's middle, with R3's tip inside it; the rims read as glow lines on mid-grey bars.
- **Middle level E and W:** the rooftop props show above the lip (RoofPads with drones, VentTalls); the walls read as rows of building fronts with sparse amber windows, not bare tile.
- **Bottom level S and close S:** the plinth's fins and sockets read at eye height. The mass 25-45 studs above the floor reads. The core slot is the brightest spot.
- **Bottom level E:** street fronts and towers along the wall, lit inside Server Row, dark in the gaps.
- **Quality 1 and no-shadow** (lesson 9): the walls stay navy, not black; the rims do not wash out.

### 21.4 Neon chart: the new Neon colours (uncalibrated)

1. **Rows to add** to `TestScenes.neonChart`:
   - windowNeon: (116, 98, 8), (120, 101, 8), (124, 104, 8) (predicted #C58800 / #D39200 / #E09C00, L 0.67 / 0.71 / 0.74, hue 77-78°);
   - traceNeon: glow × 0.40 / 0.44 / 0.48;
   - fallA/B/C: glow × 0.48 / 0.45 / 0.42, plus 0.38;
   - coreNeon: #BFF6FF × 0.45 / 0.475 / 0.50 / 0.55;
   - glowNeon itself (re-measured under this preset).
2. **Capture under the GlowCircuit preset** (`Tools.apply("GlowCircuit")`, exposure 0), not the surface preset: bloom and ambient change Neon, and the CP1 chart had neither (`render_check_v001.md` L103). One close view on desktop at automatic quality, the same at quality 1, then one on a phone device.
3. **Sample** with `research/render/read_pixels.ps1` (9 × 9 median patches); Oklch hue and the largest channel with `pixel_check.py`'s functions.
4. **Pick the scales:**
   - **Amber:** the brightest row whose rendered L ≤ rim L − 0.05 and Oklch hue 72-82° (at least 26° from Ember Core's rendered glow, #FF6D00 at 46°).
   - **Traces:** a render 0.08-0.15 in L under the rims, no channel at 255.
   - **Core:** the largest scale with no channel at 255 over half its patch and L ≥ rim L + 0.05.
   - **Fall:** three bands at least 0.05 apart, the top one ≤ rim L − 0.05.
5. **Acceptance (critique M2):** rendered L ranks core > rims ≥ window + 0.05. Measure the Gate's chevron too.
6. **Write down** the measured renders in table 4.5, the chosen part colours in `B04.colors`, and the bible's Neon rows.

### 21.5 Dark colours and the light (desktop, then phone and quality 1)

**Where to sample (rendered Oklab L, medians):**

| Surface | Shot |
|---|---|
| ring-96 wall, light and dark squares (vertical, ambient only) | close and bottom level E (a bare stretch between fronts) |
| floor, base and dark squares | the near floor in top level S |
| deck cap top, R3's rims and ring face | top level S |
| R2's rims and ring face | middle level S |
| ceiling | up |
| sky1 / sky3 | top level |
| plate and its text | top level S, the trim |

**Targets** (modelled values in brackets):

| Surface | Target |
|---|---|
| wall light squares | 0.28-0.34 (0.330) |
| wall dark squares | ≥ 0.20 (0.273) |
| wall checker step | ≥ 0.06 (the model gives 0.057; CP1 measured 0.070-0.073 for this wall) |
| floor base / dark squares | ≥ 0.22 / ≥ 0.16 (0.250 / 0.211) |
| floor to wall (rule 3) | ≥ 0.10 (0.102) |
| deck cap top | ≤ rim L − 0.03 (0.738 against 0.775) |
| rim minus the ring face beside it (R2 middle S, R3 top S; desktop and quality 1) | ≥ 0.15 (0.168) |
| ceiling | ≥ 0.26 (0.404) |
| sky1 / sky3 | ≥ 0.22 / ≥ 0.32 (0.399 / 0.517) |
| plate | ≥ 0.6, text contrast ≥ 4.5:1 (0.72, 7.5:1) |

**Darkest so far, by frame (section 4.4):** the median L of the whole frame in top level S, middle level S and bottom level E must be below Crystal Falls' in the same three shots, measured in one session. The walls may tie Crystal Falls' (±0.02). If a frame comes out lighter, lower the Ambient in steps of 10 until the wall's dark squares reach 0.20.

**Tuning order:** 1. Ambient, in steps of 10 per channel, keeping the blue bias. 2. Brightness. 3. Exposure only with a new Neon chart run.

If the wall targets fail with the Ambient at its maximum, the bible's wall must change: see the question for Max in section 22.

### 21.6 Glow check

`require(WorldGen.Biome04).glowShares(workspace.World.Biomes.B04_GlowCircuit)` must return an empty list. If the BatteryCube's 16% trips its rough measure, light only one bar.

### 21.7 Review

Hold a blind picture review of every shot, with the scale shots, and a council on the same rubric with the CP2 anchor (lesson 14).

---

## 22. Not resolved, and one question for Max now

**Question for Max (critique S15): the wall fallback, before the build, not after.** The palette's wall #22366A (luminance 0.040, dark squares 0.023) models at L 0.33 / 0.27 under the new preset, inside the 0.28-0.34 target. If the render misses it with the ambient at its maximum, the build would stop and wait. So decide now:
- **Fallback wall #30487E:** luminance 0.068, Oklab L 0.410, 0.16 from the decided floor. A copy of `palette_check.py` on the palette with this wall reports **0 problems**: step 0.075, floor 0.16, ore 0.60, cap +0.36; borders from Wafer Cliffs (dL 0.45) and to biome 5 (dL 0.33) ok.
- With it the facade must go lighter too (#4060A0, 0.087 from the fallback; today's facade would sit only 0.028 from it), and the ambient comes down until the wall renders 0.28-0.32.
- **Ask:** "If the bible's Glow Circuit wall renders too dark under the maximum ambient, may the world session switch it to #30487E (and the facade to #4060A0) without stopping?"

**Not resolved:**
1. **No Neon colour except glowNeon is calibrated** under this biome's light. Section 21.4 must run before the look is judged.
2. **The dark surfaces depend on light that is not measured.** The light model is fitted on one CP2 picture of Crystal Falls and leaves out haze and grade.
3. **Darkest so far** holds by part colour and, in the model, by frame; the walls render about level with Crystal Falls' (section 4.4). The check in 21.5 decides.
4. **The lesson-1 target "lead seen 50% from the top floor" cannot hold** for a lead that stands on the street. It is replaced by leadTop ≥ 30% and the shot criteria.
5. **The trim's Neon joints** depend on the shared P9 change in BiomeBuild (section 20).
6. **`BiomeAmbience.order[5]` needs a WaferCliffs entry** (biome 3) before any GlowCircuit shot.
7. **The landing's colours are shared** (a brown deck, white rails). They will read warm against the navy. Not changed here (shared scope).
8. **ShotList renumbering** when BuiltBiomes goes to 4: the world session follows the file's append-at-the-end rule.
9. **Turned parts are placed by eye:** dish slabs, drone arms, banked drones, the cubes' tumble and R3's rims. The kit's turned-part offsets are approximate.
10. **Names and theme are unapproved,** and nothing was compared with the reference game.

---

## 23. Changes from v001

**MUST FIX (all applied):**
- **M1** Rings `reactor` (206, 220, 240) → (124, 142, 178), mid blue-grey: rims 0.17 over the ring face (modelled). One step darker than the critic's (128, 146, 182), because at exposure 0 the rims model at 0.775, not 0.811; the critic's value would leave 0.156, too close to the 0.15 acceptance. Ladder 4.2 rewritten. The liner alternative is not used.
- **M2** `windowNeon` (168, 106, 22) → (120, 101, 8), predicted #D39200 (L 0.71, hue 77°). The critic's (122, 103, 8) predicts 0.727, only 0.048 under the rims at exposure 0. Chart rows and the acceptance core > rims ≥ window + 0.05 added.
- **M3** Preset: the lift moves from the top light to the Ambient. Brightness 1 → 0.15; Ambient (186, 200, 240) → (220, 234, 255); ColorShift_Top (170, 200, 255) → (110, 130, 180); exposure 0.2 → 0 (S6). Same walls as the critic's values (0.330 against 0.332). Acceptance for floor-to-wall and the deck top added.
- **M4** 48 low fronts (the critic's list), with seven fronts that stand in gaps made dark, edge lines only where G3 holds (13, with an assert), and the 1-stud margin checked. Walls dressed 48% / 51%. About +157 parts, +48 Textures.
- **M5** RoofPad and VentTall (built from rows by `liftedKit`); rooftop groups at ring 118; RoofPad at yaw 0 (at 30 it reached ring 126.8); the BatteryCube moved off a VentTall; `roofProp` tagging and a 60% target; FallSlide removed.
- **M6** T1 62, T4 267, T5 343; alcoves 41, 44, 289, 139; far tower 8 → 12, and 216 → 215 (inside the guard's margin); the `fits()` guard on every wall piece.
- **M7** S4 is one line ending in a T 12 along the ring.
- **M8** sky1/sky2/sky3/farTower lifted to 0.074 / 0.100 / 0.159 / 0.074; bands 4 / 4 / 12; far towers 12 tall at most.

**SHOULD FIX (all applied):**
- **S1** drones banked 24° and pitched 8°. **S2** lintel at band 80-96 (`lintelAt` 28, `edgeTo` 28). **S3** fall drops 2 × 6 (30% lit), brighter bands, `fallTrail`, drop particles 2.2 → 1.6, `dropInset`/`dropPlate`/`sheet`. **S4** particle sizes up; blink host cubes; ReactorRise 5.5-8 s from a plate in front of the rings; FallSlide removed; and ColumnRise 11-13.5 s (v001's reached biome 3). **S5** glass, trimDark, cableA, screenOff lifted. **S6** exposure 0; core rows down to × 0.45. **S7** deck fronts for alcoves 7 and 8. **S8** three distinct deck groups; clusters of 5, 3 and 3 boards in new sizes; a five-cable bundle. **S9** `heroTop`, `roofProp` and `floating` elements, per-element targets from computed shares, a greybox run (`heroesOnly`). **S10** seven slab traces (26 parts), one L per board. **S11** strips on the cliff faces with a step and pad at each lip. **S12** R2's top clamps dropped; rack posts at along −5 and 3; hoop 1 to band 106. **S13** poles, masts, insulators and beacons 2; skids and drone arms 1; far windows 2 × 2 every 6. **S14** the "only diagonal" rule reworded; cubes tumble at (20°, 30°). **S15** the wall fallback checked and put to Max (section 22). **S16** the plaza outline dropped. **S17** anchors updated (BuiltBiomes L974, Config.square L1574), `neon()` defined in Biome04, the Signal Stack's top-floor width 5.8°, the core slot 8 × 3.

**Also changed:** foam and dish a step darker (both modelled level with the rims); cube 3 moved to 114/72 (a stud from a bundle); T1's and T4's antennas one shorter for 2-stud beacons; NW's bundle at 294, not over the Gate; P9 deferred to the B01/B02 fix spec's shared change; budget about 1,780 parts and 2,270 instances (v001: 1,700 and 2,100).
