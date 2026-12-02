"""Review only: finds faces of different shells that lie in one plane, face the same way and overlap. In Roblox such
pairs flicker (z-fighting), while Blender's renders can hide them. The kit's gate checks shells one by one, so a box laid
on another box with a shared face got through (the leaderboards' trim bands on their plank backs, 2026-12-02).

  blender -b --factory-startup --python concepts/coplanar_check.py -- <a .blend or .glb> [<model name>] [--all]
A .glb is what Roblox gets (the unseen faces already stripped); a .blend still has them, so it reports more.
Checks every painted and glow mesh (not the outline or the marks), across meshes too. Lists the 40 biggest overlaps
that do not face straight down (undersides are mostly hidden); --all lists every one.

Exact since 2026-12-02. Two faces count when their normals agree (within EPS_N a component), their triangles overlap
by more than MIN_AREA (clipped against each other, not sampled), and their planes stay within EPS_D of each other over
the overlap. Faces are bucketed by plane and compared with the neighbouring buckets too, so a plane on a bucket's
edge is not parted from its twin. A shell is the faces joined across edges that exactly two faces share, vertices
matched by position (the glTF importer splits them at seams): two shells that touch along an edge stay two shells.
The first version sampled a few points per face and welded the vertices, so it missed small overlaps on big faces (a
beam's end in an awning's side, crossed braces) and pairs between shells that touch.
"""
import sys
from collections import defaultdict

import bmesh
import bpy
from mathutils import Vector
from mathutils.geometry import tessellate_polygon

argv = sys.argv[sys.argv.index("--") + 1:]
SHOW_ALL = "--all" in argv
argv = [a for a in argv if a != "--all"]
if argv[0].lower().endswith(".glb"):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=argv[0])
else:
    bpy.ops.wm.open_mainfile(filepath=argv[0])
prefix = argv[1] if len(argv) > 1 else ""
EPS_N, EPS_D = 1e-3, 2e-3  # one plane: normals within EPS_N a component, planes within EPS_D studs over the overlap
MIN_AREA = 1e-4  # square studs: smaller faces and smaller overlaps are left out


