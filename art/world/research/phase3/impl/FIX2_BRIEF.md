# Phase 3, fix round 2: brief for the fix agents (2026-12-01, evening)

Read this whole brief first, then `IMPL_BRIEF.md` in the same folder (the rules there still hold: file ownership,
code style, `--!strict`, no magic numbers, compile check in Studio, short report).

## What happened

Round 1 built the CP2 fixes on biomes 1-2 and the new biomes 3-4 from specs v002 (`research/phase3/`). All four
built first time, every check passes, first-sight targets were met by numbers. Then 61 pictures
(`art/world/screens/cp3/`) went to five blind picture reviewers, each checked by an adversarial verifier. Their
confirmed findings, with verified fixes, are in
`C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\review_p3_findings.md`
(your biome's section plus the cross-biome XB section). Open the pictures they cite. The reviewers estimate about
1 of 2 on most rubric criteria: far from the 8.5 bar. Fix round 2 must answer every confirmed high and medium finding
of your biome and the XB findings that touch it, and the low ones where cheap.

## Keep what improved (do not undo)

The Great Blossom Tree's real tree shape, the chunky lanterns, the calm finer dig floor, the decluttered ceilings,
places instead of an even rhythm, the Layer Cake Tower, the Glimmer Crown as a chandelier from below, the Ring
Reactor as the bottom-floor focal point, the dark-but-tinted Glow Circuit.

## The lessons this round adds (apply them)

1. **Calm is not pale.** Round 1's value ladder made Blossom Valley dusty mauve and its blossoms paler than its wall.
   The hero must be the most saturated AND a clear value step from what is behind it. Saturation belongs on the hero,
   interactables and rewards; the wall and ceiling are calmer (less saturated) but not grey.
2. **Places need mass.** Halving the story groups left empty terraces and walls. A place is a dense cluster with a big
   readable silhouette; the gaps between places are quiet, not bare. Bigger props, odd-numbered groups, trees that
   tower over the avatar (12-20 studs).
3. **The top floor sees only a strip** (the eye 8.26 studs under the ceiling; at most about 15% of the frame). Every
   one of the four directions (N, E, S, W) needs one big, saturated identity piece in that strip: hung from the
   ceiling 4-16 studs down at rings 64-90, or a hero part that rises into it. Big, not fragments.
4. **Things hanging from the ceiling hang visibly** (a rope, chain, stalk or cable of 1-2 studs), and nothing reads as
   floating.
5. **Each secondary hero must read from across the pit** (130 studs, 3-5 degrees): a body lighter or more saturated
   than the wall, one Neon accent, at least 15% of the frame width in its quadrant's bottom raised view.

## Shared change (owner: fix-shared, in `gen/BiomeBuild.luau` only)

New optional keys a biome config may set (all default to today's behaviour when absent):
- `capTop = "<colour key>"`: the top surface of every terrace cap in this colour (a calmer tone), while a lip strip
  along the cap's pit edge keeps the bright `cap` colour. `capLip = <studs>` (default 2) is the lip's width. The lip
  and the top are separate pieces side by side (no overlap, no z-fighting).
- `capTopTile = { terrace numbers }` (exists already): with `capTop` it tiles the calm top, not the lip.
- `ledgeShade = { height = <studs>, color = "<colour key>" }`: a dark band on each cap's pit face just under the
  cap's front, so every ledge reads as a step with a shaded front.
- `landingColors = { deck = ..., trim = ..., post = ..., rail = ... }` (Color3 values) in a biome config: overrides
  `Config.Shared.landingColors` for that biome's landing deck.
- The landing's railing stands on upright 2-stud posts, not diagonal braces (every biome; a reviewer flagged the
  braces as breaking the right-angle rule).
- The nameplate text fills more of its plate (less padding), so it is bigger on a phone.

## Owners (strict)

- fix-shared: `gen/BiomeBuild.luau`. Nothing else.
- fix-b01: `gen/Biome01.luau`, `gen/ConfigB01.luau` (Blossom Valley's config is a module of its own now).
- fix-b02: `gen/Biome02.luau`, `gen/ConfigB02.luau`.
- fix-b03: `gen/Biome03.luau`, `gen/ConfigB03.luau`.
- fix-b04: `gen/Biome04.luau`, `gen/ConfigB04.luau`.
- Lighting presets live in `gen/BiomeAmbience.luau`, which nobody edits in this round: if your biome's preset must
  change (haze colour and density, ambient, bloom), write the new preset table to
  `research\phase3\impl\fix2_<key>_ambience.luau` and the world session applies it.
- Never edit `WorldConfig.luau`, `Art.luau`, `Kit.luau`, `HubBuild.luau`, `HubTests.luau`, `Shots.luau`,
  `ShotList.luau`, `Dev.luau`, `SharedBuild.luau` or another agent's files.

The biome agents use the shared keys above as specified even if fix-shared's code is not in yet; fix-shared builds
them exactly as specified. Palette rules still hold (pink hues 330-25 degrees at Oklab chroma 0.08 or more belong
to Blossom Valley only; no near-black part colours); a new colour that is not a palette role goes in your
config's `colors`.

## Compile, do not build

Compile every file you change with `loadstring` in Studio as `IMPL_BRIEF.md` says (studio
`25510f89-6ecb-45ec-a835-bc66a06aa8c9`, Edit). Do not build, change the place, save or play: the world session builds,
checks and captures afterwards. Keep the change's budget in sight (biome total under 10,000 instances; it is about
1,900-2,300 now, so there is room for mass).

## Report

The findings you answered (by id) and how; the ones you did not and why; new config keys; your ambience file if any;
anything the world session must do.
