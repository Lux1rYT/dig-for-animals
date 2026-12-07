"""Dig for Animals: shared parts for the long-handled shovels.

Same look and same kit as the first set (tools/blender/shovel_kit.py: round tubes, plates with a round rim, a dark
outline shell, a painted texture), but with a handle long enough to read as a shovel: about 6 to 7 studs tall, with
the hand 3.75 studs above the blade's tip (where the game's hold puts it on a stock character).
Blade down (-Z), grip up (+Z), front toward -Y, 1 unit = 1 stud, blade tip at z = 0.
"""
import math
from contextlib import contextmanager

import bmesh
import bpy
import shovel_kit as K
from mathutils import Vector
from shovel_kit import Shovel, curve2, mirror, smooth

HR = 0.27  # handle radius: the first set's ratio of handle to height (0.15 on 3.5 studs), so it stays as chunky
NECK = HR + 0.05  # where a collar meets the handle
GRIP = 3.75  # studs from the blade's tip to the middle of the hand
HAND = (3.3, 4.2)  # nothing thicker than HAND_R may sit in this stretch of the handle: the hand closes round it
HAND_R = 0.3
SIDES = 8  # sides of a handle tube
# Triangles allowed per shovel, outline shell included (the first set ran from 984 to 4,864, about 2,100 on average).
# A shovel twice the first set's height at about its triangle count; every mesh stays far under the modelling skill's
# "weapon" budget (2,500 target, 4,000 ceiling per mesh). The top tier may carry the most.
# Set for all 24 on 2026-12-02 after batch 2 (ears, wings, tusks and grips of their own): about 2,150 on average, the
# first set's average at twice its size.
# Mythic 5,000: the Dragon is the showpiece the rubric asked for (big head, crest, wings on bones, a gem); its Body mesh
# stays under the modelling skill's 2,500 target per mesh.
BUDGET = {"Common": 2000, "Uncommon": 2200, "Rare": 2400, "Epic": 2600, "Legendary": 2800, "Mythic": 5000, "Secret": 3200}


