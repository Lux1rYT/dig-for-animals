# Biome 10, Void Isles: fix round 1 (2026-12-11)

- **Input:** the first blind council, `b10_sample_council_v001.md` (median 5.83), the frames in
  `screens/drop_b10_v001/`, and the world session's fix list of 2026-12-11.
- **Soils (the world session's proposal, Max still picks):** the floor in biome 10's soil, light lavender Slate
  (158,144,200); the crust over level I in biome 9's soil, dark moon rock Slate (104,100,112).
- **Files changed:** `gen/ConfigB10.luau`, `gen/Biome10.luau`. BiomeAmbience is not touched: the VoidIsles preset stays
  (section 6).
- **Backups:** `gen/versions/ConfigB10_pre_b10f1_2026-12-11.luau`, `gen/versions/Biome10_pre_b10f1_2026-12-11.luau`.
- **Status:** reviewed, not run. No Studio, no saves, no commits.

## How the screen numbers were made

All numbers come from a ray caster in Python that copies `DropShots.stopPose` (tilt 15, side 5, 16:9, vertical FOV
70). It casts 240 x 135 rays per stop and keeps the first hit. It knows the lead (treads, slabs, landings, newel, Foot
Isle, Summit tiers as their stepped outlines, both lanterns), the dirt at the stop, the crust (ring under 64 at +120),
the ceiling beyond it, and the sky on ring 160. A screen box is the smallest box round all rays that hit the piece first.
The stand-in is the council's: x 0.445 to 0.565, rows 0.37 to 0.63. The scripts are in the session scratchpad
(`fix1final.py`, `fix1check.py`, `rubble.py`); they are not part of the repo.

## 1. Level III: clear of the box

### What changed

- **The treads turned 60 degrees east.** They now run from theta -150 to -30 (were -90 to 30). Tops and heights are the
  same: +16, +21.3, +26.7, +32, +37.3, then the II/III landing at +42.7. East is left in the stop frames, so the whole
  stair moves left of the animal. The lowest treads now climb from behind the newel round its left side.
- **The Foot Isle moved under the newel and the first tread.** Centre (along -5, in -5), was (-2, 2). Tiers 34, 30, 24
  and 16 square, were 32 x 28 down to 14 x 12. All four corners of the first tread (theta -150) and the newel's base now
  stand on its top tier. The spot moved to (3, 7), in front of the newel. The tufts moved to (-9, 7) and (7.5, -6), clear
  of the first tread and the newel.
- **The warm lantern moved to (along 2, in 17), was (-3, 17).** The turned treads now fill its old place: tread -30
  covers theta -50 to -10 at the lantern's radius. At along 2 it hangs right of tread -30 (0.81 studs to spare in the
  spiral test) and in front of the newel. Its chain still ends inside the landing's stone tier.

### Screen maths

| Stop | Piece | Before (v002) x | After x | After rows |
|---|---|---|---|---|
| +32.7 | newel | 0.347 to 0.367 | 0.344 to 0.360 | 0.47 to 0.48 |
| +32.7 | treads | 0.367 to 0.438 | 0.281 to 0.369 | 0.48 to 0.52 |
| +32.7 | warm lantern | 0.338 to 0.362 | 0.365 to 0.385 | 0.48 to 0.52 |
| +17 | newel | 0.372 to 0.378 | 0.344 to 0.377 | 0.40 to 0.52 |
| +17 | treads | 0.258 to 0.438 | 0.256 to 0.377 | 0.33 to 0.52 |
| +17 | warm lantern | 0.338 to 0.362 | 0.365 to 0.385 | 0.34 to 0.37 |
| +1 | newel | 0.352 to 0.378 | 0.344 to 0.377 | 0.28 to 0.43 |
| +1 | treads | 0.258 to 0.438 | 0.256 to 0.377 | 0.18 to 0.43 |
| +1 | Foot Isle | 0.268 to 0.427 | 0.248 to 0.419 | 0.43 to 0.50 |
| +1 | warm lantern | 0.338 to 0.362 | 0.365 to 0.385 | 0.20 to 0.24 |

