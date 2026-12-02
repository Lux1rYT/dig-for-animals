"""Dig for Animals: the sell stand's animal-trade props (concept sheet 14): pet carrier, wire cage with straw, plush
bunny and bear, hay bale, riser box, dog biscuit and food bowl. They tell a player at a glance that animals are sold here.

Every prop is built in BRICK studs, the unit of the sheets (kit_config.BRICK Roblox studs each), at the origin:
base on z = 0, front toward -Y, upright. A stand places it with `with p.at(placement(...)):`.
Rules of the style (see props_common.py): chunky rounded forms, no studs, colours by name from kit_config.PALETTE,
one or two outlines per form (small parts get hull=False), few triangles.
PROPS at the bottom lists the props for preview_props.py.
"""
import math
import random

from mathutils import Vector

import kit_config as C
from brickkit import K, col, move, rot

THIN = C.OUTLINE["width_small"]
COLOURS = {}  # colours this file uses that kit_config.PALETTE does not have yet: {"name": "#RRGGBB"}


def _arc(a, c, b, steps=1):
    """`steps` points on a rounded corner that runs from a to b and bends toward c (a and b themselves left out)."""
    out = []
    for k in range(1, steps + 1):
        t = k / (steps + 1)
        out.append(tuple((1 - t) ** 2 * a[i] + 2 * t * (1 - t) * c[i] + t * t * b[i] for i in range(2)))
    return out


def _lean(z0, z1, back, y=0.0, front=0.0):
    """For a plate that runs along Y: leans its +Y end in by `back` and its -Y end by `front`, growing from nothing
    at height z0 to the full amount at z1. y = the plate's middle."""
    def fn(co):
        k = min(1.0, max(0.0, (co.z - z0) / (z1 - z0)))
        return Vector((co.x, co.y - (back if co.y > y else -front) * k, co.z))
    return fn


def _strand(p, cls, at, turn, tilt, length, colour, w=0.15):
    """A straw: a thin tapering strip that grows from `at`, leaning `tilt` degrees from upright toward `turn` (it
    bends over its flat side, so the flat side shows from where it leans to)."""
    with p.at(move(*at) @ rot("Z", turn + 90) @ rot("X", tilt)):
        p.plate([(-w / 2, 0), (w / 2, 0), (w / 4, length), (-w / 4, length)], 0.08, colour, cls, bevel=0.0, hull=False)


