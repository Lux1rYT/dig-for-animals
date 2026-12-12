"""Dig for Animals: spear-look shovels, group A (tiers 1, 2, 4, 5, 6, 7, 8), built from the approved drawings
(concepts/designs_c2_a.py; t06 from concepts/designs_c1.py). See BRIEF_spear_3d.md.

The drawings' coordinates are used as they are (x across, the drawing's y is z here, blade tip at z = 0). Their
smooth() curves are rebuilt by path() below (the same Catmull-Rom as cubic Beziers, corners marked "c" kept sharp).
"""
import math
import random

import long_parts as P
import shovel_kit as K
from designs_spear import PR, new, ring, lathe, leaf, sprig, resample, strap, wrap, zigzag, clip_convex, poly_area, star, loop, ribbon, bolt  # noqa: F401
from mathutils import Vector  # noqa: F401
from shovel_kit import curve2, move, rot, scaled  # noqa: F401

DARK = "#2B2118"  # eyes, noses and mouth lines of the whole group (one palette cell)


# ------------------------------------------------------------------------------------------------- helpers


def bez(p0, c1, c2, p3, t):
    u = 1 - t
    return (u ** 3 * p0[0] + 3 * u * u * t * c1[0] + 3 * u * t * t * c2[0] + t ** 3 * p3[0],
            u ** 3 * p0[1] + 3 * u * u * t * c1[1] + 3 * u * t * t * c2[1] + t ** 3 * p3[1])


def path(pts, k=2, closed=True):
    """The drawings' smooth(): (x, z) points, or (x, z, "c") for a sharp corner, joined by a Catmull-Rom curve drawn
    as cubic Beziers (a corner, and the ends of an open path, keep a zero tangent). k points a span."""
    n = len(pts)
    xy = [(p[0], p[1]) for p in pts]
    corner = [len(p) > 2 for p in pts]

    def tan(i):
        if corner[i] or (not closed and i in (0, n - 1)):
            return (0.0, 0.0)
        a, b = xy[(i - 1) % n], xy[(i + 1) % n]
        return ((b[0] - a[0]) / 6, (b[1] - a[1]) / 6)

    out = []
    for i in range(n if closed else n - 1):
        j = (i + 1) % n
        t0, t1 = tan(i), tan(j)
        c1 = (xy[i][0] + t0[0], xy[i][1] + t0[1])
        c2 = (xy[j][0] - t1[0], xy[j][1] - t1[1])
        for m in range(k):
            out.append(bez(xy[i], c1, c2, xy[j], m / k))
    if not closed:
        out.append(xy[-1])
    return out


def half_outline(half, k=2):
    """A blade outline from the drawing's half (top centre first, bottom centre last, corners marked "c")."""
    return P.outline_of(path(half, k, closed=False))


def mirror_c(half):
    """The drawings' mirror(): the closed outline, corner marks kept."""
    return list(half) + [(-p[0], p[1]) + tuple(p[2:]) for p in reversed(half[1:-1])]


def blob(cx, cz, r, n=7, seed=1, wob=0.28, sq=0.85, k=2):
    """The drawings' blob(): the same random numbers, so the same patch."""
    rnd = random.Random(seed)
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n + rnd.uniform(-.25, .25)
        rr = r * (1 + rnd.uniform(-wob, wob))
        pts.append((cx + rr * math.cos(a), cz + rr * math.sin(a) * sq))
    return path(pts, k)


def hull(pts):
    """Convex hull: a convex clip for clip_convex."""
    pts = sorted(set((round(x, 6), round(z, 6)) for x, z in pts))

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    lower, upper = [], []
    for p in pts:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    for p in reversed(pts):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]


def box2(x0, z0, x1, z1):
    return [(x0, z0), (x1, z0), (x1, z1), (x0, z1)]


def oval(cx, cz, rx, rz, ang=0.0, n=10):
    a = math.radians(ang)
    out = []
    for i in range(n):
        t = 2 * math.pi * i / n
        x, z = rx * math.cos(t), rz * math.sin(t)
        out.append((cx + x * math.cos(a) - z * math.sin(a), cz + x * math.sin(a) + z * math.cos(a)))
    return out


def inner(out, d):
    """The outline inset by d, or a scaled copy where the inset fails."""
    return K.safe_inset(K.decollinear(K.dedupe(out)), d) or scaled(out, 1 - d)


def lifted(face, d):
    """The surface d in front of a blade's faces (on a panel that stands d proud), front and back."""
    def over(x, z):
        return face(x, z) - d
    over.back = lambda x, z: face.back(x, z) + d
    over.faces = face.faces
    return over


def on_ball(c, r, x, z, front=True):
    """The y of the front (or back) of an upright ellipsoid at (x, z)."""
    q = 1 - ((x - c[0]) / r[0]) ** 2 - ((z - c[2]) / r[2]) ** 2
    d = r[1] * math.sqrt(max(q, 0.0))
    return c[1] - d if front else c[1] + d


def lens(s, c, r, col, u=12, cls="Body"):
    """A ball turned to face the viewer (its poles point front and back, v=4), so seen from the front or from behind
    its outline is a round u-gon; an upright ball's few latitude rings show as a hexagon there. r is (x, y, z)."""
    return s.ball(c, (r[0], r[2], r[1]), col, cls, u=u, v=4, mat=rot("X", 90))


def on_lens(c, r, x, z, front=True):
    """The y of the front (or back) of a lens() at (x, z), on its facets rather than the smooth ellipsoid."""
    p = math.hypot((x - c[0]) / r[0], (z - c[2]) / r[2])
    a = math.sqrt(0.5)
    d = 1 - (1 - a) * p / a if p <= a else a * max(1 - p, 0.0) / (1 - a)
    return c[1] - r[1] * d if front else c[1] + r[1] * d


