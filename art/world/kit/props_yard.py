"""Dig for Animals: the upgrade stand's loose things (concept sheet 13): the blueprint and its rolls, the crystals,
the brazier with its fire, the water bucket, the wire roll and coil, the stack of plates and the green bottle.

Every prop is built in BRICK studs at the origin (base on z = 0, front toward -Y, upright), like props_common.py.
One or two outline forms per prop; fire is two Neon meshes (GlowOrange, GlowYellow). PROPS at the bottom lists
them for preview_props.py.
"""
import math

import kit_config as C
from brickkit import col, move, rot

THIN = C.OUTLINE["width_small"]
COLOURS = {}  # every colour used here is already in kit_config.PALETTE


# ---------------------------------------------------------------------------------------------- blueprint
def blueprint(p, cls="Props", length=4.0, width=3.0, roll=0.75, sheet=0.12, line=0.1):
    """An open plan lying flat, its long side along X, the left end rolled up; pale line work, no text.
    Returns the height of the roll."""
    r = roll / 2
    x0, x1, hw = -length / 2, length / 2, width / 2
    xr = x0 + r  # the roll's axis
    edge = 0.11
    p.flat([(xr, -hw), (x1, -hw), (x1, hw), (xr, hw)], sheet * 0.6, col("blueprint_dark"), cls, z=sheet * 0.3, bevel=0.0, hull_w=THIN)
    xs = xr + C.COPLANAR["nudge"]  # the light sheet starts a nudge right of the dark one's end (both under the roll)
    p.flat([(xs, -hw + edge), (x1 - edge, -hw + edge), (x1 - edge, hw - edge), (xs, hw - edge)], sheet, col("blueprint"), cls, z=sheet / 2, bevel=0.0, hull=False)
    n = 8
    p.tube([(xr, -hw - 0.05, r), (xr, hw + 0.05, r)], r, [col("blueprint")] * n + [col("blueprint_dark")] * (2 * n), cls, n=n, hull_w=THIN)
    p.tube([(xr, -hw - 0.08, r), (xr, hw + 0.08, r)], r * 0.42, col("blueprint_line"), cls, n=6, hull=False)  # the paper's core

    stag = C.COPLANAR["stagger"]

    def strip(xa, ya, xb, yb):
        # a line stops a stagger short inside the line it runs into, and the lines along Y stand a stagger higher than
        # those along X: where two cross or meet, none of their faces share a plane
        along_y = xa == xb
        trim = line - 2 * stag
        size = (line, abs(yb - ya) + trim, 0.08 + stag) if along_y else (abs(xb - xa) + trim, line, 0.08)
        p.box(((xa + xb) / 2, (ya + yb) / 2, sheet + 0.01 + (stag / 2 if along_y else 0.0)), size, col("blueprint_line"), cls, bevel=0.0, hull=False)

    a, b = xr + roll * 0.5 + 0.3, x1 - 0.4  # the drawing's left and right
    span = b - a
    y0, y1 = -hw + 0.4, hw - 0.4
    ym = y0 + (y1 - y0) * 0.62
    for xa, ya, xb, yb in ((a, y0, b, y0), (a, ym, b, ym), (a, y0, a, ym), (b, y0, b, ym),  # the big room
                           (a + span * 0.45, y0, a + span * 0.45, ym),  # a wall across it
                           (a + span * 0.45, y0 + (ym - y0) * 0.5, b, y0 + (ym - y0) * 0.5),  # a smaller room
                           (a, y1, b, y1), (a, y1 - 0.14, a, y1 + 0.14), (b, y1 - 0.14, b, y1 + 0.14)):  # a measure line
        strip(xa, ya, xb, yb)
    return roll


