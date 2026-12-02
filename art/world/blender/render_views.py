"""Renders the Blender world from the fixed CP2 shots (art/world/shots.json), to compare with the Studio captures.

  blender -b <DigForAnimals_World.blend> --factory-startup --python render_views.py -- <out_dir> <shot file> [<shot file> ...]
  blender -b <DigForAnimals_World.blend> --factory-startup --python render_views.py -- <out_dir> --extra

Each shot uses its camera and look-at point from shots.json, Roblox's vertical field of view of 70 degrees, the
light of its ambience preset (the sun direction, brightness, shadows on or off and the ambient colour read from Studio
into export/world.json) and, like the Studio shot, the test dig floor at the shot's height (export/floors.json; render
only, never saved). --extra renders the stands in their slots from a few new angles. Writes <out_dir>/<file>.png.
The file is not changed (nothing is saved).
Status: run 2026-12-01 (Blender 5.2, Eevee at 128 samples: 19 CP2 views and the stands in renders/v006).
"""
import json
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_world_blend as B  # noqa: E402

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(argv[0])
NAMES = argv[1:]
WORLD_DIR = os.path.normpath(os.path.join(HERE, ".."))
os.makedirs(OUT, exist_ok=True)

with open(os.path.join(WORLD_DIR, "shots.json"), encoding="utf-8") as f:
    SHOTS = {s["file"]: s for s in json.load(f)["cp2"]["shots"]}
with open(os.path.join(HERE, "export", "world.json"), encoding="utf-8") as f:
    WORLD = json.load(f)
with open(os.path.join(HERE, "export", "floors.json"), encoding="utf-8") as f:
    FLOORS = {fl["y"]: fl for fl in json.load(f)["floors"]}

scene = bpy.context.scene
cam = scene.camera
sun = bpy.data.objects.get("Sun")
render_coll = bpy.data.collections.new("Render only (not saved)")
scene.collection.children.link(render_coll)
floor_objects = {}


def floor(y):
    """The test dig floor of a shot, built once per height with the builder's own mesh code."""
    if y in floor_objects:
        return floor_objects[y]
    part = FLOORS.get(y)
    if part is None:
        return None
    builder = B.MeshBuilder()
    for t in part.get("tex", []):
        B.tile_image(t["id"])
    builder.add_part(part, B.C @ B.rb(part["f"]))
    ob = bpy.data.objects.new(f"TestFloor {y}", builder.build(f"TestFloor {y}"))
    render_coll.objects.link(ob)
    floor_objects[y] = ob
    return ob


def light_for(ambience):
    pre = (WORLD.get("presets") or {}).get(ambience) or WORLD.get("lightingSaved") or {}
    s_b = (B.C.to_3x3() @ Vector(pre.get("sunDirection", (0, 1, 0)))).normalized()
    sun.rotation_euler = s_b.to_track_quat("Z", "Y").to_euler()
    sun.data.energy = 1.6 * pre.get("brightness", 2.0)
    sun.data.use_shadow = bool(pre.get("globalShadows", True))
    amb = pre.get("ambient", (0.5, 0.5, 0.5))
    out_amb = pre.get("outdoorAmbient", (0.5, 0.5, 0.5))
    fill = tuple(max(a, b) for a, b in zip(amb, out_amb)) if not pre.get("globalShadows", True) else out_amb
    nt = scene.world.node_tree
    backgrounds = [n for n in nt.nodes if n.bl_idname == "ShaderNodeBackground"]
    # the builder made two: the sky the camera sees (first) and the ambient fill (second). Underground the presets
    # carry the walls with ambient light (no shadows), so the fill is stronger there (tuned by eye on these renders).
    if len(backgrounds) >= 2:
        backgrounds[1].inputs["Color"].default_value = (*B.lin(fill), 1.0)
        backgrounds[1].inputs["Strength"].default_value = 1.0 if pre.get("globalShadows", True) else 1.3


ICON_RIM_PX = 3.0  # the icon's UIStroke, in pixels
BILLBOARD_HOSTS = {bb["path"]: bb["at"] for bb in WORLD.get("billboards", []) if bb.get("at")}