def eye(s, x, y, z, r=(0.087, 0.035, 0.1), col=DARK, hi="#FFFFFF", n=8, back=False, seat=None, name="eye"):
    """A round eye facing the viewer (a flat ball, poles front and back, so its outline is a round n-gon: big
    hexagon eyes read as a skull's), with a white catch-light up and to the viewer's left as the drawings' eye().
    (x, y, z) is its centre, set so it is half sunk in what it sits on; `back` for an eye facing behind; `seat` the
    surface or Faces it sits on, for the seat check."""
    rx, ry, rz = r
    f = s.ball((x, y, z), (rx, rz, ry), col, u=n, v=3, mat=rot("X", 90))
    if seat is not None:
        s.seat(f, seat, name)
    if hi:
        sd = 1 if back else -1  # the side it faces: -y is the front; the viewer's left is -x from the front, +x behind
        s.ball((x + sd * 0.3 * rx, y + sd * 0.72 * ry, z + 0.4 * rz), (0.36 * rx, 0.36 * rx, 0.5 * ry), hi, u=5, v=3, mat=rot("X", 90))
    return f


def strip(cpts, w0, w1, fork=0.0, k=2):
    """The drawings' ribbon(): a cloth strip along a centre line, tapering w0 to w1; fork > 0 cuts a V into the end."""
    n = len(cpts)
    L, R = [], []
    for i, (x, z) in enumerate(cpts):
        a, b = cpts[max(i - 1, 0)], cpts[min(i + 1, n - 1)]
        dx, dz = b[0] - a[0], b[1] - a[1]
        ln = math.hypot(dx, dz) or 1
        nx, nz = -dz / ln, dx / ln
        w = (w0 + (w1 - w0) * i / (n - 1)) / 2
        L.append((x + nx * w, z + nz * w))
        R.append((x - nx * w, z - nz * w))
    ex, ez = cpts[-1]
    px, pz = cpts[-2]
    ln = math.hypot(ex - px, ez - pz) or 1
    notch = (ex - (ex - px) / ln * fork, ez - (ez - pz) / ln * fork, "c")
    pts = [L[0] + ("c",)] + L[1:-1] + [L[-1] + ("c",), notch, R[-1] + ("c",)] + list(reversed(R[1:-1])) + [R[0] + ("c",)]
    return path(pts, k)


def wave_edge(poly, zc, wave):
    """A polygon from clip_band with one straight edge at z = zc: that edge replaced by the wave's points between
    its ends (the wave runs left to right)."""
    n = len(poly)
    for i in range(n):
        a, b = poly[i], poly[(i + 1) % n]
        if abs(a[1] - zc) < 1e-6 and abs(b[1] - zc) < 1e-6:
            lo, hi = sorted((a[0], b[0]))
            mid = [p for p in wave if lo + 0.04 < p[0] < hi - 0.04]
            if a[0] > b[0]:
                mid = mid[::-1]
            return list(poly[:i + 1]) + mid + list(poly[i + 1:])
    return list(poly)


def scallop_side(p0, c1, c2, p3, n, amp):
    """The drawings' scallop_side(): points down one side along a cubic curve with n outward scallops (cusps sharp)."""
    pts = []
    for k in range(2 * n + 1):
        t = k / (2 * n)
        x, z = bez(p0, c1, c2, p3, t)
        if k % 2:
            ax, az = bez(p0, c1, c2, p3, max(t - .01, 0))
            bx, bz = bez(p0, c1, c2, p3, min(t + .01, 1))
            dx, dz = bx - ax, bz - az
            ln = math.hypot(dx, dz) or 1
            pts.append((x + dz / ln * amp, z - dx / ln * amp))
        else:
            pts.append((x, z, "c"))
    return pts


def thin(pts, eps=0.008, closed=True):
    """Douglas-Peucker on a densely sampled curve: the fewest points that stay within eps of it, so long gentle
    curves keep few points and tight bends keep theirs (the triangles go where the shape bends)."""
    def dp(seq):
        if len(seq) < 3:
            return list(seq)
        a, b = seq[0], seq[-1]
        dx, dz = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dz)
        best, bi = -1.0, None
        for i in range(1, len(seq) - 1):
            p = seq[i]
            d = abs(dx * (p[1] - a[1]) - dz * (p[0] - a[0])) / L if L > 1e-12 else math.dist(p, a)
            if d > best:
                best, bi = d, i
        if best <= eps:
            return [a, b]
        return dp(seq[:bi + 1])[:-1] + dp(seq[bi:])

    pts = [tuple(p[:2]) for p in pts]
    if not closed:
        return dp(pts)
    j = max(range(len(pts)), key=lambda i: math.dist(pts[i], pts[0]))
    return dp(pts[:j + 1])[:-1] + dp(pts[j:] + [pts[0]])[:-1]


def clip_seg(p, q, poly):
    """The part of the segment pq inside the convex polygon poly, or None (Cyrus-Beck)."""
    n = len(poly)
    sg = 1.0 if sum(poly[i][0] * poly[(i + 1) % n][1] - poly[(i + 1) % n][0] * poly[i][1] for i in range(n)) > 0 else -1.0
    t0, t1 = 0.0, 1.0
    dx, dz = q[0] - p[0], q[1] - p[1]
    for i in range(n):
        a, b = poly[i], poly[(i + 1) % n]
        ex, ez = b[0] - a[0], b[1] - a[1]
        num = sg * (ex * (p[1] - a[1]) - ez * (p[0] - a[0]))
        den = sg * (ex * dz - ez * dx)
        if abs(den) < 1e-12:
            if num < 0:
                return None
            continue
        t = -num / den
        if den > 0:
            t0 = max(t0, t)
        else:
            t1 = min(t1, t)
        if t0 >= t1:
            return None
    return (p[0] + dx * t0, p[1] + dz * t0), (p[0] + dx * t1, p[1] + dz * t1)


def pole_r(z, z0, z1):
    """The radius of P.shaft(s, z0, z1, r=PR) at height z (it tapers from 1.07 PR to 0.94 PR)."""
    f = min(max((z - z0) / (z1 - z0), 0.0), 1.0)
    return PR * (1.07 + (0.94 - 1.07) * f)


