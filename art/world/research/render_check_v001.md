# Colours checked on rendered pixels (CP1, 2026-11-27)

The second council asked for the palettes to be checked on what Studio actually draws, not only with the colour model in `palette_check.py`. This is that check: what was measured, what failed, what changed, and what it does not cover.

## Method

- **Scene:** `Swatch.paletteWalls` in the test place (`Workspace.World._Test.StyleSwatch`): for each biome a 24 x 24 wall with our tile, a cap with lips, a 6 x 3 floor of 4-stud dig blocks with one ore block, an accent block and a Neon glow column.
- **Lighting:** the place's current preset (ClockTime 13.5, Brightness 2.5, Ambient 110/110/125, OutdoorAmbient 150/150/160, LightingStyle Realistic). All walls face +Z, so this is **one wall orientation** under one sun position.
- **Views:** two wide views (camera 18 studs up, about 80 studs away, 13 degrees down at the floor) and ten close views, one per biome, from where a player's camera sits (16 studs back, 9 up, looking down at the foot of the wall).
- **Sampling:** for each sample point (checker square centres, dig-block top faces, cap fronts, ore, accent, glow) Studio's `WorldToViewportPoint` gives the pixel; a ray from the camera keeps only points that are not hidden. `render/read_pixels.ps1` reads the per-channel median of a 5 x 5 (wide) or 9 x 9 (close) patch from the capture (JPEG), and `render/pixel_check.py` applies the colour rules to those rendered colours.
- **Neon:** a chart of Neon blocks (`NeonCalibration`): every glow and ore colour at 1.0, 0.8, 0.65 and 0.5 of its value, captured and sampled the same way (`render/neon_rendered_v001.csv`).
- **Scripts** (all in `research/render/`; the chart and the two-player mock are built by `gen/TestScenes.luau`): `pixel_check.py` (step, floor, ore, cap per biome), `close_check.py` (the final close views and the glow hues), `render_rules.py` (the relational rules on rendered colours), `floor_search.py` (the response curves and the floor search).

## What failed before the changes

| Rule (from `palette_check.py`) | Model said | Rendered |
|---|---|---|
| Checker step at least 0.06 (Oklab L) | every biome passed (0.060 to 0.081) | the five **strong-tile** (dark) biomes passed (0.068 to 0.098); the five **soft-tile** (bright) biomes failed: 0.049 to 0.058 |
| Floor at least 0.10 from its wall | every biome passed | **Blossom Valley 0.05, Wafer Cliffs 0.05, Nebula Nest 0.07** (close view); a floor's top face catches much more light than a wall, which brings bright floors up to their walls |
| Ore at least 0.20 from its floor | passed | **Jelly Sea 0.18** (both views) and **Nebula Nest 0.19** (wide view; 0.21 close) |
| Cap at least +0.05 L above its wall | passed | **Nebula Nest +0.023** (a white cap on a near-white wall; wide view). Blossom Valley passed (+0.052) and fell to +0.049 only after the stronger tile, in the second wide capture |
| Glows of biomes within two places differ | passed | **Neon collapses hues**: in the close views eight of ten glows rendered as plain yellow (`#FFFF5D`, `#FFFF00`, `#FFFF00`), cyan (`#2FFFFF`, `#00FFFF`, `#07FFFF`) or magenta (`#FF70FE`, `#FF34FF`); six of them more than 15° off their intended hue. Crystal Falls and Glow Circuit, two apart, rendered the same cyan |

Counted from the before captures: 5 checker steps, 3 floors, 2 ores and 1 cap, 11 in all (`render/wide_pixels_*.csv`, `render/near_before_*.csv`).

## What the Neon chart showed

Neon brightens and saturates: the strongest channels rise about 1.4 to 1.9 times and clip at 255, and at lower scales the weakest falls to zero; colours with two strong channels land on yellow, cyan or magenta, and pale colours go white. Scaling the part colour down keeps the hue (rendered hue within 15 degrees of the intended one is marked *):

