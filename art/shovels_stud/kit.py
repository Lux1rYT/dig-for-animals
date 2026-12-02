"""Stud shovels kit (Dig for Animals, 2026-12-02).

Every shovel is a small set of Roblox Parts: blocks and wedges, square studs on the big blade faces only. This file is
plain Python (no Blender): the data model, the mirror and group helpers, the checks, and the exports. Blender is only
used to draw previews (render_blender.py); Roblox builds the same parts from the Luau data (roblox/StudShovels).

Design space, in studs: X = right (+) and left, Y = depth with the blade's front at -Y, Z = up.
The blade's lowest point is z = 0 and the shaft runs up the Z axis at x = y = 0.
All sizes sit on a 1/8 stud grid (LihFolk note "Voxel Scale Grids and Stud Alignment": binary fractions only).

Part frames: a part has a centre, a rotation matrix R (its columns are the part's local X, Y, Z axes in design space)
and a size along those local axes. A wedge follows Roblox's WedgePart: the triangle lies in local Y-Z with its right
angle at (-Y, +Z); it is `size.x` thick. Studs are named by local face: +x -x +y -y +z -z.
"""
import colorsys
import json
import math
from contextlib import contextmanager

GRID = 0.125
RARITIES = ['Common', 'Uncommon', 'Rare', 'Epic', 'Legendary', 'Mythic', 'Secret']
# Triangle budget per shovel (a block is 12 triangles, a wedge 8). The old painted meshes were 984 to 4,864.
BUDGET = {'Common': 260, 'Uncommon': 360, 'Rare': 460, 'Epic': 560, 'Legendary': 680, 'Mythic': 800, 'Secret': 960}
# Glow (Neon) is kept for the top of the ladder (LihFolk note "Voxel Chibi Heroes - Class Roster and Rarity Ladder").
GLOW_FROM = 'Epic'
FACES = ['+x', '-x', '+y', '-y', '+z', '-z']   # Roblox: Right, Left, Top, Bottom, Back, Front (of the part itself)
TRIS = {'B': 12, 'W': 8}
GRIP_MAX = 3.875                 # highest allowed grip point above the tip (see qa)
HAND = (0.5, 0.5, 0.4375)        # half-size of the space the fist needs round the shaft at the grip point
HAND_OK = ('Handle', 'Wrap')     # parts that may pass through that space


# ---------- vectors and 3x3 matrices (rows) ----------
def vadd(a, b): return (a[0] + b[0], a[1] + b[1], a[2] + b[2])
def vsub(a, b): return (a[0] - b[0], a[1] - b[1], a[2] - b[2])
def vmul(a, s): return (a[0] * s, a[1] * s, a[2] * s)
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def vlen(a): return math.sqrt(dot(a, a))
def vnorm(a):
    n = vlen(a)
    return (a[0] / n, a[1] / n, a[2] / n)


IDENT = ((1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0))


def mmul(A, B): return tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def mvec(A, v): return tuple(A[i][0] * v[0] + A[i][1] * v[1] + A[i][2] * v[2] for i in range(3))
def mT(A): return tuple(tuple(A[j][i] for j in range(3)) for i in range(3))
def mcols(A): return [tuple(A[i][j] for i in range(3)) for j in range(3)]
def from_cols(x, y, z): return tuple((x[i], y[i], z[i]) for i in range(3))


def rot(rx=0.0, ry=0.0, rz=0.0):
    """Rotation matrix from degrees: about X first, then Y, then Z (fixed design axes)."""
    a, b, c = (math.radians(v) for v in (rx, ry, rz))
    X = ((1, 0, 0), (0, math.cos(a), -math.sin(a)), (0, math.sin(a), math.cos(a)))
    Y = ((math.cos(b), 0, math.sin(b)), (0, 1, 0), (-math.sin(b), 0, math.cos(b)))
    Z = ((math.cos(c), -math.sin(c), 0), (math.sin(c), math.cos(c), 0), (0, 0, 1))
    return mmul(Z, mmul(Y, X))


