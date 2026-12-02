# Leaderboard kit survey v001

A builder's cheat sheet of the brick kit, for leaderboard boards (top money, top playtime, top diggers) built with
`build_landmark.py`. Files read only, 2026-12-01; no Studio or Blender tools used.

Tags: [BK] brickkit.py, [KC] kit_config.py, [PL] pipeline.py, [BL] build_landmark.py, [LR] landmark_ring.py,
[SP] stall_parts.py, [CG] check_glb.py, [MSD] make_studio_data.py, [MIN] make_import_notes.py,
[SS] studio/StandSetup.luau, [SK] tools/blender/shovel_kit.py, [WC] gen/WorldConfig.luau, [HB] gen/HubBuild.luau.
"computed" = my arithmetic from the code; "guess" = my judgment.

## (a) Units and the Piece API

- 1 Blender unit = 1 Roblox stud. Front is -Y, up is +Z, the origin is the footprint's middle on the ground [README.md].
- `U = C.BRICK = 2/3` Roblox studs per brick stud [KC]. In brick studs: `STALL`, every prop's own arguments, the stud
  grid. In Roblox studs: sockets, boxes, outline width, `SLOT`, most of `REBIRTH` [KC, SP label_board()].
- Methods build in the frame of the open `p.at()` blocks. Wrap brick-stud work in `with p.at(scale(U)):` [SP, LR].

```
Piece(name, outline=True)        # p.boxes, p.sockets, p.glow, p.meta
at(mat) / no_outline()           # contexts: move what is built inside / no outline inside
box(c, size, colour, cls="Props", bevel=None, mat=None, hull=True, hull_w=None)   # c = middle; bevel 0.03
brick(lo, size, colour, cls="Frame", studs=True, decals="sides", grain=None, bevel=None, hull=True,
      skip=None, stud_colour=None, edge=True, hull_w=None, hide=(), stud_faces=("+z",))
      # lo = min corner; bevel 0.06; decals "sides"|"all"|"none"|{"+x",...}; hide = faces against a neighbour
tube(pts, radii, colour, cls="Props", n=8, closed=False, squash=(1,1), caps=True, mat=None, hull=True, hull_w=None, hull_n=None)
ring(c, R, r, colour, cls="Props", axis="Y", n=6, m=12, arc=None, squash=(1,1), mat=None, sx=1.0, hull=True, hull_w=None)
plate(outline, t, colour, cls="Props", bevel=0.03, y=0.0, fn=None, mat=None, hull=True, hull_w=None)  # (x, z); t along Y
flat(outline, t, colour, cls="Props", z=0.0, bevel=0.03, hull=True, hull_w=None)                    # (x, y); t along Z
ball(c, r, colour, cls="Props", u=10, v=6, mat=None, hull=True, hull_w=None)
crystal(base, tip, r, cols, cls="Props", sides=6, shoulder=0.7, base_r=0.55, flat=1.0, back=0.0, hull=True, hull_w=None)
cyl(base, top, r, colour, cls="Props", n=10, r2=None, hull=True, hull_w=None)
lathe(profile, colour, cls="Props", n=10, centre=(0, 0), hull=True, hull_w=None)  # profile [(radius, z)]
mound(c, size, colour, cls="Props", n=8, seed=0, lump=0.14, hull=True, hull_w=None, profile=...)  # base at c
leaf(at, along, up, length, width, colour, cls="Props", thick=0.1)                # no outline
hull_box(c, size, mat=None, width=None); hull_tube(pts, radii, n=6, width=None, squash=(1,1))  # outline only
stud_map(faces, cls, origin=(0, 0), painted=True, grain=None, facing=0.9, look="+z", unit=1.0)
objects(collection, smooth_deg=None)   # {class: object} plus Outline, MarkO, MarkF
```

Helpers [BK, SK]: `col(name, shade=None)` gives "#hex" or "#hex~SHADE" (LIGHT, SIDE, DARK, DEEP) from a `PALETTE`
name or "#hex"; `shaded(expr, shade)` swaps the shade. `placement(x=0.0, y=0.0, z=0.0, yaw=0.0, size=1.0, tilt=0.0,
roll=0.0)` = move @ rotZ(yaw) @ rotX(tilt) @ rotY(roll) @ scale(size); a brick-stud prop needs `size=U * k`
[stands.py]. Also `scale(sx, sy=None, sz=None)`, `rot(axis, deg)` (axis "X", "Y", "Z" or a vector), `move(x, y, z)`.
`hull_w` defaults to 0.07 studs, 0.045 for thin parts [KC]. `_star` and `_sector` return (x, z) outlines for `plate` [LR].

## (b) Reusable props

Most are `name(p, cls="Props", ...)`, in brick studs, base on z = 0, facing -Y [props_common.py]. Width x depth x
height at the default arguments (computed, rough):

- props_common: crate_x 3.5x3.5x3.3; crate_slat 4.7x3.2x2.7; bone 1.5 long; dirt_pile 5.4x3.2x1.8; grass 1x1x1.7;
  vine (winds up a post); lantern 1.5x1.5x3.2 (glass GlowYellow); pickaxe 3.9x0.6x5.4; shovel 1.6x0.5x7.4.