def pet_carrier(p, cls="Props", length=4.1, w=2.7, h=2.8, handle=0.6, handle_turn=0.0, vents=3, bars=5, latches=2,
                lid="carrier", tub="carrier2", seam=0.46, back_lean=0.4):
    """A pet carrier, its barred door toward -Y: a pale lid on a darker tub, a flange where the two meet, latches on
    it, vent slots along both sides of the lid and a carrying handle on top. length, w, h are the whole carrier
    (h without the handle); seam = where the halves meet (share of h). handle_turn: 0 = the handle's arch runs
    along the carrier, 90 = across it, so that it shows from the door end. Returns the height of the lid's top."""
    flange, clip, door = 0.13, 0.07, 0.135  # the flange stands out this far from the shells, the latches from the flange, door and bars from the front
    zs = h * seam
    fw = w / 2 - clip  # half width of the flange
    hw = fw - flange  # half width of the two shells at the seam
    y0, y1 = -length / 2 + door, length / 2 - flange  # the shells' front and back at the seam
    t, yc = y1 - y0, (y0 + y1) / 2
    # the lid: narrower toward its top, round shoulders, its back end leaning in
    ht, rc = hw * 0.82, 0.36
    wall = Vector((hw - ht, zs - h)).normalized()
    la, lb = (ht + wall.x * rc, h + wall.y * rc), (ht - rc, h)
    p.plate(K.mirror([(hw, zs), la, *_arc(la, (ht, h), lb), lb]), t, col(lid), cls, bevel=0.13, y=yc, fn=_lean(zs, h, back_lean, yc))
    # the tub: narrower toward its foot
    hb, rb = hw * 0.86, 0.32
    wall = Vector((hw - hb, zs)).normalized()
    ta, tb = (hb + wall.x * rb, wall.y * rb), (hb - rb, 0.0)
    p.plate(K.mirror([(hw, zs), ta, *_arc(ta, (hb, 0.0), tb), tb]), t, col(tub), cls, bevel=0.12, y=yc, fn=_lean(zs, 0.0, back_lean * 0.6, yc))
    # the flange round the seam (it stops at the door)
    yf, yb, r = y0 - 0.03, length / 2, 0.42
    half = [(fw - 0.14, yf), (fw, yf + 0.14), (fw, yb - r), *_arc((fw, yb - r), (fw, yb), (fw - r, yb)), (fw - r, yb)]
    p.flat(K.mirror(half), 0.22, col(lid, "LIGHT"), cls, z=zs + 0.01, bevel=0.03)
    # the door: a dark opening with bars and a cross rail
    dw, dz0, dz1, ch = hw * 0.64, h * 0.13, h * 0.85, 0.2
    p.plate(K.mirror([(dw - ch, dz0), (dw, dz0 + ch), (dw, dz1 - ch), (dw - ch, dz1)]), 0.3, col("carrier_door"), cls, bevel=0.0, y=y0 + 0.1, hull=False)
    for k in range(bars):
        x = (k - (bars - 1) / 2) * 2 * dw / (bars + 1)
        p.box((x, y0 - 0.08, (dz0 + dz1) / 2), (0.09, 0.08, dz1 - dz0 - 0.14), col("steel"), cls, bevel=0.0, hull=False)
    p.box((0, y0 - 0.085, zs + 0.02), (2 * dw - 0.12, 0.1, 0.17), col("steel"), cls, bevel=0.0, hull=False)
    # latches across the flange
    for sx in (-1, 1):
        for k in range(latches):
            y = yc + ((k + 0.5) / latches - 0.5) * t
            p.box((sx * (w / 2 - 0.13), y, zs + 0.02), (0.26, 0.42, 0.48), col("steel2"), cls, bevel=0.0, hull=False)
    # vent slots: a group of dark strips lying on each of the lid's leaning sides
    lean = math.degrees(math.atan2(hw - ht, h - zs))
    vz0, vz1 = zs + 0.3, la[1] - 0.06
    zv = (vz0 + vz1) / 2
    xv = hw - (hw - ht) * (zv - zs) / (h - zs)
    pitch = min((t - 1.2) / vents, 0.62)
    for sx in (-1, 1):
        for k in range(vents):
            y = yc - back_lean * 0.25 + (k - (vents - 1) / 2) * pitch
            p.box((sx * xv, y, zv), (0.1, pitch * 0.5, vz1 - vz0), col("carrier_door"), cls, bevel=0.0, mat=rot("Y", -sx * lean), hull=False)
    # the handle: an arch on the lid
    a, s, c = 0.68, 0.22, 0.18  # half length, thickness of the strap, cut corners
    z, zt = h - 0.2, h + handle
    arch = [(-a, z), (-a + s, z), (-a + s, zt - s), (a - s, zt - s), (a - s, z), (a, z), (a, zt - c), (a - c, zt), (-a + c, zt), (-a, zt - c)]
    p.plate(arch, 0.44, col("carrier_door"), cls, bevel=0.03, mat=move(0, (y0 + y1 - back_lean) / 2, 0) @ rot("Z", 90 + handle_turn), hull_w=THIN)
    return h


