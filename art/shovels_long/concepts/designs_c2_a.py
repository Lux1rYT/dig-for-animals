"""Concept batch 2, group A: the Commons and Uncommons (tiers 1, 2, 4, 5, 7, 8), from BRIEFS_batch2.md.
Same rules and style as the approved batch 1 (designs_c1.py): a flat plate with straight shoulders, a socket strap
and one clear point at x 0, y 0; the grip wrap from y 3.15 to 4.35 at the pole radius; no glow below Rare.
Colours from the old 3D palettes (../designs_1.py, ../designs_2.py)."""
import random
from conceptlib import *


# ---------------------------------------------------------------------------------------------- local helpers

def circ(s, x, y, r, fill, sw=SW, stroke=OUT):
    s.add(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="{r * S:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>')


def oval(s, x, y, rx, ry, fill, ang=0.0, sw=SW, stroke=OUT, op=1.0):
    o = f' opacity="{op}"' if op < 1 else ""
    s.add(f'<ellipse cx="{X(x):.1f}" cy="{Y(y):.1f}" rx="{rx * S:.1f}" ry="{ry * S:.1f}" fill="{fill}" stroke="{stroke}" '
          f'stroke-width="{sw}" transform="rotate({-ang:.1f} {X(x):.1f} {Y(y):.1f})"{o}/>')


def puffs(s, items, c, l=.3, d=.14):
    """Round puffs merged into one cloud: all outlines first, then all fills."""
    for (x, y, r) in items:
        s.add(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="{r * S + SW:.1f}" fill="{OUT}"/>')
    for (x, y, r) in items:
        s.add(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="{r * S:.1f}" fill="{vg(c, l, d)}"/>')


def blob(cx, cy, r, n=7, seed=1, wob=0.28, sq=0.85):
    rnd = random.Random(seed)
    pts = []
    for k in range(n):
        a = 2 * math.pi * k / n + rnd.uniform(-.25, .25)
        rr = r * (1 + rnd.uniform(-wob, wob))
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a) * sq))
    return smooth(pts)


def hexd(cx, cy, r, rot=90):
    return poly([(cx + r * math.cos(math.radians(rot + 60 * k)), cy + r * math.sin(math.radians(rot + 60 * k))) for k in range(6)])


def ribbon(cpts, w0, w1, fork=0.0):
    """A cloth strip along a centre line, tapering w0 to w1; fork > 0 cuts a V into the end (a frayed rag end)."""
    n = len(cpts)
    L, R = [], []
    for i, (x, y) in enumerate(cpts):
        a, b = cpts[max(i - 1, 0)], cpts[min(i + 1, n - 1)]
        dx, dy = b[0] - a[0], b[1] - a[1]
        ln = math.hypot(dx, dy) or 1
        nx, ny = -dy / ln, dx / ln
        w = (w0 + (w1 - w0) * i / (n - 1)) / 2
        L.append((x + nx * w, y + ny * w))
        R.append((x - nx * w, y - ny * w))
    ex, ey = cpts[-1]
    px, py = cpts[-2]
    ln = math.hypot(ex - px, ey - py) or 1
    notch = (ex - (ex - px) / ln * fork, ey - (ey - py) / ln * fork, "c")
    pts = [L[0] + ("c",)] + L[1:-1] + [L[-1] + ("c",), notch, R[-1] + ("c",)] + list(reversed(R[1:-1])) + [R[0] + ("c",)]
    return smooth(pts)


def bez(p0, c1, c2, p3, t):
    u = 1 - t
    return (u ** 3 * p0[0] + 3 * u * u * t * c1[0] + 3 * u * t * t * c2[0] + t ** 3 * p3[0],
            u ** 3 * p0[1] + 3 * u * u * t * c1[1] + 3 * u * t * t * c2[1] + t ** 3 * p3[1])


def scallop_side(p0, c1, c2, p3, n, amp):
    """Points down one side along a cubic curve, with n outward scallops (cusps as corners): a shell's rim."""
    pts = []
    for k in range(2 * n + 1):
        t = k / (2 * n)
        x, y = bez(p0, c1, c2, p3, t)
        if k % 2:
            ax, ay = bez(p0, c1, c2, p3, max(t - .01, 0))
            bx, by = bez(p0, c1, c2, p3, min(t + .01, 1))
            dx, dy = bx - ax, by - ay
            ln = math.hypot(dx, dy) or 1
            pts.append((x + dy / ln * amp, y - dx / ln * amp))
        else:
            pts.append((x, y, "c"))
    return pts


def eye(s, x, y, r, c=OUT, hi=True):
    s.add(f'<ellipse cx="{X(x):.1f}" cy="{Y(y):.1f}" rx="{r * S:.1f}" ry="{r * 1.2 * S:.1f}" fill="{c}"/>')
    if hi:
        s.add(f'<circle cx="{X(x - r * .3):.1f}" cy="{Y(y + r * .45):.1f}" r="{r * .42 * S:.1f}" fill="#ffffff"/>')


