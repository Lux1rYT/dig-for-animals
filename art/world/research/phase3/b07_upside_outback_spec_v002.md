# Biome 7, Upside Outback: build spec v002

- **Date:** 2026-12-08. Replaces v001 (`b07_upside_outback_spec_v001.md`, kept as it was). Made by copying v001 and
  editing only the sections the critique or the rulings touch; section 26 maps every critique item to its fix.
- **Answers:** the critique `b07_upside_outback_spec_critique_v001.md` (4 blockers, 6 majors, 10 minors) and the world
  session's rulings of 2026-12-08 on v001's open questions (0.2).
- **Designed for:** the game's stop pose (`DropShots.stopPose`, tilt 15, side 5) at the final stops: **level I +100 to
  +86.3**, **level II +75.3 to +43.7**, **level III +32.7 to +1**, and the fall (shovel +80 before a +17 stop) and the
  pass (shovel +95, no dirt).
- **Template:** biome 6 as Max accepted it (`gen/ConfigB06.luau`, `gen/Biome06.luau`, spec v003).
- **Files (written 2026-12-08):** `gen/ConfigB07.luau` (every number), `gen/Biome07.luau` (the generator and
  `B7.cutRisks`), the preset in `gen/BiomeAmbience.luau` (record: `research/phase3/impl/b07_ambience.luau`), and the
  splices of section 21 (made; backups in `art/world/versions/*_pre_b07_2026-12-08.luau`).
