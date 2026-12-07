"""Dig for Animals: the 24 shovels in the spear look, built from the concept drawings Max approved on 2026-12-05
(art/shovels_long/concepts/designs_c1.py and designs_c2_*.py; sheets in concepts/out/ladder_*.png).

This file holds the 3D sample of three (#3 Carrot Digger, #16 Unicorn Horn, #22 Thunderbird) for Max's look check
before the other 21 are built. Every part follows its drawing; the drawing's coordinates are used as they are
(x across, the drawing's y is z here, blade tip at z = 0, 1 unit = 1 stud).

Rules taken from the drawings and the model playbook:
- a slim pole (radius 0.20, the drawings' 0.19; the research tested 0.18 to 0.23), cut into sections by bands
- the grip wrap (3.15 to 4.35) is one sleeve whose faces are twisted into a spiral and coloured in two tones, with a
  raised strip: nothing in the hand's stretch stands further than long_parts.HAND_R from the axis
- each blade is its own outline: a flat plate, straight shoulders, one clear point, and a metal socket strap on
  front and back (the cue that says "shovel")
- a themed collar wider than the pole, and an end ornament that carries the theme (seen from behind in the hand)
- glow only from Rare up, only on eyes, cores, gems and tips; no effects (the drawings' sparkles are left for VFX)
Mesh names start with Long03_ ...: this set replaces the imported Long set when Max imports it.
"""
import math

import long_parts as P
import shovel_kit as K
from mathutils import Vector
from shovel_kit import curve2, move, rot, scaled

K.OUTLINE = 0.055  # the low end of the approved 0.055 to 0.06: on a slim pole the same line looks heavier

PR = 0.20  # pole radius


def new(tier, key, name, rarity, outline, luck, price):
    s = P.new(tier, key, name, rarity, outline, luck, price)
    s.symmetric = False  # a wound grip is never mirror-symmetric
    return s


def ring(s, z, h, col, r=PR + 0.06):
    """A band round the pole, at least 0.15 tall (thinner never shows in the hand)."""
    s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, n=8)


def lathe(s, profile, col, n=8, cls="Body"):
    """A round piece on the pole's axis from (z, radius) pairs, bottom to top."""
    s.tube([(0, 0, z) for z, r in profile], [r for z, r in profile], col, cls, n=n)


def leaf(L, W, k=2):
    """A leaf or feather pointing up from (0, 0): widest (W) at 0.45 of its length, as in the drawings."""
    if k == 0:  # six points a side: round enough with the outline, half the triangles of k=2
        return P.outline_of([(0, L), (W * 0.16, L * 0.88), (W * 0.4, L * 0.68), (W * 0.5, L * 0.45), (W * 0.3, L * 0.12), (0, 0)])
    half = [(0, L), (W * 0.36, L * 0.78), (W * 0.5, L * 0.45), (W * 0.3, L * 0.12), (0, 0)]
    return P.outline_of(curve2(half, k) if k > 1 else half)


def sprig(s, x, z, ang, L, W, col, t=0.07, y=0.0, k=2):
    """A leaf plate at (x, z), pointing at `ang` degrees (the drawings' angle, from the +x axis, counter-clockwise)."""
    s.plate(leaf(L, W, k), t, col, bevel=0.0, y=y, mat=move(x, 0, z) @ rot("Y", 90 - ang))


def resample(pts, count):
    """A smooth path through pts, as `count` points evenly spaced along it (a tube through the raw points kinked)."""
    dense = [tuple(v) for v in K.smooth(pts, 8)]
    lens = [0.0]
    for a, b in zip(dense, dense[1:]):
        lens.append(lens[-1] + math.dist(a, b))
    out, j = [], 0
    for i in range(count):
        d = lens[-1] * i / (count - 1)
        while j < len(lens) - 2 and lens[j + 1] < d:
            j += 1
        f = 0.0 if lens[j + 1] == lens[j] else (d - lens[j]) / (lens[j + 1] - lens[j])
        out.append(tuple(a + (b - a) * f for a, b in zip(dense[j], dense[j + 1])))
    return out


