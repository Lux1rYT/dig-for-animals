"""Re-open a long-shovel pack (plain Python, no Blender) and check what Roblox's 3D Importer will get: every mesh the
build's shovels.json lists is in the GLB with positions, normals and UVs, no vertex colours (Roblox multiplies them
in), a material with a base colour texture on every body mesh, and the same triangle counts. Exit 1 on any FAIL.

  py check_glb.py <out dir>
"""
import json
import os
import struct
import sys

out = sys.argv[1]
manifest = json.load(open(os.path.join(out, "shovels.json"), encoding="utf-8"))
data = open(os.path.join(out, manifest["pack"] + ".glb"), "rb").read()
magic, version, length = struct.unpack_from("<III", data, 0)
assert magic == 0x46546C67 and length == len(data), "not a GLB"
clen, ctype = struct.unpack_from("<II", data, 12)
gltf = json.loads(data[20:20 + clen])
fails = []
by_name = {n["name"]: n for n in gltf["nodes"] if "mesh" in n}
listed = set()
for s in manifest["shovels"]:
    total = 0
    for m in s["meshes"]:
        listed.add(m["name"])
        node = by_name.get(m["name"])
        if node is None:
            fails.append(f"{m['name']}: not in the GLB")
            continue
        tris = 0
        for prim in gltf["meshes"][node["mesh"]]["primitives"]:
            attrs = prim["attributes"]
            for need in ("POSITION", "NORMAL", "TEXCOORD_0"):
                if need not in attrs:
                    fails.append(f"{m['name']}: no {need}")
            if any(a.startswith("COLOR_") for a in attrs):
                fails.append(f"{m['name']}: vertex colours in the file")
            tris += gltf["accessors"][prim["indices"]]["count"] // 3
            if m["kind"] in ("body", "glow", "gem"):
                mat = gltf["materials"][prim["material"]] if "material" in prim else {}
                if "baseColorTexture" not in mat.get("pbrMetallicRoughness", {}):
                    fails.append(f"{m['name']}: its material has no base colour texture")
        if tris != m["tris"]:
            fails.append(f"{m['name']}: {tris} triangles in the GLB, {m['tris']} in shovels.json")
        total += tris
    print(f"{s['id']} {s['name']}: {len(s['meshes'])} meshes, {total} triangles")
extra = [n for n in by_name if n not in listed]
if extra:
    print("not in shovels.json (left as they are):", ", ".join(sorted(extra)))
print(f"images {len(gltf.get('images', []))}, materials {len(gltf.get('materials', []))}")
for f in fails:
    print("FAIL " + f)
print("glb check:", "clean" if not fails else f"{len(fails)} failures")
sys.exit(1 if fails else 0)
