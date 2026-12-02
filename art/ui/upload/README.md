# GUI upload pack (Dig for Animals)

Twelve PNGs hold every image the new GUI uses. All of it is our own art (drawn by
`art/ui/make_icons.py` and `art/ui/make_ui_textures.py`, or cut out of our own Blender renders).
Nothing here comes from the vault's icon pack or any other third party.

| File | What |
|---|---|
| `dfa_ui_atlas_icons.png` | 30 icons and snacks (round 5 added the lantern, the rope and the cage; round 11 the scroll), the fish, the corner rivet, the binder ring |
| `dfa_ui_atlas_animals.png` | 29 voxel animal portraits |
| `dfa_ui_atlas_shovels.png` | 24 shovel cards |
| `dfa_ui_atlas_boulders.png` | 12 boulders |
| `dfa_ui_stud.png`, `paper`, `stripes`, `pattern_dig`, `stitch` | textures that repeat (must stay whole) |
| `dfa_ui_sunburst.png`, `glow`, `tape` | big or stretched decorations |
| `dfa_ui_soil.png`, `wood`, `turf` | round 13: the dig-site textures that repeat (soil round every panel, wooden signs, the grass edge) |
| `dfa_ui_atlas_decor.png` | round 13: 20 decor pieces (grass tufts, flower, mushroom, five gems, sparkle, dirt clods, dirt pile, rocks, bone, corner roots) |
| `dfa_ui_atlas_banners.png` | round 13: the ten biome banners of the Index (pixel art, drawn with ResampleMode Pixelated) |

`manifest.json` lists every image, its sheet and its rectangle; `src/Client/Gui/AssetMap.luau` is the
same data for the game (both generated, do not edit).

## Upload (Max)

The game belongs to the group SlopLab, so the images must be uploaded **under the group**.

1. Open the published place (Dig For Animals) in Studio.
2. Upload the 17 PNGs from this folder under SlopLab, for example with the Asset Manager's import in
   that place, or with Creator Hub as the group.
3. Send Claude the 17 image ids (or paste them into `Assets.Ids` in `src/Client/Gui/Assets.luau`; the
   keys are the file names without `dfa_ui_` and `.png`).

The ids must be **image** ids (the number an ImageLabel's `Image` uses), not decal ids.

Re-running `py art/ui/make_ui_textures.py <folder>` rebuilds this folder; after any art change the
changed sheets need uploading again (their rectangles may move).
