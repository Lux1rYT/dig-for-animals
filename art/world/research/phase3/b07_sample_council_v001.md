# Biome 7, Upside Outback, first build: blind council (2026-12-08)

- **Method:** Standard tier, three fresh blind seats (Art Director, Player Advocate, Skeptic), the same ten-frame set
  and rubric as biome 6, evidence `b07_sample_council_evidence_v001.md`, median per criterion.
- **Build:** spec v002 (`b07_upside_outback_spec_v002.md`, from v001 and critique v001's 4 blockers, 6 majors and
  10 minors, with the world session's rulings), `gen/ConfigB07.luau`, `gen/Biome07.luau`. Built first time in the world
  place: 1,414 parts, 1,614 instances, 10 lights, 20 emitters, 9 AnimalSpots. BiomeBuild's new `untiledCliffs` key:
  biomes 5 and 6 rebuilt with it to the same signatures.
- **First check run:** two hung fence posts touched the windmill's footing plates (`propOverlaps`); runs 1 and 2 moved
  to 191-202 and 158-166. Then: ALL CHECKS PASS, self-test 8 of 8, `B7.cutRisks` 0, FloorEdges clear L1-L3.
- **Neon:** the horizon band (200,136,40) rendered lemon yellow; (204,112,26) renders warm gold (measured at +100) and
  went to the horizon and the shaft cores before the captures.
- **Frames:** `art/world/screens/drop_b07_v001/hud/`, sheet `DROP_b07_sheet_hud_v001.jpg`.

## Scores

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 |
| Player Advocate | 1 | 2 | 1 | 1 | 1 | 1 | 6.3 |
| Skeptic | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 (the seat wrote 5.8; its own scores sum to 12) |
| **Median** | **1** | **1** | **1** | **1** | **1** | **1** | **5.0** |

## What all three seats say

- **The middle level works:** the wheel, the sun and the bottle tree on the sky band (+60, +43.7, +32.7).
- **The lowest level is an empty cream wall** (+17, +1): the white cloud wall with faint billows reads as nothing.
- **The top level is crowded and muddy** under the game's crust; the ute reads as a flat green box.
- **Smooth balls** (the tree's crown, the wheel's hub) clash with the stepped voxel clouds (two seats).

## Fix round 1 (the one round the process allows)

- The cloud wall's face in a mid sky blue `skyWall` (122,196,240) with white stepped billows (`cloud` over
  `cloudShade`), so level III reads as sky with clouds; the backing behind each sun shaft in `skyDeep` (60,150,220).
- The ute in rust red (196,74,50).
- Colours only: no geometry changed, all checks pass again. Backups `art/world/versions/*_pre_fix1_2026-12-08.luau`.
- Left for later: the crown's balls (replacing them with boxes would put horizontal edges into level II's band; a
  voxel crown needs a design pass), the top level under the crust.

## Re-score after fix round 1 (`b07_fix1_council_evidence_v001.md`, frames `screens/drop_b07_v002/`)

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 2 | 1 | 1 | 1 | 1 | 6.3 |
| Player Advocate | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| Skeptic | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 |
| **Median** | **1** | **1** | **1** | **1** | **1** | **1** | **5.0** |

- Median 5.0, unchanged; the seats' mean 5.4 to 5.7. Nothing got worse. The process for 7-10 (one fix round) ends here.
- The blank-wall complaint is gone as such (now "empty sky with sparse clouds").
- **What all three still say, for a later design pass:**
  - the top-level stops: the game's crust and a cluttered hanging band, with no single readable focal point (the
    windmill's lamp and tank are lost among the homestead, mesa, ute and gum clumps);
  - the sun shafts read as flat opaque yellow bars, not light (the opaque cores critique v001 asked for);
  - smooth primitives (the tree's balls, the plain wheel ring) against the stepped voxel clouds.
- Before and after: `screens/drop_b07_v002/B07_fix1_before_after_v001.jpg`.

## Design pass (Max: "Fix biome 7 first", 2026-12-08) and re-score

- **Changes:** level I's focal point is the windmill's lamp globe (9 across, was 6; its light 2.2, was 1.2); the hung
  band thinned (the mesa out, four of seven gum clumps out); the sun shafts as light (a 1.5-stud core, was a 6-stud
  opaque bar, in a sleeve at 0.7 transparency, was 0.55; the glowing gap stays the anchor); the tree's crown as cubes
  turned 45 degrees (Round), not balls. 1,320 parts, 9 lights, 20 emitters. All checks pass, self-test 8 of 8,
  `cutRisks` 0, edges clear L1-L3. Backups `versions/*_pre_design1_2026-12-08.luau`.
- **Frames:** `screens/drop_b07_v003/`; all three rounds side by side `B07_rounds_before_after_v001.jpg`.

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 2 | 1 | 1 | 1 | 1 | 6.3 |
| Player Advocate | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 |
| Skeptic | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 |
| **Median** | **1** | **1** | **1** | **1** | **1** | **1** | **5.0** |

- **Unchanged at 5.0** (mean 5.4; the rounds' means 5.4, 5.7, 5.4). No seat calls the shafts bars any more ("milky
  glow"), but the turned cubes read as "smooth faceted low-poly", not studs.
- **What all three still say:** the top-level stops are a muddy beige ceiling with small props of the same value (the
  land's underside is tan, the props tan, olive and red), under the game's crust; the bright sky only shows from the
  middle level down; the wheel and tree get cropped by the HUD band at the deep stops.
- **My read:** the lever is level I's value structure, not more props: the land's underside and the props sit in one
  value band. A darker red-earth underside (the outback's soil) with the props light would give the step every seat
  asks for. The crown wants studded boxes, not turned cubes.

## Last pass (Max: "One last pass", 2026-12-08) and re-score

- **Changes:** the land's underside in red earth `ceiling` (158,78,52) (was sand (196,169,136)), the ute cream
  (236,232,220); the tree's crown as level studded Plastic boxes marked Foliage (the world session's ruling: foliage
  hanging in open air is exempt from rule 2; the cut rule still holds). All checks pass, `cutRisks` 0, edges clear.
  Backups `versions/*_pre_design2_2026-12-08.luau`. Frames `screens/drop_b07_v004/`; all four rounds
  `B07_four_rounds_v001.jpg`.

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 2 | 1 | 1 | 1 | 1 | 6.3 |
| Player Advocate | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| Skeptic | 1 | 1 | 1 | 1 | 1 | 1 | 5.0 |
| **Median** | **1** | **1** | **1** | **1** | **1** | **1** | **5.0** |

- **Final 5.0** (rounds 5.0, 5.0, 5.0, 5.0; means 5.4, 5.7, 5.4, 5.7). The hand-over follows (Max).
- **Still named:** the top-level stops (the game's crust and floor take most of the frame; the windmill root reads as
  beams; the homestead and ute small and unreadable), the shafts still faint or slab-like, the deep stops crop the wheel.
- **Lesson for 8-10:** biome 7's concept puts its best material (the sky) below level II, and level I shows the
  underside of things; a biome's top level must carry its identity on its own. Rounds of colour fixes did not move the
  median; the lever is the design of level I, set in the spec.
