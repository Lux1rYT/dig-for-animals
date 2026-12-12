"""Dig for Animals: do the floating pieces of a long-shovel pack stay clear of their shovel while they circle?

  blender -b --factory-startup --python-exit-code 1 --python art/shovels_long/check_orbit.py -- <out dir> [--selftest]

In the game (ShovelController) every mesh with the Float attribute turns round the handle's axis (ArtConfig
floatSpin) and bobs up and down by floatBob (0.08 studs). This re-opens <out dir>/<pack>.glb, finds each shovel's axis
from shovels.json (the pack lays the shovels out in a row, SPACING apart, in build order), turns every Float mesh
round it in 10-degree steps at the top and the bottom of its bob, and tests it against every other mesh of the same
shovel (Body, Glow, Gem, Outline ...) with a BVH overlap test. One FAIL line per floating mesh that touches anything
at any step; exit code 1 if there is one.
--selftest plants a fault (the first floating mesh pulled in to a tenth of its distance from the axis, onto the pole)
and expects the check to catch it.
"""
import json
import math
import os
import sys

import bpy
from mathutils import Matrix
from mathutils.bvhtree import BVHTree

BOB = 0.08  # ArtConfig.Shovels floatBob
STEP = 10  # degrees

args = sys.argv[sys.argv.index("--") + 1:]
out = args[0]
selftest = "--selftest" in args
data = json.load(open(os.path.join(out, "shovels.json"), encoding="utf-8"))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(out, data["pack"] + ".glb"))
meshes = {ob.name: ob for ob in bpy.data.objects if ob.type == "MESH"}
order, spacing = data["order"], data["spacing"]


def tree(ob, extra=Matrix.Identity(4)):
    m = extra @ ob.matrix_world
    verts = [m @ v.co for v in ob.data.vertices]
    return BVHTree.FromPolygons(verts, [tuple(p.vertices) for p in ob.data.polygons])


fails, checked = [], 0
planted = False
for n, sid in enumerate(order):
    s = next((x for x in data["shovels"] if x["id"] == sid), None)
    if s is None:  # the first set's shovel, built for scale only, is not in the pack
        continue
    axis_x = (n - (len(order) - 1) / 2) * spacing
    floats = [meshes[m["name"]] for m in s["meshes"] if m["float"] and m["name"] in meshes]
    others = [meshes[m["name"]] for m in s["meshes"] if not m["float"] and m["kind"] != "mark" and m["name"] in meshes]
    if not floats:
        continue
    fixed = [(ob.name, tree(ob)) for ob in others]
    for fl in floats:
        shift = Matrix.Identity(4)
        if selftest and not planted:  # the fault: every floating piece pulled in to a tenth of its distance from the axis
            shift = Matrix.Translation((axis_x, 0, 0)) @ Matrix.Diagonal((0.1, 0.1, 1.0, 1.0)) @ Matrix.Translation((-axis_x, 0, 0))
            planted = fl.name
        hits = {}
        for deg in range(0, 360, STEP):
            for bob in (-BOB, BOB):
                turn = Matrix.Translation((axis_x, 0, bob)) @ Matrix.Rotation(math.radians(deg), 4, "Z") @ Matrix.Translation((-axis_x, 0, 0)) @ shift
                moving = tree(fl, turn)
                for name, t in fixed:
                    if moving.overlap(t):
                        hits.setdefault(name, set()).add(deg)
        checked += 1
        if hits:
            fails.append(f"{fl.name}: touches " + ", ".join(f"{k} at {len(v)} of {360 // STEP} angles" for k, v in sorted(hits.items())))

print(f"[orbit] floating meshes checked: {checked}")
for line in fails:
    print("  FAIL " + line)
if selftest:
    caught = any(line.startswith(planted + ":") for line in fails) if planted else False
    print(f"[orbit] selftest: planted fault on {planted} {'caught' if caught else 'NOT caught'}")
    sys.exit(0 if caught else 1)
print(f"[orbit] problems: {len(fails)}")
sys.exit(1 if fails else 0)
