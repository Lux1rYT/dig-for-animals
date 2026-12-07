"""Concept batch 1, round 1: one shovel per rarity, new designs after Max's spear video (direction only, nothing copied).
Each keeps its tier, name and animal from the approved ladder (art/shovels_long/designs_*.py).
Round 1 (blind review): every head is a flat spade plate with straight shoulders, a socket strap and one clear
point, and each shovel has its own blade outline."""
from conceptlib import *


def t03():
    s = Sh(3, "Carrot Digger", "Common")
    wood, twine, jute, juted, orange, green, iron = "#D8A86A", "#C9A36A", "#C99A5A", "#7E5A30", "#F28C28", "#5DB23A", "#8A8D94"
    s.leaf(-0.06, 2.35, 100, 0.95, 0.30, "#4E9A31")
    s.leaf(0.06, 2.35, 80, 0.90, 0.28, "#4E9A31")
    s.pole(2.1, 6.72, 0.19, wood)
    s.wrap(3.15, 4.35, 0.19, jute, juted, pitch=0.26, width=0.11)
    for y in (2.62, 5.25, 6.45):
        s.band(y, 0.13, 0.23, twine)
    s.leaf(-0.12, 2.30, 148, 0.95, 0.30, green)
    s.leaf(-0.10, 2.33, 122, 0.85, 0.28, green)
    s.leaf(0.12, 2.30, 32, 0.95, 0.30, green)
    s.leaf(0.10, 2.33, 58, 0.85, 0.28, green)
    half = [(0, 2.15, "c"), (0.5, 2.15, "c"), (0.53, 1.72), (0.42, 1.0), (0.22, 0.4), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(orange))
    dish(s, half, orange, k=.8, cy=1.3)
    for (a, b, c) in [((-0.42, 1.68), (-0.3, 1.63), (-0.16, 1.69)), ((0.12, 1.3), (0.26, 1.25), (0.4, 1.31)),
                      ((-0.34, 0.95), (-0.22, 0.9), (-0.1, 0.96)), ((0.08, 0.6), (0.18, 0.56), (0.28, 0.6))]:
        s.curve([a, b, c], dk(orange, .35), 3.2)
    s.curve([(-0.44, 2.02), (-0.47, 1.5), (-0.34, 0.85)], "#ffffff", 4, op=.35)
    s.shape(poly([(-0.27, 1.95), (0.27, 1.95), (0.2, 2.48), (-0.2, 2.48)]), cylg(iron))
    strap(s, 2.0, 1.32, 0.3, 0.17, iron)
    s.shape(smooth([(0, 6.66, "c"), (0.22, 6.72), (0.24, 6.92), (0, 7.1), (-0.24, 6.92), (-0.22, 6.72)]), bladeg(dk(wood, .12)))
    s.leaf(0.0, 7.05, 65, 0.32, 0.13, green, rib=False)
    s.leaf(0.0, 7.05, 112, 0.30, 0.12, green, rib=False)
    return s


