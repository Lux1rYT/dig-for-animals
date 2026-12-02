"""Dig for Animals: builds the long-handled shovels, checks them, renders them and packs them for import.

  blender -b --factory-startup --python art/shovels_long/build.py -- <out_dir> <pack name> <designs module> [tier ...]

Same kit, same painted bake and same render set-up as the first set (tools/blender/shovel_kit.py and
build_shovels.py are imported, not copied), so the two sets get the same look. One shovel of the first set is built
beside the new ones for the size comparison; it is left out of the import pack.
Writes <out_dir>/<pack>.glb (1 unit = 1 stud), shovels.json, tex/, renders/, lineup_front.png and lineup_back.png.
"""
import json
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
argv = sys.argv[sys.argv.index("--") + 1:]
OUT, PACK, MODULE = argv[0], argv[1], argv[2]
ONLY = {int(a) for a in argv[3:] if a.isdigit()}
# build_shovels reads its own arguments (out dir, refs dir) when it is imported: hand it ours.
sys.argv = sys.argv[:sys.argv.index("--") + 1] + [OUT, os.path.join(ROOT, "art", "refs", "shovels")]
sys.path[:0] = [HERE, os.path.join(ROOT, "tools", "blender")]
import build_shovels as B  # noqa: E402
import lihfolk_bpy as lf  # noqa: E402  (on the path through build_shovels)
import long_parts as P  # noqa: E402
import shovel_designs  # noqa: E402
import shovel_kit as K  # noqa: E402

SPACING = 3.4  # studs between shovels in the pack and the line-ups
LINEUP_PER = 9  # cells in one line-up row
MAX_HEIGHT = 7.5
K.OUTLINE = 0.06  # the first set's 0.03 grown with the size: a 6.5 stud shovel is seen whole, from further away
B.BAKE["centre"] = (0.0, 0.0, 3.2)  # the middle of a long shovel, for the painted top-left to bottom-right gradient


