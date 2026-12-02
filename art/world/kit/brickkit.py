"""Dig for Animals: the brick kit (Blender 5.x, headless).

A model is a `Piece`: a handful of meshes ("classes": Frame, Roof, Counter, Props, GlowOrange ...) built from closed
shells. On top of the shell builders of the shovel kit (tube, ring, plate, box, ball, crystal) it adds:

  brick()      a stud brick: bevelled box, real studs on top, painted studs on the upright faces, wood grain
  at()         everything built inside the block is moved by one matrix (a prop is built at the origin, then placed)
  the outline  a second, simpler copy of the big forms, pushed out and turned inside out: the dark line of the sheets
  the bake     one painted texture per mesh: flat colours, cel shadow, contact shadow, ink lines in the creases

Conventions: 1 unit = 1 stud, front = -Y, up = +Z, origin = middle of the footprint on the ground.
Every number that can be tuned is in kit_config.py.
"""
import colorsys
import math
import os
import sys
from contextlib import contextmanager

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.path.normpath(os.path.join(HERE, "..", "..", "..", "tools", "blender"))
LIHFOLK = r"C:\Users\Bruh\.claude\plugins\cache\lihfolk\lihfolk\2.5.0\skills\roblox-blender-modeling\scripts"
for _p in (HERE, TOOLS, LIHFOLK):
    if _p not in sys.path:
        sys.path.insert(0, _p)
import kit_config as C  # noqa: E402
import lihfolk_bpy as lf  # noqa: E402
import shovel_kit as K  # noqa: E402

HULL = "~hull"  # the class that collects the outline's source shells
rot, move = K.rot, K.move
SHADES = {  # name: (value factor, saturation factor)
    "LIGHT": (1.14, 0.90),
    "SIDE": (0.82, 1.06),
    "DARK": (0.64, 1.10),
    "DEEP": (0.46, 1.12),
}


# ---------------------------------------------------------------------------------------------- colours
def col(name, shade=None):
    """A palette colour by name, as a colour expression ("#6F5636" or "#6F5636~SIDE")."""
    h = C.PALETTE[name] if not name.startswith("#") else name
    return h if shade is None else f"{h}~{shade.upper()}"


def shaded(expr, shade):
    """The same colour expression with another shade."""
    return expr.split("~")[0] + "~" + shade.upper()


def resolve(expr):
    """Colour expression -> sRGB (r, g, b), 0 to 1."""
    h, _, shade = expr.partition("~")
    rgb = K.hex_rgb(h)
    if shade == "INK":
        return K.hex_rgb(C.OUTLINE["colour"])
    if shade:
        vf, sf = SHADES[shade]
        hh, s, v = colorsys.rgb_to_hsv(*rgb)
        rgb = colorsys.hsv_to_rgb(hh, min(1.0, s * sf), min(1.0, v * vf))
    return rgb


def lin(c):
    return tuple((v / 12.92) if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c)


def scale(sx, sy=None, sz=None):
    sy = sx if sy is None else sy
    sz = sx if sz is None else sz
    return Matrix.Diagonal((sx, sy, sz, 1.0))


def placement(x=0.0, y=0.0, z=0.0, yaw=0.0, size=1.0, tilt=0.0, roll=0.0):
    """Where a prop goes: position, turn round the vertical (degrees), size, lean forward/back (tilt, round X) and
    sideways (roll, round Y)."""
    return move(x, y, z) @ rot("Z", yaw) @ rot("X", tilt) @ rot("Y", roll) @ scale(size)


