# Council evidence sheet: four biomes of a vertical Roblox world (the same for every seat)

Date 2026-12-01. A Roblox simulator world for phones first. A round pit 128 studs wide (radius 64) goes straight down
from a surface hub. Under it, themed "biome" rings are stacked, each a band 128 studs tall wrapped all the way round the
pit: terraces, cliffs, a ceiling and a far backdrop, from the pit wall (ring 64) out to ring 160.

A player digs down on their own floor that spans the whole pit. From that floor they look outward and upward at the
biome round them. They never walk into the biome; it is scenery seen from the pit.

Four biomes are built, top to bottom:
1. Blossom Valley (bright, warm)
2. Crystal Falls (dark, cool)
3. Wafer Cliffs (bright, warm)
4. Glow Circuit (darkest, cool)

There are no gameplay scripts: no digging, animals or NPCs, and nothing moves. Particles are frozen in a still.
Everything is anchored blocks (Roblox parts) with one tile texture; there are no meshes. Biome names are placeholders.

## The question

For each of the four biomes, score how well it meets the quality bar of a good mobile Roblox simulator world, as a
player sees it from the pit. Use the rubric below, the pictures and the measured numbers. Name what holds each biome
back, give the fix you would make first, and say what you could not judge from stills.

## Rubric: world / zone / level (score each criterion 0, 1 or 2, per biome)

| # | Criterion | Weight | 0 | 1 | 2 |
|---|---|---|---|---|---|
| W1 | Composition and focal point from the player's view | 3 | none | weak | strong |
| W2 | Navigation readability (landmarks, sight lines, which way is which) | 3 | lost | ok | obvious |
| W3 | Style cohesion (materials, palette, asset style) | 2 | mixed | minor clashes | cohesive |
| W4 | Lighting and atmosphere mood | 2 | default | tuned | striking |
| W5 | Detail density (no empty flats, no clutter) | 1 | empty or cluttered | uneven | balanced |
| W6 | Scale against the R15 avatar | 1 | wrong | mostly right | right |

Score out of 10 = sum(weight x score) / 24 x 10. The bar is 8.5.

Hard gates. A failed gate fails the biome whatever the score:
- no floating or buried props, and no unintended overlaps;
- the main path walkable;
- static parts anchored and decoration without collision;
- within the budget for phones.

Calibration anchor: at the previous checkpoint a council of three scored the first two biomes, plus the hub, 5.8 of
10 on this rubric. Those pictures are in `D:\roblox obs\dig-for-animals\art\world\screens\cp2\` (files with `b01` or
`b02` in the name), if you want to calibrate. Score what you see now on its own merits.

## Pictures (read each one; paths are absolute)

Folder: `D:\roblox obs\dig-for-animals\art\world\screens\cp3_fix2\`. All are editor captures with the lighting a
player's camera gets at that depth. For each biome `bNN`:
- `WCP3_bNN_top_level_N/E/S/W_v001.jpg`: the four directions seen from the top floor of the band, 16 studs under
  its ceiling. This is the first view on digging into the biome.
- `WCP3_bNN_middle_raised_S_v001.jpg`: the middle floor, raised look toward the lead landmark (south).
- `WCP3_bNN_bottom_raised_N/E/S/W_v001.jpg`: the bottom floor, raised look (about 35 degrees up) to the four
  directions.
- `WCP3_bNN_bottom_close_S_v001.jpg`: 8 studs from the pit wall at the bottom floor.
- `WCP3_phone_bNN_*`: a small phone's view (iPhone 7). The file is 1000 x 562, but the phone draws it at 667 x 375,
  so judge text and small things at two thirds of the size you see.
- `WCP3_scale_bNN_bottom_edge_E_v001.jpg`: an R15 avatar dummy where the player stands.
- `WCP3_bNN_landing_N_v001.jpg`: from the elevator's landing deck at north, looking over its back rail.
- Crystal Falls and Glow Circuit also have `WCP3_bNN_middle_raised_E/W` or `WCP3_bNN_bottom_raised_S_quality1` (the
  lowest graphics quality).
- `WCP3_hub_rimdown_SE_b04_v001.jpg`: from the surface rim, down the whole pit to Glow Circuit.

Expected, not faults:
- the dig floor in the pictures is a test stand-in (a flat disc with a 2-stud checker in the biome's dig colour);
- the elevator rail and depth ruler run down the pit wall at north;
- the surface hub and the band above show through the open pit at the top of some views;
- nothing is animated.

## Measured in Studio on 2026-12-01 (the builder's own checks; treat them as claims you may doubt)

- **Parts / instances:**
  - Blossom Valley 3,005 / 3,526; Crystal Falls 2,631 / 3,132; Wafer Cliffs 2,342 / 2,732; Glow Circuit 2,819 / 3,327.
  - Rule of thumb for one dressed zone on a phone: 3,000 to 10,000 instances.
  - Point lights: 7, 10, 10 and 10 per biome, none with shadows (phone limit about 12).
  - Particle emitters: 17, 22, 16 and 24 (limit 40).
  - The toolkit's phone budget report gives no warning for any biome. That includes its count of small decoration
    that collides: none.
- **Automatic checks, all passing:**
  - 0 parts inside the dig volume, 0 unanchored parts.
  - The toolkit's audit finds 0 floating, buried or overlapping props per biome. Hanging and wall-mounted pieces
    carry a deliberate "may float" flag.
  - Every prop against every other prop, decoration included: 0 overlaps.
  - Every biome carries its markers: 5 name plates, 12 animal spots, a landing and an elevator stop.
  - Seven planted failures were each found by their check.
- **Line of sight from the pit centre:** share of each kind of piece not hidden by the world's shape, from the top /
  middle / bottom floor.

  | Biome | Lead landmark | Secondary heroes | Ceiling pieces |
  |---|---|---|---|
  | Blossom Valley | 17 / 92 / 100% | 0 / 54 / 96% | 71% from the top floor |
  | Crystal Falls | 50 / 94 / 100% | 21 / 73 / 97% | 98% |
  | Wafer Cliffs | 0 / 21 / 100% (its candle top 47 / 100 / 100%) | 19 / 97 / 80% | 98% |
  | Glow Circuit | 0 / 32 / 100% (its top ring 44 / 100 / 100%) | 6 / 91 / 93% (their tops 100%) | 100% |

  From the top floor a biome is at most about 15% of the frame height: the eye stands 8 studs under the ceiling.
- **Not measured:** frame time or memory on a real phone, how it looks in motion, sound.

## Vault notes behind the rubric (short excerpts)

- **World Composition and Set Dressing:**
  - one hero per view, two to four primary forms framing it;
  - story groups of odd numbers, not sprinkle;
  - three reads (silhouette, colour blurred, light with props hidden), of which at least two must work.
- **Colour Scripts and Value Structure:**
  - 3 to 5 value bands per view, about 60/30/10 by area;
  - the lightest band or the strongest saturation is kept for focal points and interactables;
  - the ground mid to dark-mid.
- **Stylized Lighting Recipes:**
  - dark zones are tinted, never black;
  - phones below quality level 4 have no shadows, so value and colour must carry the look;
  - real lights only at focal points, glow elsewhere from Neon.
- **Level Design Principles:**
  - a landmark should cover 3 to 5 degrees of view where it is needed; below 2 it is a speck on a phone.
