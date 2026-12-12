# Evidence: biome 7, Upside Outback, after one fix round, as Shovel Drop shows it (2026-12-08)

## The game

Dig for Animals is a Roblox game for players aged about 10 to 14, phone first. The world is a round pit, 128 studs
across, through ten stacked biomes. Each biome is a 128-stud band with landmarks on terraces round the pit. The look
is a bright stud/voxel simulator style.

The core loop is Shovel Drop:
- The player throws a shovel from the rim. The camera falls with it down the pit, past every biome.
- Each biome has three levels, a third of its height each. The shovel stops inside the deepest level the player has
  unlocked.
- An animal pops out where it stops. Then the animal is carried back up, and the camera passes every biome again.

So the views that matter are:
- **The fall.** The camera is 10 studs above the falling shovel and 14 studs off the pit's middle, looking down and
  ahead at about 38 degrees. A biome passed on the way deeper takes 0.5 to 0.8 seconds; the biome it stops in takes
  up to 3 seconds.
- **The stop.** At the stop the game draws a dirt floor at the stop height, out to the biome's walls. The game's stop
  camera sits about 2 studs over the dirt, 12.4 studs behind the animal and 5 studs to its side, and looks level at
  the animal's middle.

## The biome

**Upside Outback, biome 7:** the far side of the world, upside down. Sunny gum-tree bushland hangs from the ceiling
(the land overhead), and below it is open blue sky with white clouds; the terraces are cloud banks. It is bright and
warm, and sits under Ember Core (a dark foundry) and above Star Side (space).
- **Its landmark, the Topsy Windmill,** in three sections, one per level:
  - its tower's root hanging from the land, with a glowing lamp globe and a stock tank (top level);
  - a big green wheel with cream blades, hanging upside down (middle level);
  - a sun shaft rising from a glowing gap in the cloud deck (lowest level).
- **Heroes:** a bottle tree with a crown of green balls and its own sun shaft (right), an upside-down homestead and a
  hanging sandstone mesa (left), an upside-down ute (pickup), and the sun painted in the sky.
- The land overhead carries hanging gum clumps, fences with budgies, a mailbox and a red-earth track.

## What the pictures show, and what is not the biome's

The pictures are in `D:\roblox obs\dig-for-animals\art\world\screens\drop_b07_v002\hud\`. All stops use the game's
stop camera.
- `DROP_b07_stopI_100_hud.jpg`: a stop on the top level, the shallowest possible stop.
- `DROP_b07_stopI_93_hud.jpg`: a stop in the middle of the top level.
- `DROP_b07_stopII_75_hud.jpg`: the middle level's shallowest stop.
- `DROP_b07_stopII_60_hud.jpg`: the middle of the middle level.
- `DROP_b07_stopII_44_hud.jpg`: the middle level's deepest stop.
- `DROP_b07_stopIII_33_hud.jpg`: the lowest level's shallowest stop.
- `DROP_b07_stopIII_17_hud.jpg`: the middle of the lowest level.
- `DROP_b07_stopIII_1_hud.jpg`: the lowest level's deepest stop.
- `DROP_b07_fall_stop17_shovel80_hud.jpg`: the fall, two thirds of the way through the biome, before a stop on its
  lowest level.
- `DROP_b07_pass_shovel95_hud.jpg`: the fall when the shovel passes this biome on its way deeper (no dirt floor).
- All ten on one sheet: `D:\roblox obs\dig-for-animals\art\world\screens\drop_b07_v002\DROP_b07_sheet_hud_v002.jpg`.

Not the biome's, so judge them as fixed:
- **The brown floor** at each stop and in the fall is the game's own dirt floor (this biome has no soil colour of
  its own yet).
- **The brown band** overhead in the top-level stops is the game's crust, the dirt layer the shovel breaks through at
  the top of every biome.
- **The orange box** is a stand-in for the animal, 4 studs tall.
- **The thin cyan lines** on the round floor in the pass frame are a teaser of the next biome down, drawn on the
  pit's bottom cap; they are not Upside Outback's.
- **The grey bands** (the top 12% and the right fifth) mark where the game's HUD covers the screen. Their shape is
  approximate.
- Desktop, edit-mode captures; the biome's lighting preset is applied. Particles (embers, smoke) are caught at one
  moment and show less than in motion.

## Hard gates (measured 2026-12-07)

All pass: WorldChecks ALL CHECKS PASS (no floating or buried props, 0 prop overlaps, markers, phone budget), the
self-test finds 8 of 8 planted faults, the cut-rule check finds 0 risks, and the floor-edge scan is clear on all three
levels. 1,414 parts, 1,614 instances, 10 lights, 20 emitters.

## Your task

Score from the pictures alone. For each criterion give 0, 1 or 2 with one line of reason that names a frame. Then:
- name what holds the biome back most;
- give the one fix you would make first;
- say what you could not judge from stills.

## Rubric: world / zone / level (score each criterion 0, 1 or 2)

| # | Criterion | Weight | 0 | 1 | 2 |
|---|---|---|---|---|---|
| W1 | Composition and focal point from the player's view | 3 | none | weak | strong |
| W2 | Navigation readability (landmarks, sight lines, which way is which) | 3 | lost | ok | obvious |
| W3 | Style cohesion (materials, palette, asset style) | 2 | mixed | minor clashes | cohesive |
| W4 | Lighting and atmosphere mood | 2 | default | tuned | striking |
| W5 | Detail density (no empty flats, no clutter) | 1 | empty or cluttered | uneven | balanced |
| W6 | Scale against the R15 avatar | 1 | wrong | mostly right | right |

The score out of 10 is sum(weight x score) / 24 x 10. The bar is 8.5.

**Calibration anchor:** biome 5 (Sudsy Springs) scored 8.8 at the game's stop camera after one fix round; its frames
are in `D:\roblox obs\dig-for-animals\art\world\screens\drop_b05_v002\hud\` (files ending `_tilt_hud.jpg`). Score what
you see now on its own merits.
