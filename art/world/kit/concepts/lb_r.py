"""Leaderboard concept R: "The Open Ledger" (reader first).

Two tall boards stand like the open pages of a book, each turned 45 degrees in toward the middle, so both look at
the path pad: Money on the left, Playtime on the right. The third board, Diggers, stands behind them and looks at
the pit, where the digging happens. The numbers came first: every list face is 9.3 x 12.2 studs, so ten rows get
letters 0.595 studs high, 14 px on a phone from 21.9 studs. The path pad's camera is 21.6 studs from each page and
the pit pad's camera 19.6 from the pit board (research: concepts/r_concept.md).

Each board is the stands' sign board grown tall: a plank back in a frame of its colour, a parchment list face, a
parchment title plate, a band of seven stripes (its colour and white) on top with mud and a torn fringe, an emblem
on the band (a heap of gold with three big coins, a big lantern, two shovels crossed in a dirt heap), a brick sill,
a 2 x 2 brick post with a collar and a cap behind. A brick spine stands in the book's gutter; the hub's floating icon
hangs over it (socket Icon). Rope fences close the dead corners behind the pages; the attendant stands
beside the pit board.

Front = -Y (the ring path), 1 unit = 1 stud, origin = middle of the slot on the ground. No text is modelled: the
mock rows come from lb_preview and never reach the GLB.
"""
import math
import random

from mathutils import Vector

import kit_config as C
import lb_preview as LP
import props_common as PC
import props_dig as PD
import props_signs as PS
from brickkit import col, move, placement, rot, scale

NAME = "LbConceptR"
BUDGET = {"total": 15000}
U = C.BRICK

# ---------------------------------------------------------------- where things stand (Roblox studs)
TURN = 45.0  # each path page turns this far from facing the path, toward the middle (a right-angled open book)
APEX = (0.0, -0.1)  # where the two path pages' face planes meet: the book's gutter
GAP = 0.15  # each page stops this far short of the gutter
PIT_Y = 3.4  # the pit board's face plane
BOARD = {
    "length": 10.0,  # a board with its frame: 15 brick studs, the seven stripes of its band
    "frame": 0.35,  # the coloured frame round the faces: the list face is 10.0 - 2 x 0.35 = 9.3 wide
    "proud": 0.12,  # the frame, the sill and the band stand this far in front of the parchment
    "depth": 0.5,  # the plank back, behind the face plane
    "back": 0.6,  # the sill and the band reach this far behind the face plane (more would leave the slot at the
                  # pages' outer ends)
    "sill": 2,  # brick studs high
    "bar": 0.4,  # the frame's bottom bar
    "face": 12.2,  # the list face: 10 rows and a footer
    "mid": 0.3,  # the bar between the list and the title
    "title": 1.6,  # the title plate
    "top": 0.35,  # the top bar
    "band": 2,  # the striped band, brick studs high
    "post_x": 2.6,  # the post behind a board, this far from its middle (on a page: toward its outer end)
}
STRIPES = (2, 2, 2, 3, 2, 2, 2)  # brick studs: 15 across, colour and white in turn ("ABABABA")
SPINE = (4, 4, 4, 4, 4, 4, 3)  # the gutter's post: brick heights (brick studs), then a collar and a cap
POST = (4, 4, 4, 4, 4, 4, 3)  # a board's post: its collar and cap clear the band, like the stands' caps over the awning
JIT, JIT_YAW = 0.06, 1.6  # how far a post brick sits off its neighbour (brick studs, degrees)
COIN, COIN_DARK = PS.COLOURS["coin"], PS.COLOURS["coin_dark"]
LOOKS = {  # board colour (frame, stripes), its stripe white, its working title, which end the mud is on
    "Money": {"colour": "#C8323C", "white": "white", "title": "COIN HOARD", "mud": -3.4},
    "Playtime": {"colour": "#1F968E", "white": "white", "title": "LANTERN KEEPERS", "mud": 3.4},
    "Diggers": {"colour": "#DC5C93", "white": "white", "title": "TOP DIGGERS", "mud": 3.0},
}
ATTENDANT = (-6.35, 5.35)  # beside the pit board, on the grass; clear of every collision box