def tongue(z_top, z_bot, w_top, w_bot):
    """The socket strap's outline: a metal tongue from the collar down onto the blade, ending in a round point."""
    return [(-w_top / 2, z_top), (w_top / 2, z_top)] + curve2([(w_top / 2, z_top), (w_bot / 2, z_bot + w_bot * 0.55), (0, z_bot)], 2)[1:] + \
        [(-x, z) for x, z in reversed(curve2([(w_top / 2, z_top), (w_bot / 2, z_bot + w_bot * 0.55), (0, z_bot)], 2)[1:-1])]


def strap(s, surface, z_top, z_bot, w_top, w_bot, col, rivet, on=None, sink=0.03):
    """The socket strap on the front and the back of a blade, with a rivet near its point."""
    out = tongue(z_top, z_bot, w_top, w_bot)
    zr = z_bot + w_bot * 0.6
    with P.details(s):
        for back in (False, True):
            st = s.decal(out, col, surface, proud=0.045, sink=sink, bevel=0.0, back=back, name="strap", on=on)
            s.stud(surface, 0, zr, (w_bot * 0.3, 0.035, w_bot * 0.3), rivet, u=6, v=3, lift=0.045, back=back, name="rivet", on=st)


def wrap(s, z0, z1, pattern, turns, widths=None, ridge=(), depth=0.028, lift=0.012, n=8, per_turn=None, cls="Body"):
    """Cloth wound round the pole as ONE sleeve whose columns of faces are twisted into a spiral and coloured from
    `pattern` in turn (one colour per column, `widths` their shares of a repeat), so every stripe runs clean along
    the faces. The vertices listed in `ridge` (their index within one repeat) stand `depth` proud: a raised strip,
    the wound look of long_parts.wound; it fades out at both ends. A cord round the pole as its own thin tube read as
    a spring (the research's reject list). Use inside `with P.details(s):`."""
    b, st = s._begin(cls)
    layer = b.faces.layers.int["col"]
    per = len(pattern)
    assert n % per == 0, "the pattern must repeat a whole number of times round the pole"
    widths = widths or [1] * per
    unit = 2 * math.pi / (n // per) / sum(widths)
    angles, a = [], 0.0
    for k in range(n):
        angles.append(a)
        a += widths[k % per] * unit
    m = max(2, int(math.ceil(turns * (per_turn or n))))
    base = PR * 1.07 + lift  # 1.07: the pole is that much thicker at its low end (long_parts.shaft)
    rings = []
    for i in range(m + 1):
        f = i / m
        fade = min(1.0, i, m - i)
        tw = 2 * math.pi * turns * f
        rv = []
        for k in range(n):
            r = base + (depth * fade if (k % per) in ridge else 0.0)
            ang = angles[k] + tw
            rv.append(b.verts.new((math.sin(ang) * r, -math.cos(ang) * r, z0 + (z1 - z0) * f)))
        rings.append(rv)
    for i in range(m):
        A, B = rings[i], rings[i + 1]
        for k in range(n):
            k2 = (k + 1) % n
            c = K.cell(pattern[k % per])
            for tri in ((A[k], A[k2], B[k]), (A[k2], B[k2], B[k])):  # split along the spiral: a clean stripe edge
                b.faces.new(tri)[layer] = c
    for rv, flip in ((rings[0], True), (rings[-1], False)):
        c = b.verts.new(sum((v.co for v in rv), Vector()) / n)
        for k in range(n):
            k2 = (k + 1) % n
            b.faces.new((c, rv[k2], rv[k]) if flip else (c, rv[k], rv[k2]))[layer] = K.cell(pattern[-1])
    s.meta.setdefault(cls, {"color": pattern[0]})
    s._end(cls, st, None)
    return z1


def zigzag(s, z0, z1, step, col, R=PR, side=72, r=0.045, k=3):
    """A lightning zigzag lying on the pole (half sunk), one on the front and the same seen from behind."""
    count = max(1, int(round((z1 - z0) / step)))
    with P.details(s):
        for back in (False, True):
            pts = []
            for j in range(count):
                a0 = -side if j % 2 == 0 else side
                for q in range(k + (1 if j == count - 1 else 0)):
                    t = q / k
                    ang = math.radians(a0 - 2 * a0 * t) + (math.pi if back else 0.0)
                    pts.append((math.sin(ang) * R, -math.cos(ang) * R, z0 + (j + t) * step))
            s.tube(pts, r, col, n=4)


def clip_convex(poly, clip):
    """The part of poly inside the convex polygon clip (Sutherland-Hodgman)."""
    n = len(clip)
    ccw = sum(clip[i][0] * clip[(i + 1) % n][1] - clip[(i + 1) % n][0] * clip[i][1] for i in range(n)) > 0
    out = list(poly)
    for i in range(n):
        a, b = clip[i], clip[(i + 1) % n]
        if (b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2 < 1e-12:
            continue

        def inside(p):
            c = (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
            return c >= 0 if ccw else c <= 0

        def cut(p, q):
            den = (p[0] - q[0]) * (a[1] - b[1]) - (p[1] - q[1]) * (a[0] - b[0])
            t = ((p[0] - a[0]) * (a[1] - b[1]) - (p[1] - a[1]) * (a[0] - b[0])) / den
            return (p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1]))

        inp, out = out, []
        for j in range(len(inp)):
            p, q = inp[j], inp[(j + 1) % len(inp)]
            if inside(q):
                if not inside(p):
                    out.append(cut(p, q))
                out.append(q)
            elif inside(p):
                out.append(cut(p, q))
        if not out:
            break
    return out


def poly_area(pts):
    return abs(sum(pts[i][0] * pts[(i + 1) % len(pts)][1] - pts[(i + 1) % len(pts)][0] * pts[i][1] for i in range(len(pts)))) / 2


def star(c, R, r, n=5, start=90.0):
    return [(c[0] + (R if i % 2 == 0 else r) * math.cos(math.radians(start + i * 180.0 / n)),
             c[1] + (R if i % 2 == 0 else r) * math.sin(math.radians(start + i * 180.0 / n))) for i in range(2 * n)]


def loop(c, R, r, gap=35.0, tilt=0.0, steps=7):
    """An open loop (a bow's loop, a horseshoe) round c = (x, z): outer radii R = (rx, rz), inner r; the opening of
    `gap` degrees each side faces the -x side before the tilt (degrees, counter-clockwise)."""
    def at(rad, deg):
        a = math.radians(deg)
        x, z = rad[0] * math.cos(a), rad[1] * math.sin(a)
        t = math.radians(tilt)
        return (c[0] + x * math.cos(t) - z * math.sin(t), c[1] + x * math.sin(t) + z * math.cos(t))
    a0, a1 = 180 + gap, 540 - gap
    outer = [at(R, a0 + (a1 - a0) * i / (steps - 1)) for i in range(steps)]
    inner = [at(r, a1 - (a1 - a0) * i / (steps - 4)) for i in range(steps - 3)]
    return outer + inner


def ribbon(path, w):
    """A flat strip w wide along a path of (x, z) points, as a closed outline."""
    left, right = [], []
    for i, (x, z) in enumerate(path):
        a, b = path[max(i - 1, 0)], path[min(i + 1, len(path) - 1)]
        dx, dz = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dz) or 1.0
        nx, nz = -dz / L * w / 2, dx / L * w / 2
        left.append((x + nx, z + nz))
        right.append((x - nx, z - nz))
    return left + list(reversed(right))


