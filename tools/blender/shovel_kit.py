"""Dig for Animals: shovel building kit (Blender 5.x, headless).

Each shovel is made of simple closed shells (tubes, plates, boxes, crystals) sorted into a few meshes by class:
  Body*   opaque, coloured from the shared palette texture
  Glow*   becomes a Neon part in Roblox (one colour per mesh)
  Clear*  translucent part (amber, water); one colour per mesh
  Gem*    faceted crystal, palette texture, shiny
  Float*  pieces that hover around the blade (FloatGem / FloatGlow follow the same rules)
Blade down (-Z), grip up (+Z), front toward -Y, 1 unit = 1 stud. Tip of the blade is z = 0.
Every face's UVs sit on one palette cell, so bevels never smear two colours.
"""
import math

import bmesh
import bpy
import lihfolk_curves as lc
from mathutils import Matrix, Vector

GRID = 16  # palette cells per side
MARK = 0.04  # size of the marker cubes
MARK_FRONT = 0.5  # how far in front of the grip the third marker sits
RIM = ((1.0, 0.0), (0.3, 0.3), (0.0, 1.0))  # a plate's round edge: (inset, depth) as fractions of the bevel
OUTLINE = 0.03  # studs the dark outline shell stands out from the model
# The outline is a dark shade of each band's own colours, like the line work on the reference sheets.
BAND_OUTLINE = {"Grass Roots": "#3B2413", "Clay Burrows": "#4A1D12", "Stone Caves": "#1C2230", "Hidden Lake": "#101D3F",
                "Crystal Caverns": "#27163E", "Dino Valley": "#2C2212", "Magma Core": "#0F0C0E", "Beyond the Core": "#131938"}
PALETTE = []  # hex colours in order of first use


def hex_rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


def cell(h):
    h = h.upper()
    if h not in PALETTE:
        PALETTE.append(h)
        assert len(PALETTE) <= GRID * GRID, "palette is full"
    return PALETTE.index(h)


def cell_uv(i):
    return ((i % GRID + 0.5) / GRID, 1 - (i // GRID + 0.5) / GRID)


def rot(axis, deg):
    return Matrix.Rotation(math.radians(deg), 4, axis)


def move(x, y, z):
    return Matrix.Translation((x, y, z))


def mirror(half):
    """half: (x, z) points with x >= 0, top centre first, bottom centre last. Returns the closed outline."""
    return list(half) + [(-x, z) for x, z in reversed(half) if x > 1e-6]


def area(pts):
    return 0.5 * sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1] for i in range(len(pts)))


def inset(pts, d):
    """Closed outline moved inward by d (mitred, limited)."""
    n = len(pts)
    s = 1.0 if area(pts) > 0 else -1.0
    out = []
    for i in range(n):
        p0, p1, p2 = Vector(pts[i - 1]), Vector(pts[i]), Vector(pts[(i + 1) % n])
        e1, e2 = p1 - p0, p2 - p1
        if e1.length < 1e-9 or e2.length < 1e-9:
            out.append((p1.x, p1.y))
            continue
        e1.normalize()
        e2.normalize()
        n1, n2 = Vector((-e1.y, e1.x)) * s, Vector((-e2.y, e2.x)) * s
        m = n1 + n2
        if m.length < 1e-6:
            m = n1.copy()
        m.normalize()
        k = d / max(m.dot(n1), 0.5)
        out.append((p1.x + m.x * k, p1.y + m.y * k))
    return out


def dedupe(pts, eps=0.012, closed=True):
    """Drops points that sit on top of the one before (they make zero-area faces)."""
    out = []
    for p in pts:
        if not out or (Vector(p) - Vector(out[-1])).length > eps:
            out.append(p)
    if closed and len(out) > 2 and (Vector(out[0]) - Vector(out[-1])).length <= eps:
        out.pop()
    return out


