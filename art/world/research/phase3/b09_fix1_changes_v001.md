# Biome 9, Cheddar Moon: fix round 1 changes (2026-12-11)

- **Answers:** the council `b09_sample_council_v001.md` (5.8; W1, W4 and W5 at 1 from all three seats). It works
  through the world session's four fixes in order.
- **Files:**
  - `gen/ConfigB09.luau`, `gen/Biome09.luau`, and the CheddarMoon preset in `gen/BiomeAmbience.luau` (Contrast only).
  - Backups: `versions/{ConfigB09,Biome09,BiomeAmbience}_pre_b09f1_2026-12-11.luau`.
  - BiomeBuild is not touched, so biomes 1 to 8 are unchanged.
- **How the values were picked:**
  - I sampled the ten frames. In the first build, the wall's (255, 207, 63) rendered Oklab L 0.74 to 0.81. The wedge
    rendered 0.86, the blue 0.31, the Hotel 0.77 to 0.83 (lit), and the ceiling 0.83.
  - I fitted a rough pipeline to those samples: albedo times 0.6 in linear light, then saturation and contrast in sRGB.
    New colours were chosen on that fit.
  - The fit is rough: about 0.03 either way on the yellows. Read the next frames before tuning further.

## Fix 1: value and light

| Key | Was | Now | Renders (fit) |
|---|---|---|---|
| Backdrop level I | cliff (255, 207, 63), tiled | `wallHigh` (214, 174, 50), no tile | about 0.65 |
| Backdrop level II | cliff (255, 207, 63), tiled | `wallMid` (208, 168, 48), no tile | about 0.63 |
| Backdrop level III | `wallLow` (236, 184, 48), tiled | `wallLow` (188, 150, 44), no tile | about 0.565 |
| `ceiling` | (240, 186, 52), tiled | (176, 138, 44), `ceilingTile = false` | about 0.6 (measured 0.83 before) |
| `hotel` | (232, 160, 40) | (248, 190, 54) | about 0.75 unlit, 0.8 lit |
| `hotelRim` | (255, 236, 170) | (255, 246, 204) | about 0.9 |
| `mouse`, `mouseEar` | (176, 168, 190), (150, 140, 168) | (212, 204, 226), (184, 174, 204) | about 0.77 |
| wedge | (255, 244, 204) | unchanged | 0.86 (about 0.89 with the new contrast) |

- **Lights:** 8 became 11 of 12.
  - Three new warm PointLights sit 7 studs in front of the lit wall houses (fix 4): `WallLightII` (225, level II),
    `WallLightI` (225, level I) and `WallLightIRight` (240, level I). Ranges are 16 to 20, brightness 0.9 to 1.0.
  - `SummitLight` changed from cool 0.8 to warm 1.2.
  - The Hotel's three lights went from 0.7 to 0.55, so the lighter Hotel stays under the wedge.
- **Grade:** Contrast 0.15 became 0.28 (CheddarMoon only). Saturation, bloom, atmosphere and Ambient are unchanged, so
  the air stays clear and the blue deep (about 0.27).
- **Neon:** the windows keep (204, 112, 26), measured warm gold. No pale orange is used anywhere.
- **Frames it should change:** all ten.
  - The wall drops about 0.13 below the wedge, and the checker is gone from the wall and ceiling (stopII_60, stopII_75).
  - The ceiling darkens at the top of the level I frames.
  - There are warm pools on the right wall at levels I and II.

## Fix 2: holes with depth

- **New hole build** (`B.hole`; every piece is paint, at most 0.55 proud):
  - A lip round at the hole's full size (0.2 proud), lighter than its face: `lipWall` (246, 220, 124) about 0.8 on the
    wall; `lipWedge` (255, 252, 236), a white sill on the cream; `lipHotel` (254, 236, 160).
  - The inside is 0.72 of the size, set 0.1 of the height higher. That makes the lip a thin line at the top and a lit
    sill at the bottom.
  - On the inside sits the shadow round, `holeDeep` (90, 64, 40), about 0.23 (0.35 proud).
  - In front of it is the lit back, `holeBack` (166, 126, 64), about 0.5 (0.45 proud). It is the shadow's boxes with
    their tops cut down by half the inside's height, so a stepped crescent shows at the bottom and the dark stays at
    the top.
  - Doors and windows are at 0.55 proud. Each door and window corner is asserted inside the inside, and no window
    overlaps its door.