class LongShovel(Shovel):
    """The kit's Shovel plus what the long set needs:
    - blade(): a plate whose faces have a middle, so it can really be dished or domed (the kit's plate only bends its
      rim, and the face stays flat between the edges), and that tells where its faces are, so details sit on them.
    - details: parts added inside `with details(s):` are left out of the outline shell. Eyes, creases and rivets add
      no line to the silhouette, and the shell would double their triangles.
    - a cheap outline shell for plates: the shell only shows as a line round the silhouette, so a plate's shell is a
      plain slab of the same outline, without the rounded rim (about a third of the triangles)."""

    def __init__(self, tier, key, name, band):
        super().__init__(tier, key, name, band)
        self.detail = False
        self.hulls = {}  # class -> geometry that only the outline shell uses
        self.features = []  # (name, faces, what it sits on): checked by seat_report() with the modelling skill's seated()

    def bm(self, cls):
        fresh = cls not in self.bms
        b = super().bm(cls)
        if fresh:
            b.faces.layers.int.new("det")
        return b

    def _hull(self, cls):
        if cls not in self.hulls:
            self.hulls[cls] = bmesh.new()
        return self.hulls[cls]

    def _end(self, cls, st, col, mat=None, fn=None):
        faces = super()._end(cls, st, col, mat, fn)
        if self.detail:
            layer = st[0].faces.layers.int["det"]
            for f in faces:
                f[layer] = 1
        return faces

    def _no_shell(self, cls, faces):
        layer = self.bms[cls].faces.layers.int["det"]
        for f in faces:
            f[layer] = 1

    def plate(self, outline, t, col, cls="Body", bevel=0.03, y=0.0, fn=None, mat=None):
        """The kit's plate. Its outline shell is a plain slab of the same outline."""
        faces = super().plate(outline, t, col, cls, bevel, y, fn, mat)
        if self.detail:
            return faces
        self._no_shell(cls, faces)
        pts = K.inset(K.decollinear(K.dedupe(outline)), -K.OUTLINE)  # the slab is made at the shell's final size
        hb, n = self._hull(cls), len(pts)
        A = [hb.verts.new((x, y - t / 2 - K.OUTLINE, z)) for x, z in pts]
        B = [hb.verts.new((x, y + t / 2 + K.OUTLINE, z)) for x, z in pts]
        for i in range(n):
            j = (i + 1) % n
            hb.faces.new((A[i], A[j], B[j], B[i]))
        for i, j, k in K.lc.ear_clip(pts):
            hb.faces.new((A[i], A[j], A[k]))
            hb.faces.new((B[k], B[j], B[i]))
        for v in A + B:
            if fn:
                v.co = Vector(fn(v.co))
            if mat:
                v.co = mat @ v.co
        return faces

    def blade(self, outline, t, col, cls="Body", bevel=0.07, y=0.0, front=None, back=None, centre=None, ring=0.55):
        """A plate cut from a closed (x, z) outline, t thick, with the kit's round rim. front(x, z) and back(x, z) say
        how far each face is pushed along Y at a point (None = flat; below zero = toward the viewer). The outline must
        be seen whole from its centre. Returns surface(x, z), the y of the finished front face at that point;
        surface.back(x, z) is the same for the back face."""
        b, st = self._begin(cls)
        outline = K.decollinear(K.dedupe(outline))
        assert K.simple(outline), f"{self.id}: an outline crosses itself"
        bv, cap = min(bevel, t * 0.45), None
        while bv > 2e-3 and cap is None:  # shrink the bevel until the rim is clean
            cap = K.safe_inset(outline, bv)
            if cap is None:
                bv *= 0.6
        if cap is None:
            cap, steps = outline, [(outline, 0.0)]
        else:
            steps = []
            # One bevel segment, the modelling skill's "soft" finish: with weighted normals it shades round, and a
            # second segment would cost 4 triangles per outline point. The points saved go into a smoother outline.
            for fi, fd in (K.RIM[0], K.RIM[-1]):
                pts = cap if fi == 1.0 else outline
                steps.append((pts, bv * fd))
        flat = lambda x, z: 0.0  # noqa: E731
        f_fn, b_fn = front or flat, back or flat
        loops = [[b.verts.new((x, y - t / 2 + d + f_fn(x, z), z)) for x, z in pts] for pts, d in steps]
        loops += [[b.verts.new((x, y + t / 2 - d + b_fn(x, z), z)) for x, z in pts] for pts, d in reversed(steps)]
        n = len(outline)
        for A, B in zip(loops, loops[1:]):
            for i in range(n):
                j = (i + 1) % n
                b.faces.new((A[i], A[j], B[j], B[i]))
        c = centre or (sum(p[0] for p in cap) / n, sum(p[1] for p in cap) / n)
        turn = [(cap[i][0] - c[0]) * (cap[(i + 1) % n][1] - c[1]) - (cap[(i + 1) % n][0] - c[0]) * (cap[i][1] - c[1]) for i in range(n)]
        assert all(v > 1e-9 for v in turn) or all(v < -1e-9 for v in turn), f"{self.id}: a blade outline is not seen whole from its centre"
        d_edge = steps[-1][1]
        for x, z in steps[-1][0]:  # at the edge the two faces must not cross
            gap = (t / 2 - d_edge + b_fn(x, z)) - (-t / 2 + d_edge + f_fn(x, z))
            assert gap > 0.02, f"{self.id}: a blade's front and back meet at its edge near ({x:.2f}, {z:.2f}): make it thicker or bend it less"
        tris = {True: [], False: []}

        def face(loop, fn, level, curved, is_front):
            cv = b.verts.new((c[0], level + fn(*c), c[1]))
            inner = loop
            if curved and ring:
                inner = [b.verts.new((c[0] + (x - c[0]) * ring, level + fn(c[0] + (x - c[0]) * ring, c[1] + (z - c[1]) * ring), c[1] + (z - c[1]) * ring)) for x, z in cap]
                for i in range(n):
                    j = (i + 1) % n
                    for tri in ((inner[i], inner[j], loop[j]), (inner[i], loop[j], loop[i])):
                        b.faces.new(tri)
                        tris[is_front].append([v.co.copy() for v in tri])
            for i in range(n):
                tri = (cv, inner[(i + 1) % n], inner[i])
                b.faces.new(tri)
                tris[is_front].append([v.co.copy() for v in tri])

        face(loops[0], f_fn, y - t / 2, front is not None, True)
        face(loops[-1], b_fn, y + t / 2, False, False)  # the back is a plain fan: it is seen less, and a ring would cost 2 triangles per edge
        faces = self._end(cls, st, col)
        if not self.detail:  # the outline shell: the plain outline, front to back, with a fan on each side
            self._no_shell(cls, faces)
            hb = self._hull(cls)
            wide = K.inset(outline, -K.OUTLINE)  # made at the shell's final size: the line keeps its full width
            A = [hb.verts.new((x, y - t / 2 - K.OUTLINE + f_fn(x, z), z)) for x, z in wide]
            B = [hb.verts.new((x, y + t / 2 + K.OUTLINE + b_fn(x, z), z)) for x, z in wide]
            ca = hb.verts.new((c[0], y - t / 2 - K.OUTLINE + f_fn(*c), c[1]))
            cb = hb.verts.new((c[0], y + t / 2 + K.OUTLINE + b_fn(*c), c[1]))
            for i in range(n):
                j = (i + 1) % n
                hb.faces.new((A[i], A[j], B[j], B[i]))
                hb.faces.new((ca, A[j], A[i]))
                hb.faces.new((cb, B[i], B[j]))

        def lookup(found, fallback):
            def at(x, z):
                for a, p, q in found:
                    det = (p.z - q.z) * (a.x - q.x) + (q.x - p.x) * (a.z - q.z)
                    if abs(det) < 1e-12:
                        continue
                    l1 = ((p.z - q.z) * (x - q.x) + (q.x - p.x) * (z - q.z)) / det
                    l2 = ((q.z - a.z) * (x - q.x) + (a.x - q.x) * (z - q.z)) / det
                    l3 = 1.0 - l1 - l2
                    if min(l1, l2, l3) >= -1e-6:
                        return l1 * a.y + l2 * p.y + l3 * q.y
                return fallback(x, z)  # outside the face (on the rim)
            return at

        surface = lookup(tris[True], lambda x, z: y - t / 2 + f_fn(x, z))
        surface.back = lookup(tris[False], lambda x, z: y + t / 2 + b_fn(x, z))
        surface.faces = surface.back.faces = faces  # the blade itself: what its details are checked against
        return surface

    def seat(self, faces, on, name=None):
        """Records faces as one feature that must sit on `on` (a blade's surface or a Faces): seat_report() checks it."""
        self.features.append((name or f"feature{len(self.features) + 1}", getattr(faces, "faces", faces), on))
        return Faces(getattr(faces, "faces", faces))

    def decal(self, outline, col, surface, proud=0.04, sink=0.03, bevel=0.02, cls="Body", back=False, name=None, on=None):
        """A thin plate lying on a blade's face: `proud` studs stand out of it, `sink` studs go into it."""
        t = proud + sink
        where, mid = (surface.back, (proud - sink) / 2) if back else (surface, (sink - proud) / 2)
        faces = self.plate(outline, t, col, cls, bevel=bevel, y=mid, fn=lambda co: Vector((co.x, co.y + where(co.x, co.z), co.z)))
        return self.seat(faces, on or surface, name or "decal")

    def stud(self, surface, x, z, r, col, cls="Body", u=6, v=4, lift=0.0, back=False, name=None, on=None):
        """A flattened ball on a blade's face at (x, z), half sunk in; `lift` moves it out of the face (then say with
        `on` what it sits on instead)."""
        where = surface.back if back else surface
        faces = self.ball((x, where(x, z) + (lift if back else -lift), z), r, col, cls, u=u, v=v)
        return self.seat(faces, on or surface, name or "stud")

    def rib(self, surface, path, radii, col, cls="Body", n=5, lift=0.0, back=False, name=None, k=0):
        """A tube lying on a blade's face through (x, z) points; k > 0 rounds the path with that many samples a span."""
        where = surface.back if back else surface
        pts = [(x, where(x, z) + (lift if back else -lift), z) for x, z in path]
        if k:
            pts = smooth(pts, k)
            radii = taper(radii[0], radii[1], len(pts)) if isinstance(radii, (list, tuple)) and len(radii) == 2 else radii
        return self.seat(self.tube(pts, radii, col, cls, n=n), surface, name or "rib")

    def seat_report(self, lf):
        """The modelling skill's A16 for every recorded feature, on the parts before they are joined: seated() (does it
        float?), an own test for the opposite fault (buried: nothing of it stands out) and, for features on the centre
        line, alignment_report(). Returns (seats, aligns, notes) for lf.gate(seats=, align=) and the build's own list."""
        from mathutils.bvhtree import BVHTree
        seats, aligns, notes, made = [], [], [], []

        def piece(name, faces, closed):
            bm2, vmap = bmesh.new(), {}
            for f in faces:
                if not f.is_valid:
                    continue
                vs = []
                for v in f.verts:
                    if v not in vmap:
                        vmap[v] = bm2.verts.new(v.co)
                    vs.append(vmap[v])
                try:
                    bm2.faces.new(vs)
                except ValueError:
                    pass
            if closed:
                bmesh.ops.recalc_face_normals(bm2, faces=bm2.faces[:])
            bm2.normal_update()
            me = bpy.data.meshes.new(name)
            bm2.to_mesh(me)
            ob = bpy.data.objects.new(name, me)
            bpy.context.scene.collection.objects.link(ob)
            made.append(ob)
            return ob, bm2

        for name, faces, on in self.features:
            label = f"{self.id} {name}"
            f_ob, f_bm = piece(label, faces, False)
            s_ob, s_bm = piece(label + " base", on.faces, True)
            bpy.context.view_layer.update()
            seats.append(lf.seated(f_ob, s_ob, label))
            tree, out = BVHTree.FromBMesh(s_bm), -1e9
            for v in f_bm.verts:
                loc, nrm, idx, dist = tree.find_nearest(v.co)
                if loc is not None:
                    out = max(out, dist if (v.co - loc).dot(nrm) >= 0 else -dist)
            if out < 0.005:
                notes.append(f"{label}: buried (nothing of it stands out of what it sits on)")
            xs = [v.co.x for v in f_bm.verts]
            if xs and abs((min(xs) + max(xs)) / 2) < 0.02:  # placed on the centre line: it has to be centred
                aligns += lf.alignment_report([(label, f_ob)], s_ob, axes="X")
            f_bm.free()
            s_bm.free()
        for ob in made:
            me = ob.data
            bpy.data.objects.remove(ob)
            bpy.data.meshes.remove(me)
        return seats, aligns, notes

    def _outline_object(self, collection, material_for):
        """The kit's outline shell, without the parts marked as details and with the plain slabs for plates."""
        sources = []
        for cls, b in self.bms.items():
            if cls.startswith("Float") or K.kind_of(cls) in ("glow", "mark"):
                continue
            tmp = b.copy()
            det = tmp.faces.layers.int.get("det")
            drop = [f for f in tmp.faces if f[det]] if det is not None else []
            if drop:
                bmesh.ops.delete(tmp, geom=drop, context="FACES")
            sources.append((tmp, True))
        for cls, hb in self.hulls.items():
            if cls.startswith("Float") or K.kind_of(cls) in ("glow", "mark"):
                continue
            tmp = hb.copy()
            bmesh.ops.recalc_face_normals(tmp, faces=tmp.faces[:])
            sources.append((tmp, False))  # the plain slabs are already at the shell's size
        hull = bmesh.new()
        for tmp, push in sources:
            tmp.normal_update()
            for v in tmp.verts:
                if push:
                    v.co += v.normal * K.OUTLINE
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


