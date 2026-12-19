# Plot fence levels into the dev place: run order (world chat, 2026-12-18)

Fence levels ship at the launch on Dec 20 (Max, through the master chat, 2026-12-18). The world chat writes the dev
place (`build/DigForAnimalsDev-World.rbxl`) only when game code hands the place over, one chat at a time. Due Sat
Dec 19, 09:00. The props chat's kit (Max's pick, imported by Max under SlopLab) comes by Sat 08:00. What game code gets
is in `../HANDOVER.md`.

Status: rehearsed on 2026-12-18 on a copy of the dev place file of 2026-12-17 15:31 (world chat's own Studio; the dev
place itself was not opened), with stand-ins for levels 2-6. Chunks 00, 03 to 08 gave the values below; the copy saved
and read back with them. Later on 2026-12-18 the builder moved to the props chat's round 2 kit (`FenceLevelsKit`), and
chunks 01, 03, 05 and 07 changed: their new values come from the world place (levels built from the kit data as
blocks), not yet from a dev copy. Chunk 02 is written once Max's asset ids are in; before the real run the whole set is
rehearsed again on a fresh copy of the dev place file.

Rehearsal 2 (2026-12-18 evening, a fresh copy of the dev place file of 2026-12-17 15:31, world chat's Studio, saved as
the scratchpad's `DevRehearsal_fences2.rbxl`; the dev place itself was not opened): chunks 00, 01, 03, 04, 04b, 04c,
then `05r_fences_blocks_REHEARSAL` in place of 05, then 06, 06b, 07, 08 and 00 again. Every value in the table below
came out as written, except 06b's fence check, which gave the 5 stand-in faults it is meant to give for block levels.
08: PASS 18 FAIL 0 with Level4 on all six plots (pit rim 4.15-4.18 s, farthest stall 17.45 s at most). Left to
rehearse: 02 and 05 with the real kit, once the ids are in.

**Dev place, run 1 (2026-12-18, 16:20-16:47), plan A** (game code's pick, the master chat agreeing; it had first ruled
out block levels, then withdrew that): backup `build/DigForAnimalsDev-World.before-fences-2026-12-19.rbxl` (the Dec 17
15:31 file, same hash), then 00, 01, 03, 04, 04b, 04c, `05r_fences_blocks_REHEARSAL` in place of 05, 06, 06b, 07, 08,
save, 00 again. Every value came out as in the table; levels 2-6 are blocks marked `StandIn = "blocks"`, and 06b's
`PlotFences.check()` fails on exactly those five (the guard). Saved 16:47, closed, no lock; handed back to game code.

**Dev place, run 2 (2026-12-18, done; saved 17:33), the SlopLab meshes and the pit dressing in one hand-over**: backup
`build/DigForAnimalsDev-World.before-fences-run2-2026-12-18.rbxl` (the 16:47 file, same hash), then 00, 02, 05, 09,
06b, 07, 08, save, 00 again. Chunk 02 (`5726/1631500695`) was made with
`python handover/fences/dev_install/make_chunks.py <devread> <worldread> --ids props_stud/studio/asset_ids.json --block fences`
from `art/world`; it checks its 79 ids and image as sorted `key=id` lines plus the image (`79`, `3812/1347776025`)
before it imports. The same set ran first on a fresh copy of the 16:47 file (scratchpad `DevRehearsal_run2.rbxl`) and
gave the same values as the dev place:
- 02: `kit done: 20 templates in ServerStorage.PropKit.FenceLevelsKit / check: clean`.
- 05: tagged 678, expansion markers removed 0, `PLOT FENCES OK`. Each level has 25 posts (4 corners), 26 bays (14 A,
  12 B) and 51 boxes. Parts per level: Level1 101, Level2 290, Level3 167, Level4 262 (72 x 11.0 x 56), Level5 306,
  Level6 212. Level1 lands part for part on today's fence.
- 09: `module written`, `PIT DRESSING OK` (248 parts, 18 emitters, 10 wall slabs left out).
- 06b: 49 PASS, 8 FOUND, ALL CHECKS PASS, `PLOT FENCES OK` with no stand-in.
- 07 and 08: PASS 18 FAIL 0 with mesh Level4 on all six plots (pit rim 4.15-4.18 s, farthest stall 17.53 s at most).
- After Play: no preview leftovers, no `_Test`.
- 00 after the save: Surface `5653/83383.993`, World parts 23978, every plot tagged 113 and FenceLevel false,
  PropKit adds `FenceLevelsKit(20)`, PlotFences `{Level1..Level6}` with no stand-in, HttpEnabled false (not touched).
Closed, no lock; handed back to game code. Not done: a picture of the mesh levels (the rehearsal Studio's 3D view
was blank).

**Pit dressing (chunk 09), done in run 2 above** (the master chat's go, 2026-12-18; Max's conditions: the fences come
first, done and checked on the dev place by Sat Dec 19, 14:00, visual dressing only, on game code's "handed over"). It
writes `WorldGen.PitDressing` (`21663/466460595`) and builds `World.Surface.PitDressing`: dirt heaps, a shovel, a
half-dug hole and dirt down the pit wall at each plot's arrival, a lighter spill on the free walls, 18 small emitters.
Every part is Anchored with CanCollide, CanQuery and CanTouch off; no scripts, no tags; nothing below y -4.9 (the rest
floor's top is -8). If the ids come in time it shares the hand-over with run 2: 02, 05, then 09, then one round of 06b,
07, 08, save, 00. Otherwise it gets its own hand-over: 09, 06b, 07, 08, save, 00. If the fences run late on Saturday,
the fences go first and the dressing moves to after launch.

Rehearsal (2026-12-18 evening, a fresh copy of the dev place file saved at 16:47 by run 1, world chat's Studio, kept as
`handover/pit_dressing/DevRehearsal_pit.rbxl`; the dev place itself was not opened): 09 gave `module written`,
`PitDressing v6 2026-12-18: 6 plots, 248 parts, 18 emitters, 10 wall slabs left out beside stairs`, `12.00 particles/s
in all, lowest point y -4.90 (floor -8.00)`, no overlaps, `PIT DRESSING OK`. Then 06b: 49 PASS, 8 FOUND, ALL CHECKS
PASS (the 5 stand-in fence faults as expected). 07 and 08: PASS 18 FAIL 0. In Play, no dressing part touches the
run-time `GameWorld.RestFloor`. Pictures from Plot 1's spawn before and after, and a closer view, are in
`../../pit_dressing/`.

What changes for 00 after 09: Surface gains 328 instances and about 1817.8 in the sum (after run 1 and 09:
`5653/83383.99` or very near), World parts +248 (23978 after run 1 and 09). A hub rebuild (HubBuild makes a new
Surface folder) drops `World.Surface.PitDressing`: run 09 again after any rebuild. Chunk 09 can run again: it replaces
only its own folder, and stops if the module in the place is not the same text.

**Pit wall in dark earth (chunk 10): done in the dev place 2026-12-18, saved 18:47** (Max, through the master chat, 2026-12-18:
"Which ever they want"; the world chat picked picture B, `handover/pit_dressing/inner_walls/`). It goes in before
Saturday's final staging file if game code can spare about 20 minutes; otherwise right after launch.
- Chunk `10_pitwall.luau` (`4638/1301171919`, made by `make_wall_chunk.py <scratchpad>/devread`). It patches
  `WorldGen.WorldConfig` (new key `Hub.colors.pitWall` = (84,58,40); dev `97859/902614940` becomes
  `98127/1861082745`) and `WorldGen.HubBuild` (the RimWall bands read `C.pitWall or C.teaser`; `58118/852830736`
  becomes `58178/1846930091`). A hub rebuild therefore keeps the colour.
- It then recolours the 88 `RimWall*` parts of `World.Surface.PitRim` from pink (230,169,182) to dark earth, in place.
  Colour only: the tile textures (28 panels) stay; no part is added, moved, renamed or re-tagged. It stops if a module
  or a wall part is not a known value, and a second run changes nothing.
- Order: backup, 00, Play (capture the spawn and pit-edge views at once, while it is still day), stop, 10, 06b, the
  contract (06), Play (capture again at once, then 07 and 08), stop, save, 00.
- Rehearsed 2026-12-18 on a fresh copy of the 17:33 dev file (scratchpad `DevRehearsal_wall.rbxl`):
  - 10: `PIT WALL OK`, 88 made dark earth; a second run: both modules "already patched", 0 made, 88 already.
  - 06b: 49 PASS, 8 FOUND, ALL CHECKS PASS, PLOT FENCES OK. Contract: HUB CONTRACT OK. PitDressing: OK.
  - A hub built unparented from the patched modules gives 88 dark-earth RimWall parts, matching the live parts in
    name, place, size and colour.
  - 07 and 08: PASS 18 FAIL 0 with Level4 (pit rim 4.18 s, farthest stall 17.53 s at most).
  - 00 after the save: Surface `5653/82698.283` (only the colour moves the sum, by -685.7), World parts 23978,
    HttpEnabled false.
- Dev place run, 2026-12-18 (game code's hand-over; backup `build/DigForAnimalsDev-World.before-pitwall-2026-12-18.rbxl`,
  the 17:33 file): 00 as run 2's after-values; 10 PIT WALL OK, 88 made dark earth; 49 PASS, 8 FOUND, ALL CHECKS PASS,
  PLOT FENCES OK, PIT DRESSING OK, HUB CONTRACT OK, rebuild 88 of 88; walks PASS 18 FAIL 0 (pit rim 4.18 s, farthest
  stall 17.47 s at most); saved 18:47 (3705315 bytes, hash prefix 69858FCECB674B89); 00 after: Surface
  `5653/82698.283`, World parts 23978, WorldConfig `98127/1861082745`, HubBuild `58178/1846930091`, HttpEnabled false,
  no `_Test`, no preview leftovers. Studio closed, no lock. Pictures: `handover/pit_dressing/inner_walls/in_dev_place/`.
- Play pictures depend on the game's day cycle: after the 4-minute walks it is night and the colour grading tints
  everything, so capture right after Play starts.

## How to run

Each chunk is pasted whole into one `execute_luau` call in the dev place's Studio, Edit data model unless it says Play.
A chunk that writes first checks the pasted text, or the module it patches, against its checksum
(`k = (k * 31 + byte) % 2147483647` over the LF text) and stops if anything differs. Never `Dev.run` in the dev place,
never `inject_modules.py`. Leave HttpEnabled as it is. `require` keeps a module's first load in an Edit session, so run
the chunks in this order in a fresh Studio session.

Make the chunks: `python handover/fences/dev_install/make_chunks.py <dev dir> <world dir> --ids
props_stud/studio/asset_ids.json --block <block>` from `art/world` (`--data` defaults to
`props_stud/studio/PropKitData_FenceLevelsKit.luau`). The two dirs hold each place's WorldChecks, WorldConfig,
HubBuild and Dev as `<Name>.dev.luau`, read from the place files with `art/world/studio`'s `list_scripts.py`. The
script also checks that the repo's gen files are the world place's copies plus the same hunks.

| # | Chunk | Does | Expected (rehearsal, 2026-12-18) |
|---|---|---|---|
| 00 | `00_preflight.luau` | read only | Surface `5379/83377.355`, World parts 23784, Christmas nil; each plot 75 post / 26 bay parts, tagged 0, expansions {1,2}, ropes 8, stakes 8; PlotFences missing; WorldChecks `21105/231143933`, WorldConfig `97540/1523554092`, HubBuild `57874/1054863030`; PropKitSetup `16374/987753994`; PropKit: PreviousTemplates(21), Templates(21); HttpEnabled false |
| 01 | `01_kit_data.luau` | writes `PropKitCode.PropKitData_FenceLevelsKit` | `21809/1592398559` (world place) |
| 02 | `02_kit.luau` | makes `PropKit.FenceLevelsKit` from the SlopLab ids | kit done, check clean (written once the ids are in) |
| 03 | `03_plotfences.luau` | writes `WorldGen.PlotFences` | `30284/1405185123` |
| 04 | `04_worldchecks.luau` | patches WorldChecks (PlotExpansion 1 a plot) | `21105/231143933 -> 21105/1524075366` |
| 04b | `04b_worldconfig.luau` | patches WorldConfig (`PLOT_EXPANSIONS_MARKED = 1`) | `97540/1523554092 -> 97859/902614940` |
| 04c | `04c_hubbuild.luau` | patches HubBuild (one expansion, tags on a rebuild) | `57874/1054863030 -> 58118/852830736` |
| 05 | `05_fences.luau` | builds Level1-6 from the kit, tags the fence, drops Expansion2, checks | tagged 678, removed 54 instances, `PLOT FENCES OK`: 25 posts (4 corners), 26 bays (14 A, 12 B); Level1 101 parts; Level2 290, Level3 167, Level4 262, Level5 306, Level6 212 parts, each with 51 boxes; Level4 72 x 11.0 x 56 (world place, built from the kit data as blocks with `05r_fences_blocks_REHEARSAL`; the meshes should give the same) |
| 06 | `06_contract.luau` | read only | `HUB CONTRACT OK`, PlotExpansion 6, ropes 4 and stakes 4 a plot, info new tag PlotFence 678, LF_Ground 786 |
| 06b | `06b_worldchecks.luau` | read only | 49 PASS lines, 8 FOUND, ALL CHECKS PASS, then `PLOT FENCES OK` (the rehearsal's stand-ins gave the 5 expected stand-in faults here) |
| 07 | `07_walks_start.luau` | Play, Server: Level4 (the widest) on every plot, walks start | `previewing Level4 on every plot`, `walks started` |
| 08 | `08_walks_results.luau` | Play, Server: waits up to 4 min | PASS 18 FAIL 0, plots showing a level 6 |
| | stop Play, save | | |
| 00 | `00_preflight.luau` again | read only | Surface `5325/81566.196` (the same with the kit: the Surface changes only by the 54 Expansion2 instances, the levels live in ServerStorage and tags do not count), World parts 23730; each plot tagged 113, expansions {1}, ropes 4, stakes 4, FenceLevel false; PlotFences `30284/1405185123`, PropKitData_FenceLevelsKit `21809/1592398559`, the three patched modules at their after-values; no FencePreview left; HttpEnabled false |

Then tell game code: done, what changed (the list in `../HANDOVER.md`), and that the place is saved and closed.

## If something stops

A chunk that stops changed nothing after its check. Chunks 03 and 04-04c say "already" when run twice. Chunk 05 can
run again: it replaces the levels, tagging is idempotent and Expansion2 is already gone. Before the save, closing
Studio without saving undoes everything.