# ------------------------------------------------------------------------------------------------------ Common

def t01():
    s = Sh(1, "Rusty Spade", "Common")
    rust, rustd, rustl, iron, wood, leather, leatherd, rag, ragd = (
        "#C96A3B", "#8E4326", "#EBA472", "#8A8D94", "#B9783E", "#8A5A36", "#4E2E18", "#4A86D6", "#3566AE")
    s.pole(2.1, 6.62, 0.19, wood)
    s.wrap(3.15, 4.35, 0.19, leather, leatherd, pitch=0.34, width=0.15)
    for y in (4.72, 6.4):
        s.band(y, 0.13, 0.23, iron)
    # a classic garden spade: straight shoulders, near-parallel sides, a soft U to the point, one chip rusted out
    half = [(0, 2.2, "c"), (0.7, 2.2, "c"), (0.72, 1.75), (0.68, 1.15), (0.5, 0.56), (0.24, 0.16), (0, 0, "c")]
    pts = mirror(half)
    i = pts.index((-0.5, 0.56)) + 1
    pts[i:i] = [(-0.575, 0.78, "c"), (-0.49, 0.87, "c"), (-0.625, 0.97, "c")]
    out = smooth(pts)
    s.shape(out, bladeg(rust, .22, .3))
    dish(s, half, rust, k=.74, cy=1.25, op=.35)
    inner = ""
    for (cx, cy, r, sd) in [(0.34, 1.5, .2, 3), (-0.3, 1.05, .16, 5), (0.16, 0.62, .11, 8)]:
        inner += f'<path d="{blob(cx, cy, r, seed=sd)}" fill="{rustd}" opacity=".8"/>'
    for (cx, cy, r) in [(0.48, 1.12, .03), (-0.12, 1.62, .025), (-0.4, 1.7, .03), (0.05, 1.18, .02), (0.36, 0.9, .022)]:
        inner += f'<circle cx="{X(cx):.1f}" cy="{Y(cy):.1f}" r="{r * S:.1f}" fill="{rustd}"/>'
    worn = smooth([(-0.74, 1.35), (-0.5, 0.56), (-0.24, 0.16), (0, 0, "c"), (0.24, 0.16), (0.5, 0.56), (0.74, 1.35)], closed=False)
    inner += f'<path d="{worn}" fill="none" stroke="{rustl}" stroke-width="20" opacity=".6"/>'
    clipped(s, out, inner)
    s.shape(out, "none")
    s.shape(poly([(-0.7, 2.2), (0.7, 2.2), (0.705, 2.08), (-0.705, 2.08)]), vg(rustd, .3, .1), sw=2.4)
    s.curve([(-0.58, 1.96), (-0.6, 1.45), (-0.42, 0.62)], "#ffffff", 4, op=.28)
    s.shape(poly([(-0.27, 1.95), (0.27, 1.95), (0.21, 2.5), (-0.21, 2.5)]), cylg(iron))
    s.add(f'<path d="{blob(0.12, 2.32, .06, seed=2)}" fill="{rustd}" opacity=".7"/>')
    strap(s, 2.0, 1.32, 0.3, 0.17, iron)
    circ(s, 0, 1.76, 0.045, lt(iron, .45), sw=2)
    # a blue rag tied under the collar, one end hanging to the right
    s.shape(ribbon([(0.26, 2.75), (0.39, 2.66), (0.46, 2.52), (0.49, 2.34)], 0.13, 0.16, fork=0.07), vg(rag, .2, .25), sw=2.6)
    s.shape(smooth([(-0.25, 2.85, "c"), (0.24, 2.87, "c"), (0.25, 2.66, "c"), (-0.24, 2.68, "c")]), vg(rag, .25, .2), sw=2.6)
    s.line([(-0.12, 2.83), (-0.08, 2.71)], ragd, 2.2)
    s.line([(0.06, 2.84), (0.1, 2.7)], ragd, 2.2)
    s.shape(blob(0.27, 2.76, 0.085, seed=4, wob=.15, sq=1), vg(ragd, .3, .15), sw=2.4)
    s.rect(-0.23, 6.56, 0.23, 6.78, cylg(iron), rx=0.03)
    s.shape(smooth([(-0.23, 6.76, "c"), (0.23, 6.76, "c"), (0.2, 6.88), (0, 6.96), (-0.2, 6.88)]), bladeg(iron, .3, .3), sw=2.6)
    return s


