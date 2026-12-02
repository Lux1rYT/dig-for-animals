"""Dig for Animals: voxel animals (the cube-built look Max chose on 2026-11-25; replaces the soft look of Q14).

    blender -b --factory-startup --python voxelize.py -- <src_root> <out_root> [Name[:cells] ...]

Turns each built animal (<src_root>/<Name>/<Name>.glb with its baked colour texture) into a voxel model:
  solid voxelisation (winding along X, 2x2 sub-rays so thin ears and fins survive)
  -> one colour per voxel, sampled from the painted texture and quantised to a small palette
  -> voxel eyes stamped from the spec (dark block, one white glint)
  -> greedy rectangles that ignore colour, with every voxel face baked into a texture atlas
     (so a whole animal is a few hundred to a few thousand triangles and one texture)
  -> GLB + atlas PNG (+ glow maps for animals with glowing voxels) + review renders + stats.
Vault notes used: "Meshing Voxels for Roblox - Greedy Meshing and Export", "Voxel Art - Studs Outlines and Style
Kits" (one grain per model, quantise to a palette, voxelise everything).
Paths must be absolute. Every animal starts from an empty factory scene, so never run this inside a scene you care about.
"""
import bpy, sys, os, json, math, time, traceback
from collections import deque
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
LIHFOLK = r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"
sys.path[:0] = [HERE, LIHFOLK]
import lihfolk_bpy as lf
import lihfolk_creature as lcr
import critter_specs
import voxel_config as VC
import showpieces

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
SRC, OUT = os.path.abspath(argv[0]), os.path.abspath(argv[1])
wanted = argv[2:] or list(critter_specs.ANIMALS)


