# The brick kit: stands, landmarks and the hub scene

Blender models for the Dig for Animals hub, built by script from Max's concept sheets
(`art/refs/world/13_upgrade-stand-concept_2026-11-30.webp`, `14_sell-stand-concept_2026-11-30.webp`).
Everything here is made headless with Blender 5.2; nothing is drawn by hand, so every number can be changed and
the models rebuilt in a few minutes.

## What is where

| File | What it is |
|---|---|
| `kit_config.py` | Every tunable number and colour: stud size, outline, the painted look, the stall's measures, stand colours, budgets |
| `brickkit.py` | The kit: `Piece` (stud bricks, shells, outline), the painted-texture bake, review renders, export |
| `pipeline.py` | What every model goes through: materials, bake, gate, renders, export with its look check |
| `stall_parts.py` | The stall both stands share: wall and counter, posts, beams, shelves, the tiered striped awning, and (game stands, `"pit_counter"` and `"back_panel"` in the look) a second counter under the shelves facing the pit and a plank panel behind the shelves, its framed pit face carrying the emblem and a parchment plate for the station's word (sockets `PanelWord`, `PanelWordSize`); with `"label_board"`, a name board on the awning's front flap for the 3-8 word label (sockets `LabelPlate`, `LabelPlateSize`) |
| `props_*.py` | The props: `common`, `workshop`, `yard`, `animals`, `dig`, and `signs` (sign board, emblems, coin stack) |
| `stand_layouts.py` | Which prop stands where on each stand |
| `stands.py` | Dresses a stand from its layout |
| `build_stands.py` | Builds, paints, checks, renders and exports the stands |
| `preview_props.py` | Builds the props of one file on their own and renders a sheet |
| `landmark_ring.py`, `landmark_coilstone.py`, `build_landmark.py` | The rebirth landmark ("The Go-Again Ring") and the option ("The Coilstone") |
| `leaderboard_cup.py` | The leaderboards, "The Dig Cup" (2026-12-01): three boards for top money, top playtime and top diggers in a U for the hub's Leaderboards slot, a cup of studded gold bricks behind; plain parchment faces with sockets `Board<Key>`, `Board<Key>Size`, `Board<Key>Aim` (and `...Title`) for the SurfaceGuis; built by `build_landmark.py` (manifest `leaderboard.json`) |
| `concepts/` | The leaderboard design round: `BRIEF.md`, four block-outs (`lb_p.py` ... `lb_s.py`), their notes, `lb_preview.py` (mock rows on a face, for review renders only, never exported), `run_concept.py` (a build plus perspective shots from the game's camera), `lineup.py` (exported GLBs side by side) |
| `check_glb.py` | Re-opens exported GLBs, checks what Roblox will get, and writes `glb_check.json` beside them (reach, how far the model dips below its origin and so its lift, its height once lifted, the pads, its FAIL lines) |
| `make_studio_data.py`, `make_import_notes.py` | Write `studio/StandData.luau` and `IMPORT.md` from the manifests and `glb_check.json`; they refuse a model that `check_glb.py` has not measured, measured on another file or another `ground_clearance`, or failed |
| `merge_colours.py` | Moves colours the props files declare into `kit_config.PALETTE` |
| `studio/StandSetup.luau` | Sets an imported model up in Studio (run on the three imports and play-tested, 2026-12-01). `makeTemplates` turns the filed imports into the hub's store, `ServerStorage.StandKit.Templates` (marks removed, the numbers the hub needs as attributes, the ring in its default state), which `gen/HubBuild.luau` clones when `WorldConfig`'s `Hub.stands.use` is on (run on a throwaway hub copy, 2026-12-01) |
| `studio/StandTestArea.luau` | A test area in Studio, far from the world: sets the imports up beside a copy of a generated stall, runs the hub's own audit on them, and walks a character into and round them in a play test (run 2026-12-01; results in `IMPORT.md`) |
| `studio/asset_ids.json` | The uploaded mesh and texture ids of the stands' test import (2026-12-01; a personal upload: replace with the group's after the final import), for rebuilding an import without the GLB |
| `build_hub_scene.py` | The hub as a Blender scene, with the modelled art in its real slots |
| `research/` | The sheets as PNG, colour samples, the build specs written from the sheets, vault lookups |
| `out/` | The results. `game/`: the stands in the group colours and the ring, the files for Studio. `sheet/`: the stands in the sheet colours with the full dressing, for comparing with the sheets. `options/`: the spiral shell. `hub/`: the hub scene and its renders |

## Conventions

- 1 Blender unit = 1 Roblox stud. A model's front is -Y, up is +Z, its origin is the middle of its footprint on
  the ground.
