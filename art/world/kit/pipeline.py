"""Dig for Animals: what every kit model goes through after it is built: materials, the painted bake, the gate,
review renders, the export. Used by build_stands.py and build_landmark.py."""
import os
import time

import bpy

import brickkit as BK
import kit_config as C
from brickkit import K, lf

GLOW_PREVIEW = 1.5  # Roblox Neon shows its colour brighter, but 2.5 washed purple out to pink and gold to lemon in the previews


def scene():
    """A fresh scene: units, render set-up, a hidden ground plane for the bake, the shared materials."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    lf.setup_scene()
    sc, cam = BK.setup_render()
    ground = BK.ground_plane(sc.collection)
    ground.hide_render = True
    mats = {"bake": BK.make_bake_material(), "outline": BK.flat_material("KitOutline", C.OUTLINE["colour"]), "glow": {}}
    m = bpy.data.materials.new("KitPaint")  # flat face colours, lit: the quick look without a bake
    nt = BK._nodes(m)
    bsdf = BK._find(nt, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
    attr = nt.nodes.new("ShaderNodeAttribute")
    attr.attribute_name = "paint"
    nt.links.new(attr.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(attr.outputs["Color"], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = 0.35
    bsdf.inputs["Roughness"].default_value = 0.9
    m.use_backface_culling = True
    mats["paint"] = m
    return sc, cam, ground, mats


def kind_of(cls):
    if cls == "Outline":
        return "outline"
    if cls.startswith("Mark"):
        return "mark"
    return K.kind_of(cls)


def paint(p, objs, out, ground, mats, bake=True, size=None, tex_dir="tex"):
    """Gives every mesh of a piece its material; the body meshes get their painted texture."""
    for cls, ob in objs.items():
        kind = kind_of(cls)
        if kind == "outline":
            ob.data.materials.append(mats["outline"])
        elif kind == "glow":
            hexc = p.glow.get(cls, C.PALETTE["glow_orange"])
            if hexc not in mats["glow"]:
                mats["glow"][hexc] = BK.flat_material("Glow" + hexc.lstrip("#"), hexc, glow=GLOW_PREVIEW)
            ob.data.materials.append(mats["glow"][hexc])
        else:
            ob.data.materials.append(mats["paint"])
    bodies = [ob for cls, ob in objs.items() if kind_of(cls) == "body"]
    if bake:
        for ob in bodies:
            t = time.time()
            px = size or C.BAKE["sizes"].get(ob.name.split("_", 1)[1], C.BAKE["size"])
            BK.unwrap(ob)
            BK.bake(ob, os.path.join(out, tex_dir, ob.name + ".png"), mats["bake"], bodies + [ground], px)
            print(f"[kit] {ob.name}: painted at {px} px in {time.time() - t:.1f} s")
    return bodies


def check(p, objs, budgets, total_budget=None):
    """The gate on every body and glow mesh, and the triangle budgets. Returns (meshes for the manifest,
    triangles in the piece, failures)."""
    meshes, total, failures = [], 0, []
    for cls, ob in objs.items():
        count = BK.tris(ob)
        kind = kind_of(cls)
        total += 0 if kind == "mark" else count
        entry = {"name": ob.name, "class": cls, "kind": kind, "tris": count}
        if kind in ("body", "glow", "gem", "clear"):
            key = "Glow" if kind == "glow" else cls
            budget = budgets.get(key, ("hero", 10000, 20000))
            ok, fails, report = lf.gate(ob, budget[0])
            entry.update({"gate": "pass" if ok else fails, "target": budget[1], "ceiling": budget[2],
                          "texel_px_per_stud": round(report.get("texel_px_per_stud") or 0, 1), "uv_cover": round(report.get("uv_coverage") or 0, 3),
                          "colour": p.glow.get(cls)})
            if not ok:
                failures.append(f"{ob.name}: {'; '.join(fails)}")
            if count > budget[2]:
                failures.append(f"{ob.name}: {count} triangles > ceiling {budget[2]}")
            elif count > budget[1]:
                entry["over_target"] = True
        meshes.append(entry)
    if total_budget and total > total_budget:
        failures.append(f"{p.id}: {total} triangles in the piece > {total_budget}")
    return meshes, total, failures


def renders(sc, cam, objs, out, name, panel_views=("iso_front", "iso_back", "front", "side"), big_views=("iso_front", "player", "back", "iso_back", "player_back", "top"), extra=()):
    """The four views of the concept sheets (small) and the big review views. Returns {view: path} of the small ones."""
    shown = [o for c, o in objs.items() if not c.startswith("Mark")] + list(extra)
    shots = {}
    for view in panel_views:
        shots[view] = BK.shoot(sc, cam, shown, os.path.join(out, "renders", f"{name}_{view}.png"), view, C.RENDER["panel"])
    for view in big_views:
        BK.shoot(sc, cam, shown, os.path.join(out, "renders", f"{name}_{view}_big.png"), view, C.RENDER["hero"])
    return shots


def export(sc, cam, objs, out, name, path, mats, views=("iso_front", "iso_back", "front", "side", "top")):
    """Writes the GLB. With EXPORT.strip_buried the faces nobody can see are left out first, and that claim is
    tested: the model is rendered in flat colours (no texture, so nothing hides behind the UVs) from the review
    views with every face and again without the stripped ones; the two must look the same.
    Returns {"stripped": {mesh: (before, after)}, "diff": {view: mean difference}, "ok": bool}."""
    import numpy as np
    report = {"stripped": {}, "diff": {}, "ok": True}
    if C.EXPORT["strip_buried"]:
        bodies = [ob for cls, ob in objs.items() if kind_of(cls) in ("body", "glow")]
        painted = [ob for cls, ob in objs.items() if kind_of(cls) == "body"]
        keep = {ob: list(ob.data.materials) for ob in painted}
        for ob in painted:
            ob.data.materials.clear()
            ob.data.materials.append(mats["paint"])
        shown = [o for c, o in objs.items() if not c.startswith("Mark")]
        folder = os.path.join(out, "renders", "export_check")
        whole = {v: BK.shoot(sc, cam, shown, os.path.join(folder, f"{name}_{v}_whole.png"), v, C.RENDER["panel"]) for v in views}
        report["stripped"] = BK.strip_buried(bodies)
        for v in views:
            after = BK.shoot(sc, cam, shown, os.path.join(folder, f"{name}_{v}_stripped.png"), v, C.RENDER["panel"])
            d = np.abs(BK.load_px(whole[v])[..., :3] - BK.load_px(after)[..., :3])
            report["diff"][v] = round(float(d.mean()), 5)
            if d.mean() > C.EXPORT["strip_max_diff"] or (d.max(axis=2) > 0.25).mean() > C.EXPORT["strip_max_pixels"]:
                report["ok"] = False
        for ob, materials in keep.items():
            ob.data.materials.clear()
            for m in materials:
                ob.data.materials.append(m)
    everything = list(objs.values())
    BK.prepare_export(everything)
    BK.export_glb(everything, path)
    return report


def slot_check(objs, p=None, tag="stand"):
    """Nothing of the model (a stand or a landmark) reaches past the slot's 16 x 16 footprint or above its height limit, and nothing stands on
    the hub's two prompt pads (the path side's in front, the pit side's behind). Names the props that cross the
    footprint's edge. Returns (widest x, number of vertices on a pad, failures)."""
    S = C.SLOT
    pad_w, pad_d = S["prompt_pad"]
    pads = (-S["prompt_out"], S["prompt_out_pit"])  # pad middles on the kit's y axis (the front is -Y)
    widest, deepest, front, back, top, on_pad = 0.0, 0.0, 0.0, 0.0, 0.0, 0
    low = float("inf")
    for cls, ob in objs.items():
        if cls.startswith("Mark"):
            continue  # the outline shell counts: it is part of what players see
        for v in ob.data.vertices:
            q = ob.matrix_world @ v.co
            widest, front, back, top = max(widest, abs(q.x)), max(front, -q.y), max(back, q.y), max(top, q.z)
            low = min(low, q.z)
            if abs(q.x) < pad_w / 2 and any(abs(q.y - y) < pad_d / 2 for y in pads):
                on_pad += 1
    fails, m = [], S["margin"]
    half_width = C.SLOT_HALF_WIDTH.get(p.name, S["half_width"]) if p is not None else S["half_width"]  # a model Max allowed wider (the leaderboards)
    # StandSetup stands the model this far above the ground (its lowest vertex then clears the grass); check_glb.py
    # measures the same on the exported GLB
    lift = max(0.0, C.STUDIO["ground_clearance"] - low) if low != float("inf") else 0.0
    if widest > half_width - m:
        fails.append(f"reaches {widest:.2f} studs sideways, the slot allows {half_width} less a margin of {m}")
    for label, reach in (("to the front", front), ("to the back", back)):
        if reach > S["half_depth"] - m:
            fails.append(f"reaches {reach:.2f} studs {label}, the footprint allows {S['half_depth']} less a margin of {m}")
    if top + lift > S["max_height"] - m:
        fails.append(f"stands {top + lift:.2f} studs high once lifted {lift:.2f}, the hub allows {S['max_height']} less a margin of {m}")
    if on_pad:
        fails.append(f"{on_pad} vertices stand on a prompt pad")
    if p is not None and fails:
        line = C.OUTLINE["width"]  # the props' own extents leave their outline out
        for e in p.meta.get("prop_extents", []):
            lo, hi = e["lo"], e["hi"]
            if max(-lo[0], hi[0]) > half_width - m - line or max(-lo[1], hi[1]) > S["half_depth"] - m - line:
                fails.append(f"  {e['prop']} at {e['at']}: x {lo[0]:.2f} to {hi[0]:.2f}, y {lo[1]:.2f} to {hi[1]:.2f}")
    print(f"[{tag}] slot (outline counted): {widest:.2f} sideways, {front:.2f} to the front, {back:.2f} to the back, {top + lift:.2f} high once lifted {lift:.2f}, {on_pad} vertices on a pad")
    return widest, on_pad, fails
