"""Dig for Animals: leaderboard concept S, "The Dig Cup" (angle: Landmark). A block-out.

A hall of fame players step into. Three parchment boards stand in a U that opens to the ring path: money on the
left wing, top diggers in the middle, playtime on the right wing. The wings turn in 62 degrees, so all three boards
face a player on the path pad, and a walker on the curved ring path sees the far wing head-on. Behind the middle
board a studded brick pedestal, dug into a mound, carries a giant cup of gold bricks, as tall as the slot allows.
The cup is built like the Go-Again Ring: thick studded plates with cream bone ribs in the joints. From 60 studs
and more the hub shows a trophy, and a trophy says "the best are listed here". The cup's plaque carries the hub's
short word ("TOP", sockets SignFace front and SignBack back), so the floating icon hangs right over the cup.

Each board: a studded plinth, a dark plank back, the parchment list face in a wooden frame, a header band in the
board's colour with a parchment title plate, a little striped awning (colour, white, colour) over the title and,
on the wings, the board's emblem standing on it: a coin hoard (money) and an hourglass of dirt (playtime). The
middle board's emblem is the cup itself. Behind the hall: the pedestal in a mound, a rope fence with pennants in
the three colours, a planted shovel and bones, the word plate toward the pit, the attendant's spot.

Front = -Y (the ring path), 1 unit = 1 stud, origin = middle of the slot on the ground. Sockets and boxes are in
Roblox studs. The mock rows (lb_preview) are review text only and never exported.
"""
import math
import random

from mathutils import Matrix, Vector

import kit_config as C
import lb_preview as LP
import props_common as PC
import props_signs as PS
from brickkit import col, move, placement, rot, scale

NAME = "LbConceptS"
U = C.BRICK
BUDGET = {"Frame": ("building", 6000, 10000), "Roof": ("building", 6000, 10000), "Cup": ("medium", 2000, 4000),
          "Props": ("hero", 10000, 20000), "total": 15000}
EYE_TARGET = (0.0, -1.0, 8.0)
# "read": a player 4 studs in front of the middle board, the game camera 12 studs behind and 8.5 up;
# "readwing": the same player in front of the money wing (its face looks 62 degrees in from the middle board's)
EYE_SHOTS = {"read": (0.0, -16.0, 8.5), "readwing": (8.8, -10.8, 8.5)}

# ---------------------------------------------------------------- the hall (Roblox studs; names ending _U: brick studs)
Y0 = 0.0  # the middle board's face; the two joints of the U lie on this line
W_U = 11  # every board is 11 brick studs wide (7.33 studs) ...
W = W_U * U
T = 0.45  # ... and this thick (its plank back)
FB = 0.25  # the wooden frame bars round the face
FW, FH = W - 2 * FB, 9.2  # the parchment list face: 6.83 x 9.2
PL_U = 2  # the studded plinth under each board: 2 brick studs high and deep (a ledge in front of the face)
HH = 1.8  # the header band in the board's colour
TW, TH = 6.5, 1.3  # the parchment title plate on it
TURN = 62.0  # the wings turn in this far
WING_DZ = 0.04  # the wings stand this much higher than the middle board: no two tops in one plane at the joints
# the striped awning band that runs round the top of the U: five stripes per board (2, 2, 3, 2, 2 brick studs: colour,
# white, colour, white, colour), 2 brick studs deep, 1 thick, hinged at the headers' backs and dropping to the front
AWN_EDGES_U = (-3.5, -1.5, 1.5, 3.5)  # the stripes' inner edges (brick studs from the board's middle)
AWN_D, AWN_T, AWN_TILT = 2 * U, 1 * U, 6.0
BACK = "plank_mid"  # the boards' plank backs: light wood (a dark back made the stands' pit view one brown slab)
BOARDS = {  # key: (colour, dark colour, mock title, side: -1 left wing, 0 middle, 1 right wing)
    "Money": ("#C7303C", "#98222D", "COIN HOARD", -1),  # ruby red with gold coins: not green, no "$"
    "Diggers": ("#2C4596", "#1F3170", "TOP DIGGERS", 0),  # navy under the gold cup: the blue ribbon
    "Playtime": ("#14968C", "#0D7068", "LANTERN KEEPERS", 1),  # teal: not purple
}
POST_U = (4, 3, 4, 3, 4, 2)  # the 2 x 2 brick posts behind the two joints (brick studs, bottom first)

