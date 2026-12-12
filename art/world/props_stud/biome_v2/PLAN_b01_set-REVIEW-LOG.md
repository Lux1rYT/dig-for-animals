# Review log: PLAN_b01_set.md (biome 1, the rest of the kit)

## Plan review

### Round 1 (Codex, fresh session, gpt-6-luna, read-only, 167 s)
- Result: `scratchpad/claudex/b01s_r1/claudex-_flaco0s/result.json`. Verdict **APPROVED**, no findings. Coverage: both
  plans, check_groups, check_prop, anchor_check, b01, kits, stats, biome_kits, biome_organics, ConfigB01 and the
  Biome01 placement code; the scale-1 and ungrouped cases traced to their ConfigB01 references. Limits: static review,
  no runs; the research note outside the workspace.
- Approval bound to PLAN_b01_set.md sha256 84177feccda115b70396292d64b049555785503e5caf0d20cd5bb651d3789c61.

## Tooling (criterion 3), 2026-12-07
- `check_groups.py` gained `--at-scale-1=`, `--ungrouped=`, `--where=` and `--overlap-pair=` (header documents each).
  Planted tests, run from art/world/props_stud:
  - sample kit unchanged: `--kit=b01v2 --expect=BlossomTreeM,Planter,StoneLantern` -> GROUPS OK (60 pairs), as before.
  - biome 5: `--index=5` -> GROUPS OK (7 pairs), as before.
  - `--where=`: Cloud -> Biome01.luau line 929; GiantLantern -> ConfigB01 `giantLantern` and Biome01 line 731;
    MoonLantern -> ConfigB01 `ceilingClusters`; GreatBlossomTree -> the `lead`; Planter and Footbridge -> "not placed
    outside the groups" (the lookup can say no).
  - today's kit as the new kit, no flags: FAIL on every scaled placement (BambooFence, BoulderStack, FlowerPatch,
    SteppingStones) and on Cloud, GiantLantern, MoonLantern, GreatBlossomTree standing in no group.
  - with the flags those turn into notes; real fit faults of today's kit remain: grove trees overlapping in GroveT2 and
    GroveT3, the Pond-Footbridge overlap, FlowerPatch at scale 1 too close to CliffShrine (0.80) and BambooClump (0.30,
    0.98).
  - typos: `--at-scale-1=BoulderStak`, `--ungrouped=Clod`, `--overlap-pair=Pond:Footbrige` -> each FAIL;
    `--ungrouped=Planter` -> note (it stands in a group).
  - `--overlap-pair=Pond:Footbridge` on today's pair: 5,427 sample points, 0 outside today's overlap -> accepted.
    Planted bridge (`scratchpad/planted/Footbridge.py`, a slab over the whole pond): 4,104 of 9,531 points outside ->
    FAIL, exit 1; without the flag -> "Pond overlaps Footbridge (solid)" FAIL.
- The plan was changed after round 1 for the pair flag and the two measured facts (criterion 3); re-review below.

### Round 2 (Codex, round 1's session resumed with the change note, gpt-6-luna, read-only, 89 s)
- Result: `scratchpad/claudex/b01s_r2/claudex-jvezsrd9/result.json`. Verdict **APPROVED**, no findings: the pair
  exception is limited to the configured pair and tested against today's overlap region; the added facts match the
  scale-1 comparison. Limits: static review; the planted outputs read from this log, not reproduced.
- Approval bound to PLAN_b01_set.md sha256 5dd95c3a737fa3dd14a822b61194b01dd5052c578af241f6111f971ab7a16a80.

## Deviations during the build (for the inspection)
- 2026-12-07, after round 2: `kits.py` `file:<folder>` loads every module in a folder (before: one module), so a
  designer can check a batch's props together with the approved ones (grove trees against each other). The plan says
  nothing else changes in the tools; this is a check-only convenience, no change to any built kit. Tests: a folder copy
  of props_b01 -> GROUPS OK (60 pairs), the same as kit b01v2; one module still loads (Planter: GROUPS OK, 11 pairs);
  an empty folder -> AssertionError "no prop modules".
