# Plan: biome 1 (Blossom Valley), the rest of the kit in the approved look (18 props)

Max, 2026-12-07 (through the master chat, "Go with your picks"): the 3-prop sample (`PLAN_b01.md`) is approved as shown,
its judges' leftover faults stay for now, and the lantern keeps its four-sided light. "Next, as planned: the rest of
biome 1's props in the approved look. Then the template refresh (Q5): give me the import list for Max. Then the biome
1-4 swaps (Q4); agree the split with the world chat first." This plan covers the 18 props only. The template refresh
and the swaps are later steps with their own notes; nothing here imports, uploads or swaps.

## The 18 props (today's kit `biome1`: 21 props, 12,354 tris; the sample made 3 of them)

| Batch | Props (today's tris, box in studs x/y/z) | Placed in (ConfigB01) |
|---|---|---|
| T trees | BlossomTreeS (246, 10x10x12), BlossomTreeL (746, 20x20x20), BlossomTreeXL (1018, 24x24x25), BlossomLanternTree (928, 20x20x20) | groves GroveT2, GroveT2Five, GroveT3; PondSide, Bridge; TeaGarden |
| A roofs and light | GiantLantern (108, 18x18x36), MoonLantern (220, 12x12x14), CliffShrine (176, 18x8x19), BannerPole (54, 4x1x16) | `giantLantern`; `ceilingClusters` (hung); ShrineGroup; Tea |
| B stone and water | BoulderStack (166, 8x4x7), SteppingStones (72, 13x4x0.5), Pond (166, 16x11x1.5), FlowerPatch (92, 5x5x1.5) | PondSide, Garden, NorthGarden, BambooGroup; Bridge, LipGarden; Bridge; 9 places |
| C wood and bamboo | Footbridge (110, 14x6x5), BambooFence (164, 7x1x5), TeaTable (136, 10x10x3), BambooClump (448, 19x7x23) | Bridge; PondSide, Tea; Tea; BambooGroup |
| D sky and hero | Cloud (316, 19x10x5), GreatBlossomTree (6534, 91x42x104) | the `kit.Cloud` rows (Biome01 places clouds); the biome's `lead` |

## Goal and acceptance criteria

Every remaining biome 1 prop rebuilt by hand in the approved look (the sample's three modules in `props_b01/` are the
style reference: stepped stud forms, tones by height, a dark ground row, an anchor colour on the outline, one story
detail on the pit side), reading better than today's under the biome's own light, so the whole kit can later be
refreshed as one import. Done when, all observable:

1. All 21 props are modules in `biome_v2/props_b01/`, loaded as kit `b01v2`, keeping the kit names, the pivot and a
   box no more than 0.5 studs outside today's in any direction (smaller allowed). The sample's three modules are not
   changed (approved).
2. `py biome_v2/check_prop.py <abs module> --index=1` prints `CHECK OK` for each of the 18; `py stats.py --kit=b01v2`
   prints `STATS OK`.
3. `py biome_v2/check_groups.py --index=1 --kit=b01v2 --expect=<all 21 names> --at-scale-1=BambooFence,BoulderStack,FlowerPatch,SteppingStones --ungrouped=Cloud,GiantLantern,MoonLantern,GreatBlossomTree --overlap-pair=Pond:Footbridge`
   prints `GROUPS OK`. Three small checker additions, each with a planted test that fails:
   - `--at-scale-1=` places the named new props at scale 1 where ConfigB01 places them at 0.7-0.9 (rule 15: a studded
     prop keeps scale 1; today BambooFence 0.8 in PondSide, BoulderStack 0.8 in Garden and NorthGarden, FlowerPatch 0.7
     to 0.9 in four places, SteppingStones 0.8 in LipGarden) and measures every gap at full size, so the swap can set
     those scales to 1 (the world chat's edit, agreed in the swap step). Without the flag such a placement still FAILs.
   - `--ungrouped=` allows a kit prop to stand in no group only if ConfigB01 places it elsewhere: the name appears
     outside `groups` (Cloud, GiantLantern, MoonLantern), or it is GreatBlossomTree, which stands for the `lead`.
   - `--overlap-pair=Pond:Footbridge` (added after round 1, found by testing the flags on today's kit): ConfigB01's
     Bridge group puts the Footbridge in the Pond at the same spot, so today's pair overlaps by design. The pair may
     overlap only inside the region where today's pair overlaps (sample points tested against both of today's props,
     as the soft-crown rule does), and only if today's pair overlaps at all; any other solid overlap still FAILs.
   Measured on today's kit with these flags (the props as their own new kit): its grove trees overlap each other in
   GroveT2 and GroveT3 (trunks inside the next crown: a fault of today's kit the new trees must not have), and today's
   FlowerPatch at scale 1 stands 0.30-0.98 studs from the BambooClump and the CliffShrine (it fits only scaled): the new
   FlowerPatch must keep 1 stud at scale 1 there, so it is smaller than today's 5 x 5 or the world chat moves those two.
4. `blender -b --factory-startup --python biome_v2/anchor_check.py -- <abs out> --kits=b01v2 --names=<the 18> --biome=1`
   prints `ANCHOR OK` for each (rule 11) except Cloud, which hangs in the sky, not on the deck (exempt, recorded).
5. `blender -b --factory-startup --python build.py -- <abs>/out/b01v2 --kit=b01v2` prints `BUILD_OK`;
   `py check_glb.py <abs>/out/b01v2` prints `GLB_CHECK OK`; the shared `glb_checks.py --allow-open` gives 0 FAIL.
6. Game-light views of each new prop beside today's (`views.py --biome=1`: gdrop, gyaw, gstop, gthree, gfar100,
   gfar165, grey, sil), and per batch a family sheet: the batch's new props beside the three approved ones.
7. Blind judging per batch: for each prop a sheet of new against today in a hashed order, no labels; three judges
   (player, art direction, craft), each a fresh subagent that opens only the judge brief and the batch's sheets. A
   prop ships when at least 2 of 3 prefer it over today's. The art judge also answers, on the family sheet, whether
   the batch looks like one set with the approved three, and names any odd one out (an odd one out gets a fix round).
   Every verdict saved with its sheet and key in `out/b01s/<batch>/`.
8. A prop that loses (or is the odd one out) gets a fix round from its designer on the named faults, then a new blind
   vote; at most 2 fix rounds, then it goes to Max with both versions shown (today's stays in the kit meanwhile).
9. A Studio preview of each batch beside today's under the BlossomValley preset (EditableMesh, no upload; my own
   place `studio/B01_BlossomPreview.rbxl` or a fresh copy of it), with captures; a window that draws no frames is
   recorded as blocked.
10. Codex has reviewed this plan and, after the build, inspected the code and evidence in a fresh session (at most 2
   inspection rounds); every finding has a disposition in `biome_v2/PLAN_b01_set-REVIEW-LOG.md`.

## Approach

1. Tooling first: the three `check_groups.py` flags (criterion 3) with planted tests; nothing else changes in the tools.
   The sample's checks re-run unchanged (CHECK OK x3, GROUPS OK for the three, ANCHOR OK x3) and biome 5's regression.
2. Codex reviews this plan (claudex-loop review, read-only, up to 3 rounds; the build starts only on APPROVED).
3. Batches in the order T, A, B, C, D. Designers run in parallel within a batch, one prop each, except the trees: one
   designer makes S, L, XL and the lantern tree from the approved M module's own shape (crown lobes, odd/even step
   parity: S and L on even heights, M and XL on odd, as ConfigB01 needs where crowns meet), so the family matches M.
   Each designer gets a common brief (the sample's brief plus: the approved three as the look to match, the overview
   and Studio sheets, today's views of its prop, the code contracts below), works only in its own scratch module and
   out dir, and must reach CHECK OK, GROUPS OK (with the flags), ANCHOR OK before returning.
4. GreatBlossomTree is the hero (Landmark band, seen from the whole valley; budget up to 9,000 tris, today 6,534): it
   gets the sample's method (two designers, a blind panel with today's as control, a polisher, a final A/B), and its
   swap is the lead's, which the world chat owns. If its design runs over the 2-round limit it goes to Max as is.
5. After each batch: move the shipped modules into `props_b01/`, run the checks on the whole kit, Studio captures,
   then the next batch. After batch D: the build, the GLB checks, Codex's inspection, then the report to Max with an
   overview sheet per batch.

## Budgets (SETUP `budget`, `meshes`)

Today's tris times 2-4 where today's is a box stack, as the sample did (StoneLantern 92 -> 600 budget, built 268).
Trees: S 900, L 1,800, XL 2,400, lantern tree 2,400 (M approved at 614 of 1,500). GiantLantern 1,500, MoonLantern 900,
CliffShrine 1,200, BannerPole 400, BoulderStack 600, SteppingStones 300, Pond 900, FlowerPatch 400, Footbridge 900,
BambooFence 500, TeaTable 700, BambooClump 1,500, Cloud 900, GreatBlossomTree 9,000. Kit total under 36,000 (the
hub kit's measured phone frame took 190k scene tris; biome 1's props are a fraction of a view). Tone meshes: at most 7
per prop (10 for the lantern tree and the hero, which carry roofs, ropes and light).

## Rules

`PLAN_b01.md`'s rules section applies unchanged (the research note's 21 rules with the biome 1 values), and the
sample's approvals carry over: half-stud circles, judging in the game light, the baseline as control, the four-sided
lantern light. Added for the set:
- Colour keys: ConfigB01 `colors` only. A new key needs the world chat's OK; a designer that needs one says so in its
  return and uses the nearest existing key until then.