| Glow | Part colour | x1.0 | x0.8 | x0.65 | x0.5 | Chosen |
|---|---|---|---|---|---|---|
| Blossom Valley | `#FFC65A` | `#FFFF5F` | `#FFFF1B` | `#FFDF00` | `#E68F00`* | x0.5 |
| Crystal Falls | `#4CF0B8` | `#2FFFFF` | `#01FFFF` | `#00FFD1`* | `#00DA79`* | x0.65 |
| Wafer Cliffs | `#9A5CFF` | `#FF70FE` | `#E02EFE` | `#9D0CFF`* | `#4801F5` | x0.65 |
| Glow Circuit | `#29E6FF` | `#01FFFF`* | `#00FFFF`* | `#00FFFF`* | `#00CBEB`* | x0.5 (to stay apart from Crystal Falls) |
| Giant's Garden | `#C8F03C` | `#FFFF01`* | `#FFFF00`* | `#E4FF00`* | `#93D400`* | x0.5 (to stay apart from the yellows) |
| Ember Core | `#FF5A0A` | `#FF6D00`* | `#FF2D00`* | `#FF0900`* | `#F20000`* | x1.0 |
| Jelly Sea | `#5B3DFF` | `#7A12FF`* | `#3601FF`* | `#1500FF`* | `#0000FA` | x0.8 (x1.0 was 13° off; first pick, changed after the quick review) |
| Star Side | `#FFC233` | `#FFFF01` | `#FFFF00` | `#FEDC00`* | `#E58900` | x0.58, measured separately in the close view: `#FFB900`, 2° off (x0.65 was 14.4° off, just inside the target) |
| Nebula Nest | `#3FC8FF` | `#07FFFF` | `#00FFFF` | `#00EDFF` | `#009CEE`* | x0.5 |
| Void Isles | `#C64CFF` | `#FF34FF` | `#FF0AFF` | `#F000FF`* | `#9C00F2`* | x0.5 (x0.65 sits next to the pink band) |

**Hue metric.** "Within 15 degrees" means the Oklch hue (the perceptual hue `palette_check.py` uses everywhere). HSV hue gives different numbers; both, for the chosen scales (chart or close view):

| Glow | Oklch hue gap | HSV hue gap |
|---|---|---|
| Blossom Valley | 13 | 2 |
| Crystal Falls | 7 | 10 |
| Wafer Cliffs | 6 | 13 |
| Glow Circuit | 5 | 1 |
| Giant's Garden | 7 | 5 |
| Ember Core | 6 | 6 |
| Jelly Sea (x0.8) | 8 | 3 |
| Star Side (x0.58) | 2 | 1 |
| Nebula Nest | 13 | 3 |
| Void Isles | 7 | 2 |

Ores got the same treatment (scales 0.5 to 1.0; for example Blossom Valley's jade ore rendered near white at x1.0 and jade at x0.65, Crystal Falls' lilac rendered pure white at x1.0).

## What changed

1. **Soft tile 11.5 % to 15 %** (`textures/make_tile.py` v002, new `*_v002.png`; `palette_check.py` uses 0.15).
2. **Three floors, darker and earthier:** Blossom Valley `#B8707F` to `#AA5569`, Wafer Cliffs `#C98F52` to `#C26846`, Nebula Nest `#E3B47A` to `#B0742E`. Found by a search near the old colour (darker, no more saturated than before plus 0.02 chroma, hue within 25°) with per-channel response curves fitted to both close datasets (40 floor and 40 wall samples, each with its true part colour), for a predicted rendered gap of at least 0.15; then checked by rendering (measured 0.13 to 0.14). A first fix searched for the smallest change and made the floors more saturated instead (`#C55669`, `#D67313`, `#F4AF33`): it passed (0.11 to 0.14) but Wafer Cliffs and Nebula Nest read as loud orange and yellow, and the quick review flagged it. Close views of all three versions: `WCP1_palette_near_<biome>_v001` (before), `_v002` (loud), `_v003` (final).
3. **Neon part colours:** every glow and ore keeps its intended colour in the bible, plus `glow_neon` / `ore_neon` with the chosen scale and the measured render. `BiomePalette.luau` exports `glowPart` and `orePart` (colour x scale) for Neon parts, and the glow rules in `palette_check.py` now use the measured render.
4. **Nebula Nest's wall** `#FFE2B8` to `#E8CBA2` (cap margin: +0.023 before the changes, +0.020 in the second wide capture after the stronger tile, then +0.053 at `#EED2A8`, then +0.066) and **Blossom Valley's cap** `#A8E67E` to `#B2F088` (+0.049 to +0.068), each tested by recolouring the parts in Studio and measuring before the data changed.

