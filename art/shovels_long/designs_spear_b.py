"""Dig for Animals: spear-look shovels, group B (tiers 9 to 15), built from the approved drawings. See BRIEF_spear_3d.md.

Drawings: concepts/designs_c2_b.py (t09, t11 to t15) and concepts/designs_c1.py (t10); sheet concepts/out/ladder_09-16.png.
The drawing's coordinates are used as they are (x across, the drawing's y is z here, blade tip at z = 0).
Changes the rules forced (the smallest ones):
- t10 Bumble Dipper: the big wings tilt 4 degrees lower and start 0.08 lower, so their tips stay under the hand's stretch
- t14 Stag Antler: the antlers' C lies on its side, wide instead of tall (0.75 tall instead of 1.7, two tines a side
  instead of four): nothing but the pole may reach further than 0.3 from the axis between z 3.3 and 4.2
- t13, t14, t15: the drawings' floating leaves and flame tufts are left out (floating pieces only from Legendary up)
- for the triangle budgets: t11's ruff has four feathers, not six; t14's leaf has three teeth a side, not about eight,
  and one moss lump less
Fix round 1 (reviews): t09 thick short hat cord, blue glow lens, lighter walnut pole, bigger compass; t14 gold blade
with light veins, thick round C antlers (fix round 2: one wide sideways C a side); t15 middle mane tufts behind the pole so the collar and strap show, no cheek
strips (the muzzle's whisker dots stay out: marks under 0.15 across do not show).
Symmetric face panels are one plate through the flat blade (through()), so they read the same from behind at half
the triangles of a decal on each face.
"""
import math

import long_parts as P
import shovel_kit as K
from designs_spear import PR, new, ring, lathe, leaf, sprig, resample, strap, wrap, zigzag, clip_convex, poly_area, star, loop, ribbon, bolt, tongue
from mathutils import Vector
from shovel_kit import curve2, move, rot, scaled


# ------------------------------------------------------------------------------------------------- helpers (group B)


def ell(cx, cz, rx, rz, tilt=0.0, n=10):
    """An ellipse round (cx, cz), turned `tilt` degrees counter-clockwise (the drawings' ell)."""
    t = math.radians(tilt)
    out = []
    for k in range(n):
        a = 2 * math.pi * k / n
        x, z = rx * math.cos(a), rz * math.sin(a)
        out.append((cx + x * math.cos(t) - z * math.sin(t), cz + x * math.sin(t) + z * math.cos(t)))
    return out


def flip(pts):
    """An outline mirrored across the centre line: a detail on the back, so it reads the same seen from behind."""
    return [(-x, z) for x, z in reversed(pts)]


def local(base, ang, pts):
    """Points given along a direction (u forward, v to its left) from base, at `ang` degrees (the drawings' local)."""
    a = math.radians(ang)
    ux, uz = math.cos(a), math.sin(a)
    return [(base[0] + ux * u - uz * v, base[1] + uz * u + ux * v) for u, v in pts]


def turn(pts, ang, c):
    """Points turned `ang` degrees counter-clockwise round c."""
    a = math.radians(ang)
    return [(c[0] + (x - c[0]) * math.cos(a) - (z - c[1]) * math.sin(a), c[1] + (x - c[0]) * math.sin(a) + (z - c[1]) * math.cos(a)) for x, z in pts]


def lathe_at(s, x, y, profile, col, n=8, cls="Body"):
    """lathe() round a vertical axis through (x, y)."""
    s.tube([(x, y, z) for z, r in profile], [r for z, r in profile], col, cls, n=n)


def raised(surface, d):
    """The top of a panel lying d proud of a blade's faces (front and back), for details that sit on the panel."""
    def at(x, z):
        return surface(x, z) - d
    at.back = lambda x, z: surface.back(x, z) + d
    at.faces = surface.faces
    return at


def strap_g(s, surface, z_top, z_bot, w_top, w_bot, col, rivet=None, on=None, sink=0.03, proud=0.045):
    """designs_spear.strap(), with the rivet optional, returning the front and back strap (a gem can sit on them)."""
    out = tongue(z_top, z_bot, w_top, w_bot)
    zr = z_bot + w_bot * 0.6
    made = []
    with P.details(s):
        for back in (False, True):
            st = s.decal(out, col, surface, proud=proud, sink=sink, bevel=0.0, back=back, name="strap", on=on)
            if rivet:
                s.stud(surface, 0, zr, (w_bot * 0.3, 0.035, w_bot * 0.3), rivet, u=6, v=3, lift=proud, back=back, name="rivet", on=st)
            made.append(st)
    return made


def inner_of(out, d):
    """The outline moved inward by d, for panels that must stay on a blade's flat face (a sharp tip collapses the
    kit's safe inset: then the plain mitred inset, without the points that bunch up at the tip)."""
    pts = K.decollinear(K.dedupe(out))
    got = K.safe_inset(pts, d)
    if got:
        return got
    got = K.dedupe(K.inset(pts, d), eps=0.03)
    assert K.simple(got), "inner_of: the inset crosses itself"
    return got


def inside(p, poly):
    x, z = p
    c = False
    for i in range(len(poly)):
        (x1, z1), (x2, z2) = poly[i], poly[(i + 1) % len(poly)]
        if (z1 > z) != (z2 > z) and x < x1 + (z - z1) * (x2 - x1) / (z2 - z1):
            c = not c
    return c


def through(s, face, outline, col, proud, cls="Body"):
    """A panel that shows on both faces of a flat blade at once: one plate through the blade, standing `proud` out of
    each face. Half the triangles of a decal on each face, for details that read the same from the front and from
    behind (a symmetric face, stripes). Only on flat blades; inside the blade its sides are hidden."""
    y0, y1 = face(0.0, 1.0), face.back(0.0, 1.0)
    with P.details(s):
        return P.Faces(s.plate(outline, (y1 - y0) + 2 * proud, col, cls=cls, bevel=0.0, y=(y0 + y1) / 2))


