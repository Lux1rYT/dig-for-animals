"""Dig for Animals: the dig-site things both stands share (concept sheets 13 and 14): the wheelbarrow, the fossils
on the ground and in the walls, the gems, the little wall sign and a loose brick. They tie the stands to the game's
digging.

Every prop is built in BRICK studs (kit_config.BRICK Roblox studs each) at the origin: base on z = 0, front toward
-Y, upright, the middle of its footprint on x = 0, y = 0. Three hang on a wall and say so in their docstring
(fossil_paw, fossil_bone, plaque): they are built in the XZ plane round the origin (their middle on x = 0, z = 0),
back on y = 0, face toward -Y, so a stand turns them round their middle with placement(roll=...).
Same rules as props_common.py: chunky forms, no studs on props, palette colours by name, small parts without an
outline, few triangles. PROPS at the bottom lists the props for preview_props.py.
"""
import math

from mathutils import Vector

import kit_config as C
from brickkit import K, col, move, placement, rot, shaded
from props_common import bone

THIN = C.OUTLINE["width_small"]
FINE = THIN * 0.65  # for the low reliefs on a wall: a slanted rim pushes its outline out further than its width
COLOURS = {  # colours used here that kit_config.PALETTE does not have yet
    "gem_pink": "#E8679A",
    "gem_pink2": "#B5477C",
    "gem_teal": "#5FD3C4",
    "gem_teal2": "#36A093",
    "tray_rim": "#A8A297",
}
RELIEF = ((0.0, 1.0), (0.6, 0.74))  # a low round pad on a wall: (height share, radius share) of a mound's rings
# A paw print about 1.44 across and 1.3 high round (0, 0). The big pad's outline (x, z), wide toward the toes;
# then the four toes from left to right: x, z, width, height, turn (degrees, clockwise).
PAW_PAD = ((0.0, -0.63), (0.3, -0.5), (0.44, -0.22), (0.32, -0.01), (0.0, 0.04), (-0.32, -0.01), (-0.44, -0.22), (-0.3, -0.5))
PAW_TOES = ((-0.57, 0.19, 0.27, 0.36, -54.0), (-0.235, 0.46, 0.30, 0.40, -19.0), (0.235, 0.46, 0.30, 0.40, 19.0), (0.57, 0.19, 0.27, 0.36, 54.0))
PAW_ACROSS = 1.44
# The right end of a bone 1.52 long lying along X, from under its shaft round the two knobs to over its shaft (x, z);
# the left end is the same turned half round.
BONE_END = ((0.40, -0.11), (0.52, -0.26), (0.66, -0.29), (0.76, -0.18), (0.70, 0.0), (0.76, 0.18), (0.66, 0.29), (0.52, 0.26), (0.40, 0.11))
BONE_LENGTH = 1.52


def _own(name):
    """A colour of this file: from the palette once COLOURS is merged into it, from COLOURS until then."""
    return col(name) if name in C.PALETTE else col(COLOURS[name])


def _paw(p, cls, size, thick, colour, seed=0, y=0.0, lump=0.05, profile=RELIEF, bevel=0.03, hull=True):
    """A paw print in the XZ plane, its back on `y`, standing out toward -Y: the big pad a plate with a round rim,
    the toes low round reliefs."""
    s = size / PAW_ACROSS
    p.plate([(x * s, z * s) for x, z in PAW_PAD], thick, colour, cls, bevel=bevel, y=y - thick / 2, hull=hull, hull_w=THIN)
    for k, (x, z, w, h, turn) in enumerate(PAW_TOES):
        with p.at(move(x * s, y, z * s) @ rot("Y", turn) @ rot("X", 90)):
            p.mound((0, 0, 0), (w * s, h * s, thick), colour, cls, n=6, seed=seed + k, lump=lump, hull=hull, hull_w=FINE, profile=profile)