def _levels():
    z_sill = BOARD["sill"] * U
    z_f0 = z_sill + BOARD["bar"]
    z_f1 = z_f0 + BOARD["face"]
    z_t0 = z_f1 + BOARD["mid"]
    z_t1 = z_t0 + BOARD["title"]
    z_top = z_t1 + BOARD["top"]
    return z_sill, z_f0, z_f1, z_t0, z_t1, z_top, z_top + BOARD["band"] * U


Z_SILL, Z_F0, Z_F1, Z_T0, Z_T1, Z_TOP, Z_BAND = _levels()
FACE_W = BOARD["length"] - 2 * BOARD["frame"]
SPINE_Y = APEX[1] + 2 * U / math.sqrt(2) + 0.06  # the gutter's post, turned 45 degrees, its front corner just behind the gutter

EYE_SHOTS = {
    # a player who walked up to the Money page: 4 studs from its face on its axis, the camera 12 further out, 8.5 up
    "read": (-3.641 + 16 * math.sqrt(0.5), -3.741 - 16 * math.sqrt(0.5), 8.5),
    # the same in front of the Diggers board, from the pit side
    "readpit": (0.0, PIT_Y + 16.0, 8.5),
}


def _world(M, pt):
    v = M @ Vector(pt)
    return (round(v.x, 3), round(v.y, 3), round(v.z, 3))


def _normal(M):
    n = (M.to_3x3() @ Vector((0.0, -1.0, 0.0))).normalized()
    return (round(n.x, 4), round(n.y, 4), round(n.z, 4))


def _blob(cx, cz, rx, rz, seed, n=12):
    rng = random.Random(seed)
    return [(cx + rx * math.cos(2 * math.pi * k / n) * rng.uniform(0.75, 1.08), cz + rz * math.sin(2 * math.pi * k / n) * rng.uniform(0.75, 1.08)) for k in range(n)]


# ---------------------------------------------------------------- emblems (new), built at the origin, base on z = 0, front -Y
def coin_hoard(p, cls="Props"):
    """Money: a heap of gold with three big plain coins standing in it, fanned toward the reader, and a stack at each
    side. A hoard, not the Sell stand's single paw-print coin; the coins stand upright because the player's camera
    looks up at the band and never sees the heap's top. Returns its height."""
    gold, gold2 = col(COIN), col(COIN_DARK)
    p.mound((0, 0.1, 0), (3.9, 1.6, 0.95), gold, cls, n=10, seed=41, lump=0.12)
    top = 0.0
    for x, z, r, yaw in ((-1.1, 0.5, 0.8, 22), (0.0, 0.58, 1.06, 0), (1.1, 0.5, 0.8, -22)):
        zc = z + r
        with p.at(move(x, -0.05, zc) @ rot("Z", yaw) @ rot("X", -8)):
            p.tube([(0, -0.1, 0), (0, 0.1, 0)], r, gold, cls, n=14)  # the coin
            p.ring((0, -0.12, 0), r - 0.13, 0.07, gold2, cls, axis="Y", n=4, m=14, hull=False)  # its rim
            p.tube([(0, -0.15, 0), (0, 0.15, 0)], r * 0.42, gold2, cls, n=10, hull=False)  # a plain raised boss
        top = max(top, zc + r)
    for x in (-2.2, 2.2):
        with p.at(placement(x, 0.15, 0, size=U)):
            PS.coin_stack(p, cls, coins=4)
    return top


SHOVEL_BLADE = [(0, 0.0), (0.42, 0.22), (0.6, 0.8), (0.6, 1.42), (0.36, 1.6), (-0.36, 1.6), (-0.6, 1.42), (-0.6, 0.8), (-0.42, 0.22)]


def big_shovel(p, cls="Props", length=3.6):
    """A chunky shovel for an emblem (studs), standing on the tip of its blade, the blade's face toward -Y: a handle
    thick enough to read from the path, a red D-grip. Returns its length."""
    thin = C.OUTLINE["width_small"]
    p.plate(SHOVEL_BLADE, 0.16, col("steel"), cls, bevel=0.05, hull_w=thin)
    p.tube([(0, 0.0, 1.45), (0, 0.0, 2.0)], [0.25, 0.16], col("iron"), cls, n=6, hull=False)  # the socket
    p.tube([(0, 0.0, 1.9), (0, 0.0, length - 0.62)], 0.13, col("handle"), cls, n=6, hull_w=thin)
    p.ring((0, 0.0, length - 0.38), 0.3, 0.1, col("handle_red"), cls, axis="Y", n=4, m=8, sx=1.2, hull_w=thin)
    return length