class Faces:
    """Something a feature can sit on that is not a blade: the faces a plate, tube or ball call returned."""

    def __init__(self, faces):
        self.faces = getattr(faces, "faces", faces)


@contextmanager
def details(s, on=None, name=None):
    """Parts added inside this block get no outline shell. With `on` they are also recorded as one feature that has
    to sit on it (decal, stud and rib record themselves; this is for anything else)."""
    before = {cls: set(b.faces) for cls, b in s.bms.items()}
    was, s.detail = s.detail, True
    try:
        yield
    finally:
        s.detail = was
        if on is not None:
            made = [f for cls, b in s.bms.items() for f in b.faces if f not in before.get(cls, ())]
            s.seat(made, on, name)


def new(tier, key, name, rarity, outline, luck, price):
    """A shovel of the long set. Mesh names start with Long01_ ... so they never collide with the first set's."""
    s = LongShovel(tier, key, name, rarity)
    s.id = f"Long{tier:02d}"
    s.rarity, s.luck, s.price = rarity, luck, price
    s.outline = outline
    s.grip_z = GRIP
    return s


def dished(k, kz=0.0, zc=0.0):
    """For blade(front=, back=): a scoop. The side edges come toward the viewer (and top and bottom with kz)."""
    return lambda x, z: -k * x * x - kz * (z - zc) ** 2