# ---------------------------------------------------------------------------------------------- wheelbarrow
def wheelbarrow(p, cls="Props", length=8.0, width=3.5, rim=4.4, deep=2.5, wheel=2.0, wall=0.34, rise=0.3, load=True, heap=1.3, seed=4, gems=()):
    """A wheelbarrow along Y, its wheel toward -Y: a deep metal tray with a lighter rim, one fat tyre on a steel
    fork, two V legs at the back, two wooden handles with darker grips. length = with the handles, rim = the height
    of the tray's rim (in its middle: it stands `rise` higher at the back than at the nose), deep = the tray's
    depth, wall = how thick its metal is. load=True heaps it with dirt (heap = how far above the rim), two bones
    and a skull; gems = kinds of gem egg (props gem_egg) set into the heap's flanks. Returns the height of the rim."""
    sides = 10  # of the tyre
    R = wheel / 2
    zw = R * math.cos(math.pi / sides)  # the tyre stands on a flat of its rim
    yw = -length / 2 + R  # the wheel's middle
    z0, zn, zr = rim - deep, rim - rise / 2, rim + rise / 2  # the tray's underside, its rim at the nose and at the back
    kf, kb, kx = 0.76, 0.44, 0.30  # how far the nose, the back wall and each side lean out per stud of height
    yf = yw - 0.25 * wheel + kf * deep  # the underside's front: the nose reaches out over the wheel
    yb = yf + 0.7 * length - (kf + kb) * deep  # and its back
    h1 = width / 2
    h0 = h1 - kx * deep  # half the width of the rim and of the underside
    tf, tb, ts = (wall * math.hypot(1, k) for k in (kf, kb, kx))  # the walls' thickness, measured level
    metal, inside, lip, steel = col("tray"), col("tray2"), _own("tray_rim"), col("steel")

    def front(z):  # the outer face of the nose at a height
        return yf - kf * (z - z0)

    def back(z):  # the outer face of the back wall
        return yb + kb * (z - z0)

    def half(z):  # half the tray's width
        return h0 + kx * (z - z0)

    # The tray. Its length section (nose, floor, back wall) is one piece, drawn in (y, z) and as wide as the tray;
    # the two side walls are plates that lean out and stand a hair proud of it.
    zi = z0 + wall
    trough = [(yf, z0), (yb, z0), (back(zr), zr), (back(zr) - tb, zr), (back(zi) - tb, zi), (front(zi) + tf, zi), (front(zn) + tf, zn), (front(zn), zn)]
    paint = [inside, metal, lip, inside, inside, inside, lip, metal] + [metal] * 12  # per edge of the section, then its two ends
    p.plate(trough, 2.0, paint, cls, bevel=0.0, fn=lambda co: Vector((co.y * (half(co.z) - ts / 2), co.x, co.z)))
    side = K.inset([(yf, z0), (yb, z0), (back(zr), zr), (front(zn), zn)], -0.03)
    for sx in (-1, 1):
        p.plate(side, ts, [metal, metal, lip, metal, inside, metal, inside, metal], cls, bevel=0.0,
                fn=lambda co, sx=sx: Vector((sx * (half(co.z) - ts / 2 + co.y), co.x, co.z)))
    # the wheel: a fat tyre with a steel hub
    a = 0.25 * wheel  # half the tyre's width
    p.tube([(-a, yw, zw), (-a * 0.55, yw, zw), (a * 0.55, yw, zw), (a, yw, zw)], [R * 0.78, R, R, R * 0.78], col("rubber"), cls, n=sides, hull=False)
    p.hull_tube([(-a, yw, zw), (a, yw, zw)], [R, R], n=sides)
    p.tube([(-a - 0.08, yw, zw), (a + 0.08, yw, zw)], R * 0.46, steel, cls, n=6, hull=False)
    bar = 0.23  # the steel tube of fork and legs
    for sx in (-1, 1):
        # the fork: from the axle up to the tray's underside
        p.tube([(sx * (a + bar), yw, zw), (sx * (h0 - 0.25), yf + 0.3, z0 + wall / 2)], bar, steel, cls, n=4, hull=False)
        # a leg: a V, one arm down from the underside, one from the back wall, meeting in a foot on the ground
        foot = Vector((sx * (h0 + 0.22), yb + 0.3, 0.09))
        up = z0 + 0.52 * deep
        p.tube([(sx * (h0 - 0.1), yb - 0.8, z0 + wall / 2), foot], bar, steel, cls, n=4, hull=False)
        p.tube([foot, (foot.x, back(up) - 0.07, up)], bar, steel, cls, n=4, hull=False)
        # a handle: a wooden bar along the outside of the side wall, rising past the back corner to the grip
        s0 = Vector((sx * (half(rim - 1.1) + 0.02), back(zr) - 2.0, rim - 1.1))
        s1 = Vector((sx * (h1 + 0.05), length / 2, rim - 0.05))
        p.tube([s0, s0.lerp(s1, 0.08), s0.lerp(s1, 0.97)], [0.0, 0.22, 0.22], col("handle"), cls, n=6, hull_w=THIN)
        p.tube([s0.lerp(s1, 0.62), s1], 0.31, col("toolbox2"), cls, n=6, hull_w=THIN)
    if load:
        zs = zn - 0.2  # the dirt's surface inside the tray
        y_lo, y_hi = front(zs) + tf, back(zs) - tb  # the hollow at that height
        w_in = 2 * (half(zs) - ts)
        yc, span = (y_lo + y_hi) / 2, y_hi - y_lo
        p.box((0, (y_lo - tf / 2 + y_hi + tb / 2) / 2, zs - 0.08), (w_in + ts, span + (tf + tb) / 2, 0.16), col("dirt"), cls, bevel=0.0, hull=False)
        zb, top = zs - 0.1, rim + heap - (zs - 0.1)  # the heap: where it starts and how high it is
        p.mound((0, yc, zb), (w_in * 0.96, span * 0.94, top), col("dirt_light"), cls, n=8, seed=seed, lump=0.1, profile=((0.0, 1.0), (0.45, 0.84), (0.82, 0.46)))
        with p.no_outline():  # small things in the tray: their dark line costs as much again and is hardly seen
            with p.at(placement(-0.7, yc - 1.4, zb + top * 0.36, yaw=-125, roll=-34)):  # a bone sticking out over the nose
                bone(p, cls, length=2.2, r=0.19)
            with p.at(placement(0.55, yc + 1.15, zb + top * 0.5, yaw=28, roll=12)):  # one lying at the back
                bone(p, cls, length=1.9, r=0.17)
            with p.at(placement(0.1, yc - 0.05, zb + top * 0.86, yaw=28, tilt=-6, size=0.95)):
                skull(p, cls)
            for (gx, gy, share, yaw), kind in zip(((0.75, -0.55, 0.58, 20), (-0.7, 0.45, 0.63, -35)), gems):  # sunk a little into the heap
                with p.at(placement(gx, yc + gy, zb + top * share, yaw=yaw, size=1.25)):
                    gem_egg(p, cls, kind=kind)
    return rim


