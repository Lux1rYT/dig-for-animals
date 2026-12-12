# Biome 6, Ember Core, after fix round 1: blind council (2026-12-07)

- **Method:** Standard tier, three fresh blind seats (Art Director, Player Advocate, Skeptic), the same ten frames and
  rubric as round 0, evidence `b06_fix1_council_evidence_v001.md`. Median per criterion.
- **Frames:** `art/world/screens/drop_b06_v002/hud/` (sheet `DROP_b06_sheet_hud_v002.jpg`); before and after:
  `drop_b06_v002/B06_fix1_before_after_v001.jpg`.
- **The fix round (master chat on Max's behalf, 2026-12-07):**
  - the crucible: a dark iron belly (`crucible` 84,62,60), a Neon foot and hot band, and a pour stream (Neon, cream
    core) from its foot to the dam's crest, with a light on it (light 11 of 12);
  - the EmberCore preset: Contrast 0.05 to 0.15, Saturation 0.08 to 0.22, a warmer ambient (222,188,168), the haze
    thinner (Density 0.22 to 0.14, Haze 0.2 to 0.1), bloom 0.7 to 0.8; lava (255,118,36);
  - the colonnades: every second column in `basalt` (92,70,66) and a Neon seam up each column's face (0.2 proud);
  - the foundry wall warmer (`ashRock` 150,106,90); the low and tall spires' points oreNeon.
  - Backups: `art/world/versions/*_pre_fix1_2026-12-07.luau`, `BiomeAmbience_pre_b06fix1_2026-12-07.luau`.
- **Hard gates, all pass:** ALL CHECKS PASS, self-test 8 of 8, `cutRisks` 0, FloorEdges clear L1-L3. 2,202 parts,
  2,656 instances, 11 lights, 25 emitters.

## Scores

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 1 | 1 | 1 | 1 | 2 | 5.4 |
| Player Advocate | 1 | 1 | 2 | 2 | 1 | 1 | 6.7 |
| Skeptic | 1 | 2 | 2 | 1 | 1 | 2 | 7.5 |
| **Median** | **1** | **1** | **2** | **1** | **1** | **2** | **6.3** |

- 6.3 against the bar of 8.5: **not met**. Round 0 was 5.8 (seats 7.1, 5.8, 5.8; mean 6.2); now the seats' mean is
  6.5. A modest gain.
- The seats are noisy: the Art Director went from 7.1 to 5.4 on frames that improved on the points it named. No
  criterion has a 2-point spread, so no re-check.
- W1 is 1 from every seat in both rounds: the top-level stops.

## What changed and what did not

- **Fixed, no seat raises it again:** the blank colonnades (now read as columns), the grey "concrete" wall.
- **Better, split vote:** the light (Player Advocate W4 2: "strongly hot, striking"; the other two say tuned, one
  narrow dark red-orange band of values).
- **Still the weak point, all three:** the top-level stops (+100, +93). The game's crust and dirt fill most of the
  frame; in the strip left the crucible is small and far (ring 98, about 100 studs away), and the dark spires merge
  into one silhouette. Two seats also name the repeating brick tile on the low wall.

## Options for Max

1. **Accept biome 6 and go on with 7 to 10** (the lessons go into the brief). Biomes 1-4 also stand under the bar
   (5.8 to 8.3).
2. **One more fix round on level I only** (recommended): a bigger, brighter crucible within its +101 to +118 slot, the
   backdrop's Ember Line glowing behind the spires, lighter warm spire bodies so they stop merging, and a break in the
   low wall's tile. Small config changes, then the same captures and a re-score.
3. **A game-side change** for level I (the game-code chat's): the shallowest level I stop is 20 studs under the
   ceiling; the crust overhead is the game's.
