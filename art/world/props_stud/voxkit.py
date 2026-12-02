"""Stud voxel kit for Dig for Animals' world props (fences, trees, bushes, lamps ...). Pure numpy, so it also runs
outside Blender: shapes on a half-stud grid, greedy meshing per colour, UVs in studs for the shared stud overlay, and
the checks every prop must pass. build.py turns the result into Blender objects, renders and a GLB.

Units and axes: 1 unit = 1 Roblox stud. Blender axes: X right, Y back, Z up, front = -Y. A prop's origin is the
middle of its footprint on the ground (z = 0).

Studs: every face of a studded cell gets the stud overlay, one stud per stud, as long as the merged face is a whole
number of studs both ways; a face of another size is drawn smooth (its UVs sit on a clear texel), so a half-stud trim
never shows half a stud. Shapes meant to carry studs are therefore built on the whole-stud grid (grain 1).
"""
import math
import numpy as np

CELL = 0.5                 # studs per grid cell
CLEAR_UV = (0.03, 0.03)    # a fully clear texel of StudOverlay.png: smooth faces sample only this
EPS = 1e-6

# face directions: (axis, sign) -> (u axis, u sign, v axis, v sign); v runs up the face for the side faces so the
# overlay's lit rim stays on top, u runs to the right as seen from outside
UVMAP = {
    (2, 1): (0, 1, 1, 1),     # top: u = x, v = y
    (2, -1): (0, 1, 1, -1),   # bottom: u = x, v = -y
    (1, -1): (0, 1, 2, 1),    # front: u = x, v = z
    (1, 1): (0, -1, 2, 1),    # back: u = -x, v = z
    (0, 1): (1, 1, 2, 1),     # right: u = y, v = z
    (0, -1): (1, -1, 2, 1),   # left: u = -y, v = z
}


def lattice(c, grain, offset=0.0):
    """the centre of the grain-sized block each coordinate falls in (grain 1: whole studs); offset moves the
    blocks' edges (a 2-stud grain with offset 1 puts layer faces on odd heights)"""
    return np.floor((c - offset) / grain) * grain + grain / 2 + offset


