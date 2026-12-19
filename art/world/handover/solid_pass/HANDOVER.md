# Solid props: unseen collision boxes (world chat, 2026-12-19)

Max, through the master chat: "Also u can phase through some parts on the stands, like rebirth, sell and upgrade. Some
parts on the map the players can phase throug/go through so fix that also." The master counts it as a launch fix.
Game code is the only writer of the dev place: it runs these chunks; the world chat does not.

## What it does

`gen/SolidPass.luau` (`19345/772865103`) adds invisible collision boxes, named `Collide_Solid`, inside the props a
player would expect to be solid. It samples each prop's visible parts in cells and merges them into boxes that follow
its shape at body height. It adds no tags and changes no visible part.

- Covered: every stand and stall (0.5-stud cells, the attendant's spot kept clear), the decor trees, rocks, lamps,
  benches, bushes, crates and signpost, the rim's caution barriers, stair wheelbarrows and masts, and on each plot the
  flag pole, trough, hay, owner sign, podium and shade tree. The 24 expansion stakes get `CanCollide` on in place
  (PlotService hides and shows them by name, so it keeps the value it reads at start).
- Left walk-through: flowers, lawns, picnic, pond, path paws and stripes, ropes, bunting, pennants, the pit dressing,
  clouds, the boundary, and the Dig Tower (it is being removed).
- Box settings: Anchored, CanCollide on, CanTouch off, Transparency 1, no shadow, attribute `LF_Collide`.
  CanQuery is set off but Roblox ignores that on a colliding part (measured: a ray hits it). So a ray that does not
  filter them stops on a box, as it already does on the stands' own `Collide_` boxes and the gate posts' boxes. The
  camera passes them (it skips see-through parts). In src only ground probes beside a player or an effect could
  meet one (PlotView walkStart, FxVoxel floorBelow); GroundFill and FloorLooks cast inside the pit.

## Measured in the world place (2026-12-19)

- `apply`: 1574 boxes on 177 props, 24 stakes solid, 0.8 s. `check`: 0 faults. A second run removes and remakes the
  same 1574. Plots get identical boxes (the first plot's are copied), so the plots-identical test still passes.
- ALL CHECKS PASS (49 PASS, self-test 8 FOUND); the hub line: overlaps 0, stall parts in a plot path 0, budget
  warnings none.
- Walks with Level4 on every plot: PASS 18 FAIL 0. Some long walks found a new route round the boxes; the slowest was
  19.11 s against the 20 s target (plot 3 to Station11_Spare, pit side).
- Stand ray test (horizontal rays at 0.6 to 4.5 studs that reach a visible mesh more than a stud before any collider):
  Sell1 148 to 0, Upgrade 151 to 0, Rebirth 287 to 5, Leaderboards 332 to 14 (low edges).
- A test dummy walking straight at a tree, the Rebirth ring, the Upgrade's side, a rim barrier and a lamp is stopped
  by each.
- Prompts: StationService sets `RequiresLineOfSight = false`, so a box between a player and a pad cannot hide a
  prompt. No box stands on a prompt pad. On 7 pads at 6 greybox stalls (Index, Gear, Codes, Pets, Event, Spare) a box's
  edge reaches 0.1 to 0.2 studs over the pad's 8 x 5 top, from the half-cell overhang; the pads stay usable.

## Rehearsal on a copy of the dev place (2026-12-19)

Copy of `build/DigForAnimalsDev-World.rbxl` as game code handed it back (saved 00:15, SHA-256 `02E40713CB06`,
3744987 bytes), opened in the world chat's own Studio. The real file was not opened and its hash is unchanged.

- Before: parts in World 23892, no `Collide_Solid`, no `WorldGen.SolidPass`, HttpEnabled false.
- `01`: `ServerStorage.WorldGen.SolidPass written: 19345/772865103`.
- `02`: `1574 boxes on 177 props (0 old boxes removed), 24 stakes solid, 0.67 s`; `check: 177 targets, 0 without a
  box, 0 faults`; parts in World 25466 (23892 + 1574); `SOLID PASS OK`.
- `06`: HUB CONTRACT OK, every baseline tag as before (LF_Ground 786, PlotFence 678).
- `06b`: PASS lines 49, self-test FOUND 8, ALL CHECKS PASS, PLOT FENCES OK.
- Walks with the old `07` (game code's rest floor at its rest height, top y -8): PASS 16 FAIL 2. Plot 2 to
  Station9_Event stuck, and plot 3 to Station11_Spare took 21.0 s against the 20 s target. Both planned routes cut
  across the pit floor. A second run gave 3 stuck.
  - Cause: the stuck spots are old pit-edge geometry in sector 12 (82.5 to 97.5 degrees). One is the base of
    DivingBoard12, 1.4 studs high, which the no-jump walker cannot step onto. The other is a straight leg the planner
    lays along RimWall_12 between stair wells 11 and 13, which the walker clips. The boxes on the stands make the
    planner prefer those pit routes; with no boxes the same session gave PASS 18.
  - The walk rig means the pit to be out of reach during walks: it sinks its own dig floor. In the world place there
    is no GameWorld floor, so its walks are hub walks.
- Walks with `03_walks_start_floor_sunk.luau` (all 1574 boxes in, game code's rest floor sunk in Play only): PASS 18
  FAIL 0. Routes and times match the world place's. The slowest were plot 5 to Station4_Codes at 19.18 s and plot 3 to
  Station11_Spare at 19.12 s, against the 20 s target; Codes and Spare are stalls the stands cleanup removes.
- Climbing out of the pit, with the rest floor up and the boxes in: a walker put on the pit floor in front of each of
  the 6 stairs reached a clear spot on the hub every time, in 3.5 to 20.5 s. With no boxes it took 2.7 to 18.1 s.
- Not done in the rehearsal: game code's specs. `03` ran as the same steps in one Play session (the walks started from
  `PlayTests.startWalks` after the floor was sunk), not as this exact file in one paste.

## Run order (dev place, game code's Studio, Edit)

1. Back up the place file.
2. `01_solidpass_module.luau`: expect `ServerStorage.WorldGen.SolidPass written: 19345/772865103`.
3. `02_apply.luau`: expect `1574 boxes on 177 props`, `24 stakes solid`, `check: 177 targets, 0 without a box, 0
   faults` and `SOLID PASS OK`. Parts in World 25466 if the place still has 23892.
4. `../fences/dev_install/06_contract.luau`: HUB CONTRACT OK (no tag changes).
5. `../fences/dev_install/06b_worldchecks.luau`: 49 PASS, ALL CHECKS PASS, PLOT FENCES OK.
6. Walks in Play: `03_walks_start_floor_sunk.luau` (in place of `07`), then `../fences/dev_install/08_walks_results.luau`:
   PASS 18 FAIL 0.
7. Stop Play, then game code's specs.
8. Save.

Undo: `require(game.ServerStorage.WorldGen.SolidPass).clear(workspace.World.Surface)` removes every box and puts the
stakes back as they were.

After any hub rebuild in the world place, `Dev.actions.hub` runs `apply` again (added 2026-12-19, reviewed, not run;
the world place's own copy of Dev is older).
