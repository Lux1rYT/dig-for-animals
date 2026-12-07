"""Concept batch 2, group C: the Legendaries and Mythics (tiers 17, 19, 20, 21, 23), from BRIEFS_batch2.md.
Same rules and style as the approved batch 1 (designs_c1.py): a flat plate with straight shoulders, a socket strap
and one clear point at x 0, y 0; the striped grip wrap at the pole radius from y 3.15 to 4.35; glow only on eyes,
cores, gems or tips. Each shovel has its own blade outline."""
from conceptlib import *


# ---------------------------------------------------------------------------------------------- helpers (this module)

def _cr(pts, n=12):
    """Sample a Catmull-Rom curve through pts (open)."""
    pp = [tuple(pts[0][:2])] + [tuple(p[:2]) for p in pts] + [tuple(pts[-1][:2])]
    out = []
    for i in range(1, len(pp) - 2):
        p0, p1, p2, p3 = pp[i - 1], pp[i], pp[i + 1], pp[i + 2]
        for k in range(n):
            t = k / n
            out.append(tuple(0.5 * (2 * p1[j] + (-p0[j] + p2[j]) * t + (2 * p0[j] - 5 * p1[j] + 4 * p2[j] - p3[j]) * t * t
                                    + (-p0[j] + 3 * p1[j] - 3 * p2[j] + p3[j]) * t ** 3) for j in (0, 1)))
    out.append(tuple(pts[-1][:2]))
    return out


def _frame(pts, n=12):
    """Points along the curve with their unit normals and 0..1 length position."""
    c = _cr(pts, n)
    L = [0.0]
    for i in range(1, len(c)):
        L.append(L[-1] + math.hypot(c[i][0] - c[i - 1][0], c[i][1] - c[i - 1][1]))
    tot = L[-1] or 1.0
    res = []
    for i, p in enumerate(c):
        a, b = c[max(i - 1, 0)], c[min(i + 1, len(c) - 1)]
        dx, dy = b[0] - a[0], b[1] - a[1]
        m = math.hypot(dx, dy) or 1.0
        res.append((p, (-dy / m, dx / m), L[i] / tot))
    return res


def taper(pts, w0, w1, n=12, ease=1.0):
    """A closed outline of a tapering tube (tusk, trunk, horn, tentacle) along a smooth centre line."""
    left, right = [], []
    for p, nn, t in _frame(pts, n):
        w = (w0 + (w1 - w0) * t ** ease) / 2
        left.append((p[0] + nn[0] * w, p[1] + nn[1] * w))
        right.append((p[0] - nn[0] * w, p[1] - nn[1] * w))
    return "M" + " L".join(P(*q) for q in left + right[::-1]) + " Z"


def along(pts, t, side=0.0, w0=0.0, w1=0.0, n=12, ease=1.0):
    """The point at length fraction t of the curve, pushed sideways by side * half the local width."""
    fr = _frame(pts, n)
    p, nn, tt = min(fr, key=lambda f: abs(f[2] - t))
    w = (w0 + (w1 - w0) * tt ** ease) / 2
    return (p[0] + nn[0] * w * side, p[1] + nn[1] * w * side)


def circ(x, y, r):
    return f'M{P(x - r, y)} A{r * S:.1f},{r * S:.1f} 0 1 0 {P(x + r, y)} A{r * S:.1f},{r * S:.1f} 0 1 0 {P(x - r, y)} Z'