def blueprint_roll(p, cls="Props", d=0.8, h=2.5):
    """A rolled plan standing upright. Returns its height."""
    r, n = d / 2, 8
    p.tube([(0, 0, 0), (0, 0, h)], r, [col("blueprint")] * (3 * n), cls, n=n, hull_w=THIN)
    p.tube([(0, 0, h - 0.12), (0, 0, h + 0.03)], r * 0.6, col("blueprint_dark"), cls, n=n, hull=False)  # the hollow end
    p.tube([(0, 0, h - 0.1), (0, 0, h + 0.07)], r * 0.22, col("blueprint_line"), cls, n=5, hull=False)
    p.tube([(0, 0, h * 0.56), (0, 0, h * 0.56 + 0.22)], r + 0.04, col("blueprint_line"), cls, n=n, hull=False)  # a paper band holds it shut
    with p.at(rot("Z", 28)):  # the edge of the paper down the side
        p.box((0, -r * math.cos(math.pi / n) - 0.005, h / 2), (0.09, 0.08, h - 0.16), col("blueprint_dark"), cls, bevel=0.0, hull=False)
    return h


# ---------------------------------------------------------------------------------------------- crystals
def _facets(lit, shade):
    """Colours for a six-sided Piece.crystal: lit to the front and left, shaded to the right."""
    return [lit, lit, lit, shade, lit, shade]


def crystals(p, cls="Props", w=1.5, h=1.8, base=True):
    """A cluster of mint shards on a small rock: one tall shard and two short ones leaning out."""
    cols = _facets(col("crystal_green"), col("crystal_green2"))
    z0 = 0.0
    if base:
        p.mound((0, 0, 0), (w * 0.9, w * 0.62, 0.3), col("stone2"), cls, n=6, seed=4, lump=0.08, hull_w=THIN, profile=((0.0, 1.0), (0.6, 0.78)))
        z0 = 0.14
    p.crystal((0, 0.03, z0), (0.02, 0.03, h), w * 0.27, cols, cls, sides=6, shoulder=0.6, base_r=0.6, hull_w=THIN)
    for s, hh in ((-1, 0.6), (1, 0.52)):
        p.crystal((s * w * 0.17, -0.05, z0), (s * w * 0.4, -0.1, h * hh), w * 0.2, cols, cls, sides=6, shoulder=0.58, base_r=0.55, hull_w=THIN)
    return h


def crystal_purple(p, cls="Props", w=0.8, h=1.4):
    """One purple shard, leaning a little."""
    p.crystal((0.05, 0, 0.04), (-0.12, 0, h), w / 2, _facets(col("crystal_purple"), col("crystal_purple2")), cls, sides=6, shoulder=0.6, base_r=0.6, hull_w=THIN)
    return h


# ---------------------------------------------------------------------------------------------- brazier
FLAME = ((0.0, 0.8), (0.22, 1.0), (0.5, 0.88), (0.78, 0.52), (1.0, 0.0))  # a tongue of flame: (height share, radius share)
BOWL = {"foot": 0.7, "waist": 0.94, "waist_z": 0.46, "bed_z": 0.62, "stave": 0.24, "gap": 0.9}  # shares of the bowl's rim radius and height


def _tongue(p, glow, colour, x, y, z, height, r, lean=(0.0, 0.0), flick=0.0, depth=0.75, n=6):
    """One tongue of flame: a fat teardrop from (x, y, z) that leans (dx, dy) studs and flicks its tip sideways."""
    pts = [(x + lean[0] * f + flick * f ** 3, y + lean[1] * f, z + height * f) for f, _ in FLAME]
    p.tube(pts, [r * k for _, k in FLAME], colour, glow, n=n, squash=(depth, 1.0), hull=False)


def _spark(p, glow, colour, at, s):
    x, y, z = at
    p.tube([(x, y, z - s), (x, y, z), (x, y, z + s)], [0.0, s * 0.62, 0.0], colour, glow, n=4, hull=False)


