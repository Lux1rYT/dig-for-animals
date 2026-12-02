"""Dig for Animals: opens an exported GLB again and reports what Roblox will get.

  blender -b --factory-startup --python check_glb.py -- <file.glb> [more.glb ...]

Per mesh: triangles, size, UV maps and whether they lie in 0 to 1, colour attributes (there must be none: Roblox
multiplies vertex colours into the part), the material's texture and its size, and any emission left on a textured
material (the importer may read it as a glow map).
Per file: where the two marks are (the origin and the front), the size of the whole model, the file's size, how far
it reaches below its origin (the outline shell dips under the ground plane; StandSetup lifts the model by it).
Prints FAIL lines for what must not ship, and writes what it measured to glb_check.json beside the files, which
make_studio_data.py reads.
"""
import io
import json
import os
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_config as C  # noqa: E402

FILES = sys.argv[sys.argv.index("--") + 1:]
LIMIT_TRIS = 20000  # Roblox's limit per mesh


def check(path, measured):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)
    fails, total = [], 0
    lo, hi = Vector((1e9, 1e9, 1e9)), Vector((-1e9, -1e9, -1e9))
    marks, points = {}, []
    model, lowest_z, lowest_mesh = None, 1e9, "-"
    print(f"[glb] {os.path.basename(path)}: {os.path.getsize(path) / 1e6:.2f} MB")
    for ob in sorted(bpy.data.objects, key=lambda o: o.name):
        if ob.type != "MESH":
            continue
        me = ob.data
        tris = sum(len(p.vertices) - 2 for p in me.polygons)
        pts = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
        centre = sum(pts, Vector()) / 8
        if "_Mark" in ob.name:
            model, kind = ob.name.rsplit("_", 1)
            marks[kind] = centre
            continue
        total += tris
        world = [ob.matrix_world @ v.co for v in me.vertices]
        points += world  # the outline shell counts: players see it
        z = min((q.z for q in world), default=1e9)
        if z < lowest_z:
            lowest_z, lowest_mesh = z, ob.name
        for q in pts:
            for i in range(3):
                lo[i], hi[i] = min(lo[i], q[i]), max(hi[i], q[i])
        b = bmesh.new()
        b.from_mesh(me)
        uv = b.loops.layers.uv.active
        outside = sum(1 for f in b.faces for l in f.loops if not (-1e-4 <= l[uv].uv.x <= 1.0001 and -1e-4 <= l[uv].uv.y <= 1.0001)) if uv else 0
        b.free()
        tex, emission = "-", False
        for m in me.materials:
            if not m or not m.node_tree:
                continue
            for n in m.node_tree.nodes:
                if n.type == "TEX_IMAGE" and n.image:
                    tex = f"{n.image.size[0]}x{n.image.size[1]}"
                if n.type == "BSDF_PRINCIPLED" and tex != "-" and (n.inputs["Emission Color"].links or n.inputs["Emission Strength"].default_value > 0):
                    emission = bool(n.inputs["Emission Color"].links)
        line = (f"  {ob.name:26s} tris {tris:6d}  size {ob.dimensions.x:6.2f} x {ob.dimensions.y:6.2f} x {ob.dimensions.z:6.2f}  uv maps {len(me.uv_layers)}"
                f"  colour attrs {len(me.color_attributes)}  materials {len([m for m in me.materials if m])}  texture {tex}")
        print(line)
        if tris > LIMIT_TRIS:
            fails.append(f"{ob.name}: {tris} triangles > {LIMIT_TRIS}")
        if len(me.color_attributes):
            fails.append(f"{ob.name}: {len(me.color_attributes)} colour attribute(s) in the file")
        if len(me.uv_layers) > 1:
            fails.append(f"{ob.name}: more than one UV map")
        if outside:
            fails.append(f"{ob.name}: {outside} UV corners outside 0 to 1")
        if len([m for m in me.materials if m]) > 1:
            fails.append(f"{ob.name}: more than one material")
        if emission:
            fails.append(f"{ob.name}: its textured material still has an emission link")
        cls = ob.name.rsplit("_", 1)[-1]
        if tex == "-" and cls != "Outline" and not cls.startswith("Glow"):  # a painted mesh must carry its texture
            fails.append(f"{ob.name}: a painted mesh without its texture (the GLB exporter found no image data)")
    size = hi - lo
    print(f"  whole model: {total} triangles, {size.x:.2f} wide x {size.y:.2f} deep x {size.z:.2f} high (Blender axes after import)")
    if "MarkO" in marks and "MarkF" in marks:
        o, f = marks["MarkO"], marks["MarkF"]
        d = f - o
        print(f"  marks: origin ({o.x:.2f}, {o.y:.2f}, {o.z:.2f}), front direction ({d.x:.2f}, {d.y:.2f}, {d.z:.2f}), {d.length:.2f} studs apart")
        M = C.MARKS
        if abs(d.length - M["front"]) > M["tolerance"] or o.length > M["tolerance"]:
            fails.append(f"the marks are not at the origin and {M['front']:g} studs in front of it")
        # measured along the model's own front (from the marks), so the importer's axes do not matter
        fwd = Vector((d.x, d.y, 0.0)).normalized()
        side = Vector((-fwd.y, fwd.x, 0.0))
        ahead = [(q - o).dot(fwd) for q in points]
        across = [abs((q - o).dot(side)) for q in points]
        print(f"  reach from the origin: {max(ahead):.2f} to the front, {-min(ahead):.2f} to the back, {max(across):.2f} to the sides (outline counted)")
        S = C.SLOT
        pad_w, pad_d = S["prompt_pad"]
        pads = {}
        for label, mid in (("path-side", S["prompt_out"]), ("pit-side", -S["prompt_out_pit"])):
            on = sum(1 for a, s in zip(ahead, across) if s < pad_w / 2 and abs(a - mid) < pad_d / 2)
            pads[label] = on
            print(f"  {label} prompt pad ({pad_w:g} x {pad_d:g}, middle {abs(mid):g} studs {'in front' if mid > 0 else 'behind'}): {on} vertices on it")
            if on:
                fails.append(f"{on} vertices stand on the {label} prompt pad")
        # the generator's attendant spot (SLOT npc): the model's own vertices in that square, up to a person's height
        # (the collision boxes alone miss meshes without one, such as the ring's button post)
        npc_x, npc_ahead = S["npc"][0], -S["npc"][1]
        h = S["npc_size"] / 2
        # side is fwd turned +90 degrees about z: for the kit's front (-y) it is +x, the kit's x axis
        in_spot = [q for q, a in zip(points, ahead) if abs((q - o).dot(side) - npc_x) < h and abs(a - npc_ahead) < h and q.z - o.z < S["npc_height"]]
        print(f"  the generator's attendant spot ({S['npc_size']:g} x {S['npc_size']:g}, {npc_ahead:g} in front): {len(in_spot)} vertices of the model in it")
        m = S["margin"]
        half_width = C.SLOT_HALF_WIDTH.get(model, S["half_width"])  # a model Max allowed wider (the leaderboards)
        if max(ahead) > S["half_depth"] - m or -min(ahead) > S["half_depth"] - m or max(across) > half_width - m:
            fails.append(f"reaches into the last {m:g} studs of its {2 * half_width:g} x {2 * S['half_depth']:g} footprint, or past it")
        below = lowest_z - o.z
        lift = max(0.0, C.STUDIO["ground_clearance"] - below)
        print(f"  lowest point: {abs(below):.3f} studs {'below' if below < 0 else 'above'} the origin ({lowest_mesh}); "
              f"StandSetup lifts the model {lift:.3f} so it stays {C.STUDIO['ground_clearance']:g} above the ground")
        top = max(q.z for q in points) - o.z
        placed = top + lift
        print(f"  height above the origin: {top:.2f}; placed, lifted {lift:.2f}: {placed:.2f} above the ground "
              f"(the hub allows {S['max_height']:g}, less a margin of {m:g})")
        if placed > S["max_height"] - m:
            fails.append(f"stands {placed:.2f} studs high once lifted, the hub allows {S['max_height']:g} less a margin of {m:g}")
        folder = os.path.dirname(os.path.abspath(path))
        measured.setdefault(folder, {})[model] = {
            "file": os.path.basename(path), "bytes": os.path.getsize(path), "mtime": int(os.path.getmtime(path)),
            "size": [round(size.x, 2), round(size.y, 2), round(size.z, 2)], "tris": total,
            "lowest": round(below, 4), "lowest_mesh": lowest_mesh, "lift": round(lift, 4),
            "top": round(top, 4), "placed_top": round(placed, 4),
            "reach": {"front": round(max(ahead), 4), "back": round(-min(ahead), 4), "sides": round(max(across), 4)},
            "pads": pads, "npc_spot_vertices": len(in_spot),
            "fails": list(fails)}  # every FAIL of this file is in by now; make_studio_data.py refuses a model with any
    else:
        fails.append("the marks are missing")
    for line in fails:
        print("  FAIL " + line)
    print(f"  {'OK' if not fails else str(len(fails)) + ' problem(s)'}")
    return fails


all_fails, measured = [], {}
for p in FILES:
    all_fails += check(p, measured)
# one glb_check.json per folder of GLBs, merged with what earlier runs measured there
for folder, models in sorted(measured.items()):
    out = os.path.join(folder, "glb_check.json")
    known = json.load(io.open(out, encoding="utf-8")) if os.path.exists(out) else {}
    known.update(models)
    io.open(out, "w", encoding="utf-8", newline="\n").write(json.dumps(known, indent=1, sort_keys=True) + "\n")
    print(f"[glb] wrote {out}")
print(f"[glb] files {len(FILES)}, problems {len(all_fails)}")