def flame(base, ang, L, W, flick=1):
    """The drawings' flame tuft (designs_c2_b.flame_pts): seven points, a hooked tip."""
    return local(base, ang, [(0, -0.45 * W), (0.35 * L, -0.56 * W), (0.7 * L, -0.26 * W), (L, flick * 0.42 * W), (0.72 * L, 0.3 * W),
                             (0.4 * L, 0.54 * W), (0, 0.45 * W)])


def core(base, ang, L, W, flick=1):
    """A flame tuft's light core: five points, enough for a small inner flame."""
    return local(base, ang, [(0, -0.4 * W), (0.55 * L, -0.45 * W), (L, flick * 0.35 * W), (0.5 * L, 0.5 * W), (0, 0.4 * W)])


def blade_leaf(s, x, z, ang, L, W, col, t=0.07, y=0.0):
    """sprig() with a six-point leaf: a third of its triangles less, and at the shovel's size it still reads as a leaf."""
    pts = [(0, L), (W * 0.45, L * 0.55), (W * 0.3, L * 0.15), (0, 0), (-W * 0.3, L * 0.15), (-W * 0.45, L * 0.55)]
    s.plate(pts, t, col, bevel=0.0, y=y, mat=move(x, 0, z) @ rot("Y", 90 - ang))


# ------------------------------------------------------------------------------------------------------------ Rare


def t09():
    s = new(9, "FieldSpade", "Field Spade", "Rare", "#1E2633", 2.25, 15000)
    steell, steeld, dark, brass, brassd, leather, leatherd, polec, cream, red, cyan, lens = (
        "#D3DCE6", "#8796AA", "#3A3F4A", "#D9A441", "#B07E2A", "#8B5A32", "#5E3A20", "#6A4428", "#E9DDB0", "#E24B3B", "#7FF4FF", "#5FB4FF")
    # the plate: a trench spade (square, then straight to a sharp point) in brass trim, a steel face folded down the
    # middle (light left half, dark right half), ruler ticks, four rivets along the top
    half = [(0, 2.3), (0.76, 2.3), (0.81, 2.27), (0.82, 2.21), (0.82, 1.23), (0.79, 1.14), (0, 0)]
    face = s.blade(P.outline_of(half), 0.24, brass, bevel=0.06, centre=(0, 1.25))
    over = raised(face, 0.03)
    inner = scaled(half, 0.86, about=(0, 1.25))
    rt = [(0.012, inner[0][1])] + inner[1:-1] + [(0.012, 0.19)]
    lt = flip(rt)
    with P.details(s):
        for back in (False, True):
            lit, shade = (rt, lt) if back else (lt, rt)  # seen from behind the light half is on the left as well
            sl = s.decal(lit, steell, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="light steel")
            s.decal(shade, steeld, face, proud=0.03, sink=0.02, bevel=0.0, back=back, name="dark steel")
            for k, z in enumerate((1.98, 1.78, 1.58, 1.38, 1.18)):
                L = 0.2 if k % 2 == 0 else 0.15
                tick = [(-0.67, z - 0.026), (-0.67 + L, z - 0.026), (-0.67 + L, z + 0.026), (-0.67, z + 0.026)]
                s.decal(flip(tick) if back else tick, dark, over, proud=0.02, sink=0.015, bevel=0.0, back=back, name="tick", on=sl)
            for x in (-0.55, -0.28, 0.28, 0.55):
                s.stud(face, x, 2.228, (0.07, 0.03, 0.07), cream, u=6, v=3, back=back, name="rivet")
            s.rib(over, [(0, 2.1), (0, 0.27)], 0.035, steell, n=4, back=back, name="fold ridge")
    strap_g(s, over, 2.27, 1.55, 0.3, 0.17, brass, rivet=cream, on=face, sink=0.06)
    lathe(s, [(2.14, 0.15), (2.28, 0.25), (2.42, 0.26), (2.48, 0.21)], brassd)
    # the collar: a brass compass, the dial on both faces, the needle's tip glowing cyan
    cz = 2.68
    s.tube([(0, -0.24, cz), (0, 0.24, cz)], 0.31, brass, n=12)
    with P.details(s):
        for sd in (-1, 1):
            s.tube([(0, sd * 0.225, cz), (0, sd * 0.255, cz)], 0.24, cream, n=12)
            a = -28 if sd < 0 else 28  # seen from behind, the same needle
            north = turn([(0, cz + 0.21), (0.06, cz), (-0.06, cz)], a, (0, cz))
            south = turn([(0, cz - 0.19), (0.06, cz), (-0.06, cz)], a, (0, cz))
            s.plate(north, 0.03, red, bevel=0.0, y=sd * 0.265)
            s.plate(south, 0.03, dark, bevel=0.0, y=sd * 0.262)
            s.ball((north[0][0], sd * 0.27, north[0][1]), (0.075, 0.03, 0.075), cyan, cls="Glow", u=6, v=3)
            s.ball((0, sd * 0.28, cz), (0.05, 0.025, 0.05), brass, u=6, v=3)
    # the pole: dark leather with brass bands, a leather strap with a buckle, the leather grip
    P.shaft(s, 2.3, 6.62, polec, r=PR)
    for z in (3.0, 4.5, 5.72, 6.46):
        ring(s, z, 0.15, brass)
    with P.details(s):
        wrap(s, 3.15, 4.35, [leather, leather, leatherd, leatherd], 2.0, ridge=(1,), per_turn=6)
    ring(s, 5.08, 0.24, leather, r=PR + 0.04)
    s.plate([(-0.1, 4.97), (0.1, 4.97), (0.1, 5.19), (-0.1, 5.19)], 0.04, brass, bevel=0.0, y=-0.25)
    with P.details(s):
        s.plate([(-0.05, 5.02), (0.05, 5.02), (0.05, 5.14), (-0.05, 5.14)], 0.02, leatherd, bevel=0.0, y=-0.275)
    # a safari helmet hung by a short thick cord from the band under the grip, on the right, its brim against the
    # compass
    s.tube([(0.2, 0.0, 3.0), (0.42, 0.0, 2.99), (0.57, 0.0, 2.91)], 0.085, leatherd, n=6)
    lathe_at(s, 0.6, 0.0, [(2.52, 0.34), (2.57, 0.3)], cream)  # the brim
    lathe_at(s, 0.6, 0.0, [(2.55, 0.215), (2.72, 0.21), (2.83, 0.15), (2.89, 0.0)], cream)  # the dome
    with P.details(s):
        lathe_at(s, 0.6, 0.0, [(2.605, 0.222), (2.675, 0.222)], leatherd)  # the hat band
    # the end: a brass spyglass cap with its glowing blue lens
    lathe(s, [(6.55, 0.22), (6.74, 0.22)], brass)
    lathe(s, [(6.72, 0.19), (6.92, 0.19)], leather)
    lathe(s, [(6.9, 0.26), (7.08, 0.26)], brass)
    s.ball((0, 0, 7.08), (0.19, 0.19, 0.09), lens, cls="GlowB", u=8, v=4)
    return s