- props_signs: sign_board 12x0.6x3.6 with a plain 10.9x2.5 face, returns (top, face middle, back middle, face size);
  emblem_base 5.2x1.8x0.6; emblem_anvil about 7x2.3x4; emblem_coin (gold, paw on both faces) 4.1x1.3x4.25;
  emblem_coin_turned; coin_stack 1.7x1.7x1.1; panel_emblem (flat anvil 5.2x2.45 or paw 2.7x2.4, wall facing +Y).
- props_dig: wheelbarrow 4.2x8x5.7; ribcage 4x1.3x1.9; skull 1.5x2x1.2; gem_egg (pink, teal) 0.8x0.8x0.5; wall
  reliefs fossil_paw 1.4, fossil_bone 1.4, plaque 2.5x0.25x2.0; loose_brick 1x2x1.
- props_workshop: anvil 4.4x1.5x2.1; forge 3.6x3x3.7 (GlowOrange, GlowYellow); hammer 2.6x1.25x0.8; vise 4.1x1.5x2.5;
  vise_table 4.7x2.6x4; vise_on_table 5x2.6x6.5; gear 1.5 across; gears 3x2x2.2; toolbox 3.7x1.5x2.2; tool_rack 3.8x0.6x2.7.
- props_yard and props_animals add a brazier, bucket, crystals, plush animals, a hay bale and boxes.

No hourglass, clock, trophy, medal, podium or crown prop exists (grep). The generated Leaderboards stall's trophies
are greybox parts [WC stationDress].

## (c) Module protocol and what each stage needs

Module [BL, LR]: `NAME` (collection, `<NAME>.glb`, meshes `<NAME>_<Class>`); `build(p)`, which may return
`{"states": {name: [classes shown]}, "notes": ...}`; optional `BUDGET = {class: (gate class, target, ceiling),
"total": n}` over `C.BUDGET`; optional `DEFAULT_STATE`. Run:
`blender -b --factory-startup --python build_landmark.py -- <out_dir> <module> [--no-bake] [--size N] [--state NAME]`.

`build(p)` supplies body classes, `Glow*` classes with `p.glow[cls] = "#hex"`, `p.boxes` (name, centre, size) and
`p.sockets`. The pipeline adds `Outline`, `MarkO`, `MarkF` (2 studs in front), a 1024 texture per body class, the
gate, renders, the GLB and `landmark.json` [BK, PL, BL, KC].

Gate [PL check, LihFolk lihfolk_bpy.gate]: closed shells, consistent normals, no n-gons, one material, one UV map in
0-1, no self-intersecting shell, no overlapping coplanar faces, triangles under the ceiling. Budgets [KC]: Frame and
Roof ("building", 6000, 10000); Counter ("medium", 2000, 4000); Props ("hero", 10000, 20000); each Glow mesh ("small",
600, 1500); other classes "hero" [PL]. The ring: Ring 3000/4000, Base 2000/4000, total 6000; 4,368 exported [LR,
out/game/landmark.json].

check_glb [CG]: marks 2 ± 0.01 apart, at the origin; per mesh at most 20,000 triangles, no colour attributes, one UV
map in 0-1, one material, no emission link; a texture on every mesh but Glow and Outline; reach at most 7.75 every way,
outline counted; nothing on the 8 x 5 pads (13 in front, 11 behind); top plus lift at most 20.75. It writes the lift
(`max(0, 0.02 - lowest)`) and the verdict to `glb_check.json`.

make_studio_data [MSD]: reads `stands.json` and one `landmark.json` in `<out_dir>`. It refuses a model unmeasured,
changed since, failed, or measured with another `ground_clearance`. It writes `studio/StandData.luau`: meshes,
boxes, sockets, sizes (keys ending in "Size"), lights, tint 0.85, neonValue 0.8, lift, rootSize, marks, signPixels 40,
states; promptReach 14 only with a `Prompt` socket.

make_import_notes [MIN]: the same manifests; rewrites `IMPORT.md`. Add `"<NAME>": 1` to `HUB_USES`, or the
unique-mesh count skips the model.

StandSetup [SS]: finds MeshParts by exact name and asserts the marks. Body: Color 0.85 grey. Glow: Neon, no shadow,
value x0.8. Outline: single-sided, no shadow. Marks: invisible. No mesh collides. A 0.2-stud `Root` part holds one
Attachment per socket, position only. `Light_<letters>_<n>` sockets get a PointLight for lantern, forge or brazier; a
module adds them by hand. Boxes become invisible `Collide_<name>` parts. `template()` drops the marks and sets
attributes: each size (Vector3), `SignPixels`, `PromptReach`, `Lift`, `Tris`, `Kit`, `Biome`; `GlowClass` on each glow
part; `State` "count0" when that state exists. `makeTemplates` reads `StandKit.Imported.<NAME>`.

Hub: the round hub has a `Leaderboards` station ("Top Diggers Board", icon "TOP"), 7th in `Config.Stations`, so
Station7 (computed) [WC]. A swap needs a `Hub.stands.kinds.Leaderboards` entry, an `Attendant` socket or `npcAt`,
and `SignFace` plus `SignBack` or an `iconSocket` [HB standStall].

