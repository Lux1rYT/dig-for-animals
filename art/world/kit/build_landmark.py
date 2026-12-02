"""Dig for Animals: builds a landmark made with the brick kit, checks it, renders it and packs it for import.

  blender -b --factory-startup --python build_landmark.py -- <out_dir> [module] [--no-bake] [--size N] [--state NAME]

<module> (default landmark_rebirth) is a file in this folder with:
  NAME      the model's name (its collection in the .blend and its GLB)
  build(p)  builds the landmark into the Piece p; may return {"states": {name: [mesh classes shown]}} when the
            game shows and hides whole meshes (the review renders then show the state given by --state, or the
            module's DEFAULT_STATE)
  BUDGET    optional {class: (gate class, target, ceiling)} and "total"
  MANIFEST  optional name of the manifest and .blend (default "landmark"): a second model built into the same folder
            as the rebirth landmark needs its own (the leaderboards: "leaderboard"), or it overwrites the ring's
Writes <out>/<NAME>.glb, tex/, renders/<NAME>_<view>.png, <MANIFEST>.json and <MANIFEST>.blend.
"""
import importlib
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

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(argv[0])  # absolute: Blender resolves a relative image or render path against its own folder, not this one (a relative out_dir sent the bakes to C:\out and the GLBs lost their textures, 2026-12-01)
FLAGS = {a for a in argv[1:] if a.startswith("--")}
SIZE = int(argv[argv.index("--size") + 1]) if "--size" in argv else None
STATE = argv[argv.index("--state") + 1] if "--state" in argv else None
MODULE = next((a for a in argv[1:] if not a.startswith("--") and not a.isdigit() and a != STATE), "landmark_rebirth")


def main():
    t0 = time.time()
    os.makedirs(os.path.join(OUT, "renders"), exist_ok=True)
    mod = importlib.import_module(MODULE)
    sc, cam, ground, mats = pipeline.scene()
    coll = bpy.data.collections.new(mod.NAME)
    sc.collection.children.link(coll)
    p = BK.Piece(mod.NAME)
    info = mod.build(p) or {}
    objs = p.objects(coll)
    print(f"[landmark] {mod.NAME}: built in {time.time() - t0:.1f} s: " + ", ".join(f"{k} {BK.tris(o)}" for k, o in objs.items()))
    budgets = dict(C.BUDGET)
    budgets.update(getattr(mod, "BUDGET", {}))
    pipeline.paint(p, objs, OUT, ground, mats, bake="--no-bake" not in FLAGS, size=SIZE)
    bpy.context.view_layer.update()
    meshes, total, failures = pipeline.check(p, objs, budgets, budgets.get("total"))
    widest, on_pad, slot_fails = pipeline.slot_check(objs, p, tag="landmark")  # the same footprint, pads and height as a stand
    failures += [f"{mod.NAME}: {f}" for f in slot_fails]
    states = info.get("states", {})
    state = STATE or getattr(mod, "DEFAULT_STATE", None)
    shown = dict(objs)
    if states and state in states:  # hide the meshes that this state does not show
        keep = set(states[state]) | {"Outline"}
        shown = {c: o for c, o in objs.items() if c in keep or c.startswith("Mark")}
    shots = pipeline.renders(sc, cam, shown, OUT, mod.NAME, big_views=("iso_front", "player", "back", "front"))
    for name, classes in states.items():  # one small picture per state
        part = {c: o for c, o in objs.items() if c in set(classes) | {"Outline"}}
        BK.shoot(sc, cam, list(part.values()), os.path.join(OUT, "renders", f"{mod.NAME}_state_{name}.png"), "iso_front", (800, 800), shown=None)
    manifest = {"model": mod.NAME, "units": "1 unit = 1 Roblox stud; front is -Y in Blender; origin = middle of the footprint on the ground",
                "tris": total, "meshes": meshes, "boxes": p.boxes, "sockets": {k: [round(v, 3) for v in at] for k, at in p.sockets.items()},
                "states": states, "notes": info.get("notes", "")}
    manifest_name = getattr(mod, "MANIFEST", "landmark")
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, manifest_name + ".blend"), check_existing=False)
    if "--no-bake" not in FLAGS:
        rep = pipeline.export(sc, cam, objs, OUT, mod.NAME, os.path.join(OUT, mod.NAME + ".glb"), mats)
        before = sum(a for a, b in rep["stripped"].values())
        after = sum(b for a, b in rep["stripped"].values())
        manifest["export"] = {"tris_before": before, "tris_after": after, "view_diff": rep["diff"], "same_look": rep["ok"]}
        manifest["tris_exported"] = total - (before - after)
        if not rep["ok"]:
            failures.append(f"{mod.NAME}: the stripped model does not look the same: {rep['diff']}")
    with open(os.path.join(OUT, manifest_name + ".json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=1)
    print(f"[landmark] {mod.NAME}: {total} triangles: " + ", ".join(f"{m['class']} {m['tris']}" for m in meshes if m["kind"] != "mark"))
    print(f"[landmark] gate failures: {len(failures)}")
    for line in failures:
        print("  FAIL " + line)
    print(f"[landmark] done in {time.time() - t0:.1f} s")


main()
