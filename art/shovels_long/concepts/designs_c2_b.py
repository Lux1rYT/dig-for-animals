"""Concept batch 2, group B: the Rares and Epics (tiers 9, 11, 12, 13, 14, 15), drawn from BRIEFS_batch2.md.
Same rules and style as the approved batch 1 (designs_c1.py): a flat plate with straight shoulders, a socket strap
and one clear point at x 0, y 0; the grip wrap clear; glow only on eyes, cores, gems and tips."""
from conceptlib import *


# ---------------------------------------------------------------------------------------------- helpers (this module)

def circ(s, x, y, r, fill, sw=SW, stroke=OUT, op=None):
    o = f' opacity="{op}"' if op is not None else ""
    s.add(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="{r * S:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{o}/>')


def ell_pts(cx, cy, rx, ry, tilt=0.0, n=14):
    t = math.radians(tilt)
    out = []
    for k in range(n):
        a = 2 * math.pi * k / n
        x, y = rx * math.cos(a), ry * math.sin(a)
        out.append((cx + x * math.cos(t) - y * math.sin(t), cy + x * math.sin(t) + y * math.cos(t)))
    return out


def ell(cx, cy, rx, ry, tilt=0.0, n=14):
    return smooth(ell_pts(cx, cy, rx, ry, tilt, n))


def xform(pts, ang=0.0, dx=0.0, dy=0.0, cx=0.0, cy=0.0, k=1.0):
    """Scale by k and rotate by ang degrees about (cx, cy), then move by (dx, dy). Keeps corner tags."""
    a = math.radians(ang)
    ca, sa = math.cos(a), math.sin(a)
    out = []
    for p in pts:
        x, y = (p[0] - cx) * k, (p[1] - cy) * k
        out.append((cx + x * ca - y * sa + dx, cy + x * sa + y * ca + dy) + tuple(p[2:]))
    return out


def local(base, ang, pts):
    """Points given along a direction (u forward, v to the left) from base, at angle ang degrees."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    nx, ny = -uy, ux
    return [(base[0] + ux * u + nx * v, base[1] + uy * u + ny * v) + tuple(p[2:]) for p in pts for (u, v) in [p[:2]]]


def flame_pts(base, ang, L, W, flick=1):
    loc = [(0, -0.45 * W), (0.35 * L, -0.56 * W), (0.7 * L, -0.26 * W), (L, flick * 0.42 * W, "c"), (0.72 * L, 0.3 * W),
           (0.4 * L, 0.54 * W), (0, 0.45 * W)]
    return local(base, ang, loc)


def puffs(s, items, fill):
    """Round puffs (fur, moss, foam): one joined dark outline, then the fills."""
    for (cx, cy, r) in items:
        s.add(f'<circle cx="{X(cx):.1f}" cy="{Y(cy):.1f}" r="{r * S + SW:.1f}" fill="{OUT}"/>')
    for (cx, cy, r) in items:
        s.add(f'<circle cx="{X(cx):.1f}" cy="{Y(cy):.1f}" r="{r * S:.1f}" fill="{fill}"/>')


def cr_sample(pts, n=10):
    """Sample an open Catmull-Rom curve through pts (a dense polyline)."""
    out = []
    m = len(pts)
    for i in range(m - 1):
        p0, p1, p2, p3 = pts[max(i - 1, 0)], pts[i], pts[i + 1], pts[min(i + 2, m - 1)]
        for j in range(n):
            t = j / n
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * (2 * p1[c] + (-p0[c] + p2[c]) * t + (2 * p0[c] - 5 * p1[c] + 4 * p2[c] - p3[c]) * t2
                                    + (-p0[c] + 3 * p1[c] - 3 * p2[c] + p3[c]) * t3) for c in (0, 1)))
    out.append(tuple(pts[-1][:2]))
    return out


def ring(s, x, y, r, w, c):
    """A round ring drawn as a cord."""
    s.add(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="{r * S:.1f}" fill="none" stroke="{OUT}" stroke-width="{w * S + 2 * SW:.1f}"/>')
    s.add(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="{r * S:.1f}" fill="none" stroke="{c}" stroke-width="{w * S:.1f}"/>')


# ------------------------------------------------------------------------------------------------------------- Rare

def t09():
    s = Sh(9, "Field Spade", "Rare")
    steel, steeld, brass, brassd = "#B4C1D1", "#8796AA", "#D9A441", "#B07E2A"
    leather, leatherd, polec = "#8B5A32", "#5E3A20", "#4A2E1C"
    helmet, helmetd, hatband, dial, red, cyan = "#E9DDB0", "#CDBE8C", "#6B4224", "#F4F1E6", "#E24B3B", "#7FF4FF"
    # the pole: dark leather, brass bands, a strap with a brass buckle, a leather strap grip
    s.pole(2.1, 6.62, 0.19, polec)
    s.wrap(3.15, 4.35, 0.19, leather, leatherd, pitch=0.30, width=0.15)
    s.band(5.08, 0.24, 0.215, leather)
    s.add(f'<rect x="{X(-0.1):.1f}" y="{Y(5.19):.1f}" width="{0.2 * S:.1f}" height="{0.22 * S:.1f}" fill="none" stroke="{OUT}" stroke-width="7"/>')
    s.add(f'<rect x="{X(-0.1):.1f}" y="{Y(5.19):.1f}" width="{0.2 * S:.1f}" height="{0.22 * S:.1f}" fill="none" stroke="{brass}" stroke-width="3.2"/>')
    s.line([(0, 4.98), (0, 5.12)], brassd, 2.6)
    for y in (2.98, 4.5, 5.72, 6.46):
        s.band(y, 0.1, 0.225, brass)
        for x in (-0.12, 0.12):
            s.add(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="2.2" fill="{lt(brass, .5)}" stroke="{OUT}" stroke-width="1.2"/>')
    # the plate: a trench spade (square, then straight to a sharp point), brass trim, a fold ridge down the middle
    half = [(0, 2.3, "c"), (0.8, 2.3, "c"), (0.82, 1.18, "c"), (0, 0, "c")]
    out = poly(mirror(half))
    s.shape(out, bladeg(brass, .35, .3))
    inner = scale_pts(mirror(half), 0.86, 0, 1.25)
    top_y, tip_y = inner[0][1], inner[3][1]
    left = [(0, top_y)] + sorted([p for p in inner if p[0] < 0], key=lambda q: -q[1]) + [(0, tip_y)]
    right = [(0, top_y)] + [p for p in inner if p[0] > 0] + [(0, tip_y)]
    s.shape(poly(left), lin([(0, lt(steel, .45)), (1, steel)], 0, 0, 1, 1), sw=2.2)
    s.shape(poly(right), lin([(0, steeld), (1, dk(steeld, .25))], 0, 0, 1, 1), sw=2.2)
    s.line([(-0.6, 1.08), (-0.04, 0.32)], "#ffffff", 3, op=.55)
    s.line([(0.6, 1.08), (0.04, 0.32)], lt(steeld, .3), 2.4, op=.7)
    s.line([(-0.035, 2.12), (-0.035, 0.24)], "#ffffff", 2.6, op=.6)
    for k, y in enumerate((1.98, 1.78, 1.58, 1.38, 1.18)):
        s.line([(-0.66, y), (-0.66 + (0.16 if k % 2 == 0 else 0.09), y)], dk(steeld, .35), 2.6)
    for x in (-0.55, -0.28, 0.28, 0.55):
        s.add(f'<circle cx="{X(x):.1f}" cy="{Y(2.228):.1f}" r="3.2" fill="{lt(brass, .45)}" stroke="{OUT}" stroke-width="1.6"/>')
    strap(s, 2.35, 1.55, 0.3, 0.17, brass)
    # the collar: a brass compass dial (the needle's tip glows cyan)
    s.band(2.36, 0.14, 0.25, brassd)
    cy = 2.66
    circ(s, 0, cy, 0.27, vg(brass, .35, .3))
    circ(s, 0, cy, 0.2, vg(dial, .1, .12), sw=2.2)
    for k in range(4):
        a = math.radians(90 * k)
        s.line([(0.15 * math.cos(a), cy + 0.15 * math.sin(a)), (0.19 * math.cos(a), cy + 0.19 * math.sin(a))], hatband, 2.4)
    nd = xform([(0, 0.17), (0.04, 0), (-0.04, 0)], -28, 0, cy)
    sd_ = xform([(0, -0.15), (0.04, 0), (-0.04, 0)], -28, 0, cy)
    s.shape(poly(sd_), "#3A3F4A", sw=1.8)
    s.shape(poly(nd), red, sw=1.8)
    tip = xform([(0, 0.17)], -28, 0, cy)[0]
    s.glow(ell(tip[0], tip[1], 0.08, 0.08), cyan)
    circ(s, tip[0], tip[1], 0.03, cyan, sw=1.4)
    circ(s, 0, cy, 0.03, brass, sw=1.6)
    # a safari helmet hung by a cord, on the right, below the grip
    hc, ha, hk = (0.9, 2.55), 0, 0.8
    s.tube([(0.19, 2.98), (0.46, 2.88), (0.72, 2.86), (0.9, 2.87)], 0.025, hatband, hi=False)
    brim = xform([(-0.42, 0.03), (-0.3, 0.08), (0, 0.1), (0.3, 0.08), (0.42, 0.03), (0.32, -0.05), (0, -0.08), (-0.32, -0.05)], ha, hc[0], hc[1], k=hk)
    dome = xform([(-0.27, 0.03, "c"), (-0.26, 0.19), (-0.18, 0.32), (0, 0.38), (0.18, 0.32), (0.26, 0.19), (0.27, 0.03, "c")], ha, hc[0], hc[1], k=hk)
    s.shape(smooth(brim), vg(helmetd, .15, .3))
    s.shape(smooth(dome), lin([(0, lt(helmet, .35)), (0.55, helmet), (1, dk(helmet, .22))], 0, 0, 1, 0.4))
    hb = xform([(-0.27, 0.04, "c"), (0.27, 0.04, "c"), (0.262, 0.12, "c"), (-0.262, 0.12, "c")], ha, hc[0], hc[1], k=hk)
    s.shape(poly(hb), hatband, sw=2)
    s.curve(xform([(-0.12, 0.33), (-0.18, 0.25), (-0.2, 0.17)], ha, hc[0], hc[1], k=hk), "#ffffff", 3, op=.55)
    btn = xform([(0, 0.39)], ha, hc[0], hc[1], k=hk)[0]
    circ(s, btn[0], btn[1], 0.04, helmetd, sw=1.8)
    # the end: a brass spyglass cap
    s.rect(-0.21, 6.58, 0.21, 6.74, cylg(brass), sw=2.6, rx=0.03)
    s.rect(-0.18, 6.74, 0.18, 6.9, cylg(leather), sw=2.6, rx=0.02)
    s.rect(-0.25, 6.9, 0.25, 7.08, cylg(brass), sw=2.6, rx=0.03)
    s.add(f'<path d="{ell(0, 7.08, 0.25, 0.07)}" fill="{brassd}" stroke="{OUT}" stroke-width="2.4"/>')
    s.add(f'<path d="{ell(0, 7.085, 0.17, 0.045)}" fill="#2B4A6E" stroke="{OUT}" stroke-width="1.6"/>')
    s.add(f'<path d="{ell(-0.06, 7.095, 0.05, 0.015)}" fill="#ffffff" opacity=".8"/>')
    return s


def t11():
    s = Sh(11, "Flamingo", "Rare")
    pink, pinkd, pinkl, black, white, beak, eye = "#FF7FB0", "#E0508A", "#FFB3D1", "#2B2B33", "#FFF4EA", "#FFE6C8", "#FFE45C"
    hib, hibd = "#FF4F7B", "#C8284F"
    # the pole: pink-and-white candy stripe, a pink grip
    s.pole(2.1, 6.62, 0.19, white)
    s.wrap(2.2, 3.05, 0.19, pink, white, pitch=0.4, width=0.13)
    s.wrap(3.15, 4.35, 0.19, pinkl, pinkd, pitch=0.27, width=0.12)
    s.wrap(4.45, 6.6, 0.19, pink, white, pitch=0.4, width=0.13)
    for y in (3.06, 4.44, 6.52):
        s.band(y, 0.09, 0.215, pinkd)
    # the plate: layered rows of rounded feathers (each row's outer tip is a bump in the side), a black feather tip
    half = [(0, 2.3, "c"), (0.86, 2.3, "c"), (0.93, 2.1), (0.92, 1.84), (0.86, 1.66, "c"), (0.86, 1.46), (0.8, 1.24), (0.7, 1.1, "c"),
            (0.65, 0.98), (0.55, 0.86), (0.42, 0.8, "c"), (0.28, 0.54), (0.12, 0.17), (0, 0, "c")]
    out = smooth(mirror(half))
    rows = [  # (centres, width, bottom y, colour) from the lowest row up; upper rows lie over lower ones
        ([-0.42, 0.0, 0.42], 0.47, 0.8, dk(pinkd, .08)),
        ([-0.57, -0.19, 0.19, 0.57], 0.4, 1.1, mix(pink, pinkd, .45)),
        ([-0.76, -0.38, 0.0, 0.38, 0.76], 0.4, 1.66, lt(pink, .08)),
    ]
    # the black feather tip, folded like #9: a lighter left half, a dark right half, a white highlight
    # (a dark pink base under the feathers, so no grey shows at the plate's sides)
    inner = f'<path d="{out}" fill="{dk(pinkd, .3)}"/>'
    inner += f'<path d="{poly([(-1.2, -0.2), (0, -0.2), (0, 0.95), (-1.2, 0.95)])}" fill="#6A6A7A"/>'
    inner += f'<path d="{poly([(0, -0.2), (1.2, -0.2), (1.2, 0.95), (0, 0.95)])}" fill="{black}"/>'
    inner += f'<path d="M{P(0, 0.9)} L{P(0, 0.02)}" stroke="{OUT}" stroke-width="2.2" stroke-linecap="round"/>'
    inner += f'<path d="M{P(-0.3, 0.7)} L{P(-0.04, 0.12)}" stroke="#ffffff" stroke-width="2.6" opacity=".5" stroke-linecap="round"/>'
    for (xs, w, yb, c) in rows:
        for x in xs:
            y0 = yb + 0.04 * abs(x)
            pts = [(x - w / 2, 2.4, "c"), (x + w / 2, 2.4, "c"), (x + w / 2, y0 + w * 0.6), (x + w * 0.24, y0 + 0.05), (x, y0),
                   (x - w * 0.24, y0 + 0.05), (x - w / 2, y0 + w * 0.6)]
            g = lin([(0, lt(c, .12)), (0.75, c), (1, dk(c, .14))], 0, 0, 0, 1)
            inner += f'<path d="{smooth(pts)}" fill="{g}"/>'
            arc = [(x - w / 2, y0 + w * 0.6), (x - w * 0.24, y0 + 0.05), (x, y0), (x + w * 0.24, y0 + 0.05), (x + w / 2, y0 + w * 0.6)]
            inner += f'<path d="{smooth(arc, closed=False)}" fill="none" stroke="{dk(c, .32)}" stroke-width="2.6"/>'
            inner += f'<path d="M{P(x, y0 + 0.06)} L{P(x + 0.01, y0 + 0.3)}" stroke="{dk(c, .22)}" stroke-width="2.2" opacity=".7" stroke-linecap="round"/>'
            hl = [(x - w * 0.3, y0 + 0.2), (x - w * 0.12, y0 + 0.1), (x + w * 0.06, y0 + 0.1)]
            inner += f'<path d="{smooth(hl, closed=False)}" fill="none" stroke="#ffffff" stroke-width="2.6" opacity=".45" stroke-linecap="round"/>'
    clipped(s, out, inner)
    s.shape(out, "none")
    s.curve([(-0.82, 2.18), (-0.84, 1.95), (-0.8, 1.72)], "#ffffff", 4, op=.4)
    strap(s, 2.35, 1.8, 0.28, 0.16, "#F2D7A0")
    # the collar: a pink feather ruff, and the flamingo's neck rising in an S to the right, head looking down
    for k, (ang, L) in enumerate([(165, 0.5), (140, 0.44), (112, 0.34), (68, 0.34), (40, 0.44), (15, 0.5)]):
        s.leaf(0.0, 2.38, ang, L, 0.2, pinkl if k % 2 else pink, rib=False, sw=2.4)
    s.tube([(0.12, 2.42), (0.44, 2.42), (0.7, 2.52), (0.76, 2.68), (0.64, 2.8), (0.62, 2.93), (0.76, 2.98)], 0.16, pink)
    head = ell_pts(0.83, 2.94, 0.16, 0.12, -10)
    s.shape(smooth(head), vg(pink, .25, .15))
    bk = [(0.9, 3.02, "c"), (1.0, 2.9), (1.02, 2.76, "c"), (0.98, 2.74), (0.92, 2.86, "c"), (0.86, 2.9, "c")]
    s.shape(smooth(bk), vg(beak, .2, .1), sw=2.6)
    tipb = [(1.02, 2.76, "c"), (1.0, 2.62), (0.92, 2.56, "c"), (0.95, 2.66), (0.92, 2.74, "c"), (0.98, 2.74, "c")]
    s.shape(smooth(tipb), black, sw=2.6)
    e = ell(0.84, 2.99, 0.035, 0.035)
    s.glow(ell(0.84, 2.99, 0.06, 0.06), eye, small=True)
    s.shape(e, eye, sw=1.8)
    s.add(f'<circle cx="{X(0.845):.1f}" cy="{Y(2.99):.1f}" r="1.3" fill="{OUT}"/>')
    s.band(2.38, 0.12, 0.24, pinkd)
    # the end: a hibiscus
    for k in range(5):
        a = 90 + 72 * k
        pet = local((0, 6.92), a, [(0, -0.06, "c"), (0.12, -0.12), (0.24, -0.1), (0.27, 0.0), (0.24, 0.1), (0.12, 0.12), (0, 0.06, "c")])
        s.shape(smooth(pet), lin([(0, hibd), (0.5, hib), (1, lt(hib, .3))], 0, 1, 0, 0) if k == 0 else vg(hib, .2, .2), sw=2.4)
    circ(s, 0, 6.92, 0.07, hibd, sw=2)
    s.tube([(0, 6.92), (0.02, 7.08), (0.06, 7.2)], 0.035, "#FFE066", hi=False)
    for (x, y) in [(0.06, 7.22), (0.1, 7.17), (0.02, 7.24)]:
        circ(s, x, y, 0.025, "#FFD21F", sw=1.4)
    return s


def t12():
    s = Sh(12, "Shark Bite", "Rare")
    blue, blued, white, black, steel, red, navy, rope, roped, cyan = "#5C8DBE", "#3F6C9C", "#F2F5F7", "#1B2430", "#D3DCE6", "#E24B3B", "#22345E", "#E3CFA2", "#A8834F", "#8FF6FF"
    gum, throat = "#D9657A", "#4A1424"
    # the dorsal fin rises behind the pole, on the right
    fin = [(-0.08, 2.3, "c"), (0.24, 2.52), (0.48, 2.84), (0.68, 3.06, "c"), (0.6, 2.82), (0.56, 2.56), (0.56, 2.3, "c")]
    s.shape(smooth(fin), bladeg(blue, .3, .3))
    s.curve([(0.1, 2.42), (0.32, 2.64), (0.5, 2.88)], "#ffffff", 3, op=.45)
    # the pole: navy with a white rope spiral, a rope grip, red bands
    s.pole(2.1, 6.6, 0.19, navy)
    s.wrap(3.15, 4.35, 0.19, rope, roped, pitch=0.2, width=0.09)
    s.wrap(4.55, 6.4, 0.19, white, navy, pitch=0.36, width=0.1)
    s.wrap(2.55, 2.98, 0.19, white, navy, pitch=0.36, width=0.1)
    for y in (3.04, 4.47, 6.48):
        s.band(y, 0.1, 0.22, red)
    # the plate: a shark's head, head on: straight shoulders, widest at the jaw, and a smooth outline down to one
    # snout point (the chin is the tip); the grinning mouth and its teeth sit inside the plate, not on the edge
    half = [(0, 2.3, "c"), (0.6, 2.3, "c"), (0.76, 2.02), (0.9, 1.62), (0.96, 1.22), (0.86, 0.92), (0.6, 0.68), (0.32, 0.37),
            (0.12, 0.14), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(blue, .28, .3))
    xs = [i / 20 for i in range(-20, 21)]
    belly_top = [(x, 1.55 - 0.16 * (x / 1.0) ** 2) for x in xs]
    belly = poly(belly_top + [(1.0, 0.9), (1.0, -0.1), (-1.0, -0.1), (-1.0, 0.9)])
    clipped(s, out, f'<path d="{belly}" fill="{vg(white, .1, .1)}"/>'
                    f'<path d="M{" L".join(P(*p) for p in belly_top)}" fill="none" stroke="{OUT}" stroke-width="2.4"/>')
    # the mouth: a wide grin across the white belly, a row of upper teeth pointing down and lower teeth pointing up
    mw = 0.58

    def up(x):
        return 0.84 + 0.24 * (abs(x) / mw) ** 2

    def lo(x):
        return 0.56 + 0.52 * (abs(x) / mw) ** 1.5

    mx = [mw * i / 24 for i in range(-24, 25)]
    mouth = poly([(x, up(x)) for x in mx] + [(x, lo(x)) for x in reversed(mx[1:-1])])
    s.shape(mouth, vg(throat, .18, .2), sw=2.6)
    inner = (f'<path d="{poly([(x, up(x) + 0.02) for x in mx] + [(x, up(x) - 0.06) for x in reversed(mx)])}" fill="{gum}"/>'
             f'<path d="{poly([(x, lo(x) + 0.05) for x in mx] + [(x, lo(x) - 0.02) for x in reversed(mx)])}" fill="{gum}"/>')
    teeth = []
    for (x, w, l) in [(0, .12, .15), (.15, .12, .14), (.3, .11, .12), (.43, .1, .09)]:
        for sd in ((1,) if x == 0 else (-1, 1)):
            cx = sd * x
            teeth.append((cx, w, up(cx) - l, [(cx - w / 2, up(cx - w / 2) + 0.03), (cx + w / 2, up(cx + w / 2) + 0.03)]))
    for (x, w, l) in [(.075, .11, .1), (.225, .1, .09), (.37, .09, .07)]:
        for sd in (-1, 1):
            cx = sd * x
            teeth.append((cx, w, lo(cx) + l, [(cx - w / 2, lo(cx - w / 2) - 0.03), (cx + w / 2, lo(cx + w / 2) - 0.03)]))
    for (cx, w, ty, (b1, b2)) in teeth:
        inner += f'<path d="{poly([b1, b2, (cx, ty)])}" fill="#ffffff" stroke="{OUT}" stroke-width="1.8" stroke-linejoin="round"/>'
        inner += f'<path d="{poly([((b1[0] + b2[0]) / 2, (b1[1] + b2[1]) / 2), b2, (cx, ty)])}" fill="#B9C6D4" opacity=".6"/>'
    clipped(s, mouth, inner)
    s.shape(mouth, "none", sw=2.6)
    shade_over(s, out)
    s.shape(out, "none")
    for sd in (-1, 1):
        s.add(f'<path d="{ell(sd * 0.17, 1.14, 0.035, 0.022, -25 * sd)}" fill="{dk(blue, .45)}"/>')
        for k in range(3):
            gx = sd * (0.6 + 0.07 * k)
            s.curve([(gx, 1.8 - 0.04 * k), (gx + sd * 0.03, 1.66 - 0.04 * k), (gx, 1.52 - 0.04 * k)], blued, 2.6)
    for sd in (-1, 1):
        ex, ey = sd * 0.42, 1.68
        s.shape(ell(ex, ey, 0.1, 0.11), black, sw=2.4)
        s.glow(ell(ex - 0.03, ey + 0.035, 0.05, 0.05), cyan, small=True)
        circ(s, ex - 0.03, ey + 0.035, 0.03, cyan, sw=0)
    s.curve([(-0.5, 2.16), (-0.62, 1.95), (-0.6, 1.84)], "#ffffff", 4, op=.35)
    strap(s, 2.35, 1.9, 0.28, 0.16, steel)
    # the collar: a rope ring
    s.wrap(2.3, 2.5, 0.27, rope, roped, pitch=0.12, width=0.055)
    # the end: a small anchor
    s.rect(-0.045, 6.62, 0.045, 7.17, cylg("#9AA9BA"), sw=2.4, rx=0.02)
    s.tube([(-0.27, 6.9), (-0.2, 6.71), (0, 6.63), (0.2, 6.71), (0.27, 6.9)], 0.06, "#9AA9BA", hi=False)
    for sd in (-1, 1):
        s.shape(poly([(sd * 0.27, 7.0), (sd * 0.2, 6.84), (sd * 0.36, 6.86)]), vg("#9AA9BA", .3, .2), sw=2.2)
    s.tube([(-0.19, 7.07), (0.19, 7.07)], 0.05, "#9AA9BA", hi=False)
    for sd in (-1, 1):
        circ(s, sd * 0.2, 7.07, 0.04, "#B8C4D2", sw=2)
    ring(s, 0, 7.235, 0.06, 0.03, "#9AA9BA")
    return s


# ------------------------------------------------------------------------------------------------------------- Epic

def t13():
    s = Sh(13, "Panda Bamboo", "Epic")
    white, black, pink, bamboo, bambood, leaf, glow = "#FAFAF5", "#2A2A30", "#FF9DB5", "#7CC242", "#5DA22E", "#4FA83A", "#B8FF7A"
    shoot = "#B9E06A"
    # floating: two small bamboo leaves
    s.leaf(-1.22, 0.6, 66, 0.55, 0.2, "#7CD44A")
    s.leaf(1.24, 1.2, 104, 0.55, 0.2, "#7CD44A")
    # the collar fan: bamboo leaves behind the head
    for (x, ang, L) in [(-0.12, 150, 0.72), (-0.2, 125, 0.6), (0.2, 55, 0.6), (0.12, 30, 0.72)]:
        s.leaf(x, 2.42, ang, L, 0.22, leaf)
    # the pole: bamboo with joints and a twig, a black-and-white grip
    s.pole(2.1, 6.55, 0.19, bamboo)
    s.wrap(3.15, 4.35, 0.19, black, white, pitch=0.28, width=0.12)
    for y in (2.66, 3.05, 4.47, 5.15, 5.85):
        s.band(y, 0.07, 0.215, bambood)
        s.line([(-0.12, y + 0.06), (0.12, y + 0.06)], lt(bamboo, .45), 2, op=.7)
    s.tube([(0.17, 5.42), (0.36, 5.56), (0.5, 5.78)], 0.045, bambood, hi=False)
    s.leaf(0.5, 5.78, 52, 0.34, 0.12, leaf, rib=False)
    s.leaf(0.5, 5.78, 8, 0.3, 0.11, leaf, rib=False)
    # the ears on the shoulder corners (behind the plate: they make bumps in the outline)
    for sd in (-1, 1):
        circ(s, sd * 0.74, 2.32, 0.28, vg(black, .25, .2))
        circ(s, sd * 0.74, 2.36, 0.13, "#4A4A55", sw=0)
    # the plate, in two layers: a bamboo-green back plate and the white panda face
    half = [(0, 2.27, "c"), (0.72, 2.27, "c"), (0.9, 2.02), (0.95, 1.46), (0.82, 0.86), (0.42, 0.44), (0.13, 0.15), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(bamboo, .25, .3))
    slats = "".join(f'<path d="M{P(x, 2.4)} L{P(x, -0.1)}" stroke="{dk(bamboo, .35)}" stroke-width="2.2"/>' for x in (-0.6, -0.3, 0.3, 0.6))
    clipped(s, out, slats)
    s.shape(out, "none")
    fh = scale_pts(half, 0.86, 0, 1.3)
    face = smooth(mirror(fh))
    s.shape(face, vg(white, .1, .1), sw=2.8)
    clipped(s, face, f'<path d="{face}" fill="{lin([(0, "#ffffff", .3), (0.5, "#ffffff", 0), (1, "#3A3A55", .22)], 0, 0, 1, 1)}"/>')
    for sd in (-1, 1):
        s.add(f'<path d="{ell(sd * 0.6, 0.98, 0.13, 0.075)}" fill="{pink}" opacity=".85"/>')
        s.shape(ell(sd * 0.36, 1.38, 0.17, 0.25, 35 * sd), black, sw=0)
        circ(s, sd * 0.34, 1.44, 0.085, white, sw=0)
        circ(s, sd * 0.34, 1.43, 0.05, black, sw=0)
        s.glow(ell(sd * 0.34 - 0.025, 1.46, 0.04, 0.04), glow, small=True)
        circ(s, sd * 0.34 - 0.025, 1.46, 0.022, glow, sw=0)
    s.shape(smooth([(-0.14, 0.86), (0, 0.9), (0.14, 0.86), (0.04, 0.72), (0, 0.7), (-0.04, 0.72)]), black, sw=2)
    s.add(f'<ellipse cx="{X(-0.04):.1f}" cy="{Y(0.85):.1f}" rx="3.5" ry="2" fill="#ffffff" opacity=".6"/>')
    s.curve([(0, 0.71), (0, 0.6)], black, 2.6)
    s.curve([(-0.13, 0.6), (-0.06, 0.55), (0, 0.6)], black, 2.6)
    s.curve([(0, 0.6), (0.06, 0.55), (0.13, 0.6)], black, 2.6)
    strap(s, 2.34, 1.92, 0.26, 0.15, bambood)
    s.band(2.38, 0.14, 0.27, bambood)
    s.line([(-0.18, 2.42), (0.18, 2.42)], lt(bamboo, .45), 2.4, op=.8)
    # the end: a bamboo shoot with two leaves
    sh_ = smooth([(-0.2, 6.52, "c"), (0.2, 6.52, "c"), (0.18, 6.78), (0.09, 7.06), (0, 7.28, "c"), (-0.09, 7.06), (-0.18, 6.78)])
    s.shape(sh_, cylg(shoot))
    for (y, w) in [(6.72, 0.18), (6.9, 0.14), (7.06, 0.09)]:
        s.curve([(-w, y), (0, y - 0.08), (w, y)], dk(shoot, .35), 2.2)
    s.leaf(0.08, 6.86, 22, 0.38, 0.13, leaf, rib=False)
    s.leaf(-0.07, 6.98, 152, 0.34, 0.12, leaf, rib=False)
    return s


def t14():
    s = Sh(14, "Stag Antler", "Epic")
    bronze, bronzed, bone, boned, wood, moss, leafc, amber, leather = "#D2A040", "#A87A26", "#EFE2C2", "#CDBB93", "#4E301C", "#4E9A3A", "#5DB23A", "#FFB43A", "#8B5A32"
    # floating: three small leaves
    for (x, y, a) in [(-1.22, 1.16, 84), (1.2, 0.7, 112), (-0.98, 0.3, 40)]:
        s.leaf(x, y, a, 0.36, 0.15, leafc)
    # the antlers: big, bone-coloured, branching up and out, glowing amber tips
    tips = []
    for sd in (-1, 1):
        beam = [(0.16 * sd, 2.48), (0.5 * sd, 2.62), (0.86 * sd, 2.86), (1.12 * sd, 3.2), (1.28 * sd, 3.6), (1.3 * sd, 4.0)]
        tines = [[(0.86 * sd, 2.86), (0.79 * sd, 3.12), (0.79 * sd, 3.4)],
                 [(1.12 * sd, 3.2), (1.3 * sd, 3.28), (1.37 * sd, 3.48)],
                 [(1.27 * sd, 3.58), (1.12 * sd, 3.84), (1.1 * sd, 4.2)],
                 [(0.5 * sd, 2.62), (0.76 * sd, 2.56), (1.0 * sd, 2.62)]]
        for t in tines:
            s.tube(t, 0.085, bone)
        s.tube(beam, 0.13, bone)
        tips += [beam[-1]] + [t[-1] for t in tines]
    for (x, y) in tips:
        s.glow(ell(x, y, 0.07, 0.07), amber, small=True)
        circ(s, x, y, 0.04, amber, sw=1.8)
    # the pole: dark wood, bronze bands, a green vine spiral, a leather-and-green grip
    s.pole(2.1, 6.58, 0.19, wood)
    s.wrap(3.15, 4.35, 0.19, leafc, leather, pitch=0.28, width=0.12)
    for y in (3.04, 4.47, 5.5, 6.48):
        s.band(y, 0.1, 0.22, bronze)
    vine = [(0.15 * math.sin((y - 4.6) / 0.42 * math.pi), y) for y in [4.6 + 0.07 * i for i in range(26)]]
    s.tube(vine, 0.05, moss, hi=False)
    for k in range(4):
        y = 4.6 + 0.42 * (k + 0.5)
        x = 0.15 * math.sin((y - 4.6) / 0.42 * math.pi)
        s.leaf(x, y, 25 if x > 0 else 155, 0.22, 0.1, leafc, rib=False, sw=2.2)
    # the plate: a bronze leaf with straight shoulders and square corners, almost straight sides, a serrated leaf
    # margin (small notches) and a long drawn-out point; an inner leaf layer with engraved veins
    side = [(0.86, 2.3), (0.9, 2.0), (0.92, 1.66), (0.85, 1.2), (0.6, 0.78), (0.3, 0.48), (0.12, 0.24), (0, 0)]
    curve = cr_sample(side, 12)
    acc = [0.0]
    for i in range(1, len(curve)):
        acc.append(acc[-1] + math.dist(curve[i], curve[i - 1]))
    L = acc[-1]

    def at(sv):
        for i in range(1, len(acc)):
            if acc[i] >= sv:
                t = (sv - acc[i - 1]) / max(acc[i] - acc[i - 1], 1e-9)
                p = (curve[i - 1][0] + (curve[i][0] - curve[i - 1][0]) * t, curve[i - 1][1] + (curve[i][1] - curve[i - 1][1]) * t)
                dx, dy = curve[i][0] - curve[i - 1][0], curve[i][1] - curve[i - 1][1]
                n = math.hypot(dx, dy) or 1
                return p, (-dy / n, dx / n)
        return curve[-1], (0, 0)

    pts = [(0, 2.3, "c"), (side[0][0], 2.3, "c")]
    s0, s1, nt = 0.16, L - 0.45, 10
    dk_ = (s1 - s0) / nt
    for i, sv in enumerate(acc):
        if 0 < sv < s0:
            pts.append(curve[i])
        elif sv >= s0:
            break
    for t_ in range(nt):
        a = s0 + t_ * dk_
        pa, _ = at(a)
        pp, nn = at(a + dk_ * 0.72)
        pts.append(pa + ("c",))
        pts.append((pp[0] + nn[0] * 0.05, pp[1] + nn[1] * 0.05, "c"))
    pts.append(at(s1)[0] + ("c",))
    for i, sv in enumerate(acc):
        if sv > s1 + 0.01:
            pts.append(curve[i])
    pts[-1] = (0, 0, "c")
    out = poly(mirror(pts))
    s.shape(out, bladeg(bronzed, .35, .3))
    ih = [(0, 2.3, "c")] + scale_pts(side, 1.0, 0, 0)[:-1] + [(0, 0, "c")]
    ih[1] = ih[1] + ("c",)
    inner = smooth(scale_pts(mirror(ih), 0.82, 0, 1.38))
    s.shape(inner, bladeg(bronze, .38, .25), sw=2.6)
    vd, vl = dk(bronze, .45), lt(bronze, .55)
    s.line([(0, 2.1), (0, 0.42)], vd, 3.4)
    s.line([(-0.03, 2.1), (-0.03, 0.42)], vl, 1.4, op=.8)
    for (yv, xe, ye) in [(1.85, 0.62, 2.08), (1.5, 0.66, 1.78), (1.15, 0.54, 1.42), (0.82, 0.36, 1.06)]:
        for sd in (-1, 1):
            s.curve([(0, yv), (sd * xe * 0.5, yv + (ye - yv) * 0.62), (sd * xe, ye)], vd, 2.8)
            s.curve([(0, yv + 0.03), (sd * xe * 0.5, yv + (ye - yv) * 0.62 + 0.03), (sd * xe, ye + 0.03)], vl, 1.2, op=.7)
    s.curve([(-0.7, 2.12), (-0.76, 1.78), (-0.66, 1.3)], "#ffffff", 4, op=.4)
    strap(s, 2.36, 1.98, 0.26, 0.15, bronze)
    # the collar: a green moss ring over a bronze band
    s.band(2.34, 0.14, 0.25, bronzed)
    puffs(s, [(-0.26, 2.47, .09), (-0.13, 2.52, .1), (0.0, 2.54, .1), (0.13, 2.52, .1), (0.26, 2.47, .09), (-0.18, 2.42, .08), (0.18, 2.42, .08)], vg(moss, .3, .2))
    for (x, y) in [(-0.14, 2.56), (0.06, 2.58), (0.2, 2.52)]:
        circ(s, x, y, 0.022, lt(moss, .5), sw=0)
    # the end: an acorn with a bronze cap
    s.shape(smooth([(-0.08, 6.56, "c"), (0.08, 6.56, "c"), (0.18, 6.72), (0.2, 6.9), (0.0, 6.98), (-0.2, 6.9), (-0.18, 6.72)]), lin([(0, "#7A4A22"), (0.3, "#C98A4B"), (1, "#6A3C1A")]))
    cap = smooth([(-0.24, 6.92, "c"), (0.24, 6.92, "c"), (0.22, 7.04), (0.12, 7.13), (0, 7.15), (-0.12, 7.13), (-0.22, 7.04)])
    s.shape(cap, vg(bronze, .3, .25))
    clipped(s, cap, "".join(f'<path d="M{P(x, 6.9)} L{P(x + 0.12, 7.18)}" stroke="{bronzed}" stroke-width="2"/>' for x in (-0.3, -0.18, -0.06, 0.06, 0.18))
            + "".join(f'<path d="M{P(x, 6.9)} L{P(x - 0.12, 7.18)}" stroke="{bronzed}" stroke-width="2"/>' for x in (-0.12, 0.0, 0.12, 0.24, 0.36)))
    s.shape(cap, "none")
    s.tube([(0, 7.14), (0.02, 7.24), (0.07, 7.29)], 0.04, "#7A4A22", hi=False)
    return s


def t15():
    s = Sh(15, "Lion's Mane", "Epic")
    gold, goldd, mane, maned, ruby, nose, muzzle, glow, red = "#FFC83D", "#E0A21F", "#F08A24", "#C4551A", "#E53950", "#5A2E1A", "#FFE6B0", "#FFB347", "#D8362F"
    flamey = "#FFD35A"
    # floating: two small flame tufts
    for (x, y, f) in [(-1.24, 1.9, 1), (1.26, 2.85, -1)]:
        s.shape(smooth(flame_pts((x, y), 90, 0.4, 0.22, f)), vg(mane, .25, .2), sw=2.6)
        s.shape(smooth(flame_pts((x, y + 0.03), 90, 0.24, 0.11, f)), flamey, sw=0)
    # the mane: a collar ruff of flame tufts round the pole base, ABOVE the shoulder line; the back row fans up behind
    # the pole, the front row lies over the plate's top edge; the plate's sides stay clean
    rc = (0, 2.2)

    def tuft(a, r0, L, W, c, core):
        ra = math.radians(a)
        base = (rc[0] + r0 * math.cos(ra), rc[1] + r0 * math.sin(ra))
        f = 1 if math.cos(ra) >= -1e-9 else -1
        s.shape(smooth(flame_pts(base, a, L, W, f)), bladeg(c, .3, .25))
        if core:
            s.shape(smooth(flame_pts((base[0] + math.cos(ra) * L * 0.3, base[1] + math.sin(ra) * L * 0.3), a, L * 0.5, W * 0.42, f)), flamey, sw=0)

    for (a, L) in [(24, 0.85), (44, 0.82), (64, 0.64)]:
        for ang in (a, 180 - a):
            tuft(ang, 0.2, L, 0.42, maned, False)
    tuft(90, 0.2, 0.62, 0.42, maned, False)
    # the pole: gold with a red spiral, a red-and-gold grip
    s.pole(2.1, 6.6, 0.19, gold)
    s.wrap(2.2, 3.05, 0.19, red, gold, pitch=0.42, width=0.1)
    s.wrap(3.15, 4.35, 0.19, red, gold, pitch=0.27, width=0.13)
    s.wrap(4.45, 6.6, 0.19, red, gold, pitch=0.42, width=0.1)
    for y in (3.06, 4.44, 6.5):
        s.band(y, 0.09, 0.215, goldd)
    # the plate: the golden lion face on a clean spade plate, straight shoulders, the chin is the point
    half = [(0, 2.2, "c"), (0.8, 2.2, "c"), (0.84, 1.92), (0.78, 1.34), (0.52, 0.7), (0.19, 0.18), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(gold, .35, .3))
    dish(s, half, gold, k=.8, cy=1.3, op=.45)
    for sd in (-1, 1):
        s.curve([(sd * 0.62, 1.2), (sd * 0.5, 0.86), (sd * 0.32, 0.56)], goldd, 3)
        s.curve([(sd * 0.14, 1.66), (sd * 0.3, 1.72), (sd * 0.46, 1.66)], dk(gold, .35), 3.2)
    s.shape(smooth([(0, 0.62), (0.1, 0.56), (0.0, 0.44), (-0.1, 0.56)]), vg(muzzle, .1, .15), sw=2.2)
    for sd in (-1, 1):
        circ(s, sd * 0.12, 0.78, 0.15, vg(muzzle, .2, .12), sw=2.4)
    for sd in (-1, 1):
        circ(s, sd * 0.12, 0.78, 0.15, vg(muzzle, .2, .12), sw=0)
        for (dx, dy) in [(0.1, 0.8), (0.17, 0.75), (0.15, 0.85)]:
            s.add(f'<circle cx="{X(sd * dx):.1f}" cy="{Y(dy):.1f}" r="2.1" fill="{dk(muzzle, .45)}"/>')
    s.curve([(0, 0.9), (0, 0.72)], nose, 2.6)
    s.shape(smooth([(-0.16, 1.06, "c"), (0.16, 1.06, "c"), (0.05, 0.9), (0, 0.88), (-0.05, 0.9)]), vg("#7A4A2A", .3, .2), sw=2.4)
    for sd in (-1, 1):
        e = smooth([(sd * 0.1, 1.5, "c"), (sd * 0.27, 1.62), (sd * 0.46, 1.54, "c"), (sd * 0.3, 1.42)])
        s.glow(e, glow)
        s.shape(e, vg("#FFC34D", .35, .1), sw=2.6)
        s.add(f'<ellipse cx="{X(sd * 0.29):.1f}" cy="{Y(1.52):.1f}" rx="2.8" ry="6" fill="{nose}"/>')
        s.add(f'<circle cx="{X(sd * 0.29 - 0.04):.1f}" cy="{Y(1.56):.1f}" r="2" fill="#ffffff" opacity=".85"/>')
    s.curve([(-0.64, 2.02), (-0.7, 1.8), (-0.62, 1.4)], "#ffffff", 4, op=.4)
    # the front row of the ruff, over the plate's top edge (the corners stay clear)
    for (a, L) in [(14, 0.58), (36, 0.62), (58, 0.6)]:
        for ang in (a, 180 - a):
            tuft(ang, 0.22, L, 0.34, mane, True)
    strap(s, 2.3, 1.86, 0.26, 0.15, goldd)
    s.gem(0, 1.76, 0.2, 0.24, ruby, glow=ruby)
    s.band(2.34, 0.14, 0.26, goldd)
    # the end: a small golden sun disc
    s.star(0, 6.98, 0.3, 0.2, 12, gold, rot=90)
    circ(s, 0, 6.98, 0.15, vg(lt(gold, .3), .3, .2), sw=2.4)
    s.add(f'<circle cx="{X(-0.05):.1f}" cy="{Y(7.03):.1f}" r="3" fill="#ffffff" opacity=".8"/>')
    return s


DESIGNS = [t09, t11, t12, t13, t14, t15]