def cuff(s, col, z0, r0, z1, r1, zs, rs, zv, rv, spikes, sy=1.0, cls="Body"):
    """A fur cuff round the pole: from (z0, r0) out to (z1, r1), its rim cut into `spikes` points (tips at (zs, rs),
    notches at (zv, rv)), closed over the top. One tip faces the front. sy squashes it front to back."""
    b, st = s._begin(cls)
    n = 2 * spikes
    angs = [2 * math.pi * k / n for k in range(n)]

    def ringv(zr):
        return [b.verts.new((math.sin(a) * zr[k][1], -math.cos(a) * zr[k][1] * sy, zr[k][0])) for k, a in enumerate(angs)]

    bot = ringv([(z0, r0)] * n)
    mid = ringv([(z1, r1)] * n)
    top = ringv([(zs, rs) if k % 2 == 0 else (zv, rv) for k in range(n)])
    for A, B in ((bot, mid), (mid, top)):
        for k in range(n):
            k2 = (k + 1) % n
            b.faces.new((A[k], A[k2], B[k2], B[k]))
    cb, ct = b.verts.new((0, 0, z0)), b.verts.new((0, 0, zv - 0.03))
    for k in range(n):
        k2 = (k + 1) % n
        b.faces.new((cb, bot[k2], bot[k]))
        b.faces.new((ct, top[k], top[k2]))
    s._end(cls, st, col)


# ------------------------------------------------------------------------------------------------------ Common


def t01():
    s = new(1, "RustySpade", "Rusty Spade", "Common", "#2B1A10", 1, 0)
    rust, rustd, rustl, iron, ironl, wood, leather, leatherd, rag, ragd = (
        "#C96A3B", "#8E4326", "#EBA472", "#8A8D94", "#C9CCD2", "#B9783E", "#8A5A36", "#4E2E18", "#4A86D6", "#3566AE")
    # a classic garden spade: straight shoulders, near-parallel sides, a soft U to the point, one chip rusted out of
    # the left edge; a little dished, like a real spade
    half = [(0, 2.2, "c"), (0.7, 2.2, "c"), (0.72, 1.75), (0.68, 1.15), (0.5, 0.56), (0.24, 0.16), (0, 0, "c")]
    pts = mirror_c(half)
    i = pts.index((-0.5, 0.56)) + 1
    pts[i:i] = [(-0.575, 0.78, "c"), (-0.49, 0.87, "c"), (-0.625, 0.97, "c")]
    out = path(pts, 2)
    dish = P.dished(0.1)
    face = s.blade(out, 0.22, rust, bevel=0.07, front=dish, back=dish, centre=(0, 1.2))
    base = K.decollinear(K.dedupe(out))
    clip = hull(inner(out, 0.04))
    clip_l = box2(-0.45, -1, 2, 4)  # keeps patches off the chip
    # the worn light edge round the point (the drawing's wide light stroke inside the outline), narrowing upward as
    # the stroke leaves the outline, up to the chip on the left
    a, b0, b1 = K.inset(base, 0.035), K.inset(base, 0.17), K.inset(base, 0.09)
    idx = [j for j, (x, z) in enumerate(base) if (z < 1.25 and x >= 0) or (z < 0.72 and x < 0)]
    edge = []
    for j in idx:  # right to left; points that turn back at the point are dropped (an inset there crosses itself)
        f = min(max((base[j][1] - 0.6) / 0.65, 0.0), 1.0)
        p = (b0[j][0] + (b1[j][0] - b0[j][0]) * f, b0[j][1] + (b1[j][1] - b0[j][1]) * f)
        if not edge or p[0] < edge[-1][0] - 0.01:
            edge.append(p)
    worn = [a[j] for j in idx] + edge[::-1]
    with P.details(s):
        for back in (False, True):
            m = -1 if back else 1  # seen from behind, the same patches
            for (cx, cz, r, sd) in ((0.34, 1.5, 0.2, 3), (-0.3, 1.05, 0.16, 5), (0.16, 0.62, 0.11, 8)):
                piece = clip_convex(blob(cx * m, cz, r, seed=sd), clip)
                if cx * m < 0:
                    piece = clip_convex(piece, clip_l)
                s.decal(piece, rustd, face, proud=0.03, sink=0.03, bevel=0.0, back=back, name="rust")
            s.decal(worn, rustl, face, proud=0.03, sink=0.03, bevel=0.0, back=back, name="worn edge")  # the chip is on the world's left: not mirrored
            s.decal(clip_convex(box2(-1, 2.05, 1, 2.3), clip), rustd, face, proud=0.03, sink=0.03, bevel=0.0, back=back, name="top lip")
    strap(s, face, 2.0, 1.32, 0.3, 0.17, iron, ironl)
    lathe(s, [(1.95, 0.27), (2.5, 0.21)], iron)  # the iron socket
    # a blue rag tied under the collar, a knot on the right and one end hanging down
    ring(s, 2.765, 0.2, rag, r=0.255)
    s.ball((0.25, -0.07, 2.76), (0.1, 0.1, 0.09), ragd, u=6, v=4)
    s.plate(strip([(0.26, 2.75), (0.39, 2.66), (0.46, 2.52), (0.49, 2.34)], 0.13, 0.16, fork=0.07), 0.07, rag, bevel=0.0, y=-0.04)
    P.shaft(s, 2.3, 6.62, wood, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [leather, leather, leatherd, leatherd], 1.76, widths=[1, 1, 1.27, 1.27], ridge=(1,), per_turn=6)
    ring(s, 4.72, 0.15, iron)
    ring(s, 6.4, 0.15, iron)
    # the end: an iron cap with a domed top
    lathe(s, [(6.56, 0.23), (6.78, 0.23), (6.87, 0.2), (6.93, 0.14), (6.97, 0.0)], iron)
    return s


