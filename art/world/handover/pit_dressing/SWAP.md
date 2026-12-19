# Pit dressing: the swap to the mesh kit (world chat, 2026-12-18)

Max, through the master chat: "The digging stuff around the digging site. Make the models in blender instead." The
props chat built the kit (`art/world/props_stud/pit_v1/KIT.md`, seven models in `ServerStorage.PropKit.PitKit` once
set up) to this folder's `MESH_SPEC.md`. Max imported it under SlopLab; the ids are the `pit` block of
`art/world/props_stud/studio/asset_ids.json`. This note is the world chat's side: the code, the tests, and the install
order.

Status (2026-12-19, 00:02): **installed in the dev place** on game code's hand-over, every check passing (see "Dev
place install" below). Staging build staging-2026-12-18b still has the part version; the meshes reach staging only
with game code's next staging build.

## The code: `gen/PitDressing.luau` v7.1 (`32129/781085962`)

- `PitDressing.build(world)` uses the mesh kit when `ServerStorage.PropKit.PitKit` is there, and the part version (v6,
  unchanged) when it is not. `opts.parts = true` forces the part version. `opts.blocks = <PropKitData_PitKit>` builds
  stand-ins: each mesh as a block with the mesh's centre and size, the boxes the real meshes have.
- Each piece is a clone of its template, renamed to the part version's name (HeapBig, HeapSmall, Hole, Spill,
  WallSpill), with Anchored on and CanCollide, CanQuery and CanTouch off. Shadows stay as the kit set them. The
  template marks (`Kit`, `PropKit`, footprint, height) are removed; a `Mesh` attribute names the template.
- Pivots: HeapBig, HeapSmall and Hole at the part version's pivots (MESH_SPEC's table), the offset along the rim mirrored
  on plots 4 to 6 as in that table. The mesh itself is not mirrored, so the big heap's shovel leans toward the piece's
  +X on every plot. A first try with the offset unmirrored put the big heap's clods through a rail post on plots 4 and 5.
- v7.1: once the hole is placed, its pivot moves to the bottom centre of its box; the mesh does not move (the geometry
  hash of the whole folder is the same before and after, `174 rows 19042/403162218`). The hole mesh sinks 0.3 below the
  rim, so with its pivot on the rim the world audit (`auditWorld`, pivot height limit = a quarter of the 1.2 height)
  failed it on all six plots, and ALL CHECKS said "SOME CHECKS FAIL". v7 is kept in
  `art/world/versions/PitDressing_v7_2026-12-18.luau` (`31590/1587708465`).