- **Numbers:** "calculated" means the scripts in the session scratch folder `b07v1\` (`geo.py` copies
  `DropShots.stopPose`; `frames2.py` to `frames4.py` the stop frames; `fall.py` the fall and the pass; `clear.py` the
  ceiling's footprints; `ok.py`, `cols2.py`, `light.py` the colours and the light model). Nothing is measured in Studio.
- **Status of the code:** reviewed, not run (no Luau compiler on this PC; Studio not opened).

---

## 0. Decisions on one screen

1. **Two terraces on the level lines, then open sky.** Floor I, the cloud deck (+0.4, rings 64 to 112). The cloud
   bank (+42.667, rings 112 to 160), whose face on ring 112 is wall III, **the cloud wall**, untiled
   (`untiledCliffs`, ruling 2). No third terrace: above +42.667 the backdrop on ring 160 is open sky. Level III's dirt
   runs into the cloud wall; the dirt of levels II and I runs out to the sky.
2. **The land is overhead:** the ceiling slab (+120), sunlit from below. Everything hung from it ends at +101 or
   higher (R3), except three pieces that reach down to a level line on purpose: the windmill, the Bottle Tree and the
   Hanging Mesa. The two sun shafts stand on the cloud deck.
3. **The lead, the Topsy Windmill at 180, in three sections.**
   - High (level I): the tower's root, braces, and **the stock tank hung between the four legs** (20 across, +106 to
     +120) with a **glowing globe** (6) under it: one solid lit mass (critique M5).
   - Middle (level II): the platform on the I/II line, the head and an **8-blade wheel** 45 across (+40.75 to +85.75),
     its top piece 2.4 thick so both its faces sit in the I/II window (M1).
   - Low (level III): a **sun shaft** from a glowing gap in the cloud deck to the wheel: an **opaque gold core** (6 x
     6, Neon) in a see-through sleeve, with a **darker cool column** painted on the cloud wall behind it (M4, ruling 5).
4. **Heroes:** the **Bottle Tree** (226, all three levels, its own shaft); the **Roof-Down Homestead** (152 ring 86,
   level I, hung; M5); the **Hanging Mesa** (146, levels II and I); the **upside-down ute** (240, level I, hung);
   **the sun** on the backdrop (210, centre **+104**, a 20 disc in a 30 ring; M2).
5. **Level I's focal point:** the stock tank and its globe between the windmill's legs (x 0.32 to 0.40), the white
   house roof-down left of it, the tree and the ute right, against a Neon gold horizon band (+110 to +118).
6. **Rules:** the cut rule, rule 1 and rule 2 as biome 6, and the world session's ruling for the wheel (0.2): a part
   marked `Round` passes rule 2 when none of its faces lies within 20 degrees of level. `B7.cutRisks` checks it all;
   acceptance is an empty list.
7. **Light per level:** III white clouds and two gold shaft cores; II blue sky, the sun and the green wheel; I the
   sunlit land and the gold horizon. **9 PointLights** plus the landing's: 10 of 12. **20 emitters** of 30.
8. **Palette:** own roles and derived secondaries; one accent family (the green). Neon a step deeper and more
   saturated than the render wanted (ruling 10): horizon (200, 136, 40), shaft cores (210, 140, 30), sun (224, 168,
   60). No green Neon, no blue on any part.
9. **Shapes:** square blocks and stepped stacks; octagons for the tanks and the trunk. Round only for the wheel, the
   tree's crown, the hub, the globe, lamps and the windmill's head.
10. **Budget (calculated estimate):** about 1,400 parts (shell 700, dressing 710; expect up to about 1,750), about
    1,700 instances, 10 lights, 20 emitters, 9 AnimalSpots. Atomic: `TopsyWindmill`, `BottleTree`,
    `RoofDownHomestead`.

### 0.1 The rulings in force (brief v4, 2026-12-07)

| # | ruling | here |
|---|---|---|
| R1 | Rule 2 covers horizontal edges only; vertical pieces rising out of the dirt pass; a strip 0.6 proud or less is paint | 3.3 |
| R2 | BiomeBuild's 1-stud cap overhang stays | 2.1 |
| R3 | Hung pieces keep `hangFloor` 101 and chunky bodies under `hangThin` 110 | 3.4 |
| R4 | A floor-standing top is safe at +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up | 3.2 |
| R5 | At most 12 lights (all on the lead and heroes) and 30 emitters; the build asserts both | 13, 17 |

### 0.2 The world session's rulings on v001's questions (2026-12-08)

| # | ruling | here |
|---|---|---|
| 1 | The wheel counts as round under rule 2, like a ball, if no blade's flat face is within 20 degrees of level at any stop; the cut rule still holds (6 or more across, or CutOK strips) | 3.5, 6.3 |
| 2 | No cloud skin: an optional BiomeBuild key turns the tile off on a named cliff (`untiledCliffs = { [2] = true }`); absent, it changes nothing | 2.1, 21.2 |
| 3 | Neon lips on both terraces: accepted | 2.1 |
| 4 | `nextMarker.neon[7]`: the white `glowPart` | 14, 21.2 |
| 5 | The translucent shafts: accepted (CanQuery and CastShadow off, out of the checks), but level III needs an opaque warm anchor | 6.4 |
| 6 | Bible changes: accepted as listed; the rebuild later | 25 |
| 7 | The bottom cap's overlap under floor I: accepted, as biome 6 | |
| 8 | The crust: named as fixed in the council's evidence | 1.4 |
| 9 | The sun: the critic's fix (centre +104, a 20 disc) or out of the hidden patch | 7.5 |
| 10 | Neon colours a step darker and more saturated than the target | 5.6 |

## 1. The band, the levels and the views (calculated)

### 1.1 Numbers

| | band | world y | depth under the rim |
|---|---|---|---|
| band top | +128 | -784 | 776 |
| ceiling (the land's underside) | +120 | -792 | 784 |
| line I/II | +85.333 | -826.667 | 818.667 |
| line II/III | +42.667 | -869.333 | 861.333 |
| band bottom (the bottom cap's top with `BuiltBiomes = 7`) | 0 | -912 | 904 |

### 1.2 Stops and the dirt

A stop falls in **level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1** (`FloorEdges.levels()`).
`drop.stops` holds the exact ends: +1 to +32.667, +43.667 to +75.333, +86.333 to +100. No stop falls in +32.667 to
+43.667, +75.333 to +86.333 or +100 to +120.

The game's ground (GroundFill) stops at the first part that answers queries and is 6 or more across. Every dressing
part has CanQuery off (Kit's default), so the dirt reaches the shell: **level III ring 112** (the cloud wall),
**levels II and I ring 160** (the backdrop, the sky). The ceiling's pieces and the landing (deck +102 to +104) are
above every stop.

### 1.3 The stop camera and the HUD

The pose (tilt 15, side 5): for a 4-stud animal the camera is about 2 over the dirt, 12.4 north of the animal, then 5
east, looking at the animal's middle. With `DropShots`' stand-in box (2.8 x 4 x 3.6) the animal covers **x 0.45 to
0.56**, its top at **row 0.37** (16:9; x from the left, rows from the top). A 10-stud animal: x 0.44 to 0.59, top row
0.30.

- Seen arc: about **145 to 260** at ring 112 on desktop (139 to 265 on a 844 x 390 phone). The desktop HUD covers the
  top 12% and x over 0.8 (beyond about 245). The phone's luck card covers x 0.69 to 0.93, rows 0.02 to 0.28; its title
  x 0.35 to 0.65, rows 0.01 to 0.14.
- **The animal hides about 195 to 212** from the dirt to row 0.37. So: left of it 145 to 195 (the mesa, the house,
  the tank, the windmill), right of it 212 to 245 (the sun's edge, the tree, the ute).
- Angle to x at ring 120, stop +60: 150 0.07, 160 0.19, 170 0.28, 180 0.36, 190 0.42, 200 0.48, 210 0.55, 220 0.61,
  230 0.68, 240 0.76, 250 0.87.

### 1.4 The slot per stop

Rows from the top; the dirt's far edge is at row 0.51 at every stop.

| stop | the ceiling's front edge (ring 64) | the reach wall's top | what fills the slot |
|---|---|---|---|
| **+100** | 0.34 | 0.43 (sky, ring 160, +120) | 17%: the land's hung pieces against the horizon band |
| +93 | 0.28 | 0.40 | 23% |
| +86.3 | 0.22 | 0.37 | 29% |
| **+75.3** | 0.12 (the HUD line) | 0.33 | 39%: sky 0.33 to 0.51, the land above |
| +60 | above the frame | 0.27 | sky 0.27 to 0.51, the land 0.12 to 0.27 |
| +43.7 | above | 0.20 | sky 0.20 to 0.51 |
| **+32.7** | above | 0.46 (the cloud lip, ring 112, +42.667) | clouds 0.46 to 0.51, sky above |
| +17 | above | 0.37 | clouds 0.37 to 0.51, sky 0.12 to 0.37 |
| +1 | above | 0.28 | clouds 0.28 to 0.51, sky 0.12 to 0.28 |

Overhead at every level I stop the game draws the broken crust in **Ember Core's dirt colour** (38, 31, 32), almost
black: the bright slot sits under a dark band. That is the game's, and it helps the slot read as a window of light.

### 1.5 The fall and the pass

The fall camera: 10 over the shovel, 14 north, looking 37.6 degrees down, field of view 70. Time in the band as biome
6 (level I stops 1.2 s; level III 2.2 to 3.0 s; a pass 0.5 to 0.8 s). What each frame shows is in section 11.

### 1.6 The floor edge (Max, 2026-12-05)

The gate: **"B07: L1 clear; L2 clear; L3 clear"**.
1. Floor I is at +0.4, under level III's lowest stop (+1). Floor II is at +42.667: 10 over level III's highest stop
   and 1 under level II's lowest. No floor exists for levels II and I: their dirt meets the backdrop, a wall from
   +42.667 to +120.
2. Every dressing part has CanQuery off, so the scan meets only the shell, the landing and the pit-boundary panels
   (transparent, skipped).
3. Level III's rays meet the cloud wall's cliff (ring 112, CanQuery on); the top just past the hit is the cloud bank
   at +42.667, 10 or more over the dirt: a wall.

---

## 2. The cross-section on the level lines

### 2.1 The profile

| piece | ring | from | to | what it is |
|---|---|---|---|---|
| floor I, the cloud deck | 64 to 112 | cap -3.6 | **+0.4** | calm top `cloud`, untiled; a Neon lip (`sunEdge`) 2 wide at the pit edge; flat puff shadows, two glowing sun gaps |
| wall III, the cloud wall | 112 | +0.4 | +38.667, cap to **+42.667** | terrace 2's cliff in `cloud`, **untiled** (`untiledCliffs = { [2] = true }`); billows painted 0.4 proud, a darker column 0.6 proud behind each sun shaft |
| the cloud lip | 111 to 113 | +38.667 | +42.667 | terrace 2's cap lip: Neon `sunEdge`, the cloud bank's sunlit edge (R2's 1-stud overhang) |
| floor II, the cloud bank | 113 to 160 | | **+42.667** | calm top `cloud`, untiled; puff clusters 1 high (tops +43.667) |
| the sky | 160 | +42.667 | +120 | the backdrop: seven bands (16), a Neon horizon band, the sun, painted cloud banks |
| the land | 66 to 168 | | **+120** | the slab's underside in `ceiling` (mid sand) with our soft tile, and everything hung from it |
| trim (under the crust) | 64 | +120 | +128 | `ceiling`, `cliff` (tiled), `track` |

`terraces = { { floor = 0.4, inner = 64, outer = 112 }, { floor = 128 / 3, inner = 112, outer = 160 } }`.
BiomeBuild builds terrace 2's cliff (ring 112, +0.4 to +38.667) and both caps; `capTop = "cloud"`, `capLip = 2`,
`capLipColor = "sunEdge"`, `capLipNeon = true`. No `capTopTile`. The new optional key `untiledCliffs` (21.2) leaves the
cloud wall without our tile; v001's 26-piece skin is gone.

### 2.2 The bible's cross-section (text for the world session)

"The cloud deck (+0) from the pit edge to ring 112; the cloud wall on ring 112 up to the cloud bank (+42.667), its
sunlit edge glowing; the cloud bank from ring 112 to the sky. Above it open sky on ring 160 up to the land overhead
(+120), the warm horizon glowing right under the land. The Topsy Windmill hangs at 180 from the land down to the cloud
bank's height, its wheel between +41 and +86, a sun shaft rising to it from a gap in the cloud deck. The Bottle Tree
hangs at 226 with its crown just over the cloud bank and its own sun shaft; the Hanging Mesa at 146 ends on the
I/II line."

---

## 3. Shape language and the three rules

### 3.1 Against both neighbours, and the shapes

- **Above, Ember Core:** dark, jagged, stepped, top-heavy; spires that point up; a crucible on chains; lava. Upside
  Outback answers with the opposite: bright and calm, long level lines (the cloud lip, the horizon, the land), every
  feature pointing down, nothing on chains, no glowing cracks, the colour turning from dark orange to sky blue, white
  and sand.
- **Below, Star Side:** black space, things floating in belts, an aqua glow; its ceiling is the underside of this
  biome's clouds. Here the land is one solid mass overhead, the clouds are the floor, and nothing floats.
- **Shapes:** square blocks and stepped stacks (the bible: "clouds are stacked puffy blocks, never smooth"); octagons
  (four boxes, `Across` set, biome 6's helper) for the stock tank, the rainwater tank and the tree's trunk. Round only
  for the wheel (a tilted 12-gon), the tree's crown (the bible: "a round crown"), the hub, two lamp globes and the
  windmill's head (a cylinder).
- **Everything that hangs stops at a level line:** the mesa's rim, the tree's shoulder and the windmill's platform on
  the I/II line; the wheel, the crown and the shafts' tops at the II/III line. That is the level mark the fall reads.

### 3.2 The cut rule and rule 1 (as biome 6)

1. Every dressing part has CanQuery off.
2. Inside the reach at stop heights (III: ring under 112, +1 to +32.667; II and I: under 160, +43.667 to +75.333 and
   +86.333 to +100), every part's horizontal slice is 6 or more across (its `Across`, or the smaller of the two sizes
   that are not its most vertical axis), or the part is a ball, or wall-mounted (its far side within 3 of the wall
   standing at those heights), or `CutOK`.
3. `CutOK` marks only a flat strip on a body (0.6 or less proud of it): the ladder, the tank's corrugation and lamp,
   **the mesa's runnels, the ute's windscreen and side windows** (critique B3), the ute's headlights.
4. Rule 1, floor tops: +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up. Asserted in code only for the
   pieces this table lists (the critique's B4.2: an `EdgeOK` top such as the tree shaft's is not a floor top).

| top | value |
|---|---|
| deck shadows, the sun gaps, the alcove's ledge | +0.6, +0.6, +1.0 |
| the cloud bank's puffs (1 high) | **+43.667**, flush with the deepest level II stop, so no stop cuts them |
| the windmill's platform deck / foot plates, rails, lamp | +84.333 / +86.333 (asserted: at or under the lowest level I stop) |

### 3.3 Rule 2, the edge rule (R1, R2)

No horizontal edge between a level's first stop + `minStep` and its last stop + `wallStuds`, inside that level's
reach, unless the part is flat paint:

| level | reach | edges not allowed in |
|---|---|---|
| III | ring under 112 | +1.31 to +40.69 |
| II | ring under 160 | +44.01 to +83.29 |
| I | ring under 160 | +86.61 to +107.99 |

- **Flat paint:** 0.6 or less proud of the face the dirt meets: the cloud wall (ring 112; within the cap's 4 studs the
  lip's face at ring 111), or the backdrop (ring 160).
- **Vertical pieces** pass (the windmill's legs and head post, the tree's trunk and neck, the shafts, the mesa's
  sides); only their ends count, and every end is in a window or inside another part (`EdgeOK`).
- **Exempt:** balls, `CutOK`, `EdgeOK`, hung pieces (3.4), and `Round` parts with no face within 20 degrees of level (ruling 1, 3.5).
- **Where the edges are** (every one in a window):

| piece | edges |
|---|---|
| wheel | bottom +40.75 (over level III's window, under level II's), top +85.75 |
| platform | +83.333, +84.333, +85.333, +86.333 |
| mesa | rim +83.333 and +84.333; shoulder +112 |
| tree | crown balls; shoulder +83.333 and +86.333; root steps +108 and +116 |
| windmill braces | +108 and up |
| shafts | the lead's at +40.75 (against the rim), the tree's inside the crown |

`B7.cutRisks` lists each breach as "<part> has an edge at +h over level N's stops, p proud".

### 3.4 Hung pieces (R3)

Every part in Floating, and every part with `Hung = true` (the stock tank with its lid, band, strips and lamp, and the
globe; the homestead; the ute), ends at **+101** or higher; under **+110** it is 6 or more across, a ball or `CutOK`.
The lowest: the globe and the gum crowns +101 to +103, the chimney +102, the roof's ridge +103, the tank's lid +105,
the ute's cab +107. The gum branches' lowest corner is exactly +110 (centre +112.54, asserted); the three platform
budgies of v001 are gone (critique B3.5), and every budgie hangs from a fence or the veranda rail at +112 or higher.

The windmill's legs, the tree and the mesa are **not** Hung (only the tank and the globe are, critique minor 4): they
are cut and edge-checked like standing pieces. So are the two shafts on the cloud deck.

### 3.5 The wheel under ruling 1

- **The blades** sit at 22.5 + 45k degrees (8 of them): every face of a blade or tip lies 22.5 degrees or more off
  level, over the ruling's 20. v001's 18-degree blades would not have passed.
- **The rim** is 12 pieces at 30k degrees. The pieces at 30, 60, 120, ... have their faces 30 degrees or more off
  level. The two upright pieces (0 and 180) have level ends, but those ends lie inside the pieces either side
  (calculated): `EdgeOK`. The top piece is **2.4 thick, +83.35 to +85.75**: both its faces sit in the I/II window
  (+83.29 to +86.61), as M1 asks. The bottom piece is 3 thick, +40.75 to +43.75: over level III's band (to +40.69) and
  under level II's (from +44.01); at +43.667 only 0.08 of it shows.
- **The head** is a cylinder and **the hub** a ball.
- `B7.cutRisks` reads `Round` and skips rule 2 for a part only when its least face angle from level (`levelTilt`) is
  20 or more; otherwise the part gets the normal test (the top and bottom rim pieces then pass by their windows).
- The cut rule: every blade, tip and rim piece is 6 or more across in every orientation (the side rim pieces are 6
  thick for that, and the tips 6 long; critique B3.1).

### 3.6 Rules for the builder

1. Sizes on the 2-stud grid from the floor or the ceiling a piece meets; the level lines are a third off it.
2. SmoothPlastic and Neon only. Transparency 0 or 1, except the two shafts' sleeves (0.55; ruling 5). The sleeves
   carry `Sleeve = true` and are skipped by `B7.cutRisks`; the opaque cores inside them are checked.
3. Every colour in `B07.colors` with a comment, or the palette.
4. Anchored; CanCollide, CanTouch, CanQuery and CastShadow off on all dressing (Kit's defaults).
5. Nothing inside ring 64; nothing in the notch at north; the landing's column (345 to 15 inside ring 90) clear.
6. Every wall piece calls `fits()` or `fitsSpan()` (limit 14.25 on ring 112, 20.56 on ring 160, `wallMargin` 0.5).
7. **Every model pivots at its lowest point** (`Art.pivotBottom`, which takes the bounding box's bottom centre),
   hung ones included (critique B1). Wall paint models carry `LF_AllowFloat` and `LF_AllowBury`; every hung model
   `LF_AllowFloat`; the track and the pipe also `LF_AllowOverlap` (they end in or cross other models, critique B2).
8. **Alcoves:** `alcoves = { { terrace, angle } }`, the terrace whose cliff carries it: `{ 2, 150 }` is the cloud wall
   (critique B4.3). Biome07 has its own wall helper; it does not copy Biome06's `walls()`.

## 4. The places and the angle plan

Angles from the axis, 0 north, clockwise. Seen arc 145 to 260; the animal hides 194 to 212.

| angle | ring | levels | piece |
|---|---|---|---|
| 180 | 88 (frame) | I, II, III | **Topsy Windmill**: root rings 71 to 105; the stock tank between the legs; wheel rings 72 to 78 (hub to 67) |
| 180 | 75 | III | the lead's sun shaft and its gap |
| 152 | 86 | I | **Roof-Down Homestead** (hung; rings 76 to 96, 145 to 159; its rainwater tank at in -14, ring 100) |
| 146 | 138 | II, I | **Hanging Mesa** (rings 128 to 148, 141 to 151) |
| 226 | 104 | I, II, III | **Bottle Tree** and its sun shaft (rings 95 to 113; crown to 117) |
| 240 | 84 | I | the ute (hung, nose to the pit; rings 71 to 97) |
| 210 | 160 | II, III | the sun (backdrop, centre +104) |
| 180, 225 | 112 | III | the cool backing columns behind the two shafts |
| 150 | 112 | III | the alcove (AnimalSpot) |
| 160, 174, 184, 196, 207, 216, 236 | 118 to 150 | I, II | gum clumps (hung) |
| 188 to 202 r108, 162 to 170 r104, 244 to 252 r112 | | I, II | fence runs (hung) with budgies |
| 238 | 104 | I | the drum mailbox (moved out of the tree's keep-out, critique B2) |
| 140 to 265 | 115 | III, fall | cloud wisps and puff clusters on the cloud bank's edge |

Ceiling footprints (calculated, `clear.py`, gum clumps as circles of radius 12): every gap is positive. The nearest:
fence 1 to the windmill's root square 0.8, fence 2 to it 0.9, fence 1 to gum clump (196, 122) 2.3, gum (216, 120) to
the tree 2.9, gum (207, 140) to gum (216, 120) 4.9. No fence crosses a trunk (critique B2.1). The pipe ends in the
windmill and the rainwater tank and carries `LF_AllowOverlap`.

## 5. Colours

### 5.1 Palette (BiomePalette[7], generated, unchanged)

| key | colour | Oklab L | use |
|---|---|---|---|
| cliff | (238, 166, 124) #EEA67C, soft tile | 0.785 | the Hanging Mesa (tiled), the trim's middle stripe |
| cap | (248, 227, 196) | 0.925 | the alcove's ledge (BiomeBuild), name plates (as `plate`) |
| pop (accent) | (34, 179, 58) | 0.670 | the AnimalSpot pads; `wheel`, `ute`, `trimGreen` and budgies use the same colour by name |
| glow, glowNeon | (255, 246, 220), Neon scale 1.0 | 0.973 | the lamps (renders white) |
| oreNeon | (34, 179, 58) Neon | | **not used** (green Neon renders as a hot lime) |
| back1 to back5 | #F9E3C6, #CDEBFA, #9AD8F7, #68BFF0, #3D9DE0 | 0.926, 0.923, 0.851, 0.769, 0.670 | the sky bands |
| digBase | (142, 106, 85) | 0.555 | the game's dirt at the stops (and the DigVolume marker) |

### 5.2 The model

A vertical face is lit by Ambient, a top by Ambient + Brightness x ColorShift_Top, a bottom by Ambient + Brightness x
ColorShift_Bottom (the b04 critic's model, linear, before the grade). Under the preset of section 18 (Brightness 1.0,
Ambient (222, 214, 204), top (180, 200, 224), bottom (255, 200, 140)) the land's underside renders at L 0.89: "sunlit
from below, never a dark cave roof". Expect the screen about 0.03 lower than the model.

### 5.3 The colour keys BiomeBuild reads

| key | colour | use |
|---|---|---|
| ceiling | (196, 169, 136) mid sand | the slab's underside, tiled; trim stripe 1 |
| plate | (248, 227, 196) | the name plates and their corners (under the crust) |
| plateText | (26, 128, 46) | the names (the accent darkened) |
| recess | (196, 208, 222) | `Biome.alcove`'s recess: `cloudDeep`, a step under the arch (critique minor 8) |
| cloud | (248, 253, 255) | `capTop` and `cliffColors[2]` |
| sunEdge | (240, 228, 200), Neon | `capLipColor` (with `capLipNeon`): both lips |
| track | (197, 145, 116) | trim stripe 3 |
| cliff, cap, pop, glowNeon, back1 to back5, digBase | palette | trim stripe 2, the alcove's ledge and spot, the landing's glow strip and lamp, the bands |
| horizonGlow | (200, 136, 40), Neon | backdrop band 2 (`neon = true`) |
| cloudShade | (218, 226, 236) | `alcove.archColor` |

`alcove.spotColor = "pop"`. No `landingColors`: the shared landing.

### 5.4 The biome's own colours (`B07.colors`)

"Rendered" is the model's vertical face (5.2). Each steps 0.08 or more in Oklab L from what it is seen against, or
is a Neon.

| key | colour | L | rendered | seen against | use |
|---|---|---|---|---|---|
| cloud | (248, 253, 255) | 0.991 | 0.936 | the dirt 0.53, sky | caps, the cloud wall, puffs |
| cloudShade | (218, 226, 236) | 0.910 | 0.859 | cloud 0.936 | billows, puff shadows, the alcove's arch |
| cloudDeep | (196, 208, 222) | 0.853 | 0.805 | cloud | the billows' bases |
| tower | (150, 136, 118) | 0.634 | 0.600 | sky 0.80 to 0.88, land 0.89 | legs, braces, post, head, platform, fences, stumps, pipes (the cap darkened to 0.6) |
| wheel | (34, 179, 58) | 0.670 | 0.632 | sky back3 0.80, back4 0.72 | blades (the accent) |
| rim | (22, 120, 44) | 0.502 | 0.474 | sky | the wheel's rim (the accent x 0.65): the wheel's dark outline |
| tip | (250, 250, 246) | 0.984 | 0.930 | rim, sky | blade tips, ladder, uteStripe |
| hubWhite | (250, 248, 240) | 0.978 | 0.925 | wheel | the hub, the homestead's walls |
| tank | (176, 182, 186) | 0.773 | 0.730 | horizon 0.88, land 0.89 | the stock tank and the rainwater tank (the bible's silver x 0.82) |
| tankLid | (213, 219, 227) | 0.889 | 0.840 | tank | lids, corrugation (the bible's silver) |
| tankBand | (26, 140, 50) | 0.561 | 0.529 | tank 0.73 | the tank's band |
| roof | (197, 145, 116) | 0.700 | 0.663 | horizon 0.88, hubWhite 0.925 | the homestead's roofs (the bible's faded red earth) |
| veranda | (214, 196, 168) | 0.828 | 0.783 | land 0.89 | the homestead's deck |
| bark | (176, 160, 146) | 0.716 | 0.677 | sky 0.80 to 0.88 | the Bottle Tree (the bible's pale grey x 0.83: it merged with the pale sky) |
| crown | (72, 168, 94) | 0.656 | 0.618 | sky back4 0.72 | 8 of the 11 crown balls |
| crownLight | (120, 200, 130) | 0.763 | 0.721 | crown | 3 balls (the lit undersides of the crown) |
| mesaRim | (232, 208, 172) | 0.868 | 0.822 | cliff 0.744 | the mesa's bottom rim (pale sand) |
| gumTrunk | (240, 236, 226) | 0.943 | 0.892 | gumLeaf | white gum trunks and branches |
| gumLeaf | (118, 148, 110) | 0.633 | 0.598 (0.749 underside) | land 0.89 underside | gum crowns (the bible's sage darkened: its lit undersides merged with the lit land) |
| saltbush, grass | (150, 162, 140), (214, 190, 136) | 0.696, 0.809 | | land | tufts |
| uteGlass | (120, 128, 132) | 0.594 | 0.561 | ute | the ute's windows |
| tyre | (84, 80, 76) | 0.434 | | land | the ute's wheels (luminance 0.081) |
| sunRing | (250, 214, 140) | 0.88 | | back2 0.87 by hue and chroma (C 0.09 against 0.04) | the sun's ring (plain; v001's 0.948 vanished on the pale blue) |
| shaftGlow | (230, 176, 80), Neon, transparency 0.55 | | | the cores | the shafts' sleeves |
| sunNeon | (224, 168, 60), Neon | | | back2 | the sun's disc |
| sunCore | (210, 140, 30), Neon, opaque | | | cloudDeep 0.805 | the shafts' cores and the sun gaps: level III's anchor |
| ute, trimGreen | (34, 179, 58) | 0.670 | 0.632 | sky, white walls | the ute's body and cab; the homestead's windows, door and rail (critique B4.1) |
| lightSun, lightWarm, lightSoft | (255, 226, 170), (255, 200, 140), (255, 236, 200) | | | | the lights' colours only |

Checks (calculated): no colour in the pink band (hue 330 to 25 at chroma 0.08 or more); no part under luminance
0.07; one accent family (the green and its dark tint); no blue on any part (the near-whites `cloudShade`,
`cloudDeep`, `recess`, `tankLid` have chroma 0.013 to 0.023). The near-whites sit 0.013 to 0.08 from Star Side's cap
(214, 218, 236): unavoidable for white clouds, and caps are not accents. The bible's mesa red earth (166, 105, 75) was
0.063 from Ember Core's `emberRock`, so the mesa is sandstone (the palette's wall) with red-earth runnels.

### 5.5 The value ladder per level (rendered, vertical faces)

| level | the wall | lightest plain | the darks | the Neon | the light |
|---|---|---|---|---|---|
| III | the cloud wall 0.936 over the dirt 0.53 | the cloud wall | wheel 0.63, rim 0.47, crown 0.62 against the sky | the shafts (warm), the cloud lip | warm-white shafts, 1.2 to 1.4 |
| II | the sky: back4 0.72 to back1 0.88 | sky, the mesa's rim 0.82 | wheel and rim, crown, the mesa 0.74, tower 0.60 | the sun, the horizon line, the hub's lamp | warm, 1.0 to 1.2 |
| I | the land overhead 0.89 (underside), the horizon | the homestead 0.925, the tank's lid | roof 0.66, tower 0.60, tank band 0.53, ute 0.63, gum leaf 0.60 | the horizon band, the globe, the tank's lamp, veranda lamps | gold, 0.8 to 1.0 |

The three levels step by colour temperature and lightness: cool white (III), blue (II), warm gold (I). Phones below
quality 4 have no shadows: the ladder and the Neon carry it.

### 5.6 Neon (ruling 10, critique M3)

Biome 6's pale back5 (242, 154, 58) rendered lemon yellow; its deeper `emberLine` (226, 96, 24) rendered right. So
each warm Neon here is a step deeper and more saturated than the render wanted, and a swatch row is captured before
the first full capture (23.7).

| Neon | part colour | wanted render | status |
|---|---|---|---|
| glowNeon | palette glowPart (255, 246, 220) | white | the lamps, the globe |
| sunEdge | (240, 228, 200) | white | the lips: a white glowing cloud edge |
| horizonGlow | (200, 136, 40) | gold, about (255, 205, 60) | **measure first** |
| sunCore | (210, 140, 30) | gold, about (255, 210, 45) | the shafts' opaque cores and the two gaps: level III's anchor; measure first |
| sunNeon | (224, 168, 60) | warm yellow, about (255, 250, 90) | the sun's disc; measure first |
| shaftGlow | (230, 176, 80), transparency 0.55 | a warm glow round the cores | the sleeves; outside the Neon chart, so judged by eye |

The gold horizon and shaft cores keep level I's and level III's warm steps; the gold stays yellower than Ember Core's
orange line just above (255, 154, 38 rendered).

## 6. The lead: the Topsy Windmill in three sections

`lead.angle` 180. One Model `TopsyWindmill` in Heroes (Atomic, `LF_AllowFloat`; its bounding box reaches the cloud
deck, so the bury test sees 0%). Every part has `Element = "lead"` and `Section` "high", "mid" or "low"; **only the
tank's parts and the globe are `Hung`**. **Its frame:** `Kit.frame(cfg, 180, 88, band bottom)`: along clockwise,
**west** at the south (along < 0 is east, left in the frame); in toward the pit; up band studs.

### 6.1 High: the root, the braces, the stock tank and the globe (level I's focal point)

| part | where (along, in) | heights | size | colour |
|---|---|---|---|---|
| footing plates, 4 | (+-14, +-14) | +119 to +120 | 10 x 1 x 10 | tower |
| legs, 4 | end centres (+-6, +-6) at +85.733 and (+-14, +-14) at +119.5 | +84.39 to +120.85 (calculated corners) | 6 x 6, leaning 15.5 degrees toward the tower's middle | tower |
| foot plates, 4 | (+-6, +-6) | +84.333 to +86.333 | 7 x 2 x 7 (critique minor 3: the legs' tilted ends inside them) | tower |
| brace ring, 4 bars | between the legs (centres +-11.51) | +108 to +110 | 2 x 2 | tower |
| X braces, 8 | two on each side, leg centre to leg centre | +109.0 to +119.0 | 2 x 2 diagonals | tower |
| **stock tank** (Hung) | (0, 0), between the legs | +106 to +120 | octagon 20 | tank |
| tank lid | | +105 to +106 | octagon 21 | tankLid |
| tank band | | +111.5 to +113.5 | octagon 20.8 (0.4 proud) | tankBand |
| corrugation, 8 | one on each flat | +106 to +120 | 1 wide, 0.2 proud, `CutOK` | tankLid |
| tank lamp | on the pit-facing flat | +107 to +109 | 3 x 2, 0.4 proud, `CutOK` | glowNeon |
| **globe** (Hung) | (0, 0), its top in the lid | +101 to +107 | ball 6 | glowNeon |

- Clearances (calculated): the legs' inner corners are 10.7 from the axis at +105 and 11.0 at +106, against the lid's
  10.5 and the tank's 10; the brace ring's inner face is 10.51; the X braces stay 10.75 or more out. Nothing touches.
- v001's cross bar is gone; the tank sits where it was. The cut: only the legs (6 across) cross level I's stops.
- Seen (calculated): at +100 the tank x 0.32 to 0.40, rows 0.36 (top) to 0.48 (lid), the globe to row 0.51, framed by
  the legs (x 0.29 to 0.43) and the braces; at +93 rows 0.30 to 0.42, the globe at 0.46; at +86.3 rows 0.25 to 0.37.

### 6.2 Middle: the platform, the post and the head

| part | where | heights | size | colour |
|---|---|---|---|---|
| platform deck | centred (0, 0) | +83.333 to +84.333 | 22 (along) x 1 x 20 (in) | tower |
| rail posts, 8 | corners (+-10.5, +-9.5) and mid-sides | +84.333 to +86.333 | 1 x 1 | tower |
| rail bars, 4 | the four edges | +85.333 to +86.333 | 1 x 1 | tower |
| platform lamp | **(0, 8)**, against the front bar (critique M6) | +84.333 to +86.333 | 2 x 2 x 2 | glowNeon |
| head post | (0, 2) | +62 to +83.333 | 6 x 6 | tower |
| ladder | the post's pit face | +67.25 to +83.333 | rails 0.6, rungs 4 x 0.4 every 2; 0.4 proud, `CutOK` | tip |
| head | axle from in -2 to 10, at +63.25 | | cylinder 12 long, 8 across, `Round` | tower |

- The post's foot (+62) is inside the head cylinder (half-width 3.8 over 3). The deck spans in -10 to 10; the wheel
  starts at in 10. The lamp and the deck spot (0, -6) are clear of the foot plates (along 2.5 to 9.5) and the post (in
  -1 to 5).
- The asserts: the platform's lamp and rails end at +86.333, the lowest level I stop.

### 6.3 Middle: the wheel (levels II and III)

The wheel's frame: the lead's frame moved to (0, +63.25, 13). Its plane faces the pit; it is 6 deep (in 10 to 16,
rings 72 to 78). Outer apothem 22.5: **+40.75 to +85.75**.

| part | count | geometry | size | colour |
|---|---|---|---|---|
| hub | 1 | ball, centred at in 16 (front to ring 67) | 10 | hubWhite |
| blades | **8** | at **22.5 + 45k** degrees, radius 4 to 10.8 | 6.8 x 6 wide x 6 deep | wheel |
| tips | 8 | radius 10.8 to 16.8 (0.3 into the rim) | **6** x 6 x 6 | tip |
| rim pieces | 12 | centred at 30k degrees, outer apothem 22.5, 12.06 long, 6 deep | 6 thick; **the top piece 2.4**, the bottom piece 3 | rim |

- Every piece is `Round`; the upright rim pieces also `EdgeOK`. Section 3.5 gives the faces against the ruling.
- 8 blades open the wheel: the blades merge into one green ring to radius 7.6 round the white hub, then part into
  wedges of sky about 6 studs wide at the tips.
- Asserted in code: the top piece wholly in +83.3 to +86.333; the bottom piece's bottom at +40.7 or over and its top
  within `minStep` of the deepest level II stop.
- No tail vane (a thin plate the dirt would cut; accepted with ruling 6).

### 6.4 Low: the sun shaft (level III's focal point; critique M4, ruling 5)

| part | where | heights | size | colour |
|---|---|---|---|---|
| **core** | (0, 13): ring 75 | +0.4 to +40.75 | **6 x 6, opaque**, `EdgeOK` (its top meets the bottom rim piece) | **sunCore**, Neon |
| sleeve | round the core | +0.4 to +40.75 | 12 (along) x 10 (in), transparency 0.55, `Sleeve` | shaftGlow, Neon |
| sun gap | round the foot, on floor I | +0.4 to +0.6 | 16 x 12 | sunCore, Neon |
| backing | on the cloud wall at side 180 | +0.4 to +38.667 | 14 wide, **0.6 proud** | cloudDeep |

- The anchor is the opaque gold core, a saturated warm Neon against the cool white wall, with a darker cool column
  (`cloudDeep`, L 0.853 against the wall's 0.991) right behind it in the frame. The sleeve only softens its edges.
- **Light 5** (ShaftLight) in the core at +20. The motes' and glints' hosts stand 1 in front of the sleeve (critique
  M4).
- Seen (calculated): x 0.34 to 0.39; at +32.7 from the dirt to row 0.45 where the wheel begins; at +17 to row 0.31,
  past the cloud lip (0.36), the backing column behind it from the dirt to the lip; at +1 to row 0.18.

### 6.5 What each level sees of the lead

| level | the lead in its frame |
|---|---|
| I (+100 to +86.3) | the silver tank with its green band and the glowing globe between four legs, braces over them |
| II (+75.3 to +43.7) | the wheel's top arc (+75.3), its upper half fanning out of the dirt round the hub (+60), the whole wheel and the tower above it (+43.7) |
| III (+32.7 to +1) | the gold core from the dirt to the wheel, on its dark column; most of the wheel at +32.7, its lower half at +17 |

## 7. The heroes

### 7.1 The Bottle Tree (226, ring 104; all three levels, right of the animal)

Frame `Kit.frame(cfg, 226, 104, band bottom)`. Model `BottleTree` in Heroes (Atomic, `LF_AllowFloat`). Not hung.

| part | heights | size | colour |
|---|---|---|---|
| base | +116 to +120 | octagon 18 | bark |
| bulge | +108 to +116 | octagon 20 | bark |
| belly | +86.333 to +108 | octagon 16 | bark |
| shoulder | +83.333 to +86.333 | octagon 12 | bark |
| **neck** | **+65** to +83.333 | **octagon 8**, its foot inside the 12-ball (radius 5.2 there over the octagon's 4.33): `EdgeOK` (critique minor 2) | bark |
| crown | +50 to +72 | 11 balls: one 12 at +62, six 10 at radius 7 (+56 and +60 by turns), two 8 at (+-3, +54), two 8 at (+-4, +68) | crown (8), crownLight (3) |
| shaft core | +0.4 to +54 | 6 x 6, opaque, its top inside the two low balls (`EdgeOK`) | sunCore, Neon |
| shaft sleeve | +0.4 to **+44** (its top in the window) | 10 x 10, transparency 0.55, `Sleeve` | shaftGlow |
| sun gap | +0.4 to +0.6 | 12 x 12 | sunCore |
| backing | the cloud wall at side 225 | 14 wide, 0.6 proud | cloudDeep |

- **Lights 6 and 7:** CrownLight in the big ball (+62), Shaft2Light in the core (+24).
- Seen (calculated, x 0.62 to 0.69): as v001 (12.1 to 12.3), the crown on its gold core at level III.

### 7.2 The Roof-Down Homestead (152, ring 86; level I, left; critique M5)

Frame `Kit.frame(cfg, 152, 86, band bottom)`. Model `RoofDownHomestead` in Heroes (Atomic, `LF_AllowFloat`), every
part `Hung`.

| part | heights | size | colour |
|---|---|---|---|
| stumps, 6 | +118 to +120 | 2 x 2 at along +-9 and 0, in +-8 | tower |
| veranda deck | +117 to +118 | 22 (along) x 20 (in) | veranda |
| walls | +110 to +117 | 16 x 12 | hubWhite |
| windows, 2 front and 2 side, and a door | +112 to +115 (door +110 to +115) | 4 x 3 (door 3 x 5), 0.2 proud | trimGreen |
| veranda posts, 8 | +110 to +117 | 1 x 1: the corners, the door posts (+-3.5 at the front), mid-sides | hubWhite |
| veranda rail | +114.7 to +115.3 | the front each side of the door, and the two sides | trimGreen |
| veranda roof | +109 to +110 | 22 x 20 | roof |
| main roof, stepped down | +107 to +109, +105 to +107, +103 to +105 | 18 x 14, 14 x 10, 10 x 6 | roof |
| chimney | +102 to +110 | 6 x 6 at along +5, in -3 | tower |
| rainwater tank | +106 to +118 | octagon 8 at **in -14** (the out side, against the deck's back edge) | tank |
| its cone roof, pointing down | +104 to +106 | octagon 6 | roof |
| veranda lamps, 2 | centre +110.75, at the front corners | balls 1.5 | glowNeon |
| budgies, 3 | from +112.1, under the front rail at along -8, -5.5 and 7 (not over the door) | 1 x 1.6 x 1 and a 1 head | pop, cap |

- **Light 8** (VerandaLight) at (0, +112, 6).
- Seen (calculated): at +100 x 0.03 to 0.22, rows 0.33 to 0.49 (the ridge at 0.49), the rainwater tank behind it (x
  0.11); at +93 rows 0.25 to 0.42; at +86.3 rows 0.18 to 0.35; at +75.3 at the top-left (0.06 to 0.25). The mesa (x
  -0.09 to 0.08) now shows beside it, not behind it.

### 7.3 The Hanging Mesa (146, ring 138; levels II and I, left)

Frame `Kit.frame(cfg, 146, 138, band bottom)`. Model `HangingMesa` in Heroes (`LF_AllowFloat`), not hung.

| part | heights | size | colour |
|---|---|---|---|
| rim | +83.333 to +84.333 | 24 x 22 | mesaRim |
| body | +84.333 to +112 (on the rim: no shared plane with it) | 22 x 20 | cliff, tiled on its pit face and sides |
| shoulder | +112 to +120 | 26 x 24 | cliff, tiled |
| runnels, 7 | +84.333 to +112 | 1.5 wide, 0.4 proud: 3 on the pit face, 2 on each side; **`CutOK`** (critique B3.2) | track |
| lamp | centre +83.333 | ball 2, half in the rim's underside | glowNeon |

- **Light 9** (MesaLight) under the rim at +81.5 (bulb unseen).
- Seen (calculated): x -0.09 to 0.08 at level I beside the homestead; at +60 rows 0.06 to 0.34, the land hanging over
  the sky; at +43.7 its rim at 0.21; at +32.7 at 0.13.

### 7.4 The upside-down ute (240, ring 84; level I, right)

As v001, with the windscreen and the two side windows `CutOK` (critique B3.3): flat strips 0.2 proud on the cab. The
body and cab use the new key `ute` (critique B4.1). Every part `Hung`; the lowest is the cab (+107, 12 x 8).

### 7.5 The sun (the backdrop, 210; critique M2, ruling 9)

On ring 160 at side 210, **centre +104** (flat paint, Props):
- disc: an octagon **20** across facing the pit, 0.4 proud, `sunNeon`;
- ring: an octagon **30** across behind it, 0.2 proud, `sunRing` (250, 214, 140): a warm halo, not a pale one that
  vanished on the pale blue (critique minor 5). `fits()`: 15 of 20.56;
- two glitter emitters in front of it (17).

Seen (calculated, x 0.53 to 0.57 for the disc): at +60 rows 0.29 to 0.37, **0% behind the 4-stud animal** (v001: 62%);
at +43.7 rows 0.22 to 0.30, 0%; at +32.7 rows 0.18 to 0.26; at +17 0.11 to 0.19; at +75.3 67% behind the animal (the
wheel's top arc carries that frame). A 10-stud animal leaves it clear (x 0.61). Level I: under the dirt or behind the
animal. The disc's top touches the horizon band (+110 to +118): the sun at the far side's horizon.

## 8. The cloud wall, the cloud tops and the animal spots

### 8.1 Wall III, the cloud wall (ring 112, level III)

The cliff is `cloud` and untiled (ruling 2). Everything on it is flat paint:
- **Billows:** on each side but the two backing sides, two stepped humps (seeded, `seed + side index`): along -8 to 8,
  at the height pair (+4, +20) or (+12, +28); each hump a `cloudDeep` base 12 x 2 and three `cloudShade` steps 12 x 3,
  8 x 2, 4 x 2, all **0.4 proud**. On the alcove's side the pair is (+12, +28), clear of the alcove (to +9.4).
  `fitsSpan()` on each (14 of 14.25).
- **Backing columns** at sides 180 and 225: `cloudDeep`, 14 wide, from the cloud deck to the lip's foot, **0.6 proud**,
  behind the two shafts (6.4, 7.1).
- One model per side (`CloudWall_<side>`, `LF_AllowFloat`, `LF_AllowBury`).

### 8.2 The cloud tops (the fall and the pass)

- **Floor II, puff clusters** (12, every 30 degrees, ring 117): three blocks each, every one 6 or more across and **1
  high**: `cloud` 8 x 6 and 6 x 6, `cloudShade` 6 x 6. Tops +43.667, flush with the deepest level II stop, so no stop
  cuts them (v001's 1.333-high puffs and their 5- and 4-wide blocks would have crossed it).
- **Floor I, puff shadows** (8, at 130, 195, 212, 270, 300, 20, 60, 100, rings 80 to 100): two flat `cloudShade` blocks
  each, 0.2 thick.
- The two sun gaps (6.4, 7.1).

### 8.3 Animal spots (9)

| spot | where | top |
|---|---|---|
| AnimalSpot_Alcove1 | `Biome.alcove` on the cloud wall at 150 (ledge +1.0; recess `cloudDeep` 0.4, arch `cloudShade` 0.6 proud) | +1.0 |
| CloudEast, CloudWest, CloudNorth | floor I: 160 ring 96, 250 ring 96, 330 ring 94 | +0.4 |
| BankEast, BankSouth, BankWest, BankNorth | floor II: 140 ring 136, 200 ring 140, 262 ring 136, 40 ring 136 | +42.667 |
| WindmillDeck | the platform's deck at **(0, -6)**, between the legs, clear of the post (critique M6) | +84.333 |

## 9. Flow

1. **The two sun shafts** (180 and 226): gold cores in warm sleeves rising from glowing gaps in the cloud deck to the
   wheel and the crown.
2. **The windmill's pipe** across the ground overhead: 2 x 2 at +118 to +120, from the stock tank (180, ring 88) by
   (166, ring 100) to the rainwater tank (152, ring 100). Model `WindmillPipe`, `LF_AllowOverlap` (critique B2.3).
3. **The red-earth track**: `track` strips 4 wide and 0.2 deep under the slab, through (246, 92), (232, 118), (204,
   120), (186, 112), (164, 108), (152, 102), each run stretched by half its width so the bends close.
   `LF_AllowOverlap` (paint: gum trunks and posts stand through it). Three fence runs follow it (10.2).

## 10. The ceiling: the land overhead, and what hangs

### 10.1 The land

The slab's underside in `ceiling` (mid sand) with our soft tile (`ceilingTile = true`). Under the preset it renders at
about L 0.89: sunlit from below. The red-earth track and tufts break it up.

### 10.2 What hangs from it (the Floating folder; every part at +101 or higher, R3)

Built in code, each a model pivoted at its lowest point (critique B1).

| piece | count | parts each | geometry |
|---|---|---|---|
| gum clumps | 7: (160, 118), (174, 134), (184, 150), (196, 122), (207, 140), (216, 120), (236, 128) | 20 | three gums at (0, 0), (6, 2) turned 40 and (-4, 5) turned -25, their crowns 0, 1 and 2 lower: a white trunk 2 x 2 to the ceiling, two branches 1.5 x 5 tilted 30 degrees with their **lowest corner at +110** (asserted), a crown of three stepped `gumLeaf` blocks 10 x 4 x 8, 8 x 3 x 6, 6 x 2 x 6 (bottom +101 to +103, asserted); two tufts at the roots |
| snagged cloud puffs | 3, on clumps 2, 5 and 7 | 1 | `cloud` 6 x 4 x 6 touching the first gum's crown |
| fence runs | 3: 188 to 202 at ring 108, 162 to 170 at ring 104, 244 to 252 at ring 112 | 14 | six posts 1 x 5 x 1 (+115 to +120), two rails 0.6 (+116.5, +118.5), three budgies under the lower rail (+113.6 to +116.2) |
| drum mailbox | 1, at **238 ring 104** | 3 | a post (+113 to +120), a drum 3 x 3 x 4 (+110 to +113) in `hubWhite`, a `pop` flap |
| track, pipe | 1 each | 5, 2 | section 9 |
| tufts | 2 beside the homestead | 1 | saltbush 3 x 2 x 3, grass 2 x 3 x 2 (+117 to +120) |

## 11. The fall view and the pass (calculated)

**The fall (shovel +80, camera +90, 14 north, 37.6 degrees down):**
1. **The wheel** fills the middle (x 0.39 to 0.61, rows 0.0 to 0.40), seen from above and in front: green blades, white
   tips, the dark rim, the white hub.
2. **The glowing cloud lip** is a ring across the frame (rows 0.28 at 180 to 0.37 at 135 and 225): the level mark.
3. **The cloud deck** below it (rows 0.37 to 0.64), white with flat puff shadows, the lead's sun gap glowing at its
   middle (row 0.61); the pit-edge lip glows at row 0.64.
4. **The sky** at the top (ring 160: +42.667 at row 0.21, +60 at 0.12): the deep and mid blues under the cloud bank's
   white edge. "Falling into the sky."
5. The tree's crown at the right (x 0.75 to 0.97), mostly under the HUD's right fifth; the mesa's rim at the top-left.

**The pass (shovel +95, camera +105):** the platform (row 0.15) and the wheel (0.17 to 0.49) at the centre, the lip ring
(0.36 to 0.46), the deck (0.46 to 0.70) and its gap (0.66), the sky band (0.10 to 0.27), the mesa's rim (x 0.23, 0.12).

The land overhead and its hung pieces are above both cameras: the fall never sees them. The stops do.

---

## 12. The stop frames (calculated)

Desktop 16:9, side 5, 4-stud animal (x 0.45 to 0.56, top row 0.37). Rows from the top; the dirt's far edge is at
row 0.51. Sections 12.2 and 12.3 stand as v001 except where the rows below say otherwise.

### 12.1 Level I (dirt to ring 160)

| stop | left | centre-left: the lead | right |
|---|---|---|---|
| **+100** | homestead x 0.03 to 0.22, rows 0.33 to 0.49; the mesa beside it (x -0.09 to 0.08) | **the stock tank** x 0.32 to 0.40, rows 0.36 to 0.48, the globe under it to 0.51, the legs either side (x 0.29 to 0.43), braces 0.38 to 0.44 | tree x 0.63 to 0.69, rows 0.38 to 0.51; ute x 0.71 to 0.79, 0.36 to 0.47; gum crowns 0.44 to 0.51 |
| behind | the Neon horizon band at rows 0.44 to 0.47 and back1 to the dirt | | |
| +93 | homestead 0.25 to 0.42 | tank 0.30 to 0.42, globe to 0.46 | tree 0.34 to 0.51; ute 0.31 to 0.41; horizon 0.41 to 0.44 |
| +86.3 | homestead 0.18 to 0.35 | tank 0.25 to 0.37, globe to 0.41 | tree 0.29 to 0.51; ute 0.25 to 0.35; horizon 0.38 to 0.41 |

The focal point: the silver tank and its glowing globe, a solid lit mass 20 across in the middle of the lead, beside
the white house (critique M5).

### 12.2 Level II (dirt to ring 160)

| stop | left | centre-left: the lead | centre and right |
|---|---|---|---|
| **+75.3** | mesa rows 0.18 to 0.45; homestead at the top | the wheel's top arc rows 0.43 to 0.51; legs 0.12 to 0.44; tank 0.16 to 0.28; globe 0.33 | the sun mostly behind the animal (67%); tree shoulder 0.45; horizon 0.34 to 0.37; gums 0.32 to 0.38 |
| **+60** | mesa rows 0.06 to 0.34 | **the wheel's upper half** fanning out of the dirt, x 0.24 to 0.47, rows 0.30 to 0.51, hub 0.49 | **the sun** rows 0.29 to 0.37, clear over the animal's head; tree crown 0.44 to 0.51, neck to 0.35; horizon 0.27 to 0.31; gums 0.21 to 0.31 |
| +43.7 | mesa rim 0.21 | **the whole wheel**, rows 0.16 to 0.51, hub 0.35 | the sun 0.22 to 0.30; the whole crown 0.33 to 0.47; horizon 0.21 to 0.24 |

### 12.3 Level III (dirt to ring 112)

| stop | left | centre-left: the lead | centre and right |
|---|---|---|---|
| **+32.7** | mesa rim 0.13 | the gold core from the dirt to 0.45, **the wheel** 0.06 to 0.45 (its top 4 studs under the HUD), hub 0.26 | the sun 0.18 to 0.26; the tree's core to 0.38 into the crown (0.26 to 0.40); the cloud lip 0.44 to 0.46 across |
| +17 | | the core to 0.31, past the lip (0.36), its dark backing column behind it; the wheel's lower half 0.12 to 0.31 | the sun 0.11 to 0.19; the crown 0.16 to 0.30 on its core; the cloud wall 0.37 to 0.51 with billows |
| +1 | the alcove (x 0.07, rows 0.46 to 0.51) | the core to 0.18, the wheel's bottom rim on it | the crown 0.06 to 0.20; the sun at the HUD's edge (0.05 to 0.13); the cloud wall 0.28 to 0.51 |

Two gold cores on dark cool columns hold up the lead's wheel (left) and the tree's crown (right), the white cloud wall
under them, the red-brown dirt in front.

### 12.4 Other animals and the phone

- **10-stud animal** (x 0.44 to 0.59, top row 0.30): the hub moves to x 0.43 to 0.44, so the wheel's west half is
  behind the animal; its east half, the tower, the shaft and the tank stay clear. The sun moves to x 0.61, right of the
  animal (at most 3% hidden), the crown to x 0.71 to 0.73.
- **Phone (844 x 390):** the wheel x 0.28 to 0.47, the homestead from 0.03, the crown 0.58 to 0.66 (left of the luck
  card), the sun 0.54 (rows 0.26 to 0.39 at level II, under the title's rows), the ute to 0.74 (level I only, under the
  card's rows), the mesa 0.09.
- The fall frame's tree crown is x 0.75 to 0.97, mostly under the HUD's right fifth (critique minor 10).

## 13. Light per level (R5)

Nine PointLights, shadows off, all on the lead and the heroes, plus the landing's: **10 of 12**. Each bulb is
`Biome.light`'s 1-stud Neon cube made unseen (Transparency 1); `B7.cutRisks` skips it.

| # | name | level | where | colour | range | brightness |
|---|---|---|---|---|---|---|
| 1 | GlobeLight | I | lead (0, +104, 0), in the globe | lightSun | 28 | 1.2 |
| 2 | TankLight | I | lead (0, +108, 12), before the tank's lamp | lightWarm | 16 | 0.8 |
| 3 | PlatformLight | I/II line | lead (0, +85.333, 8), in the platform lamp | lightSun | 24 | 1.0 |
| 4 | HubLight | II | lead (0, +63.25, 16), in the hub | lightSun | 30 | 1.2 |
| 5 | ShaftLight | III | lead (0, +20, 13), in the core | lightSun | 30 | 1.4 |
| 6 | CrownLight | II, III | tree (0, +62, 0) | lightSoft | 24 | 1.0 |
| 7 | Shaft2Light | III | tree (0, +24, 0) | lightSun | 26 | 1.2 |
| 8 | VerandaLight | I | homestead (0, +112, 6) | lightWarm | 22 | 1.0 |
| 9 | MesaLight | II | mesa (0, +81.5, 0) | lightSoft | 22 | 0.8 |

`B7.build` asserts lights (the landing's included) <= 12 and emitters <= 30.

## 14. Level marks

1. **The glowing cloud lip** at +42.667 (ring 111): from level III it is the cloud wall's lit top edge; from the fall a
   ring across the frame. The pit-edge lip at +0.4 is a second, smaller ring.
2. **The I/II line:** the windmill's platform, the mesa's pale rim and the tree's shoulder all end on +83.333 to
   +86.333.
3. **The horizon band** (+110 to +118): level I's lit line under the land.
4. **The flow steps once per level:** shafts (III), the wheel (II), the land's root (I).
5. `nextMarker.neon[7] = { "glowPart", 1 }` (ruling 4): biome 6's notch shows a white panel in its last 12 studs
   before Upside Outback opens.

---

## 15. The kit and the groups

`ReplicatedStorage.WorldKit.UpsideOutback` holds the floor models only, round rows as ConfigB06, each pivoted at its
bottom centre and placed by `Biome.groups`:

| model | parts |
|---|---|
| BankPuff | three blocks 1 high: `cloud` 8 x 6 and 6 x 6, `cloudShade` 6 x 6 |
| DeckShadow | two flat `cloudShade` blocks 0.2 thick: 14 x 8 and 8 x 6 |

Groups: **BankPuffs** at 12 places on terrace 2 (ring 117), **DeckShadows** at 8 on terrace 1 (8.2). The hung pieces
(gum clumps, fences, the mailbox, the track, the pipe, tufts) are built in code at their places, each a model with
`Art.pivotBottom` (v001's hang rows with a top pivot are gone: critique B1).

## 16. The backdrop

Seven bands on ring 160, top first (`backdrop.bands`):

| band | heights | colour |
|---|---|---|
| 1 | +118 to +120 | back1 |
| 2 | **+110 to +118** | **horizonGlow, `neon = true`** |
| 3 | +98 to +110 | back1 (the warm pale horizon) |
| 4 | +84 to +98 | back2 (pale blue) |
| 5 | +68 to +84 | back3 (light blue) |
| 6 | +54 to +68 | back4 (mid blue) |
| 7 | +42.667 to +54 (34 / 3) | back5 (deep blue) |

2 + 8 + 12 + 14 + 16 + 14 + 34/3 = 232/3 = 120 - 128/3. No tile on the sky. The horizon glows right under the land,
"the sun below lighting the far side's horizon"; the deepest blue is just over the cloud bank, the way out into
space.

**Paint on it** (Props, 0.4 proud, `fits()` on ring 160): the sun (7.5) and **seven flat cloud banks**, each three
stacked `cloud` blocks 30 x 4, 20 x 3, 10 x 3 with a `cloudShade` strip 30 x 1 under them, at (135, +80), (150, +60),
(165, +92), (195, +90), (225, +64), (240, +92), (255, +70) (the block's bottom), each at its side's middle (15 of
20.56). None on side 180, behind the wheel's white tips (critique minor 5).

---

## 17. Particles (20 emitters, R5)

Built-in textures only. Every end size 0.8 or more. Rising particles are asserted to end by +116.

| set | count | host | spec |
|---|---|---|---|
| shaft motes | 2 | **1 in front of each sleeve** (critique M4), +2 | sparkle, up, speed 6 to 8.5, lifetime 3.5 to 4.5 (ends +40.7), sunCore to tip |
| shaft glints | 2 | 1 in front of each sleeve, +22 | sparkle, spread 180, slow |
| hub glint | 1 | 1 in front of the hub, +63.25 | sparkle, rate 1 |
| gum leaves | 4 | (165, 112), (196, 130), (222, 130), (245, 112) at +90 | sparkle in gumLeaf and grass, up, ends +111.4 |
| cloud wisps | 6 | ring 115, +44.5, at 140, 165, 190, 215, 240, 265 | smoke in cloud, slow, size 6 to 9 |
| deck wisps | 3 | ring 90, +1.5, at 150, 165, **230** (not 205, in the animal's patch; critique minor 9) | as the cloud wisps |
| sun glitter | 2 | ring 156, +104, along +-8 at 210 | sparkle, slow, spread 180 |

## 18. The ambience preset ("UpsideOutback", the bible's "Sun below")

Every key of the family is given, so nothing is inherited from Ember Core.

| key | value | why |
|---|---|---|
| ClockTime, GeographicLatitude, GlobalShadows | 12, 23.5, false | the underground rule |
| Brightness | 1.0 | the bright interlude between Ember Core (0.3) and Star Side |
| Ambient = OutdoorAmbient | (222, 214, 204) | warm neutral: vertical faces keep their colours (the cloud wall 0.94, the sky bands their own) |
| ColorShift_Top | (180, 200, 224) | cloud tops a cooler, softer light |
| ColorShift_Bottom | (255, 200, 140) | the warmest light on faces that point down: the land, the hung pieces' undersides |
| EnvironmentDiffuseScale, EnvironmentSpecularScale, ExposureCompensation | 0, 0, 0 | the Neon chart's condition |
| Atmosphere | Density 0.12, Offset 0.05, Color (214, 232, 248), Decay (164, 200, 236), Glare 0, Haze 0.08 | a thin pale-blue haze (lesson 5: Density 0.15 or less, Haze 0.1 or less) |
| grade | Brightness 0, Contrast 0.14, Saturation 0.2, Tint (255, 252, 246) | inside the family (0.12 to 0.16, 0.15 to 0.25) |
| Bloom | Intensity 0.5, Size 24, **Threshold 1.5** (critique minor 6: 1.7 was above every preset) | Sudsy Springs' line: the Neon blooms; the cloud tops (luminance about 1.58 by the light model) only softly. Tune at the first capture |

Tuning order at the first capture: the cloud wall's render (about L 0.90 measured), then Brightness (the land's
underside lit but under the horizon band), then the threshold, then the Neon swatches (5.6).

---

## 19. Streaming

`ModelStreamingMode = Atomic` for `TopsyWindmill`, `BottleTree` and `RoofDownHomestead` (`atomic` is a set, as
biome 6). The wheel and the tree must arrive whole on a fast fall.

---

## 20. The budget (calculated estimate)

Counted from the code (`ConfigB07`, `Biome07`):

| part of the biome | parts |
|---|---|
| shell (BiomeBuild): slab 76, trim 117, floor I lip and top 149, cloud wall 24, cloud bank lip and top 144, backdrop 168, landing 22 | about 700 |
| lead: high 46 (plates 4, legs 4, foot plates 4, braces 12, tank 21, globe 1), middle 54 (deck, rails 12, lamp, post, ladder 9, head, blades 8, tips 8, rim 12, hub), low 3 | 103 |
| tree 34, homestead 46, mesa 10, ute 16 | 106 |
| cloud wall: billows 176, backing 2, alcove 3 | 181 |
| cloud tops: puffs 36, deck shadows 16 | 52 |
| sky paint: sun 8, cloud banks 28 | 36 |
| the land: gum clumps 140, puffs 3, fences 42, mailbox 3, track 5, pipe 2, tufts 2 | 197 |
| light bulbs 9, emitter hosts 20, spot pads 9 | 38 |
| **total** | **about 1,410 parts** |

v001's skin (26) is gone. Biome 6's estimate ran about 25% under its count, so expect up to about 1,750: under biome
6's 2,217. About 1,700 instances. Lights 10 (cap 12), emitters 20 (cap 30), 9 AnimalSpots (8 to 12).

## 21. Config and splices

### 21.1 `gen/ConfigB07.luau`: the keys (as written)

- Identity and shell: `index`, `key`, `name`, `folder`, `seed` (707), `strongTile` (false), `ceilingTile`, `terraces`,
  `capTop`, `capLip`, `capLipColor`, `capLipNeon`, `cliffColors`, **`untiledCliffs`**, `backdrop`, `trim`,
  `nameSides`, `wallMargin`.
- The Drop: `drop = { stops, reach = { 112, 160, 160 }, thin, wallGap, walls, capFace = { [1] = 111 }, edges, flat,
  minStep, wallStuds, roundTilt = 20 }`; `hangFloor`, `hangThin`, `clear`, `smokeClear`.
- `colors` (5.3, 5.4; with `ute` and `trimGreen`, critique B4.1), `atomic`, `heroesOnly`, `limits`.
- Pieces: `lead = { angle, ring, tower = { deck, footPlate, legs, plates, braceRing, xBraces, rails, lamp, post,
  ladder, head }, tank, globe, wheel, shaft, gap, deckSpot, lights }`, `tree`, `homestead`, `mesa`, `ute`, `sun`,
  `skyClouds`.
- Walls and floors: `cloudWall = { proud, base, steps, along, heights, alcoveHeights, backing }`, `alcove`, `alcoves`,
  `alcoveLedge`, `spots`, `kit`, `groups`, `placements`.
- The land: `ceiling = { gums, fences, budgie, mailbox, track, pipe, tufts }`.
- Effects: `texture`, `host`, `effects`, `particles`.

### 21.2 The splices (made 2026-12-08, minimal; backups `art/world/versions/*_pre_b07_2026-12-08.luau`)

1. **`gen/BiomeBuild.luau`** (ruling 2; its working copy is CRLF and stays so): in the terrace loop's cliff block,
   - old: `Art.tileWall(cfg, e.part, "Back", strong, uu, e.from + hh)` inside the `ringFace` loop;
   - new: a comment, `local tiled = not (B.untiledCliffs ~= nil and B.untiledCliffs[i] == true)` before the loop, and
     the same call wrapped in `if tiled then ... end`.
   Absent, `tiled` is true and every cliff is tiled as before: biomes 1 to 6 build unchanged.
2. **`gen/WorldConfig.luau`:** `[7] = { "glowPart", 1 }` added to `Shared.nextMarker.neon` (and its comment);
   `Config.BuiltBiomes = 7`; a BIOME 7 banner and `Config.B07 = require(script.Parent.ConfigB07)` after `Config.B06`.
   With `BuiltBiomes = 7` SharedBuild moves the bottom cap under biome 7 (top -912, Star Side's cyan cracks), starts
   biome 6's notch back 12 over its band bottom with the white marker, and the rail, ruler and checks reach biome 7.
3. **`gen/Dev.luau` `MODULES` and `gen/_load.luau`'s list:** `ConfigB07` after `ConfigB06`, `Biome07` after `Biome06`.
4. **`gen/BiomeAmbience.luau`:** "UpsideOutback" appended to `Ambience.order`; the preset after EmberCore (record:
   `research/phase3/impl/b07_ambience.luau`).
5. BiomeZones and BiomeRevealData are generated in Studio from `Ambience.order` and `BuiltBiomes`; no source edit.

## 22. The generator (`gen/Biome07.luau`)

### 22.1 Outline (as written)

1. Helpers from Biome06: `look` (Neon for `glowNeon`, `sunEdge`, `horizonGlow`, `sunNeon`, `sunCore`, `shaftGlow`),
   `flag`, `ball`, `span`, `octagon`, `flatOf`, `rows`, `roundKit`, `atomic`, `sideOf`, `fits`, `fitsSpan`, `emit`
   (with the rising check), `host`, `lamp`, `spot`. New: `disc` (an octagon facing the pit), `between` (a square bar
   from point to point), `bar` (a level bar), `mark` (an attribute on a part or a list), `budgie`.
2. `B7.build(cfg)`: the shell and the landing (BiomeBuild); folders Heroes, Props, Flow, Floating, Markers, Lights;
   `lead`, `tree`, `homestead`, `mesa`, `ute` always; unless `heroesOnly`: `cloudWall`, `Biome.groups` (the floor
   kit), `sky`, `animalSpots`, `landDressing` (gum clumps, fences, mailbox, track, pipe, tufts), `air`. Then
   `LF_AllowFloat` and `LF_AllowOverlap` on every bulb, the light and emitter asserts, `Biome.markers`.
3. Asserts: colour keys; spans, octagons and discs have size; every wall piece fits; the platform ends by the lowest
   level I stop; the wheel's top and bottom pieces in their windows; the gum branches at +110 or higher and the gum
   crowns at +101 or higher; every billow on the cloud wall; the rising particles end by +116; lights <= 12, emitters
   <= 30.

### 22.2 `B7.cutRisks(root, cfg)` (dev; changes nothing)

Biome 6's check with four changes: reach, walls and edges from `B.drop` (rings 112, 160, 160); the cap's face only
where `drop.capFace[k]` is given (level III, ring 111); parts with `Sleeve` skipped (ruling 5); **a `Round` part skips
rule 2 when its `levelTilt` (the least angle of its faces from level) is `drop.roundTilt` (20) or more, and a
Cylinder always** (ruling 1). Attributes read: `CutOK`, `EdgeOK`, `Hung`, `Across`, `Round`, `Sleeve`. **Acceptance: an
empty list.** Calculated against the code: blades and tips 22.5 degrees, rim pieces 30 (upright ones `EdgeOK`, level
ones in the windows), every Hung part at +101 or over and chunky under +110, every cut part 6 or more across or
`CutOK`, balls or mounted paint.

## 23. Checks and acceptance

1. `Dev.run("biome", 7)` builds with no assert. Biomes 5 and 6 rebuilt to check their signatures after the BiomeBuild
   edit (the world session).
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 overlaps, markers (BiomeNameplate 5, ElevatorStop 1,
   BiomeLanding 1), **9 AnimalSpots**, the audit (float, bury, **pivots**); self-test 8 of 8.
3. `budgetReport`: lights 10, emitters 20.
4. `B7.cutRisks` empty.
5. FloorEdges "B07: L1 clear; L2 clear; L3 clear".
6. Captures with DropShots (tilt 15, side 5, the 4-stud stand-in, HUD zones drawn): the fall to +17, the pass, and the
   stops +100, +93, +75.3, +60, +43.7, +32.7, +17, +1. Compare with section 12.
7. **A Neon swatch row first** (`sunEdge`, `horizonGlow`, `sunCore`, `sunNeon`, `shaftGlow`, `glowNeon`) under the
   preset, before the full capture (critique M3); retune a colour that renders lemon or white.
8. The council's evidence names the crust (Ember Core's near-black dirt), the dirt and the stand-in as fixed.
9. One council, at most one fix round (brief v4).

## 24. Open questions for the world session

v001's nine are answered (0.2). Left:
1. **The Neon colours** (5.6) are a calculated step deeper, not measured: the swatch row decides them (23.7).
2. **The land's value against the bible** (critique minor 7): by the light model the land's underside renders at
   about L 0.89, a step under the lit cap (0.99) but brighter than the bible's 0.70 to 0.75; the crown (0.656) is as
   dark as the wheel (0.670). Both listed in 25 for Max; a darker `ceiling` is a one-key change if the captures read
   flat.
3. **Not run:** no Luau compiler here; the first `Dev.run("biome", 7)` is the compile check. Section 27 lists what I
   am least sure compiles.

## 25. What changed against the bible

1. **The cross-section is on the level lines:** the cloud deck at +0.4 (was the cloud bank +8 and the cloud sea +2),
   the cloud bank at +42.667 from ring 112, open sky above; no hanging cliff on ring 128 and no far plain. The hanging
   land survives as the Hanging Mesa and the land overhead.
2. **No sky notches** (nothing to notch): the sky shows at levels I and II over the whole arc.
3. **The windmill:** at ring 88 (was 94); its wheel 45 across with 8 chunky blades (was 56 with 18), hub +63.25 (was
   +44); a single post below the platform; the platform on the I/II line; **no tail vane**; the tower in `tower`
   (the cap darkened), because cream legs merged with the pale sky and the lit land.
4. **The lead's low section** is a sun shaft from the cloud deck to the wheel (the bible's sun shafts, now two, under
   the wheel and the tree's crown), with gold opaque cores.
5. **The stock tank** is 20 across (was 28), part of the lead, hung between the tower's legs (was beside the root).
6. **The Bottle Tree** at 226 (was 220), its trunk `bark` (darker than the bible's pale grey), its crown darker
   (`crown`, now about as dark as the wheel); it reaches all three levels.
7. **The homestead** at 152 ring 86 (was 140 ring 110) and 18 tall in the hung band (was about 50); **the ute** at
   240, nose to the pit; the mailbox at 238.
8. **The Hanging Mesa** at 146 (was 270), in sandstone with red-earth runnels, its rim on the I/II line, no gums under
   it.
9. **The sun** at 210, centre +104 (was low in the deepest blue to the south-west, which the cloud bank now hides).
10. **The horizon band** (+110 to +118) is Neon gold.
11. **The land renders at about L 0.89** under the warm bottom light (the bible: 0.70 to 0.75, "never the brightest
    field"): still under the lit clouds and cap.
12. **No compass pieces and no windsock** (brief v2 retired them).
13. **The cloud wall is untiled** through a new BiomeBuild key (the bible: no checker on the clouds).

## 26. The critique's 20 items and what v002 did

| # | item | v002 | where |
|---|---|---|---|
| B1 | Hung kit models pivot at their top: the audit fails | Fixed: no hang-row kit; every hung piece is built in code as a model with `Art.pivotBottom` (bottom centre) | 3.6, 10.2, 15 |
| B2 | Overlaps: fence through a gum, the mailbox in the tree's keep-out, the pipe | Fixed: fences re-placed (gaps 0.8 to 2.3, calculated), the mailbox to 238 ring 104, the pipe `LF_AllowOverlap` | 4, 9, 10.2 |
| B3 | `cutRisks` cannot be empty | Fixed: 6-long tips on 8 blades; runnels and the ute's glass `CutOK`; branches' lowest corner +110 (asserted); the platform budgies dropped | 3.2, 3.4, 6.3, 7.3, 7.4 |
| B4 | The first build asserts | Fixed: `ute` and `trimGreen` in the colours; the rule 1 assert only on listed pieces; Biome07 has its own wall helper; `alcoves` names the terrace | 3.2, 3.6, 5.4 |
| M1 | The asked ruling too broad | Fixed: the top rim piece 2.4 thick (both faces in the I/II window); the ruling as granted (20 degrees), blades at 22.5 | 3.5, 6.3 |
| M2 | The sun behind the animal at +60 | Fixed: centre +104, disc 20, ring 30: 0% hidden at +60 and +43.7 | 7.5, 12.2 |
| M3 | Warm Neons too pale | Fixed: each a step deeper and more saturated; a swatch row first | 5.6, 23.7 |
| M4 | Level III's focal point a pale glow on white | Fixed: an opaque 6 x 6 gold core in each sleeve, a `cloudDeep` column behind each shaft, the motes' hosts outside the sleeves | 6.4, 7.1, 8.1, 17 |
| M5 | Level I's lead a thin lattice; the house half off-screen | Fixed: the stock tank 20 across with a 6 globe between the legs; the homestead to 152 ring 86, its rainwater tank on the out side | 6.1, 7.2, 12.1 |
| M6 | The legs fill the deck spot and the platform lamp | Fixed: the spot at (0, -6), the lamp at (0, 8) | 6.2, 8.3 |
| m1 | The skin's `ringFace` call | Moot: no skin (ruling 2) | 8.1 |
| m2 | The neck shows below the balls | Fixed: an octagon 8 ending at +65 inside the 12-ball | 7.1 |
| m3 | The legs' tilted ends | Fixed: foot plates 7 x 2 x 7; the lowest corner +84.39 (calculated) | 6.1 |
| m4 | `Hung` on the whole high section | Fixed: only the tank and the globe | 3.4, 6 |
| m5 | White on white behind the wheel; the pale sun ring | Fixed: no cloud bank on side 180; the ring warm (250, 214, 140) | 7.5, 16 |
| m6 | Bloom 1.7 | Fixed: 1.5, Sudsy Springs' line | 18 |
| m7 | The land and the crown against the bible | Listed for Max | 24, 25 |
| m8 | The alcove's recess and arch alike | Fixed: the recess `cloudDeep` | 5.3, 8.3 |
| m9 | Deck wisps in the animal's patch | Fixed: 205 moved to 230 | 17 |
| m10 | Numbers to correct | Fixed in 7.2, 12.4; the platform budgies are gone | 7.2, 12.4 |

## 27. What I am least sure compiles or runs (stage 2, read by hand only)

1. **The head cylinder** (`Shape = Cylinder` set after `Kit.box`, then its size set again): Kit.cylinder sets them in
   that order too; if Studio resizes a cylinder on the shape change, the second size call restores it.
2. **`between()`** builds `CFrame.fromMatrix(middle, x, y)` with `x` made square to `y`; correct by hand for the legs
   and X braces (calculated corners in 6.1), but a parallel `side` would divide by zero (none is).
3. **`(d :: any).Shape`** and the `levelTilt` test in `B7.cutRisks`: mirrors Biome06; the `math.acos(math.clamp(...))`
   guard keeps the dot product in range.
4. **Mixed rows in the config** (`{ 8, 65, 256 / 3 - 2, true }`, the tufts' `{ "saltbush", 3, 2, 3, 3, -4 }`): Luau
   reads them as `any` through `cfg`, as ConfigB06's kit rows; no annotation forces a type.
5. **The tilted gum branches** are placed by `CFrame.Angles(0, 0, s * tilt)` after the offset; their lowest corner is
   asserted from the same numbers, not measured on the built part.
