# Biome 8, Star Side: build spec v002

- **Date:** 2026-12-08. Replaces v001 (kept as it was). Made by copying v001 and editing only the sections the critique
  (`b08_star_side_spec_critique_v001.md`: 5 blockers, 6 majors, 10 minors) and the world session's rulings of
  2026-12-08 touch; section 27 maps every critique item to its fix. The code (`gen/ConfigB08.luau`, `gen/Biome08.luau`)
  follows this version.
- **Designed for:** the game's stop pose (`DropShots.stopPose`, tilt 15, side 5, the 4-stud stand-in) at the final stops
  **level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1**, the fall (shovel +80 before a +17 stop) and
  the pass (shovel +95, no dirt).
- **Templates:** `gen/ConfigB07.luau` and `gen/Biome07.luau` (helpers, `B7.cutRisks`, studded Foliage boxes, hung pieces
  pivoted at their bottom centre, `fits()`), biome 6 for the wall paint flags. The code wins over this text.
- **Against biome 7's four rounds at 5.0:** the value plan comes first (V), level I is space and the rocket's nose on its
  own (V.2), one focal per level, studded level boxes for every organic shape, no see-through slab.
- **Numbers:** "calculated" means my scripts in the session scratch folder `b08\` (`geo.py` copies `stopPose` and
  `fallPose`, checked against biome 7's published numbers: angle-to-x at ring 120 within 0.005, the stand-in at x 0.446 to
  0.565 with its top at row 0.372, the hidden patch 194 to 212, the HUD fifth from 243; `final2.py` the stop frames;
  `vals2.py`, `vals3.py` the colours and the light model). Nothing is measured in Studio. Rows are from the top, x from
  the left, desktop 16:9 unless a line says phone (844 x 390).

---

## V. The value plan per level (first, brief v5 point 6)

Rendered Oklab L of a vertical face under the preset of section 18 (Ambient (178, 186, 226), the b04 critic's linear
model; expect the screen about 0.03 lower). The game's dirt (`digBase` (49, 55, 76), a lit top) is about **0.32**; the
crust over level I is Upside Outback's dirt (142, 106, 85), about **0.44 to 0.50**. Both are fixed.

| level | darkest (what is behind) | lightest | the one focal piece | its step |
|---|---|---|---|---|
| **I** (+86.3 to +100, frame +86 to +120) | `back1` **0.13**, kept only behind the nose (sides 165 to 200); round it the level I nebula **0.35 to 0.50** and the ceiling in `back4` **0.28** with 3- and 4-stud Neon stars | the rocket's white hull **0.77** (NoseLight on it) and its aqua Neon portholes and tip | **the rocket's nose**: a windowed collar (three aqua portholes at +101.6 to +105.2, a dark band) under a stepped cone (x 0.30 to 0.42) | **0.64** against the black behind it |
| **II** (+43.7 to +75.3, frame +44 to +120) | the space band `back2` **0.16**, the ceiling at the top | the main stage's hull **0.77** and its big aqua Neon window | **the rocket's main stage with the round window** (x 0.27 to 0.45) | **0.61** |
| **III** (+1 to +32.7, frame +1 to about +100) | the space band `back3` **0.21** | the lower stage's hull **0.77**, the aqua fins **0.59** (saturated), the aqua porthole ring and the vapour | **the rocket's lower stage, its two flared fins and the vapour at its foot** (x 0.16 to 0.51) | **0.56** (0.45 against the dirt at the fins' feet) |

- **Held in between, one step under the focal at every level** (so no second white thing competes): the Wheel Station's
  modules 0.62 with dark solar paint 0.36, the Asteroid Base's domes 0.56 on rock 0.36, the Dish Field's dishes 0.57 on
  rock, the planet 0.36 to 0.63, the cloud undersides 0.54 to 0.64, the nebula 0.35 to 0.41, the satellite 0.62 body and
  0.36 wings, asteroids 0.30 to 0.53. Only the rocket's hull is white.
- **Level I is not the darkest field of its own frame** (critique M1, ruling 3): the slot's mean is about 0.32, level
  with the dirt and under the crust's 0.44, because the ceiling is `back4` (0.28) with 120 Neon stars over rings 66 to
  110, the level I nebula (+92 to +116) fills sides 135 to 165 and 210 to 255 at 0.35 to 0.50, and the planet sits in
  front of it. Only the sector behind the nose (165 to 200) stays `back1`, so the focal keeps its 0.64 step.
- **The horizon:** at sides 165 to 200 the dirt (0.32) meets black (0.13, 0.16, 0.21 by level); elsewhere it meets
  nebula, dust strips or stars, a pattern and a hue step (teal or navy against slate). Paint 0.6 proud or less is not a
  rule-2 edge and does not touch FloorEdges.
- **Temperature per level:** all three are cool night; they step by lightness of the space band (0.13, 0.16, 0.21) and by
  what glows: I the aqua tip, the portholes and the aqua cloud edges; II the round window and the station's hub; III the
  porthole ring, the fins' aqua edges and the vapour lit by VentLight.
- **Phones below quality 4:** no shadows are used anywhere; value and Neon carry it.

### V.1 The focal piece at each scored stop (calculated)

The 4-stud stand-in covers **x 0.446 to 0.565 from the dirt up to row 0.372**; the HUD covers rows under 0.12 and x over
0.8 (the HUD fifth starts at angle 243 on ring 160). Every focal piece below is left of the animal and inside the clear
zone; the right fin's tip (x 0.45 to 0.51) is behind the animal at level III by design (the left fin carries the read).

| stop | focal piece | x | rows | behind it |
|---|---|---|---|---|
| **+100** | nose: windowed collar with three aqua portholes (rows 0.47 to 0.50), dark band (0.46), stepped cone to the aqua tip at +118 (row 0.36) | 0.30 to 0.42 | 0.36 to 0.51 | the ceiling (`back4` with stars, rows 0.33 to 0.42) and `back1` (0.42 to 0.51) |
| **+93** | the same, the capsule's portholes (+96 to +100) under it | 0.30 to 0.42 | 0.30 to 0.51 (collar portholes 0.41 to 0.44) | ceiling and `back1` |
| +86.3 | capsule, collar, cone, two rings of portholes | 0.30 to 0.42 | 0.24 to 0.51 | ceiling and `back1` |
| **+75.3** | the I/II collar (0.41 to 0.46), capsule with its portholes (0.28 to 0.34), the window collar (0.25 to 0.29), cone to 0.14 | 0.26 to 0.46 | 0.14 to 0.51 | `back1`, the ceiling, cloud fringe at the top |
| **+60** | main stage, **the round window +64 to +76** | 0.27 to 0.45 (window 0.33 to 0.40) | 0.13 to 0.51 (window 0.37 to 0.48) | `back2`, the nebula band (0.41 to 0.45) |
| **+43.7** | main stage and window | 0.27 to 0.45 (window 0.33 to 0.40) | 0.13 to 0.51 (window 0.21 to 0.34) | `back2` |
| **+32.7** | the II/III collar (0.41 to 0.46) and the porthole ring (+34 to +40, rows 0.45 to 0.51); the window above at 0.11 to 0.24 | 0.26 to 0.46 | 0.11 to 0.51 | `back3` and the far belt |
| **+17** | lower stage, fins, the porthole ring (0.30 to 0.37), the collar (0.25 to 0.36) | 0.16 to 0.51 | 0.25 to 0.51 | `back3`, the far belt (0.37 to 0.44 on the right) |
| **+1** | the whole lower stage, both fins, the vapour at the foot, the porthole ring (0.14 to 0.23) | 0.16 to 0.51 | 0.08 to 0.51 | `back3` |

- **10-stud animal** (x 0.436 to 0.587, top row 0.298): the rocket's body overlaps it by at most 0.01 of the width.
- **Phone:** the rocket at x 0.31 to 0.46 (the stand-in 0.455 to 0.553); the title bar (x 0.35 to 0.65, rows 0.01 to 0.14)
  covers the nose cone's top at the level II stops only, where the main stage is the focal.

### V.2 Level I says "Star Side" on its own

At **+100** the biome owns rows 0.34 to 0.51 (the crust takes 0.12 to 0.33, the dirt below 0.51). In that slot, left to
right (calculated):
- the aqua-edged undersides of two cloud banks at the top (rows 0.23 to 0.38, x 0 to 0.25): where we fell out of the far
  side's sky, a lit fringe with a 1.4-tall aqua edge;
- the teal level I nebula on the backdrop (rows 0.43 to 0.51) and a satellite in front of it with two dark solar wings
  and a blinking aqua lamp (x 0.06 to 0.23, rows 0.38 to 0.49);
- **the rocket's white nose** (x 0.30 to 0.42, rows 0.36 to 0.51): three lit portholes just over the dirt, a dark band,
  a stepped cone to an aqua tip, against the one black sector;
- the navy ceiling overhead with 3- and 4-stud stars (rows 0.33 to 0.42);
- **a ringed planet rising from the horizon** on the right (x 0.61 to 0.69, rows 0.42 to 0.51) on the nebula, under
  four more cloud banks (x 0.49 to 0.84, rows 0.29 to 0.40).

Rocket, stars, satellite, nebula and a ringed planet: five signs that read "space" without anything from levels II and
III. The brown crust above is the only warm field; the slot under it is navy, teal and starlit, and the white nose
stands against black right under it.

---

## 0. Decisions on one screen

1. **No terraces and no cliffs, as the bible says.** One floor at the band's bottom (+0.4), **the Launch Rock**: the top
   of the biggest asteroid (strong tile, craters, an aqua Neon lip at the pit edge), seen only in the pass. Space on ring
   160 from +0.4 to the ceiling. The dirt of all three levels runs out to the backdrop.
2. **The lead, the Launch Rocket at 180, ring 82, in three stages, one per level, its joints on the level lines.** Lower
   stage with two flared aqua fins (III); the II/III collar; main stage with a round aqua window (II); the I/II collar;
   capsule, a windowed collar with three portholes and a stepped cone to +118 (I). 32 across (capsule and nose 24),
   white.
3. **Heroes, one column each side:** left the satellite (I, hung), the **Wheel Station** (II, 158); right the **ringed
   planet** (I/II, on the backdrop at 225), the **Asteroid Base** (II, 232), the **Dish Field** (III, 228). Small
   asteroids fill level III; a broken **Ring Station necklace** marks the II/III line.
4. **Ceiling:** deep navy (the palette's `back4`, ruling 3) with 120 Neon stars of 3 and 4 studs; six studded cloud
   banks hang near the pit edge at 142 to 154 and 206 to 244, each with a 1.4-tall aqua Neon edge, `Foliage` on every
   part. No clouds from 160 to 200, where the nose points.
5. **Backdrop:** three space bands aligned to the levels (`back1`, `back2`, `back3`); 21 Neon stars per side (2, 3 and
   cross-shaped); **the level I nebula** (+92 to +116, sides 135 to 165 and 210 to 255); the planet on it; the level II
   nebula band (+75.3 to +85.3); diagonal dust strips at +5 to +30 and +48 to +72; the far belt (+32.7 to +42.7); two
   comets. Every seeded piece is drawn inside its side.
6. **Rules:** the cut rule, rule 1 and rule 2 as biomes 6 and 7, with their rulings (Round, Foliage, Hung), and the world
   session's of 2026-12-08: **`Afloat`** (bodies floating in open air, not standing on a floor and not wall-mounted, skip
   rule 2 like Foliage; the cut rule holds; set on every part) and **the nose as Hung** (lowest point +101, every tier
   under +110 6 or more across, the tip 2 under the ceiling).
7. **Organic shapes** (asteroids, clouds, domes' rock) are level studded Plastic boxes (v5 point 8). Machines (the rocket,
   the station, dishes) are SmoothPlastic stepped boxes and octagons. No smooth balls except lamps and the nose tip.
8. **Light:** 9 PointLights (5 on the rocket, 4 on heroes) plus the landing's: 10 of 12; every bulb's nearest point at
   ring 64.2 or more (asserted). **23 emitters** of 30, every spread and direction set so `emit()`'s rise check holds.
9. **Palette:** BiomePalette[8] as generated (accent `#00F5E4`, ruling 5; glow `#33E8FF`); one accent family (aqua); one
   Neon aqua a step deeper than the accent, measured on a swatch row before the first capture.
