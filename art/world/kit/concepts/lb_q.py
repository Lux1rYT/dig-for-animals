"""Leaderboard concept Q: "The Shaft Head" (block-out, dig site angle).

The timber head of a dig shaft stands on a cut block of the hub's ground. Its three outward faces are shored with
2 x 2 brick posts, and each face holds one record board: Diggers looks straight at the ring path, Money and Playtime
look along the path to the left and the right, where players walk in from. A winch headframe stands on the deck: a
yellow sheave in front of two crossed shovels, its rope dropping into the shaft. A gold hoard spills from a dirt clod
over the Money face, a big lantern stands over the Playtime face. The block's soil layers step out under the boards;
a spoil mound with a roped edge and a planted shovel lies behind, toward the pit.

Each board: a plain parchment list face (Studio covers it with a SurfaceGui: 10 rows and a footer), a band in the
board's colour, a parchment title plate, and a striped brick flap above it (the stands' flap, five stripes). No text
is modelled; lb_preview draws mock rows for the review renders only.

Kit frame: 1 unit = 1 stud, front = -Y (the ring path), up = +Z, origin = the slot's middle on the grass.
Reused: brickkit, stall_parts._post and _blob (the stands' jittered posts, ragged outlines), props_common (shovel,
lantern, bone, grass), props_signs.coin_stack, props_dig.skull, lb_preview. New: the three-faced shaft head, the
strata plinth, the headframe with its sheave and crossed shovels, the hoard, the hazard flaps, the cribbing wall with
raking shores, the depth ruler.
"""
import math
import random

from mathutils import Vector

import kit_config as C
import lb_preview as LP
import props_common as PC
import props_dig as PD
import props_signs as PS
import stall_parts as SP
from brickkit import K, col, move, placement, rot, scale

NAME = "LbConceptQ"
BUDGET = {"total": 15000}
U = C.BRICK  # Roblox studs per brick stud

# ---------------------------------------------------------------- numbers (Roblox studs unless a comment says brick studs)
FACE = (7.0, 9.4)  # each list face: width, height (rows 0.456 studs: 14 px on a phone from 16.8 studs)
FACE_Z = 1.6  # its lower edge above the grass
TRIM = (11.06, 11.34)  # the band in the board's colour between the list and the title
TITLE = (7.0, 1.4, 11.4)  # the title plate: width, height, lower edge
PANEL = (1.25, 12.95)  # the dark board behind both plates: from, to
CAP = (12.95, 13.6)  # the lintel over each face
FLAP_Z = 13.0  # the striped flap's lower edge: 3 brick studs (2 studs) tall, it stands 0.9 above the deck as a parapet
FLAP_H = 3  # brick studs
DECK = (13.6, 14.1)  # the deck on top of the head
POST_H = (4, 4, 4, 4, 3, 3)  # brick heights of a corner post: 22 brick studs = 14.67 studs
POST = 2 * U  # the posts are 2 x 2 bricks
GAP = 0.12  # between a face and its posts
LH = FACE[0] / 2 + GAP + POST / 2  # half the distance between a face's two posts (4.287)
YF = -4.0  # the front posts' line
SIDE = 74.0  # the side faces' normals, degrees from -Y: as far round to the front as the slot's width allows
FACE_Y = -0.21  # a face's front surface in its own frame (0 = the posts' line, -y = out)
# the cut block's soil layers, bottom first: how far each steps out past the posts' line, from, to, colour, how far
# it may reach sideways (a 74-degree back corner would push a plain offset 1.66 times as far), how far behind the
# back posts it reaches
STRATA = ((1.2, 0.0, 0.42, "#C8A06A", 7.3, 1.0), (0.98, 0.42, 0.8, "#8E5E38", 7.15, 0.85), (0.78, 0.8, 1.08, "#4A3420", 7.0, 0.7),
          (0.64, 1.08, 1.22, "#62A845", 6.88, 0.6))