# ---------------------------------------------------------------- the cup
PED_U = (8, 5, (4, 4, 4, 4, 4))  # the pedestal behind the middle board: width, depth, courses (brick studs)
CUP_T = 2.4  # the cup's thickness, front to back
BOWL_W, BOWL_H, BOWL_FLAT = 7.6, 4.4, 1.8  # the bowl: width at the top, height, flat bottom
GOLD, GOLD2, GOLD_DARK, RIB = "#F4C430", "#E3A41E", "#C38A1A", "#ECE0C6"
PLAQUE = (3.6, 1.5)  # the plaque on the bowl, front and back: SignFace / SignBack (the hub writes "TOP" there)

# ---------------------------------------------------------------- the dig round the back
STAKES = ((-6.9, 1.7), (-6.9, 7.0), (6.9, 7.0), (6.9, 1.7))  # rope fence: left, back, right (the front is the hall)
FRONT_STAKES = ((-6.85, -7.05), (6.85, -7.05))  # a pennant stake at each front corner of the hall, by the wings' ends
ATTENDANT = (5.3, 4.4)  # on the grass behind the right wing, beside the pedestal, clear of every box

LETTERS = {}  # what the mock rows came out at, for the log


def _w(M, x, y, z):
    v = M @ Vector((x, y, z))
    return (round(v.x, 4), round(v.y, 4), round(v.z, 4))


def _frame_of(side):
    """Where a board stands: (matrix of its local frame, its outward normal, its turn). Local frame: x along the face
    (a reader's right), +y behind the face, z up, origin on the ground under the middle of the face's front."""
    yaw = -side * TURN
    a = math.radians(yaw)
    xl = Vector((math.cos(a), math.sin(a), 0.0))
    joint = Vector((side * W / 2, Y0, 0.0))
    centre = joint + side * xl * (W / 2) if side else Vector((0.0, Y0, 0.0))
    M = move(centre.x, centre.y, WING_DZ if side else 0.0) @ rot("Z", yaw)
    return M, Vector((math.sin(a), -math.cos(a), 0.0)), yaw


def coin_hoard(p, cls="Props"):
    """Money's emblem (new): a heap of gold coins, two stacks and a big plain coin standing on edge behind them (the
    paw coin is the Sell stand's own). Roblox studs, base on z = 0, front -Y. Returns its height."""
    p.mound((0.0, 0.15, 0.0), (2.6, 1.6, 0.75), col(GOLD), cls, n=10, seed=17, lump=0.1)
    for x, y, coins in ((-0.95, -0.25, 6), (0.95, -0.2, 4)):
        with p.at(placement(x, y, 0.05, size=U)):
            PS.coin_stack(p, cls, coins=coins)
    r, t, zc = 1.1, 0.36, 1.2
    with p.at(move(0.1, 0.45, 0.0) @ rot("X", -10)):
        p.tube([(0, -t / 2, zc), (0, t / 2, zc)], r, col(GOLD), cls, n=16)
        for s in (-1, 1):
            p.ring((0, s * (t / 2 + 0.02), zc), r - 0.16, 0.08, col(GOLD_DARK), cls, axis="Y", n=4, m=16, hull=False)
            p.tube([(0, s * (t / 2 - 0.02), zc), (0, s * (t / 2 + 0.07), zc)], 0.42, col(GOLD_DARK), cls, n=14, hull=False)
    return zc + r