def t06():
    s = Sh(6, "Mole Claw", "Uncommon")
    fur, palm, claw, nose, wood, brass = "#8A6F63", "#F2A7A0", "#F6E9CB", "#FF8FA3", "#6B4A35", "#D9A441"
    s.pole(2.1, 6.68, 0.19, wood)
    s.wrap(3.15, 4.35, 0.19, claw, "#5A4038", pitch=0.30, width=0.12)
    for y in (4.72, 6.42):
        s.band(y, 0.12, 0.23, brass)
    half = [(0, 2.2, "c"), (0.72, 2.2, "c"), (0.76, 1.7), (0.6, 1.12), (0.42, 0.72), (0.3, 0.4, "c"), (0.16, 0.66, "c"), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(palm, .25, .22))
    g = cylg(claw)
    claws = f'<rect x="{X(-1):.1f}" y="{Y(1.0):.1f}" width="{X(2):.1f}" height="{1.2 * S:.1f}" fill="{g}"/>'
    claws += f'<path d="{smooth([(-0.9, 1.0), (-0.36, 0.9), (-0.16, 1.0), (0, 0.92), (0.16, 1.0), (0.36, 0.9), (0.9, 1.0)], closed=False)}" fill="none" stroke="{OUT}" stroke-width="2.6"/>'
    for sd in (-1, 1):
        claws += f'<path d="M{P(0.16 * sd, 0.66)} L{P(0.16 * sd, 0.99)}" stroke="{OUT}" stroke-width="2.6"/>'
    for (x0, x1) in [(-0.04, -0.02), (0.3, 0.3), (-0.48, -0.36)]:
        claws += f'<path d="M{P(x0, 0.86)} L{P(x1 * .9, 0.45)}" stroke="#ffffff" stroke-width="3" opacity=".6" stroke-linecap="round"/>'
    clipped(s, out, claws)
    s.shape(out, "none")
    s.shape(smooth([(-0.34, 1.52), (-0.2, 1.8), (0.2, 1.8), (0.34, 1.52), (0, 1.3)]), vg("#E2777F", .15, .1), sw=2.2, stroke=dk(palm, .45))
    for xb in (-0.4, 0, 0.4):
        s.shape(smooth([(xb - .08, 1.12), (xb, 1.21), (xb + .08, 1.12), (xb, 1.05)]), "#E2777F", sw=0)
    strap(s, 2.15, 1.82, 0.26, 0.15, brass)
    tuft = []
    n = 6
    for i in range(n):
        x = -0.5 + i * 1.0 / (n - 1)
        tuft.append((x, 2.6))
        if i < n - 1:
            tuft.append((x + 1.0 / (n - 1) / 2, 2.5))
    s.shape(smooth([(-0.58, 2.3)] + tuft + [(0.58, 2.3), (0.4, 2.12), (0, 2.1), (-0.4, 2.12)]), vg(fur, .25, .25))
    s.shape(smooth([(0, 6.62, "c"), (0.25, 6.7), (0.27, 6.92), (0, 7.06), (-0.27, 6.92), (-0.25, 6.7)]), vg(fur, .2, .3))
    for k in range(11):
        s.leaf(0.0, 6.98, 90 + k * 360 / 11, 0.24, 0.10, nose, rib=False, sw=2.2)
    s.shape(smooth([(-0.07, 6.98), (0, 7.05), (0.07, 6.98), (0, 6.91)]), dk(nose, .15), sw=2)
    for x in (-0.11, 0.11):
        s.add(f'<circle cx="{X(x):.1f}" cy="{Y(6.8):.1f}" r="3.2" fill="{OUT}"/>')
    return s


def t10():
    s = Sh(10, "Bumble Dipper", "Rare")
    yellow, black, wing, honey, amber = "#FFD21F", "#2B2B33", "#DDF2FF", "#F5A623", "#FFB300"
    for sd in (-1, 1):
        for (ang, L, W, by) in [(158, 0.9, 0.42, 2.38), (136, 1.3, 0.56, 2.5)]:
            a = ang if sd < 0 else 180 - ang
            s.leaf(0.15 * sd, by, a, L, W, wing, rib=False, fill=lin([(0, "#ffffff", .9), (1, wing, .65)], 0, 0, 1, 1))
            ra = math.radians(a)
            bx = 0.15 * sd
            s.line([(bx + math.cos(ra) * .1, by + math.sin(ra) * .1), (bx + math.cos(ra) * L * .8, by + math.sin(ra) * L * .8)], "#9CC8E6", 2.2)
    s.pole(2.1, 6.62, 0.19, honey)
    s.wrap(3.15, 4.35, 0.19, black, yellow, pitch=0.28, width=0.12)
    for y in (4.62, 5.4, 6.2):
        s.band(y, 0.12, 0.22, black)
    s.tube([(0.2, 6.78), (0.25, 6.6), (0.24, 6.38)], 0.07, amber)
    s.add(f'<circle cx="{X(0.24):.1f}" cy="{Y(6.33):.1f}" r="{0.08 * S:.1f}" fill="{amber}" stroke="{OUT}" stroke-width="{SW}"/>')
    for (y, w) in [(6.66, .22), (6.78, .27), (6.9, .27), (7.02, .22)]:
        s.rect(-w, y - .06, w, y + .06, cylg(honey), sw=2.6, rx=.05)
    s.shape(smooth([(-0.08, 7.08), (0, 7.2), (0.08, 7.08)]), cylg(honey), sw=2.6)
    half = [(0, 2.25, "c"), (0.66, 2.25, "c"), (0.76, 1.8), (0.64, 1.05), (0.34, 0.42), (0.08, 0.1), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, yellow, sw=0)
    stripes = "".join(f'<rect x="{X(-1):.1f}" y="{Y(b):.1f}" width="{X(2):.1f}" height="{(b - a) * S:.1f}" fill="{black}"/>' for a, b in [(1.48, 1.74), (0.95, 1.2), (-0.1, 0.46)])
    clipped(s, out, stripes)
    shade_over(s, out)
    s.shape(out, "none")
    s.line([(-0.07, 0.3), (0, 0.02)], "#ffffff", 3, op=.5)
    strap(s, 2.25, 1.8, 0.3, 0.2, "#D9A441")
    hexd = poly([(0.14 * math.cos(math.radians(30 + 60 * k)), 1.95 + 0.14 * math.sin(math.radians(30 + 60 * k))) for k in range(6)])
    s.glow(hexd, amber)
    s.shape(hexd, vg("#F08A00", .25, .15))
    s.add(f'<circle cx="{X(-0.05):.1f}" cy="{Y(2.0):.1f}" r="3" fill="#ffffff" opacity=".8"/>')
    s.star(0, 2.6, 0.36, 0.31, 18, yellow, sw=2.6)
    s.shape(smooth([(-0.28, 2.5), (0, 2.34), (0.28, 2.5), (0, 2.42)]), black, sw=0)
    s.add(f'<circle cx="{X(-0.1):.1f}" cy="{Y(2.72):.1f}" r="5" fill="#ffffff" opacity=".7"/>')
    return s


