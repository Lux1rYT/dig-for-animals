"""Dig for Animals: builds the props of one module on their own, paints them, checks them and renders a sheet.

  blender -b --factory-startup --python preview_props.py -- <out_dir> <module> [prop ...] [--no-bake] [--views a,b]

<module> is a props file in this folder (props_common, props_upgrade ...) with a PROPS dict {name: (function, kwargs)}.
Writes <out_dir>/<module>_sheet.png (every prop from two sides: the sheets' isometric view and the front),
<out_dir>/<prop>_<view>.png, and <out_dir>/<module>_report.txt (triangles and the gate's verdict per prop).
"""
import importlib
import os
import sys
import time

import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import brickkit as BK  # noqa: E402
import kit_config as C  # noqa: E402
from brickkit import K, lf  # noqa: E402

argv = sys.argv[sys.argv.index("--") + 1:]
OUT, MODULE = os.path.abspath(argv[0]), argv[1]  # absolute: Blender resolves relative image and render paths against its own folder
FLAGS = {a for a in argv[2:] if a.startswith("--")}
VIEWS = argv[argv.index("--views") + 1].split(",") if "--views" in argv else ["iso_front", "front"]
ONLY = [a for a in argv[2:] if not a.startswith("--") and a not in (",".join(VIEWS),)]
CELL = (480, 400)


def main():
    t0 = time.time()
    os.makedirs(OUT, exist_ok=True)
    mod = importlib.import_module(MODULE)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    lf.setup_scene()
    sc, cam = BK.setup_render()
    ground = BK.ground_plane(sc.collection)
    ground.hide_render = True
    bake_mat = BK.make_bake_material()
    outline_mat = BK.flat_material("KitOutline", C.OUTLINE["colour"])
    paths, lines = [], []
    for name, (fn, kwargs) in mod.PROPS.items():
        if ONLY and name not in ONLY:
            continue
        p = BK.Piece(name)
        with p.at(BK.scale(C.BRICK)):
            fn(p, **kwargs)
        coll = bpy.data.collections.new(name)
        sc.collection.children.link(coll)
        objs = p.objects(coll)
        bodies, counts, verdict = [], {}, "pass"
        for cls, ob in objs.items():
            counts[cls] = BK.tris(ob)
            if cls == "Outline":
                ob.data.materials.append(outline_mat)
            elif cls.startswith("Mark"):
                pass
            elif K.kind_of(cls) == "glow":
                ob.data.materials.append(BK.flat_material("Glow" + name + cls, p.glow.get(cls, C.PALETTE["glow_orange"]), glow=2.5))
            else:
                bodies.append(ob)
        for ob in bodies:
            ok, fails, report = lf.gate(ob, "medium")
            if not ok:
                verdict = "FAIL " + "; ".join(fails)
            if "--no-bake" in FLAGS:
                m = bpy.data.materials.new("Paint")
                nt = BK._nodes(m)
                bsdf = BK._find(nt, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
                attr = nt.nodes.new("ShaderNodeAttribute")
                attr.attribute_name = "paint"
                nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
                ob.data.materials.append(m)
            else:
                BK.unwrap(ob)
                BK.bake(ob, os.path.join(OUT, "tex", ob.name + ".png"), bake_mat, bodies + [ground], 512)
        shown = [o for c, o in objs.items() if not c.startswith("Mark")]
        dims = [max((o.matrix_world @ __import__("mathutils").Vector(c))[i] for o in shown for c in o.bound_box) - min((o.matrix_world @ __import__("mathutils").Vector(c))[i] for o in shown for c in o.bound_box) for i in range(3)]
        for view in VIEWS:
            paths.append(BK.shoot(sc, cam, shown, os.path.join(OUT, f"{name}_{view}.png"), view, CELL, margin=1.25))
        body_tris = sum(v for k, v in counts.items() if k not in ("Outline", "MarkO", "MarkF"))
        lines.append(f"{name:18s} body {body_tris:5d}  outline {counts.get('Outline', 0):5d}  size (Roblox studs) {dims[0]:.2f} x {dims[1]:.2f} x {dims[2]:.2f}  gate {verdict}")
        print("[prop] " + lines[-1])
    BK.contact_sheet(paths, os.path.join(OUT, MODULE + "_sheet.png"), columns=len(VIEWS) * 2, cell=CELL)
    with open(os.path.join(OUT, MODULE + "_report.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"[prop] {len(lines)} props in {time.time() - t0:.1f} s; sheet: {os.path.join(OUT, MODULE + '_sheet.png')}")


main()