- Code contracts to keep (read before designing, not changed by this plan): MoonLantern hangs bottom first from
  `Biome01.ceiling`, and its "Body" and "Glow" parts count as hanging in the band tests (Biome01.luau line 650), the
  glow one 1-stud band under a sixth of the lantern; GiantLantern carries a point light (`giantLantern.light`, 6 studs
  out); Cloud is placed by Biome01 at three sizes from the `kit.Cloud` rows; GreatBlossomTree's front (-Z in Studio,
  voxkit +Y) faces the pit. The swap step maps these names; the props keep the geometry the contracts need (a
  1-stud glow band, a light box for the giant lantern).
- Trees: crowns soft (SETUP foliage), trunks solid and at least 2 x 2, step parity as above.

## Key decisions and trade-offs

- One designer per prop instead of the sample's two plus a panel: the sample fixed the look Max approved, so the job
  is now to apply it, and the per-prop vote against today's (2 of 3) is the gate. Two designers stay for the hero.
- Judging per batch with one sheet per prop keeps it to three judges a batch; the family sheet catches a prop that
  drifts from the approved look.
- The scaled placements are measured at scale 1 rather than drawing smaller copies: a studded prop at 0.8 has 0.8
  studs, which rule 15 forbids, and a second prop would double the import. The world chat sets those scales in the
  swap; if a group does not fit at scale 1, the designer shrinks the prop inside today's box.
- New files only: the 18 modules, scratch modules, the review log, the three checker flags. No `gen/` edits, no world
  place edits, no imports. Nothing committed until Max says so.

## Non-goals

The template refresh and the import (Max imports, Q5), the swaps (Q4, with the world chat), the hub kit (Q3 open),
biomes 2-5, and fixing the sample's leftover faults (Max: leave them for now).

## Risks

- 18 props is a long run; a session limit may cut a batch. Each batch ends with its files in `props_b01/` and its
  record in `out/b01s/`, so the next session continues from the last finished batch.
- Judges from one model family share a taste; Max decides the look per batch sheet.
- The lead (GreatBlossomTree) may need the world chat's say before its design (it is the biome's centre); if the
  world chat asks for changes, batch D waits and the rest goes ahead.
- ConfigB01 changes under us (the world chat edits it); each batch reads it fresh and records the file's hash.