def shovel_heap(p, cls="Props"):
    """Diggers: two shovels crossed, their blades dug into a heap of dirt, a bone sticking out of it. Returns its
    height."""
    p.mound((0, 0, 0), (3.6, 1.6, 0.85), col("dirt_light"), cls, n=9, seed=52, lump=0.1)
    p.mound((0.9, -0.25, 0), (1.6, 0.9, 0.5), col("dirt"), cls, n=7, seed=53, hull=False)
    length, lean = 3.45, 40.0
    for x, y, roll in ((-1.3, -0.16, lean), (1.3, 0.16, -lean)):
        with p.at(placement(x, y, 0.15, roll=roll)):
            big_shovel(p, cls, length)
    with p.no_outline():
        with p.at(placement(-0.4, -0.55, 0.45, yaw=25, size=0.8, roll=-20)):
            PC.bone(p, cls)
    return 0.15 + (length + 0.1) * math.cos(math.radians(lean))


def big_lantern(p, cls="Props"):
    """Playtime: the lantern that times every dive, stout and more than twice as wide as the counter's. Returns its
    height and where its glass's middle is."""
    sx, sz = U * 2.3, U * 1.38
    with p.at(scale(sx, sx, sz)):
        top = PC.lantern(p, cls)
    return top * sz, (0.0, 0.0, (0.28 + 1.7 / 2) * sz)


# ---------------------------------------------------------------- the parts of a board
def post(p, M, x, y, heights, rng):
    """A post of stacked 2 x 2 bricks, each a hair off its neighbour, a collar and a capped brick on top; its middle
    at (x, y) in the frame M. Returns its top (studs)."""
    with p.at(M @ move(x, y, 0) @ scale(U)):
        z = 0.0
        for k, h in enumerate(heights):
            dx, dy = rng.uniform(-1, 1) * JIT, rng.uniform(-1, 1) * JIT
            with p.at(move(dx, dy, 0) @ rot("Z", rng.uniform(-1, 1) * JIT_YAW)):
                p.brick((-1, -1, z), (2, 2, h), col(rng.choice(("post", "post2", "post3"))), "Frame", studs=False, decals="sides", grain="z",
                        hide={"-z"} | ({"+z"} if k < len(heights) - 1 else set()))
            z += h
        cw, ch = 2.6, 0.3
        p.brick((-cw / 2, -cw / 2, z - 0.05), (cw, cw, ch), col("post2"), "Frame", studs=False, decals="none", grain="x")
        p.brick((-1, -1, z - 0.05 + ch), (2, 2, 1), col("cap"), "Frame", studs=True, decals="sides", grain="x", hide={"-z"})
        z += ch + 1 - 0.05
    return z * U


