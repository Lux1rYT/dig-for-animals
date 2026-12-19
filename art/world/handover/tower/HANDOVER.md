# Tower removal (world chat, 2026-12-19)

Max, through the master chat: "Also remove the big tower that shows the different biomes." The master: "Go on with the
tower removal." Game code is the only writer of the dev place: it runs these chunks; the world chat does not.
Vault notes used: Master Tracker, Game Scripting Plan (new world), Props resume.

## What changes

- `Surface.DigTower` goes: 95 parts (legs, braces, head, wheel, beacon, ladder, cage, cables and the 30-row biome map).
- Its cage floor stays, renamed `Surface.PitRim.LiftPlate`: same size (7 x 0.6 x 5), place, colour, `Biome = 0`
  attribute and tags (`ElevatorStop`, `BiomeLanding`), plus `LF_Ground`. It sits over the north notch, top at y 0.5,
  walkable.
- `Surface.Decor.TowerPark` fills the spot: two small trees, a bench facing the pit and a lamp, between the rim and the
  ring path (copies of the hub's own decor models, scale 1, with SolidPass boxes).
- `Shared.ElevatorRail`: its two rails and the rack now end at y -0.2, just under the LiftPlate (they reached 8.5, into
  the cage). Attribute `Top` updated.
- The Gear and Codes stalls lose the crate and the barrel on their pit side (`FootCrateSmall`, `FootBarrel`). Their
  path-side props stay. Why: see "Walks" below.
- `SolidPass.apply` runs again: 1531 boxes (was 1574; the park gets boxes, the four removed props lose theirs).
- The Christmas set's snow on the tower (`Roofs.Snow_DigTower`) goes too, if the set is in the place. The dev place
  copy had none.

Who reads what: `src` has no reader of `DigTower`, `BiomeMapRow`, `CageFloor` or the foot props (grep, 2026-12-19).
`ElevatorStop` and `BiomeLanding` stay at 1 each, on the LiftPlate. `BiomeMapRow` goes from 30 to 0.

Generators (`art/world/gen`, nothing committed):
- `WorldConfig`: `Hub.tower.use = false`, `Hub.towerSpot`, `Hub.towerSpotAnchor`, `Shared.railTopNoTower`,
  `Hub.stationFoot.Gear` and `.Codes` (Default's path-side props only).
- `HubBuild`: with the tower off it builds the LiftPlate and `Decor.TowerPark` instead of the tower.
- `SharedBuild`: the rail top follows the switch.
- `XmasRoofs`, `WorldChecks`: accept a hub without the tower (world place only; the dev place has neither change's
  module text, see below).
A hub rebuilt from these generators equals the in-place result (measured in the world place before the foot-prop
change: every hub part matched; the only extra parts in the live hub were the 162 of the pit dressing, which Hub.build
does not make). The foot-prop change was checked by name and count.

## Chunks and run order (dev place, game code)

1. Back up the dev file first.
2. `01_module_patches.luau`, Edit: patches WorldConfig, HubBuild and SharedBuild in place. Each module is checked by
   length and checksum before and after; nothing is written unless all three check out; a second run says "already".
   Expected: `MODULE PATCHES OK: WorldConfig 98127/1861082745 -> 99948/1342682201 (4 hunks); HubBuild
   58178/1846930091 -> 59262/660352496 (3 hunks); SharedBuild 10171/241828908 -> 10323/533583963 (1 hunks)`.
3. `02_remove_tower.luau`, Edit. Expected last line `TOWER REMOVED OK`. A second run returns `TOWER ALREADY REMOVED`
   and changes nothing.
4. `03_contract.luau`, Edit, read only: the hub contract (fences 06) with `BiomeMapRow = 0`. Expected
   `HUB CONTRACT OK`.
5. `../fences/dev_install/06b_worldchecks.luau`, Edit. Expected `PASS lines 49, self-test FOUND 8`, `ALL CHECKS PASS`,
   `PLOT FENCES OK`.
6. Play, Server: `../solid_pass/03_walks_start_floor_sunk.luau`, then `../fences/dev_install/08_walks_results.luau`.
   Expected 18 of 18 (see the known flake below).
7. Stop Play, run the specs, save.

Undo: revert the dev file from the backup.

`world_01_module_patches.luau` is the world place's own version (it also patches XmasRoofs and WorldChecks, which are
older in the dev place). Do not run it in the dev place: its checksums will not match, and it stops before writing.

## Measured

World place (`art/world/studio/DigForAnimals_World.rbxl`; backup before: `versions/DigForAnimals_World_pre_tower_2026-12-19.rbxl`):
- 01 and 02 as above; Snow_DigTower removed from the Christmas set (38 parts), `ROOF SNOW OK: 11 stations, 151 parts`.
- Contract tags all match; ALL CHECKS PASS (49) after the foot-prop change.
- Walks: 18 of 18, slowest 18.67 s.
- Saved 2026-12-19, SHA-256 `89750502AC9C`. PlotFences.check faults there because levels 2 to 6 are stand-ins in the
  world place (unrelated; the dev place says PLOT FENCES OK).

Rehearsal on copies of the dev place, opened in the world chat's own Studio (the real file was not opened):
- Copy 1 of `build/DigForAnimalsDev-World.rbxl` at `B2E3E977FCED`; copy 2 at `C770A85E0B6A` (saved 01:32). Both had
  the same module texts and 25466 parts in World, the DigTower, no XmasRoofs module and no Christmas set.
- Copy 2, final chunks: 01 `MODULE PATCHES OK` as above. 02: `DigTower removed: 95 parts`, `TowerPark: TreeS, TreeS,
  Bench, Lamp`, rail `-0.20 (was 8.50)`, `no tower snow in the place`, foot props removed at Gear and Codes (4),
  `1531 boxes on 181 props (1574 old boxes removed)`, check 0 faults, `BiomeMapRow 0 (was 30), ElevatorStop 1,
  BiomeLanding 1`, parts in World 25332 (was 25466), `TOWER REMOVED OK`. Tags: all 11 baseline counts match, 24
  prompts in Stations, LF_Ground 787. 06b: PASS 49, FOUND 8, ALL CHECKS PASS, PLOT FENCES OK.
- Copy 1 (01 and 02 without the foot-prop change): full 03 `HUB CONTRACT OK`; 06b as above.

## Walks

- With the tower gone, three farthest-stall routes (plot 1 to Leaderboards, plot 3 to Spare, plot 4 to Sell1) go past
  the front of the Gear and Codes stalls. The planner draws a straight line through the crate and the barrel on their
  pit side: its navigation mesh does not see their small SolidPass boxes. One test box per foot prop, the size of
  the prop and placed in Edit before Play, did not change the planned paths either.
  The walker stuck on them: 15 of 18, three times (world place and both copies).
- Without those two props at Gear and Codes: copy 1 18 of 18 (slowest 19.65 s); copy 2 17 of 18, then 18 of 18
  (slowest 19.45 s); world place 18 of 18 (slowest 18.67 s).
- Known flake: plot 5 to Codes (pit side) bumps the boxes of `PitRim` `StairProp17` (the stair prop at about 245
  degrees) where the planner's line clips its corner. It arrived at 18.3 to 19.45 s in 4 runs and stuck once; 2 of 3
  direct tries arrived. That route runs from about 247 to 105 degrees round the south and does not pass the old tower
  spot. A player steers round it; the walk rig does not.
- If Max approves Task C (Gear, Codes, Pets, Event and Spare go), these routes change again; re-run the walks then.

## Pictures

`pictures/after_from_south_rim.jpg`, `pictures/after_close.jpg` (the park and the LiftPlate),
`pictures/after_gear_front_no_crate_barrel.jpg` (Gear's front without the two props). Edit captures, world place.
The ShotList `hub_tower` shot now shows the park.
