# Pit dressing: the stud mesh kit (props chat, 2026-12-18)

The digging site's dressing as Blender meshes in the props' stud look. It replaces the part version (PitDressing v6,
about 248 Parts) piece for piece, with the same silhouettes, spots and sizes. Max asked through the master chat: "The
digging stuff around the digging site. Make the models in blender instead." The world chat's spec is
`art/world/handover/pit_dressing/MESH_SPEC.md`. Max approved the sample (the big heap and its shovel) and then said
**"Build the full kit"** (2026-12-18).

Status: built and checked in Blender. Not imported and not run in Studio.

## Files

- `out/pit_v1/kit/PitKit.glb`: 7 pieces, 27 meshes, 1,570 triangles, the stud image (133 KB).
  - `check_glb.py`: OK.
  - `glb_checks.py --allow-open`: 0 FAIL, 1 WARN. The WARN is a volume guess on the shovel grip's open shell. Every
    face's winding was checked against its outward normal: 785 of 785 agree.
- `studio/PropKitData_PitKit.luau`: the setup data for `studio/PropKitSetup.luau`, from `make_studio_data.py`.
- `out/pit_v1/kit/pit_kit_sheet.png`: the contact sheet. It shows today's parts and the meshes on all six plots, from
  the spec's spawn and pit-edge cameras and from the sample's close view, then the seven pieces.
- Source:
  - `pit_v1/__init__.py`: the pieces.
  - `kits.py`: kit `pit`.
  - `build.py`: `prop_quads` lets one piece be made of several grids, each moved by its own matrix. That is how the
    shovel is leaned and how each piece is set on its pivot. A kit with one grid per piece builds exactly as before:
    the fence kit rebuilt with identical stats.
  - `pit_v1/kit_scene.py` and `pit_v1/kit_sheet.py`: the pictures.
- Rebuild:
  1. `blender -b --factory-startup --python-exit-code 1 --python build.py -- <ABS out/pit_v1/kit> --kit=pit`
  2. `py -B check_glb.py <out>`
  3. `py -B make_studio_data.py <out>`
  4. For the pictures: `blender ... --python pit_v1/kit_scene.py -- <ABS out>/scene`, then
     `py -B pit_v1/kit_sheet.py <out>`.

## Pieces

Sizes are the meshes' boxes in Roblox axes (X along the rim, Y up, Z out of the pit), in studs. In the world there are
6 of each plot piece and 18 wall spills: about 9,500 triangles in all, against the spec's rough 30,000.

| Model | Replaces | Size X x Y x Z | Spec box | Triangles |
|---|---|---|---|---|
| PitHeapBig | HeapBig, with the shovel | 11.4 x 15.6 x 9.0 | 10.5 x 13.9 x 9.3 | 426 |
| PitHeapSmall | HeapSmall | 8.0 x 4.5 x 6.0 | 7.7 x 4.6 x 5.9 | 196 |
| PitHole | Hole | 8.0 x 1.2 x 6.5 | 8.1 x 0.9 x 6.2 | 324 |
| PitSpill | Spill | 15.0 x 7.5 x 2.5 | 15.0 x 7.2 x 2.4 | 232 |
| PitWallSpillWide | WallSpill, about 14.5 x 5 | 14.0 x 5.0 x 0.5 | 14.5 x 5 | 166 |
| PitWallSpillMedium | WallSpill, about 12 x 4.5 | 12.0 x 4.5 x 0.5 | 12 x 4.5 | 136 |
| PitWallSpillNarrow | WallSpill beside a stair | 7.0 x 4.5 x 0.5 | 7 x 4.4 | 90 |

- **PitHeapBig**: the approved sample, unchanged. The shovel is baked in as its own MeshParts. It leans as today: 20
  degrees along the rim (toward +X) and 8 degrees away from the pit, its blade toward the plot's spawn. The heap body
  stays inside the spec's box. Only the shovel's D grip goes past it: its top is 15.6 above the rim and reaches about
  1 stud further along +X than today's grip, at 14-15.6 studs up.
- **PitHeapSmall**: three tiers of 1.5 studs, dark to light, a stepped top, chunks over the bottom tier's edge, and
  two loose clods.