WHEEL = (0.0, 18.15, 2.0, 0.3)  # the sheave: y, height of its middle, radius, rim radius (top 20.45)
CROSS = (-0.48, 17.4, 32.0, 1.25)  # the crossed shovels in front of it: y, where they cross, degrees off upright, size
FRAME_Y = 0.75  # the A-frame stands this far behind the sheave
GOLD, GOLD_DARK = "#F2C230", "#C38A1A"
HAZARD = ("#F0B429", "#3B2F25")  # the pit rim's yellow and its dark stripe
BOARDS = {  # face yaw (0 = to the path), the board's colour, its stripe partner, the working title (GUI text, not modelled)
    "Money": {"yaw": -SIDE, "colour": "#C9373C", "stripe": "#E6E4DB", "title": "COIN HOARD"},
    "Diggers": {"yaw": 0.0, "colour": HAZARD[0], "stripe": HAZARD[1], "title": "TOP DIGGERS"},
    "Playtime": {"yaw": SIDE, "colour": "#1E9C95", "stripe": "#E6E4DB", "title": "LANTERN KEEPERS"},
}
ATTENDANT = (6.3, -6.4)  # on the grass at the front right, clear of every box and of the faces' sight lines

# extra player-eye shots for the review (run_concept.py): the camera 12 studs behind a player who reads a board
EYE_TARGET = (0.0, -1.5, 8.0)
EYE_SHOTS = {"read": (0.0, -18.5, 8.0), "readmoney": (-21.3, -4.4, 8.5), "readplay": (21.3, -4.4, 8.5)}


def r3(v):
    return tuple(round(float(c), 3) for c in v)


def frame_of(yaw):
    """A face's middle on the posts' line, the direction along it (a reader's right) and its outward normal."""
    a = math.radians(yaw)
    along = Vector((math.cos(a), math.sin(a), 0.0))
    normal = Vector((math.sin(a), -math.cos(a), 0.0))
    if yaw == 0:
        mid = Vector((0.0, YF, 0.0))
    else:
        s = 1.0 if yaw > 0 else -1.0
        mid = Vector((s * LH, YF, 0.0)) + along * (s * LH)  # from its front post, along the face
    return mid, along, normal


def corners():
    """The four posts' middles (x, y): front left, front right, back right, back left (counter-clockwise)."""
    ml, al, _ = frame_of(-SIDE)
    mr, ar, _ = frame_of(SIDE)
    bl, br = ml - al * LH, mr + ar * LH
    return [(-LH, YF), (LH, YF), (br.x, br.y), (bl.x, bl.y)]


def beam(p, a, b, w, colour, cls="Frame", hull=True, bevel=0.05):
    """A square timber from a to b."""
    a, b = Vector(a), Vector(b)
    v = b - a
    m = v.normalized().to_track_quat("Z", "Y").to_matrix().to_4x4()
    p.box(tuple((a + b) / 2), (w, w, v.length), colour, cls, bevel=bevel, mat=m, hull=hull)


# ---------------------------------------------------------------- the cut block and the posts
def strata_outline(plan, d, xmax, back):
    """A layer's outline: the posts' plan stepped out by d at the front and the sides, held inside x = +-xmax at
    the back corners and `back` behind the back posts. Counter-clockwise."""
    fr, br = Vector(plan[1]), Vector(plan[2])
    off = [Vector(q) for q in K.inset(plan, -d)]
    t = (br - fr).normalized()
    r1 = off[1] + t * ((xmax - off[1].x) / t.x)  # where the right side's stepped line meets x = xmax
    pts = [off[0], off[1], r1, Vector((xmax, br.y + back)), Vector((-xmax, br.y + back)), Vector((-xmax, r1.y))]
    return [(q.x, q.y) for q in pts]