def domed(k, kz=0.0, zc=0.0):
    """For blade(front=): a dome. The middle stays, the edges fall back."""
    return lambda x, z: k * x * x + kz * (z - zc) ** 2


def clean(half):
    """Keeps a half outline on its own side: only the first and last point may touch the centre line."""
    return [half[0]] + [(max(x, 0.004), z) for x, z in half[1:-1]] + [half[-1]]


def outline_of(half):
    return mirror(clean(half))


def clip_band(outline, z0, z1):
    """The part of a closed (x, z) outline between two heights."""
    def cut(pts, keep, level):
        out = []
        for i, a in enumerate(pts):
            b = pts[(i + 1) % len(pts)]
            if keep(a[1]):
                out.append(a)
            if keep(a[1]) != keep(b[1]):
                f = (level - a[1]) / (b[1] - a[1])
                out.append((a[0] + (b[0] - a[0]) * f, level))
        return out

    pts = cut(list(outline), lambda z: z >= z0, z0)
    return cut(pts, lambda z: z <= z1, z1) if pts else []


def shaft(s, z0, z1, col, r=HR, cls="Body"):
    """The handle: a little thicker at the bottom than at the top, so it is not a stiff cylinder."""
    s.tube([(0, 0, z0), (0, 0, z1)], [r * 1.07, r * 0.94], col, cls, n=SIDES)
    return z1


