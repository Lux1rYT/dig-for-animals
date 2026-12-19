# Plot fence levels 2-6: the segment kit (props chat, 2026-12-18)

The pieces the world chat builds the six fence levels from (master's specs of 2026-12-18: level 1 is today's plot
fence; levels 2-6 are new; the same sizes as today's fence; the gate stays as it is on every level, it carries the
owner's sign; post, rail and corner pieces in the stud style). The looks are round 2 of the style sheet
(`out/fences2/fence_levels_v2_sheet.png`). **Max picked them on 2026-12-18: "Round 2 as built".**

Status: built and checked in Blender; not imported, not run in Studio.

## Files

- `out/fences2/kit/FenceLevelsKit.glb`: 20 pieces, 79 meshes, 4,454 triangles, the stud image. `check_glb.py` OK;
  `glb_checks.py --allow-open` 0 FAIL, 24 WARN (pieces that touch only once placed or rest on the ground, and
  colour-change shells, as in the hub kit).
- `studio/PropKitData_FenceLevelsKit.luau`: the setup data for `studio/PropKitSetup.luau` (every part's mesh name,
  colour, studs, collision and place), from `make_studio_data.py`.
- Source: `fences_v2/lv_*.py` (one module per level), `fence_plot.py` (the layout below), `kits.py` kit `fences2kit`.
  Rebuild: `blender -b --factory-startup --python-exit-code 1 --python build.py -- <ABS out/fences2/kit> --kit=fences2kit`,
  then `py -B check_glb.py <out>`, then `py -B make_studio_data.py <out>`.

## Pieces

`Fence<n><Kind>` for n = 2 to 6 (2 Carrot Patch, 3 Fossil Dig, 4 Toadstool Grove, 5 Geode Cave, 6 Golden Dig);
Kind = `Post`, `Corner`, `BayA`, `BayB`. Each piece's origin is the middle of its footprint on the ground; its front
(the side players see from the path) is its LookVector, -Z.

| Piece | Footprint (studs) | Height | Where |
|---|---|---|---|
| Post | 2 x 2 at rail height (feet and caps up to 5 x 5) | 6 to 10.5 | every post place but the four corners |
| Corner | up to 8 x 8 | 9.5 to 13.5 | the four corner post places |
| BayA, BayB | 6 long between the posts' faces, up to 3 deep | 3 to 6.5 | every bay, A and B in turn |

The same sizes as today's where it counts: a post every 8 studs, a bay 6 studs long between two posts, posts 2 wide
where the bays meet them, the gate untouched. The heights and the post caps are bigger on purpose (the look of each
level); nothing reaches into the gate's 12-stud opening or past the gate's rail stubs at +-9.

## Layout of one plot

Each `ServerStorage.PlotFences.Level<n>` model (game code clones the whole model as it is, with `PivotTo(plot.frame)`)
is built in **the plot's own frame**: its pivot on the paddock's ground at its centre, -Z toward the pit (as in
`GameConfig.Plot`; the paddock there is X -30..30, Z -22..22, inside the fence). The fence line is 64 x 48
(`PLOT_WIDTH`, `PLOT_DEPTH`), the same line `gen/PropSwap.fence` uses; its frame (the gate's middle, paddock +Z) is this
one moved by Z + 24 with no turn. In the plot's frame:
- Corners at (X, Z) = (-32, -24), (32, -24), (-32, 24), (32, 24). **All four face the pit (LookVector -Z)**, like the
  gate, so each landmark's face is seen from the path across the plot.
- Back row (Z = 24): posts at X = -24, -16, ..., 24, turned half a turn (LookVector +Z, out of the plot); bays at
  X = -28, -20, ..., 28, the same turn; A at X = -28, B at -20, A at -12, ... (A next to each corner).
- Sides (X = +-32): posts at Z = -16, -8, ..., 16; bays at Z = -20, -12, ..., 20; each facing out of the plot
  (LookVector -X at X = -32, +X at X = 32); A at Z = -20, B at -12, A at -4, ...
- Front (Z = -24, no turn): posts at X = +-24, +-16; bays at X = +-28 (A), +-20 (B), +-12 (A).
- The gate: today's, at (0, -24), untouched; not in the Level model.
- **Every part Anchored** (the client's pop-in moves parts): `PropKitSetup` anchors each part, and its `check` reports
  any part that is not.

Per plot: 21 posts, 4 corners, 14 A bays, 12 B bays. Parts per plot (one per colour of each piece): level 2 239,
3 116, 4 211, 5 255, 6 161 (level 1, today's, 101). Every piece is one mesh per colour, cloned, so the clones batch.

## Collision

`PropKitSetup` gives each part `CanCollide` from the piece's setup (`collide` keys), with `CollisionFidelity` Box,
and marks small colliders `LF_Collide`. The colliding colours were picked so each piece blocks players about where
today's post or rails do: carrots (body), bones, toadstool stems and the log, rock, the gold blade and bars, the
chest. Every other part (leaves, caps, crystals, coins, gems) does not collide. The gate keeps its own unseen boxes.

## Max: the import (about two minutes; only Max imports)

1. Open the place the world chat names for the build (if none: `art/world/props_stud/studio/PropKit_Preview.rbxl`,
   as for the hub kit).
2. File > Import 3D > `art/world/props_stud/out/fences2/kit/FenceLevelsKit.glb`. Creator: the group **SlopLab**.
   Scale 1 stud; Merge meshes off; Use imported pivot on; Anchored on.
3. Expect black-and-dotted meshes before the setup (the stud image as a texture); the setup fixes that.
4. Say "imported". Then `PropKitSetup.run({ root = <the import>, data = require(PropKitData_FenceLevelsKit), kit = "FenceLevelsKit" })` (and the same `data` and `kit` in `check`) makes the
   templates, and `check` must print an empty string (see `IMPORT.md`, section 2).

## New colour keys (the world chat's OK)

16: carrot, carrotShade, soil, bone, boneShade, boneDark, mushRed, mushRedShade, amethyst, amethystLight,
amethystGlow (Neon, only inside the geode), gold, goldShade, ruby, rubyLight, emerald. The toadstool house's window
uses the hub's `lampGlow`.