def t10():
    s = new(10, "BumbleDipper", "Bumble Dipper", "Rare", "#1E1A10", 2.5, 33000)
    yellow, black, wing, vein, honey, amber, brass = "#FFD21F", "#2B2B33", "#DDF2FF", "#9CC8E6", "#F5A623", "#FFB300", "#D9A441"
    # the plate: the bee's striped body, straight shoulders, the black stinger is the point
    half = [(0, 2.25), (0.6, 2.25), (0.68, 2.22), (0.73, 2.13)] + curve2([(0.73, 2.13), (0.76, 1.8), (0.64, 1.05), (0.34, 0.42), (0.08, 0.1), (0, 0)], 2)[1:]
    out = P.outline_of(half)
    face = s.blade(out, 0.26, yellow, bevel=0.06, centre=(0, 1.15))
    inner = inner_of(out, 0.04)
    for a, b in ((1.48, 1.74), (0.95, 1.2), (-1.0, 0.46)):  # the black stripes, front and back
        piece = clip_convex([(-1.2, a), (1.2, a), (1.2, b), (-1.2, b)], inner)
        if len(piece) >= 3 and poly_area(piece) > 0.01:
            through(s, face, piece, black, 0.03)
    sts = strap_g(s, face, 2.2, 1.8, 0.3, 0.2, brass)
    hexa = [(0.14 * math.cos(math.radians(30 + 60 * k)), 1.95 + 0.14 * math.sin(math.radians(30 + 60 * k))) for k in range(6)]
    with P.details(s):
        for back, st in zip((False, True), sts):  # the glowing honey core at the strap's end
            s.decal(hexa, amber, raised(face, 0.045), proud=0.04, sink=0.05, bevel=0.0, cls="Glow", back=back, name="honey core", on=st)
    # the collar: the bee's fuzzy yellow thorax (a ball in a spiky ruff) with its black smile; glass wings behind
    s.ball((0, 0, 2.6), 0.3, yellow, u=8, v=6)
    s.plate(star((0, 2.6), 0.37, 0.3, n=14), 0.24, yellow, bevel=0.0)
    with P.details(s):
        smile = []
        for x, z in [(-0.24, 2.47), (-0.13, 2.4), (0, 2.37), (0.13, 2.4), (0.24, 2.47)]:
            smile.append((x, -math.sqrt(max(0.0, 0.3 ** 2 - x * x - (z - 2.6) ** 2)) - 0.012, z))
        s.tube(smile, [0.02, 0.045, 0.055, 0.045, 0.02], black, n=4)
    for sd in (-1, 1):
        for (ang, L, W, z, y, k) in ((158, 0.9, 0.42, 2.38, 0.04, 1), (140, 1.3, 0.56, 2.42, -0.04, 2)):
            a = ang if sd < 0 else 180 - ang
            mat = move(0.15 * sd, 0, z) @ rot("Y", 90 - a)
            s.plate(leaf(L, W, k=k), 0.06, wing, bevel=0.0, y=y, mat=mat)
            with P.details(s):
                for side in (-1, 1):
                    s.plate(ribbon([(0, 0.1 * L), (0, 0.8 * L)], 0.045), 0.02, vein, bevel=0.0, y=y + side * 0.035, mat=mat)
    # the pole: honey, black bands, the black-and-yellow grip
    P.shaft(s, 2.4, 6.62, honey, r=PR)
    with P.details(s):
        wrap(s, 3.15, 4.35, [black, black, yellow, yellow], 2.14, ridge=(1,), per_turn=6)
    for z in (4.62, 5.4, 6.2):
        ring(s, z, 0.15, black)
    # the end: a honey dipper with a drip running down the pole
    lathe(s, [(6.56, 0.19), (6.6, 0.23), (6.71, 0.23), (6.74, 0.27), (6.84, 0.27), (6.86, 0.23), (6.88, 0.27), (6.98, 0.27),
              (7.01, 0.22), (7.08, 0.2), (7.2, 0.0)], honey)
    s.tube([(0.2, -0.07, 6.76), (0.25, -0.08, 6.6), (0.245, -0.07, 6.44)], 0.04, amber, n=5)
    s.ball((0.245, -0.07, 6.38), 0.075, amber, u=6, v=4)
    return s


