"""Dig for Animals: spear-look shovels, group C (tiers 17, 18, 19, 20, 21, 23, 24), built from the approved drawings
(concepts/designs_c2_c.py; t18 and t24 in concepts/designs_c1.py). See BRIEF_spear_3d.md.

Same methods as the approved sample in designs_spear.py (the Thunderbird is the closest): a flat blade with straight
shoulders and one point, a lighter panel and the emblem lying flush on it front and back, the metal socket strap,
the locked pole and grip, bands with ring(), the end ornament that carries the theme from behind.
Floating pieces: each shovel keeps all of them in ONE Float class (the game turns each Float part round the pole
with its own phase and bob, so pieces of two classes would drift against each other), further out than anything
else at their height, the game's 0.08 bob included.
"""
import math

import long_parts as P
import shovel_kit as K
from designs_spear import PR, new, ring, lathe, leaf, sprig, resample, strap, wrap, zigzag, clip_convex, poly_area, star, loop, ribbon, bolt
from mathutils import Vector
from shovel_kit import curve2, move, rot, scaled


# ---------------------------------------------------------------------------------------------------- helpers


def _bez(p0, p1, p2, p3, t):
    u = 1 - t
    return (u ** 3 * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t ** 3 * p3[0],
            u ** 3 * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t ** 3 * p3[1])


def dsmooth(half, k=2, short=0.0):
    """The drawings' smooth() (Catmull-Rom tangents; (x, z, "c") is a sharp corner) along a half outline from the top
    centre down to the tip: k points a curved span, a span between two corners kept straight. k=1 gives the drawing's
    own points; spans shorter than `short` keep only their end points (they hardly bend: triangles saved)."""
    n = len(half)
    xy = [(float(p[0]), float(p[1])) for p in half]
    corner = [len(p) > 2 for p in half]

    def tan(i):
        if corner[i]:
            return (0.0, 0.0)
        a = xy[i - 1] if i > 0 else (-xy[1][0], xy[1][1])  # the outline goes on in the mirrored half
        b = xy[i + 1] if i < n - 1 else (-xy[n - 2][0], xy[n - 2][1])
        return ((b[0] - a[0]) / 6, (b[1] - a[1]) / 6)

    out = []
    for i in range(n - 1):
        p0, p3, t1, t2 = xy[i], xy[i + 1], tan(i), tan(i + 1)
        p1, p2 = (p0[0] + t1[0], p0[1] + t1[1]), (p3[0] - t2[0], p3[1] - t2[1])
        steps = 1 if (corner[i] and corner[i + 1]) or math.dist(p0, p3) < short else k
        out += [_bez(p0, p1, p2, p3, j / steps) for j in range(steps)]
    out.append(xy[-1])
    return out


def dclosed(pts, k=2):
    """The drawings' smooth() of a closed outline, k points a curved span."""
    n = len(pts)
    xy = [(float(p[0]), float(p[1])) for p in pts]
    corner = [len(p) > 2 for p in pts]

    def tan(i):
        if corner[i]:
            return (0.0, 0.0)
        a, b = xy[(i - 1) % n], xy[(i + 1) % n]
        return ((b[0] - a[0]) / 6, (b[1] - a[1]) / 6)

    out = []
    for i in range(n):
        j = (i + 1) % n
        p0, p3, t1, t2 = xy[i], xy[j], tan(i), tan(j)
        p1, p2 = (p0[0] + t1[0], p0[1] + t1[1]), (p3[0] - t2[0], p3[1] - t2[1])
        steps = 1 if (corner[i] and corner[j]) else k
        out += [_bez(p0, p1, p2, p3, q / steps) for q in range(steps)]
    return out


def level(face, d):
    """The surface d studs in front of a blade's face (and behind its back): where a second layer lies."""
    def at(x, z):
        return face(x, z) - d
    at.back = lambda x, z: face.back(x, z) + d
    return at


def on(face, d, faces):
    """level(), plus the faces of the layer there, so ribs and studs on it are seat-checked against that layer."""
    at = level(face, d)
    at.faces = faces.faces
    return at


def tube_cols(s, pts, radii, cols, n=6, cls="Body", squash=(1, 1), mat=None):
    """A tube whose spans take their colour from cols (one per span, first to last): bands and tips in one piece."""
    m = len(pts)
    radii = radii if isinstance(radii, (list, tuple)) else [radii] * m
    faces = []
    for i in range(m - 1):
        faces += [cols[min(i, len(cols) - 1)]] * n
    if radii[0] > 1e-6:
        faces += [cols[0]] * n
    if radii[-1] > 1e-6:
        faces += [cols[-1]] * n
    return s.tube(pts, radii, faces, cls, n=n, squash=squash, mat=mat)


def quill(s, base, direction, L, W, cols, flat=0.3, cls="Body", mat=None, kite=False):
    """A feather as a flat four-sided tube: from base along direction, L long, W wide at 0.45 of its length (the
    drawings' leaf), flat front to back. The ridge between its two lit faces is the quill. cols: root, middle, tip.
    kite: one span less (root and tip colours only), for small one-colour feathers."""
    d = Vector(direction).normalized()
    b = Vector(base)
    fr, wd = ((0.0, 0.45, 1.0), (0.3, 1.0, 0.0)) if kite else ((0.0, 0.45, 0.75, 1.0), (0.3, 1.0, 0.62, 0.0))
    pts = [tuple(b + d * L * f) for f in fr]
    return tube_cols(s, pts, [W / 2 * w for w in wd], cols, n=4, cls=cls, squash=(flat, 1.0), mat=mat)


def gem(s, x, z, w, h, cols, cls="FloatGem", y=0.0, d=None):
    """The drawings' gem (a diamond w wide, h tall) as an octahedron: seen as the same diamond from front and back."""
    s.ball((x, y, z), (w / 2, (d or w) / 2, h / 2), cols, cls, u=4, v=2)


def coin(s, x, z, r, col, cls="FloatGem", k=1.0, tilt=0.0, y=0.0, t=0.08, n=8):
    """An upright coin turned so it looks k wide from the front (the drawings' coin()), tilted `tilt` degrees."""
    turn = math.degrees(math.acos(max(-1.0, min(1.0, k))))
    s.tube([(0, -t / 2, 0), (0, t / 2, 0)], r, col, cls, n=n, mat=move(x, y, z) @ rot("Y", -tilt) @ rot("Z", turn))


def lying_coin(s, c, radii, x, y, r, col, t=0.05, n=6):
    """A coin lying on a heap (an ellipsoid round c with radii), facing out of it."""
    rx, ry, rz = radii
    f = 1 - (x / rx) ** 2 - (y / ry) ** 2
    z = c[2] + rz * math.sqrt(max(f, 0.0))
    nrm = Vector((x / rx ** 2, y / ry ** 2, (z - c[2]) / rz ** 2)).normalized()
    p = Vector((c[0] + x, c[1] + y, z))
    s.tube([tuple(p - nrm * t * 0.6), tuple(p + nrm * t * 0.4)], r, col, n=n)