def board(p, key, M, posts, rng):
    """One board in its own frame M: the middle of its face plane on the ground, the face toward local -Y. Builds
    the sill, the plank back, the coloured frame, the two parchment faces, the striped band, the posts behind and the
    emblem; writes the sockets and the mock rows. Returns where its emblem stands (local)."""
    lk = LOOKS[key]
    L, F, pr, dp, bk = BOARD["length"], BOARD["frame"], BOARD["proud"], BOARD["depth"], BOARD["back"]
    W = FACE_W
    main = col(lk["colour"])
    with p.at(M):
        # the brick sill, flush with the frame's front
        with p.at(scale(U)):
            x = -L / 2 / U
            for k, n in enumerate((5, 5, 5)):
                hide = {"-z"} | ({"-x"} if k else set()) | ({"+x"} if k < 2 else set())
                p.brick((x, -pr / U, 0), (n, (bk + pr) / U, BOARD["sill"]), col(("plinth", "plinth3", "plinth2")[k]), "Frame", studs=False,
                        decals={"-y", "+y", "-x", "+x"}, hull=False, hide=hide)
                x += n
        p.hull_box((0, (bk - pr) / 2, Z_SILL / 2), (L, bk + pr, Z_SILL))
        # the plank back and two battens behind it
        p.brick((-L / 2, 0.06, Z_SILL), (L, dp - 0.06, Z_TOP - Z_SILL), col("plank"), "Frame", studs=False, decals="none", grain="z", bevel=0.04, hull=False)
        for z in (4.2, 11.2):
            p.box((0, dp + 0.05, z), (L - 0.8, 0.1, 0.45), col("beam"), "Frame", bevel=0.02, hull=False)
        # an X of braces across the back, under the battens: the back of a notice board, not a bare wall (the two
        # braces differ in thickness so their faces never lie in one plane where they cross)
        reach_x, reach_z = L - 1.4, Z_TOP - Z_SILL - 1.2
        lean = math.degrees(math.atan2(reach_x, reach_z))
        for sgn, t in ((1, 0.08), (-1, 0.06)):
            p.box((0, dp + t / 2, (Z_SILL + Z_TOP) / 2), (0.35, t, math.hypot(reach_x, reach_z)), col("beam"), "Frame", bevel=0.0,
                  mat=rot("Y", sgn * lean), hull=False)
        # the frame in the board's colour: two stiles, the bottom, middle and top bars
        y0, y1 = -pr, dp - 0.05
        cy, dy = (y0 + y1) / 2, y1 - y0
        for sx in (-1, 1):
            p.box((sx * (L - F) / 2, cy, (Z_SILL + Z_TOP) / 2), (F, dy, Z_TOP - Z_SILL), main, "Frame", bevel=0.04, hull=False)
        for z0, z1 in ((Z_SILL, Z_F0), (Z_F1, Z_T0), (Z_T1, Z_TOP)):
            p.box((0, cy, (z0 + z1) / 2), (W, dy, z1 - z0), main, "Frame", bevel=0.04, hull=False)
        # the parchment faces: Studio covers them with SurfaceGuis (no text is modelled)
        p.box((0, 0.03, (Z_F0 + Z_F1) / 2), (W, 0.06, Z_F1 - Z_F0), col("parchment"), "Frame", bevel=0.0, hull=False)
        p.box((0, 0.03, (Z_T0 + Z_T1) / 2), (W, 0.06, Z_T1 - Z_T0), col("parchment"), "Frame", bevel=0.0, hull=False)
        p.hull_box((0, (dp - pr) / 2, (Z_SILL + Z_TOP) / 2), (L, dp + pr, Z_TOP - Z_SILL))
        # the striped band on top: seven stripes of the board's colour and white, painted studs on its faces
        with p.at(scale(U)):
            x = -L / 2 / U
            for k, n in enumerate(STRIPES):
                colour = main if k % 2 == 0 else col(lk["white"])
                hide = ({"-x"} if k else set()) | ({"+x"} if k < len(STRIPES) - 1 else set())
                p.brick((x, -pr / U, Z_TOP / U), (n, (bk + pr) / U, BOARD["band"]), colour, "Roof", studs=True, decals={"-y", "+y", "-x", "+x"}, hull=False,
                        hide=hide)
                x += n
        p.hull_box((0, (bk - pr) / 2, (Z_TOP + Z_BAND) / 2), (L, bk + pr, Z_BAND - Z_TOP))
        # mud on the band's face and a torn fringe under its white stripes (short: it may not reach the title)
        p.plate(_blob(lk["mud"], Z_TOP + 0.62, 0.62, 0.36, 7 + len(key)), 0.08, col("mud"), "Roof", bevel=0.0, y=-pr - 0.04, hull=False)
        for k in (1, 3, 5):
            xa = -L / 2 + sum(STRIPES[:k]) * U + 0.04
            xb = xa + STRIPES[k] * U - 0.08
            m = 3
            pts = [(xa, Z_TOP + 0.12), (xb, Z_TOP + 0.12)]
            for i in range(m, -1, -1):
                pts.append((xa + (xb - xa) * i / m, Z_TOP - rng.uniform(0.14, 0.3) * (0.5 if i in (0, m) else 1.0)))
            p.plate(pts, 0.06, col("cloth_edge"), "Roof", bevel=0.0, y=-pr - 0.05, hull=False)
    # the posts behind the board, holding its band
    tops = [post(p, M, px, bk + U, POST, rng) for px in posts]
    # sockets (Roblox studs, kit frame): the faces' middles on their front surface, their sizes, a point 1 stud out
    n = _normal(M)
    for part, z0, z1 in (("", Z_F0, Z_F1), ("Title", Z_T0, Z_T1)):
        c = _world(M, (0.0, 0.0, (z0 + z1) / 2))
        p.sockets[f"Board{key}{part}"] = c
        p.sockets[f"Board{key}{part}Size"] = (round(W, 3), 0.0, round(z1 - z0, 3))
        p.sockets[f"Board{key}{part}Aim"] = tuple(round(c[i] + n[i], 3) for i in range(3))
    # the mock rows and title at their real size (preview only, never exported)
    face = p.sockets[f"Board{key}"]
    rows = LP.mock_board(key, centre=face, aim=n, width=W, height=Z_F1 - Z_F0, title=None)
    title = LP.mock_title(p.sockets[f"Board{key}Title"], n, W, Z_T1 - Z_T0, lk["title"], tag=f"{key}Title")
    print(f"[concept] {NAME}: {key} face {W:.2f} x {Z_F1 - Z_F0:.2f}, rows {rows}, title letter {title}, posts' tops {[round(t, 2) for t in tops]}")
    return (0.0, (bk - pr) / 2, Z_BAND)