def t02():
    s = Sh(2, "Sandbox Scoop", "Common")
    red, yellow, yellowd, blue, white, crab, crabd, star, steel = (
        "#F2473F", "#FFD23F", "#E8B52A", "#3E8EF0", "#F4F8FF", "#FF7A3D", "#D9541F", "#FFC83D", "#A7B0BC")
    s.pole(2.1, 6.62, 0.19, yellow)
    s.wrap(3.15, 4.35, 0.19, blue, white, pitch=0.3, width=0.13)
    for y in (4.72, 6.42):
        s.band(y, 0.13, 0.23, blue)
    # a toy bucket scoop, the widest and shortest plate of the set: wide straight shoulders, near-straight sides, low
    # squarish bottom corners, a flat-ish bottom and a short sharp V tip; a raised inset border and a rolled rim on top
    half = [(0, 2.12, "c"), (0.95, 2.12, "c"), (0.95, 1.7), (0.935, 1.1), (0.91, 0.68), (0.865, 0.49), (0.73, 0.41),
            (0.25, 0.33, "c"), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(lt(red, .32), .3, .22))
    inn_half = [(0, 2.4, "c"), (0.86, 2.4, "c"), (0.86, 1.7), (0.845, 1.1), (0.82, 0.72), (0.785, 0.58), (0.68, 0.51),
                (0.215, 0.43, "c"), (0, 0.15, "c")]
    inn = smooth(mirror(inn_half))
    panel = f'<path d="{inn}" fill="{lin([(0, dk(red, .22)), (0.3, red), (1, lt(red, .1))], 0, 0, 0, 1)}" stroke="{dk(red, .5)}" stroke-width="2.2"/>'
    clipped(s, out, panel)
    # bucket shading: a lighter dip in the middle, a shadow under the rolled rim
    dish(s, half, red, k=.8, cy=1.3, op=.4)
    lip = f'<rect x="{X(-0.95):.1f}" y="{Y(2.12):.1f}" width="{1.9 * S:.1f}" height="{0.5 * S:.1f}" fill="{lin([(0, dk(red, .5), .8), (0.35, dk(red, .4), .4), (1, dk(red, .4), 0)], 0, 0, 0, 1)}"/>'
    clipped(s, inn, lip)
    s.shape(out, "none")
    s.curve([(-0.74, 1.8), (-0.76, 1.25), (-0.7, 0.72)], "#ffffff", 5, op=.45)
    s.add(f'<circle cx="{X(-0.62):.1f}" cy="{Y(0.6):.1f}" r="3.5" fill="#ffffff" opacity=".5"/>')
    # the rolled rim: a thick round lip across the whole top edge, a little proud of the sides like a bucket's
    s.rect(-0.99, 2.02, 0.99, 2.25, lin([(0, lt(red, .5)), (0.35, lt(red, .18)), (0.75, red), (1, dk(red, .35))], 0, 0, 0, 1), rx=0.1)
    s.line([(-0.86, 2.18), (0.5, 2.18)], "#ffffff", 3.4, op=.65)
    s.line([(-0.9, 2.06), (0.9, 2.06)], dk(red, .45), 2, op=.5)
    s.shape(poly([(-0.26, 2.0), (0.26, 2.0), (0.22, 2.48), (-0.22, 2.48)]), cylg(yellowd))
    strap(s, 2.05, 1.48, 0.28, 0.17, steel)
    # a little crab hugging the pole: legs, arms up with claws, two eye stalks
    for sd in (-1, 1):
        for (y0, x1, y1) in [(2.66, 0.43, 2.66), (2.6, 0.42, 2.52), (2.55, 0.36, 2.41)]:
            s.tube([(0.16 * sd, y0), (x1 * .8 * sd, y0 + .02), (x1 * sd, y1)], 0.045, crabd, hi=False)
        s.tube([(0.16 * sd, 2.72), (0.27 * sd, 2.82), (0.3 * sd, 2.9)], 0.06, crab, hi=False)
        for da in (-26, 26):
            a = 90 - 30 * sd + da
            s.leaf(0.3 * sd, 2.89, a, 0.2, 0.12, crab, rib=False, sw=2.4)
        s.line([(0.07 * sd, 2.76), (0.1 * sd, 2.92)], OUT, 3.2)
    oval(s, 0, 2.64, 0.25, 0.17, vg(crab, .3, .2), sw=SW)
    for sd in (-1, 1):
        circ(s, 0.1 * sd, 2.95, 0.05, OUT, sw=0)
        s.add(f'<circle cx="{X(0.1 * sd - 0.015):.1f}" cy="{Y(2.97):.1f}" r="1.6" fill="#ffffff"/>')
    s.curve([(-0.07, 2.62), (0, 2.58), (0.07, 2.62)], OUT, 2.4)
    # the star sits on a short yellow peg pushed into the pole top
    s.rect(-0.06, 6.55, 0.06, 6.8, cylg(yellowd), sw=2.4, rx=0.02)
    s.star(0, 6.84, 0.3, 0.14, 5, star)
    s.add(f'<circle cx="{X(-0.06):.1f}" cy="{Y(6.92):.1f}" r="3" fill="#ffffff" opacity=".7"/>')
    return s