def scallop(xs, w, yb):
    """The lower edge of a row of rounded feather tips (the drawing's rows): where neighbours overlap, the lower one shows."""
    p = math.log(0.05 / (0.6 * w)) / math.log(0.48)

    def b(x0, x):
        return yb + 0.04 * abs(x0) + 0.6 * w * (abs(x - x0) / (w / 2)) ** p

    keys = set()
    for x0 in xs:
        for f in (-0.24, 0.0, 0.24):
            keys.add(round(x0 + f * w, 4))
    xs_s = sorted(xs)
    for x0, x1 in zip(xs_s, xs_s[1:]):  # the cusp between two neighbours
        lo, hi = x0, x1
        for _ in range(40):
            m = (lo + hi) / 2
            if b(x0, m) < b(x1, m):
                lo = m
            else:
                hi = m
        keys.add(round(lo, 4))
    pts = []
    for x in sorted(keys):
        near = [x0 for x0 in xs if abs(x - x0) <= w / 2 + 1e-9]
        if near:
            pts.append((x, min(b(x0, x) for x0 in near)))
    return pts


def feather_row(inner, xs, w, yb, z_top=None):
    """One row of feathers: the blade's inner outline from the top (or from z_top, where the row above covers it)
    down to the row, closed by its scalloped edge. The blade is symmetric: the left side is the right one mirrored."""
    zc = yb + 0.04 * max(abs(x) for x in xs)
    right = [p for p in inner if p[0] > 0.001 and p[1] >= zc]
    if z_top is not None:
        k = next(i for i, p in enumerate(right) if p[1] < z_top)
        a, b = right[k - 1], right[k]
        f = (z_top - a[1]) / (b[1] - a[1])
        right = [(a[0] + (b[0] - a[0]) * f, z_top)] + right[k:]
    edge = [p for p in reversed(scallop(xs, w, yb)) if abs(p[0]) < right[-1][0] - 0.015 and inside(p, inner)]
    return right + edge + flip(right)


def t11():
    s = new(11, "Flamingo", "Flamingo", "Rare", "#3A1022", 2.75, 72000)
    pink, pinkd, pinkm, pinkl, black, grey, white, eye, hib, cream = (
        "#FF7FB0", "#E0508A", "#F06A9E", "#FFB3D1", "#2B2B33", "#6A6A7A", "#FFF4EA", "#FFE45C", "#FF4F7B", "#F2D7A0")
    # the plate: three rows of rounded pink feathers (each row's outer feather a bump in the side), the point a black
    # feather tip folded like #9 (lighter left half)
    half = [(0, 2.3), (0.8, 2.3), (0.9, 2.24), (0.93, 2.06), (0.91, 1.82), (0.86, 1.66), (0.86, 1.46), (0.8, 1.24), (0.7, 1.1),
            (0.64, 0.97), (0.55, 0.86), (0.42, 0.8), (0.12, 0.17), (0, 0)]
    out = P.outline_of(half)
    face = s.blade(out, 0.24, black, bevel=0.05, centre=(0, 1.25))
    inner = inner_of(out, 0.045)
    # lowest row first, each one standing further out: the row above lies over it. A lower row only needs to reach up
    # to where the row above covers it.
    through(s, face, feather_row(inner, [-0.42, 0.0, 0.42], 0.47, 0.8, z_top=1.42), pinkd, 0.03)
    through(s, face, feather_row(inner, [-0.57, -0.19, 0.19, 0.57], 0.4, 1.1, z_top=1.97), pinkm, 0.05)
    through(s, face, feather_row(inner, [-0.76, -0.38, 0.0, 0.38, 0.76], 0.4, 1.66), pink, 0.07)
    tip = clip_convex(inner, [(-1.2, -1.0), (-0.012, -1.0), (-0.012, 1.1), (-1.2, 1.1)])
    with P.details(s):
        for back in (False, True):
            s.decal(flip(tip) if back else tip, grey, face, proud=0.015, sink=0.015, bevel=0.0, back=back, name="tip light half")
    strap_g(s, raised(face, 0.07), 2.25, 1.8, 0.28, 0.16, cream, rivet=white, on=face, sink=0.105)
    # the collar: a pink feather ruff, and the flamingo's neck rising in an S to the right, head looking down
    lathe(s, [(2.16, 0.15), (2.3, 0.26), (2.49, 0.24)], pinkd)
    for k, (ang, L) in enumerate(((162, 0.46), (124, 0.38), (56, 0.38), (18, 0.46))):
        a = math.radians(ang)
        blade_leaf(s, 0.1 * math.cos(a), 2.38 + 0.1 * math.sin(a), ang, L + 0.08, 0.2, pinkl if k % 2 else pink, y=-0.07 if k % 2 else 0.07)
    neck = resample([(x, 0.0, z) for x, z in [(0.1, 2.42), (0.44, 2.42), (0.7, 2.52), (0.76, 2.68), (0.64, 2.8), (0.62, 2.93), (0.76, 2.98)]], 7)
    s.tube(neck, 0.08, pink, n=5)
    s.ball((0.84, 0.0, 2.95), (0.17, 0.13, 0.13), pink, u=6, v=5, mat=rot("Y", 10))
    s.tube([(0.93, 0, 3.0), (0.99, 0, 2.92), (1.02, 0, 2.8)], [0.065, 0.06, 0.05], white, n=5)
    s.tube([(1.019, 0, 2.82), (1.0, 0, 2.68), (0.94, 0, 2.6)], [0.046, 0.035, 0.0], black, n=5)
    s.ball((0.86, 0.0, 3.0), (0.075, 0.15, 0.075), eye, cls="Glow", u=6, v=4)  # an eye on each side of the head
    # the pole: white with pink candy stripes, pink bands, the pink grip
    P.shaft(s, 2.3, 6.62, white, r=PR)
    with P.details(s):
        wrap(s, 2.48, 2.99, [pink, white], 0.32, widths=[1, 2])
        wrap(s, 3.15, 4.35, [pinkl, pinkl, pinkd, pinkd], 1.9, ridge=(1,), per_turn=6)
        wrap(s, 4.52, 6.44, [pink, white], 1.2, widths=[1, 2], per_turn=6)
    for z in (3.07, 4.435, 6.52):
        ring(s, z, 0.15, pinkd)
    # the end: a hibiscus facing front, its stamen up
    lathe(s, [(6.56, 0.16), (6.9, 0.07)], pinkd, n=6)
    flower = []
    for k in range(5):  # five round petals as one plate: one outline round the whole flower
        th = 90 + 72 * k
        flower += [(r * math.cos(math.radians(th + d)), 6.92 + r * math.sin(math.radians(th + d))) for r, d in ((0.26, -22), (0.29, 0), (0.26, 22), (0.13, 36))]
    s.plate(flower, 0.08, hib, bevel=0.0)
    s.ball((0, 0, 6.92), (0.085, 0.095, 0.085), pinkd, u=6, v=4)
    s.tube([(0, -0.07, 6.94), (0.02, -0.09, 7.06), (0.06, -0.08, 7.16)], 0.035, eye, n=4)
    s.ball((0.065, -0.08, 7.19), 0.06, eye, u=5, v=3)
    return s