def neck(s, z, col, r=0.42, t=0.26, h=0.65, cls="Body"):
    """The collar where the handle meets the blade (whose top edge is at z, t thick). It starts inside the blade, as
    thick as the blade, and swells out above it, so it grows out of the blade like a fillet: a collar that simply
    stood on the blade showed its flat bottom as a hard cut across the blade's faces."""
    s.tube([(0, 0, z - 0.24), (0, 0, z + 0.02), (0, 0, z + 0.22), (0, 0, z + h)], [t / 2 + 0.02, r * 0.88, r, NECK], col, cls, n=12)  # 12 sides: with 8 it read as a faceted cone
    return z + h


def band(s, z, h, col, r=HR + 0.07, cls="Body"):
    """A ring round the handle, h tall, centred on z."""
    s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, cls, n=SIDES)


def wraps(s, z, count, cols, step=0.13, r=HR + 0.04, h=0.1):
    """Cloth or tape wound round the handle: thin bands, stacked upward from z."""
    for i in range(count):
        band(s, z + i * step, h, cols[i % len(cols)], r=r)


def socket(s, z0, z1, col, r=0.3, y=-0.14, cls="Body"):
    """The cone that runs from the handle down over the blade: the front with y below zero, the back with y above."""
    s.tube([(0, y * 0.45, z0), (0, y, z1)], [r, 0.05], col, cls, n=SIDES)  # one straight cone: a bend in it shaded as a hard step


def grip_t(s, z, bar, cap, sleeve, w=1.3, r=0.2):
    """A T grip on top of the handle (the handle ends at z). Returns the top."""
    s.tube([(0, 0, z - 0.26), (0, 0, z + 0.22)], HR + 0.04, sleeve, n=SIDES)
    zb = z + 0.28
    s.tube([(-w / 2, 0, zb), (w / 2, 0, zb)], r, bar, n=SIDES)
    for sd in (-1, 1):  # the end caps, chamfered at the tip (a flat cut read as hard)
        s.tube([(sd * (w / 2 - 0.05), 0, zb), (sd * (w / 2 + 0.11), 0, zb), (sd * (w / 2 + 0.17), 0, zb)], [r * 1.25, r * 1.25, r * 0.9], cap, n=SIDES)
    return zb + r


def grip_d(s, z, fork, bar, w=1.2, h=0.95, r=0.15, stem_col=None):
    """A D grip: a fork that opens from the handle and a bar across the top. Returns the top."""
    s.tube([(0, 0, z - 0.26), (0, 0, z + 0.08)], HR + 0.04, stem_col or fork, n=SIDES)
    for sd in (-1, 1):
        s.tube(smooth([(0, 0, z - 0.02), (sd * w * 0.32, 0, z + h * 0.22), (sd * w * 0.5, 0, z + h * 0.55), (sd * w * 0.5, 0, z + h)], 2), r, fork, n=6)
    s.tube([(-w / 2 - 0.07, 0, z + h), (w / 2 + 0.07, 0, z + h)], r * 1.4, bar, n=SIDES)
    return z + h + r * 1.4


