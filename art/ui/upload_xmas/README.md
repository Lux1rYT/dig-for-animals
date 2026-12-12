# GUI upload: Christmas 2026 (Dig for Animals)

A separate upload from the launch pack in `art/ui/upload/`, which stays as it is (PACK FINAL, 22 PNGs).

| File | Asset name | Size | Holds |
|---|---|---|---|
| `dfa_ui_atlas_xmas.png` | `atlas_xmas` | 640 x 160 | 4 event animals: Candy Cane Serpent, Frost Fox, Gingerbread Bear, Jingle Reindeer (99 KB) |

- The ids come from `art/animals_stud/events.csv` (event Christmas2026), and the portraits from each animal's `render/view_q34.png` and its mask, cut like the roster's.
- `manifest.json` here lists the four rectangles. `src/Client/Gui/AssetMap.luau` already has them (keys `animal_FrostFox`, `animal_JingleReindeer`, `animal_GingerbreadBear`, `animal_CandyCaneSerpent`, sheet `atlas_xmas`).
- After Max uploads it under SlopLab, its id goes in `Assets.Ids.atlas_xmas` (`src/Client/Gui/Assets.luau`, the commented line). Until then their card pictures stay empty (Assets.Apply skips an image whose sheet has no id).
- `make_ui_textures.py` writes this folder on every run, and two runs in a row are byte for byte the same.