def decollinear(pts, eps=1e-3):
    """Drops points that lie on a straight run (a cap triangle through three of them has no area)."""
    out, n = [], len(pts)
    for i in range(n):
        a, b, c = Vector(pts[i - 1]), Vector(pts[i]), Vector(pts[(i + 1) % n])
        e1, e2 = b - a, c - b
        if abs(e1.x * e2.y - e1.y * e2.x) > eps * max(e1.length * e2.length, 1e-9):
            out.append(pts[i])
    return out


def simple(pts):
    """True when a closed outline does not cross itself."""
    P = [Vector(p) for p in pts]
    n = len(P)

    def orient(a, b, c):
        return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)

    for i in range(n):
        a, b = P[i], P[(i + 1) % n]
        for j in range(i + 2, n):
            if i == 0 and j == n - 1:
                continue
            c, d = P[j], P[(j + 1) % n]
            o1, o2, o3, o4 = orient(a, b, c), orient(a, b, d), orient(c, d, a), orient(c, d, b)
            if (o1 > 0) != (o2 > 0) and (o3 > 0) != (o4 > 0) and min(abs(o1), abs(o2), abs(o3), abs(o4)) > 1e-12:
                return False
    return True


def safe_inset(outline, d):
    """The inward offset of an outline, or None when an edge would collapse, flip or cross another."""
    inner = inset(outline, d)
    if area(inner) * area(outline) <= 0:
        return None
    n = len(outline)
    for i in range(n):
        j = (i + 1) % n
        o = Vector(outline[j]) - Vector(outline[i])
        e = Vector(inner[j]) - Vector(inner[i])
        if o.dot(e) <= 1e-9 or e.length < 0.004:
            return None
    return inner if simple(inner) else None


def scaled(pts, s, about=None, sz=None):
    cx = sum(p[0] for p in pts) / len(pts) if about is None else about[0]
    cz = sum(p[1] for p in pts) / len(pts) if about is None else about[1]
    return [(cx + (x - cx) * s, cz + (z - cz) * (s if sz is None else sz)) for x, z in pts]


def smooth(pts, k=4):
    """Catmull-Rom through the points (any dimension), k samples per span, ends kept."""
    P = [Vector(p) for p in pts]
    if len(P) < 3:
        return P
    out = []
    for i in range(len(P) - 1):
        p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        for j in range(k):
            t = j / k
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    out.append(P[-1])
    return out


def curve2(pts, k=4):
    return [(p.x, p.y) for p in smooth([(x, z) for x, z in pts], k)]


def along(poly, f):
    """Point and direction at fraction f of a 2D polyline's length."""
    P = [Vector(p) for p in poly]
    lens = [(P[i + 1] - P[i]).length for i in range(len(P) - 1)]
    d = f * sum(lens)
    for i, L in enumerate(lens):
        if d <= L or i == len(lens) - 1:
            t = min(max(d / L, 0), 1) if L else 0
            return P[i].lerp(P[i + 1], t), (P[i + 1] - P[i]).normalized()
        d -= L


def dish(k):
    """Bends a plate round the vertical axis: the edges come toward the viewer."""
    return lambda co: Vector((co.x, co.y - k * co.x * co.x, co.z))


