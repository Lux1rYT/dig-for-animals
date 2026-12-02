# Importing the stud prop kit

**Hub kit: done 2026-12-02.** Max imported `out/PropKit.glb` into `PropKit_Preview.rbxl` under SlopLab (69 meshes and
the stud image, all the group's); `PropKitSetup.run` made `ServerStorage.PropKit.Templates` (21 templates, placement
error 0.00001 studs, `check()` clean); the real meshes show studs, colours and shadows; the place is saved. The import
is `ServerStorage.PropKitImports.PropKitImport_Hub`, a showcase of the real meshes `Workspace.PropKitShowcase`.

## 1. Max: import the GLB (about two minutes)

1. In Studio, switch to the window **PropKit_Preview.rbxl** (`art/world/props_stud/studio/`). Import here first,
   not into the world place or the published game: the kit is checked here before anything touches the hub.
2. File > Import 3D > `art/world/props_stud/out/PropKit.glb`.
3. In the importer, set **Creator to the group SlopLab** (the game is the group's; the stands' first upload went to
   a personal account and had to be redone). Keep the scale at 1 stud. Import.
4. Expect the raw import to look wrong (white or black with dots): the stud image arrives as the meshes' texture,
   which Roblox draws black where it is clear. The setup fixes that.
5. Tell Claude "imported".

## 2. Claude: set it up and check the real import

Tested on a stand-in import in the preview place on 2026-12-02 (six props, turned half a turn, every part carrying a
TextureID): the turn was found, every part placed with no error, `check()` clean, all parts unrotated, the gate's
posts colliding with `PreciseConvexDecomposition` (since dropped: the gate's meshes no longer collide, the hub's swap adds
unseen boxes), the lantern glass Neon. Run on the real import the same day (the paragraph at the top).

In the same window, from `execute_luau` (load `PropKitData.luau` and `PropKitSetup.luau` into ModuleScripts side by
side, from the local file server as the preview does):

```lua
local S = require(PropKitSetup)
print(S.run({ root = <the import's model> }))   -- templates in ServerStorage.PropKit.Templates
print(S.check())                     -- "" = every part where it should be, coloured, studded, collision right
```

Pass the import itself as `root`: the preview's own copies in `Workspace._Scene` carry the same mesh names.
`run` refuses an import with a missing or doubled mesh, or parts that do not sit where the data says (it works out
whether the importer turned the model half a turn). It deletes nothing; an older Templates folder is kept as
`PreviousTemplates`.

Then check what the preview could not:
- shadows (the preview meshes cast none), the studs from 20 to 100 studs away (texture mipmaps), colours against the
  preview and the Blender renders;
- the gate's collision: walk through the opening, bump each post;
- that the uploads are SlopLab's (`MarketplaceService:GetProductInfo(meshId).Creator`).

## 3. The hub swap (2026-12-02: run on a copy, then built into the real hub)

Max, 2026-12-02: "Yes, hub swap". The hub generator can now place the kit's templates instead of its block props,
behind one switch, `Config.Hub.props.use` (off by default; off, the hub builds part for part as before). The edits
are in `art/world/gen` (ported 2026-12-02 after the tests below, byte for byte the files that were tested). The world
session put `PropSwap` in `Dev.MODULES` and `_load.luau` the same day and reports, from the world place: everything
compiles, the switch reads false, `Dev.run("checks", true)` passes with the hub unchanged (3,238 parts).

**Built into the real hub, 2026-12-02 (Max: "Yes, rebuild it")**, after the world session handed the world place over:
`Config.Hub.props.use = true` (`gen/WorldConfig.luau` line 767); in `DigForAnimals_World.rbxl` the templates were
made from `studio/asset_ids.json` (`ServerStorage.PropKit.Templates`, 21, every sampled mesh SlopLab's; the setup
code in `ServerStorage.PropKitCode`) and the hub rebuilt with the world session's `Dev.run("hub")`: 3,372 parts,
5,263 instances. A part-for-part fingerprint of the hub (every part's path, size, position, orientation, class and
transparency) matched the tested switch-off hub before and the tested switch-on hub after. There:
`Dev.run("checks", true)` ALL CHECKS PASS (25 of 25, the self-test caught its 7 planted faults), `PropSwap.check` 0
faults, the map sightlines the tested ones, 18 of 18 walks, 30 of 30 gate and fence tries (plots 2, 4 and 6). Saved;
HTTP off; nothing under `World.Biomes`, `Shared`, `_Markers` or `_Test` touched; the published place is untouched.
**From now on a hub build needs `ServerStorage.PropKit.Templates`** in its place (`PropKitSetup.fromAssets` with
`studio/asset_ids.json`, or copy the folder), as the stands need `StandKit`; or build that hub with
`Hub.withProps(Config, false)`.

