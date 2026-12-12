# Biome 9, Cheddar Moon: build spec v001

- **Date:** 2026-12-09. Stage 1 of CP3b for biome 9 (brief `research/phase3/impl/CP3B_BRIEF.md`, its v5 and v4 sections
  first). An independent critic reads this next; v002 and the code (`gen/ConfigB09.luau`, `gen/Biome09.luau`) follow it.
- **Designed for:** the game's stop pose (`DropShots.stopPose`, tilt 15, side 5, the 4-stud stand-in) at the final stops
  **level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1**, the fall (shovel +80 before a +17 stop) and
  the pass (shovel +95, no dirt).
- **Templates:** biome 8 (`b08_star_side_spec_v002.md`, `gen/ConfigB08.luau`, `gen/Biome08.luau`: helpers, `cutRisks`,
  seeded paint drawn inside its side, `lamp()` with `bulbClear`, `emit()` with the rise check, `spot()` reading `B.spot`),
  biome 6 for wall paint flags, biome 7's critique for the first-build traps. The code wins over this text.
- **Against the bible:** the bible's look is kept (a hollow cheese moon, a giant cream wedge, holey yellow walls with a
  mouse in every big hole, deep blue space through the moon's broken side, a small white sun). The layout is rebuilt for
  the three levels and the brief's level I rule; section 24 lists every change.
