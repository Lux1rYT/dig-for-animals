# Dig-floor soil palette for biomes 1-5, from the world chat (2026-12-05)

For the game-code chat's `GameConfig.FloorLooks.soil.byBiome` (Max: "make the digging/mud floor better. With textures
like mud and when u dig. But it would probably be the best if the floor matches the biomes."). The colours come from
each biome's measured world palette (`art/world/gen/ConfigB0N.luau`). They were picked by eye and corrected with a
measured darkening factor per material. They have not been rendered in the game's drop: the game-code chat's before and
after per biome decides.

## How much each built-in material darkens its colour (measured)

World place, Surface lighting, 20x20 swatches seen from 110 studs straight down, each next to a SmoothPlastic twin of
the same colour (120, 100, 84); mean over the middle of each swatch. The factor is on-screen colour / SmoothPlastic's,
per channel (R, G, B). "Grain" is the swatch's pixel spread at that distance, only to rank how busy each texture is: it
is larger up close, as at the stop camera. Image: `soil_material_swatches_v001.jpg` (rows 1-2: Mud, Ground, Sand,
Sandstone, Slate, Basalt, Limestone, Salt, Plaster, Concrete; row 3: pairs for Pebble, Asphalt, Rock, Granite).

| Material | Factor R, G, B | Grain | Reads as |
|---|---|---|---|
| Limestone | 0.98, 1.00, 1.04 | 6.5 | pale porous stone (travertine) |
| Sand | 0.91, 0.92, 0.92 | 4.2 | fine crumbs |
| Plaster | 0.88, 0.87, 0.85 | 1.9 | almost flat |
| Salt | 0.88, 0.86, 0.84 | 3.8 | sugar-like grains |
| Slate | 0.81, 0.80, 0.78 | 9.9 | stone plates (busy) |
| Pebble | 0.81, 0.75, 0.69 | 4.3 | small stones |
| Concrete | 0.79, 0.74, 0.68 | 2.4 | fine grit |
| Sandstone | 0.74, 0.70, 0.68 | 6.1 | layered rock |
| Basalt | 0.67, 0.67, 0.68 | 6.4 | dark grit, keeps the hue |
| Rock | 0.60, 0.55, 0.50 | 12.7 | rough rock (busiest) |
| Mud | 0.56, 0.54, 0.52 | 6.4 | clumpy mud |
| Asphalt | 0.44, 0.37, 0.31 | 1.1 | dark, flat |
| Ground | 0.43, 0.40, 0.35 | 4.2 | dark soil, warm |
| Granite | 0.35, 0.30, 0.25 | 9.6 | dark speckle |

So: part colour = wanted on-screen colour / factor. Mud cannot render lighter than about (143, 138, 133), Ground about
(110, 102, 89); Ground, Asphalt, Granite and (less) Concrete, Sandstone and Pebble pull blue down, so they turn a teal
or navy soil grey-brown.

## The view on texture against the flat look

- Everything else in the world is flat SmoothPlastic, so the floor becomes the one textured surface. Max asked for
  that ("textures like mud"), so some grain is right; the risk is a texture that reads as a different thing.
- Avoid on the dig floor: Slate, Rock, Granite (busy, read as stone slabs or rock, not ground you dig), Asphalt
  (a road), Ground (darkest and warmest: a cool biome turns brown).
- Fit: Mud (the clumpy mud Max means), Sand (crumbs), Salt (sugar or bath salts), Limestone (pale porous stone),
  Basalt (dark grit that keeps a cool hue), Concrete and Plaster (closest to the flat look, little grain).