# ------------------------------------------------------------------------------------------------ source
def load_source(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    lf.setup_scene()
    bpy.ops.import_scene.gltf(filepath=os.path.join(SRC, name, name + ".glb"))
    meshes = [o for o in bpy.data.objects if o.type == "MESH"]
    assert meshes, name
    bpy.ops.object.select_all(action="DESELECT")
    for o in meshes:
        o.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    if len(meshes) > 1:
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    me = ob.data
    me.calc_loop_triangles()
    verts = [v.co.copy() for v in me.vertices]
    tris = [tuple(t.vertices) for t in me.loop_triangles]
    uvl = me.uv_layers.active.data
    tri_uv = [[uvl[l].uv.copy() for l in t.loops] for t in me.loop_triangles]
    img = None
    for mat in me.materials:
        if mat and mat.use_nodes:
            for node in mat.node_tree.nodes:
                if node.type == "TEX_IMAGE" and node.image:
                    img = node.image
    assert img is not None, f"{name}: no colour texture"
    w, h = img.size
    px = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(px)
    px = px.reshape(h, w, 4)[:, :, :3]
    # The body is the largest connected island; the eye shells are the rest. Colour comes from the body alone.
    # (The exporter splits vertices along texture seams, so shells are found on welded positions, not raw indices.)
    parent = list(range(len(verts)))
    welded = {}
    for n, v in enumerate(verts):
        key = (round(v.x, 4), round(v.y, 4), round(v.z, 4))
        if key in welded:
            parent[n] = welded[key]
        else:
            welded[key] = n

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for a, b, c in tris:
        ra, rb, rc = find(a), find(b), find(c)
        parent[rb] = ra
        parent[rc] = ra
    count = {}
    for t in tris:
        r = find(t[0])
        count[r] = count.get(r, 0) + 1
    main = max(count, key=count.get)
    keep = [n for n, t in enumerate(tris) if find(t[0]) == main]
    islands = {}
    for n, v in enumerate(verts):
        r = find(n)
        if r != main:
            islands.setdefault(r, []).append(v)
    eyes = []
    for pts in islands.values():
        centre = sum(pts, Vector()) / len(pts)
        if centre.x > 0.02 and len(pts) >= 8:
            eyes.append((centre, max((p - centre).length for p in pts)))
    body_tris = [tris[n] for n in keep]
    body_uv = [tri_uv[n] for n in keep]
    return {"verts": verts, "tris": tris, "tri_uv": tri_uv, "bvh": BVHTree.FromPolygons(verts, tris), "tex": px,
            "body_tris": body_tris, "body_uv": body_uv, "body_bvh": BVHTree.FromPolygons(verts, body_tris), "eyes": eyes,
            "lo": Vector([min(v[i] for v in verts) for i in range(3)]), "hi": Vector([max(v[i] for v in verts) for i in range(3)])}


def sample(src, p):
    """Texture colour (sRGB 0..1) of the surface point nearest to p."""
    loc, nrm, idx, dist = src["body_bvh"].find_nearest(p)
    a, b, c = (src["verts"][i] for i in src["body_tris"][idx])
    v0, v1, v2 = b - a, c - a, loc - a
    d00, d01, d11, d20, d21 = v0.dot(v0), v0.dot(v1), v1.dot(v1), v2.dot(v0), v2.dot(v1)
    den = d00 * d11 - d01 * d01
    if abs(den) < 1e-12:
        v = w = 1 / 3
    else:
        v = (d11 * d20 - d01 * d21) / den
        w = (d00 * d21 - d01 * d20) / den
    u = 1 - v - w
    ua, ub, uc = src["body_uv"][idx]
    uv = ua * u + ub * v + uc * w
    tex = src["tex"]
    h, wd = tex.shape[:2]
    x = min(wd - 1, max(0, int((uv.x % 1.0) * wd)))
    y = min(h - 1, max(0, int((uv.y % 1.0) * h)))
    return tex[y, x], nrm


# ------------------------------------------------------------------------------------------------ voxels
def voxelise(src, cells, threshold):
    lo, hi = src["lo"], src["hi"]
    size = hi - lo
    c = max(size) / cells
    half = int(math.ceil(max(abs(lo.x), abs(hi.x)) / c + 0.2))
    nx = 2 * half
    x0 = -half * c
    ny = int(math.ceil(size.y / c)) + 2
    y0 = lo.y - c
    nz = int(math.ceil(size.z / c)) + 1
    z0 = lo.z
    cov = np.zeros((nx, ny, nz), dtype=np.float32)
    bvh = src["bvh"]
    d = Vector((1, 0, 0))
    sub = (0.25, 0.75)
    for j in range(ny):
        for k in range(nz):
            for sy in sub:
                for sz in sub:
                    y, z = y0 + (j + sy) * c, z0 + (k + sz) * c
                    o = Vector((x0 - 1.0, y, z))
                    hits = []
                    for _ in range(96):
                        loc, nrm, idx, dist = bvh.ray_cast(o, d)
                        if loc is None:
                            break
                        if abs(nrm.x) > 1e-6:
                            hits.append((loc.x, 1 if nrm.x < 0 else -1))
                        o = Vector((loc.x + 1e-5, y, z))
                    wind, start = 0, None
                    for x, s in hits:
                        before = wind
                        wind += s
                        if before <= 0 < wind:
                            start = x
                        elif before > 0 >= wind and start is not None:
                            i0 = max(0, int((start - x0) / c))
                            i1 = min(nx - 1, int((x - x0) / c))
                            for i in range(i0, i1 + 1):
                                a, b = x0 + i * c, x0 + (i + 1) * c
                                cov[i, j, k] += max(0.0, min(b, x) - max(a, start)) / c * 0.25
                            start = None
    occ = cov >= threshold
    occ |= occ[::-1, :, :]
    return occ, c, Vector((x0, y0, z0))


NEIGH = ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))


def largest_component(occ):
    seen = np.zeros_like(occ, dtype=bool)
    best = None
    nx, ny, nz = occ.shape
    for start in zip(*np.nonzero(occ)):
        if seen[start]:
            continue
        comp = [start]
        seen[start] = True
        q = deque([start])
        while q:
            i, j, k = q.popleft()
            for dx, dy, dz in NEIGH:
                a, b, c = i + dx, j + dy, k + dz
                if 0 <= a < nx and 0 <= b < ny and 0 <= c < nz and occ[a, b, c] and not seen[a, b, c]:
                    seen[a, b, c] = True
                    comp.append((a, b, c))
                    q.append((a, b, c))
        if best is None or len(comp) > len(best):
            best = comp
    out = np.zeros_like(occ)
    for cell in best:
        out[cell] = True
    return out


