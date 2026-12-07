# Plan: better biome props, phase 1 (research rules + a 3-prop sample from Sudsy Springs)

Max, 2026-12-05 (via /pm, "run it"): "study 3d models and voxel style to create new models for the different biomes,
take inspiration from the internet or other roblox games in this genre, and use claudex-loop to keep on making better
models." This plan covers phase 1 only: the research rules and a sample of three props, then stop for Max's review.

## Goal and acceptance criteria

Three props of biome 5, Sudsy Springs, rebuilt by hand with the research rules, that read clearly better than the
same props converted from the world chat's round rows by today's method (`round_rows.py`, the baseline).

Done when, all observable:
1. The research note exists: `D:\roblox obs\roblox\Projects\Dig for Animals\Dig for Animals - Biome Prop Research.md`,
   with its numbered rules (copied below, section "Rules").
2. Three sample props are built from `biome_v2/b05.py`, registered as kit `b05v2` in `kits.py`, keeping the game's
   kit names (SAMPLE_NAMES below), their pivot (bottom middle of the footprint), and a footprint and height no more than
   0.5 studs outside the rows' box in any direction (smaller is allowed). The box alone does not prove the groups
   still work (a new shape can fill a corner the rows left empty), so also: `py biome_v2/check_groups.py` builds every
   ConfigB05 group that holds a sample prop with its configured offsets and yaw (members without a new model converted
   from their rows) and prints `GROUPS OK`: no shared cell between a new prop and a neighbour, and at least
   min(1 stud, the rows' own gap) of air to each neighbour (rule 16). Run on the rows themselves on 2026-12-05:
   PoolCorner and BucketCorner gaps 1.0-1.5 studs, `GROUPS OK`.
3. `py biome_v2/check_prop.py biome_v2/props_b05/<Name>.py` prints `CHECK OK` for each sample: budget (PoolSmall
   2,000, TowelStack 1,500, BathStoolViolet 900), tone meshes (7, 6, 4), no floating pieces, every colour in the
   palette, pivot and rows box (within 0.5 studs), smooth-for-size share of studded top area at most 15% (rule 6), new
   colours at least 0.10 Oklab from every other biome's accent and #C9A6FF, outside the pink band (rule 8).
   `py stats.py --kit=b05v2` prints `STATS OK`.
4. `blender -b --factory-startup --python build.py -- <ABS>/out/b05v2 --kit=b05v2` prints `BUILD_OK`;
   `py check_glb.py <ABS>/out/b05v2` passes (names, parents, UVs, no vertex colours, the texture's alpha).
5. Views for judging (`biome_v2/views.py`, then `biome_v2/views_sheet.py` for blind A/B sheets), per sample prop, new
   and baseline at the same scale, all from the pit side (voxkit +Y, rule 2) on the deck colour #C2EDDC: drop (37.6
   degrees down), stop (10 down), 3/4, grey, top, black silhouettes at yaw 170/180/190 and 10/37.6/50 degrees plus top,
   and far shots at 100 and 165 studs with the phone's 70-degree field of view, in `out/b05v2/views/`.
6. A blind panel of three judges, shown each prop's new and baseline views in random order without labels, prefers
   the new one for every prop (at least 2 of 3 votes per prop), judged against the rules and readability at play
   distance on a phone.
7. A Studio preview (EditableMesh, no upload, `studio/PropKitPreview.luau`) of the three props next to their baseline
   in a place, under the closest light to the biome's (there is no SudsySprings ambience preset yet; the spec's light
   values or the nearest preset, stated in the report).
8. Codex has reviewed this plan (claudex-loop review) and inspected the built code and views (fresh inspect session);
   every finding has a recorded disposition.

## Approach

1. Research (done by a workflow): six sweeps (web: Roblox genre games; web: voxel and brick craft; vault notes 53 and
   55; vault reference pictures and teardowns; critique of our kits; the biome 5 brief), a synthesis into the note, a
   completeness check and an adversarial check against the approved house style, then revision.
