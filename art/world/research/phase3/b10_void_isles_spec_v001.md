# Biome 10, Void Isles: build spec v001

- **Date:** 2026-12-11. First version, written for the critic. Stage 1 only: no code. The code (`gen/ConfigB10.luau`,
  `gen/Biome10.luau`, snippets `research/phase3/impl/b10_*.luau`) follows v002.
- **Designed for:** the game's stop pose (`DropShots.stopPose`, tilt 15, side 5, the 4-stud stand-in) at the final stops
  **level I +100 to +86.3, level II +75.3 to +43.7, level III +32.7 to +1**, the fall (shovel +80 before a +17 stop) and
  the pass (shovel +95, no dirt).
- **Templates:** biome 8 (one floor and the sky on ring 160, `Afloat`, `cutRisks`, `emit()` with the rise check,
  `lamp()` with `bulbClear`, `spot()`), biome 9 (`round()`, `lantern()`, `within()`, `snap()`, the config layout).
- **Numbers:** "calculated" means my scripts in `C:\Users\Bruh\AppData\Local\Temp\claude\s\656888746223\scratchpad\b10\`
  (`geo.py` is biome 9's copy of `stopPose`; `frames.py`, `lead.py`, `heroes.py` the boxes per stop; `raster.py` a
  per-pixel first hit per stop over the lead, the heroes as boxes, the ceiling, crust, rind, sky bands, dirt and
  stand-in; `fall.py`; `vals2.py` the colours). Nothing is measured in Studio. Rows from the top, x from the left,
  desktop 16:9 unless named.

---

## V. The value plan per level (first, brief v5 point 6)

Rendered Oklab L of a vertical face under the preset of section 18 (Ambient (190, 178, 230), Brightness 0.5, the b04
critic's linear model; expect the screen about 0.03 lower). A face that points down adds the violet bounce
(`ColorShift_Bottom`): 0.02 to 0.03 higher. A lit top adds 0.05 to 0.12. Fixed: the game's dirt (`digBase`, a lit top)
about **0.29**; the crust over level I (Cheddar Moon's dirt, seen from below) about **0.48**.

| level | darkest (what is behind) | lightest | the one focal piece | its step |
|---|---|---|---|---|
| **I** | the sky behind the isle's lower half (`back1` **0.14**); the starfield ceiling behind its upper half (`ceiling` = back2, **0.24** from below) | the Summit Isle's moonstone rim (`stone` **0.75**, its undersides 0.78), the moon lantern's white Neon pane | **the Summit Isle**: a pale floating island seen from below, its stepped underside darkening to a violet tip, amethysts and roots hanging from it, a moon lantern and three loose slabs on top. x **0.06 to 0.40**, rows 0.33 to 0.51 at +100: a third of the frame's width | **0.51 to 0.61** |
| **II** | the sky `back2` **0.22** (`back1` 0.14 above the I/II seam) | the stone slabs 0.75; the light pillar's pale core | **the floating flight**: seven pale slabs spiralling round a violet light pillar, the I/II landing over them. x **0.25 to 0.46**, rows 0.27 to 0.51 at +60 | **0.53** |
| **III** | `back3` **0.32**, the dirt 0.29 | the stone 0.75; the magenta lantern (`oreNeon`) | **the stone stair**: five slabs round a moonstone newel, the II/III landing with the magenta lantern hung under it. x **0.25 to 0.46**, rows 0.27 to 0.51 at +17 | **0.43** |

- **Held in between (never above 0.65 except Neon):** the isles' rims `rim` 0.59 (a step under the lead's stone); their
  bodies `stoneDark` 0.47, `cliff` 0.32, tips `second` 0.26; the Heart's crystals 0.39, 0.55, 0.65; the obelisks
  `cliff` 0.32 with `obeliskEdge` 0.56 corner strips; the rind 0.44; the nebula 0.38 to 0.55; the root blocks 0.37; the
  far tower `second` 0.26 with a `rim` line.
- **The inverted treatment (the vault's "Void" lesson):** dark bodies, light rims. Every floating body has its lightest
  tier on top, so the top edge of its silhouette stands light on the dark sky, and it darkens downward to a violet tip.
- **Biome 9's three failures, answered:**
  1. *Flat, compressed value:* the sky runs 0.14 to 0.38, the lead is 0.75, the mid-ground stays at 0.65 or under. The
     lead's step is 0.43 to 0.61 at every level (biome 9: 0.47 with the mid-ground at 0.72 to 0.78).
  2. *Stickers at one size:* no painted detail on any body. Detail is form: stepped tiers, hung crystals, tilted slabs,
     studded tops. Paint lives only on the sky (ring 160) and the ceiling, at mixed sizes (stars 1, 2 and 3; far isles
     8 to 20 wide; the tower 8 to 12).
  3. *Weak top-level stops:* the Summit Isle is a third of the width at +100, light on dark, its silhouette whole inside
     rows 0.33 to 0.51, with its east end at x 0.06, not at the frame edge.
- **Shares of each frame (calculated, `raster.py`; under the HUD line and left of the HUD fifth):**

| stop | +100 | +93 | +86.3 | +75.3 | +60 | +43.7 | +32.7 | +17 | +1 |
|---|---|---|---|---|---|---|---|---|---|
| sky (ring 160) | 5.2% | 8.8% | 12.3% | 17.4% | 24.3% | 29.4% | 28.8% | 27.8% | 26.9% |
| starfield ceiling | 6.7% | 8.9% | 10.6% | 10.5% | 8.3% | 2.8% | 0.8% | 0 | 0 |
| rind | 3.8% | 5.2% | 5.4% | 2.7% | 0 | 0 | 0 | 0 | 0 |
| crust | 21.1% | 12.6% | 5.7% | 0 | 0 | 0 | 0 | 0 | 0 |
| the lead | 4.9% | 6.0% | 7.1% | 9.6% | 7.4% | 6.2% | 6.2% | 6.0% | 7.9% |

  The dirt is 53.8% and the stand-in 4.0% of every frame.
- **Temperature by level:** I warm (the crust, the rind's gold holes) against the cool white moon lantern; II cool
  violet (the pillar, PillarLight); III magenta (the lantern, LanternLight, HeartLight, ArchLight).

### V.1 The focal piece at each scored stop (calculated)

Stand-in: x 0.446 to 0.565 from the dirt up to row 0.372. HUD: rows under 0.12, x over 0.8. The lead's column is x
**0.25 to 0.46** at every stop; the tips of three slabs that point west (+48, +53.33, +106.67) pass 0.014 behind the
animal's left edge.

| stop | focal piece | x | rows | behind it |
|---|---|---|---|---|
| **+100** | **the Summit Isle**; its moon lantern (x 0.17 to 0.20, rows 0.33 to 0.40); loose slabs T3, T2, T1 (x 0.25 to 0.40, rows 0.34 to 0.41); flight I's top slabs and pillar A under the isle's west end (x 0.27 to 0.46, rows 0.46 to 0.51) | **0.06 to 0.46** | 0.33 to 0.51 | the starfield (rows 0.33 to 0.46), the sky `back1` (0.46 to 0.51) |
| **+93** | as +100: the isle rows 0.30 to 0.46, the lantern 0.26 to 0.33, the loose slabs 0.27 to 0.35, flight I 0.41 to 0.51 | 0.06 to 0.46 | 0.26 to 0.51 | as +100 |
| +86.3 | the isle 0.22 to 0.41, flight I 0.35 to 0.51, pillar A 0.36 to 0.51 | 0.06 to 0.46 | 0.19 to 0.51 | as +100 |
| **+75.3** | the isle 0.12 to 0.33, flight I 0.26 to 0.43, the I/II landing 0.42 to 0.48, pillar A 0.28 to 0.44 | 0.06 to 0.46 | 0.12 to 0.51 | `back1`; `back2` under row 0.47 |
| **+60** | **the floating flight** (flight II rows 0.35 to 0.51), the I/II landing (0.27 to 0.39), flight I (0.14 to 0.31), pillar A (0.17 to 0.33) and B (0.36 to 0.51); the isle's underside at the HUD line (0.12 to 0.23) | 0.25 to 0.46 | 0.12 to 0.51 | `back2` under row 0.39, `back1` above |
| **+43.7** | flight II (0.21 to 0.51), the I/II landing (0.11 to 0.30), pillar B (0.24 to 0.51) | 0.25 to 0.46 | 0.12 to 0.51 | `back2` under row 0.31 |
| **+32.7** | flight II (0.12 to 0.44), the II/III landing (0.42 to 0.48), pillar B (0.16 to 0.44) | 0.25 to 0.46 | 0.12 to 0.51 | `back2`; `back3` under row 0.47 |
| **+17** | **the stone stair**: the II/III landing (0.27 to 0.39), the lantern (x 0.35 to 0.38, rows 0.33 to 0.38), flight III (0.34 to 0.51), the newel (0.35 to 0.51); flight II above (0.12 to 0.34) | 0.25 to 0.46 | 0.12 to 0.51 | `back3` (0.39 to 0.50), `back2` above |
| **+1** | the II/III landing (0.11 to 0.30), the lantern (0.19 to 0.26), flight III (0.19 to 0.44), the newel (0.23 to 0.48), the Foot Isle (x 0.26 to 0.43, rows 0.43 to 0.50) | 0.25 to 0.46 | 0.12 to 0.50 | `back3`; `back4` under row 0.43 |

- **10-stud animal** (its own pose; stand-in x 0.436 to 0.587 up to row 0.298): at +100 the Summit is x 0.22 to 0.46 (a
  sliver behind the animal's left edge), the obelisks 0.65 to 0.78, the Heart 0.19 to 0.31; the far tower moves to x
  0.82 to 0.88, under the HUD fifth.
- **Phone** (844 x 390; stand-in 0.455 to 0.553): the Summit x 0.14 to 0.42, the lead's column 0.27 to 0.48 (0.025
  behind the animal), the obelisks 0.58 to 0.67, the Heart 0.12 to 0.26, the Root Arch isles 0.55 to 0.60 and 0.67 to
  0.73, the tower 0.71 to 0.74.

### V.2 Level I says "Void Isles" on its own

At **+100** the biome owns rows 0.33 to 0.51; the crust takes 0.12 to about 0.27 overhead, framed left and right by the
rind. Left to right: **a pale moonstone island floating in a dark, starry violet void** (x 0.06 to 0.40): a bright
rim, a stepped underside darkening to a violet tip, amethyst crystals and root blocks hanging from it, a moon lantern
with a white pane on top, and three loose slabs tumbling off its front edge into the air. Then the spiral's top slabs
and the violet light pillar under the isle's west end (x 0.35 to 0.46); a hanging chain of root blocks (0.41 to 0.42);
the animal; a second root chain (0.58 to 0.60); **three dark obelisks** with magenta specks and diamond blocks floating
over their tips (0.61 to 0.70); a fall of star dust (0.70); the far tower's spire on the violet nebula (0.75 to 0.80).
Overhead: **the cheese moon's dusty rind with warm gold round holes**, then the starfield ceiling. Calculated shares at
+100: crust 21.1%, dirt 53.8%, starfield 6.7%, sky 5.2%, the Summit Isle 4.2%, rind 3.8%, stand-in 4.0%. Floating
islands, stars, a violet void and the moon above: nothing from levels II and III is needed.

---

## 0. Decisions on one screen

1. **The floating main wall, with BiomeBuild's shell unchanged:** one floor (+0.4, rings 64 to 160) and the sky as the
   backdrop on ring 160, four bands. **There is no wall at ring 128.** At ring 128 the player sees open void with
   islands floating in it, and the painted sky 32 studs further out. The dirt reaches ring 160 at every level. Biome 8
   was built this way; no BiomeBuild edit.
2. **Almost everything floats** and carries `Afloat` (rule 2 skipped; the cut rule holds): the lead, the heroes, the
   isles, the cubes, the root chains.
3. **The lead, the Tumbledown Steps** (frame 180, ring 88): one spiral of pale moonstone slabs (18 x 12 x 4; +30
   degrees and 5.333 up per slab) from the Foot Isle (+3 to +10.667) to the Summit Isle (+101 to +112), then three
   loose slabs over it to +118, stopping in mid-air. One section per level: **III** a stone stair round a moonstone
   newel, with a magenta lantern; **II** a floating flight round a violet light pillar; **I** the Summit Isle.
   Landings (stepped rounds, r 20) on both level lines.
4. **Three heroes:** the **Obelisk Row** (226, ring 124; island top +85.333, tips +108, +111, +114), the **Amethyst
   Heart** (154, ring 118, +14 to +56), the **Root Arch** (isles at 218 and 238 with tops on +42.667, roots sagging to
   +24).
5. **The light pillars are Beams, not parts** (8: a sleeve and a core each for the lead's two segments, the obelisk
   island and the Heart). The dirt cuts them like any part.
6. **Ceiling:** the cheese moon's underside: a dusty rind ring (rings 66 to 76, tongues to 92) with 8 warm gold Neon
   holes, then a starfield (about 100 white Neon specks) on `back2`.
7. **Sky (ring 160):** `back1`, `back2`, `back3`, `back4` from the top; stars of three sizes, far isle silhouettes, a
   violet nebula on the right (sides 210 to 240), the far tower at 240.
8. **Light:** 6 PointLights plus the landing's, **7 of 12**; **23 emitters** of 30; 8 Beams. **10 AnimalSpots** (none on
   the Summit).
9. **Budget (estimated from the part lists):** about **1,150 parts**, expect up to about 1,450. Atomic:
   `TumbledownSteps`, `ObeliskRow`, `AmethystHeart`.
10. **The last biome:** `BuiltBiomes = 10`; the bottom cap at -1296 has no cracks (`Palette[11]` is nil): the plain
    sealed floor until Phase 4's hatch. `nextMarker.neon[10] = { "glowPart", 1 }` (measured).

### 0.1 The rulings in force

R1 (rule 2 for horizontal edges only; 0.6 proud or less is paint), R2, R3 (`hangFloor` 101, `hangThin` 110), R4 (rule 1
windows +1.3 or under, +40.7 to +44, +83.3 to +86.6, +108 and up), R5 (12 lights, 30 emitters), b7 `Round` (the Heart's
prisms), b7 `Foliage` (grass tufts), b8 `Afloat` (every floating body). **One to confirm (question 1):** floating tops
inside stop ranges (the slabs, two small isles, the Foot Isle) under `Afloat`.

---

## 1. The band, the levels and the views

### 1.1 Numbers

Band top +128 (world -1168); ceiling +120 (-1176); line I/II +85.333 (-1210.667); line II/III +42.667 (-1253.333); band
bottom 0 (-1296, the bottom cap's top with `BuiltBiomes = 10`). Pit radius 64, 24 sides, back ring 160 (half side
21.06; 20.56 inside `wallMargin`).

### 1.2 Stops, the dirt and the floor edge

No stop falls in +32.667 to +43.667, +75.333 to +86.333 or +100 to +120: thin parts live only there. Every dressing
part has CanQuery off, so the dirt of every level reaches the backdrop on **ring 160**, a face from +0.4 to +120. The
gate: **"B10: L1 clear; L2 clear; L3 clear"** (the floor +0.4 is under the deepest stop).

**Tops are hidden.** The camera is 2 studs over the dirt, so a top shows only when it lies within 2 studs over a stop.
Every floating body is seen from its side and from below: **the undersides carry the design**. Tops count only in the
fall and the pass.

### 1.3 The camera

Angle to x on ring 120: 150 0.075, 160 0.19, 170 0.28, 180 0.355, 190 0.42, 200 0.485, 210 0.547, 220 0.61, 230 0.68,
240 0.76. The animal hides about 193 to 214; the HUD fifth starts about 244. The horizon (ring 160 at the stop height)
is row 0.509. The sky's seams straight ahead (row):

| stop | +85.333 | +42.667 | +20 |
|---|---|---|---|
| +75.3 | 0.47 | | |
| +60 | 0.39 | | |
| +43.7 | 0.31 | | |
| +32.7 | 0.26 | 0.47 | |
| +17 | 0.18 | 0.39 | 0.50 |
| +1 | (0.10, under the HUD) | 0.31 | 0.43 |

### 1.4 The slot per stop

At +100: the crust 0.12 to about 0.27, the rind round it, the starfield to row 0.46 in the middle, the sky 0.46 to
0.51 in the middle and from row 0.30 at the frame's sides. At +60: the sky from about row 0.13, the starfield above. At
level III the sky fills from the HUD line, `back3` under the II/III seam and `back4` under +20.

### 1.5 The fall and the pass

Section 11. The bottom cap is plain (no cracks, no next biome): nothing fixed to name but the crust.

---

## 2. The cross-section

| piece | rings | heights |
|---|---|---|
| the pit (dig cylinder) | 0 to 64 | all |
| the floor: BiomeBuild's cap, `back4`, a 2-stud `glowNeon` lip | 64 to 160 | +0.4 (seen in the fall and the pass only) |
| the lead (axis ring 88, slabs r 5 to 23) | 65.3 to 111 | +3 to +118 |
| the Summit Isle | 66 to 90 | +101 to +112 |
| Obelisk Row | 114 to 134 | +71 to +117.5 |
| Amethyst Heart | 104 to 132 | +14 to +56 |
| Root Arch | 100 to 122 | +24 to +42.667 |
| small isles | 133 to 155 | +50 to +102 |
| root chains | 137 to 153 | +102 to +120 |
| ceiling: the rind | 66 to 76 (tongues to 92) | +119.4 to +120 |
| ceiling: the starfield | 80 to 158 | +119.7 to +120 |
| the sky (BiomeBuild's backdrop) and its paint | 160 (paint 0.3 to 0.6 proud) | +0.4 to +120 |

**How the floating main wall works.** In every other biome the main wall is BiomeBuild's cliff on ring 128. Here the
terrace list is one floor, `{ floor = 0.4, inner = 64, outer = 160 }`: its cliff top would be under the band's bottom,
so BiomeBuild builds no cliff, and the backdrop bands run from the ceiling down to that floor on ring 160. What the
player sees at ring 128 is nothing: open void with islands between rings 64 and 160, and behind them the painted sky on
ring 160. The ground at each stop is the game's dirt, reaching out to the sky. The level reads through the sky's seams
and through the pieces whose tops or joints sit on the level lines (section 14). A ring of chunks at 128 was rejected:
it would read as a solid cliff (the bible: "no solid cliffs"), and every chunk would need rule 2 care.

---

## 3. Shape language and the rules

### 3.1 Against both neighbours

**Above, Cheddar Moon:** cream and yellow cheese, sky blue, round holes, a solid wall on ring 128. **Here:** a dark violet
void, pale moonstone, magenta and violet light, no wall. The tie is the ceiling: it is the moon's underside (the rind and
its warm holes), and the crust over level I is Cheddar Moon's dirt. **Below:** nothing; this is the last biome.

Shapes: flat-topped floating slabs, inverted stepped islands (wide pale top, narrow dark tip), tall square obelisks,
tilted crystal prisms, chunky root blocks. Studs on every stone top (studded Plastic). No balls, no cylinders (b09
ruling 6), nothing humanoid (the bible).

### 3.2 The cut rule and rule 1

1. Every dressing part has CanQuery off.
2. Inside the reach at stop heights (ring under 160), every part's horizontal slice is 6 or more across, or the part is
   a ball, wall-mounted (far side within 3 of ring 160) or `CutOK` (a strip 0.6 or less proud on a body).
3. **Thin parts only where no stop reaches:** +32.7 to +43.6 (the lantern and its chain, the Heart's shards, cubes), +75.4
   to +86.3 (cubes), +101 and up (the obelisk caps and blocks, the loose slabs, the pebbles, the moon lantern, the root
   chains' strands, cubes).
4. **Rule 1** (floor-standing tops at +1.3 or under, +40.7 to +44, +83.3 to +86.6, +108 and up): nothing stands on the
   floor but the floor specks (+0.6). Floating tops sit on the level lines where it costs nothing (both landings, the
   obelisk island, the Root Arch isles) and the obelisk tips at +108 and up. The rest are `Afloat` (question 1).

### 3.3 Rule 2 (no horizontal edge in +1.31 to +40.69, +44.01 to +83.29, +86.61 to +107.99, ring under 160)

Every body with an edge in these bands floats and carries `Afloat`: the slabs, the landings' undersides, the Summit's
tiers, the Foot Isle, the Heart, the Root Arch, the small isles. The newel's bands are 0.4 proud (paint, R1); its ends
are hidden in the Foot Isle and under the landing. The sky paint is on ring 160 (outside the rule).

### 3.4 Hung pieces (R3)

The Summit's hangers (lowest +101, 6 or more across under +110), the root chains (lowest +102). The Summit Isle itself
floats with its tip at +101.

### 3.5 Round parts

The Heart's prisms (tilted 22 to 40 degrees: no face within 20 of level, `Round`). The loose slabs, obelisk blocks,
pebbles and cubes are in no-stop windows and need no tag.

### 3.6 Floating bodies (`Afloat`)

`Afloat = true` on every part and on the model of: `TumbledownSteps`, `ObeliskRow`, `AmethystHeart`, `RootArch`, the
isles, the cubes, the root chains. `B10.cutRisks` skips rule 2 for them (`drop.afloat = true`) and runs the cut rule.
`LF_AllowFloat` on every floating model.

### 3.7 Rules for the builder (biome 7's first-build blockers)

1. **Pivots:** every model pivots at its lowest point (`Art.pivotBottom`), floating ones too.
2. **Overlaps:** hangers under the Summit are inside the lead's model. The root chains and every isle keep 4 studs from
   any other unit (the build asserts with a box test before it places them). The star draw skips a 4-stud circle round
   each chain anchor and each rind hole.
3. **Thin slices:** 3.2; `B10.cutRisks` empty is the gate.
4. **Colour keys:** every key in 5.2 and 5.3 exists; `look()` asserts by name.
5. **Emitters:** rising ones end 4 under the ceiling (`smokeClear`); `emit()`'s rise check on Top or spread over 90.
6. **Bulbs and the dig cylinder:** every bulb 64.2 or more from the axis (`bulbClear`); no part inside ring 64 (the
   slabs' pit corners reach ring 65.3, the Summit's front edge 66, the rind 66).
7. **Paint:** `draw()` inside each side's half width less `wallMargin`; `fitsSpan()` for every sky piece.

---

## 4. The places and the angle plan

| angle | x (ring 120) | what | seen at |
|---|---|---|---|
| 150 to 186 | 0.06 to 0.40 | the Summit Isle (lead frame along -46 to 4) | I, top of II |
| 154 | 0.12 | the Amethyst Heart (ring 118) | II (low), III |
| 164 | 0.22 | star-dust fall A (ring 150); isle 1 (ring 138, +62 to +70) | all |
| 180 | 0.25 to 0.46 | **the lead** (ring 88) | all |
| 189 | 0.41 | root chain A (ring 150) | I, II |
| 193 to 214 | | the animal; isle 3 at 200 (ring 150, +94 to +102) shows over its head at levels II and III | |
| 217 | 0.59 | root chain B (ring 140) | I, II |
| 218, 238 | 0.57 to 0.62, 0.71 to 0.78 | the Root Arch's isles; the roots between | III |
| 226 | 0.61 to 0.70 | **Obelisk Row** (ring 124) | I, II, III (top rows) |
| 232 | 0.70 | star-dust fall B (ring 152) | all |
| 238 | 0.73 to 0.77 | isle 2 (ring 142, +50 to +56) | II |
| 240 | 0.75 to 0.80 | the far tower (sky) | all |
| 210 to 240 | | the nebula (sky) | I, II |

Sky paint, ceiling extras and floor specks only at 130 to 250 (the stops see 150 to 244, the fall 130 to 230).

---

## 5. Colours

### 5.1 The palette (BiomePalette[10], generated) and the model

Rendered L (vertical / lit top / face down): `cliff` (78, 46, 124) 0.32 / 0.37 / 0.34; `cap` (118, 86, 184) 0.44 /
0.52 / 0.47; `pop` = accent (217, 60, 255); `glow` (198, 76, 255); `second` (58, 34, 92) 0.26 / 0.31 / 0.28; `back1` (15,
10, 36) 0.14; `back2` (42, 18, 80) 0.22 (0.24 down); `back3` (90, 30, 124) 0.32; `back4` (122, 46, 150) 0.38 (top 0.45);
`back5` (160, 74, 168) 0.46; `digBase` (52, 43, 68) top 0.29; `digAlternate` (38, 32, 50); `glowNeon` = glowPart (99,
38, 128); `oreNeon` = orePart (108, 30, 128); tile "strong".

### 5.2 The colour keys BiomeBuild reads

- From `Biome.colors` (generated): `cliff`, `cap`, `pop`, `glow`, `glowNeon`, `second`, `digBase`, `digAlternate`,
  `oreNeon`, `back1` to `back5`.
- Own, required (lesson 1): **`ceiling`** (42, 18, 80) = back2 (renders 0.24 from below; the starfield's ground);
  **`plate`** (232, 226, 252) (the name plates, pale moonstone); **`plateText`** (110, 50, 170) (deep violet; luminance
  0.084, L 0.40 on 0.74); **`recess`** (58, 34, 92) = second (no alcove; given so no shell path asserts).
- Named by the config: `capTop` "back4", `capLipColor` "glowNeon", trim "ceiling", "cliff", "second", bands "back1" to
  "back4". Not set: `landingColors` (Shared's), `ledgeShade`, `cliffColors`, `capTopTile`.

### 5.3 The biome's own colours (`B10.colors`)

| key | RGB | vertical | top | down | luminance | hue | use |
|---|---|---|---|---|---|---|---|
| `stone` | (236, 232, 252) | **0.75** | 0.87 | 0.78 | 0.826 | 295 | moonstone: slabs, landing tops, the Summit's rim, the newel's bands |
| `stoneShade` | (184, 174, 226) | 0.62 | 0.72 | 0.65 | 0.460 | 293 | slab undersides, the second tier, the newel |
| `stoneDark` | (124, 108, 176) | 0.47 | 0.54 | 0.49 | 0.181 | 294 | island bodies |
| `rim` | (172, 152, 226) | 0.59 | 0.68 | 0.62 | 0.367 | 296 | secondary isles' top tier; far isles' rim lines; the tower's rim |
| `grass` | (124, 78, 186) | 0.44 | 0.51 | 0.47 | 0.133 | 300 | violet grass tufts (Foliage) |
| `crystal` | (176, 112, 236) | 0.55 | 0.64 | 0.58 | 0.269 | 306 | amethyst |
| `crystalLit` | (214, 170, 252) | 0.65 | 0.76 | 0.69 | 0.501 | 308 | amethyst, light faces; obelisk blocks |
| `crystalDeep` | (110, 54, 170) | 0.39 | 0.46 | 0.42 | 0.089 | 302 | amethyst, dark prisms |
| `obeliskEdge` | (160, 144, 214) | 0.56 | 0.65 | 0.59 | 0.323 | 294 | obelisk corner strips, bases' rims, caps |
| `root` | (104, 72, 120) | 0.37 | 0.43 | 0.39 | 0.089 | 314 | root blocks |
| `rindDust` | (132, 108, 100) | 0.44 | 0.51 | 0.46 | 0.166 | 39 | the moon's rind |
| `nebula` | (112, 52, 150) | 0.38 | 0.44 | 0.40 | 0.081 | 310 | sky nebula, outer |
| `nebulaLit` | (150, 82, 184) | 0.46 | 0.54 | 0.49 | 0.160 | 313 | sky nebula, middle |
| `nebulaGlow` | (186, 120, 214) | 0.55 | 0.64 | 0.58 | 0.287 | 315 | sky nebula, cores |
| `lanternFrame` | = `second` | | | | | | lantern frames (palette role) |
| lights (never a part) | `lightMoon` (226, 220, 255), `lightViolet` (190, 140, 255), `lightMagenta` (240, 130, 255) | | | | | | |

**Checks (calculated):** every own colour has luminance 0.08 or more (lowest `nebula` 0.081, `root` and `crystalDeep`
0.089); every violet hue is 293 to 315 (pink starts at 330; `rindDust` is hue 39 at chroma 0.033, grey-brown); the
nearest to Cheddar Moon's accent (63, 169, 255) are `obeliskEdge` 0.117, `rim` 0.120, `stoneShade` 0.135.

### 5.4 Neon

| key | RGB | renders | where |
|---|---|---|---|
| `glowNeon` (palette) | (99, 38, 128) | #9C00F2 (measured) | the floor's lip; the Heart's core |
| `oreNeon` (palette) | (108, 30, 128) | #BC01F2 (measured) | the magenta lantern's pane; obelisk specks; tower windows (2) |
| `paleNeon` | (232, 222, 255) | white (pale Neon) | stars (sky, ceiling, floor); the moon lantern's pane |
| `warmNeon` | (204, 112, 26) | warm gold (biome 7's value) | the rind's 8 holes; tower windows (2) |

Two accent families only: violet to magenta, and the moon's warm gold. A swatch row of the four comes first in Studio.

---

## 6. The lead: the Tumbledown Steps

Model `TumbledownSteps` in Heroes (atomic, `LF_AllowFloat`, `Afloat` on every part). Frame `Kit.frame(cfg, 180, 88, band
bottom)`; the spiral's axis is the frame's origin. **theta** is measured from +Z (toward the pit) toward +X (clockwise,
west, right on screen). A slab at theta has its centre at (along 14 sin theta, in 14 cos theta) and its long side
radial. `lead.angle = 180` (BiomeReveal reads it).

### 6.1 The slabs (16)

Each slab is r 5 to 23 (18 radial) by 12 tangential by 4 tall: a `stone` box 18 x 12 x 2.8 (studded top) over a
`stoneShade` box 16 x 10 x 1.2 (inset 1 all round). From below it reads as a pale rim round a darker core. Rise 16/3
and +30 degrees per slab; the vertical gap between neighbours is 1.333.

| level | slab tops (theta) |
|---|---|
| III | +16 (-90), +21.33 (-60), +26.67 (-30), +32 (0), +37.33 (30) |
| landing | **II/III landing, top +42.667** (theta 60's place) |
| II | +48 (90), +53.33 (120), +58.67 (150), +64 (180), +69.33 (210), +74.67 (240), +80 (270) |
| landing | **I/II landing, top +85.333** (theta 300's place) |
| I | +90.67 (330), +96 (360), +101.33 (390), +106.67 (420) |
| arrival | the Summit's rim (+112) at its west end |

### 6.2 Level III: the stone stair

- **The Foot Isle** (the spiral's start): stepped tiers, two-box rounds (`round()`), centre (along -2, in 2): `stone`
  +9.167 to +10.667 (32 x 28, studded), `stoneShade` +7 to +9.167 (28 x 24), `stoneDark` +5 to +7 (22 x 18), `cliff`
  +3 to +5 (14 x 12). Four grass tufts on top. One AnimalSpot. Seen at +1 (x 0.26 to 0.43, rows 0.43 to 0.50) and in
  the pass.
- **The newel:** a `stoneShade` column 8 x 8 on the axis from +10.667 (in the Foot Isle's top) to +38.667 (under the
  landing). Three `stone` bands 1 tall, 0.4 proud, at +16, +26, +36 (`CutOK`). The slabs' inner ends stand 1 stud off
  it: the slabs float round a column, they do not rest on it.
- **The II/III landing:** a stepped round on the axis: `stone` r 20 (4 boxes) +41.167 to +42.667, studded;
  `stoneShade` r 15 (3 boxes) +39.667 to +41.167; `stoneDark` r 9 (2 boxes) +38.667 to +39.667. One AnimalSpot on top
  at in 14.
- **The magenta lantern** (level III's light, the bible's magenta lantern): hung under the landing at (along 0, in 14),
  inside the window +32.667 to +43.667: a chain (0.6 across, `second`) +37.6 to +38.667, a cap 4 x 4 x 0.6, a frame
  5 x 5 x 3.4 (`second`, four corner posts and a top and bottom plate) +33.6 to +37.0 round an `oreNeon` pane 3.6 x 3.6
  x 3.0, a finial 1.2 x 1.2 x 0.6 under it (+33.0 to +33.6). **LanternLight** at its centre (ring 74). Seen at +17
  (x 0.35 to 0.38, rows 0.33 to 0.38) and +1 (rows 0.19 to 0.26).

### 6.3 Level II: the floating flight round the light pillar

- Slabs II round the axis, nothing solid inside r 5.
- **Pillar B** (Beams, section 9.1) from the I/II landing's underside (+81.333) to the II/III landing's top
  (+42.667), on the axis. Seen at x 0.35 to 0.37 at every level II stop.
- **The I/II landing:** as the II/III landing, top +85.333 (+81.333 to +85.333). **PillarLight** on its underside on the
  axis (ring 88). One AnimalSpot on top at in 14.

### 6.4 Level I: the Summit Isle

The isle sits east of the axis, so the stair arrives at its west end. Tiers are two-box rounds (`round()`), centre
(along -21, in 10); the slab at +106.67 ends 2.3 west of the dark tier.

| tier | colour | heights | along | in |
|---|---|---|---|---|
| rim (studded top) | `stone` | +110 to +112 | -46 to 4 | -2 to 22 |
| second | `stoneShade` | +107 to +110 | -44 to 2 | -1 to 21 |
| body | `stoneDark` | +104 to +107 | -41 to -1 | 1 to 19 |
| low | `cliff` | +102 to +104 | -35 to -7 | 4 to 16 |
| tip | `second` | +101 to +102 | -28 to -14 | 7 to 13 |

- **Hangers** (in the model, lowest +101, 6 or more across): three amethyst clusters (two tilted prisms each, 6 x 6,
  `crystal` and `crystalLit`, `Round`) and two root blocks (6 x 6 x 3, `root`), hung from the body tier's underside
  (+104) outside the low tier's footprint: at along -39, -37 (east end) and along -4, -3 (west end), and one at (along
  -20, in 18) on the pit side.
- **The moon lantern** on the rim at (along -30, in 18): a post 1.5 x 1.5 (`second`) +112 to +114, a frame 4 x 4 x 3.4
  (`second`) +114 to +117.4 round a `paleNeon` pane, a cap +117.4 to +118. **SummitLight** at its centre (ring 70).
  Seen at +100: x 0.17 to 0.20, rows 0.33 to 0.40.
- **Three loose slabs** over the rim's front edge, the stair stopping in mid-air (each 8 x 5 x 2, `stone` over a
  `stoneShade` underside, tilted about the in axis): T1 centre (along 2, in 18) +113 to +115, tilt 10; T2 (along -8,
  in 16) +114.3 to +116.7, tilt 20; T3 (along -16, in 19) +115.2 to +118, tilt 28. Every corner at +118 or under
  (`clear`). They sit at the front edge on purpose: anything behind the rim is hidden from every stop (the rim's edge
  hides everything under +120 behind it, calculated).
- **The pebble trail** east of T3: six pebbles (2, 1.8, 1.6, 1.4, 1.2, 1 across, `stone`, seeded yaw) along -20 to -26,
  in 18 to 21, +116 to +117.5.
- **Pillar A** (Beams) from the second tier's underside at the axis (+107) to the I/II landing's top (+85.333).

### 6.5 Counts

Slabs 32, landings 18, newel 4, the Foot Isle 8 and tufts 4, the Summit 10, hangers 8, the moon lantern 5, loose slabs
6, pebbles 6, the magenta lantern 7, spots 3, hosts 3: **about 114 parts**. Lights 3 (SummitLight, PillarLight,
LanternLight).

---

## 7. The heroes

### 7.1 Obelisk Row (226, frame ring 124)

Model `ObeliskRow` in Heroes (atomic, `LF_AllowFloat`, `Afloat`). Frame `Kit.frame(cfg, 226, 124, band bottom)`.

- **The island:** two-box rounds centred (0, 0): `rim` +83.833 to +85.333 (32 x 20, studded; top on the I/II line),
  `stoneDark` +80.5 to +83.833 (28 x 17), `cliff` +77 to +80.5 (22 x 13), `second` +73.5 to +77 (14 x 8), `second` tip
  +71 to +73.5 (8 x 6). Four grass tufts. One AnimalSpot on top at (along -14, in 6).
- **Three obelisks** at along -10, 0, +10 (rising to the right): base 8 x 8 (`stoneDark`, a 0.4-proud `obeliskEdge` rim
  at its top) +85.333 to +87.333; shaft 6 x 6 (`cliff`) to tips **+108, +111, +114** (rule 1's top window); four
  `obeliskEdge` corner strips 1 wide, 0.4 proud, full height (`CutOK`; the lighter rim of brief lesson 9); a cap
  4 x 4 x 2 (`obeliskEdge`) at the tip; three `oreNeon` specks 1 x 1, 0.2 proud, on the pit face at seeded heights.
- **Floating blocks:** one 2.5 cube (`crystalLit`, yawed 45) 1 over each tip: +109 to +111.5, +112 to +114.5, +115 to
  +117.5.
- **ObeliskLight** (`lightViolet`, range 24, 0.8) on the island at (0, in 6, +88): ring 118.
- **Pillar 2** (Beams) from the tip's underside (+71) to a floor host (+0.4).
- Seen: obelisks x 0.61 to 0.70 at every stop (rows 0.41 to 0.51 at +100, 0.17 to 0.38 at +60); the island at
  +75.3 to +1 (rows 0.35 to 0.46 at +60, 0.09 to 0.25 at +17). **About 50 parts.**

### 7.2 Amethyst Heart (154, frame ring 118)

Model `AmethystHeart` in Heroes (atomic, `LF_AllowFloat`, `Afloat`). A floating crystal cluster with shards round it.

- **Seven prisms** (`Round`, all tilted 22 to 40 degrees away from the cluster's centre, seeded yaw): a centre prism
  8 x 8 x 32 (`crystal`) from about +16 to +52; six round it, 6 x 6 x 14 to 22, alternating `crystalLit` and
  `crystalDeep`, their feet between +14 and +22 and their tips to +56. The lowest point is +14.
- **The core:** a `glowNeon` box 6 x 6 x 6 tilted 30 on two axes at the centre (+32), half hidden by the prisms.
- **Eight shards** (2 x 2 x 4, `crystalLit`, tilted, seeded) on a circle of radius 14 round the cluster at +36 to +42
  (the no-stop window; they may be thin).
- **HeartLight** (`lightMagenta`, range 26, 1.0) at the core: ring 118.
- **Pillar 3** (Beams) from the cluster's lowest point (+14) to a floor host.
- Seen: x 0.03 to 0.21 at +43.7 (rows 0.41 to 0.52), +32.7 (0.31 to 0.51), +17 (0.17 to 0.51), +1 (0.03 to 0.43): the
  level III hero on the left. **About 18 parts.**

### 7.3 Root Arch (isles at 218 ring 108 and 238 ring 114)

Model `RootArch` in Heroes (`LF_AllowFloat`, `Afloat`). Two isles joined by a hanging (sagging) arch of roots.

- **Each isle:** two-box rounds, `rim` +41.167 to +42.667 (16 x 12, studded; top on the II/III line), `stoneDark` +38
  to +41.167 (13 x 10), `cliff` +35 to +38 (10 x 8), `second` tip +33 to +35 (8 x 6). Two grass tufts each. One
  AnimalSpot on each.
- **The roots:** six root blocks 6 x 6 x 4 (`root`, seeded yaw within 20) on a sagging curve between the isles' inner
  sides, from +37 at each end down to **+24** in the middle (a parabola through the isles' inner edges, plan points by
  straight line). Each block overlaps the next by 1 (one model).
- **ArchLight** (`lightMagenta`, range 22, 0.7) under the middle block at +22: ring 109.
- Seen: the isles at +17 (x 0.57 to 0.62 and 0.71 to 0.78, rows 0.33 to 0.42), +1 (rows 0.21 to 0.33); the roots x 0.62
  to 0.71 (rows 0.41 to 0.47 at +17, 0.30 to 0.38 at +1). **About 26 parts.**

---

## 8. Isles, cubes, the floor and spots

### 8.1 The isle helper

`isle(parent, frame, spec)`: stacked two-box rounds, top tier `rim` (studded), then `stoneDark`, `cliff`, `second`,
each 70 to 80% of the one above; optional grass tufts (`grass`, 3 x 3 x 2 studded, `Foliage`) and one hanging crystal.
Every tier 6 or more across. Model `Isle_<n>` in Props (`LF_AllowFloat`, `Afloat`).

### 8.2 Small isles (3)

| isle | frame | heights | top | seen |
|---|---|---|---|---|
| 1 | 164, ring 138 | +62 to +70 | 16 x 12 | +60 (x 0.19 to 0.26, rows 0.45 to 0.50), +43.7 (0.35 to 0.41), +32.7, +17 |
| 2 | 238, ring 142 | +50 to +56 | 10 x 8 | +43.7 (x 0.73 to 0.77, rows 0.44 to 0.48), +32.7, +17 |
| 3 | 200, ring 150 | +94 to +102 | 14 x 10 | over the animal's head: +60 (x 0.47 to 0.50, rows 0.32 to 0.37), +43.7 (0.25 to 0.30), +32.7, +17 |

Isles 1 and 2 carry one AnimalSpot each. **About 30 parts.**

### 8.3 Drifting cubes (10)

Studded cubes (`stone`, `rim` or `crystal`, seeded yaw and tilt), Props, `Afloat`, only in the no-stop windows:

| angle, ring | centre, size | x at the stops |
|---|---|---|
| 188, 112 | +104, 3 | 0.40 (level I, II) |
| 216, 124 | +106, 3 | 0.58 |
| 230, 140 | +110, 2.5 | 0.68 |
| 190, 112 | +80, 3 | 0.42 (II, III) |
| 214, 126 | +78, 2.5 | 0.57 |
| 222, 140 | +83, 3 | 0.62 |
| 186, 116 | +36, 3 | 0.39 (III) |
| 212, 128 | +40, 2.5 | 0.56 |
| 162, 140 | +39, 2.5 | 0.20 |
| 234, 132 | +38, 2.5 | 0.72 |

### 8.4 The floor

BiomeBuild's cap (`back4`, untiled) with the `glowNeon` lip (2). About 30 `paleNeon` specks (1 x 1, 0.2 proud) at rings 70
to 158, angles 130 to 250. Seen only in the fall and the pass.

### 8.5 Animal spots (10)

The Foot Isle, the II/III landing, the I/II landing, the obelisk island, the two Root Arch isles, isles 1 and 2, two
floor spots (148, ring 110 and 252, ring 120). None on the Summit (its top is never seen from a stop).

---

## 9. Flow

### 9.1 The three light pillars (Beams)

Each pillar is two Beams between two Attachments in host parts (the attachments sit in the island's lowest part and in
the lower landing or a floor host; transparent hosts, CanQuery off):

| beam | Width0 / Width1 | Color | Transparency (top, bottom) | LightEmission | other |
|---|---|---|---|---|---|
| sleeve | 5 / 5 | `glow` (198, 76, 255) | 0.55, 0.80 | 1 | FaceCamera, LightInfluence 0, Segments 1, no texture |
| core | 1.2 / 1.2 | (236, 220, 255) | 0.15, 0.50 | 1 | as above |

Pillars: A (the lead, +107 to +85.333), B (the lead, +81.333 to +42.667), 2 (Obelisk Row, +71 to +0.4), 3 (the Heart,
+14 to +0.4). **8 Beams.** The dirt cuts a beam at the stop height like a part: the pillar enters the ground (question
2). Motes drift down each pillar (section 17).

### 9.2 Two falls of slow star dust

Emitters only (section 17): fall A at (164, ring 150), fall B at (232, ring 152), each from three hosts at +118, +78 and
+38. Seen as soft vertical streaks at x 0.22 and 0.70 in every frame.

### 9.3 Two root chains

Hung from the ceiling (Floating, `LF_AllowFloat`, `Afloat`): A at (189, ring 150), B at (217, ring 140). Each: a strand
(1 x 1, `root`) +116 to +120, then three root blocks 6 x 6 x 4 (`root`, alternating yaw 0 and 20) down to **+102**,
with a grass tuft on the second. Seen at level I and II (A x 0.41 to 0.42, rows 0.42 to 0.50 at +100; B x 0.58 to
0.60). **10 parts.**

---

## 10. The ceiling (Floating)

- **The rind:** `Art.band(parent, cfg, "Rind", 66, 76, 120, 0.6, rindDust)` all round (+119.4 to +120). Nine tongues on
  sides 135 to 255: each two boxes (`rindDust`, 0.6 thick) out to a seeded ring 82 to 92, the outer box narrower: the
  rind "thins into the starfield".
- **Eight gold holes** on the rind at 150, 162, 172, 188, 220, 230, 240, 250 (rings 69 to 74): stepped rounds of three
  boxes (`warmNeon`, 0.3 under the rind's underside), 4 to 7 across.
- **The starfield:** about 100 `paleNeon` specks under the slab (0.3 thick) at rings 80 to 158, angles 130 to 260: 60%
  1 x 1, 30% 2 x 2, 10% crosses (two 3 x 1 boxes). Denser toward ring 160. Seeded; 4 clear round each chain anchor and
  hole.
- **Count:** rind 24, tongues 18, holes 24, stars about 110: **about 176 parts**.

---

## 11. The fall view and the pass (calculated)

**The fall (shovel +80, the dirt at +17):** the spiral down the middle: flight II x 0.39 to 0.59 (rows 0.05 to 0.35),
the II/III landing 0.41 to 0.59 (rows 0.29 to 0.43) with the magenta lantern under it, flight III 0.42 to 0.57 (rows 0.37
to 0.54) to the dirt; the I/II landing at the top edge; pillar B between the landings; the Heart at x 0.27 to 0.40
(rows 0.19 to 0.47) with pillar 3; the Root Arch at x 0.70 to 1.00 (rows 0.32 to 0.57); the Obelisk island at the top
right (x 0.80 to 1.05, rows to 0.17) with pillar 2; the sky's II/III and +20 seams.

**The pass (shovel +95, no dirt):** a spiral staircase down into a violet floor: the slabs' studded tops (flight II
rows 0.17 to 0.44, flight III 0.45 to 0.61), both landings (rows 0.11 to 0.22 and 0.37 to 0.52), the Foot Isle (0.53 to
0.66); the floor's glowing lip at 180 (row 0.70) and the floor's specks; the Heart (x 0.28 to 0.40, rows 0.28 to 0.54);
the Root Arch (0.68 to 0.95, rows 0.40 to 0.65); the Obelisk island (0.77 to 0.99, rows 0.12 to 0.31). The grass tufts
on the landings and isles show here only.

---

## 12. The stop frames (between the lead and the animal, and right of it)

| stop | between the lead and the animal (x 0.38 to 0.446) | right of the animal |
|---|---|---|
| **+100** | root chain A (0.41); the sky `back1` | root chain B (0.58 to 0.60); the obelisks with blocks (0.61 to 0.70, rows 0.41 to 0.51); dust fall B; the tower's spire on the nebula (0.75 to 0.80); cubes at 0.58 and 0.68 |
| +93, +86.3 | as +100 | as +100, the obelisks from rows 0.36 and 0.32 |
| **+75.3** | the cube at 0.42 (row 0.49) | the obelisks (rows 0.26 to 0.46) on the island's top (0.45 to 0.51); the nebula; the tower |
| **+60** | the cube at 0.40 (row 0.26); isle 3 over the animal's head (0.47 to 0.50, rows 0.32 to 0.37) | the obelisk island (0.35 to 0.46) and obelisks (0.17 to 0.38); the cubes at 0.57 and 0.62; the tower (rows 0.22 to 0.51) |
| **+43.7** | isle 3 (rows 0.25 to 0.30) | the obelisk island (0.25 to 0.38), isle 2 (0.73 to 0.77, rows 0.44 to 0.48), the tower |
| **+32.7** | the cube at 0.39 (row 0.49) | the Root Arch isles' tops (0.44 to 0.51), the obelisk island (0.18 to 0.33), isle 2 |
| **+17** | the cube at 0.39 (row 0.41) | the Root Arch (isles rows 0.33 to 0.42, roots 0.41 to 0.47), the obelisk island (0.09 to 0.25), the tower |
| +1 | the cube at 0.39 (row 0.32) | the Root Arch (rows 0.21 to 0.38), the tower |

Left of the lead: the Heart (levels II and III), isle 1 (level II), dust fall A (all levels), the Summit's east end
(level I).

---

## 13. Light per level (R5)

| light | where | level | colour | range, brightness |
|---|---|---|---|---|
| SummitLight | the moon lantern (ring 70, +115.7) | I | `lightMoon` | 26, 0.8 |
| PillarLight | the I/II landing's underside (ring 88, +81) | II | `lightViolet` | 28, 0.9 |
| LanternLight | the magenta lantern (ring 74, +35.3) | III | `lightMagenta` | 22, 1.0 |
| ObeliskLight | the obelisk island (ring 118, +88) | I, II | `lightViolet` | 24, 0.8 |
| HeartLight | the Heart's core (ring 118, +32) | III | `lightMagenta` | 26, 1.0 |
| ArchLight | under the roots (ring 109, +22) | III | `lightMagenta` | 22, 0.7 |

**6 plus the landing's, 7 of 12**, all on the lead and heroes; every bulb 70 or more from the axis (asserted 64.2).
`GlobalShadows` is off, so each light is a coloured pool, not a shadow maker.

## 14. Level marks

The sky's seams on ring 160 (`back1` over `back2` at +85.333, `back2` over `back3` at +42.667); both landings' tops; the
obelisk island's top (+85.333); the Root Arch isles' tops (+42.667); the floor's `glowNeon` lip (the pass); the pillar
segments ending on the landings. `nextMarker.neon[10] = { "glowPart", 1 }`: Cheddar Moon's notch shows Void Isles'
violet (#9C00F2, measured).

## 15. The kit

No kit folder: the bible's kit pieces are code helpers. Island chunks small and medium: `isle()`; short obelisk:
`obelisk()`; amethyst cluster: `prism()` sets; violet grass tuft: `tuft()`; floating slab: `slab()`; magenta lantern:
`lantern()` (Biome09's, with an `oreNeon` pane); hanging root block: `rootBlock()`; the trail of floating pebbles: the
Summit's pebbles. The dark arch is dropped (section 24).

## 16. The backdrop (the sky on ring 160)

BiomeBuild's bands: `back1` 104/3 (level I), `back2` 128/3 (level II), `back3` 68/3 (+20 to +42.667), `back4` 19.6
(+0.4 to +20): 34.667 + 42.667 + 22.667 + 19.6 = 119.6. The fourth band is the bible's "violet glow at the bottom",
seen at +17 and +1. The paint (Props, one model `Sky_<side>` per side, `LF_AllowFloat`, `LF_AllowBury`, 0.3 to 0.6
proud, wall-mounted) on sides 150 to 240 (7 sides):

- **Stars** (`paleNeon`, 0.3 proud): about 14 per side, denser at level I: 1 x 1 (60%), 2 x 2 (30%), crosses of two
  3 x 1 (10%). Seeded inside the side.
- **Far isles** (two per side, 8 to 20 wide): two or three stepped boxes of `second` (0.4 proud), widest on top, with a
  `rim` line 0.4 tall along the top (0.6 proud). They read dark on `back3` and `back4`, rim-lit on `back1`.
- **The nebula** (sides 210, 225, 240): stepped blobs, `nebula` outside, `nebulaLit` inside, `nebulaGlow` cores (0.3,
  0.4, 0.5 proud), at +90 to +118 (level I, right of the animal) and +60 to +84 (behind the obelisk island). About 10
  boxes a side.
- **The far tower** (side 240, centred): `second` body 8 wide +38 to +96 (0.5 proud), a crown 12 wide +96 to +104, a
  spire 4 wide +104 to +116 and 2 wide to +118; a `rim` line on the crown's top and a 1-wide `rim` strip down the
  body's left edge (0.6 proud); four windows 1.5 x 2 (two `oreNeon`, two `warmNeon`). On the nebula at level I, dark on
  violet below.
- **Count:** stars about 100, far isles about 56, nebula about 30, tower 14: **about 200 parts**.

## 17. Particles (23 emitters)

| set | count | host | spec |
|---|---|---|---|
| pillar motes | 4 | the top of each pillar (+106, +81, +70, +13) | sparkle, Bottom, spread 10, speed 1 to 2, lifetime 6 to 8, `glow` to white |
| star-dust falls | 6 | fall A and B at +118, +78, +38 | sparkle, Bottom, spread 15, speed 2 to 3, lifetime 12 to 14 (about 36 studs each) |
| obelisk specks | 3 | the top speck of each obelisk | sparkle, Front, spread 60, speed 0, lifetime 1 to 2 (a pulse) |
| heart sparkles | 2 | inside the Heart (+30, +44) | sparkle, Front, spread 180, speed 0.5, lifetime 2 (rise check: ends far under +116) |
| sky twinkles | 4 | ring 157 at (165, +104), (212, +110), (228, +64), (196, +30) | sparkle, Front, spread 180, speed 0 |
| ceiling motes | 2 | (176, ring 100) and (222, ring 120) at +119 | smoke, Bottom, spread 60 |
| glints | 2 | the moon lantern's and the magenta lantern's panes | sparkle, Front, spread 60 |

Textures as biome 9's `texture` table. No emitter outside 130 to 250.

## 18. The ambience preset ("VoidIsles", "Violet void")

ClockTime 12, GeographicLatitude 23.5, GlobalShadows false; Brightness 0.5; Ambient = OutdoorAmbient (190, 178, 230);
ColorShift_Top (200, 186, 255); ColorShift_Bottom (130, 70, 170) (the violet bounce from the void below);
EnvironmentDiffuseScale, EnvironmentSpecularScale, ExposureCompensation 0; Atmosphere Density 0.1, Offset 0, Color
(150, 120, 210), Decay (70, 40, 120), Glare 0, Haze 0.05; grade Contrast 0.15, Saturation 0.2, TintColor (240, 232,
255); Bloom Intensity 0.8, Size 24, **Threshold 1.3** (the stone's lit top is about 1.26 linear: only Neon and the
beams bloom). The vault's "Void" recipe gives the lesson (dark body, bright rim), not its numbers: its Ambient (30, 20,
45) and Haze 3 would sink the whole biome (brief lesson 5). Recorded in `research/phase3/impl/b10_ambience.luau` for the
splice.

## 19. Streaming

Atomic: `TumbledownSteps`, `ObeliskRow`, `AmethystHeart`.

## 20. The budget (estimated from the part lists)

| part of the biome | parts |
|---|---|
| shell (BiomeBuild): slab, trim, floor cap and lip, four bands, plates, landing, markers | about 420 |
| the lead (6.5) | about 114 |
| heroes: Obelisk Row 50, the Heart 18, the Root Arch 26 | about 94 |
| isles 30, cubes 10 | 40 |
| the sky's paint (16) | about 200 |
| the ceiling (10), root chains 10 | about 186 |
| floor specks 30, flow hosts 10, spots 10 | 50 |
| **total** | **about 1,100 to 1,150** |

Expect up to about 1,450 (25% over); about 1,600 instances with the emitters, lights, Beams and their attachments:
under the brief's 2,000 (biome 9 used about 1,070). Lights 7, emitters 23, Beams 8, AnimalSpots 10.

---

## 21. Config and splices

### 21.1 `gen/ConfigB10.luau`

Keys, in ConfigB09's order:

- **Identity:** `index` 10, `key` "VoidIsles", `name` "Void Isles", `folder` "B10_VoidIsles", `seed` 1010.
- **The shell:** `strongTile` true, `ceilingTile` false; `terraces = { { floor = 0.4, inner = 64, outer = 160 } }`;
  `capTop` "back4"; `capLip` 2; `capLipColor` "glowNeon"; `capLipNeon` true; `backdrop = { ring = 160, bands = { { 104
  / 3, "back1" }, { 128 / 3, "back2" }, { 68 / 3, "back3" }, { 19.6, "back4" } } }`; `trim = { { 2, "ceiling" }, { 4,
  "cliff", tile = true }, { 2, "second" } }`; `nameSides = { 6, 12, 18 }`; `wallMargin` 0.5.
- **`drop`:** `stops = { { 1, MID - 10 }, { MID + 1, TOP - 10 }, { TOP + 1, 100 } }`, `reach = { 160, 160, 160 }`,
  `thin` 6, `wallGap` 3, `walls = { { 160, 0.4, MID }, { 160, MID, TOP }, { 160, TOP, 120 } }`, `capFace = {}`, `edges =
  { { 1, 32.7 }, { 43.7, 75.3 }, { 86.3, 100 } }`, `flat` 0.6, `minStep` 0.3, `wallStuds` 8, `roundTilt` 20, `afloat`
  true.
- **Limits:** `hangFloor` 101, `hangThin` 110, `clear` 2, `smokeClear` 4, `bulbClear` 64.2, `assertCut` true, `windows`
  (rule 1), `limits = { lights = 12, emitters = 30 }`, `atomic = { TumbledownSteps = true, ObeliskRow = true,
  AmethystHeart = true }`, `heroesOnly` false.
- **`colors`:** 5.2's own keys and 5.3's, `paleNeon`, `warmNeon`, the three light colours.
- **Shapes:** `round` (Biome09's: under 10 across 2 boxes, under 20 three, else 4), `isle` (tier ratios), `tuft`.
- **Pieces:** `lead` (`angle` 180, `ring` 88, `slab`, `slabs` (the table of 6.1), `newel`, `foot`, `landings`,
  `summit` (the tier table), `hangers`, `moonLantern`, `loose`, `pebbles`, `lantern`), `obelisks`, `heart`,
  `rootArch`, `isles`, `cubes`, `floor` (`specks`, `spots`), `ceiling` (`rind`, `tongues`, `holes`, `stars`),
  `chains`, `sky` (`sides`, `stars`, `farIsles`, `nebula`, `tower`), `spot`.
- **Effects:** `texture`, `host`, `effects`, `particles`, `beams` (the 9.1 table and the four pillars' ends).

### 21.2 The splices (made by the world session from the stage 2 snippets)

1. **`gen/WorldConfig.luau`:** `[10] = { "glowPart", 1 }` in `Shared.nextMarker.neon` and its comment; `Config.BuiltBiomes
   = 10`; a BIOME 10 banner and `Config.B10 = require(script.Parent.ConfigB10)` after `Config.B09`. Snippet
   `impl/b10_worldconfig.luau`.
2. **`gen/Dev.luau` `MODULES` and `gen/_load.luau`'s list:** `ConfigB10` after `ConfigB09`, `Biome10` after `Biome09`.
   Snippet `impl/b10_modules.luau`.
3. **`gen/BiomeAmbience.luau`:** `"VoidIsles"` appended to `Ambience.order` (order[11]); the preset after CheddarMoon.
   Snippet `impl/b10_ambience.luau`.
4. **Nothing else:** no BiomeBuild, SharedBuild, DropShots, FloorEdges or BiomeReveal edit (BiomeReveal reads
   `cfg.B10.lead.angle`); the hub map row for Void Isles exists. With `BuiltBiomes = 10` and `Dev.run("shared")`: the
   bottom cap moves to -1296 with no cracks (nothing comes after biome 10), biome 9's last 12 studs get the next marker
   with `neon[10]`, DepthPlates become 20.

## 22. The generator (`gen/Biome10.luau`)

Helpers from Biome08 (`look`, `flag`, `mark`, `studs`, `span`, `bar`, `tiers`, `atomic`, `afloat`, `draw`, `fitsSpan`,
`emit`, `host`, `lamp`, `spot`) and Biome09 (`round`, `lantern`, `within`, `snap`). New: `slab(parent, frame, theta,
top)`, `isle(parent, frame, spec)`, `tuft()`, `prism(parent, cf, w, d, h, tilt, yaw, key)` (`Round`), `obelisk()`,
`rootBlock()`, `pillar(parent, topHost, bottomHost)` (two Beams), `skyPaint(side)`, `stars()`. `B10.cutRisks`: a copy
of `B9.cutRisks` reading `cfg.B10`, over Heroes, Props, Flow, Lights, Floating.

`B10.build`: checks (the slab table against the Summit's tiers and the landings; the isles' 4-stud clearances; every
bulb); the shell and the landing; Heroes (`TumbledownSteps`, `ObeliskRow`, `AmethystHeart`, `RootArch`); unless
`heroesOnly`: Props (isles, cubes, `Sky_<side>`), Floating (rind, holes, stars, chains), Flow (pillar hosts and Beams,
dust hosts), the floor (specks, spots); then the bulbs' flags, the light and emitter asserts, the cut assert,
`Biome.markers`.

## 23. Checks and acceptance

1. `Dev.load()`, then **`Dev.run("shared")`** (the bottom cap under biome 10, DepthPlates 20, the marker in biome 9),
   then `Dev.run("biome", 10)`, with no assert.
2. WorldChecks ALL CHECKS PASS: 0 parts in the dig cylinder, 0 prop overlaps, markers (BiomeNameplate, ElevatorStop,
   BiomeLanding), **10 AnimalSpots**, the audit; "Shared: DepthPlate 20 of 20"; biomes 1 to 9 unchanged.
3. `budgetReport`: lights 7, emitters 23, beams 8. 4. `B10.cutRisks` empty. 5. FloorEdges "B10: L1 clear; L2 clear;
   L3 clear".
6. The Neon swatch row (5.4) and one pillar's Beams, then a +100 and a +17 capture compared with V.
7. Captures with DropShots at the nine stops, the fall and the pass; the evidence names the crust, the dirt, the
   stand-in and the HUD bands as fixed. One council, at most one fix round.

## 24. What changed against the bible

1. **The main wall:** none. One floor and the sky on ring 160 (BiomeBuild's backdrop, as biome 8); the bible's
   "floating" main wall is read as open void with islands.
2. **The lead:** one spiral, about 118 tall (bible about 104), from a low island (+3 to +10.667; bible about +8) to the
   Summit Isle and three loose slabs to +118, stopping in mid-air. Level III adds a stone newel; level II's core is a
   light pillar (one of the bible's three).
3. **Obelisk Row:** on an island at the I/II line; tips at +108, +111, +114 (rule 1's top window); blocks above them.
4. **The Amethyst Heart:** as the bible; its shards stand still on a circle (no motion).
5. **The Root Arch:** the arch hangs (sags) between two isles on the II/III line; six blocks.
6. **Flow:** the three pillars are Beams (the lead's, the obelisk island's, the Heart's); two dust falls are emitters;
   two root chains hang from the ceiling (the bible's "hanging chains").
7. **The kit** is code helpers; the dark arch is dropped (no frame needed it).
8. **The backdrop** has a fourth band (`back4` under +20) for the bible's violet glow at the bottom; one far tower at
   240.
9. **Ambience:** the "Void" recipe's lesson, not its numbers (18).
10. **AnimalSpots:** 10.

## 25. What I am least sure of

1. **The Beams.** A see-through pillar the dirt cuts may read as a glitch where it enters the ground. Width 5 at ring 88
   is about 0.02 of the frame: it may be too faint, or too strong with LightEmission 1 on the dark sky.
2. **Level I's sky is small** (5.2% at +100): the void reads through the starfield ceiling (6.7%) and the Summit. The
   starfield must look like stars, not dots on a lid: mixed sizes, denser outward.
3. **The value model** is linear and ignores the grade and bloom; the sky's `back1` may render nearer black than 0.14.
4. **The Summit's tiers** are rectangles made round by two boxes each; from below they may read as a stack of trays,
   not an island. The hangers are there to break that.
5. **Not run:** no Luau compiler on this PC; the first `Dev.run("biome", 10)` is the compile check.

## 26. Open questions

1. **`Afloat` and rule 1:** floating tops inside stop ranges (the slabs, isles 1 and 2 at +70 and +56, the Foot Isle at
   +10.667). Does `Afloat` cover rule 1 as it covers rule 2? If not, every slab top must sit in a window, and the spiral
   collapses onto three heights.
2. **Beams for the light pillars:** accept see-through Beams that the dirt cuts, or use Neon parts (6 across, solid
   columns in the dirt)?
3. **The newel at level III:** keep a solid stone column under the II/III landing (it gives level III its own section),
   or drop it for slabs round empty air, as the bible's "floating slabs" says?
4. **The rind and gold holes** bring Cheddar Moon's colours into our ceiling (own keys `rindDust`, `warmNeon`): keep, or
   starfield only?
5. **The Root Arch** shows only at +17 and +1, right of the animal: keep (26 parts) or drop?
6. **The fourth sky band** (`back4` under +20): BiomeBuild takes any band list, so it is config only. Accept?