def fur_ruff(s, z_tip, z_notch, profile, col, tooth_cols, teeth=8, sy=1.0, cls="Body"):
    """A round fur cuff: a lathe through `profile` ((z, r) pairs, bottom to top) whose lower edge is cut into `teeth`
    hanging points (tips at z_tip, notches at z_notch), the teeth coloured from tooth_cols in turn, one notch facing
    the front. sy squashes it front to back."""
    b, st = s._begin(cls)
    layer = b.faces.layers.int["col"]
    n = teeth * 2
    off = 2 * math.pi / n  # the front (-y) falls on a notch, over the strap

    def at(k, r, z):
        a = 2 * math.pi * k / n + off
        return b.verts.new((math.cos(a) * r, math.sin(a) * r * sy, z))

    r0 = profile[0][1]
    rings = [[at(k, r0, z_tip if k % 2 == 0 else z_notch) for k in range(n)]]
    rings += [[at(k, r, z) for k in range(n)] for z, r in profile]
    for i in range(len(rings) - 1):
        A, B = rings[i], rings[i + 1]
        for k in range(n):
            k2 = (k + 1) % n
            f = b.faces.new((A[k], A[k2], B[k2], B[k]))
            f[layer] = K.cell(tooth_cols[((k + 1) // 2) % len(tooth_cols)] if i == 0 else col)
    for ringv, z, flip in ((rings[0], z_notch, True), (rings[-1], profile[-1][0], False)):
        c = b.verts.new((0, 0, z))
        for k in range(n):
            k2 = (k + 1) % n
            b.faces.new((c, ringv[k2], ringv[k]) if flip else (c, ringv[k], ringv[k2]))[layer] = K.cell(col)
    s.meta.setdefault(cls, {"color": col})
    s._end(cls, st, None)


def scale_sleeve(s, z0, z1, base_col, scale_col, rows_per_stud=6.0, n=8, lift=0.012, cls="Body"):
    """A sleeve round the pole like designs_spear.wrap(), its rings turned half a column against each other so every
    band is a row of up- and down-pointing triangles; the down-pointing ones on spiral rows take scale_col: the
    dragon's gold scales as chevrons (square cells read as a checkerboard). Use inside `with P.details(s):`."""
    b, st = s._begin(cls)
    layer = b.faces.layers.int["col"]
    m = max(2, int(round((z1 - z0) * rows_per_stud)))
    base = PR * 1.07 + lift
    rings = []
    for i in range(m + 1):
        z = z0 + (z1 - z0) * i / m
        rings.append([b.verts.new((math.sin(2 * math.pi * (k + 0.5 * (i % 2)) / n) * base,
                                   -math.cos(2 * math.pi * (k + 0.5 * (i % 2)) / n) * base, z)) for k in range(n)])
    gold, body = K.cell(scale_col), K.cell(base_col)
    for i in range(m):
        A, B = rings[i], rings[i + 1]
        for k in range(n):
            k2 = (k + 1) % n
            if i % 2 == 0:  # A at whole columns, B half a column on
                up, down = (A[k], A[k2], B[k]), (B[k], A[k2], B[k2])
            else:
                up, down = (A[k], A[k2], B[k2]), (B[k], A[k], B[k2])
            b.faces.new(up)[layer] = body
            b.faces.new(down)[layer] = gold if (k + i) % 2 == 0 else body
    for rv, flip in ((rings[0], True), (rings[-1], False)):
        c = b.verts.new(sum((v.co for v in rv), Vector()) / n)
        for k in range(n):
            k2 = (k + 1) % n
            b.faces.new((c, rv[k2], rv[k]) if flip else (c, rv[k], rv[k2]))[layer] = body
    s.meta.setdefault(cls, {"color": base_col})
    s._end(cls, st, None)


def chain(s, z0, z1, shaft, pitch, col, per_turn=9, start=0.0, size=(0.12, 0.08, 0.045)):
    """A gold chain wound round the pole: separate links along a spiral, each a short flat bar (size: length, width,
    thickness) turned flat and edge-on by turns, gaps between them (one tube with fat beads read as a spring, the
    research's reject list). shaft: (z0, z1) of the pole, for its taper; each link sinks into the pole's flats a
    little, so none floats. Use inside `with P.details(s):`."""
    turns = (z1 - z0) / pitch
    count = max(2, int(round(turns * per_turn)))
    L, w, t = size
    for i in range(count):
        f = (i + 0.5) / count
        th = start + 2 * math.pi * turns * f
        z = z0 + (z1 - z0) * f
        rp = PR * (1.07 + (0.94 - 1.07) * (z - shaft[0]) / (shaft[1] - shaft[0]))  # long_parts.shaft's taper
        R = rp * math.cos(math.pi / 8) + t / 2 - 0.004
        c = Vector((R * math.sin(th), -R * math.cos(th), z))
        tang = Vector((R * math.cos(th) * 2 * math.pi * turns, R * math.sin(th) * 2 * math.pi * turns, z1 - z0)).normalized()
        a, e = c - tang * L / 2, c + tang * L / 2
        sq = (t / w, 1.0) if i % 2 == 0 else (1.0, t / w)
        s.tube([tuple(a), tuple(e)], w / 2, col, n=4, squash=sq)


def snowflake(c, R=0.32, hw=0.04, bu=0.14, be=0.19, tip=(0.235, 0.085)):
    """The drawing's snowflake as one outline: six arms hw wide each side, pointed at R, each with a V of branches."""
    pts = []
    for k in range(6):
        a = math.radians(90 + 60 * k)
        ux, uz, vx, vz = math.cos(a), math.sin(a), -math.sin(a), math.cos(a)

        def at(u, v):
            return (c[0] + ux * u + vx * v, c[1] + uz * u + vz * v)
        pts += [at(bu, -hw), at(tip[0], -tip[1]), at(be, -hw), at(R, 0.0), at(be, hw), at(tip[0], tip[1]), at(bu, hw)]
        b = math.radians(90 + 60 * k + 30)
        pts.append((c[0] + math.cos(b) * hw / math.sin(math.radians(30)), c[1] + math.sin(b) * hw / math.sin(math.radians(30))))
    return pts


def scallop_half(notches, bumps, k=2):
    """The drawing's scallop(): a straight top edge, then each side a row of rounded bumps between the notch points,
    each bump fullest low down like an overlapping scale. Returns the half outline (top centre to tip)."""
    out = [(0.0, notches[0][1]), notches[0]]
    for (a, b), kk in zip(zip(notches, notches[1:]), bumps):
        dx, dy = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dy)
        nx, ny = -dy / L, dx / L
        c1 = (a[0] + dx * .12 + nx * kk * L * .55, a[1] + dy * .12 + ny * kk * L * .55)
        c2 = (a[0] + dx * .8 + nx * kk * L * 1.15, a[1] + dy * .8 + ny * kk * L * 1.15)
        kn = k if abs(kk) > 0.1 else 0  # a span that hardly bulges stays straight
        out += [_bez(a, c1, c2, b, j / (kn + 1)) for j in range(1, kn + 1)] + [b]
    return out


# ---------------------------------------------------------------------------------------------------- Legendary


def t17():
    s = new(17, "MammothTusk", "Mammoth Tusk", "Legendary", "#141E2C", 5, 8200000)
    # the drawing's slate blues as they read on its blade (its gradients lift them): a brighter, cleaner mid blue
    slate, slated, fur, furd, dark, ivory, ivoryd, amber, steel, trunk = (
        "#6F9BD2", "#5079B0", "#8B5A3C", "#6E4430", "#26324A", "#FFF6DF", "#E6D9B8", "#FFC266", "#B4BFCC", "#9CC0EA")
    # the plate: a slate spade, straight shoulders, the sides tapering in to the trunk; dark rim, lighter face
    draw = [(0, 2.25, "c"), (0.86, 2.25, "c"), (0.92, 1.98), (0.88, 1.5), (0.74, 1.04), (0.5, 0.66), (0.27, 0.44), (0.14, 0.27),
            (0.065, 0.12), (0, 0, "c")]
    out = P.outline_of(dsmooth(draw, short=0.33))
    face = s.blade(out, 0.26, slated, bevel=0.07, centre=(0, 1.2))
    inner = scaled(P.outline_of(dsmooth([p for p in draw if p[1] not in (0.27, 0.12)], 1)), 0.86, about=(0, 1.2))  # near-straight tip
    cap = K.safe_inset(K.decollinear(K.dedupe(out)), 0.08) or scaled(out, 0.9, about=(0, 1.2))
    # the trunk in relief down the middle, its point the blade's point (clipped to the flat of the face)
    th_ = [(0, 2.0), (0.13, 1.97), (0.17, 1.8), (0.175, 1.4), (0.17, 0.95), (0.165, 0.6), (0.15, 0.38), (0.11, 0.18), (0, 0, "c")]
    trunk_out = clip_convex(P.outline_of(dsmooth([p for p in th_ if p[1] not in (1.4, 0.6)], 1)), cap)  # its straight stretch: no points

    def tw(z):
        pts = sorted((p[1], p[0]) for p in th_[1:])
        for (z1, x1), (z2, x2) in zip(pts, pts[1:]):
            if z1 <= z <= z2:
                return x1 + (x2 - x1) * (z - z1) / (z2 - z1)
        return 0.0
    with P.details(s):
        for back in (False, True):
            sf = s.decal(inner, slate, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="face")
            tr = s.decal(trunk_out, trunk, level(face, 0.03), proud=0.03, sink=0.05, bevel=0.0, back=back, name="trunk", on=sf)
            ridge = on(face, 0.06, tr)
            for z in (1.6, 1.32, 1.04, 0.78, 0.54):  # the trunk's wrinkles, short smiles
                w = tw(z) * 0.78
                s.rib(ridge, [(-w, z + 0.025), (0, z - 0.02), (w, z + 0.025)], 0.035, slated, n=3, back=back, name="wrinkle")
            brow = on(face, 0.03, sf)
            for sd in (-1, 1):  # glowing amber eyes with dark pupils under a heavy dark brow
                eye = [(x * sd, z) for x, z in ((0.22, 1.735), (0.31, 1.83), (0.48, 1.835), (0.56, 1.745), (0.47, 1.64), (0.3, 1.635))][::sd]
                ey = s.decal(eye, amber, level(face, 0.03), proud=0.03, sink=0.02, bevel=0.0, cls="Glow", back=back, name="eye", on=sf)
                s.decal(P.ngon((0.4 * sd, 1.735), 0.085, 6), dark, level(face, 0.06), proud=0.03, sink=0.02, bevel=0.0, back=back, name="pupil",
                        on=ey)
                s.rib(brow, [(0.2 * sd, 1.88), (0.38 * sd, 1.965), (0.58 * sd, 1.88)], 0.05, dark, n=3, back=back, name="brow")
    strap(s, level(face, 0.06), 2.2, 1.84, 0.3, 0.17, steel, ivory, on=face, sink=0.09)
    # shaggy fur over the top edge: a wide, low ruff whose hanging strands spread over the blade's top and shoulders
    # (a notch over the strap), spiky locks sticking out over both shoulders
    fur_ruff(s, 2.04, 2.2, [(2.34, 0.64), (2.56, 0.32)], fur, [furd, fur], teeth=8, sy=0.55)
    for sd in (-1, 1):
        for (x0, z, ang, L) in ((0.5, 2.36, -14, 0.4), (0.3, 2.5, 12, 0.46)):  # their roots inside the ruff
            a = math.radians(ang)
            quill(s, (x0 * sd, 0, z), (math.cos(a) * sd, 0, math.sin(a)), L, 0.17, [fur, furd], flat=0.5, kite=True)
    # two big ivory tusks out of the plate's sides, down beside it, then round and up: eight-sided, thick at the root
    # and tapering to a point. The root starts as a point inside the blade, so the tusk grows out of the blade's edge
    # with no end cap; the bend at the bottom is a half circle in 30-degree steps, so no corner shows; a darker band
    # near the root
    arc = [(1.24 + 0.16 * math.cos(math.radians(a)), 0.48 + 0.16 * math.sin(math.radians(a))) for a in range(180, 361, 30)]
    path = [(0.74, 1.62), (0.95, 1.38), (1.06, 1.12)] + arc + [(1.37, 0.9)]
    rad = [0.0, 0.17, 0.18, 0.15, 0.13, 0.115, 0.1, 0.085, 0.07, 0.058, 0.0]
    for sd in (-1, 1):
        tube_cols(s, [(x * sd, 0, z) for x, z in path], rad, [ivory, ivoryd] + [ivory] * 8, n=8)
    P.shaft(s, 2.1, 6.62, slate, r=PR)
    with P.details(s):
        wrap(s, 2.72, 2.99, [ivory, slated], 0.16, widths=[1, 3])  # the full-length thin ivory spiral
        wrap(s, 3.15, 4.35, [ivory, ivory, fur, fur], 2.22, ridge=(1,), per_turn=6)  # the grip: ivory on brown
        wrap(s, 4.52, 6.52, [ivory, slated], 1.19, widths=[1, 3], per_turn=4)
    ring(s, 3.06, 0.15, furd)
    ring(s, 4.44, 0.15, furd)
    for z in (5.05, 6.0):  # the shaggy fur bands
        fur_ruff(s, z - 0.14, z - 0.04, [(z + 0.04, 0.27)], fur, [fur], teeth=4)
    # the end: a fur cuff and an ivory curl with growth rings (seen from behind in the hand)
    lathe(s, [(6.52, 0.27), (6.76, 0.15)], fur)
    curl = resample([(0, 0, 6.62), (0, 0, 6.86), (0.06, 0, 7.08), (0.2, 0, 7.2), (0.33, 0, 7.12), (0.33, 0, 6.98), (0.22, 0, 6.94)], 6)
    tube_cols(s, curl, [0.14 - 0.11 * i / 5 for i in range(6)], [ivory, ivoryd, ivory, ivoryd, ivory], n=5)
    # floating: three glowing amber stones (the drawing's stones glow)
    for i, (x, z, r) in enumerate(((-1.2, 2.05, 0.14), (1.17, 2.45, 0.13), (-0.9, 3.0, 0.11))):
        s.ball((x, 0, z), (r, r * 0.8, r * 1.1), amber, cls="FloatGlow", u=4, v=3, mat=rot("Y", 25 * i + 10))
    return s


def t18():
    s = new(18, "FrostFang", "Frost Fang", "Legendary", "#13243A", 5.5, 18000000)
    ice, iced, icel, white, blue, glow, steel = "#A6E9FF", "#7FD3F5", "#BDEFFF", "#FFFFFF", "#3E6FB8", "#8FF6FF", "#C9D6E4"
    # an ice fang: straight shoulders, the sides running straight in to one long point; the lit half lighter
    out = P.outline_of(dsmooth([(0, 2.25, "c"), (0.84, 2.25, "c"), (0.88, 1.85), (0.56, 1.26), (0.22, 0.56), (0, 0, "c")]))
    face = s.blade(out, 0.26, ice, bevel=0.07, centre=(0, 1.2))
    cap = K.safe_inset(K.decollinear(K.dedupe(out)), 0.08) or scaled(out, 0.9, about=(0, 1.2))
    flake = snowflake((0, 1.4))
    with P.details(s):
        for back in (False, True):
            side = [(0, -1), (2, -1), (2, 3), (0, 3)] if back else [(-2, -1), (0, -1), (0, 3), (-2, 3)]  # the viewer's left
            s.decal(clip_convex(cap, side), icel, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="lit half")
            s.decal(flake, white, level(face, 0.03), proud=0.03, sink=0.05, bevel=0.0, cls="Glow", back=back, name="snowflake", on=face)
    strap(s, level(face, 0.03), 2.2, 1.82, 0.28, 0.16, steel, glow, on=face, sink=0.06)
    # the collar: the drawing's seven snow puffs across the blade's top, each deep enough front to back to stand out
    # of both faces (round ones the blade's thickness hid), ice spikes standing up out of them all round
    for (x, z, r) in ((0, 2.44, 0.27), (-0.35, 2.39, 0.24), (0.35, 2.39, 0.24), (-0.63, 2.28, 0.2), (0.63, 2.28, 0.2),
                      (-0.48, 2.17, 0.17), (0.48, 2.17, 0.17)):
        s.ball((x, 0, z), (r, r + 0.11, r), white, u=8 if r > 0.2 else 7, v=5)
    for (x, y, h, lean) in ((-0.6, 0, 0.51, -0.12), (0.6, 0, 0.51, 0.12), (-0.34, -0.26, 0.68, -0.05), (0.34, -0.26, 0.68, 0.05),
                            (-0.34, 0.26, 0.68, -0.05), (0.34, 0.26, 0.68, 0.05)):
        s.tube([(x, y, 2.42), (x + lean, y * 1.15, 2.42 + h)], [0.09, 0.0], [ice, iced], n=4)
    P.shaft(s, 2.1, 6.6, blue, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [white, white, blue, blue], 2.14, ridge=(1,), per_turn=6)  # the grip: white on blue
        wrap(s, 4.7, 5.4, [ice, blue], 0.58, widths=[1, 2])
    for z in (4.55, 5.55, 6.45):
        ring(s, z, 0.15, ice)
    # the end: three ice crystals, the middle one glowing
    s.crystal((0, 0, 6.56), (0, 0, 7.28), 0.13, [glow], cls="GlowB", sides=6, shoulder=0.64, base_r=0.85)
    for sd in (-1, 1):
        a = math.radians(24)
        s.crystal((0.1 * sd, 0.02 * sd, 6.58), (0.1 * sd + sd * 0.47 * math.sin(a), 0.02 * sd, 6.58 + 0.47 * math.cos(a)), 0.085, [ice, iced],
                  cls="Body", sides=6, shoulder=0.62, base_r=0.9)
    # floating: three ice gems
    for (x, z, w, h) in ((-1.02, 1.55, 0.2, 0.5), (1.0, 1.15, 0.18, 0.42), (-0.82, 0.5, 0.15, 0.34)):
        gem(s, x, z, w, h, [iced, ice])
    return s


def t19():
    s = new(19, "TreasureChomper", "Treasure Chomper", "Legendary", "#24130A", 6, 40000000)
    wood, woodd, gold, goldd, teeth, mouth, ruby, coinc, red, steel = (
        "#9A5B2E", "#7A4420", "#FFC83D", "#E0A21F", "#FFF8E8", "#3A1220", "#E53950", "#FFD84A", "#C8283C", "#9AA4B2")
    # the blade: gold, straight shoulders, the sides stepping in twice like stacked gold bars, then a sharp point
    out = P.outline_of([(0, 2.2), (0.88, 2.2), (0.88, 1.74), (0.74, 1.66), (0.72, 1.2), (0.58, 1.12), (0, 0)])
    face = s.blade(out, 0.26, gold, bevel=0.07, centre=(0, 1.4))
    bars = ([(-0.72, 2.06), (0.72, 2.06), (0.72, 1.84), (0.6, 1.7), (-0.6, 1.7), (-0.72, 1.84)],
            [(-0.6, 1.62), (0.6, 1.62), (0.6, 1.3), (0.48, 1.22), (-0.48, 1.22), (-0.6, 1.3)],
            [(-0.48, 1.14), (0.48, 1.14), (0, 0.24)])
    arc = [(0.075 * math.cos(math.radians(a)), 0.86 + 0.075 * math.sin(math.radians(a))) for a in range(-60, 241, 30)]
    keyhole = [(0.06, 0.62)] + arc + [(-0.06, 0.62)]
    with P.details(s):
        for back in (False, True):
            low = None
            for bar in bars:  # the lighter gold bars, the dark lines between them
                low = s.decal(bar, coinc, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="bar")
            s.decal(keyhole, mouth, level(face, 0.03), proud=0.03, sink=0.05, bevel=0.0, back=back, name="keyhole", on=low)
    strap(s, level(face, 0.03), 1.86, 1.32, 0.28, 0.17, steel, ruby, on=face, sink=0.06)
    # the collar: the mimic chest on the blade's top, its grinning mouth front and back, gold trims, a heap of coins
    D, cz = 0.6, 2.23
    s.box((0, 0, cz), (1.0, D, 0.98), wood, bevel=0.03)

    def yb(x):
        return 1.97 + 0.15 * (x / 0.42) ** 2
    mouth_out = [(-0.42, 2.4), (0.42, 2.4)] + [(x, yb(x)) for x in (0.42, 0.3, 0.18, 0.06, -0.06, -0.18, -0.3, -0.42)]
    edges = [-0.38 + 0.76 * i / 5 for i in range(6)]
    saw = [(edges[0], yb(edges[0]) - 0.015)]
    for i in range(5):
        xc = (edges[i] + edges[i + 1]) / 2
        saw += [(xc, yb(xc) + 0.13), (edges[i + 1], yb(edges[i + 1]) - (0.015 if i == 4 else -0.005))]
    saw += [(x, yb(x) - 0.015) for x in reversed(edges[1:-1])]
    with P.details(s):
        for sd in (-1, 1):  # sd -1: the front (-y), 1: the back
            y0 = sd * D / 2
            s.plate(mouth_out, 0.04, mouth, bevel=0.0, y=y0 + sd * 0.005)
            s.plate(saw, 0.04, teeth, bevel=0.0, y=y0 + sd * 0.02)
            for x in (-1, 1):
                s.plate([(0.26 * x, 2.4), (0.41 * x, 2.4), (0.335 * x, 2.27)], 0.04, teeth, bevel=0.0, y=y0 + sd * 0.02)
                eye = scaled(dclosed([(0.07 * x, 2.27, "c"), (0.25 * x, 2.32, "c"), (0.23 * x, 2.23), (0.15 * x, 2.2)], 2), 1.2, about=(0.16 * x, 2.26))
                s.plate(eye, 0.04, coinc, cls="Glow", bevel=0.0, y=y0 + sd * 0.02)
            s.plate([(-0.48, 2.46), (0.48, 2.46), (0.48, 2.36), (-0.48, 2.36)], 0.05, gold, bevel=0.0, y=y0 + sd * 0.012)
            for x in (-1, 1):  # gold corner plates
                for (zc, dz) in ((2.7, -1), (1.76, 1)):
                    s.plate([(0.48 * x, zc), (0.33 * x, zc), (0.33 * x, zc + 0.15 * dz), (0.48 * x, zc + 0.15 * dz)], 0.04, gold, bevel=0.0,
                            y=y0 + sd * 0.01)
    heap = ((0, 0, 2.72), (0.42, 0.27, 0.3))
    s.ball(heap[0], heap[1], coinc, u=8, v=4)
    for (x, y) in ((-0.2, -0.13), (0.16, -0.15), (0.0, 0.17)):
        lying_coin(s, heap[0], heap[1], x, y, 0.1, gold)
    for (x, z, k) in ((-0.28, 2.97, 0.5), (0.26, 2.99, 1.0)):
        coin(s, x, z, 0.09, coinc, cls="Body", k=k, n=6)
    P.shaft(s, 2.4, 6.62, woodd, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [gold, gold, red, red], 2.22, ridge=(1,), per_turn=6)  # the grip: gold on red
        for (z0, z1, a0) in ((4.56, 5.4, 0.0), (5.6, 6.46, 1.0)):  # the gold chain wound round the pole
            chain(s, z0, z1, (2.4, 6.62), 0.42, gold, per_turn=8, start=a0)
    for z in (3.06, 4.44, 5.5, 6.55):
        ring(s, z, 0.15, gold)
    # the end: a big gold coin standing on the pole, a star stamped on both faces
    lathe(s, [(6.56, 0.21), (6.66, 0.21), (6.75, 0.13)], gold)
    s.tube([(0, -0.065, 7.0), (0, 0.065, 7.0)], 0.3, coinc, n=12)
    with P.details(s):
        for sd in (-1, 1):
            s.plate(star((0, 7.0), 0.17, 0.075), 0.04, goldd, bevel=0.0, y=sd * 0.075)
    # floating: four gold coins and a ruby
    for (x, z, r, k, tilt) in ((-1.2, 1.95, 0.12, 1.0, 0), (1.18, 1.45, 0.11, 0.55, 20), (-1.02, 0.5, 0.1, 0.7, -25), (1.0, 2.78, 0.1, 1.0, 0)):
        coin(s, x, z, r, coinc, k=k, tilt=tilt)
    gem(s, -0.95, 3.0, 0.2, 0.28, [ruby])
    return s


def t20():
    s = new(20, "GriffinWing", "Griffin Wing", "Legendary", "#1A2438", 6.5, 87000000)
    # sky: the medallion's softer grey-blue as it reads on the drawing (its sky blue under a pale glow)
    white, whites, gold, goldd, brown, brownl, sky, pad = "#FFFFFF", "#DCE6F2", "#FFC83D", "#E0A21F", "#7A4A26", "#A8743E", "#73A3B8", "#FFF3B0"
    # the plate: layered golden feathers, the sides of overlapping pointed feather tips down to the point
    draw = [(0, 2.28, "c"), (0.82, 2.28, "c"), (0.88, 2.0), (0.96, 1.4, "c"), (0.72, 1.5, "c"), (0.79, 1.1), (0.74, 0.72, "c"),
            (0.48, 0.84, "c"), (0.4, 0.5), (0.2, 0.2), (0, 0, "c")]
    out = P.outline_of(dsmooth(draw, short=0.37))
    face = s.blade(out, 0.26, goldd, bevel=0.07, centre=(0, 2.05))
    inner = scaled(P.outline_of(dsmooth(draw, 1)), 0.74, about=(0, 1.38))
    pads = [dclosed([(-0.15, 1.2), (0, 1.33), (0.15, 1.2), (0, 1.08)], 2)]
    for (x, z) in ((-0.2, 1.4), (-0.075, 1.47), (0.075, 1.47), (0.2, 1.4)):
        pads.append(dclosed([(x - 0.06, z), (x, z + 0.075), (x + 0.06, z), (x, z - 0.075)], 1))
    with P.details(s):
        for back in (False, True):
            sf = s.decal(inner, gold, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="feathers")
            lay = on(face, 0.03, sf)
            for sd in (-1, 1):  # where one feather lies over the next
                for path in (((0.66, 1.54), (0.5, 1.66), (0.3, 1.96)), ((0.44, 0.9), (0.34, 1.04), (0.24, 1.3))):
                    s.rib(lay, [(x * sd, z) for x, z in path], 0.035, brownl, n=3, back=back, name="feather line")
            # a lion paw on a round grey-blue medallion in a thin gold rim: pale glowing pads
            rim = s.decal(P.ngon((0, 1.3), 0.37, 12), goldd, lay, proud=0.03, sink=0.02, bevel=0.0, back=back, name="rim", on=sf)
            disc = s.decal(P.ngon((0, 1.3), 0.31, 12), sky, level(face, 0.06), proud=0.03, sink=0.02, bevel=0.0, back=back, name="disc", on=rim)
            for p in pads:
                s.decal(p, pad, level(face, 0.09), proud=0.03, sink=0.02, bevel=0.0, cls="Glow", back=back, name="pad", on=disc)
    strap(s, level(face, 0.03), 2.22, 1.66, 0.28, 0.16, gold, pad, on=face, sink=0.06)
    # the collar: a gold band over a ring of brown eagle feathers with white tips, hanging down round the pole
    ring(s, 2.5, 0.16, gold, r=0.27)
    for j in range(6):
        quill(s, (0, -0.2, 2.47), (0, -math.sin(math.radians(38)), -math.cos(math.radians(38))), 0.4, 0.16, [brown, white],
              mat=rot("Z", 30 + 60 * j), kite=True)
    # the wings: white feathers with gold tips swept up beside the pole, gold feathers at their root. The drawing's
    # lengths, the three upper ones cut so their tips stop at z 3.25, below the hand's stretch (z 3.3 to 4.2)
    for sd in (-1, 1):
        for i, (ang, L) in enumerate(((26, 0.82), (38, 1.02), (50, 1.22), (62, 1.42), (74, 1.6), (86, 1.74))):
            a = math.radians(ang if sd > 0 else 180 - ang)
            L = min(L, 1.0 / math.sin(a))
            quill(s, (0.6 * sd, 0.03 * (-1) ** i, 2.25), (math.cos(a), 0, math.sin(a)), L, 0.28, [whites, white, gold])
        for ang, L in ((30, 0.54), (68, 0.56)):
            a = math.radians(ang if sd > 0 else 180 - ang)
            quill(s, (0.5 * sd, -0.05, 2.3), (math.cos(a), 0, math.sin(a)), L, 0.22, [goldd, gold], kite=True)
    P.shaft(s, 2.1, 6.62, white, r=PR)
    with P.details(s):
        wrap(s, 2.58, 2.99, [gold, white], 0.25, widths=[1, 2])  # the full-length gold spiral
        wrap(s, 3.15, 4.35, [gold, gold, brown, brown], 2.22, ridge=(1,), per_turn=6)  # the grip: gold on brown
        wrap(s, 4.52, 6.54, [gold, white], 1.2, widths=[1, 2], per_turn=5)
    ring(s, 3.06, 0.15, gold)
    ring(s, 4.44, 0.15, gold)
    # the end: a small eagle-feather tuft on a gold cap
    lathe(s, [(6.56, 0.21), (6.74, 0.17)], gold)
    for (ang, L, yaw) in ((68, 0.46, 25), (112, 0.46, 25), (90, 0.62, 0)):
        a = math.radians(ang)
        quill(s, (0, 0, 6.7), (math.cos(a), 0, math.sin(a)), L, 0.17, [brown, white], mat=rot("Z", yaw), kite=True)
    # floating: three white feathers (the third moved down from the pole to the head: near the head, not the grip)
    for (x, z, ang, L) in ((-1.18, 1.0, 250, 0.5), (1.12, 0.32, 290, 0.46), (1.22, 1.62, 70, 0.48)):
        a = math.radians(ang)
        quill(s, (x, 0, z), (math.cos(a), 0, math.sin(a)), L, 0.16, [goldd, white], cls="FloatFeather", kite=True)
    return s


# ------------------------------------------------------------------------------------------------------- Mythic


def t21():
    s = new(21, "KrakensGrasp", "Kraken's Grasp", "Mythic", "#1A1033", 7, 190000000)
    # sea, sead: the drawing's lighter cerulean as it reads on its blade (its gradients lift the hexes)
    sea, sead, deep, purple, pink, eye, cyan, sand, coral, orange, white = (
        "#3FA4E4", "#2479BE", "#243C78", "#9B5DE5", "#F7B2E0", "#F6F35A", "#63EFE1", "#EBDDB5", "#FF7A8A", "#FF9F5A", "#FFFFFF")
    # the plate: deep sea-blue, straight shoulders, the lower edge splitting into tentacles, the centre one the point
    draw = [(0, 2.3, "c"), (0.84, 2.3, "c"), (0.88, 2.02), (0.84, 1.5), (0.7, 1.1), (0.52, 0.92), (0.34, 0.86, "c"), (0.24, 0.62),
            (0.12, 0.28), (0, 0, "c")]
    out = P.outline_of(dsmooth(draw, short=0.27))
    face = s.blade(out, 0.26, sead, bevel=0.07, centre=(0, 1.3))
    inner = K.safe_inset(K.decollinear(K.dedupe(P.outline_of(dsmooth(draw, 1)))), 0.12) or scaled(out, 0.86, about=(0, 1.3))
    eye_out = dclosed([(-0.34, 1.48, "c"), (-0.16, 1.68), (0, 1.72), (0.16, 1.68), (0.34, 1.48, "c"), (0.16, 1.3), (0, 1.26), (-0.16, 1.3)], 2)
    pupil = dclosed([(-0.18, 1.5, "c"), (0, 1.545), (0.18, 1.5, "c"), (0, 1.44)], 2)
    brow = [(x, z) for x, y, z in resample([(-0.42, 0, 1.5), (-0.2, 0, 1.79), (0, 0, 1.83), (0.2, 0, 1.79), (0.42, 0, 1.5)], 5)]
    with P.details(s):
        for back in (False, True):
            sf = s.decal(inner, sea, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="sea face")
            lay = on(face, 0.03, sf)
            ey = s.decal(eye_out, eye, lay, proud=0.03, sink=0.02, bevel=0.0, cls="Glow", back=back, name="eye", on=sf)
            s.decal(pupil, deep, level(face, 0.06), proud=0.03, sink=0.02, bevel=0.0, back=back, name="pupil", on=ey)
            s.rib(lay, brow, 0.04, deep, n=4, back=back, name="brow")
            s.rib(lay, [(-0.3, 1.24), (0, 1.17), (0.3, 1.24)], 0.03, deep, n=3, back=back, name="lid")
            for (x, z) in ((-0.12, 0.74), (0.12, 0.74), (-0.08, 0.5), (0.08, 0.5)):  # suckers down the centre tentacle
                s.stud(lay, x, z, (0.075, 0.04, 0.075), pink, u=5, v=3, back=back, name="sucker")
    strap(s, level(face, 0.03), 2.24, 1.92, 0.28, 0.16, sand, white, on=face, sink=0.06)
    # the two side tentacles curling out from under the plate, suckers along their lower edge
    for sd in (-1, 1):
        pts = resample([(0.5 * sd, 0, 1.02), (0.64 * sd, 0, 0.86), (0.8 * sd, 0, 0.6), (0.98 * sd, 0, 0.42), (1.14 * sd, 0, 0.46), (1.16 * sd, 0, 0.62),
                        (1.04 * sd, 0, 0.66)], 9)
        rad = [0.17 - 0.14 * (i / 8) for i in range(9)]
        rad[0] = 0.12
        s.tube(pts, rad, sea, n=5)
        with P.details(s):
            for i in (3, 4):
                a, b = Vector(pts[i - 1]), Vector(pts[i + 1])
                d = (b - a).normalized()
                nrm = Vector((d.z, 0, -d.x)) * sd  # the side away from the curl's middle
                if nrm.z > 0:
                    nrm = -nrm
                c = Vector(pts[i]) + nrm * rad[i] * 0.9
                s.ball(tuple(c), 0.075, pink, u=5, v=3)
    # the collar: a sand mound with coral branches, a starfish and a shell
    s.ball((0, 0, 2.3), (0.64, 0.34, 0.22), sand, u=8, v=4)
    for sd, c, yy in ((-1, coral, -0.04), (1, orange, 0.04)):
        for path, r in ((((0.2, 2.42), (0.34, 2.66), (0.38, 3.0)), 0.054), (((0.32, 2.62), (0.56, 2.7), (0.68, 2.96)), 0.045),
                        (((0.5, 2.68), (0.72, 2.6), (0.82, 2.7)), 0.036)):
            s.tube([(x * sd, yy, z) for x, z in path], r, c, n=4)
    s.plate(star((0, 0), 0.11, 0.05), 0.05, orange, bevel=0.0, mat=move(-0.36, -0.24, 2.41) @ rot("X", 30))
    s.ball((0.36, -0.23, 2.39), (0.09, 0.05, 0.065), pink, u=6, v=4)
    # the pole: deep navy, purple tentacles spiralling up it, the grip cyan and purple
    P.shaft(s, 2.1, 6.6, deep, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [cyan, cyan, purple, purple], 2.22, ridge=(1,), per_turn=6)
    ring(s, 3.06, 0.15, sand)
    ring(s, 4.44, 0.15, sand)

    def tentacle(z0, z1, phase, w0, w1, tip=()):
        count = max(4, int(math.ceil((z1 - z0) / 0.78 * 7)))
        pts, radii = [], []
        for i in range(count + 1):
            f = i / count
            z, w = z0 + (z1 - z0) * f, w0 + (w1 - w0) * f
            th = phase + (z - z0) * 2 * math.pi / 0.78
            R = PR + w * 0.42
            pts.append((R * math.sin(th), -R * math.cos(th), z))
            radii.append(w / 2)
        for i, p in enumerate(tip):
            pts.append(p)
            radii.append(w1 / 2 * (1 - (i + 1) / len(tip)) + 0.004)
        s.tube(pts, radii, purple, n=5)
    tentacle(2.3, 3.03, -1.2, 0.17, 0.13)
    tentacle(4.5, 6.2, -0.828, 0.16, 0.06, ((0.3, -0.2, 6.36), (0.42, -0.13, 6.33), (0.42, -0.08, 6.22)))
    # the end: a pearl in an open shell
    lathe(s, [(6.54, 0.21), (6.62, 0.21), (6.7, 0.15)], sand)
    lathe(s, [(6.66, 0.14), (6.78, 0.3), (6.9, 0.36)], pink)
    fan = dclosed([(0, 6.8, "c"), (-0.34, 6.94, "c"), (-0.3, 7.14), (-0.16, 7.27), (0, 7.31), (0.16, 7.27), (0.3, 7.14), (0.34, 6.94, "c")], 1)
    s.plate(fan, 0.08, pink, bevel=0.0, mat=move(0, 0.15, 6.84) @ rot("X", -14) @ move(0, 0, -6.84))
    s.ball((0, -0.03, 6.98), 0.13, white, cls="GlowB", u=7, v=5)  # the drawing's pearl glows
    # floating: glowing cyan bubbles and two pearls (the drawing's bubble by the grip left out: never near the grip).
    # Two classes (a glow is one colour); the game turns them by a fixed angle against each other, they never meet
    for (x, z, r) in ((-1.18, 1.95, 0.1), (1.2, 2.0, 0.09), (1.25, 1.2, 0.09)):
        s.ball((x, 0, z), r, cyan, cls="FloatGlow", u=5, v=4)
    for (x, z) in ((-1.12, 0.95), (1.1, 2.62)):
        s.ball((x, 0, z), 0.075, white, cls="FloatGem", u=5, v=3)
    return s


def t23():
    s = new(23, "DragonsHoard", "Dragon's Hoard", "Mythic", "#0A2418", 8.5, 930000000)
    emerald, emeraldd, coinc, gold, goldd, horn, ruby, sapph, gemg, black = (
        "#1FAE6B", "#0F7A4B", "#FFD84A", "#FFC83D", "#E0A21F", "#F5EBD7", "#E53950", "#3D7BFF", "#2EE88A", "#1A1A1A")
    # the plate: gold rim, emerald scales; straight shoulders, then each side a row of rounded scale bumps
    notches = [(0.86, 2.3), (0.92, 1.94), (0.87, 1.56), (0.74, 1.19), (0.56, 0.84), (0.36, 0.52), (0.14, 0.22), (0, 0)]
    bumps = [.38, .38, .38, .38, .38, .32, -.08]
    out = P.outline_of(scallop_half(notches, bumps))
    face = s.blade(out, 0.26, gold, bevel=0.07, centre=(0, 1.3))
    inner = P.outline_of(scallop_half([(x * .84, 1.3 + (z - 1.3) * .84) for (x, z) in notches], bumps, k=1))
    bezel = [(0, 1.74), (0.3, 1.36), (0, 0.92), (-0.3, 1.36)]
    SCALES = [(x * sd, z) for (x, z) in ((0.4, 2.02), (0.62, 1.92), (0.48, 1.74), (0.46, 1.48), (0.42, 1.22), (0.27, 0.98))
              for sd in (-1, 1)]
    with P.details(s):
        for back in (False, True):
            sf = s.decal(inner, emerald, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="scales")
            lay = on(face, 0.03, sf)
            for (x, z) in SCALES:  # the scales' pointed lower edges, in staggered rows round the gem
                s.rib(lay, [(x - 0.1, z + 0.035), (x, z - 0.075), (x + 0.1, z + 0.035)], 0.03, emeraldd, n=3, back=back, name="scale")
            bz = s.decal(bezel, gold, level(face, 0.03), proud=0.03, sink=0.02, bevel=0.0, back=back, name="bezel", on=sf)
            s.stud(on(face, 0.06, bz), 0, 1.34, (0.2, 0.1, 0.3), gemg, cls="Glow", u=4, v=2, back=back, name="emerald")
    strap(s, level(face, 0.03), 2.24, 1.82, 0.26, 0.15, gold, horn, on=face, sink=0.06)
    # two curved dragon horns rise from the shoulder corners and sweep back, ridged
    for sd in (-1, 1):
        pts = resample([(0.8 * sd, 0, 2.26), (0.84 * sd, 0.02, 2.5), (0.94 * sd, 0.06, 2.82), (1.14 * sd, 0.12, 3.0), (1.38 * sd, 0.2, 3.0)], 8)
        rad = [0.15 * (1 - (i / 7)) ** 0.9 * (0.86 if i in (3, 5) else 1.0) for i in range(8)]
        s.tube(pts, rad, horn, n=6)
    # the collar: small green bat wings with dark bones and a horn claw, over a heap of gold coins with a ruby
    for sd in (-1, 1):
        wing = dclosed([(0.16 * sd, 2.58, "c"), (0.4 * sd, 2.96), (0.68 * sd, 3.07, "c"), (0.6 * sd, 2.9), (0.62 * sd, 2.78, "c"), (0.5 * sd, 2.76),
                        (0.44 * sd, 2.64, "c"), (0.32 * sd, 2.64), (0.22 * sd, 2.5, "c")], 2)
        s.plate(wing, 0.06, emerald, bevel=0.0)
        wrist = (0.4 * sd, 0, 2.96)
        with P.details(s):
            for q in ((0.68 * sd, 0, 3.07), (0.62 * sd, 0, 2.78), (0.44 * sd, 0, 2.64)):  # the bones (the wing's inner edge needs none)
                s.tube([wrist, q], 0.04, emeraldd, n=3)
        s.tube([(0.4 * sd, 0, 2.93), (0.36 * sd, 0, 3.12)], [0.05, 0.0], horn, n=4)
    # the coin pile: two tiers of overlapping coins round the collar, each a round disc with light faces and a darker
    # rim, tilted out as on a heap (a scalloped outline as drawn, front and back), and a ruby on top
    for (x, y, z, r, nx, ny, nz) in ((-0.24, -0.2, 2.31, 0.15, -0.35, -0.78, 0.52), (0.24, -0.2, 2.33, 0.15, 0.35, -0.78, 0.52),
                                     (-0.24, 0.2, 2.33, 0.15, -0.35, 0.78, 0.52), (0.24, 0.2, 2.31, 0.15, 0.35, 0.78, 0.52),
                                     (0.02, -0.16, 2.5, 0.14, 0.05, -0.75, 0.66), (-0.02, 0.16, 2.5, 0.14, -0.05, 0.75, 0.66)):
        nrm = Vector((nx, ny, nz)).normalized()  # turned out to face the viewer: front and back show the round faces
        c = Vector((x, y, z))
        s.tube([tuple(c - nrm * 0.03), tuple(c + nrm * 0.03)], r, [goldd] * 10 + [coinc] * 20, n=10)
    gem(s, 0.17, 2.6, 0.12, 0.15, [ruby], cls="Gem", y=-0.08, d=0.08)
    # the pole: emerald with gold scales in spiral rows, the grip gold and black
    P.shaft(s, 2.1, 6.6, emerald, r=PR)

    with P.details(s):
        scale_sleeve(s, 2.62, 2.99, emerald, gold)
        wrap(s, 3.15, 4.35, [gold, gold, black, black], 2.22, ridge=(1,), per_turn=6)
        scale_sleeve(s, 4.52, 6.52, emerald, gold)
    ring(s, 3.06, 0.15, gold)
    ring(s, 4.44, 0.15, gold)
    # the end: a gold dragon claw, three talons with horn tips (one behind, two in front), holding a glowing orb
    lathe(s, [(6.52, 0.24), (6.86, 0.13)], gold)  # its top reaches into the orb: the orb does not float
    s.ball((0, 0, 7.0), 0.17, gemg, cls="Glow", u=8, v=5)
    for j in range(3):
        phi = math.radians(90 + 120 * j)
        pts = resample([(r * math.cos(phi), r * math.sin(phi), z) for r, z in ((0.14, 6.74), (0.29, 6.92), (0.27, 7.1), (0.12, 7.2))], 4)
        tube_cols(s, pts, [0.07, 0.06, 0.04, 0.0], [gold, gold, horn], n=4)
    # floating: two gold coins and three gems (the drawing's two by the grip left out: never near the grip)
    coin(s, -1.22, 1.15, 0.1, gold, n=6)
    coin(s, 1.2, 0.7, 0.095, gold, k=0.6, tilt=25, n=6)
    for (x, z, c) in ((-1.18, 1.72, ruby), (1.2, 1.55, sapph), (-0.84, 0.36, ruby)):
        gem(s, x, z, 0.18, 0.26, [c])
    return s


# ------------------------------------------------------------------------------------------------------- Secret


def t24():
    s = new(24, "WildCrown", "Wild Crown", "Secret", "#1F1230", 10, 2000000000)
    gold, velvet, pearl, crystal = "#F4C534", "#8A4FD8", "#FFF2DE", "#FF7AD9"
    rainbow = ["#FF7A9E", "#FFE95E", "#6CC4FF", "#7CF29A"]
    # the blade: a gold plate whose top corners rise into horns with pearls, a velvet panel, a glowing pink crystal
    # with a pearl paw on it
    out = P.outline_of(dsmooth([(0, 2.3, "c"), (0.6, 2.3, "c"), (1.02, 2.66, "c"), (0.88, 2.06, "c"), (0.8, 1.55), (0.52, 0.86), (0.18, 0.3), (0, 0, "c")]))
    face = s.blade(out, 0.26, gold, bevel=0.07, centre=(0, 1.5))
    panel = P.outline_of(dsmooth([(0, 2.2, "c"), (0.62, 2.2, "c"), (0.68, 1.62), (0.46, 0.98), (0.17, 0.5), (0, 0.34, "c")]))
    gem_c = P.outline_of([(0, 2.02), (0.46, 1.62), (0.3, 1.0), (0, 0.62)])
    pads = [dclosed([(-0.2, 1.3), (0, 1.5), (0.2, 1.3), (0, 1.16)], 2)]
    for (x, z) in ((-0.23, 1.6), (-0.08, 1.7), (0.08, 1.7), (0.23, 1.6)):
        pads.append(dclosed([(x - 0.065, z), (x, z + 0.08), (x + 0.065, z), (x, z - 0.08)], 2))
    with P.details(s):
        for back in (False, True):
            pb = s.decal(panel, velvet, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="velvet")
            gc = s.decal(gem_c, crystal, level(face, 0.03), proud=0.03, sink=0.02, bevel=0.0, cls="Glow", back=back, name="crystal", on=pb)
            for p in pads:
                s.decal(p, pearl, level(face, 0.06), proud=0.03, sink=0.02, bevel=0.0, back=back, name="paw", on=gc)
    strap(s, level(face, 0.03), 2.26, 2.02, 0.24, 0.14, gold, pearl, on=face, sink=0.06)
    for sd in (-1, 1):
        s.ball((1.02 * sd, 0, 2.66), 0.09, pearl, u=6, v=4)
        # the ivory arms curving down from the plate's sides
        s.tube(resample([(0.7 * sd, 0, 1.3), (0.98 * sd, 0, 1.22), (1.1 * sd, 0, 1.0), (1.06 * sd, 0, 0.8)], 6), 0.055, pearl, n=5)
    # the crown at the collar: a gold band set with gems, four points with pearls, gold antlers and crystal leaves
    lathe(s, [(2.27, 0.4), (2.54, 0.42)], gold, n=10)
    for sd in (-1, 1):
        for x, c in ((-0.24, rainbow[2]), (0.0, crystal), (0.24, rainbow[3])):
            gem(s, x * -sd, 2.41, 0.13, 0.16, [c], cls="Gem", y=sd * math.sqrt(0.41 ** 2 - x * x), d=0.08)
    for j in range(4):
        phi = math.radians(45 + 90 * j)
        x, y = 0.38 * math.cos(phi), 0.38 * math.sin(phi)
        s.tube([(x, y, 2.5), (x, y, 2.76)], [0.08, 0.0], gold, n=4)
        s.ball((x, y, 2.79), 0.07, pearl, u=5, v=3)
    for sd in (-1, 1):
        # the main antler ends at 3.22 (the drawing's 3.34 reaches into the hand's stretch)
        s.tube(resample([(0.28 * sd, 0, 2.5), (0.52 * sd, 0, 2.72), (0.74 * sd, 0, 3.06), (0.82 * sd, 0, 3.22)], 5), [0.05, 0.05, 0.05, 0.04, 0.02], gold, n=4)
        s.tube([(0.56 * sd, 0, 2.78), (0.48 * sd, 0, 3.06)], [0.045, 0.02], gold, n=4)
        s.tube([(0.72 * sd, 0, 3.0), (0.98 * sd, 0, 3.12)], [0.045, 0.02], gold, n=4)
        sprig(s, 0.24 * sd, 2.55, 90 - 18 * sd, 0.62, 0.2, rainbow[2 if sd > 0 else 0], t=0.08, y=-0.04 * sd, k=0)
    # the pole: velvet with a gold spiral, the grip gold on pearl
    P.shaft(s, 2.2, 6.62, velvet, r=PR)
    with P.details(s):
        wrap(s, 2.56, 3.04, [gold, velvet], 0.27, widths=[1, 2.5])
        wrap(s, 3.15, 4.35, [gold, gold, pearl, pearl], 2.3, ridge=(1,), per_turn=6)
        wrap(s, 4.5, 6.56, [gold, velvet], 1.14, widths=[1, 2.5], per_turn=6)
    ring(s, 3.12, 0.15, gold)
    ring(s, 4.42, 0.15, gold)
    # the end: a gold cup with four prongs holding a glowing pink gem
    lathe(s, [(6.56, 0.2), (6.62, 0.2), (6.8, 0.27)], gold)
    for j in range(4):
        phi = math.radians(45 + 90 * j)
        s.tube([(0.2 * math.cos(phi), 0.2 * math.sin(phi), 6.76), (0.22 * math.cos(phi), 0.22 * math.sin(phi), 6.98)], [0.045, 0.0], gold, n=4)
    s.ball((0, 0, 7.04), (0.18, 0.18, 0.25), crystal, cls="Glow", u=4, v=2)
    # floating, all glowing as drawn: the gold halo round the crown (a tube 0.18 thick, out to 1.3 so it clears the horn
    # pearls) and four rainbow gems (the drawing's two by the grip left out; the two low ones moved down clear of the
    # ivory arms). A glow is one colour, so each is its own class; the game turns them by a fixed angle against each
    # other and the halo is far above the gems, so they never meet
    s.ring((0, 0, 2.64), 1.3, 0.09, gold, cls="FloatGlow", axis="Z", n=6, m=28)
    for k, (x, z, c) in enumerate(((-1.26, 1.7, rainbow[0]), (1.26, 1.9, rainbow[2]), (-1.02, 0.44, rainbow[1]), (1.02, 0.36, rainbow[3]))):
        gem(s, x, z, 0.2, 0.3, [c], cls="FloatGlow" + "ABCD"[k])
    return s


DESIGNS = [t17, t18, t19, t20, t21, t23, t24]