def grip_ring(s, z, col, R=0.42, r=0.15, bar=None):
    """An O grip: a round loop on top of the handle (the handle ends at z). Returns the top."""
    s.tube([(0, 0, z - 0.26), (0, 0, z + 0.1)], HR + 0.04, bar or col, n=SIDES)
    s.ring((0, 0, z + R + 0.02), R, r, col, axis="Y", n=6, m=12)
    return z + 2 * R + r


def spade(w, L, belly=0.5):
    """Round-point spade outline, w wide and L tall, with rounded shoulders (a corner there shaded as a facet)."""
    h = w / 2
    return outline_of([(0, L)] + curve2([(h * 0.6, L), (h * 0.94, L - 0.07), (h, L - 0.32), (h, L * belly), (h * 0.74, L * 0.24), (h * 0.36, L * 0.06), (0, 0)], 3))


def ngon(c, r, n, start=90.0, sx=1.0):
    """A regular outline with n corners round c = (x, z)."""
    return [(c[0] + r * sx * math.cos(math.radians(start + i * 360.0 / n)), c[1] + r * math.sin(math.radians(start + i * 360.0 / n))) for i in range(n)]


def helix(z0, z1, turns, R, start=0.0, steps=12):
    """Points of a spiral round the handle from z0 up to z1."""
    return [(R * math.cos(math.radians(start) + 2 * math.pi * turns * i / steps), R * math.sin(math.radians(start) + 2 * math.pi * turns * i / steps), z0 + (z1 - z0) * i / steps) for i in range(steps + 1)]


def wound(s, z0, z1, col, pole=HR, turns=4.0, depth=0.03, lift=0.012, start=0.0, n=SIDES, per_turn=5, cls="Body"):
    """A grip wrap as ONE cylinder whose radius follows a spiral: the valleys sit `lift` clear of a pole of radius
    `pole`, the ridge `depth` higher. (A cord wound round the stick as its own thin tube read as a spring, and a
    spiral tube is on the research's reject list.) The ridge fades out at both ends, so the wrap closes on the pole.
    Put it inside `with details(s):` so it gets no outline shell. On the 0.27 handle it is thicker than HAND_R:
    keep it out of the HAND stretch there. Returns z1."""
    b, st = s._begin(cls)
    m = max(3, int(round(turns * per_turn)))
    base = pole * 1.07 + lift  # 1.07: a pole is that much thicker at its low end (shaft)
    rings = []
    for i in range(m + 1):
        f = i / m
        fade = min(1.0, i, m - i)
        ring = []
        for k in range(n):
            a = 2 * math.pi * k / n
            r = base + depth * fade * max(0.0, math.cos(a - math.radians(start) - 2 * math.pi * turns * f)) ** 2
            ring.append(b.verts.new((-math.sin(a) * r, math.cos(a) * r, z0 + (z1 - z0) * f)))
        rings.append(ring)
    for i in range(m):
        A, B = rings[i], rings[i + 1]
        for k in range(n):
            k2 = (k + 1) % n
            b.faces.new((A[k], A[k2], B[k2]))  # split along the spiral, so the ridge is a clean crease
            b.faces.new((A[k], B[k2], B[k]))
    for ring, flip in ((rings[0], True), (rings[-1], False)):
        c = b.verts.new(sum((v.co for v in ring), Vector()) / n)
        for k in range(n):
            k2 = (k + 1) % n
            b.faces.new((c, ring[k2], ring[k]) if flip else (c, ring[k], ring[k2]))
    s._end(cls, st, col)
    return z1


def taper(r0, r1, count):
    return [r0 + (r1 - r0) * i / (count - 1) for i in range(count)]


def check_hand(s):
    """How far from the handle's axis anything reaches in the stretch where the hand closes round it."""
    worst = 0.0
    for cls, b in s.bms.items():
        if cls.startswith("Float") or cls == "Mark":
            continue
        for e in b.edges:
            a, c = e.verts[0].co, e.verts[1].co
            lo, hi = max(min(a.z, c.z), HAND[0]), min(max(a.z, c.z), HAND[1])
            if lo > hi:
                continue
            for k in range(5):  # sample the part of the edge inside the stretch
                z = lo + (hi - lo) * k / 4
                f = 0.0 if abs(c.z - a.z) < 1e-9 else (z - a.z) / (c.z - a.z)
                p = a.lerp(c, min(max(f, 0.0), 1.0))
                worst = max(worst, math.hypot(p.x, p.y))
    return worst