- **PitHole**: a dark disc 4.2 across, in a low lumpy ring with seven clods (the part version's ring of radius 2.5),
  and a spoil lump beside it. The disc's top is 0.2 above the rim top. The highest point is 0.9 above the rim top
  (the spec's limit), and the mesh sinks 0.3 into the rim top.
- **PitSpill**:
  - Five stepped strips of earth hang down the wall. They are the part version's SPILL widths and drops; the deepest is
    6.5 below the lip's top, at X -2.75.
  - A band of earth runs along the top edge in front of the lip's face. Its top is flush with the lip's top, so the
    yellow lip still shows all round the pit.
  - Two lumps lie on the lip (LUMPS).
- **The three WallSpills**: the same strips and band, without lumps.
- **Colours**: the strips take the two darker earth tones in turn. They read as earth on the dark wall from across
  the pit and stay quieter than the heaps.

## Pivots, for the swap

Every template's pivot is its Blender origin, so `WorldPivot` is the identity in `ServerStorage.PropKit.PitKit`.

- **PitHeapBig, PitHeapSmall, PitHole**: the pivot is today's part version's pivot on plot 1, as in MESH_SPEC's
  table. Use the table's positions and yaws unchanged. The mesh's box is not centred exactly on it: see the
  offsets below.
- **PitSpill**: the pivot is MESH_SPEC's pivot: y -4.9 in the world, 0.7 out from the wall face, middle of the side.
  The table works unchanged here too.
- **WallSpills**: the pivot is the bottom of the box, at its middle along the wall, **on the wall face**. The box's
  back lies on the wall face, as the spec asks. Place it at `frameAt(pit, angle, apothem, 1.5 - height)`: height 5.0
  (wide) or 4.5 (medium and narrow), so the bottom is at y -3.5 or -3.0 and the top is flush with the lip's top
  (y 1.5).
- **Plots 4-6**: these mirror the layout, not the mesh. On every plot the shovel leans toward +X of its heap's own
  frame. Turn the heap 180 degrees there if the lean should point the other way.

Mesh box against the pivot, in Roblox axes (low, high):

| Model | X | Y | Z |
|---|---|---|---|
| PitHeapBig | -5.19, 6.23 | 0, 15.65 | -4.37, 4.63 |
| PitHeapSmall | -3.58, 4.42 | 0, 4.5 | -3.16, 2.84 |
| PitHole | -4.02, 3.98 | -0.3, 0.9 | -3.09, 3.41 |
| PitSpill | -7.5, 7.5 | -0.1, 7.4 | -1.2, 1.3 (the wall face at -0.7) |
| PitWallSpillWide | -7, 7 | 0, 5 | -0.5, 0 |
| PitWallSpillMedium | -6, 6 | 0, 4.5 | -0.5, 0 |
| PitWallSpillNarrow | -3.5, 3.5 | 0, 4.5 | -0.5, 0 |

## Hard limits (MESH_SPEC), as built

- **Into the pit**: below the rim top, every spill stands at most 0.5 out from the wall face. The limit is 0.55.
- **Lowest point**: PitSpill's lowest point is y -5.0. The wall spills' lowest point is -3.5. The limit is -6.0.
- **Stairs**: the narrow wall spill is 7.0 wide. It replaces the short spills, including the 3.4-wide spot.
- **Attachments**: the models carry none, so the swap adds them.
  - `Pop` at the top of the heap's cap: (-0.19, 8.0, 0.63) in PitHeapBig's pivot frame. The spec suggested
    (0.6, 8.0, 0.6).
  - `Dust` in front of the deepest strip: (-2.75, -1.6, -2.55) in PitSpill's pivot frame.
- **Collision**: none in the data (`collide = {}`). Shadows are on for the two heaps. The swap sets CanCollide,
  CanQuery, CanTouch and CastShadow itself, as the spec says.

## Colours (final values, for the world chat's notes)

| Key | RGB | Used on |
|---|---|---|
| spoilDark | 150, 86, 46 | bottom tiers, chunks, every other strip, the hole's ring |
| spoil | 174, 104, 56 | second tiers, the other strips, the bands, half the hole's clods |
| spoilLight | 198, 126, 70 | third tiers, the lumps on the lip |
| spoilTop | 220, 150, 88 | the big heap's top tier and cap, the small heap's top clod |
| clodDark | 118, 68, 38 | loose clods |
| holeDark | 52, 36, 26 | the hole (the part version's colour) |
| steel | 118, 124, 134 | the shovel's blade |
| steelLight | 190, 196, 204 | the blade's worn tip |
| handle | 204, 142, 105 | the shovel's handle (the part version's wood) |
| handleDark | 150, 98, 66 | the collar and the D grip |

These sit on the pit wall (84, 58, 40), the floor (120, 86, 60) and the rim's planks (204, 160, 108) and
(184, 140, 92).

## Max: the import (about two minutes; only Max imports)

1. Open `art/world/props_stud/studio/PropKit_Preview.rbxl`, the same place as the fence kit.
2. File > Import 3D > `art/world/props_stud/out/pit_v1/kit/PitKit.glb`.
   - Creator: the group **SlopLab**.
   - Scale: 1 stud.
   - Merge meshes: off.
   - Use imported pivot: on.
   - Anchored: on.
3. Expect black-and-dotted meshes before the setup (the stud image as a texture). The setup fixes that.
4. Say "imported".

The props chat then:
1. Checks that every mesh and the image belong to SlopLab.
2. Runs `PropKitSetup.run({ root = <the import>, data = require(PropKitData_PitKit), kit = "PitKit" })` and `check`
   with the same `data` and `kit`. `check` must print an empty string, as in `IMPORT.md`, section 2.
3. Writes the ids into `studio/asset_ids.json` as a `"pit"` block, backing up the file first.
4. Sends the world chat the 7 model names, the block's name and the sizes as imported.
