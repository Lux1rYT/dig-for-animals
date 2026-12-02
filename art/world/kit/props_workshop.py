"""Dig for Animals: the upgrade stand's metalwork (concept sheet 13): anvil, forge, hammer, bench vise and its side
table, gears, toolbox and the wall rack of tools.

Every prop is built in BRICK studs (kit_config.BRICK Roblox studs each) at the origin: base on z = 0, front toward
-Y, upright, the middle of its footprint on x = 0, y = 0. Two say otherwise in their docstring: the tool rack hangs
on a wall (its back on y = 0) and the vise's handle bar hangs below its base. Same rules as props_common.py: chunky
forms, no studs, palette colours by name, small parts without an outline and one or two outline forms per prop.
PROPS at the bottom lists the props for preview_props.py.
"""
import math

import kit_config as C
from brickkit import col, move, placement, rot, scale

THIN = C.OUTLINE["width_small"]
COLOURS = {}  # colours used here that kit_config.PALETTE does not have yet: {"name": "#RRGGBB"}
VISE_SCREW = 0.8  # the vise's handle bar sits this far beyond its sliding jaw


def _hull_block(p, c, size, mat=None, width=None):
    """An outline box like Piece.hull_box, but built as a square tube. The kit turns the outline of a box inside
    out (so it vanishes) once the prop has been turned more than a quarter turn; a tube's outline survives that."""
    sx, sy, sz = size
    m = move(*c) @ mat if mat is not None else move(*c)
    with p.at(m @ scale(1, sy / 2, sz / 2) @ rot("X", 45)):
        p.hull_tube([(-sx / 2, 0, 0), (sx / 2, 0, 0)], math.sqrt(2), n=4, width=width)


def _arch(width, foot, spring, crown, steps=5):
    """Outline of an arch standing on z = foot: up its right side, over the top to the left, down again."""
    pts = [(width / 2, foot)]
    for k in range(steps + 1):
        a = math.pi * k / steps
        pts.append((width / 2 * math.cos(a), spring + (crown - spring) * math.sin(a)))
    pts.append((-width / 2, foot))
    return pts


# ---------------------------------------------------------------------------------------------- anvil
def anvil(p, cls="Props", length=4.4, h=2.1, d=1.5, metal=("iron", "iron2", "iron_light")):
    """An anvil, horn toward +X: wide foot, waisted body, flat face with a lighter top. Returns the face's height."""
    def X(f):
        return (f - 0.5) * length

    def Z(f):
        return f * h

    # the foot: a slab with slanted shoulders
    with p.at(move(X(0.4575), 0, 0) @ scale(0.2925 * length, d / 2, 1) @ rot("Z", 45)):
        r = math.sqrt(2)
        p.tube([(0, 0, 0), (0, 0, Z(0.125)), (0, 0, Z(0.19))], [r, r, r * 0.88], col(metal[0]), cls, n=4)
    # the body as seen from the front: the waist, and the sweep up under the heel
    side = [(0.19, 0.10), (0.725, 0.10), (0.725, 0.17), (0.665, 0.25), (0.63, 0.34), (0.615, 0.45), (0.62, 0.60), (0.635, 0.86),
            (0.02, 0.86), (0.02, 0.775), (0.115, 0.69), (0.20, 0.61), (0.265, 0.535), (0.30, 0.44), (0.285, 0.34), (0.25, 0.25), (0.19, 0.17)]
    p.plate([(X(a), Z(b)) for a, b in side], 0.8 * d, col(metal[1]), cls, bevel=0.0)
    # the horn: a fat cone with a blunt point, its top line level
    squash = (0.39 * d) / (0.255 * h)
    p.tube([(X(0.58), 0, Z(0.705)), (X(0.76), 0, Z(0.765)), (X(0.9), 0, Z(0.835)), (X(0.975), 0, Z(0.875)), (X(1.0), 0, Z(0.885))],
           [0.255 * h, 0.195 * h, 0.115 * h, 0.05 * h, 0.0], col(metal[0]), cls, n=8, squash=(squash, 1.0))
    # the face: a block and its bright top
    top = 0.14
    p.box((X(0.336), 0, (Z(0.77) + h - 0.1) / 2), (0.662 * length, 0.93 * d, h - 0.1 - Z(0.77)), col(metal[0]), cls, bevel=0.05, hull=False)
    p.box((X(0.336), 0, h - top / 2), (0.672 * length, 0.93 * d + 0.04, top), col(metal[2]), cls, bevel=0.04, hull=False)
    _hull_block(p, (X(0.336), 0, (Z(0.77) + h) / 2), (0.672 * length, 0.93 * d + 0.04, h - Z(0.77)))
    p.box((X(0.09), 0, h - 0.03), (0.07 * length, 0.07 * length, 0.08), col(metal[1]), cls, bevel=0.0, hull=False)  # the hardy hole
    return h


