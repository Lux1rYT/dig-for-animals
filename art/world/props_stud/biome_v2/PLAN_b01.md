# Plan: better biome props, biome 1 (Blossom Valley): a 3-prop sample

Max, 2026-12-05 evening, after approving the Sudsy Springs sample (fix round 2): "Approve, next biome". The request
behind it (2026-12-05, via /pm): study 3D models and the voxel style, take inspiration from the internet and Roblox
games in the genre, and use claudex-loop to keep making better models. Biome 6 has no config yet (the world chat has
not built it), so the next biome is Blossom Valley (biome 1): the first biome every player falls through. This plan
covers a sample of three props only, then a stop for Max's review. `PLAN.md` (biome 5) stays as approved.

## Goal and acceptance criteria

Three Blossom Valley props, rebuilt by hand with the research rules and the method that worked in biome 5's fix round
2, that read clearly better under the biome's own light than the same props from today's kit (`biome_kits.py` with
`biome_organics.py`, run on today's `ConfigB01.luau`: the baseline).

Done when, all observable:
1. The three props are modules in `biome_v2/props_b01/` (`INDEX = 1`), loaded as kit `b01v2` (`kits.py`), keeping
   the game's kit names, the pivot (bottom middle of the footprint) and a footprint and height no more than 0.5
   studs outside the baseline's box in any direction (smaller is allowed).
2. `py biome_v2/check_groups.py --index=1 --kit=b01v2 --expect=BlossomTreeM,Planter,StoneLantern` prints
   `GROUPS OK`: every ConfigB01 group holding a sample prop is built with its offsets, yaw and scale (neighbours from
   today's kit, scaled where the group scales them), and distances are exact (every cell a scaled, turned prism; no
   snapping). Solid parts (and soft against solid): no overlap and at least min(1 stud, the baseline's own gap) of air
   to each neighbour (rule 16). Soft parts (SETUP `foliage`, the sakura crowns, CanCollide off: "the trees of one grove
   stand in each other's crowns", ConfigB01) may overlap other soft parts only where the baseline's crowns already
   overlap. Every sample prop is placed at scale 1 (rule 15), every expected name is in the kit, and every prop of the
   kit is a baseline kit name standing in at least one group. Found on today's kit: in GroveT2 today's BlossomTreeL
   trunk stands inside BlossomTreeM's crown (the organic crown is wider than the rows' 14); the new tree must clear
   it (ConfigB01: "each grove is spaced so its trunks clear the crowns beside them").
3. `py biome_v2/check_prop.py <abs>/props_b01/<Name>.py --index=1` prints `CHECK OK` for each: budget, tone meshes,
   no floating pieces, every colour in the palette, a NAME that is a baseline kit name, pivot and box, smooth top share at most 15% (rule 6), new colours
   at least 0.10 Oklab from every other biome's accent (rule 8). `py stats.py --kit=b01v2` prints `STATS OK`.
4. `blender -b --factory-startup --python build.py -- <abs>/out/b01v2 --kit=b01v2` prints `BUILD_OK`;
   `py check_glb.py <abs>/out/b01v2` prints `GLB_CHECK OK`.
5. Views for judging (`biome_v2/views.py`) in an approximation of biome 1's game light, from the active preset
   `art/world/gen/BiomeAmbience.luau` BlossomValley (retuned 2026-12-05: Ambient and OutdoorAmbient (214, 194, 196),
   Brightness 1.3, GlobalShadows false; the copy in `props_stud/hubswap/gen/` is a stale 2026-12-02 snapshot with
   0.9 and (236, 216, 202), not used): background = that ambient, sun strength 1.3 from 12 degrees off vertical, no
   shadows, deck capCalm (180, 198, 152), via `views.py --ambient=214,194,196 --sun=1.3 --ground=180,198,152`. It is
   an approximation: no colour grade, haze or bloom; the Studio captures (criterion 7) show the real preset. Views
   gdrop, gyaw, gstop, gthree, gfar100 and gfar165 (far tiles enlarged x3 with a 1:1 inset), plus black silhouettes
   from the pit side (+Y). New and baseline at the same scale.
6. Blind judging, three judges per vote (player, art direction, craft lenses), sheets without labels in a hashed
   order: (a) per prop, a panel of the designers' variants with the baseline as a control; (b) a final A/B of the
   polished winner against the panel winner, with a ship vote; (c) a final vote of each chosen prop against the
   baseline, where at least 2 of 3 judges prefer the new prop. Every verdict saved with its sheet and key.
7. A Studio preview of the three props beside their baseline (EditableMesh, no upload) under the BlossomValley
   preset, with captures; if the Studio window draws no frames (RenderStepped 0), that is recorded as blocked.
8. Codex has reviewed this plan (claudex-loop review) and inspected the built code and views in a fresh session;
   every finding has a recorded disposition in `biome_v2/PLAN_b01-REVIEW-LOG.md`.

## Sample props

Chosen by how often a player sees them and how far today's version is from the rules. All three are placed at scale 1
in every group (BoulderStack, a candidate, is placed at 0.8 in two groups, which rule 15 forbids for studded props:
reported to the world chat, not used for the sample).

**Large - BlossomTreeM, box x -8..7, y -8..8, z 0..17; budget 1,500 tris; 7 tone meshes.** Why: the sakura tree is
the biome's identity (Max named it in his first props request); M stands in 4 groups (Garden, GroveT2, GroveT2Five,
NorthGarden) and is the shape S, L, XL and the lantern tree share. Today (the baseline): not the ConfigB01 rows but
`biome_organics.py`'s hand-drawn sakura (`biome_kits.kit()` replaces the rows with it): a 2 x 10 x 2 trunk, two thin
branches, a lumpy crown of a main clump, four lobes and a top lobe, toned by height (blossomB underside, blossomA,
blossomC, a white-pink blossomTop cap), 470 tris. The research kept this recipe "minus its shared white cap". What the
sample must improve, judged against that baseline: the white cap sits on the crown like frosting (a cupcake read),
the trunk is a short stub under a heavy crown, the crown's outline is one round mass at range, and nothing faces the
pit. Primary: the crown mass. Signature: a crown outline that reads as blossom at 165 studs (lobes with clear notches,
tones by height without a separate white cap). Story on +Y: a fork or limb showing under the crown, and 2-4 fallen
petal bits at the foot. Keep: crowns soft (Foliage), the trunk solid and at
least 2 x 2 studs, crown layer faces on odd heights (M and XL step on odd heights, S and L on even, so two crowns of a
grove never share a face plane and flicker; ConfigB01 kit comment).

**Middle - Planter, box 8 x 8 x 7.5; budget 900 tris; 6 tone meshes.** Why: hard stone and a soft shrub in one prop
(rules 14 and 16 together); in TeaGarden (twice) and NorthGarden, on the lawns the drop camera looks down on. Today: two
stacked square boxes, a flat moss slab and a crossed-slab shrub, 92 tris. Primary: the stone planter. Signature: the
blossom shrub as lobes that spill over the pit-side rim. Story on +Y: a few blossoms dropped on the rim or the deck.

**Small - StoneLantern, box 4 x 4 x 8; budget 600 tris; 6 tone meshes.** Why: the most repeated prop of the biome (9
groups, beside the pond, the bridge, the tea table, the shrine and the bamboo); 92 tris of stacked boxes today.
Primary: base, post and light box. Signature: the roof (a stepped roof wider than the light box, with lifted corners
as studs allow). Story: the lit opening faces the pit (+Y). The post may stay under 2 studs if it reads as part of
the set (as the biome 5 stool legs: 1.5); Neon stays on the light only.

## Approach

1. Tooling (done before the samples, proven not to change biome 5): a per-biome helper (config file, baseline kit,
   game light), `b05.py` loading modules for any index, `b01.py` and kit `b01v2`, `check_prop.py --index=1` (the
   pink-band exclusion only for biome 5; the accent distances from the other biomes' accents), `check_groups.py
   --index=1` (each member placed with its configured scale, scale 1 enforced only for the sample props), `views.py
   --ambient --sun`, and `biome_organics.py` tolerating the lead keys the world chat removed today (so the baseline
   builds again).
2. This plan reviewed by Codex (read-only), up to 3 rounds; warranted findings applied.
3. Per prop, two independent designers (a common brief: the rules below, the baseline's views, the game light, the
   biome's look and palette) each build a module in `biome_v2/scratch/` and render it. Blind panel (criterion 6a),
   Borda tally. A polisher improves the winner, grafting the runner-up's best ideas. Blind final A/B (6b).
4. The chosen props go into `props_b01/`; the checks above run; the overview sheet (today vs new, game light).
5. The final vote against the baseline (6c).
6. Codex inspects in a fresh session (a worktree at the base commit holding only this work's files); warranted
   findings fixed; at most 2 inspection rounds (one after fixes).
7. Studio preview and captures (criterion 7), then stop for Max.

## Key decisions and trade-offs

- New files and tooling only: `biome_v2/props_b01/`, `biome_v2/b01.py`, the per-biome helper, the generalised
  checkers and views, a `b01v2` entry in `kits.py`, and the `biome_organics.py` key tolerance. The hub kit, the biome
  1-5 kits already imported, their GLBs, templates and asset ids are untouched.
- Names, pivots and sizes stay the world chat's, so a later swap is a clone. Colours start from ConfigB01 `colors`;
  new tones are new keys in a module's COLOURS, never edits to ConfigB01. New keys need the world chat's OK.
- Carried over from biome 5, approved by Max 2026-12-05: round forms may use half-stud circles (rule 7 relaxed);
  props are judged under the biome's own light; the baseline sits in every panel as a control; a final vote against
  the baseline; ship votes reported as the honest read; a three-way tie in a final means the judges split on taste:
  pick by the player lens, record it, flag it for Max.
- Same pipeline rules as every kit: half-stud grid, one mesh per colour, one shared stud overlay, studs only on faces
  whole studs both ways, Neon smooth.
- The tree family: only M is built now. S, L, XL and the lantern tree follow later from the same shape function (as
  BathStool follows BathStoolViolet), each with its own box and step parity.

## Non-goals

No imports, uploads or swaps into any place's world; no edits to `gen/`; no published-place changes; no hub or biome
5 changes; the other 17 biome-1 props and the Great Blossom Tree not started; biomes 2-4 and 6-10 not started.
Found during recon and reported to Max, not fixed here: the biome-1 templates imported on 2026-12-02 are out of date
with today's ConfigB01 (CliffShrine and BambooClump are new, PagodaLantern and MillLantern are gone, the lead lost its
twig lanterns).

## Rules

The research note's 21 rules apply (`D:\roblox obs\roblox\Projects\Dig for Animals\Dig for Animals - Biome Prop
Research.md`; copied in `PLAN.md`, section "Rules"), with these biome-1 values and changes:
- Rule 2: the pit side is voxkit +Y; story details and the lit lantern opening face +Y.
- Rule 5: parts, gaps and bands at least 1 stud; parts that must read alone at least 2 (exceptions recorded).
- Rule 7: half-stud circles allowed (approved for biome 5).
- Rule 8: up to 3 tones per material, shadows toward violet, lit steps toward yellow; new keys at least 0.10 Oklab
  from every other biome's accent. Pink is biome 1's own hue, so biome 5's pink-band exclusion does not apply.
- Rule 9: pale keys (blossomTop, paper, stoneLight, cloud, wall, foam) get no lighter tone; no new key lighter than
  blossomTop. BlossomValley's bloom starts at 1.05 with Brightness 1.3, so pale tops already glow softly: no new
  glowing parts beyond the lantern's glowNeon light.
- Rule 10: tone-mesh caps as listed per prop; Neon under 5% of the drop view except the lantern's light.
- Rule 11: an anchor colour along 25% or more of the drop-view outline, at least 0.15 Oklab L from the deck (capCalm).
- Rule 14: soft masses (crowns, the shrub) as 3-5 overlapping lobes about 1.0 / 0.6 / 0.3, toned by height.
- Rule 19 (the cut rule): no holes or thin parts above z 1.6, except the tree trunk (a solid post of at least 2 x 2,
  the tree's identity, as today) and the lantern's open light box (inside the prop's own roof line).
- Rules 13 (water) and 12's water clauses do not apply to this sample.

## Verification

- `py biome_v2/check_prop.py <abs>/biome_v2/props_b01/<Name>.py --index=1` -> `CHECK OK` per prop.
- `py biome_v2/check_groups.py --index=1 --kit=b01v2 --expect=BlossomTreeM,Planter,StoneLantern` -> `GROUPS OK`.
- `py stats.py --kit=b01v2` -> `STATS OK`; baseline `py stats.py --kit=biome1` -> `STATS OK`.
- Blender build -> `BUILD_OK`; `py check_glb.py <abs>/out/b01v2` -> `GLB_CHECK OK`.
- Biome 5 regression after the tooling change: the four `CHECK OK` lines, `GROUPS OK (7 pairs)`,
  `STATS OK 2644 tris in 4 props`, unchanged.
- Visual: the game-light views and sheets in `out/b01r1/`, every blind verdict and key, the final votes against the
  baseline, the Studio captures (or the recorded block).

## Risks

- The renders lack the preset's colour grade (Saturation 0.22, Contrast 0.14) and pink haze, so they look less
  saturated than the game; only the Studio captures show the real grade.
- The Studio window may still draw no frames (it stopped twice today).
- Taste: judges from one model family share a taste; Max decides.
- ConfigB01 changes under us (the world chat edited it today); the sample follows today's rows.