def t02():
    s = new(2, "SandboxScoop", "Sandbox Scoop", "Common", "#3A1410", 1.1, 60)
    red, redl, yellow, yellowd, blue, white, crab, crabd, steel, ironl = (
        "#F2473F", "#F6827C", "#FFD23F", "#E8B52A", "#3E8EF0", "#F4F8FF", "#FF7A3D", "#D9541F", "#A7B0BC", "#C9CCD2")
    # a toy bucket scoop, the widest and shortest plate: wide straight shoulders, near-straight sides, low squarish
    # corners, a short sharp V tip; a raised red panel inside a lighter border and a rolled rim on top. Flat: it
    # carries a big panel
    half = [(0, 2.12, "c"), (0.95, 2.12, "c"), (0.95, 1.7), (0.935, 1.1), (0.91, 0.68), (0.865, 0.49), (0.73, 0.41),
            (0.25, 0.33, "c"), (0, 0, "c")]
    out = half_outline(half)
    face = s.blade(out, 0.22, redl, bevel=0.07, centre=(0, 1.2))
    inn_half = [(0, 2.4, "c"), (0.86, 2.4, "c"), (0.86, 1.7), (0.845, 1.1), (0.82, 0.72), (0.785, 0.58), (0.68, 0.51),
                (0.215, 0.43, "c"), (0, 0.15, "c")]
    panel = P.clip_band(half_outline(inn_half, 1), -1.0, 2.03)
    lift = 0.035
    with P.details(s):
        for back in (False, True):
            s.decal(panel, red, face, proud=lift, sink=0.02, bevel=0.0, back=back, name="panel")
    strap(s, lifted(face, lift), 2.05, 1.48, 0.28, 0.17, steel, ironl, on=face, sink=0.06)
    # the rolled rim: a round lip across the whole top edge, a little proud of the sides like a bucket's
    s.tube([(x, 0, 2.13) for x in (-0.99, -0.92, 0.92, 0.99)], [0.07, 0.13, 0.13, 0.07], red, n=6)
    lathe(s, [(2.0, 0.26), (2.48, 0.22)], yellowd)  # the yellow socket
    # a crab hugging the front of the collar: a round orange shell about twice the pole's width carrying the smile,
    # three legs a side, arms up with open claws, two eyes on short stalks on top of the shell
    bc, br = (0.0, -0.22, 2.64), (0.37, 0.17, 0.25)
    lens(s, bc, br, crab, u=12)
    for sd in (-1, 1):
        for (z0, x1, z1), y in zip(((2.66, 0.57, 2.64), (2.58, 0.56, 2.48), (2.5, 0.49, 2.34)), (-0.26, -0.21, -0.16)):
            s.tube([(0.28 * sd, y, z0), (x1 * 0.8 * sd, y, z0 + 0.02), (x1 * sd, y, z1)], 0.04, crabd, n=3)
        s.tube([(0.26 * sd, -0.22, 2.76), (0.41 * sd, -0.22, 2.92), (0.45 * sd, -0.22, 3.0)], 0.045, crab, n=3)
        lp = loop((0.5 * sd, 3.07), (0.11, 0.11), (0.045, 0.045), gap=30, tilt=-120 if sd > 0 else -60, steps=6)
        s.plate(lp, 0.08, crab, bevel=0.0, y=-0.22)
    with P.details(s):
        for sd in (-1, 1):
            s.tube([(0.1 * sd, -0.25, 2.82), (0.13 * sd, -0.3, 2.96)], 0.03, DARK, n=4)
            eye(s, 0.13 * sd, -0.3, 3.02, hi=white)
        smile = [(x, on_lens(bc, br, x, z) + 0.008, z) for x, z in ((-0.13, 2.6), (-0.065, 2.56), (0, 2.548), (0.065, 2.56), (0.13, 2.6))]
        s.tube(smile, 0.026, DARK, n=4)
        lathe(s, [(6.56, 0.08), (6.8, 0.08)], yellowd, n=6)  # the peg under the star (the star hides most of it)
    P.shaft(s, 2.3, 6.62, yellow, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [blue, blue, white, white], 2.0, widths=[1, 1, 1.3, 1.3], ridge=(1,), per_turn=6)
    ring(s, 4.72, 0.15, blue)
    ring(s, 6.42, 0.15, blue)
    # the end: a star on a short yellow peg pushed into the pole top
    s.plate(star((0, 6.86), 0.3, 0.14), 0.16, yellow, bevel=0.03)
    return s