- The spill: pivot 0.7 behind the wall face, 6.4 below the lip's top (y -4.9).
- Wall spills on the 18 free sides, in turn wide, wide, medium (offsets -0.8, 0.8 and 0 along the side), top flush with
  the lip's top, back on the wall face. On a side with a stair, a piece is placed only where its box, one stud longer at
  each end and 1.5 studs deeper each way, meets no step (the part version's margin): first the side's own piece, then the
  medium, then the narrow, each in the middle of the longest clear stretch.
- Emitters as in v6: `Pop` (HeapClods, HeapDust) at (-0.19, 8.0, 0.63) in the big heap's frame; `Dust` (WallDust) at
  (-2.75, floor + 1.5, -2.55) in the spill's frame. Each attachment sits on the piece's nearest part.
- The check accepts a SurfaceAppearance on a MeshPart (the kit's stud image). Everything else is as in v6.
- Backups: v6 `art/world/versions/PitDressing_v6_2026-12-18.luau` (`21663/466460595`), v7 as above.

## The chunks (this folder)

| Chunk | Does | Checksum of the chunk |
|---|---|---|
| `00p_preflight.luau` | read only: PitDressing module and folder, kit, data module, leftovers, HttpEnabled | `3026/967677822` |
| `12_kit_data.luau` | writes `ServerStorage.PropKitCode.PropKitData_PitKit` (`7770/135639273`) | `9042/2032941504` |
| `13_kit.luau` | `PropKitSetup.fromAssets` with the 27 SlopLab mesh ids and the stud image, then `PropKitSetup.check` | `2949/1958278764` |
| `11_pitmesh.luau` | WorldGen.PitDressing v6 `21663/466460595` to v7.1 `32129/781085962` (11 hunks) | `16506/974931719` |
| `14_build.luau` | builds from a fresh clone of the module, asserts "meshes from ServerStorage.PropKit.PitKit", checks | `1616/1812245041` |

Made by `make_pitmesh_chunk.py <v6 file> <v7.1 file> <out>` and `make_pitkit_chunks.py` (run from `art/world`). The
hub contract (06), ALL CHECKS (06b) and the walks (07, 08) are the fences chunks in `../fences/dev_install/`.

## Tested

### World place, stand-ins (v7)

- 6 plots, 162 parts, 18 emitters (12.00 particles/s); wall spills 8 wide, 4 medium, 6 narrow (the six stair sides), no
  side bare. Check: 0 faults, lowest point y -5.00 (floor -8.00). Overlap notes: the same 6 as v6 (each plot's spill
  against the world place's test floor edge), none new. Pivots as in MESH_SPEC's table, within 0.04 studs.
- The part path: v7 without the kit, and with `parts = true`, gives the v6 build exactly: 248 parts, 18 emitters, the
  same position hash (836872), check clean.

### World place, the real kit (v7.1)

- Chunks 12 and 13: data module written, ids 27 (`1373/1941908392`), 7 templates, kit check clean; the template boxes
  match the props chat's numbers.
- Build: "PitDressing v7.1 2026-12-18 (meshes from ServerStorage.PropKit.PitKit): 6 plots, 162 parts, 18 emitters;
  wall spills 8 wide, 4 medium, 6 narrow, 0 sides left bare beside stairs". Check: 0 faults, lowest point y -5.00,
  PIT DRESSING OK. 162 MeshParts, 54 SurfaceAppearances, 12 attachments, 18 emitters, no other classes.
- ALL CHECKS: 49 PASS, self-test FOUND 8, ALL CHECKS PASS.
- Saved with HttpEnabled false, no leftovers. Pictures: `mesh_world/world_*.jpg`.

### Rehearsal on a fresh copy of the dev place (v7.1)

The copy's file hash before: `87DD6FAEE5A5D50B` (the dev place's, unchanged afterwards). In the install order below:

1. `00p`: PitDressing v6 `21663/466460595`, folder v6 parts (248 parts, 18 emitters), no PitKit data or kit, no
   leftovers, HttpEnabled false.
2. `12`: written `7770/135639273`. `13`: 7 templates, check clean.
3. `11`: "PitDressing v7.1 written (32129/781085962)". `14`: the build line above, PIT DRESSING OK.
4. `06`: HUB CONTRACT OK (LF_Ground 786 as before; PlotFence 678). `06b`: 49 PASS, ALL CHECKS PASS, PLOT FENCES OK.
5. Walks in Play with Level4 on every plot: PASS 18, FAIL 0.
6. Saved; `00p` again: folder v7.1 meshes (162 parts, all MeshParts, 18 emitters), PitDressing `32129/781085962`,
   PropKit lists PitKit(7), WorldConfig, HubBuild and WorldChecks unchanged, no leftovers, World._Test absent,
   HttpEnabled false. Surface 5653 to 5621 instances; parts in World 23978 to 23892.

The first rehearsal (v7) found the hole-pivot fault above; v7.1 was then rehearsed from a new copy.

### Dev place install (2026-12-18 23:55 to 2026-12-19 00:02)

Game code handed the place over at hash `0EF19B09E0DA` (saved 23:52, its menu fixes in). World chat's own Studio,
fresh session, chunks pasted whole (all five chunk checksums checked against the table first).
- Backup `build/DigForAnimalsDev-World.before-pitmesh-2026-12-18.rbxl` (`0EF19B09E0DA`).
- `00p`: as the rehearsal's step 1 (Surface `5653/82698.283`, parts in World 23978; the sum differs from the
  rehearsal's only by the pit wall recolour).
- `12`: written `7770/135639273`. `13`: 7 templates, check clean (first run).
- `11`: v7.1 written. `14`: the build line above, lowest point y -5.00, PIT DRESSING OK.
- `06`: HUB CONTRACT OK (every tag at baseline, LF_Ground 786, PlotFence 678). `06b`: 49 PASS, 8 FOUND, ALL CHECKS
  PASS, PLOT FENCES OK.
- `07`, `08` in Play with Level4: PASS 18 FAIL 0 (pit rim 4.15-4.62 s, farthest stall 17.45 s at most). After Play:
  no `_Test`, no level shown, HttpEnabled false.
- Saved 00:02; `00p` again: as the rehearsal's step 6 (Surface 5621 instances, parts in World 23892, 162 MeshParts,
  PropKit adds PitKit(7)). Closed, no lock. New file hash `4A86EFA08A74` (3738560 bytes). Game code told "dev place
  back".

Pictures (Edit view, the same copy, part version then meshes): `mesh_world/devcopy_spawn_before.jpg`,
`devcopy_spawn_after.jpg`, `devcopy_pitedge_before.jpg`, `devcopy_pitedge_after.jpg`. Play pictures were not kept:
after the walks game code's colour correction tints the view green, and on a fresh Play its How-to-Play screen covers it
(and shows the player's name).

## Install order (the dev place, on game code's hand-over; about 30 minutes)

As for the fences (`../fences/dev_install/DEV_INSTALL.md`): back up the place first, paste each chunk whole through
`execute_luau`, check every module against its checksum, never `Dev.run`, never `inject_modules.py`, leave
HttpEnabled as it is, fresh Studio session.

1. Back up `build/DigForAnimalsDev-World.rbxl` to `build/DigForAnimalsDev-World.before-pitmesh-2026-12-<day>.rbxl`.
2. `00p` (read only): expect the rehearsal's step 1.
3. `12`, then `13` (13 may need a second run if it stops part way; it keeps what it made).
4. `11`, then `14`: expect PIT DRESSING OK and the build line above.
5. `06` (HUB CONTRACT OK), `06b` (49 PASS, ALL CHECKS PASS, PLOT FENCES OK).
6. The walks in Play (`07`, then `08`): PASS 18 FAIL 0. Stop Play.
7. Save, `00p` again (expect the rehearsal's step 6), close with no lock, and tell game code it is back.

To undo: `PitDressing.build(world, { parts = true })` puts the part version back, the same as v6 (the kit and data
module can stay; they are inert in ServerStorage).
