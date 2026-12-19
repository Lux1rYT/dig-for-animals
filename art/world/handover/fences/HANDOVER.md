# Plot fence levels: hand-over to game code (world chat, 2026-12-18)

The plan from Max, through the master chat, 2026-12-18: fence levels for the player plots ship at the launch on Dec 20.
The world chat's piece is due Sat Dec 19, 09:00, and goes into the dev place (`build/DigForAnimalsDev-World.rbxl`) only
when game code hands the place over. Christmas moves to a separate publish on Dec 21-22 (see `../xmas/HANDOVER.md`).

## What game code gets

| | |
|---|---|
| Levels | `ServerStorage.PlotFences.Level1` to `Level6`, each a Model |
| Frame | each level's `WorldPivot` is the identity: the plot's own frame, on the paddock's ground (the top of the plot's `Grass`) at its centre, -Z towards the pit (`CFrame.lookAt(grassTop, pitCentre at grassTop height)`, the pit centre being `World._Markers.Surface.DigVolume`). `level:PivotTo(plotFrame)` puts it in place |
| Tag | today's fence in every plot carries `PlotFence` (113 parts a plot: 75 post parts, 26 rail bays, and 12 bunting parts on the front fence). The gate carries no tag |
| Level1 | today's fence, rebuilt from the same templates: pivoted to a plot's frame it lands on that plot's fence part for part (checked on all 6 plots). Game code's level 1 keeps the template fence, so Level1 is there only for completeness |
| Levels 2-6 | the props chat's round 2 pieces (Max: "Round 2 as built"; kit `FenceLevelsKit`, `art/world/props_stud/fences_v2/KIT.md`) on today's fence line: `Fence<n>Corner` at the 4 corners, `Fence<n>Post` at the other 21 posts, `Fence<n>BayA` / `Fence<n>BayB` in turn at the 26 bays (14 A, 12 B). Each post and bay faces out of the plot (front -Z out); the corners face the pit, like the gate (the props chat's layout). The pieces collide where the kit says (CollisionFidelity Box). Each post and bay also has an unseen box, `PostCollider` 2x6x2 and `BayCollider` 6x3x1, where today's colliding parts are, so no level lets players through where today's fence stops them (CanCollide on, CanQuery and CanTouch off, Transparency 1). Parts a plot: Level2 290, Level3 167, Level4 262, Level5 306, Level6 212 (51 of them the boxes); Level1 101 |
| Gate | unchanged, never tagged, nothing of any level in its opening |
| Bunting | tagged with the fence, so it hides on levels 2-6: the taller levels would cut through it |
| Expansion2 | removed from all 6 plots (plot space tops out at 20, so it never opens). Each plot keeps `Expansion1`. The hub contract baseline is now `PlotExpansion` 6 (was 12) and 4 ropes and 4 stakes a plot (was 8 and 8) |

Attributes on each level: `Level`, `Posts` 25 (corners included), `Bays` 26, `Corners` 4, `BaysA` 14, `BaysB` 12,
`Source` (where its pieces came from). Nothing in a level carries a tag, every part is anchored. The widest level is
Level4 (its corner caps are 8 x 8: 72 x 56 studs over the 64 x 48 fence line); the tallest is Level2 (13.5 studs at the
corners).

## What was checked (2026-12-18)

Round 2 (later on 2026-12-18): the props chat's kit data is in (`PropKitData_FenceLevelsKit`), the meshes are not
imported yet. In the world place, levels 2-6 were built from the kit data as plain blocks (each mesh's box, colour and
collision, the way `PropKitSetup` places it):
- `PlotFences.check`: OK; the part counts are the props chat's (239, 116, 211, 255, 161, plus the 51 boxes);
- every one of the 982 piece parts has its piece's origin on the fence line, at the fence's height, and faces as above;
- the 18 walks PASS with Level4 (the widest) on every plot;
- preview off restores every plot exactly (678 tagged parts shown, 456 colliding).
The Studio view did not draw in this session, so there is no picture yet: the picture from outside a plot comes with
the imported meshes on Saturday.

First pass (stand-ins: today's pieces, tinted), in the world place and again on a copy of the dev place file of
2026-12-17 15:31:
- `PlotFences.check`: OK (6 plots tagged, 25 posts and 26 bays a level, Level1 lands on every plot's fence);
- hub contract OK with the new baseline (new tag `PlotFence` 678);
- WorldChecks ALL CHECKS PASS, 49 PASS lines and 8 planted faults FOUND;
- the 18 walks PASS with Level6 put up on every plot the way `PlotService` does it (template fence hidden: Transparency
  1, CanCollide and CanQuery off; the level cloned, named `FenceLevel`, pivoted to the frame, parented to the plot);
- balls rolled at all four sides of a Level6 paddock bounced back;
- in the world place, a hub rebuild from the changed gen (`HubBuild`, `WorldConfig`) gives the same plots: 266
  instances, 113 tagged, Expansion1 only.

The dev place's `PlotService` (file of 2026-12-17) predates the fence feature, so game code's own apply was not run
here. That is game code's test once both are in the place.

## Open points

- The imported meshes: Max imports `FenceLevelsKit.glb` under SlopLab and `PropKitSetup` makes the kit; the world chat
  then builds the levels from it, checks them again and takes the picture from outside a plot (Saturday). Chunk 02
  needs the kit's asset ids in `props_stud/studio/asset_ids.json` (a block with `image` and `kits.FenceLevelsKit`).
- Christmas (Dec 21-22): the snow caps and lights on the fence hang on the template fence and would float on levels
  2-6; `XmasHub` also hides and shows the bunting. Needs a decision before the Christmas write.

## Also in the same hand-over, if it fits: the pit dressing (chunk 09)

The master chat said go on 2026-12-18 (Max's conditions: the fences first, visual only, done by Sat Dec 19, 14:00).
What game code gets: a new module `ServerStorage.WorldGen.PitDressing` and a new folder
`Workspace.World.Surface.PitDressing` (plot folders `Plot1`-`Plot6` and `Walls`, 248 parts, 18 ParticleEmitters). Dirt
heaps with a shovel, a half-dug hole and dirt hanging down the pit wall at each plot's arrival, so the view from a
spawn reads as a dig site. Every part is Anchored, CanCollide, CanQuery and CanTouch off, no scripts and no tags;
nothing goes below y -4.9 (the rest floor's top is -8) and nothing reaches into the pit's open space. Raycasts, the
floor break, throws and catches never meet it. If game code walks `World.Surface` by class or name, the new folder is
the one thing to skip. A hub rebuild drops it; chunk 09 builds it again. Rehearsed on a dev copy: PIT DRESSING OK,
ALL CHECKS PASS, walks 18/18 (DEV_INSTALL.md).

## Also in the dev place since 2026-12-18 18:47: the pit wall in dark earth (chunk 10)

Max, through the master chat: "Which ever they want"; the world chat picked dark earth with the tile
(`pit_dressing/inner_walls/`). Colour only, put in during game code's hand-over of 2026-12-18:
- `WorldGen.WorldConfig` has a new key `Hub.colors.pitWall` = (84,58,40); `WorldGen.HubBuild` uses it for the RimWall
  bands (`C.pitWall or C.teaser`), so a hub rebuild keeps the colour.
- The 88 `RimWall*` parts in `World.Surface.PitRim` went from pink (230,169,182) to dark earth. The tile textures stay.
  No part, name, tag, collision or size changed. Nothing in game code reads these colours.
- Checked in the dev place: PIT WALL OK, ALL CHECKS PASS, PLOT FENCES OK, HUB CONTRACT OK, PIT DRESSING OK, walks
  18/18. Saved file: Surface `5653/82698.283`. Backup of the 17:33 file:
  `build/DigForAnimalsDev-World.before-pitwall-2026-12-18.rbxl`. Pictures: `pit_dressing/inner_walls/in_dev_place/`.
