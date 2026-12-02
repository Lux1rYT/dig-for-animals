"""Dig for Animals: what tells the stalls apart from far away (the council review of 2026-11-30: at 30 to 60 studs
every stall was "a brown box with a coloured roof").

A sign board stands on the roof's back edge, framed in the stall's colour, its face left plain for Studio to put the
station's name or icon on (socket SignFace). An emblem stands on top of it: an anvil with a hammer for the Upgrade
stall, a gold coin with a paw print for the Sell stall (the game buys animals for coins).

Built in brick studs at the origin like every prop (base on z = 0, front toward -Y).
"""
import math

import kit_config as C
import props_workshop as PW
from brickkit import col, move, placement, rot

COLOURS = {"coin": "#F2C230", "coin_dark": "#C38A1A"}


def sign_board(p, cls="Props", w=12.0, h=3.6, t=0.6, frame=0.55, colour="purple", board="#EFE3C4"):
    """A plank board in a frame of the stall's colour, standing upright, its plain face toward -Y.
    Returns (height of its top, the face's middle, the back face's middle, the face's size), all in brick studs."""
    # the frame: four bars
    p.box((0, 0, frame / 2), (w, t, frame), col(colour), cls, bevel=0.06, hull=False)
    p.box((0, 0, h - frame / 2), (w, t, frame), col(colour), cls, bevel=0.06, hull=False)
    for sx in (-1, 1):
        p.box((sx * (w - frame) / 2, 0, h / 2), (frame, t, h - 2 * frame + 0.02), col(colour), cls, bevel=0.06, hull=False)
    # the board inside it, a little behind the frame's face
    p.box((0, 0.08, h / 2), (w - 2 * frame + 0.04, t - 0.16, h - 2 * frame + 0.04), col(board), cls, bevel=0.0, hull=False)
    p.hull_box((0, 0, h / 2), (w, t, h))
    face = (0.0, -t / 2 + 0.08, h / 2)
    back = (0.0, 0.08 + (t - 0.16) / 2, h / 2)
    return h, face, back, (w - 2 * frame, h - 2 * frame)


def emblem_base(p, cls="Props", w=5.2, d=1.8, h=0.6, colour="purple"):
    """The block an emblem stands on, wider than the sign's top bar."""
    p.box((0, 0, h / 2), (w, d, h), col(colour), cls, bevel=0.06)
    return h


def emblem_anvil(p, cls="Props", size=1.55):
    """A big anvil with a hammer leaning on it: the smithy, where gear is made better. A light steel, so it reads
    against the sky and the purple roof."""
    with p.at(placement(0, 0, 0, size=size)):
        top = PW.anvil(p, cls, metal=("steel", "iron_light", "steel2"))
        with p.at(placement(1.0, -0.55, top - 0.05, yaw=-20, tilt=0, roll=-62)):
            PW.hammer(p, cls)
    return top * size


def emblem_coin(p, cls="Props", r=2.05, t=1.0, rim=0.3, colour="#F2C230", dark="#C38A1A"):
    """A gold coin standing on its edge with a paw print on both faces: animals are sold here, for coins."""
    zc = r + 0.15
    p.tube([(0, -t / 2, zc), (0, t / 2, zc)], r, col(colour), cls, n=16, hull_w=C.OUTLINE["width"])
    for side in (-1, 1):  # a raised rim and the paw on each face
        p.ring((0, side * (t / 2 + 0.02), zc), r - rim / 2 - 0.05, rim / 2, col(dark), cls, axis="Y", n=4, m=16, hull=False)
        pads = [(0.0, -0.5, 0.86, 0.66)] + [(dx, dz, 0.28, 0.36) for dx, dz in ((-1.06, 0.42), (-0.4, 0.88), (0.4, 0.88), (1.06, 0.42))]
        for (x, z, rx, rz) in pads:
            oval = [(x + rx * math.cos(2 * math.pi * k / 10), zc + z + rz * math.sin(2 * math.pi * k / 10)) for k in range(10)]
            p.plate(oval, 0.14, col(dark), cls, bevel=0.0, y=side * (t / 2 + 0.07), hull=False)
    # a small stand so the coin does not balance on a point
    p.box((0, 0, 0.12), (1.6, 0.9, 0.24), col(dark), cls, bevel=0.04, hull=False)
    return 2 * r + 0.15


