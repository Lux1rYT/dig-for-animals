# CP3a council, round-2 pictures (2026-12-02)

Method: LihFolk Council, Standard tier. Three blind `council-member` seats (Art Director, Player Advocate, Skeptic),
each given only `cp3a_council_evidence_v001.md` and the 61 pictures in `art/world/screens/cp3_fix2/` (taken
2026-12-02 00:43 to 01:47 from the build rebuilt at 23:53, with the leaderboard swap in the hub). World rubric W1-W6,
weights 3/3/2/2/1/1, score = sum(weight x median) / 24 x 10, bar 8.5. Medians per criterion across the seats.

## Pass 1: one seat over all 61 pictures

The pass worked for Wafer Cliffs (b03) and Glow Circuit (b04): every seat saw their pictures. It failed for Blossom
Valley (b01) and Crystal Falls (b02): with 61 images, each seat's context purged the first-opened pictures.
- The Art Director re-viewed 4 of the 32 b01/b02 pictures.
- The Player Advocate lost 18 pictures and re-viewed 4.
- The Skeptic never had b01 in view (its b01 scores are placeholders at 1) and saw 6 of the 17 b02 pictures.

Pass 1's b01 and b02 scores are therefore not used. Both biomes were re-scored in pass 2: one seat per lens and per
biome, about 15 pictures each.

| Seat | b01 | b02 | b03 | b04 |
|---|---|---|---|---|
| Art Director | 2 2 2 1 1 1 (thin re-view) | 2 2 2 2 1 1 (thin re-view) | 2 2 1 1 1 1 | 2 1 2 2 1 1 |
| Player Advocate | 2 1 2 2 1 1 (thin re-view) | 2 1 2 2 1 1 (thin re-view) | 1 1 1 1 1 1 | 1 1 2 2 1 1 |
| Skeptic | 1 1 1 1 1 1 (placeholder) | 2 1 2 2 1 1 (6 of 17 seen) | 1 1 1 1 1 1 | 2 1 2 2 1 1 |

(W1 W2 W3 W4 W5 W6.) Gates: no seat failed a gate. G1 and G4 passed or were not evidenced; G2 (path walkable) and G3
(anchoring, decoration collision) were mostly "not evidenced" from stills; the Studio checks cover both.

### What the seats said (pass 1, b03 and b04, and the cross-biome theme)

- **All four, every seat: the first sight from the top floor is weak.**
  - Every top-level view is about half flat dig floor, with the biome squeezed into a thin strip near the horizon.
  - The band above fills the top of the frame.
  - Each biome's hero reads well only in the raised looks from the middle or bottom floor.
  - Every seat's "first fix" for nearly every biome is to bring the lead landmark's top into the top-floor sight line.
- **Wafer Cliffs (b03):**
  - The cake and candy canes are the best single hero in the set (AD), but none of the cake shows from the top floor.
  - The primary-colour props (red, green and blue gumballs) fight the wafer palette.
  - The grey bottles look unfinished; confirmed in `WCP3_scale_b03_bottom_edge_E`, where the dispenser's three bottle
    bodies are plain light grey.
  - `WCP3_b03_bottom_close_S` shows chunky untextured fills.
  - The crystal underside of the band above clashes with the wafer cream (AD, Skeptic).
- **Glow Circuit (b04):**
  - The stacked reactor tower is the strongest focal point of the set from below.
  - From the top floor the floor is near-black, and the large navy wall flats repeat one window pattern.
  - The four sides are hard to tell apart (AD); the ceiling pieces are sparse (Skeptic).
  - The yellow windows become specks on a phone (PA).
- **Not judgeable from stills (all seats):** motion, particles and glow in play, phone frame time, walking and
  collision, and the real dig floor (the pictures use a flat stand-in).

## Pass 2: b01 and b02, one seat per lens and biome

Every pass-2 seat reports seeing all of its pictures (15 for b01, 18 for b02).

| Seat | b01 (W1-W6) | b02 (W1-W6) |
|---|---|---|
| Art Director | 1 1 2 1 1 2 | 2 1 2 2 1 2 |
| Player Advocate | 2 1 2 1 1 1 | 1 1 2 2 1 2 |
| Skeptic | 1 1 2 1 1 1 | 1 2 2 2 1 2 |

What they said:
- **Blossom Valley:**
  - From the top floor it is a thin strip of near-identical pink props on maroon poles over a floor that is about
    55% of the frame. The tree and the pagoda are hidden there.
  - The three side views look the same, and only the elevator in `top_level_N` anchors a direction.
  - Flat pink on pink: no value band is kept for the hero.
  - The hanging lanterns crowd the ceiling and read as "upside-down spinning tops" or stray sticks, oversized against
    the avatar.
  - The raised views are strong (the tree in `bottom_raised_S` and `_E`, the pagoda in `_N` and `_W`).
- **Crystal Falls:**
  - The chandelier waterfall and the crystal gate are real heroes from below.
  - From the top floor the lead is a "low blue lump" or a speck, and the four views carry the same plate in the same
    place: "put a distinct direction marker at the sign, not a repeated plate" (AD).
  - Big empty dark tile fields fill the upper and middle wall, while the clutter sits low at the rim (leaning
    pillars, floating frames in `bottom_raised_E` and `_W`).
  - In the quality-1 shot the floor turns bright blue.

## Result (medians; pass 2 for b01 and b02, pass 1 for b03 and b04)

| Biome | W1 | W2 | W3 | W4 | W5 | W6 | Score | Seats (AD / PA / Sk) |
|---|---|---|---|---|---|---|---|---|
| Blossom Valley | 1 | 1 | 2 | 1 | 1 | 1 | **5.8** | 6.3 / 7.1 / 5.8 |
| Crystal Falls | 1 | 1 | 2 | 2 | 1 | 2 | **7.1** | 8.3 / 7.1 / 8.3 |
| Wafer Cliffs | 1 | 1 | 1 | 1 | 1 | 1 | **5.0** | 7.5 / 5.0 / 5.0 |
| Glow Circuit | 2 | 1 | 2 | 2 | 1 | 1 | **7.9** | 7.9 / 6.7 / 7.9 |

- **No biome meets the bar (8.5), and no gate fails.**
- The lowest high-weight criterion is **W2, navigation: a median of 1 in all four biomes.** W1, composition, is 1
  in three.
- The shared cause, named by all 12 seat reports:
  - the first sight from the top floor shows no landmark;
  - the four directions look alike.
- For comparison, CP2's council scored biomes 1 and 2 plus the hub at 5.8.