def t04():
    s = Sh(4, "Bone Digger", "Common")
    tan, tand, brown, red, gold, bone, nose, wood, pink, muzzle, rope, roped, steel = (
        "#D9A066", "#9A6436", "#7A4A2A", "#E5383B", "#F4C534", "#F6ECD8", "#2B2118", "#A8693A", "#FF8FA3", "#F3D2A8", "#D9B98A", "#9C7A4E",
        "#A4ADB8")
    s.pole(2.1, 6.62, 0.19, wood)
    s.wrap(3.15, 4.35, 0.19, rope, roped, pitch=0.22, width=0.1)
    for y in (4.7, 6.44):
        s.band(y, 0.12, 0.23, red)
    # floppy ears: rooted behind the head above the shoulder line, folding over and hanging down outside the plate
    # with a gap, so the plate's straight top corners stay clear (the ears still widen the outline)
    for sd in (-1, 1):
        ear = [(0.26 * sd, 2.34), (0.3 * sd, 2.56), (0.5 * sd, 2.7), (0.8 * sd, 2.7), (1.02 * sd, 2.55), (1.15 * sd, 2.24),
               (1.2 * sd, 1.82), (1.21 * sd, 1.45), (1.14 * sd, 1.16), (1.0 * sd, 1.05), (0.87 * sd, 1.12), (0.82 * sd, 1.4),
               (0.83 * sd, 1.8), (0.84 * sd, 2.16), (0.77 * sd, 2.42), (0.6 * sd, 2.49), (0.42 * sd, 2.45)]
        s.shape(smooth(ear), bladeg(brown, .22, .3))
        s.curve([(0.6 * sd, 2.62), (0.9 * sd, 2.55), (1.02 * sd, 2.15), (1.03 * sd, 1.35)], dk(brown, .35), 3, op=.8)
        s.curve([(0.94 * sd, 1.9), (0.95 * sd, 1.5), (1.0 * sd, 1.2)], lt(brown, .3), 2.6, op=.6)
    # the face: straight shoulders, cheeks narrowing into the muzzle, the chin as the point
    half = [(0, 2.25, "c"), (0.64, 2.25, "c"), (0.67, 1.92), (0.6, 1.42), (0.48, 0.98), (0.4, 0.66), (0.28, 0.32), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(tan, .25, .28))
    inner = f'<ellipse cx="0" cy="{Y(0.5):.1f}" rx="{0.38 * S:.1f}" ry="{0.62 * S:.1f}" fill="{muzzle}" stroke="{dk(tan, .25)}" stroke-width="2.4"/>'
    inner += f'<path d="{blob(-0.3, 1.52, 0.17, seed=11, wob=.2)}" fill="{brown}"/>'
    clipped(s, out, inner)
    s.shape(out, "none")
    s.curve([(-0.55, 2.05), (-0.56, 1.6), (-0.42, 1.18)], "#ffffff", 4, op=.3)
    for sd in (-1, 1):
        eye(s, 0.28 * sd, 1.5, 0.075, nose)
        s.curve([(0.2 * sd, 1.7), (0.28 * sd, 1.74), (0.36 * sd, 1.7)], dk(tan, .45), 3)
    s.shape(smooth([(-0.14, 0.7), (0, 0.74), (0.14, 0.7), (0.06, 0.55), (0, 0.53), (-0.06, 0.55)]), vg(nose, .3, .1), sw=2.4)
    s.add(f'<ellipse cx="{X(-0.04):.1f}" cy="{Y(0.68):.1f}" rx="4" ry="2.5" fill="#ffffff" opacity=".6"/>')
    s.shape(smooth([(0.0, 0.47), (0.17, 0.47), (0.17, 0.3), (0.1, 0.22), (0.03, 0.3)]), vg(pink, .2, .2), sw=2.4)
    s.line([(0.1, 0.44), (0.1, 0.32)], dk(pink, .3), 2)
    s.curve([(0, 0.53), (0, 0.48)], OUT, 2.6)
    s.curve([(-0.15, 0.5), (-0.07, 0.45), (0, 0.48), (0.07, 0.45), (0.17, 0.5)], OUT, 2.6)
    s.shape(poly([(-0.25, 1.98), (0.25, 1.98), (0.21, 2.46), (-0.21, 2.46)]), cylg(steel))
    strap(s, 2.05, 1.66, 0.26, 0.15, steel)
    # a red dog collar with a gold tag
    s.rect(-0.3, 2.47, 0.3, 2.65, vg(red, .25, .2), rx=0.05)
    for x in (-0.18, 0.0, 0.18):
        s.add(f'<circle cx="{X(x):.1f}" cy="{Y(2.56):.1f}" r="2.6" fill="{gold}" stroke="{OUT}" stroke-width="1.4"/>')
    s.line([(0.12, 2.47), (0.14, 2.38)], OUT, 2.4)
    circ(s, 0.15, 2.3, 0.08, vg(gold, .35, .2), sw=2.4)
    # a white bone lying across the top of the pole (the bar sits on the pole top)
    knobs = [(sd * 0.34, 6.66 + dy, 0.085) for sd in (-1, 1) for dy in (-0.065, 0.065)]
    puffs(s, knobs, bone, .2, .12)
    s.rect(-0.34, 6.6, 0.34, 6.72, vg(bone, .2, .12), sw=0)
    s.line([(-0.31, 6.6), (0.31, 6.6)], OUT, SW, cap="butt")
    s.line([(-0.31, 6.72), (0.31, 6.72)], OUT, SW, cap="butt")
    s.line([(-0.26, 6.69), (0.2, 6.69)], "#ffffff", 2.4, op=.7)
    return s