# ---------------------------------------------------------------------------------------------- the piece
class Piece(K.Shovel):
    def __init__(self, name, outline=True):
        self.id = self.name = self.key = name
        self.tier, self.band = 0, ""
        self.bms, self.meta = {}, {}
        self.symmetric = False
        self.outline = C.OUTLINE["colour"] if outline else None
        self.stud_groups = {}  # colour of a real stud's top -> group number (one shared texture stamp per group)
        self.boxes = []  # collision boxes for the manifest: {"name", "centre", "size"}
        self.sockets = {}  # named points (prompt, sign, light ...) for the manifest
        self.glow = {}  # class -> hex, for the manifest (Neon parts)
        self._no_outline = 0  # > 0 inside a no_outline() block

    # ---------------------------------------------------------------- plumbing
    def bm(self, cls):
        if cls not in self.bms:
            b = bmesh.new()
            b.faces.layers.int.new("col")
            b.faces.layers.int.new("tag")  # 0 = plain face; -1 = hidden face; 4 * group + 1 / 2 / 3 = top / side / bottom of a real stud
            # r, g: place on the stud grid; b: 2 = painted studs; a: 2 = wood grain along r, 3 = along g.
            # bmesh fills a new float colour layer with ones, so 1 (a shell that never set it) means "nothing".
            b.loops.layers.float_color.new("studuv")
            b.edges.layers.int.new("soft")
            if cls == HULL:
                b.verts.layers.float.new("w")
            self.bms[cls] = b
        return self.bms[cls]

    @contextmanager
    def at(self, mat):
        """Everything built inside the block is moved by `mat` afterwards (blocks may be nested)."""
        before = {cls: set(b.verts) for cls, b in self.bms.items()}
        yield
        for cls, b in self.bms.items():
            old = before.get(cls, ())
            for v in b.verts:
                if v not in old:
                    v.co = mat @ v.co

    @contextmanager
    def no_outline(self):
        """Nothing built inside the block gets an outline (small things far from the eye: the line costs as many
        triangles again and nobody sees it)."""
        self._no_outline += 1
        yield
        self._no_outline -= 1

    def _to_hull(self, builder, *args, width=None, **kw):
        """Runs a shell builder into the outline's source instead of a mesh class."""
        if not self.outline or self._no_outline:
            return
        b = self.bm(HULL)
        layer = b.verts.layers.float["w"]
        before = set(b.verts)
        builder(self, *args, cls=HULL, **kw)
        w = C.OUTLINE["width"] if width is None else width
        for v in b.verts:
            if v not in before:
                v[layer] = w

    def _colour(self, faces, b, expr):
        layer = b.faces.layers.int["col"]
        index = K.cell(expr)
        for f in faces:
            f[layer] = index

    # ---------------------------------------------------------------- shells with an outline
    def box(self, c, size, colour, cls="Props", bevel=None, mat=None, hull=True, hull_w=None):
        """A box with its middle at c. mat turns it round its own middle."""
        bv = C.BEVEL_SMALL if bevel is None else bevel
        m = move(*c) @ (mat or Matrix.Identity(4))
        faces = K.Shovel.box(self, (0, 0, 0), size, colour, cls, bv, m)
        if hull:
            self._to_hull(K.Shovel.box, (0, 0, 0), size, None, bevel=0.0, mat=m, width=hull_w)
        return faces

    def tube(self, pts, radii, colour, cls="Props", n=8, closed=False, squash=(1, 1), caps=True, mat=None, hull=True, hull_w=None, hull_n=None):
        """A round tube along a path; with two points and two radii it is a cylinder or a cone, with more a lathe."""
        faces = K.Shovel.tube(self, pts, radii, colour, cls, n, closed, squash, caps, mat)
        if hull and cls != HULL:
            self._to_hull(K.Shovel.tube, pts, radii, None, n=hull_n or n, closed=closed, squash=squash, caps=caps, mat=mat, width=hull_w)
        return faces

    def ring(self, c, R, r, colour, cls="Props", axis="Y", n=6, m=12, arc=None, squash=(1, 1), mat=None, sx=1.0, hull=True, hull_w=None):
        """A torus (or an arc of one, arc=(from, to) degrees) in the plane across the axis. sx stretches it sideways."""
        a0, a1 = arc or (0, 360)
        closed = arc is None
        steps = m if closed else max(3, int(m * (a1 - a0) / 360) + 1)
        pts = []
        for i in range(steps):
            a = math.radians(a0 + (a1 - a0) * (i / (steps if closed else steps - 1)))
            ca, sa = math.cos(a) * R * sx, math.sin(a) * R
            pts.append(Vector(c) + Vector({"Y": (ca, 0, sa), "Z": (ca, sa, 0), "X": (0, ca, sa)}[axis]))
        return self.tube(pts, r, colour, cls, n=n, closed=closed, squash=squash, mat=mat, hull=hull, hull_w=hull_w)

    def plate(self, outline, t, colour, cls="Props", bevel=0.03, y=0.0, fn=None, mat=None, hull=True, hull_w=None):
        """A flat piece cut from a closed (x, z) outline, t thick along Y."""
        faces = K.Shovel.plate(self, outline, t, colour, cls, bevel, y, fn, mat)
        if hull:
            self._to_hull(K.Shovel.plate, outline, t, None, bevel=0.0, y=y, fn=fn, mat=mat, width=hull_w)
        return faces

    def flat(self, outline, t, colour, cls="Props", z=0.0, bevel=0.03, hull=True, hull_w=None):
        """A flat piece cut from a closed (x, y) outline, t thick along Z, its middle at height z."""
        with self.at(move(0, 0, z) @ rot("X", -90)):
            return self.plate(outline, t, colour, cls, bevel, hull=hull, hull_w=hull_w)

    def ball(self, c, r, colour, cls="Props", u=10, v=6, mat=None, hull=True, hull_w=None):
        faces = K.Shovel.ball(self, c, r, colour, cls, u, v, mat)
        if hull:
            self._to_hull(K.Shovel.ball, c, r, None, u=max(6, u - 2), v=max(4, v - 1), mat=mat, width=hull_w)
        return faces

    def crystal(self, base, tip, r, cols, cls="Props", sides=6, shoulder=0.7, base_r=0.55, flat=1.0, back=0.0, hull=True, hull_w=None):
        faces = K.Shovel.crystal(self, base, tip, r, cols, cls, sides, shoulder, base_r, flat, back)
        if hull:
            self._to_hull(K.Shovel.crystal, base, tip, r, ["#000000"], sides=sides, shoulder=shoulder, base_r=base_r, flat=flat, back=back, width=hull_w)
        return faces

    def cyl(self, base, top, r, colour, cls="Props", n=10, r2=None, hull=True, hull_w=None):
        """A cylinder (or a cone frustum with r2) from base to top."""
        return self.tube([base, top], [r, r if r2 is None else r2], colour, cls, n=n, hull=hull, hull_w=hull_w)

    def lathe(self, profile, colour, cls="Props", n=10, centre=(0, 0), hull=True, hull_w=None):
        """Turns a profile [(radius, z), ...] round the vertical through `centre` (pots, buckets, barrels, bowls)."""
        pts = [(centre[0], centre[1], z) for r, z in profile]
        return self.tube(pts, [r for r, z in profile], colour, cls, n=n, hull=hull, hull_w=hull_w)

    # ---------------------------------------------------------------- more shells
    def mound(self, c, size, colour, cls="Props", n=8, seed=0, lump=0.14, hull=True, hull_w=None, profile=((0.0, 1.0), (0.38, 0.86), (0.72, 0.56), (0.93, 0.24))):
        """A lumpy heap (dirt, sand, hay, coals, a rock): a low dome with its base at c, `size` = (width, depth,
        height). profile: (height share, radius share) of each ring. The same seed gives the same heap."""
        import random as _random
        rng = _random.Random(seed)
        b, st = self._begin(cls)
        cx, cy, cz = c
        w, d, h = size
        rings = []
        for hz, hr in profile:
            ring = []
            for k in range(n):
                a = 2 * math.pi * (k + 0.5 * (len(rings) % 2)) / n
                r = hr * (1 + rng.uniform(-lump, lump))
                ring.append(b.verts.new((cx + math.cos(a) * r * w / 2, cy + math.sin(a) * r * d / 2, cz + hz * h * (1 + (rng.uniform(-lump, lump) if hz > 0 else 0)))))
            rings.append(ring)
        top = b.verts.new((cx + rng.uniform(-0.1, 0.1) * w, cy + rng.uniform(-0.1, 0.1) * d, cz + h))
        for A, B in zip(rings, rings[1:]):
            for k in range(n):
                k2 = (k + 1) % n
                b.faces.new((A[k], A[k2], B[k2], B[k]))
        for k in range(n):
            b.faces.new((rings[-1][k], rings[-1][(k + 1) % n], top))
        b.faces.new(list(reversed(rings[0])))
        faces = self._end(cls, st, colour)
        if hull and cls != HULL:
            self._to_hull(Piece.mound, c, size, None, n=n, seed=seed, lump=lump, hull=False, profile=profile, width=hull_w)
        return faces

    def leaf(self, at, along, up, length, width, colour, cls="Props", thick=0.1):
        """A pointed leaf: a flat diamond with a raised middle. at = where it grows from, along = where it points,
        up = the side its face looks to."""
        b, st = self._begin(cls)
        at, along, up = Vector(at), Vector(along).normalized(), Vector(up).normalized()
        side = along.cross(up).normalized()
        tip, mid = at + along * length, at + along * length * 0.45
        ring = [at, mid + side * width / 2, tip, mid - side * width / 2]
        vs = [b.verts.new(q) for q in ring]
        top, bottom = b.verts.new(mid + up * thick * 0.6), b.verts.new(mid - up * thick * 0.4)
        for k in range(4):
            b.faces.new((vs[k], vs[(k + 1) % 4], top))
            b.faces.new((vs[(k + 1) % 4], vs[k], bottom))
        return self._end(cls, st, colour)

    def hull_box(self, c, size, mat=None, width=None):
        """An outline of its own: a plain box round a prop made of many small parts (give those hull=False)."""
        self._to_hull(K.Shovel.box, (0, 0, 0), size, None, bevel=0.0, mat=move(*c) @ (mat or Matrix.Identity(4)), width=width)

    def hull_tube(self, pts, radii, n=6, width=None, squash=(1, 1)):
        """An outline of its own along a path (see hull_box)."""
        self._to_hull(K.Shovel.tube, pts, radii, None, n=n, squash=squash, width=width)

    # ---------------------------------------------------------------- the stud brick
    def brick(self, lo, size, colour, cls="Frame", studs=True, decals="sides", grain=None, bevel=None, hull=True,
              skip=None, stud_colour=None, edge=True, hull_w=None, hide=(), stud_faces=("+z",)):
        """An axis-aligned brick from the corner `lo`, `size` studs big.
        studs   studs on the top face (whole numbers of studs only): painted, or modelled when
                kit_config.STUD["real"] is on; then skip(i, j) leaves cells out and stud_colour is a colour or
                a function (i, j) -> colour
        decals  which faces get painted studs: "sides", "all", "none" or a set of "+x" "-x" "+y" "-y" "+z" "-z"
                (the top face of a brick with real studs always gets the ring and shadow under each stud)
        grain   "x", "y" or "z": wood grain along that axis
        edge    bevel faces are painted lighter on top edges and darker on the others (the brick's edge line)
        hide    faces nobody will ever see (they lie against another brick): they get no room in the texture
        stud_faces  the faces that carry the studs when they are modelled ("+z" is the top; a flap adds "-y")"""
        b, st = self._begin(cls)
        lo, size = Vector(lo), Vector(size)
        vs = bmesh.ops.create_cube(b, size=1.0)["verts"]
        for v in vs:
            v.co = Vector((lo.x + (v.co.x + 0.5) * size.x, lo.y + (v.co.y + 0.5) * size.y, lo.z + (v.co.z + 0.5) * size.z))
        bv = C.BEVEL if bevel is None else bevel
        if bv > 0:
            edges = list({e for v in vs for e in v.link_edges})
            bmesh.ops.bevel(b, geom=edges, offset=min(bv, min(size) * 0.3), segments=1, profile=0.5, affect="EDGES")
        faces = [f for f in b.faces if f not in st[2]]
        whole = [abs(s - round(s)) < 1e-3 and s > 0.99 for s in size]
        if decals == "sides":
            wanted = {"+x", "-x", "+y", "-y"}
        elif decals == "all":
            wanted = {"+x", "-x", "+y", "-y", "+z"}
        elif decals in ("none", None):
            wanted = set()
        else:
            wanted = set(decals)
        if studs and whole[0] and whole[1]:
            wanted.add("+z")  # painted studs; under real studs only their ring and shadow show
        col_l, uv_l, tag_l = b.faces.layers.int["col"], b.loops.layers.float_color["studuv"], b.faces.layers.int["tag"]
        index = {key: K.cell(shaded(colour, key) if key else colour) for key in ("", "LIGHT", "SIDE", "DARK")}
        for f in faces:
            f.normal_update()
            n = f.normal
            k = max(range(3), key=lambda a: abs(n[a]))
            if abs(n[k]) < 0.99:  # a bevel face
                f[col_l] = index[""] if not edge else index["LIGHT"] if n.z > 0.3 else index["DARK"] if n.z < -0.3 else index["SIDE"]
                continue
            f[col_l] = index[""]
            name = ("+" if n[k] > 0 else "-") + "xyz"[k]
            if name in hide:
                f[tag_l] = -1
            ua, va = ((1, 2), (0, 2), (0, 1))[k]
            flag = 2.0 if (name in wanted and whole[ua] and whole[va]) else 0.0
            g = 0.0
            if grain:
                ga = "xyz".index(grain)
                g = 2.0 if ga == ua else 3.0 if ga == va else 0.0
            for loop in f.loops:
                p = loop.vert.co - lo
                loop[uv_l] = (p[ua], p[va], flag, g)
        if C.STUD["real"] and studs:
            for name in stud_faces:
                k = "xyz".index(name[1])
                ua, va = ((1, 2), (0, 2), (0, 1))[k]
                if whole[ua] and whole[va]:
                    wanted.add(name)
                    self._studs(b, lo, size, colour, stud_colour or colour, skip, name)
        self._end(cls, st, None)
        if hull:
            self._to_hull(K.Shovel.box, (0, 0, 0), tuple(size), None, bevel=0.0, mat=move(*(lo + size / 2)), width=hull_w)
        return faces

    def stud_map(self, faces, cls, origin=(0.0, 0.0), painted=True, grain=None, facing=0.9, look="+z", unit=1.0):
        """Puts faces of any shell on the stud grid, so they get painted studs (or grain): every face of `faces`
        that looks along `look` in the frame it was just built in: "+z" up, "-y" to the front, "+y" to the back,
        "+x", "-x", or without a sign ("y") both ways. Which side a face is on is taken from where it lies among
        the faces given, because a shell's winding is only put right when the mesh is made.
        origin: where a grid corner lies, in the face's two in-plane axes; unit: the size of one stud there;
        grain: None, "u" or "v" (wood grain along the first or the second in-plane axis)."""
        b = self.bm(cls)
        uv_l = b.loops.layers.float_color["studuv"]
        k = "xyz".index(look[-1])
        sign = 0.0 if len(look) == 1 else (1.0 if look[0] == "+" else -1.0)
        ua, va = ((1, 2), (0, 2), (0, 1))[k]
        faces = [f for f in faces if f.is_valid]
        if not faces:
            return
        mid = sum((f.calc_center_median()[k] for f in faces)) / len(faces)
        flag = 2.0 if painted else 0.0
        g = {None: 0.0, "u": 2.0, "v": 3.0}[grain]
        for f in faces:
            f.normal_update()
            if abs(f.normal[k]) > facing and (sign == 0.0 or (f.calc_center_median()[k] - mid) * sign > 0):
                for loop in f.loops:
                    loop[uv_l] = ((loop.vert.co[ua] - origin[0]) / unit, (loop.vert.co[va] - origin[1]) / unit, flag, g)

    def _studs(self, b, lo, size, colour, cap_colour, skip, face="+z"):
        """Modelled studs on one face of a brick: closed low cylinders, one per stud of the grid."""
        S = C.STUD
        n, R = S["sides"], S["radius"]
        k = "xyz".index(face[1])
        sign = 1.0 if face[0] == "+" else -1.0
        ua, va = ((1, 2), (0, 2), (0, 1))[k]
        axis = [Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))]
        nrm, u, v = axis[k] * sign, axis[ua], axis[va]
        if u.cross(v).dot(nrm) < 0:
            u = -u
        base = Vector(lo)
        base[k] += size[k] if sign > 0 else 0.0
        col_l, tag_l = b.faces.layers.int["col"], b.faces.layers.int["tag"]
        uv_l, soft_l = b.loops.layers.float_color["studuv"], b.edges.layers.int["soft"]
        ring = [(math.cos(2 * math.pi * (i + 0.5) / n), math.sin(2 * math.pi * (i + 0.5) / n)) for i in range(n)]
        for i in range(int(round(size[ua]))):
            for j in range(int(round(size[va]))):
                if skip and face == "+z" and skip(i, j):
                    continue
                centre = base.copy()
                centre[ua] += (i + 0.5) * S["pitch"]
                centre[va] += (j + 0.5) * S["pitch"]
                cap = cap_colour(i, j) if (callable(cap_colour) and face == "+z") else (colour if callable(cap_colour) else cap_colour)
                group = self.stud_groups.setdefault(cap.upper(), len(self.stud_groups))
                cap_i, side_i = K.cell(cap), K.cell(shaded(cap, "SIDE"))
                bot = [b.verts.new(centre + (u * c + v * s_) * R - nrm * S["sink"]) for c, s_ in ring]
                top = [b.verts.new(centre + (u * c + v * s_) * R + nrm * S["height"]) for c, s_ in ring]
                for q in range(n):
                    q2 = (q + 1) % n
                    f = b.faces.new((bot[q], bot[q2], top[q2], top[q]))
                    f[col_l], f[tag_l] = side_i, 4 * group + 2
                    for loop, uv in zip(f.loops, ((q / n, 0.0), ((q + 1) / n, 0.0), ((q + 1) / n, 1.0), (q / n, 1.0))):
                        loop[uv_l] = (uv[0], uv[1], 0.0, 0.0)
                    b.edges.get((bot[q], top[q]))[soft_l] = 1
                f = b.faces.new(top)
                f[col_l], f[tag_l] = cap_i, 4 * group + 1
                for loop, (c, s_) in zip(f.loops, ring):
                    loop[uv_l] = (0.5 + 0.5 * c, 0.5 + 0.5 * s_, 0.0, 0.0)
                f = b.faces.new(list(reversed(bot)))
                f[col_l], f[tag_l] = side_i, 4 * group + 3
                for loop in f.loops:
                    loop[uv_l] = (0.5, 0.5, 0.0, 0.0)

    # ---------------------------------------------------------------- output
    def objects(self, collection, smooth_deg=None):
        """Turns each class into a mesh object (<Piece>_<Class>), then the outline and the two marks.
        Returns {class: object}."""
        out = {}
        for cls, b in self.bms.items():
            if cls != HULL:
                out[cls] = self._mesh_object(cls, b, collection, C.SMOOTH_DEG if smooth_deg is None else smooth_deg)
        if self.outline and HULL in self.bms and len(self.bms[HULL].faces):
            out["Outline"] = self._outline_object(collection)
        # Two tiny cubes: the stand's origin and a point C.MARKS["front"] studs in front of it. Studio reads where the
        # stand stands and which way it faces from the two parts' positions, whatever the importer does to the axes.
        for name, at in (("MarkO", (0, 0, 0)), ("MarkF", (0, -C.MARKS["front"], 0))):
            b = bmesh.new()
            bmesh.ops.create_cube(b, size=K.MARK, matrix=move(*at))
            me = bpy.data.meshes.new(f"{self.id}_{name}")
            b.to_mesh(me)
            b.free()
            ob = bpy.data.objects.new(me.name, me)
            collection.objects.link(ob)
            ob.hide_render = True
            out[name] = ob
        return out

    def _mesh_object(self, cls, b, collection, smooth_deg):
        b.normal_update()
        ngons = [f for f in b.faces if len(f.verts) > 4]
        if ngons:
            bmesh.ops.triangulate(b, faces=ngons)
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        for f in b.faces:
            f.smooth = True
        me = bpy.data.meshes.new(f"{self.id}_{cls}")
        b.to_mesh(me)
        n = len(me.polygons)
        cells = np.zeros(n, dtype=np.int32)
        me.attributes["col"].data.foreach_get("value", cells)
        totals = np.zeros(n, dtype=np.int32)
        me.polygons.foreach_get("loop_total", totals)
        table = np.array([[*lin(resolve(h)), 1.0] for h in K.PALETTE], dtype=np.float32)
        paint = me.color_attributes.new("paint", "BYTE_COLOR", "CORNER")
        paint.data.foreach_set("color", np.repeat(table[cells], totals, axis=0).ravel())
        me.set_sharp_from_angle(angle=math.radians(smooth_deg))
        soft, sharp = me.attributes.get("soft"), me.attributes.get("sharp_edge")
        if soft is not None and sharp is not None:
            flags = np.zeros(len(me.edges), dtype=np.int32)
            soft.data.foreach_get("value", flags)
            keep = np.zeros(len(me.edges), dtype=bool)
            sharp.data.foreach_get("value", keep)
            keep &= flags == 0
            sharp.data.foreach_set("value", keep)
        ob = bpy.data.objects.new(me.name, me)
        collection.objects.link(ob)
        wn = ob.modifiers.new("WeightedNormal", "WEIGHTED_NORMAL")
        wn.keep_sharp = True
        wn.weight = 50
        return ob

    def _outline_object(self, collection):
        """The outline: the big forms once more, without bevels or studs, pushed out and turned inside out. Only
        its inner faces draw, so it shows as a dark line round each form and where one stands in front of another."""
        hull = self.bms[HULL].copy()
        bmesh.ops.recalc_face_normals(hull, faces=hull.faces[:])
        hull.normal_update()
        layer = hull.verts.layers.float["w"]
        moves = []
        for v in hull.verts:
            normals = []
            for f in v.link_faces:
                if f.normal.length > 1e-6 and all(f.normal.dot(m) < 0.9995 for m in normals):
                    normals.append(f.normal.copy())
            if not normals:
                continue
            w = v[layer] or C.OUTLINE["width"]
            d = Vector(np.linalg.lstsq(np.array([list(m) for m in normals]), np.full(len(normals), w), rcond=None)[0])
            if d.length > 3 * w:
                d = d.normalized() * 3 * w
            moves.append((v, d))
        for v, d in moves:
            v.co += d
        bmesh.ops.reverse_faces(hull, faces=hull.faces[:])
        ngons = [f for f in hull.faces if len(f.verts) > 4]
        if ngons:
            bmesh.ops.triangulate(hull, faces=ngons)
        for f in hull.faces:
            f.smooth = True
        me = bpy.data.meshes.new(f"{self.id}_Outline")
        hull.to_mesh(me)
        hull.free()
        for name in ("col", "tag", "soft", "w"):
            if me.attributes.get(name) is not None:
                me.attributes.remove(me.attributes[name])
        for attr in list(me.color_attributes):
            me.color_attributes.remove(attr)
        ob = bpy.data.objects.new(me.name, me)
        collection.objects.link(ob)
        ob.visible_shadow = False  # the shell wraps the whole model: its shadow would black out the body
        return ob