def wing_boxes(p, key, M, posts):
    """Collision for a turned page: axis-aligned boxes along it (sockets and boxes carry no turn) and one per post."""
    bk, pr = BOARD["back"], BOARD["proud"]
    for k in range(7):
        c = _world(M, (-4.2 + 1.4 * k, (bk - pr) / 2, Z_BAND / 2))
        p.boxes.append({"name": f"{key}Page{k + 1}", "centre": c, "size": (1.6, 1.6, round(Z_BAND, 3))})
    for j, px in enumerate(posts):
        c = _world(M, (px, bk + U, 9.0))
        p.boxes.append({"name": f"{key}Post{j + 1}", "centre": c, "size": (1.9, 1.9, 18.0)})


# ---------------------------------------------------------------- the rest of the stand
def spine(p, rng):
    """The book's gutter: a 2 x 2 brick post turned 45 degrees, standing in the wedge behind the two pages, its cap
    just above their bands (no higher: from the pit pad the Diggers board's band hides it, so it never crowds that
    board's crossed shovels). The hub's floating icon hangs over it."""
    M = move(0.0, SPINE_Y, 0.0) @ rot("Z", 45)
    top = post(p, M, 0.0, 0.0, SPINE, rng)
    p.sockets["Icon"] = (0.0, round(SPINE_Y, 3), round(top, 3))  # the floating "TOP" icon's anchor (Hub.stands.kinds iconSocket = "Icon")
    p.boxes.append({"name": "Spine", "centre": (0.0, round(SPINE_Y, 3), round(top / 2, 3)), "size": (1.9, 1.9, round(top, 3))})


def fence(p, wing_posts, pit_ends):
    """Rope fences closing the two dead corners behind the pages: from each page's post back along the slot's side to
    the pit board's end, with a pennant in the page's colour."""
    sr, sh, rz = 0.2, 2.1, 1.65
    for side, key in ((-1, "Money"), (1, "Playtime")):
        stakes = [Vector((side * 7.2, -2.4, 0)), Vector((side * 7.2, 1.9, 0))]
        for q in stakes:
            p.tube([(q.x, q.y, 0), (q.x, q.y, sh)], [sr, sr * 0.8], col("handle"), "Props", n=6)
        a = wing_posts[key]
        path = [Vector((a[0], a[1], rz)), Vector((stakes[0].x, stakes[0].y, rz)), Vector((stakes[1].x, stakes[1].y, rz)),
                Vector((side * (pit_ends - 0.2), PIT_Y - BOARD["depth"], rz))]  # tied to the pit board's back
        for A, B in zip(path, path[1:]):
            sag = [A.lerp(B, t) - Vector((0, 0, 0.35 * math.sin(math.pi * t))) for t in (0.0, 0.25, 0.5, 0.75, 1.0)]
            p.tube(sag, 0.1, col("bone"), "Props", n=4, hull=False)
        q = stakes[0]
        p.plate([(0, sh - 0.15), (-1.0, sh - 0.5), (0, sh - 0.85)], 0.1, col(LOOKS[key]["colour"]), "Props", bevel=0.0,
                mat=move(q.x, q.y, 0) @ rot("Z", 90), hull=False)