def t04():
    s = new(4, "BoneDigger", "Bone Digger", "Common", "#2E1A0B", 1.35, 290)
    tan, brown, red, gold, bone, wood, pink, muzzle, jute, juted, steel = (
        "#D9A066", "#7A4A2A", "#E5383B", "#F4C534", "#F6ECD8", "#A8693A", "#FF8FA3", "#F3D2A8", "#E3C27E", "#6E4524", "#A4ADB8")
    # floppy ears: rooted behind the head above the shoulder line, hanging down outside the plate with a gap
    ear = [(0.26, 2.34), (0.3, 2.56), (0.5, 2.7), (0.8, 2.7), (1.02, 2.55), (1.15, 2.24), (1.2, 1.82), (1.21, 1.45), (1.14, 1.16),
           (1.0, 1.05), (0.87, 1.12), (0.82, 1.4), (0.83, 1.8), (0.84, 2.16), (0.77, 2.42), (0.6, 2.49), (0.42, 2.45)]
    ear = thin(path(ear, 6), 0.03)
    for sd in (-1, 1):
        s.plate([(x * sd, z) for x, z in ear], 0.1, brown, bevel=0.0, y=0.05)
    # the face: straight shoulders, cheeks narrowing into the muzzle, the chin as the point. Flat: it carries the
    # muzzle panel
    half = [(0, 2.25, "c"), (0.64, 2.25, "c"), (0.67, 1.92), (0.6, 1.42), (0.48, 0.98), (0.4, 0.66), (0.28, 0.32), (0, 0, "c")]
    out = half_outline(half)
    face = s.blade(out, 0.24, tan, bevel=0.07, centre=(0, 1.15))
    clip = hull(inner(out, 0.04))
    lift = 0.03
    onm = lifted(face, lift)
    with P.details(s):
        mu = s.decal(clip_convex(oval(0, 0.5, 0.38, 0.62, n=14), clip), muzzle, face, proud=lift, sink=0.02, bevel=0.0, name="muzzle")
        patch = s.decal(clip_convex(blob(-0.3, 1.52, 0.17, seed=11, wob=.2), clip), brown, face, proud=lift, sink=0.02, bevel=0.0, name="patch")
        s.decal(clip_convex(blob(-0.26, 1.55, 0.3, seed=7, wob=.2), clip), brown, face, proud=lift, sink=0.02, bevel=0.0, back=True, name="back patch")
        for sd in (-1, 1):
            surf, on = (onm, patch) if sd < 0 else (face, face)
            eye(s, 0.28 * sd, surf(0.28 * sd, 1.5) - 0.012, 1.5, hi=bone, seat=on)
            brow = [(0.2 * sd, 1.71), (0.28 * sd, 1.75), (0.36 * sd, 1.71)]
            s.rib(face, brow, 0.024, DARK, n=4, lift=lift if sd < 0 else 0.0, name="brow")
        nose = path([(-0.14, 0.7), (0, 0.74), (0.14, 0.7), (0.06, 0.55), (0, 0.53), (-0.06, 0.55)], 2)
        s.decal(nose, DARK, onm, proud=0.05, sink=0.03, bevel=0.0, on=mu, name="nose")
        tongue = path([(0.0, 0.44), (0.17, 0.44), (0.17, 0.28), (0.1, 0.2), (0.03, 0.28)], 2)
        s.decal(tongue, pink, onm, proud=0.025, sink=0.02, bevel=0.0, on=mu, name="tongue")
        s.rib(onm, [(-0.15, 0.5), (-0.07, 0.45), (0, 0.48), (0.07, 0.45), (0.17, 0.5)], 0.022, DARK, n=4, name="mouth")
        s.rib(onm, [(0, 0.54), (0, 0.475)], 0.022, DARK, n=4, name="mouth line")
    strap(s, face, 2.05, 1.66, 0.26, 0.15, steel, bone)
    lathe(s, [(1.98, 0.25), (2.46, 0.21)], steel)  # the steel socket
    # a red dog collar with gold studs and a gold tag
    ring(s, 2.56, 0.18, red, r=0.3)
    with P.details(s):
        for th in (-37, 0, 37):
            a = math.radians(th)
            s.ball((0.29 * math.sin(a), -0.29 * math.cos(a), 2.56), (0.07, 0.035, 0.07), gold, u=6, v=3, mat=rot("Z", th))
        s.tube([(0.12, -0.27, 2.48), (0.145, -0.27, 2.37)], 0.02, gold, n=4)
    s.plate(P.ngon((0.15, 2.3), 0.08, 7), 0.05, gold, bevel=0.0, y=-0.27)
    P.shaft(s, 2.3, 6.62, wood, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [jute, jute, juted, juted], 2.15, ridge=(1,), per_turn=6)  # tan with a dark brown stripe, as #3
    ring(s, 4.7, 0.15, red)
    ring(s, 6.44, 0.15, red)
    # the end: a white bone lying across the pole top
    s.tube([(-0.3, 0, 6.67), (0.3, 0, 6.67)], 0.065, bone, n=6)
    for sd in (-1, 1):
        s.tube([(0.34 * sd, 0, 6.67 + dz) for dz in (-0.135, -0.065, 0.0, 0.065, 0.135)], [0.0, 0.088, 0.06, 0.088, 0.0], bone, n=6)
    return s


# ---------------------------------------------------------------------------------------------------- Uncommon