BOLT = [(0.0, 0.22), (-0.1, 0.02), (0.0, 0.02), (-0.06, -0.2), (0.1, 0.06), (0.0, 0.06), (0.06, 0.22)]  # the drawings' small bolt


def bolt(cx, cz, k=1.0, flip=False):
    pts = [((-x if flip else x) * k + cx, z * k + cz) for x, z in BOLT]
    return list(reversed(pts)) if flip else pts


# ---------------------------------------------------------------------------------------------------- the sample


def t03():
    s = new(3, "CarrotDigger", "Carrot Digger", "Common", "#2E1A0B", 1.2, 130)
    wood, woodd, twine, jute, juted, orange, oranged, green, greend, iron, ironl = (
        "#D8A86A", "#B7864E", "#C9A36A", "#E3C27E", "#6E4524", "#F28C28", "#C7641A", "#5DB23A", "#4E9A31", "#8A8D94", "#C9CCD2")
    # the carrot root is the blade: a flat plate, straight shoulders, one point, dished like a real shovel
    half = [(0, 2.15), (0.44, 2.15), (0.51, 2.12), (0.535, 2.02)] + curve2([(0.535, 2.02), (0.53, 1.72), (0.42, 1.0), (0.22, 0.4), (0.07, 0.1), (0, 0)], 2)[1:]
    dish = P.dished(0.14)
    face = s.blade(P.outline_of(half), 0.24, orange, bevel=0.07, front=dish, back=dish, centre=(0, 1.1))
    with P.details(s):  # the carrot's growth rings, short dark creases, front and back
        for (a, b, c) in (((-0.42, 1.68), (-0.3, 1.63), (-0.16, 1.69)), ((0.12, 1.3), (0.26, 1.25), (0.4, 1.31)),
                          ((-0.34, 0.95), (-0.22, 0.9), (-0.1, 0.96))):
            arc = [(x, z) for x, y, z in resample([(a[0], 0, a[1]), (b[0], 0, b[1]), (c[0], 0, c[1])], 4)]  # a smile, not a V
            s.rib(face, arc, 0.042, oranged, n=4, name="crease")
            s.rib(face, [(-x, z - 0.12) for x, z in arc], 0.042, oranged, n=4, back=True, name="back crease")
    strap(s, face, 2.02, 1.32, 0.3, 0.17, iron, ironl)
    lathe(s, [(1.93, 0.27), (2.2, 0.28), (2.5, 0.225)], iron)  # the iron socket over the top of the root
    for ang, L, col, y, x in ((100, 0.85, greend, 0.07, -0.06), (80, 0.8, greend, 0.07, 0.06)):  # the tuft behind the pole
        sprig(s, x, 2.36, ang, L, 0.28, col, y=y, k=1)
    for ang, L, x, z, y in ((148, 0.95, -0.12, 2.3, -0.04), (122, 0.85, -0.1, 2.33, -0.1), (32, 0.95, 0.12, 2.3, -0.04), (58, 0.85, 0.1, 2.33, -0.1)):
        sprig(s, x, z, ang, L, 0.3, green, y=y, k=0)
    P.shaft(s, 2.3, 6.62, wood, r=PR)
    ring(s, 2.66, 0.15, twine)
    with P.details(s):
        wrap(s, 3.15, 4.35, [jute, jute, juted, juted], 2.3, ridge=(1,), per_turn=6)  # the jute grip
    ring(s, 5.25, 0.15, twine)
    ring(s, 6.42, 0.15, twine)
    # the end: an onion-shaped knob with a point and two sprouting leaves, what is seen from behind in the hand
    lathe(s, [(6.46, 0.19), (6.54, 0.25), (6.66, 0.29), (6.78, 0.26), (6.88, 0.16), (6.96, 0.07), (7.02, 0.0)], woodd)
    for ang, L in ((50, 0.44), (130, 0.42)):
        sprig(s, 0.0, 6.94, ang, L, 0.22, green, t=0.07, k=1)
    return s


