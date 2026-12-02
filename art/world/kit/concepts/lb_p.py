"""Leaderboard concept P, "The Prize Stall" (angle: the stall family).

The Leaderboards station built as one more stall of the hub's ring, from the Upgrade and Sell stalls' own parts:
2 x 2 brick posts with collars and caps, a stepped awning of studded bricks in stripes with torn fringe and mud, dark
brick walls with a band, cloth drapes that hang to a point, parchment plates and an emblem standing on top. What is new
is its front. Where a stall has its counter, this one stands open like half a hexagon: the middle board fills the
opening between the front posts, right under the awning's flap; two more boards stand on brick walls swung 60 degrees
forward round the front posts, so all three face the front pad and a player can stand square in front of each. The
stall's full awning (7 stripes, 14 studs, as on the stalls) rides over the middle board; the wings' outer ends stand
out in front of it. Each board carries its own colour on its top cap, a trim bar and a drape: money gold, diggers red
(the stall's colour), playtime teal. Emblems: a gold prize cup on the awning (the stall's), a hoard of coin stacks on
the money wing, the dive lantern on the playtime wing, crossed shovels at the diggers board's foot.

No text is modelled. Each list face is plain parchment for a SurfaceGui (sockets Board<Key>, Board<Key>Size,
Board<Key>Aim, and the title plates Board<Key>Title, ...TitleSize, ...TitleAim). The hub's "TOP" icon hangs at the
socket Icon (the kind's iconSocket), over the cup, so the stall needs no roof sign. The attendant stands inside the
stall behind the middle board and serves the pit side through a window over the pit counter.

Kit frame: 1 unit = 1 stud, front = -Y, up = +Z, origin = the slot's middle on the grass. Built in brick studs
(kit_config.BRICK Roblox studs each) inside p.at(scale(U)); sockets and boxes in Roblox studs.
"""
import math
import random

from mathutils import Matrix, Vector

import kit_config as C
import lb_preview as LP
import props_common as PC
import props_signs as PS
import stall_parts as SP
from brickkit import K, col, move, placement, rot, scale

NAME = "LbConceptP"
BUDGET = {"total": 15000}
U = C.BRICK

# ---------------------------------------------------------------- numbers (brick studs unless marked)
W = 11.0  # every board's whole width, frame included (7.33 studs)
BT = 0.7  # a board's depth
FR = 0.45  # its frame's bars
WALL = (3.0, 1.2, (4, 3, 4))  # the brick course under each board: height, depth, brick lengths
BAND = (1.0, 1.4, (6, 5))  # the band on it: height, depth, brick lengths
BOT, FACE_H, DIV, TITLE_H, TOP = 0.45, 13.5, 0.3, 1.65, 0.45  # bottom bar, list face, trim bar, title plate, top cap
FACE_W = W - 2 * FR - 0.02  # the parchment's width: 6.72 studs (the list face is 9.0 studs high)
FACE_Y = -0.19  # the parchment's front surface: 0.16 behind the frame's front
POST = 2.0
HINGE = W / 2 + POST / 2  # the front posts' middles (x): the middle board fills the opening between them
BACK_X, BACK_Y = 8.5, 6.0  # the back posts' middles: x as on the stalls (kit_config.STALL post_x), y
WING = 60.0  # degrees each side board swings forward round its front post: three sides of a hexagon
AWNING = {"front": (-2.0, 20.5), "pitch": 12.0, "tiers": (4, 5), "step": 0.6, "thick": 2.0, "stripe": 3, "stripes": "ABABABA"}
MUD = ((0, -4.6, 2.3, 1.4, 0.8, 3), (1, 3.9, 2.6, 1.7, 0.9, 5))  # tier, middle x, middle y on the tier, half sizes, seed
FRINGE = ((2, 4), (0.12, 0.42), 0.6)  # the red stripes with torn cloth under the flap (over the middle board); shortest and longest tear; step
FRONT_POST = (4, 4, 4, 4, 4, 2)  # ends inside the awning
BACK_POST = (4, 4, 4, 4, 4, 4, 2)  # comes up through it, then a collar and a cap
Z_FACE = WALL[0] + BAND[0] + BOT  # the list face's foot (2.97 studs: the bottom rows clear a reader's head)
Z_TITLE = Z_FACE + FACE_H + DIV
Z_TOP = Z_TITLE + TITLE_H + TOP
GOLD, GOLD_DARK = "#F2C230", "#C38A1A"
BOARDS = {  # colour (top cap, trim bar), cloth (drape), working title (Max decides), side (-1 left, 0 middle, 1 right)
    "Money": {"colour": "#F2C230", "cloth": "#D99B1E", "title": "COIN HOARD", "side": -1},
    "Diggers": {"colour": "#C23D33", "cloth": "#96302A", "title": "TOP DIGGERS", "side": 0},
    "Playtime": {"colour": "#20A39E", "cloth": "#178A85", "title": "LANTERN KEEPERS", "side": 1},
}
RED = BOARDS["Diggers"]["colour"]  # the stall's own colour
RED2 = "#AD332B"