def t05():
    s = new(5, "DuckBill", "Duck Foot", "Uncommon", "#2E1806", 1.5, 640)
    foot, footd, yellow, yellowd, claw, wood = "#F7941D", "#C8650A", "#FFD84A", "#E8B92E", "#5A2E08", "#DDB07A"
    # a webbed foot: wide straight shoulders, near-straight sides, two short side toes with round ends at the lower
    # corners, concave webbing, and the long centre toe running down to the one point; a little dished
    half = [(0, 2.25, "c"), (0.75, 2.25, "c"), (0.78, 2.0), (0.84, 1.5), (0.89, 1.15), (0.935, 0.95), (0.92, 0.82),
            (0.845, 0.745), (0.745, 0.745), (0.645, 0.815), (0.5, 0.95, "c"), (0.3, 0.6), (0.14, 0.25), (0, 0, "c")]
    out = P.outline_of(thin(path(half, 6, closed=False), 0.006, closed=False))
    dish = P.dished(0.08)
    face = s.blade(out, 0.22, foot, bevel=0.07, front=dish, back=dish, centre=(0, 1.55))
    near = inner(out, 0.035)
    with P.details(s):
        for back in (False, True):
            for tx, tz in ((0, 0.2), (0.77, 0.87), (-0.77, 0.87)):  # the three toe bones, front and back
                s.rib(face, [(0, 1.92), (tx * 0.45, (1.92 + tz) / 2 + 0.05), (tx, tz)], [0.06, 0.05, 0.04], footd, n=4, back=back, name="toe")
            s.decal(clip_convex(near, box2(-1, -1, 1, 0.19)), claw, face, proud=0.035, sink=0.03, bevel=0.0, back=back, name="claw")
            for sd in (-1, 1):  # round blunt nails on the side toes
                nail = clip_convex(near, box2(0.72, 0.4, 1.2, 0.83) if sd > 0 else box2(-1.2, 0.4, -0.72, 0.83))
                s.decal(nail, claw, face, proud=0.035, sink=0.03, bevel=0.0, back=back, name="nail")
        for z, xs in ((2.0, (0.3, 0.48)), (1.86, (0.39,))):  # the scaly ankle, either side of the strap
            for x in xs:
                for sd in (-1, 1):
                    xc = x * sd
                    s.rib(face, [(xc - 0.09, z), (xc, z - 0.075), (xc + 0.09, z)], 0.024, footd, n=3, name="scale")
    strap(s, lifted(face, 0.03), 2.2, 1.6, 0.26, 0.15, yellowd, yellow, on=face, sink=0.06)
    # yellow duckling fluff at the collar and a round chick standing out of it in front of the pole: eyes, a little
    # bill, a curl on top
    for sd in (-1, 1):  # four puffs round the chick, as the drawing's cloud
        s.ball((0.2 * sd, -0.06, 2.4), (0.17, 0.17, 0.15), yellow, u=5, v=4)
        s.ball((0.38 * sd, 0.0, 2.27), 0.12, yellow, u=5, v=4)
    hc, hr = (0.0, -0.22, 2.64), (0.2, 0.17, 0.2)
    lens(s, hc, hr, yellow, u=10)
    s.ball((0, on_lens(hc, hr, 0, 2.57) + 0.02, 2.57), (0.1, 0.06, 0.045), foot, u=6, v=3)
    s.tube(resample([(0, -0.25, 2.78), (0.02, -0.25, 2.93), (0.11, -0.25, 2.96), (0.12, -0.25, 2.88)], 4), 0.038, yellowd, n=4)
    with P.details(s):
        for sd in (-1, 1):
            eye(s, 0.1 * sd, on_lens(hc, hr, 0.1, 2.67) + 0.01, 2.67)
    P.shaft(s, 2.3, 6.62, wood, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [foot, foot, yellow, yellow], 2.14, widths=[1, 1, 1.3, 1.3], ridge=(1,), per_turn=6)
    ring(s, 4.72, 0.15, foot)
    ring(s, 6.4, 0.15, foot)
    # the end: a rubber-duck head on the pole top, bill to the right, an eye on each side, a curl on top
    dc, dr = (0, 0, 6.8), (0.22, 0.22, 0.22)
    lens(s, dc, dr, yellow, u=12)
    s.ball((0.29, 0, 6.775), (0.14, 0.08, 0.055), foot, u=6, v=3)
    s.tube(resample([(-0.02, 0, 6.98), (0, 0, 7.1), (0.08, 0, 7.1), (0.06, 0, 7.04)], 4), 0.035, yellowd, n=4)
    with P.details(s):
        for sd in (-1, 1):  # one eye each side: the front one and the one seen from behind
            eye(s, 0.07, on_lens(dc, dr, 0.07, 6.87, front=sd < 0) - 0.01 * sd, 6.87, r=(0.087, 0.03, 0.092), back=sd > 0)
    return s


def t06():
    s = new(6, "MoleClaw", "Mole Claw", "Uncommon", "#2A1A14", 1.65, 1400)
    fur, palm, claw, nose, wood, brass, wrapd, pad = "#8A6F63", "#F2A7A0", "#F6E9CB", "#FF8FA3", "#6B4A35", "#D9A441", "#5A4038", "#E2777F"
    # a mole's digging hand: a pink palm with a big pad and three toe beans, cream claws below a wavy line, the claws
    # as the point. The whole plate is the pink palm, front and back (seen from behind in the hand it must stay pink,
    # the drawing's main colour). Flat.
    half = [(0, 2.2, "c"), (0.72, 2.2, "c"), (0.76, 1.7), (0.6, 1.12), (0.42, 0.72), (0.3, 0.4, "c"), (0.16, 0.66, "c"), (0, 0, "c")]
    out = half_outline(half)
    face = s.blade(out, 0.24, palm, bevel=0.07, centre=(0, 1.3))
    wave = path([(-0.9, 1.0), (-0.36, 0.9), (-0.16, 1.0), (0, 0.92), (0.16, 1.0), (0.36, 0.9), (0.9, 1.0)], 3, closed=False)
    claws = wave_edge(P.clip_band(out, -1.0, 1.0), 1.0, wave)
    lift = 0.035
    over = lifted(face, lift)
    line = [(x, z) for x, z in path([(-0.36, 0.9), (-0.16, 1.0), (0, 0.92), (0.16, 1.0), (0.36, 0.9)], 2, closed=False)]
    tb = 0.24  # the blade's thickness: the pad and beans are plates through it, on both faces at the cost of one
    with P.details(s):
        for back in (False, True):
            s.decal(claws, claw, face, proud=lift, sink=0.02, bevel=0.0, back=back, name="claws")
            for sd in (-1, 1):
                s.rib(over, [(0.16 * sd, 0.7), (0.16 * sd, 0.98)], 0.025, wrapd, n=4, back=back, name="claw split")
            s.rib(over, line, 0.022, wrapd, n=4, back=back, name="claw line")
        s.plate(path([(-0.34, 1.52), (-0.2, 1.8), (0.2, 1.8), (0.34, 1.52), (0, 1.3)], 4), tb + 0.06, pad, bevel=0.0)
        for xb in (-0.4, 0, 0.4):
            s.plate(path([(xb - .08, 1.12), (xb, 1.21), (xb + .08, 1.12), (xb, 1.05)], 3), tb + 0.06, pad, bevel=0.0)
    strap(s, face, 2.15, 1.82, 0.26, 0.15, brass, claw)
    # the fur tuft at the collar: a cuff round the pole, its rim in points
    cuff(s, fur, 2.1, 0.4, 2.3, 0.58, 2.6, 0.5, 2.5, 0.44, 10, sy=0.8)
    P.shaft(s, 2.3, 6.64, wood, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [claw, claw, wrapd, wrapd], 2.0, widths=[1, 1, 1.5, 1.5], ridge=(1,), per_turn=6)
    ring(s, 4.72, 0.15, brass)
    ring(s, 6.42, 0.15, brass)
    # the end: a mole's head, its pink star nose facing front and a little up (its rays show over the head from behind)
    lathe(s, [(6.56, 0.2), (6.64, 0.25), (6.78, 0.275), (6.92, 0.245), (7.0, 0.16), (7.06, 0.0)], fur)
    s.plate(star((0, 0), 0.23, 0.09, n=11), 0.08, nose, bevel=0.0, mat=move(0, -0.2, 7.0) @ rot("X", -30))
    with P.details(s):
        s.ball((0, -0.27, 7.0), (0.07, 0.05, 0.07), pad, u=6, v=4)
        for sd in (-1, 1):
            eye(s, 0.11 * sd, -0.252, 6.76, hi=claw)
    return s