def fill_cavities(occ):
    pad = np.pad(occ, 1)
    outside = np.zeros_like(pad, dtype=bool)
    nx, ny, nz = pad.shape
    q = deque([(0, 0, 0)])
    outside[0, 0, 0] = True
    while q:
        i, j, k = q.popleft()
        for dx, dy, dz in NEIGH:
            a, b, c = i + dx, j + dy, k + dz
            if 0 <= a < nx and 0 <= b < ny and 0 <= c < nz and not pad[a, b, c] and not outside[a, b, c]:
                outside[a, b, c] = True
                q.append((a, b, c))
    return ~outside[1:-1, 1:-1, 1:-1]


def exposed(occ, axis, sign):
    """Mask of voxels whose face in direction (axis, sign) is open."""
    shifted = np.zeros_like(occ)
    src = [slice(None)] * 3
    dst = [slice(None)] * 3
    if sign > 0:
        src[axis], dst[axis] = slice(1, None), slice(None, -1)
    else:
        src[axis], dst[axis] = slice(None, -1), slice(1, None)
    shifted[tuple(dst)] = occ[tuple(src)]
    return occ & ~shifted


# ------------------------------------------------------------------------------------------------ colour
def kmeans(colours, k, rounds=14, seed=7):
    pts = colours.astype(np.float64)
    centres = [pts.mean(0)]
    for _ in range(1, k):  # farthest-first start: small accent colours (inner ears, noses) keep their own entry
        d2 = np.min([((pts - c) ** 2).sum(1) for c in centres], axis=0)
        centres.append(pts[int(d2.argmax())])
    centres = np.array(centres)
    for _ in range(rounds):
        d = ((pts[:, None, :] - centres[None, :, :]) ** 2).sum(2)
        lab = d.argmin(1)
        for i in range(k):
            if (lab == i).any():
                centres[i] = pts[lab == i].mean(0)
    d = ((pts[:, None, :] - centres[None, :, :]) ** 2).sum(2)
    return centres, d.argmin(1)