def plinth(p, plan):
    """The block of hub ground the head stands on: four layers, each stepping in (clay, soil, topsoil, turf), so the
    cut shows its strata all round, on a ragged patch of dug earth that ties it to the grass."""
    p.flat(SP._blob(0.0, -1.0, 6.85, 5.8, 61, n=16), 0.1, col("dirt"), "Base", z=0.05, bevel=0.0)
    for d, z0, z1, c, xmax, back in STRATA:
        p.flat(strata_outline(plan, d, xmax, back), z1 - z0, col(c), "Base", z=(z0 + z1) / 2 + 0.01, bevel=0.04)


def posts(p, plan, rng):
    """The four shoring posts: the stands' jittered 2 x 2 brick posts, each with a collar and a studded cap."""
    cw, ch = 2, 1
    clw, clh = 2.6, 0.3
    with p.at(scale(U)):
        for x, y in plan:
            cx, cy = x / U, y / U
            top = SP._post(p, cx - 1, cy - 1, 0.0, POST_H, rng)
            p.brick((cx - clw / 2, cy - clw / 2, top - 0.05), (clw, clw, clh), col("post2"), "Frame", studs=False, decals="none", grain="x")
            p.brick((cx - cw / 2, cy - cw / 2, top - 0.05 + clh), (cw, cw, ch), col("cap"), "Frame", studs=True, decals="sides", grain="x", hide={"-z"})


# ---------------------------------------------------------------- the boards
def board(p, key, spec, rng):
    """One face: the dark board, the list face, the band, the title plate, the lintel and the striped flap; its
    sockets; mock rows for the renders. Returns the mock letter sizes."""
    yaw = spec["yaw"]
    mid, along, normal = frame_of(yaw)
    M = move(mid.x, mid.y, 0.0) @ rot("Z", yaw)
    inner = 2 * (LH - POST / 2)  # the gap between the posts
    colour, stripe = spec["colour"], spec["stripe"]
    with p.at(M):
        p.box((0, 0.1, sum(PANEL) / 2), (inner + 0.06, 0.5, PANEL[1] - PANEL[0]), col("beam"), "Frame", bevel=0.05)
        p.box((0, FACE_Y + 0.03, FACE_Z + FACE[1] / 2), (FACE[0], 0.06, FACE[1]), col("parchment"), "Frame", bevel=0.0, hull=False)
        p.box((0, FACE_Y + 0.03, TITLE[2] + TITLE[1] / 2), (TITLE[0], 0.06, TITLE[1]), col("parchment"), "Frame", bevel=0.0, hull=False)
        p.box((0, FACE_Y - 0.06, sum(TRIM) / 2), (inner, 0.24, TRIM[1] - TRIM[0]), col(colour), "Frame", bevel=0.03, hull=False)
        p.box((0, 0.0, sum(CAP) / 2), (2 * LH, 0.9, CAP[1] - CAP[0]), col("beam"), "Frame", bevel=0.05)
    with p.at(M @ scale(U)):  # the flap: five stripe bricks in front of the lintel, the stands' flap in small
        y0, z0 = (-0.45 - U) / U, FLAP_Z / U
        for k in range(5):
            c = col(colour) if k % 2 == 0 else col(stripe)
            hide = ({"-x"} if k else set()) | ({"+x"} if k < 4 else set())
            decals = {"-y", "+y"} | ({"-x"} if k == 0 else set()) | ({"+x"} if k == 4 else set())
            p.brick((-5 + 2 * k, y0, z0), (2, 1, FLAP_H), c, "Roof", studs=True, decals=decals, hide=hide)
        if key != "Playtime":  # a splat of mud on the flap
            mx = 2.6 if key == "Money" else -2.9
            p.plate(SP._blob(mx, z0 + 1.2, 0.7, 0.45, 9 if key == "Money" else 5), 0.1, col("mud"), "Roof", bevel=0.0, y=y0 - 0.04, hull=False)
    face_c = mid - normal * FACE_Y + Vector((0, 0, FACE_Z + FACE[1] / 2))
    title_c = mid - normal * FACE_Y + Vector((0, 0, TITLE[2] + TITLE[1] / 2))
    p.sockets[f"Board{key}"] = r3(face_c)
    p.sockets[f"Board{key}Size"] = (FACE[0], 0.0, FACE[1])
    p.sockets[f"Board{key}Aim"] = r3(face_c + normal)
    p.sockets[f"Board{key}Title"] = r3(title_c)
    p.sockets[f"Board{key}TitleSize"] = (TITLE[0], 0.0, TITLE[1])
    p.sockets[f"Board{key}TitleAim"] = r3(title_c + normal)
    rows = LP.mock_board(key, tuple(face_c), tuple(normal), FACE[0], FACE[1])
    rows["title"] = LP.mock_title(tuple(title_c), tuple(normal), TITLE[0], TITLE[1], spec["title"], tag=key)
    return rows