2. This plan reviewed by Codex (read-only), up to 3 rounds; warranted findings applied.
3. Design: for each sample prop, three independent design variants from different angles (story and exaggeration;
   material truth and tone ramps; silhouette-first and few parts), each built as a function in a scratch module and
   rendered; a blind panel ranks the variants and the baseline; the best variant is kept and improved with the
   runners-up's best ideas.
4. Build the winners into `biome_v2/b05.py` (`PROPS`, `PALETTE` in the shape `kits.get` returns), run the checks
   above, render the views.
5. Codex inspects the code and the views (fresh session); warranted findings fixed; at most 3 build-review rounds
   in total, then report what is left.
6. Studio preview, captures, then stop for Max.

## Key decisions and trade-offs

- New files only (`biome_v2/`, `round_rows.py`, a `b05v2` entry in `kits.py`). The hub kit, the biome 1-4 kits,
  their GLBs, templates and asset ids are untouched: nothing already imported changes.
- Names, pivots and sizes stay the world chat's, so a later swap is a clone like the hub's; colours start from
  `ConfigB05.luau`'s `colors` and `BiomePalette[5]`. New tones a prop needs (a shade, a highlight) are new palette keys
  in `biome_v2/b05.py`, never edits to `ConfigB05.luau` (the world chat owns it).
- Same pipeline rules as every kit: half-stud grid, one mesh per colour, one shared stud overlay, studs only on faces
  that are whole studs both ways, Neon stays smooth.
- Biome 5's rows are "reviewed, not run" and the world chat is on hold, so its kit may still change after Max's review
  of the biome; the sample shows the method, and the full kit waits for the rows to settle.

## Non-goals

No imports, uploads or swaps into any place's world; no edits to `gen/`; no published-place changes; no hub or
biome 1-4 changes; biomes 6-10 not started; no animation.

## Rules

Copied from the research note (section "The rules for the new models"); the note is the source.