def fire(p, z=0.0, w=2.4, h=1.6, sparks=3, sunk=0.0):
    """A chunky cartoon flame, w wide and h high above z: four orange tongues round a yellow heart that shows at
    the front and the back, and a few sparks above. sunk: how far below z the tongues start (in a bowl of coals).
    Two Neon meshes: GlowOrange and GlowYellow."""
    orange, yellow = col("glow_orange"), col("glow_yellow")
    r = w * 0.29
    zb = z - sunk
    _tongue(p, "GlowOrange", orange, 0.0, 0.0, zb, h * 1.1 + sunk, r, lean=(0.05, 0.0), flick=0.26, depth=0.8)
    _tongue(p, "GlowOrange", orange, -w * 0.25, w * 0.06, zb, h * 0.8 + sunk, r * 0.72, lean=(-w * 0.17, w * 0.05), flick=-0.12, n=5)
    _tongue(p, "GlowOrange", orange, w * 0.26, -w * 0.08, zb, h * 0.68 + sunk, r * 0.7, lean=(w * 0.17, -w * 0.07), flick=0.14, n=5)
    _tongue(p, "GlowOrange", orange, -w * 0.08, w * 0.25, zb, h * 0.92 + sunk, r * 0.66, lean=(-w * 0.03, w * 0.14), flick=-0.1, n=5)
    _tongue(p, "GlowYellow", yellow, 0.02, 0.0, zb, h * 0.74 + sunk, r * 0.56, lean=(0.02, 0.0), flick=0.1, depth=1.9)
    for k, (sx, sy, sz, s) in enumerate(((-0.17, 0.02, 1.4, 0.16), (0.15, -0.03, 1.62, 0.13), (-0.02, 0.04, 1.88, 0.1), (0.25, 0.0, 1.28, 0.11))[:sparks]):
        _spark(p, "GlowYellow" if k % 2 == 0 else "GlowOrange", yellow if k % 2 == 0 else orange, (sx * w, sy * w, z + sz * h), s)
    p.glow["GlowOrange"] = C.PALETTE["glow_orange"]
    p.glow["GlowYellow"] = C.PALETTE["glow_yellow"]


