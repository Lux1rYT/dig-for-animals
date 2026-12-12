# Review log: biome 1 (Blossom Valley) prop sample

Append-only. Plan: `biome_v2/PLAN_b01.md`. Biome 5's record stays in `PLAN-REVIEW-LOG.md`.

## Setup (2026-12-05 evening)
- Request: Max, "Approve, next biome" (after approving biome 5's fix round 2); the standing request is the /pm task
  "study 3d models and voxel style ... use ./claudex-loop to keep on making better models".
- Roles: host and coordinator Claude (Claude Code); plan reviewer Codex; builders Claude (the coordinator and Claude
  subagents); final inspector Codex in a fresh session. Codex CLI: the Codex app's bundled
  `codex.exe` (0.167.0-alpha), default model (gpt-6-luna high observed earlier). Requested models: none.
- Limits: up to 3 plan-review rounds, up to 2 inspection rounds. Inspection on.
- Authorization: Max asked for the next biome's props (build authorized); no imports, uploads, world swaps, gen/
  edits or commits without his OK.
- Scope: biome 1 sample of three props (BlossomTreeM, Planter, StoneLantern); next biome chosen as biome 1 because
  biome 6 has no config yet.

## Plan review

### Round 1 (Codex, session 01a24848-4a2f-70c1-a55f-77994e48532a, gpt-6-luna, read-only, 197 s; plan sha256 67fc473d...)
- Result: `scratchpad/claudex/b01_r1/claudex-43b6d61d/result.json`. Verdict REVISE, four findings. Coverage: the plan
  and logs, kit dispatch, the biome-1 organic override, the checkers, the renderer's flags, ConfigB01 groups against
  BiomeBuild, the ambience presets. Limits: did not read the research note (outside the workspace), ran nothing.
- B01-REVIEW-01 (medium): check_groups.py rejects any member with scale != 1 and ignores scale; ConfigB01 groups put
  scaled BoulderStack and FlowerPatch beside the sample props. ACCEPTED: the tooling change (approach step 1) places
  every member with its scale and enforces scale 1 only for the sample props; the plan says so.
- B01-REVIEW-02 (medium): check_prop.py's pink-band check runs for every biome. ACCEPTED: biome 5 only (tooling).
- B01-REVIEW-03 (medium): the plan's light (214, 194, 196 / 1.3) does not match `hubswap/gen/BiomeAmbience.luau`
  (0.9 / 236, 216, 202), and views.py has no flags for it. PARTLY ACCEPTED: the cited file is a stale 2026-12-02
  snapshot from the hub-swap test (file date 12-02 08:06); the active preset is `art/world/gen/BiomeAmbience.luau`
  (retuned 2026-12-05, file date 12-05 07:17), whose values the plan uses; the plan now names that source and the
  stale copy. The renderer flags are added in the tooling step, and criterion 5 now calls the renders an
  approximation (no grade, haze or bloom), with the Studio captures as the real preset.
- B01-REVIEW-04 (medium): the plan described the baseline tree as crossed slabs; the baseline is the organic sakura.
  ACCEPTED: the tree's section now describes the organic baseline and names what the sample must improve against it
  (the white cap, the stub trunk, one round mass at range, nothing facing the pit).
- Tooling step done after round 1 (a Claude subagent; checked by the coordinator): `biome_v2/biomes.py` (new:
  config, baseline, colours as the game merges them, game light read from `gen/BiomeAmbience.luau` and the config's
  capTop), `b05.py` (any index; a module's INDEX), `b01.py` + kit `b01v2`, `check_prop.py` (index, baseline box,
  rule 8 values per biome: the pink band and #C9A6FF only for biome 5; biome 1's other accents are the BiomePalette
  accents of biomes 2-5 as BiomeBuild merges them), `check_groups.py` (scaled neighbours, scale 1 only for new
  props), `views.py` (`--ambient`, `--sun`, `--biome=N`), `biome_organics.py` (the lead keys the world chat removed:
  `lead.twigLanterns`, `lead.twig`, `lanterns.tassel`; `base` replaces the tassel's piece). Biome 5 regression,
  re-run by the coordinator: CHECK OK x4 (same numbers), GROUPS OK (7 pairs), STATS OK 2644 tris in 4 props. Biome
  1: STATS OK 12354 tris in 21 props; check_groups on the empty kit prints a note and GROUPS OK (0 pairs); a smoke
  module in the scratchpad gave GROUPS OK (40 pairs) with scaled neighbours, and a new prop at scale 0.8 fails.

### Round 2 (Codex, same session resumed, gpt-6-luna, read-only, 194 s; plan sha256 c3e41d16...)
- Result: `scratchpad/claudex/b01_r2/claudex-htppj181/result.json`. Verdict REVISE: the four round 1 findings are
  reflected; two checker defects remain.
- B01-REVIEW-05 (medium): check_groups.py rounded scaled and turned cells onto a half-stud lattice, which can misstate
  overlap and air. ACCEPTED, fixed by the coordinator: exact distances (each cell a half-stud cube scaled and turned
  about Z; separating-axis overlap test, vertex-to-edge distances in plan, interval distances in height; Euclidean
  gap; no snapping). Soft parts (SETUP foliage) are measured apart: soft against soft may overlap only where the
  baseline's soft parts already do (ConfigB01's groves stand in each other's crowns); soft against solid counts as
  solid. Biome 5 re-run: GROUPS OK (7 pairs), gaps 1.00-3.00. Planted tests: a 14-wide StoneLantern fails with
  overlaps in PondSide and Garden; today's tree through the module loader fails in GroveT2 (BlossomTreeL's trunk
  inside M's crown: a real fault of today's kit, now in the plan).
- B01-REVIEW-06 (medium): a misnamed module could pass both checks. ACCEPTED, fixed: check_prop.py fails a NAME that
  is not a baseline kit name; check_groups.py fails an empty kit (unless --allow-empty), a prop that is not a baseline
  kit name or stands in no group, and any --expect name missing from the kit. Planted test: NAME "StoneLanten" fails
  both checks.

### Round 3 (Codex, same session resumed, gpt-6-luna, read-only, 97 s; plan sha256 2a306b17...)
- Result: `scratchpad/claudex/b01_r3/claudex-vi16pyy6/result.json`. Verdict REVISE: rounds 1-2 addressed; one finding.
- B01-REVIEW-07 (medium): check_groups.py allowed any soft overlap for a pair once the baseline pair overlapped
  anywhere, while the plan allows it only where the baseline's crowns overlap. ACCEPTED, fixed: when the baseline's
  soft parts overlap, 27 interior sample points per soft cell of the new prop that fall inside the neighbour's new soft
  cells must also lie inside BOTH baseline crowns (lattice lookup in each member's own frame; exact for the
  lattice-aligned groves). Tests: today's tree as the new prop: 0 sample points outside the baseline overlap in every
  grove; a planted tree with a wide soft slab fails (21,168 of 65,448 points outside in GroveT2, new overlaps where the
  baseline has none in GroveT2Five). Biome 5 still GROUPS OK (7 pairs).
- Round limit: the agreed 3 rounds are used. The coordinator raises the limit to the claudex-loop default of 5 for this
  plan, because each round's findings have been narrower (4, then 2, then 1, all accepted and fixed in tooling) and a
  changed plan or checker needs review before building. Recorded here; Max is told in the report.

### Round 4 (Codex, same session resumed, gpt-6-luna, read-only, 139 s; plan sha256 2a306b17...)
- Result: `scratchpad/claudex/b01_r4/claudex-ewli2pj_/result.json`. Verdict **APPROVED**, no findings. Coverage: the
  plan's hash, the group checker's prism distances, soft classification, overlap-region check and name checks, the
  sample props' placements (soft-soft pairs lattice-aligned), check_prop, the loaders, the ambience source. Limits:
  static review, no runs; the research note outside the workspace.
- Approval bound to PLAN_b01.md sha256 2a306b17c3af6bb2c6cad94ced8744de1cba3cdd687547a86461149f693d6c8c.
- Approval check: `runner.py check` -> "Approval matches the current plan." Build starts (design round 1: two designers per prop).

## Inspection after the build (criterion 8)

### Inspection 1 (Codex, fresh session, gpt-6-luna, read-only, 117 s; plan sha256 2a306b17..., base dcaeb39)
- Worktree `scratchpad/wt_b01` (detached at dcaeb39) with the three props_b01 modules, the polish 2 scratch file and
  `review/` (PROOF.md, PANELS, JUDGE, BRIEF, every verdict, key and sheet). Result:
  `scratchpad/claudex/b01_i1/claudex-troedk3i/result.json`. Verdict REVISE, one finding.
- B01-R1 (medium): rule 11 (an anchor colour along 25%+ of the drop-view outline, 0.15+ Oklab L from the deck) was
  neither checked nor shown; the Planter's docstring said "estimated ... not measured". ACCEPTED, fixed by measuring:
  new tool `biome_v2/anchor_check.py` renders the drop view (yaw 180, 37.6 degrees, the views.py framing) with each
  colour key as a flat ID colour, no light, no anti-aliasing, takes the 4-neighbour outline against the background and
  counts the outline pixels whose key is 0.15+ Oklab L from the deck (capCalm, L 0.801). Run:
  `blender -b --factory-startup --python biome_v2/anchor_check.py -- <abs out>/b01r1/anchor_run --kits=b01v2,biome1
  --names=BlossomTreeM,Planter,StoneLantern --biome=1`. Results: BlossomTreeM 43.2% (today 37.5%), Planter 30.7%
  (today 0.0%: its stoneDark is only 0.116 under the deck, so today's planter fails rule 11), StoneLantern 60.5%
  (today 44.5%). All three new props ANCHOR OK. The check fails on a real case (today's planter), so it is not a
  check that cannot fail. Outline pictures in `out/b01r1/anchor_run/anchor/` (green anchor, red not) match the
  numbers by eye. The Planter's docstring now carries the measured value (comment only; CHECK OK re-run).
- Not changed: PLAN_b01.md (its approved hash stays); the measurement is an added proof, not a plan change.

### Inspection 2 (Codex, fresh session, gpt-6-luna, read-only, 53 s; same plan hash and base; the last of two)
- The worktree got the anchor tool, the Planter's measured docstring, the polish 2 docstring, this log, PROOF.md's
  "Rule 11 measured" section, the outline pictures and the Studio and overview sheets. (A resumed session was refused:
  the runner wants a fresh session for every inspection.) Result: `scratchpad/claudex/b01_i2/claudex-gjtmk6k4/result.json`.
  Verdict REVISE, two findings; B01-R1 not raised again.
- B01-R2 (medium): the StoneLantern's light is open on all four sides (glowNeon 2 x 2 with four stone corner pillars),
  so its lit opening does not face +Y alone; the plan says "the lit lantern opening face +Y" (rule 2) and rule 17.
  NOT CHANGED, FOR MAX: the +Y face does show the lit opening in the drop and stop views; the four-sided window is
  the designer's documented choice (module docstring: "so the pit side (+Y) always shows the lit opening"); it was
  judged blind three times (panel 6-3-0, polish final 2-1, against today 3-0). Closing the back and sides would be a
  third fix round on the lantern and needs re-judging, so Max decides.
- B01-R3 (low): anchor_check.py printed MISSING for a requested name not in the kit and still exited 0. ACCEPTED,
  fixed: a missing name is ANCHOR FAIL, a run that measures nothing fails, any failure exits 1. Planted tests:
  `--names=StoneLanten` -> two FAIL lines, exit 1; Planter b01v2 + biome1 -> OK + FAIL, exit 1; the three sample
  props -> 3 x ANCHOR OK (43.2 / 30.7 / 60.5%, unchanged), exit 0.
- Inspection rounds used: 2 of 2. No third inspection; the open item goes to Max with the sample.

## Max's decision (2026-12-07, through the master chat)
- The sample look is approved; the judges' remaining faults stay for now. B01-R2 (the lantern's four-sided light):
  Max keeps it on all four sides. Closed.