# ---------------------------------------------------------------------------------------------------- Uncommon

def t05():
    s = Sh(5, "Duck Foot", "Uncommon")
    foot, footd, yellow, yellowd, claw, wood, beak = "#F7941D", "#C8650A", "#FFD84A", "#E8B92E", "#5A2E08", "#DDB07A", "#FF8A1E"
    s.pole(2.1, 6.6, 0.19, wood)
    s.wrap(3.15, 4.35, 0.19, foot, yellow, pitch=0.28, width=0.12)
    for y in (4.72, 6.4):
        s.band(y, 0.12, 0.23, foot)
    # a webbed foot: wide straight shoulders, near-straight sides, two short side toes with ROUND ends at the lower
    # corners, concave webbing scallops, and the long centre toe running down to the one point
    half = [(0, 2.25, "c"), (0.75, 2.25, "c"), (0.78, 2.0), (0.84, 1.5), (0.89, 1.15), (0.935, 0.95), (0.92, 0.82),
            (0.845, 0.745), (0.745, 0.745), (0.645, 0.815), (0.5, 0.95, "c"), (0.3, 0.6), (0.14, 0.25), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(foot, .28, .26))
    dish(s, half, foot, k=.7, cy=1.15, op=.35)
    # scaly ankle: two rows of small arcs across the top of the foot
    for (y, x0) in [(2.06, -0.6), (1.94, -0.51), (1.82, -0.6)]:
        x = x0
        while x <= -x0 + 1e-6:
            s.curve([(x - 0.09, y), (x - 0.06, y - 0.065), (x + 0.06, y - 0.065), (x + 0.09, y)], dk(foot, .25), 2.2, op=.5)
            x += 0.18
    tips = [(0, 0.14), (0.79, 0.84), (-0.79, 0.84)]
    for (tx, ty) in tips:
        s.curve([(0, 1.92), (tx * .45, (1.92 + ty) / 2 + .05), (tx, ty)], footd, 8, op=.85)
        s.curve([(-0.03, 1.88), (tx * .45 - .03, (1.92 + ty) / 2 + .07), (tx - .03 * (1 if tx >= 0 else -1), ty + .06)], lt(foot, .45), 2.4, op=.6)
    # faint web veins following the webbing scallops, and along the centre toe
    for sd in (-1, 1):
        s.curve([(0.5 * sd, 1.07), (0.64 * sd, 1.04), (0.76 * sd, 0.98)], dk(foot, .2), 2, op=.45)
        s.curve([(0.36 * sd, 1.22), (0.54 * sd, 1.2), (0.7 * sd, 1.13)], dk(foot, .2), 2, op=.4)
        s.curve([(0.3 * sd, 0.82), (0.2 * sd, 0.52), (0.1 * sd, 0.26)], dk(foot, .2), 2, op=.4)
    s.shape(out, "none")
    # tiny dark claws: a pointed one on the centre toe (the point), round blunt nails on the two side toes
    s.shape(poly([(-0.075, 0.17), (0.075, 0.17), (0, 0)]), vg(claw, .25, .1), sw=2.4)
    for sd in (-1, 1):
        oval(s, 0.8 * sd, 0.775, 0.065, 0.045, vg(claw, .25, .1), ang=-12 * sd, sw=2.4)
    s.curve([(-0.5, 2.08), (-0.56, 1.6), (-0.7, 1.05)], "#ffffff", 4, op=.3)
    strap(s, 2.2, 1.6, 0.26, 0.15, yellowd)
    # yellow duckling fluff at the collar
    puffs(s, [(-0.35, 2.32, .12), (-0.19, 2.43, .16), (0, 2.48, .18), (0.19, 2.43, .16), (0.35, 2.32, .12),
              (-0.24, 2.27, .11), (0.24, 2.27, .11), (0, 2.66, .11)], yellow)
    s.tube([(0.0, 2.72), (0.05, 2.86), (0.13, 2.84), (0.1, 2.78)], 0.04, yellowd, hi=False)
    # a duckling peeks out of the fluff: two eyes and a little orange bill
    for sd in (-1, 1):
        eye(s, 0.09 * sd, 2.56, 0.04)
    s.shape(smooth([(-0.1, 2.47, "c"), (0.1, 2.47, "c"), (0.05, 2.4), (0, 2.39), (-0.05, 2.4)]), vg(beak, .3, .15), sw=2.2)
    s.line([(-0.07, 2.445), (0.07, 2.445)], dk(beak, .35), 1.6)
    for sd in (-1, 1):
        s.add(f'<ellipse cx="{X(0.19 * sd):.1f}" cy="{Y(2.46):.1f}" rx="4" ry="2.4" fill="#FF9A9A" opacity=".55"/>')
    # a rubber-duck head for the end, sitting on the pole top
    circ(s, 0, 6.8, 0.22, vg(yellow, .3, .15))
    s.shape(smooth([(0.14, 6.84), (0.3, 6.85), (0.42, 6.78), (0.3, 6.7), (0.14, 6.73)]), vg(beak, .3, .15), sw=2.6)
    s.line([(0.18, 6.77), (0.38, 6.78)], dk(beak, .35), 2)
    eye(s, 0.07, 6.87, 0.04)
    s.add(f'<ellipse cx="{X(-0.02):.1f}" cy="{Y(6.76):.1f}" rx="5" ry="3" fill="#FF9A9A" opacity=".55"/>')
    s.tube([(-0.02, 7.0), (0.0, 7.1), (0.08, 7.1), (0.06, 7.04)], 0.035, yellowd, hi=False)
    return s


