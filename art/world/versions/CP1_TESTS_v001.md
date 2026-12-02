# World brief, CP1: what was measured

Date: 2026-11-27. Place: `art/world/studio/DigForAnimals_World.rbxl` (a local file, never the published game).
Everything stands under `Workspace.World._Test`. The generators are in `art/world/gen/`.

Labels used here:
- **Measured**: run in Studio today.
- **Computed**: arithmetic from `WorldConfig` (`art/world/world_numbers.py`), not a measurement.
- **Not tested**: said plainly where it applies.

Nothing here was tested on a real phone, with real lighting, with real art, or with more than one player.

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
| To the farthest stall (165° away), clockwise | 20 s or less | 17.25 s | **20.07 s** | **22.95 s** |
| To the farthest stall, the other way (under the Dig Tower) | 20 s or less | 17.22 s | **20.08 s** | not run |

Result: radius 48 meets all three targets. Radius 64 misses the farthest-station target by 0.07 s. Radius 80 misses it by 3 s.

What moves the farthest-station time is the rim's circumference plus the walk round the stall to its front.

### A fix that was measured: stalls that also serve from the pit side

The stalls face the ring path, so a player coming round the rim has to walk past a stall and round to its front. With a second prompt spot on the pit side of every stall (13 studs from its centre, the same as the path side), the farthest stall is reached straight from the rim:

| Farthest stall (165° away), prompt on the pit side | R 48 | R 64 | R 80 |
|---|---|---|---|
| Measured | 14.45 s | **17.33 s** | 20.53 s |

Radius 64 then meets the target with 2.7 s to spare. Radius 80 still misses it.

### What you see (Measured, screenshots)

- From a plot gate the view is the same at all three sizes: the path, two stalls with readable signs, the rim, the Dig Tower across the pit. The pit itself is not visible from a gate; only its lip is.
- From the rim the pit reads as an arena at 48, a plaza at 64 and a field at 80. At 80 the far stalls' signs are too small to read.
- The Dig Tower's biome map sign is readable from every plot gate at all three sizes. From the rim next to the tower the top of a 96-stud tower is out of frame.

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

Built at radius 64 with 8 plots and 12 stalls (2, 1, 2, 1 round the ring; two always flank the tower). 0 parts in the dig cylinder. Smallest gap between a stall and a plot path: 4.5 studs. Smallest gap between neighbouring plots' front corners: 45 studs (80.6 with 6 plots). It fits; the stalls next to the paths are tight.

## 2. Band height: 128, 192 and 256

Three stacks of three dummy biomes at pit radius 64, gallery 96 deep, three terraces that step back as they rise. Stand-ins: 4 landmarks 32 x 64 x 32 on the upper terrace, 4 flow strips, 24 props on the lower terrace. The test floor is the dig floor.

### Line of sight from the dig floor (Measured)

Rays from the eye (6.5 studs above the floor, pit centre) to a grid of points on every cliff, the backdrop and the stand-ins of the middle biome. "Level view" counts points within 35° of level (a level camera). "Raised" allows up to 70° above level (camera tilted up 35°).

| Height | Floor at | Seen | In a level view | Camera raised | Of the biome above |
|---|---|---|---|---|---|
| 128 | top | 14% | 14% | 14% | 35% |
| 128 | middle | 43% | 43% | 43% | 13% |
| 128 | bottom | 58% | 57% | 58% | 10% |
| 192 | top | 10% | 10% | 10% | 49% |
| 192 | middle | 40% | 40% | 40% | 13% |
| 192 | bottom | 58% | **31%** | 58% | 10% |
| 256 | top | 8% | 8% | 8% | 48% |
| 256 | middle | 40% | 38% | 40% | 10% |
| 256 | bottom | 59% | **24%** | 59% | 8% |

What this shows:

1. **The dig floor hides everything below eye level.** A digger sees only the part of a biome that is above them. At the top of a band they see 8 to 14% of it, and more of the biome they just left.
2. **Cliffs appear late.** The pit-edge cliff and the second cliff are seen only from the bottom third. In the top 40% of every band the player sees the backdrop, tall landmarks, the ceiling and anything that floats or hangs. With 256, the 64-stud landmarks were not visible at all from the top.
3. **Tall bands leave a level camera.** At the bottom of a 128 band, 57% of the biome is inside a level frame. At 192 it is 31%, at 256 it is 24%; the rest needs the camera tilted up, which phone players rarely do.

### A second terrace profile (Measured)

Low terraces at 8% and 24% of the height, one tall back wall, and a high balcony at 78% for the landmarks:

| Height | Floor at | Seen | Level view | Landmarks seen | Backdrop seen |
|---|---|---|---|---|---|
| 128 | top | 18% | 18% | 66% (was 33%) | 83% (was 41%) |
| 128 | bottom | 62% | 60% | 100% | 20% |
| 192 | top | 10% | 10% | 60% (was 25%) | 50% (was 29%) |
| 192 | bottom | 66% | 40% | 100% | 16% |

A high balcony puts the landmarks in the first view. It does not change rule 1.

### Other numbers (Computed)

