# Council evidence sheet v003: four biomes of a vertical Roblox world, with the biome reveal (the same for every seat)

Date 2026-12-02. This is a Roblox simulator world, made for phones first.

**The layout:**
- A round pit 128 studs wide (radius 64) goes straight down from a surface hub.
- Under the hub, themed "biome" rings are stacked. Each is a band 128 studs tall, wrapped all the way round the pit:
  terraces, cliffs, a ceiling and a far backdrop, from the pit wall (ring 64) out to ring 160.

**How it is played:** a player digs down on their own floor, which spans the whole pit. From that floor they look
outward and upward at the biome round them. They never walk into the biome; it is scenery seen from the pit.

Four biomes are built, top to bottom:
1. Blossom Valley (bright, warm)
2. Crystal Falls (dark, cool)
3. Wafer Cliffs (bright, warm)
4. Glow Circuit (darkest, cool)

**What is not there:**
- no gameplay scripts: no digging, animals or NPCs;
- nothing moves, and particles are frozen in a still;
- no meshes: everything is anchored blocks (Roblox parts) with one tile texture.

The biome names are placeholders.

**You score ONE biome:** the one your instructions name.

## The biome reveal (the first view on entering a biome)

The first time a player digs into a biome, a short camera move plays, once:
- **Dive (1.2 s):** the camera leaves the player and dives down the pit, under the player's own floor (hidden for this
  player), to the biome's bottom floor.
- **Hold (1.8 s):** it looks up at the biome's lead landmark, about 25 degrees up, and pans 24 degrees across it while
  the biome's name shows as a banner, with a Skip button in the corner.
- **Return (0.9 s):** it comes back to the player's camera on the top floor.

It can be skipped after half a second, and with the platform's reduced-motion setting it is one still cut instead. Each
biome plays it once per player. After it, the player digs on from the top floor, which is what the `top_level` pictures
show.

## The question

Score how well your biome meets the quality bar of a good mobile Roblox simulator world, as a player sees it from the
pit. Use the rubric below, the pictures and the measured numbers. Then:
- name what holds the biome back;
- give the fix you would make first;
- say what you could not judge from stills.

## Rubric: world / zone / level (score each criterion 0, 1 or 2)

| # | Criterion | Weight | 0 | 1 | 2 |
|---|---|---|---|---|---|
| W1 | Composition and focal point from the player's view | 3 | none | weak | strong |
| W2 | Navigation readability (landmarks, sight lines, which way is which) | 3 | lost | ok | obvious |
| W3 | Style cohesion (materials, palette, asset style) | 2 | mixed | minor clashes | cohesive |
| W4 | Lighting and atmosphere mood | 2 | default | tuned | striking |
| W5 | Detail density (no empty flats, no clutter) | 1 | empty or cluttered | uneven | balanced |
| W6 | Scale against the R15 avatar | 1 | wrong | mostly right | right |

The score out of 10 is sum(weight x score) / 24 x 10. The bar is 8.5.

**Hard gates.** A failed gate fails the biome, whatever its score:
- no floating or buried props, and no unintended overlaps;
- the main path walkable;
- static parts anchored, and decoration without collision;
- within the budget for phones.