def t07():
    s = Sh(7, "Turtle Shell", "Uncommon")
    green, greenl, greend, tan, tand, wood = "#4FA24A", "#8BD177", "#2F6F33", "#E9D9A6", "#CDB97E", "#B9783E"
    s.pole(2.1, 6.6, 0.19, wood)
    s.wrap(3.15, 4.35, 0.19, green, tan, pitch=0.3, width=0.13)
    for y in (2.92, 4.72, 6.42):
        s.band(y, 0.12, 0.23, greend)
    # four small flippers peek out behind the shell, tucked in and angled down and back
    for sd in (-1, 1):
        for (x, y, rx, ry, a) in [(0.86, 1.76, 0.2, 0.11, -20), (0.7, 0.76, 0.2, 0.11, -52)]:
            oval(s, x * sd, y, rx, ry, vg(greenl, .2, .3), ang=a if sd > 0 else 180 - a)
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            circ(s, (x + 0.1 * ca) * sd, y + 0.1 * sa, 0.026, dk(greenl, .2), sw=0)
    # the shell: wide straight shoulders, tapering like a spade, a scalloped tan rim, the bottom scute as the point
    curve = ((0.8, 2.2), (0.98, 1.9), (0.88, 0.7), (0.22, 0.28))
    side = scallop_side(*curve, 6, 0.045)
    pts = [(0, 2.2, "c")] + side + [(0, 0, "c")]
    out = smooth(mirror(pts))
    s.shape(out, bladeg(tan, .25, .3))
    base = [(0, 2.2, "c"), (0.8, 2.2)] + [bez(*curve, t / 8) for t in range(1, 9)] + [(0, 0, "c")]
    inn_half = scale_pts(base, 0.84, 0, 1.16)
    inn = smooth(mirror(inn_half))
    seams = "".join(f'<path d="M{P(0, 1.16)} L{P(2.2 * math.cos(math.radians(a)), 1.16 + 2.2 * math.sin(math.radians(a)))}" stroke="{tand}" stroke-width="3"/>'
                    for a in range(-80, 260, 20) if not 70 < a < 110)
    clipped(s, out, seams)
    s.shape(inn, greend, sw=2.4)
    R, dxs, dys = 0.34, 0.34 * math.sqrt(3), 0.51
    cells = ""
    for row in range(4):
        y = 0.5 + row * dys
        xs = [0, dxs, -dxs] if row % 2 == 0 else [dxs / 2, -dxs / 2, 1.5 * dxs, -1.5 * dxs]
        for x in xs:
            cells += f'<path d="{hexd(x, y, 0.3)}" fill="{vg(green, .22, .22)}" stroke="{OUT}" stroke-width="2"/>'
            cells += f'<path d="{hexd(x, y, 0.14)}" fill="{lt(green, .32)}"/>'
    cells += f'<path d="{inn}" fill="{lin([(0, "#ffffff", .28), (0.5, "#ffffff", 0), (1, "#000000", .25)], 0, 0, 1, 1)}"/>'
    clipped(s, inn, cells)
    s.shape(inn, "none", sw=2.4)
    s.shape(out, "none")
    s.curve([(-0.7, 1.95), (-0.8, 1.45), (-0.68, 0.85)], "#ffffff", 4, op=.35)
    s.shape(poly([(-0.27, 2.1), (0.27, 2.1), (0.24, 2.34), (-0.24, 2.34)]), cylg(tand))
    strap(s, 2.16, 1.62, 0.26, 0.15, tand)
    # the turtle's head pokes up at the collar
    s.rect(-0.12, 2.3, 0.12, 2.48, vg(green, .2, .2), sw=2.6)
    s.shape(smooth([(0, 2.42), (0.25, 2.5), (0.27, 2.68), (0, 2.86), (-0.27, 2.68), (-0.25, 2.5)]), vg(greenl, .25, .25))
    for sd in (-1, 1):
        eye(s, 0.11 * sd, 2.68, 0.045)
    s.curve([(-0.08, 2.53), (0, 2.5), (0.08, 2.53)], OUT, 2.4)
    s.add(f'<circle cx="{X(0.18):.1f}" cy="{Y(2.78):.1f}" r="2.2" fill="{dk(greenl, .3)}"/>')
    # a small round shell for the end
    s.rect(-0.24, 6.56, 0.24, 6.66, cylg(tan), sw=2.4, rx=0.03)
    knob = smooth([(-0.25, 6.64, "c"), (0.25, 6.64, "c"), (0.25, 6.8), (0, 6.98), (-0.25, 6.8)])
    s.shape(knob, bladeg(green, .28, .25))
    s.add(f'<path d="{hexd(0, 6.8, 0.1)}" fill="{lt(green, .32)}" stroke="{OUT}" stroke-width="1.8"/>')
    for sd in (-1, 1):
        s.line([(0.1 * sd, 6.8), (0.22 * sd, 6.76)], OUT, 1.8)
    return s