# ---------------------------------------------------------------- the deck, the back wall and the headframe
def deck_and_back(p, plan, rng):
    """The plank deck over the head and the back wall toward the pit: shaft cribbing of light timbers laid level,
    the pit plate (PanelWord) on it, a flap in the pit rim's hazard stripes, and two raking shores propping the wall
    from the spoil mound (the dig's shoring)."""
    p.flat(K.inset(plan, 0.1), DECK[1] - DECK[0], col("plank"), "Frame", z=sum(DECK) / 2, bevel=0.05)
    bx, by = plan[2]
    width = 2 * bx - POST + 0.06
    courses = 7
    h = (CAP[1] - PANEL[0]) / courses
    for k in range(courses):  # the cribbing: level timbers, each a hair off the one below
        z = PANEL[0] + h * (k + 0.5)
        p.box((rng.uniform(-0.08, 0.08), by + 0.05 + (0.04 if k % 2 else 0.0), z), (width, 0.5, h - 0.04), col("plank_mid" if k % 2 == 0 else "plank_light2"),
              "Frame", bevel=0.07, hull=False)
    p.hull_box((0, by + 0.07, (PANEL[0] + CAP[1]) / 2), (width, 0.54, CAP[1] - PANEL[0]))
    yb = by + 0.34  # the wall's pit face
    pw, ph, pz = 8.0, 1.6, 9.6
    p.box((0, yb, pz), (pw + 0.5, 0.12, ph + 0.5), col("beam"), "Frame", bevel=0.03, hull=False)
    p.box((0, yb + 0.09, pz), (pw, 0.06, ph), col("parchment"), "Frame", bevel=0.0, hull=False)
    p.sockets["PanelWord"] = (0.0, round(yb + 0.12, 3), pz)
    p.sockets["PanelWordSize"] = (pw, 0.0, ph)
    with p.at(scale(U)):  # the pit flap: seven stripes, yellow and dark
        for k in range(7):
            c = col(HAZARD[k % 2])
            hide = ({"-x"} if k else set()) | ({"+x"} if k < 6 else set())
            decals = {"-y", "+y"} | ({"-x"} if k == 0 else set()) | ({"+x"} if k == 6 else set())
            p.brick((-7 + 2 * k, yb / U, FLAP_Z / U), (2, 1, FLAP_H), c, "Roof", studs=True, decals=decals, hide=hide)
    for sx in (-1, 1):  # raking shores: a timber from the wall down into the mound, a cleat at its head
        top, foot = (sx * 5.2, yb + 0.25, 8.2), (sx * 5.2, 7.0, 0.25)
        beam(p, top, foot, 0.5, col("post2"), "Frame")
        p.box((sx * 5.2, yb + 0.2, 8.55), (0.8, 0.4, 0.5), col("beam"), "Frame", bevel=0.04, hull=False)