# ---------------------------------------------------------------------------------------------- fossils on the ground
def ribcage(p, cls="Props", length=4.0, height=1.9, ribs=6, lean=0.2):
    """A small fossil skeleton lying on the ground along X, its head end toward +X: the spine on the ground, the
    ribs standing up from it as open hoops that get smaller toward the tail, a neck that rises to a knob of a head.
    lean = how far the ribs lean back toward the tail per stud of height."""
    s, v = length / 4.0, height / 1.9
    spine = ((-2.0, 0.10, 0.0), (-1.55, 0.13, 0.10), (0.95, 0.19, 0.17), (1.38, 0.42, 0.17), (1.6, 0.95, 0.15), (1.6, 1.35, 0.14))  # x, z, radius
    p.tube([(x * s, 0, z * v) for x, z, r in spine], [r * s for x, z, r in spine], col("bone2"), cls, n=5, hull_w=THIN)
    # the head: a knob with two dark eye holes
    p.tube([(1.2 * s, 0, 1.52 * v), (1.42 * s, 0, 1.58 * v), (1.8 * s, 0, 1.52 * v), (2.0 * s, 0, 1.46 * v)], [0.0, 0.3 * s, 0.25 * s, 0.0], col("bone"), cls, n=6, hull_w=THIN)
    for sy in (-1, 1):
        c, n = Vector((1.6 * s, sy * 0.235 * s, 1.55 * v + 0.14 * s)), Vector((0.0, sy * 0.866, 0.5))
        p.tube([c - n * 0.15 * s, c, c + n * 0.02 * s], [0.0, 0.075 * s, 0.0], col("ink"), cls, n=4, hull=False)
    r = 0.1 * s
    for k in range(ribs):
        f = k / max(ribs - 1, 1)  # 0 at the tail, 1 at the head
        x, zs = (-1.35 + 2.3 * f) * s, (0.13 + 0.06 * f) * v
        ry, rz = (0.34 + 0.28 * f) * s, (0.40 + 0.34 * f) * v
        pts = []
        for a in (-152, -118, -62, 0, 62, 118, 152):  # degrees round the hoop, 0 = on the spine
            z = zs + rz * (1 - math.cos(math.radians(a)))
            pts.append((x - lean * (z - zs), ry * math.sin(math.radians(a)), z))
        p.tube(pts, [0.0] + [r] * 5 + [0.0], col("bone"), cls, n=4, hull_w=THIN)
    return height