def tone(hex_, dv=0.0, ds=0.0, dh=0.0):
    """A lighter or darker shade of a colour: value, saturation and hue shifts (fractions)."""
    h = hex_.lstrip('#')
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    hh, s, v = colorsys.rgb_to_hsv(r, g, b)
    hh = (hh + dh) % 1.0
    s = min(1.0, max(0.0, s + ds))
    v = min(1.0, max(0.0, v + dv))
    r, g, b = colorsys.hsv_to_rgb(hh, s, v)
    return '%02X%02X%02X' % (round(r * 255), round(g * 255), round(b * 255))


class Shovel:
    def __init__(self, id, name, rarity, mascot='', idea=''):
        assert rarity in RARITIES, rarity
        self.id, self.name, self.rarity, self.mascot, self.idea = id, name, rarity, mascot, idea
        self.pal = {}
        self.parts = []
        self._frames = [(IDENT, (0.0, 0.0, 0.0))]
        self.grip_z = None      # where the hand holds the shaft
        self.tip = (0.0, 0.0, 0.0)
        self.tier = 0
        self.luck = 1.0
        self.price = 0

    # ----- palette -----
    def col(self, **kw):
        for k, v in kw.items():
            self.pal[k] = v.lstrip('#').upper()

    def tones(self, prefix, hex_, light=0.12, dark=-0.16):
        """<prefix>1 main, <prefix>2 light (edges, tops), <prefix>3 dark (backs, creases)."""
        self.col(**{prefix + '1': hex_, prefix + '2': tone(hex_, light, -0.10), prefix + '3': tone(hex_, dark, 0.06)})

    # ----- groups: everything made inside is moved together -----
    @contextmanager
    def group(self, pos=(0, 0, 0), rot_deg=(0, 0, 0)):
        R0, t0 = self._frames[-1]
        R1 = rot(*rot_deg)
        self._frames.append((mmul(R0, R1), vadd(mvec(R0, pos), t0)))
        try:
            yield
        finally:
            self._frames.pop()

    @contextmanager
    def mirror(self):
        """Parts made inside are also made mirrored left to right (in the current group's own frame)."""
        start = len(self.parts)
        yield
        R0, t0 = self._frames[-1]
        for p in list(self.parts[start:]):
            self.parts.append(_mirrored(p, R0, t0))

    @contextmanager
    def tilt(self, pivot, rot_deg):
        """Parts made inside are turned about `pivot` (they are still written in ordinary coordinates)."""
        R0, t0 = self._frames[-1]
        R1 = rot(*rot_deg)
        shift = vsub(pivot, mvec(R1, pivot))
        self._frames.append((mmul(R0, R1), vadd(mvec(R0, shift), t0)))
        try:
            yield
        finally:
            self._frames.pop()

    def settle(self):
        """Move everything so the lowest point is z = 0 (a tilted blade ends a hair off it)."""
        lo, _ = self.bounds()
        dz = -lo[2]
        if abs(dz) > 1e-9:
            for p in self.parts:
                p['pos'] = (p['pos'][0], p['pos'][1], p['pos'][2] + dz)
            if self.grip_z is not None:
                self.grip_z += dz
        # the tip: the lowest point nearest the centre line
        pts = [v for p in self.parts if not p['float'] for v in verts(p)]
        low = min(v[2] for v in pts)
        near = [v for v in pts if v[2] - low < 0.02]
        self.tip = (0.0, sum(v[1] for v in near) / len(near), 0.0)

    # ----- primitives -----
    def _add(self, shape, key, size, pos, R, studs, mat, float_, name, sym):
        assert key in self.pal, 'unknown colour key %s in %s' % (key, self.id)
        if mat is None:
            mat = 'plastic' if studs else 'smooth'
        if isinstance(studs, str):
            studs = {'': (), 'x': ('+x', '-x'), 'y': ('+y', '-y'), 'z': ('+z', '-z')}.get(studs, (studs,))
        R0, t0 = self._frames[-1]
        part = dict(shape=shape, key=key, size=tuple(float(s) for s in size), pos=vadd(mvec(R0, pos), t0),
                    R=mmul(R0, R), studs=tuple(sorted(studs)), mat=mat, float=bool(float_),
                    name=name or key)
        self.parts.append(part)
        if sym:
            self.parts.append(_mirrored(part, R0, t0))
        return part

    def box(self, key, size, pos, rot_deg=(0, 0, 0), studs='', mat=None, float=False, name=None, sym=False):
        return self._add('B', key, size, pos, rot(*rot_deg), studs, mat, float, name, sym)

    def slab(self, key, x0, x1, y0, y1, z0, z1, **kw):
        """A block by ranges."""
        return self.box(key, (abs(x1 - x0), abs(y1 - y0), abs(z1 - z0)), ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), **kw)

    def tri3(self, key, corner, leg_a, leg_b, thick, mat=None, float=False, name=None, sym=False):
        """A wedge from its right-angle corner and its two legs (3D vectors, at right angles). `thick` is centred on
        the triangle's plane."""
        assert abs(dot(leg_a, leg_b)) < 1e-6, 'wedge legs must be at right angles (%s)' % self.id
        yA, zA = vnorm(leg_a), vmul(vnorm(leg_b), -1)
        xA = cross(yA, zA)
        pos = vadd(corner, vadd(vmul(leg_a, 0.5), vmul(leg_b, 0.5)))
        return self._add('W', key, (thick, vlen(leg_a), vlen(leg_b)), pos, from_cols(xA, yA, zA), '', mat, float, name, sym)

    def tri(self, key, corner, leg_a, leg_b, y0, y1, **kw):
        """A wedge that lies in the blade's plane: corner and legs are (x, z) pairs, the thickness runs y0 to y1."""
        y = (y0 + y1) / 2
        return self.tri3(key, (corner[0], y, corner[1]), (leg_a[0], 0, leg_a[1]), (leg_b[0], 0, leg_b[1]), abs(y1 - y0), **kw)

    # ----- numbers -----
    def tris(self): return sum(TRIS[p['shape']] for p in self.parts)

    def bounds(self):
        pts = [v for p in self.parts for v in verts(p)]
        return [min(v[i] for v in pts) for i in range(3)], [max(v[i] for v in pts) for i in range(3)]

    def height(self):
        lo, hi = self.bounds()
        return hi[2] - lo[2]