5. **Exact part colours:** `BiomePalette.luau` exports `glowPart` and `orePart` as exact floats (colour x scale), as the chart set them (`TestScenes.neonChart`). The bible prints them rounded to hex, and the chart's readout (`neon_chart_points.txt`) rounded the stored colours down, so the two differ by one unit in some channels. The close views of the final colours were captured with the earlier export, which rounded to whole units (at most one unit off).

## After the changes (measured)

Final colours, latest capture of each biome (`render/close_final_check.txt`, `render/wide_final_check.txt`). The model check (`palette_check.py`) also passes with 0 problems.

| Rule | Worst, close view | Worst, wide view | Rule | Margin |
|---|---|---|---|---|
| Checker step | 0.068 (Ember Core) | 0.068 (Ember Core) | 0.06 | 0.008 |
| Floor from its wall | 0.12 (Void Isles) | 0.12 (Wafer Cliffs, Star Side, Void Isles) | 0.10 | 0.02 |
| Ore from its floor | 0.31 (Jelly Sea, Nebula Nest) | 0.29 (Jelly Sea) | 0.20 | 0.09 |
| Cap above its wall | not sampled (out of frame) | +0.066 (Nebula Nest) | +0.05 | 0.016 |
| Glow hue, off its intended hue | 14° (Blossom Valley, Nebula Nest) | – | 15° (my target, not a brief rule) | 1° |
| Glows within two places alike | none | – | – | – |
| Magenta glow outside the first biome | none | – | – | – |

**The relational rules on rendered colours** (`render/render_rules.py`, `render/render_rules_final.txt`). The rules above are the ones measured per biome. Rule 2 (wall brightness for the tile) is a threshold on part colours and is not applied to rendered colours; the measured checker step stands in for it. The relational rules (accents against neighbours, near-duplicate walls, borders, temperatures, glows) were then run on the same rendered colours: borders, temperatures and glows pass, and **six fail although they pass in the model**:

| Pair | Rendered | Rule |
|---|---|---|
| Blossom Valley and Ember Core accents | 0.08 apart | 0.10 |
| Crystal Falls' accent and Blossom Valley's wall | 0.09 | 0.10 |
| Jelly Sea and Star Side accents (neighbours) | 0.18 | 0.20 |
| Nebula Nest's accent and Star Side's cap | 0.13 | 0.15 |
| Nebula Nest's accent and its own wall | 0.19 | 0.20 |
| Star Side and Void Isles walls (two apart) | hue gap 24°, dL 0.06 | 25° (unless dL ≥ 0.30) |

Three involve Jelly Sea or Nebula Nest, which the panel would swap out; all six are for the next palette pass, after Max's swap decision. Caps come from the wide view and the rest from the close views, so the cap pair mixes two views.

The margins are small: a different sun position, wall direction or graphics quality could push the checker step, the floors or the caps under their lines. Treat them as passing here, not as proven.

## Limits

- One lighting preset, one sun position, one wall orientation. In the pit the walls face every direction, so some walls will be lit more and some less than here; the margin over each rule is the only protection, and it is small (table above).
- One capture per view and per change; no repeat captures to measure noise (JPEG, median patches).
- Caps were measured only in the wide views; the close views do not frame them.
- The Neon chart was measured under the daytime surface preset. Underground ambience and Bloom are not set yet, and both change how Neon reads.
- Studio's desktop renderer at automatic quality, captured as JPEG. No phone was used; low-quality modes (no shadows, simpler lighting) were not measured for colour.
- The response curves are fitted to the same samples they predict (in-sample); the changes were therefore checked by rendering, not trusted from the curves.
- The Neon chart is a lookup for these exact colours. Any new glow or ore colour needs a new chart row.
- Accents drawn in Neon (Glow Circuit's windows, Void Isles' specks) were not calibrated; Void Isles' specks still render magenta.
- The two lighting fits in `render_fit_v001.json` (straight gains per face) were too rough for the floors and were not used for the changes.
