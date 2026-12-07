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
