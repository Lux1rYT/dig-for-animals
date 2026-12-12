# Biome 9, Cheddar Moon: build spec v002

- **Date:** 2026-12-11. Replaces v001 (kept as it was). Made from v001 with the critique
  (`b09_cheddar_moon_spec_critique_v001.md`: 2 blockers, 3 majors, 12 minors) and the world session's rulings of
  2026-12-09 (0.2). Section 27 maps every critique item to its fix. The code (`gen/ConfigB09.luau`, `gen/Biome09.luau`)
  follows this version and wins over it.
- **Designed for:** the game's stop pose (`DropShots.stopPose`, tilt 15, side 5, the 4-stud stand-in) at the final stops
  **level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1**, the fall (shovel +80 before a +17 stop) and
  the pass (shovel +95, no dirt).
- **Templates:** biome 8 (`gen/ConfigB08.luau`, `gen/Biome08.luau`: helpers, `cutRisks`, seeded paint drawn inside its
  side, `lamp()` with `bulbClear`, `emit()` with the rise check, `spot()` reading `B.spot`), biome 6 for wall paint flags.
- **Numbers:** "calculated" means my scripts in `C:\Users\Bruh\AppData\Local\Temp\claude\s\656888746223\scratchpad\b09\`
  (`geo.py` copies `stopPose`, checked against biome 8's published numbers; `frames.py`, `final.py`, `v2.py` the stop
  frames; `raster.py` a per-pixel map of each stop frame (wedge, wall, painted blue, ceiling, crust, dirt, stand-in);
  `fall.py`; `vals.py` the colours). Nothing is measured in Studio. Rows from the top, x from the left, desktop 16:9.

---

## V. The value plan per level (first, brief v5 point 6)

Rendered Oklab L of a vertical face under the preset of section 18 (Ambient (220, 216, 226), the b04 critic's linear
model; expect the screen about 0.03 lower). A face that points down (the ceiling, the sky patch) renders 0.01 to 0.03
higher. Fixed: the game's dirt (`digBase`, a lit top) about **0.64**; the crust over level I (Star Side's dirt, from
below) about **0.31**.

| level | darkest (what is behind) | lightest | the one focal piece | its step |
|---|---|---|---|---|
| **I** | the deep blue behind the wedge's summit: the ceiling's sky patch (`skyHole` 0.39) and the painted break on the wall (`back1` **0.38**) | the wedge's cream (`wedge` **0.86**), its white Neon lantern pane | **the summit**: a cream trapezoid with a rind outline, a mouse house, a moonglow lantern, two lookout mice (x **0.08 to 0.35**, rows 0.35 to 0.51 at +100: 0.27 of the frame's width) | **0.47** |
| **II** | the painted break right of the slope and over the animal (`back1` 0.38, `back2` 0.41) and the holes' deep shadow (`holeDeep` 0.39) | the cream face 0.86, the warm Neon windows | **the slope with its row of three mouse houses**, the diagonal edge standing on blue from the HUD line to the animal's head | **0.47** |
| **III** | the Big Hole's deep shadow 0.39; the break's blue over the animal's head (`back3` 0.45) | the cream 0.86 | **the Big Hole** (the biggest mouse house, under the II/III porch), x **0.15 to 0.30**, rows 0.29 to 0.51 at +17; the wall behind the foot is `wallLow` 0.72 | **0.47** (0.14 against the wall) |

- **Held in between:** the wall `cliff` 0.78 (levels I and II) and `wallLow` 0.72 (level III), the ceiling 0.75, the
  Hotel 0.67 with a cream rim 0.84, the rind 0.61, the doors `pop` 0.64, the lantern frames 0.52, the far moon 0.74.
- **Blue in each frame (calculated, `raster.py`; share of the frame under the HUD line and left of the HUD fifth):**
  +100 6.5%, +93 8.1%, +86.3 9.7%, +75.3 11.0%, +60 8.0%, +43.7 5.7%, +32.7 4.9%, +17 3.5%, +1 1.7%. At every level II and
  III stop the slope's edge above the animal stands on the painted blue, not on the yellow (critique M1).
- **One sky body (ruling 5): the far cheese moon,** seen over the animal's head at level II and III; at level I it is
  behind the stand-in, so the summit is the only light mass of the level I slot.
- **Temperature:** the cheese is warm everywhere; the light cools going up (level III's warm windows and BigHoleLight,
  level I's cool lantern pane, SummitLight and the deep blue).

### V.1 The focal piece at each scored stop (calculated)

Stand-in: x 0.446 to 0.565 from the dirt up to row 0.372. HUD: rows under 0.12, x over 0.8. The slope meets the dirt at
x 0.35 (+100), 0.48 (+60), 0.59 (+17).

| stop | focal piece | x | rows | behind it |
|---|---|---|---|---|
| **+100** | the summit, its house (x 0.14 to 0.23, rows 0.40 to 0.51), the lantern (0.25 to 0.28, rows 0.37 to 0.43), two mice on the top edge (rows 0.34 to 0.37) | **0.08 to 0.35** | 0.35 to 0.51 | the sky patch (rows 0.33 to 0.41) and the painted break (`back1`, 0.41 to 0.51) |
| **+93** | the summit and its house (rows 0.33 to 0.46) | 0.08 to 0.37 | 0.28 to 0.51 | as +100 |
| +86.3 | the summit and the upper slope | 0.08 to 0.40 | 0.21 to 0.51 | as +100 |
| **+75.3** | the summit to the HUD line, its house, the lantern, the I/II porch (about 0.42), the slope to x 0.43 | 0.08 to 0.43 | 0.12 to 0.51 | the patch and the break right of the slope; the moon's top over the animal's head |
| **+60** | **the slope and the mouse row** (x 0.11 to 0.39, rows 0.35 to 0.49); the slope edge from (0.34, 0.15) to (0.45, 0.45) | 0.08 to 0.48 | 0.12 to 0.51 | the patch (0.12 to 0.19), the break (`back1`, `back2`); **the far moon** x 0.45 to 0.48, rows 0.27 to 0.33 |
| **+43.7** | the mouse row (rows 0.17 to 0.36), the I/II porch (0.08 to 0.14) | 0.08 to 0.52 | 0.12 to 0.51 | the break over the animal; the moon (rows 0.19 to 0.25) |
| **+32.7** | the II/III porch (about 0.42) and the Big Hole's top (0.45 to 0.51) | 0.08 to 0.55 | 0.12 to 0.51 | the break over the animal; the moon (0.14 to 0.20) |
| **+17** | **the Big Hole** (x 0.15 to 0.30, rows 0.29 to 0.51), the porch over it (0.25 to 0.30), ladder 1 | 0.08 to 0.59 | 0.12 to 0.51 | the cream face; the break's blue right of the slope from the HUD line to the animal's head |
| +1 | the Big Hole whole (rows 0.13 to 0.38), the ladder to the dirt, the foot to x 0.62 | 0.08 to 0.62 | 0.12 to 0.51 | as +17 |

- **10-stud animal** (its own pose: 24 back, tilted up; critique minor 10): at +100 the summit is x 0.23 to 0.42 and stays
  clear; the moon is behind it at every stop; the right mouse house is a third behind it at +60 and +43.7.
- **Phone** (844 x 390): the summit x 0.15 to 0.38 (+100), the Hotel 0.63 to 0.75, the stand-in 0.455 to 0.553.

### V.2 Level I says "Cheddar Moon" on its own

At **+100** the biome owns rows 0.33 to 0.51. Left to right: deep blue through the moon's broken side and the sky patch
(x 0 to 0.08); **a giant wedge of Swiss cheese** (x 0.08 to 0.35): cream, round stepped holes with dark crescents, a rind
outline, a mouse house with a sky-blue door and a lit window, a sky-blue moonglow lantern with a white pane, two
grey-lilac mice on its top edge, against deep blue; the blue break continues right of the slope to the animal; right of
the animal **the yellow cheese wall** with a hole, a house and an antenna mast (rows 0.41 to 0.51), **the yellow crust**
with blue round holes (rows 0.33 to 0.41), **a moonglow lantern on a sagging cheese string** (x 0.58 to 0.60), **the
Hole Hotel's slanted top block** (x 0.66 to 0.80). Calculated shares of the frame at +100: crust 21%, dirt 54%, painted
blue 6.5%, ceiling 5.6%, wedge 5.2%, wall 3.9% (the Hotel not counted). Cheese, holes, mice, a cheese wedge, blue sky:
nothing from levels II and III is needed.

---

## 0. Decisions on one screen

1. **BiomeBuild's shell (ruling 1):** one floor (the hole floor, +0.4, rings 64 to 128) and **the cheese wall as the
   backdrop on ring 128**: three bands, `cliff` at levels I and II, `wallLow` at level III, our soft tile. The dirt meets
   it at every level. No BiomeBuild edit, no wall of our own.
2. **The moon's broken side is paint** (ruling 1): ten deep blue strips on the wall, stepped wider going up and to the
   left: level I 142.5 to 217.5 (behind the summit and over the animal), level II 168 to 217.5 narrowing to 196 to 214
   at the II/III line (right of the slope and over the animal: critique M1), a rind lip under it on the II/III line.
   Neon stars and **the far cheese moon** (the one sky body, ruling 5) on it.
3. **The lead, the Great Wedge** (frame 180, ring 74; mirrored, ruling 2): a cream triangle face 20 deep, the tall end at
   148, a flat top at **+116**, one WedgePart slope at 55 degrees down to 222. I: the summit. II: the row of three
   houses. III: the Big Hole. Rind porches (4 deep) on the level lines, each with a spot.
4. **One hero, the Hole Hotel** (234): three studded holey blocks with tops on the level lines, the top one Round.
5. **Every round is a stepped voxel round** (ruling 3): two, three or four centred boxes. No octagons, no cylinders.
6. **Paint only where a camera looks** (critique M3, ruling 6): the wall paint on sides 135, 150, 210, 225, 240 (12
   side-zones); two strings (218 in the stop frames, 138 in the fall).
7. **Ceiling:** yellow crust, our tile; **the sky patch** behind the summit (178, rings 68 to 124); six round holes with
   bounds (critique M2); two cheese strings with lanterns.
8. **Light:** 7 PointLights plus the landing's, **8 of 12**; **21 emitters** of 30. **9 AnimalSpots** (none on the
   wedge's top: ruling 7).
9. **Budget (calculated):** about **1,020 parts**, expect up to about 1,300; about 1,400 instances. Atomic:
   `GreatWedge`, `HoleHotel`.

### 0.1 The rulings in force (no new one asked)

R1 (rule 2 for horizontal edges only; 0.6 proud or less is paint), R2, R3 (`hangFloor` 101, `hangThin` 110), R4 (rule 1
windows +1.3 or under, +40.7 to +44, +83.3 to +86.6, +108 and up), R5 (12 lights, 30 emitters), b7-1 `Round` (the Hotel's
top block only). `Foliage` and `Afloat` are not used.

### 0.2 The world session's rulings of 2026-12-09 on v001's questions

| # | ruling | here |
|---|---|---|
| 1 | No custom moon wall: keep BiomeBuild's shell; the broken side is dressing (paint 0.6 proud or less, pieces in front) | 2, 8.1 |
| 2 | The wedge mirrored: accepted (the bible text later) | 6 |
| 3 | Holes are stepped voxel rounds, not rectangles | 3.6, 8, 10 |
| 4 | `nextMarker.neon[9] = { "glowPart", 1 }` | 14, 21.3 |
| 5 | Level I's sky: one body only; my pick, the far moon (seen at levels II and III, behind the animal at level I) | V, 8.1 |
| 6 | No cylinders; fewer, bigger stepped holes | 8.2 |
| 7 | No AnimalSpot on the wedge's top; a fifth floor spot instead | 8.4 |

---

## 1. The band, the levels and the views

### 1.1 Numbers

Band top +128 (world -1040, depth 1032); ceiling +120 (-1048); line I/II +85.333 (-1082.667); line II/III +42.667
(-1125.333); band bottom 0 (-1168, the bottom cap's top with `BuiltBiomes = 9`).

### 1.2 Stops, the dirt and the floor edge

No stop falls in +32.667 to +43.667, +75.333 to +86.333 or +100 to +120: thin parts live only there. Every dressing part
has CanQuery off, so the dirt of every level reaches the backdrop on **ring 128**, a wall from +0.4 to +120. The gate:
**"B09: L1 clear; L2 clear; L3 clear"** (no terrace top near any stop; the floor +0.4 is under the deepest stop).

### 1.3 The camera

Angle to x on ring 128: 142.5 -0.05, 150 0.07, 157.5 0.16, 172.5 0.30, 187.5 0.41, 202.5 0.50, 217.5 0.60, 232.5 0.70,
247.5 0.84. The animal hides about 194 to 212; the HUD fifth from about 243.

### 1.4 The slot per stop

At +100: crust 0.12 to 0.33, ceiling 0.33 to 0.41 (the sky patch at x 0.06 to 0.44), the wall 0.41 to 0.51 (blue from x
-0.05 to 0.57). At +60: the wall from row 0.19, the patch 0.12 to 0.19 right of the slope. At level III the wall fills
from the HUD line; the break's blue begins over the animal's head (+42.667 at ring 128: rows 0.46, 0.38, 0.29 at +32.7,
+17, +1).

### 1.5 The fall and the pass

Section 11. The bottom cap shows Void Isles' violet cracks in the pass (`BuiltBiomes` 9): fixed, named in the evidence.

---

## 2. The cross-section

| piece | ring | from | to | what it is |
|---|---|---|---|---|
| the hole floor | 64 to 128 | cap -3.6 | **+0.4** | `capTop = "floorTop"` with the soft tile, a 2-wide `rind` lip; six dimples |
| the cheese wall | 128 (8 deep) | +0.4 | +120 | BiomeBuild's backdrop: `cliff` +85.333 to +120 and +42.667 to +85.333, `wallLow` +0.4 to +42.667, all tiled |
| ceiling | 66 to 168 | | +120 | the slab's underside in `ceiling`, tiled |
| trim | 64 | +120 | +128 | `ceiling`, `cliff` (tiled), `rind` |

`terraces = { { floor = 0.4, inner = 64, outer = 128 } }`; bands 104/3 + 128/3 + (128/3 - 0.4) = 119.6.

**In the bible's words:** "Inside a giant hole in a hollow cheese moon: the hole floor, cream with dimples; the hole's
yellow cheese wall full of round holes with a mouse in every big one, broken open toward the south into deep blue space,
widest at the top; the crust overhead yellow with round blue holes and a great round sky hole behind the Great Wedge. The
Great Wedge stands from 148 to 222, its tall cream end at the east, its slope falling west; the Hole Hotel at 234; the Big
Stretch at 128."

---

## 3. Shape language and the rules

### 3.1 Against both neighbours

As v001: solid, sunny and warm against Star Side's navy open space (its blue here is the lifted periwinkle, `back1` L
0.42, never navy) and Void Isles' violet islands. One giant diagonal, heavy blocks, stepped round holes.

### 3.2 The cut rule and rule 1

1. Every dressing part has CanQuery off.
2. Inside the reach (ring under 128 at every level) every horizontal slice is 6 or more across, or the part is
   wall-mounted (far side within 3 of ring 128), or `CutOK` (a flat strip 0.6 or less proud on a body).
3. **Thin parts only where no stop reaches:** +32.7 to +43.6 (the II/III porches), +75.4 to +86.3 (the I/II porches),
   +100.1 and up (the wedge's lantern and arm, the mice, the Hotel's mast, the strings and their lanterns).
4. **Rule 1** (asserted, `B.windows`): dimples (+0.6), the puddle (+1.2), the porches (+42.667, +85.333), the Hotel's
   block tops (+42.667, +85.333), the wedge's top (+116).
5. **2 under the ceiling** (asserted, `clear`): the wedge +116, the summit mice +118.0 (body +116 to +117.2, head +116.6 to
   +117.8, ears to +118: critique minor 2), the Hotel's top corner +113.2, its mast tip +117.

### 3.3 Rule 2 (no horizontal edge in +1.31 to +40.69, +44.01 to +83.29, +86.61 to +107.99, ring under 128)

- **Outside the bands:** the wedge's block and WedgePart (-1 in the floor's cap, +116); the lantern, arm and mice
  (+109.6 and up); the Hotel's mast (+110 to +117); the Big Stretch's lump (+112, +116); dimples and puddle.
- **In the windows:** the porches (+41.667 / +42.667, +84.333 / +85.333); the Hotel's low and mid blocks.
- **`Round`:** the Hotel's top block (turned 22 degrees, slice 8). **`EdgeOK`:** the Big Stretch's ropes. **Hung:** all of
  Floating (3.4).
- **Paint (`CutOK` or wall-mounted):** rind bands, holes, doors, windows, ladders, rims; the break, its stars, the moon and
  the wall paint on ring 128 (0.2 to 0.5 proud).

`B9.cutRisks` lists every breach; acceptance: an empty list. `B9.build` asserts its cut and hung halves.

### 3.4 Hung pieces

Floating holds the sky patch and its stars, the ceiling holes, the two strings with their lanterns and one mouse: every
part at **+110 or higher** (lowest: the lanterns' bases +110.2, the strings' low corners about +110.6).

### 3.5 Round parts

The Hotel's top block only (levelTilt 22, over `roundTilt` 20).

### 3.6 Rules for the builder

1. Plastic with studs on every face for the wedge (block and WedgePart), the Hotel's blocks, the Big Stretch's puddle
   and lump, the mice; SmoothPlastic paint; Neon for panes, windows, stars. Transparency 0 or 1 everywhere.
2. **A stepped voxel round** (`round()`, `B.round`): centred boxes as shares of its across, snapped to 0.5: under 10, two
   ({1, 0.5}, {0.5, 1}); under 20, three ({1, 0.43}, {0.71, 0.71}, {0.43, 1}); else four ({1, 0.33}, {0.87, 0.6},
   {0.6, 0.87}, {0.33, 1}). Same colour, same front plane: overlaps never show. Its corner reach is 0.56 of its across.
3. Every colour a key of `B09.colors` or the palette. Anchored; CanCollide, CanTouch, CanQuery, CastShadow off; the
   WedgePart sets all five itself (Kit's `dress()` is local; critique minor 5).
4. Nothing inside ring 64; every bulb 64.2 or more from the axis (asserted); the landing's column clear.
5. Wall paint fits its side (16.35 on ring 128); the break runs from corner to corner (16.85, margin 0).
6. Every model pivots at its lowest point. Paint models carry `LF_AllowFloat` and `LF_AllowBury`; Floating models and the
   Air model `LF_AllowFloat`; the Big Stretch `LF_AllowBury` (its ropes run into the slab).

---

## 4. The places and the angle plan

| angle | ring | heights | piece |
|---|---|---|---|
| 148 to 222 | 74 (face) to 94 | -1 to +116 | **Great Wedge** (frame 180, ring 74) |
| 234 | 102 to 118 | -1 to +113.2 | **Hole Hotel** (frame ring 110) |
| 142.5 to 217.5 | 128 | +41.2 to +120 | **the broken side** (paint); the far moon at 197, +102 |
| 135, 150, 210, 225, 240 | 128 | per zone | wall paint |
| 178 | 68 to 124 | +119.8 | the sky patch |
| 214 to 244 | 80 to 116 | +119.4 | six ceiling holes |
| 218 / 138 | 84 / 80 | +110 to +120 | strings with lanterns |
| 128 | 100 | 0 to +121 | the Big Stretch (fall) |

Keep-outs (calculated): the wedge's foot is 8.7 from the Hotel; the wedge's back corners reach ring 115.4, the Hotel's
118, all under the wall's 128; the Big Stretch's lump (rings 80 to 120 at 120 to 136 degrees) is clear of the wedge and
the patch; no ceiling hole within the patch.

---

## 5. Colours

### 5.1 The palette (BiomePalette[9], generated) and the model

As v001: `cliff` (255, 207, 63) soft tile (renders 0.78), `cap`, `pop` (63, 169, 255), `glowNeon` (232, 240, 255),
`back1` to `back5`, `digBase`. A vertical face renders colour x Ambient (linear); a top adds Brightness x ColorShift_Top,
a bottom Brightness x ColorShift_Bottom (section 18).

### 5.2 The colour keys BiomeBuild reads

`ceiling` (240, 186, 52) (the slab, trim stripe 1; 0.75 from below), `plate` (255, 240, 179), `plateText` (24, 100, 180),
`recess` (112, 70, 24) (unused, safe), `floorTop` (246, 222, 140) (`capTop`), `rind` (206, 138, 40) (`capLipColor`, trim
stripe 3), `cliff` (trim stripe 2, bands I and II), `wallLow` (band III), and through `Biome.colors` `glowNeon`, `pop`,
`cap`, `digBase`.

### 5.3 The biome's own colours (`B09.colors`)

Each 0.10 or more from Star Side's accent and glow and Void Isles' accent in Oklab, none pink, luminance 0.07 or more.

| key | colour | rendered | use |
|---|---|---|---|
| wedge | (255, 244, 204) | **0.86** | the Great Wedge: the only cream mass |
| wallLow | (236, 184, 48) | 0.72 | the wall at level III (new: critique M1, 25.1) |
| rind | (206, 138, 40) | 0.61 | outline, porches, lip, masts |
| wedgeHoleRim, holeRim, holeDeep | (236, 206, 128), (224, 160, 34), (112, 70, 24) | 0.75, 0.65, 0.39 | holes |
| hotel, hotelRim | (232, 160, 40), (255, 236, 170) | 0.67, 0.84 | the Hotel and its lighter rim |
| skyHole | (62, 70, 134) = back1 | 0.39 from below | the sky patch, ceiling holes |
| moonFar, moonFarShade | (236, 204, 104), (196, 156, 64) | 0.74, 0.62 | the far moon |
| ropeBlue, lanternFrame, string | (36, 112, 196), (40, 124, 214), (255, 226, 120) | 0.48, 0.52, 0.80 | ladders, lanterns, strings |
| mouse, mouseEar, dimple | (176, 168, 190), (150, 140, 168), (226, 190, 90) | 0.65, 0.58, 0.71 | mice, floor |
| windowNeon, starNeon | (204, 112, 26), (220, 230, 255) Neon | warm gold, white | windows, stars |
| lightWarm, lightCool | (255, 214, 150), (226, 236, 255) | | lights only |

### 5.4 Neon

`glowNeon` and `starNeon` render white; `windowNeon` is biome 7's measured warm gold; no blue Neon. **Measure first:** a
swatch row (`windowNeon`, `glowNeon`, `starNeon`, the cream under SummitLight and LanternLight: critique minor 12) and one
+100 and one +17 capture before the full capture.

---

## 6. The lead: the Great Wedge

`lead.angle` 180. Model `GreatWedge` in Heroes (Atomic). Frame `Kit.frame(cfg, 180, 74, band bottom)`: along + is west
(right in the frames), in + toward the pit; the face is in = 0, the body to in -20. `Element = "lead"`, `Section`
"body", "high", "mid" or "low". Paint carries `CutOK`.

### 6.1 The body and the rind

- **Tall block** along -46 to -14, -1 to +116, in -20 to 0; **one WedgePart slope** Size (20, 117, 81.93),
  `CFrame.fromMatrix(centre, frame.ZVector, frame.YVector)` (local +Z = the frame's -X: the full height at along -14;
  the corner asserted), Anchored with CanCollide, CanTouch, CanQuery and CastShadow off. Its foot reaches the floor at
  along +66.9 (222 degrees). Slices: at +100 43 across, at +60 71, at +17 101.
- **Rind (0.3 proud):** top band along -46 to -14, +113.5 to +116; tall-end band -46 to -43.5, +2.4 to +113.5; base band
  -46 to +64, +0.4 to +2.4; the slope strip 2.5 wide, its centre line 1.45 inside the slope line, from +113.5 to +3:
  `bar(..., w = 0.3, h = 2.5)` (critique minor 5).

### 6.2 The holes (stepped rounds; every one inside the bands: along >= -42.5 + r, up <= 112.5 - r, up >= 3.4 + r, and 3.5
along inside the slope: critique minor 1)

| section | holes { along, up, across } | houses |
|---|---|---|
| high (I) | (-31, +104.5, 14), (-18, +101, 8) | the 14 (door and lit window) |
| mid (II) | (-35, +70, 14), (-18, +70, 14), (-1, +70, 14); (-37, +55, 8), (-10, +54, 8), (+12, +58, 8) | the three 14s: the row |
| low (III) | (+14, +16, 14), (-4, +11, 14), (+30, +11, 14), (+4, +34, 8), (+42, +9, 8) | none |
| **the Big Hole** | (-24, +28, 24) | a door 4.4 x 8.4 (+23.2 to +31.6), two windows 3 x 3 at +35, 7 apart |

A hole is a rim round (0.2 proud), a deep round 0.7 across set 0.15 higher (0.35), a door 0.2 x 0.34 of the across on
the deep round's foot and a window 0.16 at (0.15, 0.27 over the hole's centre) for a house (0.45).

### 6.3 The rest

| part | where |
|---|---|
| II/III porch | along -32 to -16, in 0 to 4, +41.667 to +42.667 (`rind`), spot WedgePorchII |
| I/II porch | along -40 to -24, in 0 to 4, +84.333 to +85.333, spot WedgePorchI |
| ladder 1 | along -24, +2.4 to the Big Hole's door (+23.2), 0.4 proud (critique minor 6) |
| ladder 2 | along -18, +42.667 to the middle row house's door (+67.2), 0.4 proud |
| lantern | arm along -18, +115 to +116, in 0 to 6.2; lantern at (-18, in 4): base +109.6, body to +114, two crossed Neon panes +110.6 to +113.6, cap to +114.8, hook to +115.4 |
| mice | two on the top edge at along -40 and -26 (+116 to +118) |
| lights | SummitLight (-30, +106, 8), LanternLight (-18, +112, 4), RowLight (-20, +70, 8), BigHoleLight (-24, +28, 8) |
| emitters | dust over each porch; glints at the lantern, the Big Hole's windows, the row's middle window |

---

## 7. The hero: the Hole Hotel (234, frame ring 110)

| part | along | up | in |
|---|---|---|---|
| low block | -12 to 12 | -1 to **+42.667** | -8 to 8 |
| mid block | -10 to 10 | +42.667 to **+85.333** | -8 to 4 (the low block's top a 4-deep ledge) |
| top block | 20 x 26 x 8, turned 22 degrees about the in-axis, its bottom face's centre at (0, +85.333, -4) | low corner +81.6 (inside the mid block), top corner **+113.2** | -8 to 0 (the mid block's top a 4-deep balcony) |

- Cream rims (1.5 wide, lips 1.2, 0.3 proud) on every pit face's edges. Houses: low (-3.5, +24, 14) and 8s at (6.5, +36),
  (6, +12); mid (-1.5, +54) and (-1.5, +73), both 14 houses; top a 14 house at (0, 12) on the tilted face.
- Mast 1 x 1 at along 2, in -4, +110 to +116 (its foot inside the block, asserted against the tilted top), tip 2 x 1 x 2
  `pop` to +117. Spots HotelLedge (6, +42.667, in 6) and HotelBalcony (-5, +85.333, in 2).
- Lights HotelTopLight (0, +100, 12), HotelLight (0, +64, 12), HotelLowLight (0, +22, 14); dust over the ledge and the
  balcony; a glint at the top flat's window.
- Seen at x **0.66 to 0.80** (its top block's high corner at the HUD line: critique minor 9); phone 0.63 to 0.75.

---

## 8. The wall, the broken side and the floor

### 8.1 The broken side (Props, one model `Break_<side>` per side, `LF_AllowFloat`, `LF_AllowBury`)

Strips { bottom, top, from angle, to angle, colour } painted 0.2 proud, each split at the side corners into one box per
side (`ring x tan(angle - side)`, asserted inside the side, margin 0):

| bottom to top | angles | colour |
|---|---|---|
| +42.667 to +50 | 196 to 214 | back3 |
| +50 to +58, +58 to +66 | 190 / 186 to 217.5 | back3, back2 |
| +66 to +74, +74 to +80 | 182 / 176 to 217.5 | back2, back1 |
| +80 to +85.333, +85.333 to +94 | 168 / 158 to 217.5 | back1 |
| +94 to +104, +104 to +114, +114 to +120 | 150 to 216, 145 to 214, 142.5 to 210 | back1 |

- **The lip:** a `rind` strip 1.5 tall (0.25 proud) under the lowest strip, 196 to 214: the broken crust on the II/III line.
- **Stars:** one per 140 square studs of each box at least 6 wide, 40% 2 x 2, 40% 3 x 3, 20% crosses 5 x 1.2, `starNeon`,
  **0.25 proud**, drawn inside their box. About 60 stars.
- **The far moon:** a stepped round 12 (`moonFar`, **0.35**) at 197 degrees, +102, three craters 4, 3, 2.4
  (`moonFarShade`, **0.45**). A star under the moon is hidden; no assert (critique B1).
- The steps are the bible's round language at a large scale; no rectangle is cut (ruling 3). The wall paint never lies
  under the break (asserted from the config).

### 8.2 Wall paint (Props, `Wall_<side>`, `LF_AllowFloat`, `LF_AllowBury`)

Zones III (+0.4 to +42.667), II (to +85.333), I (to +120). Painted side-zones (critique M3): **135 (III, II, I), 150 (III,
II), 210 (III), 225 (III, II, I), 240 (III, II, I)**: 12. Big zones (a 24 house, no S1 or S2: critique B2): **225-III,
225-II, 240-III** (critique minor 9: not 195 and 210).

| slot | along | up | what |
|---|---|---|---|
| M | -9.35 to -3 (the 24: -4.35) | zone bottom + 12 to top - 12 (zone I: bottom + 20 to + 21; the 24: bottom + 14 to + 18) | a 14 (or 24) house; zones III and II a ladder 6 long under its door, zone I a mast 1 x 3.5 and a 2 x 1.5 tip over it (critique minor 7: the level I house at +105 to +106) |
| S1 | 8.5 to 12.35 | bottom + 24 to top - 7 | an 8 hole |
| S2 | 8.5 to 12.35 | bottom + 5 to + 14 | an 8 hole |

**The slot rectangles are asserted from the config at build start** (inside the side at 16.35, inside the zone, disjoint
except a house and its own ladder or mast, clear of the break and its lip), so no seed can fail. Seeded
`Random.new(seed + side x 10 + zone)` picks positions inside the slots. Depths: rims 0.2, ladders and masts 0.3, deep
rounds 0.35, doors and windows 0.45, mast tips 0.5.

### 8.3 The floor

Terrace 1's cap: `floorTop` tiled, a 2-wide `rind` lip. Six dimples (stepped rounds, 0.2 thick, +0.4 to +0.6) at (160,
118, 8), (205, 120, 8), (250, 112, 12), (300, 100, 12), (40, 110, 8), (95, 112, 12), none under a model.

### 8.4 Animal spots (9)

Floor (ring 96): FloorEast 100, FloorNorthEast 40, FloorWest 262, FloorNorthWest 310, FloorNorth 330 (ruling 7: the
summit's spot moved to the floor); WedgePorchII (+42.667), WedgePorchI (+85.333); HotelLedge (+42.667), HotelBalcony
(+85.333). Every porch and ledge is 4 deep, so a 4-stud animal (3.6 deep) fits (critique minor 4). Pads 3 x 0.3 x 3 in
`pop`.

---

## 9. Flow

1. **The Big Stretch** (128, ring 100, Flow, `LF_AllowBury`): a studded `cliff` puddle 18 x 0.8 x 18 (+0.4 to +1.2);
   three ropes (`string`, 6 x 6) from (along -6, in 4), (6, 4), (0, -6) at -1 to a waist at +56 and up to (-8, 5), (8,
   5), (0, -8) at +121, each segment running 3 past the waist into the other (`EdgeOK`); a studded lump 18 x 4 x 18
   (+112 to +116, `cliff`) and 28 x 4 x 28 (+116 to +120, `ceiling`); two drips at the waist. In the fall at x 0.10.
2. **The wedge's slope** is the diagonal at every level; the break's steps read as one cut through levels I and II.

## 10. The ceiling

1. **The sky patch** (Floating, `SkyPatch`): seven strips across the frame at 178 { out from, out to, half width }:
   (68, 76, 24), (76, 84, 34), (84, 92, 42), (92, 100, 50), (100, 108, 56), (108, 116, 52), (116, 124, 28), 0.2 thick,
   `skyHole`; every corner asserted between rings 66.5 and 127.5. It is what lies over the summit at +100, +93, +86.3 and
   right of the slope at level II (critique minor 8). 16 `starNeon` tiles (2 and 3) under it.
2. **Ceiling holes** (Floating, `CeilingHoles`): { angle, ring, across } (214, 94, 14), (222, 80, 8), (226, 104, 24),
   (238, 86, 14), (216, 116, 8), (244, 108, 8): a `holeRim` round (across + 4, 0.2) and a `skyHole` round (0.4), facing
   down; **asserted: ring +- 0.56 x (across + 4) inside 66.5 to 127.5** (critique M2). Seen at +100 right of the animal
   (rows 0.33 to 0.41).
3. **Two strings** (Floating, `String_218` seen at +100 at x 0.58 to 0.60, rows 0.40 to 0.44; `String_138` for the fall):
   three `string` bars 1.2 from (along -8, +120.5) to (-2.5, +111.2), (2.5, +111.2), (8, +120.5); a lantern threaded on
   the low bar (+110.2 to +116); a mouse climbing the 218 string (+116 to +118). The four unseen strings are dropped
   (critique M3).

## 11. The fall view and the pass (calculated)

**The fall (shovel +80):** the wedge's slope crosses the frame as one long cream diagonal from its foot at x 0.72 up to
the left out of the top; the mouse row about (0.41, 0.19); the II/III porch at row 0.39 (critique minor 12) and the Big
Hole over the dirt; the break's lower steps right of the slope; the Big Stretch's waist at (0.10, 0.30); the Hotel at
the right edge under the HUD fifth.

**The pass (shovel +95, no dirt):** the floor's rind lip at row 0.70 (180); the wedge's foot (x 0.36 to 0.70, row 0.66),
the Big Hole (0.42, 0.55), the mouse row (0.42, 0.31); the break's II/III lip; the Big Stretch (0.14, 0.41).

## 12. The stop frames (between the lead and the animal, and right of it)

| stop | between | right of the animal |
|---|---|---|
| **+100** | the painted break (x 0.35 to 0.45) | the wall with a house and a mast; the ceiling with holes; the lantern x 0.58 to 0.60; the Hotel's top block x 0.66 to 0.80, rows 0.42 to 0.51 |
| +93, +86.3 | the break | the Hotel's top block (rows 0.37 and 0.33 down to 0.51) |
| **+75.3** | the break; the moon's top over the head | the Hotel's mid and top blocks |
| **+60** | the break; **the far moon** x 0.45 to 0.48, rows 0.27 to 0.33 | the Hotel's mid block (rows 0.33 to 0.51) and top block (0.11 to 0.35); the wall's 24 house at 225 |
| **+43.7** | the break over the animal; the moon (0.19 to 0.25) | the Hotel's mid block (0.21 to 0.51) |
| **+32.7** | the break over the animal | the Hotel's low and mid blocks |
| **+17** | the break right of the slope down to the animal's head | the Hotel's low block (0.33 to 0.51); the wall's 24 house at 240 and the 225 house |
| +1 | the foot to x 0.62 | the Hotel's low block (0.21 to 0.51) |

## 13. Light per level (R5)

As v001: SummitLight (I, cool, 26, 0.8), LanternLight (I, cool, 16, 0.9), RowLight (II, warm, 28, 0.9), BigHoleLight
(III, warm, 24, 1.0), HotelTopLight, HotelLight, HotelLowLight (warm, 18 to 20, 0.7): **7 plus the landing's, 8 of 12**,
every bulb 68 or more from the axis (asserted 64.2).

## 14. Level marks

The wall's colour seam at +42.667 (`wallLow` under `cliff`) and the break's rind lip on it; the break's step at +85.333;
the wedge's rind porches; the Hotel's block tops with cream lips; the floor's rind lip; `nextMarker.neon[9] =
{ "glowPart", 1 }` (Star Side's notch shows Cheddar Moon's near-white glow; uncalibrated).

## 15. The kit

No kit folder: holes, lanterns, mice and ladders are code helpers (`hole()`, `lantern()`, `mouse()`, `ladder()`,
`round()`).

## 16. The backdrop

BiomeBuild's three bands on ring 128 are the cheese wall (2); the space is the painted break (8.1).

## 17. Particles (21 emitters)

| set | count | host | spec |
|---|---|---|---|
| crumbs | 5 | ring 96 at 140, 165, 212, 222, 246; +20, +60, +98, +20, +60 | sparkle, Top, spread 30, speed 0.4 to 0.8, lifetime 3 to 4 (rise to +101.6) |
| break twinkle | 4 | ring 126 at (186, +100), (200, +108), (206, +64), (210, +52) | sparkle, Front, spread 180, speed 0 (rise to +108.4) |
| patch twinkle | 2 | (165, ring 100) and (190, ring 110) at +119 | sparkle, Bottom, spread 60 |
| moon dust | 4 | over the wedge's porches and the Hotel's ledge and balcony | smoke, Front, spread 60 |
| glints | 4 | the wedge's lantern, the Big Hole's windows, the row's middle window, the Hotel's top window | sparkle, Front, spread 60 |
| drips | 2 | the Big Stretch's waist | sparkle, Bottom, spread 20 |

The crumbs host at 300 and every unseen host are dropped (critique M3).

## 18. The ambience preset ("CheddarMoon", "Moon day")

As v001: ClockTime 12, GeographicLatitude 23.5, GlobalShadows false; Brightness 0.7; Ambient = OutdoorAmbient (220, 216,
226); ColorShift_Top (236, 242, 255); ColorShift_Bottom (110, 92, 64); EnvironmentDiffuseScale, EnvironmentSpecularScale,
ExposureCompensation 0; Atmosphere Density 0.08, Offset 0, Color (196, 210, 245), Decay (118, 136, 206), Glare 0, Haze
0.05; grade Contrast 0.15, Saturation 0.2, TintColor (255, 252, 244); Bloom Intensity 0.6, Size 24, Threshold 1.4 (the
wedge's lit top is about 1.3 linear: critique minor 12; the Neon blooms). Recorded in `research/phase3/impl/
b09_ambience.luau` and spliced.

## 19. Streaming

Atomic: `GreatWedge`, `HoleHotel`.

## 20. The budget (calculated from the code)

| part of the biome | parts |
|---|---|
| shell (BiomeBuild): slab, trim, floor lip and top, three bands, landing | about 380 |
| wedge: body 2, rind 4, 13 holes and the Big Hole with houses 77, porches 2, ladders 16, lantern and arm 7, mice 10, hosts 5 | about 123 |
| Hotel: blocks 3, rims 10, holes and houses 36, mast 2, hosts 3 | about 54 |
| the break: about 36 strip boxes, lip 2, about 70 star parts, the moon 9 | about 117 |
| wall paint: 9 zones x about 19, 3 big zones x 13 | about 210 |
| ceiling: patch 7, stars 16, 6 holes 35, two strings and lanterns 18, a mouse 5 | about 81 |
| Big Stretch 11, dimples 15, Air hosts 11, bulbs 7, spots 9 | 53 |
| **total** | **about 1,020 parts** |

Expect up to about 1,300 (25% over), about 1,400 instances with the textures, emitters and lights: under the brief's
2,000 (the unseen paint is gone: critique M3). Lights 8, emitters 21, AnimalSpots 9.

---

## 21. Config and splices

### 21.1 `gen/ConfigB09.luau`

Written. Keys: identity (`index` 9, `key` "CheddarMoon", `folder` "B09_CheddarMoon", `seed` 909), the shell
(`terraces`, `capTop` "floorTop", `capTopTile`, `capLip`, `capLipColor` "rind", `backdrop` ring 128 with three bands,
`trim`, `nameSides`, `wallMargin`), `drop` (stops, `reach` 128 x 3, `walls` ring 128 per level, `edges`, `roundTilt`,
`afloat` false), `hangFloor`, `hangThin`, `clear`, `smokeClear`, `bulbClear`, `assertCut`, `windows` (rule 1), `colors`,
`atomic`, `heroesOnly`, `limits`; shapes `round`, `hole`, `ladder`, `mouse`, `lantern`; pieces `lead`, `hotel`,
`breakSide`, `wallPaint`, `skyPatch`, `ceilingHoles`, `strings`, `bigStretch`, `dimples`, `floorSpots`, `spot`; effects
`texture`, `host`, `effects`, `particles`.

### 21.2 The splices (made 2026-12-11; backups `art/world/versions/*_pre_b09_2026-12-09.luau`)

1. **`gen/WorldConfig.luau`:** `[9] = { "glowPart", 1 }` in `Shared.nextMarker.neon` and its comment; `Config.BuiltBiomes
   = 9`; a BIOME 9 banner and `Config.B09 = require(script.Parent.ConfigB09)` after `Config.B08`.
2. **`gen/Dev.luau` `MODULES` and `gen/_load.luau`'s list:** `ConfigB09` after `ConfigB08`, `Biome09` after `Biome08`.
3. **`gen/BiomeAmbience.luau`:** `"CheddarMoon"` appended to `Ambience.order` (order[10]); the preset after StarSide
   (record: `research/phase3/impl/b09_ambience.luau`).
4. No BiomeBuild, SharedBuild, DropShots or FloorEdges edit. With `BuiltBiomes = 9` the bottom cap moves under biome 9
   (Void Isles' cracks), biome 8's notch gets Cheddar Moon's marker, DepthPlates become 18.

## 22. The generator (`gen/Biome09.luau`)

Written. Helpers from Biome08 (`look`, `flag`, `mark`, `studs`, `span`, `bar`, `atomic`, `draw`, `emit`, `host`,
`lamp`, `spot`, `cutRisks`); new `round`, `hole`, `ladder`, `lantern`, `mouse`, `fitsSpan(…, margin)`, `within`
(rule 1), `slots`/`checkSlots` (the wall slots from the config). `B9.build`: `checkSlots`; the shell and the landing;
Heroes (`wedge`, `hotel`); unless `heroesOnly`: Props (`breakSide`, `wallPaint`, `floor`), Floating (`skyPatch`,
`ceilingHoles`, `strings`), Flow (`bigStretch`, `air`); then the bulbs' flags, the light and emitter asserts, the cut
assert, `Biome.markers`. Asserts as 3 and 6 to 10 name them.

## 23. Checks and acceptance

1. `Dev.load()`, then **`Dev.run("shared")`** (the bottom cap under biome 9, the DepthPlates to 18: critique minor 11),
   then `Dev.run("biome", 9)`, with no assert.
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 prop overlaps, markers (BiomeNameplate 5, ElevatorStop 1,
   BiomeLanding 1), **9 AnimalSpots**, the audit; "Shared: DepthPlate 18 of 18"; biomes 1 to 8 unchanged.
3. `budgetReport`: lights 8, emitters 21. 4. `B9.cutRisks` empty. 5. FloorEdges "B09: L1 clear; L2 clear; L3 clear".
6. The Neon swatch row (5.4), then a +100 and a +17 capture (the critique's verdict), compared with V.
7. Captures with DropShots at the nine stops, the fall and the pass; the evidence names the crust, the dirt, the
   stand-in, the HUD bands and the bottom cap's violet cracks as fixed. One council, at most one fix round.

## 24. What changed against the bible

1. **The cross-section:** one floor at +0.4 and the cheese wall on ring 128 from the floor to the ceiling (BiomeBuild's
   backdrop); no colony ledge (a ledge inside a level is what rule 2 forbids). Space shows only through **the broken
   side**, painted, widest at the top.
2. **The Great Wedge** mirrored and moved in (tall end east at 148, face at ring 74; ruling 2), top +116, studded.
3. **Heroes:** the Hole Hotel is a full-height stack of three blocks at 234; the Big Stretch is flow at 128; the Cheese
   Crane, the mouse-house stack and the lantern post are dropped (out of every frame).
4. **Strings** only sag from the crust (+110 to +120), two of them; the four long strings and the sunshaft are dropped.
5. **One sky body,** the far cheese moon; no sun in a frame (ruling 5). The small sun is the preset's cool top light.
6. **Holes** are stepped voxel rounds of centred boxes (ruling 3), all paint; no deep square gaps.
7. **Mice** only at +116 and up. **Animal spots:** 9 (the bible 11): five floor, two wedge porches, two Hotel ledges.

## 25. What I am least sure of

1. **The break as flat paint:** no parallax in the fall, and its stepped edge must read as broken cheese, not as a blue
   sign. The rind lip only runs along its bottom.
2. **The level III frame** still shows mostly cream and yellow: blue is 3.5% at +17 and 1.7% at +1. The wall there is
   `wallLow` (0.72) so the wedge's foot steps 0.14 against it, and the Big Hole carries the 0.47 step.
3. **The value model** is linear and ignores the grade and bloom.
4. **Not run:** no Luau compiler on this PC; the first `Dev.run("biome", 9)` is the compile check.

## 26. Open questions

1. Is a painted break enough, or should a fix round add a few chunky cheese pieces standing in front of its edge (the
   ruling allows them; each needs its tops in a rule 1 window)?
2. The budget is about 1,020 parts, half the ceiling the brief allows: spend some on more wall houses at 225 and 240 if the
   council finds the right side thin?

## 27. The critique's items and what v002 did

| # | item | v002 | where |
|---|---|---|---|
| B1 | Stars in the sun and moon assert | No assert; depths stars 0.25 < moon 0.35 < craters 0.45; the sun dropped (ruling 5) | 8.1 |
| B2 | Big holes overlap S1 | Big zones have no S1 or S2; the slot rectangles asserted from the config at build start | 8.2 |
| M1 | The level II opening never seen | The break painted where the frames see it: right of the slope at level II, over the animal at levels II and III, out to 217.5 (side 210); blue at +17 3.5%, +43.7 5.7% (was 0.4% and 4%) | V, 8.1 |
| M2 | Ceiling holes unbounded | A list of six, each asserted inside rings 66.5 to 127.5 with the round's 0.56 reach | 10 |
| M3 | Budget undercounted, unseen paint | Paint only on sides 135, 150, 210, 225, 240; two strings; the 300 host dropped; about 1,020 parts | 8.2, 10, 17, 20 |
| m1 | Holes cut the outline | Holes moved and asserted on all four sides; (-42, +111) dropped | 6.2 |
| m2 | Mice too tall | Body, head and ears to +118, asserted | 3.2 |
| m3 | Teeth short of the corners | Moot: no wall of our own (ruling 1); the break runs corner to corner | 8.1 |
| m4 | The summit spot; shallow pads | The spot moved to the floor (ruling 7); porches, ledge and balcony 4 deep | 8.4 |
| m5 | WedgePart defaults; the rind strip's axes | All five flags set; `bar(w = 0.3, h = 2.5)` | 6.1 |
| m6 | Ladder 1 z-fights; ladders short | Ladders 0.4 proud from +2.4, ending at the doors (+23.2, +67.2) | 6.3 |
| m7 | Level I wall house and the sun at the dirt | Zone I houses at +105 to +106 with masts; no sun | 8.2 |
| m8 | The plain ceiling; the yellow band at +60 | The patch rebuilt (rings 68 to 124, to 208 degrees at ring 110), behind the summit and right of the slope | 10 |
| m9 | Big holes hidden; the 246 lantern; the Hotel to 0.80 | Big holes on 225 and 240; the lantern at 218; the Hotel's 0.80 stated | 8.2, 10, 7 |
| m10 | 10-stud and phone lines | Restated from the critique | V.1 |
| m11 | `Dev.run("shared")` | Added before the checks | 23 |
| m12 | Break shape, patch depth, lit top, fall row | Stepped strips; the patch to ring 124; lit top 1.3 linear; the porch at row 0.39 | 8.1, 10, 18, 11 |