def skull(p, cls="Props", size=1.5):
    """A small animal skull lying on the ground, looking toward -Y: a round cranium, a short snout, two dark eye
    sockets, a nose hole and two little fangs. size = how wide it is."""
    s = size / 1.48
    y0 = 0.2 * s  # the cranium's middle: the snout reaches forward of the origin
    dome = ((0.0, 0.40), (0.24, 0.68), (0.62, 0.74), (0.98, 0.58), (1.2, 0.0))  # z, radius
    p.tube([(0, y0, z * s) for z, r in dome], [r * s for z, r in dome], col("bone"), cls, n=8, squash=(0.94, 1.0), hull_w=THIN)
    p.tube([(0, y0 - 0.38 * s, 0.40 * s), (0, y0 - 0.95 * s, 0.34 * s), (0, y0 - 1.14 * s, 0.31 * s)], [0.43 * s, 0.34 * s, 0.2 * s], col("bone"), cls, n=6,
           squash=(1.0, 0.74), hull_w=THIN)
    for sx in (-1, 1):
        c, n = Vector((sx * 0.29 * s, y0 - 0.54 * s, 0.74 * s)), Vector((sx * 0.38, -0.83, 0.40)).normalized()
        p.tube([c - n * 0.3 * s, c, c + n * 0.035 * s], [0.0, 0.21 * s, 0.0], col("ink"), cls, n=6, hull=False)
        p.tube([(sx * 0.2 * s, y0 - 0.98 * s, 0.2 * s), (sx * 0.2 * s, y0 - 1.0 * s, 0.06 * s)], [0.06 * s, 0.0], col("white"), cls, n=4, hull=False)
    # the nose hole: a dark triangle, point down, on the snout's tip
    c, n = Vector((0, y0 - 1.14 * s, 0.34 * s)), Vector((0, -0.94, 0.34)).normalized()
    p.tube([c - n * 0.15 * s, c + n * 0.012 * s, c + n * 0.03 * s], [0.0, 0.115 * s, 0.0], col("ink"), cls, n=3, mat=move(*c) @ rot(n, -90) @ move(*(-c)), hull=False)
    return 1.2 * s


# ---------------------------------------------------------------------------------------------- gems
def gem_egg(p, cls="Props", kind="pink", size=0.8):
    """A cut gem, "pink" or "teal": six facets up to the girdle, six more up to a flat table. size = across the
    girdle. Returns its height."""
    base, deep = _own("gem_" + kind), _own("gem_" + kind + "2")
    light = shaded(base, "LIGHT")
    R = size / 2
    facets = [deep, base] * 3 + [light, base] * 3 + [deep] * 6 + [light] * 6  # pavilion, crown, underside, table
    p.tube([(0, 0, 0), (0, 0, 0.62 * R), (0, 0, 1.22 * R)], [0.36 * R, R, 0.6 * R], facets, cls, n=6, hull_w=THIN)
    return 1.22 * R


# ---------------------------------------------------------------------------------------------- fossils in a wall
def fossil_paw(p, cls="Props", size=1.4, thick=0.12, seed=1, up=0.0):
    """A paw print fossil for a wall: one big pad and four toe pads as low round reliefs. It hangs: built in the XZ
    plane round the origin, back on y = 0, face toward -Y. size = across, thick = how far it stands out; up lifts
    it (the preview shows it above the ground)."""
    with p.at(move(0, 0, up)):
        _paw(p, cls, size, thick, col("paw"), seed)


