# World brief, CP1: what was measured (v2)

Date: 2026-11-27. Place: `art/world/studio/DigForAnimals_World.rbxl` (a local file, never the published game).
Everything stands under `Workspace.World._Test`. The generators are in `art/world/gen/`. v1 of this record is in `versions/CP1_TESTS_v001.md`; v2 adds everything measured after the council review (marked **new**).

Labels used here:
- **Measured**: run in Studio today.
- **Computed**: arithmetic from `WorldConfig` (`art/world/world_numbers.py`), not a measurement.
- **Not tested**: said plainly where it applies.

Nothing here was tested on a real phone, with real art, or with more than one player. "Phone size" means Studio's device simulator at an iPhone 7's screen (667 x 375), not a phone.

## 1. Pit size: radius 48, 64 and 80

Three greybox hubs, identical except for `PIT_RADIUS`: rim walkway 16, station band 28, ring path 24, plots 64 x 48, 6 plots, 12 stalls, Dig Tower stand-in 96 studs tall at north.

### Walk times (Measured)

A script moved the real character at WalkSpeed 16 from waypoint to waypoint; time runs from the first step until it is within 2.5 studs of the end. Long routes go round the rim walkway, the shortest ring. Studio's `character_navigation` tool was run once as a check: plot gate to rim at radius 64 took 4.22 s over 65.8 studs, against 4.18 s over 66.5 studs for the script.

| Route (from plot 1) | Target | R 48 | R 64 | R 80 |
|---|---|---|---|---|
| Plot gate to pit rim | 5 s or less | 4.18 s | 4.18 s | 4.18 s |
| Plot spawn to pit rim | – | 3.35 s | 3.27 s | 3.35 s |
| To the stall 15° away | – | 2.70 s | 2.53 s | 2.73 s |
| To the stall 45° away (the worst case for "nearest sell stand" with 3 sell stands) | 8 s or less | 5.17 s | 5.90 s | 6.63 s |
| To the stall 105° away | – | 13.32 s | 15.17 s | 16.95 s |
| To the farthest stall (165° away), clockwise, stall served from the path side only | 20 s or less | 17.25 s | **20.07 s** | **22.95 s** |
| The same, the other way round (under the Dig Tower) | 20 s or less | 17.22 s | **20.08 s** | not run |
| To the farthest stall, served from the pit side too | 20 s or less | 14.45 s | 17.33 s | 20.53 s |

With stalls that serve only the ring path, radius 64 misses the farthest-station target by 0.07 s and radius 80 by 3 s. A second prompt on the pit side of every stall brings radius 64 to 17.33 s. Radius 80 still misses.

### Hub v2, after the council (new, Measured)

The council found the stalls indistinguishable and the plots hard to find. The greybox hub (`SurfaceBlockout.luau` v2, built at radius 64 as `SizeTests.R64_identity` and `R64_8plots_identity`) now has:
- **Stalls by group:** five groups (sell, shops, upgrades, info, event), each with its own colour and roof shape (striped awning, gable, stepped roof, board, tent), a sign of three or four words, and a floating icon word above it.
- **Both-side service:** a counter and a prompt marker on the path side and on the pit side of every stall.
- **Plots:** a 24-stud flag (six fences tall), a gate arch and a 3-stud stripe in the plot's colour from the gate to the rim.
- **Dig Tower:** the biome map is a box with the same ten-colour strip on all four faces.
- **Pit rim:** the top 8 studs of the pit wall show the first biome's colour.

| Check | Result |
|---|---|
| Farthest stall from plot 1, pit side, clockwise | 17.33 s (target 20) |
| The same, the other way round under the Dig Tower | 17.35 s |
| 8 plots: farthest stall clockwise (169° away) | 17.67 s |
| 8 plots: farthest the other way (158° away) | 16.73 s |
| Parts in the dig cylinder / unanchored | 0 / 0 (both hubs) |
| Parts | 1,024 (6 plots), 1,090 (8 plots) |

Two things were changed after looking (phone-size screenshots):
- With icons visible up to 260 studs, all twelve showed at once from a gate and covered the tower. At 110 studs, four show: the stalls next to you.
- Icons 64 pixels tall filled about a sixth of the small phone's height; they are now 40.
- One sign lost its second line behind its roof's ridge; signs now sit above the roof.

