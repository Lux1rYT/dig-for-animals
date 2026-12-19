# Pit inner walls: pictures for Max to pick (world chat, 2026-12-18)

The master chat asked for pictures only: no dev place writes, nothing saved. The pictures come from the world place
(`art/world/studio/DigForAnimals_World.rbxl`), and the wall was put back exactly afterwards: 88 of 88 parts pink and
28 of 28 textures as before. The place was not saved.

What changes: the pit rim's wall band (HubBuild's `RimWall*` parts, 88 in all), from the floor up to the rim. The
pink is WorldConfig's `teaser` colour (230,169,182), which hints at Blossom Valley below. The tile is the soft
overlay texture on 28 wall panels.

- A: pink, as today
- B: dark earth (84,58,40) with the tile
- C: dark earth (84,58,40) without the tile (the textures hidden)
- x: light earth (172,132,92) with the tile, a test that was not chosen. The light stairs blend into it.

Why dark earth: the master asked for a clear step against the dirt floor (120,86,60) and the dressing spills
(125,85,55). Dark earth sits about 30 grey levels below both (light earth would sit about 46 above). It also keeps the
stairs (204,160,108) clear against the wall.

Views:
- `_spawn`: camera 10 studs behind and 11.5 above Plot 1's spawn, looking at the pit centre.
- `_pitedge`: camera on the rim at Plot 1's arrival, looking across the pit.

The floor in the pictures is a stand-in for game code's run-time RestFloor: top y -8, SmoothPlastic dirt
(120,86,60), as Max asked game code to make it. The world place's own `_Test.TestFloor` was set aside for the
pictures.

If Max picks B or C, the plan is about 1.5 h:
- a new WorldConfig key, used by HubBuild, so a hub rebuild keeps the colour;
- a dev chunk that recolours the existing parts in place, with no rebuild;
- a rehearsal on a copy, then the dev place on game code's hand-over.

It goes into Saturday only if Max picks by midday and game code can spare the dev place. Otherwise it waits until
after launch.

## Picked: B (2026-12-18)

Max, through the master chat: "Which ever they want". The world chat picked B, dark earth (84,58,40) with the tile.
- In the world place since 2026-12-18 (saved): new key `Hub.colors.pitWall` in `gen/WorldConfig.luau`, read by
  `gen/HubBuild.luau`, and the 88 RimWall parts recoloured in place.
- Rehearsed on a fresh copy of the dev place. The dev chunk is `handover/fences/dev_install/10_pitwall.luau`; its
  run order and measured values are in `handover/fences/dev_install/DEV_INSTALL.md`.
- In the dev place since 2026-12-18 18:47 (game code's hand-over). Before and after pictures, in Play with the light
  fixed at 13.5: `in_dev_place/`. The floor there is still the old RestFloor (121,98,102); game code's dirt brown
  comes with its code sync.