def wire_cage(p, cls="Props", w=4.25, d=3.0, h=2.75, bars=7, side_bars=4, bar=0.12, straw=1.0, strands=14, seed=4):
    """A wire cage: a floor tray, corner posts, upright bars on all four sides, a flat roof slab and a heap of
    straw inside. bars / side_bars = bars between the posts on a long / a short side. Returns the height of its roof
    (things can sit on it)."""
    rng = random.Random(seed)
    tray, roof, inset, post = 0.42, 0.34, 0.2, 0.22
    p.box((0, 0, tray / 2), (w, d, tray), col("tray2"), cls, bevel=0.06)
    p.box((0, 0, h - 0.03 - roof / 2), (w, d, roof), col("tray"), cls, bevel=0.06)
    z0, z1 = tray - 0.02, h - 0.03 - roof + 0.02
    zc, hb = (z0 + z1) / 2, z1 - z0
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.box((sx * (w / 2 - inset), sy * (d / 2 - inset), zc), (post, post, hb), col("steel"), cls, bevel=0.0, hull_w=THIN)
    for n, length, dist, turn in ((bars, w, d / 2, 0), (side_bars, d, w / 2, 90)):
        for side in (0, 180):
            with p.at(rot("Z", turn + side)):
                for k in range(n):
                    x = ((k + 1) / (n + 1) - 0.5) * (length - 2 * inset)
                    p.box((x, -dist + inset, zc), (bar, bar, hb), col("wire"), cls, bevel=0.0, hull=False)
    # the straw: a flat bed with a ragged edge over the floor, a small heap on it, and pale straws: three of every
    # seven lie flat on the bed, the others stick out of the heap on all sides
    zf = tray - 0.02
    bed = straw * 0.32
    edge = []
    for k in range(14):
        a = 2 * math.pi * (k + 0.5) / 14
        c, s, f = math.cos(a), math.sin(a), 1.0 if k % 2 else rng.uniform(0.72, 0.86)
        edge.append((math.copysign(abs(c) ** 0.6, c) * f * (w / 2 - inset - 0.15), math.copysign(abs(s) ** 0.6, s) * f * (d / 2 - inset - 0.12)))
    p.flat(edge, bed, col("hay2"), cls, z=zf + bed / 2, bevel=0.0, hull=False)
    hx, hy, hz = w * 0.08, -d * 0.03, zf + bed * 0.5
    p.mound((hx, hy, hz), (w * 0.38, d * 0.46, straw * 0.7), col("hay"), cls, n=6, seed=seed + 1, lump=0.2, hull=False, profile=((0.0, 1.0), (0.55, 0.8)))
    pale = (col("hay", "LIGHT"), col("hay"))
    for k in range(strands):
        if k % 7 < 3:  # flat on the bed, pointing across its middle
            x, y = rng.uniform(-0.3, 0.3) * w, rng.uniform(-0.24, 0.24) * d
            turn = math.degrees(math.atan2(-y, -x)) + rng.uniform(-60, 60)
            _strand(p, cls, (x, y, zf + bed + 0.03), turn, rng.uniform(86, 89), rng.uniform(1.0, 1.4), pale[k % 2], w=rng.uniform(0.2, 0.26))
        else:  # out of the heap, every other one nearly upright
            up = k % 2 == 0
            turn = 360 * k / strands + rng.uniform(-25, 25)
            rr = rng.uniform(0.15, 0.3)
            at = (hx + math.cos(math.radians(turn)) * rr, hy + math.sin(math.radians(turn)) * rr, hz + straw * rng.uniform(0.15, 0.4))
            _strand(p, cls, at, turn, rng.uniform(24, 44) if up else rng.uniform(55, 75), rng.uniform(0.7, 1.0) if up else rng.uniform(0.9, 1.25), pale[k % 2],
                    w=0.16 if up else rng.uniform(0.18, 0.24))
    # a hatch on the roof
    p.box((0, 0, h - 0.05), (w * 0.5, d * 0.5, 0.1), col("iron2"), cls, bevel=0.0, hull=False)
    for k in (-1, 0, 1):
        p.box((k * w * 0.13, 0, h - 0.04), (0.1, d * 0.5 - 0.1, 0.1), col("wire"), cls, bevel=0.0, hull=False)
    return h