def fossil_bone(p, cls="Props", length=1.4, thick=0.12, angle=35.0, up=0.0):
    """A bone set into a wall: half a bone in relief, a shaft with two knobs at each end, cut as one plate with a
    round rim. It hangs: built in the XZ plane round the origin, back on y = 0, face toward -Y. angle turns it
    anticlockwise as seen from the front; up lifts it (the preview shows it above the ground). It sits a nudge deep in
    the wall: where it runs under a plaque, neither its back nor its face lies in the plaque's."""
    s = length / BONE_LENGTH
    outline = [(x * s, z * s) for x, z in BONE_END] + [(-x * s, -z * s) for x, z in BONE_END]
    with p.at(move(0, 0, up) @ rot("Y", -angle)):
        p.plate(outline, thick, col("bone2"), cls, bevel=0.03, y=-thick / 2 + C.COPLANAR["nudge"], hull_w=THIN)


def plaque(p, cls="Props", w=2.5, h=2.0, thick=0.25, icon="paw", frame=0.24, up=0.0):
    """A small wooden sign for a wall: a board in a darker frame with one pictogram instead of text, a paw
    (icon="paw") or a pickaxe (icon="pick"). It hangs: built in the XZ plane round the origin, back on y = 0, face
    toward -Y. frame = the frame's width; up lifts it (the preview shows it above the ground)."""
    board = thick * 0.6  # the board lies this deep; the frame stands proud of it
    mark = 0.06  # how far the pictogram stands out of the board
    with p.at(move(0, 0, up)):
        p.brick((-w / 2 + frame / 2, -board, -h / 2 + frame / 2), (w - frame, board - 0.03, h - frame), col("sign"), cls, studs=False, decals="none", grain="x",
                bevel=0.0, hull=False)
        for sz in (-1, 1):
            p.box((0, -thick / 2, sz * (h - frame) / 2), (w, thick, frame), col("crate_dark"), cls, bevel=0.0, hull=False)
        for sx in (-1, 1):
            p.box((sx * (w - frame) / 2, -thick / 2, 0), (frame, thick, h - 2 * frame), col("crate_dark"), cls, bevel=0.0, hull=False)
        p.hull_box((0, -thick / 2, 0), (w, thick, h))
        ink = col("sign_text")
        if icon == "paw":
            _paw(p, cls, 0.72 * (h - 2 * frame) * PAW_ACROSS / 1.3, mark, ink, y=-board + 0.01, lump=0.0, profile=((0.0, 1.0),), bevel=0.0, hull=False)
        elif icon == "pick":
            k = (h - 2 * frame) / 1.5
            with p.at(rot("Y", -38)):
                p.box((0, -board - mark / 2 + 0.01, -0.05 * k), (0.15 * k, mark, 1.2 * k), ink, cls, bevel=0.0, hull=False)
                head = [(-0.66, 0.2), (-0.32, 0.37), (0.0, 0.42), (0.32, 0.37), (0.66, 0.2), (0.36, 0.53), (0.0, 0.62), (-0.36, 0.53)]
                nudge = C.COPLANAR["nudge"]  # the head reaches a nudge deeper into the board than the handle: their backs apart
                p.plate([(x * k, z * k) for x, z in head], mark + 0.02 + nudge, ink, cls, bevel=0.0, y=-board - mark / 2 + nudge / 2, hull=False)


# ---------------------------------------------------------------------------------------------- a loose brick
def loose_brick(p, cls="Props", studs=(1, 2), h=1.0, colour="post2"):
    """A loose stud brick lying on the ground to scatter, its long side along Y. studs = how many across and
    along. Returns its height."""
    nx, ny = studs
    p.brick((-nx / 2, -ny / 2, 0), (nx, ny, h), col(colour), cls, studs=True, decals="sides")
    return h


PROPS = {
    "wheelbarrow": (wheelbarrow, {}),
    "wheelbarrow_empty": (wheelbarrow, {"load": False}),
    "ribcage": (ribcage, {}),
    "skull": (skull, {}),
    "gem_egg": (gem_egg, {"kind": "pink"}),
    "gem_egg_teal": (gem_egg, {"kind": "teal"}),
    "fossil_paw": (fossil_paw, {"up": 3.0}),
    "fossil_bone": (fossil_bone, {"up": 3.0}),
    "plaque": (plaque, {"icon": "paw", "up": 3.0}),
    "plaque_pick": (plaque, {"icon": "pick", "up": 3.0}),
    "loose_brick": (loose_brick, {}),
}
