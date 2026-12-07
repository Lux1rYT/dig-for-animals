# Evidence: biome 5, Sudsy Springs, after one fix round, as Shovel Drop shows it (2026-12-05)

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
  ahead at about 38 degrees. A biome passed on the way deeper takes 0.5 to 0.8 seconds; the biome it stops in takes
  up to 3 seconds.
- **The stop.** At the stop the game draws a dirt floor at the stop height, out to the biome's walls. The camera is
  12 studs behind the animal and about 5 studs up.
  - **Today's camera** looks at the animal's middle (slightly down).
  - **The tilted camera** is the game's new stop camera (in the game's test build since 2026-12-05): it swings down
    round the animal by 15 degrees, so it sits about 2 studs over the dirt, 12.4 studs back, and looks level at the
    animal's middle.

## The biome

**Sudsy Springs, biome 5:** a giant's bathhouse, mint-tiled and kept warm by the lava below.
- **Its landmark:** the Overflowing Tub, a violet tub under a heap of white foam balls that reaches the ceiling.
- **Left:** a group of giant bath bottles and a pulled plug beside a steaming drain.
- **Right:** a giant tap feeding a cascade.
- **Walls:** soap-bar steps (the lowest level), tile with shelves (the middle level), and an arcade of arches (the
  top level).

## What the pictures show, and what is not the biome's

The pictures are in `D:\roblox obs\dig-for-animals\art\world\screens\drop_b05_v002\hud\`.
- `DROP_b05_fall_stop17_shovel80_hud.jpg`: the fall, two thirds of the way through the biome, before a stop on its
  lowest level.
- `DROP_b05_pass_shovel95_hud.jpg`: the fall when the shovel passes this biome on its way deeper (no dirt floor).
- `DROP_b05_stopI_110_a4_hud.jpg`: a stop on the top level, the shallowest possible stop.
- `DROP_b05_stopI_98_a4_hud.jpg`: a stop in the middle of the top level.
- `DROP_b05_stopII_60_a4_hud.jpg`: a stop in the middle level.
- `DROP_b05_stopIII_17_a4_hud.jpg`: a stop in the lowest level.
- The same four stops with the tilted camera: the same names ending `_tilt_hud.jpg`.

Not the biome's, so judge them as fixed:
- **The brown floor** at each stop and in the fall is the game's own dirt floor.
- **The dark brown band** overhead in the top-level stops is the game's crust, the dirt layer the shovel breaks
  through at the top of every biome.
- **The orange box** is a stand-in for the animal, 4 studs tall.
- **The grey bands** (the top 12% and the right fifth) mark where the game's HUD covers the screen. Their shape is
  approximate.
- Desktop, edit-mode captures; the biome's lighting preset is applied. Particles (steam, bubbles) are caught at one
  moment and show less than in motion.