# ---------------------------------------------------------------- where each board stands
def frame_of(side):
    """The frame a board is built in, Roblox studs: the board centred on x = 0, its front toward -Y. The middle board
    (side 0) stands in the stall's own frame; a side board (-1 left, +1 right) is swung WING degrees forward so that
    its back-inner corner sits on the front post's front-inner corner."""
    if side == 0:
        return Matrix.Identity(4)
    turn = rot("Z", -side * WING)
    hinge = Vector((side * W / 2 * U, -POST / 2 * U, 0.0))
    corner = Vector((-side * W / 2 * U, BT / 2 * U, 0.0))
    c = hinge - turn.to_3x3() @ corner
    return move(c.x, c.y, 0.0) @ turn


def at(m, local):
    """A point of a board's own frame (brick studs) in the slot (Roblox studs)."""
    return m @ (Vector(local) * U)


def faces(key):
    """(list face middle, title middle, outward normal) of a board, Roblox studs, both points on the front surface."""
    m = frame_of(BOARDS[key]["side"])
    n = (m.to_3x3() @ Vector((0.0, -1.0, 0.0))).normalized()
    return at(m, (0.0, FACE_Y, Z_FACE + FACE_H / 2)), at(m, (0.0, FACE_Y, Z_TITLE + TITLE_H / 2)), n


def _read(key, back=4.5):
    """Where the game's camera stands while a player stands `back` studs in front of a board: 12 studs further out
    along the face's normal, 8.5 up (as HubTests.mapSight measures the third-person camera)."""
    f, _, n = faces(key)
    q = f + n * (back + 12.0)
    return (round(q.x, 2), round(q.y, 2), 8.5)


EYE_TARGET = (0.0, -2.5, 8.0)
EYE_SHOTS = {"read": _read("Diggers"), "readmoney": _read("Money"), "readplay": _read("Playtime")}


# ---------------------------------------------------------------- parts
def _row(p, bond, y_mid, depth, z0, height, shade, decals, ends, top_hidden, cls="Counter"):
    """A course of bricks along x, centred on x = 0 (brick studs). ends: the end faces that stand against a post."""
    x = -sum(bond) / 2
    for k, length in enumerate(bond):
        hide = {"-z"} | ({"+z"} if top_hidden else set())
        hide |= {"-x"} if (k or "-x" in ends) else set()
        hide |= {"+x"} if (k < len(bond) - 1 or "+x" in ends) else set()
        p.brick((x, y_mid - depth / 2, z0), (length, depth, height), col(shade(k)), cls, studs=False, decals=decals, hide=hide)
        x += length


def hoard(p, x, y, z, side):
    """The money board's emblem: three stacks of gold coins rising toward the wing's outer end (brick studs)."""
    for off, n in ((1.8, 7), (0.0, 5), (-1.8, 3)):
        with p.at(move(x + side * off, y, z)):
            PS.coin_stack(p, "Props", coins=n, r=0.85, t=0.34)


