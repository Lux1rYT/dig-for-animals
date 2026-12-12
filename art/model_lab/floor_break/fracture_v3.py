"""Floor break v3 pieces (VFX chat, 2026-12-07): the 24-sided pit floor broken into pieces, made in Blender.

Max (through the master chat): "Make it a little better, different sizes on the different blocks breaking and make
them in blender. Make some different shapes also and study them".

Each piece = a top SKIN (the floor's colour and material in Roblox, set per biome) over a darker SOIL body that tapers
to a rough underside. Cells come from a Voronoi split of the floor polygon; every edge is jagged by ONE displacement
field, so neighbours share the same broken edge and the pieces tile the floor exactly. Mixes (the study):
  A  even slabs: one cell size everywhere (the control)
  B  gradient slabs: small near the centre (where the shovel lands), big slabs at the rim
  C  gradient + shards + rocks: B, with the inner cells split into wedge shards and a ring of chunky rocks

  blender -b --factory-startup --python-exit-code 1 --python fracture.py -- <ABS out dir> <mix ...> [--render] [--export]

Coordinates: worked in Roblox axes (X, Y up, Z; north = -Z), written to Blender as (x, -z, y), so the GLB (Y up) comes
back into Roblox unchanged. Origin = the pit centre on the floor's top. 1 Blender unit = 1 stud.
--render: study renders (top at rest, heave far, heave close) per mix, PNGs in <out>/study/.
--export: <out>/FloorBreak_<mix>.glb (one object per mesh: Piece<NNN>_Skin / Piece<NNN>_Soil) and
          <out>/FloorBreak_<mix>.json (vertices and triangles per mesh, Roblox axes, for the test place's EditableMesh).
"""
import json
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

ARGS = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(ARGS[0])
MIXES = [a for a in ARGS[1:] if not a.startswith("--")]
RENDER = "--render" in ARGS
EXPORT = "--export" in ARGS

APOTHEM = 64 - 0.25  # the floor inside the pit wall (GameConfig.Pit.floorInset)
SIDES = 24
THICK = 4.0  # the slab (the game draws 4-stud plates: 16 read as pillars)
SKIN = 0.6  # the top skin's depth
SEAM = 0.05  # each piece is inset this much: hairline cracks at rest
JAG = 1.5  # studs: how far the broken edges wander
JAG_STEP = 2.0  # studs between the jagged edge's points (1.6 gave about 270 triangles a piece)

MIX = {
    "A": dict(spacing=(11.5, 11.5), power=1.0, seed=11),
    "B": dict(spacing=(5.0, 21.0), power=1.3, seed=11),
    "C": dict(spacing=(6.5, 21.0), power=1.3, shards=0.30, rocks=0.60, rock_chance=0.35, seed=11),
    # D: three size levels (the references: about 3 : 1.5 : 1, few big, many small), shards at the middle, rocks between
    # E: the pick (blind judges 2026-12-08: C 22, B 21, D 21, A 15 of 30), C with their fixes: chunkier shards at the
    # middle and no slivers (all three), about eight chunky rocks in the middle band (judge 1), a darker soil (judge 3)
    "E": dict(spacing=(6.5, 21.0), power=1.3, shards=0.26, max_shards=3, min_shard=4.0, rocks=0.62, rock_chance=0.6, seed=11, soil=0.42),
    "D": dict(bands=[(0.3, 5.0), (0.65, 10.5), (1.01, 21.0)], shards=0.18, rocks=0.45, rock_chance=0.4, seed=11),
}
FLOOR = (250, 181, 185)  # Blossom Valley's rose mud (the study's stand-in; Roblox sets each biome's colour)


# ---------------------------------------------------------------- 2D geometry (Roblox X, Z)
def polygon(apothem, sides):
    r = apothem / math.cos(math.pi / sides)
    out = []
    for i in range(sides):
        a = (i + 0.5) * 2 * math.pi / sides  # corners between the sides; side 0 is centred on north (-Z)
        out.append((math.sin(a) * r, -math.cos(a) * r))
    return out


def clip(poly, a, b, c):
    """Keep the part of poly where a*x + b*z <= c (Sutherland-Hodgman)."""
    out = []
    n = len(poly)
    for i in range(n):
        p, q = poly[i], poly[(i + 1) % n]
        fp, fq = a * p[0] + b * p[1] - c, a * q[0] + b * q[1] - c
        if fp <= 0:
            out.append(p)
        if (fp <= 0) != (fq <= 0):
            t = fp / (fp - fq)
            out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
    return out


