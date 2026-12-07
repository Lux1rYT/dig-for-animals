# Biome 5, Sudsy Springs, after fix round 1: blind council (2026-12-05)

- **Method:** Standard tier, three fresh blind seats (Art Director, Player Advocate, Skeptic). Each saw the same ten
  frames with the HUD zones marked, and the evidence sheet `b05_fix1_council_evidence_v001.md`. The world rubric
  W1-W6, weights 3/3/2/2/1/1; median per criterion (quality-score rule).
- **Frames:** `art/world/screens/drop_b05_v002/hud/`: one fall, one pass, and stops at +110, +98, +60 and +17 with a
  4-stud animal stand-in, each stop twice:
  - **today's camera** (12 back, about 5 up, looking slightly down at the animal);
  - **the game's tilted camera** (`GameConfig.Drop.camera.landTilt = 15`, in the game-code chat's test build): the
    same pose swung down 15 degrees round the animal's middle, about 2 studs over the dirt, 12.4 back, looking level.
    `gen/DropShots.stopPose` copies the game's formula.
- **Sheets:** `DROP_b05_sheet_hud_v002.jpg` (today's camera) and `DROP_b05_sheet_tilt_hud_v002.jpg` (tilted).
- **Hard gates:** WorldChecks ALL CHECKS PASS, self-test FOUND 8 of 8, `cutRisks` 0. Biome 5: 1654 parts, 2094
  instances, 8 lights, 29 emitters.
- An earlier round (A) scored today's camera at 5.8 (AD 5.8, PA 6.3, SK 5.8). Its tilted frames used a proposal pose
  ("aim at the animal's top") that the game did not adopt; they are in `superseded_aimtop/` and are not scored here.
  Two defects that round found were fixed before round B (a beige steam stain; the towel read as a flat violet slab).

## Scores

Today's camera:

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| Player Advocate | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| Skeptic | 1 | 1 | 2 | 1 | 1 | 1 | 5.8 |
| **Median** | **1** | **1** | **2** | **1** | **1** | **1** | **5.8** |

The game's tilted camera:

| Seat | W1 | W2 | W3 | W4 | W5 | W6 | Total |
|---|---|---|---|---|---|---|---|
| Art Director | 1 | 2 | 2 | 1 | 2 | 1 | 7.5 |
| Player Advocate | 2 | 2 | 2 | 1 | 1 | 1 | 8.3 |
| Skeptic | 2 | 1 | 2 | 1 | 2 | 1 | 7.5 |
| **Median** | **2** | **2** | **2** | **1** | **2** | **1** | **8.8** |

- Today's camera: 5.8, unchanged from the sample (v001). The bar is 8.5. Not met.
- Tilted camera: 8.8 by the median rule, which meets the bar. Read it with care:
  - No seat alone reached 8.5 (7.5, 8.3, 7.5). The per-criterion median lifts the total because each seat gave a 1
    on a different criterion.
  - W1, W2 and W5 are each 2 on a 2-to-1 vote. One seat changing its mind on W1 or W2 drops the total to 7.5.
  - W4 (light and mood) is 1 from every seat.
  - No spread of 2 points on any criterion, so no re-check was needed.
- The fix round moved nothing under today's camera. All of the gain comes with the tilted camera, so the score holds
  only if the game keeps `landTilt` 15.

## What all three seats say

- **The tilt is what works.** At II (+60) and III (+17) the tilted frames show the tub, the bottles, the cascade and
  the arches together.
- **Stop I at +110 is the weakest frame** in both sets: dirt, the crust, and a thin strip of foam-ball tops and lamp
  discs. The slot between the dirt and the crust is 10 studs whatever the camera does. The fix is in the game:
  `Drop.reach intoStuds` 10 to 20-25 (a call for Max).
- **The animal hides the landmark at the tilt.** The tub sits on the camera's line through the animal, so at +110,
  +98, II and III the stand-in covers the tub basin or the foam crown behind it.
- **The light is still flat (W4 1).** The seats ask for a warm glow and steam glow low down, and a hint of the lava's
  warmth, so each level has its own look.
- **The tap is pale.** The tap and cascade read as a pale mint pillar against the mint wall.

## Defects the seats found

- The hanging lamp shades and soap-dish tops read as grey ovals against the mint at +110 and +98 (Skeptic, confirmed
  in `DROP_b05_stopI_110_a4.jpg`).
- The striped towel on its rail (left, +98 and +110 tilted) still does not read as a towel to the Skeptic.
- Thin white lines at the top of the strip in the +110 frame (Skeptic; they are shelf and rail edges seen edge-on).
- The tub base reads as a box where the dirt cuts it (Art Director). At III the dirt buries it to half height, which
  is expected.

## Changes the seats suggest (not done; one fix round was agreed)

1. Raise the top level near the crust: a ring of props 8 to 14 studs tall on the top-level ledge, and one taller piece
   in line with the tub, so +98 and +110 show silhouettes, not a white row.
2. Light: warm under-glow and steam glow at II and III, a stronger value step between the levels, brighter foam and
   lamps; the cascade bluer to part it from the wall.
3. Move the lead off the camera line, or make it wider or taller than the animal, so the animal does not hide it.
4. Small props just above each level's dirt heights, so the strip beside the animal is never bare.

## Fix round 1 (what changed before this score)

- The cliff of terrace 2 in a darker mint (`cliffColors`, `cliffLow`), for a value step low down.
- A front band of foam heaps on the tub (`lead.front`) and foam under the ceiling (`lead.ceilingFoam`), so the
  landmark reaches the top level.
- Bath bombs: plain violet with a white glint (`bombGlint`), no Neon, which ends the hot-pink dots.
- Warm light under the tub (`underLight`), a brighter drain light, white steam over the tub, the drain and the tub's
  middle (29 emitters).
- Mid-wall props: a soap-dish ledge and a towel shelf on the wall, two gallery towels, towel stripes; the soap wall
  facing 135 degrees in white and a darker tile.