def t12():
    s = new(12, "SharkBite", "Shark Bite", "Rare", "#101B30", 3, 160000)
    blue, white, black, steel, red, navy, rope, roped, cyan, throat, anchor = (
        "#5C8DBE", "#F2F5F7", "#1B2430", "#D3DCE6", "#E24B3B", "#22345E", "#E3CFA2", "#A8834F", "#8FF6FF", "#4A1424", "#9AA9BA")
    # the dorsal fin rises behind the pole, on the right
    fin = curve2([(-0.08, 2.22), (0.24, 2.5), (0.48, 2.84), (0.68, 3.06)], 2) + curve2([(0.68, 3.06), (0.6, 2.82), (0.56, 2.56), (0.56, 2.22)], 2)[1:-1]
    s.plate(fin + [(0.56, 2.22)], 0.12, blue, bevel=0.03, y=0.1)
    # the plate: a shark's head, head on: straight shoulders, widest at the jaw, one snout point; a white belly with
    # the grinning mouth and its teeth, cyan glints in the eyes, gills
    half = [(0, 2.3), (0.56, 2.3), (0.63, 2.26)] + curve2([(0.63, 2.26), (0.78, 1.98), (0.93, 1.5), (0.92, 1.06), (0.62, 0.7), (0.26, 0.3), (0, 0)], 2)[1:]
    out = P.outline_of(half)
    face = s.blade(out, 0.26, blue, bevel=0.06, centre=(0, 1.2))
    inner = inner_of(out, 0.045)
    belly = clip_convex([(x / 5, 1.55 - 0.16 * (x / 5) ** 2) for x in range(5, -6, -1)] + [(-1.2, -0.5), (1.2, -0.5)], inner)
    mw = 0.58

    def up(x):
        return 0.84 + 0.24 * (abs(x) / mw) ** 2

    def lo(x):
        return 0.56 + 0.52 * (abs(x) / mw) ** 1.5

    mx = [mw * i / 3 for i in range(-3, 4)]
    mouth = [(x, up(x)) for x in mx] + [(x, lo(x)) for x in reversed(mx[1:-1])]
    teeth = []
    for (x, w, l) in [(0, .12, .15), (.15, .12, .14), (.3, .11, .12), (.43, .1, .09)]:
        for sd in ((1,) if x == 0 else (-1, 1)):
            c = sd * x
            teeth.append([(c - w / 2, up(c - w / 2) + 0.03), (c + w / 2, up(c + w / 2) + 0.03), (c, up(c) - l)])
    for (x, w, l) in [(.075, .11, .1), (.225, .1, .09), (.37, .09, .07)]:
        for sd in (-1, 1):
            c = sd * x
            teeth.append([(c + w / 2, lo(c + w / 2) - 0.03), (c - w / 2, lo(c - w / 2) - 0.03), (c, lo(c) + l)])
    # the face reads the same from behind: each panel is one plate through the blade, standing out of both faces
    through(s, face, belly, white, 0.03)
    through(s, face, mouth, throat, 0.05)
    for t in teeth:
        through(s, face, t, white, 0.07)
    for sd in (-1, 1):
        ey = through(s, face, ell(sd * 0.42, 1.68, 0.11, 0.12, 0, 8), black, 0.05)
        with P.details(s):
            for back in (False, True):
                s.stud(raised(face, 0.05), sd * 0.42 + (0.03 if back else -0.03), 1.715, (0.065, 0.03, 0.065), cyan, cls="Glow", u=6, v=3,
                       back=back, name="glint", on=ey)
        for k in range(3):
            gx = sd * (0.6 + 0.07 * k)
            through(s, face, ribbon([(gx, 1.8 - 0.04 * k), (gx + sd * 0.03, 1.66 - 0.04 * k), (gx, 1.52 - 0.04 * k)], 0.045), navy, 0.02)
    strap_g(s, face, 2.24, 1.9, 0.28, 0.16, steel, rivet=white)
    # the collar: a rope ring on the plate's top
    wrap(s, 2.2, 2.5, [rope, roped], 0.6, widths=[2, 1], lift=0.05, depth=0.0)
    # the pole: navy with a white rope spiral, red bands, the rope grip
    P.shaft(s, 2.3, 6.62, navy, r=PR)
    with P.details(s):
        wrap(s, 2.52, 2.98, [white, navy], 0.32, widths=[1, 2.6])
        wrap(s, 3.15, 4.35, [rope, rope, roped, roped], 2.6, ridge=(1,), per_turn=6)
        wrap(s, 4.56, 6.4, [white, navy], 1.28, widths=[1, 2.6], per_turn=6)
    for z in (3.07, 4.47, 6.48):
        ring(s, z, 0.15, red)
    # the end: a small anchor
    lathe(s, [(6.55, 0.055), (7.17, 0.055)], anchor, n=6)
    s.tube(resample([(-0.27, 0, 6.9), (-0.2, 0, 6.71), (0, 0, 6.63), (0.2, 0, 6.71), (0.27, 0, 6.9)], 5), 0.045, anchor, n=4)
    for sd in (-1, 1):
        s.plate([(sd * 0.27, 7.0), (sd * 0.2, 6.84), (sd * 0.36, 6.86)], 0.08, anchor, bevel=0.0)
        s.ball((sd * 0.2, 0, 7.07), 0.055, steel, u=5, v=3)
    s.tube([(-0.19, 0, 7.07), (0.19, 0, 7.07)], 0.04, anchor, n=6)
    s.ring((0, 0, 7.24), 0.07, 0.025, anchor, axis="Y", n=4, m=6)
    return s