def board(p, key, rng):
    """One leaderboard in its own frame (brick studs; centred on x = 0, front toward -Y): the brick course and its
    band, the framed parchment list face under its title plate, a top cap, a trim bar and a drape in the board's
    colour. A side board also gets its emblem on a dark block on its top cap; the middle board gets crossed shovels at
    its foot. Returns the light point of a lantern (brick studs, this frame) or None."""
    b = BOARDS[key]
    side = b["side"]
    ends = {"-x", "+x"} if side == 0 else ({"+x"} if side < 0 else {"-x"})  # the hinge end stands against a front post
    shades = ("plinth", "plinth2", "plinth3")
    _row(p, WALL[2], 0.0, WALL[1], 0.0, WALL[0], lambda k: rng.choice(shades), {"-y", "+y", "-x", "+x"}, ends, True)
    _row(p, BAND[2], 0.0, BAND[1], WALL[0], BAND[0], lambda k: "plinth3" if k % 2 == 0 else "plinth", {"-y", "+y", "-x", "+x", "+z"}, ends, False)
    z0 = WALL[0] + BAND[0]
    wood, wood2 = col("beam"), col("post2")
    # the frame: a bottom bar, two stiles, a top cap in the board's colour, a trim bar in it between list and title
    p.box((0, 0, z0 + BOT / 2), (W, BT, BOT), wood, "Frame", bevel=0.06, hull=False)
    p.box((0, 0, Z_TOP - TOP / 2), (W + 0.2, BT + 0.2, TOP), col(b["colour"]), "Frame", bevel=0.06, hull=False)
    for sx in (-1, 1):
        p.box((sx * (W - FR) / 2, 0, (z0 + BOT + Z_TOP - TOP) / 2), (FR, BT, Z_TOP - TOP - z0 - BOT + 0.02), wood2, "Frame", bevel=0.06, hull=False)
    p.box((0, 0, Z_FACE + FACE_H + DIV / 2), (W - 2 * FR + 0.02, BT - 0.1, DIV), col(b["colour"]), "Frame", bevel=0.03, hull=False)
    yb = FACE_Y + 0.11  # the plank backing stands a hair behind the parchment
    p.box((0, (yb + BT / 2) / 2, (Z_FACE + Z_TOP - TOP) / 2), (W - 2 * FR + 0.02, BT / 2 - yb, Z_TOP - TOP - Z_FACE), col("plank2"), "Frame", bevel=0.0, hull=False)
    for zc, h in ((Z_FACE + FACE_H / 2, FACE_H), (Z_TITLE + TITLE_H / 2, TITLE_H)):  # the list face and the title plate
        p.box((0, FACE_Y + 0.045, zc), (FACE_W, 0.09, h), col("parchment"), "Frame", bevel=0.0, hull=False)
    p.hull_box((0, 0, (z0 + Z_TOP) / 2), (W, BT, Z_TOP - z0))
    # the drape over the band, down to a point, in the board's colour
    dx, zc, drop = FACE_W / 2 - 0.7, z0 + 0.12, 2.7
    hem = [(-dx, zc), (dx, zc), (dx, zc - drop * 0.24), (0.0, zc - drop), (-dx, zc - drop * 0.24)]
    p.plate(hem, 0.14, col(b["cloth"]), "Counter", bevel=0.04, y=-BAND[1] / 2 - 0.09)
    light = None
    if side == 0:  # crossed shovels under the drape's point: the diggers' tools, as the stalls cross two pickaxes
        for sx in (-1, 1):
            with p.at(placement(sx * 1.1, -BAND[1] / 2 - 0.7, 0.0, roll=-sx * 34, tilt=-5, size=0.72)):
                PC.shovel(p, "Props", grip="handle_red")
        return light
    # a side board's back: two rails and a diagonal brace, like the back of a swung-open shutter
    yr, w_in = BT / 2 + 0.12, W - 2 * FR - 0.4
    zlo, zhi = Z_FACE + 1.5, Z_TITLE - 1.0
    for zr in (zlo, zhi):
        p.box((0, yr, zr), (w_in, 0.24, 0.8), wood2, "Frame", bevel=0.04, hull=False)
    run, rise = w_in - 1.0, zhi - zlo
    p.box((0, yr, (zlo + zhi) / 2), (math.hypot(run, rise), 0.22, 0.7), wood, "Frame", bevel=0.04, hull=False, mat=rot("Y", -side * math.degrees(math.atan2(rise, run))))
    # a side board: its emblem on a dark block on the top cap, toward the wing's outer end (in front of the awning's end)
    ex, ew = (side * 0.8, 5.6) if key == "Money" else (side * 2.0, 3.0)
    y0, y1, eh = -0.45, 1.15, 0.8
    p.box((ex, (y0 + y1) / 2, Z_TOP + eh / 2), (ew, y1 - y0, eh), col("beam"), "Frame", bevel=0.06)
    zt = Z_TOP + eh
    if key == "Money":
        hoard(p, ex, (y0 + y1) / 2, zt, side)
    else:
        m = placement(ex, (y0 + y1) / 2, zt, size=1.5)
        with p.at(m):
            PC.lantern(p, "Props")
        light = m @ Vector((0.0, 0.0, 1.15))
    return light