**The pieces**
- `gen/PropSwap.luau` (new): `kit` swaps the hub kit's 16 models (trees, bushes, flowers, rock, lamp, bench,
  signpost, crates, barrel, clouds) for clones of the templates, so every `Art.place` clones the mesh model; `fence`
  builds a plot's fence and gate from `FencePost`, `FenceRails` and `FenceGate` and adds four unseen boxes (the gate's
  two posts, its two pairs of rail stubs); `set` places the trough and the hay; `config` hands the build the swap's
  own placement numbers; `measure` and `check` are the tests.
- `gen/HubBuild.luau`: nine small edits (a lazy `require`, the plot template's fence, gate, owner sign, trough, hay
  and bunting, `Hub.kit`, `Hub.build`, `Hub.withProps`). `gen/WorldConfig.luau`: the `Config.Hub.props` block.
- `hubswap/apply_hub_swap.py <gen dir> [--check]` makes those edits (exact strings, each file kept whole, its own
  line ends kept, an edit already in is skipped, a missing anchor stops the run) and copies `PropSwap.luau`.
  `hubswap/gen/` is the working copy it was developed in.

**To build a hub with it in another place**
1. The templates must be in the place: `ServerStorage.PropKit.Templates`. In a place that never had the import:
   `S.fromAssets({ ids = <studio/asset_ids.json>.kits.Templates, image = <its image> })` (about ten seconds; it
   can be called again if it is cut off), then `S.check()`.