def area(poly):
    s = 0
    for i in range(len(poly)):
        x1, z1 = poly[i]
        x2, z2 = poly[(i + 1) % len(poly)]
        s += x1 * z2 - x2 * z1
    return s / 2


def centroid(poly):
    a = area(poly)
    if abs(a) < 1e-9:
        return (sum(p[0] for p in poly) / len(poly), sum(p[1] for p in poly) / len(poly))
    cx = cz = 0
    for i in range(len(poly)):
        x1, z1 = poly[i]
        x2, z2 = poly[(i + 1) % len(poly)]
        k = x1 * z2 - x2 * z1
        cx += (x1 + x2) * k
        cz += (z1 + z2) * k
    return (cx / (6 * a), cz / (6 * a))


def seeds(mix, rng):
    """Dart throwing with a spacing that grows from the centre to the rim."""
    s0, s1 = mix.get("spacing", (0, 0))
    R = APOTHEM
    pts = [(rng.uniform(-1.5, 1.5), rng.uniform(-1.5, 1.5))]
    for _ in range(40000):
        r = R * math.sqrt(rng.random())
        a = rng.uniform(0, 2 * math.pi)
        p = (math.sin(a) * r, -math.cos(a) * r)
        if "bands" in mix:
            sp = next(s for edge, s in mix["bands"] if r / R < edge)
        else:
            sp = s0 + (s1 - s0) * (r / R) ** mix["power"]
        ok = True
        for q in pts:
            if (p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2 < (sp * 0.92) ** 2:
                ok = False
                break
        if ok:
            pts.append(p)
    return pts


def voronoi(pts, boundary):
    cells = []
    for i, s in enumerate(pts):
        poly = boundary[:]
        for j, t in enumerate(pts):
            if i == j:
                continue
            dx, dz = t[0] - s[0], t[1] - s[1]
            if dx * dx + dz * dz > 60 * 60:
                continue
            mx, mz = (s[0] + t[0]) / 2, (s[1] + t[1]) / 2
            poly = clip(poly, dx, dz, dx * mx + dz * mz)
            if len(poly) < 3:
                break
        if len(poly) >= 3 and abs(area(poly)) > 0.5:
            cells.append(poly)
    return cells


class Field:
    """One smooth 2D displacement field: shared edges move the same way in both cells, so they still meet."""

    def __init__(self, rng):
        self.waves = [(rng.uniform(0.08, 0.35), rng.uniform(0, 2 * math.pi), rng.uniform(0, 2 * math.pi), rng.uniform(0.4, 1.0)) for _ in range(6)]

    def at(self, x, z):
        dx = dz = 0
        for f, a, ph, w in self.waves:
            u = x * math.cos(a) + z * math.sin(a)
            v = -x * math.sin(a) + z * math.cos(a)
            dx += w * math.sin(u * f + ph)
            dz += w * math.cos(v * f * 1.3 + ph * 0.7)
        return dx / 3.2, dz / 3.2


def on_wall(p):
    r = math.hypot(*p)
    if r < APOTHEM * 0.95:
        return False
    step = 2 * math.pi / SIDES
    a = math.atan2(p[0], -p[1])
    k = round(a / step)
    return r * math.cos(a - k * step) > APOTHEM - 0.05


def jagged(poly, field):
    out = []
    n = len(poly)
    for i in range(n):
        p, q = poly[i], poly[(i + 1) % n]
        L = math.hypot(q[0] - p[0], q[1] - p[1])
        k = max(1, int(math.ceil(L / JAG_STEP)))
        for s in range(k):
            t = s / k
            x, z = p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t
            if not (on_wall((x, z)) and on_wall(p) and on_wall(q)):
                d = field.at(x, z)
                x, z = x + d[0] * JAG, z + d[1] * JAG
            out.append((x, z))
    return out


def inset(poly, d):
    c = centroid(poly)
    out = []
    for p in poly:
        v = (p[0] - c[0], p[1] - c[1])
        L = math.hypot(*v)
        f = max(0.0, 1 - d / max(L, 1e-6))
        out.append((c[0] + v[0] * f, c[1] + v[1] * f))
    return out


def split_shards(poly, rng, most=5, least_area=0.4):
    """A cell near the centre broken into wedge shards from a point near its middle; none thinner than a sliver."""
    for _ in range(6):
        out = _split(poly, rng, most)
        if all(abs(area(s)) >= least_area and 2 * abs(area(s)) / max(longest(s), 1e-6) >= 1.1 for s in out):
            return out
    return [poly]  # no clean split: the cell stays whole


def longest(poly):
    return max(math.hypot(poly[i][0] - poly[i - 1][0], poly[i][1] - poly[i - 1][1]) for i in range(len(poly)))


def _split(poly, rng, most):
    c = centroid(poly)
    c = (c[0] + rng.uniform(-0.6, 0.6), c[1] + rng.uniform(-0.6, 0.6))
    n = len(poly)
    k = rng.randint(3, max(3, most))
    cuts = sorted(rng.sample(range(n), min(k, n)))
    shards = []
    for i in range(len(cuts)):
        a, b = cuts[i], cuts[(i + 1) % len(cuts)]
        seq = []
        j = a
        while True:
            seq.append(poly[j])
            if j == b:
                break
            j = (j + 1) % n
        shard = [c] + seq
        if len(shard) >= 3 and abs(area(shard)) > 0.4:
            shards.append(shard)
    return shards


def pieces_for(mix_name):
    mix = MIX[mix_name]
    rng = random.Random(mix["seed"])
    field = Field(random.Random(mix["seed"] + 1))
    boundary = polygon(APOTHEM, SIDES)
    cells = voronoi(seeds(mix, rng), boundary)
    out = []
    for cell in cells:
        j = jagged(cell, field)
        if area(j) < 0:
            j = j[::-1]
        c = centroid(j)
        r = math.hypot(*c) / APOTHEM
        kind = "slab"
        if mix.get("shards") and r < mix["shards"] and abs(area(j)) > 6:
            shards = split_shards(j, rng, mix.get("max_shards", 5), mix.get("min_shard", 0.4))
            for s in shards:
                out.append(("shard" if len(shards) > 1 else "slab", s))
            continue
        if mix.get("rocks") and r < mix["rocks"] and rng.random() < mix.get("rock_chance", 0.45):
            kind = "rock"
        out.append((kind, j))
    return out


# ---------------------------------------------------------------- meshes
def to_b(x, y, z):
    return Vector((x, -z, y))  # Roblox (X, Y up, Z) -> Blender (X, -Y front, Z up)


def prism(name, poly, y_top, y_bot, taper, jitter, rng, bevel):
    bm = bmesh.new()
    c = centroid(poly)
    top = [bm.verts.new(to_b(p[0], y_top, p[1])) for p in poly]
    bot = []
    for p in poly:
        x = c[0] + (p[0] - c[0]) * taper + rng.uniform(-jitter, jitter)
        z = c[1] + (p[1] - c[1]) * taper + rng.uniform(-jitter, jitter)
        bot.append(bm.verts.new(to_b(x, y_bot + rng.uniform(-jitter, jitter) * 0.8, z)))
    n = len(poly)
    bm.faces.new(top)
    bm.faces.new(list(reversed(bot)))
    for i in range(n):
        a, b = i, (i + 1) % n
        bm.faces.new([top[b], top[a], bot[a], bot[b]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bm.calc_volume(signed=True) < 0:  # a jagged outline that folds can fool the normal fix (Piece052, 2026-12-08)
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    if bevel > 0:
        top_edges = [e for e in bm.edges if all(abs(v.co.z - y_top) < 1e-4 for v in e.verts)]
        bmesh.ops.bevel(bm, geom=top_edges, offset=bevel, segments=1, affect="EDGES", profile=0.5)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    return me


def build(mix_name):
    rng = random.Random(MIX[mix_name]["seed"] + 7)
    col = bpy.data.collections.new("Mix_" + mix_name)
    bpy.context.scene.collection.children.link(col)
    skin_mat = material("Skin", FLOOR)
    soil_mat = material("Soil", tuple(int(v * MIX[mix_name].get("soil", 0.55)) for v in FLOOR))
    made = []
    for i, (kind, poly) in enumerate(pieces_for(mix_name), 1):
        top = inset(poly, SEAM)
        c = centroid(top)
        name = f"Piece{i:03d}"
        thick = THICK * (1.35 if kind == "rock" else 1.0)
        bevel = 0.22 if kind == "rock" else 0.1
        soil_poly = inset(top, 0.12)
        skin = prism(name + "_Skin", top, 0.0, -SKIN, 0.97, 0.0, rng, bevel)
        soil = prism(name + "_Soil", soil_poly, -SKIN + 0.02, -thick, 0.62 if kind != "slab" else 0.78, 0.35 if kind == "rock" else 0.18, rng, 0)
        pivot = bpy.data.objects.new(name, None)
        pivot.location = to_b(c[0], 0, c[1])
        col.objects.link(pivot)
        for me, mat in ((skin, skin_mat), (soil, soil_mat)):
            me.materials.append(mat)
            ob = bpy.data.objects.new(me.name, me)
            col.objects.link(ob)
            ob.parent = pivot
            ob.matrix_parent_inverse = Matrix.Translation(-pivot.location)  # matrix_world is not evaluated yet here (identity): every piece was pushed out by its own centre a second time (2026-12-08)
        made.append({"name": name, "kind": kind, "pivot": pivot, "centre": c, "poly": top})
    return col, made


def material(name, rgb):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.diffuse_color = (*(srgb(v / 255) for v in rgb), 1)
    return m


def srgb(v):
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4


def triangles(col):
    n = 0
    for ob in col.objects:
        if ob.type == "MESH":
            n += len(ob.data.polygons)
    return n


# ---------------------------------------------------------------- the heave (the v2 motion at its apex)
def heave(made, k=1.0):
    for p in made:
        cx, cz = p["centre"]
        r = math.hypot(cx, cz)
        share = min(r / APOTHEM, 1)
        out = Vector((cx, cz)).normalized() if r > 1e-3 else Vector((0, -1))
        reach = max(math.hypot(q[0] - cx, q[1] - cz) for q in p["poly"])
        lift = (2.2 + (0.7 - 2.2) * share) * k
        tilt = math.radians((14 + (4 - 14) * share) * k) * (1.25 if p["kind"] != "slab" else 1)
        hinge = to_b(cx + out.x * reach, 0, cz + out.y * reach)
        axis = to_b(-out.y, 0, out.x)  # the tangent: the inner edge rises toward the centre
        m = Matrix.Translation(Vector((0, 0, lift))) @ Matrix.Translation(hinge) @ Matrix.Rotation(-tilt, 4, axis) @ Matrix.Translation(-hinge)
        p["pivot"].matrix_world = m @ Matrix.Translation(to_b(cx, 0, cz))


def collapse(made, seed=5):
    """A moment of the collapse: the middle has fallen furthest, every piece tumbling (shows the undersides)."""
    rng = random.Random(seed)
    for p in made:
        cx, cz = p["centre"]
        share = min(math.hypot(cx, cz) / APOTHEM, 1)
        drop = 4 + 22 * (1 - share) ** 1.4
        out = Vector((cx, cz)).normalized() if math.hypot(cx, cz) > 1e-3 else Vector((0, -1))
        axis = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-0.3, 0.3))).normalized()
        ang = math.radians(rng.uniform(20, 75) * (1.3 if p["kind"] != "slab" else 1))
        c = to_b(cx + out.x * 1.5, -drop, cz + out.y * 1.5)
        p["pivot"].matrix_world = Matrix.Translation(c) @ Matrix.Rotation(ang, 4, axis)