def _fire_bowl(p, cls, z0, d, h, staves, flame_w, flame_h, sparks):
    """The iron bowl with its coals and fire, its foot on z0: a faceted belly, a hoop, and upright staves with
    slits between them from the hoop to the rim. Returns the rim's height."""
    n = staves
    k = math.cos(math.pi / n)  # flat of the n-gon / its corner
    a1 = d / 2 * k  # the flats at the rim
    am, a0 = a1 * BOWL["waist"], a1 * BOWL["foot"]
    zm, zf, t = z0 + h * BOWL["waist_z"], z0 + h * BOWL["bed_z"], BOWL["stave"]
    af = am + (a1 - am) * (BOWL["bed_z"] - BOWL["waist_z"]) / (1 - BOWL["waist_z"]) - t  # inside the staves at the coal bed
    dark, two = col("forge_dark"), [col("lantern"), col("iron2")]
    p.tube([(0, 0, z0), (0, 0, zm), (0, 0, zf)], [a0 / k, am / k, af / k], two * (n // 2) + [dark] * (3 * n), cls, n=n, hull=False)
    low = zm - 0.08
    lean = math.degrees(math.atan2(a1 - am, z0 + h - low))
    slant = math.hypot(z0 + h - low, a1 - am)
    wb, wt = 2 * am * math.tan(math.pi / n) * BOWL["gap"], 2 * a1 * math.tan(math.pi / n) * BOWL["gap"]
    for i in range(n):
        m = rot("Z", 180 + 360 * (i + 0.5) / n) @ move(0, -am, low) @ rot("X", lean)
        p.plate([(-wb / 2, 0), (wb / 2, 0), (wt / 2, slant), (-wt / 2, slant)], t, two[i % 2], cls, bevel=0.0, y=t / 2, mat=m, hull=False)
    p.hull_tube([(0, 0, z0), (0, 0, zm), (0, 0, z0 + h)], [a0 / k, am / k, a1 / k], n=n)
    p.tube([(0, 0, zm - h * 0.1), (0, 0, zm + h * 0.1)], (am + 0.09) / k, col("iron"), cls, n=n, hull=False)  # the hoop
    heap = h * 0.25  # the coals
    p.mound((0, 0, zf - 0.02), (af * 1.86, af * 1.86, heap), dark, cls, n=7, seed=6, lump=0.1, hull=False, profile=((0.0, 1.0), (0.6, 0.72)))
    for x, y, s in ((-0.55, -0.5, 0.2), (0.62, -0.34, 0.18), (0.08, -0.74, 0.16), (-0.2, 0.7, 0.18)):  # embers
        zc = zf + heap * (1 - math.hypot(x, y) * 0.6) * 0.8
        p.tube([(x * af, y * af, zc - s * 0.5), (x * af, y * af, zc), (x * af, y * af, zc + s * 0.5)], [0.0, s, 0.0], col("glow_orange"), "GlowOrange", n=4, hull=False)
    fire(p, z0 + h - 0.1, flame_w, flame_h, sparks, sunk=z0 + h - 0.1 - (zf + heap * 0.5))
    return z0 + h


def brazier(p, cls="Props", bench=False, bowl_d=3.8, bowl_h=1.5, rim=3.2, staves=10, flame_w=2.6, flame_h=1.7, sparks=3,
            bench_w=3.75, bench_d=3.0, bench_h=3.25):
    """A fire bowl of iron staves with coals and a chunky flame. On four stub legs under an iron ring and a ring of
    tan bricks, `rim` high in all; bench=True stands the bowl on a wooden bench instead. Returns the rim's height."""
    n = staves
    rb = bowl_d / 2 * BOWL["foot"]  # the bowl's foot
    if bench:
        top, leg = 0.6, 0.62
        for i in range(3):
            p.box((0, (i - 1) * bench_d / 3, bench_h - top / 2), (bench_w, bench_d / 3 - 0.05, top), col("plank" if i % 2 else "crate"), cls, bevel=0.0, hull=False)
        p.hull_box((0, 0, bench_h - top / 2), (bench_w, bench_d, top))
        for sx in (-1, 1):
            for sy in (-1, 1):
                p.box((sx * (bench_w / 2 - leg / 2 - 0.2), sy * (bench_d / 2 - leg / 2 - 0.2), (bench_h - top) / 2 + 0.02), (leg, leg, bench_h - top + 0.04), col("plank2"), cls, bevel=0.0)
            p.box((sx * (bench_w / 2 - leg / 2 - 0.2), 0, bench_h * 0.3), (leg * 0.6, bench_d - leg - 0.4, 0.4), col("crate_dark"), cls, bevel=0.0, hull=False)
        p.tube([(0, 0, bench_h - 0.02), (0, 0, bench_h + 0.2)], rb * 0.96, col("iron"), cls, n=n)
        return _fire_bowl(p, cls, bench_h + 0.16, bowl_d, bowl_h, n, flame_w, flame_h, sparks)
    z0 = rim - bowl_h
    brick, ring = 0.45, 0.36
    leg_h = z0 - brick - ring
    with p.at(rot("Z", 180 / n)):  # the bricks sit half a brick off the staves
        p.tube([(0, 0, z0 - brick), (0, 0, z0 + 0.03)], rb + 0.08, [col("sign"), col("mud2")], cls, n=n)
    p.tube([(0, 0, leg_h - 0.02), (0, 0, leg_h + ring)], [rb + 0.3, rb + 0.24], col("iron2"), cls, n=n)
    for i in range(4):
        a = 45 + 90 * i
        p.box((math.cos(math.radians(a)) * rb * 0.92, math.sin(math.radians(a)) * rb * 0.92, leg_h / 2 + 0.05), (0.56, 0.62, leg_h + 0.1), col("lantern"), cls, bevel=0.0, mat=rot("Z", a) @ rot("Y", -9))
    return _fire_bowl(p, cls, z0, bowl_d, bowl_h, n, flame_w, flame_h, sparks)


# ---------------------------------------------------------------------------------------------- bucket
def bucket(p, cls="Props", w=2.8, h=2.9, handle=True, yaw=-22.0, droop=44.0):
    """A galvanised bucket of water, a little wider at the top, two hoops, its wire handle hanging down the front
    (yaw turns the handle round the bucket, droop is how far it hangs below level). Returns its height."""
    n = 10
    lip = 0.1
    rt, rb = w / 2 - lip, w / 2 * 0.7

    def rad(z):
        return rb + (rt - rb) * z / h

    zw = h - 0.16  # the water
    p.tube([(0, 0, 0), (0, 0, 0.14), (0, 0, zw)], [rb - 0.1, rad(0.14), rad(zw)], [col("steel")] * (3 * n) + [col("water2")] * n, cls, n=n, hull=False)
    for za, zb in ((0.5, 0.78), (1.72, 2.0)):
        p.tube([(0, 0, za), (0, 0, zb)], [rad(za) + 0.07, rad(zb) + 0.07], col("tray2"), cls, n=n, hull=False)
    p.ring((0, 0, h - lip), rt, lip, col("steel2"), cls, axis="Z", n=4, m=n, mat=rot("Z", 180 / n), hull=False)
    p.tube([(0.12, 0.1, zw - 0.09), (0.12, 0.1, zw + 0.02)], rt * 0.6, col("water"), cls, n=8, hull=False)
    p.hull_tube([(0, 0, 0), (0, 0, h - 0.34), (0, 0, h - lip), (0, 0, h)], [rb, rad(h - 0.34), rt + lip, rt + 0.02], n=n)
    if handle:
        zp = h - 0.32
        reach = h * 0.64  # how long the handle is
        px = rt + 0.17
        with p.at(rot("Z", yaw)):
            p.ring((0, 0, 0), reach, 0.075, col("iron2"), cls, axis="Z", n=4, m=14, arc=(180, 360), sx=px / reach, mat=move(0, 0, zp) @ rot("X", droop), hull=False)
            for sx in (-1, 1):
                p.box((sx * (px - 0.06), 0, zp), (0.3, 0.34, 0.4), col("tray2"), cls, bevel=0.0, hull=False)
    return h


# ---------------------------------------------------------------------------------------------- wire
def wire_roll(p, cls="Props", length=2.8, d=2.7, hole=0.4, strands=3, n=10):
    """A roll of wire mesh lying on its side along X: a fat dark tube with a hole through it and raised strands.
    Returns its height."""
    k = math.cos(math.pi / n)
    R = d / 2 / k  # a flat of the n-gon lies on the ground
    r = R * hole
    gap = 0.015

    def ring_pts(rad):
        return [(rad * math.cos(2 * math.pi * i / n), rad * math.sin(2 * math.pi * i / n)) for i in range(n)]

    def cut(pts):  # the two ends of the slit, on the flat between the last corner and the first
        (xa, za), (xb, zb) = pts[-1], pts[0]
        mx, mz = (xa + xb) / 2, (za + zb) / 2
        ex, ez = xb - xa, zb - za
        el = math.hypot(ex, ez)
        return (mx + ex / el * gap, mz + ez / el * gap), (mx - ex / el * gap, mz - ez / el * gap)

    outer, inner = ring_pts(R), ring_pts(r)
    (o1, o2), (i1, i2) = cut(outer), cut(inner)
    outline = [o1] + outer + [o2, i2] + inner[::-1] + [i1]  # a ring with a hairline slit: one closed outline
    N = len(outline)
    dark = col("forge_dark")
    wires = [col("iron2") if j % 2 == 0 else col("iron") for j in range(n + 1)]  # the roll's flats, every second one lighter
    cols = wires + [dark] + [dark] * (n + 1) + [dark] + [col("iron")] * (2 * (N - 2))
    with p.at(move(0, 0, d / 2) @ rot("Y", 90) @ rot("Z", -180 / n)):  # built along Z, laid down along X, the slit underneath
        p.plate(outline, length, cols, cls, bevel=0.0, mat=rot("X", 90), hull=False)
        for j in range(strands):  # the strands: light and dark turn about, each ring a step round from the last
            z = (j - (strands - 1) / 2) * length / strands
            dashes = [col("wire") if (i + j) % 2 == 0 else col("iron") for i in range(n) for _ in range(3)]
            p.ring((0, 0, z), R + 0.01, 0.11, dashes, cls, axis="Z", n=3, m=n, hull=False)
        for s in (-1, 1):
            p.ring((0, 0, s * (length / 2 - 0.02)), (R + r) / 2, 0.12, col("wire"), cls, axis="Z", n=3, m=n, hull=False)
    p.hull_tube([(-length / 2, 0, d / 2), (length / 2, 0, d / 2)], R, n=n)
    return d


def wire_coil(p, cls="Props", d=2.3, turns=3, wire=0.36, tail=True):
    """A coil of thick wire lying flat: a few turns stacked a little out of line, one loose end. Returns its height."""
    r = wire / 2
    flat = 0.8  # the wire is a little flat, so the turns sit close
    R = d / 2 - r * flat - 0.03
    half = r * math.cos(math.pi / 6)  # half the height of one turn (six-sided wire)
    step = half * 1.96
    m = 8
    shift = ((0.0, 0.0), (0.03, -0.02), (-0.03, 0.02), (0.02, 0.03), (-0.02, -0.03))
    for j in range(turns):
        dx, dy = shift[j % len(shift)]
        p.ring((dx, dy, half + j * step), R - 0.02 * (j % 2), r, col("wire" if j % 2 == 0 else "iron_light"), cls, axis="Z", n=6, m=m, squash=(flat, 1.0), hull=False)
    top = half + (turns - 1) * step
    ridge, dip = R + r * flat, R + r * flat * 0.5 + 0.02  # the outline follows the turns in and out
    pts, radii = [(0, 0, 0.03)], [dip]
    for j in range(turns):
        pts.append((0, 0, half + j * step))
        radii.append(ridge)
        pts.append((0, 0, half + (j + 0.5) * step) if j < turns - 1 else (0, 0, top + half - 0.03))
        radii.append(dip)
    p.hull_tube(pts, radii, n=m, width=THIN)
    if tail:
        path = ((-70, 1.0, 0.9), (-42, 1.0, 1.2), (-14, 1.03, 1.5), (14, 1.18, 2.3), (34, 1.42, 3.5))  # degrees round, radius share, height in wire radii
        p.tube([(R * k * math.cos(math.radians(a)), R * k * math.sin(math.radians(a)), top + r * z) for a, k, z in path], [r * 0.8] * 4 + [r * 0.65], col("wire"), cls, n=5, hull=False)
    return top + half


# ---------------------------------------------------------------------------------------------- small things
def plates_stack(p, cls="Props", w=1.6, d=1.2, h=1.0, plates=4):
    """A stack of dark metal plates, each a little off its neighbour. Returns its height."""
    t = h / plates
    c = min(w, d) * 0.14  # the cut corners
    shape = [(-w / 2 + c, -d / 2), (w / 2 - c, -d / 2), (w / 2, -d / 2 + c), (w / 2, d / 2 - c), (w / 2 - c, d / 2), (-w / 2 + c, d / 2), (-w / 2, d / 2 - c), (-w / 2, -d / 2 + c)]
    shift = ((0.0, 0.0, 0.0), (0.07, -0.04, 5.0), (-0.06, 0.03, -4.0), (0.03, 0.05, 7.0))
    for j in range(plates):
        dx, dy, turn = shift[j % len(shift)]
        with p.at(move(dx, dy, 0) @ rot("Z", turn)):
            p.flat(shape, t - 0.03, col(("iron", "iron2")[j % 2] if j < plates - 1 else "iron_light"), cls, z=t * (j + 0.5), bevel=0.0, hull_w=THIN)
    return h


def bottle(p, cls="Props", d=0.6, h=1.2):
    """A chunky green bottle with a cork. Returns its height."""
    r = d / 2
    neck = r * 0.42
    body = h * 0.56
    profile = [(r * 0.86, 0.0), (r, h * 0.06), (r, body), (neck, h * 0.72), (neck, h * 0.84), (neck * 1.3, h * 0.86), (neck * 1.3, h * 0.92)]
    p.lathe(profile, col("leaf2"), cls, n=8, hull_w=THIN)
    p.tube([(0, 0, h * 0.88), (0, 0, h)], [neck * 0.95, neck * 0.8], col("plank"), cls, n=6, hull=False)
    return h


PROPS = {
    "blueprint": (blueprint, {}),
    "blueprint_roll": (blueprint_roll, {}),
    "crystals": (crystals, {}),
    "crystal_purple": (crystal_purple, {}),
    "brazier": (brazier, {}),
    "brazier_bench": (brazier, {"bench": True}),
    "bucket": (bucket, {}),
    "wire_roll": (wire_roll, {}),
    "wire_coil": (wire_coil, {}),
    "plates_stack": (plates_stack, {}),
    "bottle": (bottle, {}),
}
