# The snowy hub into the dev place: run order (world chat, 2026-12-18)

**Changed again 2026-12-18 (later), plan from Max through the master chat:** Christmas is no longer in the Dec 20
launch build. It goes into a separate publish on Dec 21-22, after the switch to the new place, and the dev-place write
happens then, on game code's go. The fence levels go into the dev place first (Sat Dec 19, `../fences/`). That changes
what the Christmas chunks expect, so before the Christmas write the chunks must be made again and rehearsed on a copy of
the dev place as it stands then:
- the plots lose Expansion2 (Surface 5379 instances becomes 5325, World parts 23784 become 23730), so chunk 10's exact
  off-restore values and chunk 08's contract baseline (PlotExpansion 12, ropes 8, stakes 8) change: the contract
  baseline is now PlotExpansion 6, ropes 4, stakes 4 (`handover/launch/hub_contract_check.luau`);
- today's fence and its bunting carry the tag PlotFence, and game code hides them on fence levels 2 to 6. The
  Christmas snow caps on the fence (`SnowCap_FencePost`, `SnowCap_FenceRails`) and the fence lights hang on that
  template fence, so on a plot at level 2 or more they would float where the hidden fence was. `XmasHub` also hides
  and shows the bunting, which game code now hides too. Both need a decision before Dec 21: caps and lights per fence
  level, or none on the plot fences.

Christmas goes into the Dec 20 launch build (Max, through the master chat, 2026-12-18: "lets try to publish it earlier
than 23 december"). The game's clock keeps it shut until Dec 24 00:00 Swedish time. The world chat writes the dev place
(`build/DigForAnimalsDev-World.rbxl`) only when game code hands the place over, one chat at a time. Due Sat Dec 19,
10:00. Blossom Valley v2 stays out of this build.

Status: rehearsed in full on 2026-12-18 on a copy of the dev place file of 2026-12-17 15:31 (in the world chat's own
Studio; the dev place itself was not opened). Every chunk gave the expected values below, and the copy saved and read
back with them. The rehearsal found three things, now fixed in `make_chunks.py` and the chunks: the dev place has no
`Workspace.World._Test`, which the walks need (chunk 11 now makes it in the Play server only); the value compare in
chunk 07 now skips functions and tables it has already seen; chunk 02 prints "clean" for a clean kit check. Chunk 08
now also checks that the Christmas set carries no tags. The chunks are made by `make_chunks.py` from the repo files.

## What changes in the dev place

| Where | What |
|---|---|
| `ServerStorage.PropKitCode.PropKitData_Xmas` | new: the Christmas kit's data (12,478 characters, checksum 1358395665) |
| `ServerStorage.PropKit.Xmas` | new: 19 templates, 34 meshes from the SlopLab ids (`PropKitSetup.fromAssets`) |
| `ServerStorage.WorldGen` | new: `XmasDressing` (5,823 / 835525608), `XmasRoofs` (17,087 / 22277851), `XmasHub` (10,688 / 469182456) |
| `ServerStorage.WorldXmas` | new: `XmasHub` (the switch) and `_Christmas` (the baked set with the roof snow, parked while off) |
| `ReplicatedStorage.WorldAmbience.BiomeAmbience` and `ServerStorage.WorldGen.BiomeAmbience` | 18,580 / 585622705 becomes 20,108 / 1664663493: only the `seasons` block is added before `return Ambience` |

Nothing else is written. `Dev`, `_load`, `WorldChecks` and the hub itself stay as they are. HttpEnabled is not touched.

## Run order

Each chunk is one `execute_luau` call on the Edit data model, pasted whole, unless it says Play. A chunk that writes
checks its pasted text against the repo's checksum first and stops if the place is not as expected.

1. Game code saves the dev place and hands it over. The world chat copies the file to
   `build/DigForAnimalsDev-World.before-xmas-2026-12-19.rbxl` (the way back).
2. `00_preflight` (read only). Expected: Surface `5379/83377.355`; both BiomeAmbience copies 18,580 / 585622705;
   `PropKitSetup` 16,374 / 987753994 and `PropKitData_HubV2` 19,499 / 1870148592; no Christmas pieces; the Christmas
   attribute nil. If the Surface differs, the hub changed: the bake still works, but the numbers below will differ and
   must be read again.
3. `01_kit_data` (`written: 12478/1358395665`), then `02_kit` (fetches 34 meshes; run again if it stops part way).
   Expected: `kit done: 19 templates in ServerStorage.PropKit.Xmas`, check `clean`.
4. `03_xmasdressing`, `04_xmasroofs`, `05_xmashub`. Each says `written:` with its length and checksum from the table.
5. `06_bake`. Expected: `baked and parked: 449 caps, 156 lights, 4 placed (2432 instances); roof snow: 12 roofs, 57
   faces, 189 parts, 259 instances`, no FAULTS; `_Christmas` `2432/25110.698`, without Roofs `2173/20375.746`;
   `ROOF SNOW OK: 11 stations and the tower, 189 parts, 57 stud textures`; the Surface unchanged.
6. `07_ambience`. Expected for both copies: `18580/585622705 -> 20108/1664663493, nothing else differs`. The chunk
   requires the old and the new text and compares every value outside `seasons`, so the launch light is the same.
7. `09_on` (the switch on). Expected: `christmas on: 262 ground parts, 72 bunting parts, dressing in (449 caps, 156
   lights, 4 placed, 189 roof parts), season Winter`; the repeat call 0 and 0; World parts +1,284.
8. `08_contract`: `HUB CONTRACT OK`, with the line `_Christmas in the World, tags inside it: 0`. `08b_worldchecks`:
   `PASS lines 49, self-test FOUND 8` and `ALL CHECKS PASS` (rehearsal: 23,503 parts in the built world).
9. Play: `11_walks_start` and `12_walks_results` on the Server data model. Expected: `walks started`, then 18 of 18
   PASS (about 2.5 minutes) and `switch still on: true`. Game code's own scripts run during this Play; in the
   rehearsal they did not turn the switch off. Chunk 11 makes `Workspace.World._Test` in the Play server only (the
   walks' movable dig floor); it is gone when Play stops. Stop Play.
10. `10_off` (the switch off). Expected: `christmas off: 262 ground parts, 72 bunting parts, dressing parked, season
    nil`, the repeat 0 and 0; the Surface `5379/83377.355 T165.00 sh935 col1193 attrs4128`, exactly as in step 2;
    World parts as in step 2 (rehearsal 23,784); left behind 0; Christmas attribute nil; Season nil; `_Christmas`
    parked `2432/25110.698`.
11. Save the place (switch off). `00_preflight` again: the Surface as in step 2, Christmas attribute nil; both
    BiomeAmbience copies 20,108 / 1664663493 with Season nil; the three Xmas modules 5,823 / 835525608, 17,087 /
    22277851 and 10,688 / 469182456; `PropKitData_Xmas` 12,478 / 1358395665; PropKit `Xmas(19)`; WorldXmas present;
    HttpEnabled as it was. (Its "want" labels are for the place before the install; these values are the ones to see.)
12. Tell game code and the master "done", with the numbers.

If a step fails: stop, do not save, and reopen the place from the file (or the copy from step 1).

## For game code afterwards

- The switch: `require(ServerStorage.WorldXmas.XmasHub).set(true)` when the window opens, `set(false)` when it shuts
  (server only, the snippet in `../HANDOVER.md`). The game's clock keeps it shut until Dec 24 00:00 Swedish time.
- The AmbienceController patch in `../HANDOVER.md`, step 2. Without it the snow still shows, but under the normal light.