# ---------------------------------------------------------------- render
def scene_setup():
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sh = sc.display.shading
    sh.light = "STUDIO"
    sh.color_type = "MATERIAL"
    sh.show_shadows = True
    sh.shadow_intensity = 0.55
    sh.show_cavity = True
    sh.cavity_type = "BOTH"
    sc.display.light_direction = (0.45, -0.35, 0.82)
    sc.render.resolution_x, sc.render.resolution_y = 960, 600
    sc.render.film_transparent = False
    world = bpy.data.worlds.new("W")
    world.color = (0.62, 0.72, 0.82)
    sc.world = world
    # the biome under the floor: a pink-green ground far below and the pit wall
    ground = bpy.data.meshes.new("Below")
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=150)
    bm.to_mesh(ground)
    bm.free()
    gob = bpy.data.objects.new("Below", ground)
    gob.location = (0, 0, -40)
    ground.materials.append(material("BelowMat", (120, 70, 90)))
    sc.collection.objects.link(gob)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    return cam


def shoot(cam, path, loc, look, ortho=None, lens=35):
    cam.location = Vector(loc)
    d = Vector(look) - cam.location
    cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    if ortho:
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = ortho
    else:
        cam.data.type = "PERSP"
        cam.data.lens = lens
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def export(col, made, mix_name):
    # GLB: one object per mesh, named Piece<NNN>_Skin / _Soil, positioned in the pit (origin = the pit centre, top 0)
    for ob in bpy.context.scene.objects:
        ob.select_set(False)
    # a small octahedron centred on the origin (the pit centre on the floor's top): the game reads the set's position
    # from it, wherever the import lands
    if not bpy.data.objects.get("Origin"):
        bm = bmesh.new()
        pts = [bm.verts.new(v) for v in ((0.3, 0, 0), (-0.3, 0, 0), (0, 0.3, 0), (0, -0.3, 0), (0, 0, 0.3), (0, 0, -0.3))]
        for a, b, c in ((0, 2, 4), (2, 1, 4), (1, 3, 4), (3, 0, 4), (2, 0, 5), (1, 2, 5), (3, 1, 5), (0, 3, 5)):
            bm.faces.new((pts[a], pts[b], pts[c]))
        me = bpy.data.meshes.new("Origin")
        bm.to_mesh(me)
        bm.free()
        col.objects.link(bpy.data.objects.new("Origin", me))
    for ob in col.objects:
        if ob.type == "MESH":
            ob.select_set(True)
    path = os.path.join(OUT, f"FloorBreak_{mix_name}.glb")
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format="GLB", export_apply=True,
                              export_vertex_color="NONE", export_materials="EXPORT", export_yup=True)
    # JSON for the test place: per mesh its vertices (Roblox axes) and triangles, plus the piece's kind and centre
    data = []
    for p in made:
        entry = {"name": p["name"], "kind": p["kind"], "centre": [p["centre"][0], 0, p["centre"][1]], "meshes": {}}
        for ob in p["pivot"].children:
            me = ob.data
            mw = ob.matrix_world
            verts = []
            for v in me.vertices:
                w = mw @ v.co
                verts.append([round(w.x, 3), round(w.z, 3), round(-w.y, 3)])
            tris = [list(poly.vertices) for poly in me.polygons]
            entry["meshes"]["Skin" if ob.name.endswith("_Skin") else "Soil"] = {"v": verts, "t": tris}
        data.append(entry)
    with open(os.path.join(OUT, f"FloorBreak_{mix_name}.json"), "w") as f:
        json.dump(data, f, separators=(",", ":"))