def _mirrored(p, R0, t0):
    """The part mirrored across the X = 0 plane of the frame (R0, t0). For a wedge the thickness axis is flipped so the
    frame stays right-handed; a block's +x and -x stud faces swap for the same reason."""
    Rl = mmul(mT(R0), p['R'])
    pl = mvec(mT(R0), vsub(p['pos'], t0))
    S = ((-1, 0, 0), (0, 1, 0), (0, 0, 1))
    Rm = mmul(mmul(S, Rl), S)                      # S R S: the part's own x axis is mirrored too
    # S R S maps local (x, y, z) to the mirror image of the point local (-x, y, z): right for a block and for a wedge,
    # which are both symmetric in their local x. Faces +x and -x therefore swap.
    q = dict(p)
    q['pos'] = vadd(mvec(R0, (-pl[0], pl[1], pl[2])), t0)
    q['R'] = mmul(R0, Rm)
    swap = {'+x': '-x', '-x': '+x'}
    q['studs'] = tuple(sorted(swap.get(f, f) for f in p['studs']))
    return q


# ---------- geometry of a part (shared by the checks, the previews and the exports) ----------
def local_verts(p):
    sx, sy, sz = (s / 2 for s in p['size'])
    if p['shape'] == 'B':
        return [(x, y, z) for x in (-sx, sx) for y in (-sy, sy) for z in (-sz, sz)]
    return [(x, y, z) for x in (-sx, sx) for (y, z) in ((-sy, -sz), (-sy, sz), (sy, sz))]


def verts(p):
    return [vadd(mvec(p['R'], v), p['pos']) for v in local_verts(p)]


# Faces as vertex indices into local_verts, with the local face name (studs) or None.
BOX_FACES = [((4, 5, 7, 6), '+x'), ((0, 2, 3, 1), '-x'), ((2, 6, 7, 3), '+y'), ((0, 1, 5, 4), '-y'),
             ((1, 3, 7, 5), '+z'), ((0, 4, 6, 2), '-z')]