def awning(p, rng):
    """The stall's awning over the middle board and the stall behind it (brick studs): studded bricks in stripes of
    the stall's red and white, two tiers stepping up toward the pit, mud on top, torn cloth under the flap."""
    A = AWNING
    sw, keys = A["stripe"], A["stripes"]
    width = sw * len(keys)
    yf, zf = A["front"]
    M = move(0, yf, zf) @ rot("X", A["pitch"])
    muds = [(t, SP._blob(cx, cy, rx, ry, seed)) for t, cx, cy, rx, ry, seed in MUD]
    y = 0.0
    with p.at(M):
        for t, depth in enumerate(A["tiers"]):
            z = t * A["step"]
            for k, key in enumerate(keys):
                decals = {"-z"} | ({"-y"} if t == 0 else set()) | ({"+y"} if t == len(A["tiers"]) - 1 else set())
                decals |= ({"-x"} if k == 0 else set()) | ({"+x"} if k == len(keys) - 1 else set())
                hide = ({"-x"} if k else set()) | ({"+x"} if k < len(keys) - 1 else set())
                p.brick((-width / 2 + k * sw, y, z), (sw, depth, A["thick"]), col(RED) if key == "A" else col("white"), "Roof", studs=True,
                        decals=decals, hide=hide, stud_faces=("+z", "-y") if t == 0 else ("+z",))
            for mt, poly in muds:  # mud lying on the bricks, its own studs showing through
                if mt == t:
                    with p.at(move(0, y, z + A["thick"])):
                        fs = p.flat(poly, 0.12, col("mud"), "Roof", z=0.04, bevel=0.0, hull=False)
                        p.stud_map(fs, "Roof", origin=(-width / 2, 0.0))
            y += depth
        p.plate(SP._blob(-5.6, 0.7, 0.7, 0.45, 9), 0.12, col("mud"), "Roof", bevel=0.0, y=-0.04, hull=False)  # a blob on the flap
    (stripes, (lo_t, hi_t), step) = FRINGE
    for k in stripes:  # torn cloth under two red stripes over the middle board, short enough to leave its title clear
        x = -width / 2 + k * sw
        m = int(round(sw / step))
        pts = [(x + 0.04, zf + 0.15), (x + sw - 0.04, zf + 0.15)]
        for i in range(m, -1, -1):
            px_ = min(max(x + i * step + rng.uniform(-0.14, 0.14), x + 0.04), x + sw - 0.04)
            pts.append((px_, zf - rng.uniform(lo_t, hi_t) * (0.35 if i in (0, m) else 1.0)))
        p.plate(pts, 0.1, col(RED2), "Roof", bevel=0.0, y=yf + 0.12, hull_w=C.OUTLINE["width_small"])
    return M


