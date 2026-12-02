"""Dig for Animals: builds the stands from the concept sheets, checks them, renders them beside the sheets and
packs them for import.

  blender -b --factory-startup --python build_stands.py -- <out_dir> [Upgrade] [Sell] [UpgradeHub] [SellHub]
                                                       [--no-bake] [--no-props] [--light] [--size N] [--real-studs]

Writes per stand: <out>/<Stand>Stand.glb (1 unit = 1 stud), tex/<Stand>Stand_<Mesh>.png,
renders/<Stand>_<view>.png, <Stand>_compare.png (sheet on top, model below), and for all: stands.json (meshes,
triangles, collision boxes, sockets) and stands.blend.
  --real-studs   the showpiece version: modelled studs on the awning instead of painted ones
  --no-bake      flat colours only (seconds instead of minutes); no GLB is written
  --light        without the props that stand_layouts marks extra (what stands behind the stall, shelf clutter)
"""
import json
import os
import sys
import time

import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
import brickkit as BK  # noqa: E402
import kit_config as C  # noqa: E402
import pipeline  # noqa: E402
import stall_parts  # noqa: E402

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(argv[0])  # absolute: Blender resolves a relative image or render path against its own folder, not this one (a relative out_dir sent the bakes to C:\out and the GLBs lost their textures, 2026-12-01)
FLAGS = {a for a in argv[1:] if a.startswith("--")}
SIZE = int(argv[argv.index("--size") + 1]) if "--size" in argv else None
NAMES = [a for a in argv[1:] if a in C.STANDS] or list(C.DEFAULT_STANDS)
if "--real-studs" in FLAGS:  # the showpiece version: modelled studs instead of painted ones
    C.STUD["real"] = True
REFS = {"Upgrade": "13_upgrade-stand-concept_2026-11-30.png", "Sell": "14_sell-stand-concept_2026-11-30.png"}


def build(name, collection, props):
    p = BK.Piece(name + "Stand")
    look = C.STANDS[name]
    info = stall_parts.stall(p, look)
    skipped = []
    if props:
        import stands  # the props and where they go
        skipped = stands.dress(p, look["layout"], info, light="--light" in FLAGS or look.get("light", False))
    if "--plant-faults" in FLAGS:  # proves the slot check: a box past each edge it guards, one on each prompt pad, one too high
        S = C.SLOT
        for at in ((S["half_width"] + 0.3, 0.0, 0.5), (0.0, -(S["half_depth"] + 0.3), 0.5), (0.0, S["half_depth"] + 0.3, 0.5),
                   (0.0, -S["prompt_out"], 0.5), (0.0, S["prompt_out_pit"], 0.5), (0.0, 0.0, S["max_height"] + 0.3)):
            p.box(at, (0.4, 0.4, 0.4), BK.col("ink"), "Props", hull=False)
    return p, p.objects(collection), skipped


def main():
    t0 = time.time()
    os.makedirs(os.path.join(OUT, "renders"), exist_ok=True)
    sc, cam, ground, mats = pipeline.scene()
    manifest = {"units": "1 unit = 1 Roblox stud; a stand's front is -Y in Blender; its origin is the middle of its footprint on the ground",
                "brick_stud": C.BRICK, "real_studs": C.STUD["real"], "stands": {}}
    failures, built, all_shots = [], {}, {}
    for name in NAMES:
        coll = bpy.data.collections.new(name + "Stand")
        sc.collection.children.link(coll)
        p, objs, skipped = build(name, coll, "--no-props" not in FLAGS)
        built[name] = (p, objs, skipped)
        print(f"[stand] {name}: built in {time.time() - t0:.1f} s: " + ", ".join(f"{k} {BK.tris(o)}" for k, o in objs.items()))
    for name, (p, objs, skipped) in built.items():
        pipeline.paint(p, objs, OUT, ground, mats, bake="--no-bake" not in FLAGS, size=SIZE)
    bpy.context.view_layer.update()
    for name, (p, objs, skipped) in built.items():
        meshes, total, fails = pipeline.check(p, objs, C.BUDGET, None)  # the stand's total is checked on what is exported, below
        failures += fails
        widest, on_pad, slot_fails = pipeline.slot_check(objs, p)
        failures += [f"{name}: {f}" for f in slot_fails]
        manifest["stands"][name] = {"model": name + "Stand", "layout": C.STANDS[name]["layout"], "tris": total, "meshes": meshes, "boxes": p.boxes,
                                    "sockets": {k: [round(v, 3) for v in at] for k, at in p.sockets.items()}, "props_missing": skipped,
                                    "slot": {"widest": round(widest, 3), "on_prompt_pad": on_pad}}
        shots = pipeline.renders(sc, cam, objs, OUT, name)
        all_shots[name] = shots
        ref = os.path.join(HERE, "research", REFS[C.STANDS[name]["layout"]])
        if os.path.exists(ref):
            BK.compare_sheet(ref, shots, os.path.join(OUT, f"{name}_compare.png"))
        print(f"[stand] {name}: {total} triangles in {len(meshes)} meshes: " + ", ".join(f"{m['class']} {m['tris']}" for m in meshes if m["kind"] != "mark"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "stands.blend"), check_existing=False)
    if "--no-bake" not in FLAGS:
        for name, (p, objs, skipped) in built.items():
            rep = pipeline.export(sc, cam, objs, OUT, name, os.path.join(OUT, name + "Stand.glb"), mats)
            before = sum(a for a, b in rep["stripped"].values())
            after = sum(b for a, b in rep["stripped"].values())
            manifest["stands"][name]["export"] = {"tris_before": before, "tris_after": after, "view_diff": rep["diff"], "same_look": rep["ok"]}
            manifest["stands"][name]["tris_exported"] = manifest["stands"][name]["tris"] - (before - after)
            print(f"[stand] {name}: export leaves out {before - after} unseen triangles ({before} -> {after} in the painted meshes); views differ by at most {max(rep['diff'].values() or [0]):.5f}")
            if not rep["ok"]:
                failures.append(f"{name}: the stripped model does not look the same: {rep['diff']}")
    for name, entry in manifest["stands"].items():  # the budget counts what Roblox gets: after the unseen faces are left out
        if "tris_exported" in entry:
            if entry["tris_exported"] > C.BUDGET["stand_total"]:
                failures.append(f"{name}: {entry['tris_exported']} triangles exported > {C.BUDGET['stand_total']}")
        else:  # without a bake the unseen faces are not known, so the count is an upper bound (about 3% high)
            print(f"[stand] note: {name} has {entry['tris']} triangles before the unseen faces are left out; the budget ({C.BUDGET['stand_total']}) is checked on the export")
    with open(os.path.join(OUT, "stands.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=1)
    print(f"[stand] gate failures: {len(failures)}")
    for line in failures:
        print("  FAIL " + line)
    print(f"[stand] done in {time.time() - t0:.1f} s")


main()