def t16():
    s = Sh(16, "Unicorn Horn", "Epic")
    white, pearl, lilac, gold, pink, mint, sky = "#FFFFFF", "#F7F2FF", "#C8A6FF", "#FFD45A", "#FF9AD5", "#8FF0C8", "#8ECBFF"
    for (c, pts) in [(mint, [(-0.1, 2.62), (-0.62, 2.7), (-1.02, 2.46), (-1.16, 2.02), (-1.08, 1.6), (-1.16, 1.2), (-1.06, 0.95)]),
                     (pink, [(-0.1, 2.55), (-0.56, 2.52), (-0.9, 2.22), (-1.0, 1.75), (-0.9, 1.35), (-0.98, 0.95), (-0.86, 0.66)]),
                     (sky, [(-0.1, 2.48), (0.5, 2.6), (0.88, 2.4), (1.0, 2.05), (0.92, 1.8)])]:
        s.tube(pts, 0.17, c)
    s.pole(2.1, 6.62, 0.19, white)
    s.wrap(2.2, 3.1, 0.19, gold, white, pitch=0.42, width=0.09)
    s.wrap(3.15, 4.35, 0.19, lilac, white, pitch=0.27, width=0.12)
    s.wrap(4.45, 6.6, 0.19, gold, white, pitch=0.42, width=0.09)
    for y in (3.1, 4.42):
        s.band(y, 0.1, 0.21, gold)
    for sd in (-1, 1):
        s.tube([(0.06 * sd, 5.95), (0.3 * sd, 6.05), (0.38 * sd, 5.78), (0.32 * sd, 5.55)], 0.08, pink)
        s.tube([(0.0, 6.0), (0.22 * sd, 6.18), (0.14 * sd, 6.32), (0.0, 6.05)], 0.09, pink, hi=False)
    s.add(f'<circle cx="0" cy="{Y(6.02):.1f}" r="{0.07 * S:.1f}" fill="{pink}" stroke="{OUT}" stroke-width="2.4"/>')
    half = [(0, 2.28, "c"), (0.74, 2.28, "c"), (0.76, 1.95), (0.5, 1.2), (0.22, 0.5), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, lin([(0, lilac), (0.22, pearl), (0.55, white), (1, dk(lilac, .1))]))
    grooves = "".join(f'<path d="M{P(-0.9, y)} L{P(0.9, y + 0.3)}" stroke="{gold}" stroke-width="7"/>' for y in (-0.1, 0.17, 0.44, 0.71, 0.98))
    clipped(s, out, grooves + f'<path d="{out}" fill="{lin([(0, "#ffffff", .3), (0.5, "#ffffff", 0), (1, "#000000", .22)], 0, 0, 1, 1)}"/>')
    s.shape(out, "none")
    s.glow(poly([(-0.06, 0.25), (0.06, 0.25), (0, 0)]), pink, small=True)
    for sd in (-1, 1):
        s.tube([(0.2 * sd, 2.02), (0.46 * sd, 2.06), (0.56 * sd, 1.86), (0.44 * sd, 1.74), (0.36 * sd, 1.84)], 0.06, gold, hi=False)
    s.star(0, 1.62, 0.25, 0.11, 5, gold, glow=pink)
    s.curve([(-0.6, 2.12), (-0.56, 1.75), (-0.4, 1.3)], "#ffffff", 4, op=.5)
    strap(s, 2.3, 1.95, 0.26, 0.15, gold)
    s.band(2.4, 0.16, 0.28, gold)
    knob = smooth([(0, 6.62, "c"), (0.2, 6.7), (0.23, 6.9), (0, 7.1), (-0.23, 6.9), (-0.2, 6.7)])
    s.shape(knob, bladeg(pearl, .2, .25))
    s.shape(poly([(-0.12, 7.05), (0.12, 7.05), (0, 7.22)]), vg(gold, .4, .2), sw=2.4)
    for (x, y, R) in [(-0.98, 3.0, .14), (0.95, 2.82, .12), (0.72, 0.6, .11)]:
        s.star(x, y, R, R * .42, 4, "#FFE680", sw=2.2)
    return s


