# Biome 7, Upside Outback: build spec v001

- **Date:** 2026-12-07. Stage 1 of the CP3b brief (`research/phase3/impl/CP3B_BRIEF.md`, v4 section first). An
  adversarial critic reads it next; stage 2 revises it to v002 and writes the code.
- **Designed for:** the game's stop pose (`DropShots.stopPose`, tilt 15, side 5) at the final stops: **level I +100 to
  +86.3**, **level II +75.3 to +43.7**, **level III +32.7 to +1**, and the fall (shovel +80 before a +17 stop) and the
  pass (shovel +95, no dirt). No other camera is designed for.
- **Template:** biome 6 as Max accepted it (`gen/ConfigB06.luau`, `gen/Biome06.luau`, spec v003): its helpers, its
  `cutRisks`, its wall paint, its lights and emitter asserts.
- **Files (stage 2):** `gen/ConfigB07.luau` (every number), `gen/Biome07.luau` (the generator and `B7.cutRisks`), the
  preset snippet `research/phase3/impl/b07_ambience.luau`, and the splices of section 21 as exact old and new text.
- **Numbers:** "calculated" means the scripts in the session scratch folder `b07v1\` (`geo.py` copies
  `DropShots.stopPose` and the projection used for biome 6; `frames2.py`, `frames3.py` the stop frames; `fall.py` the
  fall and the pass; `ok.py`, `cols2.py`, `light.py` the colours and the light model). Nothing is measured in Studio.

---

## 0. Decisions on one screen

1. **Two terraces on the level lines, then open sky.** Floor I, the cloud deck (+0.4, rings 64 to 112). The cloud
   bank (+42.667, rings 112 to 160), whose face on ring 112 is wall III, **the cloud wall**. No third terrace: from
   +42.667 to the ceiling the backdrop on ring 160 is open sky. So level III's dirt runs into the cloud wall, and the
   dirt of levels II and I runs out to the sky on ring 160.
2. **The land is overhead:** the ceiling slab (+120) is the far side's ground, sunlit from below. Everything that
   hangs from it ends at +101 or higher (R3), except three pieces that hang down to a level line on purpose: the
   windmill, the Bottle Tree and the Hanging Mesa (section 3.4). The two sun shafts stand on the cloud deck.
3. **The lead, the Topsy Windmill at 180, in three sections.**
   - High (level I): the tower's root in the ground overhead, two brace levels, a glowing lamp globe and the stock
     tank (the globe and the tank hung; the legs run on down to the platform).
   - Middle (level II): the tower's legs, the railed platform on the I/II line (+83.333 to +86.333), the head and a
     **45-stud wheel** (+40.75 to +85.75) whose top and bottom sit in the edge windows.
   - Low (level III): a warm **sun shaft** rising from a glowing gap in the cloud deck straight up to the wheel's
     rim.
4. **Heroes:** the **Bottle Tree** (226, right of the animal; all three levels, with its own sun shaft under its
   crown); the **Roof-Down Homestead** (148, left; level I, hung); the **Hanging Mesa** (146, left; levels II and I,
   sandstone, its rim on the I/II line); the **upside-down ute** (240, right; level I, hung); **the sun** on the
   backdrop (210, centre +92: right of the wheel, over the animal's head at level II).
5. **Level I's focal point** is a row of big hung shapes in +101 to +120 against a **Neon horizon band** (+110 to
   +118) under the game's dark crust: the house roof-down, the stock tank, the windmill root with its lamp globe, the
   tree's belly, the ute. Each steps from its neighbour by 0.13 or more in value, or by hue where it is closer
   (the tree's grey bark beside the green ute; 5.5).
6. **Rules:** the cut rule, rule 1 and rule 2 exactly as biome 6 (rulings R1 to R5). **One ruling is asked**
   (R-B7-1): the windmill's wheel counts as round for rule 2, as a ball does. `B7.cutRisks` checks the rest.
7. **Light per level:** III white clouds and two warm shafts; II blue sky, the sun and the green wheel; I the sunlit
   land and the gold horizon. **9 PointLights** on the lead and the heroes plus the landing's: 10 of 12. **20
   emitters** of 30.
8. **Palette:** the biome's own roles and secondaries derived from them; one accent family (the green). Neon: the
   cloud lips, the horizon band, the sun, the shafts and the lamps; no green Neon. No blue on any part.
9. **Shapes:** square blocks and stepped stacks; octagons for drums and the tree's trunk. Round only where the bible
   says round or it must be: the wheel, the tree's crown (balls), the hub, the lamp globes, the windmill's head.
10. **Budget (calculated estimate):** about 1,500 parts (shell 700, dressing 800), about 2,100 instances, 10 lights,
    20 emitters, 9 AnimalSpots. Atomic streaming for `TopsyWindmill`, `BottleTree` and `RoofDownHomestead`.

### 0.1 The rulings in force (brief v4, 2026-12-07)

| # | ruling | here |
|---|---|---|
| R1 | Rule 2 covers horizontal edges only; vertical pieces rising out of the dirt pass; a strip 0.6 proud or less is paint | 3.3 |
| R2 | BiomeBuild's 1-stud cap overhang stays | 2.1 |
| R3 | Hung pieces keep `hangFloor` 101 and chunky bodies under `hangThin` 110 | 3.4 |
| R4 | A floor-standing top is safe at +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up | 3.2 |
| R5 | At most 12 lights (all on the lead and heroes) and 30 emitters; the build asserts both | 13, 17 |

### 0.2 The ruling asked (R-B7-1)

"The Topsy Windmill's wheel is round: like a ball, its parts have no horizontal edge where the dirt meets them. Rule
2 skips every part marked `Round`; the cut rule still applies (every blade, tip and rim piece is 6 or more across)."
Why: a wheel 45 across cannot fit a stop-free band (the tallest is +100 to +120), so level II's dirt cuts it. Its top
(+85.75) and bottom (+40.75) are in the windows, but its blades and rim pieces are tilted boxes whose bounding
corners fall between them (section 3.5). If the ruling is refused, see open question 1 for the fallback.

---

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
| floor I, the cloud deck | 64 to 112 | cap -3.6 | **+0.4** | calm top `cloud`, untiled; a Neon lip (`sunEdge`) 2 wide at the pit edge; flat puff shadows and two glowing sun gaps |
| wall III, the cloud wall | 112 | +0.4 | +38.667, cap to **+42.667** | terrace 2's cliff (`cliffColors[2] = "cloud"`) under Biome07's cloud skin (0.4 proud) and billows (0.2 more): flat paint |
| the cloud lip | 111 to 113 | +38.667 | +42.667 | terrace 2's cap lip: Neon `sunEdge`, the cloud bank's sunlit edge (BiomeBuild's 1-stud overhang, R2) |
| floor II, the cloud bank | 113 to 160 | | **+42.667** | calm top `cloud`, untiled; puff clusters 1.333 high |
| the sky | 160 | +42.667 | +120 | the backdrop: seven bands (16), a Neon horizon band, the sun, painted cloud banks |
| the land | 66 to 168 | | **+120** | the slab's underside in `ceiling` (mid sand) with our soft tile (`ceilingTile`), and everything hung from it |
| trim (under the crust) | 64 | +120 | +128 | `ceiling`, `cliff` (tiled), `track` |

`terraces = { { floor = 0.4, inner = 64, outer = 112 }, { floor = 128 / 3, inner = 112, outer = 160 } }`.
BiomeBuild builds terrace 2's cliff (ring 112, +0.4 to +38.667) and both caps; with `capTop = "cloud"`,
`capLip = 2`, `capLipColor = "sunEdge"` and `capLipNeon = true` each cap is a Neon lip and a calm white top. No
`capTopTile`: the clouds carry no checker. The cliff itself still gets BiomeBuild's tile; the cloud skin covers it
(open question 2).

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
2. Inside the reach at stop heights (III: ring under 112, +1 to +32.667; II: under 160, +43.667 to +75.333; I: under
   160, +86.333 to +100), every part's horizontal slice is 6 or more across (its `Across`, or the smaller horizontal
   size), or the part is a ball, or wall-mounted (its far side within 3 of the wall standing at those heights), or
   `CutOK`.
3. `CutOK` marks only a flat strip on a body (0.6 or less proud of it): the shaft cores, the ladder, the tank's
   corrugation and lamp, the ute's headlights.
4. Rule 1, floor tops: +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up.

| top | value |
|---|---|
| deck shadows, the sun gaps, the alcove's ledge | +0.6, +0.6, +1.0 |
| the cloud bank's puffs | +44.0 |
| the tree's sun shaft | ends inside the crown at +54 (`EdgeOK`) |
| the windmill's platform deck / rails / lamp | +84.333 / +86.333 / +86.333 |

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
- **Exempt:** balls, `CutOK`, `EdgeOK`, hung pieces (3.4), and `Round` parts if R-B7-1 is granted.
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

Every part in Floating, and every part with `Hung = true` (the lead's high section: the stock tank and the lamp
globe; the homestead; the ute), ends at **+101** or higher; under **+110** it is 6 or more across, a ball or `CutOK`.
The lowest: the homestead's chimney +102, the roof's ridge +103, the gum crowns +101 to +105, the lamp globe +104, the
tank's lid +105, the ute's cab +107.

The three pieces that hang lower are **not** marked hung: they are cut and edge-checked like standing pieces (the
windmill to +40.75, the tree to +50, the mesa to +83.333); so are the two shafts that stand on the cloud deck. No
per-level hang floor is needed.

### 3.5 The wheel and R-B7-1

The wheel is a 12-sided rim round 10 blades (section 6.3). The blades sit at 18 + 36k degrees: two stand upright
(their ends inside the hub and the rim), the other eight lie 18 degrees or more off level. The rim's top and bottom
pieces are level and sit in the windows. Its bounding box is +40.75 to +85.75: at +43.667 the bottom
rim piece is 0.08 over the dirt (flush), at +75.333 the top 10.4 studs show as an arc of rim and white tips, at +60
the upper half fans out of the dirt round the hub. `Round = true` on the blades, tips, rim pieces and the head
cylinder; the hub is a ball. With the ruling `B7.cutRisks` checks them for the cut rule only.

### 3.6 Rules for the builder

1. Sizes on the 2-stud grid from the floor or the ceiling a piece meets; the level lines are a third off it.
2. SmoothPlastic and Neon only. Transparency 0 or 1, except the two sun shafts (0.55; the bible: "the only
   see-through parts").
3. Every colour in `B07.colors` with a comment, or the palette.
4. Anchored; CanCollide, CanTouch, CanQuery and CastShadow off on all dressing.
5. Nothing inside ring 64; nothing in the notch at north; the landing's column (345 to 15 inside ring 90) clear.
6. Every wall piece calls `fits()` or `fitsSpan()` (limit 14.25 on ring 112, 14.19 on the skin's 111.6, 20.56 on
   ring 160, with `wallMargin` 0.5).
7. Wall paint models carry `LF_AllowFloat` and `LF_AllowBury` (biome 6 lesson 3: the audit's ray meets the cloud lip
   over the cloud wall's skin first). Every model hung from the ceiling carries `LF_AllowFloat`.

---

## 4. The places and the angle plan

Angles from the axis, 0 north, clockwise. Seen arc 145 to 260; the animal hides 195 to 212.

| angle | ring | levels | piece |
|---|---|---|---|
| 180 | 88 (frame) | I, II, III | **Topsy Windmill**: root rings 74 to 102; wheel rings 72 to 78 (hub to 67) |
| 163.5 | 88 | I | the stock tank (lead high, along -26) |
| 180 | 75 | III | the lead's sun shaft and its gap |
| 148 | 80 | I | **Roof-Down Homestead** (hung; rings 70 to 90, 140 to 156) |
| 146 | 138 | II, I | **Hanging Mesa** (rings 128 to 148, 141 to 151) |
| 226 | 104 | I, II, III | **Bottle Tree** and its sun shaft (rings 95 to 113; crown to 117) |
| 240 | 84 | I | the ute (hung, nose to the pit; rings 71 to 97) |
| 210 | 160 | II, III | the sun (backdrop, centre +92) |
| 150 | 112 | III | the alcove (AnimalSpot) |
| 160, 174, 184, 194, 207, 216, 238 | 118 to 150 | I, II | gum clumps (hung) |
| 140 to 265 | 115 | III, fall | cloud wisps and puff clusters on the cloud bank's edge |

Keep-outs on the ceiling: 165 to 195 inside ring 104 (the windmill and the tank), 134 to 160 inside ring 92 (the
homestead), 218 to 234 rings 94 to 114 (the tree), 234 to 246 rings 70 to 98 (the ute), 138 to 155 rings 126 to 150
(the mesa), 345 to 15 inside ring 90 (the landing). Every gum clump keeps 6 studs from each (calculated for the
centres; stage 2 checks the footprints).

---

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
| recess | (214, 222, 232) | `Biome.alcove`'s recess (a cool shade on the white wall, 0.09 from it) |
| cloud | (248, 253, 255) | `capTop` and `cliffColors[2]` |
| sunEdge | (240, 228, 200), Neon | `capLipColor` (with `capLipNeon`): both lips |
| track | (197, 145, 116) | trim stripe 3 |
| cliff, cap, pop, glowNeon, back1 to back5, digBase | palette | trim stripe 2 (cliff, tiled), the alcove's ledge (cap) and spot (pop), the landing's glow strip and lamp, the bands |
| horizonGlow | (232, 186, 130), Neon | backdrop band 2 (`neon = true`) |
| cloudShade | (218, 226, 236) | `alcove.archColor` |

`alcove.spotColor = "pop"`. No `landingColors`: the shared landing.

### 5.4 The biome's own colours (`B07.colors`)

"Rendered" is the model's vertical face (5.2). Each steps 0.08 or more in Oklab L from what it is seen against, or
is a Neon.

| key | colour | L | rendered | seen against | use |
|---|---|---|---|---|---|
| cloud | (248, 253, 255) | 0.991 | 0.936 | the dirt 0.53, sky | caps, the cloud skin, puffs |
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
| sunRing | (252, 236, 204) | 0.948 | 0.896 | back2 0.87 | the sun's ring (plain) |
| shaftGlow | (236, 198, 124), Neon, transparency 0.55 | | | cloud wall | the two sun shafts |
| sunNeon | (240, 200, 120), Neon | | | back2 | the sun's disc |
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

### 5.6 Neon

| Neon | part colour | renders | status |
|---|---|---|---|
| glowNeon | palette glowPart (255, 246, 220) | white | calculated (every channel clips) |
| sunEdge | (240, 228, 200) | white, faintly warm | calculated |
| horizonGlow | (232, 186, 130) | pale gold (a step darker and more saturated than the target, lesson 6) | **measure at the first capture** |
| sunNeon | (240, 200, 120) | gold white | measure |
| shaftGlow | (236, 198, 124), transparency 0.55 | warm glow over the white wall | measure |

---

## 6. The lead: the Topsy Windmill in three sections

`lead.angle` 180. One Model `TopsyWindmill` in Heroes (Atomic, `LF_AllowFloat`; its bounding box reaches the cloud
deck, so the bury test sees 0%). Every part has `Element = "lead"` and `Section` "high", "mid" or "low". **Its frame:**
`Kit.frame(cfg, 180, 88, band bottom)`: "along" is clockwise, **west** at the south (along < 0 is east, left in the
frame); "in" is toward the pit; "up" is band studs.

### 6.1 High: the root, the braces, the globe and the stock tank (level I's focal point)

| part | where (along, in) | heights | size | colour |
|---|---|---|---|---|
| footing plates, 4 | (+-14, +-14) | +119 to +120 | 10 x 1 x 10 | tower |
| legs, 4 | from (+-6, +-6) at +84.333 to (+-14, +-14) at +120 | | 6 x 6, 37.4 long, leaning 17.6 degrees toward the tower's middle | tower |
| brace ring, 4 bars | between the legs (centres +-11.5) | +108 to +110 | 2 x 2 | tower |
| cross bar | along, at in 0 | +108 to +110 | 2 x 2 x 23 | tower |
| X braces, 8 | two on each side | +110 to +118 | 2 x 2 diagonals | tower |
| lamp globe (Hung) | (0, 0), touching the cross bar | centre +106 | ball 4 | glowNeon |
| stock tank (Hung) | (-26, 0): angle 163.5, ring 91.8 | body +106 to +120 | octagon 16 | tank |
| tank lid | | +105 to +106 | octagon 17 | tankLid |
| tank band | | +111.5 to +113.5 | octagon 16.8 (0.4 proud) | tankBand |
| corrugation, 8 | one on each flat | +106 to +120 | 1 wide, 0.2 proud, `CutOK` | tankLid |
| tank lamp | on the pit-facing flat | +108 to +110 | 3 x 2, 0.4 proud, `CutOK` | glowNeon |

- The tank is beside the tower's east legs (its west edge at along -18, the legs' at -17): "the stock tank on the
  ground beside the tower's root".
- The cut: the legs (6 x 6) cross level I's stops; nothing else of the high section goes under +104 except the globe
  (a ball).
- Seen (calculated): at +100 the tank x 0.19 to 0.28, rows 0.34 to 0.47; the legs from the ceiling (rows 0.34 to
  0.36) to the dirt, x 0.29 to 0.43; braces rows 0.38 to 0.44; the globe x 0.36, row 0.47.

### 6.2 Middle: the platform, the post and the head (level II, and the I/II line)

| part | where | heights | size | colour |
|---|---|---|---|---|
| platform deck | centred (0, 0) | +83.333 to +84.333 | 20 (along) x 1 x 18 (in) | tower |
| rail posts, 8 | corners and mid-sides | +84.333 to +86.333 | 1 x 1 | tower |
| rail bars, 4 | the four edges | +85.333 to +86.333 | 1 x 1 | tower |
| platform lamp | (8, 7) | +84.333 to +86.333 | 2 x 2 x 2 | glowNeon |
| head post | (0, 2) | +62 to +83.333 | 6 x 6 | tower |
| ladder | the post's pit face | +67.25 to +83.333 | rails 0.6 wide, rungs 3 x 0.4 every 2; 0.4 proud, `CutOK` | tip |
| head | axle from in -2 to 10, at +63.25 | | cylinder 12 long, 8 across, `Round` | tower |

- The post's bottom (+62) is inside the head cylinder (its half-width there is 3.8 over the post's 3): `EdgeOK`. The
  legs' bottoms stand on the deck (`EdgeOK`). The deck spans in -9 to 9, so the wheel (in 10 to 16) clears it by 1.
- The platform is the windmill's "railed platform just above the head", 20 studs above it here: it sits on the I/II
  line where no stop can cut it. At level I stops it is under the dirt; at level II stops it is behind the wheel's
  top (calculated: row 0.32 against the rim's 0.30 at +60). It shows in the fall and the pass (row 0.15 at +95).
- Budgies: three hang upside down under the rail's front bar (+83.7 to +85.333).

### 6.3 Middle: the wheel (levels II and III)

The wheel's frame: the lead's frame moved to (0, +63.25, 13). Its plane faces the pit; it is 6 deep (in 10 to 16,
rings 72 to 78). Outer radius 22.5: **+40.75 to +85.75**, along -22.5 to +22.5.

| part | count | geometry | size | colour |
|---|---|---|---|---|
| hub | 1 | ball, centred at in 16 (front to ring 67) | 10 | hubWhite |
| blades | 10 | at 18 + 36k degrees in the plane, from radius 4 to their tips | 6 wide, 6 deep | wheel |
| tips | 10 | the last 4 studs of each blade, to the rim's inner edge (radius 16.5; 19.5 for the two upright blades) | 6 x 6 | tip |
| rim pieces | 12 | centred at 30k degrees, outer apothem 22.5 | 12.06 long, 6 deep; 6 thick (radius 16.5 to 22.5), but 3 thick for the level top and bottom pieces (19.5 to 22.5) | rim |

- Blades overlap near the hub (10 x 6 = 60 studs at radius 9.5): one green ring round the white hub, as a real
  windmill's blades crowd in, then open into wedges of sky about 4 studs wide at the tips. One model, one colour: no
  overlap is reported.
- Every blade, tip and rim piece is 6 or more across in any horizontal slice (`across()` takes the two horizontal
  local sizes: 6 and 6, or 12.06 and 6). That is why the side rim pieces are 6 thick: their thin side is level. The
  top and bottom pieces lie level, so their thickness is vertical and 3 is enough. The cut rule holds without the
  ruling.
- The bottom rim piece spans +40.75 to +43.75: at the deepest level II stop (+43.667) only 0.08 of it shows.
- **No tail vane** (open question 6): a vane is a thin plate; level II's dirt would cut it into a sliver.

### 6.4 Low: the sun shaft (level III's focal point)

| part | where | heights | size | colour |
|---|---|---|---|---|
| sun shaft | (0, 13): ring 75 | +0.4 to +40.75 | 10 (along) x 6 (in) | shaftGlow, Neon, transparency 0.55 |
| shaft core | the shaft's pit face | +0.4 to +40.75 | 2 wide, 0.2 proud, `CutOK` | glowNeon |
| sun gap | round the shaft's foot, on floor I | +0.4 to +0.6 | 16 x 12 | glowNeon |

- The shaft's top meets the bottom rim piece (+40.75) exactly: `EdgeOK`. It is a vertical piece 10 x 6 rising out
  of the dirt at every level III stop.
- **Light 8** (ShaftLight) inside it at +20.
- Seen (calculated): x 0.36; at +32.7 from the dirt to row 0.45 where the wheel begins; at +17 to row 0.31, rising
  past the cloud lip (row 0.36) into the sky to the wheel; at +1 to row 0.18 with the wheel's bottom rim on it. The
  gap glows in the fall frame at row 0.61 and in the pass at 0.66.

### 6.5 What each level sees of the lead

| level | the lead in its frame |
|---|---|
| I (+100 to +86.3) | the root: legs from the dirt to the land, braces, the glowing globe, the stock tank beside it |
| II (+75.3 to +43.7) | the wheel's top arc (+75.3), its upper half fanning out of the dirt round the hub (+60), the whole wheel and the tower above it (+43.7) |
| III (+32.7 to +1) | the glowing shaft from the dirt to the wheel; most of the wheel at +32.7, its lower half at +17, its bottom rim at +1 |

---

## 7. The heroes

### 7.1 The Bottle Tree (226, ring 104; all three levels, right of the animal)

Frame `Kit.frame(cfg, 226, 104, band bottom)`. Model `BottleTree` in Heroes (Atomic, `LF_AllowFloat`). Not hung: it
is cut and edge-checked like a standing piece.

| part | heights | size | colour |
|---|---|---|---|
| base | +116 to +120 | octagon 18 | bark |
| bulge | +108 to +116 | octagon 20 | bark |
| belly | +86.333 to +108 | octagon 16 | bark |
| shoulder | +83.333 to +86.333 | octagon 12 | bark |
| neck | +70 to +83.333 | 8 x 8 | bark |
| crown | +50 to +73 | 11 balls: one 12 at +62, six 10 round it at radius 7 (+56 and +60 by turns), two 8 at (+-3, +54), two 8 at (+-4, +69) | crown (8), crownLight (3, the lowest) |
| sun shaft | +0.4 to +54 | 6 x 6 on the axis, its top inside the two low balls (`EdgeOK`) | shaftGlow, transparency 0.55 |
| sun gap | +0.4 to +0.6 | 12 x 12 round the shaft's foot | glowNeon |

- Upside down, the bottle's fat body is near the ground (the land) and its neck and crown point at the clouds, as
  the bible says. The neck's bottom end is inside the top balls (`EdgeOK`).
- **Lights 7 and 9:** CrownLight inside the big ball (+62), Shaft2Light in the shaft (+24).
- The crown (to ring 117) clears the cloud bank (+42.667 from ring 112) by 7 or more; the shaft stands on the cloud
  deck (ring 101 to 107 < 112).
- Seen (calculated, x 0.62 to 0.69): at +100 the belly and root from the dirt to row 0.38; at +75.3 the shoulder at
  0.45 and the belly; at +60 the crown's upper part (+60 to +72) as green balls out of the dirt (rows 0.44 to 0.51),
  the neck and belly above; at +43.7 the whole crown (0.33 to 0.47); at +32.7 the crown 0.26 to 0.40 on its shaft; at
  +17 the crown 0.16 to 0.30; at +1 the crown 0.06 to 0.20. Clear of the phone's luck card (x 0.62).

### 7.2 The Roof-Down Homestead (148, ring 80; level I, left)

Frame `Kit.frame(cfg, 148, 80, band bottom)`. Model `RoofDownHomestead` in Heroes (Atomic, `LF_AllowFloat`), every
part `Hung`. Its stumps go up into the ground; everything else hangs.

| part | heights | size | colour |
|---|---|---|---|
| stumps, 6 | +118 to +120 | 2 x 2 at along +-9 and 0, in +-8 | tower |
| veranda deck | +117 to +118 | 22 (along) x 20 (in) | veranda |
| walls | +110 to +117 | 16 x 12 | hubWhite |
| windows, 4, and a door | +112 to +115 (door +110 to +115) | 4 x 3 (door 3 x 5), 0.2 proud on the walls | trimGreen |
| veranda posts, 8 | +110 to +117 | 1 x 1 on the deck's edge | hubWhite |
| veranda rail, 3 bars | +115 | 0.6 x 0.6 on the front and sides, three budgies on the front bar | trimGreen |
| veranda roof | +109 to +110 | 22 x 20 | roof |
| main roof, stepped down | +107 to +109, +105 to +107, +103 to +105 | 18 x 14, 14 x 10, 10 x 6 | roof |
| chimney | +102 to +110 | 6 x 6 at along +5, in -3, through the roof steps | tower |
| rainwater tank | +106 to +118 | octagon 8 at along -15 | tank |
| its cone roof, pointing down | +104 to +106 | octagon 6 | roof |
| veranda lamps, 2 | centre +110.75, on the veranda roof's top at the front corners | balls 1.5 | glowNeon |

- Every part under +110 is 6 or more across (the roof steps, the chimney, the tank and cone) or a ball; the thin
  posts and rails are above +110 (R3).
- **Light 3** (VerandaLight) at (0, +112, 6).
- Seen (calculated): at +100 x -0.02 to 0.17, rows 0.31 to 0.49 (the ridge at 0.49), the white walls over the red
  roof steps, the mesa's sandstone behind it; at +86.3 rows 0.18 to 0.37; at +75.3 at the top-left, rows 0.03 to
  0.20. On the phone it moves right to x 0.03 and up.

### 7.3 The Hanging Mesa (146, ring 138; levels II and I, left)

Frame `Kit.frame(cfg, 146, 138, band bottom)`. Model `HangingMesa` in Heroes (`LF_AllowFloat`), not hung.

| part | heights | size | colour |
|---|---|---|---|
| shoulder | +112 to +120 | 26 (along) x 24 (in) | cliff, tiled on its three seen faces |
| body | +83.333 to +112 | 22 x 20 | cliff, tiled |
| rim | +83.333 to +84.333 | 24 x 22 (1 proud all round) | mesaRim |
| runnels, 7 | +84.333 to +112 | 1.5 wide, 0.4 proud: 3 on the pit face, 2 on each side | track |
| lamp | centre +83.333 | ball 2, half in the rim's underside | glowNeon |

- A flat-topped hill turned over: straight sides, its pale rim at the bottom, the runnels vertical (never level
  stripes, which are Wafer Cliffs'). No gums under it: they would hang into level II's window.
- **Light 6** (MesaLight) under the rim at +81.5 (bulb unseen).
- Seen (calculated, x -0.15 to 0.12): at +100 from the dirt to the land behind the homestead; at +75.3 rows 0.18 to
  0.45, its rim just over the dirt; at +60 rows 0.06 to 0.34, the land hanging over the sky; at +43.7 its rim at
  0.21; at +32.7 its rim at 0.13 over the cloud wall.

### 7.4 The upside-down ute (240, ring 84; level I, right)

Frame `Kit.frame(cfg, 240, 84, band bottom)`, its long axis toward the pit (in), the nose at in +13. Model `Ute` in
Heroes (`LF_AllowFloat`), every part `Hung`; no brand.

| part | heights | size | colour |
|---|---|---|---|
| tyres, 4 | +116 to +120 | 2 x 4 x 4 at along +-6, in +-8 | tyre |
| body | +112 to +116 | 12 x 26 | ute (the accent) |
| stripe, 2 | +113.5 to +114.5 | 26 long, 0.2 proud on each side | tip |
| cab | +107 to +112 | 12 x 8 at in 1 to 9 | ute |
| windscreen and side windows | +108.5 to +111 | 0.2 proud | uteGlass |
| tray rim, 4 bars | +110 to +112 | over in -13 to 1 | ute |
| headlights, 2 | +113 to +114 | 2 x 1, 0.2 proud on the nose, `CutOK` | glowNeon |

- Seen: at +100 x 0.71 to 0.79, rows 0.36 to 0.47, left of the HUD's right fifth (0.8).

### 7.5 The sun (the backdrop, 210)

On ring 160 at side 210, centre +92 (flat paint, Props):
- disc: an octagon 24 across facing the pit (four boxes turned 0, 45, 90 and 135 degrees about the radial axis),
  0.4 proud, sunNeon;
- ring: an octagon 36 across behind it, 0.2 proud, sunRing (fits: 18 of 20.56);
- two glitter emitters in front of it (17).

Seen (calculated, x 0.51 to 0.59): at +60 rows 0.33 to 0.43, its upper half a halo over the animal's head (top 0.37);
at +43.7 rows 0.27 to 0.36, wholly over the animal; at +32.7 rows 0.22 to 0.32; at +17 0.15 to 0.25; at +1 0.09 to
0.19. At +75.3 and in level I it is behind the animal or under the dirt. It is right of the wheel, never behind it.

---

## 8. The cloud wall, the cloud tops and the animal spots

### 8.1 Wall III, the cloud wall (ring 112, level III)

Everything below +40.7 is flat paint (0.6 or less proud of the cliff); the only proud detail is above the lip.
- **Skin:** `Art.ringFace` at apothem 111.6, 0.4 thick, +0.4 to +38.667, `cloud`, one panel per side (24); on the
  alcove's side (150) the panel is cut along -4.7 to 4.7, with a panel over the alcove from +9.4 to +38.667. It hides
  BiomeBuild's tile.
- **Billows:** two humps per side (seeded, `seed + side`): along -7 to 7, base +6, +14, +22 or +28; each hump a
  `cloudDeep` base 12 x 2 and three `cloudShade` steps 12 x 3, 8 x 2, 4 x 2, all 0.2 in front of the skin (0.6 of the
  cliff). Stepped puffy outlines, the bible's "stacked puffy blocks", painted. `fitsSpan()` on each.
- One model per side (`CloudWall_<side>`, `LF_AllowFloat`, `LF_AllowBury`).
- The Neon lip over it is BiomeBuild's (2.1).

### 8.2 The cloud tops (the fall and the pass)

- **Floor II, puff clusters** (12, every 30 degrees from 0, ring 114 to 122): three blocks each, `cloud` 8 x 1.333 x 6
  and 6 x 1.333 x 5, `cloudShade` 5 x 1.333 x 4, tops +44 (rule 1). From level III they make the lip's top edge
  bumpy; from above they are the cloud bank's puffs.
- **Floor I, puff shadows** (8, rings 80 to 104 away from the shafts and the spots): two flat `cloudShade` blocks
  each, 0.2 thick (+0.4 to +0.6).
- The two sun gaps (6.4, 7.1).

### 8.3 Animal spots (9)

| spot | where | top |
|---|---|---|
| AnimalSpot_Alcove1 | `Biome.alcove` on the cloud wall at 150 (ledge +1.0; recess 0.4, arch 0.6 proud: flat) | +1.0 |
| CloudEast, CloudWest, CloudNorth | floor I: 160 ring 96, 250 ring 96, 330 ring 94 | +0.4 |
| BankEast, BankSouth, BankWest, BankNorth | floor II: 140 ring 136, 200 ring 140, 262 ring 136, 40 ring 136 | +42.667 |
| WindmillDeck | the platform's deck at (6, -6) in the lead's frame | +84.333 |

WorldChecks wants 8 to 12. None is on a sun gap, a shaft or a puff.

---

## 9. Flow

1. **The two sun shafts** (180 and 226): warm light rising from gaps in the cloud deck to the wheel and the crown
   (the bible's two sun shafts, now under the lead and the tree).
2. **The windmill's pipe** across the ground overhead: from the stock tank (+118 to +120, 2 x 2) to the homestead's
   rainwater tank, three segments, Floating.
3. **The red-earth track** across the ground overhead: `track` strips 4 wide, 0.2 deep (+119.8 to +120), from the ute
   (240) past the tree, behind the animal (ring 120) and the windmill (ring 104) to the homestead (148): about 10
   segments, each along or across its frame. Three fence runs follow it (10.2).
4. "The sun below shines up through the clouds onto the windmill; the windmill pumps into the tank; the pipe and the
   track lead to the house."

---

## 10. The ceiling: the land overhead, and what hangs

### 10.1 The land

The slab's underside in `ceiling` (mid sand) with our soft tile (`ceilingTile = true`). Under the preset it renders at
about L 0.89: sunlit from below. The red-earth track and tufts break it up.

### 10.2 What hangs from it (the Floating folder; every part at +101 or higher, R3)

| piece | count | parts each | geometry |
|---|---|---|---|
| gum clumps | 7: (160, 118), (174, 134), (184, 150), (194, 120), (207, 140), (216, 118), (238, 126) | 23 | three gums (seeded offsets and yaw): a white trunk 2 x 8 (+112 to +120), two branches 1.5 x 5 tilted 30 degrees (+110 to +114), a crown of three stepped `gumLeaf` blocks 12 x 4 x 10, 9 x 3 x 8, 6 x 2 x 6 (bottom +101 to +105); two tufts at the roots |
| snagged cloud puffs | 3, on the crowns at 174, 207 and 238 | 1 | `cloud` 6 x 4 x 6, touching the crown |
| fence runs | 3: 186 to 200 at ring 120, 206 to 216 at ring 96, 156 to 166 at ring 112 | 8 | six posts 1 x 5 x 1 (+115 to +120), two rails 0.6 x 0.6 (+116.5, +118.5) |
| budgies | 9 on the fences (three per run), 3 on the veranda rail, 3 on the platform | 2 | a `pop` body 1 x 1.6 x 1 and a `cap` head 1 x 1 x 1, hanging upside down |
| drum mailbox | 1, at 232 ring 100 | 3 | a post 1 x 7 x 1 (+113 to +120), a drum 3 x 3 x 4 (+110 to +113) in `hubWhite`, a `pop` band |
| tufts | 16 round the gums, the house and the track | 1 | saltbush 3 x 2 x 3, grass 2 x 3 x 2 (+117 to +120) |
| track | about 10 | 1 | 9.3 |
| pipe | 3 | 1 | 9.2 |

- Under +110 every gum part is a crown block 6 or more across; trunks, branches, posts and budgies are above +110.
- The gums are seen at +100 as crowns at rows 0.44 to 0.51 across the frame, and at level II as the top strip (rows
  0.10 to 0.38 at +75.3 to +60). Their lit undersides (0.75) step 0.14 under the lit land (0.89).

---

## 11. The fall view and the pass (calculated)

**The fall (shovel +80, camera +90, 14 north, 37.6 degrees down):**
1. **The wheel** fills the middle (x 0.39 to 0.61, rows 0.0 to 0.40), seen from above and in front: green blades, white
   tips, the dark rim, the white hub.
2. **The glowing cloud lip** is a ring across the frame (rows 0.28 at 180 to 0.37 at 135 and 225): the level mark.
3. **The cloud deck** below it (rows 0.37 to 0.64), white with flat puff shadows, the lead's sun gap glowing at its
   middle (row 0.61); the pit-edge lip glows at row 0.64.
4. **The sky** at the top (ring 160: +42.667 at row 0.21, +60 at 0.12): the deep and mid blues under the cloud bank's
   white edge. "Falling into the sky."
5. The tree's crown at the right (x 0.84 to 0.90), mostly under the HUD's right fifth; the mesa's rim at the top-left.

**The pass (shovel +95, camera +105):** the platform (row 0.15) and the wheel (0.17 to 0.49) at the centre, the lip ring
(0.36 to 0.46), the deck (0.46 to 0.70) and its gap (0.66), the sky band (0.10 to 0.27), the mesa's rim (x 0.23, 0.12).

The land overhead and its hung pieces are above both cameras: the fall never sees them. The stops do.

---

## 12. The stop frames (calculated)

Desktop 16:9, side 5, 4-stud animal (x 0.45 to 0.56, top row 0.37). Rows from the top; the dirt's far edge is at
row 0.51.

### 12.1 Level I (dirt to ring 160)

| stop | left | centre-left: the lead | right |
|---|---|---|---|
| **+100** | homestead x -0.02 to 0.17, rows 0.31 to 0.49; mesa behind it to the dirt; stock tank x 0.19 to 0.28, rows 0.34 to 0.47 | legs from 0.34 to the dirt (x 0.29 to 0.43), braces 0.38 to 0.44, the globe at 0.47 | tree x 0.63 to 0.69, rows 0.38 to 0.51; ute x 0.71 to 0.79, 0.36 to 0.47; gum crowns 0.44 to 0.51 |
| behind | the Neon horizon band at rows 0.44 to 0.47 and back1 to the dirt, across the whole frame under the land | | |
| +93 | homestead 0.25 to 0.44; tank 0.28 to 0.41 | braces 0.33 to 0.38; globe 0.42 | tree 0.34 to 0.51; ute 0.31 to 0.41; horizon 0.41 to 0.44 |
| +86.3 | homestead 0.18 to 0.37; tank 0.22 to 0.35; mesa to 0.26 | braces 0.27 to 0.32; globe 0.37 | tree 0.29 to 0.51; ute 0.25 to 0.35; horizon 0.38 to 0.41 |

The focal point: the row of hung shapes, left of the animal (house, tank, root) and right (tree, ute), each a value
step from its neighbour (5.5), all against the gold band under the dark crust.

### 12.2 Level II (dirt to ring 160)

| stop | left | centre-left: the lead | centre and right |
|---|---|---|---|
| **+75.3** | mesa rows 0.18 to 0.45; homestead at the top (0.03 to 0.20) | the wheel's top arc rows 0.43 to 0.51 (10.4 studs of rim and tips); legs 0.12 to 0.44; tank 0.12 to 0.26; globe 0.29 | tree shoulder 0.45, belly to 0.22; horizon 0.34 to 0.37; gums 0.32 to 0.38; the sun behind the animal |
| **+60** | mesa rows 0.06 to 0.34 | **the wheel's upper half** fanning out of the dirt, x 0.24 to 0.47, rows 0.30 to 0.51, the hub at 0.49; the tower above | **the sun** over the animal's head, rows 0.33 to 0.43; tree crown 0.44 to 0.51, neck to 0.35, belly to 0.12; horizon 0.27 to 0.31; gums 0.21 to 0.31 |
| +43.7 | mesa rim 0.21 | **the whole wheel**, rows 0.16 to 0.51, hub 0.35 | the sun 0.27 to 0.36; the whole crown 0.33 to 0.47; shoulder 0.24; horizon 0.21 to 0.24 |

The sky fills the space behind: back2 to back4 with the painted cloud banks (16).

### 12.3 Level III (dirt to ring 112)

| stop | left | centre-left: the lead | centre and right |
|---|---|---|---|
| **+32.7** | mesa rim 0.13 | the shaft from the dirt to 0.45, **the wheel** 0.06 to 0.45 (its top 4 studs under the HUD), hub 0.26 | the sun 0.22 to 0.32; the tree's shaft to 0.38 into the crown (0.26 to 0.40); the cloud lip 0.44 to 0.46 across |
| +17 | | the shaft to 0.31, past the lip (0.36); the wheel's lower half 0.12 to 0.31 | the sun 0.15 to 0.25; the crown 0.16 to 0.30 on its shaft; the cloud wall 0.37 to 0.51 with billows |
| +1 | the alcove (x 0.07, rows 0.46 to 0.51) | the shaft to 0.18, the wheel's bottom rim on it | the crown 0.06 to 0.20; the sun 0.09 to 0.19; the cloud wall 0.28 to 0.51 |

Two warm shafts hold up the lead's wheel (left) and the tree's crown (right), the sun between them, the white cloud
wall under all three, the red-brown dirt in front: "white clouds in a bright blue sky".

### 12.4 Other animals and the phone

- **10-stud animal** (x 0.44 to 0.59, top row 0.30): the hub moves to x 0.43 to 0.44, so the wheel's west half is
  behind the animal; its east half, the tower, the shaft and the tank stay clear. The sun moves to x 0.61 (right of
  the animal), the crown to x 0.71 to 0.73.
- **Phone (844 x 390):** the wheel x 0.28 to 0.47, the tank from 0.25, the homestead from 0.03, the crown 0.62, the
  sun 0.54, the ute to 0.74, the mesa 0.09. The crown (x 0.62) is left of the luck card (x 0.69 to 0.93); the ute
  shows only at level I, rows 0.36 to 0.47, under the card's rows (0.02 to 0.28): clear.

---

## 13. Light per level (R5)

Nine PointLights, shadows off, all on the lead and the heroes, plus the landing's: **10 of 12**, two spare. Each bulb
is `Biome.light`'s 1-stud Neon cube made unseen (Transparency 1) where the light comes from; `cutRisks` skips it.
Positions (along, up, in) in the piece's frame.

| # | name | level | where | colour | range | brightness |
|---|---|---|---|---|---|---|
| 1 | RootLight | I | lead (0, +106, 0), in the globe | lightSun | 26 | 1.0 |
| 2 | TankLight | I | lead (-26, +103.5, 0), under the tank | lightWarm | 18 | 0.8 |
| 3 | VerandaLight | I | homestead (0, +112, 6) | lightWarm | 22 | 1.0 |
| 4 | PlatformLight | I/II line | lead (8, +85.333, 7), in the platform lamp | lightSun | 24 | 1.0 |
| 5 | HubLight | II | lead (0, +63.25, 16), in the hub | lightSun | 30 | 1.2 |
| 6 | MesaLight | II | mesa (0, +81.5, 0) | lightSoft | 22 | 0.8 |
| 7 | CrownLight | II, III | tree (0, +62, 0) | lightSoft | 24 | 1.0 |
| 8 | ShaftLight | III | lead (0, +20, 13) | lightSun | 30 | 1.4 |
| 9 | Shaft2Light | III | tree (0, +24, 0) | lightSun | 26 | 1.2 |

`B7.build` asserts lights (the landing's included) <= 12 and emitters <= 30. In a bright biome the lights matter
less than the Neon; they warm each level's focal point and keep a lit point inside every stop frame.

---

## 14. Level marks

1. **The glowing cloud lip** at +42.667 (ring 111): from level III it is the cloud wall's lit top edge; from the fall a
   ring across the frame. The pit-edge lip at +0.4 is a second, smaller ring.
2. **The I/II line:** the windmill's platform, the mesa's pale rim and the tree's shoulder all end on +83.333 to
   +86.333.
3. **The horizon band** (+110 to +118): level I's lit line under the land.
4. **The flow steps once per level:** shafts (III), the wheel (II), the land's root (I).
5. `nextMarker.neon[7] = { "glowPart", 1 }`: biome 6's notch shows a white panel in its last 12 studs before Upside
   Outback opens (open question 4).

---

## 15. The kit and the groups

`ReplicatedStorage.WorldKit.UpsideOutback`, round rows as ConfigB06 (`{ name, shape, a, b, c, x, y, z, colour key,
options }`), with one addition: **hang rows** (`hang = true` on the model), where y is the studs from the ceiling down
to the block's top, and the model's pivot is its top centre. `hangGroups` places them like `Biome.groups` but at the
ceiling (`Kit.frame(cfg, angle, ring, L.ceiling)`), turned by the item's yaw.

| model | kind | parts |
|---|---|---|
| GumA, GumB, GumC | hang | trunk, two branches, three crown steps (heights differ) |
| Tuft (saltbush), TuftGrass | hang | one block |
| Budgie | hang | body and head |
| BankPuff | floor | three blocks, tops +1.333 over the cap |
| DeckShadow | floor | two flat blocks 0.2 thick |

Groups: **GumClump** (GumA, GumB at along 7 in 3 turned 40, GumC at along -5 in 6 turned -25, two tufts) at the seven
places of 10.2; **BankPuffs** at 12 places on terrace 2; **DeckShadows** at 8 places on terrace 1 (both by
`Biome.groups`). The fences, the mailbox, the track, the pipe and the snagged puffs are built in code from their
config tables.

---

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
stacked `cloud` blocks 30 x 4, 20 x 3, 10 x 3 with a `cloudShade` strip 30 x 1 under them, at (150, +66), (165, +88),
(180, +60), (195, +96), (225, +70), (240, +90), (255, +62), each at its side's middle (along 0, so 15 of 20.56).

---

## 17. Particles (20 emitters, R5)

Built-in textures only (`smoke_main.dds`, `sparkles_main.dds`). Every end size 0.8 or more. The generator asserts, for
every emitter that rises (emitted up or spread over 90), host + lifetime x speed (+ half an upward acceleration x
lifetime squared) + half the end size <= ceiling - 4 (+116).

| set | count | host | spec |
|---|---|---|---|
| shaft motes | 2 | inside each shaft's foot, +2 | sparkle, up, speed 6 to 9, lifetime 3.5 to 4.5 (ends +43), shaftGlow to tip |
| shaft glints | 2 | in each shaft, +22 | sparkle, spread 180, slow |
| gum leaves | 4 | (165, 112), (196, 128), (222, 128), (245, 112) at +90 | sparkle in gumLeaf and grass, up, speed 2 to 3, lifetime 6 to 7 (ends +111.5): leaves drifting up toward the land |
| cloud wisps | 6 | ring 115, +44.5, at 140, 165, 190, 215, 240, 265 | smoke in cloud, speed 0.3 to 0.6, lifetime 4 to 5, size 6 to 9, spread 60 |
| deck wisps | 3 | ring 90, +1.5, at 150, 205, 250 | as the cloud wisps (the fall and the pass) |
| sun glitter | 2 | ring 156, +92, along +-8 at 210 | sparkle, slow, spread 180 |
| hub glint | 1 | in front of the hub, +63.25 | sparkle, rate 1 |

---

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
| Bloom | Intensity 0.5, Size 24, Threshold 1.7 | by the light model the brightest plain surfaces are the cloud tops and undersides (luminance 1.58 to 1.61): under the line, so only the Neon blooms and the fall view does not wash out |

Tuning order at the first capture: the cloud wall's render (about L 0.90 measured), then Brightness (the land's
underside lit but under the horizon band), then the threshold, then the Neon swatches (5.6).

---

## 19. Streaming

`ModelStreamingMode = Atomic` for `TopsyWindmill`, `BottleTree` and `RoofDownHomestead` (`atomic` is a set, as
biome 6). The wheel and the tree must arrive whole on a fast fall.

---

## 20. The budget (calculated estimate)

| part of the biome | parts |
|---|---|
| shell (BiomeBuild): slab 76, trim 117, floor I lip and top 149, cloud wall 24, cloud bank lip and top 144, backdrop 7 x 24 = 168, landing 22 | about 700 |
| lead: high 43, middle 59, low 3 | 105 |
| tree 30, homestead 45, mesa 11, ute 17 | 103 |
| cloud wall: skin 26, billows 192, alcove 3 | 221 |
| cloud tops: puffs 36, deck shadows 16 | 52 |
| backdrop paint: sun 8, cloud banks 28 | 36 |
| ceiling: gums 161, puffs 3, fences 24, budgies 30, mailbox 3, tufts 16, track 10, pipe 3 | 250 |
| light bulbs 9, emitter hosts 20, spot pads 8 | 37 |
| **total** | **about 1,510 parts** |

Biome 6's estimate ran about 25% under its count, so expect up to about 1,900 parts: under biome 6's 2,217. About
2,100 instances (with the tile textures, models, lights and emitters). Lights 10 (cap 12), emitters 20 (cap 30), 9
AnimalSpots (8 to 12). Mobile cap 10,000.

---

## 21. Config and splices

### 21.1 `gen/ConfigB07.luau`: the keys

- Identity and shell: `index = 7`, `key = "UpsideOutback"`, `name = "Upside Outback"`, `folder = "B07_UpsideOutback"`,
  `seed = 707`, `strongTile = false`, `ceilingTile = true`, `terraces` (2.1), `capTop = "cloud"`, `capLip = 2`,
  `capLipColor = "sunEdge"`, `capLipNeon = true`, `cliffColors = { [2] = "cloud" }`, `backdrop = { ring = 160, bands
  = ... }` (16), `trim = { { 2, "ceiling" }, { 4, "cliff", tile = true }, { 2, "track" } }`, `nameSides = { 6, 12, 18
  }`, `wallMargin = 0.5`.
- The Drop: `drop = { stops = { { 1, 128 / 3 - 10 }, { 128 / 3 + 1, 256 / 3 - 10 }, { 256 / 3 + 1, 100 } }, reach = {
  112, 160, 160 }, thin = 6, wallGap = 3, walls = { { 112, 0, 128 / 3 }, { 160, 128 / 3, 120 }, { 160, 128 / 3, 120 }
  }, capFace = { [1] = 111 }, edges = { { 1, 32.7 }, { 43.7, 75.3 }, { 86.3, 100 } }, flat = 0.6, minStep = 0.3,
  wallStuds = 8 }`. `capFace` is new: only level III's wall has a cap (the lip's face at ring 111 from +38.667).
- `hangFloor = 101`, `hangThin = 110`, `clear = 2`, `smokeClear = 4`.
- `colors` (5.3, 5.4), `atomic = { TopsyWindmill = true, BottleTree = true, RoofDownHomestead = true }`, `heroesOnly =
  false`, `limits = { lights = 12, emitters = 30 }`.
- Pieces: `lead = { angle = 180, ring = 88, high = { plates, legs, braces, xBraces, globe, tank }, mid = { platform,
  rails, lamp, post, ladder, head, wheel = { hub = 63.25, centreIn = 13, depth = 6, outer = 22.5, rim = 6, rimLevel = 3, tipLength =
  4, hubSize = 10, bladeFrom = 4, blades = 10, bladeStart = 18, bladeWidth = 6 } }, low = { shaft, core, gap },
  lights }`, `tree`, `homestead`, `mesa`, `ute`, `sun`, `skyClouds`.
- Walls and floors: `cloudWall = { skin = { ring = 111.6, proud = 0.4 }, billow = { proud = 0.2, steps = { { 12, 3 },
  { 8, 2 }, { 4, 2 } }, base = { 12, 2 }, along = { -7, 7 }, heights = { 6, 14, 22, 28 }, perSide = 2 } }`, `alcove`
  (`recess`, `ledge`, `arch`, `spot`, `archColor = "cloudShade"`, `spotColor = "pop"`), `alcoves = { { 2, 150 } }`,
  `alcoveLedge = 1`, `spots`.
- Ceiling: `ceiling = { gums, puffs, fences, budgies, mailbox, tufts, track, pipe }`, `kit` (15), `groups`,
  `placements`, `hangPlacements`.
- Effects: `texture`, `host = 1`, `particles` (17) and the host lists.

Representative values (heights band studs; frames as biome 6):

```
tree = { angle = 226, ring = 104, steps = { { 18, 116, 120 }, { 20, 108, 116 }, { 16, 256 / 3 + 1, 108 },
         { 12, 256 / 3 - 2, 256 / 3 + 1 } }, neck = { size = 8, bottom = 70, top = 256 / 3 - 2 },
         crown = { ... 11 balls ... }, shaft = { size = 6, bottom = 0.4, top = 54 }, gap = 12 }
