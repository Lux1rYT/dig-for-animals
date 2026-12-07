"""Measures the request's rules on the exported GLB (what Roblox gets). Usage:
  blender -b --factory-startup --python measure.py -- <ABSOLUTE file.glb> [x offset of the model in the pack]
Prints: size, the butt's z, the widest radius in the hand stretch, the cage bars' thickness, the smallest ring, and
the glow's share of the tool (pixels of an orthographic front and back view, and surface area)."""
import math
import sys

import bmesh
import bpy
import numpy as np

argv = sys.argv[sys.argv.index("--") + 1:]
path, dx = argv[0], float(argv[1]) if len(argv) > 1 else 0.0
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=path)
tris, shells = {}, {}
for ob in bpy.data.objects:
    if ob.type != "MESH":
        continue
    cls = ob.name.split("_", 1)[1]
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bm.transform(ob.matrix_world)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    for v in bm.verts:
        v.co.x -= dx
    tris[cls] = np.array([[tuple(v.co) for v in f.verts] for f in bm.faces])
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5)
    seen, parts = set(), []
    for v in bm.verts:
        if v in seen:
            continue
        stack, comp = [v], []
        seen.add(v)
        while stack:
            a = stack.pop()
            comp.append(a.co.copy())
            for e in a.link_edges:
                o = e.other_vert(a)
                if o not in seen:
                    seen.add(o)
                    stack.append(o)
        parts.append(np.array(comp))
    shells[cls] = parts
solid = np.concatenate([tris["Body"], tris["Glow"]])
everything = np.concatenate([solid, tris["Outline"]])
lo, hi = everything.reshape(-1, 3).min(0), everything.reshape(-1, 3).max(0)
print(f"[measure] size with outline: width {hi[0] - lo[0]:.3f} x depth {hi[1] - lo[1]:.3f} x height {hi[2] - lo[2]:.3f}")
s = solid.reshape(-1, 3)
print(f"[measure] without outline: z {s[:, 2].min():.3f} to {s[:, 2].max():.3f} (the butt at z = {s[:, 2].min():.3f}), x {s[:, 0].min():.3f} to {s[:, 0].max():.3f}")
worst = 0.0
for t in solid:
    for i in range(3):
        a, c = t[i], t[(i + 1) % 3]
        z0, z1 = max(min(a[2], c[2]), 3.3), min(max(a[2], c[2]), 4.2)
        if z0 > z1:
            continue
        for k in range(5):
            z = z0 + (z1 - z0) * k / 4
            f = 0.0 if abs(c[2] - a[2]) < 1e-9 else (z - a[2]) / (c[2] - a[2])
            p = a + (c - a) * min(max(f, 0.0), 1.0)
            worst = max(worst, math.hypot(p[0], p[1]))
print(f"[measure] hand stretch z 3.3-4.2: widest radius {worst:.3f} (limit 0.3)")
low = min(p[:, 2].min() for p in shells["Body"] + shells["Glow"] if np.abs(p[:, 0]).max() > 0.35 or np.abs(p[:, 1]).max() > 0.35)
print(f"[measure] lowest point of anything wider than the pole (the lantern's base): z {low:.3f} (the hand ends at 4.2)")
for p in shells["Body"]:
    ext = p.max(0) - p.min(0)
    cx = (p.max(0) + p.min(0)) / 2
    if ext[2] > 0.6 and ext[0] < 0.3 and ext[1] < 0.3 and abs(cx[0]) > 0.3:
        print(f"[measure] cage bar at x {cx[0]:+.3f} y {cx[1]:+.3f}: {ext[0]:.3f} across from the front, {ext[1]:.3f} deep, {ext[2]:.3f} long")
    elif ext[2] < 0.25 and abs(cx[0]) < 0.05 and ext[0] > 0.3:
        print(f"[measure] band on the pole at z {cx[2]:.2f}: {ext[2]:.3f} tall, radius {ext[1] / 2:.3f}")
    elif abs(ext[1] - 0.2) < 0.03 and 0.5 < ext[0] < 0.8:
        print(f"[measure] hanging ring at x {cx[0]:.2f} z {cx[2]:.2f}: {ext[0]:.3f} wide, {ext[1]:.3f} thick")


def area(t):
    return float(np.linalg.norm(np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]), axis=1).sum() / 2)


print(f"[measure] glow by surface area: {area(tris['Glow']):.3f} of {area(solid):.3f} studs2 = {100 * area(tris['Glow']) / area(solid):.1f}% (body and glow, no outline)")
PX = 100  # pixels per stud
W, H = int((hi[0] - lo[0]) * PX) + 4, int((hi[2] - lo[2]) * PX) + 4


def view(sign):
    """Orthographic view along Y (sign -1: from the front, the camera at -Y; +1: from behind). Returns id and depth maps."""
    depth = np.full((H, W), np.inf)
    ident = np.zeros((H, W), dtype=np.int8)
    for code, name in ((1, "Body"), (2, "Glow"), (3, "Outline")):
        for t in tris[name]:
            n = np.cross(t[1] - t[0], t[2] - t[0])
            facing = -n[1] * sign > 0  # toward the camera
            if name == "Outline":
                facing = not facing  # the shell is inside out: only its far side draws
            if not facing:
                continue
            x = (t[:, 0] - lo[0]) * PX + 2
            z = (t[:, 2] - lo[2]) * PX + 2
            d = t[:, 1] * (1 if sign < 0 else -1)
            x0, x1 = max(int(x.min()), 0), min(int(x.max()) + 1, W - 1)
            z0, z1 = max(int(z.min()), 0), min(int(z.max()) + 1, H - 1)
            if x1 < x0 or z1 < z0:
                continue
            gx, gz = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(z0, z1 + 1) + 0.5)
            den = (z[1] - z[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (z[0] - z[2])
            if abs(den) < 1e-12:
                continue
            l1 = ((z[1] - z[2]) * (gx - x[2]) + (x[2] - x[1]) * (gz - z[2])) / den
            l2 = ((z[2] - z[0]) * (gx - x[2]) + (x[0] - x[2]) * (gz - z[2])) / den
            l3 = 1 - l1 - l2
            inside = (l1 >= 0) & (l2 >= 0) & (l3 >= 0)
            dd = l1 * d[0] + l2 * d[1] + l3 * d[2]
            sub_d, sub_i = depth[z0:z1 + 1, x0:x1 + 1], ident[z0:z1 + 1, x0:x1 + 1]
            win = inside & (dd < sub_d)
            sub_d[win] = dd[win]
            sub_i[win] = code
    return ident


for label, sign in (("front", -1), ("back", 1)):
    ident = view(sign)
    tool, glow, line = int((ident > 0).sum()), int((ident == 2).sum()), int((ident == 3).sum())
    print(f"[measure] {label}: tool {tool / PX ** 2:.3f} studs2 (outline line {line / PX ** 2:.3f}), glow seen {glow / PX ** 2:.3f} studs2 = {100 * glow / tool:.1f}% of the tool, {100 * glow / (tool - line):.1f}% without the line")
    if sign < 0:
        z = int((4.9 - lo[2]) * PX) + 2  # a row through the window
        row, runs, start = ident[z], [], 0
        for i in range(1, W + 1):
            if i == W or row[i] != row[start]:
                runs.append((int(row[start]), round((i - start) / PX, 2)))
                start = i
        print("[measure] row at z 4.9, left to right (0 empty, 1 body, 2 glow, 3 line; studs): " + " ".join(f"{c}:{w}" for c, w in runs))