def t18():
    s = Sh(18, "Frost Fang", "Legendary")
    ice, iced, white, blue, glow, fur = "#A6E9FF", "#7FD3F5", "#FFFFFF", "#3E6FB8", "#8FF6FF", "#F2F7FA"
    for (x, y, w, h) in [(-1.02, 1.55, .2, .5), (1.0, 1.15, .18, .42), (-0.82, 0.5, .15, .34)]:
        s.gem(x, y, w, h, iced, glow=glow)
    s.pole(2.1, 6.6, 0.19, blue)
    s.wrap(3.15, 4.35, 0.19, white, blue, pitch=0.28, width=0.12)
    s.wrap(4.7, 5.4, 0.19, ice, blue, pitch=0.3, width=0.09)
    for y in (4.55, 5.55, 6.45):
        s.band(y, 0.12, 0.22, ice)
    for (x, h, t) in [(-0.6, 0.38, -0.12), (-0.36, 0.55, -0.05), (0.36, 0.55, 0.05), (0.6, 0.38, 0.12)]:
        s.shape(poly([(x - 0.09, 2.45), (x + 0.09, 2.45), (x + t, 2.55 + h)]), bladeg(ice, .4, .25))
    half = [(0, 2.25, "c"), (0.84, 2.25, "c"), (0.88, 1.85), (0.56, 1.26), (0.22, 0.56), (0, 0, "c")]
    out = smooth(mirror(half))
    s.shape(out, bladeg(ice, .3, .3))
    s.add(f'<path d="{poly([(0, 2.25), (-0.84, 2.25), (-0.88, 1.85), (-0.56, 1.26), (-0.22, 0.56), (0, 0), (0, 1.45)])}" fill="#ffffff" opacity=".26"/>')
    for p in [(-0.88, 1.85), (0.88, 1.85), (-0.34, 0.9), (0.34, 0.9), (0, 0.1)]:
        s.line([(0, 1.45), p], lt(ice, .5), 2.0, op=.8)
    s.shape(out, "none")
    hexd = poly([(0.3 * math.cos(math.radians(60 * k)), 1.4 + 0.3 * math.sin(math.radians(60 * k))) for k in range(6)])
    s.glow(hexd, glow)
    for k in range(6):
        a = math.radians(90 + 60 * k)
        ux, uy = math.cos(a), math.sin(a)
        s.line([(0, 1.4), (ux * .3, 1.4 + uy * .3)], "#ffffff", 5)
        bx, by = ux * .17, 1.4 + uy * .17
        for da in (-50, 50):
            b = math.radians(90 + 60 * k + da)
            s.line([(bx, by), (bx + math.cos(b) * .09, by + math.sin(b) * .09)], "#ffffff", 3.5)
    strap(s, 2.25, 1.82, 0.28, 0.16, "#C9D6E4", rivet=glow)
    puffs = [(-0.62, 2.28, .17), (-0.34, 2.38, .21), (0, 2.42, .23), (0.34, 2.38, .21), (0.62, 2.28, .17), (-0.48, 2.2, .14), (0.48, 2.2, .14)]
    for (cx, cy, r) in puffs:
        s.add(f'<circle cx="{X(cx):.1f}" cy="{Y(cy):.1f}" r="{r * S + SW:.1f}" fill="{OUT}"/>')
    for (cx, cy, r) in puffs:
        s.add(f'<circle cx="{X(cx):.1f}" cy="{Y(cy):.1f}" r="{r * S:.1f}" fill="{vg(fur, .3, .14)}"/>')
    crystals = [[(-0.12, 6.62), (0.12, 6.62), (0.12, 7.02), (0, 7.28), (-0.12, 7.02)]]
    for ang, cx in ((24, -0.1), (-24, 0.1)):
        a = math.radians(ang)
        pts = [(-0.08, 6.6), (0.08, 6.6), (0.08, 6.88), (0, 7.05), (-0.08, 6.88)]
        crystals.insert(0, [(cx + x * math.cos(a) - (y - 6.6) * math.sin(a), 6.6 + x * math.sin(a) + (y - 6.6) * math.cos(a)) for x, y in pts])
    s.glow(poly(crystals[-1]), glow, small=True)
    for c in crystals:
        s.shape(poly(c), bladeg(ice, .4, .25))
    return s