10. **Budget (calculated estimate):** about 1,500 parts (shell 440, dressing 1,060), expect up to about 1,800; about 1,900
    instances; 10 lights; 23 emitters; 9 AnimalSpots. Atomic: `LaunchRocket`, `WheelStation`, `AsteroidBase`.

### 0.1 The rulings in force

| # | ruling | here |
|---|---|---|
| R1 | Rule 2 covers horizontal edges only; vertical pieces rising out of the dirt pass; a strip 0.6 proud or less is paint | 3.3 |
| R2 | BiomeBuild's 1-stud cap overhang stays (unused here: one floor, no cliff) | 2.1 |
| R3 | Hung pieces keep `hangFloor` 101 and chunky bodies under `hangThin` 110 | 3.4 |
| R4 | A floor-standing top is safe at +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up | 3.2 |
| R5 | At most 12 lights (all on the lead and heroes), 30 emitters; the build asserts both | 13, 17 |
| b7-1 | `Round`: no face within 20 degrees of level passes rule 2; the cut rule holds | 3.5 |
| b7-F | `Foliage` hanging in open air is exempt from rule 2; the cut rule holds | 3.4 |

### 0.2 The world session's rulings on v001's questions (2026-12-08)

| # | ruling | here |
|---|---|---|
| 1 | `Afloat` granted: bodies floating in open air, not on a floor and not wall-mounted, skip rule 2 like Foliage; the cut rule holds; the attribute on every part | 3.6 |
| 2 | The nose counts as Hung if its lowest point is +101 or higher and every tier under +110 is 6 or more across; the tip ends +118 or lower | 3.4, 6.3 |
| 3 | The ceiling not near-black: a deep navy (`back3` / `back4`) with stars; level I must not be the darkest field in its own frame: a bright painted band in +86 to +120 | V, 10, 16 |
| 4 | The Launch Rock floor accepted | 8.1 |
| 5 | The accent is `#00F5E4` | 5.1 |
| 6 | `nextMarker.neon[8] = { "glowPart", 1 }` | 14, 21.3 |
| 7 | The gantry, the Ring Station at +60 and the square wheel stay out | 24 |
| 8 | `BuiltBiomes = 8` with no `neon[9]` | 21.3 |

---

## 1. The band, the levels and the views (calculated)

### 1.1 Numbers

| | band | world y | depth under the rim |
|---|---|---|---|
| band top | +128 | -912 | 904 |
| ceiling | +120 | -920 | 912 |
| line I/II | +85.333 | -954.667 | 946.667 |
| line II/III | +42.667 | -997.333 | 989.333 |
| band bottom (the bottom cap's top with `BuiltBiomes = 8`) | 0 | -1040 | 1032 |

### 1.2 Stops and the dirt

Stops: **level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1** (`FloorEdges.levels()`). No stop
falls in **+32.667 to +43.667, +75.333 to +86.333 or +100 to +120**: thin parts and mid-value backdrop paint live only
there. The dirt (GroundFill) stops at the first part that answers queries and is 6 or more across; every dressing part
has CanQuery off, so the dirt of all three levels reaches the backdrop on **ring 160**.

### 1.3 The stop camera and the HUD

For the 4-stud animal the camera is about 2 over the dirt, 12.4 north of the animal, 5 east, looking level. Seen arc
about **147 to 257** on ring 160 (141 to 263 on the phone); the HUD fifth from about 243; **the animal hides 194 to
212**. Angle to x at ring 120: 150 0.08, 160 0.19, 170 0.28, 180 0.36, 190 0.42, 200 0.49, 210 0.55, 220 0.61, 230
0.68, 240 0.76. So: left of the animal 147 to 194 (the rocket at 180, the left column at 152 to 166), right of it 212 to
243 (the right column at 225 to 242).

### 1.4 The slot per stop (at 180)

| stop | ceiling's near edge (ring 64, +120) | backdrop's top (ring 160, +120) | what fills the frame |
|---|---|---|---|
| **+100** | 0.33 | 0.42 | crust 0.12 to 0.33; ceiling 0.33 to 0.42; `back1` 0.42 to 0.51 |
| +93 | 0.27 | 0.39 | the same, deeper |
| +86.3 | 0.20 | 0.36 | |
| **+75.3** | 0.10 (the HUD line) | 0.32 | ceiling 0.12 to 0.32; `back1` to 0.47; `back2` 0.47 to 0.51 |
| **+60** | above | 0.25 | ceiling 0.12 to 0.25; `back1` to 0.41; nebula band 0.41 to 0.45; `back2` to 0.51 |
| **+43.7** | above | 0.18 | `back1` to 0.34; nebula 0.34 to 0.38; `back2` to 0.51 |
| **+32.7** | above | 0.13 | `back1` to 0.30; nebula 0.30 to 0.34; `back2` to 0.47; far belt and `back3` 0.47 to 0.51 |
| **+17** | above | above | `back1` 0.12 to 0.23; nebula 0.23 to 0.27; `back2` to 0.41; far belt 0.37 to 0.41; `back3` 0.41 to 0.51 |
| +1 | above | above | `back2` from 0.17; `back3` 0.34 to 0.51 |

The crust overhead at level I is the game's (Upside Outback's dirt colour, mid brown): fixed, named in the evidence.

### 1.5 The fall and the pass

The fall camera: 10 over the shovel, 14 north, about 37.6 degrees down, field of view 70. Section 11.

### 1.6 The floor edge

The gate: **"B08: L1 clear; L2 clear; L3 clear"**. Every level's rays meet the backdrop (ring 160, CanQuery on) whose top
is the slab at +120: 20 or more over every stop, a wall. The floor (+0.4) is under the deepest stop (+1). North, the
notch's back panel and the landing answer as in biomes 1 to 7.

---

## 2. The cross-section

### 2.1 The profile

| piece | ring | from | to | what it is |
|---|---|---|---|---|
| floor, the Launch Rock | 64 to 160 | cap -3.6 | **+0.4** | `capTop = "cliff"` (dark blue rock) with the strong tile (`capTopTile = { 1 }`); a 2-wide Neon lip `aquaNeon` at the pit edge; crater paint |
| space | 160 | +0.4 | +120 | the backdrop: `back3` (+0.4 to +42.667), `back2` (to +85.333), `back1` (to +120); stars, planet, nebula, far belt, comets |
| ceiling | 66 to 168 | | +120 | the slab's underside in `ceiling` (= `back2`), untiled, star paint; six hung cloud banks |
| trim (under the crust) | 64 | +120 | +128 | `ceiling`, `cliff` (tiled), `second` |

`terraces = { { floor = 0.4, inner = 64, outer = 160 } }`. BiomeBuild builds no cliff for it (its cliff top, -3.6, is
under the band's bottom), the cap from -3.6 to +0.4 (overlapping the bottom cap, as biomes 6 and 7, ruling 7 of
biome 7), and the backdrop from +120 down to +0.4 (bands sum 104/3 + 128/3 + (128/3 - 0.4) = 119.6). The pit boundary
panels run from +0.4 to the ceiling. No `cliffColors`, no `untiledCliffs`.

### 2.2 The bible's cross-section (text for the world session)

"The Launch Rock (the biggest asteroid's top) is the floor, its pit edge glowing aqua; open space on ring 160 up to the
ceiling, the far side's cloud undersides near the pit edge with an aqua rim, dark space beyond. The Launch Rocket at 180
from the rock to just under the ceiling, its stage joints on the level lines; asteroids and the Dish Field in level III,
the Wheel Station and the Asteroid Base in level II, a satellite and a ringed planet at level I; a broken necklace of
station modules on the II/III line."

---

## 3. Shape language and the rules

### 3.1 Against both neighbours, and the shapes

- **Above, Upside Outback:** bright, warm, sky blue and cloud white, one solid land mass overhead, everything pointing
  down. Star Side answers dark and cool, nothing overhead but space and a fringe of cloud, everything standing up or
  floating, the colour turning from sand and sky to navy, white and aqua. Its clouds are seen here only from below and
  only as a fringe, so the two biomes never share a level's look.
- **Below, Cheddar Moon:** solid, sunny, holey cheese on a slant. Star Side has no slant, no holes, no yellow, and its
  rock is cool dark blue.