- **Newel, treads and Foot Isle:** x 0.419 or less at all three stops (target 0.42). The treads end at 0.377, 0.068
  clear of the box.
- **Warm lantern:** x 0.385 at most, so 0.060 clear of the box (target 0.03). The old lantern was already at 0.36; it
  moved right a little because the turned treads took its place.
- **Left as it was:** the II/III landing (40 x 40, centred on the axis) still reaches x 0.460. At +17 and +1 it sits
  above the box (rows 0.37 and 0.28 at most). At +32.7 its underside runs down to row 0.47, so a strip at x 0.445 to
  0.460 is behind the box's top-left corner. Moving it would move pillar B and level II's spiral too, so it is not in
  this round.

## 2. Level I: big at +100 and +93

### What changed

- **The Summit Isle is a thick stepped mass from +103 to +116.5.** It was +105 to +113.5 in thin 1 to 2 stud tiers. The
  centre (along -21, in 10) and the 50 x 24 top stay, so x is the same. Tiers, top down:

| Tier | Width x depth | Heights | Colour | Vertical L |
|---|---|---|---|---|
| 1, the lit rim (studded) | 50 x 24 | +113.5 to +116.5 | stone | 0.75 |
| 2 | 48 x 23 | +111 to +113.5 | stoneShade | 0.62 |
| 3 | 46 x 22 | +109 to +111 | rim | 0.55 |
| 4 | 42 x 20 | +107.5 to +109 | stoneDark | 0.47 |
| 5 | 36 x 17 | +106 to +107.5 | cliff | 0.32 |
| 6 | 28 x 13 | +104.5 to +106 | second | 0.26 |
| 7 | 16 x 8 | +103 to +104.5 | second | 0.26 |

- **The moon lantern hangs under the belly.** It is at (along -38, in 10), from tier 5, from +101 to +105.4 with a
  chain into the tier. The top is now 1.5 under the ceiling's margin (+118), so nothing can stand on it. It is a stud
  clear of tier 6 and far from the slabs. SummitLight moves with it (+103.2, ring 86.8).
- **Removed:** the three loose slabs over the rim (no room under +118) and the six hangers (the thick belly and the
  lantern take their place; the hanger code stays, the list is empty).
- **Slabs:** slab 450 (the arrival, +112) is now 4.5 under the top. Every tier at slab 420's or 450's heights ends 2 or
  more studs west of it (asserted: no slab corner inside a tier).
- **Ceiling:** no star cube over the top tier or within 2 studs of it. A cube hangs to +116.7, which would meet the new
  top.

### Screen maths

| Stop | Piece | Before (v002) | After |
|---|---|---|---|
| +100 | Summit (all) | x 0.077 to 0.383, rows 0.338 to 0.471 | x 0.077 to 0.381, rows 0.344 to 0.507 |
| +100 | lit rim (tier 1) | rows 0.379 to 0.421 | rows 0.344 to 0.404 |
| +100 | moon lantern | on top: rows 0.338 to 0.379, x 0.17 to 0.20 | under the belly: rows 0.463 to 0.507, x 0.13 to 0.16 |
| +100 | share of the target box covered | 0.33 | 0.49 (0.65 of rows 0.35 to 0.50) |
| +93 | Summit (all) | x 0.077 to 0.383, rows 0.263 to 0.412 | x 0.077 to 0.381, rows 0.270 to 0.441 |
| +93 | lit rim | rows 0.304 to 0.371 | rows 0.270 to 0.352 |
| +93 | moon lantern | rows 0.263 to 0.304 | rows 0.396 to 0.441 |
| +93 | share of the target box covered | 0.35 | 0.47 |

The target box is x 0.05 to 0.40, rows 0.30 to 0.50. The level I slabs ("the Steps") sit just right of the Summit at
x 0.35 to 0.44 (+100) and 0.34 to 0.46 (+93).

**Why rows 0.30 to 0.34 at +100 stay empty.** The ceiling is at +120 and the dig cylinder keeps every lead part at ring
64.5 or more. A point at ring 64.5 and +118 (the ceiling's margin) projects to rows 0.31 to 0.35 at +100 (angles 155
to 175), and the crust's own edge (ring 64, +120) is at rows 0.29 to 0.33. The rim's top at row 0.344 is within about
0.02 of the highest row anything outside the dig cylinder can reach there. At +93 the same edge sits 0.08 higher, and
the rim reaches row 0.270, above the target.