def t22():
    s = Sh(22, "Thunderbird", "Mythic")
    navy, storm, feather, featherl, gold, cloud, zap = "#1E2A6E", "#3A4FA8", "#2B3F9E", "#5B7CFF", "#FFD23F", "#7C8BB8", "#FFF27A"
    bolt_small = [(0.0, 0.22), (-0.1, 0.02), (0.0, 0.02), (-0.06, -0.2), (0.1, 0.06), (0.0, 0.06), (0.06, 0.22)]
    for (bx, by, k) in [(-1.25, 1.65, 1.0), (1.28, 1.45, 1.0), (-1.05, 0.62, .8), (1.05, 0.5, .8)]:
        d = poly([(bx + x * k, by + y * k) for x, y in bolt_small])
        s.glow(d, zap, small=True)
        s.shape(d, gold, sw=2.4)
    for sd in (-1, 1):
        for (ang, L) in [(58, 0.9), (46, 1.12), (33, 1.3), (20, 1.4), (7, 1.38), (-6, 1.2)]:
            a = ang if sd > 0 else 180 - ang
            bx, by = 0.15 * sd, 2.45
            ra = math.radians(a)
            tx, ty = bx + math.cos(ra) * L, by + math.sin(ra) * L
            g = lin([(0, feather), (0.62, featherl), (0.66, gold), (1, lt(gold, .3))], X(bx), Y(by), X(tx), Y(ty), user=True)
            s.leaf(bx, by, a, L, 0.3, feather, rib=False, fill=g)
            s.line([(bx + math.cos(ra) * .1, by + math.sin(ra) * .1), (bx + math.cos(ra) * L * .6, by + math.sin(ra) * L * .6)], dk(feather, .3), 2.2)
    s.pole(2.1, 6.55, 0.19, navy)
    s.wrap(3.15, 4.35, 0.19, gold, navy, pitch=0.28, width=0.11)
    s.zigzag_wrap(4.6, 6.4, 0.19, gold, step=0.3, w=0.06)
    s.zigzag_wrap(2.75, 3.05, 0.19, gold, step=0.3, w=0.06)
    for y in (4.48, 6.5):
        s.band(y, 0.1, 0.22, gold)
    half = [(0, 2.2, "c"), (0.84, 2.42, "c"), (0.72, 1.72), (0.44, 0.86), (0, 0, "c")]
    bolt = [(0.12, 1.86), (-0.26, 1.12), (-0.02, 1.12), (-0.16, 0.42), (0.26, 1.24), (0.03, 1.24), (0.26, 1.86)]
    s.glow(poly(bolt), zap)
    outer = smooth(mirror(half)) + " " + poly(list(reversed(bolt)))
    s.shape(outer, bladeg(gold, .35, .3), extra='fill-rule="evenodd"')
    inner = smooth(mirror(scale_pts(half, .86, 0, 1.3))) + " " + poly(list(reversed(bolt)))
    s.shape(inner, bladeg(storm, .2, .35), sw=2.4, extra='fill-rule="evenodd"')
    s.add(f'<path d="{poly(bolt)}" fill="{zap}" opacity=".35"/>')
    s.shape(poly(bolt), "none", sw=2.4, stroke=gold)
    strap(s, 2.25, 1.9, 0.28, 0.16, gold)
    s.add(f'<circle cx="0" cy="{Y(2.62):.1f}" r="{0.3 * S:.1f}" fill="{vg(navy, .25, .2)}" stroke="{OUT}" stroke-width="{SW}"/>')
    s.shape(smooth([(-0.3, 2.68), (0, 2.98, "c"), (0.3, 2.68), (0, 2.8)]), feather, sw=2.2)
    s.shape(poly([(-0.13, 2.52), (0.13, 2.52), (0, 2.16)]), vg(gold, .4, .2), sw=2.6)
    for x in (-0.13, 0.13):
        e = smooth([(x - .07, 2.66), (x, 2.71), (x + .07, 2.66), (x, 2.61)])
        s.glow(e, zap, small=True)
        s.shape(e, zap, sw=2)
    clouds = [(-0.2, 6.82, .17), (0.2, 6.82, .17), (0, 6.95, .22), (-0.32, 6.72, .12), (0.32, 6.72, .12)]
    for (cx, cy, r) in clouds:
        s.add(f'<circle cx="{X(cx):.1f}" cy="{Y(cy):.1f}" r="{r * S + SW:.1f}" fill="{OUT}"/>')
    for (cx, cy, r) in clouds:
        s.add(f'<circle cx="{X(cx):.1f}" cy="{Y(cy):.1f}" r="{r * S:.1f}" fill="{vg(cloud, .3, .2)}"/>')
    sb = poly([(0.02 + x * .7, 6.5 + y * .7) for x, y in bolt_small])
    s.glow(sb, zap, small=True)
    s.shape(sb, gold, sw=2.2)
    return s