2. `PropSwap` must be loaded beside the other generators (`Dev.MODULES`, the world session's file).
3. Build: the switch is on in the config (`Hub.withProps(Config, false)` builds one hub without the kit).
4. Check: `PropSwap.check(surface, cfg)` (0 faults), `HubTests.check`, `WorldChecks.run`, `HubTests.mapSight`, the
   18 walks (`PlayTests.startWalks` in Play), and walk through a gate.

**What the swap changes in the hub besides the look** (all in `Config.Hub.props`)
- The gate is 12 studs clear (the block gate's trims stood on the 12-stud line and left 10); fence posts are
  2 x 6 x 2 (were 1.4 x 5 x 1.4); a rail bay collides as one slab from 1 to 4 studs up (the block rails were two bars
  with gaps under and between them; their top was 4.5).
- A few hub placement values change while the switch is on, because some kit props stand wider than the block ones:
  the lamp ring (133.5, was 134.6; the lamp's base is 3 x 3, was 1.8) and how far inward the park ring's small props
  stand (`props.hub`, laid over `Config.Hub`), and one bush and one rock in the two lawn groups (`props.moves`; the
  rock is 9 x 5, was 5 x 4). Only what differs is written there, so a later change to the hub's own lists carries
  into the swapped hub. The owner sign stands half a stud further out, clear of the gate's posts.
- `props.fence` holds the models' own measures a second time (the plot is laid out by them). `PropSwap.measure`
  compares them with the templates before a plot is built and stops the build when they differ, so a changed model
  cannot be built into a hub with the old numbers.

**Measured on a throwaway copy of the world place** (`studio/HubPropSwapTest.rbxl`, not kept in git)
- Switch off: 0 differences in 3,238 parts / 4,079 instances against a snapshot of the hub built before the edits.
- Switch on: 3,372 parts, 5,263 instances, 1,174 MeshParts (1,128 from the kit, 69 unique meshes), every one
  RenderFidelity Automatic and CollisionFidelity Box. `PropSwap.check` 0 faults; `HubTests.check` clean (world audit
  0, overlaps 0, layout faults 0, plots identical, no budget warnings); props against each other 0;
  `WorldChecks.run` passes (25 checks, none failing).
- Sightlines to the tower's biome map from every plot (`HubTests.mapSight`, 24 lines): identical off and on.
- The 18 timed walks (each plot's gate to the pit rim, the nearest sell stall and the farthest stall; targets 5, 8
  and 20 s): 18 of 18 pass with the block props and with the kit, every route the same distance both times and its
  time within 0.05 s (one run of one route 0.35 s slower: a slow frame, same distance).
- Gate and fence in Play (plots 1, 3 and 5, ten tries each, 30 of 30 as expected): through the gate's middle and
  past either post in 1.2 s; stopped by each gate post, the rail stubs either side, the front, side and back fence.
- A ray grid through the fence line (every half stud round a paddock and up to 10 studs, colliding parts only): the
  only opening is the gate, 12 studs; all six plots identical cell for cell. Against the block fence: the gate 2 studs
  wider, the rails' top half a stud lower, posts a stud higher, the gaps under and between the rails closed.
- Render numbers in Studio Edit mode (Stats service), block props against the kit:

  | Camera | Triangles | Draw calls |
  |---|---|---|
  | The whole hub from above | 96,099 to 182,467 | 90 to 162 |
  | A plot | 4,854 to 19,713 | 12 to 67 |
  | A lawn | 3,071 to 18,462 | 10 to 55 |
  | The north park | 2,042 to 14,354 | 8 to 43 |
  | From inside a plot towards the pit | 95,712 to 120,850 | 92 to 159 |

  Copies share draw calls: 400 fence posts (800 MeshParts, each with its own SurfaceAppearance clone, each a
  different colour in one run) drew as 2 calls, 100 small trees (500 MeshParts) as 5. So the kit adds at most its 69
  unique meshes in draw calls however many props stand in the hub. Shadow casters: 812 (the block hub 742; 1,117
  before the kit's rails, post caps and gate stubs stopped casting, as the block rails never did).
- **Not measured: a phone.** 60 frames a second on the development PC says nothing about one. The vault's starting
  budget for a phone is 300,000 to 600,000 visible triangles (*Art Budgets - Triangles Draw Calls Memory*); the widest
  hub view is 182,000. A phone walk-round is still owed before the hub goes into the published game.

**Open look points (for Max, and for one more import if he wants them changed)**
- The trough's water lies half a stud under its rim in a 1-stud slot and cannot be seen from a player's camera
  (the block trough's water covered its top). Fix: a wider, flush water face; needs the hub GLB imported again.
- The fence is heavier than the block one (posts 2 studs square against 1.4), which the stud grid asks for.
- From far above, the lumpy crowns read busier than the flat block crowns.
- The rock is bigger (9 x 5 x 4 against 5 x 4): one lawn rock was moved for it (`props.moves`); a smaller scale in
  its `Config.Hub.clusters` row, or a smaller model, is the other way.

## The biome kits (four more GLBs)

**Done 2026-12-02.** Max imported the four GLBs into `PropKit_Preview.rbxl` under SlopLab; they arrived as four models
named `Scene` (98, 70, 56 and 83 meshes) carrying the hub import's stud image id. `PropKitSetup.run` with each
`PropKitData_<Key>` made `ServerStorage.PropKit.BlossomValley` (21 templates), `.CrystalFalls` (13), `.WaferCliffs`
(13) and `.GlowCircuit` (20): placement error under 0.00001 studs, no half turn, `check()` clean on all four, nothing
colliding, no `TextureID` left, one shared stud image. The raw imports are in `ServerStorage.PropKitImports`
(`PropKitImport_<Key>`, with the hub's), showcases of the real meshes in `Workspace.PropKitShowcase_<Key>`; saved.
The steps below are how it was done.

1. Max: in the same window (**PropKit_Preview.rbxl**), File > Import 3D, Creator **SlopLab**, one at a time:
   `out/biome1/BlossomValley.glb`, `out/biome2/CrystalFalls.glb`, `out/biome3/WaferCliffs.glb`,
   `out/biome4/GlowCircuit.glb`. Each lands as a model (probably named `Scene`); tell Claude which order.
2. Claude, per import: `S.run({ root = <that import>, data = require(PropKitData_<Key>), kit = "<Key>" })` writes
   `ServerStorage.PropKit.<Key>` (BlossomValley, CrystalFalls, WaferCliffs, GlowCircuit), then
   `S.check({ data = ..., kit = "<Key>" })`.