- **Shapes:** a tower (the rocket, the only tower among the leads), rings and wheels (the station, the necklace, the
  planet's ring), boxes floating in clusters (asteroids), dishes. Stepped boxes and octagons throughout; tilt only where
  a part must be Round (the fins, the wheel).
- **Every joint sits on a level line:** the rocket's collars, the necklace, the nebula band's bottom and top, the far
  belt, the Dish Field's top. The fall reads them as level marks.

### 3.2 The cut rule and rule 1 (as biomes 6 and 7)

1. Every dressing part has CanQuery off.
2. Inside the reach at stop heights (every level: ring under 160), every part's horizontal slice is 6 or more across
   (`Across`, or the smaller of the two sizes that are not its most vertical axis), or the part is a ball, or wall-mounted
   (far side within 3 of ring 160), or `CutOK` (a flat strip 0.6 or less proud on a body).
3. **Thin parts (under 6 across) only in heights no stop reaches:** +32.7 to +43.6 (dish feeds, necklace cables), +75.4
   to +86.3 (the base's mast tip), +101 and up (satellite wings, the nose tip).
4. Rule 1, floor-standing tops at +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up: the crater paint (+0.6),
   the collars (+43.667, +86.333), the necklace modules (+43.667). Asserted for these only.

### 3.3 Rule 2, the edge rule (R1)

| level | reach | no horizontal edge in |
|---|---|---|
| III | ring under 160 | +1.31 to +40.69 |
| II | ring under 160 | +44.01 to +83.29 |
| I | ring under 160 | +86.61 to +107.99 |

Where the edges are and why each passes:

| piece | edges | passes by |
|---|---|---|
| rocket lower stage | bottom 0 (in the floor's cap), top +41.5 (inside the collar) | `EdgeOK` (both ends inside other parts) |
| II/III collar | +41.0, +43.667 | window |
| main stage | +43.0 and +83.5, inside the collars | `EdgeOK` |
| I/II collar | +83.333, +86.333 | window |
| capsule | +86.0 (in the collar), +101.5 (in the window collar, same 24 width) | `EdgeOK` |
| window collar, band, cone steps, tip | +101 to +118 | `Hung` (ruling 2) |
| fins | tilted 31.4 degrees | `Round` |
| portholes, window, bands, fin edge strips | flat strips 0.2 to 0.6 proud | `CutOK` |
| Wheel Station | every module, spoke and hub turned 22.5 + 45k degrees | `Round` |
| necklace modules and cables | +40.7 to +43.667, cables +41.7 to +42.7 | window |
| asteroids, the base, the Dish Field | many | `Afloat` on every part (ruling 1) |
| backdrop paint | on ring 160, 0.2 to 0.6 proud | flat paint |
| crater paint | top +0.6 | window |
| satellite, clouds | +103 and up | hung (Floating folder) |

`B8.cutRisks` lists every breach as "<part> has an edge at +h over level N's stops, p proud". Acceptance: an empty list.

### 3.4 Hung pieces (R3, and ruling 2)

Every part in Floating (the satellite, the six cloud banks, the ceiling's stars) and every part with `Hung = true` (the
nose: window collar, its portholes and band, the cone's steps, the tip) ends at **+101** or higher; under **+110** it is
6 or more across, a ball or `CutOK`. The lowest: the window collar +101 (24 across; its portholes and band `CutOK`), the
satellite's body +103 (6 across), the clouds' lower tier +116. Thin parts (the satellite's wings and dish, 1 thick)
start at +110. **The lead's top is +118** (`ceiling - clear`, asserted; critique M3). Ruling 2 covers rules 1 and 2 for
the nose's step tops (critique minor 7). Every cloud part carries `Foliage` (critique B4), so the banks' upper tiers,
which touch by up to 6.1 studs, pass `propOverlaps` (it excuses two parts that both carry it).

### 3.5 Round parts (biome 7's ruling)

- **Fins (critique M4):** each a plate 6 thick toward the pit and 12 wide in the along-up plane, its centre line from
  (along +-10, +38) inside the body to (along +-32, +2): 42.19 long, leaning 31.4 degrees from vertical, so every face is
  31.4 degrees or more off level. Built by a new `plate()` helper: X on the frame's in-axis (size 6), Y along the line,
  Z = X x Y (size 12), `Size = (6, 42.19, 12)`. Corners (calculated): top (15.1, +41.1) and (4.9, +34.9), inside the
  lower stage (flat at 16) and the collar; foot (37.1, -1.1) and (26.9, +5.1); the lowest inside the floor's cap.
  `across` is 6, so the cut rule holds.
- **The Wheel Station:** 8 modules at 22.5 + 45k degrees round its hub, 4 spokes at 22.5 + 90k (radius 4 to 10.5, 6.5
  long, both ends buried: critique B3.1), the hub an octagon disc turned 22.5 degrees: no face within 22.5 degrees of
  level, and every part's slice 6 or more across.
- `B8.cutRisks` reads `Round` and `levelTilt` exactly as `B7.cutRisks` (`drop.roundTilt` 20).

### 3.6 Floating bodies (ruling 1, `Afloat`)

Every part of a body floating in open air (not on a floor, not wall-mounted) carries `Afloat = true`: the 9 asteroids,
the Asteroid Base and the Dish Field with everything on them. `B8.cutRisks` skips rule 2 for them and runs the cut rule:
every slice 6 or more across or `CutOK`, thin parts only in the no-stop heights. The attribute goes on the parts (the
checks read parts), and on the model for readers. v001's tilt fallback is gone (critique M5 moot).

Cut-rule fixes inside them (critique B3): the base's dome steps are 12, 8, 6 / 8, 6 / 6 (nothing under 6), its tubes 6
long; the Wheel Station's spokes 6.5 long. The build asserts `across >= drop.thin` for every Heroes and Props part whose
span meets a stop range inside the reach, unless a ball, `CutOK`, hung, transparent or wall-mounted (the cut half of
`B8.cutRisks`, run at build end).

### 3.7 Rules for the builder

1. Sizes on the 2-stud grid from the floor or the ceiling; the level lines are a third off it.
2. SmoothPlastic for machines, Plastic with `SurfaceType.Studs` on every face for asteroids, rock and clouds (a helper
   `studs(p)`), Neon for glows. Transparency 0 or 1 everywhere (no see-through part: the vapour is particles).
3. Every colour a key of `B08.colors` with a comment, or the palette.
4. Anchored; CanCollide, CanTouch, CanQuery and CastShadow off on all dressing (Kit's defaults).
5. Nothing inside ring 64 (the rocket's collars reach ring 65.0; every light bulb's nearest point 64.2 or more,
   asserted: critique B2); the notch at north and the landing's column (345 to 15 inside ring 90) clear.
6. Every backdrop piece calls `fits()` or `fitsSpan()` on ring 160 (half side 21.06, `wallMargin` 0.5: 20.56). **Every
   seeded piece draws its centre in +-(20.56 - width / 2)** (critique B5), so no seed can assert; the comets' extents are
   in the config and asserted.
7. Every model pivots at its lowest point (`Art.pivotBottom`), hung ones included. Floating and `Afloat` models carry
   `LF_AllowFloat`; backdrop paint models `LF_AllowFloat` and `LF_AllowBury`; the necklace's cables and the crater paint
   `LF_AllowOverlap`.

---

## 4. The places and the angle plan

Angles from the axis, 0 north, clockwise. Seen arc 147 to 243; the animal hides 194 to 212.

| angle | ring | heights | levels | piece |
|---|---|---|---|---|
| 180 | 82 (axis) | 0 to +118 | I, II, III | **Launch Rocket**: body rings 66 to 98, collars to 65, fins along +-37 at the foot (155 to 205) |
| 156 | 108 | +103 to +116 | I | satellite (hung) |
| 158 | 118 | +47.5 to +84.5 | II | **Wheel Station** (37 across, 6 deep, rings 115 to 121) |
| 225 | 160 | +90 to +120 | I, II | **the ringed planet** (backdrop paint) |
| 232 | 106 | +56 to +85 | II | **Asteroid Base** (28 x 24 rock, three domes, a mast) |
| 228 | 98 | +23 to +43.5 | III | **Dish Field** (26 x 20 rock, five dishes) |
| 150, 160, 242, 217 | 96, 132, 118, 138 | see 8.2 | III, II | asteroids L1, L2, R1, R3 |
| 20, 130, 255, 115, 270 | 100 to 130 | see 8.2 | fall | asteroids N1, S1 to S4 (outside the stop arc) |
| every 30 from 15, not 195, 285 | 136 | +40.7 to +43.667 | III, fall | Ring Station necklace, 10 modules |
| 142, 154, 206, 218, 230, 244 | 66 to 86 | +116 to +120 | I, II top | cloud banks (hung) |
| 135 to 165, 210 to 255 | 160 | +92 to +116 | I, II | **the level I nebula** (165: its east half only) |
| 135 to 255 | 160 | +75.333 to +85.333 | II, III | nebula band |
| 135 to 255 | 160 | +5 to +30, +48 to +72 | III, II | diagonal dust strips |
| 135 to 255 | 160 | +32.667 to +42.667 | III | far asteroid belt |
| 150 / 195 | 160 | +20 to +34 / +86 to +98 | III / II | comets A / B (B above the animal's head at level II) |
| 120 | 160 | +0.4 to +120 | fall | tether (out of the stop arc) |

Keep-outs (calculated): the satellite (rings 105 to 111) is outside the clouds (66 to 86); the wheel (115 to 121) is
beside the necklace (132 to 140); the base (rings 94 to 118) is above the Dish Field (rings 88 to 108) with 12.5 studs
between them (+43.5 to +56); R1 (242) and R3 (217) clear the dish field and base footprints by 10 or more. **Every
asteroid's centre is 38 or more plus its half-diagonal from the rocket's axis (asserted; the fins reach along 37.1):**
L1 at 150 r96 is 48.0 from it (critique minor 4); L2 at 160 r132 stands clear of the east fin in the frame (x 0.15 to
0.20 against the fin's 0.22 to 0.29 at those heights; critique minor 10).

---

## 5. Colours

### 5.1 Palette (BiomePalette[8], generated, unchanged)

| key | colour | L | use |
|---|---|---|---|
| cliff | (63, 76, 143) `#3F4C8F`, strong tile | 0.44 | the rock (asteroids, the floor), the collars, the trim |
| second | (47, 56, 106) | 0.36 | rock shade, the trim's lowest stripe |
| cap | (214, 218, 236) | 0.89 | the name plates (as `plate`) |
| pop (accent) | (0, 245, 228) `#00F5E4` | 0.87 | AnimalSpot pads |
| glow, glowNeon | (51, 232, 255) | 0.86 | the landing's strip and lamp (BiomeBuild); not used by Biome08 |
| oreNeon | (0, 245, 228) Neon | | not used (unmeasured) |
| back1 to back5 | (7,10,28), (11,16,48), (19,26,74), (31,42,110), (51,64,143) | 0.15 to 0.41 | back1 to 3 the space bands; 4 and 5 not used |
| digBase | (49, 55, 76) | 0.34 | the game's dirt at the stops |

The brief names the accent `#3CF0D8` (PHASE3 plan); the bible v003 table and the generated palette give `#00F5E4`. The
code wins: `#00F5E4`. Question 5.

### 5.2 The model

A vertical face is lit by Ambient; a top by Ambient + Brightness x ColorShift_Top; a bottom by Ambient + Brightness x
ColorShift_Bottom (linear, before the grade). Section 18's preset: Ambient (178, 186, 226), Brightness 0.5, top
(170, 190, 255), bottom (40, 90, 100).

### 5.3 The colour keys BiomeBuild reads

| key | colour | use |
|---|---|---|
| ceiling | (31, 42, 110) = back4 | the slab's underside (untiled), trim stripe 1; renders 0.28 from below; ruling 3 (a deep navy, not near-black) |
| plate | (214, 218, 236) | the name plates (the cap) |
| plateText | (0, 112, 104) | the names: the accent darkened (L 0.49 on 0.89) |
| recess | (63, 76, 143) | not used (no alcove); given so no shell path can assert |
| aquaNeon | (0, 176, 150), Neon | `capLipColor` with `capLipNeon` |
| cliff, second, back1 to back3, glowNeon, pop, digBase | palette | `capTop` ("cliff"), trim stripes 2 and 3, the bands, the landing, the dig volume |

`capTop = "cliff"`, `capTopTile = { 1 }`, `capLip = 2`. No `landingColors` (the shared landing; it hangs at north, out of
every frame).

### 5.4 The biome's own colours (`B08.colors`)

Rendered = the model's vertical face (5.2). Each is 0.10 or more from every neighbour's accent (Upside Outback's green,
Cheddar Moon's sky blue) in Oklab, none in the pink band (hue 330 to 25 at chroma 0.08 or more), and every own colour has
luminance 0.07 or more (the palette's roles excepted).

| key | colour | L | rendered | lum | use |
|---|---|---|---|---|---|
| hull | (242, 244, 250) | 0.967 | **0.77** | 0.905 | the rocket: the only white |
| fin | (0, 196, 184) | 0.739 | 0.59 | 0.429 | the fins and the cone's top three steps: the accent x 0.8, plain |
| station | (170, 178, 208) | 0.767 | 0.62 | 0.449 | the Wheel Station's modules, the satellite's body, necklace modules |
| panel | (50, 74, 152) | 0.434 | 0.36 | 0.078 | solar paint (CutOK) on the station, the satellite's wings |
| metal | (110, 118, 150) | 0.571 | 0.46 | 0.185 | spokes, the base's mast and tubes, dish stands, cables |
| dome | (146, 156, 198) | 0.700 | 0.56 | 0.340 | the base's stepped domes (0.107 from Cheddar's accent) |
| dish | (150, 158, 192) | 0.705 | 0.57 | 0.347 | the dishes (0.116 from it) |
| dishShade | (108, 116, 156) | 0.568 | 0.46 | 0.181 | the dishes' inner discs |
| rockLit | (96, 112, 176) | 0.560 | 0.46 (top 0.53) | 0.172 | asteroids' top tier |
| cloud | (176, 182, 214) | 0.782 | 0.63 (under 0.64) | 0.475 | cloud banks' upper tier |
| cloudShade | (140, 148, 186) | 0.674 | 0.54 | 0.303 | cloud banks' lower tier |
| planet | (104, 118, 190) | 0.586 | 0.48 | 0.196 | the planet's disc |
| planetBand | (146, 150, 204) | 0.69 | 0.56 | 0.323 | its two bands (0.105 from Cheddar's accent) |
| planetRing | (176, 184, 214) | 0.786 | 0.63 | 0.484 | its ring |
| planetShade | (66, 76, 140) | 0.440 | 0.36 | 0.082 | its shadowed crescent |
| nebula | (30, 86, 120) | 0.433 | 0.35 | 0.083 | the nebula band (teal, hue 239: no violet) |
| nebulaLit | (38, 110, 142) | 0.508 | 0.41 | 0.135 | its lit bumps |
| nebulaGlow | (62, 146, 170) | 0.618 | 0.50 | 0.245 | the level I nebula's cores (0.131 from Cheddar's accent) |
| comet | (184, 190, 222) | 0.80 | 0.65 | 0.523 | comet tails' first blocks |
| cometFade | (86, 100, 160) | 0.519 | 0.42 | 0.136 | comet tails' last blocks |
| aquaNeon | (0, 176, 150), Neon | | | | every aqua glow (5.6) |
| starNeon | (210, 226, 255), Neon | | | | stars, comet heads |
| lightAqua, lightCool | (150, 255, 236), (220, 234, 255) | | | | the lights' colours only |

Rock uses the palette's `cliff` (rock body), `second` (undersides and shade) and the own `rockLit` (tops).

### 5.5 The value ladder

Section V. Lead (hull 0.77) over heroes (0.56 to 0.63) over rock and panels (0.30 to 0.46) over space (0.13 to 0.21);
Neon above all. A dark biome with lifted darks: the space bands are the palette's, the rock is lifted to 0.36 to 0.53
and every hero has a lit edge (aqua strips or a lamp).

### 5.6 Neon (brief v4 lesson 6, v5 point 5)

Neon brightens 1.4 to 1.9 times and clips (CP1). The palette's accent (0, 245, 228) and glow (51, 232, 255) both clip to
cyan (0, 255, 255), hue 195, 9 degrees off the accent's 186. So the aqua Neon is a step deeper and greener: **`aquaNeon`
(0, 176, 150)**, which at x 1.4 renders (0, 246, 210), hue 177, and at x 1.9 clips to cyan. `starNeon` renders white
either way. **Measure first:** a swatch row (`aquaNeon`, `starNeon`, the palette's `glowNeon` and `oreNeon`) under the
preset before the first full capture; if `aquaNeon` renders cyan-white, go to (0, 150, 120).

---

## 6. The lead: the Launch Rocket in three stages

`lead.angle` 180 (BiomeReveal reads it). One Model `LaunchRocket` in Heroes (Atomic, `LF_AllowFloat` not needed: it stands
on the floor). Frame `Kit.frame(cfg, 180, 82, band bottom)`: along + is west (right in the frames), in + toward the pit.
Every part has `Element = "lead"` and `Section` "low", "mid" or "high". Octagons are biome 7's helper (4 boxes, `Across`).

### 6.1 Low (level III): the lower stage, the fins, the vapour

| part | where | heights | size | colour |
|---|---|---|---|---|
| lower stage | (0, 0) | 0 to +41.5 | octagon 32 | hull |
| band | round the stage | +6 to +8 | octagon 32.8 (0.4 proud), `CutOK` | cliff |
| hatch | the pit flat | +10 to +20 | 8 x 10, 0.4 proud, `CutOK`, a 6 x 8 `fin` panel 0.2 in front | cliff, fin |
| porthole ring | three flats: the pit's and +-45 | **+34 to +40** | octagon discs 6, 0.4 proud, `CutOK` | aquaNeon |
| fins, 2 | along +-10 at +38 to along +-32 at +2 | -1.1 to +41.1 (corners) | plate 6 thick x 12 wide x 42.19 long, leaning 31.4 degrees, `Round` (3.5) | fin |
| fin edges | the outer long edge of each fin's pit face | | 1.5 wide, 0.4 proud, `CutOK` | aquaNeon |
| back fin | along 0, in -10 at +38 to in -32 at +2 | | as the side fins, 6 thick along | fin |
| vapour hosts | three: before the fins' feet (along +-26, in 8, +4) and the -45 flat (+16; critique minor 2: not the pit flat) | | unseen hosts | |

- The porthole ring sits just under the II/III collar so the highest level III stop (+32.7) still shows it (rows 0.45 to
  0.51); at +17 it is at 0.30 to 0.37, at +1 at 0.14 to 0.23.
- **The engine glow** (the bible's light column) is the vapour (17) lit by **VentLight** (13) at the foot: no see-through
  slab (brief v5 point 2).

### 6.2 Mid (level II): the II/III collar, the main stage, the window

| part | where | heights | size | colour |
|---|---|---|---|---|
| II/III collar | (0, 0) | **+41.0 to +43.667** | octagon 34 (1 proud: front at ring 65) | cliff |
| its strip | the collar's faces | +41.9 to +42.7 | octagon 34.4, `CutOK` | aquaNeon |
| main stage | (0, 0) | +43.0 to +83.5 | octagon 32 | hull |
| window frame | the pit flat | +63 to +77 | octagon disc 14, 0.2 proud, `CutOK` | cliff |
| **window** | on the frame | **+64 to +76** | octagon disc 12, 0.4 proud, `CutOK` | aquaNeon |
| bands | | +50 to +52 and +79 to +81 | octagon 32.8, `CutOK` | cliff |
| I/II collar | (0, 0) | **+83.333 to +86.333** | octagon 34 | cliff, with the strip at +84.4 to +85.2 |

### 6.3 High (level I): the capsule and the nose cone

| part | heights | size | colour |
|---|---|---|---|
| capsule | +86.0 to +101.5 | octagon 24 | hull |
| capsule portholes, three (the pit flat and +-45) | **+96 to +100** | octagon discs 4, 0.4 proud, `CutOK` | aquaNeon |
| window collar, `Hung` | +101 to +107 | octagon 24 | hull |
| its portholes, three, `Hung` | **+101.6 to +105.2** | octagon discs 3.6, 0.4 proud, `CutOK` | aquaNeon |
| its band, `Hung` | +105.8 to +107 | octagon 24.8 (0.4 proud), `CutOK` | cliff |
| cone steps, `Hung` | +107 to +109.5, to +112, to +114.5, to +116.5 | octagons 20, 16, 12, 8 | hull, hull, fin, fin |
| tip, `Hung` | +116.5 to +117.4, +117.4 to **+118** | octagons 4 and 2 (critique minor 8: no ball) | aquaNeon |

- Clearances: the tip 2 under the ceiling (critique M3); the window collar closes the capsule's top (`EdgeOK`); under
  +110 the tiers are 24, 20 and 16 across (ruling 2).
- **At +100 (critique M2):** the window collar's portholes show just over the dirt (rows 0.47 to 0.50), the dark band
  over them (0.46), then the cone to the tip (0.36): a windowed body with a cap, x 0.30 to 0.42.

### 6.4 What each level sees of the lead

| level | the rocket in its frame |
|---|---|
| I | the white nose cone with its aqua tip against black; at +93 and +86.3 the capsule and its three aqua portholes |
| II | the whole upper rocket (+75.3: collar, capsule, cone); the main stage with the round aqua window (+60, +43.7) |
| III | the porthole ring under the dark collar (+32.7); the lower stage, the fins and the hatch from the dirt (+17); the whole lower stage on its fins with vapour at its foot (+1) |

---

## 7. The heroes

### 7.1 The Wheel Station (158, ring 118; level II, left)

Model `WheelStation` in Heroes (Atomic, `LF_AllowFloat`: it floats, a standing-still wheel facing the pit). Frame
`Kit.frame(cfg, 158, 118, band bottom)`; the wheel's centre (0, **+66**, 0), its plane facing the pit, 6 deep. Every
part `Round`.

| part | count | geometry | size | colour |
|---|---|---|---|---|
| modules | 8 | centres at radius 13.5, at 22.5 + 45k degrees | 11 (tangential) x 7 (radial) x 6 | station |
| solar paint | 8 | on each module's pit face, 0.2 proud, `CutOK` | 9 x 5 | panel |
| window dots | 4 | on the modules at 67.5, 157.5, 247.5, 337.5 | 2 x 2, 0.2 proud, `CutOK` | aquaNeon |
| spokes | 4 | at 22.5 + 90k, radius 4 to 10.5 (critique B3.1) | 6.5 x 6 x 6 | metal |
| hub | 1 | octagon disc turned 22.5 degrees | 10 across, 8 deep | station (only the rocket is white) |
| hub ring | 1 | octagon disc 11, 0.4 proud in front, `CutOK` | | aquaNeon |

- Extents (calculated from the corners): +47.6 to +84.4, along +-18.4. Every part 6 or more across in every slice.
- **HubLight** (13) in front of the hub. Seen: x 0.06 to 0.26; at +60 rows 0.31 to 0.51 (its upper two thirds), at
  +43.7 rows 0.18 to 0.49 (whole), at +75.3 its top arc (0.44 to 0.51), at +17 high on the left (to 0.33).

### 7.2 The Asteroid Base (232, ring 106; level II, right)

Model `AsteroidBase` in Heroes (Atomic, `LF_AllowFloat`, `Afloat`). Frame `Kit.frame(cfg, 232, 106, band bottom)`.

| part | heights | size (along x in) | colour |
|---|---|---|---|
| rock, underside tier | +56 to +60 | 16 x 14 | second, studded |
| rock, middle tier | +60 to +64 | 24 x 20 | cliff, studded |
| rock, top tier | +64 to +66 | 28 x 24 | rockLit, studded |
| crater paint, 2 | on the middle tier's pit face | 6 x 3, 0.2 proud, `CutOK` | second |
| big dome | +66 to +69, +69 to +72, +72 to +74 | 12, 8, 6 square, at (-5, 2) | dome |
| middle dome | +66 to +69, +69 to +71 | 8, 6 at (7, 4) | dome |
| small dome | +66 to +69 | 6 at (4, -7) | dome |
| dome windows | each dome's pit face | 2-wide strips, 0.2 proud, `CutOK` | aquaNeon |
| tubes, 2 | +67 to +73, big to middle and big to small, each 6 or more long (critique B3.2) | 6 x 6 | metal |
| mast | (-5, 2): +74 to **+76**, then **+76 to +84** | 6 x 6, then 2 x 2 (thin only in the no-stop band) | metal |
| mast lamp | +84 to +85 | 2 x 1 x 2 | aquaNeon |
| spot | the top tier, (8, -6) | | pop |

- **BaseLight** (13) before the big dome. Seen: x 0.63 to 0.76; at +60 rows 0.32 to 0.51 (domes on their rock), at +43.7
  0.19 to 0.44 (floating 12 over the dirt), at +75.3 the mast and the domes' tops; at +17 high on the right (0 to 0.29),
  above the Dish Field.
- In front of the planet's lower edge at +60 by 0.02 of the height only (the mast): calculated.

### 7.3 The Dish Field (228, ring 98; level III, right)

Model `DishField` in Heroes (`LF_AllowFloat`, `Afloat`). Frame `Kit.frame(cfg, 228, 98, band bottom)`.

| part | heights | size | colour |
|---|---|---|---|
| rock, three tiers | +23 to +26, +26 to +30, +30 to +33 | 16 x 12, 24 x 18, 30 x 20 | second, cliff, rockLit; studded |
| five dishes | a row at along -14, -8, 0, 8, 14 (6, 8, 10, 8, 6 across); centres +38 (the 10 at +38.4); calculated extents +33.3 to +43.5 | octagon discs, 2 deep, facing the pit, tilted 15 degrees up | dish |
| inner discs | in front of each | 0.6 of the dish, 0.6 deep | dishShade |
| stands | from the rock (+33) to each dish's back | 3 x 3 x 4 (thin: only in +33 to +37, no stop) | metal |
| feeds | in front of each dish's centre | 1.5 x 1.5 x 3, tip 1 x 1 in aquaNeon | metal |
| spot | the rock's top, (-9, 5) | | pop |

- Every dish part lies in +33 to +43.5 (no stop reaches it; asserted); the rock is chunky. **DishLight** (13) before the big
  dish. Seen: x 0.60 to 0.72; at +32.7 rows 0.43 to 0.51 (the dishes over the dirt line), at +17 rows 0.30 to 0.47
  (floating 7 over the dirt), at +1 rows 0.18 to 0.37.

### 7.4 The satellite (156, ring 108; level I, left, hung)

Model `Satellite` in Floating (`LF_AllowFloat`), pivoted at its lowest point.

| part | heights | size | colour |
|---|---|---|---|
| body | +103 to +116 | 6 x 13 x 6 | station |
| wings, 2 | **+110 to +116** | 14 (along) x 6 x 1 each side, facing the pit | panel, with 3 aquaNeon cell lines 0.2 proud |
| dish | +112 to +116 on the body's front | octagon disc 4, 1 deep | dish |
| blinker | +116 to +117 | 1.5 cube | aquaNeon |

- **SatLight** (13) before the body at +109. Seen at +100: x 0.06 to 0.23, rows 0.37 to 0.49; at +86.3 rows 0.25 to 0.39.

### 7.5 The ringed planet (the backdrop, side 225)

Flat paint on ring 160 at side 225, centre **+105**, in Props (`LF_AllowFloat`, `LF_AllowBury`):
- disc 30 across: a stepped circle of seven horizontal studded strips (30, 28, 26, 22, 16 wide and so on, 4 tall), 0.2
  proud, `planet`; `fitsSpan()` on each;
- two bands across it (`planetBand`, 0.3 proud) and a shadow crescent of three strips on its left (`planetShade`);
- the ring: a strip 40 x 3, 0.5 proud, turned 12 degrees in the wall's plane, `planetRing` (20 of 20.56 half-width).
- Seen: x 0.61 to 0.69; at +100 rows 0.42 to 0.51 (rising from the horizon), +86.3 0.36 to 0.49, +60 0.24 to 0.38,
  +43.7 0.16 to 0.31; at level III under or near the HUD line.

---

## 8. The floor, the asteroids and the animal spots

### 8.1 The Launch Rock (the floor)

Terrace 1's cap: dark blue rock with the strong tile; a 2-wide `aquaNeon` lip at the pit edge (the pass's first level
mark, row 0.70 at 180). Crater paint: 8 craters at 140, 165, 200, 222, 248, 300, 40, 95, rings 90 to 140, each two
stacked rings of flat boxes (`second` 12 x 0.2 x 12 with a `cliff` 8 x 0.2 x 8 on it), top +0.8. Craters at 150 r116,
215 r112, 140 r130, 240 r100, 300 r110, 40 r100, 95 r110, 260 r140: none under the fins (critique minor 6). Seen in the
pass only (the dirt covers it at every stop and in the fall frame).

### 8.2 The near-belt asteroids (`Afloat`, studded, in **Props**: critique minor 5)

Each a kit model (15) of three level studded tiers (underside `second`, body `cliff`, top `rockLit`), 8 or more across in
every tier, `LF_AllowFloat`, `Afloat` on every part:

| name | kit | angle, ring | heights | seen | spot |
|---|---|---|---|---|---|
| L1 | RockSmall | 150, 96 | +8 to +16 | +1 left (x 0.05 to 0.15) | yes |
| L2 | RockSmall | 160, 132 | +22 to +30 | +17 and +1, left of the east fin (x 0.15 to 0.20) | |
| R1 | RockSmall | 242, 118 | +10 to +18 | +1 right (x 0.75 to 0.81, at the HUD edge) | yes |
| R3 | RockSmall | 217, 138 | +64 to +72 | levels II and III, right of the animal (x 0.58 to 0.61) | |
| N1 | RockMid | 20, 100 | +28 to +37 | the far side | yes |
| S1 | RockMid | 130, 100 | +62 to +71 | the fall | yes |
| S2 to S4 | RockSmall | 255 r112 +48, 115 r130 +20, 270 r100 +70 (bottoms) | | the fall | |

Three emitters of rock dust (17): beside L2, R3 and the Dish Field.

### 8.3 The Ring Station necklace (the II/III line)

Ten modules on ring 136 at 15, 45, 75, 105, 135, 165, 225, 255, 315, 345 (gaps at 195 and 285: a broken necklace),
each a box 14 (along) x **+40.7 to +43.667** x 8 (in) in `station`, a `panel` strip 0.2 proud on its top and an
`aquaNeon` window strip 0.2 proud on its pit face; between neighbouring modules (not across a gap) a `metal` cable 1 x 1
at +41.7 to +42.7 (`LF_AllowOverlap`). One model `RingStation` in Flow (`LF_AllowFloat`). Every part in rule 1's and
rule 2's II/III window and in the no-stop band: never cut, never an edge in a band. Seen at level III as a dotted lit
line (+17: rows 0.40 to 0.41; +32.7: 0.46 to 0.47) and from the fall as a ring (11).

### 8.4 Animal spots (9)

| spot | where | top |
|---|---|---|
| FloorEast, FloorWest, FloorNorth | the floor: 140 r96, 250 r96, 330 r94 | +0.4 |
| BaseDeck | the Asteroid Base's top tier | +66 |
| DishRock | the Dish Field's rock | +33 |
| RockL1, RockR1, RockN1, RockS1 | the asteroids' tops | +16, +18, +37, +71 |

Pads 3 x 0.3 x 3 in `pop`, `LF_AllowFloat`, `LF_AllowOverlap`, tagged `AnimalSpot`. `spot()` reads `B.spot.size` and
`B.spot.color` (critique minor 1: biome 7's read `B.alcove`).

---

## 9. Flow

1. **The rocket's stage chain:** porthole ring, collar, window, collar, portholes, tip: one aqua light per level up one
   white tower.
2. **The vapour at the rocket's foot:** three smoke emitters lit by VentLight (the bible's engine glow, as particles).
3. **Two comet trails** (backdrop paint, 16): A on side 150, a `starNeon` head 3 x 3 at (along -12, +34) trailing to
   (+12, +20) in six stepped blocks (`comet` to `cometFade`, 0.3 to 0.4 proud); B on side 195, head at (-14, +98) trailing
   to (+10, +86): above the animal's head at the level II stops (critique minor 10: side 210 was hidden). Extents in the
   config, asserted with `fitsSpan`. One dust emitter behind each head.
4. **The tether** (the bible's full-height cable): side 120, a `metal` strip 1.5 wide and 0.4 proud from +0.4 to +120
   with an `aquaNeon` bead 2 x 2 every 12 studs: in the fall only (out of the stop arc).

## 10. The ceiling

The slab's underside in `ceiling` (`back4`, ruling 3), untiled (no checker on the sky). **Stars (critique M1):** 120
`starNeon` tiles, half 3 x 3 and half 4 x 4, 0.3 thick at +119.7 to +120, seeded over rings 66 to 110 (90 of them) and
110 to 150 (30) between 138 and 252, one model `CeilingStars` in Floating (`LF_AllowFloat`). At 6 to 9 degrees of
elevation a 3-stud tile projects 3 to 4 px tall at 1080p. Six cloud banks, each a model in Floating (`LF_AllowFloat`),
studded Plastic, **`Foliage` on every part** (critique B4):

| tier | heights | size (along x in) | colour |
|---|---|---|---|
| upper | +118 to +120 | 20 x 20 (rings 66 to 86) | cloud |
| lower | +116 to +118 | 14 x 14 (rings 69 to 83) | cloudShade |
| aqua edge | **+116 to +117.4** (critique minor 9) | 14 x 1.4, 0.4 proud of the lower tier's pit face | aquaNeon |

At 142, 154, 206, 218, 230, 244. None from 160 to 200: the nose rises into open space. Seen at +100 rows 0.23 to 0.40,
at +75.3 the top 0.12 to 0.23; above every frame from +60 down. Three sparkle emitters drift down from the edges (17).

---

## 11. The fall view and the pass (calculated)

**The fall (shovel +80, camera +90, the dirt at +17):**
1. **The rocket's main stage** fills the middle (x 0.40 to 0.60, rows 0.02 to 0.41), its round window at about rows 0.13
   to 0.25, the II/III collar at 0.30 to 0.43, the porthole ring at 0.43 to 0.47, the fins at 0.39 to 0.58 down to the
   dirt.
2. **The Ring Station necklace** crosses the frame as a dotted lit ring: row 0.24 at 180, 0.32 at 135 and 225. The level
   mark.
3. **The Wheel Station** on the left (x 0.24 to 0.42, rows 0 to 0.28), seen face-on from above.
4. The Dish Field on the right (x 0.72 to 0.90), the base under the HUD's right fifth; S-asteroids and the tether at the
   frame's edges; space on ring 160 above row 0.28.

**The pass (shovel +95, camera +105, no dirt):** the I/II collar (row 0.12 to 0.21) and the main stage (0.14 to 0.50) at
the centre with its window (0.27 to 0.37), the II/III collar (0.38 to 0.52), the lower stage and fins (to 0.69); the
necklace ring (0.31 to 0.40); the floor's aqua lip (0.70 at 180, 0.80 at the sides) round the cratered rock; the wheel
(x 0.26 to 0.42). The bottom cap inside ring 64 shows Cheddar Moon's cool-white cracks (`BuiltBiomes` 8): fixed, named
in the evidence.

---

## 12. The stop frames (calculated)

Desktop 16:9, side 5, 4-stud animal (x 0.446 to 0.565, top row 0.372). x ranges; rows from the top.

### 12.1 Level I (dirt to ring 160)

| stop | left | centre-left: the lead | right |
|---|---|---|---|
| **+100** | clouds 0.23 to 0.38; satellite x 0.06 to 0.23, rows 0.37 to 0.49 | **the nose** x 0.30 to 0.42, rows 0.36 to 0.51, collar portholes 0.47 to 0.50 | clouds x 0.49 to 0.84, rows 0.29 to 0.40; **planet** x 0.61 to 0.69, rows 0.42 to 0.51 |
| **+93** | clouds 0.12 to 0.32; satellite 0.31 to 0.44 | cone 0.27 to 0.46, capsule and portholes 0.44 to 0.51 | planet 0.39 to 0.51 |
| +86.3 | satellite 0.25 to 0.39 | capsule and cone 0.21 to 0.51 | planet 0.36 to 0.49 with its ring at 0.43 to 0.45 |

Behind: the ceiling (`back4` with stars, 0.33 to 0.42 at +100); the level I nebula left and right and `back1` behind the nose (0.42 to 0.51).

### 12.2 Level II (dirt to ring 160)

| stop | left | centre-left: the lead | right |
|---|---|---|---|
| **+75.3** | the wheel's top arc 0.44 to 0.51; satellite high (0.15 to 0.32) | collar 0.41 to 0.46, capsule and portholes 0.27 to 0.44, cone 0.10 to 0.35 | base's mast and domes 0.44 to 0.51; planet 0.31 to 0.45 |
| **+60** | **the wheel** x 0.06 to 0.26, rows 0.31 to 0.51 | **main stage** 0.29 to 0.51, **window 0.37 to 0.48**, capsule 0.13 to 0.34 | **base** x 0.63 to 0.76, rows 0.32 to 0.51; planet 0.24 to 0.38; R3 beside the animal (0.47 to 0.50); nebula 0.41 to 0.45; comet B above the animal |
| **+43.7** | the whole wheel 0.18 to 0.49 | main stage 0.13 to 0.51, window 0.21 to 0.34 | base 0.19 to 0.44, floating 12 over the dirt; planet 0.16 to 0.31 |

### 12.3 Level III (dirt to ring 160)

| stop | left | centre-left: the lead | right |
|---|---|---|---|
| **+32.7** | the wheel high (0.09 to 0.42) | collar 0.41 to 0.46, porthole ring 0.45 to 0.51, window 0.11 to 0.24 | Dish Field 0.43 to 0.51; base 0.10 to 0.38; far belt and necklace at the horizon |
| **+17** | L2 0.43 to 0.48; the wheel 0 to 0.33; comet A 0.40 to 0.47 | lower stage 0.28 to 0.51, fins x 0.16 to 0.51 from 0.34, porthole ring 0.30 to 0.37, collar 0.25 to 0.36 | **Dish Field** x 0.60 to 0.72, rows 0.30 to 0.47; base 0 to 0.29; far belt x 0.71 to 0.85, rows 0.37 to 0.44 |
| +1 | L1 0.36 to 0.46; L2 0.33 to 0.39 | the whole lower stage 0.12 to 0.51, fins from 0.19, vapour at the foot | Dish Field 0.18 to 0.37; R1 0.39 to 0.46; base to 0.20 |

### 12.4 The phone (844 x 390)

Rocket x 0.31 to 0.46, wheel 0.14 to 0.30, satellite 0.13 to 0.28, Dish Field 0.58 to 0.68, planet 0.59 to 0.66, base
0.61 to 0.71 (its right edge under the luck card only at +43.7, rows 0.19 to 0.28).

---

## 13. Light per level (R5)

Nine PointLights, shadows off, on the lead and the heroes, plus the landing's: **10 of 12**. Each bulb is
`Biome.light`'s 1-stud Neon cube made unseen (biome 7's `lamp()`).

| # | name | level | where | colour | range | brightness |
|---|---|---|---|---|---|---|
| 1 | NoseLight | I | rocket (0, +110, in 13): ring 69 | lightCool | 30 | 1.2 (was 1.6: critique minor 3, the bloom line) |
| 2 | CapsuleLight | I | rocket (0, +98, 14) | lightAqua | 22 | 1.0 |
| 3 | WindowLight | II | rocket (0, +70, 17) | lightAqua | 30 | 1.2 |
| 4 | RingLight | III | rocket (0, +37, 17) | lightAqua | 24 | 1.0 |
| 5 | VentLight | III | rocket (0, +5, **17**), the foot: bulb 64.5 to 65.5 (critique B2) | lightCool | 32 | 1.4 |
| 6 | HubLight | II | wheel (0, +66, 6) | lightAqua | 26 | 1.0 |
| 7 | BaseLight | II | base (-5, +70, 9) | lightAqua | 22 | 0.9 |
| 8 | DishLight | III | dish field (0, +39, 8) | lightCool | 20 | 0.8 |
| 9 | SatLight | I | satellite (0, +109, 4) | lightAqua | 16 | 0.8 |

NoseLight is the level I focal's lift (the hull's model value 0.77 plus the light). `B8.build` asserts lights <= 12,
emitters <= 30, and every bulb's centre 64.2 + 0.71 or more from the axis.

## 14. Level marks

1. **The rocket's collars** at +41.0 to +43.667 and +83.333 to +86.333: dark rings with aqua strips on a white tower.
2. **The Ring Station necklace** on the II/III line (the fall's ring).
3. **The backdrop's bands** step at +42.667 and +85.333 (`back3`, `back2`, `back1`), the nebula band sits on the I/II
   line's underside and the far belt on the II/III line's.
4. **The floor's aqua lip** at +0.4 (the pass).
5. `nextMarker.neon[8] = { "glowPart", 1 }`: biome 7's notch shows a cyan panel in its last 12 studs before Star Side
   opens (uncalibrated; question 6).

---

## 15. The kit and the groups

No floor kit (nothing stands on the floor but the rocket, the craters and three spots). `ReplicatedStorage.WorldKit.
StarSide` holds the asteroid shapes used more than once, as round rows (ConfigB07's format), each pivoted at its bottom
centre:

| model | tiers (rows) |
|---|---|
| RockSmall | `second` 8 x 2 x 8, `cliff` 12 x 4 x 10, `rockLit` 10 x 2 x 10 (8 tall) |
| RockMid | `second` 10 x 3 x 10, `cliff` 16 x 4 x 14, `rockLit` 14 x 2 x 12 (9 tall) |

Built studded in the kit. `Biome.groups` is not used (it places on terraces); `asteroids()` places each with `Art.place`
at its angle, ring and bottom height, with a seeded yaw, then sets `Afloat` on the clone's parts. The heroes' rocks are
built in their own code.

## 16. The backdrop

Three bands on ring 160, top first: `{ 104 / 3, "back1" }`, `{ 128 / 3, "back2" }`, `{ 128 / 3 - 0.4, "back3" }`. No tile
on space. Paint on it (Props, every piece `fits()` / `fitsSpan()`, one model per side `Space_<side>` with
`LF_AllowFloat` and `LF_AllowBury`), sides 135 to 255 (9 sides):

| paint | heights | proud | colour | count |
|---|---|---|---|---|
| stars (critique M6) | seeded (`seed + side`), 21 per side (8 in `back1`, 7 in `back2`, 6 in `back3`): 40% 2 x 2, 40% 3 x 3, 20% a cross (5 x 1.2 and 1.2 x 5) | 0.3 | starNeon (one in five aquaNeon) | about 230 |
| **level I nebula** (ruling 3, critique M1) | **+92 to +116**, sides 135, 150, 165 (along -20.56 to -4 only), 210, 225, 240, 255: a base 40 x 14 (+96 to +110), three seeded `nebulaLit` bumps 8 to 14 wide x 3 to 6 tall over and under it, two `nebulaGlow` cores 6 to 12 x 2 to 3 inside it | 0.2 / 0.35 / 0.4 | nebula, nebulaLit, nebulaGlow | 42 |
| nebula band | **+75.333 to +85.333**: a base strip 40 x 6, two or three `nebulaLit` bumps 8 to 14 wide, 2 to 4 tall, seeded | 0.2 / 0.35 | nebula, nebulaLit | 36 |
| dust strips (critique M6) | three per side in +5 to +30 and three in +48 to +72: 20 to 30 x 1.5, turned 8 to 14 degrees | 0.15 | back4, back5 | 54 |
| far asteroid belt | **+32.667 to +42.667**: five rock silhouettes per side, 4 to 10 wide, two stepped blocks each | 0.2 / 0.35 | second, cliff | 90 |
| the planet | 7.5 | 0.45 to 0.6 | | 14 |
| comets A and B | 9 | 0.3 to 0.5 | | 14 |

**Depth order** (no two overlapping pieces share a front plane): dust 0.15, nebula and belt bases 0.2, stars 0.3,
nebula bumps and belt tops 0.35, nebula cores 0.4, planet disc 0.45, its bands 0.5, its shade 0.55, its ring 0.6;
comets 0.3 to 0.5 on sides with no planet. **Every seeded piece** draws its centre's along in +-(20.56 - its half
extent), the turned dust strips with their turned extent (critique B5). The planet's bottom (+90) is 3.7 over the
deepest level I stop.

---

## 17. Particles (23 emitters, R5)

Built-in textures only (`smoke_main`, `sparkles_main`). Every end size 0.8 or more. Rising particles are asserted to end
by +116 (`smokeClear` 4).

| set | count | host | spec |
|---|---|---|---|
`emit()` checks the rise of every emitter whose direction is Top or whose spread is over 90 (critique B1): each spec
below states both, and every host over +100 emits Front or Bottom with a spread of 60 or less.

| set | count | host | spec |
|---|---|---|---|
| star twinkle | 6 | ring 157 at 150, 165, 195, 225, 240, 255, heights +20, +60, +96 by turns | sparkle, Front, spread 180, speed 0, lifetime 1 to 2, size 1.2 to 0.8, starNeon to aquaNeon, emission 1 (rise +96.6) |
| vapour | 3 | before the fins' feet and the -45 flat (6.1) | smoke, Top, spread 20, speed 1.5 to 2.5, lifetime 3 to 4 (ends +18 and +30), size 4 to 7, **lightAqua to cloud, emission 0.3** (critique minor 2) |
| cloud-edge sparkle | 3 | under the banks at 154, 218, 244, +115 | sparkle, **Bottom, spread 60**, speed 1 to 2, aquaNeon |
| nose glint | 1 | before the 12 step's pit face, **+113, in 7** | sparkle, **Front, spread 60**, rate 1 |
| window glint | 1 | before the window, +70 | sparkle, Front, spread 60, rate 1 |
| hub glint | 1 | before the hub | sparkle, Front, spread 60, rate 1 |
| dish signal | 1 | before the big dish's feed | sparkle, Front, spread 20, speed 2, aquaNeon |
| satellite blink | 1 | before the blinker, +116.5 | sparkle, **Front, spread 60**, rate 0.5 |
| mast blink | 1 | the base's mast lamp, +85.5 | sparkle, Front, spread 60, rate 0.5 |
| comet dust | 2 | behind each comet head, 1 proud | sparkle, Front, spread 180, speed 0.3 to 0.6 (rise from +98 to +99.6) |
| rock dust | 3 | beside L2, R3 and the Dish Field | sparkle, Front, spread 180, speed 0.2 to 0.4, rockLit to station |

## 18. The ambience preset ("StarSide", from the vault's "Readable night")

Every key given, so nothing is inherited from Upside Outback. The vault recipe's own Ambient (60, 70, 110) would crush
every vertical face under the underground rule (vertical faces see only Ambient), so it is lifted as Glow Circuit's
was.

| key | value | why |
|---|---|---|
| ClockTime, GeographicLatitude, GlobalShadows | 12, 23.5, false | the underground rule |
| Brightness | 0.5 | dark after Upside Outback's 1.0, over Glow Circuit's 0.35 so the rock's tops read |
| Ambient = OutdoorAmbient | (178, 186, 226) | cool night that still reads: the hull 0.77, the rock 0.36, space 0.13 to 0.21 (V) |
| ColorShift_Top | (170, 190, 255) | cool starlight on tops (rock tops 0.42 to 0.53) |
| ColorShift_Bottom | (40, 90, 100) | a faint aqua under-light: the clouds' undersides lift to 0.64 with an aqua cast ("an aqua glow at their edge"); the space ceiling stays 0.17 |
| EnvironmentDiffuseScale, EnvironmentSpecularScale, ExposureCompensation | 0, 0, 0 | the Neon chart's condition |
| Atmosphere | Density 0.06, Offset 0, Color (40, 52, 110), Decay (16, 20, 52), Glare 0, Haze 0 | clear air (the bible), inside lesson 5 |
| grade | Brightness 0, Contrast 0.15, Saturation 0.2, TintColor (236, 242, 255) | inside the family |
| Bloom | Intensity 0.9, Size 24, Threshold 1.0 | the Neon (stars, aqua lights) blooms; the hull's lit top (about 0.7 linear) does not |

Tuning order at the first capture: the Neon swatch row (5.6); Ambient (the hull near 0.77 measured, space not under
0.10); the threshold (stars bloom, the hull does not); Brightness last.

---

## 19. Streaming

`ModelStreamingMode = Atomic` for `LaunchRocket`, `WheelStation` and `AsteroidBase` (`atomic` is a set by name). The
rocket must arrive whole on a fast fall; the necklace is small parts and may stream in by pieces.

## 20. The budget (calculated estimate)

| part of the biome | parts |
|---|---|
| shell (BiomeBuild): slab 76, trim 117, floor lip and top about 150, backdrop 3 bands about 72, landing 22 | about 440 |
| rocket: lower 4, band 4, hatch 2, portholes 12, fins 4, back fin 1, collars 16, main 4, window 8, bands 8, capsule 4, portholes 12, window collar 4 and its portholes 12 and band 4, cone 16, tip 8 | 123 |
| Wheel Station 34, Asteroid Base 34, Dish Field 36, satellite 10 | 114 |
| asteroids 9 x 3 | 27 |
| Ring Station necklace: 10 x 3, 8 cables | 38 |
| ceiling: clouds 6 x 3, stars 120 | 138 |
| backdrop paint: stars 230, level I nebula 42, nebula band 36, dust 54, far belt 90, planet 14, comets 14 | 480 |
| floor craters 16, tether 12 | 28 |
| light bulbs 9, emitter hosts 20, spot pads 9 | 38 |
| **total** | **about 1,430 parts** |

Biomes 6 and 7 ran up to 25% over their estimates: expect up to about 1,800 (under biome 6's 2,217). About 1,900
instances (textures on the floor and trim, emitters, lights). Lights 10 (cap 12), emitters 23 (cap 30), 9 AnimalSpots
(8 to 12).

---

## 21. Config and splices

### 21.1 `gen/ConfigB08.luau`: the keys

- Identity and shell: `index = 8`, `key = "StarSide"`, `name = "Star Side"`, `folder = "B08_StarSide"`, `seed = 808`,
  `strongTile = true`, `ceilingTile = false`, `terraces = { { floor = 0.4, inner = 64, outer = 160 } }`,
  `capTop = "cliff"`, `capTopTile = { 1 }`, `capLip = 2`, `capLipColor = "aquaNeon"`, `capLipNeon = true`,
  `backdrop = { ring = 160, bands = { { 104 / 3, "back1" }, { 128 / 3, "back2" }, { 128 / 3 - 0.4, "back3" } } }`,
  `trim = { { 2, "ceiling" }, { 4, "cliff", tile = true }, { 2, "second" } }`, `nameSides = { 6, 12, 18 }`,
  `wallMargin = 0.5`.
- The Drop: `drop = { stops = { { 1, 128 / 3 - 10 }, { 128 / 3 + 1, 256 / 3 - 10 }, { 256 / 3 + 1, 100 } },
  reach = { 160, 160, 160 }, thin = 6, wallGap = 3, walls = { { 160, 0.4, 128 / 3 }, { 160, 128 / 3, 256 / 3 },
  { 160, 256 / 3, 120 } }, capFace = {}, edges = { { 1, 32.7 }, { 43.7, 75.3 }, { 86.3, 100 } }, flat = 0.6,
  minStep = 0.3, wallStuds = 8, roundTilt = 20, afloat = true }`; `hangFloor = 101`, `hangThin = 110`, `clear = 2`,
  `smokeClear = 4`, `bulbClear = 64.2`, `finReach = 38`.
- `colors` (5.3, 5.4), `atomic = { LaunchRocket = true, WheelStation = true, AsteroidBase = true }`,
  `heroesOnly = false`, `limits = { lights = 12, emitters = 30 }`.
- Pieces: `lead = { angle = 180, ring = 82, lower, band, hatch, portRing, fins = { width, thick, top, foot, backFin },
  finEdge, collars = { { 41.0, 128 / 3 }, { 256 / 3 - 2, 256 / 3 + 1 } }, collarAcross = 34, collarStrip, main, window,
  bands, capsule, portholes, cone = { { 28, 101, 104 }, ... }, coneFin = 3, tip, vapour, lights }`; `wheel`, `base`,
  `dishField`, `satellite`, `planet`.
- Floor and air: `craters`, `asteroids = { kit = ..., list = { { name, angle, ring, bottom, kit, spot } } }`,
  `ringStation`, `spot = { size = Vector3.new(3, 0.3, 3), color = "pop" }`, `floorSpots`, `kit`.
- Ceiling: `clouds = { angles, tiers, edge }`, `ceilingStars = { count, rings, from, to }`.
- Backdrop: `space = { sides, stars = { perBand = { 8, 7, 6 }, ... }, nebulaI, nebulaII, dust, farBelt }`, `comets`,
  `tether`.
- Effects: `texture`, `host`, `effects`, `particles`.

### 21.2 The colour keys BiomeBuild reads

`ceiling`, `plate`, `plateText`, `recess` (unused, safe), `aquaNeon` (via `capLipColor`), `cliff` (via `capTop` and trim
stripe 2), `second` (trim stripe 3), `back1` to `back3` (bands), and from the palette through `Biome.colors`: `glowNeon`
(the landing's strip and lamp), `pop`, `cap`, `digBase` (the dig volume). Every trim and band key is asserted by
BiomeBuild; `look()` asserts every other.

### 21.3 The splices (for the world session; stage 2 writes them as exact old and new text in `research/phase3/impl/`)

1. **`gen/WorldConfig.luau`:** `[8] = { "glowPart", 1 }` in `Shared.nextMarker.neon` (and its comment);
   `Config.BuiltBiomes = 8`; a BIOME 8 banner and `Config.B08 = require(script.Parent.ConfigB08)` after `Config.B07`.
   With `BuiltBiomes = 8` SharedBuild moves the bottom cap under biome 8 (top -1040, Cheddar Moon's cool-white cracks),
   starts biome 7's notch back 12 over its band bottom with Star Side's marker, and the rail, ruler and checks reach
   biome 8. Cheddar Moon has no `neon[9]`, so biome 8's notch has no marker and its notch back runs to its bottom.
2. **`gen/Dev.luau` `MODULES` and `gen/_load.luau`'s list:** `ConfigB08` after `ConfigB07`, `Biome08` after `Biome07`.
3. **`gen/BiomeAmbience.luau`:** `"StarSide"` appended to `Ambience.order` (order[9]); the preset after UpsideOutback
   (record `research/phase3/impl/b08_ambience.luau`).
4. **No BiomeBuild edit:** one terrace builds with the code as it is (2.1).
5. BiomeZones and BiomeRevealData come from `Ambience.order` and `BuiltBiomes`; `B08.lead.angle` 180 feeds the reveal.
6. `DropShots` and `FloorEdges` unchanged (`DropShots` is not in `Dev.MODULES`).

---

## 22. The generator (`gen/Biome08.luau`)

### 22.1 Outline

1. Helpers copied from Biome07: `look` (Neon for `aquaNeon`, `starNeon`), `flag`, `span`, `octagon`, `disc`, `flatOf`,
   `bar`, `mark`, `atomic`, `sideOf`, `fits`, `fitsSpan`, `emit`, `host`, `lamp`, `spot` (reading `B.spot`). New:
   `studs(p)` (Plastic, `SurfaceType.Studs` on all six faces), `plate(parent, name, a, b, thick, wide, axis, look)` (the
   fins), `tiers(parent, frame, rows, studded)` (stacked boxes for rocks and domes), `afloat(m)` (`Afloat` on the model
   and every part, `LF_AllowFloat`), `draw(rng, half)` (a seeded along that keeps a piece inside its side).
2. `B8.build(cfg)`: the shell and the landing (BiomeBuild); folders Heroes, Props, Flow, Floating, Markers, Lights;
   `rocket`, `wheel`, `base`, `dishField` always; unless `heroesOnly`: `satellite`, `clouds`, `ceilingStars`, `space`
   (bands' paint: stars, nebula, far belt, planet, comets), `asteroids`, `ringStation`, `floor` (craters, tether, floor
   spots), `air` (emitters). Then `LF_AllowFloat` and `LF_AllowOverlap` on every bulb, the light and emitter asserts,
   `Biome.markers`.
3. Asserts: colour keys; spans, octagons and discs have size; every backdrop piece fits its side; the collars, the
   necklace and the crater tops in their rule 1 windows; the cone's lowest point at `hangFloor` or higher and its steps
   under +110 6 or more across; the satellite's thin parts at +110 or higher; every thin part (feeds, stands, the mast
   tip, cables) inside a no-stop band; the nebula band and the far belt inside theirs; rising particles end by +116;
   lights <= 12, emitters <= 30; no part's nearest point inside ring 64.

### 22.2 The hard parts

- **Fins:** `plate(m, "Fin", a, b, 6, 12, frame.LookVector * -1, look)`: X on the in-axis (size 6), Y from a to b, Z = X
  x Y (size 12); a and b the world points of (along +-10, +38) and (along +-32, +2). For the east fin (along -) Z points
  toward the body, so the outer edge strip sits at Z = -s x (12 / 2 - 0.75) with s the side's sign; it is 1.5 x 42.19 on
  the pit face (X = 3.2). The back fin uses the along axis as X.
- **The wheel:** each part placed by `wf * CFrame.Angles(0, 0, rad(a)) * CFrame.new(r, 0, 0)` with `wf` the wheel's frame
  (the hero frame moved to (0, 66, 0)); the hub disc by `disc()` then turned 22.5 degrees about Z.
- **The planet's disc:** seven strips; the strip at height h has half-width `round(sqrt(15^2 - h^2))` to the 2-stud grid,
  each through `fitsSpan()`; the ring a box turned 12 degrees about the wall's normal, its corner checked against the
  half side.
- **Seeded paint:** `Random.new(seed + side)`; each piece's along drawn in +-(20.56 - half), its height in its band
  (stars in their band less their half size); depth by the order of 16, so overlaps between pieces never share a plane.
- **The rocket's top and the bulbs:** asserted (`ceiling - clear`, `bulbClear`).

### 22.3 `B8.cutRisks(root, cfg)` (dev; changes nothing)

`B7.cutRisks` with three changes: `B.drop` from `cfg.B08`; no cap face (`capFace` empty); a part with `Afloat` skips rule
2 when `drop.afloat` is true (ruling 1), and the cut rule still runs on it. Attributes read: `CutOK`, `EdgeOK`, `Hung`,
`Across`, `Round`, `Foliage`, `Afloat`. **Acceptance: an empty list.** `B8.build` runs its cut-rule half on Heroes,
Props and Flow and asserts it empty (critique B3's "assert across >= thin").

---

## 23. Checks and acceptance

1. `Dev.run("biome", 8)` builds with no assert.
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 prop overlaps (every cloud part `Foliage`; the cables and
   craters `LF_AllowOverlap`; the ceiling stars 0.3 thick count as thin), markers (BiomeNameplate 5, ElevatorStop 1,
   BiomeLanding 1), **9 AnimalSpots**, the audit (float, bury, pivots); self-test 8 of 8.
3. `budgetReport`: lights 10, emitters 23.
4. `B8.cutRisks` empty.
5. FloorEdges "B08: L1 clear; L2 clear; L3 clear".
6. **A Neon swatch row first** (`aquaNeon`, `starNeon`, `glowNeon`, `oreNeon`, and the hull and cone under NoseLight:
   critique minor 3) under the preset, and one +100 capture whose slot mean is compared with the crust's; retune
   `aquaNeon` if it renders cyan-white, NoseLight if the cone's steps bloom together.
7. Captures with DropShots (tilt 15, side 5, the 4-stud stand-in, HUD zones drawn): the fall to +17, the pass, the stops
   +100, +93, +75.3, +60, +43.7, +32.7, +17, +1. Compare with V.1 and 12; check the hull reads 0.70 or more and space
   0.10 or more in the captures.
8. The evidence names as fixed: the crust (Upside Outback's brown), the dirt, the stand-in, the HUD bands, the bottom
   cap's cracks in the pass.
9. One council, at most one fix round (brief v4).

## 24. What changed against the bible

1. **The floor** is the Launch Rock (the biggest asteroid's top) at +0.4 (the bible: it floats low, about +10, carrying
   the rocket on a gantry). The rocket stands on it; no gantry (ruling 7).
2. **The rocket** at ring 82, 0 to +118, in three stages split on the level lines.
3. **The Ring Station** is a broken necklace of thin modules on the II/III line (the bible: a ring of modules at +60,
   rings 120 to 150), because a ring at a constant height inside a level is exactly the band rule 2 forbids.
4. **The belts:** the near belt keeps its asteroids (+8 to +36); the high belt is the satellite and the planet; the far
   belt is paint in +32.7 to +42.7.
5. **The ceiling** is deep navy (`back4`) with stars; the far side's clouds are six banks near the pit edge with aqua
   edges (the bible: the ceiling is the clouds' undersides thinning to aqua with dark space beyond).
6. **The nebula** is teal only (no violet: Sudsy Springs' accent and Void Isles' sky), in two bands: level I's (+92 to
   +116) and level II's (+75.3 to +85.3).
7. **Heroes:** the Wheel Station is a round wheel of 8 modules (the bible: square), so every part can be Round; the
   Dish Field's dishes live in +33 to +44 (the cut rule).
8. **The tether** is in the fall's arc only (120), not in the stop frames.
9. **Animal spots:** 9, on the floor (3), the base, the Dish Field and four asteroids.

## 25. What I am least sure of

1. **The value model** is linear and ignores the grade and bloom; a dark biome has more room for error than biome 7.
   The hull must render at 0.70 or more and space at 0.10 or more in the first capture, or Ambient moves.
2. **`aquaNeon`** is a calculated step, not measured.
3. **The planet as flat paint** may read flat; it is 0.6 deep at most. Anything deeper on ring 160 stops being paint
   under rule 2, so a fix round would need `Afloat` for it or keep it flat and lean on value (its shadow crescent).
4. **The fins' look** as two leaning slabs: Round passes rule 2; whether they read as "big flared fins" from a level
   camera is judged on the capture.

## 26. Open questions for the world session

v001's eight are answered (0.2). Left:
1. **The Neon colours and the slot's value** are calculated, not measured: the swatch row and one +100 capture decide
   `aquaNeon`, NoseLight and Ambient (23.6).
2. **Not run:** no Luau compiler here; the first `Dev.run("biome", 8)` is the compile check (the code's status line).

## 27. The critique's 21 items and what v002 did

| # | item | v002 | where |
|---|---|---|---|
| B1 | Two glint hosts over +116 assert in `emit()` | Every host over +100 emits Front or Bottom with spread 60 or less; the nose glint at +113 on the cone's face; every spread stated | 17 |
| B2 | VentLight's bulb in the dig cylinder | In 17 (bulb 64.5 to 65.5); every bulb asserted 64.2 or more | 3.7, 13 |
| B3 | Thin spokes, dome tops and tubes | Spokes 6.5 long; dome steps 12, 8, 6 / 8, 6 / 6; tubes 6 or more long; the build asserts the cut rule | 3.5, 3.6, 7.1, 7.2, 22.3 |
| B4 | Cloud banks overlap | `Foliage` on every cloud part | 3.4, 10 |
| B5 | Seeded paint crosses corners | Every centre drawn in +-(20.56 - half); comet extents in the config, asserted | 3.7, 9, 16 |
| M1 | Level I darkest in its frame | Ceiling `back4` with 120 3- and 4-stud stars; the level I nebula (+92 to +116) on both sides; black kept only behind the nose | V, 10, 16 |
| M2 | No rocket cue at +100 | A 24-wide windowed collar (+101 to +107) with three portholes and a dark band under the cone; capsule and nose 24 wide | 6.3, V.1 |
| M3 | Tip over the 2-stud margin | Tip ends +118; asserted | 3.4, 6.3 |
| M4 | Fins built the wrong way | `plate()`: (6, 42.19, 12), X on the in-axis; centre line from along 10; corners recomputed | 3.5, 6.1, 22.2 |
| M5 | The fallback fails the cut rule | Moot (ruling 1); the tilt is gone | 3.6 |
| M6 | Plain navy walls | 21 stars per side, 2 and 3 studs and crosses; dust strips at +5 to +30 and +48 to +72 | 16 |
| m1 | `spot()` reads `B.alcove` | Reads `B.spot` | 8.4 |
| m2 | Vapour unlit, too high, veils the porthole | lightAqua to cloud, emission 0.3, lifetime 3 to 4; the hatch host on the -45 flat | 6.1, 17 |
| m3 | The hull renders blue; NoseLight may bloom | NoseLight 1.2; the hull and cone in the swatch row | 13, 23.6 |
| m4 | L1 near the east fin | L1 to 150 r96 (48 from the axis); keep-out asserted | 4, 8.2 |
| m5 | Asteroids in Floating fail hangFloor | In Props | 8.2 |
| m6 | Craters under the fins | Moved to 150 r116, 215 r112 and others | 8.1 |
| m7 | R-B8-2 bends rule 1 too | Ruling 2 named for both | 3.4 |
| m8 | Round tip and lamp balls | Tip octagons 4 and 2; no ball left | 6.3 |
| m9 | Cloud aqua edge too thin | 1.4 tall | 10 |
| m10 | Numbers | Cone at +75.3 row 0.14; L2 to 160 r132 (clear of the fin); dust emitters 3; porthole ring three flats; comet B to side 195; R3 to 217 r138; `TintColor` | 4, 6.1, 8.2, 9, 18 |