def hex_rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def colour_voxels(src, occ, c, origin, spec, cfg):
    """Returns {cell: rgb} for every surface voxel, plus the set of glowing cells."""
    surface = np.zeros_like(occ)
    for axis in range(3):
        for sign in (1, -1):
            surface |= exposed(occ, axis, sign)
    nx = occ.shape[0]
    cells = [cell for cell in zip(*np.nonzero(surface)) if cell[0] >= nx // 2]  # +X half; mirrored below
    raw = np.zeros((len(cells), 3))
    for n, (i, j, k) in enumerate(cells):
        p = origin + Vector(((i + 0.5) * c, (j + 0.5) * c, (k + 0.5) * c))
        col, nrm = sample(src, p)
        t1 = nrm.orthogonal().normalized()
        t2 = nrm.cross(t1).normalized()
        acc = np.array(col, dtype=np.float64)
        for off in (t1, -t1, t2, -t2):
            acc += sample(src, p + off * (c * 0.3))[0]
        raw[n] = acc / 5
    centres, lab = kmeans(raw, min(cfg["colours"], len(raw)))
    if cfg.get("recolour"):
        centres = np.array([cfg["recolour"](col) for col in centres])
    out, glow = {}, set()
    jitter = cfg["jitter"]
    for n, (i, j, k) in enumerate(cells):
        base = centres[lab[n]]
        step = ((i * 73856093) ^ (j * 19349663) ^ (k * 83492791)) % 3 - 1  # -1, 0 or 1: the hand-placed-cube look
        col = np.clip(base * (1 + jitter * step), 0, 1)
        is_glow = bool(cfg.get("glow") and cfg["glow"](base, (i - nx // 2 + 0.5) * c, origin.y + (j + 0.5) * c, origin.z + (k + 0.5) * c))
        for ii in (i, nx - 1 - i):
            out[(ii, j, k)] = base if is_glow else col
            if is_glow:
                glow.add((ii, j, k))
    # Eyes: a clean dark rectangle with one white glint, on the surface the eye looks out of (voxel art: features
    # are placed, not sampled). Size follows the spec's eye radius, in whole voxels.
    eye = spec.get("eyes")
    for at, radius in (src["eyes"] if eye and cfg.get("eyes", True) else []):
        dark = hex_rgb(cfg["eye_colour"]) if cfg.get("eye_colour") else (hex_rgb(spec["palette"]["eye_dark"]) if "palette" in spec else np.array([0.12, 0.08, 0.06]))
        eye_glow = cfg.get("eye_glow")
        look = Vector(eye["dir"])
        r = radius * cfg.get("eye_scale", 1.0)
        w = max(1, int(round(1.5 * r / c)))
        h = max(1, int(round(2.1 * r / c)))
        ny, nz = occ.shape[1], occ.shape[2]
        ic = int((at.x - origin.x) / c)
        jc = int((at.y - origin.y) / c)
        kc = int((at.z - origin.z) / c)
        k0 = min(max(kc - (h - 1) // 2, 0), nz - h)
        stamped = []
        if abs(look.y) >= abs(look.x):  # looks forward: drawn on the front of the head, kept off the centre line
            i0 = max(ic - (w - 1) // 2, nx // 2 + 1)
            for i in range(i0, min(i0 + w, nx)):
                for k in range(k0, k0 + h):
                    col = np.nonzero(occ[i, :, k])[0]
                    if len(col) and abs(int(col[0]) - jc) <= max(3, h):
                        stamped.append(((i, int(col[0]), k), i == min(i0 + w, nx) - 1 and k == k0 + h - 1))
        else:  # looks sideways: drawn on the outer side of the head
            j0 = min(max(jc - (w - 1) // 2, 0), ny - w)
            for j in range(j0, j0 + w):
                for k in range(k0, k0 + h):
                    col = np.nonzero(occ[nx // 2:, j, k])[0]
                    if len(col):
                        stamped.append(((nx // 2 + int(col[-1]), j, k), j == j0 and k == k0 + h - 1))
        for (i, j, k), is_glint in stamped:
            glint = is_glint and len(stamped) >= 3
            col = np.array([1.0, 1.0, 1.0]) if glint else (np.array(eye_glow) if eye_glow else dark)
            for ii in (i, nx - 1 - i):
                out[(ii, j, k)] = col
                glow.discard((ii, j, k))
                if eye_glow and not glint:
                    glow.add((ii, j, k))
    return out, glow, centres


# ------------------------------------------------------------------------------------------------ showpieces
def _vein(P, scale):
    x, y, z = P[:, 0] * scale, P[:, 1] * scale, P[:, 2] * scale
    return np.sin(1.7 * x + 1.3 * np.sin(1.1 * z)) + np.sin(1.3 * y + 1.7 * np.sin(0.9 * x)) + np.sin(1.9 * z + 1.1 * np.sin(1.3 * y))


def voxels_from_recipe(recipe, c, jitter):
    """Voxelises a showpiece straight from its shape field and colours it by the rules on its parts."""
    parts = recipe["parts"]
    names = [p["name"] for p in parts]
    assert len(set(names)) == len(names), "part names must be unique"
    field = lcr.Field({"parts": parts})
    lo, hi = field.bounds(pad=0.25)
    half = int(math.ceil(hi[0] / c)) + 1
    ny = int(math.ceil((hi[1] - lo[1]) / c)) + 2
    k_lo = int(math.floor(lo[2] / c))
    nz = int(math.ceil(hi[2] / c)) + 2 - k_lo
    origin = Vector((-half * c, lo[1] - c, k_lo * c))
    ii, jj, kk = np.meshgrid(np.arange(half), np.arange(ny), np.arange(nz), indexing="ij")
    P = np.column_stack([(ii.ravel() + 0.5) * c, origin.y + (jj.ravel() + 0.5) * c, origin.z + (kk.ravel() + 0.5) * c])
    solid = [n for n, p in enumerate(parts) if p.get("op") != "subtract"]
    inside = np.zeros(len(P), dtype=bool)
    nearest = np.zeros(len(P), dtype=np.int32)
    for s0 in range(0, len(P), 40000):
        chunk = P[s0:s0 + 40000]
        d, ds = field(chunk, parts=True)
        inside[s0:s0 + 40000] = d < 0.03  # a touch generous, so teeth and claws keep at least one voxel
        stack = np.stack([ds[names[n]] for n in solid])
        nearest[s0:s0 + 40000] = np.array(solid)[stack.argmin(0)]
    occ = np.zeros((2 * half, ny, nz), dtype=bool)
    occ[half:, :, :] = inside.reshape(half, ny, nz)
    occ[:half, :, :] = occ[half:, :, :][::-1, :, :]
    occ = fill_cavities(largest_component(occ))
    surface = np.zeros_like(occ)
    for axis in range(3):
        for sign in (1, -1):
            surface |= exposed(occ, axis, sign)
    near3 = nearest.reshape(half, ny, nz)
    cells = np.argwhere(surface[half:, :, :])
    pts = np.column_stack([(cells[:, 0] + 0.5) * c, origin.y + (cells[:, 1] + 0.5) * c, origin.z + (cells[:, 2] + 0.5) * c])
    part_of = near3[cells[:, 0], cells[:, 1], cells[:, 2]]
    pal = {k: hex_rgb(v) for k, v in recipe["palette"].items()}
    rgb = np.zeros((len(cells), 3))
    glows = np.zeros(len(cells), dtype=bool)
    for n in np.unique(part_of):
        part = parts[n]
        m = part_of == n
        q = pts[m]
        col = np.tile(pal[part["col"]], (len(q), 1))
        gl = np.full(len(q), bool(part.get("glow")))
        t = None
        if part["type"] in ("cone", "fin"):
            a = np.array(part["a"] if part["type"] == "cone" else part["root"], float)
            b = np.array(part["b"] if part["type"] == "cone" else part["tip"], float)
            t = np.clip(((q - a) @ (b - a)) / (b - a).dot(b - a), 0, 1)
        if "grad" in part and t is not None:
            key, steps = part["grad"]
            f = np.floor(t * steps) / max(steps - 1, 1)
            col = col + (pal[key] - col) * np.clip(f, 0, 1)[:, None]
        if "band" in part:
            key, period, duty, zmin = part["band"]
            on = (np.mod(q[:, 1] / period, 1.0) < duty) & (q[:, 2] > zmin)
            col[on] = pal[key]
        if "under" in part:
            key, zline = part["under"]
            col[q[:, 2] < zline] = pal[key]
        if "veins" in part:
            key, scale, width, vg = part["veins"]
            on = np.abs(_vein(q, scale)) < width
            col[on] = pal[key]
            gl[on] = gl[on] | vg
        if "ends" in part and t is not None:
            key, start, tg = part["ends"]
            on = t > start
            col[on] = pal[key]
            gl[on] = tg
        rgb[m] = col
        glows[m] = gl
    step = ((cells[:, 0] * 73856093) ^ (cells[:, 1] * 19349663) ^ (cells[:, 2] * 83492791)) % 3 - 1
    shaded = np.clip(rgb * (1 + jitter * step)[:, None], 0, 1)
    rgb = np.where(glows[:, None], rgb, shaded)
    colours, glow = {}, set()
    for n, (i, j, k) in enumerate(cells):
        for full in (half + int(i), half - 1 - int(i)):
            colours[(full, int(j), int(k))] = rgb[n]
            if glows[n]:
                glow.add((full, int(j), int(k)))
    return occ, origin, colours, glow, np.array(list(pal.values()))


# ------------------------------------------------------------------------------------------------ mesh + atlas
def greedy(occ, cap):
    """Rectangles of open voxel faces: (axis, sign, layer, a0, b0, w, h). Colour is ignored (the atlas carries it)."""
    rects = []
    for axis in range(3):
        ua, va = (axis + 1) % 3, (axis + 2) % 3
        for sign in (1, -1):
            open_faces = exposed(occ, axis, sign)
            for layer in range(occ.shape[axis]):
                mask = np.take(open_faces, layer, axis=axis)
                if ua > va:  # np.take keeps the remaining axes in index order: put them in (u, v) order
                    mask = mask.T
                mask = mask.copy()
                nu, nv = mask.shape
                for a in range(nu):
                    b = 0
                    while b < nv:
                        if not mask[a, b]:
                            b += 1
                            continue
                        h = 1
                        while b + h < nv and h < cap and mask[a, b + h]:
                            h += 1
                        w = 1
                        while a + w < nu and w < cap and mask[a + w, b:b + h].all():
                            w += 1
                        mask[a:a + w, b:b + h] = False
                        rects.append((axis, sign, layer, a, b, w, h))
                        b += h
    return rects


def pack(rects, px, gutter, size):
    """Shelf packing. Returns {rect index: (x, y)} in pixels, or None when it does not fit."""
    order = sorted(range(len(rects)), key=lambda n: (-rects[n][6], -rects[n][5]))
    x = y = gutter
    shelf = 0
    at = {}
    for n in order:
        w, h = rects[n][5] * px + gutter, rects[n][6] * px + gutter
        if x + w > size:
            x, y, shelf = gutter, y + shelf, 0
        if y + h > size:
            return None
        at[n] = (x, y)
        x += w
        shelf = max(shelf, h)
    return at


def build_mesh(name, occ, c, origin, colours, glow, cfg, out_dir):
    rects = greedy(occ, cfg["rect_cap"])
    gutter = 2
    choice = None
    for px, size in ((4, 128), (4, 256), (4, 512), (4, 1024), (3, 1024), (2, 1024)):
        at = pack(rects, px, gutter, size)
        if at is not None:
            choice = (px, size, at)
            break
    assert choice, f"{name}: atlas does not fit"
    px, size, at = choice
    mean = np.mean(list(colours.values()), axis=0)
    atlas = np.tile(mean, (size, size, 1))
    mask = np.zeros((size, size), dtype=np.float64)
    verts, faces, uvs = [], [], []
    for n, (axis, sign, layer, a0, b0, w, h) in enumerate(rects):
        ua, va = (axis + 1) % 3, (axis + 2) % 3
        X, Y = at[n]
        for da in range(-1, w + 1):  # one cell past each edge is the gutter: it repeats the edge colour
            for db in range(-1, h + 1):
                cell = [0, 0, 0]
                cell[axis] = layer
                cell[ua] = a0 + min(max(da, 0), w - 1)
                cell[va] = b0 + min(max(db, 0), h - 1)
                col = colours[tuple(cell)]
                xa = X + da * px if 0 <= da < w else (X - gutter if da < 0 else X + w * px)
                xb = X + (da + 1) * px if 0 <= da < w else (X if da < 0 else X + w * px + gutter)
                ya = Y + db * px if 0 <= db < h else (Y - gutter if db < 0 else Y + h * px)
                yb = Y + (db + 1) * px if 0 <= db < h else (Y if db < 0 else Y + h * px + gutter)
                xa, xb, ya, yb = max(xa, 0), min(xb, size), max(ya, 0), min(yb, size)
                atlas[ya:yb, xa:xb] = col
                mask[ya:yb, xa:xb] = 1.0 if tuple(cell) in glow else 0.0
        plane = origin[axis] + (layer + (1 if sign > 0 else 0)) * c
        corners = [(a0, b0), (a0 + w, b0), (a0 + w, b0 + h), (a0, b0 + h)]
        uvc = [(X, Y), (X + w * px, Y), (X + w * px, Y + h * px), (X, Y + h * px)]
        if sign < 0:
            corners, uvc = corners[::-1], uvc[::-1]
        base = len(verts)
        for (a, b), (u, v) in zip(corners, uvc):
            p = [0.0, 0.0, 0.0]
            p[axis] = plane
            p[ua] = origin[ua] + a * c
            p[va] = origin[va] + b * c
            verts.append(p)
            uvs.append((u / size, v / size))
        faces.append((base, base + 1, base + 2, base + 3))

    def save(arr, fname, rgb=True):
        img = bpy.data.images.new(fname, size, size, alpha=False)
        buf = np.ones((size, size, 4), dtype=np.float32)
        buf[:, :, :3] = arr if rgb else arr[:, :, None]
        img.pixels.foreach_set(buf.ravel())
        img.filepath_raw = os.path.join(out_dir, fname)
        img.file_format = "PNG"
        img.save()
        return img

    colour_img = save(atlas, f"{name}_Color.png")
    glow_img = None
    if glow:
        save(mask, f"{name}_EmissiveMask.png", rgb=False)
        glow_img = save(atlas * mask[:, :, None], f"{name}_Glow.png")

    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    uvl = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for li in poly.loop_indices:
            uvl.data[li].uv = uvs[me.loops[li].vertex_index]
    me.update()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = colour_img
    tex.interpolation = "Closest"
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.8
    if glow_img:
        em = nt.nodes.new("ShaderNodeTexImage")
        em.image = glow_img
        em.interpolation = "Closest"
        nt.links.new(em.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = cfg.get("glow_strength", 2.0)
    me.materials.append(mat)
    return ob, {"rects": len(rects), "tris": len(rects) * 2, "atlas_px": size, "px_per_voxel": px}


# ------------------------------------------------------------------------------------------------ review
def review(ob, out_dir, name, size=384, dark=False):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    try:
        sc.eevee.taa_render_samples = 32
    except Exception:
        pass
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    lo, hi = lcr._bounds_world([ob])
    ctr = (lo + hi) / 2
    rad = (hi - lo).length / 2
    if dark:
        lcr._world(sc, "#59627A", "#343A4A", 1.0)
    else:
        lcr._world(sc, "#EEF2F5", "#CDD6DD", 1.0)
    lcr._light(sc, "SUN", ctr + Vector((-3, -4, 7)), ctr, 2.6, (1.0, 0.97, 0.92))
    lcr._light(sc, "AREA", ctr + Vector((5, 3, 2)), ctr, 120, (1, 1, 1), 5.0)
    out = {}
    for key, d in (("front", (0, -1, 0.12)), ("three_quarter", (0.8, -1, 0.5)), ("side", (1, -0.05, 0.1)), ("back", (-0.7, 1, 0.5))):
        cam = lcr._cam(sc, ctr, d, rad * 3.4, lens=60)
        out[key] = lcr._render(sc, os.path.join(out_dir, f"{name}_lit_{key}.png"), (size, size))
        bpy.data.objects.remove(cam, do_unlink=True)
    return out


def build(name, cells=None):
    t0 = time.time()
    cfg = VC.config(name)
    out_dir = os.path.join(OUT, name)
    os.makedirs(out_dir, exist_ok=True)
    if name in showpieces.RECIPES:  # built straight in voxels, not converted from the soft model
        bpy.ops.wm.read_factory_settings(use_empty=True)
        lf.setup_scene()
        c = cfg["cell"]
        occ, origin, colours, glow, palette = voxels_from_recipe(showpieces.RECIPES[name](), c, cfg["jitter"])
        cells = max(occ.shape)
    else:
        spec = critter_specs.ANIMALS[name]
        cells = cells or cfg["cells"]
        src = load_source(name)
        occ, c, origin = voxelise(src, cells, cfg["threshold"])
        occ = fill_cavities(largest_component(occ))
        colours, glow, palette = colour_voxels(src, occ, c, origin, spec, cfg)
        for o in list(bpy.data.objects):  # the soft source is not part of the result
            bpy.data.objects.remove(o, do_unlink=True)
    ob, info = build_mesh(name, occ, c, origin, colours, glow, cfg, out_dir)
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    lf.set_origin(ob, "bottom")
    bpy.context.view_layer.update()
    glb = lf.export_glb(ob, os.path.join(out_dir, name + ".glb"))
    views = review(ob, out_dir, name, dark=bool(glow))
    lcr.compose([views["front"], views["three_quarter"], views["side"], views["back"]], 4, os.path.join(out_dir, name + "_sheet.png"))
    dims = [round(d, 3) for d in ob.dimensions]
    stats = {"name": name, "cells_long": cells, "cell_studs": round(c, 4), "grid": list(occ.shape), "voxels": int(occ.sum()),
             "surface_voxels": len(colours), "glow_voxels": len(glow), "dimensions_studs": dims, **info,
             "palette": [[round(float(x) * 255) for x in col] for col in palette], "glb": os.path.basename(glb),
             "seconds": round(time.time() - t0, 1)}
    with open(os.path.join(out_dir, name + "_stats.json"), "w", encoding="utf-8") as f:
        json.dump(stats, f, indent=2)
    return stats


results = []
for item in wanted:
    n, _, cells = item.partition(":")
    try:
        st = build(n, int(cells) if cells else None)
    except Exception as e:  # one bad animal must not stop the batch
        traceback.print_exc()
        st = {"name": n, "error": repr(e)}
    results.append(st)
    print("VOXEL", json.dumps({k: st.get(k) for k in ("name", "cells_long", "cell_studs", "voxels", "tris", "atlas_px", "px_per_voxel", "glow_voxels", "dimensions_studs", "error", "seconds")}))
with open(os.path.join(OUT, "_last_build.json"), "w", encoding="utf-8") as f:
    json.dump(results, f, indent=2)
done = [r["name"] for r in results if "error" not in r]
if done:
    paths = [os.path.join(OUT, n, f"{n}_lit_three_quarter.png") for n in done]
    lcr.compose(paths, min(len(paths), 4) if len(paths) <= 8 else 6, os.path.join(OUT, "_contact_last.png"))