- **One brick stud of a stand is 2/3 of a Roblox stud** (`kit_config.BRICK`). The sheets draw an awning 21 studs
  wide in 7 stripes of 3 and posts of 2 x 2; the hub's stall slot is 16 x 16 x 14 with a 12 x 3.5 x 2 counter.
  At 2/3 the awning is 14 studs wide and the posts 1.33. The stall and the props are built in brick studs and
  scaled once.
- **Studs are painted, not modelled** (`STUD["real"] = False`): rings, tops and small drop shadows are drawn into
  the texture on a whole-number grid. `--real-studs` builds the showpiece version with modelled studs.
- **The outline** is a second, simpler copy of the big forms, pushed out and turned inside out: one extra mesh per
  model (`<Model>_Outline`). It must not cast shadows.
- **The painted texture** of each mesh is baked: flat face colours, a cel shadow from one light (front, left,
  above), contact shadow, the shade under the awning, ink lines in creases.
- A model is a handful of meshes ("classes"): `Frame`, `Roof`, `Counter`, `Props`, `GlowOrange`, `GlowYellow`
  (Neon parts in Roblox, one flat colour each), `Outline`, and two tiny marks `MarkO` (origin) and `MarkF`
  (two studs in front) from which a script reads where the model stands and which way it faces.
- **The hub slot** (`kit_config.SLOT`, copied from `gen/WorldConfig.luau`): 16 studs across, a prompt pad 13 studs
  in front and one 11 studs behind (the generated stalls serve both sides), at most 21 studs high. The slot check
  (`pipeline.slot_check`, run by both builds) and `check_glb.py` keep every model 0.25 studs inside those limits
  with its outline counted, and off both pads; `--plant-faults` proves the check. A modelled stand stands on the
  ground in place of the generated stall; its socket `Attendant` is where the stall's attendant goes (`IMPORT.md`).
- **No two faces in one plane.** Faces of two shells that lie in one plane, face the same way and overlap flicker in
  Roblox (z-fighting), and the gate checks shells one by one. Where a part would end flush with another one's face,
  one of the two stops short or stands proud by `kit_config.COPLANAR` (`nudge`; `stagger` inside thin forms).
  `concepts/coplanar_check.py <a .glb or .blend> [<model>] [--all]` lists such pairs, exactly since 2026-12-02
  (clipped triangles; touching shells kept apart). On the game stands, the ring and the leaderboards it reports
  none that face anywhere but down.
- **The lift.** The outline shell dips a little below a model's origin, and the hub's floating test needs the
  lowest point above the grass. StandSetup stands the geometry `lift` above the model's pivot so the lowest vertex
  clears the ground by `STUDIO["ground_clearance"]`; both checks test the height once lifted.

## Build

```
blender -b --factory-startup --python build_stands.py -- <out_dir>                    # both stands, sheet colours
blender -b --factory-startup --python build_stands.py -- <out_dir> Upgrade --no-bake  # a quick look, seconds
blender -b --factory-startup --python build_stands.py -- <out_dir> --real-studs       # the showpiece version
blender -b --factory-startup --python build_stands.py -- <out_dir> UpgradeHub SellHub # the game builds (group colours, sign, emblem, lighter dressing)
blender -b --factory-startup --python preview_props.py -- <out_dir> props_common      # a sheet of props
blender -b --factory-startup --python build_landmark.py -- <out_dir> landmark_ring    # the rebirth landmark (landmark_coilstone: the option)
blender -b --factory-startup --python build_landmark.py -- <out_dir> leaderboard_cup  # the leaderboards (manifest leaderboard.json)
blender -b --factory-startup --python concepts/run_concept.py -- <abs out_dir> leaderboard_cup  # the same, plus shots from the game's camera
blender -b --factory-startup --python build_hub_scene.py -- <out_dir> --art <game/stands.blend>,<game/landmark.blend>
blender -b --factory-startup --python check_glb.py -- <a.glb> <b.glb> ... > <out_dir>/check_glb.log  # writes glb_check.json
python make_studio_data.py <out_dir>/game && python make_import_notes.py <out_dir>/game         # after check_glb.py
```

## Adding things

- **A prop:** a function `name(p, cls="Props", ...)` in a `props_*.py` file, built in brick studs at the origin,
  listed in `PROPS`; one line in `stand_layouts.py` puts it on a stand. `props_common.py` is the pattern.
- **A stand colour:** one entry in `kit_config.STANDS`.
- **A new stall:** its layout in `stand_layouts.LAYOUT` and its colours in `STANDS`; the frame is shared.
