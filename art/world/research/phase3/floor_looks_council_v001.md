# The dig view with four floor looks: blind scores (2026-12-02)

- **Asked by:** the master chat, for Max's map-direction test (vault: `Dig for Animals - Map Direction (vertical vs
  horizontal)`).
- **Captures:** made by the game-code chat in its dev place, in `art/scripting/floor_looks/`. There are 48 frames:
  Blossom Valley and Glow Circuit, top, middle and bottom of the band, desktop and phone. The camera is the default
  player camera, level, facing the lead (south).
- **Method:**
  - Quick tier: one blind seat per biome (lens: Skeptic).
  - Each seat saw all four looks together, under neutral labels: A = V0, B = V1, C = V2, D = V3. The labelled
    copies are in `floor_looks_blind/` and the evidence sheet is `floor_looks_council_evidence_v001.md`.
  - The world rubric W1 to W6, weights 3/3/2/2/1/1, total = weighted sum / 24 x 10.
- One pass, no fix rounds.

## Scores

| Look | Blossom Valley W1-W6 | Total | Glow Circuit W1-W6 | Total |
|---|---|---|---|---|
| V0 today's floor (A) | 2 2 2 1 0 1 | **7.9** | 2 2 1 2 0 2 | **8.3** |
| V1 dirt + low shaded rim (B) | 2 1 1 1 1 1 | 5.4 | 1 1 1 2 1 2 | 6.3 |
| V2 shading up the whole wall (C) | 0 0 1 0 0 1 | 1.3 | 0 0 0 0 0 1 | 0.4 |
| V3 small floor + rail (D) | 2 1 2 1 2 1 | 7.5 | 2 2 1 2 1 2 | **8.3** |

The seats' rankings:
- Blossom Valley: V0, V3, V1, V2.
- Glow Circuit: V3, V0, V1, V2. V3 and V0 tie on points; the seat put V3 first on its causes.

## What the seats name as the cause

- **V0:**
  - The whole band is in view, and the lead (the blossom tree, the gate and portal) is never blocked.
  - The floor is a flat field with no edge, depth or scale cue: salmon in Blossom Valley, near-black in Glow Circuit.
    It reads "as a void, not ground" (W5 = 0 in both).
  - The Glow Circuit seat took its black floor for a render fault. It is the designed dig colour (luminance 0.018),
    the near-black floor question that has waited for Max since CP3a.
- **V1:**
  - The 6-stud rim cuts a dark band across the lower terrace and the base of the lead. From the top floor it hides
    the lower terrace's trees and the gate's bottom edge (W2 = 1).
  - The orange-brown floor clashes with Blossom Valley's pink (W3 = 1).
- **V2:** the brown shading fills about 80 to 100% of every frame, so no landmark and no sign shows (W1 = W2 = 0).
- **V3:**
  - The lead stays in view and the rail is a depth cue (W5 = 1 to 2).
  - In Blossom Valley the rail crosses the terrace and hides the next-biome sign in the bottom frames (W2 = 1). On a
    phone the rail is busy.
  - Neither seat could tell from the pictures what lies beyond the rail, or whether a player can fall.

## Limits (read before using the numbers)

1. **A coarser instrument than CP3a's.**
   - One Skeptic seat per biome, not the median of three lens seats.
   - Both seats judged from the contact sheet only, although the prompt listed the full-size frames.
   - The order is clear at the ends (V2 last in both, by far). Between V0 and V3 the margin is within one seat's
     noise.
2. **Not the same evidence as the CP3a scores (5.8 and 7.1).**
   - CP3a's seats saw 38 views per biome: all four directions, the top-floor strip, close-ups and phone.
   - Here every frame faces the lead, the best direction. So 7.9 and 8.3 are not a jump from 5.8 and 7.1. They show
     that the camera direction and the depth decide the score more than the floor's look does.
3. Edit-mode captures with no HUD. A phone HUD covers the bottom of the frame, where the floor and rims are.

## The world chat's read

- The floor look is not the lever. Today's floor and the small floor score about the same and well above the brown
  looks.
- A rim or wall shading that blocks the band costs more than it gives (V1 -2.5 and -2.0, V2 about -7).
- What V0 lacks is a floor that reads as ground (W5 = 0 in both biomes), and V3 is the only look that adds a depth
  cue. An untested middle way: V1's ground without the rim, in a muted brown per biome.