# ---------------------------------------------------------------------------------------------- forge
def forge(p, cls="Props", w=3.6, h=3.7, d=3.0, mouth=(2.0, 1.6), recess=0.4):
    """A small stone furnace: base slab, body with slanted shoulders, chimney cap. The arched mouth on the front
    (mouth = width, height) has a fire in it, GlowOrange behind a GlowYellow core, and coals on the sill; the back
    of the mouth is walled up. Returns its height."""
    base_h = cap_h = 0.19 * h
    bw, bd = w - 0.3, d - 0.4  # the body
    yf = -d / 2 + 0.3  # its front face: the base slab shows in front of it as a hearth
    yb = yf + bd
    ym = (yf + yb) / 2
    z0, z1 = base_h, h - cap_h
    sh = z0 + (z1 - z0) * 0.68  # where the shoulders start
    top = bw / 2 - (z1 - sh) * 0.9  # half the width of the body's top
    mw, mh = mouth
    spring = z0 + mh * 0.5
    p.box((0, 0, base_h / 2), (w, d, base_h), col("forge2"), cls, bevel=0.08, hull=False)
    _hull_block(p, (0, 0, base_h / 2), (w, d, base_h))
    # the body: one piece with the mouth cut right through it
    hole = _arch(mw, z0 - 0.06, spring, z0 + mh)
    body = [(bw / 2, z0 - 0.06), (bw / 2, sh), (top, z1), (-top, z1), (-bw / 2, sh), (-bw / 2, z0 - 0.06)] + hole[::-1]
    p.plate(body, bd, col("forge"), cls, bevel=0.05, y=ym)
    yw = yf + recess  # the dark back wall of the mouth
    p.box((0, (yw + yb - 0.3) / 2, z0 + mh / 2), (mw + 0.2, yb - 0.3 - yw, mh + 0.2), col("forge_dark"), cls, bevel=0.0, hull=False)
    wall_in = 2 * C.COPLANAR["nudge"]  # the stone that walls the mouth up behind it: a nudge smaller all round than the dark wall it meets
    p.box((0, yb - 0.2, z0 + mh / 2), (mw + 0.2 - wall_in, 0.3, mh + 0.2 - wall_in), col("forge2"), cls, bevel=0.0, hull=False)
    # a rim of darker stone round the mouth
    rim = _arch(mw + 0.4, z0 - 0.03, spring, z0 + mh + 0.2) + _arch(mw - 0.06, z0 - 0.03, spring, z0 + mh - 0.03)[::-1]
    p.plate(rim, 0.16, col("forge2"), cls, bevel=0.0, y=yf - 0.01, hull=False)
    # the fire
    p.plate(_arch(mw - 0.3, z0 - 0.02, spring - 0.05, z0 + mh - 0.16), 0.12, col("glow_orange"), "GlowOrange", bevel=0.0, y=yw - 0.04, hull=False)
    p.plate(_arch(mw * 0.56, z0 - 0.02, z0 + mh * 0.2, z0 + mh * 0.56, steps=4), 0.1, col("glow_yellow"), "GlowYellow", bevel=0.0, y=yw - 0.13, hull=False)
    p.glow["GlowOrange"] = C.PALETTE["glow_orange"]
    p.glow["GlowYellow"] = C.PALETTE["glow_yellow"]
    for k, (fx, sw, shh) in enumerate(((-0.52, 0.56, 0.26), (0.02, 0.7, 0.34), (0.56, 0.5, 0.24))):  # coals along the sill
        p.mound((fx * mw / 2, yf + 0.2, z0 - 0.02), (sw, 0.34, shh), col("forge_dark"), cls, n=5, seed=4 + k, hull=False, profile=((0.0, 1.0), (0.6, 0.72)))
    # the chimney cap: four walls round a dark smoke hole
    cw, wall = 0.42 * w, 0.085 * w
    zc, ch = (z1 - 0.03 + h) / 2, h - z1 + 0.03
    for s in (-1, 1):
        p.box((0, ym + s * (cw - wall) / 2, zc), (cw, wall, ch), col("forge2"), cls, bevel=0.0, hull=False)
        p.box((s * (cw - wall) / 2, ym, zc), (wall, cw - 2 * wall, ch), col("forge2"), cls, bevel=0.0, hull=False)
    p.box((0, ym, h - 0.5 * cap_h), (cw - wall, cw - wall, 0.1), col("forge_dark"), cls, bevel=0.0, hull=False)
    _hull_block(p, (0, ym, zc), (cw, cw, ch))
    return h