# ------------------------------------------------------------------------------------------------------------ Epic


def t13():
    s = new(13, "PandaBamboo", "Panda Bamboo", "Epic", "#1A1A1E", 3.4, 350000)
    white, black, pink, bamboo, bambood, leafc, glow, shoot, eard = (
        "#FAFAF5", "#2A2A30", "#FF9DB5", "#7CC242", "#5DA22E", "#4FA83A", "#B8FF7A", "#B9E06A", "#4A4A55")
    # the ears on the shoulder corners, behind the plate (bumps in the outline)
    for sd in (-1, 1):
        s.ball((sd * 0.74, 0.05, 2.33), (0.28, 0.28, 0.12), black, u=10, v=4, mat=rot("X", 90))
        with P.details(s):
            s.ball((sd * 0.74, -0.06, 2.38), (0.13, 0.13, 0.03), eard, u=8, v=3, mat=rot("X", 90))
    # the plate in two layers: a bamboo-green back plate and the white panda face. The face reads the same from
    # behind: each panel is one plate through the blade, standing out of both faces
    half = [(0, 2.27), (0.68, 2.27), (0.76, 2.22)] + curve2([(0.76, 2.22), (0.9, 2.02), (0.95, 1.46), (0.82, 0.86), (0.42, 0.44), (0.13, 0.15), (0, 0)], 2)[1:]
    face = s.blade(P.outline_of(half), 0.26, bamboo, bevel=0.06, centre=(0, 1.25))
    through(s, face, P.outline_of(scaled(half, 0.86, about=(0, 1.3))), white, 0.03)
    for sd in (-1, 1):
        through(s, face, ell(sd * 0.36, 1.38, 0.17, 0.25, 35 * sd, 12), black, 0.05)
        ew = through(s, face, ell(sd * 0.34, 1.44, 0.095, 0.095, 0, 10), white, 0.07)
        with P.details(s):
            for back in (False, True):
                s.stud(face, sd * 0.34, 1.44, (0.06, 0.025, 0.06), glow, cls="Glow", u=6, v=3, lift=0.07, back=back, name="eye glint", on=ew)
        through(s, face, ell(sd * 0.6, 0.98, 0.13, 0.075, 0, 8), pink, 0.05)
    through(s, face, [(-0.14, 0.86), (0, 0.9), (0.14, 0.86), (0.04, 0.72), (0, 0.7), (-0.04, 0.72)], black, 0.05)
    through(s, face, ribbon([(-0.13, 0.6), (-0.06, 0.55), (0, 0.6), (0.06, 0.55), (0.13, 0.6)], 0.04), black, 0.05)
    through(s, face, ribbon([(0, 0.72), (0, 0.6)], 0.04), black, 0.06)
    strap_g(s, face, 2.24, 1.92, 0.26, 0.15, bambood, rivet=shoot, sink=0.04)
    # the collar: a green ring and a fan of bamboo leaves
    lathe(s, [(2.14, 0.15), (2.27, 0.26), (2.5, 0.25)], bambood)
    for (x, ang, L, y) in ((-0.12, 150, 0.72, 0.08), (-0.2, 125, 0.6, -0.08), (0.2, 55, 0.6, -0.08), (0.12, 30, 0.72, 0.08)):
        blade_leaf(s, x, 2.42, ang, L, 0.22, leafc, y=y)
    # the pole: bamboo with joints and a twig, the black-and-white grip
    P.shaft(s, 2.3, 6.55, bamboo, r=PR)
    for z in (2.66, 3.05, 4.47, 5.15, 5.85):
        ring(s, z, 0.15, bambood, r=PR + 0.035)
    with P.details(s):
        wrap(s, 3.15, 4.35, [black, black, white, white], 2.14, ridge=(1,), per_turn=6)
    s.tube([(0.15, 0, 5.42), (0.36, 0, 5.56), (0.5, 0, 5.78)], 0.035, bambood, n=4)
    blade_leaf(s, 0.5, 5.78, 52, 0.34, 0.12, leafc)
    blade_leaf(s, 0.5, 5.78, 8, 0.3, 0.11, leafc)
    # the end: a bamboo shoot with two leaves
    lathe(s, [(6.5, 0.2), (6.7, 0.19), (6.92, 0.14), (7.12, 0.07), (7.28, 0.0)], shoot)
    blade_leaf(s, 0.08, 6.86, 22, 0.38, 0.13, leafc)
    blade_leaf(s, -0.07, 6.98, 152, 0.34, 0.12, leafc)
    return s


