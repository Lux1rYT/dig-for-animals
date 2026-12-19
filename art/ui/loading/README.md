# Loading screen picture

`loading_backdrop_upload.png` (1024 x 576) is the loading screen's picture: sky, grass, four biome layers with an
animal in each pocket and a "???" in the deep. `Gui/Loading.luau` digs the shaft and draws the shovel, the board, the
bar and the words over it. It is made by `make_loading_art.py` (`py make_loading_art.py` in this folder), which also
writes the full-size `loading_backdrop.png` and the sample sheet `sample_first_minute.jpg`.

## Upload (Max)

The game belongs to the group SlopLab, so the picture must be uploaded **under the group**, as for the 22 sheets in
`art/ui/upload/`.

1. Open the published place (Dig For Animals) in Studio. Do not publish it.
2. Upload `D:\roblox obs\dig-for-animals\art\ui\loading\loading_backdrop_upload.png` under SlopLab: Asset Manager,
   then Import (Bulk Import), in that place; or Creator Hub, Creations, the SlopLab group, Development Items, Images.
3. Send Claude the **image** id (the number an ImageLabel's `Image` uses, not a decal id), or put it in
   `src/Client/Gui/Assets.luau`: `loading_backdrop = "rbxassetid://<id>",` (the slot is there, commented out).

Until then the loading screen shows tunnel brown behind the same board, bar and title.
