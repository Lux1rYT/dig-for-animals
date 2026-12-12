# Biome 9, Cheddar Moon: fix round 2 changes (2026-12-11)

- **Answers:** the fix round 1 council (median 7.1; W1, W4 and W5 at 1). It works through the world session's three
  fixes in order. Fix 4 (the ceiling holes' blue) is left as asked.
- **Files:**
  - `gen/ConfigB09.luau` and `gen/Biome09.luau`.
  - `gen/BiomeAmbience.luau`: a comment only in the CheddarMoon preset; no values changed.
  - Backups: `versions/{ConfigB09,Biome09,BiomeAmbience}_pre_b09f2_2026-12-11.luau`.
  - BiomeBuild is not touched.
- **Designed against:** the test capture at +60, with the pale Limestone floor (about 0.91) and the Slate crust.

## First: the values were off

- I sampled the fix 1 frames (`screens/drop_b09_v002`). Contrast 0.28 lifted the yellows as well as the creams.
- What the colours rendered:

  | Colour | Rendered (Oklab L) | Fix 1 aimed at |
  |---|---|---|
  | Wall (208, 168, 48) | 0.72 to 0.74 | 0.63 |
  | Level III wall (188, 150, 44) | 0.65 | |
  | Wedge, away from lights | 0.895 | |
  | Wedge, by the house lights | 0.97 to 0.99 | |
  | Hole lips | 0.913 | |
  | Hotel, lit | 0.82 | |
  | Hotel rim | 0.95 | |

- I refitted the render model on eight samples. It is now within 0.02 of each.
- Every colour below comes from the new fit. Contrast stays 0.28, because changing it would undo the fit.

## Fix 1: the wedge face

- **Cream down:**
  - `wedge` (255, 244, 204) becomes (222, 204, 158), about 0.80 (was 0.895). It is a little warmer than the floor's
    Limestone, so it parts from the floor in hue as well as value.
  - `lipWedge` becomes (244, 234, 206), about 0.88 (was 0.913, white).
- **Halos:** the three house lights now sit 4 studs out (was 8). Each is a small gold pool on a new key, `lightEmber`
  (255, 184, 100), instead of a white halo. The Neon windows still glow.

  | Light | Was (range, brightness) | Now (range, brightness) |
  |---|---|---|
  | SummitLight | 24, 1.2 | 14, 0.6 |
  | RowLight | 28, 0.9 | 16, 0.5 |
  | BigHoleLight | 24, 1.0 | 16, 0.6 |
  | LanternLight (cool) | 16, 0.9 | 12, 0.6 |

- **Relief** (all paint, CutOK):
  - A stepped shade band along the slope, in `wedgeShade` (196, 178, 134), about 0.72. There are 28 steps, each 4
    tall and 5 wide, from +3 to +112.5. The slope's rind covers the cream between the steps; this is asserted.
  - Two rind ribs across the face on the level lines (+41.7 to +42.7 and +84.3 to +85.3). The porches stand on them.
- **Holes, more varied:**
  - Sizes now run 4 to 26.
  - The middle row house is bigger (19 by 14) and the right one smaller (11 by 11). The low hole is bigger (18 by 16).
    Two holes are smaller (7 by 6, 6 by 5).
  - Thirteen small holes, 4 to 6 across, sit in twos and threes by the big ones.
  - No hole crosses a rib (asserted). Hole 5 is still the row's middle house (the ladder and the glint).
- **Frames it should change:** every frame with the wedge. Most: stopIII_1, stopII_60 and stopI_100.

## Fix 2: no plain wall

- **The wall recalibrated** (the wedge must stay 0.12 or more over it):

  | Level | New colour | Renders (fit) |
  |---|---|---|
  | I | (192, 154, 45) | about 0.66 |
  | II | (186, 148, 43) | about 0.64 |
  | III | (166, 132, 38) | about 0.575 |

  The ceiling stays at 0.60.
- **The Hotel and its lips:**
  - `hotel` becomes (232, 174, 48), about 0.75.
  - `hotelRim` becomes (246, 230, 180), about 0.865. It was 0.95, over the wedge.
  - `lipHotel` becomes (240, 218, 140) and `lipWall` (226, 198, 108), about 0.785.
- **New holes beyond the Hotel,** placed from a ray cast that now runs to x 1.0:
  - Side 240, along 5 to 16 (x 0.76 to 0.84): eight holes, including a house with a ladder.
  - Side 255 (x 0.84 to 1, seen through the HUD's right fifth): thirteen holes, including two houses with ladders and a
    two-window house with a mast at level I.
  - All pass the existing wall asserts, and a Python copy of `hole()`'s door and window asserts.
- **Dark rind bands:** new key `wallRind` (150, 96, 28), about 0.47. The bands are 2 studs tall on the level lines
  (MID and TOP, plus and minus 1), across sides 135, 150, 225, 240 and 255.
  - They meet in the corners and sit under the lips.
  - Each is asserted clear of the break.
  - They carry the wedge's ribs and porches onto the wall.
- **Frames it should change:** stopII_60, stopII_44, stopIII_33, stopIII_17 and stopII_75.

## Fix 3: level I

- **The moon lamp:** string 1 (it was a small lantern at 218 degrees, ring 84) becomes a big moonglow lantern.
  - Scale 2: 11.6 tall, 8.8 wide. A blue frame and white Neon panes.
  - It hangs on a V of two cheese strings from the crust, at 222 degrees, ring 69, bottom +104.5.
  - Measured on the stop pose:

    | Stop | x | Rows |
    |---|---|---|
    | +100 | 0.586 to 0.635 | 0.37 to 0.48 |
    | +93 | 0.586 to 0.635 | 0.30 to 0.42 |
    | +86.3 | 0.586 to 0.635 | 0.24 to 0.37 |
    | +75.3 | 0.586 to 0.635 | 0.13 to 0.28 |

    It is clear of the animal (x 0.565) and the Hotel's top (x 0.638).
  - It gets `MoonLampLight` (cool, range 18, brightness 0.8), light 12 of 12, and a glint (22 emitters).
- **Rules, asserted in `strings()`:**
  - Hung at +104.5, which is +101 or higher.
  - Under +110, every part is 6 or more across. The panes are 6 deep (`paneDeep` 3); the body's corners still show as
    posts.
  - The cap and hook sit over +110.
  - Its whole width stays outside ring 64.2.
- **The climbing mouse** moves to the other string, with the same geometry.
- **Ruling 5:** still one sky body.
- **Frames it should change:** stopI_100, stopI_93, stopII_75.

## Counts (expected, not run)

- **Lights:** 12 of 12.
- **Emitters:** 22.
- **Spots:** 9 (unchanged).
- **Parts:** about 1,440 (was 1,167): small holes about 70, relief 30, wall holes about 165, bands 10.
- **Cut and hung rules:** every new wall and wedge part is CutOK paint. The lamp is in Floating, under the hung rule
  above. `B9.cutRisks` should stay empty.

## Unsure it compiles

There is no Luau compiler here. A bracket and block scan is clean on all three files. Items I am unsure of:

- `local pts = if s.vee then { ... } else S.points` in `strings()`.
- `local bottom: number = s.bottom or S.lanternBottom`.
- The new optional `paneDeep` parameter on `lantern()`.
- The `while` loop over the shade steps.
- The interpolated assert messages that use `{thinnest}` (a number).

The first `Dev.run("biome", 9)` is the real test.

## Not changed

- Contrast, Saturation and the air.
- The ceiling holes' blue (fix 4).
- The wall lights and the Hotel's lights.
- The summit mice: the lamp is level I's new element.