Tags: vault 55 = `Refs\55 Modelling Nuance and Readability\`; spec = b05 spec v001; skill = oneshot-model; tune = starting value.

1. Treat biome_kits.py and round_rows.py output as a blockout; dress each prop with at least one non-box feature (step, overhang, taper, cut-out). (why: converted kits read as box stacks) (critique report)
2. Keep the kit name, bottom-middle pivot and rows' box within 0.5 stud; lowest voxel at z = 0. Pit side = Roblox +Z (Kit.frame) = voxkit/Blender +Y; the "front -Y" of b05.py and build.py faces the WALL. (why: plain clone swap; -Y details are never seen) (check_prop.py; `gen\Kit.luau` 49; round_rows.py 13)
3. Before colour, render black silhouettes in prop space from the pit side (views.py yaw 170/180/190) at 10, 37.6 and 50 degrees down plus top-down, 20-45 px tall; cut bumps that do not change them. (why: props are seen within 2-8 degrees of their pit axis) (vault 55; computed)
4. Primary mass 60-70% of the outline, tertiary detail under 10%, one signature feature 1.5x any other; the brief names each. (why: equal parts look planless) (skill; vault 55)
5. B05 kit: parts, gaps, bands and relief at least 1 stud (d/170 at 165 studs = 0.97); features that must read alone (stripes, signature, story details) at least 2 studs; half-stud only for trims, lips, recesses and proud bands. (why: at 100 studs 1 stud is about 3 pt) (vault 55; skill)
6. Stud faces are whole studs both ways; tone rows on studded masses are 1 stud high; fail a prop if over 15% of its top area is smooth for size. (why: patchworks look unfinished) (owner note; tune)
7. Round forms use whole-stud half-widths per row from the axis (Grid.shape, grain 1): d4 [2,1] octagon (cutoff under 5 studs), d6 [3,3,2], d8 [4,4,3,2], d10 [5,5,4,4,2], d12 [6,6,5,5,4,2], d16 [8,8,8,7,7,6,5,3]; monotonic, no single-cell jaggies, checked top-down; balls 2.5 studs or more. (why: even steps make diamonds) (voxkit, computed)
8. Up to 3 tones per material from one integer-RGB table: shadow toward violet, lit toward yellow, 10-15 degrees (violet and lilac lit steps at most 10). B05 new keys: 0.10+ Oklab from #C9A6FF and every other biome accent, hue outside 330-25 at C 0.08+, no near-black, darker than the wall only in small undersides; a lilacShade needs Oklab L -0.20 (the vault recipe lands 0.076 from #C9A6FF). Agree keys with the world chat. (why: borrowed accents blur biomes) (Slynyrd; vault 53; spec 5.2-5.4)
9. Pale keys (softWhite, paleLilac, poolWater, water, cap) get no lighter tone: the base is the lit step, shades go down. Lit tones only on pop, teal, cliff and second, at most luminance 0.82. Shadow on undersides and a 1-stud ground row (0.5 on smooth parts); crevices as colour, no vertex AO. With the preset: tops at most 1.45, foam excepted. (why: softWhite tops render 1.45; bloom starts at 1.5) (`gen\ConfigB05.luau` 64-66; spec v002 5.6)
10. 2-3 hues plus one accent (about 10%); a darker tone is not a new hue. Tone meshes, each a draw call: 6 max on a repeated prop (PoolSmall 7), 9 on a hero; 3 tones on the main mass only, 2 on the second, 1 on accent and Neon. Neon under 5% of the drop view; no patch under 2x2 unless planned; a band's unique props, wall sets and heroes about 60 draw calls max. (why: colours cost draw calls) (skill; web-genre; tune)
11. Reads with the overlay off and in greyscale, 3 value steps. Anchor: a pop, teal, ledgeShade or second part (0.15+ Oklab L from the deck, back3 0.911) along 25%+ of the drop-view silhouette edge; the pale main mass is exempt (softWhite, paleLilac, poolWater are within 0.022 of the deck). Less contrast than a stand-in animal (4 studs, fixed colour, 3.2 studs north of the axis). Hex now, preset render later. (why: animal first, Candy kept) (computed; tune)
12. Transparency 0 or 1 only; water, foam and bubbles solid; bubbles half-sunk; nothing floats. (why: overdraw; bible "Not this") (docs; bible)
13. Water at most 0.5 below the rim top, behind a 1-stud waterline in ledgeShade or second (softWhite vs poolWater: ΔL 0.011). Three water steps: a new poolDeep middle ring (e.g. #AFD9C8, L 0.851, C 0.050, 0.109 from Star Side's accent), poolWater, then water or Neon; smooth. (why: today's water hides; water is lighter than poolWater) (Brick Blogger; computed)
14. Soft masses use 3-5 overlapping lobes about 1.0/0.6/0.3, notched, toned by height like the sakura crowns. (why: one dome reads as a cupcake) (sakura recipe)
15. Variants change silhouette (lean, lobes, ratio, footprint); colour variants use MeshPart.Color; studded props keep group scale 1 and 90-degree yaw steps; no layout reused across biomes. (why: swaps read as copies; scaled studs mismatch) (critique report)
16. Junctions get a collar, flare or wrap, overhangs a bracket; no plinths; 2-4 loose ground bits in the same meshes, inside the rows box (round props: its corners) and 1+ stud from group neighbours. (why: bare joints look like shop models; PoolCorner's neighbours stand 1.0-2.1 studs from the pool) (Nitpicks; `gen\ConfigB05.luau` 285)
17. Mid and large props carry 1-3 clean story details, 2+ studs, on the pit side (+Y): folds, drips, foam, a fizzing bath bomb, wordless labels; no wear or grime. Group stories go to the world chat. (why: today's props tell no story) (BrickNerd; bible)
18. Triangles are an outcome: repeated props 200-2,000, hero up to 10,000, 20,000 per mesh; each prop's ceiling in SETUP['budget']; under 200 means check features (rule 1). Drop grounded bottom faces once quads() can. (why: bottoms are unseen) (project budget; check_prop.py)
19. Cut rule: dirt reaches the deck within ring 128 above +1.6, the shelf (rings 128-144) above +43.7 and the gallery (144-160) above +86.3. There every slice is round or 6+ across: no thin legs, holes or arched handles. Exempt: balls, and parts within 3 studs of an existing cliff face. (why: the dirt slices props at stops) (spec 3.2; spec critique 12)
20. RenderFidelity Automatic, as in the hub (IMPORT.md line 104); Performance only after a 100-165-stud capture shows the outline holds; Precise for true heroes; check MeshStreamingAndImprovedLoDs first (Enabled ignores it). Filler: CastShadow off, CollisionFidelity Box, CanCollide off on decorative bits; heroes: shadows, Hull. (why: phone cost; the hub ran clean on Automatic) (vault Parts Unions and MeshParts)
21. Review at the drop pose, a near-level stop and 100- and 165-stud shots beside hub golden assets, plus a phone check of the overlay at 100+ studs, in order: purpose, silhouette, proportion, value, colour, edges, detail, technical. (why: detail notes before silhouette let faults return) (vault; council)

**Tooling before samples.** Exists: `biome_v2\check_prop.py` (pivot, rows box, floating, palette, budget) and views.py (drop, three, grey, sil). To build: views at yaw 170/180/190 and 10/37.6/50 degrees plus top-down and 100/165-stud shots, three and grey moved from yaw 35 to about 145 or 215, the deck ground (`--ground=194,237,220`); smooth-top share by face direction; a tone-mesh cap and `components()` speck pass; the Oklab and anchor check; a grounded flag in `voxkit.quads()`; a `render` SETUP field in `studio\PropKitSetup.luau`.

## Sample props

Chosen by the research's biome 5 brief (the note, section "Biome 5 sample brief"): PoolSmall (large), TowelStack
(middle), BathStoolViolet (small; BathStool is the same model in paleLilac and follows from it). Each keeps its kit
name and pivot; the budgets and tone-mesh caps below go into its SETUP (`budget`, `meshes`).

**Large - PoolSmall, 16x16x6, 2,000 tris, 7 tone meshes; a repeated prop (rules 18, 20).** Why: biggest footprint, centre of PoolCorner (4 placed); but its rim shows in only 3-6% of level III stops and its dome in 12-15%, whole only once biome 6 adds the pass-through view (biome5 report). Primary: a hollow chunky rim, studded top band. Signature: the dome cluster (d6, d4, d2.5, half-sunk). Story: a 2x2 foamShade paw print on the pit-side foam. Ideas: 1-stud ledgeShade waterline; poolDeep, poolWater, a Neon middle of d4 at most (d6 is 10% of the view); a 1-stud ripple ring; 6-9 lumpy foam blobs, thickest on +Y. Colours: softWhite, ledgeShade, poolDeep, poolWater, glowNeon, cap, foamShade.

**Middle - TowelStack, 8x12x11, 1,500 tris, 6 tone meshes.** Why: soft cloth; the most-seen kit prop. Primary: three squashed rolls, the top one sunk 1-1.5. Signature: a towel tail 1 stud thick down the pit face, attached full length. Story: 2-stud hem stripes on +Y (1-stud hems are trims); spiral ends on both ends. Colours: pop 3 tones, paleLilac 2, softWhite 1.

**Small - BathStoolViolet, 8x8x8, 900 tris, 4 tone meshes.** Why: the most repeated shape (with BathStool, 10 of 22 placed); hard surface in the biome's violet. Primary: a d8 seat with a bullnose edge. Signature: the pedestal pinched to d6, flared at the foot. Ideas: arch recesses 2 wide and 0.5 deep fake four legs; a lit pop seat top; no hole, slot or lid.

## Verification

- `py stats.py --kit=b05v2` -> `STATS OK`, budgets as above.
- `py round_rows.py`-based baseline: `py stats.py --kit=biome5` -> `STATS OK 2904 tris in 8 props` (run 2026-12-05).
- Blender build -> `BUILD_OK`; `py check_glb.py <out>` -> no failures in `glb_check.json`.
- `py biome_v2/check_prop.py <module>` per prop -> `CHECK OK` (box, pivot, budget, meshes, colours, smooth tops).
- `py biome_v2/check_groups.py` -> `GROUPS OK` (no overlap, rule 16's clearance inside every group).
- Visual: the views in `out/b05v2/views/`, the blind panel's votes, the Studio captures.

## Risks

- Taste: a blind panel of models shares one model family's taste; Max's eye decides.
- Biome 5's rows may change; the sample may need small resizing later.
- The Studio preview's light is not the biome's final light.