def coin_stack(p, cls="Props", coins=4, r=0.78, t=0.26, colour="#F2C230", dark="#C38A1A"):
    """A small stack of gold coins lying flat, each a little off the one below: for the Sell counter."""
    for k in range(coins):
        dx, dy = 0.07 * ((k * 5) % 3 - 1), 0.06 * ((k * 7) % 3 - 1)
        z = k * (t + 0.01)
        p.tube([(dx, dy, z), (dx, dy, z + t)], r, col(colour if k % 2 == 0 else dark), cls, n=10, hull=False)
    p.hull_tube([(0, 0, 0), (0, 0, coins * (t + 0.01))], [r + 0.08, r + 0.08], n=10)
    return coins * (t + 0.01)


def emblem_coin_turned(p, cls="Props", turn=30.0):
    """The coin turned a little, so from the side it is a disc, not a spike (council round 3)."""
    with p.at(rot("Z", turn)):
        return emblem_coin(p, cls)


ANVIL_SILHOUETTE = [(-1.8, 0.0), (1.8, 0.0), (1.8, 0.3), (1.05, 0.55), (0.85, 1.0), (1.25, 1.55), (2.9, 2.15), (1.5, 2.45),
                    (-2.3, 2.45), (-2.3, 1.75), (-1.35, 1.5), (-0.85, 1.0), (-1.05, 0.55), (-1.8, 0.3)]  # foot, waist, horn to +X, heel
PAW_PADS = [(0.0, -0.5, 0.86, 0.66), (-1.06, 0.42, 0.28, 0.36), (-0.4, 0.88, 0.28, 0.36), (0.4, 0.88, 0.28, 0.36), (1.06, 0.42, 0.28, 0.36)]


def panel_emblem(p, cls, kind, colour, y, zc, size=1.0, ink="ink", border=0.16, depth=0.06):
    """A flat emblem on a wall whose face looks toward +Y (the pit side of the stalls' back panel): "anvil" (a
    silhouette) or "paw" (a paw print), in a colour on a dark border. y = the wall's face, zc = the emblem's middle
    height, size = its scale; all in brick studs."""
    if kind == "anvil":
        x0, x1 = min(x for x, _ in ANVIL_SILHOUETTE), max(x for x, _ in ANVIL_SILHOUETTE)
        z0, z1 = min(z for _, z in ANVIL_SILHOUETTE), max(z for _, z in ANVIL_SILHOUETTE)
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        w, h = (x1 - x0) * size, (z1 - z0) * size
        shape = [((x - cx) * size, (z - cz) * size + zc) for x, z in ANVIL_SILHOUETTE]
        edge = [(x * (1 + 2 * border / w), (z - zc) * (1 + 2 * border / h) + zc) for x, z in shape]  # a slightly larger copy behind
        shapes = [(edge, shape)]
    elif kind == "paw":
        shapes = []
        for (x, z, rx, rz) in PAW_PADS:
            oval = [((x + rx * math.cos(2 * math.pi * k / 12)) * size, zc + (z + rz * math.sin(2 * math.pi * k / 12)) * size) for k in range(12)]
            edge = [((x + (rx + border / size) * math.cos(2 * math.pi * k / 12)) * size, zc + (z + (rz + border / size) * math.sin(2 * math.pi * k / 12)) * size) for k in range(12)]
            shapes.append((edge, oval))
    else:
        raise KeyError(kind)
    step = C.COPLANAR["stagger"]
    for k, (edge, shape) in enumerate(shapes):
        # the toes' dark rims overlap their neighbours' and the panel frame's bar: each pad sits a stagger deeper in the
        # wall than its neighbours (the first not at all, then 1, 2, 1, 2 steps), so no two of them share a face
        yk = y - step * (0 if k == 0 else 2 - k % 2)
        p.plate(edge, 0.04, col(ink), cls, bevel=0.0, y=yk + 0.02, hull=False)
        p.plate(shape, depth, col(colour), cls, bevel=0.0, y=yk + 0.04 + depth / 2, hull=False)


EMBLEMS = {"anvil": emblem_anvil, "coin": emblem_coin_turned}

PROPS = {
    "sign_board": (sign_board, {}),
    "emblem_anvil": (emblem_anvil, {}),
    "emblem_coin": (emblem_coin, {}),
    "coin_stack": (coin_stack, {}),
}
