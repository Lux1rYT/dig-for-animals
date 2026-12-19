# Dig for Animals: launch icon and thumbnails (final)

Max's pick (2026-12-12, "Yes, B and Phoenix"): round 3 icon B (Phoenix); thumbnails in the order Phoenix, Abyss
Elder, Star Whale, Dig Deeper. Made by the GUI chat from our own stud animal renders (`make_launch_r3.py`). Nothing
here is uploaded yet: Max uploads at the launch paperwork step (Max-only list item 17).

| Order | File | What | Size |
|---|---|---|---|
| Icon | `00_icon_phoenix.png` | Phoenix icon | 512x512 PNG |
| Thumbnail 1 | `01_thumb_phoenix.jpg` | PHOENIX, SECRET, 1 IN 65K | 1920x1080 JPG |
| Thumbnail 2 | `02_thumb_abyss_elder.jpg` | ABYSS ELDER, CELESTIAL, +19.8B/S | 1920x1080 JPG |
| Thumbnail 3 | `03_thumb_star_whale.jpg` | STAR WHALE, DIVINE, +322M/S | 1920x1080 JPG |
| Thumbnail 4 | `04_thumb_dig_deeper.jpg` | DIG DEEPER ladder: +3/S, +5M/S, +322M/S, +19.8B/S | 1920x1080 JPG |
| Thumbnail 5 (Christmas) | `05_thumb_xmas_candy_cane_serpent.jpg` | CANDY CANE SERPENT, LEGENDARY, 1 IN 10K, CHRISTMAS EVENT! | 1920x1080 JPG |

## Where they go

On the Creator Dashboard, open the experience "Dig For Animals" (placeId 123439356753822, group SlopLab). Go to
Configure, then Places, then the start place (the starred one). The page names come from Roblox's docs as of October
2026 and may differ slightly.

1. **Icon**: upload `00_icon_phoenix.png` as the place icon. It shows only after it passes moderation.
2. **Thumbnails**: upload `01` to `04` in that order, so the Phoenix comes first. With 2 or more thumbnails active,
   Roblox's thumbnail personalisation tests them per player group. Leave all four active.

3. **Christmas (Dec 24, when the event opens):** add `05` as a fifth thumbnail. Keep `01` to `04` active and
   do not change any thumbnail for 7 days, so the test can run. Remove `05` when the event ends. The odds come
   from `tools/xmas2026/christmas-2026.patch` (Legendary, oneIn 10000); recheck them if the patch changes.
   Made by `art/ui/launch/make_xmas_samples.py` (Max picked the Serpent on 2026-12-18).

All six files are under 3 MB, the limit for personalised thumbnails.

## Before uploading

- **Recheck biome 10's income.** `GameConfig.Economy.layerIncome[10]` is 330,000, a placeholder (checked
  2026-12-12). If it changes, Thumbnails 2 and 4 show a wrong +19.8B/S. Then the GUI chat sets `LAYER_INCOME[10]` in
  `art/ui/launch/make_launch_r3.py`, reruns it and copies the two new files here.
- Star Whale (+322M/S, biome 8) and Phoenix (+5M/S, biome 6) use confirmed rows.
- If Max later accepts a round 4 set (`art/ui/launch/out/r4/`, drawn in Claude Design), it replaces these files.
