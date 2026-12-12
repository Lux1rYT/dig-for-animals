# Biome 8, Star Side: build spec v001

- **Date:** 2026-12-08. Stage 1 of CP3b for biome 8 (brief `impl/CP3B_BRIEF.md`, v5 and v4 win). An independent critic
  reads this next; stage 2 revises it and writes the code.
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
| **I** (+86.3 to +100, frame +86 to +120) | the space band `back1` **0.13** and the ceiling's space (`back2` underside) **0.17**, with white Neon stars | the rocket's white hull **0.77** (NoseLight on it) and its aqua Neon tip | **the rocket's nose cone and capsule** (x 0.29 to 0.44): a stepped white cone, aqua tip, aqua porthole ring | **0.64** against black |
| **II** (+43.7 to +75.3, frame +44 to +120) | the space band `back2` **0.16**, the ceiling at the top | the main stage's hull **0.77** and its big aqua Neon window | **the rocket's main stage with the round window** (x 0.27 to 0.45) | **0.61** |
| **III** (+1 to +32.7, frame +1 to about +100) | the space band `back3` **0.21** | the lower stage's hull **0.77**, the aqua fins **0.59** (saturated), the aqua porthole ring and the vapour | **the rocket's lower stage, its two flared fins and the vapour at its foot** (x 0.16 to 0.51) | **0.56** (0.45 against the dirt at the fins' feet) |

- **Held in between, one step under the focal at every level** (so no second white thing competes): the Wheel Station's
  modules 0.62 with dark solar paint 0.36, the Asteroid Base's domes 0.56 on rock 0.36, the Dish Field's dishes 0.57 on
  rock, the planet 0.36 to 0.63, the cloud undersides 0.54 to 0.64, the nebula 0.35 to 0.41, the satellite 0.62 body and
  0.36 wings, asteroids 0.30 to 0.53. Only the rocket's hull is white.
- **The horizon:** the dirt (0.32) meets a darker space band at every level: steps 0.19 (I), 0.16 (II), 0.11 (III). The
  mid-value backdrop paint that could sit on a horizon (the nebula band, the far asteroid belt) lies only in the heights
  where no stop falls (+75.3 to +85.3 and +32.7 to +42.7), so it is never cut by the dirt line.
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
| **+100** | nose cone (+101 to +119.5), aqua tip at row 0.35 | 0.29 to 0.43 | 0.34 to 0.51 | ceiling space (rows 0.33 to 0.42) and the `back1` band with stars (0.42 to 0.51) |
| **+93** | nose cone and capsule, portholes (+95.5 to +100.5) | 0.29 to 0.44 | 0.27 to 0.51 (portholes 0.45 to 0.50) | ceiling and `back1` |
| +86.3 | capsule, cone, portholes | 0.29 to 0.44 | 0.21 to 0.51 (portholes 0.39 to 0.44) | ceiling and `back1` |
| **+75.3** | the I/II collar (0.41 to 0.46), capsule with its portholes (0.28 to 0.34), cone to 0.10 | 0.26 to 0.46 | 0.10 to 0.51 | `back1`, the ceiling, cloud fringe at the top |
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
  side's sky, a thin lit fringe, not the ceiling's colour;
- a satellite with two dark solar wings and a blinking aqua lamp (x 0.06 to 0.23, rows 0.37 to 0.49);
- **the rocket's white stepped nose with its aqua tip** (x 0.29 to 0.43, rows 0.34 to 0.51), the frame's one light mass;
- black space overhead (the ceiling, star-specked) and behind (`back1` with stars);
- **a ringed planet rising from the horizon** on the right (x 0.61 to 0.69, rows 0.42 to 0.51) under four more cloud
  banks (x 0.49 to 0.84, rows 0.29 to 0.40).

Rocket, stars, satellite and a ringed planet: four signs that read "space" without anything from levels II and III.
Nothing in level I is a tan or warm surface; the brown crust above is the only warm field and the white nose stands
against black right under it.

---

## 0. Decisions on one screen

1. **No terraces and no cliffs, as the bible says.** One floor at the band's bottom (+0.4), **the Launch Rock**: the top
   of the biggest asteroid (strong tile, craters, an aqua Neon lip at the pit edge), seen only in the pass. Space on ring
   160 from +0.4 to the ceiling. The dirt of all three levels runs out to the backdrop.
2. **The lead, the Launch Rocket at 180, ring 82, in three stages, one per level, its joints on the level lines.** Lower
   stage with two flared aqua fins (III); the II/III collar; main stage with a round aqua window (II); the I/II collar;
   capsule with portholes and a stepped nose cone to +119.5 (I). 32 across (capsule 28), white.
3. **Heroes, one column each side:** left the satellite (I, hung), the **Wheel Station** (II, 158); right the **ringed
   planet** (I/II, on the backdrop at 225), the **Asteroid Base** (II, 232), the **Dish Field** (III, 228). Small
   asteroids fill level III; a broken **Ring Station necklace** marks the II/III line.
4. **Ceiling:** space (the palette's `back2`) with stars; six studded cloud banks hang near the pit edge at 142 to 154 and
   206 to 244, each with an aqua Neon edge. No clouds from 160 to 200, where the nose points.
5. **Backdrop:** three space bands aligned to the levels (`back1`, `back2`, `back3`), Neon stars, the planet, a teal
   nebula band in +75.3 to +85.3 and a far asteroid belt in +32.7 to +42.7 (heights no stop reaches), two comets.
6. **Rules:** the cut rule, rule 1 and rule 2 as biomes 6 and 7, with their rulings (Round, Foliage, Hung). **One new
   ruling is asked (R-B8-1, `Afloat`):** bodies floating in open air are exempt from rule 2 like Foliage; the cut rule
   still holds. A fallback that passes without it is in 3.6.
7. **Organic shapes** (asteroids, clouds, domes' rock) are level studded Plastic boxes (v5 point 8). Machines (the rocket,
   the station, dishes) are SmoothPlastic stepped boxes and octagons. No smooth balls except lamps and the nose tip.
8. **Light:** 9 PointLights (5 on the rocket, 4 on heroes) plus the landing's: 10 of 12. **23 emitters** of 30.
9. **Palette:** BiomePalette[8] as generated (accent `#00F5E4`, glow `#33E8FF`); one accent family (aqua); one Neon
   aqua a step deeper than the accent, measured on a swatch row before the first capture.
10. **Budget (calculated estimate):** about 1,150 parts (shell 440, dressing 710), expect up to about 1,450; about 1,500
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

### 0.2 Asked of the world session (details in 26)

| # | ask | here |
|---|---|---|
| R-B8-1 | `Afloat`: asteroids and the bases on them, floating in open air, exempt from rule 2 as Foliage | 3.6 |
| R-B8-2 | The nose cone above +101 is `Hung`, as biome 7's stock tank and globe | 3.4, 6.3 |
| R-B8-3 | The ceiling in the palette's `back2` (luminance 0.007), a palette role like the backdrop bands | 5.3 |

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
| capsule | +86.0 (in the collar), +101.5 (in the cone's first step, same 28 width) | `EdgeOK` |
| nose cone steps | +101 to +118, tip ball +118 to +119.5 | `Hung` (R-B8-2) |
| fins | tilted 29 degrees | `Round` |
| portholes, window, bands, fin edge strips | flat strips 0.2 to 0.6 proud | `CutOK` |
| Wheel Station | every module, spoke and hub turned 22.5 + 45k degrees | `Round` |
| necklace modules and cables | +40.7 to +43.667, cables +41.7 to +42.7 | window |
| asteroids, the base, the Dish Field | many | `Afloat` (R-B8-1), else the fallback of 3.6 |
| backdrop paint | on ring 160, 0.2 to 0.6 proud | flat paint |
| crater paint | top +0.6 | window |
| satellite, clouds | +103 and up | hung (Floating folder) |

`B8.cutRisks` lists every breach as "<part> has an edge at +h over level N's stops, p proud". Acceptance: an empty list.

### 3.4 Hung pieces (R3, and R-B8-2)

Every part in Floating (the satellite, the six cloud banks, the ceiling's star paint) and every part with `Hung = true`
(the nose cone's six steps and the tip) ends at **+101** or higher; under **+110** it is 6 or more across, a ball or
`CutOK`. The lowest: the cone's first step +101 (28 across), the satellite's body +103 (6 across), the clouds' lower
tier +116. Thin parts (the satellite's wings and dish, 1 thick) start at +110.

**R-B8-2:** the nose cone is part of a standing tower, not hung from anything, but it lies wholly in +101 to +119.5, above
every stop; biome 7 marked its stock tank and globe `Hung` on the same grounds (part of the lead, above +101). Without the
ruling the cone's steps must start at +108 (rule 1's top window): a blunt 11-stud nose from 28 across, which reads less
as a rocket at level I. The clouds also carry `Foliage` (studded, open air) so their tiers may touch.

### 3.5 Round parts (biome 7's ruling)

- **Fins:** each a slab 6 thick (toward the pit) and 12 wide, its centre line from (along +-12, +38) inside the body to
  (along +-32, +2), so its long axis leans 29.5 degrees from vertical: every face 29.5 degrees or more off level.
  `across` is 6 (the thickness), so the cut rule holds. The fin's lowest corner is at -1.1, inside the floor's cap.
- **The Wheel Station:** 8 modules at 22.5 + 45k degrees round its hub, 4 spokes at 22.5 + 90k, the hub an octagon disc
  turned 22.5 degrees: no face of any part within 22.5 degrees of level.
- `B8.cutRisks` reads `Round` and `levelTilt` exactly as `B7.cutRisks` (`drop.roundTilt` 20).

### 3.6 Floating bodies (R-B8-1, asked)

**The ask:** a model marked `Afloat` (a body floating in open air: the asteroids, the Asteroid Base and the Dish Field
with everything on them) skips rule 2, as Foliage does; the cut rule still holds (every slice 6 or more across or
`CutOK`; thin parts only in the no-stop heights).

**Why:** rule 2 stops a ledge, sill or terrace edge from reading as the dirt's edge. A rock floating in open space is
none of these; Star Side's identity is that things float, and every floating body inside the reach has a top and a
bottom somewhere in a level's band. Biome 7's crown got the same exemption for the same reason. At a stop where the dirt
crosses an asteroid it reads as a rock rising from the ground (the brief: "a heap emerging from the ground reads"); every
asteroid is 8 or more across, so none reads as a curb.

**What it covers (calculated):** 9 asteroids, the base's asteroid and domes, the Dish Field's rock and dish stands.

**Fallback if refused** (one config key, `drop.afloatTilt`, 0 with the ruling, 25 without): each `Afloat` model is
turned 25 degrees about its frame's along axis and its parts marked `Round` (every face 25 degrees off level), so all
pass biome 7's Round ruling as built. The asteroids then tumble (natural in space); the base's domes and the dishes tilt
with their rocks. Positions and frames stay the same within 0.02.

### 3.7 Rules for the builder

1. Sizes on the 2-stud grid from the floor or the ceiling; the level lines are a third off it.
2. SmoothPlastic for machines, Plastic with `SurfaceType.Studs` on every face for asteroids, rock and clouds (a helper
   `studs(p)`), Neon for glows. Transparency 0 or 1 everywhere (no see-through part: the vapour is particles).
3. Every colour a key of `B08.colors` with a comment, or the palette.
4. Anchored; CanCollide, CanTouch, CanQuery and CastShadow off on all dressing (Kit's defaults).
5. Nothing inside ring 64 (the rocket's collars reach ring 65.0, its lights 65.5); the notch at north and the landing's
   column (345 to 15 inside ring 90) clear.
6. Every backdrop piece calls `fits()` or `fitsSpan()` on ring 160 (half side 21.06, `wallMargin` 0.5: 20.56).
7. Every model pivots at its lowest point (`Art.pivotBottom`), hung ones included. Floating and `Afloat` models carry
   `LF_AllowFloat`; backdrop paint models `LF_AllowFloat` and `LF_AllowBury`; the necklace's cables and the crater paint
   `LF_AllowOverlap`.

---

## 4. The places and the angle plan

Angles from the axis, 0 north, clockwise. Seen arc 147 to 243; the animal hides 194 to 212.

| angle | ring | heights | levels | piece |
|---|---|---|---|---|
| 180 | 82 (axis) | 0 to +119.5 | I, II, III | **Launch Rocket**: body rings 66 to 98, collars to 65, fins along +-37 at the foot (155 to 205) |
| 156 | 108 | +103 to +116 | I | satellite (hung) |
| 158 | 118 | +47.5 to +84.5 | II | **Wheel Station** (37 across, 6 deep, rings 115 to 121) |
| 225 | 160 | +90 to +120 | I, II | **the ringed planet** (backdrop paint) |
| 232 | 106 | +56 to +85 | II | **Asteroid Base** (28 x 24 rock, three domes, a mast) |
| 228 | 98 | +24 to +43.6 | III | **Dish Field** (26 x 20 rock, five dishes) |
| 152, 166, 242, 214 | 94, 126, 118, 132 | see 8.2 | III, II | asteroids L1, L2, R1, R3 |
| 20, 130, 255, 115, 270 | 100 to 130 | see 8.2 | fall | asteroids N1, S1 to S4 (outside the stop arc) |
| every 30 from 15, not 195, 285 | 136 | +40.7 to +43.667 | III, fall | Ring Station necklace, 10 modules |
| 142, 154, 206, 218, 230, 244 | 66 to 86 | +116 to +120 | I, II top | cloud banks (hung) |
| 135 to 255 | 160 | +75.333 to +85.333 | II, III | nebula band |
| 135 to 255 | 160 | +32.667 to +42.667 | III | far asteroid belt |
| 150 / 210 | 160 | +20 to +34 / +90 to +104 | III / II | comets A / B |
| 120 | 160 | +0.4 to +120 | fall | tether (out of the stop arc) |

Keep-outs (calculated): the satellite (rings 105 to 111) is outside the clouds (66 to 86); the wheel (115 to 121) is
beside the necklace (132 to 140) and over L2 (+22 to +30); the base (rings 94 to 118) is above the Dish Field (rings
88 to 108) with 12 studs between them (+43.6 to +56); R1 (242) and R3 (214) clear the dish field and base footprints by
10 or more; no asteroid within 6 of the rocket's fins.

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
| ceiling | (11, 16, 48) = back2 | the slab's underside (untiled), trim stripe 1. **R-B8-3:** luminance 0.007; it is the palette's backdrop role continued overhead (space), like the five palette backdrop colours, all under 0.07 |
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
| porthole ring | four flats facing the pit and +-45 | **+34 to +40** | octagon discs 6, 0.4 proud, `CutOK` | aquaNeon |
| fins, 2 | along +-12 at +38 to along +-32 at +2 | -1.1 to +43.2 (corners) | slab 12 wide x 6 thick x 41.2 long, leaning 29.5 degrees, `Round` | fin |
| fin edges | the outer long edge of each fin | | 1 wide, 0.4 proud, `CutOK` | aquaNeon |
| back fin | along 0, in -12 at +38 to in -32 at +2 | | as the side fins, in the in-up plane | fin |
| vapour hosts | three: the two fins' feet (along +-30, in 5, +4) and the hatch (in 17, +16) | | unseen hosts | |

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
| capsule | +86.0 to +101.5 | octagon 28 | hull |
| portholes, three (the pit flat and the flats at +-45) | **+95.5 to +100.5** | octagon discs 5, 0.4 proud, `CutOK` | aquaNeon |
| nose cone, `Hung` | +101 to +104, +104 to +107, +107 to +110, +110 to +113, +113 to +116, +116 to +118 | octagons 28, 24, 20, 16, 12, 8 | hull, hull, hull, fin, fin, fin |
| tip lamp, `Hung` | +118 to +119.5 (centre +118.75) | ball 3 (a lamp, the one allowed round) | aquaNeon |

- Clearances: the tip 0.5 under the ceiling; the cone's first step 28 across closes the capsule's top (`EdgeOK`).
- The cone reads pointed: 18.5 tall on 28 across, its aqua top half against black. With R-B8-2 refused, the steps start
  at +108 (rule 1): 28, 20, 12, 6 in 11.5 studs.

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
| spokes | 4 | at 22.5 + 90k, radius 5 to 10 | 6 x 6 | metal |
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
| big dome | +66 to +69, +69 to +72, +72 to +74 | 12, 8, 4 square, at (-5, 2) | dome |
| middle dome | +66 to +69, +69 to +71 | 8, 4 at (6, 4) | dome |
| small dome | +66 to +68, +68 to +69 | 6, 3 at (3, -6) | dome |
| dome windows | each dome's pit face | 2-wide strips, 0.2 proud, `CutOK` | aquaNeon |
| tubes, 2 | +67 to +73 between the domes | 6 x 6 | metal |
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
| rock, three tiers | +24 to +27, +27 to +31, +31 to +34 | 14 x 12, 22 x 18, 26 x 20 | second, cliff, rockLit; studded |
| five dishes | centres at +38 to +39.5, all **+33.2 to +43.6** | octagon discs 10, 8, 8, 6, 6 across, 2 deep, facing the pit, tilted 15 degrees up | dish |
| inner discs | in front of each | 0.6 of the dish, 0.6 deep | dishShade |
| stands | from the rock (+34) to each dish's back | 3 x 3 (thin: only in +34 to +38, no stop) | metal |
| feeds | in front of each dish's centre | 1.5 x 1.5 x 3, tip 1 x 1 in aquaNeon | metal |
| spot | the rock's top, (-9, 5) | | pop |

- Every dish part lies in +33.2 to +43.6 (no stop reaches it); the rock is chunky. **DishLight** (13) before the big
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
stacked rings of flat boxes (`second` 12 x 0.2 x 12 with a `cliff` 8 x 0.2 x 8 on it), top +0.8. Seen in the pass only
(the dirt covers it at every stop and in the fall frame).

### 8.2 The near-belt asteroids (`Afloat`, studded)

Each a model of 2 or 3 level studded tiers (underside `second`, body `cliff`, top `rockLit`), 8 or more across in every
tier, `LF_AllowFloat`:

| name | angle, ring | heights | size (top tier) | seen | spot |
|---|---|---|---|---|---|
| L1 | 152, 94 | +8 to +16 | 12 x 12 | +1 left (x 0.07 to 0.17, rows 0.36 to 0.46) | yes |
| L2 | 166, 126 | +22 to +30 | 12 x 12 | +17, +1 left of the fin (x 0.22 to 0.27) | |
| R1 | 242, 118 | +10 to +18 | 12 x 12 | +1 right (x 0.75 to 0.81, at the HUD edge) | yes |
| R3 | 214, 132 | +62 to +68 | 10 x 10 | levels II and III, right of the animal (x 0.56 to 0.59) | |
| N1 | 20, 100 | +30 to +36 | 14 x 12 | the far side | yes |
| S1 | 130, 100 | +62 to +70 | 14 x 14 | the fall | yes |
| S2 to S4 | 255 r112 +48 to +56, 115 r130 +20 to +28, 270 r100 +70 to +78 | | 10 to 12 | the fall | |

Two emitters of dust (17) on L2 and R3.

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
| DishRock | the Dish Field's rock | +34 |
| RockL1, RockR1, RockN1, RockS1 | the asteroids' tops | +16, +18, +36, +70 |

Pads 3 x 0.3 x 3 in `pop`, `LF_AllowFloat`, `LF_AllowOverlap`, tagged `AnimalSpot` (biome 7's `spot()`).

---

## 9. Flow

1. **The rocket's stage chain:** porthole ring, collar, window, collar, portholes, tip: one aqua light per level up one
   white tower.
2. **The vapour at the rocket's foot:** three smoke emitters lit by VentLight (the bible's engine glow, as particles).
3. **Two comet trails** (backdrop paint, 16): A on side 150, a `starNeon` head 3 x 3 at +34 trailing down-right to +20
   in six stepped blocks (`comet` to `cometFade`, 0.2 to 0.4 proud); B on side 210 at +104 trailing to +90 (above the
   animal at level II). One dust emitter behind each head.
4. **The tether** (the bible's full-height cable): side 120, a `metal` strip 1.5 wide and 0.4 proud from +0.4 to +120
   with an `aquaNeon` bead 2 x 2 every 12 studs: in the fall only (out of the stop arc).

## 10. The ceiling

The slab's underside in `ceiling` (`back2`), untiled (no checker on the sky). Star paint: 40 `starNeon` specks (1 x 0.2
x 1, a few 2 x 0.2 x 2) between rings 96 and 160 over 140 to 250, in Floating (+119.8, `LF_AllowFloat`). Six cloud
banks, each a model in Floating (`LF_AllowFloat`, `Foliage`), studded Plastic:

| tier | heights | size (along x in) | colour |
|---|---|---|---|
| upper | +118 to +120 | 20 x 20 (rings 66 to 86) | cloud |
| lower | +116 to +118 | 14 x 14 (rings 69 to 83) | cloudShade |
| aqua edge | +116 to +116.6 | 14 x 0.6, 0.4 proud of the lower tier's pit face | aquaNeon |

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
| **+100** | clouds 0.23 to 0.38; satellite x 0.06 to 0.23, rows 0.37 to 0.49 | **nose cone** x 0.29 to 0.43, rows 0.34 to 0.51 | clouds x 0.49 to 0.84, rows 0.29 to 0.40; **planet** x 0.61 to 0.69, rows 0.42 to 0.51 |
| **+93** | clouds 0.12 to 0.32; satellite 0.31 to 0.44 | cone 0.27 to 0.46, capsule and portholes 0.44 to 0.51 | planet 0.39 to 0.51 |
| +86.3 | satellite 0.25 to 0.39 | capsule and cone 0.21 to 0.51 | planet 0.36 to 0.49 with its ring at 0.43 to 0.45 |

Behind everything: the ceiling's space (0.33 to 0.42 at +100) and `back1` with stars (0.42 to 0.51).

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
| 1 | NoseLight | I | rocket (0, +112, in 16.5): ring 65.5 | lightCool | 30 | 1.6 |
| 2 | CapsuleLight | I | rocket (0, +98, 16.5) | lightAqua | 22 | 1.0 |
| 3 | WindowLight | II | rocket (0, +70, 17) | lightAqua | 30 | 1.2 |
| 4 | RingLight | III | rocket (0, +37, 17) | lightAqua | 24 | 1.0 |
| 5 | VentLight | III | rocket (0, +5, 18), the foot | lightCool | 32 | 1.4 |
| 6 | HubLight | II | wheel (0, +66, 6) | lightAqua | 26 | 1.0 |
| 7 | BaseLight | II | base (-5, +70, 9) | lightAqua | 22 | 0.9 |
| 8 | DishLight | III | dish field (0, +39, 8) | lightCool | 20 | 0.8 |
| 9 | SatLight | I | satellite (0, +109, 4) | lightAqua | 16 | 0.8 |

NoseLight is the level I focal's lift (the hull's model value 0.77 plus the light). `B8.build` asserts lights <= 12 and
emitters <= 30.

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
| RockSmall | `second` 8 x 2 x 8, `cliff` 12 x 4 x 10, `rockLit` 10 x 2 x 10 |
| RockMid | `second` 10 x 3 x 10, `cliff` 16 x 4 x 14, `rockLit` 14 x 2 x 12 |

`Biome.groups` is not used (it places on terraces); `asteroids()` places them with `Art.place` at their angle, ring and
bottom height, with a seeded yaw, and studs them. The heroes' rocks are built in their own code.

## 16. The backdrop

Three bands on ring 160, top first: `{ 104 / 3, "back1" }`, `{ 128 / 3, "back2" }`, `{ 128 / 3 - 0.4, "back3" }`. No tile
on space. Paint on it (Props, every piece `fits()` / `fitsSpan()`, one model per side `Space_<side>` with
`LF_AllowFloat` and `LF_AllowBury`), sides 135 to 255 (9 sides):

| paint | heights | proud | colour | count |
|---|---|---|---|---|
| stars | everywhere, seeded (`seed + side`), 70% 1 x 1, 25% 2 x 2, 5% a cross of 3 boxes; denser in `back1` (8 per side) than below (5 and 4) | 0.2 | starNeon (one in five aquaNeon) | about 150 parts |
| nebula band | **+75.333 to +85.333**: a base strip 40 x 6, two or three `nebulaLit` bumps 8 to 14 wide, 2 to 4 tall, seeded | 0.2 / 0.4 | nebula, nebulaLit | 27 |
| far asteroid belt | **+32.667 to +42.667**: four to six rock silhouettes per side, 4 to 10 wide, stepped 2-high blocks | 0.2 / 0.4 | second, cliff | about 36 |
| the planet | 7.5 | 0.2 to 0.5 | | 14 |
| comets A and B | 9 | 0.2 to 0.4 | | 14 |

The nebula band and the far belt are the only mid-value paint, and each lies wholly in heights where no stop falls, so
neither ever touches the dirt line (V). The planet's bottom (+90) is 3.7 over the deepest level I stop.

---

## 17. Particles (23 emitters, R5)

Built-in textures only (`smoke_main`, `sparkles_main`). Every end size 0.8 or more. Rising particles are asserted to end
by +116 (`smokeClear` 4).

| set | count | host | spec |
|---|---|---|---|
| star twinkle | 6 | ring 157 at 150, 165, 195, 225, 240, 255, heights +20, +60, +100 by turns | sparkle, rate 2, speed 0, lifetime 1 to 2, size 1.2 to 0.8, starNeon to aquaNeon, emission 1 |
| vapour | 3 | the fins' feet and the hatch (6.1) | smoke, up, speed 1.5 to 2.5, lifetime 5 to 7 (ends +22 or lower), size 4 to 8, cloud to cloudShade, transparency 0.5 to 0.9 |
| cloud-edge sparkle | 3 | under the banks at 154, 218, 244, +115.5 | sparkle, down, slow, aquaNeon |
| nose glint | 1 | before the tip, +118.75 | sparkle, rate 1, spread 180 |
| window glint | 1 | before the window, +70 | sparkle, rate 1 |
| hub glint | 1 | before the hub | sparkle, rate 1 |
| dish signal | 1 | before the big dish's feed | sparkle, out toward the pit, speed 2, aquaNeon |
| satellite blink | 1 | before the blinker | sparkle, rate 0.5 |
| mast blink | 1 | the base's mast lamp | sparkle, rate 0.5 |
| comet dust | 2 | behind each comet head, 1 proud | sparkle, slow drift along the tail |
| rock dust | 3 | beside L2, R3 and the Dish Field | sparkle, slow, spread 180, rockLit to station |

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
| grade | Brightness 0, Contrast 0.15, Saturation 0.2, Tint (236, 242, 255) | inside the family |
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
| rocket: lower 4, band 4, hatch 2, portholes 16, fins 6, back fin 2, collars 16, main 4, window 8, bands 8, capsule 4, portholes 12, cone 24, tip 1 | 111 |
| Wheel Station 33, Asteroid Base 34, Dish Field 36, satellite 10 | 113 |
| asteroids 9 x about 4 | 36 |
| Ring Station necklace: 10 x 3, 8 cables | 38 |
| ceiling: clouds 6 x 3, stars 40 | 58 |
| backdrop paint: stars 150, nebula 27, far belt 36, planet 14, comets 14 | 241 |
| floor craters 16, tether 12 | 28 |
| light bulbs 9, emitter hosts 20, spot pads 9 | 38 |
| **total** | **about 1,150 parts** |

Biomes 6 and 7 ran up to 25% over their estimates: expect up to about 1,450 (under biome 6's 2,217). About 1,500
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
  minStep = 0.3, wallStuds = 8, roundTilt = 20, afloat = true, afloatTilt = 0 }`; `hangFloor = 101`, `hangThin = 110`,
  `clear = 2`, `smokeClear = 4`.
- `colors` (5.3, 5.4), `atomic = { LaunchRocket = true, WheelStation = true, AsteroidBase = true }`,
  `heroesOnly = false`, `limits = { lights = 12, emitters = 30 }`.
- Pieces: `lead = { angle = 180, ring = 82, lower, band, hatch, portRing, fins = { width, thick, top, foot, backFin },
  finEdge, collars = { { 41.0, 128 / 3 }, { 256 / 3 - 2, 256 / 3 + 1 } }, collarAcross = 34, collarStrip, main, window,
  bands, capsule, portholes, cone = { { 28, 101, 104 }, ... }, coneFin = 3, tip, vapour, lights }`; `wheel`, `base`,
  `dishField`, `satellite`, `planet`.
- Floor and air: `craters`, `asteroids = { kit = ..., list = { { name, angle, ring, bottom, kit, spot } } }`,
  `ringStation`, `spot = { size = Vector3.new(3, 0.3, 3), color = "pop" }`, `floorSpots`, `kit`.
- Ceiling: `clouds = { angles, tiers, edge }`, `ceilingStars = { count, rings, from, to }`.
- Backdrop: `stars = { perSide = { 8, 5, 4 }, sides = { 135, 255 }, mix }`, `nebula`, `farBelt`, `comets`, `tether`.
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

1. Helpers copied from Biome07: `look` (Neon for `aquaNeon`, `starNeon`, `glowNeon`), `flag`, `ball`, `span`,
   `octagon`, `disc`, `flatOf`, `between`, `bar`, `mark`, `rows`, `roundKit`, `atomic`, `sideOf`, `fits`, `fitsSpan`,
   `emit`, `host`, `lamp`, `spot`. New: `studs(p)` (Plastic, `SurfaceType.Studs` on all six faces), `rock(parent, frame,
   tiers)` (a studded asteroid from tier rows), `paint(side, x0, x1, y0, y1, proud, key)` (a flat box on ring 160 with
   `fitsSpan()`), `afloat(m)` (sets `Afloat`, `LF_AllowFloat`, and with `drop.afloatTilt` over 0 turns the model and
   marks its parts `Round`).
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

- **Fins:** `between(m, "Fin", a, b, 12, side, look)` with a and b the world points of (along +-12, +38) and
  (along +-32, +2) and `side` the frame's in-axis, so the 6-stud thickness faces the pit: `Size = (12, 41.2, 6)` after
  swapping the X and Z of biome 7's square bar (a new `plate()` helper: width, length, thickness). `Round`; the edge strip
  is a 1 x 41.2 x 0.4 box on the fin's outer face at the same CFrame offset.
- **The wheel:** each part placed by `wf * CFrame.Angles(0, 0, rad(a)) * CFrame.new(r, 0, 0)` with `wf` the wheel's frame
  (the hero frame moved to (0, 66, 0)); the hub disc by `disc()` then turned 22.5 degrees about Z.
- **The planet's disc:** seven strips; the strip at height h has half-width `round(sqrt(15^2 - h^2))` to the 2-stud grid,
  each through `fitsSpan()`; the ring a box turned 12 degrees about the wall's normal, its corner checked against the
  half side.
- **Stars:** `Random.new(seed + side)`; each star's along in -20 and 20 (`fitsSpan`), height in its band, skipped if
  within 2 of a planet, comet, nebula or far-belt piece (paint never overlaps paint).
- **`afloatTilt`:** `m:PivotTo(m:GetPivot() * CFrame.Angles(rad(t), 0, 0))` after `Art.pivotBottom`, then re-pivot at the
  bottom; the spot pad, when the model has one, is placed after the turn on the top tier's highest corner.

### 22.3 `B8.cutRisks(root, cfg)` (dev; changes nothing)

`B7.cutRisks` with three changes: `B.drop` from `cfg.B08`; no cap face (`capFace` empty); a part whose model (or itself)
has `Afloat` skips rule 2 when `drop.afloat` is true (R-B8-1), and the cut rule still runs on it. Attributes read:
`CutOK`, `EdgeOK`, `Hung`, `Across`, `Round`, `Foliage`, `Afloat`. **Acceptance: an empty list.**

---

## 23. Checks and acceptance

1. `Dev.run("biome", 8)` builds with no assert.
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 prop overlaps (the clouds' tiers are one model; the
   cables and craters carry `LF_AllowOverlap`), markers (BiomeNameplate 5, ElevatorStop 1, BiomeLanding 1), **9
   AnimalSpots**, the audit (float, bury, pivots); self-test 8 of 8.
3. `budgetReport`: lights 10, emitters 23.
4. `B8.cutRisks` empty (with R-B8-1; or `afloatTilt` 25 without it).
5. FloorEdges "B08: L1 clear; L2 clear; L3 clear".
6. **A Neon swatch row first** (`aquaNeon`, `starNeon`, `glowNeon`, `oreNeon`) under the preset; retune `aquaNeon` if it
   renders cyan-white.
7. Captures with DropShots (tilt 15, side 5, the 4-stud stand-in, HUD zones drawn): the fall to +17, the pass, the stops
   +100, +93, +75.3, +60, +43.7, +32.7, +17, +1. Compare with V.1 and 12; check the hull reads 0.70 or more and space
   0.10 or more in the captures.
8. The evidence names as fixed: the crust (Upside Outback's brown), the dirt, the stand-in, the HUD bands, the bottom
   cap's cracks in the pass.
9. One council, at most one fix round (brief v4).

## 24. What changed against the bible

1. **The floor** is the Launch Rock (the biggest asteroid's top) at +0.4 (the bible: it floats low, about +10, carrying
   the rocket on a gantry). The rocket stands on it; no gantry (it crowded the rocket's left and hid behind it).
2. **The rocket** at ring 82, 0 to +119.5 (about 120, not 104), in three stages split on the level lines.
3. **The Ring Station** is a broken necklace of thin modules on the II/III line (the bible: a ring of modules at +60,
   rings 120 to 150), because a ring at a constant height inside a level is exactly the band rule 2 forbids.
4. **The belts:** the near belt keeps its asteroids (+8 to +36); the high belt is the satellite and the planet; the far
   belt is paint in +32.7 to +42.7.
5. **The ceiling** is space (`back2`) with stars; the far side's clouds are six banks near the pit edge with aqua edges
   (the bible: the ceiling is the clouds' undersides thinning to aqua with dark space beyond).
6. **The nebula** is teal only (no violet: Sudsy Springs' accent and Void Isles' sky) and sits in +75.3 to +85.3.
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

1. **R-B8-1 (`Afloat`):** may asteroids and the bodies on them, floating in open air, skip rule 2 as Foliage does (cut
   rule kept)? If no, I build with `afloatTilt` 25 (they tumble, Round), and the base's domes and the dishes tilt with
   their rocks.
2. **R-B8-2:** may the nose cone (+101 to +119.5) be `Hung`, as biome 7's tank and globe? If no, a blunt cone from +108.
3. **R-B8-3:** the ceiling in the palette's `back2` (luminance 0.007): is a palette backdrop colour allowed overhead under
   the near-black rule, as the backdrop bands are? The alternative is the palette's `cliff` (rock, L 0.44), which turns
   the ceiling into a blue roof.
4. **The floor as the Launch Rock** instead of open space below: acceptable? (It lets the rocket stand with no ruling and
   is seen only in the pass.)
5. **The accent:** your brief gives `#3CF0D8`; BiomePalette[8] and the bible table give `#00F5E4`. I used the generated
   palette. Confirm, or regenerate the palette first.
6. **`nextMarker.neon[8]`:** `{ "glowPart", 1 }` (cyan, like biomes 4, 6, 7) or `{ "orePart", 1 }` (the aqua accent)?
   Both are uncalibrated; the swatch row of 23.6 can include the marker.
7. **Dropped or changed from the bible** (24): the gantry, the Ring Station at +60, the tether in the stop frames, the
   square wheel. Any you want back?
8. **`BuiltBiomes = 8`** moves the bottom cap under Star Side with Cheddar Moon's cracks, and Cheddar Moon has no
   `neon[9]`: fine for now?