def dressing(p):
    """A little of each board's story at its foot, and the dirt the pages are dug into."""
    for side in (-1, 1):  # the dead corners behind the pages: dirt heaped against their backs
        p.mound((side * 4.75, -1.4, 0), (4.3, 5.4, 1.35), col("dirt"), "Props", n=9, seed=60 + side, lump=0.1)
    with p.at(placement(-4.75, -6.25, 0, yaw=10, size=U * 1.3)):  # Money: coins at the page's foot
        PS.coin_stack(p, "Props", coins=4)
    with p.at(placement(-3.9, -5.5, 0, yaw=-20, size=U * 1.0)):
        PS.coin_stack(p, "Props", coins=3)
    lantern_at = Vector((4.6, -6.2, 0))
    with p.at(placement(*lantern_at, yaw=-30, size=U)):  # Playtime: a lantern at the page's foot
        PC.lantern(p, "Props")
    p.sockets["Light_lantern_2"] = tuple(round(v, 3) for v in lantern_at + Vector((0, 0, 1.15 * U)))
    with p.no_outline():  # Diggers: finds at the board's foot
        with p.at(placement(3.4, 4.5, 0, yaw=200, size=1.0)):
            PD.skull(p, "Props")
        with p.at(placement(2.3, 4.25, 0, yaw=30, size=0.9)):
            PC.bone(p, "Props")
        with p.at(placement(4.3, 5.2, 0, yaw=-60, size=0.8)):
            PC.bone(p, "Props")
    for x, y, seed in ((-7.1, 7.0, 4), (7.05, 6.9, 7), (7.1, 3.6, 9), (-2.2, 7.1, 12)):
        with p.no_outline(), p.at(placement(x, y, 0, size=U)):
            PC.grass(p, "Props", seed=seed)


def build(p):
    rng = random.Random(29)
    ax, ay = APEX
    half = GAP + BOARD["length"] / 2
    c, s = math.cos(math.radians(TURN)), math.sin(math.radians(TURN))
    frames = {
        "Money": move(ax - half * c, ay - half * s, 0) @ rot("Z", TURN),  # local +x runs to the gutter
        "Playtime": move(ax + half * c, ay - half * s, 0) @ rot("Z", -TURN),  # local +x runs to the outer end
        "Diggers": move(0.0, PIT_Y, 0.0) @ rot("Z", 180),
    }
    px = BOARD["post_x"]
    posts = {"Money": (-px,), "Playtime": (px,), "Diggers": (-px, px)}
    emblems = {}
    for key, M in frames.items():
        emblems[key] = board(p, key, M, posts[key], rng)
    # the emblems on the bands
    with p.at(frames["Money"] @ move(*emblems["Money"])):
        coin_hoard(p)
    with p.at(frames["Playtime"] @ move(*emblems["Playtime"])):
        h, glass = big_lantern(p)
    p.sockets["Light_lantern_1"] = _world(frames["Playtime"] @ move(*emblems["Playtime"]), glass)
    with p.at(frames["Diggers"] @ move(*emblems["Diggers"])):
        shovel_heap(p)
    spine(p, rng)
    # collision
    for key in ("Money", "Playtime"):
        wing_boxes(p, key, frames[key], posts[key])
    bk, pr = BOARD["back"], BOARD["proud"]
    deep = bk + 2 * U + pr  # the pit board with its posts, front to back
    p.boxes.append({"name": "DiggersBoard", "centre": (0.0, round(PIT_Y - deep / 2 + pr, 3), round(Z_BAND / 2, 3)),
                    "size": (BOARD["length"], round(deep, 3), round(Z_BAND, 3))})
    wing_posts = {k: _world(frames[k], (posts[k][0], bk + U, 0.0)) for k in ("Money", "Playtime")}
    fence(p, wing_posts, BOARD["length"] / 2)
    dressing(p)
    p.sockets["Attendant"] = (ATTENDANT[0], ATTENDANT[1], 0.0)
    return {"notes": "Concept R block-out: faces BoardMoney, BoardPlaytime (path, turned 45 degrees in), BoardDiggers (pit); "
                     "each with Size, Aim and a Title plate; icon socket Icon; attendant beside the pit board."}