def t14():
    s = new(14, "StagAntler", "Stag Antler", "Epic", "#22150D", 3.8, 770000)
    gold, goldd, goldl, bone, wood, moss, leafc, amber, leather = (
        "#FFC83D", "#E0A21F", "#FFE38A", "#EFE2C2", "#5C3920", "#4E9A3A", "#5DB23A", "#FFB43A", "#8B5A32")
    # the plate: a gold leaf (#15's gold), straight shoulders and square corners, a serrated margin, a long point; an
    # inner leaf with light veins
    side = [(0.86, 2.3), (0.9, 2.0), (0.92, 1.66), (0.85, 1.2), (0.6, 0.78), (0.3, 0.48), (0.12, 0.24), (0, 0)]
    curve = [tuple(p) for p in K.smooth(side, 12)]
    acc = [0.0]
    for a, b in zip(curve, curve[1:]):
        acc.append(acc[-1] + math.dist(a, b))
    L = acc[-1]

    def at(sv):
        for i in range(1, len(acc)):
            if acc[i] >= sv:
                t = (sv - acc[i - 1]) / max(acc[i] - acc[i - 1], 1e-9)
                p = (curve[i - 1][0] + (curve[i][0] - curve[i - 1][0]) * t, curve[i - 1][1] + (curve[i][1] - curve[i - 1][1]) * t)
                dx, dz = curve[i][0] - curve[i - 1][0], curve[i][1] - curve[i - 1][1]
                n = math.hypot(dx, dz) or 1
                return p, (-dz / n, dx / n)
        return curve[-1], (0, 0)

    s0, s1, nt = 0.16, L - 0.45, 3
    step = (s1 - s0) / nt
    half = [(0, 2.3), (0.86, 2.3), at(0.08)[0]]
    for t in range(nt):
        pa = at(s0 + t * step)[0]
        pp, nn = at(s0 + (t + 0.72) * step)
        half += [pa, (pp[0] + nn[0] * 0.05, pp[1] + nn[1] * 0.05)]
    half += [at(s1)[0], at(s1 + (L - s1) * 0.5)[0], (0, 0)]
    face = s.blade(P.outline_of(half), 0.24, goldd, bevel=0.05, centre=(0, 1.3))
    inner = P.outline_of(scaled([(0, 2.3), (0.86, 2.3)] + curve2([(0.86, 2.3), (0.91, 1.8), (0.8, 1.1), (0.45, 0.6), (0.15, 0.25), (0, 0)], 2)[1:],
                                0.82, about=(0, 1.38)))
    top = raised(face, 0.03)
    # the inner leaf reads the same from behind: one plate through the blade, standing out of both faces
    through(s, face, inner, gold, 0.03)
    through(s, face, ribbon([(0, 2.08), (0, 0.44)], 0.06), goldl, 0.05)
    for (yv, xe, ye) in [(1.85, 0.62, 2.08), (1.5, 0.66, 1.78), (1.15, 0.54, 1.42), (0.82, 0.36, 1.06)]:
        through(s, face, ribbon([(-xe, ye), (0, yv), (xe, ye)], 0.045), goldl, 0.042)
    strap_g(s, top, 2.25, 1.98, 0.26, 0.15, goldd, rivet=bone, on=face, sink=0.06)
    # the collar: a clump of green moss on the plate's top, its lumps standing over the antlers' roots
    lathe(s, [(2.14, 0.15), (2.4, 0.3), (2.62, 0.17)], moss)
    for sd in (-1, 1):
        s.ball((sd * 0.21, 0.0, 2.58), 0.125, moss, u=6, v=4)
    # the antlers: bone, the drawing's C turned on its side to stay under the hand's stretch (nothing but the pole may
    # stand further than 0.3 from the axis between z 3.3 and 4.2, so every part stops at 3.2): one thick round beam a
    # side leaves the moss sideways, runs 0.7 past the plate's edge and curls up and back inward round a circle (r 0.3,
    # 30 degrees a step); two short tines rise inside the curve; round glowing amber tips
    cx, cz, R = 1.3, 2.86, 0.3
    curl = [(cx + R * math.cos(math.radians(a)), cz + R * math.sin(math.radians(a))) for a in (-90, -60, -30, 0, 30, 60)]
    beam = [(0.12, 2.46), (0.75, 2.52)] + curl
    for sd in (-1, 1):
        s.tube([(sd * x, 0.0, z) for x, z in beam], P.taper(0.11, 0.05, len(beam)), bone, n=8)
        tips = [beam[-1]]
        for (x0, z0), (x1, z1) in (((0.78, 2.52), (0.81, 2.88)), ((1.17, 2.55), (1.19, 2.86))):
            s.tube([(sd * x0, 0.0, z0), (sd * x1, 0.0, z1)], [0.058, 0.04], bone, n=6)
            tips.append((x1, z1))
        for x, z in tips:
            s.ball((sd * x, 0.0, z), 0.065, amber, cls="Glow", u=6, v=4)
    # the pole: dark wood, gold bands, a green vine winding up, the leather-and-green grip
    P.shaft(s, 2.3, 6.6, wood, r=PR)
    for z in (3.04, 4.47, 5.5, 6.48):
        ring(s, z, 0.15, gold)
    with P.details(s):
        wrap(s, 3.15, 4.35, [leafc, leafc, leather, leather], 1.6, ridge=(1,), per_turn=6)
        vine = P.helix(4.58, 6.38, 2.0, PR + 0.015, start=-90.0, steps=16)
        s.tube(vine, 0.035, moss, n=3)
        for k in range(4):
            z = 4.58 + (6.38 - 4.58) * (k + 0.5) / 4
            sd = 1 if k % 2 == 0 else -1
            blade_leaf(s, sd * 0.2, z, 25 if sd > 0 else 155, 0.24, 0.11, leafc)
    # the end: an acorn with a gold cap
    lathe(s, [(6.54, 0.1), (6.74, 0.21), (6.94, 0.18)], leather)
    lathe(s, [(6.9, 0.2), (6.96, 0.25), (7.15, 0.0)], goldd)
    s.tube([(0, 0, 7.12), (0.05, 0, 7.28)], 0.04, wood, n=4)
    return s