# ---------------------------------------------------------------------------------------------- hammer
def hammer(p, cls="Props", length=2.6, head=(0.74, 1.25, 0.8), grip=0.17):
    """A smith's hammer lying along X, head at -X, the way a hammer lies: on the edge of its head and the end of
    its handle. head = (thickness along the handle, length from face to face, height); grip = the handle's radius."""
    hx, hy, hz = head
    poke = 0.08  # the handle shows this far on the other side of the head
    end = length - hx / 2 - poke  # the handle's end, from the head's middle
    tilt = math.atan2(hz / 2 - grip, end - hx / 2)
    lift = hz / 2 * math.cos(tilt) + hx / 2 * math.sin(tilt)
    with p.at(move(-(end - hx / 2 - poke) / 2, 0, lift) @ rot("Y", math.degrees(tilt))):
        p.box((0, 0, 0), (hx, hy - 0.1, hz), col("iron"), cls, bevel=0.06, hull=False)
        _hull_block(p, (0, 0, 0), (hx, hy - 0.1, hz))
        for sy in (-1, 1):  # the two bright striking faces
            p.box((0, sy * (hy / 2 - 0.06), 0), (hx * 0.76, 0.12, hz * 0.76), col("iron_light"), cls, bevel=0.0, hull=False)
        p.tube([(-hx / 2 - poke, 0, 0), (end - 0.14, 0, 0), (end, 0, 0)], [grip * 0.8, grip, grip * 0.72], col("handle"), cls, n=6, hull_w=THIN, hull_n=4)
    return hz


