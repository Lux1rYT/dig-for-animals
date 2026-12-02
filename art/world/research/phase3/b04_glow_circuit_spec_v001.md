# Biome 4, Glow Circuit: build spec v001

Date: 2026-12-01. Phase 3, stage 4 (`PHASE3_PLAN.md`). Status: a design spec for the critic and the builder. Nothing is built; no repo file was changed except this one.

- **Scope:** biome 4 only (bible entry 4, `BIOME_BIBLE.md` lines 255-316). Folder `B04_GlowCircuit`, key `GlowCircuit`, seed 404, strong tile. Band top y −400, ceiling y −408, bottom y −528. The surface hub is out of scope.
- **Names** (Glow Circuit, Ring Reactor, Signal Stack, Drone Dock, Screen Gate) stay placeholders. Nothing here was compared with the reference game (frames 3 to 5 never arrived).
- **Conventions:** heights are studs above the band's bottom ("band", as in B01/B02; world y = −528 + band). Angles: 0 = north, clockwise. A ring is studs from the pit's axis. "Along" is studs clockwise from a frame's middle (Kit.frame +X). "Out" is studs away from the pit.
- **Sources:** the six phase-3 maps (`map_findings`, `map_framework`, `map_bible`, `map_b01`, `map_b02`, `map_vault`), `gen/WorldConfig.luau`, `BiomeBuild.luau`, `Biome02.luau`, `Kit.luau`, `Art.luau`, `BiomeAmbience.luau`, `BiomePalette.luau`, `Shots.luau`, `research/render_check_v001.md`, `research/render/neon_rendered_v001.csv`, `research/render/near_after_4.csv`, the CP2 pictures.
- **"Computed"** marks numbers from my scripts in `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\b04\` (`geo.py`, `geo2.py`, `neon.py`, `final_cols.py`, `glowshare.py`, `budget.py`, `clus.py`).
- **File lines** are as of 16:11 today. Another session edited `WorldConfig.luau` at 16:01; re-find each anchor by its text before editing.

---

## 0. The decisions in one screen

1. **Three city levels** keep the bible's profile. The street is at +4 (rings 64-96), the rooftops at +52 (96-128) and the skyline deck at +100 (128-160). The walls are on rings 96 and 128 and the backdrop on 160.
2. **Ring Reactor (lead).** It stands on the street at 180° and rises from band 4 to the ceiling.
   - R1, a square ring 32 across, holds the core.
   - R2, a square ring 40 across, is the widest part, at the middle floor's eye.
   - R3, the top ring, is turned 45° into a diamond. It hangs 8 studs behind R2, from a ceiling socket at its top corner and two cables at its side corners. Its lower tip shows inside R2's opening.
   - No horizontal edge comes near the top floor's eye line.
3. **The other three landmarks stand on the rooftops**, so their tops reach band 112-116 and show from the top floor. The skyline deck has 20 studs of headroom, too little for any of them.
   - Signal Stack at 84°.
   - Drone Dock at 252°.
   - Screen Gate at 310°.
4. **Five places with empty ground between them:** the Arrival (N), Server Row (E), Reactor Square (S), the Drone Dock (W) and the Screen Gate (NW). Four light strips run through the gaps. Each strip has its own route and ends at an animal spot.
5. **Shape language: open square frames and routed lines.** Things are see-through: rings, gantries, shelves, an arch. Lines run straight and turn at right angles. There are no round shapes and no grid over a surface.
6. **Glow rule.**
   - Glow goes only on edges and in sparse lit patterns, at most a sixth of any object.
   - **"Every two tiles" = 16 studs:** two parallel glow lines on one surface are at least 16 studs apart.
   - Ladder: the Reactor's core is the brightest glow, its rims come second, and every other cyan is dimmer.
7. **Near-blacks are lifted.**
   - Every new part colour has luminance 0.046 or more (sky1 and farTower are the lowest), and most have 0.065 or more.
   - The backdrop is lifted from the bible's #0A1022… to #283C66 / #304A7E / #3C5EA0.
   - The palette's wall (0.040) and the decided floor (#1D2434, 0.018) are lifted by light only. The ambient is about 1.6 times Crystal Falls', yet the biome stays the darkest: its own colours are darker.
8. **Motion without scripts.** Blinks are particles that do not move and live 0.25-0.6 s. The drones are posed along a flight path. The cubes are frozen standing on a corner. The square fall is a static pattern with falling-square particles.
9. **Amber windows** use `windowNeon` = accent × 0.66 = (168, 106, 22). The predicted render is #FFA300, hue 69°. This is uncalibrated; section 21 gives the chart check.
10. **Budget:** about 1,700 parts and 2,100 instances, 6 PointLights (Shadows off) and 24 emitters. For comparison: B01 2,304 instances, B02 3,006; the mobile cap is 10,000 instances, 12 lights and 40 emitters.

---

## 1. The band, the floors and what each floor sees (computed)

Camera = the shot camera (`Shots.PARAMS`): 12.07 studs behind the head and 3.24 above it, so the eye is 7.74 above the floor. The level look is pitched −3.56°, and the frame runs from −38.56° to +31.44°. 1° is 10.8 px on 1358×753 and 5.4 px on a 667×375 phone.

| Floor | Floor band | Eye band | Floor sightline at ring 66 / 80 / 96 / 112 / 128 / 160 |
|---|---|---|---|
| top | 104 | 111.74 | 103.8 / 102.3 / 100.7 / 99.1 / 97.4 / 94.2 |
| middle | 60 | 67.74 | 59.8 / 58.3 / 56.7 / 55.1 / 53.4 / 50.2 |
| bottom | 4 | 11.74 | 3.8 / 2.3 / 0.7 / −0.9 / −2.6 / −5.8 |

What this means here:

- **The bottom floor is level with the street** (both band 4). The street reads as a pavement round the dig floor. Its props stand at the player's eye height.
- **The top floor is 4 studs above the skyline deck.** The deck's tower tops and antennas form the horizon. Under the ceiling the top floor sees a strip of about 12° (band 102-120 near the pit, 94-120 at the far wall).
- **The trap zone** is 5 to 11 studs under the ceiling, band 109-115, around the eye at 111.74. Nothing wide and flat may sit there.
- **The middle floor** sees everything above band ~58 at ring 80. The rooftops' surface (band 52) is hidden behind its floor's edge.
- **BandTests' eye** is the head (floor + 4.5) at the axis, not the camera. Its sightlines are about one stud higher (top floor at ring 88: 102.3).

---

## 2. Shape language: open square frames and routed lines

| | Wafer Cliffs (above) | **Glow Circuit** | Sudsy Springs (below) |
|---|---|---|---|
| Masses | tall, narrow, free-standing layer stacks; round-cornered | flat fronts built into the walls, stepping back at each level; hollow frames (rings, gantries, shelves, an arch) | tubs, bottles and soap blocks; rounded |
| Surfaces | cream layers, icing drips | dark navy with the world tile; glow only on edges and in sparse dots | white-and-mint tiles over every wall (a fine, even grid) |
| Lines | drips (vertical, wavy) | cables, pipes and traces that run straight and turn at 90° (L, U, Z, forks) | foam and bubbles (round, soft) |
| Value | bright | dark, with lit points | bright |

Rules for the builder:

1. **Every landmark has an opening you can see through:** the Reactor's three rings, the Dock's open tower, the Gate's arch and the Signal Stack's open rack.
2. **Cables and pipes never curve.** A hanging cable either drops straight to a plug or makes a squared U.
3. **"Toy" corners are stepped,** made of two crossed slabs (B01's round-window trick). Nothing is rounded or round.
4. **No glow lattice.** The walls are dark, with a lit edge on a tower front and scattered lit windows. This is the answer to the panel's warning that Sudsy Springs' tile walls "repeat Glow Circuit's grid": Glow Circuit must not read as a grid at all.
5. **The only diagonal shape is the hero's top ring.** It stands out because nothing else is turned.

---

## 3. Five places and the angle plan

| Place | Arc | What is there (level) |
|---|---|---|
| **Arrival** (N) | 336-40 | Landing (0, shared). Light columns at along ±16 (±13.4°). Tower T5 at 340. Kiosk at 18 (street). The square fall at 30 (deck, walls, street). Drone D3 at 40 (air). |
| *gap* | 40-60 | Alcove 40 (ring 96), strip S1 at 48, alcove 52 (ring 128), street spot 42 |
| **Server Row** (E) | 60-121 | T1 at 64. RoofVents at 66 (roof). Pylons at 70 (street). Signal Stack at 84 (roof). Corner at 98 (street). T2 at 104 + Dish at 104 (roof). Skyline group at 118 (deck). Three cubes and three bundles (air). |
| *gap* | 121-160 | Alcove 122 (ring 128), strip S2 at 135, alcove 142 (ring 160), street spot 135 |
| **Reactor Square** (S) | 160-200 | The Ring Reactor (street to ceiling), its plaza and its ceiling board. Nothing else. |
| *gap* | 200-222 | Strip S3 at 210, street spot 210 |
| **Drone Dock** (W) | 222-270 | Drone D1 at 222. Alcoves 224 (ring 96) and 226 (ring 128). Skyline group at 226 (deck). T3 at 238 + Pad at 238 (roof). D2 at 240. Pylons at 244 (street). Hoops at 246-250. Dock at 252 (roof). T4 at 266 + Pad at 266 (roof). Three bundles. |
| *gap* | 270-284 | Strip S4 at 280, street spot 280 |
| **Screen Gate** (NW) | 284-322 | RoofVents at 290 (roof). Alcove 292 (ring 128). Corner at 298 (street). Screen Gate at 310 (roof). Skyline group at 316 (deck). Three bundles. |
| *gap* | 322-336 | Alcove 326 (ring 160) |

Compass looks from the top floor (each look is ±51.6° wide):

| Look | What shows |
|---|---|
| N | landing, light columns, T5's top, spout, D3 |
| E | Signal Stack top, T1 and T2 tops, cubes, bundles, E nameplate |
| S | R3 under the S nameplate, with empty sky round it |
| W | Dock top, hoops, D1 and D2, T3 and T4 tops, Gate caps, W nameplate |

So no two looks are alike, and each has a tall silhouette. The gaps between places are 14-40°, never an even rhythm.

---

## 4. Colours

### 4.1 Palette (BiomePalette[4], generated, unchanged)

| Key | Hex | Oklab L / C / h | Luminance | Used for |
|---|---|---|---|---|
| cliff (wall) | #22366A | 0.346 / 0.094 / 266 | 0.040 | cliffs (BiomeBuild) |
| second | #19284E | 0.286 | 0.023 | the tile's dark square (computed) |
| cap | #9FB8D8 | 0.775 / 0.054 / 255 | 0.466 | terrace floors and lips, alcove ledges |
| pop (accent) | #FFA022 | 0.785 / 0.166 / 66 | 0.465 | animal spot markers (non-Neon) |
| glow | #29E6FF | 0.849 / 0.141 / 209 | 0.643 | light colour of PointLights and particles |
| glowNeon | #29E6FF × 0.5 = (20.5, 115, 127.5) | renders #00CBEB (measured) | – | the Reactor's rims and the light columns |
| digBase / digAlternate | #1D2434 / #151B26 | 0.261 / 0.221 | 0.018 / 0.011 | the test floor (Max's decision), strong overlay at 2-stud squares (`Tile.digSquare`, `Shots.floor`; already built) |
| back1-5 | #0A1022 … #2A4C9A | 0.178 … 0.436 | 0.006 … 0.080 | **not used** (replaced by sky1-3) |

### 4.2 Value ladder (dark biome: the hero is the brightest glow)

1. **Brightest glow:** the Reactor's core slot `coreNeon`, predicted #81DDEE (L 0.85). Next come the Reactor's rims `glowNeon`, #00CBEB (L 0.78).
2. **Secondary glows:**
   - `windowNeon`, predicted #FFA300 (L 0.79). Small and sparse.
   - The fall's bands `fallA/B/C`: #00A3C9 / #0085A7 / #006385.
   - `traceNeon`, #0092B8 (L 0.61).
3. **Lightest plain colour:** the Reactor's rings, `reactor` #CEDCF0 (L 0.89). Then the cap lips (palette, L 0.78), the plates (0.77), dish (0.80), drone and metalLight (0.73).
4. **Mid:** metal, cables, crates, screenDim (L 0.50-0.56).
5. **Dark:** the walls (palette 0.346), facades (0.438), ceiling (0.424), backdrop (0.36-0.49), the floor (0.261).
6. **The ceiling** is darker and less saturated than the hero.

Above the trim ring, the top floor sees Wafer Cliffs' cream bottom walls. They are brighter than anything here, and that cannot be helped (Blossom Valley sits over Crystal Falls the same way in CP2 #50). The dark trim ring frames that border as the bible's "light switch".

### 4.3 Secondary colours (new keys in `B04.colors`; computed)

| Key | RGB | Oklab L / C / h | Lum. | Use |
|---|---|---|---|---|
| ceiling | (46, 78, 126) | 0.424 / 0.089 / 258 | 0.075 | the slab's underside (strong tile; dark squares 0.042) |
| trimDark | (48, 72, 118) | 0.405 | 0.066 | the trim's dark stripes |
| trimMid | (70, 98, 150) | 0.498 | 0.122 | the trim's tiled stripe (not the light cap: a 4-stud light ring round the top of every view) |
| plate / plateText | (156, 182, 222) / (22, 34, 70) | 0.771 / 0.263 | 0.458 | light plates, dark letters, contrast 7.5:1 |
| sky1 / sky2 / sky3 | (40, 60, 102) / (48, 74, 126) / (60, 94, 160) | 0.361 / 0.415 / 0.489 | 0.046 / 0.070 / 0.115 | backdrop, top first: a dark top and a lighter horizon glow |
| farTower | (40, 60, 104) | 0.363 | 0.047 | far silhouettes, 0.131 from sky3 |
| board | (44, 104, 128) | 0.488 / 0.072 / 227 | 0.120 | circuit boards (teal, a step lighter than the slab: 0.079 from it) |
| chip | (66, 76, 106) | 0.421 | 0.074 | chips on boards |
| metalDark | (62, 78, 112) | 0.425 | 0.076 | plinths, clamps, rotors, crate straps |
| metal | (96, 116, 152) | 0.557 | 0.172 | posts, pipes' feet, conduits |
| metalLight | (150, 168, 198) | 0.728 | 0.386 | masts, cables to the Reactor, pads, arches |
| reactor | (206, 220, 240) | 0.890 / 0.031 | 0.706 | the Reactor's three rings |
| facade | (52, 80, 136) | 0.438 / 0.099 | 0.082 | tower fronts (0.092 from the wall) |
| cableA / B / C | (62, 72, 104) / (96, 108, 138) / (56, 108, 124) | 0.407 / 0.533 / 0.502 | 0.067 / 0.150 / 0.130 | hanging cables (navy, grey, muted teal; nothing saturated) |
| screenOff | (44, 78, 98) | 0.407 | 0.069 | screens that are off, the fall's strips |
| screenDim | (72, 122, 142) | 0.552 | 0.172 | dim pixels, the cubes |
| glass | (52, 72, 112) | 0.404 | 0.065 | unlit windows, grilles |
| drone | (150, 170, 204) | 0.734 | 0.396 | drone bodies, hoops |
| dish | (178, 192, 214) | 0.804 | 0.520 | dish slabs |
| crateA / crateB | (128, 102, 80) / (96, 112, 134) | 0.530 / 0.540 (C 0.047 / 0.040) | 0.147 / 0.158 | crates (warm grey and blue-grey; no pink) |
| vend | (84, 110, 160) | 0.539 | 0.156 | vending cubes |
| pipe | (84, 98, 128) | 0.496 | 0.122 | pipes |
| recess | (60, 74, 122) | 0.420 | 0.073 | alcove backs (CF's #2E2A60 at 0.031 rendered near-black, CP2 b02 bottom E) |
| foam | (168, 208, 226) | 0.835 | 0.589 | the pale squares where the fall lands (below the hero's rings, 0.890) |

The pink rule holds: no key has hue 330-25° with chroma 0.08 or more (crateA is h 62, C 0.047).

### 4.4 Near-blacks lifted

| What | Bible / old | Now | Luminance |
|---|---|---|---|
| Backdrop, top band | #0A1022 (L 0.178) | sky1 #283C66 | 0.006 → 0.046, plus haze |
| Backdrop, middle | #0F1A38 / #152650 | sky2 #304A7E | 0.011-0.021 → 0.070 |
| Backdrop, horizon | #1C3470 / #2A4C9A | sky3 #3C5EA0 | 0.039-0.080 → 0.115 |
| Ceiling panels | not given | ceiling #2E4E7E, boards #2C6880 | 0.075 / ~0.11 |
| Nameplates | (CF's (10, 34, 40) rendered black) | plate #9CB6DE | 0.458 |
| Alcove backs | (CF's 0.031 read as a hole) | recess #3C4A7A | 0.073 |
| **Wall (palette)** | #22366A, dark squares #19284E | unchanged (bible) | 0.040 / 0.023: **lifted by light only** (section 16) |
| **Dig floor (decided)** | #1D2434, dark squares #151B26 | unchanged (Max) | 0.018 / 0.011: **lifted by light only** (top light, section 16) |

"Darkest so far" still holds by part colour:

| Surface | Glow Circuit lum | Crystal Falls lum |
|---|---|---|
| wall | 0.040 | 0.082 |
| ceiling | 0.075 | 0.088 |
| floor | 0.018 | 0.036 |
| backdrop (top to horizon) | 0.046-0.115 | 0.146-0.444 |

### 4.5 Neon part colours (uncalibrated except glowNeon)

A fit of the CP1 Neon chart (180 channel samples) gives out = 255 × clamp((in − 58) / 75), RMS 6. Section 21 gives the check.

| Key | Part colour | Derivation | Predicted render | Notes |
|---|---|---|---|---|
| coreNeon | (96, 123, 128) | #BFF6FF × 0.5 | #81DDEE, L 0.85 | the brightest glow; no channel clips |
| glowNeon | palette | #29E6FF × 0.5 | #00CBEB (measured) | Reactor rims, light columns |
| traceNeon | (18, 101, 112) | glow × 0.44 | #0092B8, L 0.61 | traces, strips, trim line, pixels, pips |
| windowNeon | (168, 106, 22) | accent × 0.66 | #FFA300, hue 69° (accent 66°) | windows, lamps, beacons, the Gate's chevron. × 0.62 predicts #FF8C00 (58°); × 0.70 predicts #FFB800 (80°, yellow) |
| fallA / B / C | (19, 106, 117) / (17, 97, 107) / (16, 87, 97) | glow × 0.46 / 0.42 / 0.38 | #00A3C9 / #0085A7 / #006385 | the fall's three bands, below clipping |

---

## 5. The glow rule and "every two tiles"

- **G1. Share:** on any one object, Neon covers at most a sixth (16.7%) of its pit-facing face area. "Object" means a landmark, a kit model, a tower front, a board or a bundle. A light strip, the trim line and a board trace are lines on a surface and count against that surface.
- **G2. Where glow goes:**
  - on edges: the inner rims of rings, one vertical corner of a tower front, shelf lips, pylon corners, a spout's slot;
  - or in sparse lit patterns: windows, screen pixels, pips, plug tips, beacons;
  - never a whole face. The one exception is the light columns, which are see-through beams (transparency 0.75).
- **G3. "Every two tiles" means 16 studs.** One tile image is 8 studs (2 × 2 squares of 4), so two tiles are 16 studs.
  - Two parallel glow lines on one surface are never closer than 16 studs.
  - Windows sit on the tile's 4-stud cells in rows every 8 studs, about a third of them lit.
  - Why not 8: a line in every tile repeat is the "grid over every surface" the bible forbids, and with 1-stud lines plus windows it would pass a sixth (12.5% per direction alone).
- **G4. Ladder:** coreNeon > glowNeon (rims) > everything else. No Neon part is above its chart's clipping scale: cyan at most × 0.5, amber at most × 0.66.
- **G5. No lit plate larger than 4 × 4** lies flat. Floor traces are 1 wide and 0.2 tall.

**Shares (computed, pit-facing area):**

| Object | Share |
|---|---|
| R1 | 13.5% |
| R2 | 14.2% |
| R3 | 12.5% |
| core | 11.1% |
| whole Reactor | 10.2% |
| Signal Stack cubes | 12.5% / 11.9% / 4% |
| Screen Gate | 14.0% |
| Drone Dock | 8.0% |
| a 12 × 40 tower front | 12.5% |
| board 24 × 16 (two traces) / 20 × 14 (one) | 13.8% / 8% |
| fall strip | 13.3% |
| hoop | 5% |
| BatteryCube | 16% (the highest; 2 of 3 bars lit) |

Section 19 has a build-time check (`B4.glowShares`).

---

## 6. Heroes: levels and positions

| Landmark | Level | Angle / ring | Bands | Height | Seen from the top floor (S/E/W look) |
|---|---|---|---|---|---|
| Ring Reactor (lead) | street | 180 / 80 (R3 at 88) | 4-116, socket to 120 | 112 | R3 and cables: 10.5° × 21.9° (56 × 143 px phone) |
| Signal Stack | rooftops | 84 / 112 | 52-114 | 62 | 6.9° × 9.2° (37 × 60 px) |
| Drone Dock | rooftops | 252 / 110 | 52-116 | 64 | 7.8° × 6.6° (42 × 43 px) |
| Screen Gate | rooftops | 310 / 112 | 52-116 | 64 | 7.7° × 21.9° (41 × 142 px) |

The lead is 1.75 times the next tallest (rule: at least 1.5). On the skyline deck (20 studs of headroom) only tower tops, antennas and the fall's spout stand.

### 6.1 Ring Reactor (lead)

| Part | Size (along × up × across) | Where | Colour | Parts |
|---|---|---|---|---|
| Plinth, low step | 36 × 4 × 20 | band 4-8, ring 70-90 | metalDark | 1 |
| Plinth, high step | 28 × 4 × 14 | band 8-12, ring 73-87 | metal | 1 |
| Cooling fins | 4 × (1 × 3 × 1) | the low step's pit face, along ±12 and ±15, band 4.5-7.5 | metalDark | 4 |
| Ports | 2 × (2 × 2 × 0.4) | the high step's pit face, along ±8, band 9-11 | windowNeon | 2 |
| **R1** | square ring, outer 32, bar 6, depth 6 | band 12-44, plane at ring 80 (77-83) | reactor; rim glowNeon (1 wide, 0.4 thick, round the inner edge) | 8 |
| R1 clamps | 4 cubes of 6 on its outer corners; 2 amber status lights 2 × 2 × 0.4 on the top two | corners (±16, 12) and (±16, 44) | metalDark / windowNeon | 6 |
| **Core** | 12 × 12 × 12 | on R1's bottom bar, band 18-30, ring 74-86 | metalDark | 1 |
| Core slot | 8 × 2 × 0.4 | its pit face, band 23-25 | **coreNeon** | 1 |
| Core cap | 8 × 4 × 8 | band 30-34 | metalLight | 1 |
| Conduits | 4 × 8 × 4 (middle); 2 × 8 × 2 at along ±8 | band 44-52 | metal | 3 |
| **R2** | square ring, outer 40, bar 6, depth 6 | band 52-92, ring 80; middle at band 72 | reactor; rim glowNeon | 8 |
| R2 clamps | 4 cubes of 8; 2 status lights on the bottom two | corners (±20, 52) and (±20, 92) | metalDark / windowNeon | 6 |
| **R3** | square ring, outer 26, bar 6, depth 6, **turned 45°** | plane at ring 88 (85-91). Top corner 4 under the ceiling (band 116), side corners at band 97.6 and along ±18.4, bottom corner at band 79.2 (6.8 studs of it show inside R2's opening, behind R2) | reactor; rim glowNeon (turned) | 8 |
| R3 corner clamps | 4 cubes of 6, turned 45° | its four corners | metalDark | 4 |
| Socket | 6 × 4 × 6 | the ceiling over R3's top corner, band 116-120 | metalDark | 1 |
| Side cables | 2 × (2 × 18.1 × 2) | from the side clamps' tops (band 101.9) to the ceiling, along ±18.4, ring 88 | metalLight | 2 |
| Cable clamps | 2 × (4 × 2 × 4) | at the ceiling | metalDark | 2 |
| Ceiling board | 44 × 1 × 24 | band 119-120, ring 76-100 | board | 1 |
| Board traces and pads | 2 traces of 17 along the ring, 2 of 8 across (1 × 0.4); 4 pads 2 × 0.4 × 2 | from the socket to the board's edges | traceNeon / metalLight | 8 |
| Plaza outline | 4 traces, 1 wide, 0.2 tall: a 42 × 26 rectangle 3 studs round the low step (rings 67-93, along ±21) | street top | traceNeon | 4 |
| Light posts | 2 × kit LightPost | along ±24, ring 70, yaw 180 | (kit) | 10 |
| **Total** | | | | **≈ 82 parts**, 2 bulbs, 2 emitters |

**Why this shape.**

- **Top floor:** the strip sees only band 101.6-120 at ring 88. There R3 is a Λ of two lit bars meeting at a socket, with a cable down each side. No horizontal edge lies between band 102 and 116 (CP2 lesson 2: Crystal Falls' crown band at 7-15 under read as a bus).
- **Middle floor:** it sees band 58.4-92 at ring 80, which is 84% of R2: 20.6° × 24.5° (110 × 160 px on a phone). It also sees all of R3: 19.2° tall.
- **Bottom floor:**
  - R1 and the core: 19.1° × 19.7° (103 × 128 px).
  - **The mass 25-45 studs above the floor** (band 29-49): R1's upper half, the core cap, R1's clamps and the conduits, 11.4° × 19.7°.
- **Close view S** (bottom floor, ring 56, eye height): the fins, ports and plinth steps are at eye height 14 studs away (lesson 13).
- **"You can see through all three":** R1's opening is 20 (the core fills its lower half), R2's is 28 and R3's is 14 on a side.
- **The bottom ring holds the core; the rings are stacked one above another round it** (bible). The core is 12 tall: a "short core block".
- **Clearance:** every part is at ring 66.5 or more. The plaza's front trace is the nearest (dig cylinder: 64).

**BandTests expectations** (head eye; give R3's parts `Element = "leadTop"` so it is reported on its own):

| Element | Top floor | Middle floor | Bottom floor |
|---|---|---|---|
| lead (R1, R2, core) | 0% | about 40% | about 100% |
| leadTop (R3) | about 33% (computed: 161 of its 480 studs² of face) | 100% | 100% |

The lesson "lead seen 50% or more from the top floor" was written for hanging leads. A lead that stands on the street cannot reach it: the top floor's sightline hides everything below band ~102. **Target instead: leadTop at least 30% from the top floor.**

**Lights:**
- ReactorCoreLight: 8 studs in front of the core's middle (band 24), range 40, brightness 1.2, colour C.glow.
- ReactorTopLight: 3 studs in front of R3's middle (band 97.6), range 36, brightness 1.0.

**Emitters:** ReactorRise on the core cap (rising light squares up through the rings), ReactorSparks on the socket.

### 6.2 Signal Stack (rooftops, 84°, ring 112)

| Part | Size | Where | Colour | Parts |
|---|---|---|---|---|
| Base | 20 × 8 × 16 | band 52-60 | metalDark | 1 |
| Doors | 2 × (4 × 6 × 0.4) | its pit face, along ±5 | glass | 2 |
| Cube 1 | 16 × 12 × 14 | band 60-72, along +2 | metal | 1 |
| Open rack | 4 posts 2 × 6 × 2 on cube 1's top corners; a plate 14 × 1 × 12 | band 72-78 | metalDark | 5 |
| Cube 2 | 14 × 12 × 12 | band 78-90, along −3 | metalDark | 1 |
| Cube 3 | 10 × 10 × 10 | band 90-100, along +1 | metal | 1 |
| Windows | 2 × 2 × 0.4 on 4-stud cells of each cube's pit face. Lit: cube 1 (col 1 row 2, col 4 row 1, col 3 row 3); cube 2 (2,1), (3,3); cube 3 (1,2). Blink hosts (glass): (1: 2,1), (2: 1,2), (3: 2,1) | rows counted from the top | windowNeon / glass | 9 |
| Edge lines | 2 × (1 × 12 × 0.4) | cube 1's left and cube 2's right pit-facing corner | traceNeon | 2 |
| Mast | 2 × 8 × 2 | band 100-108 | metalLight | 1 |
| Dish | 3 stepped slabs 12 × 1 × 12, 9 × 1 × 9, 5 × 1 × 5, turned 40° towards the pit, centred near band 108; horn 1 × 4 × 1; tip 1 × 1 × 1 | top at band ~114 | dish / metalLight / windowNeon | 5 |
| **Total** | | | | **≈ 28 parts**, 1 bulb, 3 emitters |

- **Shape:** the cubes sit off-centre (+2, −3, +1 along) with an open rack between the first two. It reads as offset boxes with a gap, not Wafer Cliffs' centred layer stack.
- **The dish:** it is turned 40°, so the top floor sees its face, not an edge, in the eye-line zone.
- **Views:** top floor 6.9° × 9.2°; middle floor 26.3° tall (95% seen); bottom floor 21.5° tall.
- **Light:** SignalLight 30 above the rooftop and 10 towards the pit, range 34, brightness 0.9, colour (255, 176, 96).

### 6.3 Drone Dock (rooftops, 252°, ring 110)

| Part | Size | Where | Colour | Parts |
|---|---|---|---|---|
| Tower posts | 4 × (2 × 56 × 2) at the corners of a 12 × 12 square | band 52-108 | metal | 4 |
| Floors | 4 × (12 × 1 × 12), open between | tops at 14, 28, 42, 56 above the rooftop (band 66, 80, 94, 108) | metalDark | 4 |
| Shelves | 4 × (10 × 1 × 10), cantilevered | tops at 12 (pit side), 26 (clockwise), 40 (pit side), 54 (counter-clockwise) above the rooftop: band 64, 78, 92, 106 | metalDark | 4 |
| Brackets | 4 × (2 × 3 × 2) under the shelves | | metal | 4 |
| Shelf lights | 4 × (10 × 0.6 × 0.6) | each shelf's outer edge | traceNeon | 4 |
| Mast, beacon | 2 × 6 × 2; 2 × 2 × 2 | band 108-114, 114-116 | metalLight / windowNeon | 2 |
| Drones | kit Drone × 2: parked on shelf 1 (yaw 20), lifting 3 studs over shelf 3 (yaw 300) | | (kit) | 20 |
| **Total** | | | | **≈ 42 parts**, 1 bulb, 2 emitters (beacon blink, wash) |

- **Views:** top floor 7.8° × 6.6°; middle floor 27.3° tall.
- **The top shelf** (band 106, 14 under the ceiling) is 10 wide and 1 thick: a lip, not a mass in the eye-line zone.
- **Light:** DockLight 34 above the rooftop and 9 towards the pit, range 36, brightness 0.9.

### 6.4 Screen Gate (rooftops, 310°, ring 112)

| Part | Size | Where | Colour | Parts |
|---|---|---|---|---|
| Feet | 2 × (10 × 2 × 10) | band 52-54, along ±20 | metalDark | 2 |
| Pylons | 2 × (8 × 52 × 8) | band 52-104, along ±20 | metal | 2 |
| Pylon edge lines | 2 × (1 × 36 × 0.4) | each pylon's inner pit-facing corner, band 52-88 | traceNeon | 2 |
| Lintel | 48 × 16 × 8 | band 88-104 (16-32 under the ceiling) | metalDark | 1 |
| Screen | 40 × 12 × 0.4 | the lintel's pit face, band 90-102 | screenOff | 1 |
| Chevron pixels | 10 × (3.6 × 3.6 × 0.4) on a 10 × 3 grid of 4-stud cells. Row 1: cols 1, 2, 9, 10. Row 2: 3, 4, 7, 8. Row 3: 5, 6 | a down-pointing chevron, at the pit | windowNeon | 10 |
| Trail pixels | 4 × (3.6 × 3.6 × 0.4): (3,1), (8,1), (5,2), (6,2) | above the chevron's arms | screenDim | 4 |
| Caps | 2 × (6 × 8 × 6) | on the pylons, band 104-112 | metalLight | 2 |
| Antennas | 2 × (1 × 4 × 1) | band 112-116 | metalLight | 2 |
| **Total** | | | | **≈ 26 parts**, 1 bulb, 2 blink emitters (on cells 5,3 and 6,3) |

- **The opening** under the lintel (32 wide, band 52-88) shows the ring-128 wall through the arch.
- **Top floor:** it sees two capped towers joined by a beam (band 99.4-116, 7.7° × 21.9°). The lintel's top is 16 under the ceiling, below the eye-line zone, and the caps and antennas give the vertical relief.
- **Middle floor:** it sees the screen whole: 5.4° × 18.9° (29 × 123 px phone).
- **The chevron** points down at the pit, a playful "dig deeper". Option for Max: a pixel Blinktail Fox face instead, with the same cell budget.
- **Light:** GateLight 30 above the rooftop and 6 towards the pit, range 34, brightness 0.8.

---

## 7. Flow features

### 7.1 Two light columns by the elevator rail

- **Where:** along ±16 from north's middle, ring 67 (66-68), from the street to the ceiling.
- **Parts:**
  - Base 4 × 4 × 4 (band 4-8, ring 65-69, metalDark).
  - Beam 2 × 110 × 2 (band 8-118, glowNeon, transparency 0.75).
  - Collars 3 × 1 × 3 at band 36 and 68 (metalDark).
  - Cap 2 × 2 × 2 (band 118-120, metalDark).
  - 5 parts each, plus one rising-squares emitter on the base.
- **Why ±16 and not just outside the notch (±4):**
  - The landing's name signs fill along 4.4-14.8 at band 113-119, and the depth plates fill 4.2-11.2. Columns at ±6 would vanish behind both.
  - At ±16 they frame the deck (edge at 15) and the rail. From the pit's centre they stand at ±13.4°.
  - Top floor: two lit lines 11.5° tall either side of the landing. Middle floor: 38.6° tall. Bottom floor: the full height.
- **Clearances (computed):**
  - The hang posts are at 13.4-15 (touching, no overlap).
  - The deck's edge is at 15.
  - The nearest point to the axis is the base's inner corner, 66.5 studs out (dig cylinder: 64).
  - They pass behind the north pit-boundary panels (ring 64-65).
- **They do not pierce the deck.**

### 7.2 The square fall (north wall, 30°, side 2)

It is placed at 30°, off the rail: at 0° the rail's yellow rack (±2.3° from the centre) would cover a 10-wide fall exactly. At 15° the right light column would stand in front of it.

| Piece | Size | Where | Colour | Parts |
|---|---|---|---|---|
| Spout (the source lip) | 12 × 8 × 8; hood 14 × 2 × 10; slot 8 × 1 × 0.6 on its pit face | on the deck at its lip, band 100-108 (hood 108-110), ring 128-136; slot at band 100.5-101.5 | metalDark / metal / fallA | 3 |
| Upper strip | 10 × 48 × 1 | band 52-100, 0.4 in front of the deck's lip (ring 125.6-126.6) | screenOff | 1 |
| Upper squares | 2 × 2 × 0.6 in 4 columns (along −3, −1, 1, 3) and 24 rows of 2 studs: 8 drops of 2 lit squares (16), plus a dim square above each drop as its trail (8) | bands by height: top third fallA, middle fallB, lower third fallC | fallA/B/C / screenDim | 24 |
| Trough | 2 rails 1 × 1 × 31.6; floor 8 × 0.4 × 31.6; 3 lit squares 2 × 0.4 × 2 at 6, 14 and 22 studs from the wall | across the rooftop (ring 95-126.6, band 52-53.4) | metalDark / screenOff / fallB | 6 |
| Lower strip | 10 × 48 × 1 | band 4-52, 0.4 in front of the rooftop's lip (ring 93.6-94.6) | screenOff | 1 |
| Lower squares | 16 lit, 8 dim | as above | fallA/B/C / screenDim | 24 |
| Collector (the basin) | 14 × 2 × 10 box; inner plate 10 × 0.4 × 6; 5 lit squares 2 × 0.4 × 2; 4 foam squares 2 × 1 × 2 along the strip's foot | street, band 4-6, ring 83.6-93.6 | metalDark / screenOff / fallA-C / foam | 11 |
| Emitters | drops down the upper strip (from the slot); squares sliding along the trough; drops down the lower strip (from the rooftop's lip); a splash in the collector | | | 4 hosts (unseen plates) |
| **Total** | | | | **≈ 74 parts**, 4 emitters |

- It never reaches the dig floor: the collector's front is at ring 83.6.
- **Banding:** three Neon scales, none clipped.
- **Glow:** each strip is 13.3% lit.
- **Views:** middle floor, the upper strip 19° tall (102 × 27 px); bottom floor, the lower strip 25° (134 × 35 px); top floor, only the spout (3.2° × 4.8°).
- **Pattern** (column, first row from the top, cells):
  - upper: (1,2,2) (1,14,2) (2,6,2) (2,19,2) (3,1,2) (3,11,2) (4,8,2) (4,21,2);
  - lower: (1,5,2) (1,17,2) (2,2,2) (2,12,2) (3,8,2) (3,20,2) (4,3,2) (4,15,2).

### 7.3 Four light strips (ceiling to street)

Each strip is a trace 2 wide (traceNeon, 0.4 proud) that follows the stepped walls. A pad 4 × 0.6 × 4 (metalLight) sits at every right-angle turn.

| Strip | Angle | Route | Ends at |
|---|---|---|---|
| S1 | 48 | straight down the backdrop, across the deck, down the ring-128 wall, across the rooftops, down the ring-96 wall; on the street it jogs 8 counter-clockwise | animal spot at 42 |
| S2 | 135 | straight all the way | spot 135 |
| S3 | 210 | jogs 12 counter-clockwise halfway across the deck and 12 back on the rooftops (a Z) | spot 210 |
| S4 | 280 | straight to the rooftops; there it forks into two traces 6 apart down the ring-96 wall and across the street | spot 280, between the two ends |

- **Segments:**
  - backdrop vertical, band 100-120 at ring 159.6 (20);
  - deck run, band 100-100.4 (32);
  - ring-128 vertical, band 52-100 at ring 126.6 (48);
  - rooftop run (31.6);
  - ring-96 vertical, band 4-52 at ring 94.6 (48);
  - street run to ring 76, with an end pad at ring 72-76.
- **About 14 parts each (S4 about 18): 60 in all.**
- **Views:** the top floor sees the backdrop part as a lit line on the skyline (6.7° tall). The middle floor sees the ring-128 part (18.9°), the bottom floor the ring-96 part (24.8°). Every compass look from every floor holds at least one strip.
- **Lesson 7 (each direction different):** the four routes differ (L, straight, Z, fork), so each direction looks different.

---

## 8. Walls

### 8.1 Towers of the machine city

Each tower is three models at one angle: a front on the street's wall (ring 96), a front on the rooftops' wall (ring 128) and a top on the skyline deck. So it reads as one building stepping back through the three levels. The bible asks for this: "towers start on the street and pass through all three levels".

| Tower | Angle | Width | Street front (band) | Rooftop front (band) | Top w × h × d (band) | Antenna (to band) | Lit edge |
|---|---|---|---|---|---|---|---|
| T1 | 64 | 16 | 4-48 | 52-88 | 12 × 10 × 12 (100-110) | 8 (118) | left |
| T2 | 104 | 12 | 4-40 | 52-96 | 10 × 12 × 10 (100-112) | – | right |
| T3 | 238 | 14 | 4-44 | 52-92 | 12 × 8 × 12 (100-108) | 6 (114) | left |
| T4 | 266 | 12 | 4-48 | 52-84 | 8 × 12 × 10 (100-112) | 6 (118) | right |
| T5 | 340 | 12 | 4-44 | 52-92 | 10 × 8 × 10 (100-108) | 6 (114) | left |

- **A front:**
  - a slab `width × height × 2`, 2 proud of its wall, in facade colour, with the strong tile on its pit face (`Art.tileWall`);
  - a cornice `(width + 1) × 1 × 2.6` (metalDark) on top;
  - one lit edge 1 wide (traceNeon) up the named vertical edge;
  - windows 2 × 2 × 0.4 (windowNeon) on 4-stud cells in rows every 8 studs (window middles at 6, 14, 22, 30, 38 above the foot). About a third are lit, never two side by side, picked by `Random(404)`. Unlit cells get no part.
  - A 48-stud front touches the next cap's underside; a front of 44 or less stops below it.
- **A top:**
  - the block in facade colour, its pit face 2 behind the deck's lip (ring 130);
  - a cap 2 smaller and 1 tall (metalDark);
  - two lit windows;
  - an antenna 1 × h × 1 (metalLight) with a beacon 1 × 1 × 1 (windowNeon) on it. The highest beacon (T1, T4) ends at band 119, 1 under the ceiling.
  - Beacon blink emitters go on T1 and T3.
- **Count:** about 23 parts per tower, 115 in all, plus 10 Textures.
- **Views:** T1's street front from the bottom floor is 22.8° tall; its rooftop front from the middle floor 14.1°; its top and antenna from the top floor 7.0° × 4.6° (37 × 30 px).
- **Glow:** 12.5% on a 12 × 40 front.
- **The Reactor's background (160-200) has no tower.**

### 8.2 Alcoves (8) and street spots (4): 12 animal spots

The alcoves use `Biome.alcove` (BiomeBuild L409-424), with B02's sizes:
- recess 8 × 7 × 0.6 (recess);
- ledge 9.4 × 1 × 3.2 (cap);
- arch 9.4 × 1.4 × 1 (metalLight);
- spot 3 × 0.3 × 3 (pop).

Biome04 adds a lamp under each arch: 4 × 0.6 × 0.4, windowNeon, 2.3% of the alcove.

| # | Angle | Wall (foot) | Ledge band | Floor it serves |
|---|---|---|---|---|
| 1 | 40 | ring 96 (street, 4) | 10 | bottom (eye 11.74): 4.2° × 5.0° |
| 2 | 224 | ring 96 | 34 | bottom (raised look) |
| 3 | 52 | ring 128 (rooftops, 52) | 58 | middle, below the eye |
| 4 | 122 | ring 128 | 82 | middle, above the eye |
| 5 | 226 | ring 128 | 70 | middle (eye 67.74): 3.3° × 3.8° |
| 6 | 292 | ring 128 | 70 | middle |
| 7 | 142 | ring 160 (deck, 100) | 108 | top (head 108.5): 2.8° × 3.1° |
| 8 | 326 | ring 160 | 108 | top |

- **Three walls and six heights,** so at any depth some spots are just above eye level (bible intro, MD 23).
- **The main wall** (ring 128) holds four alcoves at three heights.
- **Street spots:** at 42, 135, 210 and 280, ring 68 (66.5-69.5), each where a light strip ends. The glowing line leads the eye to the animal, and the spots sit in the quiet gaps.
- **The count is 12** (WorldChecks wants 8-12).

---

## 9. Ceiling: circuit boards and cable bundles

- **The slab:** the ceiling colour with the strong tile (`ceilingTile = true`).
- **Clusters:** three, over Server Row, the Drone Dock and the Screen Gate, each with 3 boards and 3 bundles. There is no clutter elsewhere:
  - none over the landing (0 ± 22° inside ring 100);
  - nothing within 20 studs of the Reactor; its own board is its only ceiling piece, and the nearest other piece is 49 studs away.

**Boards** (angle, ring, width along × depth across, traces):

| Cluster | Boards |
|---|---|
| E | (66, 80, 20 × 14, 1), (88, 100, 24 × 16, 2), (108, 80, 20 × 14, 1) |
| W | (233, 80, 20 × 14, 1), (256, 100, 24 × 16, 2), (270, 80, 20 × 14, 1) |
| NW | (294, 80, 20 × 14, 1), (310, 100, 24 × 16, 2), (318, 80, 20 × 14, 1) |

- **A board:**
  - a plate 1 thick (band 119-120);
  - each trace an L of two segments (traceNeon, 1 wide, 0.4 thick): 0.7 of the width along, then 0.6 of the depth across;
  - 3 pads 2 × 0.4 × 2 (metalLight) per L;
  - one chip 4 × 1.6 × 4 (chip) under it.
  - 7 to 12 parts.

**Bundles**, each hanging from a board (angle, ring, kind):

| Cluster | Bundles |
|---|---|
| E | (62, 80, C), (70, 82, A), (108, 78, B) |
| W | (230, 80, A), (236, 82, C), (270, 78, B) |
| NW | (290, 82, B), (316, 80, A), (320, 78, C) |

- **Kinds** (cable length under the clamp):
  - A: three cables of 8, 13 and 6.
  - B: two cables of 14 and 10, plus a squared loop 12 down, 6 across and 12 up (cables are routed, never curved).
  - C: four cables of 16, 11, 7 and 13.
- **Parts:**
  - clamp 8 × 2 × 4 (metalDark);
  - cables 1.6-2 square (cableA/B/C);
  - a plug 2.4 × 2 × 2.4 (metalDark) on each cable's end, with a tip 1 × 0.6 × 1 under it (traceNeon and windowNeon by turns).
- **Drops** (clamp, cable and plug): 10-20 studs. Bottoms at band 100-110: the bundles cross the eye line as vertical masses. The loop's bottom bar (6 × 1.6) is at band 104.4, 15.6 under the ceiling: below the eye-line zone, and short. Lengths differ inside every cluster, so no row of ends forms a line.
- **View:** a 20-stud bundle at ring 80 is 10.9° × 3.7° from the top floor (58 × 24 px).
- **Counts:** 9 boards (~90 parts) and 9 bundles (~100 parts).

---

## 10. Floating

- **Drones** (kit Drone, "a body and four slabs"), within 20 studs of the ceiling, each with a blink emitter (angle, ring, band, yaw, scale):
  - D1 (222, 84, 110, 300, 1.4) and D2 (240, 94, 112, 30, 1.3): leaving the Dock.
  - D3 (40, 76, 108, 200, 1.4): coming in at the Arrival.
  - From the top floor a drone is 2.6° × 7.8° (14 × 51 px). With the two at the Dock and two on rooftop pads (PadDrone), there are 7 drones in all.
- **Hoops:** three square rings, bar 2, 1 deep, in drone colour, facing the pit. Each is lit only at its 4 outer corners (pips 1 × 1 × 1.2, traceNeon): (250, 98, middle band 104, outer 12), (248, 88, 106, 10), (246, 78, 108, 8). The line of shrinking frames out of the Dock reads as a tunnel from the pit and echoes the Reactor. 8 parts each.
- **"Turning" cubes:** (92, 76, band 104, side 4), (100, 82, 110, side 3), (118, 74, 100, side 4).
  - Each is screenDim, turned to stand on a corner (rot ≈ 35, 45, 0), with a lit belt round its middle (traceNeon, 0.6 tall, 0.2 wider than the cube).
  - One sparkle emitter sits on an unseen plate among them.
- **Street motes:** three unseen plates 40 × 1 × 24 at band 8, ring 80, at 84, 252 and 310. They give rising light squares (the bible's particle).

---

## 11. Terraces: prop kit and story groups

### 11.1 Kit (ReplicatedStorage.WorldKit.GlowCircuit)

Rows are in section 18. The front is −Z; yaw 180 faces the pit.

| Model | Size w × h × d | Parts | Glow | Notes |
|---|---|---|---|---|
| LightPost | 2 × 11 × 5 | 5 | amber lamp under the head | street lamp |
| CablePylon | 10 × 17 × 4 | 7 | pip on top | three insulators on a cross arm |
| VentBlock | 6 × 5.4 × 6 | 5 | – | cross fan on top, grille at the front |
| ScreenSign | 8 × 12 × 1 | 7 | two pixels (11%) | stepped-corner screen (two crossed slabs) |
| BatteryCube | 4 × 7 × 4 | 5 | 2 of 3 charge bars (16%) | toy battery |
| Antenna | 4 × 14 × 2 | 6 | amber beacon | three cross bars |
| PipeRun | 12 × 8.5 × 11 | 7 | – | up, forward, sideways: elbows, never bends |
| HoverPad | 10 × 1.4 × 10 | 9 | 4 corner pips (4%) | pale square ring on a dark pad |
| CrateStack | 8.6 × 8 × 4.4 | 5 | – | three crates, straps |
| SatelliteDish | 8 × ~10 × 8 | 7 | amber tip | stepped slabs turned 40° |
| VendingCube | 4 × 6 × 3 | 6 | amber sign, two buttons (11%) | street |
| Drone | 8.6 × 3 × 8.6 | 10 | eye (traceNeon) | body, four rotor slabs, crossed arms, skids |
| PadDrone | 10 × 4 × 10 | 19 | pips and eye | a HoverPad with a parked Drone |
| RoofBox | 8 × 14 × 6 | 5 | window, beacon | skyline deck block |

### 11.2 Story groups (each 3 or 5 items) and placements

| Group | Items |
|---|---|
| Corner (5) | VendingCube, LightPost, CrateStack, BatteryCube, PipeRun |
| Kiosk (3) | 2 VendingCubes, LightPost |
| Pylons (3) | 2 CablePylons, CrateStack |
| RoofVents (5) | 2 VentBlocks, ScreenSign, Antenna, BatteryCube |
| Pad (3) | PadDrone, CrateStack, Antenna |
| Dish (3) | SatelliteDish (× 1.4), VentBlock, PipeRun |
| Skyline (3) | RoofBox, Antenna, VentBlock |

| Place | Placements (group, angle, ring, terrace) |
|---|---|
| Arrival | Kiosk 18/80/1 |
| Server Row | Pylons 70/80/1, Corner 98/80/1, RoofVents 66/114/2, Dish 104/110/2, Skyline 118/146/3 |
| Drone Dock | Pylons 244/80/1, Pad 238/116/2, Pad 266/114/2, Skyline 226/146/3 |
| Screen Gate | Corner 298/80/1, RoofVents 290/116/2, Skyline 316/146/3 |

- **13 placements** (B02 had 36 and B01 31): about 300 parts.
- **No group stands** under the landing (within 12.5° of north on the street) or in Reactor Square (160-200).
- **Clearances were checked by angle span against every landmark, tower, strip and alcove** (computed). The tightest is the Kiosk's light post at 24.6° (ring 78) against the fall's collector at 25.5° (ring 84+). They sit at different rings, so they do not overlap.

---

## 12. Backdrop and far city

- **Bands, top first:** sky1 6 (band 114-120), sky2 6 (108-114), sky3 8 (100-108, tiled).
- **Far towers:** 11 stepped outlines, 1 thick, two steps (the upper is 0.6 of the width), in farTower, standing on the deck's line. Each is (angle, width, height above the deck): (8, 10, 12), (42, 8, 9), (56, 12, 14), (92, 6, 10), (124, 10, 13), (150, 8, 8), (206, 12, 11), (216, 8, 9), (284, 10, 14), (296, 6, 10), (350, 8, 9).
  - None stands between 165 and 195, behind the Reactor.
  - None overlaps a strip's backdrop line, a tower top or a backdrop alcove (checked by angle span).
- **Rows of tiny amber windows:** 1 × 1 × 0.4 (windowNeon) at 3 and 7 above the deck, one every 3 studs along. Only every second one is built (lit), about 4 per tower.
- **Count:** about 66 parts.
- **View:** a 14-tall far tower is 4.7° × 4.0° from the top floor.

---

## 13. Static stand-ins for motion (no runtime scripts)

| Bible wants | Stand-in |
|---|---|
| "Blinking amber windows" (Signal Stack) | A fixed lit pattern, plus three unlit windows with a blink emitter each. A blink is a square particle with speed 0 that lives 0.25-0.6 s; rates 0.6, 0.9 and 1.3 per second, so they never pulse together. |
| "A screen showing a slow pattern" (Screen Gate) | A fixed pixel chevron with a dim trail above it (the frozen frame of a downward slide), and blinks on the tip's two cells. |
| "Drones leaving and coming back" | Drones posed along a path: parked, lifting off with a wash emitter, flying through the hoops, coming in. Each flying drone has a blink light. |
| "Slowly turning cubes" | Cubes frozen standing on a corner, with a lit belt and a sparkle emitter. |
| "Drone blink lights" | Blink emitters (section 14). |
| "Rising light squares" | Emitters on the Reactor's core, the light columns' bases and three street plates. |
| The fall of glowing squares | A fixed drop pattern banded by height, plus falling-square emitters and a splash. |
| "Humming lights" | Nothing (sound is not in scope). |
| The Reactor's rings "turning" | The top ring frozen at 45° against the two upright rings. |

---

## 14. Particles (24 emitters; the cap is 40)

All use `Biome.emitter` (BiomeBuild L383-404), then a local `tune()` that sets a rotation range and a size spread. The shared helper always gives 0-360° and one size curve, and CP2 found "evenly spaced dashes" (lesson 12). Texture: SquareParticle unless noted. LightInfluence is 0 for all.

| # | Name (host) | Rate | Lifetime | Speed | Size (spread) | Turn | Other |
|---|---|---|---|---|---|---|---|
| 1 | ReactorRise (core cap, Top) | 5 | 11-15 | 6-9 | 1.4 → 0.6 (0.4) | ±10 | spread 8, spin 15, emission 1 |
| 2 | ReactorSparks (socket, Bottom) | 2 | 0.8-1.4 | 3-6 | 0.5 → 0.2 (0.2) | 0-360 | spread 70, accel (0, −10, 0), sparkle texture |
| 3-5 | SignalBlink ×3 (glass windows, Front) | 0.6 / 0.9 / 1.3 | 0.35-0.6 | 0 | 2.2 | 0 | amber; fade 0.12 |
| 6-7 | GateBlink ×2 (cells 5,3 and 6,3) | 0.5 / 0.8 | 0.4-0.6 | 0 | 3.8 | 0 | amber |
| 8 | DockBeacon (beacon) | 0.7 | 0.25-0.4 | 0 | 2.4 | 0 | amber |
| 9 | DockWash (lifting drone's skid, Bottom) | 4 | 1.5-2.5 | 2-4 | 0.8 → 0.3 (0.2) | ±20 | spread 30, emission 0.6 |
| 10-11 | ColumnRise ×2 (column bases, Top) | 3 | 14-18 | 6-8 | 0.9 → 0.5 (0.25) | ±8 | spread 4 |
| 12 | FallUpper (unseen plate at the slot, Bottom) | 7 | from the height (48 / 12.5 ≈ 3.8) | 11-14 | 1.4 → 1.0 (0.3) | ±6 | colours fallA → fallC |
| 13 | FallSlide (trough, towards the pit) | 2 | 4.5-5.5 | 5.5-6.5 | 1.2 (0.2) | 0 | |
| 14 | FallLower (plate at the rooftop's lip, Bottom) | 7 | ≈ 3.8 | 11-14 | 1.4 → 1.0 (0.3) | ±6 | |
| 15 | FallSplash (collector's inner plate, Top) | 9 | 0.6-1.2 | 4-9 | 0.9 → 0.3 (0.3) | 0-360 | spread 40, accel (0, −30, 0), spin 60 |
| 16-18 | DroneBlink ×3 (flying drones' eyes) | 1.0 / 1.3 / 0.8 | 0.15-0.25 | 0 | 0.8 | 0 | cyan, amber, cyan |
| 19-20 | TowerBeacon ×2 (T1, T3) | 0.6 / 1.1 | 0.25-0.4 | 0 | 1.4 | 0 | amber |
| 21 | CubeSparkle (unseen plate) | 3 | 1.5-2.5 | 0.5-1.5 | 0.6 → 0.2 (0.2) | 0-360 | spread 180, spin 120, sparkle texture |
| 22-24 | StreetMotes ×3 (plates at 84, 252, 310) | 3 | 8-12 | 1.5-3 | 0.8 → 0.3 (0.3) | ±15 | spread 50, accel (0, 0.4, 0), spin 25 |

---

## 15. Lights (6 PointLights, Shadows off, all on heroes; the cap is 12)

| Light | Where | Range | Brightness | Colour |
|---|---|---|---|---|
| ReactorCoreLight | 8 in front of the core, band 24 | 40 | 1.2 | C.glow |
| ReactorTopLight | 3 in front of R3's middle, band 97.6 | 36 | 1.0 | C.glow |
| SignalLight | Signal Stack, 30 up, 10 out | 34 | 0.9 | (255, 176, 96) |
| DockLight | Drone Dock, 34 up, 9 out | 36 | 0.9 | C.glow |
| GateLight | Screen Gate, 30 up, 6 out | 34 | 0.8 | C.glow |
| Lamp | the landing (shared) | 34 | 0.7 | (255, 226, 170) |

---

## 16. Ambience preset (`BiomeAmbience.luau`)

It starts from the vault's "Neon city" with the ambient kept far above it. The underground rule holds: GlobalShadows off, the sun overhead, ambient carries the walls.

**Why the ambient is higher than Crystal Falls':**

- My sampling of CP2 `b02_bottom_level_E` under CF's preset (`scratchpad\b04\clus.py`) shows:
  - CF's wall (luminance 0.082) renders with a median L 0.30 and dark squares 0.23.
  - CF's recess (0.031) renders #010042, L 0.17, near-black.
- Glow Circuit's wall is 0.040 with dark squares 0.023. Under CF's light it would render near-black.
- Lifting the wall to just under CF's render needs about 1.6 times CF's light on vertical faces. The ambient gives it, not the exposure, so the Neon chart stays close to CF's conditions.
- The biome stays darker because its colours are darker.

Insert after the CrystalFalls preset (L56-75), and change L17's order:

```lua
Ambience.order = { "Surface", "BlossomValley", "CrystalFalls", "WaferCliffs", "GlowCircuit" } -- top to bottom; biome i is order[i + 1]
```

```lua
	GlowCircuit = { -- from the vault's "Neon city", with the ambient kept far above its (40, 30, 60): the palette's wall
		-- (luminance 0.040) and its dark squares (0.023) render black under Crystal Falls' light, so the walls get about
		-- 1.6 times that light (from the ambient, not the exposure, so the Neon chart still holds); the biome stays the
		-- darkest because its colours are. A cool top light lifts the dig floor (#1D2434, a decided colour). Bloom small
		-- and tight, so the rings keep their open middles and the shapes their edges. Not tuned in Studio yet (spec v001).
		lighting = {
			ClockTime = 12,
			GeographicLatitude = 23.5,
			Brightness = 1,
			Ambient = Color3.fromRGB(186, 200, 240),
			OutdoorAmbient = Color3.fromRGB(186, 200, 240),
			ColorShift_Top = Color3.fromRGB(170, 200, 255),
			ColorShift_Bottom = Color3.fromRGB(36, 54, 110),
			EnvironmentDiffuseScale = 0,
			EnvironmentSpecularScale = 0,
			ExposureCompensation = 0.2,
			GlobalShadows = false,
		},
		atmosphere = { Density = 0.28, Offset = 0, Color = Color3.fromRGB(64, 88, 148), Decay = Color3.fromRGB(36, 46, 100), Glare = 0, Haze = 1 },
		grade = { Brightness = 0, Contrast = 0.05, Saturation = 0.1, TintColor = Color3.fromRGB(232, 240, 255) },
		bloom = { Intensity = 0.5, Size = 14, Threshold = 1 },
	},
```

- **Numbers against the recipe and CF:**
  - Ambient luminance is 1.6 times CF's (150, 168, 188) in linear light, and about 4.6 times the recipe's in G.
  - Contrast is 0.05 (CF 0.1; a lower contrast lifts the darks).
  - Saturation is 0.1 (CF 0.2) to keep the floor calm.
  - Bloom is 0.5 / 14 / 1, against the recipe's 1.2 / 36 / 0.9 and CF's 0.8 / 30 / 1. Size 14 keeps the halo within about 4 studs at the top floor's distance on a phone, so R3's 14-stud opening stays open.
- **Order dependency:** `order[5]` needs `WaferCliffs` at `order[4]`, or a placeholder entry, before any GlowCircuit shot is taken.
- **Tuning order:**
  1. Ambient: vertical faces see only this.
  2. Brightness: tops and the floor.
  3. ExposureCompensation last: it moves the Neon too, so re-run the chart after.

---

## 17. Budget estimate (computed, `budget.py`)

| Area | Parts |
|---|---|
| Shell (slab 76, trim 91, cliffs 48, caps 220, backdrop 72) | 507 |
| Landing (shared code) | 25 |
| Ring Reactor | 82 |
| Signal Stack / Drone Dock / Screen Gate | 28 / 42 / 26 |
| Light columns / square fall / light strips | 10 / 74 / 60 |
| Towers (5 × 3 models) | 115 |
| Alcoves 32 + spot markers 12 | 44 |
| Ceiling: boards ~90, bundles ~100 | 190 |
| Floating: drones 30, hoops 24, cubes 7 | 61 |
| Far city | 66 |
| Story groups (13) | ~300 |
| Light bulbs, emitter plates | ~12 |
| **Total** | **≈ 1,700 parts** (range 1,500-2,000) |

- **Textures:** about 206 (shell ~190, landing 6, tower fronts 10).
- **SurfaceGuis and labels:** 10.
- **Models:** about 110. **Folders:** about 25.
- **Instances:** about **2,100** (range 1,900-2,500).
- **Lights:** 6, with 0 shadow lights.
- **Emitters:** 24. **Textures** have no limit.
- **Against the mobile caps** (10,000 instances, 12 lights, 3 shadow lights, 40 emitters): about 21% of the instance budget. That leaves room for the Blender meshes that replace props later.
- **Calmer than B01** (2,304 instances) **and B02** (3,006) by design: 13 story groups instead of 31-36, with empty ground between places.

---

## 18. WorldConfig: Config.B04 in full

**Where:** `gen/WorldConfig.luau`. The world session owns this section; use exact-string edits only (`PHASE3_PLAN.md`).
- Insert after Config.B02's closing `}` (line 1558 now: the line after its `texture = {...}`). If Config.B03 exists by then, insert after Config.B03.
- It goes before `function Config.square` (line 1560 now).
- When biome 3 is built, set `Config.BuiltBiomes = 4` (line 960 now).

```lua
-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 4: GLOW CIRCUIT (BIOME_BIBLE.md; palette from BiomePalette[4]). A buried toy machine city of chunky dark blocks
-- with lit windows, screens and humming lights, in three city levels: the street (ring 64 to 96), the rooftops (96 to
-- 128) and the skyline deck (128 to 160), under a circuit-board ceiling. The darkest biome so far, never black: the
-- palette's wall (luminance 0.040) and the dig floor (0.018) are lifted by the preset's light, not by their colours.
-- Shape language: open square frames and routed lines. Rings, gantries, shelves and an arch you can see through;
-- cables, pipes and glow traces that run straight and turn at right angles; nothing round, no grid over a surface.
-- Glow only on edges and in sparse lit patterns: at most a sixth of any object, and two parallel glow lines on one
-- surface at least 16 studs ("two tiles") apart. Five places with empty ground between them: the Arrival (north),
-- Server Row (east), Reactor Square (south), the Drone Dock (west) and the Screen Gate (north-west).
-- Changed against the bible: the three smaller landmarks stand on the rooftops (the skyline deck has 20 studs under
-- the ceiling); the Ring Reactor's top ring is turned 45 degrees and hangs behind the middle ring (a flat ring at the
-- top floor's eye line reads as a bar, CP2); the backdrop is lifted (the bible's top bands render black); eight
-- alcoves are added on three walls; the fall of squares is on the north wall's second side (30 degrees), clear of the
-- rail. NOT COMPARED with the reference game's neon zone: frames 3 to 5 never arrived. Names stay placeholders.
-- Every new part colour has luminance 0.046 or more; Neon part colours other than glowNeon are uncalibrated.
-- ---------------------------------------------------------------------------------------------------------------------
Config.B04 = {
	index = 4,
	key = "GlowCircuit",
	name = "Glow Circuit",
	folder = "B04_GlowCircuit",
	seed = 404, -- only the towers' lit windows use it
	strongTile = true, -- the strong tile, for a dark wall
	ceilingTile = true, -- the slab's underside gets our tile (CP2 review: a near-black ceiling read as a void)
	terraces = {
		{ floor = 4, inner = 64, outer = 96 }, -- the street: the Ring Reactor, vending cubes, cable pylons, animal spots (level with the bottom floor)
		{ floor = 52, inner = 96, outer = 128 }, -- the rooftops: three landmarks, vents, screens, parked drones
		{ floor = 100, inner = 128, outer = 160 }, -- the skyline deck: tower tops and antennas (20 studs under the ceiling)
	},
	-- the far wall, top first: { height, colour, tile }. Dark navy to a lighter horizon (the bible's bands, lifted).
	backdrop = { ring = 160, bands = { { 6, "sky1" }, { 6, "sky2" }, { 8, "sky3", tile = true } } },
	trim = { { 2, "trimDark" }, { 4, "trimMid", tile = true }, { 1, "trimDark" }, { 1, "traceNeon", neon = true } }, -- a thin, dim glow line on the ceiling's edge (CP2: the 2-stud stripe was the brightest shape)
	nameSides = { 6, 12, 18 },
	colors = {
		ceiling = Color3.fromRGB(46, 78, 126), -- luminance 0.075; its tiled dark squares 0.042
		trimDark = Color3.fromRGB(48, 72, 118),
		trimMid = Color3.fromRGB(70, 98, 150), -- not the light cap: a 4-stud light ring would run round the top of every view
		plate = Color3.fromRGB(156, 182, 222), -- a light plate with dark letters (contrast 7.5:1; a dark plate rendered black in Crystal Falls)
		plateText = Color3.fromRGB(22, 34, 70),
		sky1 = Color3.fromRGB(40, 60, 102), -- the backdrop, top first (bible #0A1022 to #2A4C9A, lifted: luminance 0.046, 0.070, 0.115)
		sky2 = Color3.fromRGB(48, 74, 126),
		sky3 = Color3.fromRGB(60, 94, 160),
		farTower = Color3.fromRGB(40, 60, 104), -- far city outlines, darker than the horizon band they stand on
		board = Color3.fromRGB(44, 104, 128), -- circuit boards under the ceiling: teal, a step lighter than the slab
		chip = Color3.fromRGB(66, 76, 106),
		metalDark = Color3.fromRGB(62, 78, 112),
		metal = Color3.fromRGB(96, 116, 152),
		metalLight = Color3.fromRGB(150, 168, 198),
		reactor = Color3.fromRGB(206, 220, 240), -- the Ring Reactor's rings: the lightest plain colour in the biome (value ladder)
		facade = Color3.fromRGB(52, 80, 136), -- tower fronts on the walls, a step lighter than the wall
		cableA = Color3.fromRGB(62, 72, 104),
		cableB = Color3.fromRGB(96, 108, 138),
		cableC = Color3.fromRGB(56, 108, 124),
		screenOff = Color3.fromRGB(44, 78, 98), -- a screen that is off: dark teal glass, not black
		screenDim = Color3.fromRGB(72, 122, 142), -- a dim pixel
		glass = Color3.fromRGB(52, 72, 112), -- an unlit window
		drone = Color3.fromRGB(150, 170, 204),
		dish = Color3.fromRGB(178, 192, 214),
		crateA = Color3.fromRGB(128, 102, 80),
		crateB = Color3.fromRGB(96, 112, 134),
		vend = Color3.fromRGB(84, 110, 160),
		pipe = Color3.fromRGB(84, 98, 128),
		recess = Color3.fromRGB(60, 74, 122), -- alcove backs: indigo, not black (0.031 rendered as a hole in Crystal Falls)
		foam = Color3.fromRGB(168, 208, 226), -- the pale squares where the square fall lands
		-- Neon part colours. Neon roughly doubles a part colour and clips at 255 (research/render_check_v001.md). Only
		-- glowNeon (the palette's) is measured; each one below needs a row in the Neon chart under this biome's preset.
		coreNeon = Color3.fromRGB(96, 123, 128), -- #BFF6FF x 0.5: the Reactor's core, the brightest glow in the biome (predicted #81DDEE)
		traceNeon = Color3.fromRGB(18, 101, 112), -- glow x 0.44: traces, strips, pips, the trim line; dimmer than the Reactor's rims (predicted #0092B8)
		windowNeon = Color3.fromRGB(168, 106, 22), -- accent x 0.66: amber windows, lamps, beacons, the Gate's chevron (predicted #FFA300)
		fallA = Color3.fromRGB(19, 106, 117), -- glow x 0.46, 0.42, 0.38: the square fall's three bands, none clipped
		fallB = Color3.fromRGB(17, 97, 107),
		fallC = Color3.fromRGB(16, 87, 97),
	},
	-- The prop kit (ReplicatedStorage.WorldKit.GlowCircuit). The front is -Z (yaw 180 faces the pit). Bodies on the
	-- 2-stud grid; trims, pips and glass 0.4 to 1 thick. Turned parts (dish slabs, drone arms) are placed by eye.
	kit = {
		LightPost = { -- a street lamp: an amber light under a head that reaches forward
			{ "Base", 2, 1, 2, 0, 0, 0, "metalDark" }, { "Pole", 1, 10, 1, 0, 1, 0, "metal" }, { "Arm", 1, 1, 4, 0, 10, -1.5, "metal" },
			{ "Head", 2, 1, 3, 0, 10, -3.5, "metalDark" }, { "Lamp", 1.6, 0.4, 2.4, 0, 9.6, -3.5, "windowNeon", { neon = true } },
		},
		CablePylon = { -- a pylon with three insulators on a cross arm and a small light on top
			{ "Foot", 4, 1, 4, 0, 0, 0, "metalDark" }, { "Mast", 2, 15, 2, 0, 1, 0, "metal" }, { "Arm", 10, 1, 1, 0, 14, -1.5, "metalDark" },
			{ "Insulator", 1, 2, 1, -4, 12, -1.5, "cableB" }, { "Insulator", 1, 2, 1, 0, 12, -1.5, "cableB" }, { "Insulator", 1, 2, 1, 4, 12, -1.5, "cableB" },
			{ "Pip", 1, 1, 1, 0, 16, 0, "traceNeon", { neon = true } },
		},
		VentBlock = { -- a rooftop vent: a box, a fan housing and a cross fan, a grille at the front
			{ "Box", 6, 4, 6, 0, 0, 0, "metal" }, { "Housing", 5, 1, 5, 0, 4, 0, "metalDark" },
			{ "Fan", 4, 0.4, 1, 0, 5, 0, "metalLight" }, { "Fan", 1, 0.4, 4, 0, 5, 0, "metalLight" }, { "Grille", 4, 2, 0.4, 0, 1, -3.2, "glass" },
		},
		ScreenSign = { -- a screen with stepped corners (two crossed slabs) on two posts, two lit pixels
			{ "Post", 1, 6, 1, -3, 0, 0, "metalDark" }, { "Post", 1, 6, 1, 3, 0, 0, "metalDark" },
			{ "Frame", 8, 4, 1, 0, 7, 0, "metalDark" }, { "Frame", 6, 6, 1, 0, 6, 0, "metalDark" }, { "Screen", 6, 4, 0.4, 0, 7, -0.7, "screenOff" },
			{ "Pixel", 2, 2, 0.2, -1.5, 8, -1, "traceNeon", { neon = true } }, { "Pixel", 1, 1, 0.2, 1.5, 9, -1, "windowNeon", { neon = true } },
		},
		BatteryCube = { -- a big toy battery with a charge meter: two of three bars lit
			{ "Body", 4, 6, 4, 0, 0, 0, "crateB" }, { "Terminal", 2, 1, 2, 0, 6, 0, "metalLight" },
			{ "Bar", 2.4, 0.8, 0.4, 0, 1.2, -2.2, "traceNeon", { neon = true } }, { "Bar", 2.4, 0.8, 0.4, 0, 2.4, -2.2, "traceNeon", { neon = true } },
			{ "Bar", 2.4, 0.8, 0.4, 0, 3.6, -2.2, "glass" },
		},
		Antenna = { -- a mast with three cross bars and an amber beacon
			{ "Foot", 2, 1, 2, 0, 0, 0, "metalDark" }, { "Mast", 1, 12, 1, 0, 1, 0, "metalLight" },
			{ "Bar", 4, 0.6, 0.6, 0, 6, 0, "metal" }, { "Bar", 3, 0.6, 0.6, 0, 9, 0, "metal" }, { "Bar", 0.6, 0.6, 2, 0, 11, 0, "metal" },
			{ "Beacon", 1, 1, 1, 0, 13, 0, "windowNeon", { neon = true } },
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
			{ "Base", 4, 2, 4, 0, 0, 0, "metalDark" }, { "Neck", 1, 4, 1, 0, 2, 0, "metal" },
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
			{ "Skid", 0.6, 1, 4, -1.6, 0, 0, "metalDark" }, { "Skid", 0.6, 1, 4, 1.6, 0, 0, "metalDark" }, { "Body", 4, 2, 4, 0, 1, 0, "drone" },
			{ "Arm", 8, 0.6, 0.6, 0, 2, 0, "metal", { rot = { 0, 45, 0 } } }, { "Arm", 8, 0.6, 0.6, 0, 2, 0, "metal", { rot = { 0, -45, 0 } } },
			{ "Rotor", 3, 0.4, 3, -2.8, 2.6, -2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 2.6, -2.8, "metalDark" },
			{ "Rotor", 3, 0.4, 3, -2.8, 2.6, 2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 2.6, 2.8, "metalDark" },
			{ "Eye", 2, 0.8, 0.4, 0, 1.6, -2.2, "traceNeon", { neon = true } },
		},
		PadDrone = { -- a hover pad with a drone parked on it (one model, so the drone stands on the pad)
			{ "Pad", 10, 1, 10, 0, 0, 0, "metalDark" },
			{ "Ring", 8, 0.4, 1, 0, 1, -3.5, "metalLight" }, { "Ring", 8, 0.4, 1, 0, 1, 3.5, "metalLight" }, { "Ring", 1, 0.4, 6, -3.5, 1, 0, "metalLight" }, { "Ring", 1, 0.4, 6, 3.5, 1, 0, "metalLight" },
			{ "Pip", 1, 0.4, 1, -4.5, 1, -4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, -4.5, "traceNeon", { neon = true } },
			{ "Pip", 1, 0.4, 1, -4.5, 1, 4.5, "traceNeon", { neon = true } }, { "Pip", 1, 0.4, 1, 4.5, 1, 4.5, "traceNeon", { neon = true } },
			{ "Skid", 0.6, 1, 4, -1.6, 1, 0, "metalDark" }, { "Skid", 0.6, 1, 4, 1.6, 1, 0, "metalDark" }, { "Body", 4, 2, 4, 0, 2, 0, "drone" },
			{ "Arm", 8, 0.6, 0.6, 0, 3, 0, "metal", { rot = { 0, 45, 0 } } }, { "Arm", 8, 0.6, 0.6, 0, 3, 0, "metal", { rot = { 0, -45, 0 } } },
			{ "Rotor", 3, 0.4, 3, -2.8, 3.6, -2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 3.6, -2.8, "metalDark" },
			{ "Rotor", 3, 0.4, 3, -2.8, 3.6, 2.8, "metalDark" }, { "Rotor", 3, 0.4, 3, 2.8, 3.6, 2.8, "metalDark" },
			{ "Eye", 2, 0.8, 0.4, 0, 2.6, -2.2, "traceNeon", { neon = true } },
		},
		RoofBox = { -- a small block for the skyline deck: a lit window, a mast and a beacon
			{ "Box", 8, 6, 6, 0, 0, 0, "facade" }, { "Cap", 6, 1, 4, 0, 6, 0, "metalDark" }, { "Window", 2, 2, 0.4, -2, 2, -3.2, "windowNeon", { neon = true } },
			{ "Mast", 1, 6, 1, 2, 7, 1, "metalLight" }, { "Beacon", 1, 1, 1, 2, 13, 1, "windowNeon", { neon = true } },
		},
	},
	-- The lead landmark: the Ring Reactor, three square rings stacked one above another round a short core block, from
	-- the street to the ceiling; you can see through all three. R1 holds the core; R2 is the widest, its middle at the
	-- middle floor's eye; R3 is turned 45 degrees and hangs from a socket in a circuit board on the ceiling by its top
	-- corner and from two cables at its side corners, in a plane behind R2, its bottom corner showing inside R2. No
	-- horizontal edge sits near the top floor's eye line (CP2 lesson 2).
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
		status = Vector3.new(2, 2, 0.4), -- amber lights on R1's top clamps and R2's bottom clamps
		core = Vector3.new(12, 12, 12), coreCap = Vector3.new(8, 4, 8), slot = Vector3.new(8, 2, 0.4), slotAt = 5, -- on R1's bottom bar
		conduits = { { 0, 4 }, { -8, 2 }, { 8, 2 } }, -- { studs along, side }: pipes from R1's top to R2's bottom
		top = { outer = 26, bar = 6, ring = 88, drop = 4 }, -- R3: a diamond, its plane 8 behind, its top corner this far under the ceiling
		cornerClamp = 6, -- turned cubes on R3's corners
		socket = Vector3.new(6, 4, 6), -- the ceiling socket R3's top corner hangs in
		cable = 2, cableClamp = Vector3.new(4, 2, 4), -- the two cables from R3's side corners to the ceiling
		board = Vector3.new(44, 1, 24), boardTrace = 1, boardTraceThick = 0.4, boardPad = Vector3.new(2, 0.4, 2), -- the board R3 plugs into
		rim = { width = 1, thick = 0.4 }, -- the lit inner edge of every ring: 12 to 14 percent of a ring's face
		plaza = { out = 3, trace = 1, thick = 0.2 }, -- a glowing outline on the street round the plinth, this far out
		posts = { -24, 24 }, postOut = 70, -- two light posts flanking the plinth
		rise = { rate = 5, lifetime = { 11, 15 }, speed = { 6, 9 }, size = { 1.4, 0.6 }, sizeSpread = 0.4, transparency = { 0, 0.4 }, fade = 0.1, spread = 8, spin = 15, turn = { -10, 10 }, emission = 1 },
		sparks = { rate = 2, lifetime = { 0.8, 1.4 }, speed = { 3, 6 }, size = { 0.5, 0.2 }, sizeSpread = 0.2, transparency = { 0, 0.3 }, fade = 0.1, spread = 70, accel = Vector3.new(0, -10, 0), spin = 90, emission = 1 },
		light = { core = { range = 40, brightness = 1.2, out = 8 }, top = { range = 36, brightness = 1, out = 3 } },
	},
	signal = { -- Signal Stack: server cubes stacked off-centre, an open rack between two of them, a dish on a mast
		angle = 84, ring = 112, -- on the rooftops
		base = Vector3.new(20, 8, 16), doors = { -5, 5 }, door = Vector3.new(4, 6, 0.4),
		cubes = { { Vector3.new(16, 12, 14), 2, 8, "metal" }, { Vector3.new(14, 12, 12), -3, 26, "metalDark" }, { Vector3.new(10, 10, 10), 1, 38, "metal" } }, -- { size, studs along, bottom above the rooftop, colour }
		rack = { from = 20, post = 2, plate = 1 }, -- open corner posts on cube 1, up to cube 2 (you see through)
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
		lintel = Vector3.new(48, 16, 8), lintelAt = 36, -- underside above the rooftop: band 88 to 104, under the top floor's eye-line zone
		cap = Vector3.new(6, 8, 6), antenna = Vector3.new(1, 4, 1), -- on each pylon above the lintel: vertical relief at the top floor's horizon
		screen = Vector3.new(40, 12, 0.4), cell = 4, pixel = Vector3.new(3.6, 3.6, 0.4),
		picture = { { 1, 1 }, { 2, 1 }, { 9, 1 }, { 10, 1 }, { 3, 2 }, { 4, 2 }, { 7, 2 }, { 8, 2 }, { 5, 3 }, { 6, 3 } }, -- lit cells { column, row from the top }
		trail = { { 3, 1 }, { 8, 1 }, { 5, 2 }, { 6, 2 } }, -- dim cells above the chevron's arms: a frozen slide
		blink = { { 5, 3, 0.5 }, { 6, 3, 0.8 } }, blinkSize = 3.8, -- { column, row, per second }
		edge = 1, edgeTo = 36, -- a glow line up each pylon's inner pit-facing corner, from the rooftop to the lintel
		light = { range = 34, brightness = 0.8, at = 30, out = 6 },
	},
	-- Flow features: two light columns either side of the elevator rail, the square fall, four light strips.
	columns = { -- see-through glowing columns from the street to the ceiling, framing the landing (outside the dig cylinder)
		along = 16, ring = 67, -- clear of the name signs (to along 14.8), the depth plates (to 11.2) and the deck (to 15)
		beam = 2, transparency = 0.75, base = Vector3.new(4, 4, 4), cap = Vector3.new(2, 2, 2), collar = Vector3.new(3, 1, 3), collars = { 36, 68 },
		rise = { rate = 3, lifetime = { 14, 18 }, speed = { 6, 8 }, size = { 0.9, 0.5 }, sizeSpread = 0.25, transparency = { 0.1, 0.5 }, fade = 0.1, spread = 4, spin = 10, turn = { -8, 8 }, emission = 1 },
	},
	-- The square fall: glowing squares pour from a machine on the skyline deck down the north wall's second side (30
	-- degrees: at 0 the rail's rack would cover it, at 15 the right light column would), along a trough across the
	-- rooftops and down into a collector on the street, never to the dig floor. A source lip, three bands below
	-- clipping, foam and a basin (CP2 lesson 11).
	squareFall = {
		angle = 30,
		spout = Vector3.new(12, 8, 8), hood = Vector3.new(14, 2, 10), slot = Vector3.new(8, 1, 0.6),
		strip = { width = 10, thickness = 1, proud = 0.4 }, -- a dark screen strip this far in front of each cap's lip
		cell = 2, columns = 4, square = Vector3.new(2, 2, 0.6),
		upper = { { 1, 2, 2 }, { 1, 14, 2 }, { 2, 6, 2 }, { 2, 19, 2 }, { 3, 1, 2 }, { 3, 11, 2 }, { 4, 8, 2 }, { 4, 21, 2 } }, -- { column, first row from the top, cells }
		lower = { { 1, 5, 2 }, { 1, 17, 2 }, { 2, 2, 2 }, { 2, 12, 2 }, { 3, 8, 2 }, { 3, 20, 2 }, { 4, 3, 2 }, { 4, 15, 2 } },
		bands = { "fallA", "fallB", "fallC" }, -- top third, middle, lower third of each wall
		trough = { width = 8, rail = 1, squares = { 6, 14, 22 } }, -- lit squares this far from the ring-128 wall
		basin = Vector3.new(14, 2, 10), inner = Vector3.new(10, 0.4, 6), basinSquares = { { -4, -2 }, { 0, 2 }, { 4, -1 }, { -2, 3 }, { 3, 3 } },
		foam = Vector3.new(2, 1, 2), foams = { -5, -2, 2, 5 },
		drops = { rate = 7, lifetime = { 3.8, 3.8 }, speed = { 11, 14 }, size = { 1.4, 1 }, sizeSpread = 0.3, transparency = { 0, 0.3 }, fade = 0.05, spread = 3, spin = 0, turn = { -6, 6 }, emission = 1 },
		slide = { rate = 2, lifetime = { 4.5, 5.5 }, speed = { 5.5, 6.5 }, size = { 1.2, 1.2 }, sizeSpread = 0.2, transparency = { 0, 0.2 }, fade = 0.1, spread = 2, spin = 0, turn = { 0, 0 }, emission = 1 },
		splash = { rate = 9, lifetime = { 0.6, 1.2 }, speed = { 4, 9 }, size = { 0.9, 0.3 }, sizeSpread = 0.3, transparency = { 0, 0.4 }, fade = 0.1, spread = 40, accel = Vector3.new(0, -30, 0), spin = 60, emission = 1 },
	},
	-- Four light strips from the ceiling to the street: glowing traces that follow the stepped walls and turn at right
	-- angles, each on its own route (so every direction looks different), each ending at an animal spot on the street.
	strips = {
		{ angle = 48, deck = 0, roof = 0, street = -8 }, -- jogs along the ring (studs) halfway across that level
		{ angle = 135, deck = 0, roof = 0, street = 0 },
		{ angle = 210, deck = -12, roof = 12, street = 0 },
		{ angle = 280, deck = 0, roof = 0, street = 0, fork = 6 }, -- two lines this far apart from the rooftops down
	},
	strip = { width = 2, proud = 0.4, pad = Vector3.new(4, 0.6, 4), endRing = 74 },
	-- Towers of the machine city: one front on the street's wall (ring 96), one on the rooftops' wall (ring 128) and a
	-- top on the skyline deck, at the same angle, so each reads as one building stepping back through three levels.
	towers = { -- { angle, width, street front height, rooftop front height, top size, antenna height, lit edge (-1 left, 1 right) }
		{ 64, 16, 44, 36, Vector3.new(12, 10, 12), 8, -1 },
		{ 104, 12, 36, 44, Vector3.new(10, 12, 10), 0, 1 },
		{ 238, 14, 40, 40, Vector3.new(12, 8, 12), 6, -1 },
		{ 266, 12, 44, 32, Vector3.new(8, 12, 10), 6, 1 },
		{ 340, 12, 40, 40, Vector3.new(10, 8, 10), 6, -1 },
	},
	facade = { proud = 2, cornice = Vector3.new(1, 1, 2.6), edge = 1, cell = 4, rowEvery = 8, firstRow = 6, window = Vector3.new(2, 2, 0.4), litShare = 0.34, topBack = 2, beacon = 1 },
	beacons = { 1, 3 }, -- the towers whose beacons blink
	alcoves = { -- { angle, wall (1 = ring 96, foot the street; 2 = ring 128, foot the rooftops; 3 = ring 160, foot the deck), ledge above its foot }
		{ 40, 1, 6 }, { 224, 1, 30 }, { 52, 2, 6 }, { 122, 2, 30 }, { 226, 2, 18 }, { 292, 2, 18 }, { 142, 3, 8 }, { 326, 3, 8 },
	},
	alcove = { recess = Vector3.new(8, 7, 0.6), ledge = Vector3.new(9.4, 1, 3.2), arch = Vector3.new(9.4, 1.4, 1), spot = Vector3.new(3, 0.3, 3), archColor = "metalLight", spotColor = "pop",
		lamp = Vector3.new(4, 0.6, 0.4) }, -- an amber lamp under each arch (Biome04's, not Biome.alcove's)
	-- The circuit-board ceiling: teal boards with glowing traces under the slab, and bundles of cables hanging 10 to 20
	-- studs from them, in three clusters over the places; none over the landing, none within 20 studs of the Ring Reactor.
	boards = { -- { angle, ring, width along, depth across, traces }
		{ 66, 80, 20, 14, 1 }, { 88, 100, 24, 16, 2 }, { 108, 80, 20, 14, 1 },
		{ 233, 80, 20, 14, 1 }, { 256, 100, 24, 16, 2 }, { 270, 80, 20, 14, 1 },
		{ 294, 80, 20, 14, 1 }, { 310, 100, 24, 16, 2 }, { 318, 80, 20, 14, 1 },
	},
	board = { thickness = 1, trace = 1, traceThick = 0.4, pad = Vector3.new(2, 0.4, 2), chip = Vector3.new(4, 1.6, 4), along = 0.7, across = 0.6 },
	bundles = { -- { angle, ring, kind }: each hangs from a board
		{ 62, 80, "C" }, { 70, 82, "A" }, { 108, 78, "B" },
		{ 230, 80, "A" }, { 236, 82, "C" }, { 270, 78, "B" },
		{ 290, 82, "B" }, { 316, 80, "A" }, { 320, 78, "C" },
	},
	bundle = {
		clamp = Vector3.new(8, 2, 4), plug = Vector3.new(2.4, 2, 2.4), tip = Vector3.new(1, 0.6, 1),
		kinds = { -- cables: { length under the clamp, studs along, studs towards the pit, side, colour }; loop: { down, across, side, colour }
			A = { cables = { { 8, -2, 0, 2, "cableA" }, { 13, 1.5, 0.5, 2, "cableB" }, { 6, 0, -1.5, 1.6, "cableC" } } },
			B = { cables = { { 14, -2.5, 0, 2, "cableA" }, { 10, 2.5, 0, 2, "cableC" } }, loop = { 12, 6, 1.6, "cableB" } },
			C = { cables = { { 16, -3, 0, 2, "cableA" }, { 11, -1, 1, 1.6, "cableB" }, { 7, 1, -1, 2, "cableC" }, { 13, 3, 0, 1.6, "cableA" } } },
		},
	},
	-- Floating: drones within 20 studs of the ceiling (first sight), a line of hoops out of the Drone Dock, cubes frozen
	-- mid-turn over Server Row, and rising light squares over the street at three places.
	drones = { { 222, 84, 110, 300, 1.4 }, { 240, 94, 112, 30, 1.3 }, { 40, 76, 108, 200, 1.4 } }, -- { angle, ring, height above the band's bottom, yaw, scale }
	hoops = { { 250, 98, 104, 12 }, { 248, 88, 106, 10 }, { 246, 78, 108, 8 } }, -- { angle, ring, middle's height, outer size }
	hoop = { bar = 2, depth = 1, pip = Vector3.new(1, 1, 1.2) }, -- lit only at its four outer corners
	cubes = { { 92, 76, 104, 4 }, { 100, 82, 110, 3 }, { 118, 74, 100, 4 } }, -- { angle, ring, height, side }
	cube = { tilt = { 35, 45, 0 }, belt = 0.6, beltOver = 0.2, plate = Vector3.new(30, 1, 14), sparkle = { rate = 3, lifetime = { 1.5, 2.5 }, speed = { 0.5, 1.5 }, size = { 0.6, 0.2 }, sizeSpread = 0.2, transparency = { 0, 0.3 }, fade = 0.2, spread = 180, spin = 120, emission = 1 } },
	motes = { angles = { 84, 252, 310 }, ring = 80, plate = Vector3.new(40, 1, 24), above = 4,
		rate = 3, lifetime = { 8, 12 }, speed = { 1.5, 3 }, size = { 0.8, 0.3 }, sizeSpread = 0.3, transparency = { 0.1, 0.5 }, fade = 0.2, spread = 50, accel = Vector3.new(0, 0.4, 0), spin = 25, turn = { -15, 15 }, emission = 1 },
	-- A blink: a light that turns on and off without a script, as a particle that does not move and lives a moment.
	blink = { lifetime = { 0.35, 0.6 }, speed = { 0, 0 }, transparency = { 0, 0.15 }, fade = 0.12, spread = 0, spin = 0, turn = { 0, 0 }, emission = 1 },
	blinks = { drone = { 0.8, { 1, 1.3, 0.8 }, { 0.15, 0.25 } }, dock = { 2.4, 0.7, { 0.25, 0.4 } }, tower = { 1.4, { 0.6, 1.1 }, { 0.25, 0.4 } } }, -- { size, rate(s), lifetime }
	wash = { rate = 4, lifetime = { 1.5, 2.5 }, speed = { 2, 4 }, size = { 0.8, 0.3 }, sizeSpread = 0.2, transparency = { 0.2, 0.6 }, fade = 0.1, spread = 30, spin = 30, turn = { -20, 20 }, emission = 0.6 },
	-- Props on the terraces, as story groups (3 or 5 items): { kit model, studs along the ring, studs outward, yaw, scale }.
	groups = {
		Corner = { { "VendingCube", 0, 2, 180, 1 }, { "LightPost", -7, -2, 180, 1 }, { "CrateStack", 7, 3, 160, 1 }, { "BatteryCube", 12, -1, 180, 1 }, { "PipeRun", -12, 5, 180, 1 } },
		Kiosk = { { "VendingCube", -3, 1, 180, 1 }, { "VendingCube", 3, 1, 180, 1 }, { "LightPost", 9, -2, 180, 1 } },
		Pylons = { { "CablePylon", -9, 2, 180, 1 }, { "CablePylon", 9, 3, 180, 1 }, { "CrateStack", 0, 5, 200, 0.9 } },
		RoofVents = { { "VentBlock", -7, 3, 0, 1.2 }, { "VentBlock", 5, 5, 90, 1 }, { "ScreenSign", 0, -4, 180, 1 }, { "Antenna", 11, 0, 0, 1 }, { "BatteryCube", -12, -2, 180, 1 } },
		Pad = { { "PadDrone", 0, 0, 30, 1 }, { "CrateStack", -10, 5, 180, 0.8 }, { "Antenna", 9, 6, 0, 0.8 } },
		Dish = { { "SatelliteDish", 0, 2, 180, 1.4 }, { "VentBlock", -9, 5, 0, 1 }, { "PipeRun", 9, 2, 180, 1 } },
		Skyline = { { "RoofBox", 0, 4, 180, 1 }, { "Antenna", -7, 6, 0, 1.2 }, { "VentBlock", 7, 8, 90, 0.8 } },
	},
	placements = { -- { group, angle, ring, terrace }: only at the five places; nothing under the landing (within 12.5 degrees of
		-- north on the street) and nothing in Reactor Square (160 to 200)
		{ "Kiosk", 18, 80, 1 }, -- the Arrival
		{ "Pylons", 70, 80, 1 }, { "Corner", 98, 80, 1 }, { "RoofVents", 66, 114, 2 }, { "Dish", 104, 110, 2 }, { "Skyline", 118, 146, 3 }, -- Server Row
		{ "Pylons", 244, 80, 1 }, { "Pad", 238, 116, 2 }, { "Pad", 266, 114, 2 }, { "Skyline", 226, 146, 3 }, -- the Drone Dock
		{ "Corner", 298, 80, 1 }, { "RoofVents", 290, 116, 2 }, { "Skyline", 316, 146, 3 }, -- the Screen Gate
	},
	animalSpots = { 42, 135, 210, 280 }, -- four more animal spots on the street, where the light strips end ...
	animalSpotOut = 68, -- ... this far from the pit's axis
	-- The far city on the backdrop: stepped tower outlines and rows of tiny amber windows. None behind the Reactor.
	far = {
		towers = { { 8, 10, 12 }, { 42, 8, 9 }, { 56, 12, 14 }, { 92, 6, 10 }, { 124, 10, 13 }, { 150, 8, 8 }, { 206, 12, 11 }, { 216, 8, 9 }, { 284, 10, 14 }, { 296, 6, 10 }, { 350, 8, 9 } }, -- { angle, width, height above the deck }
		steps = 2, shrink = 0.6, thickness = 1, gap = 0.1,
		window = Vector3.new(1, 1, 0.4), windowRows = { 3, 7 }, windowEvery = 3, -- every second window lit (only lit ones are built)
	},
	texture = { square = "rbxasset://textures/particles/SquareParticle.png", smoke = "rbxasset://textures/particles/smoke_main.dds", sparkle = "rbxasset://textures/particles/sparkles_main.dds" },
}
```

---

## 19. Biome04.luau: outline and sketches

**New file:** `gen/Biome04.luau`, about 650-750 lines in Biome02's style. It must be exactly `Biome04`, because Dev L99 indexes `gen[string.format("Biome%02d", 4)]`. `_load.luau` L15 and `Dev.MODULES` L15-17 already list it, so no edit is needed there.

The header comment follows Biome02 L1-14:
- what it builds;
- the frame convention;
- every stud and colour from WorldConfig.B04;
- one folder, one seed;
- **nothing moves by script; blinks are particles.**

### 19.1 File outline

```
local Kit, Art, Biome = require(...Kit), require(...Art), require(...BiomeBuild)
local B4 = {}
local NEON = Enum.Material.Neon
yaw(deg), cube(side), neon(C, key)                         -- small helpers as in Biome02 L24-35
tune(e, E)                                                  -- rotation range and size spread on an emitter
blink(host, B, color, size, rate, lifetime, kind)           -- a still, short-lived particle: a light that blinks
wallOf(B, ctx, which) -> ring, foot                          -- 1 = ring 96 / street, 2 = ring 128 / rooftops, 3 = ring 160 / deck
squareRing(m, name, centre, outer, bar, depth, turn, look, rim, element)
-- heroes ------------------------------------------------------------------------------------------------
reactor(cfg, B, ctx, kit, parent)          -- 6.1
signalStack(cfg, B, ctx, parent)           -- 6.2
droneDock(cfg, B, ctx, kit, parent)        -- 6.3
screenGate(cfg, B, ctx, parent)            -- 6.4
-- flow --------------------------------------------------------------------------------------------------
columns(cfg, B, ctx, parent)               -- 7.1
squareFall(cfg, B, ctx, parent)            -- 7.2 (panel(), the trough, the collector)
strips(cfg, B, ctx, parent)                -- 7.3 (route())
-- walls -------------------------------------------------------------------------------------------------
towers(cfg, B, ctx, parent, rng)           -- 8.1 (front(), top())
wallDetail(cfg, B, ctx, parent, markers)   -- 8.2 alcoves via Biome.alcove, plus a lamp each
-- ceiling -----------------------------------------------------------------------------------------------
ceiling(cfg, B, ctx, parent)               -- 9 boards and bundles from the config's lists (no even spread, no rng)
-- far, floating, spots ------------------------------------------------------------------------------------
far(cfg, B, ctx, parent)                   -- 12
floating(cfg, B, ctx, kit, parent)         -- 10 drones, hoops, cubes, motes
spots(cfg, B, ctx, markers)                -- 4 street spots (as Biome02 L525-535)
B4.glowShares(root) -> { string }          -- dev check: models over a sixth of Neon
B4.build(cfg) -> (Folder, Folder)
```

### 19.2 Sketches (key parts)

```lua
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

-- A light that blinks without a script: a particle that does not move and lives a moment, on the window or lamp itself.
local function blink(host: BasePart, B: any, color: Color3, size: number, rate: number, life: { number }?, kind: string): ParticleEmitter
	local E = table.clone(B.blink)
	E.rate, E.size = rate, { size, size }
	if life then
		E.lifetime = life
	end
	return tune(Biome.emitter(host, B.texture.square, E, "Front", color, color, kind), E)
end

-- A square ring standing in the plane that faces the pit: `centre` is its middle (+X along the ring, +Y up, +Z towards
-- the pit); `turn` turns it in that plane (45 makes a diamond). Four bars of the full outer length overlap at the
-- corners (no notches at the joints); a glowing rim runs round the inner edge of the face that looks at the pit.
local function squareRing(m: Model, name: string, centre: CFrame, outer: number, bar: number, depth: number, turn: number, look: any, rim: any, element: string)
	local inner = outer - bar * 2
	for k = 0, 3 do
		local side = centre * CFrame.Angles(0, 0, math.rad(turn + 90 * k))
		Kit.box(m, name, Vector3.new(outer, bar, depth), side * CFrame.new(0, (outer - bar) / 2, 0), look):SetAttribute("Element", element)
		Kit.box(m, name .. "Rim", Vector3.new(inner + rim.width * 2, rim.width, rim.thick), side * CFrame.new(0, inner / 2 + rim.width / 2, depth / 2 + rim.thick / 2), rim.look)
	end
end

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
	-- R1 and R2 (upright), with cube clamps on their outer corners and amber status lights
	for i, r in T.rings do
		local outer, bar, bottom = r[1], r[2], r[3]
		local centre = base * CFrame.new(0, bottom + outer / 2, 0)
		squareRing(m, "Ring" .. i, centre, outer, bar, T.depth, 0, { color = C.reactor }, rim, "lead")
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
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
	local cap = box("CoreCap", T.coreCap, 0, coreY + T.core.Y, 0, { color = C.metalLight })
	for _, c in T.conduits do
		local from = r1[3] + r1[1]
		box("Conduit", Vector3.new(c[2], r2[3] - from, c[2]), c[1], from, 0, { color = C.metal })
	end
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
	-- the board R3 plugs into (part of the hero: no other ceiling piece within 20 studs), traces from the socket outward
	local board = ceilingAt * CFrame.new(0, -T.board.Y / 2, 0)
	Kit.box(m, "Board", T.board, board, { color = C.board })
	-- ... four traces (two along the ring, two across) and a pad at each end, T.boardTraceThick under the board
	-- the plaza: a glowing outline on the street round the plinth, and two light posts
	local p1 = T.plinth[1]
	local w, d = p1.X + T.plaza.out * 2, p1.Z + T.plaza.out * 2
	for _, e in { { w, T.plaza.trace, 0, d / 2 }, { w, T.plaza.trace, 0, -d / 2 }, { T.plaza.trace, d, -w / 2, 0 }, { T.plaza.trace, d, w / 2, 0 } } do
		box("PlazaTrace", Vector3.new(e[1], T.plaza.thick, e[2]), e[3], 0, e[4], neon(C, "traceNeon"))
	end
	for _, along in T.posts do
		Art.place(kit, "LightPost", Kit.frame(cfg, T.angle, T.postOut, street, along) * yaw(180), m)
	end
	Art.pivotBottom(m, base)
	m.Parent = parent
	Biome.light(ctx.lights, base * CFrame.new(0, coreY + T.core.Y / 2, T.core.Z / 2 + T.light.core.out), T.light.core, C.glow, C.glowNeon).Name = "ReactorCoreLight"
	Biome.light(ctx.lights, centre * CFrame.new(0, 0, T.depth / 2 + T.light.top.out), T.light.top, C.glow, C.glowNeon).Name = "ReactorTopLight"
	tune(Biome.emitter(cap, B.texture.square, T.rise, "Top", C.glow, Color3.new(1, 1, 1), "ReactorRise"), T.rise)
	tune(Biome.emitter(m:FindFirstChild("Socket") :: BasePart, B.texture.sparkle, T.sparks, "Bottom", C.glow, C.pop, "ReactorSparks"), T.sparks)
end
```

```lua
-- A light strip: one trace 2 wide that follows the stepped walls from the ceiling to the street and turns at right
-- angles; s.deck, s.roof, s.street jog along the ring halfway across that level; s.fork splits it from the rooftops on.
local function strips(cfg: any, B: any, ctx: any, parent: Instance)
	local S, C, L, Sh = B.strip, ctx.colors, ctx.L, cfg.Shared
	local T = L.terraces
	local look = neon(C, "traceNeon")
	for n, s in B.strips do
		local m = Art.model(`LightStrip{n}`, "light_strip", B.name)
		m:SetAttribute("Flow", "strip")
		m:SetAttribute("LF_AllowFloat", true)
		m:SetAttribute("LF_AllowBury", true) -- it lies on three floors and three walls
		-- run(fromRing, toRing, along, y): a flat trace on a floor; down(ring, along, yTop, yBottom): an upright one on a wall
		-- pad(ring, along, y) at every turn; a jog is a run along the ring (S.width deep) between two pads
		-- 1 down the backdrop (ring 160 - proud) from the ceiling to the deck
		-- 2 across the deck from 160 to the deck's lip (127), jogging s.deck halfway
		-- 3 down the ring-128 wall, S.proud in front of the cap's lip (126.6), from the deck to the rooftops
		-- 4 across the rooftops to their lip (95), jogging s.roof
		-- 5 down the ring-96 wall at 94.6 to the street (twice, s.fork apart, when s.fork)
		-- 6 across the street to S.endRing, jogging s.street, ending in a pad (the animal spot is just in front of it)
		Art.pivotBottom(m, Kit.frame(cfg, s.angle, T[1].inner, T[1].floor))
		m.Parent = parent
	end
end

-- A tower: a front on wall 1, a front on wall 2 and a top on the deck: three models, each standing on its own floor.
local function towers(cfg: any, B: any, ctx: any, parent: Instance, rng: Random)
	local F, C, L = B.facade, ctx.colors, ctx.L
	for n, t in B.towers do
		for which, h in { t[3], t[4] } do
			local ring, foot = wallOf(B, ctx, which)
			local m = Art.model(`Tower{n}_{if which == 1 then "Street" else "Roof"}`, "tower_front", B.name)
			local face = Biome.onWall(cfg, t[1], ring, 0, foot) -- on the wall's face, at its foot
			local slab = Kit.box(m, "Front", Vector3.new(t[2], h, F.proud), face * CFrame.new(0, h / 2, F.proud / 2), { color = C.facade })
			Art.tileWall(cfg, slab, "Back", true)
			-- cornice; the lit edge on side t[7]; windows on F.cell squares in rows every F.rowEvery from F.firstRow,
			-- about F.litShare of them lit (rng), never two side by side; unlit squares get no part
			Art.pivotBottom(m, face)
			m.Parent = parent
		end
		-- the top on the deck: the block 2 behind the deck's lip, a cap, two lit windows, an antenna and a beacon (blinking
		-- on the towers in B.beacons)
	end
end

-- Dev check, prints only: the Neon share of every model's faces (largest face of each part, a rough stand-in for what
-- the pit sees). The bible's "not this": glow on more than about a sixth of any object.
function B4.glowShares(root: Instance): { string }
	local out = {}
	for _, m in root:GetDescendants() do
		if m:IsA("Model") and not (m.Parent and m.Parent:IsA("Model")) then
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

function B4.build(cfg: any): (Folder, Folder)
	local B = cfg.B04
	local rng = Random.new(B.seed)
	local root = Kit.folder(nil, B.folder)
	root:SetAttribute("Biome", B.index)
	root:SetAttribute("BiomeName", B.name)
	root:SetAttribute("Seed", B.seed)
	local ctx = Biome.shell(cfg, B, root)
	Biome.landing(cfg, B, root, ctx)
	local kit = Art.buildKit(cfg, B.key, B.kit, ctx.colors, B.name)
	local heroes = Kit.folder(root, "Heroes")
	local props = Kit.folder(root, "Props")
	local flow = Kit.folder(root, "Flow")
	local float = Kit.folder(root, "Floating")
	local markers = Kit.folder(root, "Markers")
	ctx.lights = Kit.folder(root, "Lights")
	reactor(cfg, B, ctx, kit, heroes)
	signalStack(cfg, B, ctx, heroes)
	droneDock(cfg, B, ctx, kit, heroes)
	screenGate(cfg, B, ctx, heroes)
	columns(cfg, B, ctx, flow)
	squareFall(cfg, B, ctx, flow)
	strips(cfg, B, ctx, flow)
	towers(cfg, B, ctx, props, rng)
	wallDetail(cfg, B, ctx, props, markers)
	Biome.groups(cfg, B, ctx, kit, props)
	far(cfg, B, ctx, props)
	ceiling(cfg, B, ctx, float)
	floating(cfg, B, ctx, kit, float)
	spots(cfg, B, ctx, markers)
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
  - Windows sit on cells counted from each cube's top-left (seen from the pit). The blink hosts are glass windows with `blink()` in amber at their rates.
  - The dish slabs are turned by `CFrame.Angles(math.rad(-dishTilt), 0, 0)` towards the pit, after `yaw(180)` so −Z faces it. Check by eye.
- **droneDock:**
  - Shelf k sits on the tower's face given by its side (0 is +Z, 90 is +X, 270 is −X), centred `frame/2 + shelf.Z/2` out, with a bracket under it. The edge light goes on its outer edge.
  - The drones come from `Art.place(kit, "Drone", shelfTop * CFrame.new(0, lift, 0) * yaw(y), m)`.
  - The wash emitter goes on the lifting drone's body (Bottom), the beacon blink on the beacon.
- **screenGate:** pixels sit at `x = (col − 5.5) · cell`, `y = lintelAt + lintel.Y/2 + screen.Y/2 − (row − 0.5) · cell`, in front of the screen. Lit pixels are windowNeon, trail pixels screenDim. `blink()` goes on cells (5,3) and (6,3).
- **columns:** `Kit.frame(cfg, 0, ring, y, ±along)`. The beam is `{ color = C.glowNeon, material = NEON, transparency = 0.75 }` with `LF_AllowOverlap`. The rise emitter goes on the base (Top).
- **squareFall:**
  - Use `Biome.onWall(cfg, 30, ring, proud, y)` for both strips, with ring 127 and 95 (the cap lips) and proud `strip.proud + thickness/2`.
  - A square's band is picked by its row: thirds of the wall's rows.
  - Drop emitters go on unseen plates as in B02's `drops()` (L58-65), with lifetime = height / mean speed.
  - The model carries `LF_AllowFloat`, `LF_AllowBury` and `Flow = "squarefall"`.
- **ceiling:**
  - Every board and bundle comes from the config's list, as one model each with `LF_AllowFloat`. Cables carry `Element = "hanging"`.
  - A bundle's frame is `Kit.frame(cfg, angle, ring, L.ceiling − board.thickness)`, so it hangs from its board.
  - A loop is three parts: down, across (side × side × width at the bottom), up.
- **floating:**
  - Drones: `Art.place(kit, "Drone", Kit.frame(cfg, a, r, L.bottom + y) * yaw(w), parent, scale)` with `LF_AllowFloat`. A blink goes on each eye, and `Element = "floating"` on the bodies.
  - Hoops use `squareRing` without a rim, plus four corner pips.
  - Cubes: `CFrame.Angles(rad(35), rad(45), 0)`, with a belt box `(side + 0.2) × 0.6 × (side + 0.2)` inside the same turn.
  - Motes: three unseen plates, as Biome02 L516-522.
- **wallDetail:** `Biome.alcove(B, ctx, props, markers, n, Biome.onWall(cfg, a, ring, 0, foot + h))`. Then a lamp box under the arch: `face * CFrame.new(0, recess.Y − lamp.Y/2, recess.Z + lamp.Z/2)`, windowNeon.
- **far:** as Biome02 `far()` L485-506, one row standing on the deck's line. Windows go `gap·2 + thickness` proud; only every second slot gets a part.

---

## 20. Other files (anchors)

| File | Line (now) | Change | Owner |
|---|---|---|---|
| `gen/WorldConfig.luau` | after 1558 (end of Config.B02, or after Config.B03), before 1560 `function Config.square` | add Config.B04 (section 18) | world session; exact-string edits |
| `gen/WorldConfig.luau` | 960 | `Config.BuiltBiomes = 4` once biome 3 is in. This moves the rail, ruler and depth plates, the WorldChecks DepthPlate target (8) and the shot loops | world session |
| `gen/BiomeAmbience.luau` | 17 | order gets `"WaferCliffs", "GlowCircuit"` | world session |
| `gen/BiomeAmbience.luau` | after 75 | the GlowCircuit preset (section 16) | world session |
| `gen/Biome04.luau` | new | section 19 | world session |
| `gen/_load.luau` L15, `gen/Dev.luau` L15-17 | – | already list Biome04 (edited 15:47 today): no change | – |
| `gen/BiomeBuild.luau` | 94-109 (the trim loop) | **P9's joint fix, shared** (sketch below). Lesson 9 asks for overlapping joints on the Neon trim. | world session |
| `gen/ShotList.luau` | 76, 100, 112 (loops), 118-123 (append rule) | biome 4's 36 shots. Per the file's own rule, append them at the end so old indices stay. Add a top-floor view from the real default camera (−15° at the head) facing S | world session |
| `gen/TestScenes.luau` (`neonChart`) | – | the Neon chart rows of section 21 | world session |
| `bible_data_v002.json` | entry 4 | after the build: an "As built" note (rooftop heroes, R3 turned and hung behind R2, lifted backdrop, eight alcoves, fall at 30°, the 16-stud rule, the measured Neon rows). Then `python -I bible_build.py` | world session |

P9 sketch (BiomeBuild, inside `for n, stripe in B.trim do`, after the ring faces are made):

```lua
		-- a Neon stripe's pieces meet at the polygon's corners with an open wedge behind each; from below it showed as a
		-- dark notch in the glowing line (CP2: notches at the ring's joints). A small block of the same look fills it.
		if stripe.neon then
			local corner = R / math.cos(math.pi / cfg.PIT_SIDES) -- the polygon's corner, from the axis
			for i = 0, cfg.PIT_SIDES - 1 do
				local a = (i + 0.5) * 360 / cfg.PIT_SIDES
				if not (nameSide[i] or nameSide[(i + 1) % cfg.PIT_SIDES]) then
					-- no collision: a part under 3 studs that collides would be a budget warning (LihFolkWorld.budgetReport)
					Kit.box(trim, "TrimJoint" .. n, Vector3.new(0.6, h, Sh.trimDepth), Kit.frame(cfg, a, corner + Sh.trimDepth / 2, y - h / 2), { color = look.color, material = look.material })
				end
			end
		end
```

The block's pit face sits on the corner point, behind both side faces, so it shows only from below. It must run before `y -= h`.

---

## 21. Checks and acceptance

### 21.1 Build and the standard checks

Run in this order:
1. `Dev.run("biome", 4)`.
2. `Dev.run("shared")` after BuiltBiomes = 4.
3. `Dev.run("ambienceInstall")`.
4. `Dev.run("checks", true)`.
5. `Dev.run("overlaps", "B04_GlowCircuit")`.

They must give:
- **budget PASS** (no warnings);
- **audit PASS:** 0 floating, buried, overlap, pivot or info issues. Hanging and wall pieces carry `LF_AllowFloat`; the strips and the fall also carry `LF_AllowBury`; the light columns' beams and the unseen plates carry `LF_AllowOverlap`;
- **props PASS:** 0 overlaps;
- **markers PASS:** BiomeNameplate 5, ElevatorStop 1, BiomeLanding 1, AnimalSpot 12, DigVolume 1, PitBoundary 27;
- **digCylinder 0.**

### 21.2 BandTests.views(cfg, 4) targets (head eye)

| Element | Top | Middle | Bottom |
|---|---|---|---|
| leadTop (R3) | ≥ 30% (expect ~33%) | ≥ 95% | ≥ 95% |
| lead (R1, R2, core) | (0%) | ≥ 35% (expect ~40%) | ≥ 90% |
| hero (3 rooftop landmarks) | ≥ 20% | ≥ 85% | ≥ 90% |
| hanging (bundles) | ≥ 80% | 100% | 100% |
| flow (strips, fall, columns) | ≥ 15% | ≥ 50% | ≥ 85% |

### 21.3 Shots, judged at true size

Take biome 4's 36 shots and look at the phone shots at 667 × 375. Pass marks:

- **Top level S:** R3 is a peak with two cables under the S nameplate. No horizontal bar lies between the floor's edge and the trim. R3's outline holds at quality 1.
- **Top level N, E, W:** each shows a different silhouette above the horizon: the landing and columns; the Signal Stack's dish; the Dock's beacon and the Gate's caps.
- **Middle level S:** R2 fills the frame's middle, with R3's tip inside it.
- **Bottom level S and close S:** the plinth's fins and sockets read at eye height. The mass 25-45 studs above the floor reads.
- **Quality 1 and no-shadow** (lesson 9: "check quality 1 and no-shadow first"): the walls stay navy, not black, and the rims do not wash out.

### 21.4 Neon chart: the amber windows and the other new Neon colours (uncalibrated)

1. **Rows to add** to `TestScenes.neonChart`:
   - windowNeon at 0.58 / 0.62 / 0.66 / 0.70 of #FFA022;
   - traceNeon at 0.40 / 0.44 / 0.48 of #29E6FF;
   - fallA/B/C (0.46 / 0.42 / 0.38);
   - coreNeon at 0.45 / 0.50 / 0.55 of #BFF6FF.
2. **Capture under the GlowCircuit preset** (`Tools.apply("GlowCircuit")`), not the surface preset. Bloom and ambient change Neon, and the CP1 chart was taken without them (`render_check_v001.md` L103). Take one close view on desktop at automatic quality, then the same at quality 1, then one on a phone device.
3. **Sample** with `research/render/read_pixels.ps1` (9 × 9 median patches). Compute the Oklch hue and the largest channel with `pixel_check.py`'s functions.
4. **Pick the scales:**
   - **Amber:** the largest scale whose render keeps G ≤ 200 and Oklch hue 60-72° (orange, not yellow). Its hue should also be at least 20° from Ember Core's rendered glow (#FF6D00, 46°). The prediction for × 0.66 is #FFA300, 69°.
   - **Traces:** a render 0.08-0.15 in L below the Reactor's rims, with no channel at 255.
   - **Core:** the largest scale with no channel at 255 over half its patch.
5. **Write down** the measured renders in this spec's table (4.5), the chosen part colours in `B04.colors`, and the bible's Neon rows.

### 21.5 Dark colours: the render check (desktop, then phone and quality 1)

**Where to sample (rendered Oklab L, medians):**

| Surface | Shot |
|---|---|
| ring-96 wall, light and dark squares (vertical, ambient only) | close and bottom level E |
| floor, base and dark squares | the near floor in top level S |
| ceiling | up |
| sky1 / sky3 | top level |
| plate and its text | top level S, the trim |

**Targets:**

| Surface | Target |
|---|---|
| wall light squares | 0.28-0.34 |
| wall dark squares | ≥ 0.20 |
| wall checker step | ≥ 0.06 |
| floor base | ≥ 0.22 |
| floor dark squares | ≥ 0.16 |
| floor to wall (rule 3, rendered) | ≥ 0.10 |
| ceiling | ≥ 0.26 |
| sky1 | ≥ 0.22 |
| sky3 | ≥ 0.32 |
| plate | ≥ 0.6, text contrast ≥ 4.5:1 |

**Darkest so far:** Glow Circuit's wall median must be below Crystal Falls' wall median measured the same way. My sample of CP2 `b02_bottom_level_E` gives about L 0.30 for CF (`clus.py`); re-measure both in one session.

**Tuning order:**
1. Ambient, in steps of 10 per channel, keeping the blue bias.
2. Brightness.
3. ExposureCompensation, then re-run 21.4.

If the wall targets fail with the ambient at 255, the bible's wall must get lighter. That is a bible change and Max's call.

### 21.6 Glow check

`require(WorldGen.Biome04).glowShares(workspace.World.Biomes.B04_GlowCircuit)` must return an empty list. If the BatteryCube's 16% trips its rough measure, light only one bar.

### 21.7 Review

Hold a blind picture review of every shot, with the scale shots, and a council on the same rubric with the CP2 anchor (lesson 14). This spec also goes through the adversarial critic first (`PHASE3_PLAN.md` stage 4).

---

## 22. Not resolved

1. **No Neon colour except glowNeon is calibrated** under this biome's light. The amber windows, traces, fall bands and core are predicted from a fit of the CP1 chart (RMS 6), which was taken under the surface preset. Section 21.4 must run before the look is judged.
2. **The dark surfaces depend on light that is not measured.** These are the palette's wall (0.040, dark squares 0.023) and the decided floor (#1D2434, 0.018). The preset's ambient (186, 200, 240) is an estimate from one CP2 picture. If it cannot reach 21.5's targets, the bible's wall (`#22366A`) must change, which is Max's call.
3. **Amber windows against Ember Core.** The predicted render is 23° in hue and 0.11 in Oklab from Ember Core's glow. That would fail `palette_check`'s "glows within two places" rule if the windows counted as a glow. They are an accent, so the rule does not apply, but the two will read alike. Flag for the palette pass.
4. **The lesson-1 target "lead seen 50% from the top floor" cannot hold** for a lead that stands on the street (the bible's Reactor) without a camera change. It is replaced by leadTop ≥ 30% and the shot criteria.
5. **The trim's Neon joints need P9's shared fix** in BiomeBuild (sketch in section 20). Without it, the 1-stud trim line shows notches from below.
6. **`BiomeAmbience.order[5]` needs a WaferCliffs entry** (biome 3) before any GlowCircuit shot or preview.
7. **The landing's colours are shared** (a brown wooden deck, white rails, `Shared.landingColors`). They will read warm against the navy. This was not changed here (shared scope).
8. **ShotList renumbering** when BuiltBiomes goes to 4: the world session decides, following the file's append-at-the-end rule.
9. **Turned parts are placed by eye:** the dish slabs, drone arms, cube tilt, and R3's rim strips (turned with the ring). Check in Studio. The kit's turned-part offsets are approximate.
10. **Names and theme are unapproved,** and nothing was compared with the reference game.