**Calibration anchor:** at an earlier checkpoint, a council of three scored the first two biomes plus the hub 5.8 of
10 on this rubric. Those pictures are in `D:\roblox obs\dig-for-animals\art\world\screens\cp2\` (files with `b01` or
`b02` in the name), if you want to calibrate. Score what you see now on its own merits.

## Pictures (read each one; the paths are absolute)

**The reveal**, in `D:\roblox obs\dig-for-animals\art\world\screens\reveal_v001\`. This is the first view on digging in,
four frames per biome:
- `WREV_bNN_dive_050_v001.jpg`: halfway down the dive;
- `WREV_bNN_hold_000_v001.jpg`: the hold's start, with the banner;
- `WREV_bNN_hold_050_v001.jpg`: the hold's middle, facing the lead, with the banner;
- `WREV_bNN_hold_100_v001.jpg`: the hold's end, after the banner has faded.

**The rest:** `D:\roblox obs\dig-for-animals\art\world\screens\cp3_fix3\`. All are editor captures with the lighting a
player's camera gets at that depth. Your biome's pictures are the files with its `bNN` in the name, plus
`WCP3_hub_rimdown_SE_b04_v001.jpg`:
- `WCP3_bNN_top_level_N/E/S/W_v001.jpg`: the four directions from the top floor of the band, 16 studs under its
  ceiling: where the player is after the reveal, and what they see while they dig on.
- `WCP3_bNN_middle_raised_S_v001.jpg`: the middle floor, a raised look toward the lead landmark (south).
- `WCP3_bNN_bottom_raised_N/E/S/W_v001.jpg`: the bottom floor, a raised look (about 35 degrees up) in the four
  directions.
- `WCP3_bNN_bottom_close_S_v001.jpg`: 8 studs from the pit wall, on the bottom floor.
- `WCP3_phone_bNN_*`: a small phone's view (iPhone 7). The file is 1000 x 562, but the phone draws it at 667 x 375,
  so judge text and small things at two thirds of the size you see.
- `WCP3_scale_bNN_bottom_edge_E_v001.jpg`: an R15 avatar dummy where the player stands.
- `WCP3_bNN_landing_N_v001.jpg`: from the elevator's landing deck at north, looking over its back rail.
- Crystal Falls also has `WCP3_b02_middle_raised_E/W`. Crystal Falls and Glow Circuit also have
  `WCP3_bNN_bottom_raised_S_quality1`, taken at the lowest graphics quality.
- `WCP3_hub_rimdown_SE_b04_v001.jpg`: from the surface rim, down the whole pit to Glow Circuit.

**Expected, not faults:**
- the dig floor in the pictures is a test stand-in: a flat disc with a 2-stud checker in the biome's dig colour;
- the elevator rail and the depth ruler run down the pit wall at north;
- the surface hub and the band above show through the open pit at the top of some views;
- nothing is animated.

## Measured in Studio on 2026-12-02 (the builder's own checks; treat them as claims you may doubt)

**Parts, instances, lights and emitters**

| Biome | Parts | Instances | Point lights | Particle emitters |
|---|---|---|---|---|
| Blossom Valley | 2,877 | 3,403 | 7 | 17 |
| Crystal Falls | 2,382 | 2,860 | 11 | 22 |
| Wafer Cliffs | 2,239 | 2,649 | 10 | 10 |
| Glow Circuit | 2,963 | 3,478 | 10 | 26 |

- Rule of thumb for one dressed zone on a phone: 3,000 to 10,000 instances.
- No light casts shadows; the phone limit is about 12 lights. The emitter limit is 40.
- The toolkit's phone budget report gives no warning for any biome. That includes its count of small decoration that
  collides: none.

**Automatic checks, all passing**
- 0 parts inside the dig volume, 0 unanchored parts.
- The toolkit's audit finds 0 floating, buried or overlapping props in each biome. Hanging and wall-mounted pieces
  carry a deliberate "may float" flag.
- Every prop against every other prop, decoration included: 0 overlaps.
- Every biome carries its markers: 5 name plates, 8 to 12 animal spots, a landing and an elevator stop.
- Seven planted failures were each found by their check.

**One big piece per direction, seen from the top-floor view**

Each biome has one big piece in each direction (N, E, S, W), in the strip of the biome that the top floor sees. They
are measured from the real camera of each `top_level` picture. The camera is Roblox's default player camera: 12
studs behind and 3 above the head of a character at the pit centre.

| Biome | N | E | S | W |
|---|---|---|---|---|
| Blossom Valley | 6.6 x 14.8, 69% | 9.6 x 14.5, 99% | 10.9 x 43.5, 90% | 8.6 x 13.4, 70% |
| Crystal Falls | 9.1 x 11.4, 82% | 7.6 x 16.6, 95% | 9.6 x 24.9, 99% | 8.2 x 23.7, 95% |
| Wafer Cliffs | 8.1 x 10.8, 68% | 8.1 x 21.4, 100% | 9.8 x 22.6, 84% | 8.8 x 13.5, 83% |
| Glow Circuit | 7.4 x 11.3, 77% | 8.9 x 15.6, 100% | 10.4 x 22.9, 81% | 9.1 x 17.9, 93% |

- Each cell gives the visible height x width in degrees, then the share of the piece not hidden. In the 1358 x 753
  pictures, one degree is about 10.8 pixels.
- From the top floor a biome is at most a strip of about 24 studs at the backdrop.

**The reveal in a play test (Studio, desktop):**
- It starts from the player's camera and dives about 100 studs. It returns to the same camera after 3.97 s, with no
  roll.
- A Space press skips it at once without making the character jump.
- A death during it restores the camera at once.
- Not tested: phones, touch, gamepads, and the reduced-motion setting.

**Not measured:** frame time or memory on a real phone, how it looks in motion, and sound.

## Vault notes behind the rubric (short excerpts)

- **World Composition and Set Dressing:**
  - one hero per view, with two to four primary forms framing it;
  - story groups in odd numbers, not sprinkle;
  - three reads (silhouette, colour blurred, light with the props hidden), of which at least two must work.
- **Colour Scripts and Value Structure:**
  - 3 to 5 value bands per view, about 60/30/10 by area;
  - the lightest band or the strongest saturation is kept for focal points and interactables;
  - the ground is mid to dark-mid.
- **Stylized Lighting Recipes:**
  - dark zones are tinted, never black;
  - phones below quality level 4 have no shadows, so value and colour must carry the look;
  - real lights only at focal points; glow elsewhere comes from Neon.
- **Level Design Principles:**
  - a landmark should cover 3 to 5 degrees of view where it is needed; below 2 degrees it is a speck on a phone.