### Is the Dig Tower's sign visible from every plot? (new, Measured)

v1 said the biome map was readable from every gate. That was checked from one plot only. Rays from all six plot spawns to the single-faced v1 sign:

| From | Line of sight | Distance | Angular height | How face-on |
|---|---|---|---|---|
| Plots 1 and 6 (next to the tower) | 66% | 91 studs | 36° | 0% (edge-on) |
| Plots 2 and 5 | 87% | 149 studs | 23° | 44% |
| Plots 3 and 4 (across the pit) | 100% | 190 studs | 18° | 90% |

The two plots next to the tower saw the sign edge-on, so v1's claim was wrong for them. The biome map now has four faces.

### What you see (Measured, screenshots)

- From a plot gate the pit itself is not visible; only its lip is. With hub v2 a player at the gate sees: the plot-colour stripe leading to the rim, two coloured stalls with signs, the four nearest icons, the tower with the biome map, and the first biome's colour inside the pit across the way.
- From the rim the pit reads as an arena at 48, a plaza at 64 and a field at 80. At 80 the far stalls' signs are too small to read.
- On the phone-size view the biome map's colours read from the gate; its names do not.

### Size-dependent numbers (Computed)

| | R 48 | R 64 | R 80 |
|---|---|---|---|
| Dig blocks per 4-stud layer | 452 | 804 | 1,257 |
| Length of one of the 24 wall sides | 12.64 | 16.85 | 21.06 |
| Checker squares per wall side (4.213 studs wide) | 3 (odd) | 4 (even) | 5 (odd) |
| Time to cross the pit floor | 6 s | 8 s | 10 s |
| Far backdrop, seen from the near wall | 192 studs | 224 studs | 256 studs |
| Hub diameter to the boundary | 488 | 520 | 552 |

### Eight plots (Measured)

At radius 64 with 8 plots and 12 stalls (2, 1, 2, 1 round the ring; two always flank the tower): 0 parts in the dig cylinder; smallest gap between a stall and a plot path 4.5 studs; smallest gap between neighbouring plots' front corners 45 studs (80.6 with 6 plots). It fits. The 4.5-stud gap is tight for a group of players; it was not tested with more than one.

## 2. Band height: 128, 192 and 256

Three stacks of three dummy biomes at pit radius 64, gallery 96 deep, three terraces that step back as they rise. Stand-ins: 4 landmarks on the upper terrace, 4 flow strips, 24 props on the lower terrace. The test floor is the dig floor.

### Line of sight from the dig floor (Measured)

