# Biome 10, Void Isles: build spec v002

- **Date:** 2026-12-11. Second version, after `b10_void_isles_spec_critique_v001.md` (2 blockers, 4 majors, 12 minors)
  and the world session's rulings of 2026-12-11. Section 27 maps every critique item to its fix.
- **Code (stage 2, written with this spec):** `gen/ConfigB10.luau`, `gen/Biome10.luau`,
  `research/phase3/impl/b10_ambience.luau`; the splices in `gen/WorldConfig.luau`, `gen/Dev.luau`, `gen/_load.luau` and
  `gen/BiomeAmbience.luau` are made (backups in `art/world/versions/*_pre_b10_2026-12-11.luau`). Reviewed, not run:
  there is no Luau compiler on this PC and Studio was not opened. The first `Dev.run("biome", 10)` is the compile check.
- **Designed for:** the game's stop pose (`DropShots.stopPose`, tilt 15, side 5, the 4-stud stand-in) at the final stops
  **level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1**, the fall (shovel +80 before a +17 stop) and
  the pass (shovel +95, no dirt).
- **Templates:** biome 8 (one floor and the sky on ring 160, `Afloat`, `cutRisks`, `emit()`, `lamp()`, `spot()`), biome
  9 (`round()`, `within()`, `snap()`, the config layout).
