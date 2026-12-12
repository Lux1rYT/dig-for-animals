# Biome 6, Ember Core, first build: blind council (2026-12-07)

- **Method:** Standard tier, three fresh blind seats (Art Director, Player Advocate, Skeptic). Each saw the same ten
  frames with the HUD zones marked, and the evidence sheet `b06_sample_council_evidence_v001.md`. The world rubric
  W1-W6, weights 3/3/2/2/1/1; median per criterion (quality-score rule).
- **Frames:** `art/world/screens/drop_b06_v001/hud/`, at the game's stop camera (`landTilt` 15, `landSide` 5) with a
  4-stud animal stand-in: stops at +100, +93 (level I), +75.3, +60, +43.7 (II), +32.7, +17, +1 (III), one fall
  (shovel +80 before a +17 stop) and one pass (shovel +95, no dirt). Sheet: `DROP_b06_sheet_hud_v001.jpg`.
- **Build:** spec v003 (`b06_ember_core_spec_v003.md`, the critique's 28 items answered), `gen/ConfigB06.luau`,
  `gen/Biome06.luau`. It built first time in the world place: 2,189 parts, 2,642 instances, 10 lights, 25 emitters,
  11 AnimalSpots.
- **Hard gates, all pass:** WorldChecks ALL CHECKS PASS, self-test FOUND 8 of 8, `B6.cutRisks` 0, FloorEdges L1/L2/L3
  clear for B01-B06. The first check run flagged 44 wall-paint models (BlackWall, FoundryWall, VentBay) as buried: the
  audit's ray from above meets the terrace over them first. They now carry `LF_AllowBury`, as the earlier biomes'
  wall pieces do. Biomes 1-5 are unchanged (same signatures). Shared changed as expected (bottom cap under biome 6).

## Scores

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 2 | 2 | 1 | 1 | 1 | 7.1 |
| Player Advocate | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| Skeptic | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| **Median** | **1** | **1** | **2** | **1** | **1** | **1** | **5.8** |

- 5.8 against the bar of 8.5: **not met**. The same as biome 5's first sample (5.8), which reached 8.8 after one fix
  round.
- Only W2 splits (2 / 1 / 1). No spread of 2 points, so no re-check was needed.
- W3 (style cohesion) is 2 from every seat: black brick, orange glow, iron and the violet crown hold together.

## What all three seats say

- **The top-level stops (+100, +93) are the weakest.** The game's crust and dirt take 60-70% of the frame (not the
  biome's). In the strip left, the Great Crucible reads as a pale grey-pink blob with no glow, and the lava ring as a
  thin orange stripe.
- **The light is muddy (W4 1 from all).** Dark brown on brown, little saturated brightness. The lavafall cores, the
  dam's sluices and the pass frame are the exceptions. The grade is the flattest of all six biomes: Contrast 0.05,
  Saturation 0.08 (the others use 0.12 to 0.25).
- **The two colonnades on level III are blank slabs** (stops +17 and +1, the fall): two plain tan boxes, about a
  quarter of the frame each side of the dam.
- **The best views are the deep stops and the fall.** From +44 down the dam's three sluices sit behind the animal
  with the lavafalls and the crown either side; the pass frame (lava ring, dam, cracks) is strong.

Single-seat findings:
- the middle level's grey foundry wall reads as unlit concrete (Player Advocate);
- the maroon spires are plain slabs (Skeptic);
- two white lines on the pass frame's floor read as debug lines (Art Director, Skeptic). They are the bottom cap's
  teaser cracks of the next biome (Shared, under the open pit), not Ember Core's;
- the ladle and lantern at the left of +33 read as unfinished blobs (Skeptic).

## Proposed fix round (for Max's call)

1. **Crucible:** a hot emissive core and rim (Neon in the cream-orange glow), a more saturated iron, and a visible
   pour stream, so it holds the +100 and +93 frames.
2. **Grade and glow:** raise the EmberCore preset to about Contrast 0.14, Saturation 0.2 and brighten the lava ring's
   glow, so it reads hot, not muddy.
3. **Colonnades:** break each slab into single basalt columns of stepped heights with vertical glow seams. Vertical
   pieces pass the edge rule; the tops stay in the +40.7 to +44 window.
4. **Foundry wall and spires:** a warmer wall tone with flat glow seams (0.6 proud at most), and a stepped tip or
   ember band on the spires.
5. Then the same captures and a re-score.

Not the biome's: the dirt floor has no Ember Core soil yet. A dark ash Basalt or the built-in CrackedLava material is
the obvious pick for the game-code chat's `FloorLooks.soil.byBiome[6]` once Max has seen the biome.