- **Numbers:** "calculated" means my scripts in `C:\Users\Bruh\AppData\Local\Temp\claude\s\656888746223\scratchpad\b09\` (`geo.py` copies `stopPose`; checked
  against biome 8's published numbers: angle to x at ring 120 within 0.005, the stand-in at x 0.446 to 0.565 with its top
  at row 0.372, the 10-stud one at 0.436 to 0.587 and 0.298, the phone one at 0.455 to 0.553; `wedge.py`, `frames.py`,
  `final.py` the stop frames; `fall.py` the fall and the pass; `vals.py` the colours under the preset's linear model).
  Nothing is measured in Studio. Rows are from the top, x from the left, desktop 16:9 unless a line says phone (844 x 390).

---

## V. The value plan per level (first, brief v5 point 6)

Rendered Oklab L of a vertical face under the preset of section 18 (Ambient (220, 216, 226); the b04 critic's linear
model: rendered = colour x Ambient, both linear; expect the screen about 0.03 lower). A face that points down (the
ceiling, the sky patch) adds `Brightness x ColorShift_Bottom` and renders 0.01 to 0.03 higher. Fixed fields: the
game's dirt (`digBase` (143, 122, 74), a lit top) about **0.64**; the crust over level I is Star Side's dirt
(about (49, 55, 76), seen from below) about **0.31**.

| level | darkest (what is behind) | lightest | the one focal piece | its step |
|---|---|---|---|---|
| **I** (+86.3 to +100, frame +86 to +120) | the deep blue behind the wedge: the ceiling's sky patch (`skyHole`, **0.39**) and the space band seen through the broken wall (`back1`, **0.38**) | the Great Wedge's cream face (`wedge`, **0.86**), its white Neon lantern pane and the small white Neon sun | **the wedge's summit**: a cream trapezoid with a golden rind outline, a mouse house in a 14 hole, a blue moonglow lantern and two lookout mice on its top edge (x **0.08 to 0.35**, rows 0.35 to 0.51 at +100: 0.27 of the frame's width) | **0.47** (cream on deep blue) |
| **II** (+43.7 to +75.3, frame +44 to +120) | the deep blue right of the wedge's slope (the sky patch and `back1` through the level II break, **0.38 to 0.39**) and the holes' deep shadow (`holeDeep`, **0.39**) | the wedge's cream face **0.86** and the warm Neon windows | **the wedge's slope with its row of three mouse houses**: the diagonal cream edge, rind-outlined, rising from the animal's shoulder to the top left, the three holes with blue doors and lit windows under it | **0.47** at the slope edge, **0.47** in the holes |
| **III** (+1 to +32.7, frame +1 to about +100) | the Big Hole's deep shadow and the wall's biggest dark holes behind the lower slope (`holeDeep` **0.39**) | the wedge's cream **0.86** | **the Big Hole**: a 24-across hole low on the wedge's foot holding the biggest mouse house (a tall blue door, two lit windows, a rope ladder, a rind porch on the II/III line over it) (x **0.15 to 0.30**, rows 0.29 to 0.51 at +17) | **0.47** |

- **Held in between, one step under the focal** (so nothing else competes with the cream): the cheese wall `cliff` 0.78,
  the ceiling (`ceiling`, from below) 0.75, the Hole Hotel's golden blocks 0.67 with a cream rim 0.84 (a thin outline
  only), the rind 0.61, the doors `pop` 0.64, the lantern frames 0.52. Only the wedge's face is cream over a large area.
- **The value structure is figure and ground in two families:** cream and yellow (the cheese) against deep blue (the
  sky). The lead stands against the blue at level I and II; at level III its focal is a dark hole cut into the cream.
  The yellow wall never stands behind the focal piece at a scored stop (V.1).
- **Level I is not dark and not flat:** at +100 the slot (rows 0.33 to 0.51) is about 0.44 of its width blue (0.38)
  with the cream summit over 0.27 of it, then the animal, then 0.23 of yellow wall and ceiling (0.75 to 0.78). Its mean is
  about 0.6, far over the crust's 0.31 above it and near the dirt's 0.64 below it. Brief v4 lesson 4's "lit horizon"
  is here a bright one: the yellow wall on the right and the white sun beside the summit.
- **Temperature per level:** the cheese is warm everywhere; the light steps cool going up. Level III: warm (the Big
  Hole's warm Neon windows, BigHoleLight warm). Level II: warm windows against the cool blue break. Level I: the cool
  white sun, the white lantern pane, the deep blue sky patch: the coolest frame.
- **Phones below quality 4:** no shadows are used; value and Neon carry it.

### V.1 The focal piece at each scored stop (calculated)

The 4-stud stand-in covers **x 0.446 to 0.565 from the dirt up to row 0.372**; the HUD covers rows under 0.12 and x over
0.8. The wedge stands left of the animal; its slope meets the dirt at x 0.35 (+100), 0.48 (+60) and 0.59 (+17), so the
diagonal moves right as the stop goes deeper. No focal piece is only inside the hidden patch (194 to 212 on ring 160).

| stop | focal piece | x | rows | behind it |
|---|---|---|---|---|
| **+100** | the summit: cream trapezoid, rind top band, the 14 mouse house (x 0.13 to 0.22, rows 0.38 to 0.51), the lantern (x 0.25 to 0.28, rows 0.37 to 0.43), two mice on the top edge (x 0.11 to 0.13 and 0.21 to 0.22, rows 0.34 to 0.37) | **0.08 to 0.35** | 0.35 to 0.51 | the sky patch (rows 0.33 to 0.42, x 0.06 to 0.44) and `back1` through the level I break (0.42 to 0.51); the sun right of the slope (x 0.37 to 0.39, rows 0.46 to 0.51) |
| **+93** | the same, taller; the mouse house whole (0.31 to 0.45) | 0.08 to 0.37 | 0.28 to 0.51 | the sky patch (0.25 to 0.39), `back1` |
| +86.3 | the summit and the upper slope (the I/II porch is just under the dirt) | 0.08 to 0.40 | 0.21 to 0.51 | the sky patch (0.18 to 0.35), `back1` |
| **+75.3** | the summit (its top under the HUD line), the mouse house (0.13 to 0.29), the lantern (0.13 to 0.19), the I/II porch (about 0.42), the slope to the dirt at x 0.43 | 0.08 to 0.43 | 0.12 to 0.51 | the sky patch and `back1` right of the slope; the far moon (x 0.42 to 0.45, rows 0.34 to 0.39) |
| **+60** | **the slope and the mouse row** (three 14 houses, x 0.08 to 0.39, rows 0.34 to 0.49); the slope edge at x 0.34 (row 0.15), 0.40 (0.32), 0.45 (0.45) | 0.08 to 0.48 | 0.12 to 0.51 | right of the slope: the sky patch (0.12 to 0.24), `back1` (0.25 to 0.40); the far moon (x 0.42 to 0.45, rows 0.28 to 0.33) |
| **+43.7** | the mouse row (rows 0.17 to 0.36), the I/II porch (0.08 to 0.14), the slope to the dirt at x 0.52 (behind the animal from row 0.37) | 0.08 to 0.52 | 0.12 to 0.51 | `back1` and `back2` right of the slope (rows 0.18 to 0.37) |
| **+32.7** | the II/III porch (about 0.42) and the Big Hole's top (0.45 to 0.51); the mouse row high (0.12 to 0.27) | 0.08 to 0.55 | 0.12 to 0.51 | the wall's big holes right of the animal; `back3` above the animal |
| **+17** | **the Big Hole** (x 0.15 to 0.30, rows 0.29 to 0.51) under the II/III porch (0.25 to 0.30) | 0.08 to 0.59 | 0.12 to 0.51 | the cream face around it; the lower slope at x 0.54 to 0.59 against the wall's big dark holes |
| **+1** | the Big Hole whole (rows 0.13 to 0.38), its ladder to the dirt, the whole lower wedge to the foot at x 0.62 | 0.08 to 0.62 | 0.12 to 0.51 | as +17 |

- **10-stud animal** (x 0.436 to 0.587, top row 0.298): at +60 it covers the far moon (rows 0.28 to 0.33, x 0.42 to 0.45)
  in part and the slope's last 0.04 near the dirt; every focal piece above stays clear.
- **Phone** (844 x 390): the summit at x 0.15 to 0.38 (+100), the stand-in 0.455 to 0.553, the sun 0.41 to 0.43, the
  Hotel 0.63 to 0.72. The title bar (x 0.35 to 0.65, rows 0.01 to 0.14) covers nothing at level I.

### V.2 Level I says "Cheddar Moon" on its own

At **+100** the biome owns rows 0.33 to 0.51 (the crust takes 0.12 to 0.33, the dirt below 0.51). In that slot, left to
right (calculated):
- deep blue sky through the moon's broken side (x 0 to 0.08), with Neon stars;
- **a giant wedge of Swiss cheese** (x 0.08 to 0.35): the cream face full of round holes with dark crescents, outlined by
  a golden rind, a mouse house with a sky-blue door and a lit window, a sky-blue moonglow lantern with a white pane at its
  top corner, two grey-lilac mice sitting on its top edge as lookouts, all against deep blue;
- **the small white sun** right of the wedge's slope (x 0.37 to 0.39) and **a far cheese moon** peeking beside it (x 0.42
  to 0.45);
- right of the animal, **the yellow cheese wall** (rows 0.41 to 0.51) with round holes in three sizes, a mouse house with
  a blue door, a rope ladder and an antenna mast, under **the yellow crust ceiling** (rows 0.33 to 0.41) with blue round
  holes and two **moonglow lanterns on sagging cheese strings** (x 0.60 and 0.78);
- **the Hole Hotel's slanted top block** (x 0.66 to 0.76): golden cheese with a cream rim, lit windows and a mast.

Cheese, holes, mice, a cheese wedge, a moon and a sun: nothing from levels II and III is needed. Star Side (above) has no
yellow, no holes and no wedge; its blue is navy and its glows aqua, so the shared deep blue never names the wrong biome.

---

## 0. Decisions on one screen

1. **One floor and a wall of our own.** BiomeBuild builds one terrace (the hole floor, +0.4, rings 64 to 160) and the
   space backdrop on ring 160. Biome09 builds **the moon wall** on ring 128 in three stripes split on the level lines,
   so **the moon's broken side** is a real opening: sides 150 to 195 at level I, 180 and 195 at level II, closed at
   level III; its sills on the level lines. No BiomeBuild edit.
2. **The lead, the Great Wedge** (frame 180, ring 74; three sections): a cream triangle face 20 deep, the tall end at
   148 degrees, a flat top at **+116**, the slope at 55 degrees down to the foot at 222. I: the summit with a mouse house,
   a lantern and two mice. II: the slope's row of three mouse houses. III: the Big Hole. Rind porches on the level lines.
3. **One hero, the Hole Hotel** (234): three stacked holey blocks, one per level, tops on the level lines, the top one
   on a slant (`Round`), cream rims.
4. **Ceiling:** yellow crust, our soft tile; **the sky patch** (an 84-across stepped round hole behind the summit), 24
   blue holes, six sagging cheese strings with moonglow lanterns at +110 to +120.
5. **Space** (only through the break): the bible's bands, Neon stars, **the small white sun** (level I) and **a far
   cheese moon** (level II). **Flow:** the Big Stretch at 128 (fall only).
6. **Rules** as biomes 6 to 8 with the rulings in force (0.1); no new ruling is asked.
7. **Stud language:** the wedge, the Hotel, the Big Stretch's lump and puddle studded; holes, lanterns, sun and moon
   octagons; no smooth balls or rings.
8. **Light:** 7 PointLights plus the landing's, **8 of 12**; **24 emitters** of 30. **Palette:** BiomePalette[9] as
   generated; one warm Neon (`windowNeon`, biome 7's measured warm gold).
9. **Budget (calculated):** about 2,270 parts (expect up to 2,800), about 2,700 instances, **10 AnimalSpots**. Atomic:
   `GreatWedge`, `HoleHotel`.

### 0.1 The rulings in force (no new one asked)

| # | ruling | here |
|---|---|---|
| R1 | Rule 2 covers horizontal edges only; vertical pieces rising out of the dirt pass; a strip 0.6 proud or less is paint | 3.3 |
| R2 | BiomeBuild's 1-stud cap overhang stays (unused: one floor at the pit edge) | 2.1 |
| R3 | Hung pieces keep `hangFloor` 101 and chunky bodies under `hangThin` 110 | 3.4 |
| R4 | A floor-standing top is safe at +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up | 3.2 |
| R5 | At most 12 lights (all on the lead and heroes), 30 emitters; the build asserts both | 13, 17 |
| b7-1 | `Round`: no face within 20 degrees of level passes rule 2; the cut rule holds | 3.5 (the Hotel's top block) |
| b7-F, b8-1 | `Foliage`, `Afloat` | not used |

---

## 1. The band, the levels and the views (calculated)

### 1.1 Numbers

| | band | world y | depth under the rim |
|---|---|---|---|
| band top | +128 | -1040 | 1032 |
| ceiling | +120 | -1048 | 1040 |
| line I/II | +85.333 | -1082.667 | 1074.667 |
| line II/III | +42.667 | -1125.333 | 1117.333 |
| band bottom (the bottom cap's top with `BuiltBiomes = 9`) | 0 | -1168 | 1160 |

### 1.2 Stops and the dirt

No stop falls in **+32.667 to +43.667, +75.333 to +86.333 or +100 to +120**: thin parts live only there. The dirt
(GroundFill) stops at the first part that answers queries and is 6 or more across. Every dressing part has CanQuery off;
the moon wall and its teeth have it on. So the dirt reaches **ring 128** on the wall's sides and **ring 160** in the
break (level I: sides 150 to 195; level II: sides 180 and 195).

### 1.3 The stop camera and the HUD

For the 4-stud animal the camera is about 2 over the dirt, 12.4 north of the animal, 5 east, looking level. Angle to x on
ring 128 (the wall): 142.5 -0.05, 150 0.07, 157.5 0.16, 172.5 0.30, 187.5 0.41, 202.5 0.50, 217.5 0.60, 232.5 0.70, 247.5
0.84. Left of the animal: 145 to 194; right of it: 212 to 243; the HUD fifth from about 243.

### 1.4 The slot per stop

- **At 180 (the break):** at +100 the crust takes rows 0.12 to 0.33, the sky patch 0.33 to 0.42, `back1` 0.42 to 0.51;
  at +93 the patch is 0.25 to 0.39, at +86.3 0.18 to 0.35. At +75.3 the patch reaches the HUD line, `back1` runs to
  0.47; at +60 the patch is 0.12 to 0.24, `back1` 0.25 to 0.40, `back2` 0.40 to 0.49; at +43.7 `back1` 0.18 to 0.33,
  `back2` 0.33 to 0.42. At level III the wall stands to +42.667 (rows 0.46, 0.38, 0.29 at +32.7, +17, +1), the level II
  break's blue above it.
- **At 225 (the wall):** at +100 the ceiling 0.33 to 0.41 and the wall 0.41 to 0.51; at +60 the wall from 0.19; at level
  III the wall to the HUD line.
- The crust overhead at level I is the game's (Star Side's dirt, slate): fixed, named in the evidence.

### 1.5 The floor edge

The gate: **"B09: L1 clear; L2 clear; L3 clear"**. Every ray meets the moon wall (full height to +120 on its sides) or,
in the break, the backdrop (ring 160, CanQuery on, top +120). The sills are under the dirt of every level they open to
(+42.667 under level II's stops, +85.333 under level I's) and 10 or more over every stop of the level below. The teeth
end at +85.333 or +110: 10 or more over every stop they face. The floor (+0.4) is under the deepest stop (+1).

---

## 2. The cross-section

### 2.1 The profile

| piece | ring | from | to | what it is |
|---|---|---|---|---|
| the hole floor | 64 to 160 | cap -3.6 | **+0.4** | `capTop = "floorTop"` (calm cream) with the soft tile (`capTopTile = { 1 }`), a 2-wide `rind` lip at the pit edge; six dimples |
| the moon wall | 128 to 136 | +0.4 | +120 | Biome09's own: stripe III +0.4 to +42.667 (all 24 sides), stripe II +42.667 to +85.333 (not 180, 195), stripe I +85.333 to +120 (not 150, 165, 180, 195); `cliff` with the soft tile; three teeth at the break's edges |
| space | 160 | +0.4 | +120 | the backdrop: `back1` (+85.333 to +120), `back2`, `back3`, `back4` (21.333 each), `back5` (+0.4 to +21.333) |
| ceiling | 66 to 168 | | +120 | the slab's underside in `ceiling` (crust yellow) with our soft tile (`ceilingTile = true`) |
| trim (under the crust) | 64 | +120 | +128 | `ceiling`, `cliff` (tiled), `rind` |

`terraces = { { floor = 0.4, inner = 64, outer = 160 } }` builds exactly as biome 8's (no cliff, the cap from -3.6 to
+0.4 over the bottom cap, the backdrop from +120 down to +0.4: 104/3 + 3 x 64/3 + (64/3 - 0.4) = 119.6). The backdrop on
ring 160 is whole all round; only the break shows it.

### 2.2 The cross-section in the bible's words (text for the world session)

"Inside a giant hole in a hollow cheese moon: the hole floor (+0.4), cream with dimples; the hole's yellow cheese wall
on ring 128 full of round holes with a mouse in every big one, broken open toward the south into deep blue space, wide at
level I (150 to 195), narrower at level II (180 to 195), whole at level III; the crust overhead yellow with round blue
holes and a great round sky hole behind the Great Wedge. The Great Wedge stands on the floor from 148 to 222, its tall
cream end at the east and its slope falling west; the Hole Hotel at 234; the Big Stretch at 128."

---

## 3. Shape language and the rules

### 3.1 Against both neighbours

- **Above, Star Side:** dark navy open space, floating boxes, a white tower with aqua lights. Cheddar Moon answers solid,
  sunny and warm: everything stands on the ground or hangs from the crust, the light turns from aqua to warm gold and
  cool white, and its one tall thing is a wedge (a diagonal), not a tower. Its blue is the palette's lifted periwinkle
  (`back1` L 0.42), never navy (Star Side's `back1` 0.15).
- **Below, Void Isles:** dark violet islands with no wall. Cheddar Moon is the last solid wall; no violet, no floating.
- **Shapes:** one giant diagonal (the wedge's slope), heavy flat-faced blocks (the Hotel, the wall), round holes in three
  sizes (8, 14, 24) as octagons. Only the holes, lanterns, sun and moons are round.

### 3.2 The cut rule and rule 1 (as biomes 6 to 8)

1. Every dressing part has CanQuery off.
2. Inside the reach at stop heights (every level: ring under 160), every part's horizontal slice is 6 or more across
   (`Across`, or the smaller of the two sizes that are not its most vertical axis), or the part is a ball, or wall-mounted
   (far side within 3 of ring 128 or of ring 160, `drop.walls`), or `CutOK` (a flat strip 0.6 or less proud on a body).
3. **Thin parts (under 6 across) only in heights no stop reaches:** +32.7 to +43.6 (the II/III porches), +75.4 to +86.3
   (the I/II porches), +100.1 and up (the lantern, its arm, the mice, the masts, the strings and their lanterns).
4. Rule 1, floor-standing tops at +1.3 or under, +40.7 to +44, +83.3 to +86.6, or +108 and up: the dimples (+0.6), the
   Big Stretch's puddle (+1.2), the porches (+42.667, +85.333), the Hotel's blocks (+42.667, +85.333), the wedge's top
   (+116), the teeth (+85.333, +110), the sills (+42.667, +85.333). Asserted for these.
5. **Every standing top ends 2 or more under the ceiling (+118):** the wedge +116, the mice +118, the Hotel's top corner
   +113.3, its mast tip +117 (asserted, `clear` 2).

### 3.3 Rule 2, the edge rule (R1)

| level | reach | no horizontal edge in |
|---|---|---|
| III | ring under 160 | +1.31 to +40.69 |
| II | ring under 160 | +44.01 to +83.29 |
| I | ring under 160 | +86.61 to +107.99 |

Where the edges are and why each passes:
- **Outside the bands:** the wedge's box and WedgePart (-1 in the floor's cap, +116); the lantern, its arm and the mice
  (+109.6 and up); the Hotel's mast (+109 to +117); the Big Stretch's lump (+112, +116); dimples and puddle (+0.6, +1.2).
- **In the windows:** the porches (+41.667 / +42.667, +84.333 / +85.333); the Hotel's low and mid blocks (+42.667,
  +85.333; the low block's foot at -1).
- **`Round`:** the Hotel's top block. **`EdgeOK`:** the Big Stretch's ropes (every end inside the puddle, another rope or
  the slab). **Hung:** everything in Floating (3.4).
- **Paint:** rind bands, holes, doors, windows, ladders and rims on the wedge and the Hotel (`CutOK`, 0.3 to 0.45 proud);
  wall paint (ring 128) and space paint (ring 160), 0.2 to 0.5 proud of their wall.

`B9.cutRisks` lists every breach as biome 8's does. Acceptance: an empty list.

### 3.4 Hung pieces (R3)

Floating holds the sky patch, the ceiling holes and stars, the six strings with their lanterns and one mouse: every part
ends at **+110 or higher** (so `hangFloor` 101 and `hangThin` 110 both hold for thin strings). The lowest: the lanterns'
bases +110.2, the strings' low segments +110.6.

### 3.5 Round parts (biome 7's ruling)

The Hotel's top block only: a 20 x 26 x 9 block turned 22 degrees about the in-axis: its faces are 22 degrees or more
off level (roundTilt 20), its slice 9 across. `B9.cutRisks` reads `Round` and `levelTilt` exactly as `B8.cutRisks`.

### 3.6 Rules for the builder

1. Sizes on the 2-stud grid from the floor or the ceiling; the level lines are a third off it.
2. Plastic with `SurfaceType.Studs` on every face (`studs(p)`) for the wedge, the Hotel's blocks, the Big Stretch's lump
   and puddle and the mice; SmoothPlastic for paint; Neon for the sun, panes, windows and stars. Transparency 0 or 1
   everywhere (no see-through part).
3. Every colour a key of `B09.colors` with a comment, or the palette (5.3, 5.4).
4. Anchored; CanCollide, CanTouch, CanQuery and CastShadow off on all dressing; the moon wall and teeth `query = true`,
   no collide (as BiomeBuild's inner cliffs).
5. Nothing inside ring 64 (the wedge's face at ring 74, its lantern at 70, the porches at 71); every light bulb's nearest
   point at `bulbClear` 64.2 or more (asserted); the notch at north and the landing's column (345 to 15 inside ring 90)
   clear.
6. Every wall-paint piece on ring 128 fits its side (half side 16.85, `wallMargin` 0.5: **16.35**), every space piece on
   ring 160 (**20.56**); every seeded piece draws its centre in +-(limit - half its width).
7. Every model pivots at its lowest point (`Art.pivotBottom`). Wall and space paint models carry `LF_AllowFloat` and
   `LF_AllowBury` (biome 6's lesson 3); Floating models `LF_AllowFloat`; the strings' lanterns, the rope ladders and the
   dimples `LF_AllowOverlap` where they sit on another model.

---

## 4. The places and the angle plan

Angles from the axis, 0 north, clockwise. Seen arc about 145 to 243 on ring 128; the animal hides 194 to 212.

| angle | ring | heights | levels | piece |
|---|---|---|---|---|
| 148 to 222 | 74 (face) to 94 (back); 87 at the tall end, 100 at the foot | -1 to +116 | I, II, III | **Great Wedge** (frame 180, ring 74) |
| 234 | 102 to 118 | -1 to +113.3 | I, II, III | **Hole Hotel** (frame ring 110) |
| 128 | 100 | 0 to +120 | fall | the Big Stretch |
| 150 to 195 / 180 to 195 | 128 | +85.333 to +120 / +42.667 to +85.333 | I / II | **the broken side** (openings in the moon wall) |
| 184 | 160 | +101 to +114 | I | the sun (side 180) |
| 192 | 160 | +104 to +116 | II (and I) | the far cheese moon (side 195) |
| 170 | 70 to 154 | +119.8 | I, II top | the sky patch |
| 220, 246; 110, 70, 290, 320 | 84 | +110 to +120 | I; fall | strings with lanterns |
| all | 128 | +0.4 to +120 | all | wall paint (holes, mouse houses, ladders, masts) |
| 115, 262, 300, 60 | 96 | +0.4 | pass | floor spots |

Keep-outs (calculated): the wedge's foot (world (-67, 74) to (-67, 94)) is 8.4 or more from the Hotel's nearest corner
(-75.4, 69.7); the wedge's back corners reach ring 115.4 (foot) and 104.7 (tall end), under the wall's 128; the
Big Stretch (rings 88 to 112 at 128) is 14 or more from the wedge's tall end (rings 74 to 104 at 148); no lantern string
over the Hotel (its top block's x 0.66 to 0.76 against the strings at x 0.60 and 0.78).

---

## 5. Colours

### 5.1 Palette (BiomePalette[9], generated, unchanged)

| key | colour | L | rendered | use |
|---|---|---|---|---|
| cliff | (255, 207, 63) `#FFCF3F`, soft tile | 0.87 | 0.78 | the moon wall, trim stripe 2, the Big Stretch's lump |
| second | (217, 176, 54) | 0.77 | 0.68 | the tile's dark square (BiomeBuild); not used by Biome09 |
| cap | (255, 240, 179) | 0.95 | 0.85 | BiomeBuild (the pit panels' look); the plates use `plate` |
| pop (accent) | (63, 169, 255) `#3FA9FF` | 0.71 | 0.64 | mouse doors, mast tips, AnimalSpot pads |
| glow, glowNeon | (232, 240, 255) | 0.95 | | the landing's strip and lamp; the sun and the lantern panes (Neon, renders white) |
| oreNeon | (63, 169, 255) Neon | | | not used (blue Neon unmeasured) |
| back1 to back5 | (62, 70, 134), (70, 80, 154), (82, 96, 166), (100, 116, 180), (126, 140, 196) | 0.42 to 0.65 | 0.38 to 0.58 | the space bands; `back1` also the sky patch and ceiling holes |
| digBase | (143, 122, 74) | 0.59 | 0.64 (lit top) | the game's dirt at the stops |

### 5.2 The model

A vertical face is lit by Ambient; a top by Ambient + Brightness x ColorShift_Top; a bottom by Ambient + Brightness x
ColorShift_Bottom (linear, before the grade). Section 18: Ambient (220, 216, 226), Brightness 0.7, top (236, 242, 255),
bottom (110, 92, 64).

### 5.3 The colour keys BiomeBuild reads

| key | colour | use |
|---|---|---|
| ceiling | (240, 186, 52) | the slab's underside (tiled), trim stripe 1; renders 0.75 from below |
| plate | (255, 240, 179) | the name plates (the cap's cream) |
| plateText | (24, 100, 180) | the names: the accent darkened (L 0.50 on 0.95) |
| recess | (112, 70, 24) | `Biome.alcove` only (unused); given so no shell path can assert |
| floorTop | (246, 222, 140) | `capTop`: the hole floor, calm cream, tiled |
| rind | (206, 138, 40) | `capLipColor` (plain), trim stripe 3 |
| cliff, back1 to back5, glowNeon, pop, cap, digBase | palette | trim stripe 2, the bands, the landing, the pit panels, the dig volume |

`capTop = "floorTop"`, `capTopTile = { 1 }`, `capLip = 2`, `capLipColor = "rind"` (no `capLipNeon`). No
`landingColors` (the shared landing at north, out of every frame).

### 5.4 The biome's own colours (`B09.colors`)

Rendered = the vertical face (5.2). Each is 0.10 or more from every neighbour's accent and glow in Oklab (Star Side
(0, 245, 228) and (51, 232, 255), Void Isles (217, 60, 255)); none in the pink band (hue 330 to 25 at chroma 0.08 or
more); every own colour has luminance 0.07 or more.

| key | colour | L | rendered | lum | nearest neighbour | use |
|---|---|---|---|---|---|---|
| wedge | (255, 244, 204) | 0.966 | **0.86** | 0.903 | 0.188 | the Great Wedge: the only cream mass |
| rind | (206, 138, 40) | 0.687 | 0.61 | 0.315 | 0.305 | the wedge's outline, porches, the floor lip, trim stripe 3, masts |
| wedgeHoleRim | (236, 206, 128) | 0.860 | 0.75 | 0.635 | 0.195 | the outer disc of a hole on the wedge |
| holeRim | (224, 160, 34) | 0.749 | 0.65 | 0.411 | 0.273 | the outer disc of a hole on the wall and the Hotel; the ceiling holes' rims |
| holeDeep | (112, 70, 24) | 0.434 | 0.39 | 0.079 | 0.392 | every hole's deep shadow (also `recess`) |
| hotel | (232, 160, 40) | 0.758 | 0.67 | 0.425 | 0.276 | the Hole Hotel's blocks: a step under the wall |
| hotelRim | (255, 236, 170) | 0.943 | 0.84 | 0.842 | 0.192 | the Hotel's lighter rim (brief v5 point 9) |
| skyHole | (62, 70, 134) = back1 | 0.421 | 0.39 from below | 0.071 | 0.329 | the sky patch and the ceiling holes (the palette's own role) |
| ropeBlue | (36, 112, 196) | 0.544 | 0.48 | 0.159 | 0.285 | rope ladders |
| lanternFrame | (40, 124, 214) | 0.584 | 0.52 | 0.197 | 0.272 | moonglow lantern frames and caps, the wedge's lantern arm |
| string | (255, 226, 120) | 0.916 | 0.80 | 0.770 | 0.208 | melted cheese strings, the Big Stretch's ropes |
| moonFar | (236, 204, 104) | 0.853 | 0.74 | 0.620 | 0.205 | the far cheese moon |
| moonFarShade | (196, 156, 64) | 0.713 | 0.62 | 0.359 | 0.265 | its craters |
| sunHalo | (206, 220, 250) | 0.893 | 0.78 | 0.712 | 0.127 | the sun's halo (plain) |
| dimple | (226, 190, 90) | 0.814 | 0.71 | 0.537 | 0.217 | floor dimples |
| mouse | (176, 168, 190) | 0.745 | 0.65 | 0.410 | 0.182 | mice (grey-lilac, chroma 0.032: not pink) |
| mouseEar | (150, 140, 168) | 0.658 | 0.58 | 0.281 | 0.241 | mouse ears and tails |
| windowNeon | (204, 112, 26), Neon | | warm gold | | | lit windows (measured in biome 7: renders warm gold) |
| starNeon | (220, 230, 255), Neon | | white | | | stars |
| lightWarm, lightCool | (255, 214, 150), (226, 236, 255) | | | | | the lights' colours only |

### 5.5 The value ladder

Section V. Lead (wedge 0.86) over the wall (0.78) and ceiling (0.75) over the Hotel (0.67) and rind (0.61) over the
deep holes and sky (0.38 to 0.39). A bright biome: the lead is the lightest mass; its silhouette is held by the rind
outline (0.61) against the yellow and by deep blue (0.38) behind it at levels I and II.

### 5.6 Neon (brief v4 lesson 6, v5 point 5)

- `glowNeon` (palette, near-white) and `starNeon` render white. The sun, the lantern panes and the stars use them.
- `windowNeon` (204, 112, 26) is biome 7's measured warm gold. Pale oranges render lemon, so no paler warm Neon is used.
- No blue Neon: the accent stays a plain colour (doors, frames, tips). Biome 5's lesson: Neon on a saturated colour
  shifts hue.
- **Measure first:** a swatch row (`windowNeon`, `glowNeon`, `starNeon`, the wedge's cream under SummitLight and the
  lantern pane) under the preset, and one +100 capture, before the full capture.

---

## 6. The lead: the Great Wedge in three sections

`lead.angle` 180 (BiomeReveal reads it). One Model `GreatWedge` in Heroes (Atomic). Frame `Kit.frame(cfg, 180, 74, band
bottom)`: along + is clockwise (WEST, right in the frames), in + toward the pit, so the triangle face is the plane in = 0
(ring 74) and the body runs to in -20. Every part has `Element = "lead"` and `Section` "high", "mid" or "low". Paint on
the face sits at in 0 to +0.45 and carries `CutOK`.

### 6.1 The body

| part | along | up | in | what |
|---|---|---|---|---|
| tall block | -46 to -14 | -1 to +116 | -20 to 0 | box, `wedge`, studded |
| slope | -14 to +67.9 | -1 to +116 | -20 to 0 | **one WedgePart**, `wedge`, studded: Size (20, 117, 81.9), CFrame.fromMatrix(centre, frame.ZVector, frame.YVector), so its local +Z is the frame's -X (east) and its full height stands at along -14 (Kit's measured note: the right angle at local -Y, +Z) |

The slope is 55 degrees (117 over 81.9). Its foot meets the floor (+0.4) at along +66.9 (ring 99.8, angle 222). Slices: at +100
the face spans along -46 to -2.8 (43 across), at +60 to +25.2, at +17 to +55.2; the WedgePart's `across()` is 20.

### 6.2 The rind outline (paint, `CutOK`, 0.3 proud, `rind`)

| band | where |
|---|---|
| top | along -46 to -14, +113.5 to +116 |
| tall end | along -46 to -43.5, +0.4 to +116 |
| slope | a strip 2.5 wide along the slope line, its outer edge 0.2 inside it, from (-14, +116) to the floor: `bar()` on the face, about 141 long, turned 35 degrees from vertical |
| base | along -43.5 to +64, +0.4 to +2.4 |

### 6.3 High (level I): the summit

| part | where | size | colour |
|---|---|---|---|
| summit house | a 14 hole at (-32, +107) | rim disc 14 (0.2 proud), deep disc 9.8 set 2.1 high (0.35 proud), door 2.8 x 4.8 on the deep disc's foot (0.45), window 2.2 square upper right (0.45) | wedgeHoleRim, holeDeep, pop, windowNeon |
| holes | 8 at (-42, +111) and (-22, +102.5) | as above without door | wedgeHoleRim, holeDeep |
| lantern arm | along -18, in 0 to 5, +115 to +116 | 1 x 1 | lanternFrame |
| moonglow lantern | at (-18, in 4) | base 4 x 0.6 x 4 (+109.6), frame body 3.4 x 3.8 x 3.4 (+110.2 to +114), two Neon panes crossed 3.8 x 3 x 2.4 (+110.6 to +113.6), cap 4.4 x 0.8 x 4.4 (+114 to +114.8), hook 0.6 (+114.8 to +115) | lanternFrame, glowNeon |
| lookout mice, 2 | on the top edge at along -40 and -26, in -1 to +1, sitting (+116 to +118) | body 2 x 1.2 x 2.4, head 1.2 cube, two ears 0.8 x 0.8 x 0.2, tail 0.3 x 0.3 x 2 | mouse, mouseEar |
| I/II porch | along -40 to -24, in 0 to 3, **+84.333 to +85.333** | slab | rind; spot WedgePorchI on it |

At +100 (V.1): the summit x 0.08 to 0.35, its house x 0.13 to 0.22, rows 0.38 to 0.51; the lantern x 0.25 to 0.28; the
mice on the top edge against the sky patch.

### 6.4 Mid (level II): the slope's mouse row

| part | where | size | colour |
|---|---|---|---|
| mouse row, 3 houses | 14 holes at (-38, +70), (-20, +70), (-2, +70) | as the summit house | wedgeHoleRim, holeDeep, pop, windowNeon |
| holes | 8 at (-42, +55), (-10, +54), (+12, +58) | | |
| ladder 2 | along -20, from the II/III porch (+42.667) to the middle house's door (+64.7): two rails 0.6 wide, rungs 3 x 0.5 every 3.5 | 0.3 proud | ropeBlue |

The slope at +77 (the row's top) is at along +13.3: the right house (to +5) stays 8 inside it. At +60 the row is at
x 0.08 to 0.39, rows 0.34 to 0.49; at +43.7 rows 0.17 to 0.36.

### 6.5 Low (level III): the Big Hole and the foot

| part | where | size | colour |
|---|---|---|---|
| **the Big Hole** | (-24, +28): +16 to +40 | rim disc 24 (0.2), deep disc 18 set 2.4 high (0.35) | wedgeHoleRim, holeDeep |
| its house | on the deep disc | door 4.4 x 8.4 (0.45), two windows 3 square (0.45) either side over the door, at +30 | pop, windowNeon |
| II/III porch | along -32 to -16, in 0 to 3, **+41.667 to +42.667** | slab, over the Big Hole | rind; spot WedgePorchII |
| ladder 1 | along -24, +0.4 to +17 (the floor to the Big Hole's door) | as ladder 2 | ropeBlue |
| holes | 14 at (+14, +16), (-40, +10), (+30, +8); 8 at (-40, +33), (+4, +34), (+40, +6) | | |

Every hole is inside the face with 1 or more to spare (asserted against the slope line: centre along + radius + 1 under
the slope's along at the hole's top). At +17 the Big Hole is x 0.15 to 0.30, rows 0.29 to 0.51; at +1 rows 0.13 to 0.38.

### 6.6 What each level sees of the lead

I: the cream summit against deep blue. II: the long slope from the top left to the animal's shoulder against blue, the
row of houses under it. III: the cream foot with the Big Hole under its porch. Positions: V.1.

---

## 7. The hero: the Hole Hotel (234, frame ring 110; every level, right)

Model `HoleHotel` in Heroes (Atomic). Frame `Kit.frame(cfg, 234, 110, band bottom)`. Studded `hotel`, cream rims.

| part | along | up | in | what |
|---|---|---|---|---|
| low block | -12 to 12 | -1 to **+42.667** | -8 to 8 | box |
| mid block | -10 to 10 | +42.667 to **+85.333** | -8 to 4 | box (set back 4: the low block's top is a 4-deep ledge) |
| top block | 20 x 26 x 9 | from +85.333 | -8 to 1 | box turned **22 degrees** about the in-axis (its top leaning clockwise), its bottom face's centre at (0, +85.333, -3.5): the low bottom edge buried to +81.6, the high one at +89.1, the top corner at **+113.3**; `Round` |
| rims | the pit faces' vertical edges (1.5 wide) and top edges (1.2 tall: +41.467 to +42.667, +84.133 to +85.333); the top block's four face edges | 0.3 proud, `CutOK` | hotelRim |
| low block holes | house 14 at (-4, +24); 8 at (6.5, +36), (6, +12) | | holeRim, holeDeep, pop, windowNeon |
| mid block holes | houses 14 at (-1.5, +54) and (-1.5, +73) | | |
| top block holes | house 14 at (-3, 12) and 8 at (5, 20) in the block's own face frame (up from its bottom face) | | |
| mast and tip | along +6, +109 to +116 (1 x 1, its foot inside the block), tip 2 x 1 x 2 (+116 to +117) | | rind, pop |
| spots | HotelLedge (6, in 6, +42.667); HotelBalcony (-6, in 2.5, +85.333) | | pop |

- The high bottom edge's gap over the mid block (+85.333 to +89.1) is the "set on a slant" of the bible.
- **Lights:** HotelTopLight (0, +100, in 12), HotelLight (0, +64, in 12), HotelLowLight (0, +22, in 14): rings 98 to 96.
- Seen (calculated): x **0.66 to 0.76**; at +100 the top block (rows 0.43 to 0.51); at +60 the mid block (0.33 to 0.51)
  and the top block (0.13 to 0.35); at +17 the low block (0.33 to 0.51) and the mid block to the HUD line; phone 0.63 to
  0.72. Lower in value than the wedge (0.67 against 0.86), with a lighter rim (0.84) against the wall (0.78).

---

## 8. The moon wall, the broken side and the floor

### 8.1 The moon wall (Shell, Biome09)

Three calls of `Art.ringFace(ctx.shell, cfg, name, 128, yTop, height, Sh.cliffThickness, { color = C.cliff, query =
true }, spec)` with yTop relative to ORIGIN (biome 7 critique minor 1): `MoonWallIII` (+0.4 to +42.667, every side),
`MoonWallII` (+42.667 to +85.333, `spec` skips sides 12 and 13), `MoonWallI` (+85.333 to +120, skips sides 10 to 13).
Each piece gets the soft tile on its pit face (`Art.tileWall(cfg, part, "Back", false, Art.ringTileU(cfg, 128), e.from +
Kit.halfSide(cfg, 128))`, as BiomeBuild's cliffs), `Element = "moonWall"` and the tag `LF_Ground`. Joints at the level
lines between present stripes are inside the wall; the exposed tops are the sills.

### 8.2 The broken side's edges

| piece | side, along | heights | what |
|---|---|---|---|
| tooth 1 | side 150, -16.35 to -9.35 | +85.333 to **+110** | the level I break's left edge, stepped |
| tooth 2 | side 180, -16.35 to -9.35 | +42.667 to +85.333 | the level II break's left edge |
| tooth 3 | side 195, +9.35 to +16.35 | +42.667 to **+110** | the right edge |
| rind faces | the exposed end faces of the stripes and teeth | 0.2 proud | the moon's golden crust where it broke |

Teeth are wall pieces (Shell, `query = true`, tiled, 8 deep, 7 wide). With them the break's edge steps down and in
like broken cheese, and every top is a rule 1 window or +110. A spot, **BrokenSill**, sits on the sill of side 165
(ring 132, +85.333).

### 8.3 Wall paint (Props, one model `Wall_<side>` per side, `LF_AllowFloat`, `LF_AllowBury`)

Every piece is flat paint in front of ring 128 (`Biome.onWall`), 0.2 to 0.5 proud, inside +-16.35. Per stripe present on
a side, three slots that cannot overlap (asserted):
- **M**, a 14 hole (or a 24 hole where listed), centre along in [-9.35, -3] (a 24: centred, along in [-4.35, -3]), height
  in [stripe bottom + 12, top - 12] (stripe I: top - 20, so a mast fits under the ceiling);
- **S1**, an 8 hole, along in [8.5, 12.35], height in [bottom + 24, top - 5];
- **S2**, an 8 hole, along in [8.5, 12.35], height in [bottom + 5, bottom + 14].

| sides | per stripe | extras |
|---|---|---|
| the seen arc: 150, 165 (III, II), 180, 195 (III), 210, 225, 240, 255 (III, II, I): 18 side-stripes | M, S1, S2; a mouse house in every M (door 0.2d x 0.34d in `pop`, window 0.16d in `windowNeon`) | stripes III and II: a rope ladder 6 long under the M's door; stripe I: an antenna mast (1 x 6 `rind` strip over the M, a 2 x 2 `pop` tip) |
| 24 holes ("the biggest dark holes behind the lower slope") | 195-III, 210-III, 240-III, 225-II | no S2 |
| every other side (48 side-stripes, the fall's view) | M and S1; a mouse house every other side | none |

Seeded `Random.new(seed + side * 10 + stripe)`; every draw inside its slot (biome 8's `draw()`), so no seed can assert.
Depth order: rims 0.2, deep discs 0.35, ladders and masts 0.3 (never on a hole), doors and windows 0.45, mast tips 0.5.

### 8.4 The floor

Terrace 1's cap: `floorTop` with the soft tile, a 2-wide `rind` lip at the pit edge (the pass's level mark). Six dimples,
flat octagon discs 0.2 thick at +0.4 to +0.6 (`dimple`): (150, 110, 12), (205, 118, 12), (240, 140, 8), (300, 100, 12),
(40, 110, 8), (95, 130, 12) as (angle, ring, across); none under the wedge, the Hotel or the Big Stretch (asserted against
their footprints). Seen in the pass only.

### 8.5 Animal spots (10)

| spot | where | top |
|---|---|---|
| FloorEast, FloorWest, FloorNorthWest, FloorNorthEast | the floor: 115, 262, 300, 60 at ring 96 | +0.4 |
| WedgePorchII, WedgePorchI | the wedge's porches (along -24 and -32, in 1.5) | +42.667, +85.333 |
| WedgeSummit | the wedge's top (along -32, in -10) | +116 |
| HotelLedge, HotelBalcony | the Hotel (7) | +42.667, +85.333 |
| BrokenSill | side 165's sill, ring 132 | +85.333 |

Pads 3 x 0.3 x 3 in `pop`, `LF_AllowFloat`, `LF_AllowOverlap`, tagged `AnimalSpot`; `spot()` reads `B.spot`.

---

## 9. Flow

1. **The Big Stretch** (128, frame ring 100; Model `BigStretch` in Flow): a studded `cliff` puddle 18 x 0.8 x 18 (+0.4
   to +1.2); three ropes of melted cheese (`string`, 6 x 6) from feet at (along -6, in 4), (6, 4), (0, -6) at -1 to a
   waist at (+-2.5, 0) and (0, -2.5) at +56, then out to (-8, 5), (8, 5), (0, -8) at +121 (in the slab): six bars, every
   end `EdgeOK` (buried in the puddle, the other ropes or the slab); the ceiling lump, two studded tiers 18 x 4 x 18
   (+112 to +116, `cliff`) and 28 x 4 x 28 (+116 to +120, `ceiling`). An hourglass of cheese; in the fall at x 0.10 (its
   waist), out of every stop frame (x under 0).
2. **The broken side** reads as one diagonal cut through the levels, the moon open to space (11).
3. **The wedge's slope** is the biome's long diagonal at every level (6.6).

---

## 10. The ceiling

The slab's underside in `ceiling` with our soft tile (`ceilingTile = true`).

1. **The sky patch** (Floating, Model `SkyPatch`): a stepped round hole 84 across centred at 170, ring 112, painted
   `skyHole`: eleven strips 8 deep (in) across the tangent, 0.2 thick at +119.8 to +120, half-widths 12, 26, 34, 38, 40,
   42, 40, 38, 34, 26, 12. Rings 70 to 154 (inside the slab's 66 to 168). Seen behind the summit at +100 (x 0.06 to 0.44,
   rows 0.32 to 0.42), +93 (0.25 to 0.39), +86.3 (0.18 to 0.35).
2. **Stars:** 24 `starNeon` tiles (2 x 2 and 3 x 3, 0.2 thick at +119.6 to +119.8, in front of the patch), seeded inside
   radius 38 of the patch's centre.
3. **Ceiling holes** (Floating, Model `CeilingHoles`): 24 round holes, each a `holeRim` octagon (d + 4, 0.2 thick at
   +119.8) and a `skyHole` octagon (d, 0.4 thick at +119.6), facing down. A fixed list in the config: 8 in the seen arc
   right (205 to 250, rings 76 to 124: sizes 24, 14, 14, 8, 8, 14, 8, 24), 16 round the rest (sizes 8 to 24), none within
   6 of the sky patch's edge, none over the landing (345 to 15 inside ring 90).
4. **Strings and lanterns** (Floating, one model each `String_<angle>`): six sagging strings on ring 84 at 220, 246
   (seen) and 110, 70, 290, 320 (fall): three `string` bars 1.2 x 1.2 from (along -8, +120.5) to (-2.5, +111.2), to
   (2.5, +111.2), to (8, +120.5); a moonglow lantern threaded on the low bar at along 0 (base +110.2, body to +114.2,
   panes, cap to +115; as 6.3). One mouse climbs the 220 string at along -5 (+114 to +116). Every part +110 or higher.
   Seen at +100: x 0.60 and 0.78, rows 0.40 to 0.44 (+93: 0.35 to 0.39).

---

## 11. The fall view and the pass (calculated)

**The fall (shovel +80, camera +90, the dirt at +17):**
1. **The wedge's slope** crosses the frame as one long cream diagonal from its foot at x 0.72 up to the left out of the
   top; the mouse row at about (0.41, 0.19); the II/III porch and the Big Hole at about (0.41, 0.47), over the dirt.
2. **The level II break** behind the slope: its sill (+42.667) at rows 0.25 to 0.27 from x 0.45 to 0.65, deep blue above
   it: the level mark.
3. The Hotel at the right edge (its II/III ledge at x 0.88, row 0.44, under the HUD fifth); the Big Stretch's waist at
   (0.10, 0.30); the yellow wall with holes in the rest.

**The pass (shovel +95, camera +105, no dirt):** the floor's rind lip at row 0.70 (180), 0.80 at 135; the wedge's foot
(x 0.36 to 0.70, row 0.66) with the Big Hole (0.42, 0.55) and the mouse row (0.42, 0.31); the II/III sill at rows 0.33 to
0.34 and the I/II sill at (0.20, 0.12); the Big Stretch's waist (0.14, 0.41). The bottom cap inside ring 64 shows Void
Isles' violet cracks (`BuiltBiomes` 9): fixed, named in the evidence.

---

## 12. The stop frames (calculated)

Desktop 16:9, side 5, the 4-stud animal (x 0.446 to 0.565, top row 0.372). The lead's column is V.1; this table adds
what stands between it and the animal and on the right (x 0.57 to 0.8).

| stop | between the lead and the animal | right of the animal |
|---|---|---|
| **+100** | the sun x 0.37 to 0.39, rows 0.46 to 0.51; the far moon x 0.42 to 0.45, rows 0.44 to 0.49 | the wall (rows 0.41 to 0.51) with holes and a mouse house; the ceiling (0.33 to 0.41) with blue holes; lanterns at x 0.60 and 0.78 (rows 0.40 to 0.44); **the Hotel's top block** x 0.66 to 0.76, rows 0.43 to 0.51 |
| **+93**, +86.3 | the sun (rows 0.43 to 0.48, 0.40 to 0.45); the moon | the Hotel's top block (rows 0.37 to 0.51, 0.33 to 0.51); lanterns 0.35 to 0.39 (+93) |
| **+75.3** | the far moon x 0.42 to 0.45, rows 0.34 to 0.39; the sun 0.36 to 0.40 | the Hotel's mid block (0.44 to 0.51) and top block (0.25 to 0.45) |
| **+60** | **the far moon** x 0.42 to 0.45, rows 0.28 to 0.33, on `back1` right of the slope | the Hotel's mid block x 0.67 to 0.75, rows 0.33 to 0.51, its top block 0.13 to 0.35; the wall to row 0.19 |
| **+43.7** | `back1` and `back2` right of the slope (rows 0.18 to 0.37) | the Hotel's mid block 0.21 to 0.51 |
| **+32.7** | `back3` over the animal (the level II break) | the Hotel's low block 0.44 to 0.51, mid block 0.13 to 0.45 |
| **+17** | the lower slope at x 0.54 to 0.59 | the Hotel's low block x 0.66 to 0.76, rows 0.33 to 0.51; the wall's 24 holes at 210 and 240 |
| +1 | the foot to x 0.62 | the Hotel's low block 0.21 to 0.51 |

Phone (844 x 390): the summit x 0.15 to 0.38 (+100), the sun 0.41 to 0.43, the Hotel 0.63 to 0.72, the stand-in 0.455
to 0.553; nothing at level I under the title bar.

---

## 13. Light per level (R5)

Seven PointLights, shadows off, on the lead and the hero, plus the landing's: **8 of 12**. Each bulb is `Biome.light`'s
1-stud Neon cube made unseen (biome 8's `lamp()`, which asserts `bulbClear`).

| # | name | level | where (frame along, up, in) | ring of the bulb | colour | range | brightness |
|---|---|---|---|---|---|---|---|
| 1 | SummitLight | I | wedge (-30, +106, 8) | 72.5 | lightCool | 26 | 0.8 |
| 2 | LanternLight | I | wedge (-18, +112, 4), inside the lantern | 72.3 | lightCool | 16 | 0.9 |
| 3 | RowLight | II | wedge (-20, +70, 8) | 68.9 | lightWarm | 28 | 0.9 |
| 4 | BigHoleLight | III | wedge (-24, +28, 8) | 70.2 | lightWarm | 24 | 1.0 |
| 5 | HotelTopLight | I | Hotel (0, +100, 12) | 98 | lightWarm | 18 | 0.7 |
| 6 | HotelLight | II | Hotel (0, +64, 12) | 98 | lightWarm | 20 | 0.7 |
| 7 | HotelLowLight | III | Hotel (0, +22, 14) | 96 | lightWarm | 20 | 0.7 |

The cream is already the brightest value; the lights add a warm or cool lift at the player's height, kept low so the
cream does not reach the bloom threshold (18). `B9.build` asserts lights <= 12, emitters <= 30, every bulb 64.2 or more
from the axis.

## 14. Level marks

1. **The broken side's steps:** the sills at +42.667 (sides 180, 195) and +85.333 (150, 165), the teeth.
2. **The wedge's rind porches** on both lines, each with a spot.
3. **The Hotel's blocks** end on both lines, each top edge with a cream rim.
4. **The floor's rind lip** at +0.4 (the pass).
5. **`nextMarker.neon[9] = { "glowPart", 1 }`:** Star Side's notch shows Cheddar Moon's near-white glow in its last 12
   studs (as 7 and 8; uncalibrated).

---

## 15. The kit and the groups

No floor kit and no `Biome.groups`. Shapes used more than once are code helpers, not kit models: `hole()` (two octagon
discs, an optional house), `lantern()`, `mouse()`, `ladder()`. Every one draws into its caller's model on a face frame,
so no kit folder is made (`ReplicatedStorage.WorldKit.CheddarMoon` stays empty; `Art.kitFolder` is not called).

## 16. The backdrop (space, ring 160, seen only through the break)

Five bands, top first: `{ 104 / 3, "back1" }`, `{ 64 / 3, "back2" }`, `{ 64 / 3, "back3" }`, `{ 64 / 3, "back4" }`,
`{ 64 / 3 - 0.4, "back5" }`: deep blue at the top to periwinkle at the bottom (the bible). No tile. Paint (Props, one
model per side `Space_<side>`, `LF_AllowFloat`, `LF_AllowBury`, every piece `fitsSpan()` on 20.56):

| paint | sides | heights | proud | colour | count |
|---|---|---|---|---|---|
| stars | 150, 165, 180, 195 | 12 per side in +86 to +119; 8 more on 180 and 195 in +44 to +84; 40% 2 x 2, 40% 3 x 3, 20% a cross 5 x 1.2 | 0.3 | starNeon | 64 |
| the sun | 180, along 11.2 (184 degrees) | centre +106 | halo octagon 16 at 0.3, sun octagon 10 at 0.5 | sunHalo, glowNeon | 8 |
| the far cheese moon | 195, along -8.4 (192 degrees) | centre +110 | octagon 12 at 0.35, craters 4, 3 and 2.4 at 0.45 | moonFar, moonFarShade | 16 |

Seeded `Random.new(seed + side)`, each star drawn in +-(20.56 - half its width), heights inside its range less half its
size, never inside the sun's or the moon's disc (asserted).

---

## 17. Particles (24 emitters, R5)

Built-in textures only (`smoke_main`, `sparkles_main`). Every end size 0.8 or more. `emit()` checks the rise of every
emitter whose direction is Top or whose spread is over 90: it must end `smokeClear` 4 under the ceiling (+116).

| set | count | host | spec |
|---|---|---|---|
| cheese crumbs | 6 | ring 100 at 140, 165, 215, 228, 250, 300; heights +20, +60, +98 by turns | sparkle, **Top, spread 30**, speed 0.4 to 0.8, lifetime 3 to 4, size 0.9 to 0.8, `wedge` to `cliff`, emission 0 (rise to +101.6 from +98) |
| break twinkle | 4 | ring 157 at 165, 180, 195 (+96, +108, +100) and 188 (+62) | sparkle, Front, spread 180, speed 0, lifetime 1 to 2, size 1.2 to 0.8, starNeon, emission 1 (rise +108.6) |
| patch twinkle | 2 | under the sky patch at (165, 100) and (178, 128), +119 | sparkle, **Bottom, spread 60**, speed 0 to 0.2 |
| moon dust | 4 | before the wedge's porches and the Hotel's ledge and balcony, 1 proud | smoke, **Front, spread 60**, speed 0.3 to 0.6, lifetime 1.5 to 2.5, size 1.2 to 2, `cap` to `mouse`, transparency 0.6 to 0.95 |
| sun glint | 1 | before the sun, ring 159 | sparkle, Front, spread 60, rate 1 |
| lantern glint | 2 | before the wedge's lantern (+112, in 6.5) and the 246 lantern | sparkle, Front, spread 60, rate 0.8 |
| window glint | 3 | before the Big Hole's windows, the middle row house, the Hotel's top house | sparkle, Front, spread 60, rate 0.6, windowNeon to `wedge` |
| Big Stretch drip | 2 | at its waist (+56) | sparkle, **Bottom, spread 20**, speed 1 to 2, `string` |

No host over +100 emits Top or with a spread over 60 (the crumbs' highest host is +98 and rises to +101.6).

## 18. The ambience preset ("CheddarMoon", the bible's "Moon day")

Every key given, so nothing is inherited from Star Side.

| key | value | why |
|---|---|---|
| ClockTime, GeographicLatitude, GlobalShadows | 12, 23.5, false | the underground rule |
| Brightness | 0.7 | tops lit, under Upside Outback's 1.0: the wedge's lit top stays under the bloom threshold |
| Ambient = OutdoorAmbient | (220, 216, 226) | high and a little cool (Bright cartoon's level, the moon's cool sun): wall 0.78, wedge 0.86, blue 0.38 (V) |
| ColorShift_Top | (236, 242, 255) | cool white sunlight through the crust on every top (the floor, the slope, the porches) |
| ColorShift_Bottom | (110, 92, 64) | a warm bounce from the floor on the ceiling and every underside: the crust stays golden (0.75), not grey |
| EnvironmentDiffuseScale, EnvironmentSpecularScale, ExposureCompensation | 0, 0, 0 | the Neon chart's condition |
| Atmosphere | Density 0.08, Offset 0, Color (196, 210, 245), Decay (118, 136, 206), Glare 0, Haze 0.05 | clear air so the deep blue stays deep (lesson 5) |
| grade | Brightness 0, Contrast 0.15, Saturation 0.2, TintColor (255, 252, 244) | inside the family |
| Bloom | Intensity 0.6, Size 24, Threshold 1.4 | the Neon (sun, panes, windows, stars) blooms; the wedge's lit top (about 1.15 linear) does not |

Tuning order at the first capture: the Neon swatch row (5.6); Ambient (the wedge near 0.86 and the blue near 0.38
measured); the threshold; Brightness last.

---

## 19. Streaming

`ModelStreamingMode = Atomic` for `GreatWedge` and `HoleHotel` (`atomic` is a set by name). The wedge must arrive whole
on a fast fall. The moon wall is Shell parts, as every biome's cliffs.

## 20. The budget (calculated estimate)

| part of the biome | parts |
|---|---|
| shell (BiomeBuild): slab 76, trim 117, floor lip and top about 150, backdrop 5 bands 120, landing 22 | about 485 |
| moon wall: stripes 24 + 22 + 20, teeth 3, rind faces 10 | 79 |
| wall paint: 18 seen side-stripes x about 31 (3 holes, a house, a ladder or mast), 48 others x about 9 | about 990 |
| wedge: body 2, rind 4, 16 holes x 8, houses 11, porches 2, lantern 8, ladders 20, mice 12 | about 187 |
| Hotel: blocks 3, rims 12, 7 holes x 8, houses 10, mast 2 | about 83 |
| ceiling: sky patch 11, stars 24, 24 holes x 8, strings 6 x 3, lanterns 6 x 5, a mouse 6 | about 281 |
| space paint: stars 64, sun 8, moon 16 | 88 |
| Big Stretch 9, dimples 24 | 33 |
| light bulbs 7, emitter hosts about 18, spot pads 10 | 35 |
| **total** | **about 2,270 parts** |

Biomes 6 and 7 ran up to 25% over their estimates: expect up to about 2,800 (biome 6 built 2,217). About 2,700
instances with the textures (the wall stripes, floor, trim and ceiling tiles), emitters and lights. Lights 8 (cap 12),
emitters 24 (cap 30), 10 AnimalSpots (8 to 12). Most parts are octagon paint (4 boxes a disc); question 6 would halve
that.

---

## 21. Config and splices

### 21.1 `gen/ConfigB09.luau`: the keys

`MID = 128 / 3`, `TOP = 256 / 3` as ConfigB08. Values as in the sections named.
- Identity and shell: `index = 9`, `key = "CheddarMoon"`, `name = "Cheddar Moon"`, `folder = "B09_CheddarMoon"`,
  `seed = 909`, `strongTile = false`, `ceilingTile = true`, `terraces = { { floor = 0.4, inner = 64, outer = 160 } }`,
  `capTop = "floorTop"`, `capTopTile = { 1 }`, `capLip = 2`, `capLipColor = "rind"`, `backdrop = { ring = 160, bands =
  { { 104 / 3, "back1" }, { 64 / 3, "back2" }, { 64 / 3, "back3" }, { 64 / 3, "back4" }, { 64 / 3 - 0.4, "back5" } } }`,
  `trim = { { 2, "ceiling" }, { 4, "cliff", tile = true }, { 2, "rind" } }`, `nameSides = { 6, 12, 18 }`,
  `wallMargin = 0.5`.
- The Drop: `drop = { stops = { { 1, MID - 10 }, { MID + 1, TOP - 10 }, { TOP + 1, 100 } }, reach = { 160, 160, 160 },
  thin = 6, wallGap = 3, walls = { { 128, 0.4, MID }, { 128, MID, TOP }, { 128, TOP, 120 }, { 160, 0.4, 120 } },
  capFace = {}, edges = { { 1, 32.7 }, { 43.7, 75.3 }, { 86.3, 100 } }, flat = 0.6, minStep = 0.3, wallStuds = 8,
  roundTilt = 20, afloat = false }`. Entries 1 to 3 of `walls` are the face each level's edge test measures from (ring
  128); entry 4 makes the space paint wall-mounted for the cut rule. `hangFloor = 101`, `hangThin = 110`, `clear = 2`,
  `smokeClear = 4`, `bulbClear = 64.2`, `assertCut = true`.
- `colors` (5.3, 5.4), `atomic = { GreatWedge = true, HoleHotel = true }`, `heroesOnly = false`,
  `limits = { lights = 12, emitters = 30 }`.
- Pieces: `moonWall` (ring, three stripes `{ bottom, top, skipped side indices }`, the teeth, `rindProud`); `lead`
  (angle 180, ring 74, depth 20, `tallEnd` -46, `topRight` -14, `top` 116, `slope` 55, `bury` 1, `rind`, `holes` as
  `{ along, up, size, house, section }`, `bigHole`, `porches`, `porchOut` 3, `lantern`, `mice`, `ladders`, `lights`);
  `hotel` (angle 234, ring 110, `low`, `mid` with `setBack` 4, `top` with `tilt` 22, `rim`, `holes`, `mast`, `spots`,
  `lights`); `hole` (the disc ratios: deep 0.7 of the rim set 0.15 high, door and window shares); `mouse`; `ladder`.
- Ceiling: `skyPatch` (angle 170, ring 112, `strip` 8, `halves`, `thick` 0.2, `stars`), `ceilingHoles` (a list of
  `{ angle, ring, size }`), `strings` (ring 84, angles, `span` 8, `low` 2.5, `sag` 111.2, `thick` 1.2, `climber` 220).
- Space and wall: `space` (sides 150 to 195, star ranges and shares), `sun`, `farMoon`, `wallPaint` (`slots`, `seen` and
  `big` by side index and stripe, `house`, `ladder`, `mast`).
- Floor and flow: `dimples`, `floorSpots`, `spot = { size = Vector3.new(3, 0.3, 3), color = "pop" }`, `bigStretch`.
- Effects: `texture`, `host`, `effects`, `particles` (17).

### 21.2 The colour keys BiomeBuild reads

`ceiling` (slab and trim stripe 1), `plate`, `plateText`, `recess` (unused, safe), `floorTop` (via `capTop`), `rind`
(via `capLipColor` and trim stripe 3), `cliff` (trim stripe 2, from the palette), `back1` to `back5` (bands, palette), and
through `Biome.colors`: `glowNeon` (the landing's strip and lamp), `pop`, `cap`, `digBase`. Every trim and band key is
asserted by BiomeBuild; `look()` asserts every other.

### 21.3 The splices (stage 2 writes them as exact old and new text in `research/phase3/impl/`)

1. **`gen/WorldConfig.luau`:** `[9] = { "glowPart", 1 }` in `Shared.nextMarker.neon` (and its comment: "[9] Cheddar
   Moon's near-white glow, uncalibrated (b09 spec 14)"); `Config.BuiltBiomes = 9`; a BIOME 9 banner and `Config.B09 =
   require(script.Parent.ConfigB09)` after `Config.B08`. With `BuiltBiomes = 9` SharedBuild moves the bottom cap under
   biome 9 (top -1168, Void Isles' violet cracks: `Palette[10]` exists), starts biome 8's notch back 12 over its band
   bottom with Cheddar Moon's marker, and the rail, ruler, DepthPlates (18) and checks reach biome 9. Void Isles has no
   `neon[10]`, so biome 9's notch has no marker and its notch back runs to its bottom.
2. **`gen/Dev.luau` `MODULES` and `gen/_load.luau`'s list:** `ConfigB09` after `ConfigB08`, `Biome09` after `Biome08`.
3. **`gen/BiomeAmbience.luau`:** `"CheddarMoon"` appended to `Ambience.order` (order[10], biome i is order[i + 1]); the
   preset after StarSide (record `research/phase3/impl/b09_ambience.luau`).
4. **No BiomeBuild edit:** the one terrace builds as biome 8's; the moon wall is Biome09's.
5. BiomeZones and BiomeRevealData come from `Ambience.order` and `BuiltBiomes`; `B09.lead.angle` 180 feeds the reveal.
6. `DropShots` and `FloorEdges` unchanged.

---

## 22. The generator (`gen/Biome09.luau`)

### 22.1 Outline

1. Helpers copied from Biome08: `look` (Neon for `windowNeon`, `starNeon`, `glowNeon`), `flag`, `mark`, `studs`,
   `span`, `octagon`, `disc`, `bar`, `atomic`, `fitsSpan`, `draw`, `emit`, `host`, `lamp`, `spot` (reading `B.spot`).
   New: `wedgePart(parent, name, frame, a0, a1, y0, y1, z0, z1, lk)` (6.1), `hole(parent, face, along, up, d, rimKey,
   house)` (two discs and an optional door and window, all `CutOK`), `lantern(parent, cf, B, C)`, `mouse(parent, cf, B,
   C)`, `ladder(parent, face, along, from, to, B, C)`, `fits(side, along, half)` on ring 128.
2. `B9.build(cfg)`: the shell and the landing (BiomeBuild); `moonWall` into the Shell; folders Heroes, Props, Flow,
   Floating, Markers, Lights; `wedge` and `hotel` always; unless `heroesOnly`: `wallPaint`, `space`, `skyPatch`,
   `ceilingHoles`, `strings`, `bigStretch`, `floor` (dimples, floor spots), `air` (emitters). Then `LF_AllowFloat` and
   `LF_AllowOverlap` on every bulb, the light and emitter asserts, the cut assert, `Biome.markers`.
3. Asserts: colour keys; the WedgePart's full-height corner at (along -14, +116) within 0.01 (its orientation); every
   wedge hole inside the face; the wedge's top at `ceiling - clear` or under; the Hotel's top block's lowest point inside
   the mid block and its top corner at +118 or under; every wall and space piece fits its side; the three wall slots never
   overlap; the porches, the Hotel tops, the sills and the teeth in their rule 1 windows; every Floating part at +110 or
   higher; rising particles end by +116; lights <= 12, emitters <= 30; every bulb 64.2 or more from the axis; no part
   inside ring 64.

### 22.2 The hard parts

- **The slope:** `Instance.new("WedgePart")`, Size (20, 117, 81.9), CFrame `CFrame.fromMatrix(frame * Vector3.new(26.95,
  57.5, -10), frame.ZVector, frame.YVector)`; local +Z is then the frame's -X, so the full-height side is at along -14
  (Kit's note: right angle at local -Y, +Z). Assert the corner `cf * Vector3.new(0, 58.5, 40.95)` at (along -14, +116).
- **The slope's rind strip:** `bar()` on the face plane, 2.5 wide and 0.3 deep, its centre line 1.45 inside the slope
  line (offset by (-0.82, -0.57) x 1.45 in along and up), from +113.5 (under the top band) down to +0.4.
- **The Hotel's top block:** `Kit.box` with `frame * CFrame.new(0, 85.333, -3.5) * CFrame.Angles(0, 0, -rad(22)) *
  CFrame.new(0, 13, 0)` (the in-axis is the frame's Z); its holes, rims and mast use the same tilted frame (the mast
  stays upright: placed in world up at the block's high side).
- **The moon wall:** `Art.ringFace` per stripe with `spec(i)` returning "skip" for the listed sides; the tile as
  BiomeBuild's cliffs; teeth as `Kit.box` on `Biome.onWall(cfg, side, 128, -4, ...)` (their pit face flush with the wall).
- **Seeded paint:** `Random.new(seed + side * 10 + stripe)` for the wall, `seed + side` for space, `seed` for the patch's
  stars; every draw inside its slot.

### 22.3 `B9.cutRisks(root, cfg, opts)` (dev; changes nothing)

`B8.cutRisks` with `cfg.B09` and `drop.afloat` false; the four `walls` entries (21.1). Acceptance: an empty list.
`B9.build` runs its cut half (`cutOnly`) on Heroes, Props, Flow, Lights and Floating and asserts it empty.

---

## 23. Checks and acceptance

1. `Dev.run("biome", 9)` builds with no assert.
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 prop overlaps (the lanterns are inside their string
   models; ladders, dimples and spots `LF_AllowOverlap`), markers (BiomeNameplate 5, ElevatorStop 1, BiomeLanding 1),
   **10 AnimalSpots**, the audit (float, bury, pivots); self-test 8 of 8; biomes 1 to 8 unchanged.
3. `budgetReport`: lights 8, emitters 24.
4. `B9.cutRisks` empty.
5. FloorEdges "B09: L1 clear; L2 clear; L3 clear".
6. **A Neon swatch row first** (5.6) and one +100 capture; compare the slot with V (the cream near 0.86, the blue near
   0.38, the wall near 0.78).
7. Captures with DropShots (tilt 15, side 5, the 4-stud stand-in, HUD zones drawn): the fall to +17, the pass, the stops
   +100, +93, +75.3, +60, +43.7, +32.7, +17, +1. Compare with V.1 and 12.
8. The evidence names as fixed: the crust (Star Side's slate), the dirt, the stand-in, the HUD bands, the bottom cap's
   violet cracks in the pass.
9. One council, at most one fix round (brief v4).

## 24. What changed against the bible

1. **The cross-section:** one floor at +0.4 (the bible's hole floor at +8 is a stop height); the wall on ring 128 from
   the floor to the ceiling; no colony ledge at +64 (a ledge inside a level is the band rule 2 forbids). Space shows
   through **the broken side**, an opening stepped on the level lines, instead of over the ledge all round.
2. **The Great Wedge** is mirrored and moved in: the tall end at the east (148, x 0.08) and the slope falling west to 222,
   the face at ring 74 (the bible: tall end 188, foot 141, face rings 100 to 110). This makes the summit 0.27 of the frame
   at +100 (brief v5 point 9) and keeps the diagonal in every level's frame, moving right as the stop goes deeper. Its top
   is +116 (the bible +114). It is studded (brief v5 point 8).
3. **Heroes:** the Hole Hotel is a full-height stack of three blocks (one per level, the bible's 44-stud two-block stack)
   and stands on the floor at 234. **The Big Stretch** is a flow piece at 128 (fall only). **The Cheese Crane, the
   mouse-house stack (E) and the lantern post (W) are dropped:** they were compass pieces in the retired top-floor strip
   and stand outside every stop frame.
4. **The four long strings** are dropped (outside the stop arc and the fall frame); the strings sag only from the crust,
   +110 to +120 (thin parts allowed there only).
5. **The pale sunshaft** is dropped (brief v5 point 2: no see-through slab; nothing else in the biome is see-through).
6. **The sun** is on the space backdrop in the break (184), not in a ceiling hole (a ceiling disc is seen edge-on from
   every stop); the biggest ceiling hole is the sky patch behind the summit.
7. **Holes** are octagons (four boxes each), not flat cylinders (brief v5 point 3). Deep holes (square gaps with corner
   wedges) are not used: every hole and mouse house is paint 0.6 or less proud.
8. **Mice** sit only at +110 and up (the summit's top, a string), the one height band where thin parts are free.
9. **Animal spots:** 10 (the bible 11): four on the floor, three on the wedge, two on the Hotel, one on the broken sill.

## 25. What I am least sure of

1. **The cream against the yellow:** only 0.08 apart; the plan never puts the yellow behind the focal piece at a scored
   stop, and the rind outline (0.61) carries the wedge's edge elsewhere. If the rind reads as a thin line on a phone, the
   wedge merges with the wall at level III (its foot right of the animal).
2. **Octagon paint at this count** (about 220 discs): the budget holds, but it is the biggest part of the part count.
3. **The stepped opening** is a rectangle cut; the bible says "no square holes". The teeth and the rind faces make it
   read as broken, not cut, I hope (question 3).
4. **The value model** is linear and ignores the grade and bloom; the first capture checks the cream near 0.86 and the
   blue near 0.38.

## 26. Open questions for the world session

1. **The moon wall as Biome09's own Shell parts** (`Art.ringFace` with skipped sides, `query = true`, `LF_Ground`, our
   tile) instead of a BiomeBuild cliff: is that acceptable? The alternative is an optional `skipSides` per terrace in
   BiomeBuild (the world session's file), or a painted break on a solid backdrop at ring 128 (no real depth).
2. **The wedge mirrored and moved in** (24.2): tall end east at 148, face at ring 74. Keep the bible's direction (tall end
   west beside the animal) instead? Then the summit is about 0.15 of the frame and the slope leaves the frame at levels II
   and III.
3. **The break's shape:** a stepped rectangular opening (wider at level I, closed at level III) with three teeth and rind
   faces. Is it "broken" enough against "no square holes", or should v002 add round bites (paint crescents) along its
   edges?
4. **`nextMarker.neon[9]`:** `{ "glowPart", 1 }` (near-white, as 7 and 8) or `{ "orePart", 1 }` (the sky-blue ore,
   unmeasured as Neon and at risk of shifting hue)?
5. **The sun and the far moon** sit side by side at level I (x 0.37 to 0.39 and 0.42 to 0.45). Keep both, or drop the far
   moon (it is level II's sky ornament)?
6. **Holes as flat Cylinder discs** (the bible's two-part method) for the 48 fall-only wall side-stripes only, to save
   about 400 parts? The stop frames keep octagons.
7. **Ten AnimalSpots,** three of them on the wedge (two porches and its top) and two on the Hotel: fine for the scripting
   session, or should the summit spot move (it is +116, reachable only from above)?
8. **Not run:** no Luau compiler here; the first `Dev.run("biome", 9)` is the compile check (the code's status line).
