"""Review only (round 3): measures the walk-through opening and the bone's seat on the exported GLB, outline counted.
  blender -b --factory-startup --python measure_opening.py -- <ABSOLUTE DigSiteArch.glb>
Opening: rays up from under the ground at every x in -6..6 and y across the whole depth (clear height), and rays
sideways from the middle at every z in 0..12 (clear width); then a vertex scan of the 12 x 12 rectangle.
Bone: the lowest point of each lower knob against the span's top (16.667) and the pillars' tops (17.333)."""
import sys

import bmesh
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

glb = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
bm = bmesh.new()
verts = {}
for ob in bpy.data.objects:
    if ob.type != "MESH" or "_Mark" in ob.name:
        continue
    me = ob.data
    world = [ob.matrix_world @ v.co for v in me.vertices]
    verts[ob.name] = world
    off = len(bm.verts)
    bvs = [bm.verts.new(q) for q in world]
    for p in me.polygons:
        try:
            bm.faces.new([bvs[i] for i in p.vertices])
        except ValueError:
            pass
bm.verts.ensure_lookup_table()
tree = BVHTree.FromBMesh(bm)


def frange(a, b, step):
    n = int(round((b - a) / step))
    return [a + (b - a) * i / n for i in range(n + 1)]


ys = frange(-4.3, 4.3, 0.05)
# clear height over |x| <= 6
low, at = 1e9, None
per_x = {}
for x in frange(-6.0, 6.0, 0.02):
    col = 1e9
    for y in ys:
        hit = tree.ray_cast(Vector((x, y, -1.0)), Vector((0, 0, 1)), 100.0)
        if hit[0] is not None and hit[0].z < col:
            col = hit[0].z
    per_x[round(x, 2)] = col
    if col < low:
        low, at = col, x
print(f"[opening] clear height over x -6..6 (all depths, outline counted): lowest {low:.3f} at x {at:+.2f}; at x -6 {per_x[-6.0]:.3f}, x +6 {per_x[6.0]:.3f}, x 0 {per_x[0.0]:.3f}")
# clear width over z 0..12
right, left, zr, zl = 1e9, -1e9, None, None
for z in frange(0.0, 12.0, 0.02):
    for y in ys:
        h = tree.ray_cast(Vector((0.0, y, z)), Vector((1, 0, 0)), 100.0)
        if h[0] is not None and h[0].x < right:
            right, zr = h[0].x, z
        h = tree.ray_cast(Vector((0.0, y, z)), Vector((-1, 0, 0)), 100.0)
        if h[0] is not None and h[0].x > left:
            left, zl = h[0].x, z
print(f"[opening] clear width over z 0..12 (all depths, outline counted): {right - left:.3f} (right side {right:.3f} at z {zr:.2f}, left side {left:.3f} at z {zl:.2f})")
inside = sum(1 for pts in verts.values() for q in pts if abs(q.x) < 6.0 and -0.5 < q.z < 12.0)
print(f"[opening] vertex scan: {inside} vertices inside |x| < 6, z < 12 (any depth)")
# the bone's seat
bone = next(v for k, v in verts.items() if k.endswith("_Bone"))
for side in (-1, 1):
    knob = [q for q in bone if side * q.x > 3.9]
    q = min(knob, key=lambda p: p.z)
    print(f"[bone] lower knob {'left' if side < 0 else 'right'}: lowest point z {q.z:.3f} at x {q.x:+.2f}: {16.6667 - q.z:+.3f} into the span's top (16.667)")
outline = next(v for k, v in verts.items() if k.endswith("_Outline"))
print(f"[bone] model top (painted meshes) {max(q.z for k, v in verts.items() if not k.endswith('_Outline') for q in v):.3f}; with the outline {max(q.z for q in outline):.3f}")
