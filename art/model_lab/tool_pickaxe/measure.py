"""Dry run: builds the design's shells (no bake, no render) and prints the numbers the request asks for.
  blender -b --factory-startup --python-exit-code 1 --python measure.py"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path[:0] = [HERE, os.path.join(ROOT, "art", "shovels_long"), os.path.join(ROOT, "tools", "blender"),
                r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"]
import long_parts as P  # noqa: E402
import designs_pick as D  # noqa: E402

for fn in D.DESIGNS:
    s = fn()
    tris = sum(len(f.verts) - 2 for b in s.bms.values() for f in b.faces)
    shell = 0
    for cls, b in s.bms.items():
        det = b.faces.layers.int.get("det")
        shell += sum(len(f.verts) - 2 for f in b.faces if not f[det])
    shell += sum(len(f.verts) - 2 for hb in s.hulls.values() for f in hb.faces)
    vs = [v.co for b in s.bms.values() for v in b.verts]
    print(f"[measure] {s.id}: body {tris} tris, outline shell {shell}, sum {tris + shell} (+36 mark, not counted)")
    print(f"[measure] x {min(v.x for v in vs):.3f}..{max(v.x for v in vs):.3f}  y {min(v.y for v in vs):.3f}..{max(v.y for v in vs):.3f}  z {min(v.z for v in vs):.3f}..{max(v.z for v in vs):.3f}")
    print(f"[measure] hand stretch {P.HAND}: worst radius {P.check_hand(s):.3f} (limit {P.HAND_R})")
    for z0, z1 in ((5.66, 6.7), (5.2, 5.66), (0.0, 0.5)):
        sel = [v for v in vs if z0 <= v.z <= z1]
        print(f"[measure] z {z0}-{z1}: width {max(v.x for v in sel) - min(v.x for v in sel):.3f}, depth {max(v.y for v in sel) - min(v.y for v in sel):.3f}")
    tip = [v for v in vs if abs(v.x) > 1.36]
    print(f"[measure] head at |x| > 1.36 (rim and face): thickness {max(v.y for v in tip) - min(v.y for v in tip):.3f}")

# the gate's A18 "flipped" test (a face whose normal is opposite to every neighbour), with the place of each hit
import bmesh  # noqa: E402

for fn in D.DESIGNS:
    s = fn()
    for cls, b in s.bms.items():
        t = b.copy()
        bmesh.ops.triangulate(t, faces=[f for f in t.faces if len(f.verts) > 4])
        bmesh.ops.recalc_face_normals(t, faces=t.faces[:])
        t.normal_update()
        for f in t.faces:
            nb = [h for e in f.edges for h in e.link_faces if h is not f]
            if len(nb) >= 2 and all(f.normal.dot(h.normal) < -0.3 for h in nb):
                print(f"[measure] flipped in {cls}: area {f.calc_area():.5f}, verts {[tuple(round(c, 3) for c in v.co) for v in f.verts]}")