def t08():
    s = Sh(8, "Beaver Paddle", "Uncommon")
    tail, taild, fur, furd, teeth, nose, log, logd, logl, leaf, twine, twined, strapc = (
        "#6B4632", "#3A2418", "#C8792F", "#9A5A1E", "#FFF6E0", "#3A2418", "#9A6B43", "#6E4A2C", "#E2BC88", "#5DB23A", "#C9A36A", "#7E5A30", "#A4ADB8")
    # the pole is a log: bark streaks, two knots, a twig with a leaf on one side
    s.pole(2.1, 6.6, 0.19, log)
    for (x, y0, y1) in [(-0.09, 4.5, 5.3), (0.07, 4.9, 6.1), (-0.04, 5.6, 6.45), (0.1, 2.3, 2.95), (-0.08, 2.5, 3.05)]:
        s.line([(x, y0), (x + 0.01, y1)], logd, 2.4, op=.75)
    for (x, y) in [(-0.05, 5.0), (0.06, 5.95)]:
        oval(s, x, y, 0.07, 0.1, logd, sw=2)
        oval(s, x, y, 0.03, 0.05, logl, sw=0)
    s.tube([(0.16, 5.3), (0.36, 5.45), (0.5, 5.7)], 0.07, logd, hi=False)
    s.leaf(0.5, 5.68, 62, 0.34, 0.16, leaf)
    s.leaf(0.36, 5.46, -15, 0.22, 0.11, leaf, rib=False)
    s.wrap(3.15, 4.35, 0.19, twine, twined, pitch=0.22, width=0.1)
    # the tail: straight shoulders with clear corners on a narrow root, swelling into a flat paddle widest in its upper
    # half, then tapering like a spade to a sharp point; a lighter rim runs round the scaly middle
    half = [(0, 2.3, "c"), (0.74, 2.3, "c"), (0.745, 2.14), (0.8, 1.93), (0.87, 1.62), (0.89, 1.28), (0.83, 0.95),
            (0.66, 0.62), (0.4, 0.33), (0.14, 0.13), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(lt(tail, .3), .2, .3))
    inn = smooth(scale_pts(mirror(half), 0.885, 0, 1.2))
    hatch = f'<path d="{inn}" fill="{bladeg(tail, .22, .3)}"/>'
    for k in range(-10, 11):  # a checker of lighter diamond scales between the crosshatch lines
        for m in range(-2, 22):
            if (k + m) % 2:
                continue
            c1, c2 = (k + .5) * 0.27, (m + .5) * 0.27
            cy, cx = (c1 + c2) / 2, (c2 - c1) / 1.5
            if abs(cx) > 1 or not -0.2 < cy < 2.5:
                continue
            hatch += f'<path d="{poly([(cx, cy + .135), (cx + .18, cy), (cx, cy - .135), (cx - .18, cy)])}" fill="{lt(tail, .22)}" opacity=".55"/>'
    for k in range(-11, 12):
        c = k * 0.27
        hatch += f'<path d="M{P(-1.2, c - 0.9)} L{P(1.2, c + 0.9)}" stroke="{taild}" stroke-width="2.6" opacity=".85"/>'
        hatch += f'<path d="M{P(-1.2, c + 0.9)} L{P(1.2, c - 0.9)}" stroke="{taild}" stroke-width="2.6" opacity=".85"/>'
    clipped(s, inn, hatch)
    s.shape(inn, "none", sw=2.2, stroke=taild)
    shade_over(s, out)
    s.shape(out, "none")
    # little pale wood chips stuck on the tail's rim
    for (cx, cy, a, sd) in [(-0.74, 1.72, 20, 1), (0.62, 0.82, -35, 2), (0.62, 2.13, 10, 3)]:
        ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
        pts = [(-0.075, -0.035), (0.06, -0.045), (0.08, 0.025), (-0.05, 0.045)]
        s.shape(poly([(cx + x * ca - y * sa, cy + x * sa + y * ca) for (x, y) in pts]), vg(logl, .3, .2), sw=2)
    s.curve([(-0.5, 1.98), (-0.66, 1.4), (-0.55, 0.78)], "#ffffff", 4, op=.3)
    strap(s, 2.3, 1.52, 0.26, 0.15, strapc)
    # the beaver at the collar: a fur ruff, two little ears, eyes, a nose, two big buck teeth over the plate's top;
    # a chewed twig with a leaf tucked into the fur on the left, and two wood chips caught in it
    s.tube([(-0.18, 2.6), (-0.42, 2.72), (-0.62, 2.9)], 0.06, logd, hi=False)
    s.tube([(-0.5, 2.79), (-0.6, 2.72)], 0.04, logd, hi=False)
    s.leaf(-0.62, 2.89, 128, 0.3, 0.15, leaf)
    s.leaf(-0.6, 2.72, 200, 0.2, 0.1, leaf, rib=False)
    for sd in (-1, 1):
        circ(s, 0.31 * sd, 2.86, 0.08, vg(furd, .25, .2), sw=2.6)
    tufts = []
    n = 12
    for k in range(2 * n):
        a = math.radians(90 + k * 180 / n)
        f = 1.0 if k % 2 == 0 else 0.84
        tufts.append((0.43 * f * math.cos(a), 2.62 + 0.29 * f * math.sin(a)) + (("c",) if k % 2 == 0 else ()))
    s.shape(smooth(tufts), vg(fur, .28, .25))
    s.add(f'<ellipse cx="0" cy="{Y(2.5):.1f}" rx="{0.2 * S:.1f}" ry="{0.11 * S:.1f}" fill="{lt(fur, .35)}"/>')
    for sd in (-1, 1):
        s.rect(0.005 if sd > 0 else -0.145, 2.1, 0.145 if sd > 0 else -0.005, 2.44, vg(teeth, .1, .12), sw=2.4, rx=0.035)
    s.add(f'<rect x="{X(-0.12):.1f}" y="{Y(2.4):.1f}" width="{0.04 * S:.1f}" height="{0.22 * S:.1f}" fill="#ffffff" opacity=".7"/>')
    s.curve([(-0.13, 2.47), (-0.06, 2.43), (0, 2.46), (0.06, 2.43), (0.13, 2.47)], OUT, 2.4)
    s.shape(smooth([(-0.07, 2.56), (0, 2.59), (0.07, 2.56), (0, 2.49)]), nose, sw=2)
    for sd in (-1, 1):
        eye(s, 0.16 * sd, 2.7, 0.05)
        for dy in (0.03, -0.03):
            s.line([(0.12 * sd, 2.53 + dy), (0.3 * sd, 2.55 + dy * 2.2)], OUT, 1.6, op=.7)
    for (cx, cy, a) in [(0.33, 2.42, 25), (-0.36, 2.44, -20)]:
        ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
        pts = [(-0.07, -0.03), (0.055, -0.04), (0.075, 0.025), (-0.045, 0.04)]
        s.shape(poly([(cx + x * ca - y * sa, cy + x * sa + y * ca) for (x, y) in pts]), vg(logl, .3, .2), sw=2)
    # a chewed log end: a pencil-tip cone with bite notches
    s.rect(-0.21, 6.52, 0.21, 6.64, cylg(logd), sw=2.6, rx=0.03)
    cone = [(-0.21, 6.62, "c"), (0.21, 6.62, "c"), (0.19, 6.74, "c"), (0.09, 6.78), (0.14, 6.88, "c"), (0.05, 6.93), (0.08, 7.02, "c"),
            (0, 7.14, "c"), (-0.07, 7.0, "c"), (-0.05, 6.94), (-0.12, 6.85, "c"), (-0.1, 6.79), (-0.19, 6.72, "c")]
    s.shape(smooth(cone), bladeg(logl, .2, .25), sw=2.6)
    for (x0, y0, x1, y1) in [(-0.1, 6.66, -0.04, 6.9), (0.06, 6.66, 0.03, 6.95), (0.13, 6.66, 0.09, 6.76)]:
        s.line([(x0, y0), (x1, y1)], dk(logl, .3), 2, op=.7)
    return s


DESIGNS = [t01, t02, t04, t05, t07, t08]