def stall(p, rng):
    """The stall round and behind the middle board (brick studs): front and back posts, side beams, low side walls,
    the pit counter under a window, the back panel with its PanelWord plate and a short striped hood, the awning and
    the back posts' caps. Returns the point on the awning's top tier where the cup stands (Roblox studs)."""
    for s in (-1, 1):
        SP._post(p, s * HINGE - POST / 2, -POST / 2, 0.0, FRONT_POST, rng)
    tops = [SP._post(p, s * BACK_X - POST / 2, BACK_Y - POST / 2, 0.0, BACK_POST, rng) for s in (-1, 1)]
    y0, y1 = -POST / 2, BACK_Y - POST / 2
    for s in (-1, 1):  # the low side walls in the back posts' line, behind the wings, and a beam along the top outside them
        p.brick((s * BACK_X - WALL[1] / 2, y0, 0.0), (WALL[1], y1 - y0, WALL[0]), col("plinth2"), "Counter", studs=False, decals={"-x", "+x", "-y"}, hide={"-z", "+z", "+y"})
        p.brick((s * BACK_X - BAND[1] / 2, y0, WALL[0]), (BAND[1], y1 - y0, BAND[0]), col("plinth3"), "Counter", studs=False, decals={"-x", "+x", "-y", "+z"}, hide={"-z", "+y"})
        xb = s * (BACK_X + POST / 2) - (1.0 if s < 0 else 0.0)
        p.brick((xb, y0, 18.4), (1, BACK_Y + POST / 2 - y0, 2), col("beam"), "Frame", studs=False, decals={"+x", "-x", "-y", "+y"}, grain="y")
    # the pit counter between the back posts: a course, its band, a light plank top, a drape toward the pit
    inner = BACK_X - POST / 2
    shades = ("plinth", "plinth2", "plinth3")
    _row(p, (5, 5, 5), BACK_Y, 1.6, 0.0, WALL[0], lambda k: rng.choice(shades), {"-y", "+y"}, {"-x", "+x"}, True)
    _row(p, (7, 8), BACK_Y, 2.0, WALL[0], BAND[0], lambda k: "plinth3" if k % 2 == 0 else "plinth", {"-y", "+y", "+z"}, {"-x", "+x"}, False)
    zc = WALL[0] + BAND[0] + 0.4
    p.box((0, BACK_Y + 0.25, zc - 0.2), (2 * inner - 0.1, 2.5, 0.4), col("plank_light"), "Counter", bevel=0.06)
    dx = inner - 0.6
    p.plate([(-dx, zc - 0.3), (dx, zc - 0.3), (dx, zc - 0.9), (0.0, zc - 2.3), (-dx, zc - 0.9)], 0.14, col(BOARDS["Diggers"]["cloth"]), "Counter",
            bevel=0.04, y=BACK_Y + 1.5 + 0.09)
    # the back panel above the window (the attendant shows through it), a red trim, the PanelWord plate, a hood
    pz0, pz1, py = 10.0, 22.7, BACK_Y + 0.8
    p.box((0, py, (pz0 + pz1) / 2), (2 * inner, 0.4, pz1 - pz0), col("plank_mid"), "Frame", bevel=0.04)
    p.box((0, py, pz1 - 0.5), (2 * inner, 0.48, 1.0), col(RED), "Frame", bevel=0.03, hull=False)
    pw, ph, pzc = C.STALL["panel_word"][0], C.STALL["panel_word"][1], 14.6  # the stalls' own plate size
    yface = py + 0.2 + 0.045
    p.box((0, yface, pzc), (pw, 0.09, ph), col("parchment"), "Frame", bevel=0.0, hull=False)
    p.sockets["PanelWord"] = (0.0, round((yface + 0.045) * U, 3), round(pzc * U, 3))
    p.sockets["PanelWordSize"] = (round(pw * U, 3), 0.0, round(ph * U, 3))
    # the stall's emblem on the pit side, as the stalls show an anvil or a paw there: a flat gold cup on a dark border
    half = [(0.0, 3.9), (1.7, 3.9), (1.78, 3.5), (2.45, 3.42), (2.65, 2.9), (2.2, 2.35), (1.45, 2.3), (0.9, 1.65), (0.32, 1.42), (0.32, 0.62),
            (1.0, 0.32), (1.0, 0.0), (0.0, 0.0)]
    zc = (pzc + ph / 2 + pz1 - 1.0) / 2 - 1.95
    shape = [(x, z + zc) for x, z in K.mirror(half)]
    edge = [(x * 1.07, (z - zc - 1.95) * 1.07 + zc + 1.95) for x, z in shape]
    p.plate(edge, 0.04, col("ink"), "Frame", bevel=0.0, y=py + 0.2 + 0.02, hull=False)
    p.plate(shape, 0.08, col(GOLD), "Frame", bevel=0.0, y=py + 0.2 + 0.04 + 0.04, hull=False)
    depth, thick, tilt, n = 1.4, 0.3, 14.0, 5
    t = math.radians(tilt)
    sw = 2 * inner / n
    for k in range(n):
        centre = (-inner + sw * (k + 0.5), py + 0.2 + depth / 2 * math.cos(t), pz0 + 0.1 - depth / 2 * math.sin(t))
        p.box(centre, (sw, depth, thick), col(RED) if k % 2 == 0 else col("white"), "Roof", bevel=0.04, mat=rot("X", -tilt))
    M = awning(p, rng)
    cw, ch = C.STALL["cap"]
    clw, clh = C.STALL["collar"]
    for s, top in zip((-1, 1), tops):  # a collar and a studded cap on each back post, as on the stalls
        cx, cy = s * BACK_X, BACK_Y
        p.brick((cx - clw / 2, cy - clw / 2, top - 0.05), (clw, clw, clh), col("post2"), "Roof", studs=False, decals="none", grain="x")
        p.brick((cx - cw / 2, cy - cw / 2, top - 0.05 + clh), (cw, cw, ch), col("cap"), "Roof", studs=True, decals="sides", grain="x", hide={"-z"})
    A = AWNING
    foot = M @ Vector((0.0, A["tiers"][0] + A["tiers"][1] / 2, A["step"] + A["thick"]))
    return foot * U