def main():
    designs = __import__(MODULE).DESIGNS
    os.makedirs(os.path.join(OUT, "renders"), exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    lf.setup_scene()
    sc, cam = B.setup_render()
    img = bpy.data.images.new("LongPalette", K.GRID * B.PX, K.GRID * B.PX, alpha=False)
    mats = {kind: B.make_material("Long" + kind.capitalize(), img, kind) for kind in ("body", "glow", "clear", "gem")}
    mats["mark"] = mats["body"]
    bake_mat = B.make_bake_material()
    outline_mats = {}

    def material_for(s):
        def pick(cls):
            if K.kind_of(cls) == "outline":
                if s.outline not in outline_mats:
                    outline_mats[s.outline] = B.flat_material("LongOutline" + s.outline.lstrip("#"), s.outline)
                return outline_mats[s.outline]
            return mats[K.kind_of(cls)]
        return pick

    built, everything, marks, problems = [], [], [], []
    todo = [(shovel_designs.t09, True)] + [(fn, False) for fn in designs]  # True: the first set's Gilded Miner, for scale only
    for fn, ref in todo:
        s = fn()
        if ONLY and not ref and s.tier not in ONLY:
            continue
        hand = 0.0 if ref else P.check_hand(s)
        # The skill's A16 (centring and seating) is measured on the parts before they are joined into meshes.
        s.seats, s.aligns, s.seat_notes = ([], [], []) if ref else s.seat_report(lf)
        objs = s.objects(sc.collection, material_for(s))
        mark = [ob for ob in objs if ob.name.endswith("_Mark")]
        objs = [ob for ob in objs if ob not in mark]
        for ob in mark:
            ob.hide_render = True
        if not ref:
            marks += mark
        built.append((s, objs, mark, ref, hand))
        everything += objs
    B.fill_palette(img)
    bpy.context.view_layer.update()
    for s, objs, mark, ref, hand in built:
        for ob in objs:
            if K.kind_of(ob.name.split("_", 1)[1]) == "body":  # Body and the opaque floating pieces
                B.bake_body(sc, ob, bake_mat)
    pose = K.rot("Y", B.LEAN) @ K.rot("X", B.TILT) @ K.rot("Z", B.YAW)
    manifest = []
    for s, objs, mark, ref, hand in built:
        meshes, tris = [], 0
        for ob in mark:
            ok, fails, report = lf.gate(ob, "tiny")
            if not ok and not ref:
                problems.append(f"{ob.name}: {'; '.join(fails)}")
            meshes.append({"name": ob.name, "class": "Mark", "kind": "mark", "float": False, "color": None, "alpha": None, "tris": report["tris"]})
        for ob in objs:
            cls = ob.name.split("_", 1)[1]
            if cls == "Outline":  # an inside-out shell by design: it would fail the gate's normal checks
                count = sum(len(p.vertices) - 2 for p in ob.data.polygons)
                tris += count
                meshes.append({"name": ob.name, "class": cls, "kind": "outline", "float": False, "color": s.outline, "alpha": None, "tris": count})
                continue
            sym = "X" if (s.symmetric and not cls.startswith("Float")) else None
            whole = cls == "Body" and not ref  # the seat and centring results ride on the Body's gate
            ok, fails, report = lf.gate(ob, "weapon", symmetric=sym, align=s.aligns if whole else None, seats=s.seats if whole else None)
            if not ok and not ref:
                problems.append(f"{ob.name}: {'; '.join(fails)}")
            if whole:
                problems.extend(s.seat_notes)
                report_seats = [x for x in s.seats if not x["seated"]]
                print(f"[long] {s.id}: {len(s.seats)} features seat-checked, {len(report_seats)} floating, {len(s.seat_notes)} buried, {len(s.aligns)} centred ones, worst offset {max([a['max'] for a in s.aligns] or [0]):.4f}")
            tris += report["tris"]
            meta = s.meta.get(cls, {})
            meshes.append({"name": ob.name, "class": cls, "kind": K.kind_of(cls), "float": cls.startswith("Float"),
                           "color": meta.get("color"), "alpha": meta.get("alpha"), "tris": report["tris"]})
        zs = [(ob.matrix_world @ Vector(c)).z for ob in objs for c in ob.bound_box]
        xs = [(ob.matrix_world @ Vector(c)).x for ob in objs for c in ob.bound_box]
        height, width = max(zs) - min(zs), max(xs) - min(xs)
        shot = os.path.join(OUT, "renders", f"{s.id}_{s.key}.png")
        B.render(sc, cam, objs, everything, shot, pose)
        if ref:
            print(f"[long] first set, for scale: T{s.tier:02d} {s.name}: {tris} tris, height {height:.2f}")
            continue
        rarity = s.rarity
        if tris > P.BUDGET[rarity]:
            problems.append(f"{s.id} {s.name}: {tris} triangles, over the {rarity} budget of {P.BUDGET[rarity]}")
        if height > MAX_HEIGHT:
            problems.append(f"{s.id} {s.name}: {height:.2f} studs tall, over {MAX_HEIGHT}")
        if abs(s.tip_z) > 0.02:
            problems.append(f"{s.id} {s.name}: the blade's tip is at z = {s.tip_z:.3f}, not 0")
        if hand > P.HAND_R + 1e-6:
            problems.append(f"{s.id} {s.name}: something {hand:.3f} studs from the handle's axis sits in the hand's stretch (limit {P.HAND_R})")
        manifest.append({"tier": s.tier, "id": s.id, "key": s.key, "name": s.name, "rarity": rarity, "luck": s.luck, "price": s.price,
                         "tris": tris, "height": round(height, 3), "width": round(width, 3), "gripZ": round(s.grip_z, 3),
                         "tipZ": round(s.tip_z, 3), "handRadius": round(hand, 3), "symmetric": s.symmetric, "meshes": meshes})
        print(f"[long] T{s.tier:02d} {s.name}: {tris} tris, {len(objs)} meshes, height {height:.2f}, width {width:.2f}, hand {hand:.3f}")
    # The skill's review renders (front, three-quarter, top, silhouette, and close-ups of the blade), one joined
    # object per shovel without its outline shell, every other mesh hidden.
    review_dir = os.path.join(OUT, "review")
    os.makedirs(review_dir, exist_ok=True)
    for s, objs, mark, ref, hand in built:
        if ref:
            continue
        joined = bmesh.new()
        for ob in objs:
            if not ob.name.endswith("_Outline"):
                joined.from_mesh(ob.data)
        me = bpy.data.meshes.new("Review_" + s.id)
        joined.to_mesh(me)
        joined.free()
        whole = bpy.data.objects.new(me.name, me)
        sc.collection.objects.link(whole)
        for ob in sc.objects:
            if ob.type == "MESH":
                ob.hide_render = ob is not whole
        bpy.context.view_layer.update()
        lf.render_review(whole, review_dir, size=512, features=[("blade", (0.0, 0.0, 1.2), 1.5)])
        bpy.data.objects.remove(whole)
        bpy.data.meshes.remove(me)
    for ob in marks:
        ob.hide_render = True
    # Line-ups at one fixed scale, standing upright, in rows of LINEUP_PER cells of 300 px (3.4 studs each): the first
    # set's shovel in the first cell, then the new ones by tier. Front and back of every row.
    rows = [objs for s, objs, mark, ref, hand in built]
    for k, c0 in enumerate(range(0, len(rows), LINEUP_PER)):
        chunk = rows[c0:c0 + LINEUP_PER]
        for view, pose in (("front", Matrix.Identity(4)), ("back", K.rot("Z", 180))):
            keep = {}
            for n, objs in enumerate(chunk):
                dx = (n - (LINEUP_PER - 1) / 2) * SPACING
                for ob in objs:
                    keep[ob] = ob.matrix_world.copy()
                    ob.matrix_world = Matrix.Translation((dx, 0, -3.7)) @ pose @ keep[ob]
            for ob in everything:
                ob.hide_render = ob not in keep
            cam.data.ortho_scale = LINEUP_PER * SPACING
            sc.render.resolution_x, sc.render.resolution_y = 300 * LINEUP_PER, 720
            sc.render.filepath = os.path.join(OUT, f"lineup_{view}_{k + 1}.png")
            bpy.ops.render.render(write_still=True)
            for ob, m in keep.items():
                ob.matrix_world = m
    # The import pack: every shovel in a row, its position baked into its meshes (the set-up script reads each
    # shovel's frame from its Mark mesh, so the row is only for looking at the import).
    count = len(built)
    for n, (s, objs, mark, ref, hand) in enumerate(built):
        for ob in objs + mark:
            ob.data.transform(Matrix.Translation(((n - (count - 1) / 2) * SPACING, 0, 0)))
    bpy.context.view_layer.update()
    if not ONLY or "_Fix" in PACK:  # a pack named ..._Fix.. holds only the tiers given: a re-import of those alone
        for mat in bpy.data.materials:  # the preview glow is for the renders only: Roblox must not get it as a glow map
            if mat.node_tree and not mat.name.startswith("LongGlow"):
                for n in mat.node_tree.nodes:
                    if n.type == "BSDF_PRINCIPLED":
                        for link in list(n.inputs["Emission Color"].links):
                            mat.node_tree.links.remove(link)
                        n.inputs["Emission Strength"].default_value = 0.0
        pack = [ob for s, objs, mark, ref, hand in built if not ref for ob in objs + mark]
        for ob in pack:  # no colour attributes in the file: Roblox multiplies vertex colours into every part
            for attr in list(ob.data.color_attributes):
                ob.data.color_attributes.remove(attr)
        bpy.ops.object.select_all(action="DESELECT")
        for ob in pack:
            ob.select_set(True)
        bpy.context.view_layer.objects.active = pack[0]
        bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, PACK + ".glb"), export_format="GLB", use_selection=True, export_apply=True,
                                  export_yup=True, export_normals=True, export_draco_mesh_compression_enable=False, export_vertex_color="NONE")
    with open(os.path.join(OUT, "shovels.json"), "w", encoding="utf-8") as f:
        json.dump({"pack": PACK, "spacing": SPACING, "mark": K.MARK, "markFront": K.MARK_FRONT, "outline": K.OUTLINE,
                   "order": [s.id for s, objs, mark, ref, hand in built], "palette": K.PALETTE, "shovels": manifest}, f, indent=1)
    print(f"[long] built {len(manifest)}, palette colours {len(K.PALETTE)}, total tris {sum(m['tris'] for m in manifest)}")
    print(f"[long] problems: {len(problems)}")
    for line in problems:
        print("  FAIL " + line)


main()