mesa = { angle = 146, ring = 138, body = { 22, 20, 256 / 3 - 2, 112 }, shoulder = { 26, 24, 112, 120 },
         rim = { 24, 22, 1 }, runnels = { width = 1.5, proud = 0.4, front = { -6, 0, 6 }, side = { -5, 5 } } }
```

### 21.2 The splices (the world session's; stage 2 writes them as exact old and new text)

1. `gen/WorldConfig.luau`: `Shared.nextMarker.neon[7] = { "glowPart", 1 }`; `Config.BuiltBiomes = 7`; a BIOME 7
   banner and `Config.B07 = require(script.Parent.ConfigB07)` after `Config.B06`. With `BuiltBiomes = 7` SharedBuild
   moves the bottom cap under biome 7 (top -912, Star Side's cyan cracks), starts biome 6's notch back 12 over its band
   bottom with the marker in biome 7's glow, and the rail, ruler and checks reach biome 7.
2. `gen/Dev.luau` `MODULES` and `gen/_load.luau`'s list: `ConfigB07` after `ConfigB06`, `Biome07` after `Biome06`.
3. `gen/BiomeAmbience.luau`: "UpsideOutback" appended to `Ambience.order`; the preset after EmberCore.
4. BiomeZones and BiomeRevealData are generated in Studio from `Ambience.order` and `BuiltBiomes`; no source edit.
5. None in BiomeBuild, unless open question 2 is answered "add a key".

---

## 22. The generator (`gen/Biome07.luau`)

### 22.1 Outline

1. Helpers copied from Biome06: `look` (Neon for `glowNeon`, `sunEdge`, `horizonGlow`, `sunNeon`, `shaftGlow`),
   `flag`, `ball`, `span`, `octagon`, `rows`, `roundKit`, `atomic`, `sideOf`, `fits`, `fitsSpan`, `emit` (with the
   rising check), `host`, `lamp`, `spot`. New: `between` (a box from point A to point B, its square section kept
   square to the frame), `disc` (an octagon facing the pit), `hangRows` and `hangGroups`, `cylinder`.
2. `B7.build(cfg)`: the shell and the landing (BiomeBuild); folders Heroes, Props, Flow, Floating, Markers, Lights;
   `lead`, `tree`, `homestead`, `mesa`, `ute` always; unless `heroesOnly`: `cloudWall`, `cloudTops`, `sky` (the sun
   and the cloud banks), `ceilingDressing`, `animalSpots`, `effects`. Then `LF_AllowFloat` and `LF_AllowOverlap` on
   every bulb, the light and emitter asserts, and `Biome.markers`.
3. Asserts: colour keys; spans and octagons have size; every wall piece fits; every hung part at +101 or more and
   chunky under +110; the wheel's top and bottom in the windows (+83.3 to +86.333 and +40.7 to +43.667); every
   standing top in a rule 1 window; the rising particles end by +116; lights <= 12, emitters <= 30.

### 22.2 The hard parts

- **The wheel.** `W = frame * CFrame.new(0, hub, centreIn)`. Blade k: `W * CFrame.Angles(0, 0, rad(18 + 36k)) *
  CFrame.new((bladeFrom + tipStart) / 2, 0, 0)`, size `(tipStart - bladeFrom, bladeWidth, depth)`, where `tipStart`
  is the rim's inner radius at that angle less `tipLength`; its tip the same further out. Rim piece k: `W *
  CFrame.Angles(0, 0, rad(30k)) * CFrame.new(outer - t / 2, 0, 0)`, size `(t, 2 x outer x tan 15, depth)`, `t` =
  `rimLevel` for k = 3 and 9, else `rim`. The hub a ball at `W * CFrame.new(0, 0, depth / 2)`. Each gets `Round = true`.
  Calculated: the rim pieces meet at their outer corners; the 0- and 180-degree pieces stand upright.
- **The legs.** `between(A, B, 6)`: middle `(A + B) / 2`, `y = (B - A).Unit`, `x` the frame's along axis made
  square to `y`, `CFrame.fromMatrix(middle, x, y)`, size `(6, |B - A|, 6)`. Both ends are inside the deck and the
  footing plate.
- **The head.** A Part with `Shape = Cylinder` (its axis is its X): `CFrame.fromMatrix(at, in-axis, up)`, size `(12,
  8, 8)`.
- **The skin.** `Art.ringFace(model, cfg, "Skin", 111.6, cliffTop, cliffTop - 0.4, 0.4, look("cloud"), spec)` with
  `spec(side)` returning `{ { -4.7, 4.7 } }` for the alcove's side; one more panel over the alcove.
- **`disc()`** for the sun: four boxes `D x D tan 22.5 x thickness` turned 0, 45, 90 and 135 degrees about the frame's
  Z (the frame from `Biome.onWall` at ring 160).
- **Hang rows.** `rows` with `y` read downward: a block's centre at `-(d + b / 2)` from the ceiling frame; the model's
  pivot at its top centre (`Art.pivotBottom(m, ceilingFrame)` is replaced by a pivot at the top).

### 22.3 `B7.cutRisks(root, cfg)` (dev; changes nothing)

Biome 6's check with three changes:
1. Reach, walls and edges from `B.drop` (rings 112, 160, 160).
2. The cap's face applies only where `drop.capFace[k]` is given (level III, ring 111).
3. **Parts marked `Round`, and Cylinder parts, skip rule 2** (R-B7-1); balls as before. Transparent parts (0.9 or
   more) are skipped; the shafts (0.55) are checked.

Attributes read: `CutOK`, `EdgeOK`, `Hung`, `Across`, `Round`. **Acceptance: an empty list.**

---

## 23. Checks and acceptance

1. `Dev.run("biome", 7)` builds with no assert.
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 overlaps, markers (BiomeNameplate 5, ElevatorStop 1,
   BiomeLanding 1), **9 AnimalSpots**, the audit (float, bury, pivots); self-test 8 of 8.
3. `budgetReport`: lights 10, emitters 20, under the mobile caps.
4. `B7.cutRisks` empty (with R-B7-1).
5. FloorEdges "B07: L1 clear; L2 clear; L3 clear".
6. Captures with DropShots (tilt 15, side 5, the 4-stud stand-in, HUD zones drawn): the fall to +17, the pass, and
   the stops +100, +93, +75.3, +60, +43.7, +32.7, +17, +1. Compare with section 12.
7. A Neon swatch row under the preset: `sunEdge`, `horizonGlow`, `sunNeon`, `shaftGlow`, `glowNeon` (5.6).
8. One council (fall, pass and the eight stops), at most one fix round (brief v4).

---

## 24. Open questions for the world session

1. **R-B7-1, the round wheel.** Grant it? Two other ways, if not:
   - (a) test faces, not bounds: a part has a horizontal edge only where one of its faces lies within 10 degrees of
     level (R1's own wording, "horizontal edges only", made exact; it would hold for every biome). The blades (18
     degrees or more off level; the two upright ones have their ends hidden) then pass. The rim's level top and bottom pieces would not (their inner faces, +82.75
     and +43.75, face the wheel's middle), so the rim turns 15 degrees: a corner at its top and bottom, hub +63.2,
     span +40.7 to +85.7. The cost: at the deepest level II stops (+43.7 to +46) its two lowest pieces show as thin
     tilted slivers over the dirt;
   - (b) shrink the wheel to 18 across and hang it at +101 to +119 under the root (hung, never cut), with a bare
     tower from the platform to the shaft. Level II then loses its focal point to the tree and the sun. Not
     recommended.
2. **The tile under the clouds.** BiomeBuild tiles every cliff, so the cloud wall needs a 26-piece skin to hide the
   checker the bible forbids. Keep the skin (no shared change), or add an optional BiomeBuild key (for example
   `cliffTile = { [2] = false }`) and drop the skin?
3. **`capLipNeon` on both terraces.** The floor I lip at the pit edge (-3.6 to +0.4) glows as a thin ring 0.4 over the
   bottom cap's crust. Accept? It is under every level III stop's dirt; the fall and the pass see it.
4. **`nextMarker.neon[7]`:** `{ "glowPart", 1 }` (white, safe) or the green `orePart` (the biome's accent, but green
   Neon renders as a hot lime and is uncalibrated)?
5. **The two translucent shafts** (transparency 0.55) break biome 6's "transparency 0 or 1" builder rule; the bible
   names them as the only see-through parts. Accept?
6. **Changes against the bible** for its rebuild (section 25), above all: no tail vane, the tower darker than the
   cap, the mesa in sandstone, the sun higher in the sky.
7. **The bottom cap and floor I's cap** overlap from -3.6 to 0 while `BuiltBiomes` is 7 (biome 6's open question 1
   again). A shared fix, or accept?
8. **The level I crust** is Ember Core's near-black dirt in the game: the dark band over level I's bright slot is the
   game's. Worth naming as fixed in the council's evidence.
9. **Not run:** no Luau compiler here; every number is calculated. The first `Dev.run("biome", 7)` is the compile
   check.

---

## 25. What changed against the bible

1. **The cross-section is on the level lines:** the cloud deck at +0.4 (was the cloud bank +8 and the cloud sea +2),
   the cloud bank at +42.667 from ring 112, open sky above; no hanging cliff on ring 128 and no far plain (a cliff in
   levels I and II would hide the sky the stops look at; its bottom would be a ledge over level II's dirt). The
   hanging land survives as the Hanging Mesa and the land overhead.
2. **No sky notches** (nothing to notch): the sky shows at levels I and II over the whole arc.
3. **The windmill:** at ring 88 (was 94); its wheel 45 across with 10 chunky blades (was 56 with 18), hub +63.25 (was +44),
   top and bottom in the edge windows; a single post below the platform; the platform on the I/II line; **no tail
   vane**; the tower in `tower` (the cap darkened), because cream legs merged with the pale sky and the lit land.
4. **The lead's low section** is a sun shaft from the cloud deck to the wheel (the bible's sun shafts, now two, under
   the wheel and the tree's crown).
5. **The stock tank** is 16 across (was 28) and part of the lead, beside the east legs.
6. **The Bottle Tree** at 226 (was 220), its trunk `bark` (darker than the bible's pale grey), its crown balls darker
   (`crown`) so they part from the mid-blue sky; it reaches all three levels.
7. **The homestead** at 148 ring 80 (was 140 ring 110) and 18 tall in the hung band (was about 50); **the ute** at 240,
   nose to the pit.
8. **The Hanging Mesa** at 146 (was 270), in sandstone with red-earth runnels (the bible's red earth was 0.063 from
   Ember Core's `emberRock`), its rim on the I/II line, no gums under it.
9. **The sun** at 210, centre +92 (was low in the deepest blue to the south-west, which the cloud bank now hides).
10. **The horizon band** (+110 to +118) is Neon.
11. **No compass pieces and no windsock:** the brief's v2 retired them; the stock tank and the ute stay as pieces.
