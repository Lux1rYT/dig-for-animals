# Biome 9, Cheddar Moon, first build: blind council (2026-12-11)

- **Method:** Standard tier, three fresh blind seats (Art Director, Player Advocate, Skeptic; sonnet), the ten-frame
  set and rubric as before, evidence `b09_sample_council_evidence_v001.md`, median per criterion.
- **Build:** spec v001 (a value plan per level first), critique v001 (2 blockers, 3 majors, 12 minors), spec v002 and
  the code with the world session's rulings (BiomeBuild's shell, the broken side as paint, stepped voxel rounds, one sky
  body, no AnimalSpot on the wedge's top). It compiled and built first time in the world place: 1,072 parts, 1,314
  instances, 8 lights, 21 emitters, 9 AnimalSpots. ALL CHECKS PASS, self-test 8 of 8, `B9.cutRisks` 0, FloorEdges clear
  L1-L3. Biomes 1-8 unchanged (B01 has the separate "Move the three" turns).
- **Frames:** `art/world/screens/drop_b09_v001/hud/`, sheet `DROP_b09_sheet_hud_v001.jpg`.

## Scores

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 2 | 2 | 1 | 1 | 1 | 7.1 |
| Player Advocate | 1 | 1 | 2 | 1 | 1 | 2 | 6.25 |
| Skeptic | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 |
| **Median** | **1** | **1** | **2** | **1** | **1** | **1** | **5.8** |

- **5.8, under the bar of 8.5.** Seats' mean 6.1. W1, W4 and W5 are 1 from all three seats.

## What the seats say

- **Works:** the cream wedge changes per level (summit, the row of three houses, the Big Hole), and with the tilted
  Hotel stack it makes "wedge left, Hotel right, space beyond" in the fall and pass frames. One consistent
  yellow, cream, rind and blue set. The warm glow at the Big Hole (stopIII_1) and the blue space are the best moments.
- **Weak (all three):**
  - **Flat, compressed value:** "yellow, yellow and more yellow"; the cheese wall is evenly bright with no falloff,
    so nothing leads and the animal has no pull.
  - **The top-level stops** (stopI_100, stopI_93): crust and dirt fill the frame; the summit is a pale flat slab at the
    left edge and the two stops look the same; nothing says which level.
  - **The holes read as flat stickers:** the same brown blob repeated on the wedge and the wall, no depth or rim
    shading, little size variety. The right wall is one checker tile with faded holes (stopII_60, stopII_75).
- **Single seats:** the Hole Hotel sits against the HUD's right band; the blue ladders and lanterns clash (Skeptic);
  the animal stand-in has weak separation from the brown floor (fixed, not the biome's).

## First fixes the seats name

- AD: a value anchor at the animal's spot; dim the right wall a step.
- PA: put the summit and the Hotel inside the clear frame at level I.
- Skeptic: holes with real depth (recessed or protruding, rim shading, varied sizes); then lift the level I stops.

## Next

Fix round 1 (of at most two): value and light, holes with depth, level I identity, the right wall. Then the same
council again.

## Fix round 1 (2026-12-11)

- **Changes** (`b09_fix1_changes_v001.md`): the wall darker (about 0.65 / 0.63 / 0.565) with no tile, the ceiling
  darker, holes with a lit lip and a two-tone inside in 9 to 26 sizes, a bigger summit house with warm windows, a bigger
  lantern, the far moon at levels I and II, the Hotel lighter and leaning out of the HUD, three lit houses on the right
  wall, Contrast 0.28, 11 lights. Built first time; all gates pass. Frames `screens/drop_b09_v002/`, evidence
  `b09_fix1_council_evidence_v001.md`, three fresh blind seats.

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 2 | 1 | 1 | 1 | 1 | 6.25 |
| Player Advocate | 1 | 2 | 2 | 1 | 1 | 2 | 7.5 |
| Skeptic | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| **Median** | **1** | **2** | **2** | **1** | **1** | **1** | **7.1** |

- **7.1** (from 5.8). W2 and W3 now 2. W1, W4 and W5 still 1 from all seats.
- **Still weak:** the top-level stops (a thin band between crust and floor); the wedge face a flat, over-bright cream
  plane with near-identical holes; the right wall beyond the Hotel plain amber; the brown floor "kills the mood" (PA).
- **Finding:** the frames used the generic brown for the floor and the crust. The game draws the stop floor in the
  biome's soil and the crust in the soil of the biome above (DropController, FloorLooks.soil). Biome 9 has no soil yet;
  the crust over it is Star Side's Slate (175,182,212). Round 2 frames show the real crust and the world chat's proposed
  biome 9 soil, pale moon dust (Limestone 236,222,178), for Max to pick.

## Fix round 2 (2026-12-11), the last allowed

Built: wedge cream about 0.80, wall 0.66 / 0.64 / 0.575 untiled, right-wall holes and rind bands, the big level I lantern
on strings (string ring 69 -> 70 for the 64-stud emitter rule). ALL CHECKS PASS, cutRisks 0, edges clear; 1,444 parts,
12 lights, 22 emitters. Frames `screens/drop_b09_v003/` with the real crust (Star Side's Slate) and the proposed pale
moon-dust floor (Limestone 236,222,178). Fresh blind seats.

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Score |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 2 | 2 | 2 | 1 | 1 | 7.92 |
| Player Advocate | 1 | 1 | 2 | 1 | 1 | 1 | 5.83 |
| Skeptic | 1 | 1 | 2 | 1 | 1 | 1 | 5.83 |
| **Median** | 1 | 1 | 2 | 1 | 1 | 1 | **5.83** |

History 5.8, 7.1, 5.8. W2 fell from 2 to 1 on two fresh seats; W3 is now 2 on every seat.
- **All three seats:** the pale floor fills half of every stop at about the cheese's own value, so the animal has no
  value step behind it (AD: "put a strong value anchor behind and around the animal ... darken the floor tone").
- **Still:** level I is a thin band under the crust; the right wall repeats the hole sticker; no landmark sits behind
  the animal.
- **Soil test, unscored:** the same stops on a dark moon-rock floor (Slate 104,100,112) give the split the AD names:
  a dark floor, bright cheese above, the animal popping. `screens/drop_b09_v003/DROP_b09_soil_compare_v001.jpg`.
  The soil is Max's pick (GameConfig FloorLooks.soil), not a fix round.