# ---------------------------------------------------------------------------------------------- vise and its table
def vise(p, cls="Props", w=2.9, h=2.5, d=1.5, gap=0.5, bar=None, bar_turn=0.0):
    """A bench vise: the jaws open along X round x = 0 (w = from jaw back to jaw back), the fixed jaw at +X, the
    screw and its handle bar beyond the sliding jaw at -X. The bar hangs through the screw's hub, its upper knob
    resting on it. bar = its length: None makes it as long as fits above the base, so the vise can stand anywhere;
    the sheet's long bar (2.3) reaches below z = 0, for a vise at a table's edge with the screw over the edge.
    bar_turn turns the bar round the screw (90 lays it level). Returns the height of the jaws."""
    x_in, x_out = gap / 2, w / 2
    jaw_t = 0.8 * d
    zs = 0.36 * h  # the screw's height
    nudge = C.COPLANAR["nudge"]  # the base ends a nudge short of the fixed jaw's back, not in it
    p.box((0.15 - nudge / 2, 0, 0.15), (w - 0.3 - nudge, d, 0.3), col("iron2"), cls, bevel=0.06, hull=False)
    _hull_block(p, (0.15, 0, 0.15), (w - 0.3, d, 0.3))
    lip = 0.1  # the grip plates stand this far out of the jaws
    xt = x_in + lip + 0.3 * (x_out - x_in)  # where the slanted shoulder meets the flat top
    jaw = [(x_in + lip, 0.22), (x_out, 0.22), (x_out, 0.58 * h), (xt, h - 0.03), (x_in + lip, h - 0.03)]
    for s in (1, -1):
        p.plate([(s * x, z) for x, z in jaw][::s], jaw_t, col("iron"), cls, bevel=0.03)
        p.box((s * (x_in + 0.08), 0, h - 0.26), (0.16, jaw_t - 0.12, 0.52), col("steel"), cls, bevel=0.0, hull=False)  # the grip plates
    p.box(((x_in + 0.3 - x_out - 0.12) / 2, 0, zs), (x_in + 0.3 + x_out + 0.12, 0.5 * d, 0.36), col("iron_light"), cls, bevel=0.0, hull=False)  # the slide
    xh = -x_out - VISE_SCREW
    p.tube([(-x_out - 0.08, 0, zs), (xh, 0, zs)], 0.18, col("iron_light"), cls, n=6, hull=False)
    hub = 0.3
    p.tube([(xh + 0.2, 0, zs), (xh - 0.2, 0, zs)], hub, col("iron2"), cls, n=8, hull_w=THIN, hull_n=6)
    # the handle bar: it slides down through the hub until its upper knob rests on it
    rb, rk, knob = 0.1, 0.19, 0.22
    if bar is None:
        bar = zs + hub + knob - 0.03 - 0.07
    slide = math.cos(math.radians(bar_turn)) * (hub + knob - 0.03 - bar / 2)
    us = (-bar / 2, -bar / 2 + knob, -bar / 2 + knob + 0.04, bar / 2 - knob - 0.04, bar / 2 - knob, bar / 2)
    with p.at(move(xh, 0, zs) @ rot("X", bar_turn)):
        p.tube([(0, 0, slide + u) for u in us], [rk, rk, rb, rb, rk, rk], col("steel"), cls, n=6, hull_w=THIN, hull_n=4)
    return h


def vise_table(p, cls="Props", w=4.7, d=2.6, top=4.0, thick=0.6, leg=0.8):
    """A small side table: a top of three planks on four square legs. Returns the height of its top."""
    n = 3
    pd = d / n
    p.box((0, 0, top - thick / 2 - 0.03), (w - 0.2, d - 0.2, thick - 0.1), col("crate_dark"), cls, bevel=0.0, hull=False)  # dark in the gaps
    for k in range(n):
        p.box((0, (k - (n - 1) / 2) * pd, top - thick / 2), (w, pd - 0.05, thick), col("plank" if k % 2 == 0 else "plank2"), cls, bevel=0.06, hull=False)
    _hull_block(p, (0, 0, top - thick / 2), (w, d, thick))
    inset = 0.18
    lx, ly = w / 2 - inset - leg / 2, d / 2 - inset - leg / 2
    zl = top - thick + 0.04
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.box((sx * lx, sy * ly, zl / 2), (leg, leg, zl), col("plank2"), cls, bevel=0.0, hull=False)
            _hull_block(p, (sx * lx, sy * ly, zl / 2), (leg, leg, zl))
    rail = 0.5
    for sy in (-1, 1):  # the rails under the top
        p.box((0, sy * (ly + leg / 2 - 0.2), zl - rail / 2), (2 * lx, 0.24, rail), col("plank"), cls, bevel=0.0, hull=False)
    for sx in (-1, 1):
        p.box((sx * (lx + leg / 2 - 0.2), 0, zl - rail / 2), (0.24, 2 * ly, rail), col("plank"), cls, bevel=0.0, hull=False)
        p.box((sx * lx, 0, top * 0.24), (0.3, 2 * ly, 0.3), col("plank"), cls, bevel=0.0, hull=False)  # the stretchers near the ground
    p.box((0, 0, top * 0.24), (2 * lx, 0.3, 0.28), col("plank"), cls, bevel=0.0, hull=False)
    return top