def shells(bm):
    """Shell number per face (see the docstring)."""
    parent = list(range(len(bm.faces)))

    def root(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    edges = defaultdict(list)
    for f in bm.faces:
        ids = [(round(v.co.x * 1e5), round(v.co.y * 1e5), round(v.co.z * 1e5)) for v in f.verts]
        for i in range(len(ids)):
            edges[(ids[i - 1], ids[i]) if ids[i - 1] < ids[i] else (ids[i], ids[i - 1])].append(f.index)
    for fs in edges.values():
        if len(fs) == 2:
            a, b = root(fs[0]), root(fs[1])
            if a != b:
                parent[a] = b
    return [root(i) for i in range(len(bm.faces))]


groups = defaultdict(list)
for ob in bpy.data.objects:
    if ob.type != "MESH" or not ob.name.startswith(prefix) or ob.name.endswith("_Outline") or "_Mark" in ob.name:
        continue
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bm.transform(ob.matrix_world)
    bm.faces.ensure_lookup_table()
    bm.normal_update()
    shell = shells(bm)
    for f in bm.faces:
        if f.calc_area() < MIN_AREA:
            continue
        n = f.normal.normalized()
        d = n.dot(f.verts[0].co)
        pts = [v.co.copy() for v in f.verts]
        box = (Vector([min(p[k] for p in pts) for k in range(3)]), Vector([max(p[k] for p in pts) for k in range(3)]))
        key = (round(n.x / EPS_N), round(n.y / EPS_N), round(n.z / EPS_N), round(d / EPS_D))
        groups[key].append((ob.name, shell[f.index], pts, n, d, box))
    bm.free()


def basis(n):
    a = Vector((1, 0, 0)) if abs(n.x) < 0.9 else Vector((0, 1, 0))
    u = n.cross(a).normalized()
    return u, n.cross(u)


def area(poly):
    return sum(poly[i - 1][0] * poly[i][1] - poly[i][0] * poly[i - 1][1] for i in range(len(poly))) / 2


def triangles(pts, u, v):
    """A face as anticlockwise triangles in the plane (u, v)."""
    flat = [(p.dot(u), p.dot(v)) for p in pts]
    idx = [(0, 1, 2)] if len(flat) == 3 else tessellate_polygon([[Vector((x, y, 0.0)) for x, y in flat]])
    out = []
    for i, j, k in idx:
        t = [flat[i], flat[j], flat[k]]
        out.append(t if area(t) >= 0 else t[::-1])
    return out


def clip(subject, clipper):
    """The part of polygon `subject` inside the convex polygon `clipper` (both anticlockwise): Sutherland-Hodgman."""
    out = subject
    for i in range(len(clipper)):
        (ax, ay), (bx, by) = clipper[i - 1], clipper[i]
        inp, out = out, []
        for j in range(len(inp)):
            p, q = inp[j - 1], inp[j]
            sp = (bx - ax) * (p[1] - ay) - (by - ay) * (p[0] - ax)
            sq = (bx - ax) * (q[1] - ay) - (by - ay) * (q[0] - ax)
            if (sp >= 0) != (sq >= 0):
                t = sp / (sp - sq)
                out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
            if sq >= 0:
                out.append(q)
        if len(out) < 3:
            return []
    return out


def overlap(a, b):
    """(area, middle) where faces a and b overlap in one plane, or None."""
    (lo_a, hi_a), (lo_b, hi_b) = a[5], b[5]
    if any(lo_a[k] > hi_b[k] + EPS_D or lo_b[k] > hi_a[k] + EPS_D for k in range(3)):
        return None
    u, v = basis(a[3])
    pieces = [p for p in (clip(s, c) for s in triangles(a[2], u, v) for c in triangles(b[2], u, v)) if len(p) > 2]
    total = sum(area(p) for p in pieces)
    if total <= MIN_AREA:
        return None
    lift = lambda x, y: u * x + v * y + a[3] * a[4]  # a point of the overlap, on a's plane
    if max(abs(b[3].dot(lift(x, y)) - b[4]) for p in pieces for x, y in p) > EPS_D:
        return None  # the planes part over the overlap: they cross, they do not lie in one another
    mid = Vector((0.0, 0.0, 0.0))
    for p in pieces:
        k = area(p) / total
        mid += lift(sum(x for x, _ in p) / len(p), sum(y for _, y in p) / len(p)) * k
    return total, mid


hits = []
for key in sorted(groups):
    for dk in ((i, j, k, m) for i in (-1, 0, 1) for j in (-1, 0, 1) for k in (-1, 0, 1) for m in (-1, 0, 1)):
        other = tuple(key[n] + dk[n] for n in range(4))
        if other < key or other not in groups:
            continue  # each pair of buckets once
        A, B = groups[key], groups[other]
        for i, a in enumerate(A):
            for j in range(i + 1 if other == key else 0, len(B)):
                b = B[j]
                if a[0] == b[0] and a[1] == b[1]:
                    continue  # one shell
                found = overlap(a, b)
                if found:
                    facing = "".join(("+" if a[3][k] > 0 else "-") + "xyz"[k] for k in range(3) if abs(a[3][k]) > 0.5) or "slanted"
                    hits.append((a[0], b[0], round(found[0], 4), tuple(round(c, 2) for c in found[1]), "faces " + facing))
shown = sorted((h for h in hits if h[4] != "faces -z"), key=lambda h: -h[2])  # undersides left out
print(f"[coplanar] {len(hits)} overlapping same-direction face pairs from different shells; "
      f"{len(shown)} of them not facing straight down")
for h in shown if SHOW_ALL else shown[:40]:
    print("  ", h)
if not SHOW_ALL and len(shown) > 40:
    print(f"   ... and {len(shown) - 40} more (--all lists them)")