def t15():
    s = new(15, "LionsMane", "Lion's Mane", "Epic", "#2A1608", 4.2, 1700000)
    gold, goldd, mane, maned, ruby, nose, muzzle, eyec, red, flamey, brow = (
        "#FFC83D", "#E0A21F", "#F08A24", "#C4551A", "#E53950", "#5A2E1A", "#FFE6B0", "#FFB347", "#D8362F", "#FFD35A", "#A87A26")
    # the mane, back row: flame tufts fanning up behind the pole (dark orange), with light cores seen from behind
    rc = (0, 2.2)
    back_row = [(24, 0.85), (44, 0.82), (64, 0.64), (90, 0.62), (116, 0.64), (136, 0.82), (156, 0.85)]
    for i, (a, L) in enumerate(back_row):
        f = 1 if math.cos(math.radians(a)) >= -1e-9 else -1
        base = (rc[0] + 0.08 * math.cos(math.radians(a)), rc[1] + 0.08 * math.sin(math.radians(a)))
        y = 0.07 + 0.012 * i
        s.plate(flame(base, a, L + 0.12, 0.42, f), 0.08, maned, bevel=0.0, y=y)
        with P.details(s):
            cb = (base[0] + math.cos(math.radians(a)) * (L + 0.12) * 0.3, base[1] + math.sin(math.radians(a)) * (L + 0.12) * 0.3)
            s.plate(core(cb, a, (L + 0.12) * 0.5, 0.42 * 0.42, f), 0.02, flamey, bevel=0.0, y=y + 0.045)
    # the plate: the golden lion face, straight shoulders, the chin is the point. The face reads the same from
    # behind: each panel is one plate through the blade, standing out of both faces
    half = [(0, 2.2), (0.76, 2.2), (0.82, 2.16)] + curve2([(0.82, 2.16), (0.84, 1.92), (0.78, 1.34), (0.52, 0.7), (0.19, 0.18), (0, 0)], 2)[1:]
    face = s.blade(P.outline_of(half), 0.26, gold, bevel=0.07, centre=(0, 1.2))
    arc = []
    for k in range(7):
        a = math.radians(-143 + 286 * k / 6)
        arc.append((0.12 + 0.15 * math.cos(a), 0.78 + 0.15 * math.sin(a)))
    for sd in (-1, 1):
        through(s, face, ribbon([(sd * 0.14, 1.66), (sd * 0.3, 1.72), (sd * 0.46, 1.66)], 0.07), brow, 0.03)
        e = [(sd * 0.1, 1.5), (sd * 0.2, 1.585), (sd * 0.32, 1.61), (sd * 0.46, 1.54), (sd * 0.34, 1.455), (sd * 0.2, 1.45)]
        through(s, face, e, eyec, 0.03, cls="Glow")
        through(s, face, ell(sd * 0.29, 1.525, 0.035, 0.08, 0, 6), nose, 0.045)
    through(s, face, [(0, 0.7), (0.1, 0.57), (0, 0.44), (-0.1, 0.57)], muzzle, 0.02)
    through(s, face, arc + flip(arc), muzzle, 0.035)
    through(s, face, [(-0.16, 1.06), (0.16, 1.06), (0.05, 0.9), (0, 0.88), (-0.05, 0.9)], nose, 0.045)
    through(s, face, ribbon([(0, 0.89), (0, 0.74)], 0.04), nose, 0.04)
    strap_g(s, face, 2.17, 1.86, 0.26, 0.15, goldd, rivet=flamey)
    through(s, face, [(0, 1.885), (0.1, 1.76), (0, 1.635), (-0.1, 1.76)], ruby, 0.07, cls="GlowB")  # the ruby on the brow, on the strap's end
    # the mane, front row: bright tufts over the plate's top edge (the corners stay clear), light cores. The two
    # middle ones stand behind the pole, so the gold collar and strap run clear down to the ruby, as drawn
    for i, (a, L) in enumerate([(14, 0.58), (36, 0.62), (58, 0.6), (122, 0.6), (144, 0.62), (166, 0.58)]):
        f = 1 if math.cos(math.radians(a)) >= -1e-9 else -1
        base = (rc[0] + 0.1 * math.cos(math.radians(a)), rc[1] + 0.1 * math.sin(math.radians(a)))
        y = -0.005 if a in (58, 122) else -0.17 - 0.012 * (i % 3)
        s.plate(flame(base, a, L + 0.12, 0.34, f), 0.08, mane, bevel=0.0, y=y)
        with P.details(s):
            cb = (base[0] + math.cos(math.radians(a)) * (L + 0.12) * 0.3, base[1] + math.sin(math.radians(a)) * (L + 0.12) * 0.3)
            s.plate(core(cb, a, (L + 0.12) * 0.5, 0.34 * 0.42, f), 0.02, flamey, bevel=0.0, y=y - 0.045)
    lathe(s, [(2.1, 0.15), (2.2, 0.3), (2.38, 0.3), (2.44, 0.22)], goldd)
    # the pole: gold with a red spiral, gold bands, the red-and-gold grip
    P.shaft(s, 2.3, 6.8, gold, r=PR)
    with P.details(s):
        wrap(s, 2.47, 2.99, [red, gold], 0.32, widths=[1, 3.2])
        wrap(s, 3.15, 4.35, [red, red, gold, gold], 2.1, ridge=(1,), per_turn=6)
        wrap(s, 4.52, 6.42, [red, gold], 1.13, widths=[1, 3.2], per_turn=6)
    for z in (3.07, 4.435, 6.5):
        ring(s, z, 0.15, goldd)
    # the end: a small golden sun disc
    s.plate(star((0, 6.98), 0.3, 0.2, n=10), 0.1, gold, bevel=0.0)
    s.ball((0, 0, 6.98), (0.15, 0.15, 0.1), flamey, u=8, v=4, mat=rot("X", 90))
    return s


DESIGNS = [t09, t10, t11, t12, t13, t14, t15]