def dot(s, x, y, r, fill, sw=2.0, stroke=OUT):
    s.add(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="{r * S:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>')


def ell(s, x, y, rx, ry, fill, sw=2.2, rot=0.0, stroke=OUT):
    s.add(f'<ellipse cx="{X(x):.1f}" cy="{Y(y):.1f}" rx="{rx * S:.1f}" ry="{ry * S:.1f}" fill="{fill}" stroke="{stroke}" '
          f'stroke-width="{sw}" transform="rotate({-rot:.1f} {X(x):.1f} {Y(y):.1f})"/>')


def coin(s, x, y, r, c, k=1.0, rot=0.0, sw=2.4):
    """An upright gold coin, turned so it looks k wide (1 = face on)."""
    ell(s, x, y, r * k, r, vg(c, .4, .25), sw=sw, rot=rot)
    ell(s, x, y, r * k * .66, r * .66, "none", sw=1.8, rot=rot, stroke=dk(c, .28))
    if k > .5:
        s.add(f'<ellipse cx="{X(x - .3 * r * k):.1f}" cy="{Y(y + .3 * r):.1f}" rx="{r * k * .18 * S:.1f}" ry="{r * .1 * S:.1f}" fill="#ffffff" opacity=".7"/>')


def flat_coin(s, x, y, r, c, sw=2.2):
    """A coin lying flat in a pile: a squashed ellipse with a darker rim side."""
    ell(s, x, y - r * .1, r, r * .36, dk(c, .25), sw=sw)
    ell(s, x, y, r, r * .36, vg(c, .45, .1), sw=sw)
    ell(s, x, y, r * .62, r * .2, "none", sw=1.4, stroke=dk(c, .22))


def stone(s, x, y, r, c, seed=0):
    """A floating glowing stone: a rough round pebble with a facet."""
    pts = []
    for k in range(7):
        a = math.radians(90 + k * 360 / 7 + seed * 17)
        rr = r * (1 + 0.16 * math.sin(3 * a + seed))
        pts.append((x + rr * math.cos(a), y + rr * math.sin(a) * 1.12))
    d = smooth(pts)
    s.glow(d, c, small=True)
    s.shape(d, vg(c, .35, .3), sw=2.4)
    s.add(f'<path d="{poly([(x - r * .55, y + r * .25), (x - r * .1, y + r * .75), (x + r * .05, y + r * .15)])}" fill="#ffffff" opacity=".55"/>')


def coin_pile(s, cx, y0, half_w, h, gold):
    """A heap of gold coins round the collar: a mound with coin rims on it."""
    mound = smooth([(cx - half_w, y0, "c"), (cx - half_w * .72, y0 + h * .55), (cx - half_w * .3, y0 + h * .92), (cx, y0 + h),
                    (cx + half_w * .3, y0 + h * .92), (cx + half_w * .72, y0 + h * .55), (cx + half_w, y0, "c")])
    s.shape(mound, vg(gold, .3, .3))
    rows = [(y0 + h * .2, half_w * .86, 4), (y0 + h * .48, half_w * .62, 3), (y0 + h * .76, half_w * .34, 2)]
    for (y, w, n) in rows:
        for i in range(n):
            x = cx - w + (2 * w) * (i + .5) / n
            flat_coin(s, x, y, half_w * .23, gold, sw=2.0)


def scallop(notches, bumps):
    """A closed outline: a straight top edge, then each side a row of rounded bumps between the notch points (right
    side given, from the shoulder corner down to the tip at x 0), each bump fullest low down like an overlapping
    scale. A negative bump bends the segment in (a sharper tip)."""
    segs = []
    for (a, b), k in zip(zip(notches, notches[1:]), bumps):
        dx, dy = b[0] - a[0], b[1] - a[1]
        L = math.hypot(dx, dy)
        nx, ny = -dy / L, dx / L
        c1 = (a[0] + dx * .12 + nx * k * L * .55, a[1] + dy * .12 + ny * k * L * .55)
        c2 = (a[0] + dx * .8 + nx * k * L * 1.15, a[1] + dy * .8 + ny * k * L * 1.15)
        segs.append((a, c1, c2, b))
    x0, y0 = notches[0]
    d = f"M{P(-x0, y0)} L{P(x0, y0)}"
    for a, c1, c2, b in segs:
        d += f" C{P(*c1)} {P(*c2)} {P(*b)}"
    for a, c1, c2, b in reversed(segs):
        d += f" C{P(-c2[0], c2[1])} {P(-c1[0], c1[1])} {P(-a[0], a[1])}"
    return d + " Z"


# ---------------------------------------------------------------------------------------------------- Legendary

def t17():
    s = Sh(17, "Mammoth Tusk", "Legendary")
    slate, slated, fur, furd, furl, ivory, ivoryd, amber, steel = "#6283A8", "#4A6A8E", "#8B5A3C", "#6E4430", "#A8744E", "#FFF6DF", "#E6D9B8", "#FFC266", "#B4BFCC"
    # three floating amber stones
    for i, (x, y, r) in enumerate([(-1.2, 2.05, .14), (1.17, 2.45, .13), (-0.9, 3.0, .11)]):
        stone(s, x, y, r, amber, seed=i)
    # slate pole, a full-length ivory spiral, brown fur bands, brown-and-ivory grip
    s.pole(2.1, 6.64, 0.19, slate)
    s.wrap(2.4, 3.08, 0.19, ivory, slated, pitch=0.42, width=0.09)
    s.wrap(3.15, 4.35, 0.19, ivory, fur, pitch=0.27, width=0.12)
    s.wrap(4.45, 6.62, 0.19, ivory, slated, pitch=0.42, width=0.09)
    for y in (3.06, 4.44):
        s.band(y, 0.1, 0.21, furd)
    for y in (5.05, 6.0):
        fringe = [(-0.25, y + .07), (0.25, y + .07)]
        for k in range(6):
            xx = 0.25 - k * 0.1
            fringe += [(xx - .02, y - .14 + .03 * (k % 2)), (xx - .07, y - .04)]
        fringe = fringe[:-1] + [(-0.25, y - .1)]
        s.shape(poly(fringe), vg(fur, .25, .3), sw=2.4)
    # end: a fur cuff and an ivory curl
    curl = [(0, 6.6), (0.0, 6.86), (0.06, 7.08), (0.2, 7.2), (0.33, 7.12), (0.33, 6.98), (0.22, 6.94)]
    s.shape(taper(curl, 0.3, 0.06), bladeg(ivory, .2, .28))
    for t in (0.16, 0.32, 0.48):
        s.line([along(curl, t, 1, .3, .06), along(curl, t, -1, .3, .06)], ivoryd, 2.2)
    s.shape(smooth([(-0.25, 6.56, "c"), (0.25, 6.56, "c"), (0.27, 6.68), (0.12, 6.76), (0, 6.72), (-0.12, 6.76), (-0.27, 6.68)]), vg(fur, .25, .25), sw=2.6)
    # two big ivory tusks: out of the plate's sides, down beside it, then out and up (tips at about x 1.3, y 0.9)
    for sd in (-1, 1):
        tusk = [(0.62 * sd, 1.55), (0.95 * sd, 1.42), (1.04 * sd, 1.1), (1.0 * sd, 0.72), (1.04 * sd, 0.4), (1.18 * sd, 0.3),
                (1.3 * sd, 0.42), (1.36 * sd, 0.7), (1.34 * sd, 0.96)]
        s.shape(taper(tusk, 0.34, 0.07, ease=.9), bladeg(ivory, .25, .3))
        s.curve([along(tusk, t, -0.45 * sd, .34, .07) for t in (0.2, 0.4, 0.6, 0.78)], "#ffffff", 3.5, op=.7)
        for t in (0.12, 0.2):
            s.line([along(tusk, t, 1, .34, .07), along(tusk, t, -1, .34, .07)], ivoryd, 2.4)
    # the plate: a slate spade, straight shoulders, the sides tapering in to the trunk; layered (dark rim, lighter face)
    half = [(0, 2.25, "c"), (0.86, 2.25, "c"), (0.92, 1.98), (0.88, 1.5), (0.74, 1.04), (0.5, 0.66), (0.27, 0.44), (0.14, 0.27),
            (0.065, 0.12), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(slated, .2, .35))
    inner = smooth(mirror(scale_pts(half, .86, 0, 1.2)))
    s.shape(inner, bladeg(slate, .28, .25), sw=2.4)
    s.curve([(-0.68, 2.02), (-0.7, 1.5), (-0.52, 0.95)], "#ffffff", 4, op=.35)
    # the trunk in relief down the middle; the plate narrows into it, so the trunk's tip is the one point at x 0, y 0
    th_ = [(0, 2.0), (0.13, 1.97), (0.17, 1.8), (0.175, 1.4), (0.17, 0.95), (0.165, 0.6), (0.15, 0.38), (0.11, 0.18), (0, 0, "c")]
    clipped(s, out, f'<path d="{smooth(mirror(th_))}" fill="{bladeg(lt(slate, .28), .25, .2)}" stroke="{OUT}" stroke-width="2.6" stroke-linejoin="round"/>')
    s.shape(out, "none")
    s.curve([(-0.1, 1.78), (-0.11, 1.2), (-0.09, 0.62)], "#ffffff", 2.6, op=.35)

    def tw(y):
        pts = sorted((p[1], p[0]) for p in th_[1:])
        for (y1, x1), (y2, x2) in zip(pts, pts[1:]):
            if y1 <= y <= y2:
                return x1 + (x2 - x1) * (y - y1) / (y2 - y1)
        return 0.0
    for y in (1.62, 1.38, 1.14, 0.9, 0.68, 0.48, 0.3):
        w = tw(y) * .8
        s.curve([(-w, y + .025), (0, y - .02), (w, y + .025)], dk(slate, .25), 2.2)
    # glowing amber eyes under a heavy brow
    for sd in (-1, 1):
        e = smooth([(0.27 * sd, 1.74), (0.38 * sd, 1.81), (0.5 * sd, 1.76), (0.38 * sd, 1.66)])
        s.glow(e, amber, small=True)
        s.shape(e, vg(amber, .4, .1), sw=2.2)
        s.add(f'<circle cx="{X(0.38 * sd):.1f}" cy="{Y(1.74):.1f}" r="3.4" fill="{OUT}"/>')
        s.curve([(0.22 * sd, 1.86), (0.38 * sd, 1.94), (0.56 * sd, 1.86)], dk(slate, .4), 5)
    # the socket strap, then shaggy brown fur strands hanging over the top edge, kept inside the shoulders
    # (x 0.28 to 0.62) so the straight top edge and both corners stay clear
    strap(s, 2.25, 1.84, 0.3, 0.17, steel)
    for (xs, L, W, c, y0) in [((0.36, 0.5, 0.62), 0.32, 0.15, furd, 2.42), ((0.28, 0.43, 0.57), 0.26, 0.14, fur, 2.42)]:
        for sd in (-1, 1):
            for i, x in enumerate(xs):
                ang = -90 + sd * (3 + i * 2)
                s.leaf(x * sd, y0, ang, L - 0.04 * (i % 2), W, c, rib=False, sw=2.4)
    ruff = [(-0.5, 2.36, "c"), (-0.44, 2.6), (-0.2, 2.72), (0, 2.74), (0.2, 2.72), (0.44, 2.6), (0.5, 2.36, "c")]
    for k in range(7):
        x = 0.5 - k * (1.0 / 7)
        ruff += [(x - 0.07, 2.2 + 0.04 * (k % 2), "c"), (x - 1.0 / 7, 2.34, "c")]
    ruff = ruff[:-1]
    s.shape(smooth(ruff), vg(furl, .2, .3))
    for x in (-0.32, -0.12, 0.12, 0.32):
        s.curve([(x, 2.62), (x * 1.05, 2.45), (x * 1.1, 2.3)], dk(fur, .2), 2.2)
    return s


def t19():
    s = Sh(19, "Treasure Chomper", "Legendary")
    wood, woodd, gold, goldd, teeth, mouth, eyeglow, ruby, coinc, red = "#9A5B2E", "#7A4420", "#FFC83D", "#E0A21F", "#FFF8E8", "#3A1220", "#FFE03D", "#E53950", "#FFD84A", "#C8283C"
    # floating: four gold coins and one ruby
    for (x, y, r, k, rot) in [(-1.2, 1.95, .12, 1.0, 0), (1.18, 1.45, .11, .55, 20), (-1.02, 0.5, .1, .7, -25), (1.0, 2.78, .1, 1.0, 0)]:
        coin(s, x, y, r, coinc, k=k, rot=rot)
    s.gem(-0.95, 3.0, 0.2, 0.28, ruby, glow=ruby)
    # dark wood pole, gold bands, a gold chain wrapped round it, red-and-gold grip
    pw = dk(wood, .35)
    s.pole(2.1, 6.62, 0.19, pw)
    s.wrap(3.15, 4.35, 0.19, gold, red, pitch=0.27, width=0.12)
    for y in (3.06, 4.44, 5.5, 6.55):
        s.band(y, 0.1, 0.21, gold)
    # each turn of the chain shows as one diagonal run of touching links across the front of the pole, the links
    # foreshortened where the chain goes round the pole's edges (open rings and edge-on links alternate)
    A, pitch = 0.235, 0.42
    tmax = math.hypot(A, pitch / (2 * math.pi))
    for (ya, yb) in [(4.56, 5.4), (5.6, 6.46)]:
        y = ya
        while y + 0.22 <= yb + 1e-6:
            ring = []
            for k in range(4):
                th = math.radians(-75 + k * 50)
                x, yy = A * math.sin(th), y + 0.02 + pitch * (th + math.pi / 2) / (2 * math.pi)
                tx, ty = A * math.cos(th), pitch / (2 * math.pi)
                ring.append((x, yy, max(math.hypot(tx, ty) / tmax, 0.5), math.degrees(math.atan2(ty, tx))))
            for (x, yy, f, rot) in ring:
                ell(s, x, yy, 0.082 * f, 0.056, vg(gold, .5, .1), sw=2.0, rot=rot)
                ell(s, x, yy, 0.036 * f, 0.014, OUT, sw=0, rot=rot)
            for a, b in zip(ring, ring[1:]):
                dx, dy = b[0] - a[0], b[1] - a[1]
                half = math.hypot(dx, dy) / 2 - 0.05 * (a[2] + b[2]) / 2
                ell(s, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, half, 0.028, vg(gold, .3, .25), sw=2.0, rot=math.degrees(math.atan2(dy, dx)))
            y += pitch
    # end: a big gold coin standing on the pole, a star stamped on it
    s.shape(poly([(-0.2, 6.6), (0.2, 6.6), (0.14, 6.74), (-0.14, 6.74)]), cylg(gold), sw=2.6)
    dot(s, 0, 7.0, 0.3, vg(coinc, .4, .3), sw=SW)
    dot(s, 0, 7.0, 0.23, "none", sw=2.4, stroke=dk(coinc, .3))
    s.star(0, 7.0, 0.16, 0.07, 5, goldd, sw=2.2)
    s.add(f'<path d="M{P(-0.2, 7.12)} A{0.24 * S:.1f},{0.24 * S:.1f} 0 0 1 {P(-0.05, 7.25)}" fill="none" stroke="#ffffff" stroke-width="4" opacity=".7" stroke-linecap="round"/>')
    # the blade: gold, straight shoulders, the sides stepping in twice like stacked gold bars, then a sharp point
    half = [(0, 2.2), (0.88, 2.2), (0.88, 1.74), (0.74, 1.66), (0.72, 1.2), (0.58, 1.12), (0, 0)]
    out = poly(mirror(half))
    s.shape(out, bladeg(gold, .4, .28))
    inner = poly(mirror(scale_pts(half, .84, 0, 1.25)))
    s.shape(inner, bladeg(lt(gold, .12), .45, .15), sw=2.2)
    for y in (1.575, 1.125):
        s.line([(-0.6, y), (0.6, y)], dk(gold, .22), 2.4, op=.75)
    s.curve([(-0.62, 1.96), (-0.6, 1.4), (-0.24, 0.62)], "#ffffff", 4, op=.4)
    # a keyhole stamped in the point
    kh = circ(0, 0.86, 0.075) + " " + poly([(-0.035, 0.84), (0.035, 0.84), (0.06, 0.62), (-0.06, 0.62)])
    s.shape(kh, OUT, sw=4)
    s.shape(kh, mouth, sw=0)
    # the metal socket strap, from under the chest onto the blade, a ruby rivet
    strap(s, 1.86, 1.32, 0.28, 0.17, "#9AA4B2", rivet=ruby)
    # collar: the mimic chest, small, sitting on the blade's top: wood front, a dark grinning mouth with glowing
    # yellow eyes and white teeth, gold trims, a heap of gold coins on its lid
    cw = 0.5
    front = poly([(-cw, 1.74), (cw, 1.74), (cw, 2.72), (-cw, 2.72)])
    s.shape(front, bladeg(wood, .2, .3), sw=2.8)
    clipped(s, front, "".join(f'<path d="M{P(-1, y)} L{P(1, y)}" stroke="{woodd}" stroke-width="3"/>' for y in (1.88, 2.6)))

    def yb(x):
        return 1.97 + 0.15 * (x / 0.42) ** 2
    lip = 2.4
    mpts = [(-0.42, lip, "c"), (0.42, lip, "c")] + [(0.42 - 0.84 * i / 10, yb(0.42 - 0.84 * i / 10)) for i in range(11)]
    mpts[2] = mpts[2] + ("c",)
    mpts[-1] = mpts[-1] + ("c",)
    s.shape(smooth(mpts), vg(mouth, .1, .3), sw=2.6)
    for sd in (-1, 1):
        e = smooth([(0.07 * sd, 2.27, "c"), (0.25 * sd, 2.32, "c"), (0.23 * sd, 2.23), (0.15 * sd, 2.2)])
        s.glow(e, eyeglow, small=True)
        s.shape(e, vg(eyeglow, .4, .1), sw=2.0)
        s.add(f'<ellipse cx="{X(0.17 * sd):.1f}" cy="{Y(2.255):.1f}" rx="1.6" ry="3.6" fill="{OUT}"/>')
        s.shape(poly([(0.28 * sd, lip), (0.38 * sd, lip), (0.33 * sd, lip - 0.09)]), vg(teeth, .3, .2), sw=2.0)
    n = 7
    for i in range(n):
        x = -0.38 + 0.76 * (i + .5) / n
        w = 0.76 / n / 2
        s.shape(poly([(x - w, yb(x - w) - .01), (x + w, yb(x + w) - .01), (x, yb(x) + 0.11)]), vg(teeth, .3, .2), sw=2.0)
    # the lid's gold lip and the gold corner trims
    s.shape(poly([(-cw, lip + 0.05), (cw, lip + 0.05), (cw, lip - 0.03), (-cw, lip - 0.03)]), vg(gold, .35, .25), sw=2.4)
    for sd in (-1, 1):
        s.shape(poly([(cw * sd, 2.72), (0.34 * sd, 2.72), (0.34 * sd, 2.65), (0.43 * sd, 2.65), (0.43 * sd, 2.56), (cw * sd, 2.56)]), vg(gold, .35, .2), sw=2.2)
        s.shape(poly([(cw * sd, 1.74), (0.34 * sd, 1.74), (0.34 * sd, 1.81), (0.43 * sd, 1.81), (0.43 * sd, 1.9), (cw * sd, 1.9)]), vg(gold, .35, .2), sw=2.2)
    # the coin heap on the lid
    coin_pile(s, 0, 2.7, 0.42, 0.3, coinc)
    for (x, y, k) in [(-0.28, 2.9, .5), (0.26, 2.93, 1.0)]:
        coin(s, x, y, 0.085, coinc, k=k)
    return s


def t20():
    s = Sh(20, "Griffin Wing", "Legendary")
    white, whites, gold, goldd, brown, brownl, glow, sky, pad = "#FFFFFF", "#DCE6F2", "#FFC83D", "#E0A21F", "#7A4A26", "#A8743E", "#FFE066", "#5BB8FF", "#FFF3B0"
    # floating: three white feathers
    for (x, y, ang, L) in [(-1.18, 1.0, 250, 0.5), (1.12, 0.32, 290, 0.46), (1.02, 4.95, 70, 0.48)]:
        s.leaf(x, y, ang, L, 0.16, whites, rib=False, fill=vg(white, .1, .15), sw=2.4)
        a = math.radians(ang)
        s.line([(x - math.cos(a) * .06, y - math.sin(a) * .06), (x + math.cos(a) * L * .85, y + math.sin(a) * L * .85)], goldd, 2.2)
    # big white-and-gold wings swept up almost vertically from the collar, beside the pole
    for sd in (-1, 1):
        bx, by = 0.6 * sd, 2.4
        for (ang, L) in [(26, 0.82), (38, 1.02), (50, 1.22), (62, 1.42), (74, 1.6), (86, 1.74)]:
            a = ang if sd > 0 else 180 - ang
            ra = math.radians(a)
            tx, ty = bx + math.cos(ra) * L, by + math.sin(ra) * L
            g = lin([(0, whites), (0.35, white), (0.7, white), (0.74, gold), (1, lt(gold, .25))], X(bx), Y(by), X(tx), Y(ty), user=True)
            s.leaf(bx, by, a, L, 0.3, white, rib=False, fill=g)
            s.line([(bx + math.cos(ra) * .12, by + math.sin(ra) * .12), (bx + math.cos(ra) * L * .7, by + math.sin(ra) * L * .7)], "#B9C6D6", 2.2)
        for (ang, L, W) in [(20, 0.5, 0.2), (42, 0.56, 0.22), (64, 0.58, 0.22), (86, 0.54, 0.2)]:
            a = ang if sd > 0 else 180 - ang
            s.leaf(0.5 * sd, 2.36, a, L, W, gold, rib=False, fill=vg(gold, .4, .2), sw=2.6)
        for (ang, L, W) in [(32, 0.36, 0.18), (60, 0.38, 0.18)]:
            a = ang if sd > 0 else 180 - ang
            s.leaf(0.46 * sd, 2.34, a, L, W, gold, rib=False, fill=vg(lt(gold, .3), .4, .15), sw=2.4)
    # white pole, a full-length gold spiral, gold-and-brown grip
    s.pole(2.1, 6.62, 0.19, white)
    s.wrap(2.5, 3.08, 0.19, gold, white, pitch=0.42, width=0.09)
    s.wrap(3.15, 4.35, 0.19, gold, brown, pitch=0.27, width=0.12)
    s.wrap(4.45, 6.6, 0.19, gold, white, pitch=0.42, width=0.09)
    for y in (3.06, 4.44):
        s.band(y, 0.1, 0.21, gold)
    # end: a small eagle-feather tuft on a gold cap
    for (ang, L) in [(68, 0.46), (112, 0.46), (90, 0.62)]:
        a = math.radians(ang)
        tx, ty = math.cos(a) * L, 6.7 + math.sin(a) * L
        g = lin([(0, brown), (0.62, brownl), (0.66, white), (1, white)], X(0), Y(6.7), X(tx), Y(ty), user=True)
        s.leaf(0.0, 6.7, ang, L, 0.17, brown, rib=False, fill=g, sw=2.4)
        s.line([(math.cos(a) * .05, 6.7 + math.sin(a) * .05), (math.cos(a) * L * .8, 6.7 + math.sin(a) * L * .8)], dk(brown, .3), 2)
    s.shape(poly([(-0.2, 6.58), (0.2, 6.58), (0.16, 6.74), (-0.16, 6.74)]), cylg(gold), sw=2.6)
    # the plate: layered golden feathers, sides of overlapping pointed feather tips down to the point
    half = [(0, 2.28, "c"), (0.82, 2.28, "c"), (0.88, 2.0), (0.96, 1.4, "c"), (0.72, 1.5, "c"), (0.79, 1.1), (0.74, 0.72, "c"),
            (0.48, 0.84, "c"), (0.4, 0.5), (0.2, 0.2), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(goldd, .3, .32))
    inner = smooth(mirror(scale_pts(half, .74, 0, 1.38)))
    s.shape(inner, bladeg(gold, .45, .15), sw=2.4)
    for sd in (-1, 1):
        s.curve([(0.72 * sd, 1.5), (0.5 * sd, 1.66), (0.3 * sd, 1.96)], dk(goldd, .3), 2.6)
        s.curve([(0.48 * sd, 0.84), (0.34 * sd, 1.04), (0.24 * sd, 1.3)], dk(goldd, .3), 2.6)
        s.curve([(0.36 * sd, 2.12), (0.66 * sd, 1.86), (0.92 * sd, 1.44)], "#ffffff", 2.4, op=.4)
        s.curve([(0.36 * sd, 1.45), (0.56 * sd, 1.1), (0.72 * sd, 0.76)], "#ffffff", 2.4, op=.4)
    s.line([(0, 0.95), (0, 0.06)], "#ffffff", 2.4, op=.4)
    # a lion-paw emblem in the middle: pale glowing pads on a sky-blue disc (the old palette's sky blue), so the
    # glow shows against the gold plate
    dot(s, 0, 1.3, 0.32, vg(sky, .25, .25), sw=SW)
    dot(s, 0, 1.3, 0.255, "none", sw=2.4, stroke=dk(sky, .3))
    k, cy = 1.2, 1.3
    paw = [smooth(scale_pts([(-0.11, 1.22), (0, 1.32), (0.11, 1.22), (0, 1.13)], k, 0, cy))]
    for (x, y) in [(-0.13, 1.38), (-0.045, 1.44), (0.045, 1.44), (0.13, 1.38)]:
        paw.append(smooth(scale_pts([(x - .035, y), (x, y + .045), (x + .035, y), (x, y - .045)], k, 0, cy)))
    s.glow(circ(0, 1.3, 0.17), glow, op=.6)
    for d in paw:
        s.glow(d, glow)
    for d in paw:
        s.shape(d, vg(pad, .3, .08), sw=2.2)
    # the socket strap, then the eagle-feather ring at the collar
    strap(s, 2.3, 1.66, 0.28, 0.16, gold)
    for k in range(9):
        ang = -160 + k * 17.5
        if abs(ang + 90) < 14:
            continue
        a = math.radians(ang)
        bx, by = 0.0, 2.5
        tx, ty = bx + math.cos(a) * 0.46, by + math.sin(a) * 0.46
        g = lin([(0, brown), (0.6, brownl), (0.64, white), (1, white)], X(bx), Y(by), X(tx), Y(ty), user=True)
        s.leaf(bx + math.cos(a) * .12, by + math.sin(a) * .12, ang, 0.38, 0.15, brown, rib=False, fill=g, sw=2.2)
    s.band(2.5, 0.16, 0.27, gold)
    return s


# ------------------------------------------------------------------------------------------------------- Mythic

def t21():
    s = Sh(21, "Kraken's Grasp", "Mythic")
    sea, sead, deep, purple, pink, eye, cyan, dark, sand, sandd, coral = "#2A86C8", "#1D5F96", "#163F70", "#9B5DE5", "#F7B2E0", "#F6F35A", "#63EFE1", "#1B1430", "#EBDDB5", "#CDBB8E", "#FF7A8A"
    # floating: glowing cyan bubbles and two pearls
    for (x, y, r) in [(-1.18, 1.95, .1), (1.2, 2.0, .09), (-0.85, 3.2, .08), (1.25, 1.2, .09)]:
        s.glow(circ(x, y, r), cyan, op=.8, small=True)
        dot(s, x, y, r, lin([(0, lt(cyan, .6), .9), (1, cyan, .55)], 0, 0, 1, 1), sw=2.2)
        dot(s, x - r * .35, y + r * .35, r * .28, "#ffffff", sw=0)
    for (x, y) in [(-1.12, 0.95), (1.1, 2.62)]:
        dot(s, x, y, 0.075, lin([(0, "#ffffff"), (1, "#E8DDF2")], 0, 0, 1, 1), sw=2.4)
        dot(s, x - .025, y + .025, 0.022, "#ffffff", sw=0)
    # deep navy pole; purple tentacles spiral up it (pink suckers); cyan-and-purple grip. The tentacle hugs the pole:
    # the half-turns behind it are drawn first (only their bulges beside the pole show), the front half-turns over it,
    # so it reads as wrapped round the pole, not as a zigzag in front of it
    PR, PITCH = 0.19, 0.78

    def tent_pts(y0, y1, phase, w0, w1, tip=None):
        pts, y = [], y0
        while y <= y1 + 1e-6:
            w = w0 + (w1 - w0) * (y - y0) / (y1 - y0)
            pts.append(((PR + w * .42) * math.sin(phase + (y - y0) * 2 * math.pi / PITCH), y))
            y += PITCH / 16
        return pts + (tip or [])

    def facing(y, y0, phase):
        return math.cos(phase + (y - y0) * 2 * math.pi / PITCH)

    tents = [(2.3, 3.06, -1.2, 0.17, 0.15, None), (4.5, 6.2, -0.828, 0.16, 0.035, [(0.3, 6.38), (0.42, 6.34), (0.41, 6.22)])]
    for (y0, y1, ph, w0, w1, tip) in tents:
        s.shape(taper(tent_pts(y0, y1, ph, w0, w1, tip), w0, w1), vg(dk(purple, .22), .2, .3), sw=2.6)
    s.pole(2.1, 6.6, 0.19, "#243C78")
    s.wrap(3.15, 4.35, 0.19, cyan, purple, pitch=0.27, width=0.12)
    for y in (3.06, 4.44):
        s.band(y, 0.1, 0.21, sandd)
    for (y0, y1, ph, w0, w1, tip) in tents:
        pts = tent_pts(y0, y1, ph, w0, w1, tip)
        bands, yy, start = [], y0, None
        while yy <= y1 + 1e-6:
            f = facing(yy, y0, ph) > 0
            if f and start is None:
                start = yy
            if not f and start is not None:
                bands.append((start, yy))
                start = None
            yy += 0.002
        if start is not None:
            bands.append((start, 7.0 if tip else y1 + 0.1))
        bands = [(a - 0.15 if a <= y0 + 1e-6 else a, b) for (a, b) in bands]
        clip = " ".join(poly([(-0.7, a), (0.7, a), (0.7, b), (-0.7, b)]) for (a, b) in bands)
        clipped(s, clip, f'<path d="{taper(pts, w0, w1)}" fill="{vg(purple, .3, .25)}" stroke="{OUT}" stroke-width="2.6" stroke-linejoin="round"/>')
        for k in range(1, 24):
            t = k / 24
            c = along(pts, t, 0, w0, w1)
            if c[1] <= y1 and facing(c[1], y0, ph) < 0.3:
                continue
            p = along(pts, t, -0.35, w0, w1)
            r = (w0 + (w1 - w0) * t) * .2
            if r > .012:
                dot(s, p[0], p[1], r, pink, sw=1.6)
    # end: a pearl in an open shell
    s.shape(poly([(-0.2, 6.56), (0.2, 6.56), (0.15, 6.7), (-0.15, 6.7)]), cylg(sandd), sw=2.6)
    top = [(0, 6.78, "c"), (-0.34, 6.92, "c"), (-0.3, 7.12), (-0.16, 7.26), (0, 7.3), (0.16, 7.26), (0.3, 7.12), (0.34, 6.92, "c")]
    s.shape(smooth(top), vg(lt(pink, .3), .3, .2), sw=2.6)
    for k in range(5):
        a = math.radians(30 + k * 30)
        s.line([(0, 6.82), (0.3 * math.cos(a), 6.84 + 0.4 * math.sin(a))], dk(pink, .2), 2)
    s.glow(circ(0, 6.96, 0.13), "#ffffff", op=.7, small=True)
    dot(s, 0, 6.96, 0.13, lin([(0, "#ffffff"), (1, "#E3D6F0")], 0, 0, 1, 1), sw=2.6)
    dot(s, -0.045, 7.0, 0.04, "#ffffff", sw=0)
    bot = [(-0.36, 6.93, "c"), (-0.18, 6.9), (0, 6.92), (0.18, 6.9), (0.36, 6.93, "c"), (0.2, 6.72), (0, 6.66, "c"), (-0.2, 6.72)]
    s.shape(smooth(bot), vg(lt(pink, .2), .3, .25), sw=2.6)
    for x in (-0.18, 0, 0.18):
        s.line([(x * .3, 6.7), (x, 6.88)], dk(pink, .25), 2)
    # the two side tentacle tips, curling out from under the plate
    for sd in (-1, 1):
        tp = [(0.36 * sd, 1.2), (0.6 * sd, 0.9), (0.8 * sd, 0.6), (0.98 * sd, 0.42), (1.14 * sd, 0.46), (1.16 * sd, 0.62), (1.04 * sd, 0.66)]
        s.shape(taper(tp, 0.38, 0.06), bladeg(sea, .25, .3))
        for k in range(3, 11):
            t = k / 12
            p = along(tp, t, 0.5 * sd, .38, .06)
            r = (0.38 + (0.06 - 0.38) * t) * .17
            dot(s, p[0], p[1], r, pink, sw=1.6)
    # the plate: deep sea-blue, straight shoulders, the lower edge splits into tentacles, the centre one the point
    half = [(0, 2.3, "c"), (0.84, 2.3, "c"), (0.88, 2.02), (0.84, 1.5), (0.7, 1.1), (0.52, 0.92), (0.34, 0.86, "c"), (0.24, 0.62), (0.12, 0.28), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(sead, .2, .35))
    inner = smooth(mirror(scale_pts(half, .87, 0, 1.3)))
    s.shape(inner, bladeg(sea, .3, .25), sw=2.4)
    for (x, y, r) in [(-0.6, 2.05, .035), (-0.68, 1.75, .025), (0.62, 2.02, .03), (0.55, 1.2, .03), (-0.5, 1.15, .025), (0.72, 1.55, .025)]:
        dot(s, x, y, r, lt(sea, .3), sw=0)
    # pink suckers down the centre tentacle
    for (y, r) in [(0.72, .055), (0.52, .045), (0.34, .035), (0.18, .025)]:
        for sd in (-1, 1):
            dot(s, 0.07 * sd * (1 + y), y, r, pink, sw=1.6)
            dot(s, 0.07 * sd * (1 + y), y, r * .45, dk(pink, .3), sw=0)
    # the big glowing yellow eye in the middle
    eyed = smooth([(-0.34, 1.48, "c"), (-0.16, 1.68), (0, 1.72), (0.16, 1.68), (0.34, 1.48, "c"), (0.16, 1.3), (0, 1.26), (-0.16, 1.3)])
    s.glow(eyed, eye)
    s.shape(eyed, lin([(0, lt(eye, .5)), (1, dk(eye, .1))], 0, 0, 0, 1), sw=2.8)
    s.shape(smooth([(-0.18, 1.5, "c"), (0, 1.54), (0.18, 1.5, "c"), (0, 1.44)]), dark, sw=0)
    s.add(f'<circle cx="{X(-0.12):.1f}" cy="{Y(1.6):.1f}" r="4" fill="#ffffff" opacity=".8"/>')
    s.curve([(-0.4, 1.5), (-0.2, 1.78), (0, 1.82), (0.2, 1.78), (0.4, 1.5)], deep, 5)
    s.curve([(-0.3, 1.24), (0, 1.17), (0.3, 1.24)], deep, 3.5)
    strap(s, 2.3, 1.92, 0.28, 0.16, sandd)
    # collar: a ring of sand with coral branches
    for sd in (-1, 1):
        c = coral if sd < 0 else "#FF9F5A"
        s.tube([(0.2 * sd, 2.42), (0.34 * sd, 2.66), (0.38 * sd, 3.0)], 0.09, c)
        s.tube([(0.32 * sd, 2.62), (0.56 * sd, 2.7), (0.68 * sd, 2.96)], 0.075, c)
        s.tube([(0.5 * sd, 2.68), (0.72 * sd, 2.6), (0.82 * sd, 2.7)], 0.06, c)
        s.tube([(0.36 * sd, 2.8), (0.5 * sd, 2.9)], 0.055, c)
    mound = [(-0.62, 2.28, "c"), (-0.6, 2.4), (-0.46, 2.46), (-0.34, 2.43), (-0.2, 2.5), (0, 2.48), (0.2, 2.52), (0.36, 2.45), (0.5, 2.48), (0.62, 2.4), (0.64, 2.28, "c")]
    s.shape(smooth(mound), vg(sand, .2, .3))
    for (x, y) in [(-0.44, 2.38), (-0.12, 2.42), (0.16, 2.4), (0.44, 2.36), (0.04, 2.34), (-0.28, 2.33)]:
        dot(s, x, y, 0.018, sandd, sw=0)
    ell(s, 0.36, 2.36, 0.09, 0.06, vg("#FFE3EE", .3, .2), sw=2)
    s.star(-0.36, 2.38, 0.1, 0.045, 5, "#FF9F5A", sw=2)
    return s


def t23():
    s = Sh(23, "Dragon's Hoard", "Mythic")
    emerald, emeraldd, emeraldl, gold, goldd, horn, coinc, ruby, sapph, orb = "#1FAE6B", "#0F7A4B", "#7FE3AE", "#FFC83D", "#E0A21F", "#F5EBD7", "#FFD84A", "#E53950", "#3D7BFF", "#57F5B0"
    # floating: gold coins and gems
    for (x, y, r, k, rot) in [(-1.22, 1.15, .1, 1.0, 0), (1.2, 0.7, .095, .6, 25), (0.98, 3.35, .09, 1.0, 0)]:
        coin(s, x, y, r, coinc, k=k, rot=rot)
    for (x, y, c) in [(-1.18, 1.72, ruby), (1.2, 1.55, sapph), (-0.92, 3.4, emeraldl), (-0.84, 0.36, ruby)]:
        s.gem(x, y, 0.18, 0.26, c, glow=c)
    # two curved dragon horns rise from the shoulder corners and sweep back (out to x 1.38, inside the 1.45 column)
    for sd in (-1, 1):
        hp = [(0.7 * sd, 2.2), (0.8 * sd, 2.5), (0.94 * sd, 2.82), (1.14 * sd, 3.0), (1.38 * sd, 3.0)]
        s.shape(taper(hp, 0.32, 0.0, ease=.9), bladeg(horn, .2, .3))
        for t in (0.26, 0.4, 0.54, 0.68):
            s.curve([along(hp, t, 1, .32, 0, ease=.9), along(hp, t + .03, 0), along(hp, t, -1, .32, 0, ease=.9)], dk(horn, .25), 2.2)
    # collar: small green bat wings, bones and scalloped edges
    for sd in (-1, 1):
        wrist, tip = (0.4 * sd, 2.96), (0.68 * sd, 3.07)
        fingers = [(0.62 * sd, 2.78), (0.44 * sd, 2.64)]
        wing = [(0.16 * sd, 2.58, "c"), wrist, (tip[0], tip[1], "c"), (0.6 * sd, 2.9), (fingers[0][0], fingers[0][1], "c"), (0.5 * sd, 2.76),
                (fingers[1][0], fingers[1][1], "c"), (0.32 * sd, 2.64), (0.22 * sd, 2.5, "c")]
        s.shape(smooth(wing), vg("#2FA866", .2, .35), sw=2.8)
        for q in [tip] + fingers:
            s.line([wrist, q], "#0B4F31", 3.2)
        s.line([(0.16 * sd, 2.58), wrist], "#0B4F31", 4)
        s.shape(poly([(wrist[0] - .03 * sd, wrist[1] + .02), (wrist[0] + .02 * sd, wrist[1] + .03), (wrist[0] - .03 * sd, wrist[1] + .12)]), horn, sw=1.8)
    # green pole with a full-length gold scale wrap; gold-and-black grip
    s.pole(2.1, 6.6, 0.19, emerald)
    for (ya, yb) in [(2.55, 3.08), (4.45, 6.55)]:
        cid = D.gid("c")
        D.items.append(f'<clipPath id="{cid}"><rect x="{X(-0.19):.1f}" y="{Y(yb):.1f}" width="{X(0.38):.1f}" height="{(yb - ya) * S:.1f}"/></clipPath>')
        g = vg(gold, .35, .2)
        parts = []
        y = ya - 0.3
        while y < yb + 0.1:
            for row, dx in ((0.0, 0.0), (0.09, 0.065)):
                for i in range(5):
                    x = -0.3 + i * 0.13 + dx
                    yy = y + row + 0.22 * (x + 0.19) / 0.38
                    parts.append(f'<path d="{smooth([(x - .068, yy + .06, "c"), (x + .068, yy + .06, "c"), (x + .068, yy), (x, yy - .07, "c"), (x - .068, yy)])}" fill="{g}" stroke="{OUT}" stroke-width="1.8"/>')
            y += 0.44
        s.add(f'<g clip-path="url(#{cid})">{"".join(parts)}</g>')
        s.rect(-0.19, ya, 0.19, yb, "none")
    s.wrap(3.15, 4.35, 0.19, gold, "#1A1A1A", pitch=0.27, width=0.12)
    for y in (3.06, 4.44):
        s.band(y, 0.1, 0.21, gold)
    # end: a gold dragon claw, three talons, holding a glowing orb
    back = [(0.0, 6.72), (0.08, 7.0), (0.06, 7.24), (-0.04, 7.31), (-0.1, 7.24)]
    s.shape(taper(back, 0.13, 0.0), vg(goldd, .3, .3), sw=2.4)
    s.glow(circ(0, 7.0, 0.17), orb)
    dot(s, 0, 7.0, 0.17, lin([(0, lt(orb, .6)), (1, dk(orb, .2))], 0, 0, 0, 1), sw=SW)
    dot(s, -0.06, 7.06, 0.045, "#ffffff", sw=0)
    s.shape(smooth([(-0.24, 6.56, "c"), (0.24, 6.56, "c"), (0.26, 6.7), (0.14, 6.8), (0, 6.76), (-0.14, 6.8), (-0.26, 6.7)]), vg(gold, .35, .25), sw=2.6)
    for sd in (-1, 1):
        tl = [(0.16 * sd, 6.74), (0.3 * sd, 6.92), (0.28 * sd, 7.1), (0.12 * sd, 7.2)]
        s.shape(taper(tl, 0.15, 0.0), vg(gold, .35, .25), sw=2.4)
        s.shape(taper(tl[2:] + [(0.06 * sd, 7.19)], 0.07, 0.0), horn, sw=2)
    # the plate: gold rim, emerald scales; straight shoulders, then each side a row of overlapping rounded scale bumps
    # (a scalloped edge) tapering to a sharp point; a glowing emerald in the middle
    notches = [(0.86, 2.3), (0.92, 1.94), (0.87, 1.56), (0.74, 1.19), (0.56, 0.84), (0.36, 0.52), (0.14, 0.22), (0, 0)]
    bumps = [.38, .38, .38, .38, .38, .32, -.08]
    out = scallop(notches, bumps)
    s.shape(out, bladeg(gold, .35, .3))
    inner = scallop([(x * .84, 1.3 + (y - 1.3) * .84) for (x, y) in notches], bumps)
    sc = []
    gsc = vg(emerald, .3, .3)
    for r in range(14):
        y = 0.1 + r * 0.17
        off = 0.1 if r % 2 else 0.0
        for i in range(-6, 7):
            x = i * 0.2 + off
            sc.append(f'<path d="{smooth([(x - .11, y + .14, "c"), (x + .11, y + .14, "c"), (x + .11, y + .02), (x, y - .09, "c"), (x - .11, y + .02)])}" fill="{gsc}" stroke="{emeraldd}" stroke-width="2.2"/>')
            sc.append(f'<path d="M{P(x - .06, y + .04)} L{P(x - .02, y - .03)}" stroke="{emeraldl}" stroke-width="2.2" stroke-linecap="round" opacity=".8"/>')
    clipped(s, inner, f'<path d="{inner}" fill="{emeraldd}"/>' + "".join(sc) + f'<path d="{inner}" fill="{lin([(0, "#ffffff", .22), (0.5, "#ffffff", 0), (1, "#000000", .25)], 0, 0, 1, 1)}"/>')
    s.shape(inner, "none", sw=2.4)
    # the big glowing emerald in a gold bezel
    s.shape(poly([(0, 1.74), (0.3, 1.36), (0, 0.92), (-0.3, 1.36)]), vg(gold, .35, .25), sw=2.6)
    s.gem(0, 1.34, 0.4, 0.6, "#2EE88A", glow=emeraldl)
    strap(s, 2.3, 1.82, 0.26, 0.15, gold)
    # collar: a pile of gold coins
    coin_pile(s, 0, 2.28, 0.46, 0.38, coinc)
    s.gem(0.22, 2.52, 0.12, 0.15, ruby, sw=2)
    return s


DESIGNS = [t17, t19, t20, t21, t23]