def plush_bunny(p, cls="Props", w=1.5, d=1.3, h=2.6, ears=0.95, colour="bunny", light="bunny2", pink="bunny_ear"):
    """A blocky plush bunny, sitting, looking toward -Y: box body, big box head, two upright ears, dot eyes."""
    hh, hd = 0.98, 0.95  # the head's height and depth
    zt = h - ears  # top of the head
    zc = zt - hh / 2
    foot = 0.26  # the feet reach this far out in front of the head
    yf = -d / 2 + foot  # the face
    yh = yf + hd / 2
    bw, bd, bh = w * 0.72, 0.85, zt - hh + 0.13
    yb = d / 2 - 0.1 - bd / 2  # middle of the body
    p.box((0, yb, bh / 2), (bw, bd, bh), col(colour), cls, bevel=0.12)
    p.box((0, yh, zc), (w, hd, hh), col(colour), cls, bevel=0.13)
    for sx in (-1, 1):
        with p.at(move(sx * w * 0.24, yh + 0.1, zt - 0.06) @ rot("Y", sx * 6)):
            ear = [(-0.17, 0), (0.17, 0), (0.17, ears * 0.74), (0.09, ears + 0.06), (-0.09, ears + 0.06), (-0.17, ears * 0.74)]
            p.plate(ear, 0.2, col(colour), cls, bevel=0.0, hull_w=THIN)
            p.box((0, -0.1, ears * 0.48), (0.16, 0.08, ears * 0.62), col(pink), cls, bevel=0.0, hull=False)
        p.box((sx * w * 0.26, yf, zc + 0.04), (0.14, 0.08, 0.18), col("ink"), cls, bevel=0.0, hull=False)  # eyes
        p.box((sx * bw * 0.27, -d / 2 + 0.26, 0.17), (0.4, 0.52, 0.34), col(colour), cls, bevel=0.0, hull_w=THIN)  # feet
    p.box((0, yf - 0.01, zc - 0.25), (w * 0.36, 0.1, 0.36), col(light), cls, bevel=0.0, hull=False)  # muzzle
    p.box((0, yf - 0.07, zc - 0.13), (0.18, 0.08, 0.11), col(pink), cls, bevel=0.0, hull=False)  # nose
    p.box((0, yb - bd / 2, bh * 0.5), (bw * 0.7, 0.08, bh * 0.7), col(light), cls, bevel=0.0, hull=False)  # belly
    p.box((0, d / 2 - 0.11, 0.3), (0.32, 0.22, 0.3), col(light), cls, bevel=0.06, hull=False)  # tail
    return h


def plush_bear(p, cls="Props", w=1.9, d=1.8, h=2.4, colour="bear", light="bear2", scarf=None):
    """A blocky plush bear, sitting, looking toward -Y: box body, big box head with round ears and a pale muzzle,
    short arms and legs; with `scarf` (a colour) a scarf round its neck with one end hanging in front."""
    ear = 0.3  # radius of an ear
    hw, hd, hh = w - 0.2, 1.3, 1.15  # the head
    zt = h - ear * 0.85  # top of the head
    zc = zt - hh / 2
    bw, bd, bh = w * 0.74, 1.1, zt - hh + 0.1  # the body
    yb = d / 2 - bd / 2
    yh = yb - 0.06
    yf = yh - hd / 2
    p.box((0, yb, bh / 2), (bw, bd, bh), col(colour), cls, bevel=0.12)
    p.box((0, yh, zc), (hw, hd, hh), col(colour), cls, bevel=0.12)
    for sx in (-1, 1):
        x = sx * (hw / 2 - 0.16)
        p.cyl((x, yh - 0.12, zt - 0.02), (x, yh + 0.2, zt - 0.02), ear, col(colour), cls, n=8, hull_w=THIN)  # ears
        p.box((sx * hw * 0.24, yf, zc + 0.16), (0.15, 0.08, 0.18), col("ink"), cls, bevel=0.0, hull=False)  # eyes
        p.box((sx * (bw / 2 - 0.14), yb - bd / 2 - 0.1, bh * 0.58), (0.34, 0.4, 0.62), col(colour), cls, bevel=0.0, mat=rot("X", -18), hull=False)  # arms
        with p.at(move(sx * bw * 0.31, yb - bd / 2 - 0.2, 0) @ rot("Z", sx * 10)):  # legs, with pale soles
            p.box((0, 0, 0.22), (0.5, 0.8, 0.44), col(colour), cls, bevel=0.08, hull_w=THIN)
            p.box((0, -0.4, 0.23), (0.3, 0.08, 0.26), col(light), cls, bevel=0.0, hull=False)
    p.box((0, yf - 0.1, zc - 0.2), (hw * 0.46, 0.34, 0.52), col(light), cls, bevel=0.1, hull=False)  # muzzle
    p.box((0, yf - 0.27, zc - 0.07), (0.28, 0.1, 0.18), col("ink"), cls, bevel=0.0, hull=False)  # nose
    p.box((0, yb - bd / 2, bh * 0.45), (bw * 0.5, 0.08, bh * 0.6), col(light), cls, bevel=0.0, hull=False)  # belly
    if scarf:
        zn = zt - hh  # the neck: where the head sits on the body
        p.box((0, yb, zn - 0.12), (bw + 0.14, bd + 0.14, 0.34), col(scarf), cls, bevel=0.05, hull=False)
        p.box((0.22, yb - bd / 2 - 0.1, zn - 0.5), (0.3, 0.1, 0.56), col(scarf), cls, bevel=0.03, mat=rot("Z", 8), hull=False)
    return h