class Shovel:
    def __init__(self, tier, key, name, band):
        self.tier, self.key, self.name, self.band = tier, key, name, band
        self.id = f"Shovel{tier:02d}"
        self.bms, self.meta = {}, {}
        self.grip_z = 3.0
        self.symmetric = True
        self.outline = BAND_OUTLINE.get(band, "#1B1E2A")  # colour of the cartoon outline shell; None = no outline

    def bm(self, cls):
        if cls not in self.bms:
            b = bmesh.new()
            b.faces.layers.int.new("col")
            self.bms[cls] = b
        return self.bms[cls]

    def _begin(self, cls):
        b = self.bm(cls)
        return b, (b, set(b.verts), set(b.faces))

    def _end(self, cls, st, col, mat=None, fn=None):
        b, bv, bf = st
        verts = [v for v in b.verts if v not in bv]
        faces = [f for f in b.faces if f not in bf]
        if fn:
            for v in verts:
                v.co = fn(v.co)
        if mat:
            for v in verts:
                v.co = mat @ v.co
        if col is not None:
            cols = [col] if isinstance(col, str) else list(col)
            layer = b.faces.layers.int["col"]
            for n, f in enumerate(faces):
                f[layer] = cell(cols[n % len(cols)])
            self.meta.setdefault(cls, {"color": cols[0]})
        return faces

    # ------------------------------------------------------------------ shells
    def tube(self, pts, radii, col, cls="Body", n=12, closed=False, squash=(1, 1), caps=True, mat=None):
        """A round tube along a path. radii: one number or one per point (0 = a point)."""
        b, st = self._begin(cls)
        pts = [Vector(p) for p in pts]
        if not isinstance(radii, (list, tuple)):
            radii = [radii] * len(pts)
        keep = [i for i in range(len(pts)) if i == 0 or (pts[i] - pts[i - 1]).length > 1e-4]
        pts, radii = [pts[i] for i in keep], [radii[i] for i in keep]
        m = len(pts)
        tans = []
        for i in range(m):
            a = pts[i - 1] if (i > 0 or closed) else pts[i]
            c = pts[(i + 1) % m] if (i < m - 1 or closed) else pts[i]
            t = c - a
            tans.append(t.normalized() if t.length > 1e-9 else Vector((0, 0, 1)))
        ref = Vector((0, 1, 0)) if abs(tans[0].y) < 0.9 else Vector((1, 0, 0))
        nrm = (ref - tans[0] * ref.dot(tans[0])).normalized()
        rings = []
        for i in range(m):
            t = tans[i]
            nrm = nrm - t * nrm.dot(t)
            nrm.normalize()
            bi = t.cross(nrm)
            r = radii[i]
            if r <= 1e-6:
                rings.append([b.verts.new(pts[i])])
            else:
                rings.append([b.verts.new(pts[i] + (nrm * math.cos(2 * math.pi * k / n) * squash[0] + bi * math.sin(2 * math.pi * k / n) * squash[1]) * r) for k in range(n)])
        for i in range(m if closed else m - 1):
            A, B = rings[i], rings[(i + 1) % m]
            for k in range(n):
                k2 = (k + 1) % n
                if len(A) == 1 and len(B) == 1:
                    continue
                if len(A) == 1:
                    b.faces.new((A[0], B[k2], B[k]))
                elif len(B) == 1:
                    b.faces.new((A[k], A[k2], B[0]))
                else:
                    b.faces.new((A[k], A[k2], B[k2], B[k]))
        if not closed and caps:
            for ring, flip in ((rings[0], True), (rings[-1], False)):
                if len(ring) > 1:
                    c = b.verts.new(sum((v.co for v in ring), Vector()) / n)
                    for k in range(n):
                        k2 = (k + 1) % n
                        b.faces.new((c, ring[k2], ring[k]) if flip else (c, ring[k], ring[k2]))
        return self._end(cls, st, col, mat)

    def ring(self, c, R, r, col, cls="Body", axis="Y", n=8, m=18, arc=None, squash=(1, 1), mat=None, sx=1.0):
        """A torus (or an arc of one, arc=(from, to) degrees) in the plane across the axis. sx stretches it sideways."""
        a0, a1 = arc or (0, 360)
        closed = arc is None
        steps = m if closed else max(3, int(m * (a1 - a0) / 360) + 1)
        pts = []
        for i in range(steps):
            a = math.radians(a0 + (a1 - a0) * (i / (steps if closed else steps - 1)))
            ca, sa = math.cos(a) * R * sx, math.sin(a) * R
            pts.append(Vector(c) + Vector({"Y": (ca, 0, sa), "Z": (ca, sa, 0), "X": (0, ca, sa)}[axis]))
        return self.tube(pts, r, col, cls, n=n, closed=closed, squash=squash, mat=mat)

    def plate(self, outline, t, col, cls="Body", bevel=0.03, y=0.0, fn=None, mat=None):
        """A flat piece cut from a closed (x, z) outline, t thick (along Y), with a rounded rim."""
        b, st = self._begin(cls)
        outline = decollinear(dedupe(outline))
        assert simple(outline), f"{self.id}: an outline crosses itself"
        bv, cap = min(bevel, t * 0.45), None
        while bv > 2e-3 and cap is None:  # shrink the bevel until the rim is clean
            cap = safe_inset(outline, bv)
            if cap is None:
                bv *= 0.6
        if cap is not None:
            front = []
            for fi, fd in (RIM if bv > 0.03 else (RIM[0], RIM[-1])):
                pts = cap if fi == 1.0 else outline if fi == 0.0 else (safe_inset(outline, bv * fi) or outline)
                front.append((pts, bv * fd))
            spec = [(pts, y - t / 2 + d) for pts, d in front] + [(pts, y + t / 2 - d) for pts, d in reversed(front)]
        else:
            spec = [(outline, y - t / 2), (outline, y + t / 2)]
        loops = [[b.verts.new((x, yy, z)) for x, z in pts] for pts, yy in spec]
        n = len(outline)
        for A, B in zip(loops, loops[1:]):
            for i in range(n):
                j = (i + 1) % n
                b.faces.new((A[i], A[j], B[j], B[i]))
        for i, j, k in lc.ear_clip(spec[0][0]):  # caps as triangles that stay inside the outline, notches and all
            b.faces.new((loops[0][i], loops[0][j], loops[0][k]))
            b.faces.new((loops[-1][k], loops[-1][j], loops[-1][i]))
        return self._end(cls, st, col, mat, fn)

    def box(self, c, size, col, cls="Body", bevel=0.025, mat=None):
        b, st = self._begin(cls)
        vs = bmesh.ops.create_cube(b, size=1.0)["verts"]
        for v in vs:
            v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
        if bevel > 0:
            edges = list({e for v in vs for e in v.link_edges})
            bmesh.ops.bevel(b, geom=edges, offset=min(bevel, min(size) * 0.3), segments=1, profile=0.5, affect="EDGES")
        return self._end(cls, st, col, move(*c) @ (mat or Matrix.Identity(4)))

    def ball(self, c, r, col, cls="Body", u=10, v=6, mat=None):
        b, st = self._begin(cls)
        r = (r, r, r) if not isinstance(r, (list, tuple)) else r
        for w in bmesh.ops.create_uvsphere(b, u_segments=u, v_segments=v, radius=1.0)["verts"]:
            w.co = Vector((w.co.x * r[0], w.co.y * r[1], w.co.z * r[2]))
        return self._end(cls, st, col, move(*c) @ (mat or Matrix.Identity(4)))

    def crystal(self, base, tip, r, cols, cls="Gem", sides=6, shoulder=0.7, base_r=0.55, flat=1.0, back=0.0):
        """A faceted crystal: a ring at the base, a wider ring at the shoulder, a point at the tip. flat squashes it front to back."""
        b, st = self._begin(cls)
        base, tip = Vector(base), Vector(tip)
        ax = tip - base
        t = ax.normalized()
        ref = Vector((0, 1, 0)) if abs(t.y) < 0.9 else Vector((1, 0, 0))
        nrm = (ref - t * ref.dot(t)).normalized()
        bi = t.cross(nrm)

        def ringv(p, rad):
            return [b.verts.new(p + (nrm * math.cos(2 * math.pi * (k + 0.5) / sides) * flat + bi * math.sin(2 * math.pi * (k + 0.5) / sides)) * rad) for k in range(sides)]

        A, B, T = ringv(base, r * base_r), ringv(base + ax * shoulder, r), b.verts.new(tip)
        layer = b.faces.layers.int["col"]
        for k in range(sides):
            k2 = (k + 1) % sides
            b.faces.new((A[k], A[k2], B[k2], B[k]))[layer] = cell(cols[k % len(cols)])
            b.faces.new((B[k], B[k2], T))[layer] = cell(cols[(k + 2) % len(cols)])
        if back > 0:
            P = b.verts.new(base - t * back)
            for k in range(sides):
                b.faces.new((A[(k + 1) % sides], A[k], P))[layer] = cell(cols[(k + 4) % len(cols)])
        else:
            b.faces.new(list(reversed(A)))[layer] = cell(cols[0])
        self.meta.setdefault(cls, {"color": cols[0]})
        return self._end(cls, st, None)

    # ------------------------------------------------------------------ output
    def objects(self, collection, material_for, smooth_deg=50):
        """Turns each class into a mesh object named Shovel07_Body and so on."""
        # Mark: three tiny cubes (grip, blade tip, a point in front of the grip). Roblox reads the hand position and
        # the tool's up and front from this one mesh's bounding box, whatever the importer does to the axes.
        tip_z = min(v.co.z for cls, b in self.bms.items() if not cls.startswith("Float") for v in b.verts)
        self.tip_z = tip_z
        for at in ((0, 0, self.grip_z), (0, 0, tip_z + MARK / 2), (0, -MARK_FRONT, self.grip_z)):
            self.box(at, (MARK, MARK, MARK), "#808080", "Mark", bevel=0.0)
        out = []
        for cls, b in self.bms.items():
            b.normal_update()  # caps are cut along their real normal: a stale one folds concave outlines
            ngons = [f for f in b.faces if len(f.verts) > 4]
            if ngons:
                bmesh.ops.triangulate(b, faces=ngons)
            bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
            uv = b.loops.layers.uv.new("UVMap")
            layer = b.faces.layers.int["col"]
            cells = []
            for f in b.faces:
                f.smooth = True
                cells.append(f[layer])
                u = cell_uv(f[layer])
                for loop in f.loops:
                    loop[uv].uv = u
            me = bpy.data.meshes.new(f"{self.id}_{cls}")
            b.to_mesh(me)
            # "paint": each face's flat colour as a colour attribute, the base for the baked painted texture.
            paint = me.color_attributes.new("paint", "BYTE_COLOR", "CORNER")
            flat = []
            for poly, index in zip(me.polygons, cells):
                rgb = [(v / 12.92) if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in hex_rgb(PALETTE[index])]
                flat += (rgb + [1.0]) * poly.loop_total
            paint.data.foreach_set("color", flat)
            me.set_sharp_from_angle(angle=math.radians(smooth_deg))
            me.materials.append(material_for(cls))
            ob = bpy.data.objects.new(me.name, me)
            collection.objects.link(ob)
            wn = ob.modifiers.new("WeightedNormal", "WEIGHTED_NORMAL")
            wn.keep_sharp = True
            wn.weight = 50
            out.append(ob)
        if self.outline:
            out.append(self._outline_object(collection, material_for))
        return out

    def _outline_object(self, collection, material_for):
        """The cartoon outline: every solid part again, pushed out a little and turned inside out. Only its inner
        faces draw, so it shows as a dark line round the model and where one part stands in front of another."""
        hull = bmesh.new()
        for cls, b in self.bms.items():
            if cls.startswith("Float") or kind_of(cls) in ("glow", "mark"):
                continue
            tmp = b.copy()
            tmp.normal_update()
            for v in tmp.verts:
                v.co += v.normal * OUTLINE
            bmesh.ops.reverse_faces(tmp, faces=tmp.faces[:])
            me = bpy.data.meshes.new("tmp")
            tmp.to_mesh(me)
            tmp.free()
            hull.from_mesh(me)
            bpy.data.meshes.remove(me)
        for f in hull.faces:
            f.smooth = True
        me = bpy.data.meshes.new(f"{self.id}_Outline")
        hull.to_mesh(me)
        hull.free()
        me.materials.append(material_for("Outline"))
        ob = bpy.data.objects.new(me.name, me)
        collection.objects.link(ob)
        ob.visible_shadow = False  # the shell wraps the whole model: its shadow would black out the body
        self.meta["Outline"] = {"color": self.outline}
        return ob


def kind_of(cls):
    """body, glow, clear, gem or mark, from the class name (Float* pieces follow what comes after Float)."""
    name = cls[5:] if cls.startswith("Float") else cls
    for key in ("Glow", "Clear", "Gem", "Mark", "Outline"):
        if name.startswith(key):
            return key.lower()
    return "body"