def headframe(p):
    """The winch headframe on the deck: an A-frame of timbers with a back strut, a yellow sheave on its axle in front
    of it, two big shovels crossed in front of the sheave (blades up), and the rope dropping into the shaft's dark
    mouth."""
    wy, wz, wr, wt = WHEEL
    ay, z0 = wy + FRAME_Y, DECK[1]
    for sx in (-1, 1):
        beam(p, (sx * 2.7, ay, z0), (sx * 0.3, ay, wz + 0.15), 0.5, col("beam"), "Frame")
    t = (15.2 - z0) / (wz + 0.15 - z0)
    xb = 2.7 - (2.7 - 0.3) * t
    beam(p, (-xb, ay, 15.2), (xb, ay, 15.2), 0.4, col("post2"), "Frame")
    beam(p, (0, ay + 0.2, wz - 0.3), (0, ay + 3.0, z0), 0.45, col("post2"), "Frame")
    p.box((0, ay, wz), (0.95, 0.8, 0.95), col("iron"), "Props", bevel=0.06)  # the bearing
    p.tube([(0, wy - 0.42, wz), (0, ay, wz)], 0.2, col("steel"), "Props", n=8, hull=False)  # the axle
    # the sheave: rim, six spokes, hub
    p.ring((0, wy, wz), wr, wt, col(HAZARD[0]), "Props", axis="Y", n=6, m=18)
    for k in range(6):
        with p.at(move(0, wy, wz) @ rot("Y", 30 + 60 * k)):
            p.box((wr / 2, 0, 0), (wr - 0.15, 0.22, 0.26), col("iron"), "Props", bevel=0.0, hull=False)
    p.tube([(0, wy - 0.3, wz), (0, wy + 0.3, wz)], 0.5, col("iron2"), "Props", n=8)
    # two big shovels crossed in front of it, blades up: the diggers' badge (behind the sheave only their tips showed)
    cy, cz, ang, size = CROSS
    sz = U * size
    for a in (-ang, ang):
        with p.at(move(0, cy, cz) @ rot("Y", a) @ rot("Y", 180) @ move(0, 0, -3.9 * sz) @ scale(sz)):
            PC.shovel(p, "Props", grip="handle_red")
    # the rope off the sheave's right side, down into the shaft
    p.tube([(wr + 0.05, wy, wz), (wr + 0.05, wy, z0 + 0.05)], 0.09, col("bone"), "Props", n=4, hull=False)
    p.box((wr + 0.05, wy, z0 + 0.03), (1.4, 1.4, 0.06), col("forge_dark"), "Frame", bevel=0.0, hull=False)
    p.sockets["Icon"] = (0.0, wy, round(wz + wr + wt + 0.1, 3))  # the hub's floating TOP icon hangs over the sheave


# ---------------------------------------------------------------- the two emblems on the deck
def coin(p, at, r=0.8, t=0.26, yaw=0.0, lean=0.0):
    """A plain gold coin on its edge with a darker ring on each face (no paw: that is the Sell stand's coin)."""
    x, y, z = at
    with p.at(move(x, y, z) @ rot("Z", yaw) @ rot("X", -lean)):
        p.tube([(0, -t / 2, r), (0, t / 2, r)], r, col(GOLD), "Props", n=12, hull_w=C.OUTLINE["width_small"])
        for s in (-1, 1):
            p.ring((0, s * (t / 2 + 0.01), r), r * 0.68, 0.06, col(GOLD_DARK), "Props", axis="Y", n=4, m=12, hull=False)


def hoard(p, x, y):
    """Money: a heap of gold coins spilling out of a dug-up clod, two stacks and two coins on edge."""
    z = DECK[1]
    p.mound((x, y, z - 0.05), (2.6, 2.2, 1.5), col("dirt"), "Props", n=8, seed=51, lump=0.07)
    p.mound((x + 0.1, y + 0.1, z + 0.85), (2.1, 1.6, 1.1), col(GOLD), "Props", n=8, seed=52, lump=0.07, hull=False)
    for dx, dy, n in ((0.55, -0.6, 4), (0.95, 0.45, 3)):
        with p.at(placement(x + dx, y + dy, z + 0.85, size=U * 1.2)):
            PS.coin_stack(p, "Props", coins=n)
    # the two coins on edge face the Money board's readers (run 3: seen from there they were edge-on)
    coin(p, (x - 0.45, y - 0.1, z + 1.0), r=1.1, yaw=-80, lean=14)
    coin(p, (x + 0.2, y + 0.75, z + 0.95), r=0.85, yaw=-60, lean=20)