- 2026-12-07, batches T and A: the judges got the blind sheets and the labelled family sheet in one task, and the
  family sheet shows each new design labelled "new", so a judge can tell which blind column is new (batch A's player
  judge said so). Batches T and A were therefore not fully blind; their margins (T: 3-0 on all four; A: see its
  tally) are recorded as they are. From batch B on, the judges open only the blind sheets and write their verdicts
  first; the family question goes to them in a second message after the verdict file is written.
- 2026-12-07, judging renders: each batch's new modules are copied into one folder kit and rendered with views.py
  together with today's kit in one run (`--kits=biome1,file:<folder>`), so both kits share one camera distance per
  prop; the designers' own sheets were framed to their own boxes (L and XL are narrower than today's).
- 2026-12-08, facing: the Bridge group places Pond and Footbridge at yaw 180 (ConfigB01 line 581, Biome01 line 730),
  so the pit-side camera sees their module -Y side (the Pond's designer found it: its lilies faced away). Both get
  their story on -Y and are judged with `out/b01s/asplaced_views.py` (views.py run unchanged with every camera turned
  by --turn degrees; tested on the Pond: the as-placed drop view shows the far side). Every other set prop stands at
  yaw 0 in its groups or carries its story on all sides (lanterns), so no other prop is affected.
- 2026-12-08, fix checks: after a fix round, a blind panel (3 judges) compares the fixed version with the voted one
  (`out/b01s/JUDGE_FIX.md`), so a fix that reads worse than the voted version is caught before it ships.

## Agreements (2026-12-07)
- World chat: swap split as for the hub (props chat: GLBs, import list, templates, name map, generator patch with
  tests; world chat: the gen port behind a per-biome switch, rebuild, checks, edge scan). Scales to 1 in the swap's
  rebuild; it wants the new FlowerPatch footprint. GreatBlossomTree: the lead's pivot and footprint, root on the deck,
  2+ studs under the ceiling (underside +120), the edge scan at the final stops (I +100..+86.3, II +75.3..+43.7,
  III +32.7..+1). No ConfigB01 prop changes planned.
- Max (Q3): remake the hub GLB (trough water, lighter rock, fence, far crowns); one import list with biome 1.
- 2026-12-08, Max (through the master chat): the CliffShrine keeps its hot pink roof ("Hot pink"); the voted
  module (out/b01s/A/judge/b01sA) ships and the soft-pink fix (judge2/b01sAf) is dropped.
- 2026-12-08, facing correction: the entry above ("Every other set prop stands at yaw 0 in its groups ...") was wrong.
  Read from ConfigB01 `groups`: turned placements are Pond, Footbridge, TeaTable, BannerPole (Tea) and StoneLantern at
  180; BambooFence at 160 and 180; SteppingStones at 90 and 180; BoulderStack at 110, 160, 200 and 250 (never 0);
  FlowerPatch at 0 to 200. Yaw 0 only: the five trees, Planter, CliffShrine, BambooClump. What was done: BannerPole
  (batch A, voted) paints its banner through the 1-stud board, so both faces carry the crest (no change); StoneLantern
  (approved) is four-sided; TeaTable's designer built it unchanged under a 180 turn and made an as-placed sheet; the
  BambooFence designer and the BoulderStack/FlowerPatch fix round were told their yaws (story on both faces or from
  every side, an as-placed sheet at --turn=180). Batch C's judging uses as-placed views for Footbridge, TeaTable and
  BambooFence.

## Inspection of the build (criterion 10), 2026-12-09

Codex could not run: the snapshot (96 files plus review/PROOF.md and two scan tools; plan sha256 in
`out/b01v2_checks/inspection/plan_sha256.txt`) was sent, and the turn failed at once with the usage limit ("try again at
Jan 4th, 2027"; `codex_stdout.txt`). As a stand-in, a fresh Claude agent with no part in the build inspected the same
snapshot read-only with the same schema: verdict REVISE, 7 findings (`stand_in_result.json`). It confirmed every
PROOF number it could trace (the logs, the regenerated PropKitData files byte for byte, the name-map sizes, the hero's
envelope, `seal_pockets()` filling exactly the voted version's 1,088 sealed cells). Max has not yet said whether this
stand-in counts for criterion 10.

Each finding checked again by the coordinator before acting (one round):
- F1 (high), the hero against its neighbours: confirmed on the built world's real placements (taken from a copy of the
  world place, so Kit.frame's handedness is not guessed; `overlap.py`, `place.txt`, `overlap.log`). The new hero at the
  lead's frame shares 1,623 half-stud cells with GroveT2 (group 22, angle 213)'s BlossomTreeL at band 50-62, and its
  root wedges clip LipGarden's StoneLantern (6) and BambooGroup's BoulderStack (40). Not fixed: the hero has had its two
  fix rounds, and ConfigB01 is the world chat's. Open in the import list; asked of Max through the master chat.
- F2 (high), the hero's light point: confirmed. PropKitSetup puts the anchor at Studio z = -at[3]; the hero's pit side
  is Studio +Z, so at=[0, 100, 8] landed in solid canopy. Fixed: at=[0, 100, -8] in props_b01 and the ship copy
  (setup data only; the rebuilt GLB is byte-identical, sha256 6521201f...; PropKitData_BlossomValleyV2.luau
  regenerated, `build_r2.log`, `check_glb_r2.log`). The import list's facing line said Studio +Z for voxkit -Y and
  "front -Z faces the pit": both wrong, rewritten (place it at Kit.frame with no turn; +Z faces the pit).
- F3 (medium), Biome01's part names: already in the import list's "Code contracts" table, written after the snapshot
  was taken. Added: the generator patch's tests must fail at import when a contract name is missing. Its note on the
  GiantLantern light was wrong ("out must be over 7"): ConfigB01's out = 6 puts it in air, 1 stud past the glow box
  (checked on the grid); corrected.
- F4 (medium), fix rounds: confirmed. BambooFence had four votes (first design lost 1-2, redesign won 2-1, fix 1 lost
  0-3, fix 2 won 3-0, the coordinator's fix). Counting the redesign as a round, that is three rounds, over the limit of
  two, and it was not logged as a deviation: logged here for Max. Faults left open: FlowerPatch was the odd one out
  of batch B (3/3) and BlossomTreeS of batch T (player, art: a flat table-top crown); each fix 1 lost (B/judge2,
  T/judge2), so the voted versions ship with these faults.
- F5 (low), the hero over terrace 2: confirmed on the grid. A lantern roof at voxkit x -42 reaches band 43.0, a third
  of a stud over terrace 2's floor at ring 96.7; 530 hero cells beyond ring 96 are under band 48. The hero does not
  collide. Not fixed (the hero's rounds are used); open with F1.
- F6 (low), the Cloud row's wording: confirmed against Biome01.floating; reworded in the import list.
- F7 (low), the 8 'inside out' WARNs on GreatBlossomTree_leadBody: judged. Every face of the 21 modules, as built (the
  winding build.py hands to from_pydata), points from a cell of its own colour into air: 8,635 faces, 0 wrong
  (`normals.py`, `normals.log`). The check was seen failing first: every 50th face reversed gave 233 wrong. So all 33
  volume WARNs are the heuristic misreading open shells, not inside-out faces.

2026-12-11, Max (through the master chat): the Claude stand-in counts as criterion 10 ("Accept it"), and biome 1's
import list goes ahead. F1/F5: "Move the three": the voted hero stays, the world chat moves GroveT2 (213), the
LipGarden StoneLantern (182) and the BambooGroup BoulderStack (210) and deals with the lantern over terrace 2's lip.
The props chat sent it the clash numbers and the smallest clearing moves (`out/b01v2_checks/inspection/clear.py`,
`clear2.py`).
2026-12-11, the world chat applied it in ConfigB01 as placement turns, so no group changes shape: `{ "LipGarden", 181,
70, 1 }`, `{ "GroveT2", 223, 98, 2 }`, `{ "BambooGroup", 213, 92, 1 }` (backup
`art/world/versions/ConfigB01_pre_move3_2026-12-11.luau`). It rebuilt biome 1 in the world place: all checks pass,
0 prop overlaps, edges clear. These are the turns `clear.py`/`clear2.py` measured clear of the new hero with a 1-stud
gap (each whole group turned about the pit axis, all members); check_groups is unaffected (it measures within groups).
The guard on terrace 2's lip under the hero's left lantern lands with the hero swap (the world chat's).