def t24():
    s = Sh(24, "Wild Crown", "Secret")
    gold, velvet, pearl, pink, crystal, ivory = "#F4C534", "#8A4FD8", "#FFF2DE", "#FF5FC8", "#FF7AD9", "#FFF6DF"
    rainbow = ["#FF7A9E", "#FFE95E", "#6CC4FF", "#7CF29A"]
    rx, ry, cy = 1.22, 0.3, 2.62

    def arc(front):
        a, b = ((rx, cy), (-rx, cy)) if front else ((-rx, cy), (rx, cy))
        return f"M{P(*a)} A{rx * S:.1f},{ry * S:.1f} 0 0 1 {P(*b)}"

    d = arc(False)
    s.add(f'<path d="{d}" fill="none" stroke="{gold}" stroke-width="16" opacity=".55" filter="url(#glowS)"/>', fx=True)
    s.add(f'<path d="{d}" fill="none" stroke="{OUT}" stroke-width="{0.08 * S + 2 * SW:.1f}"/>')
    s.add(f'<path d="{d}" fill="none" stroke="{gold}" stroke-width="{0.08 * S:.1f}"/>')
    for (x, y, c) in [(-1.26, 1.7, rainbow[0]), (1.26, 1.9, rainbow[2]), (-1.02, 0.66, rainbow[1]), (1.02, 0.55, rainbow[3]),
                      (-0.62, 3.55, rainbow[2]), (0.66, 3.45, rainbow[0])]:
        s.gem(x, y, 0.2, 0.3, c, glow=c)
    s.pole(2.1, 6.62, 0.19, velvet)
    s.wrap(2.3, 3.08, 0.19, gold, velvet, pitch=0.45, width=0.09)
    s.wrap(3.15, 4.35, 0.19, gold, pearl, pitch=0.26, width=0.11)
    s.wrap(4.45, 6.58, 0.19, gold, velvet, pitch=0.45, width=0.09)
    for y in (3.12, 4.42):
        s.band(y, 0.1, 0.21, gold)
    for sd in (-1, 1):
        s.tube([(0.28 * sd, 2.5), (0.52 * sd, 2.72), (0.74 * sd, 3.06), (0.84 * sd, 3.34)], 0.09, gold)
        s.tube([(0.56 * sd, 2.78), (0.48 * sd, 3.06)], 0.08, gold)
        s.tube([(0.72 * sd, 3.0), (0.98 * sd, 3.12)], 0.08, gold)
        s.leaf(0.24 * sd, 2.55, 90 - 18 * sd, 0.62, 0.2, rainbow[2 if sd > 0 else 0], rib=True)
    for sd in (-1, 1):
        s.tube([(0.7 * sd, 1.3), (0.98 * sd, 1.22), (1.1 * sd, 1.0), (1.06 * sd, 0.8)], 0.1, ivory)
    plA = [(0, 2.3, "c"), (0.6, 2.3, "c"), (1.02, 2.66, "c"), (0.88, 2.06, "c"), (0.8, 1.55), (0.52, 0.86), (0.18, 0.3), (0, 0, "c")]
    s.shape(smooth(mirror(plA)), bladeg(gold, .35, .3))
    for sd in (-1, 1):
        s.add(f'<circle cx="{X(1.02 * sd):.1f}" cy="{Y(2.66):.1f}" r="6" fill="{pearl}" stroke="{OUT}" stroke-width="2"/>')
    plB = [(0, 2.22, "c"), (0.62, 2.22, "c"), (0.68, 1.62), (0.46, 0.98), (0.17, 0.5), (0, 0.34, "c")]
    s.shape(smooth(mirror(plB)), bladeg(velvet, .25, .3), sw=2.8)
    gemC = [(0, 2.02, "c"), (0.46, 1.62, "c"), (0.3, 1.0, "c"), (0, 0.62, "c")]
    outC = poly(mirror(gemC))
    s.glow(outC, pink, op=.5)
    s.shape(outC, bladeg(crystal, .3, .25), sw=2.6)
    for q in [(-0.46, 1.62), (0.46, 1.62), (-0.3, 1.0), (0.3, 1.0)]:
        s.line([(0, 1.42), q], lt(crystal, .45), 2.0, op=.7)
    s.add(f'<path d="{poly([(0, 2.02), (-0.46, 1.62), (0, 1.42)])}" fill="#ffffff" opacity=".3"/>')
    paw = [smooth([(-0.2, 1.3), (0, 1.5), (0.2, 1.3), (0, 1.16)])]
    for (x, y) in [(-0.23, 1.6), (-0.08, 1.7), (0.08, 1.7), (0.23, 1.6)]:
        paw.append(smooth([(x - .06, y), (x, y + .08), (x + .06, y), (x, y - .08)]))
    for d in paw:
        s.glow(d, pink, small=True)
    for d in paw:
        s.shape(d, vg(pearl, .3, .1), sw=2.2)
    strap(s, 2.32, 2.02, 0.24, 0.14, gold)
    s.rect(-0.42, 2.3, 0.42, 2.54, vg(gold, .4, .25), rx=0.04)
    for (x, c) in [(-0.24, rainbow[2]), (0.0, pink), (0.24, rainbow[3])]:
        s.gem(x, 2.42, 0.13, 0.16, c, sw=2)
    for x in (-0.3, 0.3):
        s.shape(poly([(x - 0.08, 2.52), (x + 0.08, 2.52), (x, 2.78)]), vg(gold, .4, .2), sw=2.4)
        s.add(f'<circle cx="{X(x):.1f}" cy="{Y(2.8):.1f}" r="5" fill="{pearl}" stroke="{OUT}" stroke-width="2"/>')
    d = arc(True)
    s.add(f'<path d="{d}" fill="none" stroke="{OUT}" stroke-width="{0.08 * S + 2 * SW:.1f}"/>')
    s.add(f'<path d="{d}" fill="none" stroke="{gold}" stroke-width="{0.08 * S:.1f}"/>')
    s.shape(poly([(-0.2, 6.6), (0.2, 6.6), (0.26, 6.8), (-0.26, 6.8)]), cylg(gold))
    for x in (-0.22, 0.22):
        s.shape(poly([(x - 0.04, 6.78), (x + 0.04, 6.78), (x * 1.1, 6.98)]), gold, sw=2)
    s.gem(0, 7.04, 0.36, 0.5, pink, glow=pink)
    return s


DESIGNS = [t03, t06, t10, t16, t18, t22, t24]
