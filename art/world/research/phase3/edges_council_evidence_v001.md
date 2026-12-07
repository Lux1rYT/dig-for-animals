# Evidence: biomes 1-4 after the floor-edge fix, as Shovel Drop shows them (2026-12-05)

## The game

Dig for Animals is a Roblox game for players aged about 10 to 14, phone first. The world is a round pit, 128 studs
across, through ten stacked biomes. Each biome is a 128-stud band with landmarks on terraces round the pit.

The core loop is Shovel Drop:
- The player throws a shovel from the rim. The camera falls with it down the pit, past every biome.
- Each biome has three levels, a third of its height each. The shovel stops inside the deepest level the player has
  unlocked.
- An animal pops out where it stops. Then the animal is carried back up, and the camera passes every biome again.

So the views that matter are:
- **The fall.** The camera is 10 studs above the falling shovel and 14 studs off the pit's middle, looking down and
  ahead at about 38 degrees.
- **The stop.** At the stop the game draws a dirt floor at the stop height, out to the first wall it meets. The camera
  is the game's stop camera: about 2 studs over the dirt, 12.4 studs behind the animal and 5 studs to one side,
  looking level at the animal's middle.

## What changed, and why

The owner asked: "create so u cant see the edge of the "mud" floor/circle on the different levels on each biome ...
Make it connect to the biomes "wall" so it looks good and u just dont see the edge."

Before the fix, some terraces had their top a little above the dirt at some stops (0.3 to 8 studs). There the dirt
ended at a low step all round the pit, and the step's bright lip read as the edge of a mud circle. The fix moved
terraces so that at every stop a terrace top is either under the dirt or at least 8 studs above it (a wall):
- **Blossom Valley (B01):** the lower deck 8 to 0, the balcony 88 to 85.333.
- **Crystal Falls (B02):** the lower terrace 8 to 0, the upper shelf 64 to 42.667 (it could not rise: the geode and
  the trees on it would reach the ceiling).
- **Wafer Cliffs (B03):** the lower terrace 8 to 0, the plateau 72 to 74 (the dispenser and the giant lolly were made
  2 studs shorter so their tops stay where they were).
- **Glow Circuit (B04):** the street 4 to 0, the rooftops 52 to 42.667, the skyline deck 100 to 85.333.

Everything standing on a moved terrace moved with it, so props on a terrace now under the dirt partly stick out of it.

## The pictures

They are in `D:\roblox obs\dig-for-animals\art\world\screens\edges_v001\hud\`, and as one sheet per biome in
`D:\roblox obs\dig-for-animals\art\world\screens\edges_v001\` (`EDGE_B01_sheet_hud_v001.jpg` and so on).
Each picture is labelled in its bottom-left corner. Heights are studs above the biome's bottom:
- `stopI 100` and `stopI 93`: stops on the top level (+100 is the shallowest possible stop).
- `stopII 60` (B03: `stopII 65`, where its old step was): a stop on the middle level.
- `stopIII 17`: a stop on the lowest level.
- Extra stops where the old step was: B01 `stopIII 4`, B04 `stopII 48`.
- `fall stop17 shovel80`: the fall, two thirds of the way through the biome, before a stop on its lowest level.

Not the biome's, so judge them as fixed:
- **The plain floor** at each stop and in the fall is the game's own dirt floor (its colour differs per biome).
- **The dark band** overhead in the top-level stops is the game's crust, the dirt layer the shovel breaks through at
  the top of every biome.
- **The orange box** is a stand-in for the animal, 4 studs tall.
- **The grey bands** (the top 12% and the right fifth) mark where the game's HUD covers the screen. Their shape is
  approximate.
- Desktop, edit-mode captures; each biome's lighting preset is applied.

## Measured

- **Floor-edge scan** (`gen/FloorEdges.luau`: the game's 120 dirt rays at every whole stud of every stop range, a
  step between 0.3 and 8 studs just past where each ray stops; six or more rays flag a height):
  - Today's stops (`intoStuds` 20): B01 to B05, every level clear.
  - The older stops (`intoStuds` 10, only if the owner undoes that trial): B01 level III +28.7 to +32.7 and B03 level
    II +66.3 to +73.3 still show a step.
- **WorldChecks:** ALL CHECKS PASS (audit: 0 floating, 0 buried, 0 overlaps per biome; mobile budget no warnings);
  the self-test finds 8 of 8 planted faults. Overlap pass: 0 pairs in each of B01 to B04.