def t07():
    s = new(7, "TurtleShell", "Turtle Shell", "Uncommon", "#142612", 1.8, 3100)
    green, greenl, greend, tan, tand, wood = "#4FA24A", "#8BD177", "#2F6F33", "#E9D9A6", "#CDB97E", "#B9783E"
    # four small flippers peek out behind the shell, tucked in and angled down and back
    for sd in (-1, 1):
        for (x, z, rx, rz, a) in ((0.86, 1.76, 0.2, 0.11, -20), (0.7, 0.76, 0.2, 0.11, -52)):
            s.plate(oval(x * sd, z, rx, rz, a if sd > 0 else 180 - a, n=10), 0.1, greenl, bevel=0.0, y=0.0)
    # the shell: wide straight shoulders, tapering like a spade, a scalloped tan rim, the bottom scute as the point.
    # Flat: it carries the panel of scutes
    curve = ((0.8, 2.2), (0.98, 1.9), (0.88, 0.7), (0.22, 0.28))
    out = half_outline([(0, 2.2, "c")] + scallop_side(*curve, 6, 0.045) + [(0, 0, "c")], 1)
    face = s.blade(out, 0.24, tan, bevel=0.05, centre=(0, 1.2))
    base = [(0, 2.2, "c"), (0.8, 2.2)] + [bez(*curve, t / 8) for t in range(1, 9)] + [(0, 0, "c")]
    inn = half_outline([(x * 0.84, (z - 1.16) * 0.84 + 1.16) + tuple(p[2:]) for p in base for x, z in [p[:2]]], 1)
    clipc = hull(inner(inn, 0.04))
    lift = 0.035
    over = lifted(face, lift)
    R, dxs, dzs = 0.34, 0.34 * math.sqrt(3), 0.51
    cells = []
    for row in range(4):
        z = 0.5 + row * dzs
        for x in ((0, dxs, -dxs) if row % 2 == 0 else (dxs / 2, -dxs / 2, 1.5 * dxs, -1.5 * dxs)):
            h = clip_convex(P.ngon((x, z), 0.3, 6), clipc)
            if len(h) >= 3 and poly_area(h) > 0.03:
                cells.append((x, z, h, poly_area(h) > 0.2))
    tb = 0.24  # the blade's thickness: the scutes are plates through it, standing proud on both faces (the back
    # shows the same shell, at half the triangles of a decal on each face)
    with P.details(s):
        s.plate(inn, tb + 2 * lift, greend, bevel=0.0)  # the dark bed: the seams between the scutes
        for x, z, h, whole in cells:
            s.plate(h, tb + 2 * (lift + 0.03), green, bevel=0.0)
            if whole:
                s.plate(P.ngon((x, z), 0.14, 6), tb + 2 * (lift + 0.05), greenl, bevel=0.0)
    strap(s, lifted(face, lift + 0.03), 2.16, 1.62, 0.26, 0.15, tand, tan, on=face, sink=0.1)
    lathe(s, [(2.1, 0.27), (2.34, 0.24)], tand)  # the socket
    # the turtle's head pokes up at the collar, in front of the pole: a wide oval about twice the pole's width, small
    # round eyes with a catch-light, a smile
    hc, hr = (0.0, -0.22, 2.63), (0.4, 0.2, 0.25)
    s.tube([(0, -0.15, 2.28), (0, -0.19, 2.5)], 0.13, green, n=6)
    lens(s, hc, hr, greenl, u=12)
    with P.details(s):
        for sd in (-1, 1):
            eye(s, 0.15 * sd, on_lens(hc, hr, 0.15 * sd, 2.69) + 0.01, 2.69)
        smile = [(x, on_lens(hc, hr, x, z) + 0.008, z) for x, z in ((-0.11, 2.53), (-0.055, 2.5), (0, 2.49), (0.055, 2.5), (0.11, 2.53))]
        s.tube(smile, 0.024, DARK, n=4)
    P.shaft(s, 2.3, 6.62, wood, r=PR)
    ring(s, 2.92, 0.15, greend)
    with P.details(s):
        wrap(s, 3.15, 4.35, [green, green, tan, tan], 2.0, widths=[1, 1, 1.3, 1.3], ridge=(1,), per_turn=6)
    ring(s, 4.72, 0.15, greend)
    ring(s, 6.42, 0.15, greend)
    # the end: a small round shell on a tan rim, a light scute on its front and its back
    ring(s, 6.61, 0.15, tan, r=0.24)
    s.tube([(0, 0, z) for z, r in ((6.66, 0.25), (6.8, 0.25), (6.9, 0.19), (6.96, 0.1), (6.99, 0.0))],
           [r for z, r in ((6.66, 0.25), (6.8, 0.25), (6.9, 0.19), (6.96, 0.1), (6.99, 0.0))], green, n=6, mat=rot("Z", 30))
    with P.details(s):
        for sd in (-1, 1):
            s.plate(P.ngon((0, 6.79), 0.1, 6), 0.04, greenl, bevel=0.0, y=sd * 0.236)
    return s