def cup(p, foot):
    """The stall's emblem: a gold prize cup with two handles and a red ribbon on a studded brick plinth, standing on
    the awning's top tier. foot = the tier's top under it (Roblox studs). Returns the cup's top (Roblox studs)."""
    x, y, z = foot
    with p.at(move(x, y, z - 0.2) @ scale(U)):
        p.brick((-2, -1.5, 0), (4, 3, 1), col("cap"), "Roof", studs=True, decals="sides", grain="x")
    z0 = z - 0.2 + U
    prof = [(1.0, 0.0), (1.0, 0.28), (0.72, 0.4), (0.3, 0.6), (0.26, 1.0), (0.42, 1.12), (0.42, 1.28), (0.26, 1.4),
            (0.55, 1.65), (1.05, 2.05), (1.38, 2.6), (1.52, 3.15), (1.62, 3.5), (1.5, 3.6)]  # (radius, height): foot, stem, knob, bowl, lip
    with p.at(move(x, y, z0)):
        p.lathe(prof, col(GOLD), "Props", n=10)
        p.cyl((0, 0, 3.585), (0, 0, 3.625), 1.32, col(GOLD_DARK), "Props", n=10, hull=False)  # the cup's mouth
        p.ring((0, 0, 2.3), 1.22, 0.1, col(RED), "Props", axis="Z", n=4, m=12, hull=False)  # a red ribbon round the bowl
        for sx in (-1, 1):  # the handles
            pts = [(sx * 1.45, 0, 3.2), (sx * 1.95, 0, 3.15), (sx * 2.2, 0, 2.75), (sx * 1.98, 0, 2.3), (sx * 1.4, 0, 2.08), (sx * 1.05, 0, 2.1)]
            p.tube(pts, 0.16, col(GOLD), "Props", n=6, hull_w=C.OUTLINE["width_small"])
    return z0 + prof[-1][1]


def ground(p, rng):
    """A trodden dirt floor in front of the boards, two bones on it, grass at the walls, a vine on a back post, a
    crate on the pit side."""
    p.flat(SP._blob(0.0, -4.3, 4.4, 2.3, 11, n=16), 0.06, col("dirt_light"), "Counter", z=0.03, bevel=0.0, hull=False)
    with p.at(scale(U)):
        with p.no_outline():
            for bx, by, yaw in ((-3.2, -7.4, 30), (2.6, -8.8, -55)):
                with p.at(placement(bx, by, 0.06 / U, yaw=yaw, roll=8)):
                    PC.bone(p, "Props")
        for k, (gx, gy, size) in enumerate(((-10.2, -6.6, 1.0), (10.3, -7.2, 0.9), (-10.0, 2.0, 0.8), (10.0, 3.0, 0.85), (-3.0, 10.6, 0.9), (6.2, 10.4, 1.0))):
            with p.at(placement(gx, gy, 0.0, size=size)):
                PC.grass(p, "Props", seed=20 + k, blades=5)
        PC.vine(p, "Props", cx=-BACK_X, cy=BACK_Y, w=POST, z0=0.6, z1=17.0, turns=1.6, leaves=8, seed=8, start=60.0)
        with p.at(placement(-9.2, 9.1, 0.0, yaw=6)):  # a crate behind the stall, as the stalls keep theirs
            PC.crate_x(p, "Props")


def boxes(p, key, m, parts=5):
    """Collision for a side board: axis-aligned boxes along it (boxes cannot turn), Roblox studs."""
    half, hd, h = W / 2 * U, BAND[1] / 2 * U, Z_TOP * U
    for k in range(parts):
        x0 = -half + 2 * half * k / parts
        x1 = x0 + 2 * half / parts
        pts = [m @ Vector((x, y, 0.0)) for x in (x0, x1) for y in (-hd, hd)]
        lo = [min(q[i] for q in pts) for i in range(2)]
        hi = [max(q[i] for q in pts) for i in range(2)]
        p.boxes.append({"name": f"Wing{key}{k + 1}", "centre": (round((lo[0] + hi[0]) / 2, 3), round((lo[1] + hi[1]) / 2, 3), round(h / 2, 3)),
                        "size": (round(hi[0] - lo[0], 3), round(hi[1] - lo[1], 3), round(h, 3))})