def vise_on_table(p, cls="Props", w=4.7, d=2.6, top=4.0):
    """The vise on its side table, as the sheet's front view has it: the screw over the table's left edge, the
    handle bar hanging beside it. Returns the height of the table's top."""
    vise_table(p, cls, w=w, d=d, top=top)
    vw = 2.9
    with p.at(placement(x=-(w / 2 + 0.25) + vw / 2 + VISE_SCREW, z=top)):
        vise(p, cls, w=vw, bar=2.3)
    return top


# ---------------------------------------------------------------------------------------------- gears
def _gear(p, cls, d, t, teeth, colour, bore=True, boss=None):
    """One gear standing in the XZ plane round the origin, its axle along Y, a tooth pointing along +X.
    The body is a disc; the teeth are bars through it, a little thinner than the disc."""
    R = d / 2
    rc, tw = R * 0.74, R * 0.36  # the body's corners, and how wide a tooth is
    thin = THIN / C.BRICK  # the small outline's width in brick studs
    a = math.pi / teeth
    closed = rc * math.cos(a) * math.sin(a) <= tw / 2 + thin  # the teeth's outlines meet over the body between them
    p.tube([(0, -t / 2, 0), (0, t / 2, 0)], rc, col(colour), cls, n=teeth, hull=not closed, hull_w=THIN)
    bars = [(k, 2 * R, 0.0) for k in range(teeth // 2)] if teeth % 2 == 0 else [(k, R, R / 2) for k in range(teeth)]
    stag = C.COPLANAR["stagger"]
    step = min(stag, 0.04 / max(len(bars) - 1, 1))  # the bars cross inside the disc: each a step along the axle from the next, so no two share a face
    for k, length, cx in bars:
        dy = (k - (len(bars) - 1) / 2) * step
        with p.at(rot("Y", 360.0 * k / teeth)):
            p.box((cx, dy, 0), (length, t - 0.06, tw), col(colour), cls, bevel=0.0, hull=False)
            _hull_block(p, (cx, dy, 0), (length, max(t - 0.08 - 2 * thin, 0.04), tw), width=THIN)  # thinner: it stays inside the disc's faces
    proud = 0.04
    if boss:
        proud = 0.14
        p.tube([(0, -t / 2 - 0.05, 0), (0, t / 2 + 0.05, 0)], R * 0.4, col(boss), cls, n=8, hull=False)
    if bore:  # a stagger narrower than a tooth, so its sides do not lie in the sides of the bars through it
        p.box((0, 0, 0), (R * 0.36 - stag, t + proud, R * 0.36 - stag), col("iron2"), cls, bevel=0.0, hull=False)
    return R * (math.cos(math.pi / teeth) + 0.18 * math.sin(math.pi / teeth))  # how high its middle is when it stands on two teeth


def gear(p, cls="Props", d=1.5, t=0.34, teeth=8, flat=False, colour="steel"):
    """One gear, d from tooth tip to tooth tip and t thick: standing on two teeth with its face toward -Y, or
    (flat=True) lying on the ground."""
    R = d / 2
    stand = R * (math.cos(math.pi / teeth) + 0.18 * math.sin(math.pi / teeth))
    mat = move(0, 0, t / 2 + 0.07) @ rot("X", 90) if flat else move(0, 0, stand) @ rot("Y", 180.0 / teeth)
    with p.at(mat):
        _gear(p, cls, d, t, teeth, colour, boss="iron_light" if colour != "iron_light" else "steel")
    return t + 0.14 if flat else 2 * stand


def gears(p, cls="Props", d=1.5, t=0.34):
    """A pile of five gears: two lying on each other, one standing on them, two leaning on the heap in front.
    d = the biggest gear from tip to tip, t = how thick they are."""
    lying = ((0.03, -0.22, 0.93, 10, "iron_light"), (-0.03, 0.1, 0.87, 37, "steel"))  # x, y, size, yaw, colour
    for layer, (x, y, s, yaw, colour) in enumerate(lying):
        with p.at(move(x * d, y * d, (layer + 0.5) * t - 0.02 * layer) @ rot("Z", yaw) @ rot("X", 90)):
            _gear(p, cls, s * d, t, 6, colour, bore=False)
    top = len(lying) * t - 0.04
    standing = ((0.0, 0.3, top, 1.0, 0, -5, "steel2"), (-0.56, -0.12, 0.0, 0.93, -30, -14, "steel"), (0.58, -0.1, 0.0, 0.87, 30, -16, "iron_light"))
    for x, y, z, s, yaw, tilt, colour in standing:  # x, y, z of the foot, size, yaw, lean, colour
        R = s * d / 2
        zc = R * (math.cos(math.pi / 8) + 0.18 * math.sin(math.pi / 8))
        z += t / 2 * math.sin(math.radians(abs(tilt)))
        with p.at(move(x * d, y * d, z) @ rot("Z", yaw) @ rot("X", tilt) @ move(0, 0, zc) @ rot("Y", 22.5)):
            _gear(p, cls, s * d, t, 8, colour)


# ---------------------------------------------------------------------------------------------- toolbox
def toolbox(p, cls="Props", w=3.7, h=1.6, d=1.5, handle=0.6):
    """A closed tool chest: rust-brown box, lid with slanted shoulders, two pale latches on the front, a dark
    carrying handle that stands `handle` above the lid. Returns the lid's height."""
    lid = h * 0.42
    zb = h - lid
    p.box((0, 0, zb / 2), (w - 0.08, d - 0.08, zb), col("toolbox2"), cls, bevel=0.05, hull=False)
    _hull_block(p, (0, 0, zb / 2), (w - 0.08, d - 0.08, zb))
    cut = lid * 0.5
    prof = [(-d / 2, zb - 0.04), (d / 2, zb - 0.04), (d / 2, h - cut), (d / 2 - cut * 0.8, h), (-d / 2 + cut * 0.8, h), (-d / 2, h - cut)]
    with p.at(rot("Z", 90)):
        p.plate(prof, w, col("toolbox"), cls, bevel=0.03)
    for sx in (-1, 1):
        p.box((sx * 0.29 * w, -d / 2 - 0.03, zb + 0.02), (0.42, 0.14, 0.56), col("steel2"), cls, bevel=0.0, hull=False)  # latches
        p.box((sx * 0.29 * w, -d / 2 - 0.08, zb - 0.1), (0.22, 0.08, 0.14), col("iron2"), cls, bevel=0.0, hull=False)
        p.box((sx * 0.29 * w, d / 2 + 0.01, zb), (0.5, 0.1, 0.3), col("iron2"), cls, bevel=0.0, hull=False)  # hinges
    hw, bar = 0.26 * w, 0.2
    zt = h + handle
    grip = [(hw - bar, h - 0.1), (hw, h - 0.1), (hw, zt - 0.15), (hw - 0.15, zt), (-hw + 0.15, zt), (-hw, zt - 0.15), (-hw, h - 0.1), (-hw + bar, h - 0.1),
            (-hw + bar, zt - bar - 0.07), (-hw + bar + 0.07, zt - bar), (hw - bar - 0.07, zt - bar), (hw - bar, zt - bar - 0.07)]
    p.plate(grip, 0.24, col("iron2"), cls, bevel=0.0, hull_w=THIN)
    for sx in (-1, 1):
        p.box((sx * (hw - bar / 2), 0, h + 0.04), (bar + 0.16, 0.4, 0.1), col("iron2"), cls, bevel=0.0, hull=False)
    return h


# ---------------------------------------------------------------------------------------------- tool rack
def _spanner(p, cls, x, y, seat, length, k=1.0):
    """An open-ended spanner standing in a slot, jaws up: its shoulders rest on z = seat."""
    s, hw, jaw = 0.1 * k, 0.33 * k, 0.13 * k
    L = length
    pts = [(-s, 0), (s, 0), (s, L - 0.62 * k), (hw, L - 0.4 * k), (hw, L - 0.08 * k), (hw - 0.08 * k, L), (jaw, L), (jaw, L - 0.3 * k), (-jaw, L - 0.3 * k), (-jaw, L),
           (-hw + 0.08 * k, L), (-hw, L - 0.08 * k), (-hw, L - 0.4 * k), (-s, L - 0.62 * k)]
    z0 = seat - (L - 0.55 * k)
    p.plate([(x + a, z0 + b) for a, b in pts], 0.12, col("steel"), cls, bevel=0.0, y=y, hull=False)


def tool_rack(p, cls="Props", w=3.8, h=2.7, depth=0.3):
    """A wooden tool rack for a wall: it hangs, so its back is on y = 0, its face toward -Y and its lower edge on
    z = 0. A dark board in a frame, a slotted ledge on the upper rail, and three tools standing in the slots: a
    screwdriver and two open-ended spanners."""
    p.box((0, -0.06, h / 2), (w - 0.3, 0.12, h - 0.3), col("crate_dark"), cls, bevel=0.0, hull=False)
    for sx in (-1, 1):
        p.box((sx * (w / 2 - 0.17), -depth * 0.43, h / 2), (0.34, depth * 0.86, h), col("plank2"), cls, bevel=0.0, hull=False)
    rails = (h * 0.28, h * 0.78)
    for z in rails:
        p.box((0, -depth / 2 - 0.01, z), (w - 0.08, depth - 0.02, 0.4), col("plank"), cls, bevel=0.04, hull=False)
    _hull_block(p, (0, -depth / 2, h / 2), (w, depth, h))
    seat = rails[1] + 0.02  # the top of the ledge the tools stand in
    p.box((0, -depth - 0.14, seat - 0.06), (w - 0.5, 0.3, 0.12), col("plank2"), cls, bevel=0.0, hull=False)
    yt = -depth - 0.14  # the tools' plane
    pitch = w * 0.29
    # the screwdriver: red handle up, blade down
    xd = -pitch
    p.tube([(xd, yt, seat + 0.62), (xd, yt, seat + 0.52), (xd, yt, seat - 0.02)], [0.12, 0.18, 0.15], col("handle_red"), cls, n=6, hull=False)
    p.tube([(xd, yt, seat + 0.05), (xd, yt, seat - 1.2), (xd, yt, seat - 1.38)], [0.065, 0.065, 0.045], col("steel"), cls, n=5, hull=False)
    _spanner(p, cls, 0.0, yt, seat, h * 0.72)
    _spanner(p, cls, pitch, yt, seat, h * 0.62, k=0.86)
    return h


PROPS = {
    "anvil": (anvil, {}),
    "forge": (forge, {}),
    "hammer": (hammer, {}),
    "vise": (vise, {}),
    "vise_table": (vise_table, {}),
    "vise_on_table": (vise_on_table, {}),
    "gears": (gears, {}),
    "gear": (gear, {}),
    "gear_flat": (gear, {"flat": True}),
    "toolbox": (toolbox, {}),
    "tool_rack": (tool_rack, {}),
}