def lantern(p, x, y):
    """Playtime: the lantern that times every dive, stood big on a studded brick on the deck, so its glass clears the
    flap for the Playtime board's readers. Its glass is a Neon mesh."""
    with p.at(scale(U)):
        p.brick((x / U - 1.5, y / U - 1.5, DECK[1] / U - 0.05), (3, 3, 2), col("plinth3"), "Props", studs=True, decals="sides", hide={"-z"})
    m = placement(x, y, DECK[1] + 2 * U - 0.05, yaw=-25, size=U * 1.9)
    with p.at(m):
        PC.lantern(p, "Props", glow="GlowLantern")
    glass = m @ Vector((0, 0, 0.28 + 1.7 / 2))
    p.sockets["Light_lantern_1"] = r3(glass)


# ---------------------------------------------------------------- the ground round it
def ground(p):
    """The spoil mound behind (toward the pit) with a planted shovel and a roped edge with pennants in the boards'
    colours; a depth ruler at the front right; a spoil heap with a skull and bones at the front left; grass."""
    # lumps at most 0.07: above that a mound's top ring can rise past its peak and fold (run 1's A17 fail)
    p.mound((0.0, 5.55, 0.0), (11.6, 2.9, 2.8), col("#8B5E3C"), "Base", n=12, seed=41, lump=0.07)
    p.mound((-3.9, 5.8, 0.0), (4.2, 2.2, 1.7), col("#B07C4E"), "Base", n=8, seed=42, lump=0.07, hull=False)
    p.mound((4.3, 5.9, 0.0), (3.2, 1.9, 1.4), col("#9A6B42"), "Base", n=8, seed=43, lump=0.07, hull=False)
    with p.at(placement(2.6, 6.1, 1.2, yaw=-20, size=U * 0.95, tilt=-8, roll=10)):
        PC.shovel(p, "Base", grip="handle")
    stakes = [Vector(q) for q in ((-7.0, 6.75, 0.0), (-2.6, 7.05, 0.0), (2.6, 7.05, 0.0), (7.0, 6.75, 0.0))]
    sh, sr, rz = 2.7, 0.22, 2.25
    for q in stakes:
        p.tube([(q.x, q.y, 0), (q.x, q.y, sh)], [sr, sr * 0.8], col("handle"), "Base", n=6)
    for a, b in zip(stakes, stakes[1:]):
        sag = [(a.lerp(b, t).x, a.lerp(b, t).y, rz - 0.4 * math.sin(math.pi * t)) for t in (0.0, 0.25, 0.5, 0.75, 1.0)]
        p.tube(sag, 0.1, col("bone"), "Base", n=4, hull=False)
    flags = (BOARDS["Money"]["colour"], HAZARD[0], HAZARD[0], BOARDS["Playtime"]["colour"])
    for q, c in zip(stakes, flags):
        side = 1 if q.x < 0 else -1
        p.plate([(0, sh - 0.2), (side * 1.2, sh - 0.6), (0, sh - 1.0)], 0.1, col(c), "Base", bevel=0.0, mat=move(q.x, q.y, 0), hull=False)
    # the depth ruler at the front right: a survey staff of light and dark bands with a yellow flag (beside the
    # attendant's spot, not in it)
    sx, sy, sh2, bands, w = 5.0, -5.45, 6.0, 9, 0.3
    step = sh2 / bands
    for k in range(bands):
        p.box((sx, sy, step * (k + 0.5)), (w, w, step + 0.01), col("white") if k % 2 == 0 else col(HAZARD[1]), "Base", bevel=0.0, hull=False)
    p.hull_box((sx, sy, sh2 / 2), (w, w, sh2), width=C.OUTLINE["width_small"])
    p.plate([(0, sh2 - 0.1), (0.9, sh2 - 0.42), (0, sh2 - 0.75)], 0.08, col(HAZARD[0]), "Base", bevel=0.0, mat=move(sx, sy, 0), hull=False)
    # the spoil heap at the front left, where a dig threw up its finds
    p.mound((-5.7, -6.1, 0.0), (2.9, 2.2, 1.25), col("dirt_light"), "Base", n=9, seed=44, lump=0.07)
    p.mound((-4.6, -6.6, 0.0), (1.6, 1.2, 0.7), col("dirt"), "Base", n=7, seed=45, lump=0.07, hull=False)
    with p.no_outline():
        with p.at(placement(-6.0, -6.2, 0.75, yaw=30, size=U * 1.15)):
            PD.skull(p, "Base")
        with p.at(placement(-4.4, -7.0, 0.2, yaw=-25, size=U * 1.25)):
            PC.bone(p, "Base")
        with p.at(placement(-7.0, -5.0, 0.0, yaw=75, size=U * 1.1)):
            PC.bone(p, "Base")
        for gx, gy, seed in ((4.5, -5.6, 4), (-6.9, 3.4, 7), (6.95, 3.0, 9)):
            with p.at(placement(gx, gy, 0.0, size=U)):
                PC.grass(p, "Base", seed=seed)