**The lit rim against its backdrop.** In every column, the ray just over the rim's top edge meets the dark ceiling band
beyond the crust (ceiling colour, L 0.235 from below). The rim is stone, L 0.747 on its vertical faces and 0.78 from
below: a step of 0.51. The new crust above that band is L 0.425 from below, still 0.32 under the rim. Under the old
moon-dust crust (0.74) this would have tied.

## 3. Style: nebula and stars (the Skeptic, W3)

- **Nebula:** each blob's three rounds (nebula, nebulaLit, nebulaGlow) are now studded (Plastic with Studs, as the
  isles) and their outlines are snapped to a 2-stud voxel step (`sky.nebula.step`), so the edges read as blocky steps.
  The colours (the glow) stay. They are still paint at 0.2 / 0.3 / 0.4 proud, behind the far tower (0.5) and in front
  of the stars (0.15).
- **Star cubes:** each is now a voxel star: three paleNeon bars crossing at the centre, `size` long and 0.4 of it thick
  (snapped to 0.5: 0.5, 1, 1, 1 for sizes 1.5, 2, 2.5, 3). It reads as a stepped plus from every side and keeps the Neon
  glow. Studs were not used, because studs need Plastic and would kill the glow.
- **Star tiles:** each is a flat cross of two paleNeon bars (3 or 4 long, 1 or 1.5 wide).
- **Fit:** a Python copy of the scatter (same rules, 200 seeds) placed all 34 cubes and 22 tiles every time, using
  at most 187 of the 400 tries.

## 4. Near-field rubble (optional, done)

Eight moonstone pieces just outside the dig cylinder (rings 72 to 76), one model each in Props, Afloat, studded. Each
is a stepped voxel round 9 or 10 by 8 or 9, 7 deep, two boxes, each carrying Across = the round's smaller size (8 or
9). The pieces are 7 or more across every way (asserted 6), every corner is 66.8 or more from the axis (asserted 64.5)
and every corner is over the floor (asserted). Each piece
crosses one council stop: there the dirt cuts it, so it sits on the floor line. In the stops below it, it floats higher
up the frame. None is on the left at level I, which would fill the void under the Summit.

| # | Where | Heights | Colour | At its own stop | Higher in the frame at |
|---|---|---|---|---|---|
| 1 | right, 236 | +1 to +10 | stone | +1: x 0.68 to 0.74, rows 0.44 to 0.52 | none |
| 2 | left, 161 | +13.4 to +22.6 | crystalLit | +17: x 0.18 to 0.26, rows 0.46 to 0.52 | +1: rows 0.30 to 0.39 |
| 3 | right, 233 | +26.5 to +35.6 | stoneShade | +32.7: x 0.66 to 0.72, rows 0.49 to 0.52 | +17: 0.35 to 0.44; +1: 0.20 to 0.30 |
| 4 | left, 159 | +40.8 to +51.3 | stone | +43.7: x 0.17 to 0.24, rows 0.44 to 0.52 | +32.7: 0.33 to 0.44; +17: 0.16 to 0.27 |
| 5 | right, 237 | +57.5 to +66.6 | crystal | +60: x 0.69 to 0.74, rows 0.46 to 0.52 | +43.7: 0.30 to 0.39; +32.7: 0.19 to 0.29 |
| 6 | left, 160 | +72.4 to +81.6 | stoneShade | +75.3: x 0.17 to 0.25, rows 0.46 to 0.52 | +60: 0.29 to 0.40; +43.7: 0.12 to 0.25 |
| 7 | right, 234 | +89.4 to +98.6 | stone | +93: x 0.66 to 0.73, rows 0.47 to 0.52 | +75.3: 0.31 to 0.39; +60: 0.16 to 0.25 |
| 8 | right, 239 | +96.5 to +105.6 | stoneShade | +100: x 0.70 to 0.77, rows 0.47 to 0.52 | +93: 0.40 to 0.49; +75.3: 0.23 to 0.33 |