class Grid:
    """A prop under construction. Later shapes overwrite earlier ones (paint eyes after the head)."""

    def __init__(self, x=(-8, 8), y=(-8, 8), z=(0, 16)):
        for a, b in (x, y, z):
            assert abs(a / CELL - round(a / CELL)) < EPS and abs(b / CELL - round(b / CELL)) < EPS, 'grid bounds off the half-stud grid'
        self.lo = np.array([x[0], y[0], z[0]], float)
        self.n = tuple(int(round((b - a) / CELL)) for a, b in (x, y, z))
        self.key = np.zeros(self.n, np.int16)          # 0 empty, else index into self.names + 1
        self.stud = np.zeros(self.n, bool)
        self.names = []
        ax = [self.lo[i] + (np.arange(self.n[i]) + 0.5) * CELL for i in range(3)]
        self.X, self.Y, self.Z = np.meshgrid(*ax, indexing='ij')   # cell centres in studs

    def k(self, name):
        if name not in self.names:
            self.names.append(name)
        return self.names.index(name) + 1

    # ------------------------------------------------------------------ painting
    def paint(self, mask, colour, stud=True):
        """colour: a palette name, or an array of names (one per True cell of mask, in C order)"""
        if not mask.any():
            return
        if isinstance(colour, str):
            self.key[mask] = self.k(colour)
        else:
            colour = np.asarray(colour)
            ids = np.array([self.k(c) for c in colour.tolist()], np.int16) if colour.size < 64 else None
            if ids is None:
                uniq, inv = np.unique(colour, return_inverse=True)
                lut = np.array([self.k(c) for c in uniq.tolist()], np.int16)
                ids = lut[inv.reshape(-1)]
            self.key[mask] = ids
        self.stud[mask] = stud

    def clear(self, mask):
        self.key[mask] = 0
        self.stud[mask] = False

    def box(self, x0, x1, y0, y1, z0, z1, colour, stud=True):
        m = (self.X > x0) & (self.X < x1) & (self.Y > y0) & (self.Y < y1) & (self.Z > z0) & (self.Z < z1)
        self.paint(m, colour, stud)
        return m

    def cut(self, x0, x1, y0, y1, z0, z1):
        m = (self.X > x0) & (self.X < x1) & (self.Y > y0) & (self.Y < y1) & (self.Z > z0) & (self.Z < z1)
        self.clear(m)

    def shape(self, fn, colour, grain=1.0, stud=True, only_empty=False, offset=(0.0, 0.0, 0.0)):
        """fn(X, Y, Z) -> bool mask, evaluated at the centres of grain-sized blocks (grain 1 = whole studs, the size
        that carries studs; 0.5 = fine detail; 2 = coarse, for clouds; a 3-tuple gives each axis its own grain, and
        offset moves the blocks' edges per axis). colour: a name or fn(X, Y, Z) -> names for the masked blocks."""
        grains = grain if isinstance(grain, (tuple, list)) else (grain, grain, grain)
        X, Y, Z = (lattice(c, gr, off) for c, gr, off in zip((self.X, self.Y, self.Z), grains, offset))
        m = fn(X, Y, Z)
        if only_empty:
            m = m & (self.key == 0)
        if callable(colour):
            colour = colour(X[m], Y[m], Z[m])
        self.paint(m, colour, stud)
        return m

    def blob(self, cx, cy, cz, rx, ry, rz, colour, grain=1.0, lumpy=0.0, seed=0, stud=True, flat=None, offset=(0.0, 0.0, 0.0), power=2.0):
        """a lumpy ellipsoid (leaf clump, boulder, cloud). flat: cut everything below this height. power above 2 makes
        it a rounded box (3: a clump that still fills its box's corners enough to meet its neighbours)"""
        def fn(X, Y, Z):
            d = np.abs((X - cx) / rx) ** power + np.abs((Y - cy) / ry) ** power + np.abs((Z - cz) / rz) ** power
            n = np.sin(X * 0.9 + seed) * np.sin(Y * 0.7 + 2 * seed) * np.sin(Z * 0.8 + 3 * seed) if lumpy else 0
            m = d < 1 + lumpy * n
            return m if flat is None else m & (Z > flat)
        return self.shape(fn, colour, grain, stud, offset=offset)

    # ------------------------------------------------------------------ meshing
    def quads(self):
        """greedy-merged visible faces: {name: [(corners 4x3, normal, uvs 4x2, studded), ...]} and stats"""
        occ = self.key > 0
        out = {nm: [] for nm in self.names}
        partial = 0
        for axis in range(3):
            others = [a for a in range(3) if a != axis]
            for sgn in (-1, 1):
                nb = np.zeros_like(occ)
                src = [slice(None)] * 3
                dst = [slice(None)] * 3
                if sgn > 0:
                    dst[axis] = slice(0, -1); src[axis] = slice(1, None)
                else:
                    dst[axis] = slice(1, None); src[axis] = slice(0, -1)
                nb[tuple(dst)] = occ[tuple(src)]
                exposed = occ & ~nb
                ua, us, va, vs = UVMAP[(axis, sgn)]
                for i in range(self.n[axis]):
                    E = np.take(exposed, i, axis)
                    if not E.any():
                        continue
                    K = np.take(self.key, i, axis)
                    S = np.take(self.stud, i, axis)
                    plane = self.lo[axis] + (i + (1 if sgn > 0 else 0)) * CELL
                    for kid in np.unique(K[E]):
                        for st in (False, True):
                            M = E & (K == kid) & (S == st)
                            if not M.any():
                                continue
                            for r, c, h, w in (stud_rects(M) if st else greedy(M)):
                                q = self._quad(axis, sgn, others, plane, r, c, h, w)
                                corners, normal = q
                                uvs, studded = face_uvs(corners, ua, us, va, vs, st)
                                if st and not studded:
                                    partial += 1
                                out[self.names[kid - 1]].append((corners, normal, uvs, studded))
        return out, partial

    def _quad(self, axis, sgn, others, plane, r, c, h, w):
        p0 = self.lo[others[0]] + r * CELL
        p1 = self.lo[others[0]] + (r + h) * CELL
        q0 = self.lo[others[1]] + c * CELL
        q1 = self.lo[others[1]] + (c + w) * CELL
        pts = []
        for a, b in ((p0, q0), (p1, q0), (p1, q1), (p0, q1)):
            v = [0.0, 0.0, 0.0]
            v[axis] = plane; v[others[0]] = a; v[others[1]] = b
            pts.append(v)
        pts = np.array(pts)
        normal = np.zeros(3); normal[axis] = sgn
        if np.dot(np.cross(pts[1] - pts[0], pts[2] - pts[0]), normal) < 0:
            pts = pts[[0, 3, 2, 1]]
        return pts, normal

    # ------------------------------------------------------------------ checks
    def floating(self, allow=()):
        """cells in pieces that touch neither the ground (z = lo) nor the biggest piece; names in allow may float"""
        occ = self.key > 0
        lab = np.zeros(self.n, np.int32)
        sizes = []
        cur = 0
        for start in zip(*np.nonzero(occ)):
            if lab[start]:
                continue
            cur += 1
            stack = [start]; lab[start] = cur; count = 0; grounded = False
            while stack:
                x, y, z = stack.pop(); count += 1
                if z == 0:
                    grounded = True
                for dx, dy, dz in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)):
                    a, b, c = x + dx, y + dy, z + dz
                    if 0 <= a < self.n[0] and 0 <= b < self.n[1] and 0 <= c < self.n[2] and occ[a, b, c] and not lab[a, b, c]:
                        lab[a, b, c] = cur; stack.append((a, b, c))
            sizes.append((count, grounded, cur))
        if not sizes:
            return 0, 0
        biggest = max(sizes)[2]
        bad = 0
        allowed = {self.k(nm) for nm in allow if nm in self.names}
        for count, grounded, lid in sizes:
            if lid == biggest or grounded:
                continue
            piece = lab == lid
            if allowed and np.isin(self.key[piece], list(allowed)).all():
                continue
            bad += count
        return len(sizes), bad

    def bounds(self):
        occ = self.key > 0
        idx = np.argwhere(occ)
        lo = self.lo + idx.min(0) * CELL
        hi = self.lo + (idx.max(0) + 1) * CELL
        return lo, hi