# ---------------------------------------------------------------- the whole
def build(p):
    rng = random.Random(23)
    plan = corners()
    plinth(p, plan)
    posts(p, plan, rng)
    sizes = {key: board(p, key, spec, rng) for key, spec in BOARDS.items()}
    deck_and_back(p, plan, rng)
    headframe(p)
    hoard(p, -4.15, 1.05)
    lantern(p, 4.4, 1.0)
    ground(p)
    # the hub's needs
    p.sockets["Attendant"] = (ATTENDANT[0], ATTENDANT[1], 0.0)
    top = STRATA[-1][2]
    _, _, (bx, by), _ = plan
    front = YF - STRATA[0][0]  # the cut block's front edge: players stand on the grass in front of it
    p.boxes.append({"name": "Head", "centre": (0.0, round((front + 4.6) / 2, 3), 7.05), "size": (9.9, round(4.6 - front, 3), 14.1)})
    for sx, tag in ((-1, "L"), (1, "R")):  # the wedges behind the side faces, kept inside the faces' line
        p.boxes.append({"name": "Head" + tag + "1", "centre": (sx * 5.53, 3.5, 7.05), "size": (1.16, 2.2, 14.1)})
        p.boxes.append({"name": "Head" + tag + "2", "centre": (sx * 5.25, 1.4, 7.05), "size": (0.6, 2.0, 14.1)})
    p.boxes.append({"name": "Mound", "centre": (0.0, 5.9, 1.0), "size": (11.0, 2.6, 2.0)})
    lines = []
    for key, s in sizes.items():
        d14 = s["row"] * 720 / (1.4 * 14)  # the vault's rule: h * 720 / (1.40 * d) = 14
        lines.append(f"{key}: row {s['row']} (14 px from {d14:.1f} studs), pitch {s['pitch']}, footer {s.get('footer')}, title {s['title']}")
    print("[concept] LbConceptQ letters: " + "; ".join(lines))
    print(f"[concept] LbConceptQ plan: posts {[(round(x, 2), round(y, 2)) for x, y in plan]}, plinth top {top}, back posts {bx:.2f}, {by:.2f}")
    return {"notes": "Leaderboard concept Q, The Shaft Head (block-out). Boards: sockets Board<Key>, Board<Key>Size, Board<Key>Aim and the title plates Board<Key>Title*. "
                     "The hub's floating TOP icon: kind iconSocket = 'Icon' (no SignFace/SignBack). Mock text is preview only."}