def main():
    os.makedirs(OUT, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    cam = scene_setup() if RENDER else None
    report = {}
    for name in MIXES:
        for c in list(bpy.data.collections):
            if c.name.startswith("Mix_"):
                for ob in list(c.objects):
                    bpy.data.objects.remove(ob)
                bpy.data.collections.remove(c)
        col, made = build(name)
        kinds = {}
        for p in made:
            kinds[p["kind"]] = kinds.get(p["kind"], 0) + 1
        areas = sorted(abs(area(p["poly"])) for p in made)
        report[name] = {"pieces": len(made), "kinds": kinds, "triangles": triangles(col),
                        "area_small_median_big": [round(areas[len(areas) // 10]), round(areas[len(areas) // 2]), round(areas[-1 - len(areas) // 10])]}
        if EXPORT:
            export(col, made, name)
        if RENDER:
            d = os.path.join(OUT, "study")
            os.makedirs(d, exist_ok=True)
            shoot(cam, os.path.join(d, f"{name}_1_top.png"), (0, 0, 160), (0, 0, 0), ortho=136)
            heave(made)
            shoot(cam, os.path.join(d, f"{name}_2_heave.png"), (0, -95, 62), (0, -6, -2), lens=30)
            collapse(made)
            shoot(cam, os.path.join(d, f"{name}_3_close.png"), (8, -46, 26), (0, -4, -10), lens=30)
    print("[floorbreak] " + json.dumps(report))


main()