def greedy(M):
    """rectangles (row, col, height, width) covering the True cells of a 2D mask"""
    M = M.copy()
    H, W = M.shape
    rects = []
    for r in range(H):
        row = M[r]
        if not row.any():
            continue
        c = 0
        while c < W:
            if not row[c]:
                c += 1
                continue
            w = 1
            while c + w < W and row[c + w]:
                w += 1
            h = 1
            while r + h < H and M[r + h, c:c + w].all():
                h += 1
            M[r:r + h, c:c + w] = False
            rects.append((r, c, h, w))
            c += w
    return rects


def components(M):
    """4-connected pieces of a 2D mask, each as its own mask"""
    lab = np.zeros(M.shape, np.int32)
    out = []
    H, W = M.shape
    for start in zip(*np.nonzero(M)):
        if lab[start]:
            continue
        n = len(out) + 1
        lab[start] = n
        stack = [start]
        while stack:
            r, c = stack.pop()
            for a, b in ((r + 1, c), (r - 1, c), (r, c + 1), (r, c - 1)):
                if 0 <= a < H and 0 <= b < W and M[a, b] and not lab[a, b]:
                    lab[a, b] = n
                    stack.append((a, b))
        out.append(lab == n)
    return out


def stud_rects(M):
    """rectangles for a studded face mask: each piece is first covered with whole-stud squares (2 x 2 cells) on the
    stud lattice that covers the most of it, so an odd-width board or trunk still gets whole studs; what is left over
    (half-stud trims) is merged as usual and drawn smooth unless it happens to be a whole number of studs"""
    rects = []
    for comp in components(M):
        best, bestB = None, None
        for op in (0, 1):
            for oq in (0, 1):
                sub = comp[op:, oq:]
                h2, w2 = sub.shape[0] // 2, sub.shape[1] // 2
                if h2 == 0 or w2 == 0:
                    continue
                s = sub[:h2 * 2, :w2 * 2]
                B = s[0::2, 0::2] & s[1::2, 0::2] & s[0::2, 1::2] & s[1::2, 1::2]
                if best is None or B.sum() > best[0]:
                    best, bestB = (B.sum(), op, oq), B
        left = comp.copy()
        if best is not None and best[0] > 0:
            _, op, oq = best
            for r, c, h, w in greedy(bestB):
                rr, cc = op + 2 * r, oq + 2 * c
                rects.append((rr, cc, 2 * h, 2 * w))
                left[rr:rr + 2 * h, cc:cc + 2 * w] = False
        rects.extend(greedy(left))
    return rects


def face_uvs(corners, ua, us, va, vs, studded):
    """UVs in studs; a studded face that is a whole number of studs both ways starts on a stud edge, any other face
    samples the clear texel"""
    u = corners[:, ua] * us
    v = corners[:, va] * vs
    eu, ev = u.max() - u.min(), v.max() - v.min()
    whole = abs(eu - round(eu)) < EPS and abs(ev - round(ev)) < EPS
    if studded and whole:
        ou = -(u.min() - math.floor(u.min() + EPS))
        ov = -(v.min() - math.floor(v.min() + EPS))
        return np.stack([u + ou, v + ov], 1), True
    return np.tile(np.array(CLEAR_UV), (4, 1)), False


def srgb_to_linear(c):
    c = c / 255.0
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def leaf_tones(cz, rz, tones, wobble=0.0):
    """colour by height inside one clump: the underside dark, the middle the main tone, the top the lit one"""
    tones = np.array(tones)

    def f(X, Y, Z):
        t = (Z - cz) / rz
        if wobble:
            t = t + wobble * np.sin(X * 1.3 + Y * 0.9)
        idx = np.digitize(t, [-0.35, 0.45])
        return tones[idx]
    return f