- **Numbers:** "calculated" means my scripts in `C:\Users\Bruh\AppData\Local\Temp\claude\s\656888746223\scratchpad\b10\`.
  For v002: `v2.py` and `v2more.py` (screen boxes of the v002 pieces per stop), `v2check.py` and `cfgcheck.py` (the
  config against the code's asserts: tops, spots, tufts, hangers, loose slabs, the root spacing), `prismcheck.py` (the
  level II prisms sampled against every slab and tread), `vals3.py` (colours under the preset). v001's `raster.py`
  shares were not rerun (see V). Nothing is measured in Studio. Rows from the top, x from the left, desktop 16:9 unless
  named.

---

## V. The value plan per level (first, brief v5 point 6)

Rendered Oklab L of a vertical face under the preset of section 18 (Ambient (190, 178, 230), Brightness 0.5, the b04
critic's linear model; expect the screen about 0.03 lower). A face that points down adds the violet bounce
(`ColorShift_Bottom`): 0.02 to 0.04 higher. A lit top adds 0.05 to 0.12. Tops are not seen from a stop (1.2).

**The fixed fields (critique B2).** Two fields are not ours and fill most of the frame:

| field | today | proposed or possible | share |
|---|---|---|---|
| the floor (the dirt at every stop) | biome 10 has no `FloorLooks.soil.byBiome` entry, so the game draws `FloorLooks.ground(digBase)` = (99, 81, 71): **0.41** lit top, hue 49, grey-brown | **Slate at part colour (84, 70, 120)** as biome 10's soil, about (67, 56, 96) on screen: **0.35**, hue 296, 0.21 over `back1`. Proposed to Max through the game-code chat (section 26) | about 54% of every frame |
| the crust over level I (biome 9's dirt, seen from below) | biome 9's ground look (114, 93, 72): **0.41** from below | the world chat's moon dust for biome 9, Limestone (236, 222, 178): **0.74** from below | 21% at +100, 13% at +93, 6% at +86.3 |

`DropShots.scene` always draws `FloorLooks.ground()`, so the captures show the brown floor until the world session
lets it call `FloorLooks.soil(index, digBase)` (biome 9's round 2 needs the same). The council evidence names the floor
and the crust colours used.

**Level I is planned for the 0.74 crust (B2 fix 3).** Inside rows 0.33 to 0.51 at +100 only the Summit's lit rim
(`stone`) and the moon lantern's white pane reach 0.7 or more. The point exceptions are the stars (ceiling cubes and
tiles, sky stars), the twinkles and the glints: points of 3 studs or less, not masses. The one place the rule cannot
hold is the crust itself: the pit edge (ring 64) is fixed, and at +100 the crust's edge comes down to row 0.336 to 0.341
at x 0.40 to 0.60 (over the rind, above the animal), 0.01 into the band. Over the Summit (x 0.04 to 0.39) the crust ends
at rows 0.27 to 0.335.

**The dark band (B2).** Between the crust's edge and the Summit a band of starfield ceiling (`ceiling` = back2, 0.235
from below; ceiling rings 64 to 85) stays dark: rows 0.30 to 0.365 at +100 (0.03 to 0.05 tall over the rim, 0.04 over
the lantern), 0.25 to 0.28 at +93, 0.18 to 0.20 at +86.3 (calculated). The rind is built only right of the animal
(sides 195 to 255, section 10), so no rind or hole sits in that band; the star cubes in it are points.

### V.0 The V table, case by case

| level | focal piece and its values | behind it | step (vertical) | brown floor 0.41 / Slate 0.35 | crust today 0.41 / moon dust 0.74 |
|---|---|---|---|---|---|
| **I** | **the Summit Isle**: the rim `stone` **0.75** (from below 0.78), the moon lantern's `paleNeon` pane; under the rim `stoneShade` 0.62, `stoneDark` 0.47, `cliff` 0.32, `second` 0.26; drips `crystal` 0.55, root blocks `root` 0.53 | the dark band (0.235) over it; `back1` **0.14** under row 0.42 | **0.51** (band), **0.61** (back1) | the dirt starts under the horizon (0.509); the tip ends at 0.476: `back1` shows between (0.27 / 0.21 over the dirt) | today: the crust 0.41 sits 0.34 under the rim, a calm lid. Moon dust: the crust ties the rim (0.01) but never touches it: the dark band (0.03 to 0.05 tall) parts them. The focal piece keeps the largest step against its own surround; the risk is that the eye goes up (section 25) |
| **II** | **the floating flight**: slabs `stone` **0.75** with `crystal` undersides (0.55, from below 0.58) and hung prisms `crystal` 0.55 and `crystalLit` 0.65; the cool light pillar (Beams); the I/II landing `stone` 0.75 | `back2` **0.22** (`back1` 0.14 over the I/II seam at row 0.39 at +60) | **0.53** | the lowest slabs reach the horizon at +60: 0.34 / 0.40 over the dirt | not seen at level II |
| **III** | **the built stair**: the newel and the II/III landing `stone` **0.75**, the treads `stoneShade` **0.62**, the warm lantern (`warmNeon` pane, `lightWarm`) | `back3` **0.32** (`back2` over row 0.39 at +17; `back4` 0.38 under row 0.43 at +1) | **0.43** (newel, landing), **0.30** (treads; 0.24 on `back4`) | treads over the dirt: 0.21 / 0.27; the newel 0.34 / 0.40 | not seen |

- **Held in between (masses at 0.55 or under, 0.2 under the focal 0.75; brief v5 point 9, biome 9's lesson 2):** the
  secondary isles' rims `rim` 0.55, their bodies `stoneDark` 0.47, `cliff` 0.32, tips `second` 0.26; the Heart's front
  prisms `crystal` 0.55; the obelisk shafts `stoneDark` 0.47; the roots `root` 0.53; the rind 0.44; the nebula 0.38 to
  0.55; the far tower `second` 0.26. **Lighter rims and lines (under 0.66, never a mass):** `crystalLit` tips 0.65,
  `rootRim` 0.62, `obeliskEdge` strips, collars and caps 0.59, far isles' `rim` lines 0.55.
- **Every secondary hero is 0.2 or more off its backdrop, with a lighter rim (M4):**

| hero | body / backdrop | step | its lighter rim |
|---|---|---|---|
| Obelisk Row | shafts `stoneDark` 0.47 on the dark band 0.235 (+100), `back1` 0.14 (+100 low rows), `back2` 0.22 (+60) | 0.23 / 0.33 / 0.25 | corner strips `obeliskEdge` 0.59, 1.5 wide; caps; `crystalLit` blocks 0.65 |
| Amethyst Heart | front prisms `crystal` 0.55 on `back3` 0.32 (`back2` 0.22 at +43.7) | 0.23 / 0.33 | `crystalLit` tips 0.65 (3 studs on every front prism); `crystalDeep` 0.39 only on the back prisms |
| Root Arch | roots `root` 0.53 on `back3` 0.32 (+17 rows 0.37 to 0.48, +1 rows 0.26 to 0.38) | **0.21** (ruling 5) | `rootRim` 0.62, the top 1.2 of every block; the isles' `rim` tops 0.55 |

  The isles' lower tiers (`stoneDark`, `cliff`, `second`) darken into the void on purpose (the inverted treatment
  below); the hero's defining masses are the roots and the rims.
- **The inverted treatment (the vault's "Void" lesson):** dark bodies, light rims. Every floating body has its lightest
  tier on top, so the top edge of its silhouette stands light on the dark sky, and it darkens downward to a violet tip.
- **Biome 9's three failures, answered:**
  1. *No mid-ground within 0.2 of the focal piece:* the mid-ground masses stop at 0.55; the focal pieces are 0.75.
  2. *No flat painted detail repeated at one size:* no painted detail on any body; detail is form (stepped tiers, hung
     drips and prisms, tilted slabs, studded tops, corner strips). Paint lives only on the sky and the ceiling, at mixed
     sizes: stars 2, 3 and 5-stud crosses; ceiling star cubes 1.5 to 3 and tiles 3 and 4; far isles 8 to 20 wide;
     nebula blobs 16 to 30; the tower 2 to 12; obelisk specks 1, 1.5 and 2 (the only paint on a body, `CutOK`).
  3. *The top level carries the identity on its own:* V.2.
- **Shares of each frame:** v001's `raster.py` table is not rerun for v002. What changed: the Summit moved up 3.5 to
  4.5 studs (it now fills rows 0.33 to 0.48 at +100 instead of touching the horizon), the rind covers sides 195 to 255
  only (its share drops from 3.8% to about 2% at +100), and the stars are bigger. The dirt (about 54%) and the crust
  (21.1% at +100) are unchanged.
- **Temperature by level (M3):** I cool white (the moon lantern) under a warm or grey crust; II cool violet (the light
  pillar, PillarLight); III warm (the warm lantern, LanternLight `lightWarm`) with magenta to the sides (HeartLight,
  ArchLight).

### V.1 The focal piece at each scored stop (calculated, v002 geometry)

Stand-in: x 0.446 to 0.565 from the dirt up to row 0.372. HUD: rows under 0.12, x over 0.8. Horizon: row 0.509.

| stop | focal piece | x | rows | behind it |
|---|---|---|---|---|
| **+100** | **the Summit Isle**: rim rows 0.365 to 0.434, the tip's underside 0.463 to 0.476; the moon lantern (x 0.165 to 0.201, rows 0.332 to 0.388); loose slabs (x 0.25 to 0.39, rows 0.34 to 0.40); drips and root blocks under it (x 0.11 to 0.36, rows 0.44 to 0.49); slab 450, the arrival (x 0.383 to 0.458, rows 0.425 to 0.462) | **0.044 to 0.458** | 0.332 to 0.49 | the dark band (rows 0.30 to 0.42), `back1` (0.42 to 0.509): **the void shows under the tip, 0.033 tall** (M1) |
| **+93** | the Summit (rim rows 0.282 to 0.384, tip 0.397 to 0.418), the lantern 0.258 to 0.319, the loose slabs 0.27 to 0.34, the drips 0.37 to 0.42; slabs 390 to 450 under its west end | 0.044 to 0.458 | 0.258 to 0.48 | as +100; **the gap under the tip is 0.091** |
| +86.3 | the Summit (0.203 to 0.363), the I slabs 0.32 to 0.52 | 0.044 to 0.458 | 0.19 to 0.51 | as +100 |
| **+75.3** | the I slabs (rows 0.24 to 0.43), the I/II landing (0.42 to 0.48), the Summit's underside at the top | 0.25 to 0.46 | 0.12 to 0.51 | `back1`; `back2` under row 0.47 |
| **+60** | **the floating flight**: the II slabs (rows 0.35 to 0.52) with their prisms, the I/II landing (0.27 to 0.39), the light pillar (x 0.35 to 0.37, rows 0.35 to 0.52) | 0.25 to 0.46 | 0.27 to 0.52 | `back2` under row 0.39, `back1` above |
| **+43.7** | the II slabs (0.21 to 0.51), the I/II landing (0.11 to 0.30), the pillar (0.23 to 0.52) | 0.25 to 0.46 | 0.12 to 0.51 | `back2` under row 0.31 |
| **+32.7** | the II slabs (0.12 to 0.44), the II/III landing (0.42 to 0.48), the pillar (0.15 to 0.44), the treads' tops (0.48 to 0.52) | 0.25 to 0.46 | 0.12 to 0.51 | `back2`; `back3` under row 0.47 |
| **+17** | **the built stair**: the treads (x 0.26 to 0.44, rows 0.34 to 0.52), the newel (x 0.34 to 0.38, rows 0.35 to 0.52), the II/III landing (0.27 to 0.39), the warm lantern under it (x 0.34 to 0.36, rows 0.33 to 0.38) | 0.25 to 0.46 | 0.27 to 0.52 | `back3` (0.39 to 0.50), `back2` above |
| **+1** | the II/III landing (0.11 to 0.30), the warm lantern (0.18 to 0.25), the treads (0.20 to 0.45), the newel (0.23 to 0.45), the Foot Isle (x 0.26 to 0.43, rows 0.43 to 0.50) | 0.25 to 0.46 | 0.12 to 0.50 | `back3`; `back4` under row 0.43 |

- **10-stud animal and the phone:** as v001 V.1 (the pieces moved in height only, not in angle).

### V.2 Level I says "Void Isles" on its own

At **+100** the biome owns rows 0.33 to 0.51, with the crust over row 0.27 to 0.34. Left to right: **a pale moonstone
island hovering in a dark, starry violet void** (x 0.04 to 0.39): a bright rim, a stepped underside darkening to a
violet tip, thin amethyst drips and two root blocks hanging from it, **the void visible under it down to the horizon**,
a moon lantern with a white pane on top, three loose slabs tumbling off its front edge into the air. Above it, a dark
band of starfield with hanging star cubes before the crust. Then the spiral's arrival slab (x 0.38 to 0.46), root
chain A (0.41 to 0.42), the animal, root chain B (0.59 to 0.60), **three dark obelisks with pale corner strips** and
crystal blocks floating over their tips (0.61 to 0.70), a fall of star dust (0.70), the far tower's spire on the violet
nebula (0.75 to 0.80). Overhead right of the animal: **the moon's dusty rind with two warm round holes** (rows 0.27 to
0.36). Floating islands, stars, a violet void and the moon above: nothing from levels II and III is needed. At +93 the
same island floats with a 0.09 gap (M1's second frame: "seen from under").

---

## 0. Decisions on one screen

1. **The floating main wall, with BiomeBuild's shell unchanged:** one floor (+0.4, rings 64 to 160) and the sky as the
   backdrop on ring 160, four bands. **There is no wall at ring 128.** No BiomeBuild edit.
2. **Almost everything floats** and carries `Afloat` (the edge rule skipped; **the cut rule holds**): the lead, the
   heroes, the isles, the cubes, the root chains.
3. **The lead, the Tumbledown Steps** (frame 180, ring 88), **one form per level (M3):** **III** a built stair: five
   solid `stoneShade` treads stacked with no gap, running into a pale `stone` newel, the warm lantern hung under the
   II/III landing; **II** a floating flight: seven pale slabs with violet undersides and amethyst prisms hung under six
   of them, round the cool light pillar; **I** the Summit Isle, lifted to **+105 to +113.5** (M1), reached by five
   `rim` slabs, with the moon lantern and three loose slabs.
4. **Three heroes:** the **Obelisk Row** (226, ring 124), the **Amethyst Heart** (154, ring 118), the **Root Arch**
   (isles at 218 and 238, kept under ruling 5 with `root` 0.53 and a `rootRim` band).
5. **Three light pillars, Beams (ruling 2):** B (the lead, level II), 2 (Obelisk Row), 3 (the Heart): **6 Beams**.
   Pillar A is dropped (it would put a 0.7 core at level I, B2). Glowing pools at their feet carry them in the pass.
6. **Ceiling:** the moon's rind on sides 195 to 255 only (ruling 4) with two warm holes; 34 hanging star cubes over
   rings 68 to 110 and 22 star tiles over rings 112 to 156 (M2).
7. **Sky (ring 160):** four bands (ruling 6); 2 x 2, 3 x 3 and cross stars (no 1 x 1), far isles, the nebula, the far
   tower.
8. **Light:** 6 PointLights plus the landing's, **7 of 12**; **22 emitters** of 30; 6 Beams; **9 AnimalSpots**.
9. **Budget:** about **1,040 parts** (section 20). Atomic: `TumbledownSteps`, `ObeliskRow`, `AmethystHeart`.
10. **The last biome:** `BuiltBiomes = 10`; the bottom cap at -1296 has no cracks. `nextMarker.neon[10] = { "glowPart",
    1 }` (#9C00F2, measured).
11. **The first `Dev.run("biome", 10)` must not stop on `assertCut` (B1):** every part that crosses a stop range is 6 or
    more across (`Across` on every round box; tiers asserted), `CutOK` paint or wall-mounted; every hung part is over
    +101 and, under +110, 6 or more across.

### 0.1 The rulings in force

- **The world session's ruling 1 of 2026-12-11, written down here as asked:** rule 1's top windows are for
  floor-standing tops. **Bodies floating in open air (`Afloat`) follow the cut rule only.** So a floating top may sit
  inside a stop range (the slabs, isles 1 to 3, the Foot Isle); the cut rule still holds everywhere, for every part,
  floating or not. In code: `B10.cutRisks` skips the edge rule for `Afloat` parts (`drop.afloat = true`) and never the
  cut rule.
- **Rulings 2 to 6 of 2026-12-11:** the Beams stay; the newel stays (the treads run into it, minor 3); the rind stays on
  the seen sides only; the Root Arch stays only with a value step of 0.2 or more and a lighter rim (done: 0.21 and
  `rootRim`); the fourth sky band is accepted.
- **Earlier rulings:** R1 (rule 2 for horizontal edges only; 0.6 proud or less is paint), R2, R3 (`hangFloor` 101,
  `hangThin` 110), R4 (rule 1 windows +1.3 or under, +40.7 to +44, +83.3 to +86.6, +108 and up), R5 (12 lights, 30
  emitters), b7 `Round`, b7 `Foliage`, b8 `Afloat`, b9 ruling 3 (stepped voxel rounds), b9 ruling 6 (no balls, no
  cylinders).

---

## 1. The band, the levels and the views

### 1.1 Numbers

Band top +128 (world -1168); ceiling +120 (-1176); line I/II +85.333 (-1210.667); line II/III +42.667 (-1253.333); band
bottom 0 (-1296). Pit radius 64, 24 sides, back ring 160 (half side 21.06; 20.56 inside `wallMargin`).

### 1.2 Stops, the dirt and the floor edge

No stop falls in +32.667 to +43.667, +75.333 to +86.333 or +100 to +120: thin parts live only there. Every dressing
part has CanQuery off, so the dirt of every level reaches the backdrop on ring 160. The gate: "B10: L1 clear; L2 clear;
L3 clear". **Tops are hidden** from every stop (the camera is 2 studs over the dirt); the undersides carry the design.

### 1.3 The camera

Angle to x on ring 120: 150 0.075, 160 0.19, 170 0.28, 180 0.355, 190 0.42, 200 0.485, 210 0.547, 220 0.61, 230 0.68,
240 0.76. The animal hides about 193 to 214; the HUD fifth starts about 244. The sky's seams straight ahead (row):
+85.333 at 0.47 (+75.3), 0.39 (+60), 0.31 (+43.7), 0.26 (+32.7), 0.18 (+17); +42.667 at 0.47 (+32.7), 0.39 (+17), 0.31
(+1); +20 at 0.50 (+17), 0.43 (+1).

### 1.4 The slot per stop (critique minor 1: the rows corrected)

At +100: the crust from the HUD line to row **0.33 to 0.34 in the middle** and 0.27 to 0.31 at the sides (calculated:
0.27 at x 0.13, 0.31 at x 0.26, 0.331 at x 0.37, 0.338 at x 0.43, 0.341 at x 0.48, 0.308 at x 0.73, 0.266 at x 0.87).
The rind under it right of the animal (rows 0.27 to 0.36). The starfield ceiling down to the ceiling/sky seam at
**rows 0.42 to 0.43** (ring 158). The sky `back1` from there to the horizon (0.509). At +60: the sky from about row
0.13. At level III the sky fills from the HUD line, `back3` under the II/III seam and `back4` under +20.

### 1.5 The fall and the pass

Section 11.

---

## 2. The cross-section

| piece | rings | heights |
|---|---|---|
| the pit (dig cylinder) | 0 to 64 | all |
| the floor: BiomeBuild's cap (`cap`), a 2-stud `glowNeon` lip | 64 to 160 | +0.4 (the fall and the pass only) |
| the lead (axis ring 88; treads r 2 to 21, slabs r 5 to 23) | 65 to 111 | +3 to +117.9 |
| the Summit Isle | 66 to 90 | +103 (drips), +105 (tiers) to +113.5; lantern and loose slabs to +117.9 |
| Obelisk Row | 114 to 134 | +71 to +117.5 |
| Amethyst Heart | 104 to 132 | +0.4 (pillar host) +14 to +56 |
| Root Arch | 100 to 122 | +22 to +42.667 |
| small isles | 133 to 155 | +50 to +102 |
| drifting cubes | 112 to 144 | in the no-stop windows |
| root chains | 137 to 153 | +106 to +120 |
| ceiling: the rind (sides 195 to 255) | 66 to 76 | +119.1 to +120 |
| ceiling: star cubes and tiles (angles 150 to 250) | 68 to 110, 112 to 156 | +116.7 to +120 |
| the sky (BiomeBuild's backdrop) and its paint | 160 (paint 0.15 to 0.6 proud) | +0.4 to +120 |

**How the floating main wall works:** as v001 section 2. The terrace list is one floor, `{ floor = 0.4, inner = 64,
outer = 160 }`; its cliff top would be under the band's bottom, so BiomeBuild builds no cliff, and the backdrop bands
run from the ceiling down to that floor on ring 160. At ring 128 the player sees open void with islands in it.

---

## 3. Shape language and the rules

### 3.1 Against both neighbours

As v001: above, Cheddar Moon's cream and yellow cheese, sky blue, round holes, a solid wall; here a dark violet void,
pale moonstone, violet light, no wall. The tie is the ceiling: the moon's underside (the rind and its warm holes) and
biome 9's dirt as the crust. Below: nothing. Shapes: flat-topped slabs and treads, inverted stepped islands (wide pale
top, narrow dark tip), tall square obelisks, tilted crystal prisms, chunky root blocks. Studs on every stone top. No
balls, no cylinders, nothing humanoid.

### 3.2 The cut rule (critique B1)

1. Every dressing part has CanQuery off.
2. Inside the reach (ring under 160) at a level's stop heights, every part is 6 or more across, or a ball, or
   wall-mounted (far side within 3 of ring 160, inside that wall's heights), or `CutOK` (paint 0.6 proud or less).
3. **How the code keeps it:**
   - **Every stepped voxel round sets `Across = min(w, h)` on each of its boxes** (as Biome08's `octagon()`), so a tier
     is judged by its own size, not by a box's narrow side.
   - **`tiers()` asserts** that every tier whose heights cross a stop range is 6 or more across both ways. Every isle
     tier is listed in the config (no ratio) and 6 or more across (asserted again in `isles()`): isle 2 is 10 x 8,
     8 x 6.5, 6 x 6.
   - **Grass is flat:** 0.6-tall studded patches (`grass`), `CutOK` and `Foliage`, each inside its top's outline
     (asserted). None in `Floating`.
   - **Paint is `CutOK`:** obelisk specks, collars and corner strips (0.4 proud or less, asserted at 0.6), pools,
     tufts. The newel has no bands any more (plain `stone`).
   - **Thin parts only in the no-stop windows:** the warm lantern and its chain (+33 to +41.667), the Heart's shards
     (+34.3 to +40.2), the cubes (asserted per cube), and over +100: the drips (+103 to +108), obelisk caps and blocks,
     the loose slabs, the moon lantern, the chains' strands.
4. **`B10.build` runs `B10.cutRisks(root, cfg, { cutOnly = true })` and asserts it empty** (`assertCut`). The config
   was checked against every assert in the code (`cfgcheck.py`, `prismcheck.py`, section 23).

### 3.3 The edge rule (rule 2)

No horizontal edge in +1.31 to +40.69, +44.01 to +83.29, +86.61 to +107.99 inside the reach, unless paint, `Round`,
`Foliage`, `EdgeOK`, `CutOK` or `Afloat`. Every body with an edge in these bands floats and carries `Afloat` (ruling 1).
`B10.cutRisks` without `cutOnly` lists edge findings for the record; the build does not assert them.

### 3.4 Hung pieces (R3)

Everything in `Floating` (the rind, the ceiling stars, the root chains) is hung: its lowest point at +101 or higher
and, under +110, 6 or more across, a ball or `CutOK`. The rind and its holes +119.1 to +120; star cubes +116.7 to
+119.7; star tiles +119.7 to +120; chains: blocks 6 across from **+106** (M1), the 1-across strand from +116 to +120.
The Summit's drips and root blocks are not hung parts: they belong to the floating lead (`Afloat`), and stay over every
stop (lowest +103).

### 3.5 Round parts

The Heart's prisms tilted 20 degrees or more and the level II prisms (25 degrees) carry `Round` (no face within 20 of
level). The centre Heart prism (10 degrees) is 8 across. The loose slabs, obelisk blocks and cubes are in no-stop
windows.

### 3.6 Floating bodies (`Afloat`)

`Afloat` and `LF_AllowFloat` on the model and every part of: `TumbledownSteps`, `ObeliskRow`, `AmethystHeart`,
`RootArch`, `Isle_1` to `Isle_3`, `DriftCubes`, `Chain_189`, `Chain_217`.

### 3.7 Rules for the builder

1. **Pivots:** every model pivots at its lowest point (`Art.pivotBottom`).
2. **Overlaps:** inside a model the code asserts the clashes that matter: hangers against the Summit's lower tiers and
   the slabs; the warm lantern against the treads and the landing's lower tiers; spots against the slabs over them;
   slab corners against the Summit's tiers; the moon lantern on the rim; the root blocks touching. Between models, the
   box test of v001 is now a **dev report, `B10.clearances(root, cfg)`** (pairs of model boxes closer than `apart` 4,
   each cube on its own); WorldChecks' `propOverlaps` is the gate (critique minor 10). The ceiling's stars keep `keepOut`
   4 plus their half from each chain anchor and stay off the rind's span.
3. **Colour keys:** every key exists; `look()` asserts by name; `GLOWING` lists `paleNeon`, `warmNeon`, `glowNeon`,
   `oreNeon` (minor 5).
4. **Emitters:** rising ones end 4 under the ceiling (`emit()`'s check on Top or spread over 90).
5. **Bulbs and the dig cylinder:** every bulb 64.2 or more from the axis (asserted); every corner of every tread and
   slab 64.5 or more (asserted, `pitClear`); the landings and the Summit asserted inside ring 88 - 64.5 from the frame.
6. **Paint:** `draw()` inside each side's half width less `wallMargin`; `fitsSpan()` for every far isle, nebula blob
   and tower row.

---

## 4. The places and the angle plan

| angle | x (ring 120) | what | seen at |
|---|---|---|---|
| 150 to 186 | 0.04 to 0.39 | the Summit Isle (lead frame along -46 to 4) | I, top of II |
| 154 | 0.05 to 0.20 | the Amethyst Heart (ring 118) | II (low), III |
| 164 | 0.19 to 0.26 | star-dust fall A (ring 150); isle 1 (ring 138, +62 to +70) | all; II, III |
| 180 | 0.25 to 0.46 | **the lead** (ring 88) | all |
| 188 to 190 | 0.40 to 0.42 | cubes (ring 112 to 116) at +104, +80, +36 | I, II, III |
| 189 | 0.41 | root chain A (ring 150) | I |
| 193 to 214 | | the animal; isle 3 at 200 (ring 150, +94 to +102) over its head at II and III | |
| 217 | 0.59 | root chain B (ring 140) | I |
| 218, 238 | 0.57 to 0.62, 0.71 to 0.78 | the Root Arch's isles; the roots between (0.60 to 0.74) | III |
| 226 | 0.60 to 0.71 | **Obelisk Row** (ring 124) | I, II, III (top rows) |
| 232 | 0.70 | star-dust fall B (ring 152) | all |
| 238 | 0.72 to 0.78 | isle 2 (ring 142, +50 to +56) | II, III |
| 240 | 0.75 to 0.80 | the far tower (sky) | all |
| 195 to 255 | 0.43 to 0.87 | the rind and its two holes (241 and 245.5) | I |

---

## 5. Colours

### 5.1 The palette (BiomePalette[10]) and the model

As v001 5.1: `cliff` 0.32, `cap` 0.44 (lit top 0.52), `second` 0.26, `back1` 0.14, `back2` 0.22 (0.235 down), `back3`
0.32, `back4` 0.38, `back5` 0.46, `glowNeon` = glowPart (renders #9C00F2, L 0.55), `oreNeon` = orePart (renders
#BC01F2, L 0.60, hue 315: it reads violet, not magenta; minor 12), tile "strong".

### 5.2 The colour keys BiomeBuild reads

As v001, with **`capTop` "cap"** (minor 8): the floor's top in the pass renders 0.52 as a lit top against `back4` 0.38
on the wall, a step of 0.14 (the bible asks 0.10). Own keys `ceiling` (= back2), `plate`, `plateText`, `recess`.

### 5.3 The biome's own colours (`B10.colors`)

Vertical L under the preset (`vals3.py`); "down" adds 0.02 to 0.04.

| key | RGB | vertical | use | changed in v002 |
|---|---|---|---|---|
| `stone` | (236, 232, 252) | **0.75** (from below 0.78) | level II slabs, the newel, the landings' and the Summit's top tiers, the Foot Isle's top: the focal pieces | the newel and level III's treads no longer use it as bands |
| `stoneShade` | (184, 174, 226) | 0.62 | **level III's treads**, second tiers, the newel's ends | treads (M3) |
| `stoneDark` | (124, 108, 176) | 0.47 | island bodies, level I slabs' undersides, **the obelisk shafts and bases** | shafts (M4) |
| `rim` | (158, 138, 214) | **0.55** | secondary isles' top tiers, **level I's slabs**, the loose slabs, far isles' and the tower's rim lines, cubes | darker (was 0.59): mid-ground at 0.55 or under |
| `grass` | (124, 78, 186) | 0.44 | flat grass patches (the pass) | |
| `crystal` | (176, 112, 236) | 0.55 | amethyst: level II's slab undersides and prisms, the Heart's front prisms, drips, cubes | |
| `crystalLit` | (214, 170, 252) | 0.65 (from below 0.69) | prism tips (the lighter rim), obelisk blocks, shards | |
| `crystalDeep` | (110, 54, 170) | 0.39 | **the Heart's back prisms only** (M4) | |
| `obeliskEdge` | (172, 154, 226) | 0.59 | obelisk corner strips (1.5 wide), collars, caps | lighter (was 0.56) |
| `root` | (166, 128, 186) | **0.53** | root blocks (the arch, the chains, under the Summit) | **was 0.37** (M4, ruling 5) |
| `rootRim` | (196, 166, 220) | 0.62 | the top 1.2 of every arch root; the chains' middle block | new |
| `rindDust` | (132, 108, 100) | 0.44 | the moon's rind | |
| `nebula`, `nebulaLit`, `nebulaGlow` | as v001 | 0.38, 0.46, 0.55 | the sky's nebula | |
| `lanternFrame` | (58, 34, 92) = `second` | 0.26 | both lanterns' frames and chains | new key (minor 5) |
| `beamCore` | (236, 220, 255) | | the Beams' core (never a part) | new key |
| lights | `lightMoon` (226, 220, 255), `lightViolet` (190, 140, 255), `lightMagenta` (240, 130, 255), **`lightWarm` (255, 200, 140)** | | | `lightWarm` new (M3) |

Checks (calculated): every own colour has luminance 0.08 or more; every violet hue 293 to 315; `rindDust` hue 39 at
low chroma (grey-brown).

### 5.4 Neon

| key | RGB | renders | where |
|---|---|---|---|
| `glowNeon` (palette) | (99, 38, 128) | #9C00F2 (measured) | the floor's lip, the Heart's core, the pools |
| `oreNeon` (palette) | (108, 30, 128) | #BC01F2 (measured), violet | obelisk specks, two tower windows |
| `paleNeon` | (232, 222, 255) | white | stars (sky, ceiling), the moon lantern's pane |
| `warmNeon` | (204, 112, 26) | warm gold (biome 9's value) | **the warm lantern's pane (level III)**, the rind's two holes, two tower windows |

The magenta lantern of v001 is now the warm lantern: magenta comes from `lightMagenta` (HeartLight, ArchLight), not from
a pane (minor 12). A swatch row of the four comes first in Studio.

---

## 6. The lead: the Tumbledown Steps

Model `TumbledownSteps` in Heroes (atomic, `Afloat`). Frame `Kit.frame(cfg, 180, 88, band bottom)`; the spiral's axis
is the frame's origin. **theta** is measured from +Z (toward the pit) toward +X (clockwise, west, right on screen).
Every part carries `Element` "lead" and `Section` "III", "II" or "I". `lead.angle = 180`.

### 6.1 The spiral

Rise 16/3 and +30 degrees per step.

| level | form | tops (theta) |
|---|---|---|
| III | **treads** r 2 to 21, 12 wide, 16/3 tall, `stoneShade`, studded, stacked with no gap (each bottom is the one before's top; asserted), r 2 inside the newel | +16 (-90), +21.33 (-60), +26.67 (-30), +32 (0), +37.33 (30) |
| landing | the II/III landing, top +42.667 | |
| II | **slabs** r 5 to 23, 12 wide: `stone` 2.8 tall (studded) over a `crystal` underside 1.2 tall, inset 1; gap 4/3 to the next | +48 (90), +53.33 (120), +58.67 (150), +64 (180), +69.33 (210), +74.67 (240), +80 (270) |
| landing | the I/II landing, top +85.333 | |
| I | slabs as II in **`rim` over a `stoneDark` underside** | +90.67 (330), +96 (360), +101.33 (390), +106.67 (420), **+112 (450, the arrival: 1.5 under the Summit's rim, 1 stud west of it)** |

Every corner of every tread and slab is 64.5 or more from the pit's axis (asserted; the nearest, slab 360's, 65.3).

### 6.2 Level III: the built stair (M3)

- **The Foot Isle** (centre along -2, in 2), stepped voxel rounds: `stone` +9.167 to +10.667 (32 x 28, studded),
  `stoneShade` +7 to +9.167 (28 x 24), `stoneDark` +5 to +7 (22 x 18), `cliff` +3 to +5 (14 x 12). Two grass patches
  (along -10, in 8.5 and along 5, in -8, each 4 x 3). AnimalSpot `FootIsle` at (8, 8). Seen at +1 (x 0.26 to 0.43,
  rows 0.43 to 0.50).
- **The newel:** plain `stone` 8 x 8 on the axis from +10.667 (the Foot Isle's top) to +38.667 (the landing's
  underside), studded; `stoneShade` ends 10 x 10 x 2 at the bottom and top. **The treads run into it (r 0 = 2, inside
  its half width 4):** a built stair round a column, not slabs floating near one (minor 3, ruling 3: the overlap is now
  the design, one model, and no tread corner stands proud near the column).
- **The II/III landing:** stepped rounds on the axis: `stone` 40 x 40 +41.167 to +42.667 (studded), `stoneShade`
  30 x 30 +39.667 to +41.167, `stoneDark` 18 x 18 +38.667 to +39.667. Two grass patches. AnimalSpot `LandingIII` at
  (0, in 14) (no slab within 5 over it, asserted). A `glowNeon` pool (6 x 6, 0.2) at the axis: pillar B's foot.
- **The warm lantern** (level III's light and colour, M3): at (along -3, in 17), ring 71.1, hung from the landing's
  `stone` tier in the no-stop window: a finial 1.2 x 0.6 (+33), a plate 5 x 0.4, four posts 0.6 round a `warmNeon` pane
  3.6 x 2.6, a plate, a cap 4 x 0.6 (to +37.6), a chain 0.6 across to +41.667 (0.5 into the stone tier). Clear of tread
  30 and 1 stud over tread 0 (asserted: no tread meets it; the chain passes beside the lower tiers; the cap ends under
  the landing). v001's place (along 0, in 14) clashed with tread 30 (+32 to +37.33); the critique missed it.
  **LanternLight** (`lightWarm`) at the pane. Seen at +17 (x 0.34 to 0.36, rows 0.33 to 0.38) and +1 (rows 0.18 to
  0.25).

### 6.3 Level II: the floating flight round the light pillar (M3)

- **Slabs II** as 6.1: pale tops, violet (`crystal`) undersides: from below a pale rim round a violet core.
- **Amethyst prisms hung under six of them** (120 to 270; none under slab 90, which sits 1.33 over the landing), 6 x 6,
  `Round`: top centre 19 from the axis and 2 toward the next slab up (+theta), 1.3 into the slab's body, tilted 25 so
  the bottom swings outward; length 8 (5 under slab 120, so it ends at +44.4, over the landing). Colours alternate
  `crystalLit` and `crystal`. The sideways shift clears the slab 30 degrees below (sampled clear at 1.5; v002 uses 2).
- **Pillar B** (Beams, section 9.1) on the axis from the I/II landing's underside (+81.333) to the II/III landing's top
  (+42.667), its hosts 0.5 inside each landing. Motes drift down from 1.3 under its top. Seen at x 0.35 to 0.37.
- **The I/II landing:** as the II/III landing, top +85.333. One grass patch. AnimalSpot `LandingII` at **(along -12,
  in -7)** (minor 9: the old place had slab 330 1.33 over it; asserted). **PillarLight** (`lightViolet`) on the axis at
  +80.83, ring 88. No pool.

### 6.4 Level I: the Summit Isle (M1)

Centre (along -21, in 10), stepped voxel rounds, **every tier and root block at +105 or higher (asserted)**:

| tier | colour | heights | size (along x in) |
|---|---|---|---|
| rim (studded top) | `stone` | +111.5 to +113.5 | 50 x 24 |
| second | `stoneShade` | +109.5 to +111.5 | 46 x 22 |
| body | `stoneDark` | +107.5 to +109.5 | 40 x 18 |
| low | `cliff` | +106 to +107.5 | 28 x 12 |
| tip | `second` | +105 to +106 | 14 x 6 |

- **At +100 the void shows under it** (the tip's underside at rows 0.463 to 0.476, the horizon 0.509: a gap of 0.033,
  about 36 px at 1080p); at +93 the gap is 0.091. No slab corner enters a tier (asserted).
- **Hangers** `{ kind, along, in, across, bottom }`, each hung from the lowest tier over its centre (here the body,
  +107.5; asserted), 0.5 into it, clear of the lower tiers and the slabs (asserted):
  - four **drips** (`crystal`): (-26, 17.5, 3, to +103), (-16, 17.5, 2.5, to +104), (-33, 14, 3, to +103.5), (-9, 15, 2,
    to +104.5); each a box with its last 1.5 studs one stud thinner, void between them (the critique's "thin hanging
    crystals down to about +103"); all over +100, so thin is fine;
  - two **root blocks** (`root`, 6 x 6, studded) at (-38.5, 10) and (-3.5, 10), +105 to +108.
  At +100 they hang at rows 0.44 to 0.49 (x 0.11 to 0.36).
- **The moon lantern** on the rim at (along -30, in 18), **ring 76.2** (minor 2): a stand 1.5 x 0.6, a plate 4 x 0.4,
  four posts round a `paleNeon` pane 3.2 x 2.4, a plate, a cap 2.4 x 0.6: +113.5 to **+117.9**. **SummitLight**
  (`lightMoon`, range 18, 0.6) at the pane. At +100: x 0.165 to 0.201, rows 0.332 to 0.388.
- **Three loose slabs** (6 x 1.5 x 4, `rim`, studded) over the rim's front edge, tilted about the in axis: (2, 18,
  centre +114.9, 8 degrees), (-8, 16.5, +115.6, 14), (-16, 19.5, +116.2, 20); every corner between the rim's top
  (+113.5) and +118 (asserted). At +100: x 0.25 to 0.39, rows 0.34 to 0.40.
- **Dropped:** the pebbles, pillar A, the prism clusters under the isle (replaced by drips).

### 6.5 Counts

Foot Isle 14 and patches 2, newel 3, treads 5, the warm lantern 10, landing III 11 + patches 2 + pool 2, slabs II 14,
prisms 6, landing II 11 + patch 1, slabs I 10, the Summit 16, hangers 10, loose slabs 3, the moon lantern 9, hosts 5:
**about 134 parts**. Lights 3 (SummitLight, PillarLight, LanternLight).

---

## 7. The heroes

### 7.1 Obelisk Row (226, frame ring 124)

Model `ObeliskRow` in Heroes (atomic, `Afloat`).

- **The island:** stepped voxel rounds centred (0, 0): `rim` +83.833 to +85.333 (32 x 20, studded; top on the I/II
  line, rule 1's window), `stoneDark` +80.5 to +83.833 (28 x 17), `cliff` +77 to +80.5 (22 x 13), `second` +73.5 to
  +77 (14 x 8), `second` +71 to +73.5 (8 x 6). All 6 or more across. One grass patch (6, 6). AnimalSpot
  `ObeliskIsland` at (-8, 6).
- **Three obelisks** at along -10, 0, 10 (in -2), tips **+108, +111, +114**: base 8 x 8 x 2 `stoneDark` (studded);
  a `CutOK` `obeliskEdge` collar 0.4 proud round the base's top (from 0.8 to 0.2 under it); **shaft 6 x 6
  `stoneDark`** (M4: 0.47, 0.23 over the dark band, 0.33 over `back1`) to the tip less 2; **cap = the tip's top 2
  studs** (`obeliskEdge`, minor 4); **four corner strips 1.5 wide on each face, 0.4 proud** (`obeliskEdge`, `CutOK`),
  from the base's top to the cap; three `oreNeon` specks on the pit face (1, 1.5 and 2 across, 0.2 proud, `CutOK`,
  between the strips; asserted).
- **Floating blocks:** a 2.5 cube (`crystalLit`, yawed 45) 1 over each tip: tops at +111.5, +114.5, **+117.5**
  (under +118, `clear`; asserted).
- **ObeliskLight** (`lightViolet`, range 24, 0.8) at (0, in 6, +88): ring 118.
- **Pillar 2** (Beams) from the island's tip (+71) to a floor host at +0.4, **both hosts in the model** (minor 11), a
  `glowNeon` pool at its foot.
- Seen: obelisks x 0.61 to 0.70 (rows 0.43 to 0.51 at +100, 0.20 to 0.37 at +60); the island at +75.3 to +1.
  **About 59 parts.**

### 7.2 Amethyst Heart (154, frame ring 118)

Model `AmethystHeart` in Heroes (atomic, `Afloat`). Seven prisms `{ direction, out, foot, length, across, tilt, colour,
tip }` leaning out from the cluster's axis (`Round` when tilted 20 or more):

| direction | out | foot | length | across | tilt | colour | tip (3 studs) |
|---|---|---|---|---|---|---|---|
| 0 | 0 | +16 | 32 | 8 | 10 | `crystal` | `crystalLit` |
| -50 | 6 | +18 | 20 | 6 | 28 | `crystal` | `crystalLit` |
| 10 | 7 | +14 | 18 | 6 | 34 | `crystal` | `crystalLit` |
| 70 | 6 | +20 | 16 | 6 | 26 | `crystal` | `crystalLit` |
| 130 | 6 | +18 | 22 | 6 | 30 | `crystalDeep` | none |
| 190 | 7 | +22 | 14 | 6 | 36 | `crystalDeep` | none |
| 250 | 6 | +16 | 18 | 6 | 24 | `crystalDeep` | none |

**`crystalDeep` only on the prisms turned away from the camera** (directions with cos under 0, asserted; M4). The front
ones are `crystal` 0.55 with a `crystalLit` 0.65 tip: the lighter rim. The core (`glowNeon` 6 x 6 x 6, turned 30 and 30)
at +32. **Six shards** (2 x 4 x 2, `crystalLit`, tilted 25) on a circle of 14 at +36.5 and +38 (the no-stop window).
**HeartLight** (`lightMagenta`) at the core. **Pillar 3** from the centre prism's foot (+16) to a floor host and pool,
both in the model (minor 11). Seen: x 0.05 to 0.20 at +43.7 (rows 0.41 to 0.52) to +1 (0.02 to 0.43). **About 25
parts.**

### 7.3 Root Arch (isles at 218 ring 108 and 238 ring 114; ruling 5)

Model `RootArch` in Heroes (`Afloat`).

- **Each isle:** stepped voxel rounds, `rim` +41.167 to +42.667 (16 x 12, studded; top on the II/III line), `stoneDark`
  +38 to +41.167 (13 x 10), `cliff` +35 to +38 (10 x 8), `second` +33 to +35 (8 x 6). One grass patch. AnimalSpots
  `ArchLeft` and `ArchRight` at (2.5, 1).
- **The roots (M4):** six blocks 6 x 4 x 6, each a `root` body (0.53) under a **`rootRim` band 1.2 tall** (0.62, the
  lighter rim), studded, on a sagging curve from +37 (centre) at each end to +24.5 in the middle; end points 5 inside each
  isle's centre toward the other; 5.8 apart along the 39-stud span, so they touch (asserted). Yaws 0, 12, -8, 15, -14, 6.
- **ArchLight** (`lightMagenta`, range 22, 0.7) 2 under the lowest blocks at the middle.
- **The value step:** `root` 0.53 on `back3` 0.32 is 0.21; the rim band and the isles' `rim` tops are lighter.
- Seen: the isles at +17 (x 0.57 to 0.62 and 0.71 to 0.78, rows 0.33 to 0.42), +1 (0.21 to 0.33); the roots x 0.60 to
  0.74 (rows 0.37 to 0.48 at +17, 0.26 to 0.38 at +1). **About 34 parts.**

---

## 8. Isles, cubes and spots

### 8.1 The isle helper (B1)

`isles()`: tiers listed per isle `{ width, depth, height, colour }`, top down, **every one 6 or more across (asserted)**,
stepped voxel rounds with `Across`; one AnimalSpot; optional grass patches. Model `Isle_<n>` in Props (`Afloat`).

### 8.2 Small isles (3)

| isle | frame | top | tiers | seen |
|---|---|---|---|---|
| `Isle_1` | 164, ring 138 | +70 | 16 x 12 x 1.5 `rim`, 13 x 10 x 2.5 `stoneDark`, 10 x 8 x 2 `cliff`, 7 x 6 x 2 `second` (to +62) | +60 (x 0.19 to 0.26, rows 0.45 to 0.50) to +1 |
| `Isle_2` | 238, ring 142 | +56 | 10 x 8 x 1.5 `rim`, 8 x 6.5 x 2.5 `stoneDark`, 6 x 6 x 2 `cliff` (to +50) | +43.7 (x 0.72 to 0.78, rows 0.44 to 0.48) to +1 |
| `Isle_3` | 200, ring 150 | +102 | 14 x 10 x 1.5 `rim`, 11 x 8 x 2.5 `stoneDark`, 8 x 6 x 2 `cliff`, 6 x 6 x 2 `second` (to +94) | over the animal's head: +93 to +17 (x 0.46 to 0.50) |

Each carries one AnimalSpot (`Isle_1` at (2.5, 1), the others at the centre). **About 26 parts.**

### 8.3 Drifting cubes (10)

Studded cubes in **`rim` or `crystal` only** (minor 12: no 0.75 mass at level I), one model `DriftCubes` in Props
(`Afloat`), each **wholly inside a no-stop window (asserted from its eight corners)**:

| angle, ring | centre, size | colour |
|---|---|---|
| 188, 112 | +104, 3 | `crystal` |
| 216, 124 | +106, 3 | `rim` |
| 230, 140 | +110, 2.5 | `crystal` |
| 190, 112 | +80, 3 | `rim` |
| 214, 126 | +78, 2.5 | `crystal` |
| **222, 144** | +83, 3 | `rim` (minor 10: moved from ring 140; now 7 or more from the obelisk island's back edge) |
| 186, 116 | +36, 3 | `crystal` |
| 212, 128 | +40, 2.5 | `rim` |
| 162, 140 | +39, 2.5 | `crystal` |
| 234, 132 | +38, 2.5 | `rim` |

### 8.4 The floor

BiomeBuild's cap (`cap`, minor 8) with the `glowNeon` lip, and the two pools of pillars 2 and 3 (inside the heroes). The
v001 floor specks are dropped (seen only in the pass; the pools and the lip carry it).

### 8.5 Animal spots (9, minor 9)

`FootIsle`, `LandingIII`, `LandingII` (moved), `ObeliskIsland`, `ArchLeft`, `ArchRight`, `Isle_1`, `Isle_2`, `Isle_3`.
**No floor spots** (under every stop's dirt and outside the seen arc). Every pad is inside its top's outline (asserted).
None on the Summit (its top is never seen from a stop).

---

## 9. Flow

### 9.1 The three light pillars (Beams, ruling 2)

Each pillar is two Beams between two Attachments (`Top`, `Bottom`) in transparent hosts **inside its hero's model**
(minor 11), so a streamed-out host never drops a Beam alone:

| beam | Width0 / Width1 | Color | Transparency (top, bottom) | LightEmission | other |
|---|---|---|---|---|---|
| sleeve | 5 / 5 | `glow` | 0.55, 0.80 | 1 | FaceCamera, LightInfluence 0, Segments 1, no texture |
| core | 1.2 / 1.2 | `beamCore` (236, 220, 255) | 0.15, 0.50 | 1 | as above |

Pillars: **B** (the lead, +81.833 to +42.167), **2** (Obelisk Row, +71.5 to -0.1), **3** (the Heart, +16.5 to -0.1).
**6 Beams.** The dirt cuts a Beam cleanly (depth-tested against GroundFill). A FaceCamera Beam thins when seen from
above (the pass): a `glowNeon` pool 6 x 6 x 0.2 (`CutOK`) at each pillar's foot carries it there (B on the II/III
landing, 2 and 3 on the floor). Motes drift down each pillar from 1.3 under its top.

### 9.2 Two falls of slow star dust

Emitters only: fall A at (164, ring 150), fall B at (232, ring 152), hosts at +118, +78 and +38.

### 9.3 Two root chains (minor 6, M1)

Hung (Floating, `Afloat`): `Chain_189` at (189, ring 150), `Chain_217` at (217, ring 140). Each: a strand 1 x 1
(`root`) +116 to +120, then three blocks 6 x 6 **stacked with no gap** from +116 down to **+106** (each 10/3 tall:
`root`, `rootRim`, `root`; yaw 0, 20, 0). No tuft. At +100: A x 0.406 to 0.422, B x 0.585 to 0.602, rows 0.41 to 0.48
(the horizon 0.509: they hang clear). **8 parts.**

---

## 10. The ceiling (Floating; ruling 4, minor 7, M2)

- **The rind:** `Art.band(model, cfg, "Rind", 66, 76, L.ceiling, 0.6, look(rindDust), spec)` with `spec(i)` "full" for
  sides 195 to 255 (side index 13 to 17) and "skip" elsewhere: **5 sides, 15 parts** (a box and two corner triangles
  each), +119.4 to +120. It covers angles 187.5 to 262.5: right of the animal only, so the dark band over the Summit
  stays clear (B2), and it never crosses the elevator notch (north) or the landing (0).
- **Two warm holes:** `warmNeon` stepped rounds 4 across, 0.3 under the rind, at (241, ring 71) and (245.5, ring 70.5).
  At +100: rows 0.31 to 0.33, x 0.73 to 0.80 (outside rows 0.33 to 0.51).
- **Star cubes (M2):** 34 `paleNeon` cubes 1.5, 2, 2.5 and 3 across hung with their tops at +119.7 (so +116.7 and up:
  over `hangThin`), random yaw, over **rings 68 to 110** at angles 150 to 250 (where the level I frames see the ceiling,
  rows 0.30 to 0.40 at +100): their vertical faces face the camera. Seeded (`seed` + 5000); none in the rind's span;
  3 or more apart.
- **Star tiles:** 22 `paleNeon` tiles 3 x 3 and 4 x 4, 0.3 thick, under the ceiling over rings 112 to 156 (rows 0.40 to
  0.43 at +100). None within `keepOut` 4 plus their half of a chain's anchor.
- **Count:** rind 15, holes 4, cubes 34, tiles 22: **75 parts** (v001: about 176).

---

## 11. The fall view and the pass

**The fall (shovel +80, the dirt at +17):** as v001: the spiral down the middle (flight II, the II/III landing with the
warm lantern under it, the treads and the newel to the dirt), pillar B between the landings, the Heart and pillar 3 on
the left, the Root Arch on the right, the obelisk island at the top right with pillar 2.

**The pass (shovel +95, no dirt):** a spiral staircase down to a violet floor: the slabs' studded tops, both landings
with their grass patches, the pool at pillar B's foot, the treads round the newel, the Foot Isle; the floor's `cap` top
and glowing lip; the pools under pillars 2 and 3; the Heart, the Root Arch, the obelisk island.

---

## 12. The stop frames (between the lead and the animal, and right of it)

| stop | between the lead and the animal (x 0.38 to 0.446) | right of the animal |
|---|---|---|
| **+100** | chain A (0.41); slab 450 (0.38 to 0.46); `back1` | chain B (0.59 to 0.60); the obelisks and blocks (0.61 to 0.70, rows 0.41 to 0.51); dust fall B; the tower's spire on the nebula (0.75 to 0.80); cubes at 0.58 and 0.68; the rind overhead |
| +93, +86.3 | as +100 | as +100, the obelisks from rows 0.39 and 0.35 |
| **+75.3** | the cube at 0.42 | the obelisks (0.29 to 0.45) on the island's top; the nebula; the tower |
| **+60** | the cube at 0.40; isle 3 over the animal's head (0.46 to 0.50, rows 0.32 to 0.37) | the obelisk island (0.35 to 0.46) and obelisks (0.20 to 0.37); cubes at 0.57 and 0.62; the tower |
| **+43.7** | isle 3 (rows 0.25 to 0.30) | the obelisk island (0.25 to 0.38), isle 2 (0.72 to 0.78, rows 0.44 to 0.48), the tower |
| **+32.7** | the cube at 0.39 | the Root Arch isles' tops (0.44 to 0.51), the obelisk island, isle 2 |
| **+17** | the cube at 0.39 | the Root Arch (isles rows 0.33 to 0.42, roots 0.37 to 0.48), the obelisk island (0.09 to 0.25), the tower |
| +1 | the cube at 0.39 | the Root Arch (rows 0.21 to 0.38), the tower |

Left of the lead: the Heart (levels II and III), isle 1 (levels II and III), dust fall A, the Summit's east end (I).

---

## 13. Light per level (R5)

| light | where | level | colour | range, brightness |
|---|---|---|---|---|
| SummitLight | the moon lantern's pane (**ring 76.2**, +115.7) | I | `lightMoon` | 18, 0.6 |
| PillarLight | the I/II landing's underside on the axis (ring 88, +80.83) | II | `lightViolet` | 28, 0.9 |
| LanternLight | the warm lantern's pane (ring 71.1, +35.3) | III | **`lightWarm`** | 22, 1.0 |
| ObeliskLight | the obelisk island (ring 118, +88) | I, II | `lightViolet` | 24, 0.8 |
| HeartLight | the Heart's core (ring 118, +32) | III | `lightMagenta` | 26, 1.0 |
| ArchLight | under the roots (about ring 109, +20.5) | III | `lightMagenta` | 22, 0.7 |

**6 plus the landing's: 7 of 12.** Every bulb 64.2 or more from the axis (asserted; the nearest 71.1). SummitLight is
dimmer and shorter than in v001 (26, 0.8): the rim must not tip into bloom.

## 14. Level marks

The sky's seams on ring 160; both landings' tops (+42.667, +85.333); the obelisk island's top (+85.333); the Root Arch
isles' tops (+42.667); the floor's lip (the pass); pillar B ending on the landings; the change of form per level (III
treads, II slabs and prisms, I the isle). `nextMarker.neon[10] = { "glowPart", 1 }`.

## 15. The kit

No kit folder: the pieces are code helpers in `Biome10.luau`: `round()` (with `Across`), `outline()`, `inRound()`,
`meetsRound()`, `crosses()`, `tiers()` (asserted), `radial()` (treads and slabs), `prism()` (axis-angle tilt, optional
tip), `lantern()` (stand or finial, posts, pane, cap, chain), `pillar()` (two Beams), `pool()`, `tufts()` (flat
patches), `spotOn()`, `afloat()`, `lamp()`, `emit()`, `host()`.

## 16. The backdrop (the sky on ring 160)

BiomeBuild's bands: `back1` 104/3 (level I), `back2` 128/3 (level II), `back3` 68/3 (+20 to +42.667), `back4` 19.6
(+0.4 to +20) = 119.6 (ruling 6). The paint (Props, one model `Sky_<side>` per side, `LF_AllowFloat`, `LF_AllowBury`,
wall-mounted) on sides 150 to 240. Depths: stars 0.15 < nebula 0.2 / 0.3 / 0.4 < far isles 0.35 (their rims 0.45) < the
tower 0.5 (its rim and windows 0.6): a star under anything is hidden.

- **Stars (M2):** 14 per side, seeded per side (`seed` + side), half of them on level I's band (+85.333 to +119.5):
  **2 x 2 and 3 x 3 squares and 5 x 1.5 crosses (20%); no 1 x 1.** 2 studs on ring 160 is about 9 px at 1080p.
- **Far isles (12):** `{ side, along, top, width }`: a `rim` line 0.6 tall on top, then three `second` steps (the full
  width 1.4 tall, 0.7 of it 2 tall, 0.4 of it 1.5 tall), 8 to 20 wide.
- **The nebula (6 blobs on sides 210, 225, 240):** three stepped rounds per blob (`nebula`, `nebulaLit` at 0.65 of the
  size, `nebulaGlow` at 0.3), at +60 to +116.
- **The far tower** (side 240, along -2): `second` body 8 wide +38 to +96, crown 12 wide to +104, spire 4 wide to +116
  and 2 wide to +118; a `rim` line on the crown and a 1-wide `rim` strip down the body's left edge; four windows
  1.5 x 2: `warmNeon` at +52 and +76, `oreNeon` at +66 and +90.
- **Count:** about 224 parts (stars about 118, far isles 48, nebula 48, tower 10).

## 17. Particles (22 emitters)

| set | count | host | spec |
|---|---|---|---|
| pillar motes | 3 | 1.3 under the top of pillars B, 2, 3 | sparkle, Bottom, spread 10, speed 1 to 2, lifetime 6 to 8 |
| star-dust falls | 6 | falls A and B at +118, +78, +38 | sparkle, Bottom, spread 15, speed 2 to 3, lifetime 12 to 14 |
| obelisk specks | 3 | in front of each obelisk's top speck | sparkle, Front, spread 60, speed 0, lifetime 1 to 2 |
| heart sparkles | 2 | the Heart's axis at +30 and +44 | sparkle, Front, spread 180 (rise check: ends at +45.1) |
| sky twinkles | 4 | ring 157 at (165, +104), (212, +110), (228, +64), (196, +30) | sparkle, Front, spread 180, speed 0 |
| ceiling motes | 2 | (176, ring 100) and (222, ring 120) at +119 | smoke, Bottom, spread 60 |
| glints | 2 | 0.6 in front of the moon lantern's and the warm lantern's panes | sparkle, Front, spread 60 (`glint`, `glintWarm`) |

## 18. The ambience preset ("VoidIsles")

Unchanged from v001: ClockTime 12, GeographicLatitude 23.5, GlobalShadows false; Brightness 0.5; Ambient =
OutdoorAmbient (190, 178, 230); ColorShift_Top (200, 186, 255); ColorShift_Bottom (130, 70, 170);
EnvironmentDiffuseScale, EnvironmentSpecularScale, ExposureCompensation 0; Atmosphere Density 0.1, Offset 0, Color
(150, 120, 210), Decay (70, 40, 120), Glare 0, Haze 0.05; grade Contrast 0.15, Saturation 0.2, TintColor (240, 232,
255); Bloom Intensity 0.8, Size 24, Threshold 1.3. In `research/phase3/impl/b10_ambience.luau`, spliced into
`gen/BiomeAmbience.luau` (order[11] = "VoidIsles").

## 19. Streaming

Atomic: `TumbledownSteps`, `ObeliskRow`, `AmethystHeart`. Every pillar's two hosts sit in the same model (9.1).

## 20. The budget (counted from the config)

| part of the biome | parts |
|---|---|
| shell (BiomeBuild): slab, trim, floor cap and lip, four bands, plates, landing, markers | about 420 |
| the lead (6.5) | 134 |
| heroes: Obelisk Row 59, the Heart 25, the Root Arch 34 | 118 |
| isles 26, cubes 10 | 36 |
| the sky's paint (16) | about 224 |
| the ceiling (10) 75, root chains 8 | 83 |
| air hosts 12, spots 9, light bulbs 6 | 27 |
| **total** | **about 1,040** |

About 1,100 instances with the 22 emitters, 7 lights, 6 Beams and 6 attachments: under the brief's 2,000. Lights 7,
emitters 22, Beams 6, AnimalSpots 9.

---

## 21. Config and splices (done)

### 21.1 `gen/ConfigB10.luau`

Keys in ConfigB09's order: identity; the shell (`capTop` "cap"); `drop`; limits (`hangFloor`, `hangThin`, `clear`,
`apart` 4, `smokeClear`, `bulbClear`, `pitClear` 64.5, `assertCut`, `windows`); `colors`; `atomic`; `heroesOnly`;
`limits`; `round`; `tuft`; `spot`; `moonLantern`; `warmLantern`; `lead` (`foot`, `newel`, `treads`, `slab`,
`slabLooks`, `slabs`, `prisms`, `landings`, `summit` with `lowest`, `hangers`, `loose`; `pillar`; `lights`);
`obelisks`; `heart`; `rootArch`; `isles`; `cubes`; `sky`; `ceiling`; `chains`; `pools`; `beams`; `texture`; `host`;
`effects`; `particles`.

### 21.2 The splices (made 2026-12-11, backups in `art/world/versions/`)

1. **`gen/WorldConfig.luau`:** `[10] = { "glowPart", 1 }` in `Shared.nextMarker.neon` and its comment;
   `Config.BuiltBiomes = 10`; the BIOME 10 banner and `Config.B10 = require(script.Parent.ConfigB10)` after `Config.B09`.
2. **`gen/Dev.luau` `MODULES` and `gen/_load.luau`'s list:** `ConfigB10` after `ConfigB09`, `Biome10` after `Biome09`.
   `Dev.actions.biome(10)` finds `Biome10` by `string.format("Biome%02d", index)`.
3. **`gen/BiomeAmbience.luau`:** "VoidIsles" appended to `Ambience.order`; the preset after CheddarMoon.
4. **Nothing else:** no BiomeBuild, SharedBuild, DropShots, FloorEdges or BiomeReveal edit (BiomeReveal reads
   `cfg.B10.lead.angle`). ConfigB09 and Biome09 untouched.

## 22. The generator (`gen/Biome10.luau`)

`B10.build(cfg)`: the shell and the landing (BiomeBuild); Heroes (`TumbledownSteps`, `ObeliskRow`, `AmethystHeart`,
`RootArch`); unless `heroesOnly`: Props (`Isle_1` to `Isle_3`, `DriftCubes`, `Sky_<side>`), Floating (`Rind`,
`CeilingStars`, `Chain_189`, `Chain_217`), Flow (`Air`: dust, twinkle and haze hosts); then the bulbs' flags, the light
and emitter asserts, **the cut and hung assert**, `Biome.markers`. `B10.cutRisks(root, cfg, opts)`: B9's, reading
`cfg.B10`, over Heroes, Props, Flow, Lights and Floating, with the `Foliage` and `Afloat` exemptions from the edge rule
only. `B10.clearances(root, cfg)`: the dev report of 3.7.

## 23. Checks and acceptance

0. **Done on paper (stage 2):** every config value against every assert in `Biome10.luau` (`cfgcheck.py`: tops, spots,
   patches, the warm lantern's chain, the hangers' tiers, the moon lantern on the rim, the obelisk bases, the root
   spacing; `prismcheck.py`: the level II prisms against every slab and tread; `v2check.py`: hangers and loose slabs
   against the spiral). A rough block and bracket balance of the new Luau files.
1. `Dev.load()`, then **`Dev.run("shared")`** (the bottom cap under biome 10, DepthPlates 20, the marker in biome 9),
   then `Dev.run("biome", 10)` with no assert.
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 prop overlaps, markers, **9 AnimalSpots**, the audit;
   biomes 1 to 9 unchanged.
3. `budgetReport`: lights 7, emitters 22, Beams 6. 4. `B10.cutRisks(root, cfg)` (with the edge rule) read, and
   `B10.clearances` read. 5. FloorEdges "B10: L1 clear; L2 clear; L3 clear".
6. The Neon swatch row (5.4) and one pillar's Beams, then a +100 and a +17 capture compared with V.0.
7. Captures at the nine stops, the fall and the pass; the evidence names the floor and the crust colours as fixed.

## 24. What changed against the bible

1. **The main wall:** none; open void and the sky on ring 160.
2. **The lead:** one spiral, one form per level (built stair, floating flight, the Summit), from the Foot Isle
   (+3 to +10.667) to the Summit Isle (+105 to +113.5) and three loose slabs to +118.
3. **Obelisk Row:** on an island at the I/II line; tips +108, +111, +114; blocks above them.
4. **The Amethyst Heart:** as the bible; its shards stand still.
5. **The Root Arch:** sags between two isles on the II/III line; six blocks with a lighter band.
6. **Flow:** three light pillars as Beams; two dust falls as emitters; two root chains from the ceiling.
7. **The kit** is code helpers; the dark arch and the pebble trail are dropped.
8. **The backdrop** has a fourth band; one far tower at 240.
9. **The bible's magenta lantern** is a warm lantern (level III's light); magenta comes from the Heart's and the arch's
   lights.
10. **AnimalSpots:** 9.

## 25. What I am least sure of

1. **The moon-dust crust.** At 0.74 it is the brightest mass at level I after the rim, and 21% of the +100 frame. The
   dark band keeps it off the Summit, but the eye may still go up. If Max takes moon dust for biome 9, compare one +100
   capture with each crust before the council.
2. **The Beams:** FaceCamera at 5 wide may be too faint on `back2` or too strong with LightEmission 1.
3. **The value model** is linear and ignores the grade and bloom.
4. **The star cubes:** 34 white cubes over rings 68 to 110 are the dark band's only marks. If they read as clutter over
   the Summit, thin them toward ring 110.
5. **Not run:** no Luau compiler here. New code most likely to need a fix on the first run: the Beams and attachments,
   `Art.band` with a spec function, the prisms' axis-angle tilt, the round outline arithmetic, strict-mode types.

## 26. Open questions

1. **Biome 10's soil:** propose Slate (84, 70, 120) to Max through the game-code chat (B2 fix 1)? The V table holds for
   both floors; Slate lowers the floor 0.06 and turns it violet.
2. **The captures' floor:** may `DropShots.scene` call `FloorLooks.soil(index, digBase)` (biome 9 needs it too)?
3. **Biome 9's moon dust:** tell Max that a near-white biome 9 soil costs biome 10's level I some of its step (B2 fix 3).

---

## 27. The critique of v001, item by item

| item | what it said | the fix in v002 and the code |
|---|---|---|
| **B1.1** tufts | 3 x 3 x 2 tufts on tops inside stop ranges; one in `Floating` | Flat 0.6-tall patches, `CutOK` and `Foliage`, each inside its top (asserted, `tufts()`); none on a chain (3.2, 9.3) |
| **B1.2** `round()` | no `Across` on the boxes | `round()` sets `Across = min(w, h)` on every box; `tiers()` asserts 6 or more across for any tier that crosses a stop range |
| **B1.3** `isle()` | ratios fall under 6 | Every isle tier listed in the config, 6 or more across, asserted in `isles()` and `tiers()` (8.2) |
| **B1.4** paint | specks and rims not `CutOK` | Specks, collars, corner strips, pools and patches `CutOK`; the newel's bands removed |
| **B1** result | the first build asserts | `assertCut` true and the config checked against the cut rule part by part (3.2, 23.0); expected `cutRisks` empty |
| **B2.1** the floor | brown 0.41, not 0.29 | V plans with both: brown 0.41 and the proposed Slate 0.35 (V, V.0, question 1) |
| **B2.2** the crust | 0.41 today, 0.74 with moon dust | V.0 holds both; level I planned for 0.74 |
| **B2.3** rows 0.33 to 0.51 | only the rim and the pane at 0.7 or more; a dark band under the crust | Level I slabs, loose slabs and cubes `rim` or `crystal` (0.55); no pillar A; drips `crystal`; the rind right of the animal only; the dark band rows 0.30 to 0.365 at +100; stars as point exceptions; the crust's own edge at row 0.341 named (V) |
| **B2.4** the evidence | name the floor and crust | 23.7; question 2 asks for `FloorLooks.soil` in DropShots |
| **M1** the Summit on the horizon | lift its underside to +105 | Tiers +105 to +113.5 (asserted `lowest`); drips to +103 with void between; chains end at +106; the void shows under the tip at +100 (gap 0.033) and +93 (0.091) (6.4) |
| **M2** stars too small | no 1 x 1 | Sky: 2 x 2, 3 x 3, crosses. Ceiling: 34 hanging cubes 1.5 to 3 over rings 68 to 110, 22 tiles 3 and 4 further out (10, 16) |
| **M3** II and III alike | distinct silhouettes and light | III: solid `stoneShade` treads stacked into a `stone` newel, the warm lantern (`lightWarm`). II: `stone` slabs with `crystal` undersides, hung prisms, the cool pillar (`lightViolet`). I: `rim` slabs and the isle. A value step per level in the slab colour: 0.62, 0.75, 0.55 (6) |
| **M4** secondary heroes | 0.2 off the backdrop and a lighter rim | Obelisk shafts `stoneDark` 0.47 with 1.5-wide strips; the Heart's `crystalDeep` only on the back (asserted), `crystalLit` tips in front; roots 0.53 with `rootRim` (V.0, 7) |
| minor 1 | crust and starfield rows | 1.4: crust 0.33 to 0.34 in the middle, 0.27 to 0.31 at the sides; seam 0.42 to 0.43 |
| minor 2 | SummitLight's ring | ring 76.2 (6.4, 13) |
| minor 3 | clashes in the lead | the treads run into the newel by design (ruling 3); hangers have in values and asserts against the tiers and the slabs; the warm lantern's clash with tread 30, missed by the critique, fixed (6.2) |
| minor 4 | caps against blocks | the cap is the tip's top 2 studs; blocks end at +117.5 (7.1) |
| minor 5 | the lantern helper and `GLOWING` | a new `lantern()` for the standing and the hung lantern; `GLOWING` lists all four Neon keys |
| minor 6 | chain heights | blocks stacked with no gap from +116 to +106; the strand over +116 (9.3) |
| minor 7 | the rind | `Art.band` with a spec function, sides 195 to 255 only, 15 parts (10) |
| minor 8 | the floor's colour | `capTop` "cap" (5.2) |
| minor 9 | spots | `LandingII` moved to (-12, -7), asserted clear of slabs; floor spots dropped; 9 spots (8.5) |
| minor 10 | the cube by the obelisk island | moved to ring 144; the box test is now the `B10.clearances` report, `propOverlaps` the gate (3.7, 8.3) |
| minor 11 | the Beams | the pools carry them in the pass; every pillar's hosts inside its hero's model (9.1) |
| minor 12 | level I clutter, Neon hue | cubes `rim` or `crystal`; `oreNeon` named violet; magenta only from the lights (5.4, 8.3) |
| question 1 | `Afloat` and rule 1 | ruling 1 written in 0.1 |
| question 2 | Beams | kept (ruling 2), 6 not 8 |
| question 3 | the newel | kept (ruling 3), the treads run into it |
| question 4 | the rind | kept on the seen sides (ruling 4) |
| question 5 | the Root Arch | kept with `root` 0.53 (0.21 over `back3`) and `rootRim` (ruling 5) |
| question 6 | the fourth band | accepted (ruling 6) |
| biome 9's lessons | no flat paint at one size; no mid-ground within 0.2; the top level alone | V (failures 1 to 3) and V.2 |
