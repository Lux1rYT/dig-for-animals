"""Dig for Animals: writes studio/StandData.luau from the kit's manifests (stands.json, landmark.json, leaderboard.json), so the
Studio side reads the same numbers the models were built with.

  python make_studio_data.py <out_dir>

The Luau table per model: its meshes (name, class, kind, glow colour), the collision boxes, the sockets (named
points), the look settings from kit_config.STUDIO, and the lift that keeps its lowest vertex above the ground
(from glb_check.json, which check_glb.py writes when it re-opens the exported GLBs; run that first).
"""
import io
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import kit_config as C  # noqa: E402

OUT = sys.argv[1]


def hex_rgb(h):
    h = h.lstrip("#")
    return [int(h[i:i + 2], 16) for i in (0, 2, 4)]


def lua(v, indent=1):
    pad = "\t" * indent
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return ("%g" % round(v, 3))
    if isinstance(v, str):
        return json.dumps(v)
    if isinstance(v, (list, tuple)):
        if all(isinstance(x, (int, float)) for x in v):
            return "{ " + ", ".join(lua(x) for x in v) + " }"
        return "{\n" + "".join(f"{pad}\t{lua(x, indent + 1)},\n" for x in v) + pad + "}"
    if isinstance(v, dict):
        def key(k):
            return k if k.isidentifier() else f"[{json.dumps(k)}]"
        return "{\n" + "".join(f"{pad}\t{key(k)} = {lua(x, indent + 1)},\n" for k, x in v.items()) + pad + "}"
    if v is None:
        return "nil"
    raise TypeError(type(v))


def lift(name, checked):
    """How far StandSetup raises the model: its lowest vertex (the outline dips below the origin) ends up
    STUDIO["ground_clearance"] above the ground. Takes the lift check_glb.py measured and checked against the height
    limit, and refuses a missing, stale or failed measurement, or one made with another ground_clearance."""
    c = checked.get(name)
    if not c:
        raise SystemExit(f"{name}: not in glb_check.json; run check_glb.py on the exported GLBs first")
    glb = os.path.join(OUT, c["file"])
    if not os.path.exists(glb) or os.path.getsize(glb) != c["bytes"] or int(os.path.getmtime(glb)) != c["mtime"]:
        raise SystemExit(f"{name}: {c['file']} changed since check_glb.py measured it; run check_glb.py again")
    if c.get("fails") != []:  # an entry without the field predates the verdict
        raise SystemExit(f"{name}: check_glb.py did not pass it ({'; '.join(c.get('fails') or ['no verdict recorded'])}); fix it and run check_glb.py again")
    if abs(max(0.0, C.STUDIO["ground_clearance"] - c["lowest"]) - c["lift"]) > 1e-3:  # rounding only: glb_check.json keeps 4 decimals
        raise SystemExit(f"{name}: STUDIO ground_clearance changed since check_glb.py checked the lifted height; run check_glb.py again")
    return c["lift"]


def entry(m, name, checked):
    S = C.STUDIO
    meshes = []
    for mesh in m["meshes"]:
        e = {"name": mesh["name"], "class": mesh["class"], "kind": mesh["kind"]}
        if mesh.get("colour"):
            e["colour"] = hex_rgb(mesh["colour"])
        meshes.append(e)
    return {
        "model": name,
        "tris": m.get("tris_exported", m["tris"]),
        "meshes": meshes,
        "boxes": [{"name": b["name"], "centre": list(b["centre"]), "size": list(b["size"])} for b in m["boxes"]],
        # named points become Attachments in StandSetup; the manifest's sizes (SignSize: width, 0, height) are not points
        "sockets": {k: list(v) for k, v in m["sockets"].items() if not k.endswith("Size")},
        "sizes": {k: list(v) for k, v in m["sockets"].items() if k.endswith("Size")},
        "lights": {k: {"brightness": v[0], "range": v[1], "colour": hex_rgb(v[2])} for k, v in S["lights"].items()},
        "outline": hex_rgb(C.OUTLINE["colour"]),
        "tint": S["tint"],
        "neonValue": S["neon_value"],
        "lift": lift(name, checked),
        "rootSize": S["root_size"],
        "markGap": C.MARKS["front"],
        "markTolerance": C.MARKS["tolerance"],
        "signPixels": S["sign_pixels"],  # SurfaceGui PixelsPerStud for the text on the boards (SignFace, SignBack, PanelWord)
        **({"promptReach": S["prompt_reach"]} if "Prompt" in m["sockets"] else {}),  # the ring's ProximityPrompt.MaxActivationDistance
        # how far a model may reach sideways from its middle where Max allowed it wider than the stall slot (the leaderboards)
        **({"slotHalfWidth": C.SLOT_HALF_WIDTH[name]} if name in C.SLOT_HALF_WIDTH else {}),
    }


def main():
    models = {}
    p = os.path.join(OUT, "glb_check.json")
    checked = json.load(io.open(p, encoding="utf-8")) if os.path.exists(p) else {}
    p = os.path.join(OUT, "stands.json")
    if os.path.exists(p):
        for key, m in json.load(io.open(p, encoding="utf-8"))["stands"].items():
            models[m["model"]] = entry(m, m["model"], checked)
    for manifest in C.LANDMARK_MANIFESTS:  # the rebirth ring's landmark.json, the leaderboards' leaderboard.json
        p = os.path.join(OUT, manifest)
        if os.path.exists(p):
            m = json.load(io.open(p, encoding="utf-8"))
            models[m["model"]] = entry(m, m["model"], checked)
            if m.get("states"):
                models[m["model"]]["states"] = m["states"]
    text = ("-- StandData: generated by art/world/kit/make_studio_data.py from the kit's manifests. Do not edit by hand.\n"
            "-- Lengths are Roblox studs in the kit's frame: x to the right as Blender shows the model from the front, y to\n"
            "-- the back, z up; StandSetup turns them into the placed model's frame.\n"
            "return " + lua(models, 0) + "\n")
    os.makedirs(os.path.join(HERE, "studio"), exist_ok=True)
    io.open(os.path.join(HERE, "studio", "StandData.luau"), "w", encoding="utf-8", newline="\n").write(text)
    print("wrote studio/StandData.luau:", ", ".join(f"{k} ({v['tris']} tris, lift {v['lift']:.3f})" for k, v in models.items()))


main()