def build(p):
    rng = random.Random(23)
    with p.at(scale(U)):
        board(p, "Diggers", rng)
        foot = stall(p, rng)
    for key in ("Money", "Playtime"):
        m = frame_of(BOARDS[key]["side"])
        with p.at(m @ scale(U)):
            light = board(p, key, rng)
        if light is not None:
            q = at(m, light)
            p.sockets["Light_lantern_1"] = (round(q.x, 3), round(q.y, 3), round(q.z, 3))
        boxes(p, key, m)
    top = cup(p, foot)
    ground(p, rng)
    p.sockets["Icon"] = (round(foot.x, 3), round(foot.y, 3), round(top, 3))  # the hub's iconSocket: the "TOP" icon hangs over the cup
    # where the attendant stands: inside the stall, halfway between the middle board's posts and the pit counter
    front, back = POST / 2 * U, (BACK_Y - POST / 2) * U
    p.sockets["Attendant"] = (0.0, round((front + back) / 2, 3), 0.0)
    # collision (Roblox studs)
    h = Z_TOP * U
    p.boxes.append({"name": "MiddleBoard", "centre": (0.0, 0.0, round(h / 2, 3)), "size": (round(2 * (HINGE + POST / 2) * U, 3), round(POST * U, 3), round(h, 3))})
    yb1 = (BACK_Y + 1.6) * U
    p.boxes.append({"name": "PitCounter", "centre": (0.0, round((back + yb1) / 2, 3), round(22.7 * U / 2, 3)), "size": (round(2 * (BACK_X + POST / 2) * U, 3), round(yb1 - back, 3), round(22.7 * U, 3))})
    for s, n in ((-1, "L"), (1, "R")):
        p.boxes.append({"name": "SideWall" + n, "centre": (round(s * BACK_X * U, 3), round((back - front) / 2, 3), round(2.0 * U, 3)), "size": (round(BAND[1] * U, 3), round(back + front, 3), round(4.0 * U, 3))})
    # the sockets of the three boards, and mock rows at their real size for the review renders
    lines = []
    for key, b in BOARDS.items():
        f, t, n = faces(key)
        fw, fh, th = FACE_W * U, FACE_H * U, TITLE_H * U
        r3 = lambda v: tuple(round(c, 3) for c in v)
        p.sockets["Board" + key] = r3(f)
        p.sockets["Board" + key + "Size"] = (round(fw, 3), 0.0, round(fh, 3))
        p.sockets["Board" + key + "Aim"] = r3(f + n)
        p.sockets["Board" + key + "Title"] = r3(t)
        p.sockets["Board" + key + "TitleSize"] = (round(fw, 3), 0.0, round(th, 3))
        p.sockets["Board" + key + "TitleAim"] = r3(t + n)
        got = LP.mock_board(key, centre=tuple(f), aim=tuple(n), width=fw, height=fh, title=None)
        tl = LP.mock_title(tuple(t), tuple(n), fw, th, b["title"])
        row = got["row"]
        lines.append(f"{key}: face {fw:.2f} x {fh:.2f} at ({f.x:.2f}, {f.y:.2f}, {f.z:.2f}) facing ({n.x:.2f}, {n.y:.2f}); row letter {row:.3f} "
                     f"(pitch {got['pitch']:.3f}) = 14 px at {row * 720 / (1.40 * 14):.1f} studs; title letter {tl:.3f} = 20 px at {tl * 720 / (1.40 * 20):.1f}")
    for line in lines:
        print("[lb_p] " + line)
    print(f"[lb_p] cup top {top:.2f}; eye shots {EYE_SHOTS}")
    return {"notes": "Concept P (stall family): three boards in a half hexagon under the stall's awning. Sockets Board<Key>(Size|Aim|Title|TitleSize|TitleAim) "
                     "for Money, Diggers, Playtime; the hub's icon at socket Icon (iconSocket); PanelWord on the pit side; Attendant inside the stall."}