def hourglass(p, cls="Props"):
    """Playtime's emblem (new): an hourglass of dirt between two wooden caps on three turned posts. The glass is pale
    and solid; the dirt shows as a heap in the lower bulb and a little left at the bottom of the upper one. Roblox
    studs, base on z = 0. Returns its height."""
    cap, ch, hg = 1.9, 0.3, 2.2
    for z in (ch / 2, ch + hg + ch / 2):
        p.box((0, 0, z), (cap, cap, ch), col("plank"), cls, bevel=0.06)
    for k in range(3):
        a = math.radians(90 + 120 * k)
        x, y = 0.8 * math.cos(a), 0.8 * math.sin(a)
        p.tube([(x, y, ch - 0.02), (x, y, ch + hg + 0.02)], 0.1, col("handle"), cls, n=6, hull_w=C.OUTLINE["width_small"])
    z0 = ch
    glass = [(0.6, z0), (0.68, z0 + 0.35), (0.55, z0 + 0.78), (0.15, z0 + 1.1), (0.55, z0 + 1.42), (0.68, z0 + 1.85), (0.6, z0 + hg)]
    p.lathe(glass, col("#D7ECEF"), cls, n=10)
    p.lathe([(0.64, z0 + 0.02), (0.72, z0 + 0.35), (0.63, z0 + 0.66)], col("dirt"), cls, n=10, hull=False)
    p.lathe([(0.32, z0 + 1.2), (0.59, z0 + 1.42), (0.615, z0 + 1.5)], col("dirt"), cls, n=10, hull=False)
    return 2 * ch + hg


EMBLEMS = {"Money": (coin_hoard, 1.1), "Playtime": (hourglass, 1.15)}


def awning(p, colour, side, zh1):
    """One board's stretch of the striped awning band round the top of the U, in the board's frame: five stripes on
    the stud grid (2, 2, 3, 2, 2 brick studs; colour, white, colour, white, colour), hinged at the header's back and
    dropping to the front (a shear, so the cut ends stay upright). At a joint the end is cut on the mitre, so the
    middle board's stretch and a wing's meet with no gap and no overlap; the joint posts come up through it, as the
    stands' back posts come up through their awnings."""
    c = math.tan(math.radians(TURN / 2))
    yb = T + 0.02
    yf = yb - AWN_D

    def end(s, y):  # the board's end at s = -1 (left) or 1 (right), at depth y: on the mitre where it meets another board
        joint = side == 0 or s == -side
        return s * (W / 2 + c * y) if joint else s * W / 2

    k = math.tan(math.radians(AWN_TILT))
    shear = Matrix(((1, 0, 0, 0), (0, 1, 0, 0), (0, k, 1, -k * yb), (0, 0, 0, 1)))
    edges = [None] + [e * U for e in AWN_EDGES_U] + [None]
    with p.at(move(0, 0, zh1) @ shear):
        for i in range(len(edges) - 1):
            x0 = (edges[i], edges[i]) if edges[i] is not None else (end(-1, yf), end(-1, yb))
            x1 = (edges[i + 1], edges[i + 1]) if edges[i + 1] is not None else (end(1, yf), end(1, yb))
            poly = [(x0[0], yf), (x1[0], yf), (x1[1], yb), (x0[1], yb)]
            faces = p.flat(poly, AWN_T, col(colour if i % 2 == 0 else "white_cool"), "Roof", z=AWN_T / 2, bevel=0.04)
            p.stud_map(faces, "Roof", origin=(-5.5 * U, yf), look="+z", unit=U)
            p.stud_map(faces, "Roof", origin=(-5.5 * U, 0.0), look="-y", unit=U)


