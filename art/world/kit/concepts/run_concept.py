"""Leaderboard concepts: runs build_landmark.py on a concept module in this folder, then renders player-eye shots.

  blender -b --factory-startup --python concepts/run_concept.py -- <abs out_dir> <module> --no-bake

The module (concepts/<module>.py) follows build_landmark.py's protocol (NAME, build(p), BUDGET, ...). After the
pipeline's own renders this adds perspective shots with the game's default camera (70 degree vertical field of view,
16:9, 1280 x 720) on a grass plane: renders/<NAME>_eye_<shot>.png. The camera stands where a third-person camera
stands when a player is on the front prompt pad (13 studs in front of the slot's middle; the camera 12 studs further
out and 8.5 up, as HubTests.mapSight measures it), a close one, one from the ring path at an angle, a far one and one
from the pit side.
"""
import math
import os
import runpy
import sys

import bpy
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.dirname(HERE)
for _p in (HERE, KIT):
    if _p not in sys.path:
        sys.path.insert(0, _p)

runpy.run_path(os.path.join(KIT, "build_landmark.py"), run_name="__main__")

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(argv[0])
MODULE = next(a for a in argv[1:] if not a.startswith("--"))
mod = __import__(MODULE)
sc = bpy.context.scene
model = [o for o in sc.objects if o.type == "MESH" and o.name.startswith(mod.NAME) and "_Mark" not in o.name]
pts = [o.matrix_world @ Vector(c) for o in model for c in o.bound_box]
lo = Vector([min(p[i] for p in pts) for i in range(3)])
hi = Vector([max(p[i] for p in pts) for i in range(3)])
target = Vector((0.0, 0.0, (lo.z + hi.z) * 0.45))
target = Vector(getattr(mod, "EYE_TARGET", target))

# a grass plane and a sky, for these shots only
me = bpy.data.meshes.new("EyeGrass")
s = 220.0
me.from_pydata([(-s, -s, 0), (s, -s, 0), (s, s, 0), (-s, s, 0)], [], [(0, 1, 2, 3)])
grass = bpy.data.objects.new("EyeGrass", me)
sc.collection.objects.link(grass)
gm = bpy.data.materials.new("EyeGrassMat")
gm.use_nodes = True
bs = gm.node_tree.nodes.get("Principled BSDF")
bs.inputs["Base Color"].default_value = (0.12, 0.38, 0.06, 1.0)
bs.inputs["Roughness"].default_value = 1.0
me.materials.append(gm)
bg = sc.world.node_tree.nodes.get("Background")
bg.inputs[0].default_value = (0.42, 0.66, 0.95, 1.0)

cam = sc.camera
cam.data.type = "PERSP"
cam.data.sensor_fit = "VERTICAL"
cam.data.angle = math.radians(70.0)
sc.render.resolution_x, sc.render.resolution_y = 1280, 720
shots = {
    "pad": (0.0, -25.0, 8.5),  # a player on the front pad, the camera 12 behind and 8.5 up
    "close": (0.0, -15.0, 6.5),
    "path45": (-17.0, -22.0, 8.5),
    "far": (0.0, -60.0, 12.0),
    "pit": (6.0, 24.0, 8.5),
}
shots.update(getattr(mod, "EYE_SHOTS", {}))  # a shot is a camera point, or (camera point, the point it looks at)


def shoot(name, at):
    look = target
    if len(at) == 2:
        at, look = at
    cam.location = Vector(at)
    cam.rotation_euler = (Vector(look) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(OUT, "renders", f"{mod.NAME}_eye_{name}.png")
    bpy.ops.render.render(write_still=True)


for name, at in shots.items():
    shoot(name, at)
# the same pad view without the mock text: the model as it ships, before Studio puts its SurfaceGuis on the faces
preview = [o for o in sc.objects if o.name.startswith("Preview")]
if preview:
    for o in preview:
        o.hide_render = True
    shoot("pad_clean", shots["pad"])
    # and once with the suns' shadows off: what is left on a face is in the painted texture, not the render's light
    suns = [o for o in sc.objects if o.type == "LIGHT"]
    keep = {o: o.data.use_shadow for o in suns}
    for o in suns:
        o.data.use_shadow = False
    shoot("pad_clean_noshadow", shots["pad"])
    for o, v in keep.items():
        o.data.use_shadow = v
    for o in preview:
        o.hide_render = False
print(f"[concept] {mod.NAME}: eye shots {', '.join(shots)} in {os.path.join(OUT, 'renders')}")
print(f"[concept] {mod.NAME}: bounds x {lo.x:.2f}..{hi.x:.2f}, y {lo.y:.2f}..{hi.y:.2f}, z {lo.z:.2f}..{hi.z:.2f}")
