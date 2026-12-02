"""Review only: the exported GLBs side by side, as Roblox would get them, to judge them as one family.

  blender -b --factory-startup --python concepts/lineup.py -- <abs out_dir> <a.glb> <b.glb> ...
Writes <out_dir>/lineup_front.png and lineup_iso.png (the kit's lights and views).
"""
import os
import sys

import bpy
from mathutils import Vector

KIT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, KIT)
import brickkit as BK  # noqa: E402
import pipeline  # noqa: E402

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(argv[0])
os.makedirs(OUT, exist_ok=True)
sc, cam, ground, mats = pipeline.scene()
shown, x, GAP = [], 0.0, 3.0
for f in argv[1:]:
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.abspath(f))
    new = [o for o in bpy.data.objects if o not in before]
    bpy.context.view_layer.update()
    xs = [(o.matrix_world @ Vector(c)).x for o in new if o.type == "MESH" for c in o.bound_box]
    lo, hi = min(xs), max(xs)
    for o in new:  # each model's left edge a gap after the last one's right edge (the leaderboards are 22.6 wide)
        if o.parent is None:
            o.location.x += x - lo
        if "_Mark" in o.name:
            o.hide_render = True
    shown += [o for o in new if o.type == "MESH" and "_Mark" not in o.name]
    x += (hi - lo) + GAP
bpy.context.view_layer.update()
BK.shoot(sc, cam, shown, os.path.join(OUT, "lineup_front.png"), "front", (2400, 900))
BK.shoot(sc, cam, shown, os.path.join(OUT, "lineup_iso.png"), "iso_front", (2400, 1300))
print("[lineup] wrote", os.path.join(OUT, "lineup_front.png"), os.path.join(OUT, "lineup_iso.png"))