def t16():
    s = new(16, "UnicornHorn", "Unicorn Horn", "Epic", "#2A1F3F", 4.6, 3700000)
    white, pearl, lilac, gold, goldl, pink, mint, sky = "#FFFFFF", "#F7F2FF", "#D4B8FF", "#FFDD6E", "#FFF0B8", "#FF9AD5", "#8FF0C8", "#8ECBFF"
    # the blade is a horn: a wide flat top, straight sides to one point, gold spiral stripes, a pink glowing tip
    half = [(0, 2.28), (0.62, 2.28), (0.71, 2.25), (0.755, 2.17), (0.765, 2.0), (0.66, 1.62), (0.5, 1.2), (0.36, 0.82), (0.22, 0.5), (0.1, 0.2), (0, 0)]
    out = P.outline_of(half)
    face = s.blade(out, 0.28, pearl, bevel=0.07, front=P.domed(0.05), back=P.dished(0.05), centre=(0, 1.15))
    inner = K.safe_inset(K.decollinear(K.dedupe(out)), 0.08) or scaled(out, 0.88, about=(0, 1.15))
    with P.details(s):
        for back in (False, True):
            sl = -1.0 / 6 if back else 1.0 / 6  # a spiral: the back's stripes slant the other way in the world
            for c in (0.44, 0.7, 0.96, 1.22):
                band_ = [(-1.0, c - sl - 0.06), (1.0, c + sl - 0.06), (1.0, c + sl + 0.06), (-1.0, c - sl + 0.06)]
                piece = clip_convex(band_, inner)
                if len(piece) >= 3 and poly_area(piece) > 0.01:
                    s.decal(piece, gold, face, proud=0.035, sink=0.03, bevel=0.0, back=back, name="stripe")
            near = K.safe_inset(K.decollinear(K.dedupe(out)), 0.05) or inner
            tip = clip_convex([(-1, -1), (1, -1), (1, 0.36), (-1, 0.36)], near)  # the glowing point, big enough to see
            s.decal(tip, pink, face, proud=0.035, sink=0.03, bevel=0.0, cls="Glow", back=back, name="glowing tip")
            s.decal(star((0, 1.62), 0.26, 0.115), gold, face, proud=0.05, sink=0.03, bevel=0.0, back=back, name="star")
        for sd in (-1, 1):  # gold scrolls under the collar, front only
            curl = resample([(0.2 * sd, 0.0, 2.04), (0.46 * sd, 0.0, 2.08), (0.56 * sd, 0.0, 1.88), (0.44 * sd, 0.0, 1.76), (0.35 * sd, 0.0, 1.86)], 8)
            s.rib(face, [(x, z) for x, y, z in curl], 0.055, gold, n=4, name="scroll")
    strap(s, face, 2.22, 1.97, 0.26, 0.15, gold, goldl)
    lathe(s, [(2.06, 0.15), (2.3, 0.26), (2.42, 0.29), (2.58, 0.23)], gold)  # the gold collar
    # the mane: three locks out of the collar, two down the left, one curling right (the silhouette's shoulder)
    for col, y, pts in ((mint, 0.07, [(-0.1, 2.6), (-0.62, 2.7), (-1.02, 2.46), (-1.16, 2.02), (-1.08, 1.6), (-1.16, 1.2), (-1.06, 0.95)]),
                        (pink, -0.07, [(-0.1, 2.53), (-0.56, 2.52), (-0.9, 2.22), (-1.0, 1.75), (-0.9, 1.35), (-0.98, 0.95), (-0.86, 0.66)]),
                        (sky, 0.0, [(-0.1, 2.48), (0.5, 2.6), (0.88, 2.4), (1.0, 2.05), (0.92, 1.8)])):
        path = resample([(x, y, z) for x, z in pts], 9 if len(pts) > 5 else 6)
        s.tube(path, P.taper(0.16, 0.09, len(path)), col, n=6)
    P.shaft(s, 2.4, 6.6, white, r=PR)
    with P.details(s):
        wrap(s, 2.58, 3.03, [gold, white], 0.3, widths=[1, 2])
        wrap(s, 3.15, 4.35, [lilac, lilac, white, white], 2.2, ridge=(1,), per_turn=6)  # the grip
        wrap(s, 4.51, 6.52, [gold, white], 1.2, widths=[1, 2])
    ring(s, 3.09, 0.15, gold)
    ring(s, 4.43, 0.16, gold)
    # a pink bow tied near the top: two open loops and two long tails, plates through the pole so they show from the
    # front and from behind, and a glowing pink knot on each side (the Epic's gem)
    for sd in (-1, 1):
        lp = loop((0.0, 0.0), (0.17, 0.12), (0.075, 0.045), tilt=18)
        s.plate([(sd * (x + 0.21), z + 6.15) for x, z in (lp if sd > 0 else list(reversed(lp)))], 0.3, pink, bevel=0.0)
        tail = ribbon([(0.06, 6.0), (0.34, 5.86), (0.36, 5.5)], 0.1)
        s.plate([(sd * x, z) for x, z in (tail if sd > 0 else list(reversed(tail)))], 0.24, pink, bevel=0.0)
    for y in (-0.205, 0.205):
        s.ball((0, y, 6.08), (0.1, 0.06, 0.09), pink, cls="Glow", u=5, v=4)
    # the end: a pearl orb, wider than the pole, with a little gold horn tip
    lathe(s, [(6.52, 0.18), (6.58, 0.25), (6.68, 0.3), (6.8, 0.29), (6.92, 0.22), (7.0, 0.12)], pearl)
    s.tube([(0, 0, 6.97), (0, 0, 7.24)], [0.11, 0.0], gold, n=6)
    return s


