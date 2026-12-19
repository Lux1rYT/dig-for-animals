# GUI upload: Christmas 2026 (Dig for Animals)

A separate upload from the launch pack in `art/ui/upload/`, which stays as it is (PACK FINAL, 22 PNGs).

| File | Asset name | Size | Holds |
|---|---|---|---|
| `dfa_ui_atlas_xmas.png` | `atlas_xmas` | 990 x 340 | 6 images: the 4 event animals (Candy Cane Serpent, Frost Fox, Gingerbread Bear, Jingle Reindeer), the Snowfall sky picture (`sky_Snowfall`) and the Index's Christmas banner (`banner_Christmas2026`) |

- **2026-12-18: the sheet changed.** It was 640 x 160 with the four animals only (Dec 12). Upload this file, not the Dec 12 one. If the Dec 12 file was already uploaded, upload this one again: the old id has no Snowfall picture and no banner, and the animal rectangles moved.
- The cells are 330 x 170 (4 units of padding), so the 320 x 90 pixel-art banner keeps its exact size. Draw the banner with `ResampleMode = Pixelated` (the Index does).
- The animal ids come from `art/animals_stud/events.csv` (event Christmas2026), and the portraits from each animal's `render/view_q34.png` and its mask, cut like the roster's. `sky_Snowfall` is drawn by `art/ui/icons2d/build_icons2d.py`; the banner by `art/ui/make_dig_art.py` (`make_xmas_banner`).
- `manifest.json` here lists the six rectangles. `src/Client/Gui/AssetMap.luau` already has them (sheet `atlas_xmas`).
- After Max uploads it under SlopLab, its IMAGE id goes in `Assets.Ids.atlas_xmas` (`src/Client/Gui/Assets.luau`, the commented line). Until then the pictures stay empty: the animal cards draw nothing, the sky pill falls back to Golden Hour's picture, and the Index's Christmas block shows its night-blue colour without the banner.
- `make_ui_textures.py` writes this folder on every run, and two runs in a row are byte for byte the same. The launch sheets in `art/ui/upload/` did not change (checked by checksum on 2026-12-18).
