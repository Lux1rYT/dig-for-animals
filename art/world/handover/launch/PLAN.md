# World work for the launch build: plan (world chat, 2026-12-12)

The master chat (2026-12-12): land every launch-build world change in the dev place `build/DigForAnimalsDev-World.rbxl`
before the Dec 16 staging build, run WorldChecks there, and say what can only land after Dec 16 (a second staging
build Dec 18-19). Game code is the dev place's only writer: every write below waits for its go, through the master.
The snowy hub stays off the launch build. Nothing is committed or uploaded without Max.

**Max's switch (2026-12-12, through the master):** Max publishes the staging-checked file over the live place, so
there is no world export at the switch. Everything must be in the dev place before the staging builds (Dec 16, and
Dec 18-19 if needed). Skybox 101 is not on the launch list: not prepared unless Max asks.

**Writes to the dev place (game code's terms, through the master, 2026-12-12):**
- The world chat runs its own dev-place writes. Before each one it asks game code through the master and waits for
  the go (game code idle, the place saved, not in Play). One writer at a time.
- When the write is done, the world chat tells game code, so it can run its specs and a Play check.
- The world chat's parts of the place: `Workspace.World`, the world kits, `ReplicatedStorage.WorldAmbience` and
  `WorldReveal`, Lighting, the Textures, and the WorldChecks self-test.
- Game code changes its repo files (`src/`, `tests/`) itself. For the tiles it gets the two image ids, with which is
  soft and which is strong. It then edits `GameConfig.luau` ~503 and `tests/FloorLooks.spec.luau` ~196.
- Cut-off: Dec 14 suits game code. Hub v1 at Dec 16 and v2 at Dec 18-19 also works for it.

**The hub's contract with game code.** A rebuilt hub keeps everything the game reads by name or tag.
`hub_contract_check.luau` (read only) checks it:
- `Surface.Plots` with `Plot1`..`Plot6` Models, each with a `Plot` attribute;
- in each plot: a `PlotSpawn` part, a `PlotOwnerSign` part with its TextLabel, the paddock ground `Grass`, and the
  `Expansion<i>Rope` / `Expansion<i>Stake` markers;
- the `StationPrompt` parts in the Stations;
- the `LeaderboardStand` in `Station7_Leaderboards` with the sockets `BoardMoney`, `BoardDiggers` and `BoardPlaytime`;
- the `DigVolume` markers and `Shared.BottomCap`.

Its baseline, read in the dev place on 2026-12-12 on hub v1: HUB CONTRACT OK (24 StationPrompt tags at edit time, 12
StationNPC, 6 of each plot tag, 72 PlotAnimalSpot, 12 PlotExpansion, 11 DigVolume). After a rebuild, game code checks
its Play log for "6 plots", "22 station prompts, 6 Sell pads" and the boards.

## State of the dev place (read only, 2026-12-12, Studio 68a79b8d)

- `Workspace.World`: Surface 3,372 parts (hub v1), Biomes 19,702 parts (B01-B10), Shared 296, _Markers 281.
  B03 has 2,606 instances, the flattened cake wall of 2026-12-07 (Max accepted it as it is).
- Last WorldChecks: 2026-12-12 at the b10 landing. ALL CHECKS PASS, self-test 8/8, edges clear B01-B10, signatures
  equal. Since then only game code has changed the place.
- `MaterialService.DFA_WaferFloor`: Sand, 8 studs per tile, the three SlopLab images (121544622565846,
  107045804978301, 109657679465515). Done; Max-only list item 4 still lists it, which is stale.
- Asset owners (`MarketplaceService:GetProductInfo` on all 124 image and mesh ids under World, WorldKit,
  StandKit.Templates, PropKit and MaterialService): 121 are the group SlopLab's. Three are on Max's own account:
  - the two wall tiles: soft 127401899957214 (1,471 Textures in World, 18 in WorldKit; 2,154 Textures with the strong ones) and strong 112640579730049 (665
    in World);
  - `DFA_Probe`'s colour map 119395666852392. This test MaterialVariant is not used by any part at edit time, and it
    is not the world chat's.

  A group-owned game may not show images owned by a person. So **the tile ids are the one world blocker for a
  SlopLab staging place.**
- Not in the dev place: the hub kit v2, the flicker-fixed stands and leaderboard, the Blossom Valley v2 props, and
  the Christmas set (which stays out on purpose).
- `ServerStorage.StandKit` (Imported, Templates, StandSetup, StandData) and `PropKit.Templates` are there, so the hub
  can be rebuilt in place.

## 2a. What lands before Dec 16, and what Max does first

**Row 1 (tiles) done 2026-12-12.** Max uploaded the tiles again under SlopLab: soft 117411626774989, strong
133616514301746. In the dev place, with game code's go, the swap changed 2,154 Textures and the WorldConfig module;
WorldChecks then gave ALL CHECKS PASS and 8/8, and the place was saved. The world place had 2,155 changed and was
saved. Game code changed its own uses.

| # | Change | Max's step (under SlopLab) | Then |
|---|---|---|---|
| 1 | Wall tiles on SlopLab ids | Upload `art\world\textures\tile_overlay_v002.png` and `art\world\textures\tile_overlay_strong_v002.png` as **Images** (not decals). Send the two image ids and say which is which. | World chat: new ids in `gen/WorldConfig.luau` `Config.Tile.soft` / `.strong`, plus a swap script for every Texture under `Workspace.World` and `ReplicatedStorage.WorldKit` (counts above). Game code: `src/Shared/GameConfig.luau:503` (the overlay fallback) and `tests/FloorLooks.spec.luau:196`. No rebuild. |
| 2 | Flicker-fixed stands and leaderboard | One import session in `art\world\props_stud\studio\PropKit_Preview.rbxl`. File > Import 3D, Creator SlopLab, Scale unit Stud, Merge meshes off, Use imported pivot on, Anchored on, Upload on. Import `art\world\kit\out\game\UpgradeHubStand.glb`, `art\world\kit\out\game\SellHubStand.glb` and `art\world\kit\out\game\LeaderboardStand.glb`, each named after its file. The ring needs no new import. | World chat: carry the group-owned ids into the world place (`AssetService:CreateMeshPartAsync` keeps the group's ownership), run `StandSetup.makeTemplates` (it must print three "template with" lines), update `kit/studio/asset_ids.json`, then rebuild the hub. |
| 3 | Hub kit v2 | Same session, same settings: rows 1 and 2 of `art\world\props_stud\IMPORT_hubv2_b01v2.md`, which are `out/hubv2/build/PropKit.glb` and `out/b01v2/BlossomValleyV2.glb`. Row 3 (`out/xmas/build/XmasKit.glb`) can come in the same sitting, which saves a second session before Christmas. Then say "imported" and which model came from which file. | World chat: `PropKitSetup.run` and `check` in the preview place, the templates into the world place, the hub swap (`gen/PropSwap.luau`), `Dev.run("hub")`, HubTests and walks, and frames for Max. |

**Rows 2 and 3 done in the world place 2026-12-12.** Max imported all six GLBs into `PropKit_Preview.rbxl`; the world
chat saved that file.
- PropKit_Preview:
  - The six "Scene" imports were renamed: UpgradeHubStand, SellHubStand, LeaderboardStand, PropKit_HubV2,
    BlossomValleyV2 and XmasKit.
  - PropKitSetup.run made the hub kit (Templates, 21 props), BlossomValleyV2 (21) and Xmas (19).
  - S.check found only "collision shape Default" on every part: the importer's MeshParts cannot be given a shape by
    script. `S.fromAssets` sets the shape when it makes the parts, and its check is clean.
- Owners: the 250 ids of the six imports (237 meshes, 13 images) are all the group SlopLab's.
- Asset files (written):
  - `props_stud/studio/asset_ids.json`, block `v2`: HubV2 69 meshes, BlossomValleyV2 113, Xmas 34; one stud image,
    94357049351382.
  - `kit/studio/asset_ids.json`: the three stands, with the earlier ids under `previous_2026-12-02`.
  - The old files are kept as `asset_ids_before_2026-12-12.json` beside each.
- World place, built from the ids, so it does not depend on the preview file:
  - The three stand imports were moved over the localhost relay with SerializationService; the checksums match. The
    old imports are kept in `StandKit.PreviousImports`.
  - StandData was refreshed from the repo; the old copy is in `StandKit.PreviousModules`.
  - `makeTemplates` printed three "template with" lines (Leaderboard 6 meshes, 14 boxes; Sell 6 meshes, 9 boxes,
    1 light; Upgrade 7 meshes, 9 boxes, 3 lights). The old templates are in `StandKit.PreviousTemplates`.
  - The hub kit v2 was made with `PropKitSetup.fromAssets`; its check is clean, and v1 is kept as
    `PropKit.PreviousTemplates`.
  - `Dev.run("hub")` built Surface with 3,505 parts and 5,379 instances (was 3,372 and 5,263).
- One generator change, `gen/Art.luau` `Art.place`: a model scaled below 1 turns off the shadow of any part left
  under 2 studs. The v2 small tree's trunk is just over 2 studs, and the hub places it smaller, so 5 trunks tripped
  the budget rule. Backup: `versions/Art_pre_hubv2_2026-12-12.luau`.
- Checks:
  - WorldChecks: ALL CHECKS PASS, 49 PASS lines, self-test 8 of 8.
  - The hub contract check: HUB CONTRACT OK.
  - `PropSwap.check` 0 faults and `PropSwap.measure` 0 faults: the fence measures as `Hub.props.fence`; 6 plots.
- Blossom Valley v2 and Xmas stay in the preview place only (off the launch build).

Changes 2 and 3 reach the dev place as one hub hand-over, so the Surface is rebuilt there only once:
- `StandKit.Templates` and `PropKit.Templates` replaced;
- the changed WorldGen modules, listed by name;
- `Dev.run("hub")`;
- WorldChecks;
- the expected Surface signature.

**Dev-place hand-over done 2026-12-12**, on game code's go through master:
- the stands came over the relay (the old ones kept in `StandKit.PreviousImports`), and `makeTemplates` printed three
  "template with" lines;
- the hub kit v2 was made by `fromAssets`, check clean, with v1 kept as `PropKit.PreviousTemplates`;
- `Art` came from the repo, with the old copy kept in `WorldGen._Previous`;
- the 49 WorldGen modules were made again from their own sources, so `require` loads fresh copies;
- `Dev.actions.hub()`: Surface 3,505 parts and 5,379 instances;
- HUB CONTRACT OK, PropSwap 0/0, WorldChecks ALL CHECKS PASS with self-test 8 of 8;
- HttpEnabled off, saved. The local servers are stopped.

Measured on 2026-12-12 (read only): of the dev place's WorldGen modules, only `Art` differs from what the hand-over
needs. It equals the pre-edit `Art` exactly, so the hand-over swaps in the repo's `Art`. AmbienceTools,
BiomeAmbience, Dev and WorldConfig differ from the repo on purpose: the b10 copies, and the WorldConfig tile lines
already changed in the dev place. Those are not touched. In the dev place, run the hub with
`require(gen.Dev).actions.hub()`, never `Dev.run`, because `Dev.run` reloads every module from the repo.

`BiomeAmbience` keeps its b10 copy. `XmasHub` and `XmasDressing` stay out of the dev place until Christmas.

**Timeline** (all if Max's step lands on Dec 13):
- Tiles: in the dev place the same day as the ids.
- Hub: built and checked in the world place Dec 13-14, frames to Max, then in the dev place Dec 14-15.
- Cut-off: imports later than Dec 14 move the hub to the Dec 18-19 build, and the Dec 16 build ships hub v1 with
  today's stands. Tiles later than Dec 15 leave the walls without their tile in a SlopLab staging place.

## 2b. WorldChecks

`Dev.run("checks", true)` in the dev place. It needs the place unsaved and not in Play, and game code not writing
during the run: its self-test plants 8 cells and removes them. It reports ALL CHECKS PASS, the 8 "FOUND planted"
lines, edges L1-L3 for B01-B10 and the signatures. It runs:
- after each hand-over above;
- once more just before game code builds staging on Dec 16, as a baseline, whether or not anything landed.

## 2c. Only after Dec 16 (or off the launch build)

- Dec 18-19 build, or the Christmas update:
  - Blossom Valley v2 (biome 1's 21 props and the Great Blossom Tree). **Ready in the world
    place 2026-12-17** behind `ConfigB01.props.use` (checked, saved, switch off). The hand-over is
    `handover/b01v2/HANDOVER.md`. Max approved it for the Dec 24 update (2026-12-17); not in the Dec 20 launch build.
    The dev-place write waits for game code's go, about Dec 21.
- Dec 18-19 build: the hub, if Max's imports miss Dec 14.
- Not on the launch list (the master, 2026-12-12): Skybox 101. Not prepared unless Max asks.
- Christmas update (off launch): the snowy hub. **Ready in the world place 2026-12-17** (the real kit on hub v2,
  checked, saved, switch off). The hand-over is `handover/xmas/HANDOVER.md`; the dev-place write waits for game code's
  go, after the launch build is out.
- After launch (Max's polish list): B07 level I, B08 nose cone and rims, B09 level I band and holes, B10 composition,
  re-dressing biomes 1-4, props for biomes 2-10, the void seen from the outer fence (Max has not decided), and the
  bible's Sudsy and Ember entries.