Rays from the eye (6.5 studs above the floor) to a grid of points on every cliff, the backdrop and the stand-ins of the middle biome. "Level view" counts points within 35° of level (a level camera's 70° field). "Raised" allows up to 70° above level.

**New:** the council's Skeptic pointed out that v1 used 64-stud landmarks at every height, so they were relatively smaller in taller bands, and one eye position. The test was repeated with landmarks that fill all the space above the upper terrace, from the pit centre and from 8 studs off the wall:

| Height | Floor at | Landmarks seen (centre / near wall) | Whole band seen | In a level view (centre / near wall) |
|---|---|---|---|---|
| 128 | top | 33% / 63% | 14% | 14% / 21% |
| 128 | middle | 100% / 100% | 43% | 43% / 44% |
| 128 | bottom | 100% / 100% | 58% | **57% / 44%** |
| 192 | top | 22% / 42% | 9% | 9% / 16% |
| 192 | middle | 100% / 100% | 40% | 40% / 42% |
| 192 | bottom | 100% / 94% | 59% | **31% / 32%** |
| 256 | top | 16% / 30% | 7% | 7% / 13% |
| 256 | middle | 100% / 100% | 41% | 37% / 40% |
| 256 | bottom | 100% / 95% | 60% | **24% / 25%** |

What this shows:

1. **The dig floor hides everything below eye level.** A digger sees only the part of a biome above them.
2. **Cliffs appear late.** The pit-edge cliffs are seen only in the bottom third. In the top 40% of every band the player sees the backdrop, tall landmarks, the ceiling and anything that hangs.
3. **Height matters at the top and the bottom of a band, not in the middle.** At the bottom, a level camera holds 57% (centre) or 44% (near the wall) of a 128 biome, against 31-32% at 192 and 24-25% at 256. At the top, 14% against 9% and 7%. In the middle the three heights are the same. So 128 is a measured preference, not a proof. That phone players rarely tilt the camera up is a vault rule of thumb, not something measured here.

### A second terrace profile (Measured)

Low terraces at 8% and 24% of the height, one tall back wall, and a high balcony at 78% for the landmarks:

| Height | Floor at | Seen | Level view | Landmarks seen | Backdrop seen |
|---|---|---|---|---|---|
| 128 | top | 18% | 18% | 66% (was 33%) | 83% (was 41%) |
| 128 | bottom | 62% | 60% | 100% | 20% |
| 192 | top | 10% | 10% | 60% (was 25%) | 50% (was 29%) |
| 192 | bottom | 66% | 40% | 100% | 16% |

Screenshots of this profile: `WCP1_phone_firstsight_top_v001.jpg` and `WCP1_phone_balcony_bottom_v001.jpg` (**new**).

### First sight (new, Measured)

The council asked to prove what a player sees on entering a biome. Band height 128, the second profile, plus stand-ins for things hanging from the ceiling (12 pieces, 12 to 28 studs long), slabs floating 30 to 44 studs under the ceiling, and one lead landmark from the middle terrace to 4 studs under the ceiling:

| Floor at | Hanging | Floating slabs | Lead landmark | Other landmarks | Backdrop | Whole band | Level view |
|---|---|---|---|---|---|---|---|
| top | 88% | 0% | 18% | 66% | 80% | 22% (was 14%) | 22% |
| middle | 100% | 100% | 63% | 100% | 59% | 43% | 43% |
| bottom | 88% | 100% | 100% | 100% | 19% | 64% | 56% |

Things that hang near the ceiling are the first thing a player sees; slabs floating 30 or more studs below it are not seen at all from the top. The biome bible now requires hanging and floating elements within 20 studs of the ceiling, and a lead landmark that reaches it. In the phone-size screenshot at the top of a band, the upper half of the screen is still the biome above and the trim band.

### Partly dug test (new, Measured)

The brief's test, run early because the council said the whole design rests on an open floor. The pit was filled with a plug from the player's floor (middle of a 128 band) up to the dig start, leaving a hole down the middle:

| Floor | Biome seen | Of the biome above |
|---|---|---|
| The whole pit floor open (radius 64) | 43% | 14% |
| A hole 40 studs wide | **0%** | 0% |
| A hole 12 studs wide | **0%** | 0% |

Screenshots: `WCP1_partly_dug_hole12_up_v001.jpg` (looking up a 12-stud shaft: dirt and a dot of sky) and `WCP1_partly_dug_hole40_raised_v001.jpg`. **The galleries only work if the floor a player stands on spans the whole pit.** What that means for the dig mechanic is in `WORLD_DESIGN.md`, section 9.

### Other numbers (Computed)

| | H 128 | H 192 | H 256 |
|---|---|---|---|
| World depth with 10 biomes | 1,296 | 1,936 | 2,576 |
| Dig layers per biome | 32 | 48 | 64 |
| Free fall from the rim to the bottom | 3.6 s, 713 studs/s | 4.4 s, 872 studs/s | 5.1 s, 1,005 studs/s |
| A lift you can stand on (30 studs/s, vault rule of thumb) | 43 s | 65 s | 86 s |
| Dig blocks per biome at radius 64 | 25,736 | 38,604 | 51,472 |

## 3. Surface pattern (style swatch)

One sample scene (checkered ground and path, a cliff with a cap and an uneven lip, a tree, a cloud, a fence, a glowing lantern) built once per option. Our own tile was drawn by `art/world/textures/make_tile.py`: 2 x 2 checker squares, each with an inset rounded-square outline. It is previewed in Studio through an EditableImage, so nothing has been uploaded.

| Option | How | Sample scene | Result |
|---|---|---|---|
| Texture overlay | One `Texture` per visible face showing a transparent overlay; the part's colour shows through | 29 parts + 13 textures | Works and matches the target look (Measured, screenshot) |
| Custom material | One `MaterialVariant` whose colour map is the tile on light grey; the part's colour tints it | 29 parts, nothing added | **Our tile could not be previewed**: a custom material does not draw an EditableImage. With one of the project's own uploaded images as a stand-in it draws, tiles and takes the part's colour (Measured, screenshot) |
| Parts only | Every checker square is its own part | 281 parts | A plain two-tone checker with no outline, at about 10 times the parts (Measured, screenshot) |

### Cost on one greybox biome (Measured in Studio's edit view, same camera)

| | Draw calls | Triangles | Instances added | Memory change |
|---|---|---|---|---|
| Plain parts (492 parts) | 39 | 2,429 | – | – |
| Custom material on the shell | 41 | 2,429 | 0 | +0.1 MB |
| Texture overlay on the shell | 43 | 2,769 | 480 | +0.2 MB instances, +0.4 MB parts graphics, +0.5 MB texture |

Both image options are cheap in Studio. The overlay adds a second see-through layer over every patterned wall; on phones, see-through layers cost fill rate (vault: "Mesh Optimization for Mobile"). Not measured on a phone. Both start their pattern at each part's own corner; the overlay can stretch and shift the tile per face, the material cannot.

### Tile strength on dark walls (new, Measured)

The council found the checker too faint on mid and dark colours. A second, stronger tile (`tile_overlay_strong_v001.png`: darker squares, heavier lines) was drawn and tried on dark teal, navy, dark brown and purple walls: it reads clearly on all four (`WCP1_swatch_dark_biomes_close_v001.jpg`), down to a wall luminance of 0.040. Glowing edge lines, a glowing stepped crack and glowing specks were tried as extra motifs; the specks need to be at least 1.2 studs to read.

### All ten palettes on real walls (new, Measured)

`Swatch.paletteWalls` builds one wall per biome from the generated `BiomePalette` module: the backdrop bands behind, the wall with its tile, a cap with an uneven lip, a dig floor of base and alternate blocks with one ore block, an accent block, a glow piece and the wall motif. Screenshots: `WCP1_palette_walls_left_v001.jpg`, `WCP1_palette_walls_right_v001.jpg`. Under the hub's lighting:
- the checker reads on every wall, the strong tile included;
- every floor stands apart from its wall;
- **Neon parts shift colour:** pale glows (pale cyan, warm white) render as plain white, and orange renders as yellow. Six glows were changed to stronger colours after the first look (the draft screenshots are kept as `..._draft_v001.jpg`). Glow Circuit's amber windows still render yellow on Neon; they need a deeper orange than the accent's hex when they are Neon parts.

### The ring joint (Measured)

- With square 4-stud tiles, a wall side of 16.85 studs ends in a sliver of a fifth square at every joint.
- With the tile 4.213 studs wide, exactly 4 squares fit each side and the checker runs on across the joint with no gap, no overlap and no flicker (ring 64). **New:** the same at ring 160 (10 squares per side), `WCP1_joint_ring160_v001.jpg`. It works on any ring whose distance from the centre is a multiple of 16; where that gives an odd number of squares (48, 80, 112, 144) every other side must be shifted by one square, which only the overlay can do.
- The overlay was also applied to the flat triangle pieces of a cap (the joint close-ups show their tops): it draws on them the same way.
- Floors and caps are one box and two flat triangles per side, so neighbours share an edge exactly. Cliff faces are one box per side; they overlap only behind the face.

### Low graphics quality (Measured in Studio only)

At Studio's edit quality level 1 the whole biome, up to 224 studs away, and the hub, up to about 400 studs away, were still drawn. Shadows and glow were gone, as expected. A real phone was not tested.

## 4. Automatic checks (Measured)

| Check | Result |
|---|---|
| Parts inside the dig cylinder: 3 hubs, the 8-plot hub, both v2 hubs | 0 in all |
| Parts inside the dig cylinder: 3 band stacks, the first-sight stack | 0 in all |
| Unanchored parts | 0 in every test |
| **New:** all plots identical (parts, sizes and places relative to each plot's pivot; colour and label aside) | Yes: 6 plots within 0.004 studs, 8 plots within 0.006 |
| **New:** the worldbuilding toolkit's `auditWorld` (floating, buried, overlapping, pivots) on plots, stalls and the Dig Tower | 0 issues, after setting each model's pivot to its bottom centre (the first run flagged 18 pivots left at the world origin) |
| **New:** the toolkit's `budgetReport(root, "mobile")` on hub v2 | 1,269 instances, 0 lights, 0 unanchored, no warnings (the first run flagged the rim lip's 36 small triangle pieces as colliding decor; they are now marked as deliberate collision) |
| Colour chain (`palette_check.py` v2, nine rules) | 0 problems |
| Fixed camera shots | `art/world/shots.json` (new) |

## 5. Things that went wrong, and what was done

- A scale dummy stood on the first timed route and blocked it for 30 s. Dummies are removed on the client before timing.
- The first screenshot of each new area was dark and had no sign text. The camera is parked at each view for a second first.
- Two captures sent at once: one timed out. Captures go one at a time.
- With 8 plots the first station spread put a stall under the Dig Tower. Fixed in `Layout.luau`.
- **New:** after one play test, Studio's edit viewport stopped drawing (0 frames a second) and screenshots timed out. Starting and stopping a play test again brought it back.
- **New:** the world place's Studio window had been closed between sessions; it was reopened from its file.
- **New:** the first biome-idea panel stalled when its curator hit its output limit while rewriting 40 ideas in full. It was rerun so the curator returns names only.

## 6. Screenshots

All in `art/world/screens/cp1/` (43 files):

| File | Shows |
|---|---|
| `WCP1_plan_R64_6plots_top_v001.jpg`, `WCP1_plan_R64_8plots_top_v001.jpg` | The v1 hub from straight above, north up |
| `WCP1_size_R64_overview_v001.jpg` | The v1 greybox hub from the south-east |
| `WCP1_size_R48_gate`, `R64_gate`, `R80_gate` | The player's view at a plot gate (v1) |
| `WCP1_size_R48_rim`, `R64_rim`, `R80_rim` | The player's view at the rim (v1) |
| `WCP1_identity_gate_v001.jpg`, `WCP1_identity_rim_v001.jpg` | **New:** hub v2 from a gate and from the rim |
| `WCP1_phone_identity_gate_v001.jpg` | **New:** hub v2 from a gate at phone size |
| `WCP1_band_H128_middle`, `H192_middle`, `H256_middle` | Level camera at the middle of a band |
| `WCP1_band_H128_bottom`, `H192_bottom`, `H256_bottom` | Level camera at the bottom of a band |
| `WCP1_band_H256_bottom_raised_v001.jpg` | The same with the camera tilted up 35° |
| `WCP1_band_H192_top_v001.jpg` | Level camera just after entering a band |
| `WCP1_firstsight_H128_top_v001.jpg`, `WCP1_phone_firstsight_top_v001.jpg` | **New:** the first-sight stand-ins at the top of a band |
| `WCP1_phone_balcony_bottom_v001.jpg` | **New:** the balcony profile from the bottom of a band, phone size |
| `WCP1_partly_dug_hole12_up_v001.jpg`, `WCP1_partly_dug_hole40_raised_v001.jpg` | **New:** the partly dug test |
| `WCP1_swatch_texture_overlay_v001.jpg`, `WCP1_swatch_parts_only_v001.jpg`, `WCP1_swatch_material_probe_standin_v001.jpg` | The three pattern options |
| `WCP1_swatch_dark_biomes_v001.jpg`, `WCP1_swatch_dark_biomes_close_v001.jpg` | **New:** the strong tile and the glow motifs on dark walls |
| `WCP1_palette_walls_left_v001.jpg`, `WCP1_palette_walls_right_v001.jpg` | **New:** all ten palettes on real walls |
| `WCP1_joint_fitted_v001.jpg`, `WCP1_joint_unfitted_v001.jpg`, `WCP1_joint_ring160_v001.jpg` | Ring joints, 14 studs away |
| `WCP1_phone_R64_gate_v001.jpg`, `WCP1_phone_band_H128_bottom_v001.jpg` | v1 views at phone size |
| `WCP1_quality1_R64_gate_v001.jpg`, `WCP1_quality1_band_H128_bottom_v001.jpg` | Studio's lowest graphics quality |