- **Outlines:** each hole names one of `two`, `three`, `four` or `cushion` (new, squarer). Width and height are
  separate (ovals from 9 by 10 to 21 by 14).
- **Sizes:**
  - Wedge: 9 to 26 across. There are five 8s before; now there are none under 9. The Big Hole is 26 by 24, the summit
    house 21 by 14.
  - Wall: 9 to 17 across.
- **Wall paint is now explicit lists** (`wallPaint.sides`), with no seeded slots.
  - 21 holes and houses, placed from a ray cast of the stop frames (which wall each stop sees, with the Hotel leaning
    left).
  - The build asserts at its start: each hole is on its flat side, between floor and ceiling, overlapping no other,
    and not under the break.
- **Ceiling:** three more holes on the left (140, 146 and 132 degrees), where the level I stops see a big plain ceiling.
  Each one is asserted clear of the sky patch. The rims are `lipWall`.
- **Frames it should change:** every frame with holes. Most: stopII_60, stopII_75, stopIII_17, stopIII_1 and the pass.

## Fix 3: level I identity

- **Summit:**
  - The wedge's top is at +115 (was +116); the rind and margins move down 1.
  - The summit house is 21 by 14 at (-30, +104.5), with two warm windows, a door and a warm light. At stop +100 it
    spans x 0.12 to 0.26, the biggest feature in the left third.
  - Two new holes sit under it at +86 to +97. They are seen at +93 and +86.3, so the two top stops differ.
- **Lantern:** 1.35 times bigger (7.8 tall), bottom +108.2, inside a rule 1 window. It hangs from an arm that lies on
  the top and reaches out over the face.
- **Mice:** three lookout mice (was two), 1.5 times bigger (3 studs tall), ending at +118. They sit at x 0.10 to 0.26
  against the blue sky patch, and they are lighter.
- **Far moon:** angle 191, +108, 14 across (was 197, +102, 12). The ray cast has it whole and clear at x 0.41 to 0.445,
  left of the animal, at every level I and II stop. It is still the one sky body.
- **Hotel:** the top block leans left (`tilt` -22, was 22), and the mast moved to the high side (along -2).
  - The Hotel's right edge was 0.80; now it is 0.75 for the top and 0.76 for the low block. All rests and ceiling
    asserts hold.
  - I did not move the Hotel, so the blue between the slope and the Hotel stays open at the deep stops.
- **Frames it should change:**
  - stopI_100 and stopI_93: the summit house, lantern, mice and moon; the Hotel off the HUD.
  - Every other stop: the Hotel's lean and the moon.

## Fix 4: the right wall

- Three big lit houses, each with two Neon windows and a warm light:
  - Side 240, (-4, +106), 15 by 13, with a mast: x 0.72 to 0.78 at level I, right of the leaning Hotel.
  - Side 225, (-7, +107), 14 by 12, with a mast: x 0.60 to 0.65 at level I.
  - Side 225, (-6, +78), 17 by 14, with a ladder: x 0.60 to 0.655 at level II. It shows from +75.3 to +43.7.
- Side 225 also has four plain holes and a house at level III. Side 240 has two small holes at x 0.75 to 0.8.
- **Frames it should change:** stopI_100, stopI_93, stopII_75, stopII_60, stopII_44.

## Rules and counts (expected, not run)

- **Rule checks:** the stop rule windows, rule 2 and the cut rule all hold.
  - Every new part is CutOK paint, or sits above +108 (lantern, arm, mice).
  - `B9.cutRisks` should stay empty.
- **Counts:** lights 11 of 12, emitters 21, AnimalSpots 9.
- **Parts:** about 1,150 (was 1,072): more pieces per hole, fewer small holes.

## Unsure it compiles

- There is no Luau compiler here. A bracket and block scan is clean on all three files.
- The new code uses:
  - an if-expression with `elseif` inside `shape or (...)` in `round()`;
  - `local xs: { number } = if ... then { wx } else { -wx, wx }`;
  - the return type `({ BasePart }, number, { CFrame })`;
  - indexing the Hotel's `inside` table with an `any` key.
- A Python copy of `hole()`'s asserts passes on all 41 holes and houses. The same goes for the wall and ceiling checks.
  The first `Dev.run("biome", 9)` is the real test.

## Not changed

- The blue ladders and lantern frames (the Skeptic's clash).
- The trim's tiled stripe and the Big Stretch's yellow (palette `cliff`).
- The far moon's colour.
