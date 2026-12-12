# Import list for Max: the hub remake and biome 1 (2026-12-09), and the Christmas set (2026-12-11)

One import session, three GLBs (the third, the Christmas set, added 2026-12-11) (Max's Q3: one import list for the remade hub kit and biome 1). Nothing here touches the
world place, the dev place or the published game: the imports go into the preview place, the swaps are the world
chat's (the hero swap included).

## Max: import (about five minutes)

1. Open **`art/world/props_stud/studio/PropKit_Preview.rbxl`** in Studio (the place the five imports of 2026-12-02
   went into). A stale lock file from 2026-12-05 sits beside it (`PropKit_Preview.rbxl.lock`, a Studio process that
   no longer runs); if Studio asks, open it anyway.
2. File > Import 3D, one file at a time, with these settings each time: **Creator = the group SlopLab**, Scale unit
   **Stud**, Merge meshes **off**, Use imported pivot **on**, Anchored **on**.

   | Order | File | What it is | Meshes | Triangles | Checks |
   |---|---|---|---|---|---|
   | 1 | `art/world/props_stud/out/hubv2/build/PropKit.glb` | the hub kit, remade (trough water, lighter rock, fence, far crowns; same 21 names and pivots) | 69 | 5,460 (today's 6,998) | GLB_CHECK OK; all fixes voted in `out/hubv2/judge2` |
   | 2 | `art/world/props_stud/out/b01v2/BlossomValleyV2.glb` | Blossom Valley's 21 props, remade | 113 | 17,270 | BUILD_OK, GLB_CHECK OK, glb_checks 0 FAIL |
   | 3 | `art/world/props_stud/out/xmas/build/XmasKit.glb` | the Christmas set for Dec 24 (added 2026-12-11, Max approved): tree, gift pile, fence lights, 16 snow caps. It can wait for a later session; it stays out of the world until the Christmas switch (`out/xmas/HANDOVER_world.md`) | 34 | 5,420 | BUILD_OK, GLB_CHECK OK, glb_checks 0 FAIL |

3. Expect each raw import to look wrong (white or black with dots): the stud image arrives as a texture. The setup
   fixes that.
4. Tell Claude "imported", and which model came from which file.

## Claude: set up and check (in the same window, from the local file server)

```lua
local S = require(PropKitSetup)
-- 1. hub: the old Templates folder is kept as PropKit.PreviousTemplates
print(S.run({ root = <hub import>, data = require(PropKitData_HubV2) }))
print(S.check({ data = require(PropKitData_HubV2) }))
-- 2. biome 1: a new kit folder; today's PropKit.BlossomValley stays as it is
print(S.run({ root = <biome 1 import>, data = require(PropKitData_BlossomValleyV2), kit = "BlossomValleyV2" }))
print(S.check({ data = require(PropKitData_BlossomValleyV2), kit = "BlossomValleyV2" }))
-- 3. the Christmas set: a new kit folder, used only by studio/XmasDressing.luau behind the world chat's switch
print(S.run({ root = <Christmas import>, data = require(PropKitData_Xmas), kit = "Xmas" }))
print(S.check({ data = require(PropKitData_Xmas), kit = "Xmas" }))
```

Data files (new files, written from each build's manifest by `make_studio_data.py`'s logic with an explicit output
path, so the live `studio/PropKitData*.luau` files are untouched):
`out/hubv2/build/PropKitData_HubV2.luau` (21 props, 69 meshes) and `out/b01v2/PropKitData_BlossomValleyV2.luau` (21
props, 113 meshes), and `out/xmas/build/PropKitData_Xmas.luau` (19 props, 34 meshes). Then: captures of the real meshes (studs at 20-100 studs, colours against the EditableMesh
preview, the Neon), and `GetProductInfo(meshId).Creator` = SlopLab. `S.assetIds(...)` gives the ids for the swaps.

## Name map, biome 1 (today's `PropKit.BlossomValley` -> `PropKit.BlossomValleyV2`)

Sizes are width x height x depth in studs (Roblox axes). Read from `out/biome1/manifest.json` and
`out/b01v2/manifest.json`; ConfigB01 read 2026-12-09 (sha256 starts `bd3df7c12cd9fb51`).

| Name | Today | New | Note for the swap |
|---|---|---|---|
| BlossomTreeS | 10 x 12 x 10 | 10 x 12 x 9 | same name; crown parity as M (even) |
| BlossomTreeM | 15 x 17 x 16 | 13 x 17 x 15 | the approved sample |
| BlossomTreeL | 20 x 20 x 20 | 19 x 20 x 17 | |
| BlossomTreeXL | 24 x 25 x 24 | 24 x 25 x 19 | |
| BlossomLanternTree | 20 x 20 x 20 | 20.5 x 20 x 16 | |
| GreatBlossomTree | 91 x 110 x 49 | 94 x 118 x 56 | the lead, the world chat's swap. Pivot at the trunk's centre on the ground (measured: the trunk is centred on the origin at heights 10-32), not at the footprint middle, which is 12 studs behind the trunk (away from the pit: voxkit -Y, Studio -Z) and 1 stud along voxkit +X, because the crown leans back. Place it as today's lead is placed, at `Kit.frame(lead.angle, lead.out, terrace floor)` with no extra turn: its Studio +Z (voxkit +Y) then faces the pit. Turned 180 the crown would swing about 44 studs over the pit. Its light point is 8 studs on the pit side at band 100, as today's LeadLight. Top at +118, so 2 studs under the ceiling underside (+120). It clashes with three neighbours and hangs low over terrace 2's lip (open, below); the edge scan at the final stops is the world chat's |
| GiantLantern | 18 x 36 x 18 | 18 x 36 x 18 | keeps the light box for `giantLantern.light` (contract below) |
| MoonLantern | 12 x 14 x 12 | 12 x 14.5 x 12 | hangs bottom first from `Biome01.ceiling`; its glow is `MoonLantern_glowNeon` (the band tests' "Body"/"Glow" map is the port's) |
| StoneLantern | 4 x 8 x 4 | 5 x 8.5 x 5 | the approved sample; four-sided |
| CliffShrine | (none) | 19 x 19 x 8 | new in ConfigB01 (ShrineGroup); hot pink roof (Max) |
| BannerPole | 4 x 16 x 1 | 5 x 16 x 1 | crest on both faces (placed at 180 in Tea) |
| BoulderStack | 8 x 7 x 4 | 7 x 7 x 5 | scale 1 in the swap (groups checked at scale 1) |
| SteppingStones | 13 x 0.5 x 4 | 14 x 1 x 5 | scale 1 in the swap |
| Pond | 16 x 1.5 x 11 | 16 x 2 x 12 | overlaps the Footbridge by design (the overlap pair) |
| FlowerPatch | 5 x 1.5 x 5 | 6 x 2 x 5 | scale 1 in the swap; the world chat asked for this footprint |
| Footbridge | 14 x 5 x 6 | 14 x 5.5 x 6 | |
| BambooFence | 7 x 5 x 1 | 7 x 5.5 x 2 | scale 1 in the swap |
| BambooClump | (none) | 20 x 23 x 6 | new in ConfigB01 (BambooGroup) |
| TeaTable | 10 x 3 x 10 | 11 x 3.5 x 9 | built for its 180 placement |
| Planter | 8 x 7.5 x 8 | 8 x 8 x 7.5 | the approved sample |
| Cloud | 19 x 5 x 10 | 19 x 5.5 x 10 | one model, placed unscaled by `Biome01.floating` at the three ConfigB01 cloud positions (the `kit.Cloud` rows are its three slabs) |
| MillLantern | 10 x 14 x 10 | (dropped) | ConfigB01 no longer uses it |
| PagodaLantern | 16 x 15 x 16 | (dropped) | ConfigB01 no longer uses it |

All 21 new props passed, on 2026-12-09: CHECK OK (the hero: ENVELOPE OK in place of the two box lines, TASK_D.md),
STATS OK (17,270 tris, budget 36,000), GROUPS OK on ConfigB01 with the scale-1 and overlap flags, ANCHOR OK for the
18 new props (the Cloud exempt). Logs: `out/b01v2_checks/`. Studio preview (EditableMesh, no upload) under the
BlossomValley preset beside today's kit: `out/b01v2_checks/studio/captures/studio_today_vs_new.jpg`.

## Code contracts: template part names -> the names Biome01 looks for

Template parts are named `<Prop>_<colour key>` (PropKitSetup sets `mp.Name = part.name` from the data). Biome01
(read 2026-12-09) looks for other names, so the port maps them:

| Contract (Biome01.luau) | What the code wants | The new template's part | Note |
|---|---|---|---|
| GiantLantern light (line 732) | a direct child BasePart `Light`; the point light goes `G.light.out` studs in front (-Z) of its CFrame | `GiantLantern_glowNeon` (10 x 9 x 10 at height 19.5, centred on the lantern's axis) | rename it to `Light`, or look it up by this name. The part's centre is the lantern's axis; ConfigB01's `out = 6` puts the light in air, 1 stud past the glow box's face (checked on the grid at the axis) |
| MoonLantern hanging (line 650) | parts named `Body` or `Glow` get Element "hanging" for the band tests | `MoonLantern_paper` (Body), `MoonLantern_glowNeon` (Glow: a 12 x 1 x 12 band at 8.5); also `_stone`, `_gold`, `_trimDark`, `_roof` | the four other parts hang too. Tag every part of the model as hanging, not only the two names |
| Cloud (line 929) | `Art.place(kit, "Cloud", ...)` by name; LF_AllowFloat | `Cloud` (2 parts: `Cloud_foam`, `Cloud_blossomC`) | no part names needed |

## Not in this list (open)

- The generator patch with tests (the agreement of 2026-12-07: the props chat writes it, the world chat ports it
  behind a per-biome switch, rebuilds and runs the edge scan). It waits for the import's asset ids. Its tests must
  fail at import, not at the biome build, when a contract name above is missing.
- The hero against its neighbours (inspection F1; checked 2026-12-09 against the built world's placements, in a copy of
  the world place). At the lead's frame the new hero shares 1,623 half-stud cells with group 22 GroveT2 (angle 213)'s
  BlossomTreeL at band 50-62: its left lobe and the lantern under it, hero x -42 to -32. Its root wedges clip
  LipGarden's StoneLantern (6 cells) and BambooGroup's BoulderStack (40 cells) at band 0-2. Today's lead clears all three.
- The hero over terrace 2 (inspection F5): its lantern at voxkit x -42 hangs to band 43.0, a third of a stud over
  terrace 2's floor at the lip (ring 96.7); 530 hero cells beyond ring 96 are under band 48, within 5.3 studs of that
  floor. The hero does not collide, so players on the lip walk through them.
- 2026-12-11, Max: "Move the three". The voted hero stays; the world chat moves the three members in ConfigB01 and
  deals with the lip. The props chat sent it the numbers (smallest clearing moves: GroveT2 at 213 to 223, LipGarden
  at 182 to 181, BambooGroup at 210 to 213, each with a 1-stud gap; `out/b01v2_checks/inspection/clear.py`).
- The swaps themselves, the hero's included (the world chat), and anything in the published place (only at S5).