| | H 128 | H 192 | H 256 |
|---|---|---|---|
| World depth with 10 biomes | 1,296 | 1,936 | 2,576 |
| Dig layers per biome | 32 | 48 | 64 |
| Free fall from the rim to the bottom | 3.6 s, 713 studs/s | 4.4 s, 872 studs/s | 5.1 s, 1,005 studs/s |
| A lift you can stand on (30 studs/s, vault rule of thumb) | 43 s | 65 s | 86 s |
| Dig blocks per biome at radius 64 | 25,736 | 38,604 | 51,472 |

Dig blocks in the whole world: 144,765 (R 48, H 128), 386,039 (R 64, H 192), 804,248 (R 80, H 256). If six players clear the whole floor at 2 blocks a second each, one biome takes 20 minutes at R 48 and H 128, 54 minutes at R 64 and H 192, and 112 minutes at R 80 and H 256.

## 3. Surface pattern (style swatch)

One sample scene (checkered ground and path, a cliff with a cap and an uneven lip, a tree, a cloud, a fence, a glowing lantern) built once per option. Our own tile was drawn by `art/world/textures/make_tile.py`: 2 x 2 checker squares, each with an inset rounded-square outline. It was previewed in Studio through an EditableImage, so nothing has been uploaded.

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

Both image options are cheap here. The differences that matter:
- The overlay adds a second see-through layer over every patterned wall (the extra 340 triangles). On phones, see-through layers cost fill rate (vault: "Mesh Optimization for Mobile"). This was not measured on a phone.
- The custom material adds no instances and covers every face of a part. The overlay needs one `Texture` per visible face.
- Both start their pattern at each part's own corner (Measured for the material with the stand-in image; vault note "Tiling Trim Sheets and Decal Tricks" for textures). Neither is aligned to the world.
- The overlay can stretch the tile sideways and shift it per face. The material has one tile size and no shift.

### The ring joint (Measured, two close-ups)

- With square 4-stud tiles, a wall side of 16.85 studs ends in a sliver of a fifth square at every joint.
- With the tile 4.213 studs wide, exactly 4 squares fit each side and the checker runs on across the joint with no gap, no overlap and no flicker. This works on any ring whose distance from the centre is a multiple of 16. Where that gives an odd number of squares (48, 80, 112, 144) every other side must be shifted by one square, which only the overlay can do.
- Floors and caps are made of one box and two flat triangles per side, so neighbours share an edge exactly (0 overlap). Cliff faces are one box per side: their faces meet at the corners and overlap only behind the face, where nothing is seen.

### Low graphics quality (Measured in Studio only)

At Studio's edit quality level 1 the whole biome, up to 224 studs away, and the hub, up to about 400 studs away, were still drawn. Shadows and glow were gone, as expected. A real phone was not tested.

## 4. Automatic checks (Measured)

| Check | Result |
|---|---|
| Parts inside the dig cylinder, 3 hubs + the 8-plot hub | 0, 0, 0, 0 |
| Parts inside the dig cylinder, 3 band stacks | 0, 0, 0 |
| Unanchored parts | 0 in every test |
| Test geometry in the place | 11,097 parts under `Workspace.World._Test` |

## 5. Things that went wrong, and what was done

- A scale dummy stood on the first timed route and blocked it for 30 s. The dummies are now removed on the client before timing; the route was run again.
- The first screenshot of each new area was dark and had no sign text. The camera is now parked at each view for a second before the capture.
- Two captures sent at once: one timed out. Captures go one at a time.
- With 8 plots the first station spread put a stall under the Dig Tower. Fixed in `Layout.luau`: the north sector always gets two stalls.

## 6. Screenshots

All in `art/world/screens/cp1/`:

| File | Shows |
|---|---|
| `WCP1_plan_R64_6plots_top_v001.jpg`, `WCP1_plan_R64_8plots_top_v001.jpg` | The hub from straight above, north up |
| `WCP1_size_R64_overview_v001.jpg` | The greybox hub from the south-east |
| `WCP1_size_R48_gate`, `R64_gate`, `R80_gate` | The player's view at a plot gate |
| `WCP1_size_R48_rim`, `R64_rim`, `R80_rim` | The player's view at the rim |
| `WCP1_size_R48_path_high_v001.jpg` | Along a plot path from above head height |
| `WCP1_band_H128_middle`, `H192_middle`, `H256_middle` | Level camera at the middle of a band |
| `WCP1_band_H128_bottom`, `H192_bottom`, `H256_bottom` | Level camera at the bottom of a band |
| `WCP1_band_H256_bottom_raised_v001.jpg` | The same with the camera tilted up 35° |
| `WCP1_band_H192_top_v001.jpg` | Level camera just after entering a band |
| `WCP1_swatch_texture_overlay_v001.jpg` | The sample scene with our tile as an overlay |
| `WCP1_swatch_parts_only_v001.jpg` | The sample scene built from one part per square |
| `WCP1_swatch_material_probe_standin_v001.jpg` | A custom material tiling and tinting a stand-in image |
| `WCP1_joint_fitted_v001.jpg`, `WCP1_joint_unfitted_v001.jpg` | One ring joint, 14 studs away |
| `WCP1_phone_R64_gate_v001.jpg`, `WCP1_phone_band_H128_bottom_v001.jpg` | The same views at a small phone's size (667 x 375) |
| `WCP1_quality1_R64_gate_v001.jpg`, `WCP1_quality1_band_H128_bottom_v001.jpg` | Studio's lowest graphics quality |
