# CP3a council, round-3 pictures (2026-12-02)

## Method

- **Council:** LihFolk Council, Standard tier, with one blind `council-member` seat per lens (Art Director, Player
  Advocate, Skeptic) and per biome: 12 seats.
- **Inputs:** each seat got `cp3a_council_evidence_v002.md` and only its biome's pictures in
  `art/world/screens/cp3_fix3/`, plus the hub rim-down view (15 to 18 pictures). The pictures were taken 08:41 to
  09:07 from the fix-round-3 build, the world place as saved at 08:38.
- **Score:** world rubric W1 to W6, weights 3/3/2/2/1/1. Score = sum(weight x median) / 24 x 10. Bar 8.5.
- **Pictures seen:** every seat reports seeing all of its pictures (round 2 lost pictures with 61 per seat).
- **Calibration:** the sheet gives the same CP2 anchor as round 2 (5.8), and not round 2's scores.

## Seat scores (W1 W2 W3 W4 W5 W6)

| Biome | Art Director | Player Advocate | Skeptic |
|---|---|---|---|
| Blossom Valley | 1 1 2 1 1 1 (5.8) | 1 1 2 1 1 1 (5.8) | 1 1 2 1 1 1 (5.8) |
| Crystal Falls | 2 1 2 2 1 2 (8.3) | 1 1 2 2 1 1 (6.7) | 1 1 2 2 1 1 (6.7) |
| Wafer Cliffs | 1 2 2 1 1 2 (7.5) | 1 1 2 1 1 1 (5.8) | 1 1 2 1 1 1 (5.8) |
| Glow Circuit | 1 1 2 1 1 2 (6.3) | 1 1 2 2 1 2 (7.1) | 1 1 2 2 1 2 (7.1) |

- Gates: no seat failed a gate. G1, G3 and G4 pass where judged; G2, the main path, was mostly "not evidenced",
  because the biomes are scenery and the floor is a stand-in.
- All twelve seats rate their confidence Medium.

## Result (medians)

| Biome | W1 | W2 | W3 | W4 | W5 | W6 | Round 3 | Round 2 | CP2 |
|---|---|---|---|---|---|---|---|---|---|
| Blossom Valley | 1 | 1 | 2 | 1 | 1 | 1 | **5.8** | 5.8 | 5.8 (biomes 1-2 and the hub together) |
| Crystal Falls | 1 | 1 | 2 | 2 | 1 | 1 | **6.7** | 7.1 | |
| Wafer Cliffs | 1 | 1 | 2 | 1 | 1 | 1 | **5.8** | 5.0 | |
| Glow Circuit | 1 | 1 | 2 | 2 | 1 | 2 | **7.1** | 7.9 | |

**What moved:**
- **W3, cohesion, is 2 in all four biomes and from every seat.** In round 2, Wafer Cliffs had 1. The palette work held:
  Wafer Cliffs down to two candy accents, each biome owning its accents, Blossom Valley's value step.
- **W1 and W2, composition and navigation (the two weight-3 criteria), stayed at 1**, except one Art Director's W1 = 2
  for Crystal Falls and W2 = 2 for Wafer Cliffs.
  - Glow Circuit's W1 fell from 2 to 1: two round-2 seats had given 2, and no round-3 seat did.
- **W6, scale:** Glow Circuit went up to 2; Crystal Falls went down to 1.

## What the seats say (round 3)

**All 12, every biome: the first view from the top floor is still weak.**
- **Proportions of the top views:**
  - About 45 to 60% of each top view is flat stand-in floor.
  - The band above takes the top third.
  - The biome is a thin strip at the horizon.
- **The compass pieces read as small:**
  - Measured from the camera they are 6.6 to 11 degrees tall, above the vault's 3-to-5-degree landmark minimum.
  - The seats still call them "small slivers at the horizon", "specks" and "a small, low strip".
  - One Skeptic: "the measured 6.6 to 14.8 degree pieces read as specks".
- **The raised views are strong:** the same biomes are called strong from the bottom and middle floors.
  - "Striking and cohesive when you look up from the bottom" (PA, Glow Circuit).
  - "A cohesive, appealing biome whose best views are not the first view" (Skeptic, Blossom Valley).
- **Navigation (W2):**
  - The four top views carry the identical name plate, so "N, E and W look alike".
  - Seats ask for one plate, or "a different banner per side".
  - The directions are told apart in the raised views.

**Fixes the seats name:**
- **"Raise the floor-to-strip ratio by lowering the pit floor or tilting the top camera up"** (AD, Blossom Valley).
  Several others ask for the first view not to "rely on the dig-down view".
- **Distinct plates or banners per direction**, instead of four identical plates.
- **Biome by biome:**
  - Blossom Valley: break up the pink-on-pink values.
  - Glow Circuit: separate the values; it reads as one blue in about two value bands.
  - Wafer Cliffs: fill the empty shelf bands.
  - Crystal Falls: fill the empty wall band between the terrace and the ceiling.

## Conclusion

Three fix rounds are done, the most the plan allows. The bar is not met. The structure-level cause is now clear, and
the round-3 measurements isolate it:
- Every landmark in the strip that the top floor can see measures well past the vault's size rule, yet all twelve
  seats still read that first view as thin.
- More or bigger props inside a strip of about 24 studs do not change a frame that is half floor.
- The lever is where the player stands and looks on entering a biome: the camera, or the dig depth. That is a game
  design decision for Max (see `art/world/CP3A_REPORT.md`).