def hay_bale(p, cls="Props", length=3.0, d=2.0, h=2.2, layers=3, ties=2, ends=10, dashes=10, seed=5):
    """A bale of hay lying along X: pressed layers, dark ties round it, short straws lying on its faces and straw
    ends sticking out of both ends."""
    rng = random.Random(seed)
    proud = 0.04  # the ties stand this far out of the hay
    bw, bd, bh = length - 0.06, d - 2 * proud, h - proud  # the hay itself
    weights = [rng.uniform(0.8, 1.2) for _ in range(layers)]
    z = 0.0
    for k, wk in enumerate(weights):
        lh = bh * wk / sum(weights)
        p.box((rng.uniform(-0.02, 0.02), 0, z + lh / 2), (bw - rng.uniform(0, 0.06), bd, lh), col("hay" if k % 2 == 0 else "hay2"), cls, bevel=0.07, hull=False)
        z += lh
    tie_x = [((k + 0.5) / ties - 0.5) * length * 1.05 for k in range(ties)]
    for x in tie_x:
        p.box((x, 0, h / 2), (0.12, d, h), col("crate_dark"), cls, bevel=0.0, hull=False)
    # short straws lying on the front, the top and the back, between the ties
    pale = (col("hay", "LIGHT"), col("hay2", "SIDE"))
    edges = [-bw / 2 + 0.1] + tie_x + [bw / 2 - 0.1]
    gaps = [(a + 0.16, b - 0.16) for a, b in zip(edges, edges[1:]) if b - a > 0.7]
    for k in range(dashes if gaps else 0):
        g0, g1 = gaps[rng.randrange(len(gaps))]
        ln = min(rng.uniform(0.45, 0.85), g1 - g0)
        x, turn = rng.uniform(g0 + ln / 2, g1 - ln / 2), rng.uniform(-12, 12)
        out = (k // 3) * C.COPLANAR["stagger"]  # each straw on a face a stagger prouder than the last: crossing straws share no face
        if k % 3 == 1:
            p.box((x, rng.uniform(-0.36, 0.36) * bd, bh - 0.01 + out), (ln, 0.08, 0.08), pale[k % 2], cls, bevel=0.0, mat=rot("Z", turn), hull=False)
        else:
            sy = -1 if k % 3 == 0 else 1
            p.box((x, sy * (bd / 2 - 0.01 + out), rng.uniform(0.14, 0.86) * bh), (ln, 0.08, 0.08), pale[k % 2], cls, bevel=0.0, mat=rot("Y", turn), hull=False)
    for k in range(ends):
        sx = 1 if k % 2 else -1
        at = (sx * (bw / 2 - 0.3), rng.uniform(-0.38, 0.38) * bd, rng.uniform(0.12, 0.82) * bh)
        _strand(p, cls, at, rng.uniform(-38, 38), sx * rng.uniform(55, 100), rng.uniform(0.6, 1.0), (col("hay", "LIGHT"), col("hay"), col("hay2"))[k % 3], w=0.22)
    p.hull_box((0, 0, bh / 2), (bw, bd, bh))
    return h


def riser_box(p, cls="Props", w=5.2, d=2.5, h=1.4, colour="toolbox2", lid="toolbox", planks=2, buckles=2):
    """A plain wooden box with a plank lid that a carrier stands on. Returns the height of its top."""
    lip, board = 0.1, 0.26  # the lid sticks out this far over the box; its thickness
    ph = (h - board) / planks
    for k in range(planks):
        p.box((0, 0, ph * (k + 0.5)), (w - 2 * lip, d - 2 * lip, ph), col(colour), cls, bevel=0.05, hull=False)
    p.hull_box((0, 0, (h - board) / 2), (w - 2 * lip, d - 2 * lip, h - board))
    p.box((0, 0, h - board / 2), (w, d, board), col(lid), cls, bevel=0.05)
    for k in range(buckles):
        x = ((k + 0.5) / buckles - 0.5) * w * 1.1
        p.box((x, -d / 2 + 0.02, h - board - 0.08), (0.34, 0.12, 0.46), col("steel"), cls, bevel=0.0, hull=False)
    return h


def treat(p, cls="Props", length=1.6, w=0.8, t=0.3):
    """A dog biscuit in the shape of a bone, lying flat along X."""
    a, b = length / 2, w / 2
    end = [(a * 0.5, b * 0.475), (a * 0.7, b * 0.825), (a * 0.875, b), (a, b * 0.75), (a * 0.875, 0),
           (a, -b * 0.75), (a * 0.875, -b), (a * 0.7, -b * 0.825), (a * 0.5, -b * 0.475)]
    p.flat(end + [(-x, y) for x, y in reversed(end)], t, col("treat"), cls, z=t / 2, hull_w=THIN)
    return t


def food_bowl(p, cls="Props", w=1.4, h=0.6, kibble=4, seed=6):
    """A small metal food bowl, wide at the foot, full of kibble."""
    rng = random.Random(seed)
    r = w / 2
    p.lathe([(r, 0.0), (r * 0.74, h * 0.86), (r * 0.8, h), (r * 0.66, h + 0.002)], col("steel"), cls, n=8, hull=False)
    p.hull_tube([(0, 0, 0), (0, 0, h)], [r, r * 0.8], n=8, width=THIN)
    top = h * 1.2  # the kibble is heaped up to here
    p.lathe([(r * 0.63, h - 0.02), (r * 0.42, top)], col("mud"), cls, n=8, hull=False)
    for k in range(kibble):
        turn = 360 * k / kibble + rng.uniform(-25, 25)
        rr = r * rng.uniform(0.14, 0.36)
        c = (math.cos(math.radians(turn)) * rr, math.sin(math.radians(turn)) * rr, top + 0.01)
        p.box(c, (0.17, 0.17, 0.12), col("mud2" if k % 2 else "bear2"), cls, bevel=0.0, mat=rot("Z", rng.uniform(0, 90)) @ rot("X", rng.uniform(-18, 18)), hull=False)
    return h


PROPS = {
    "pet_carrier": (pet_carrier, {}),
    "pet_carrier_shelf": (pet_carrier, {"handle_turn": 90, "lid": "carrier2", "tub": "crate_dark"}),
    "wire_cage": (wire_cage, {}),
    "plush_bunny": (plush_bunny, {}),
    "plush_bear": (plush_bear, {}),
    "hay_bale": (hay_bale, {}),
    "riser_box": (riser_box, {}),
    "treat": (treat, {}),
    "food_bowl": (food_bowl, {}),
}