**Colours.** The colours are picked against the sky band each piece sits on: stone 0.75 and crystalLit 0.65 at level
III (back4 0.38, back3 0.32), crystal 0.55 and stoneShade 0.62 at levels II and I (back2 0.22, back1 0.14). Every step is
0.2 or more.

**Things to watch in the captures:**

- Piece 2 at +1 sits between the Heart's right edge (about x 0.21) and the treads' left edge (0.256).
- Piece 3 at +17 may cover the top of the Root Arch's right side (rows 0.42 to 0.44).

Any piece can be moved or dropped in `ConfigB10.rubble`. An empty list builds none.

## 5. Asserts added or changed (Biome10)

- **The Summit:** its rim ends at +118 or under. Every tier stays between `lowest` (+103) and the rim's top.
- **The moon lantern (new hung form):**
  - its chain meets tier `from` and ends inside it;
  - the lantern meets no lower tier;
  - the cap is under that tier;
  - the bottom is over +100 and the top under +118;
  - it is clear of the spiral.
- **Rubble:** every piece is 6 or more across all ways, every corner is 64.5 or more from the axis, and every corner is
  over the floor.
- **Unchanged and re-checked in Python:**
  - all tufts and spots inside their tops;
  - the warm lantern's chain, cap and spiral tests;
  - the treads' pit clearance (67.0 at least);
  - the landing spots with no slab over them;
  - no slab corner in a Summit tier;
  - bulbs at ring 64.2 or more (warm 71.0, moon 86.8).

  All pass. Block and bracket balance: both files balanced, depth 0.

## 6. Value plan with the new soils

Under the VoidIsles preset (vals3 model):

| Surface | L | Steps |
|---|---|---|
| Floor, Slate (158,144,200), lit top | 0.643 | at the horizon: 0.50 over back1 (level I), 0.42 over back2 (level II), 0.26 over back4 (level III's lowest band) |
| Floor, vertical | 0.552 | |
| Crust, Slate (104,100,112), from below | 0.425 | 0.19 over the ceiling band beyond it (0.235) |

So the horizon now reads clearly at every level, and the crust is a dark lid again. The old jobs are gone: the 0.74
moon-dust tie, and the rind's dark band between the crust and the Summit. The rind stays where ruling 4 put it.

**Watch:**

- **Level III treads on the floor line.** The treads are stoneShade, 0.623 on their vertical faces, almost the floor's
  0.643. Where a tread meets the floor line (the strip just under the horizon at +17 and +32.7), the two will not
  separate. The newel (0.75) and the Foot Isle's lower tiers (0.47, 0.32) do separate. If the captures show the stair
  base melting into the floor, a later round could make the treads stoneDark (0.47).
- **No preset change.** The world session's soil test already shows a clear horizon and a popping animal.

## 7. Expected counts

| | v002 (council build) | Fix round 1 |
|---|---|---|
| Parts | 1,082 | about 1,185 |
| Instances | 1,191 | about 1,300 |
| Lights | 7 | 7 (limit 12) |
| Emitters | 22 | 22 (limit 30) |
| Beams | 6 | 6 |
| AnimalSpots | 9 | 9 (8 to 12) |

The parts change by +103:

- **Lead, -3:**
  - Foot Isle +1;
  - Summit tiers +8;
  - hangers -10;
  - loose slabs -3;
  - moon lantern +1 (a finial and a chain for the stand).
- **Star cubes, +68:** 34 x 3 bars.
- **Star tiles, +22:** 22 x 2 bars.
- **Rubble, +16:** 8 x 2 boxes.
- **Nebula, 0:** same box count; only the snap and the studs change.

## 8. Not done or out of scope

- **WorldConfig's B10 banner (lines 1206 to 1210)** still says "the Summit Isle lifted to +105 ... with the moon lantern
  and loose slabs". This round may touch only ConfigB10, Biome10 and BiomeAmbience, so the line is left for the world
  session.
- **Spec v002** is not rewritten. This note is the change record.
- **Not run.** The first `Dev.run("biome", 10)` is the compile check.