WEDGE_FACES = [((0, 3, 4, 1), '-y'), ((1, 4, 5, 2), '+z'), ((0, 2, 5, 3), 'slope'), ((0, 1, 2), '-x'), ((3, 5, 4), '+x')]


def faces(p):
    """[(points, normal, face name)] with the points wound so the normal points out of the part."""
    V = verts(p)
    c = tuple(sum(v[i] for v in V) / len(V) for i in range(3))
    out = []
    for idx, name in (BOX_FACES if p['shape'] == 'B' else WEDGE_FACES):
        pts = [V[i] for i in idx]
        n = cross(vsub(pts[1], pts[0]), vsub(pts[2], pts[0]))
        fc = tuple(sum(q[i] for q in pts) / len(pts) for i in range(3))
        if dot(n, vsub(fc, c)) < 0:
            pts = pts[::-1]
            n = vmul(n, -1)
        out.append((pts, vnorm(n), name))
    return out


def _clip(poly, a, b):
    """Sutherland-Hodgman: keep the part of `poly` (2D) on the left of the line a -> b."""
    out = []
    for i in range(len(poly)):
        p, q = poly[i], poly[(i + 1) % len(poly)]
        sp = (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        sq = (b[0] - a[0]) * (q[1] - a[1]) - (b[1] - a[1]) * (q[0] - a[0])
        if sp >= 0:
            out.append(p)
        if (sp >= 0) != (sq >= 0) and abs(sp - sq) > 1e-12:
            t = sp / (sp - sq)
            out.append((p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t))
    return out


def _area(poly):
    return abs(sum(poly[i][0] * poly[(i + 1) % len(poly)][1] - poly[(i + 1) % len(poly)][0] * poly[i][1] for i in range(len(poly)))) / 2


def _overlap_area(pa, pb, n):
    """Area shared by two polygons that lie in the same plane with normal n."""
    u = vnorm(cross(n, (1, 0, 0) if abs(n[0]) < 0.9 else (0, 1, 0)))
    v = cross(n, u)
    A = [(dot(p, u), dot(p, v)) for p in pa]
    B = [(dot(p, u), dot(p, v)) for p in pb]
    if sum(A[i][0] * A[(i + 1) % len(A)][1] - A[(i + 1) % len(A)][0] * A[i][1] for i in range(len(A))) < 0:
        A = A[::-1]
    if sum(B[i][0] * B[(i + 1) % len(B)][1] - B[(i + 1) % len(B)][0] * B[i][1] for i in range(len(B))) < 0:
        B = B[::-1]
    poly = A
    for i in range(len(B)):
        poly = _clip(poly, B[i], B[(i + 1) % len(B)])
        if len(poly) < 3:
            return 0.0
    return _area(poly)


def _separated(pa, pb, tol):
    """True when two convex parts are further apart than tol (separating axis test on face normals and edge crosses)."""
    Va, Vb = verts(pa), verts(pb)
    axes = [n for _, n, _ in faces(pa)] + [n for _, n, _ in faces(pb)]
    ea = [vnorm(c) for c in mcols(pa['R'])]
    eb = [vnorm(c) for c in mcols(pb['R'])]
    for a in ea:
        for b in eb:
            c = cross(a, b)
            if vlen(c) > 1e-6:
                axes.append(vnorm(c))
    for ax in axes:
        a0, a1 = min(dot(v, ax) for v in Va), max(dot(v, ax) for v in Va)
        b0, b1 = min(dot(v, ax) for v in Vb), max(dot(v, ax) for v in Vb)
        if a0 > b1 + tol or b0 > a1 + tol:
            return True
    return False


def qa(S):
    """Checks that need no render. Returns a list of findings (empty = clean)."""
    out = []
    n = S.tris()
    if n > BUDGET[S.rarity]:
        out.append('over budget: %d triangles (limit %d for %s)' % (n, BUDGET[S.rarity], S.rarity))
    lo, hi = S.bounds()
    if abs(lo[2]) > 1e-6:
        out.append('lowest point is z = %.3f, not 0' % lo[2])
    H = hi[2] - lo[2]
    if not 5.5 <= H <= 7.5:
        out.append('height %.2f outside 5.5 to 7.5 studs' % H)
    if S.grip_z is None:
        out.append('no grip height set')
    else:
        # The hand sits about 3.9 studs above the ground (R15, arm raised in the stock tool pose), so a grip point
        # higher up the shaft than that pushes the tip into the ground.
        if S.grip_z > GRIP_MAX + 1e-6:
            out.append('grip at z = %.2f: above %.2f the tip goes into the ground when the shovel is held' % (S.grip_z, GRIP_MAX))
        hand = dict(shape='B', size=(HAND[0] * 2, HAND[1] * 2, HAND[2] * 2), pos=(0.0, 0.0, S.grip_z), R=IDENT)
        for i, p in enumerate(S.parts):
            if p['name'] in HAND_OK or p['float']:
                continue
            if not _separated(hand, p, -0.02):
                out.append('part %d %s sits where the hand holds the shaft (z %.2f to %.2f)' % (i, p['name'], S.grip_z - HAND[2], S.grip_z + HAND[2]))
    # glow only from GLOW_FROM upward
    if RARITIES.index(S.rarity) < RARITIES.index(GLOW_FROM) and any(p['mat'] == 'neon' for p in S.parts):
        out.append('Neon on a %s shovel (glow starts at %s)' % (S.rarity, GLOW_FROM))
    for i, p in enumerate(S.parts):
        if min(p['size']) < GRID - 1e-6:
            out.append('part %d %s thinner than %.3f: %s' % (i, p['name'], GRID, p['size']))
        straight = all(abs(abs(v) - round(abs(v))) < 1e-6 for row in p['R'] for v in row)
        for s in p['size']:
            if p['shape'] == 'B' and straight and abs(s / GRID - round(s / GRID)) > 1e-6:
                out.append('part %d %s size %s is off the 1/8 grid' % (i, p['name'], p['size']))
                break
        # studded faces must be whole studs, or Roblox cuts a stud at the edge
        for f in p['studs']:
            ax = 'xyz'.index(f[1])
            a, b = [p['size'][j] for j in range(3) if j != ax]
            if abs(a - round(a)) > 1e-6 or abs(b - round(b)) > 1e-6:
                out.append('part %d %s: studded face %s is %.3f x %.3f, not whole studs' % (i, p['name'], f, a, b))
    # two faces on the same plane, facing the same way, overlapping: they flicker in Roblox
    F = [faces(p) for p in S.parts]
    for i in range(len(S.parts)):
        for j in range(i + 1, len(S.parts)):
            pi, pj = S.parts[i], S.parts[j]
            if _separated(pi, pj, 0.0):
                continue
            for (pa, na, fa) in F[i]:
                for (pb, nb, fb) in F[j]:
                    if dot(na, nb) < 0.9999 or abs(dot(na, vsub(pa[0], pb[0]))) > 2e-3:
                        continue
                    same_look = pi['key'] == pj['key'] and pi['mat'] == pj['mat'] and (fa in pi['studs']) == (fb in pj['studs']) and fa not in pi['studs']
                    if same_look:
                        continue
                    ar = _overlap_area(pa, pb, na)
                    if ar > 1e-3:
                        out.append('flicker: %d %s and %d %s share a face plane (%.3f sq studs)' % (i, pi['name'], j, pj['name'], ar))
    # every part that does not float must touch the rest (search from the first part)
    solid = [i for i, p in enumerate(S.parts) if not p['float']]
    if solid:
        seen, todo = {solid[0]}, [solid[0]]
        while todo:
            a = todo.pop()
            for b in solid:
                if b not in seen and not _separated(S.parts[a], S.parts[b], 0.01):
                    seen.add(b)
                    todo.append(b)
        for i in solid:
            if i not in seen:
                out.append('loose: part %d %s touches nothing' % (i, S.parts[i]['name']))
    return out


# ---------- exports ----------
def to_json(S):
    """Everything the preview renderer needs: faces as points, with colour, material and stud texture coordinates."""
    parts = []
    for p in S.parts:
        fl = []
        L = local_verts(p)
        W = verts(p)
        key = {tuple(round(c, 6) for c in w): l for w, l in zip(W, L)}
        for pts, n, name in faces(p):
            studded = name in p['studs']
            uv = None
            if studded:
                ax = 'xyz'.index(name[1])
                a, b = [j for j in range(3) if j != ax]
                uv = [(key[tuple(round(c, 6) for c in q)][a] + p['size'][a] / 2, key[tuple(round(c, 6) for c in q)][b] + p['size'][b] / 2) for q in pts]
            fl.append(dict(pts=[[round(c, 5) for c in q] for q in pts], studs=studded, uv=uv))
        parts.append(dict(name=p['name'], color=S.pal[p['key']], mat=p['mat'], float=p['float'], faces=fl))
    lo, hi = S.bounds()
    return dict(id=S.id, name=S.name, rarity=S.rarity, tier=S.tier, luck=S.luck, price=S.price, mascot=S.mascot,
                idea=S.idea, tris=S.tris(), parts_n=len(S.parts), lo=lo, hi=hi, grip_z=S.grip_z, parts=parts)


# Design space to Roblox: (x, y, z) -> (-x, z, y). A proper rotation, so frames stay right-handed. Front (-Y) becomes
# Roblox -Z (LookVector), up (Z) becomes Roblox Y. Positions are written relative to the grip point.
def _rbx(v): return (-v[0], v[2], v[1])


MAT_CODE = {'plastic': 'P', 'smooth': 'S', 'neon': 'N', 'glass': 'G'}


def _num(x):
    s = ('%.4f' % x).rstrip('0').rstrip('.')
    return '0' if s in ('-0', '') else s


def _v3(v): return 'Vector3.new(%s, %s, %s)' % tuple(_num(c) for c in v)


def to_luau(S):
    g = (0.0, 0.0, S.grip_z)
    lo, hi = S.bounds()
    L = ['-- %s (generated by art/shovels_stud/build.py; do not edit by hand). Build it with ShovelBuild.' % S.id,
         '-- Parts: { shape, colour key, size, position, x axis, y axis, z axis, stud faces, material, float, name }',
         '--   shape B = block, W = wedge. Stud faces: six flags in the order Right Left Top Bottom Back Front.',
         '--   material P = Plastic (takes studs), S = SmoothPlastic, N = Neon, G = Glass. Positions are relative to the grip.',
         'return {',
         '\tId = "%s", Name = "%s", Rarity = "%s", Tier = %d, Luck = %s, Mascot = "%s",' % (S.id, S.name, S.rarity, S.tier, _num(S.luck), S.mascot),
         '\tTriangles = %d, Height = %s, GripHeight = %s,' % (S.tris(), _num(hi[2] - lo[2]), _num(S.grip_z)),
         '\tTip = %s,' % _v3(_rbx(vsub(S.tip, g))),
         '\tColors = { ' + ', '.join('%s = "%s"' % (k, v) for k, v in sorted(S.pal.items()) if any(p['key'] == k for p in S.parts)) + ' },',
         '\tParts = {']
    for p in S.parts:
        cx, cy, cz = (_rbx(c) for c in mcols(p['R']))
        flags = ''.join('1' if f in p['studs'] else '0' for f in FACES)
        L.append('\t\t{ "%s", "%s", %s, %s, %s, %s, %s, "%s", "%s", %d, "%s" },' % (
            p['shape'], p['key'], _v3(p['size']), _v3(_rbx(vsub(p['pos'], g))), _v3(cx), _v3(cy), _v3(cz), flags,
            MAT_CODE[p['mat']], 1 if p['float'] else 0, p['name']))
    L += ['\t},', '}', '']
    return '\n'.join(L)


def dump(shovels, path):
    json.dump([to_json(S) for S in shovels], open(path, 'w', encoding='utf8'), separators=(',', ':'))
