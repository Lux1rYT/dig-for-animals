"""Dig for Animals: builds animal models with the LihFolk creature pipeline, headless.

    blender -b --factory-startup --python build_animals.py -- <out_root> [Name ...]

For each animal: SDF body -> quad remesh -> eyes -> gate -> baked colour texture -> static GLB (no rig: motion is
procedural in-game), plus review renders and a stats file. Never run inside a scene you care about: every animal
starts from an empty factory scene. Paths must be absolute (Blender resolves relative ones against the drive root).
"""
import bpy, sys, os, json, time, traceback

HERE = os.path.dirname(os.path.abspath(__file__))
LIHFOLK = r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"
sys.path[:0] = [HERE, LIHFOLK]
import lihfolk_bpy as lf
import lihfolk_creature as lcr
import critter_specs

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0])
names = argv[1:] or list(critter_specs.ANIMALS)
assert os.path.isabs(OUT)


def review(ob, out_dir, name, size=384):
    """Lit review renders (EEVEE, neutral light, true texture colours) plus a black silhouette."""
    from mathutils import Vector
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    try:
        sc.eevee.taa_render_samples = 32
    except Exception:
        pass
    sc.view_settings.view_transform = "Standard"; sc.view_settings.look = "None"
    lo, hi = lcr._bounds_world([ob]); ctr = (lo + hi) / 2; rad = (hi - lo).length / 2
    lcr._world(sc, "#EEF2F5", "#CDD6DD", 1.0)
    lcr._light(sc, "SUN", ctr + Vector((-3, -4, 7)), ctr, 2.6, (1.0, 0.97, 0.92))
    lcr._light(sc, "AREA", ctr + Vector((5, 3, 2)), ctr, 120, (1, 1, 1), 5.0)
    out = {}
    for key, d in (("front", (0, -1, 0.12)), ("three_quarter", (0.8, -1, 0.5)), ("side", (1, -0.05, 0.1)), ("back", (-0.7, 1, 0.5))):
        cam = lcr._cam(sc, ctr, d, rad * 3.4, lens=60)
        out[key] = lcr._render(sc, os.path.join(out_dir, f"{name}_lit_{key}.png"), (size, size))
        bpy.data.objects.remove(cam, do_unlink=True)
    out["silhouette"] = lf.render_review(ob, out_dir, size=size)["silhouette"]
    return out


def build(spec):
    t0 = time.time()
    s = lcr._merge(spec); name = s["name"]
    out_dir = os.path.join(OUT, name); os.makedirs(out_dir, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    lf.setup_scene()
    field = lcr.Field(s)
    body = lcr.build_body(s, field, print)
    eyes, frames = lcr.build_eyes(s, field)
    seats = [lf.seated(e, body) for e in eyes]
    ob = lcr.join_creature(s, field, body, eyes, frames)
    lcr.set_normals(ob, field, s["normals"])
    lcr.unwrap(ob)
    passed, fails, rep = lf.gate(ob, "creature", symmetric="X", seats=seats)
    tex = lcr.bake_paint(ob, s, out_dir, print)
    # Colour map only: one texture per animal to upload. Roughness is a constant (soft, slightly glossy).
    nt = ob.data.materials[0].node_tree
    bsdf = nt.nodes["Principled BSDF"]
    for link in list(bsdf.inputs["Roughness"].links):
        nt.links.remove(link)
    bsdf.inputs["Roughness"].default_value = 0.55
    lf.set_origin(ob, "bottom")
    glb = lf.export_glb(ob, os.path.join(out_dir, name + ".glb"))
    views = review(ob, out_dir, name)
    sheet = os.path.join(out_dir, name + "_sheet.png")
    lcr.compose([views["front"], views["three_quarter"], views["side"], views["back"], views["silhouette"]], 5, sheet)
    stats = {
        "name": name, "layer": spec.get("layer"), "tris": rep["tris"], "dimensions_studs": rep["dimensions"],
        "gate_passed": passed, "gate_fails": fails, "texture_px": s["texture"],
        "glb": os.path.basename(glb), "color": os.path.basename(tex["color"]), "seconds": round(time.time() - t0, 1),
    }
    with open(os.path.join(out_dir, name + "_stats.json"), "w", encoding="utf-8") as f:
        json.dump(stats, f, indent=2, default=str)
    return stats


results = []
for n in names:
    try:
        st = build(critter_specs.ANIMALS[n])
    except Exception as e:  # keep going: one bad spec must not stop the batch
        traceback.print_exc()
        st = {"name": n, "error": repr(e)}
    results.append(st)
    print("ANIMAL", json.dumps(st, default=str))

with open(os.path.join(OUT, "_last_build.json"), "w", encoding="utf-8") as f:
    json.dump(results, f, indent=2, default=str)
# A contact sheet of this run (three-quarter view of each animal that built).
done = [r["name"] for r in results if "error" not in r]
if done:
    paths = [os.path.join(OUT, n, f"{n}_lit_three_quarter.png") for n in done]
    cols = min(len(paths), 4) if len(paths) <= 8 else 6
    lcr.compose(paths, cols, os.path.join(OUT, "_contact_last.png"))
print("SUMMARY", json.dumps([{k: r.get(k) for k in ("name", "tris", "gate_passed", "gate_fails", "error", "seconds")} for r in results], default=str))
