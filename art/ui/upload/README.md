# GUI upload pack (Dig for Animals)

**PACK FINAL 2026-12-12 for the Christmas launch** (the GUI chat; Max uploads once). 22 PNGs, 268 images,
5.38 MB (2026-12-12: boulders Amethyst and Void Heart; 2026-12-11: boulders Moon Rock and Moon Cheese; 2026-12-10: boulders Quasar Rock and Supernova, the three pass card pictures, Nebula Ram without its base). Two rebuilds in a row are byte for byte the same; `manifest.json` and `AssetMap.luau` agree. Do not
re-run the build until the ids are in, or the four animal sheets' rectangles may move.

22 PNGs hold every image the new GUI uses. All of it is our own art (drawn by
`art/ui/make_icons.py`, `art/ui/make_dig_art.py` and `art/ui/make_ui_textures.py`, or cut out of our own
Blender renders).
Nothing here comes from the vault's icon pack or any other third party.

| File | What |
|---|---|
| `dfa_ui_atlas_icons.png` | 30 icons and snacks (round 5 added the lantern, the rope and the cage; round 11 the scroll), the fish, the corner rivet, the binder ring; round 18: the nine menu and button pictures (book, shovel, dig, chest, rebirth, scroll, magnifier, gift, gear) are graphic SVG drawings from `art/ui/icons2d/build_icons2d.py` (Max turned down the 3D renders) |
| `dfa_ui_atlas_animals_1.png` to `_4` | round 16: the stud animals of `art/animals_stud/roster.txt` (124 since the final roster, 2026-12-09), three-quarter portraits with an ink outline, 36 a sheet (the fourth 960 x 480) |
| `dfa_ui_atlas_shovels.png` | round 16: the 24 long cartoon shovels of `GameConfig.Shovels` |
| `dfa_ui_atlas_boulders.png` | 12 boulders |
| `dfa_ui_stud.png`, `paper`, `stripes`, `pattern_dig`, `stitch` | textures that repeat (must stay whole) |
| `dfa_ui_sunburst.png`, `glow`, `tape` | big or stretched decorations |
| `dfa_ui_soil.png`, `wood`, `turf` | round 13: the dig-site textures that repeat (soil round every panel, wooden signs, the grass edge) |
| `dfa_ui_atlas_decor.png` | round 13: 20 decor pieces (grass tufts, flower, mushroom, five gems, sparkle, dirt clods, dirt pile, rocks, bone, corner roots) |
| `dfa_ui_atlas_banners.png` | round 13: the ten biome banners of the Index (pixel art, drawn with ResampleMode Pixelated) |
| `dfa_ui_grass_blades.png`, `grass_drips` | round 18: the grass blades along the top of buttons and panels and the drips under a panel's grass (repeat, must stay whole) |

`manifest.json` lists every image, its sheet and its rectangle; `src/Client/Gui/AssetMap.luau` is the
same data for the game (both generated, do not edit).

## Upload (Max)

The game belongs to the group SlopLab, so the images must be uploaded **under the group**.

1. Open the published place (Dig For Animals) in Studio.
2. Upload the 22 PNGs from this folder under SlopLab, for example with the Asset Manager's import in
   that place, or with Creator Hub as the group.
3. Send Claude the 22 image ids (or paste them into `Assets.Ids` in `src/Client/Gui/Assets.luau`; the
   keys are the file names without `dfa_ui_` and `.png`).

The ids must be **image** ids (the number an ImageLabel's `Image` uses), not decal ids.

Re-running `py art/ui/make_ui_textures.py <folder>` rebuilds this folder; after any art change the
changed sheets need uploading again (their rectangles may move).