- Keep the flat stones in SmoothPlastic (like the world's props) rather than Pebble: a flat stone on textured soil
  reads clearly, and Pebble darkens and warms them (factor 0.81, 0.75, 0.69).
- The near-black cracks need a soil that is not dark. Every soil below is lighter on screen than today's generic
  ground (108, 88, 72) and than the first Mud sample.

## Per biome

Each row gives the on-screen target and the part colour for the material (target / factor, rounded). The lining runs
dark (bottom) to light (top), as `shade` does now. Stones are SmoothPlastic, so part = on-screen.

### B01 Blossom Valley: Mud, rose-brown

Walls rose (cliffDeep 180, 102, 122), terraces sage, trunks 124, 78, 70. A muted rose-brown a step under the cliff.

| | on-screen | part (Mud) |
|---|---|---|
| soil | 140, 98, 96 | 250, 181, 185 |
| lining dark | 80, 54, 56 | 143, 100, 108 |
| lining mid | 108, 74, 74 | 193, 137, 142 |
| lining light | 142, 104, 102 | 254, 193, 196 |
| stones | 214, 188, 182 / 172, 146, 150 / 236, 220, 204 (the world's blush stone set) | same |

Today's `color = { 184, 132, 120 }` renders about (103, 71, 62): darker and more orange than the cliff's rose.

### B02 Crystal Falls: Mud, wet teal-grey

Walls teal (ceiling 34, 92, 96; rock 62, 100, 110; stone 96, 140, 150). Wet cave mud under the falls.

| | on-screen | part (Mud) |
|---|---|---|
| soil | 86, 114, 116 | 154, 211, 223 |
| lining dark | 40, 60, 64 | 71, 111, 123 |
| lining mid | 58, 82, 86 | 104, 152, 165 |
| lining light | 100, 130, 132 | 179, 241, 254 |
| stones | 96, 140, 150 / 72, 112, 124 / 138, 176, 184 | same |

Alternative: keep Slate (today's) for a rock floor; it is the busiest texture of the fitting ones. Today's Slate
(120, 150, 156) renders about (97, 120, 122), close to this target.

### B03 Wafer Cliffs: Sand, cocoa crumbs

Walls light wafer (biscuit 212, 160, 102), cake layers chocolate (104, 72, 56) and milk chocolate (140, 96, 70). A
cocoa-crumb floor darker than the wafer: it reads as floor against the light walls, and where the game's dirt stops on
a flat chocolate cake layer (B03 at +58) the stripe blends into the floor instead of reading as a rim.

| | on-screen | part (Sand) |
|---|---|---|
| soil | 150, 106, 76 | 165, 115, 83 |
| lining dark | 92, 64, 48 | 101, 70, 52 |
| lining mid | 120, 84, 60 | 132, 91, 65 |
| lining light | 176, 128, 88 | 193, 139, 96 |
| stones | 233, 218, 191 / 212, 160, 102 / 222, 162, 100 (vanilla, biscuit, caramel: sugar lumps and biscuit chips) | same |

Alternative: Sandstone (today's) for more grain; part = target / (0.74, 0.70, 0.68). Today's (214, 170, 120) renders
about (158, 119, 82): a light biscuit close to the walls.

### B04 Glow Circuit: Basalt, navy-grey grit

Walls navy (ceiling 46, 78, 126; deck 56, 78, 128; metal 96, 116, 152). The council found B04's floor near-black at the
stop camera, so this is a mid navy-grey, not dark.

| | on-screen | part (Basalt) |
|---|---|---|
| soil | 92, 104, 134 | 137, 155, 197 |
| lining dark | 48, 56, 78 | 72, 84, 115 |
| lining mid | 68, 78, 106 | 101, 116, 156 |
| lining light | 118, 132, 166 | 176, 197, 244 |
| stones | 150, 168, 198 / 124, 142, 178 / 96, 116, 152 (the world's metal set) | same |

Today's (120, 136, 176) renders about (80, 91, 120): a little darker than this target.

### B05 Sudsy Springs: Limestone, sage-mint travertine

Walls bright mint (134, 227, 184; cliffLow 110, 206, 166; teal 63, 146, 120). A step darker and greyer than the walls,
so the floor stays the quiet base and does not glare.

| | on-screen | part (Limestone) |
|---|---|---|
| soil | 136, 172, 156 | 139, 172, 150 |
| lining dark | 70, 110, 96 | 71, 110, 92 |
| lining mid | 98, 140, 124 | 100, 140, 119 |
| lining light | 150, 194, 174 | 153, 194, 167 |
| stones | 224, 236, 231 / 229, 214, 249 / 210, 204, 232 (soft white, pale lilac, foam shade: bath-bomb pastels) | same |

Alternative: Salt ("bath salts"), part = target / (0.88, 0.86, 0.84). Today's (196, 226, 212) renders about
(192, 226, 220), almost as light as the walls' whites.

## Limits

- One lighting (Surface) and one distance. The factors are per material, so they should hold under each biome's
  preset, but the pit's own light and the stop camera's grazing angle change how busy each texture looks.
- Not checked in the game's drop. Status: measured factors; colours reviewed, not rendered.
