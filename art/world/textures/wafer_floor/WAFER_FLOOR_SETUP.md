# Wafer Cliffs dig floor: wafer-grid MaterialVariant (world chat, 2026-12-05)

Max (through the master chat, 2026-12-05): "wafer cliffs should resemble wafer instead of sand but every other biome is
good." This replaces Sand on Wafer Cliffs' dig floor, ground to the walls, crusts and shaft lining. Only Max uploads
(under SlopLab). The game-code chat wires the asset ids.

## Files (this folder; made by `art/world/textures/make_wafer_floor.py`, seeded, re-runnable)

| File | Use |
|---|---|
| `wafer_floor_color_v001.png` | ColorMap. Light grey, so the part colour tints it (tops 0.93, bevels 0.80, grooves 0.66, pits 0.50) |
| `wafer_floor_normal_v001.png` | NormalMap. OpenGL tangent space (flat 128, 128, 255) |
| `wafer_floor_roughness_v001.png` | RoughnessMap. Matte: tops 0.82, bevels 0.86, grooves 0.92, pits 0.95 |
| `wafer_floor_baked_v001.png` | Optional ColorMap already in biscuit and cocoa colours, for a white part. Not needed with the grey map |
| `wafer_floor_height_v001.png` | Height field the maps come from (reference only, do not upload) |
| `wafer_floor_preview_v001.png` | 3 x 3 tiles of the baked map with a near-black crack drawn on it (seam and crack check) |
| `wafer_floor_studio_preview_v001.jpg` | B03 at the stop camera and in the fall, the colour map on the stand-in floor |

Every map is 512 x 512 and holds 4 x 4 wafer squares: raised rounded squares, the grooves between them, a small round
pit where four squares meet, and fine baked grain with a darker toasted bevel.

## MaterialVariant

- Name: `DFA_WaferFloor` (any name; use it by name on parts, not as a global override of Sand).
- BaseMaterial: `Sand`. With all three maps supplied, the base only sets the footstep sound and the fallback. A part
  shows the variant only when `Part.Material` equals the BaseMaterial and `Part.MaterialVariant = "DFA_WaferFloor"`.
- MaterialPattern: `Regular`. Organic rotates and shifts the tiles and breaks the grid.
- StudsPerTile: `8`, so each wafer square is 2 studs (the dig floor's square, `Config.Tile.digSquare`). At the stop
  camera it is crisp. From the fall it is dense. `16` (4-stud squares, the walls' size) reads better from the fall but
  goes soft at the stop: 512 px over 16 studs is 32 px per stud. Both are in the preview sheet.
- ColorMap = color, NormalMap = normal, RoughnessMap = roughness. No MetalnessMap (0).

## Colours (part colour, which multiplies the grey map)

| | part colour |
|---|---|
| floor, ground to the walls, crusts | 200, 146, 92 (tried at the stop and in the fall, see the preview) |
| lining dark (bottom) | 104, 72, 50 |
| lining mid | 146, 104, 70 |
| lining light (top) | 196, 148, 100 |
| flat stones, if kept (SmoothPlastic) | 233, 218, 191 / 222, 162, 100 (sugar lumps, caramel chips) |

Under B03's light, 200, 146, 92 comes out a little more orange than the wafer walls. If the game's render does the
same, 196, 150, 104 is the next step toward the walls.

## Crack contrast (near-black crack 26, 18, 12 against the floor colour times each grey level)

Tops 5.9:1, bevels 4.5:1, grooves 3.3:1, pits 2.2:1. The pits are small dots, and a crack line mostly crosses tops and
grooves, so it stays readable (drawn check: `wafer_floor_preview_v001.png`).

## Measured and not measured

- Seamless: the wrap-around step equals the step between neighbouring pixels (colour 5.73 vs 5.71, normal 6.63 vs
  6.45, roughness 2.80 vs 2.86).
- Studio preview: a MaterialVariant fed from EditableImages renders flat in Studio (measured: plain colour, no maps).
  So the preview used Texture instances with the colour map on the stand-in floor's faces (`DropShots` + the game's
  `GroundFill`). **The normal and roughness maps have not been seen rendered.** They show only after Max uploads.
- Seams: each floor part carries its own grid. The game's ground pieces turn in 3-degree steps around the pit, so
  from the fall the grid shows radial seams and a polygon round the landing disc (see the preview). Whether a
  MaterialVariant maps per part the same way was not measurable before upload. If the seams bother Max, unrotated
  ground pieces carry one continuous grid. That would be a game-code change.
- Nothing was uploaded. The dev place was not touched. The world place was used for the preview only and was cleaned
  and saved.