def t08():
    s = new(8, "BeaverPaddle", "Beaver Paddle", "Uncommon", "#24150C", 2, 6800)
    tail, fur, furl, teeth, log, logd, logl, leafc, steel = (
        "#A8693A", "#C8792F", "#DE8F40", "#FFF6E0", "#9A6B43", "#6E4A2C", "#E2BC88", "#5DB23A", "#A4ADB8")
    # the tail: straight shoulders on a narrow root, swelling into a flat paddle widest in its upper half, then tapering
    # like a spade to a sharp point; a light tan rim round the crosshatched scaly middle, a warm mid tan-brown with
    # lighter weave lines (the drawing's darker tail read brown on brown from behind). Flat: it carries a panel
    half = [(0, 2.3, "c"), (0.74, 2.3, "c"), (0.745, 2.14), (0.8, 1.93), (0.87, 1.62), (0.89, 1.28), (0.83, 0.95),
            (0.66, 0.62), (0.4, 0.33), (0.14, 0.13), (0, 0, "c")]
    out = P.outline_of(thin(path(half, 6, closed=False), 0.006, closed=False))
    face = s.blade(out, 0.24, logl, bevel=0.07, centre=(0, 1.2))
    inn = scaled(out, 0.885, about=(0, 1.2))
    hclip = hull(inner(inn, 0.03))
    lift = 0.035
    over = lifted(face, lift)
    lines = []  # the crosshatch: the drawing's two sets of lines, 0.27 apart, cut to the scaly middle
    for sg in (1, -1):
        for k in range(-11, 12):
            c = k * 0.27
            seg = clip_seg((-1.2, c - 0.9 * sg), (1.2, c + 0.9 * sg), hclip)
            if seg and math.dist(*seg) > 0.12:
                lines.append(seg)

    def chip(cx, cz, a, k=1.2):
        ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
        return [(cx + k * (x * ca - y * sa), cz + k * (x * sa + y * ca)) for x, y in ((-0.075, -0.035), (0.06, -0.045), (0.08, 0.025), (-0.05, 0.045))]

    tb = 0.24  # the blade's thickness: the scaly middle and its lines are plates through it, standing proud on both
    # faces (the back shows the same tail, at half the triangles of a decal on each face)
    with P.details(s):
        s.plate(inn, tb + 2 * lift, tail, bevel=0.0)
        for seg in lines:
            s.plate(ribbon(list(seg), 0.055), tb + 2 * (lift + 0.025), logd, bevel=0.0)
        for cx, cz, a in ((-0.7, 1.72, 20), (0.6, 0.84, -35), (0.6, 2.12, 10)):  # wood chips stuck on the pale rim
            s.decal(chip(cx, cz, a), log, face, proud=0.03, sink=0.02, bevel=0.0, name="chip")
    strap(s, lifted(face, lift + 0.03), 2.3, 1.52, 0.26, 0.15, steel, teeth, on=face, sink=0.09)
    # the beaver at the collar: a fur ruff round its head, two ears, eyes, a light muzzle with a dark nose, two big
    # buck teeth over the plate's top; a chewed twig with a leaf tucked into the fur on the left
    hc, hr = (0.0, -0.08, 2.64), (0.4, 0.26, 0.3)
    tufts = []
    for k in range(20):
        a = math.radians(90 + k * 18)
        f = 1.0 if k % 2 == 0 else 0.84
        tufts.append((0.48 * f * math.cos(a), 2.64 + 0.32 * f * math.sin(a)))
    s.plate(tufts, 0.34, fur, bevel=0.0, y=0.0)
    lens(s, hc, hr, furl, u=10)
    for sd in (-1, 1):
        s.ball((0.34 * sd, -0.02, 2.9), 0.09, log, u=5, v=3)
        s.box((0.075 * sd, -0.3, 2.28), (0.13, 0.06, 0.34), teeth, bevel=0.0)
    mc, mr = (0.0, -0.33, 2.52), (0.22, 0.09, 0.12)
    s.ball(mc, mr, logl, u=6, v=4)
    with P.details(s):
        s.ball((0, on_ball(mc, mr, 0, 2.58) + 0.008, 2.58), (0.08, 0.04, 0.055), DARK, u=6, v=3)
        for sd in (-1, 1):
            eye(s, 0.17 * sd, on_lens(hc, hr, 0.17 * sd, 2.74) + 0.01, 2.74, hi=teeth)
    s.tube([(-0.18, 0.05, 2.6), (-0.42, 0.05, 2.74), (-0.62, 0.05, 2.9)], 0.035, logd, n=3)
    sprig(s, -0.62, 2.89, 128, 0.3, 0.15, leafc, t=0.06, y=0.05, k=1)
    # the pole is a log: bark streaks (three seen from the front, two from behind) and two knots, a twig with leaves
    P.shaft(s, 2.4, 6.6, log, r=PR)
    with P.details(s):
        for (x, z0, z1), sd in zip(((-0.09, 4.5, 5.3), (0.07, 4.9, 6.1), (-0.04, 5.6, 6.45), (0.1, 2.3, 2.95), (-0.08, 2.5, 3.05)), (1, 1, -1, 1, -1)):
            pts = [(x if sd > 0 else -x, -sd * math.sqrt(pole_r(z, 2.4, 6.6) ** 2 - x * x), z) for z in (z0, z1)]  # 1: front, -1: back
            s.tube(pts, 0.025, logd, n=3)
        for x, z in ((-0.05, 5.0), (0.06, 5.95)):
            s.ball((x, -(pole_r(z, 2.4, 6.6) - 0.01), z), (0.07, 0.035, 0.1), logd, u=5, v=3)
        wrap(s, 3.15, 4.35, [logl, logl, logd, logd], 2.15, ridge=(1,), per_turn=6)  # tan with a dark brown stripe, as #3
    s.tube([(0.16, 0, 5.3), (0.36, 0, 5.45), (0.5, 0, 5.7)], 0.035, logd, n=3)
    sprig(s, 0.5, 5.68, 62, 0.34, 0.16, leafc, t=0.06, k=1)
    sprig(s, 0.36, 5.46, -15, 0.22, 0.11, leafc, t=0.06, k=1)
    # the end: a chewed log end, a pencil-tip cone with bite notches
    ring(s, 6.58, 0.15, logd, r=0.23)
    lathe(s, [(6.62, 0.21), (6.73, 0.19), (6.79, 0.1), (6.88, 0.13), (6.95, 0.06), (7.14, 0.0)], logl, n=6)
    return s


DESIGNS = [t01, t02, t04, t05, t06, t07, t08]