def icons_for(p_b, forward):
    """Hide the stall icons Studio would not draw from this camera, and keep their white rim 3 pixels wide.
    Studio hides a BillboardGui when the part it hangs on lies deeper than MaxDistance along the camera's view
    direction. Checked against the Studio captures (2026-12-01): it fits every icon in them where the candidate rules
    differ (the four stall views, the b01 raised views, the partly dug view), and the straight distance from the camera,
    the depth of the icon itself and the distance from a point 40 studs ahead each fail some of them."""
    per_px = 2 * math.tan(math.radians(35)) / scene.render.resolution_y
    for piv in [o for o in bpy.data.objects if "rbx_max_distance" in o.keys()]:
        md = piv["rbx_max_distance"]
        if "rbx_adornee" in piv.keys():
            host = Vector(piv["rbx_adornee"])
        else:  # a file built before 2026-12-01's rebuild
            host = B.to_blender(B.rb(BILLBOARD_HOSTS[piv["rbx_path"]])).to_translation()
        hide = md > 0 and (host - p_b).dot(forward) > md
        depth = max((piv.location - p_b).dot(forward), 0.1)
        rim = ICON_RIM_PX * per_px * depth
        for ch in piv.children:
            ch.hide_render = hide
            if ch.get("icon_part") == "rim":
                w0, h0 = ch["card_w"] + 2 * ch["rim0"], ch["card_h"] + 2 * ch["rim0"]
                ch.scale = ((ch["card_w"] + 2 * rim) / w0, (ch["card_h"] + 2 * rim) / h0, 1.0)


def shoot(name, camera_rel, look_rel, ambience, floor_y):
    B.put_camera(cam, None, camera_rel, look_rel)
    p_b = B.C.to_3x3() @ Vector(camera_rel)
    icons_for(p_b, (B.C.to_3x3() @ Vector(look_rel) - p_b).normalized())
    light_for(ambience)
    for y, ob in floor_objects.items():
        ob.hide_render = True
    if floor_y is not None:
        ob = floor(floor_y)
        if ob:
            ob.hide_render = False
    scene.render.filepath = os.path.join(OUT, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("[render]", name, flush=True)


scene.render.engine = "BLENDER_EEVEE"
if hasattr(scene, "eevee"):
    # enough samples and shadow rays that soft shadow edges come out smooth, not speckled
    scene.eevee.taa_render_samples = 128
    if hasattr(scene.eevee, "shadow_ray_count"):
        scene.eevee.shadow_ray_count = 3
        scene.eevee.shadow_step_count = 12
scene.render.resolution_x, scene.render.resolution_y = 1358, 753
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = "Standard"
scene.render.image_settings.file_format = "PNG"

if NAMES and NAMES[0] == "--extra":
    # the stands from the ring path, at a person's eye height and from a little above
    for inst in [o for o in bpy.data.objects if o.get("kit_model")]:
        m = inst.matrix_world
        front = (m.to_3x3() @ Vector((0, -1, 0))).normalized()  # the stand's front (its counter) in Blender
        base = m.translation
        sid = inst.get("rbx_slot", inst.name).rsplit("/", 1)[-1]
        # from the ring path (the front) and from the pit's rim (the back: the pit counter and the word plate)
        for suffix, eye, look in (("", base + front * 26 + Vector((0, 0, 9)), base + Vector((0, 0, 8))),
                                  ("_pit", base - front * 20 + Vector((0, 0, 7)), base + Vector((0, 0, 6)))):
            cam_r = B.CI.to_3x3() @ eye
            look_r = B.CI.to_3x3() @ look
            shoot(f"BL_stand_{sid}{suffix}", tuple(cam_r), tuple(look_r), "Surface", -4)
else:
    for name in NAMES:
        s = SHOTS.get(name)
        if not s:
            print("[render] no such shot:", name, flush=True)
            continue
        shoot("BL_" + name, s["camera"], s["look"], s.get("ambience", "Surface"), s.get("testFloorTop"))