def t22():
    s = new(22, "Thunderbird", "Thunderbird", "Mythic", "#0E1440", 7.75, 420000000)
    navy, storm, feather, featherl, gold, goldl, cloud, cloudl, zap, head = (
        "#1E2A6E", "#3A4FA8", "#2B3F9E", "#4766D8", "#FFD23F", "#FFE99A", "#8C9BC8", "#AEBBE0", "#FFF27A", "#3550C0")
    # the blade is a shield: a gold rim, a storm-blue face and a glowing lightning bolt; the top corners point up
    half = [(0, 2.2), (0.4, 2.3), (0.74, 2.39), (0.82, 2.4), (0.85, 2.34)] + curve2([(0.85, 2.34), (0.8, 2.0), (0.72, 1.72), (0.58, 1.28), (0.44, 0.86), (0.22, 0.4), (0, 0)], 2)[1:]
    out = P.outline_of(half)
    # flat, so the storm face and the bolt lie flush: a panel on a dished face is cut from its outline points only,
    # and its flat middle stood in front of the bolt (the bolt showed in pieces)
    face = s.blade(out, 0.26, gold, bevel=0.07, centre=(0, 1.25))
    lift = 0.03

    def over(x, z):  # the front of the storm-blue face
        return face(x, z) - lift

    over.back = lambda x, z: face.back(x, z) + lift
    inner = scaled(out[::2], 0.86, about=(0, 1.3))  # every other point: it lies flat on the face, no rim to round
    zig = [(x * 0.9, 1.25 + (z - 1.25) * 0.9 + 0.05) for x, z in
           [(0.12, 1.86), (-0.26, 1.12), (-0.02, 1.12), (-0.16, 0.42), (0.26, 1.24), (0.03, 1.24), (0.26, 1.86)]]
    with P.details(s):
        for back in (False, True):
            sf = s.decal(inner, storm, face, proud=lift, sink=0.02, bevel=0.0, back=back, name="storm face")
            pts = [(-x, z) for x, z in reversed(zig)] if back else zig  # seen from behind, the same bolt
            s.decal(pts, zap, over, proud=0.03, sink=0.02, bevel=0.0, cls="Glow", back=back, name="bolt", on=sf)
    strap(s, over, 2.12, 1.78, 0.3, 0.18, gold, goldl, on=face, sink=0.06)  # on top of the storm face, sunk into the gold
    # the wings: five feathers a side fanning out of the head, gold tips; the low ones behind the blade's corners
    for sd in (-1, 1):
        for i, (ang, L, y) in enumerate(((44, 1.0, -0.05), (32, 1.2, 0.0), (20, 1.3, 0.05), (8, 1.28, 0.1), (-3, 1.18, 0.15))):
            a = ang if sd > 0 else 180 - ang
            mat = move(sd * 0.12, 0, 2.5) @ rot("Y", 90 - a)
            body = P.clip_band(leaf(L, 0.3, k=0), -1.0, L * 0.66)
            s.plate(body, 0.08, feather if i % 2 == 0 else featherl, bevel=0.0, y=y, mat=mat)
            tipo = P.clip_band(scaled(leaf(L, 0.3, k=0), 1.05, about=(0, 0), sz=1.0), L * 0.62, L + 1.0)
            s.plate(tipo, 0.12, gold, bevel=0.0, y=y, mat=mat)
    # the head on the collar: a bright blue ball (apart from the navy pole), a crest of three spikes that reads from
    # behind too, a hooked gold beak pointing at the strap, slanted glowing eyes
    s.ball((0, -0.06, 2.62), 0.3, head, u=8, v=5)
    s.plate([(-0.3, 2.72), (-0.36, 2.98), (-0.15, 2.85), (0, 3.12), (0.15, 2.85), (0.36, 2.98), (0.3, 2.72), (0, 2.66)], 0.14, featherl, bevel=0.0, y=0.0)
    s.tube([(0, -0.24, 2.5), (0, -0.36, 2.33), (0, -0.31, 2.17)], [0.12, 0.07, 0.0], gold, n=6)
    for sd in (-1, 1):
        s.ball((sd * 0.13, -0.31, 2.67), (0.085, 0.045, 0.045), zap, cls="Glow", u=6, v=4, mat=rot("Y", sd * 22))
    P.shaft(s, 2.1, 6.8, navy, r=PR)  # up into the cloud
    ring(s, 3.08, 0.15, gold)
    with P.details(s):
        wrap(s, 3.15, 4.35, [gold, gold, navy, navy], 2.14, widths=[1, 1, 1.6, 1.6], ridge=(1,))  # the grip: thin gold on navy
    ring(s, 4.44, 0.15, gold)
    zigzag(s, 4.56, 6.36, 0.3, gold, side=55)  # its corners stay inside the pole's outline
    ring(s, 6.47, 0.15, gold)
    # the end: a round storm cloud sitting on the gold cap, puffs in width and in depth (seen from behind in the hand)
    s.ball((0, 0, 6.9), 0.22, cloudl, u=8, v=5)
    for (x, y, z, r) in ((-0.22, 0.06, 6.73, 0.17), (0.22, -0.06, 6.73, 0.17), (0.0, -0.15, 6.74, 0.15), (0.0, 0.15, 6.74, 0.15)):
        s.ball((x, y, z), r, cloud, u=7, v=5)
    for (x, z, k, tilt) in ((-1.25, 1.65, 1.4, -12), (1.28, 1.45, 1.4, 10), (-1.05, 0.62, 1.15, 8), (1.05, 0.5, 1.15, -10)):
        s.plate(bolt(0.0, 0.0, k * 1.1, flip=x < 0), 0.16, gold, cls="FloatBolt", bevel=0.0, mat=move(x, 0, z) @ rot("Y", tilt))
    return s


DESIGNS = [t03, t16, t22]