def tris(ob):
    return sum(len(p.vertices) - 2 for p in ob.data.polygons)


# ---------------------------------------------------------------------------------------------- materials
def _nodes(m):
    try:
        m.use_nodes = True
    except Exception:
        pass
    return m.node_tree


def _find(tree, kind, new):
    return next((n for n in tree.nodes if n.type == kind), None) or tree.nodes.new(new)


def flat_material(name, colour, glow=0.6):
    """One flat colour, single-sided: the outline shell (glow 0.6) and the Neon parts (glow 2 or more)."""
    m = bpy.data.materials.new(name)
    nt = _nodes(m)
    bsdf = _find(nt, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
    rgb = (*lin(K.hex_rgb(colour)), 1.0)
    bsdf.inputs["Base Color"].default_value = rgb
    bsdf.inputs["Emission Color"].default_value = rgb
    bsdf.inputs["Emission Strength"].default_value = glow
    bsdf.inputs["Roughness"].default_value = 1.0
    m.use_backface_culling = True
    return m


def textured_material(name, img):
    """The finished look: the painted texture as the colour, a little of it unlit for the review renders."""
    m = bpy.data.materials.new(name)
    nt = _nodes(m)
    bsdf = _find(nt, "BSDF_PRINCIPLED", "ShaderNodeBsdfPrincipled")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Emission Color"])
    bsdf.inputs["Emission Strength"].default_value = C.PREVIEW_GLOW  # set to 0 before export
    bsdf.inputs["Roughness"].default_value = 0.85
    try:
        bsdf.inputs["Specular IOR Level"].default_value = 0.2
    except Exception:
        pass
    m.use_backface_culling = True
    return m


def make_bake_material():
    """What gets baked into each painted texture. From the flat face colours it paints, in this order: wood grain,
    the painted studs (top, drop shadow, highlight), a cel shadow from one light, soft contact shadow, the shade
    under the awning, and ink: the ring round each stud and a dark line in every crease."""
    B, D = C.BAKE, C.DECAL
    m = bpy.data.materials.new("KitBake")
    nt = _nodes(m)
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    link = nt.links.new

    def new(kind, **props):
        n = nt.nodes.new(kind)
        for key, value in props.items():
            setattr(n, key, value)
        return n

    def math_(op, a, b=None, clamp=False):
        n = new("ShaderNodeMath", operation=op, use_clamp=clamp)
        for socket, value in zip(n.inputs, (a, b)):
            if value is None:
                continue
            if isinstance(value, (int, float)):
                socket.default_value = value
            else:
                link(value, socket)
        return n.outputs[0]

    def ranged(value, a, b, c, d, smooth=True):
        n = new("ShaderNodeMapRange", clamp=True, interpolation_type="SMOOTHSTEP" if smooth else "LINEAR")
        link(value, n.inputs["Value"])
        for name, v in (("From Min", a), ("From Max", b), ("To Min", c), ("To Max", d)):
            n.inputs[name].default_value = v
        return n.outputs["Result"]

    def mix(fac, a, b, kind="RGBA"):
        n = new("ShaderNodeMix", data_type=kind, clamp_factor=True)
        ins = [i for i in n.inputs if i.enabled]
        outs = [o for o in n.outputs if o.enabled]
        if isinstance(fac, (int, float)):
            ins[0].default_value = fac
        else:
            link(fac, ins[0])
        for socket, value in ((ins[1], a), (ins[2], b)):
            if isinstance(value, tuple):
                socket.default_value = (*value, 1.0) if kind == "RGBA" else value
            else:
                link(value, socket)
        return outs[0]

    def deep(colour, gamma=B["shadow_gamma"], tint=B["shadow_tint"]):
        g = new("ShaderNodeGamma")
        link(colour, g.inputs["Color"])
        g.inputs["Gamma"].default_value = gamma
        t = new("ShaderNodeVectorMath", operation="MULTIPLY")
        link(g.outputs["Color"], t.inputs[0])
        t.inputs[1].default_value = tint
        return t.outputs["Vector"]

    paint = new("ShaderNodeAttribute", attribute_name="paint").outputs["Color"]
    suv = new("ShaderNodeAttribute", attribute_name="studuv")
    xyz = new("ShaderNodeSeparateXYZ")
    link(suv.outputs["Vector"], xyz.inputs[0])
    u, v, kind = xyz.outputs[0], xyz.outputs[1], suv.outputs["Alpha"]

    # wood grain: dark streaks along u (kind 1) or along v (kind 2)
    along, across = D["grain_scale"]

    def coords(su, sv):
        n = new("ShaderNodeCombineXYZ")
        link(math_("MULTIPLY", u, su), n.inputs[0])
        link(math_("MULTIPLY", v, sv), n.inputs[1])
        return n.outputs[0]

    flag = math_("GREATER_THAN", xyz.outputs[2], 1.5)  # 2 = painted studs (1 is a shell that never set it)
    noise = new("ShaderNodeTexNoise", noise_dimensions="2D")
    link(mix(math_("GREATER_THAN", kind, 2.5), coords(along, across), coords(across, along), "VECTOR"), noise.inputs["Vector"])
    noise.inputs["Scale"].default_value = 1.0
    noise.inputs["Detail"].default_value = 2.0
    streak = math_("MULTIPLY", math_("MULTIPLY", ranged(noise.outputs[0], 0.55, 0.66, 0.0, 1.0), math_("GREATER_THAN", kind, 1.5)), D["grain_strength"])
    c1 = mix(streak, paint, deep(paint))

    # painted studs
    fu, fv = math_("SUBTRACT", math_("FRACT", u), 0.5), math_("SUBTRACT", math_("FRACT", v), 0.5)

    def radius(a, b):
        return math_("SQRT", math_("ADD", math_("MULTIPLY", a, a), math_("MULTIPLY", b, b)))

    r = radius(fu, fv)
    cap = math_("MULTIPLY", math_("LESS_THAN", r, D["cap"]), flag)
    disc = math_("MULTIPLY", math_("LESS_THAN", r, D["ring"]), flag)
    ring = math_("SUBTRACT", disc, cap, clamp=True)
    sx, sy = D["shadow_shift"]
    r2 = radius(math_("SUBTRACT", fu, sx), math_("SUBTRACT", fv, sy))
    shadow = math_("MULTIPLY", math_("MULTIPLY", math_("LESS_THAN", r2, D["shadow_radius"]), flag), math_("SUBTRACT", 1.0, disc))
    toward = math_("DIVIDE", math_("ADD", math_("MULTIPLY", fu, -0.7071), math_("MULTIPLY", fv, 0.7071)), math_("MAXIMUM", r, 1e-4))
    arc = math_("MULTIPLY", math_("MULTIPLY", math_("GREATER_THAN", r, D["shine_inner"]), math_("LESS_THAN", r, D["shine_outer"])),
                math_("MULTIPLY", math_("GREATER_THAN", toward, 0.55), cap))
    def times(colour, k):
        n = new("ShaderNodeVectorMath", operation="SCALE")
        link(colour, n.inputs[0])
        n.inputs["Scale"].default_value = k
        return n.outputs["Vector"]

    c2 = mix(math_("MULTIPLY", cap, D["cap_lift"][1]), c1, times(c1, D["cap_lift"][0]))
    c3 = mix(math_("MULTIPLY", shadow, D["shadow_strength"]), c2, deep(c2))
    c4 = mix(math_("MULTIPLY", arc, D["shine"][1]), c3, times(c3, D["shine"][0]))

    # light
    geo = new("ShaderNodeNewGeometry")
    facing = new("ShaderNodeVectorMath", operation="DOT_PRODUCT")
    link(geo.outputs["Normal"], facing.inputs[0])
    facing.inputs[1].default_value = Vector(B["light"]).normalized()
    half = ranged(facing.outputs["Value"], -1, 1, 0, 1, smooth=False)

    def occlusion(distance):
        n = new("ShaderNodeAmbientOcclusion", samples=16, only_local=False)
        n.inputs["Distance"].default_value = distance
        return n.outputs["AO"]

    crease = ranged(occlusion(B["ao_distance"]), 0.25, 1.0, B["ao_dark"], 1.0)
    sky = ranged(occlusion(B["sky_distance"]), 0.15, 0.9, B["sky_dark"], 1.0)
    lit = math_("MULTIPLY", math_("MULTIPLY", half, crease), sky)
    base = mix(ranged(lit, B["shadow"][0], B["shadow"][1], 0, 1), mix(B["shadow_depth"], c4, deep(c4)), c4)
    shone = mix(ranged(lit, B["shine"][0], B["shine"][1], 0, B["shine"][2]), base, B["shine_colour"])

    # ink
    ink = mix(B["ink_mix"], deep(paint, B["ink_gamma"], (1.0, 1.0, 1.0)), lin(K.hex_rgb(C.OUTLINE["colour"])))
    line = math_("MULTIPLY", ranged(occlusion(B["ink_distance"]), B["ink_range"][0], B["ink_range"][1], 1.0, 0.0), B["ink_strength"])
    ringed = mix(math_("MULTIPLY", ring, D["ring_strength"]), shone, deep(paint, D["ring_gamma"], (0.9, 0.86, 0.9)))
    final = mix(line, ringed, ink)
    em = new("ShaderNodeEmission")
    link(final, em.inputs["Color"])
    link(em.outputs[0], new("ShaderNodeOutputMaterial").inputs[0])
    new("ShaderNodeTexImage", name="BakeTarget")
    return m


# ---------------------------------------------------------------------------------------------- UVs and the bake
def _select_only(ob):
    if bpy.context.object and bpy.context.object.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob


def buried_faces(me, eps=0.004, ground=0.02):
    """Faces nobody can ever see: they lie wholly inside another closed shell of the same mesh (a board's back on
    its crate, a post's foot in the wall), or flat on the ground. A point is inside a shell when a ray from it
    first meets the inner side of a face. Returns the faces' indexes."""
    from mathutils.bvhtree import BVHTree
    b = bmesh.new()
    b.from_mesh(me)
    b.faces.ensure_lookup_table()
    b.normal_update()
    tree = BVHTree.FromBMesh(b)
    rays = (Vector((0.211, 0.337, 0.918)).normalized(), Vector((-0.71, 0.23, -0.66)).normalized())

    def inside(pt):
        for d in rays:
            loc, nrm, idx, dist = tree.ray_cast(pt, d)
            if loc is None or nrm.dot(d) <= 0:
                return False
        return True

    def halton(i, base):
        f, r = 1.0, 0.0
        while i > 0:
            f /= base
            r += f * (i % base)
            i //= base
        return r

    def samples(f):
        """Points spread over the whole face: a fixed scatter in each triangle (more on big ones) and its corners.
        (A few points on the diagonals are not enough: a crate's crossed braces cover exactly those.)"""
        vs = [v.co for v in f.verts]
        pts = []
        for i in range(1, len(vs) - 1):
            a, bq, c = vs[0], vs[i], vs[i + 1]
            area = (bq - a).cross(c - a).length / 2
            for k in range(1, min(72, max(12, int(area * 10))) + 1):
                u, w = halton(k, 2), halton(k, 3)
                if u + w > 1:
                    u, w = 1 - u, 1 - w
                pts.append(a + (bq - a) * u + (c - a) * w)
            m = (a + bq + c) / 3
            pts += [m + (q - m) * 0.93 for q in (a, bq, c)]
        return pts

    out = []
    for f in b.faces:
        n = f.normal
        if n.z < -0.9 and all(v.co.z < ground for v in f.verts):
            out.append(f.index)
            continue
        if all(inside(q + n * eps) for q in samples(f)):
            out.append(f.index)
    b.free()
    return out


def unwrap(ob):
    """UVs for the painted texture. Every face that can be seen is unwrapped by angle and packed. Buried faces
    take one texel in a corner. All real studs of one colour share one small stamp in a strip at the right edge
    (250 studs would be 900 islands)."""
    B, S = C.BAKE, C.STUD
    me = ob.data
    buried = set(buried_faces(me))
    flag = me.attributes.get("buried") or me.attributes.new("buried", "INT", "FACE")
    flag.data.foreach_set("value", [1 if i in buried else 0 for i in range(len(me.polygons))])
    _select_only(ob)
    bpy.context.scene.tool_settings.mesh_select_mode = (False, False, True)
    bpy.ops.object.mode_set(mode="EDIT")
    b = bmesh.from_edit_mesh(me)
    b.faces.ensure_lookup_table()
    tag_l = b.faces.layers.int["tag"]
    for f in b.faces:
        if f[tag_l] == 0 and f.index in buried:
            f[tag_l] = -1
    studs = [f for f in b.faces if f[tag_l] > 0]
    # Select by FACE. In vertex mode a buried face that is switched off takes its corners with it, and the
    # neighbours that share them drop out of the unwrap unseen (they then bake black).
    b.select_mode = {"FACE"}
    for f in b.faces:
        f.select = False
    for f in b.faces:
        if f[tag_l] == 0:
            f.select = True
    b.select_flush_mode()
    bmesh.update_edit_mesh(me)
    bpy.ops.uv.smart_project(angle_limit=math.radians(B["angle_limit"]), island_margin=B["island_margin"])
    sc = bpy.context.scene
    sync = sc.tool_settings.use_uv_select_sync
    sc.tool_settings.use_uv_select_sync = True  # the faces just unwrapped are the selected ones
    try:
        bpy.ops.uv.pack_islands(rotate=True, margin=B["island_margin"])
    except Exception as err:  # the first packing stands
        print("[kit] pack_islands:", err)
    sc.tool_settings.use_uv_select_sync = sync
    b = bmesh.from_edit_mesh(me)
    tag_l, uv_l, suv_l = b.faces.layers.int["tag"], b.loops.layers.uv.verify(), b.loops.layers.float_color["studuv"]
    studs = [f for f in b.faces if f[tag_l] > 0]
    for f in b.faces:
        if f[tag_l] < 0:  # hidden faces take one texel in the corner
            for loop in f.loops:
                loop[uv_l].uv = (1 - 1e-4, 1 - 1e-4)
    if studs:
        keep = 1.0 - B["stud_strip"]
        a3 = auv = 0.0
        for f in b.faces:
            if f[tag_l] == 0:
                p = [loop[uv_l].uv for loop in f.loops]
                for loop in f.loops:
                    loop[uv_l].uv.x *= keep
                a3 += f.calc_area()
                auv += abs(sum(p[i].x * p[(i + 1) % len(p)].y - p[(i + 1) % len(p)].x * p[i].y for i in range(len(p)))) / 2
        density = math.sqrt(auv / a3) if a3 else 0.03  # texture share per stud
        pad = max(B["island_margin"], (B["margin_px"] + 1) / B["size"])
        cap = 2 * S["radius"] * density * 1.1
        side_w = min(2 * math.pi * S["radius"] * density, B["stud_strip"] - 2 * pad)
        side_h = (S["height"] + S["sink"]) * density
        u0 = keep + pad
        step = cap + side_h + 3 * pad
        assert (max(f[tag_l] for f in studs) // 4 + 1) * step < 1.0, "too many stud colours for the stamp strip"
        for f in studs:
            group, part = divmod(f[tag_l], 4)
            v0 = pad + group * step
            for loop in f.loops:
                s = loop[suv_l]
                if part == 2:
                    loop[uv_l].uv = (u0 + s[0] * side_w, v0 + cap + pad + s[1] * side_h)
                else:
                    loop[uv_l].uv = (u0 + s[0] * cap, v0 + s[1] * cap)
    unmapped = 0
    for f in b.faces:
        if f[tag_l] == 0 and f.calc_area() > 1e-4:
            p = [loop[uv_l].uv for loop in f.loops]
            if abs(sum(p[i].x * p[(i + 1) % len(p)].y - p[(i + 1) % len(p)].x * p[i].y for i in range(len(p)))) < 1e-12:
                unmapped += 1
    bmesh.update_edit_mesh(me)
    bpy.ops.object.mode_set(mode="OBJECT")
    assert unmapped == 0, f"{ob.name}: {unmapped} visible faces got no room in the texture"


def bake(ob, path, bake_mat, visible, size=None):
    """Bakes the painted texture of one mesh to `path` and gives the mesh the material that uses it.
    visible: the objects that cast contact shadow and ink into it (everything else is hidden for the bake)."""
    B = C.BAKE
    sc = bpy.context.scene
    size = size or B["size"]
    img = bpy.data.images.new(ob.name, size, size, alpha=False)
    target = bake_mat.node_tree.nodes["BakeTarget"]
    target.image = img
    bake_mat.node_tree.nodes.active = target
    ob.data.materials.clear()
    ob.data.materials.append(bake_mat)
    hidden = {o: o.hide_render for o in sc.objects}
    for o in sc.objects:
        o.hide_render = not (o is ob or o in visible)
    _select_only(ob)
    engine = sc.render.engine
    sc.render.engine = "CYCLES"
    sc.cycles.samples = B["samples"]
    sc.render.bake.margin = B["margin_px"]
    bpy.ops.object.bake(type="EMIT")
    sc.render.engine = engine
    for o, state in hidden.items():
        o.hide_render = state
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    ob.data.materials.clear()
    ob.data.materials.append(textured_material(ob.name, img))
    return img


def ground_plane(collection, half=60.0):
    me = bpy.data.meshes.new("KitGround")
    me.from_pydata([(-half, -half, 0), (half, -half, 0), (half, half, 0), (-half, half, 0)], [], [(0, 1, 2, 3)])
    ob = bpy.data.objects.new("KitGround", me)
    collection.objects.link(ob)
    return ob


# ---------------------------------------------------------------------------------------------- review renders
def setup_render():
    R = C.RENDER
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    try:
        sc.eevee.taa_render_samples = R["samples"]
    except Exception:
        pass
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    sc.render.film_transparent = False
    sc.render.image_settings.file_format = "PNG"
    world = bpy.data.worlds.new("KitWorld")
    sc.world = world
    nt = _nodes(world)
    bg = _find(nt, "BACKGROUND", "ShaderNodeBackground")
    wout = _find(nt, "OUTPUT_WORLD", "ShaderNodeOutputWorld")
    nt.links.new(bg.outputs[0], wout.inputs[0])
    bg.inputs[0].default_value = (*lin(K.hex_rgb(R["background"])), 1.0)
    bg.inputs[1].default_value = 1.0
    cam = bpy.data.objects.new("KitCam", bpy.data.cameras.new("KitCam"))
    cam.data.type = "ORTHO"
    cam.data.clip_start, cam.data.clip_end = 0.5, 2000
    sc.collection.objects.link(cam)
    sc.camera = cam
    for name, energy, euler, shadow in R["sun"]:
        sun = bpy.data.objects.new(name, bpy.data.lights.new(name, "SUN"))
        sun.data.energy = energy
        sun.data.use_shadow = shadow
        sun.rotation_euler = tuple(math.radians(a) for a in euler)
        sc.collection.objects.link(sun)
    return sc, cam


VIEWS = {  # where the camera stands, seen from the model (the four panels of the concept sheets, then extras)
    "iso_front": (0.78, -1.0, 0.74),  # the sheets look at the front and the stand's right side (+X)
    "iso_back": (0.78, 1.0, 0.74),
    "front": (0.0, -1.0, 0.0),
    "side": (1.0, 0.0, 0.0),
    "back": (0.0, 1.0, 0.0),
    "top": (0.0, -0.0005, 1.0),  # straight down, the front at the bottom of the picture
    "player": (-0.35, -1.0, 0.12),
    "player_back": (0.35, 1.0, 0.35),  # from the pit side, a little above, as a third-person camera behind a player on the pit pad sees it
}


def shoot(sc, cam, objs, path, view, res, margin=1.06, lens=None, shown=None):
    """Renders `objs` (and nothing else, unless `shown` says more) from a direction, framed to fit."""
    d = Vector(VIEWS[view] if isinstance(view, str) else view).normalized()
    pts = [ob.matrix_world @ Vector(c) for ob in objs for c in ob.bound_box]
    lo = Vector([min(p[i] for p in pts) for i in range(3)])
    hi = Vector([max(p[i] for p in pts) for i in range(3)])
    centre = (lo + hi) / 2
    cam.location = centre + d * 300
    cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
    bpy.context.view_layer.update()
    inv = cam.matrix_world.inverted()
    local = [inv @ p for p in pts]
    w = max(p.x for p in local) - min(p.x for p in local)
    h = max(p.y for p in local) - min(p.y for p in local)
    shift = cam.matrix_world.to_3x3() @ Vector(((max(p.x for p in local) + min(p.x for p in local)) / 2, (max(p.y for p in local) + min(p.y for p in local)) / 2, 0))
    cam.location += shift
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max(w, h * res[0] / res[1]) * margin
    keep = {o: o.hide_render for o in sc.objects}
    show = set(objs) | set(shown or ())
    for o in sc.objects:
        if o.type == "MESH":
            o.hide_render = o not in show
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    for o, state in keep.items():
        o.hide_render = state
    return path


def load_px(path):
    img = bpy.data.images.load(path)
    w, h = img.size
    a = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(a)
    bpy.data.images.remove(img)
    return a.reshape(h, w, 4)[::-1].copy()


def resize(a, w, h):
    ys = ((np.arange(h) + 0.5) * a.shape[0] / h).astype(int)
    xs = ((np.arange(w) + 0.5) * a.shape[1] / w).astype(int)
    return a[ys][:, xs]


def save_px(a, path):
    h, w = a.shape[:2]
    img = bpy.data.images.new("sheet", w, h, alpha=True)
    img.pixels.foreach_set(np.ascontiguousarray(a[::-1]).ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def compare_sheet(ref_path, shots, path):
    """The concept sheet's four panels on top, the model from the same four sides below."""
    pw, ph = C.RENDER["panel"]
    ref = load_px(ref_path)
    H, W = ref.shape[:2]
    order = (("iso_front", 0, 0), ("iso_back", 1, 0), ("front", 0, 1), ("side", 1, 1))
    canvas = np.zeros((ph * 2, pw * 4, 4), np.float32)
    canvas[..., 3] = 1
    for k, (view, cx, cy) in enumerate(order):
        canvas[0:ph, k * pw:(k + 1) * pw] = resize(ref[cy * H // 2:(cy + 1) * H // 2, cx * W // 2:(cx + 1) * W // 2], pw, ph)
        if view in shots:
            canvas[ph:2 * ph, k * pw:(k + 1) * pw] = resize(load_px(shots[view]), pw, ph)
    save_px(canvas, path)


def contact_sheet(paths, path, columns=4, cell=(480, 400)):
    """Pictures side by side in a grid (props, views)."""
    rows = (len(paths) + columns - 1) // columns
    canvas = np.zeros((rows * cell[1], columns * cell[0], 4), np.float32)
    canvas[..., :3] = lin(K.hex_rgb(C.RENDER["background"]))[0] ** (1 / 2.2)
    canvas[..., 3] = 1
    for k, p in enumerate(paths):
        r, c = divmod(k, columns)
        canvas[r * cell[1]:(r + 1) * cell[1], c * cell[0]:(c + 1) * cell[0]] = resize(load_px(p), cell[0], cell[1])
    save_px(canvas, path)


# ---------------------------------------------------------------------------------------------- export
def strip_buried(objs):
    """Removes the faces nobody can see (buried ones, the undersides of modelled studs) from the meshes that go
    to Roblox. The gate ran on the closed shells; the game does not need them closed. Returns {mesh: (before, after)}."""
    report = {}
    for ob in objs:
        me = ob.data
        tag, buried = me.attributes.get("tag"), me.attributes.get("buried")
        if tag is None:
            continue
        before = tris(ob)
        b = bmesh.new()
        b.from_mesh(me)
        tag_l = b.faces.layers.int.get("tag")
        bur_l = b.faces.layers.int.get("buried")
        gone = [f for f in b.faces if f[tag_l] < 0 or (f[tag_l] > 0 and f[tag_l] % 4 == 3) or (bur_l is not None and f[bur_l] == 1)]
        if gone:
            bmesh.ops.delete(b, geom=gone, context="FACES")
            b.to_mesh(me)
            me.update()
        b.free()
        report[ob.name] = (before, tris(ob))
    return report


def prepare_export(objs):
    """What Roblox must not get: the preview glow, every colour attribute (it multiplies vertex colours into the
    part), and the kit's own face and edge attributes."""
    for mat in {m for ob in objs for m in ob.data.materials if m}:
        if mat.node_tree and not mat.name.startswith("Glow"):
            for n in mat.node_tree.nodes:
                if n.type == "BSDF_PRINCIPLED" and n.inputs["Base Color"].links:
                    for l in list(n.inputs["Emission Color"].links):
                        mat.node_tree.links.remove(l)
                    n.inputs["Emission Strength"].default_value = 0.0
    for ob in objs:
        for attr in list(ob.data.color_attributes):
            ob.data.color_attributes.remove(attr)
        for name in ("col", "tag", "soft", "buried"):
            if ob.data.attributes.get(name) is not None:
                ob.data.attributes.remove(ob.data.attributes[name])


def export_glb(objs, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if bpy.context.object and bpy.context.object.mode != "OBJECT":
        bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="DESELECT")
    for ob in objs:
        ob.hide_set(False)
        ob.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True,
                              export_normals=True, export_draco_mesh_compression_enable=False, export_vertex_color="NONE")
    return path