## (d) Traps

1. `build_landmark.py` always writes `landmark.json` and `landmark.blend`. Into `out/game`, the boards overwrite the
   ring's manifest. From another folder, the data scripts rewrite `StandData.luau` and `IMPORT.md` with that folder
   alone (computed). Fix the naming first (guess).
2. The default module `landmark_rebirth` does not exist; always name the module [BL].
3. Without `BUDGET["total"]` nothing caps the whole model: `C.BUDGET` calls it `stand_total`, which only
   build_stands.py reads [BL, KC].
4. Every model must fit the slot: 16 x 16 less a 0.25 margin, so 15.5 x 15.5 (computed), and 20.75 high once
   lifted. Otherwise both checks fail and make_studio_data refuses it [PL, CG, MSD]. The height limit keeps the
   Dig Tower's map in sight of the plots [KC SLOT].
5. Class prefixes `Glow`, `Clear`, `Gem`, `Mark`, `Outline`, `Float` are special [SK kind_of]; only body classes get
   baked [PL]. A `Gems` class ships untextured and fails; a `Marker` class turns invisible (computed).
6. No underscores in `NAME` or class names: check_glb reads the class after the last underscore, so `Glow_Gold`
   fails as untextured (computed) [CG].
7. `p.at()` moves vertices only; write sockets and boxes in Roblox studs by hand [BK, SP]. Sockets carry no turn and
   boxes are axis-aligned [SS], so angled boards need another way to say where they face (guess).
8. Painted studs need whole-number face sizes of at least 1 in the build frame [BK brick()]. Outside
   `p.at(scale(U))` they come out 1.5 times the stands' (computed). `box`, `plate` and `tube` stay plain unless
   `stud_map` runs.
9. `brick` takes the min corner; `box` takes the middle [BK].
10. The outline costs: 3,168 of Upgrade's 15,653 triangles [out/game/stands.json]. Give small parts `hull=False` and
    each prop one `hull_box` or `hull_tube` [props_common.py]. props_workshop.py says a `hull_box` outline vanishes
    once a prop turns past a quarter turn, and uses `_hull_block` instead (not tested here).
11. Without `p.glow[cls]`, StandSetup never sets the part's Color [PL, MSD, SS]. One colour per glow mesh: gold,
    silver and bronze need three classes.
12. `showClasses` only toggles glow meshes, and `template()` only applies `count0` [SS].
13. OUT is made absolute; a relative one lost the GLBs' textures [BL]. `brickkit.py` loads lihfolk_bpy from an
    absolute plugin path pinned to version 2.5.0 [BK line 27]. `--no-bake` writes no GLB [BL].
14. Failures are only printed; nothing exits non-zero [BL].
15. Hard-coded lists: `HUB_USES`; `order`, `station` and `iconAnchorSocket` in studio/StandTestArea.luau; `PLACE` in
    build_hub_scene.py.
16. make_import_notes takes the first model with a `Prompt` socket for the ring [MIN]; give the boards none (guess).

## (e) Text boards

- No text is modelled. A board is a dark outlined box with a plain parchment face in front (0.06 thick,
  `hull=False`, `parchment` "#EFE3C4") [SP label_board(), LR plaque(), KC].
- Socket `<Board>` sits on the face's front surface, at its middle (computed). `<Board>Size` is (width, 0, height).
  Both are in Roblox studs [SP, LR].
- make_studio_data moves keys ending in "Size" to `sizes`. StandSetup makes the rest Attachments on `Root`, and
  `template()` writes each size as a Vector3 attribute [MSD, SS].
- The hub's `standStall` walks `Hub.stands.boards` (carrier, socket, size attribute, "Front" or "Back", station
  field). For each socket found it adds an invisible carrier just off the face, and `Art.sign` writes the station's
  text at `SignPixels` 40 [HB, WC]. Words are never baked, so one mesh serves every station [vault note *Dig for
  Animals - Stands and Rebirth Landmark (Blender kit)*].
- Names in use: `SignFace`, `SignBack`, `SignSize` (roof board); `PanelWord`, `PanelWordSize` (pit plate);
  `LabelPlate`, `LabelPlateSize` (path plate) [WC].
- For the leaderboards (guess): `BoardMoney`, `BoardPlaytime`, `BoardDiggers`, each with its `...Size`.
  `Hub.stands.boards` writes only fixed station text, so the live rows need their own script, fed by server data
  only (task rule).
- Sizing: 40 pixels per stud gives a W x H face 40W x 40H pixels (computed). The council asked for letters twice
  the first boards' 0.75 studs; short words then read from about 60 studs [IMPORT.md]. Ten rows on a 6-stud face
  get 0.5 studs each (computed): close-up reading only (guess).
- The bake shades parchment too. Faces toward +Y bake mostly in the cel shadow, and overhangs cut light through the
  sky term (computed from `BAKE`, `sky_dark` 0.70) [KC, BK]. Face the boards to -Y, out from under roofs (guess).