def board(p, key):
    """One board in its own frame: plinth, plank back, parchment face and frame, header and title plate, awning, the
    emblem on the wings; its sockets and collision boxes. Returns the header's top (local z)."""
    colour, dark, title, side = BOARDS[key]
    M, n, yaw = _frame_of(side)
    zp = PL_U * U  # the plinth's top
    zf0 = zp + FB  # the face
    zf1 = zf0 + FH
    zh0 = zf1 + FB  # the header
    zh1 = zh0 + HH
    with p.at(M):
        with p.at(scale(U)):  # the plinth, its back flush with the board's back: a studded ledge before the face
            p.brick((-W_U / 2, T / U - PL_U, 0.0), (W_U, PL_U, PL_U), col("plinth3" if side else "plinth"), "Frame", studs=True, decals="sides", hide={"-z"})
        p.box((0, T / 2, (zp + zh0) / 2), (W, T, zh0 - zp), col(BACK), "Frame", bevel=0.04)
        p.box((0, -0.03, (zf0 + zf1) / 2), (FW, 0.06, FH), col("parchment"), "Frame", bevel=0.0, hull=False)
        for zc in (zp + FB / 2, zf1 + FB / 2):  # the frame: four bars standing a little proud of the face
            p.box((0, -0.07, zc), (W, 0.14, FB), col("post"), "Frame", bevel=0.0, hull=False)
        for sx in (-1, 1):
            p.box((sx * (W - FB) / 2, -0.07, (zf0 + zf1) / 2), (FB, 0.14, FH), col("post"), "Frame", bevel=0.0, hull=False)
        p.box((0, T / 2 - 0.02, (zh0 + zh1) / 2), (W, T + 0.04, HH), col(dark), "Frame", bevel=0.05)  # the trim band
        p.box((0, -0.07, (zh0 + zh1) / 2), (TW, 0.06, TH), col("parchment"), "Frame", bevel=0.0, hull=False)
        awning(p, colour, side, zh1)
        if key in EMBLEMS:  # the emblem stands on the awning's middle stripe, turned mostly toward the ring path
            fn, size = EMBLEMS[key]
            y_e = -0.1
            z_e = zh1 + AWN_T + math.tan(math.radians(AWN_TILT)) * (y_e - (T + 0.02)) - 0.02
            with p.at(placement(0.0, y_e, z_e, yaw=side * TURN * 0.7, size=size)):
                fn(p, "Props")
    # sockets (Roblox studs, kit frame): the face's middle on its front surface, its size, a point 1 stud out along its normal
    face = Vector(_w(M, 0.0, -0.06, (zf0 + zf1) / 2))
    p.sockets[f"Board{key}"] = tuple(face)
    p.sockets[f"Board{key}Size"] = (round(FW, 4), 0.0, FH)
    p.sockets[f"Board{key}Aim"] = tuple(round(v, 4) for v in face + n)
    tface = Vector(_w(M, 0.0, -0.10, (zh0 + zh1) / 2))
    p.sockets[f"Board{key}Title"] = tuple(tface)
    p.sockets[f"Board{key}TitleSize"] = (TW, 0.0, TH)
    p.sockets[f"Board{key}TitleAim"] = tuple(round(v, 4) for v in tface + n)
    # the mock rows and title at their real size (review renders only)
    LETTERS[key] = LP.mock_board(key, tuple(face), tuple(n), FW, FH, title=None)
    LETTERS[key]["title"] = LP.mock_title(tuple(tface), tuple(n), TW, TH, title, tag=key + "Title")
    # collision: the board and its plinth, in four axis-aligned pieces along a wing (sockets and boxes carry no turn)
    y_lo, y_hi = T - PL_U * U, T + 0.04
    pieces = 1 if side == 0 else 4
    for k in range(pieces):
        x0 = -W / 2 + W * k / pieces
        x1 = x0 + W / pieces
        corners = [Vector(_w(M, x, y, 0.0)) for x in (x0, x1) for y in (y_lo, y_hi)]
        lo = [max(-7.7, min(c[i] for c in corners)) for i in (0, 1)]
        hi = [min(7.7, max(c[i] for c in corners)) for i in (0, 1)]
        h = zh1 + 0.7
        p.boxes.append({"name": f"Board{key}{k + 1}" if pieces > 1 else f"Board{key}", "centre": ((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, h / 2),
                        "size": (hi[0] - lo[0], hi[1] - lo[1], h)})
    return zh1


def cup(p, zb, yc):
    """The Dig Cup: a trophy of gold bricks standing on the pedestal, like the Go-Again Ring a set of thick studded
    plates with cream bone ribs in the joints: foot, stem with a knot, a full round bowl, a studded rim brick and two
    round handles. Its plaque, front and back, is the hub's sign board. Returns the plaque's middle height and the
    bowl's top."""
    t, cls = CUP_T, "Cup"

    def studded(outline, thick, colour, bevel):
        faces = p.plate(outline, thick, col(colour), cls, bevel=bevel, y=yc)
        p.stud_map(faces, cls, origin=(0.0, zb), look="y", unit=U)  # painted studs on both faces, like every brick

    z1 = zb + 0.85  # the foot
    studded([(-2.9, zb), (2.9, zb), (2.9, zb + 0.32), (1.55, z1), (-1.55, z1), (-2.9, zb + 0.32)], t + 0.4, GOLD_DARK, 0.12)
    z2 = z1 + 1.15  # the stem and its knot
    studded([(-0.8, z1 - 0.05), (0.8, z1 - 0.05), (0.8, z2 + 0.05), (-0.8, z2 + 0.05)], t - 0.6, GOLD, 0.1)
    zk = (z1 + z2) / 2
    studded([(-1.35, zk - 0.26), (1.35, zk - 0.26), (1.35, zk + 0.26), (-1.35, zk + 0.26)], t - 0.2, GOLD_DARK, 0.1)
    z3 = z2 + BOWL_H  # the bowl: a full U, wide for most of its height
    side = []
    for i in range(9):
        f = math.pi / 2 * i / 8
        side.append((BOWL_FLAT / 2 + (BOWL_W / 2 - BOWL_FLAT / 2) * math.cos(f) ** 0.55, z3 - BOWL_H * math.sin(f)))
    studded(side + [(-x, z) for x, z in reversed(side)], t, GOLD, 0.2)
    # the handles: round bars that leave the bowl near its top and come back into it lower down
    for s in (-1, 1):
        path = [(s * 3.2, z3 - 0.55), (s * 4.35, z3 - 0.6), (s * 5.15, z3 - 1.3), (s * 5.2, z3 - 2.25), (s * 4.6, z3 - 3.05), (s * 3.6, z3 - 3.35), (s * 2.6, z3 - 3.3)]
        p.tube([(x, yc, z) for x, z in path], [0.44, 0.46, 0.46, 0.46, 0.46, 0.44, 0.42], col(GOLD2), cls, n=8, squash=(1.0, 0.85))
    zr, yu = (z3 - 0.05) / U, yc / U  # the rim: four studded bricks round the mouth (12 x 4 x 1 in all), open on top
    with p.at(scale(U)):
        for y in (yu - 2, yu + 1):
            p.brick((-6, y, zr), (12, 1, 1), col(GOLD2), cls, studs=True, decals="sides")
        for x in (-6, 5):
            p.brick((x, yu - 1, zr), (1, 2, 1), col(GOLD2), cls, studs=True, decals="sides", hide={"-y", "+y"})
    p.box((0, yc, z3 + 0.2), (10 * U - 0.06, 2 * U - 0.04, 0.1), col("#8C5A12"), cls, bevel=0.0, hull=False)  # the dark inside
    for w, zc in ((3.0, z1), (1.9, z2), (BOWL_W - 0.25, z3 - 0.13)):  # bone ribs in the joints
        p.box((0, yc, zc), (w, t + 0.12, 0.16), col(RIB), cls, bevel=0.0, hull=False)
    pw, ph = PLAQUE
    zp = z3 - BOWL_H * 0.48
    for s in (-1, 1):
        p.box((0, yc + s * (t / 2 + 0.03), zp), (pw, 0.06, ph), col("parchment"), cls, bevel=0.0, hull=False)
    return zp, z3


def pedestal(p, rng):
    """The pedestal behind the middle board: five courses of big studded bricks, each a hair off the one below,
    dug into a mound. Returns its top and the middle of its depth."""
    w, d, courses = PED_U
    y0 = Y0 + T  # flush with the middle board's back
    z = 0.0
    with p.at(scale(U)):
        for k, h in enumerate(courses):
            dx, dy = rng.uniform(-1, 1) * 0.05, rng.uniform(-1, 1) * 0.05
            hide = {"-z"} | ({"+z"} if k < len(courses) - 1 else set())
            p.brick((-w / 2 + dx, y0 / U + dy, z), (w, d, h), col(("#6B4A2E", "#7A5736")[k % 2]), "Frame", studs=(k == len(courses) - 1), decals="sides", hide=hide)  # the ring's plinth browns
            z += h
    top = z * U
    yc = y0 + d * U / 2
    p.boxes.append({"name": "Pedestal", "centre": (0.0, yc, top / 2), "size": (w * U, d * U, top)})
    # the word plate toward the pit: the hub writes the station's label here (PanelWord, PanelWordSize)
    yb = y0 + d * U + 0.03
    pw, ph, zw = 4.8, 1.5, 7.2
    p.box((0, yb - 0.02, zw), (pw + 0.5, 0.1, ph + 0.5), col("beam"), "Frame", bevel=0.0, hull=False)
    p.box((0, yb + 0.06, zw), (pw, 0.06, ph), col("parchment"), "Frame", bevel=0.0, hull=False)
    p.sockets["PanelWord"] = (0.0, round(yb + 0.09, 4), zw)
    p.sockets["PanelWordSize"] = (pw, 0.0, ph)
    LP.mock_title((0.0, yb + 0.09, zw), (0, 1, 0), pw, ph, "TOP DIGGERS BOARD", tag="PanelWord")
    return top, yc


def posts(p, rng):
    """A 2 x 2 brick post behind each joint of the U, with a collar and a studded cap, like the stands' back posts."""
    for s in (-1, 1):
        cx, cy = s * 4.3, Y0 + 0.95
        z = 0.0
        with p.at(scale(U)):
            for k, h in enumerate(POST_U):
                dx, dy, yaw = rng.uniform(-1, 1) * 0.06, rng.uniform(-1, 1) * 0.06, rng.uniform(-1, 1) * 1.6
                hide = {"-z"} | ({"+z"} if k < len(POST_U) - 1 else set())
                with p.at(move(cx / U + dx, cy / U + dy, 0) @ rot("Z", yaw)):
                    p.brick((-1, -1, z), (2, 2, h), col(rng.choice(("post", "post2", "post3"))), "Frame", studs=False, decals="sides", grain="z", hide=hide)
                z += h
            p.brick((cx / U - 1.3, cy / U - 1.3, z - 0.05), (2.6, 2.6, 0.3), col("post2"), "Frame", studs=False, decals="none", grain="x")
            p.brick((cx / U - 1, cy / U - 1, z + 0.25), (2, 2, 1), col("cap"), "Frame", studs=True, decals="sides", grain="x", hide={"-z"})
        top = (z + 1.25) * U
        p.boxes.append({"name": "Post" + ("L" if s < 0 else "R"), "centre": (cx, cy, top / 2), "size": (2 * U, 2 * U, top)})


def ground(p):
    """The hall's studded floor, the mound the pedestal is dug into, the rope fence round the back with pennants, a
    planted shovel and two bones."""
    a = math.radians(TURN)
    y_in = Y0 - 0.6
    y_out = Y0 - 6.0
    dx = (y_in - y_out) * math.cos(a) / math.sin(a)  # the floor's sides run under the wings' plinths
    xi = W / 2 - 0.05
    faces = p.flat([(-xi, y_in), (xi, y_in), (xi + dx, y_out), (-xi - dx, y_out)], 0.15, col("#6B4F36"), "Frame", z=0.075, bevel=0.03)
    p.stud_map(faces, "Frame", origin=(0.0, Y0), look="+z", unit=U)
    p.mound((0.0, 3.6, 0.0), (9.0, 6.0, 1.4), col("#8B5E3C"), "Props", n=12, seed=41, lump=0.07)
    p.mound((-2.6, 5.0, 0.0), (3.4, 2.2, 0.9), col("#B07C4E"), "Props", n=7, seed=42, hull=False)
    sr, sh = 0.27, 3.0
    stakes = [Vector((x, y, 0)) for x, y in STAKES]
    for q in stakes:
        p.tube([(q.x, q.y, 0), (q.x, q.y, sh)], [sr, sr * 0.8], col("#8C6A40"), "Props", n=6)
    for A, B in zip(stakes, stakes[1:]):
        sag = [(A.lerp(B, t).x, A.lerp(B, t).y, 2.4 - 0.45 * math.sin(math.pi * t)) for t in (0.0, 0.25, 0.5, 0.75, 1.0)]
        p.tube(sag, 0.11, col("#E0D6C2"), "Props", n=4, hull=False)  # the ring's rope colour
    flags = (BOARDS["Money"][0], BOARDS["Diggers"][0], BOARDS["Diggers"][0], BOARDS["Playtime"][0])
    for q, colour in zip(stakes, flags):
        side = 1 if q.x < 0 else -1
        p.plate([(0, sh - 0.2), (side * 1.3, sh - 0.65), (0, sh - 1.1)], 0.12, col(colour), "Props", bevel=0.0, mat=move(q.x, q.y, 0), hull=False)
    # the hall's mouth: a short marker stake with a low pennant and a little dug-up heap at each front corner, by the
    # wings' ends (the dig's language on the path side too). Both stay under the faces' lower edge (1.62), so they
    # never cover a wing's last rows or its footer line, from the front or from the game camera.
    for (x, y), colour, seed in zip(FRONT_STAKES, (BOARDS["Money"][0], BOARDS["Playtime"][0]), (43, 44)):
        side = 1 if x < 0 else -1
        p.mound((x + side * 0.45, y + 0.25, 0.0), (1.8, 1.1, 0.55), col("#8B5E3C"), "Props", n=8, seed=seed, lump=0.08)
        p.tube([(x, y, 0), (x, y, 1.5)], [sr, sr * 0.85], col("#8C6A40"), "Props", n=6)
        p.plate([(0, 1.3), (side * 1.1, 0.92), (0, 0.55)], 0.12, col(colour), "Props", bevel=0.0, mat=move(x, y, 0), hull=False)
    with p.at(placement(-3.4, 5.4, 0.35, yaw=28, size=0.95 * U, tilt=8, roll=-14)):
        PC.shovel(p, "Props", grip="handle_red")
    with p.no_outline():
        for bx, by, bz, yaw in ((2.4, 5.6, 0.55, 35), (-1.2, 6.2, 0.4, -50)):
            with p.at(placement(bx, by, bz, yaw=yaw, size=0.8, roll=12)):
                PC.bone(p, "Props")


def build(p):
    rng = random.Random(23)
    for key in BOARDS:
        board(p, key)
    posts(p, rng)
    top, yc = pedestal(p, rng)
    zp, z3 = cup(p, top, yc)
    pw, ph = PLAQUE
    front, back = (0.0, round(yc - CUP_T / 2 - 0.06, 4), round(zp, 4)), (0.0, round(yc + CUP_T / 2 + 0.06, 4), round(zp, 4))
    p.sockets["SignFace"] = front  # the plaque on the cup: the hub writes "TOP" on both faces; the icon hangs midway
    p.sockets["SignBack"] = back
    p.sockets["SignSize"] = (pw, 0.0, ph)
    LP.mock_title(front, (0, -1, 0), pw, ph, "TOP", tag="SignFace")
    LP.mock_title(back, (0, 1, 0), pw, ph, "TOP", tag="SignBack")
    ground(p)
    p.sockets["Attendant"] = (ATTENDANT[0], ATTENDANT[1], 0.0)
    for key, got in LETTERS.items():
        row = got["row"]
        print(f"[lb_s] {key}: face {FW:.2f} x {FH:.2f}, row letter {row:.3f} studs (14 px at {row * 720 / (1.40 * 14):.1f} studs), "
              f"pitch {got['pitch']:.3f}, title letter {got['title']:.3f} (20 px at {got['title'] * 720 / (1.40 * 20):.1f} studs)")
    print(f"[lb_s] cup: base {top:.2f}, bowl top {z3:.2f}, plaque middle {zp:.2f}")
    return {"notes": "Leaderboard concept S, The Dig Cup: three boards in a U (sockets Board<Key>, Board<Key>Size, Board<Key>Aim, "
                     "Board<Key>Title...), the hub's TOP word on the cup's plaque (SignFace, SignBack), the label toward the pit (PanelWord)."}
