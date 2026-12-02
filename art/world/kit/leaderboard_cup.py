"""Dig for Animals: the leaderboards, "The Dig Cup".

Max asked for boards for top money, top playtime and top diggers, made like the stands (2026-12-01). Four designers
blocked out concepts and three blind judges picked this one (research/leaderboard_panel_v001.json; the block-outs are
in concepts/). Three boards stand in a U that opens to the ring path: money on the left wing, top diggers in the middle,
playtime on the right wing. The wings turn in 66.5 degrees, so a player on the path pad sees all three, and a player who
walks in reads any of them square on. Behind the middle board a studded brick pedestal, dug into a mound, carries a cup
of gold bricks with two crossed shovels on its bowl, as tall as the slot allows: from across the hub it says "the best
diggers are listed here". The hub's floating icon (TOP) hangs over the cup (socket Cup).

Each board: a studded plinth, a wide bar that lifts the list above a reader's own avatar, a plank back, the parchment
list face in a wooden frame, a trim band in the board's dark colour with a parchment title plate, and over it a stepped
striped awning with torn cloth and mud, as on the Upgrade and Sell stands. The three awnings meet on the mitre at the
U's joints, where two jittered brick posts stand behind. On the wings' awnings stand their emblems: a coin hoard
(money) and an hourglass whose sand glows (playtime). The middle board's emblem is the cup.

No text is modelled. Studio covers each list face and title plate with a SurfaceGui fed by the server; the sockets say
where (Board<Key>, Board<Key>Size, Board<Key>Aim, and the same with Title). The mock rows in the review renders come
from concepts/lb_preview.py (set LB_PREVIEW=0 to leave them out) and are never exported.

Front = -Y (the ring path), 1 unit = 1 stud, origin = middle of the slot on the ground. Numbers: kit_config.LEADERBOARD.
Built by build_landmark.py (MANIFEST "leaderboard": leaderboard.json, leaderboard.blend), or with the eye shots:
  blender -b --factory-startup --python concepts/run_concept.py -- <abs out_dir> leaderboard_cup [--no-bake]
"""
import json
import math
import os
import random
import sys

from mathutils import Matrix, Vector

import kit_config as C
import props_common as PC
import props_signs as PS
import stall_parts as SP
from brickkit import col, move, placement, rot, scale

HERE = os.path.dirname(os.path.abspath(__file__))
_CONCEPTS = os.path.join(HERE, "concepts")
if _CONCEPTS not in sys.path:
    sys.path.insert(0, _CONCEPTS)
import lb_preview as LP  # noqa: E402  (review text only, never exported)

NAME = "LeaderboardStand"
MANIFEST = "leaderboard"
# LB_OVERRIDE='{"turn": 30, ...}' builds a variant without touching kit_config (previews only; the shipped build reads
# kit_config.LEADERBOARD alone)
L = {**C.LEADERBOARD, **json.loads(os.environ.get("LB_OVERRIDE", "{}"))}
U = C.BRICK
BUDGET = {"Frame": ("building", 6000, 10000), "Roof": ("building", 6000, 10000), "Cup": ("medium", 2000, 4000),
          "Props": ("hero", 10000, 20000), "total": 15000}
PREVIEW = os.environ.get("LB_PREVIEW", "1") != "0"
# mock titles for the review renders only: the real ones are GUI text that Max picks
TITLES = {"Money": "COIN HOARD", "Diggers": "TOP DIGGERS", "Playtime": "LANTERN KEEPERS"}

W_MID = L["board_u"] * U  # the middle board's width; the wings' is L["wing_u"]
T = L["thick"]
FB = L["frame_bar"]
FH = L["face_h"]  # the list faces' height; a face is its board's width less two frame bars
TW, TH, TZ = L["title"]  # TW: the title plate on the middle board; narrower boards keep the same margins


def bu_of(side):
    """A board's width in brick studs: the middle one's, or the wings'."""
    return L["board_u"] if side == 0 else L["wing_u"]


def bw_of(side):
    return bu_of(side) * U
TURN = L["turn"]
MITRE = math.tan(math.radians(TURN / 2))  # an awning's end at a joint lies on the bisector: x = W/2 + MITRE * y
ZP = L["plinth_u"] * U  # the plinth's top
ZF0 = ZP + L["kick"]  # the face's foot
ZF1 = ZF0 + FH
ZH0 = ZF1 + FB  # the trim band
ZH1 = ZH0 + L["band"]

# the awning, in a board's frame: tiers laid front to back, then sheared so the front drops (the cut ends stay upright,
# so the mitred ends of two boards meet exactly)
K_SHEAR = math.tan(math.radians(L["pitch"]))
AW_DEPTH = sum(d for d, _ in L["tiers_u"]) * U
AW_YB = T  # its back edge, flush with the board's back
AW_YF = AW_YB - AW_DEPTH  # its front edge
AW_ZAF = ZH1 - L["flap_drop"]  # the flap's lower edge at the front
AW_ZBASE = AW_ZAF + K_SHEAR * (AW_YB - AW_YF)  # the front tier's foot before the shear lowers the front
SHEAR = Matrix(((1, 0, 0, 0), (0, 1, 0, 0), (0, K_SHEAR, 1, -K_SHEAR * AW_YB), (0, 0, 0, 1)))

LETTERS = {}
EYE_TARGET = (0.0, -1.0, 9.0)


def frame_of(side):
    """Where a board stands: (matrix of its frame, its outward normal, its yaw). The frame: x along the face (a
    reader's right), +y behind the face, z up, origin on the ground under the middle of the face's front."""
    yaw = -side * TURN
    a = math.radians(yaw)
    xl = Vector((math.cos(a), math.sin(a), 0.0))
    joint = Vector((side * W_MID / 2, L["y0"], 0.0))
    centre = joint + side * xl * (bw_of(side) / 2) if side else Vector((0.0, L["y0"], 0.0))
    M = move(centre.x, centre.y, L["wing_dz"] if side else 0.0) @ rot("Z", yaw)
    return M, Vector((math.sin(a), -math.cos(a), 0.0)), yaw


def _w(M, x, y, z):
    v = M @ Vector((x, y, z))
    return Vector((round(v.x, 4), round(v.y, 4), round(v.z, 4)))


def _sheared_z(z, y):
    """Height after the awning's shear of a point that was built at height z, depth y."""
    return z + K_SHEAR * (y - AW_YB)


# ---------------------------------------------------------------- emblems (Roblox studs, base on z = 0, front -Y)
def coin_hoard(p, cls="Props"):
    """Money's emblem: a heap of gold coins, two stacks and a big plain coin standing on edge behind them (the paw coin
    is the Sell stand's own). Returns its height."""
    K = L["cup_colours"]
    p.mound((0.0, 0.15, 0.0), (2.5, 1.5, 0.75), col(K["gold"]), cls, n=10, seed=17, lump=0.1)
    for x, y, coins in ((-0.9, -0.25, 6), (0.9, -0.2, 4)):
        with p.at(placement(x, y, 0.05, size=U)):
            PS.coin_stack(p, cls, coins=coins)
    r, t, zc = 1.1, 0.36, 1.25
    with p.at(move(0.1, 0.4, 0.0) @ rot("X", -10)):
        p.tube([(0, -t / 2, zc), (0, t / 2, zc)], r, col(K["gold"]), cls, n=16)
        for s in (-1, 1):
            p.ring((0, s * (t / 2 + 0.02), zc), r - 0.16, 0.08, col(K["dark"]), cls, axis="Y", n=4, m=16, hull=False)
            p.tube([(0, s * (t / 2 - 0.02), zc), (0, s * (t / 2 + 0.07), zc)], 0.42, col(K["dark"]), cls, n=14, hull=False)
    return zc + r


def hourglass(p, cls="Props"):
    """Playtime's emblem: an hourglass between two wooden caps on three turned posts. Its glass is pale; the sand in
    the lower bulb and the last of it in the upper one are a Neon thread of light (GlowSand), the stand's one glow.
    Returns its height."""
    cap, ch, hg = 1.9, 0.3, 2.2
    for z in (ch / 2, ch + hg + ch / 2):
        p.box((0, 0, z), (cap, cap, ch), col("plank"), cls, bevel=0.06)
    for k in range(3):
        a = math.radians(90 + 120 * k)
        x, y = 0.8 * math.cos(a), 0.8 * math.sin(a)
        p.tube([(x, y, ch - 0.02), (x, y, ch + hg + 0.02)], 0.1, col("handle"), cls, n=6, hull_w=C.OUTLINE["width_small"])
    z0 = ch
    p.glow["GlowSand"] = L["glow_sand"]
    # lower bulb: sand up to its middle, glass above; the neck; upper bulb: glass with the last sand above the neck
    p.lathe([(0.6, z0), (0.68, z0 + 0.32), (0.64, z0 + 0.5)], col(L["glow_sand"]), "GlowSand", n=10, hull=False)
    p.lathe([(0.64, z0 + 0.5), (0.55, z0 + 0.78), (0.15, z0 + 1.1), (0.55, z0 + 1.42), (0.62, z0 + 1.62)], col("#D7ECEF"), cls, n=10, hull=False)
    p.lathe([(0.62, z0 + 1.62), (0.66, z0 + 1.68)], col(L["glow_sand"]), "GlowSand", n=10, hull=False)
    p.lathe([(0.66, z0 + 1.68), (0.68, z0 + 1.85), (0.6, z0 + hg)], col("#D7ECEF"), cls, n=10, hull=False)
    p.hull_tube([(0, 0, z0), (0, 0, z0 + hg)], [0.7, 0.7], n=10)
    return 2 * ch + hg


EMBLEMS = {"Money": (coin_hoard, "hoard", (4, 3)), "Playtime": (hourglass, "hourglass", (3, 3))}


# ---------------------------------------------------------------- a board
def awning(p, colour, second, side, rng):
    """One board's awning in the board's frame: stripes (colour, second, colour, second, colour) on the stud grid in
    two tiers stepping up toward the back, sheared so the front drops; mud on top, torn cloth under the flap. At a joint
    the end is cut on the mitre, so the middle board's awning and a wing's meet with no gap and no overlap. Returns the
    back tier's top at the board's back and the front tier's top at the front."""
    W = bw_of(side)
    widths = [w * U for w in L["stripes_u"][bu_of(side)]]
    edges = [-W / 2]
    for w in widths:
        edges.append(edges[-1] + w)
    assert abs(edges[-1] - W / 2) < 1e-6, "the awning's stripes must add up to the board's width"

    def end(s, y):
        joint = side == 0 or s == -side
        return s * (W / 2 + MITRE * y) if joint else s * W / 2

    muds = [(t, SP._blob(cx * U, cy * U, rx * U, ry * U, seed)) for t, cx, cy, rx, ry, seed in L["mud"]]
    y, z = AW_YF, AW_ZBASE
    tops = []
    with p.at(SHEAR):
        for ti, (d_u, th_u) in enumerate(L["tiers_u"]):
            d, th = d_u * U, th_u * U
            if ti:
                z += L["tier_step_u"] * U
            y0_, y1_ = y, y + d
            for i in range(len(widths)):
                xa = end(-1, y0_) if i == 0 else edges[i]
                xa1 = end(-1, y1_) if i == 0 else edges[i]
                xb = end(1, y0_) if i == len(widths) - 1 else edges[i + 1]
                xb1 = end(1, y1_) if i == len(widths) - 1 else edges[i + 1]
                poly = [(xa, y0_), (xb, y0_), (xb1, y1_), (xa1, y1_)]
                c = col(colour) if i % 2 == 0 else col(second)
                faces = p.flat(poly, th, c, "Roof", z=z + th / 2, bevel=0.04)
                p.stud_map(faces, "Roof", origin=(-W / 2, AW_YF), look="+z", unit=U)
                p.stud_map(faces, "Roof", origin=(-W / 2, AW_YF), look="-z", unit=U)  # the underside, seen from below
                if ti == 0:
                    p.stud_map(faces, "Roof", origin=(-W / 2, z), look="-y", unit=U)  # the flap
            for mt, blob in muds:  # mud lying on the tier, its studs showing through
                if mt == ti:
                    pts = [(x, y0_ + yy) for x, yy in blob]
                    faces = p.flat(pts, 0.12, col("mud"), "Roof", z=z + th + 0.04, bevel=0.0, hull=False)
                    p.stud_map(faces, "Roof", origin=(-W / 2, AW_YF), look="+z", unit=U)
            tops.append(z + th)
            y = y1_
        fx, fz, frx, frz, seed = L["mud_flap"]  # a blob of mud on the flap
        p.plate(SP._blob(fx * U, AW_ZBASE + fz * U, frx * U, frz * U, seed), 0.1, col("mud"), "Roof", bevel=0.0, y=AW_YF - 0.04, hull=False)
    # torn cloth under the outer colour stripes of the flap, short enough to leave the title plate clear
    stripes, (lo_t, hi_t), step = L["fringe"]
    for i in stripes:
        x0 = end(-1, AW_YF) if i == 0 else edges[i]
        x1 = end(1, AW_YF) if i == len(widths) - 1 else edges[i + 1]
        m = max(1, int(round((x1 - x0) / step)))
        pts = [(x0 + 0.04, AW_ZAF + 0.15), (x1 - 0.04, AW_ZAF + 0.15)]
        for j in range(m, -1, -1):
            px = min(max(x0 + (x1 - x0) * j / m + rng.uniform(-0.1, 0.1), x0 + 0.04), x1 - 0.04)
            pts.append((px, AW_ZAF - rng.uniform(lo_t, hi_t) * (0.4 if j in (0, m) else 1.0)))
        p.plate(pts, 0.1, col(colour, "dark"), "Roof", bevel=0.0, y=AW_YF + 0.12, hull_w=C.OUTLINE["width_small"])
    back_top = tops[-1]  # at the board's back (the shear leaves y = AW_YB where it was)
    return back_top, tops


def board(p, key, rng):
    """One board in its own frame: plinth, the bar under the face, plank back, parchment face and frame, trim band and
    title plate, the awning, battens on a wing's back, a wing's emblem; its sockets and collision boxes."""
    colour, second, dark, side, _ = L["boards"][key]
    M, n, yaw = frame_of(side)
    zt = ZH0 + TZ
    W, bu = bw_of(side), bu_of(side)
    FW, TWb = W - 2 * FB, TW - (W_MID - W)  # this board's list face and title plate
    under = AW_ZBASE + L["tier_step_u"] * U - 0.02  # the back tier's underside at the board's back
    with p.at(M):
        with p.at(scale(U)):  # the studded plinth, its back flush with the board's back: a ledge before the face
            p.brick((-bu / 2, T / U - L["plinth_u"], 0.0), (bu, L["plinth_u"], L["plinth_u"]),
                    col("plinth3" if side else "plinth"), "Frame", studs=True, decals="sides", hide={"-z"})
        p.box((0, T / 2, (ZP + under) / 2), (W, T, under - ZP), col(L["back"]), "Frame", bevel=0.04)  # the plank back, up under the awning
        p.box((0, -0.03, (ZF0 + ZF1) / 2), (FW, 0.06, FH), col("parchment"), "Frame", bevel=0.0, hull=False)  # the list face
        p.box((0, -0.07, ZP + L["kick"] / 2), (W, 0.14, L["kick"]), col("post"), "Frame", bevel=0.03, hull=False)  # the bar under it
        p.box((0, -0.07, ZF1 + FB / 2), (W, 0.14, FB), col("post"), "Frame", bevel=0.0, hull=False)
        for sx in (-1, 1):
            p.box((sx * (W - FB) / 2, -0.07, (ZF0 + ZF1) / 2), (FB, 0.14, FH), col("post"), "Frame", bevel=0.0, hull=False)
        # the trim band: it wraps the plank back and stands 0.02 to 0.04 proud of it at the back and both ends (with the
        # plank's faces in its plane, the two flickered: the "streaks" a re-check saw on the wings' backs)
        p.box((0, T / 2, (ZH0 + ZH1) / 2), (W + 0.04, T + 0.08, ZH1 - ZH0), col(dark), "Frame", bevel=0.05)
        p.box((0, -0.07, zt), (TWb, 0.06, TH), col("parchment"), "Frame", bevel=0.0, hull=False)  # the title plate
        back_top, tops = awning(p, colour, second, side, rng)
        if side:  # a wing's back looks at the neighbouring stalls: two battens and a brace, as on a sign board's back
            bw, bd = L["brace"]
            yb = T + bd / 2
            zl, zh = ZF0 + 1.2, ZF1 - 1.2
            for zc in (zl, zh):
                p.box((0, yb, zc), (W - 0.7, bd, bw), col("beam"), "Frame", bevel=0.03, hull=False)
            length = math.hypot(W - 1.4, zh - zl)
            ang = math.degrees(math.atan2(zh - zl, W - 1.4))
            out = C.COPLANAR["nudge"] * U  # the brace a nudge deeper than the battens on both sides: where its ends cross them, no two faces share a plane
            p.box((0, yb, (zl + zh) / 2), (length, bd + 2 * out, bw), col("beam"), "Frame", bevel=0.03, hull=False, mat=rot("Y", -side * ang))
        if key in EMBLEMS:  # the emblem on a studded block that sits on the awning, turned mostly toward the ring path
            fn, size_key, (bx, by) = EMBLEMS[key]
            size, back, turn_share = L[size_key]
            yb0 = AW_YB - by * U + back  # the block's front edge
            ztop = max(_sheared_z(AW_ZBASE + L["tiers_u"][0][1] * U, yy) for yy in (yb0, AW_YF + L["tiers_u"][0][0] * U))
            xe = side * min(L["emblem_out"], W / 2 - bx * U / 2 - 0.3)  # toward the wing's outer end (its +x for the right wing, -x for the left), on the board
            with p.at(scale(U)):
                p.brick((xe / U - bx / 2, yb0 / U, ztop / U), (bx, by, 1), col("plinth3"), "Props", studs=False, decals="sides", hide={"-z"})
            with p.at(placement(xe, yb0 + by * U / 2, ztop + U, yaw=side * TURN * turn_share, size=size)):
                fn(p, "Props")
    # sockets (Roblox studs, kit frame): a face's middle on its front surface, its size, a point 1 stud out along its normal
    face = _w(M, 0.0, -0.06, (ZF0 + ZF1) / 2)
    p.sockets[f"Board{key}"] = tuple(face)
    p.sockets[f"Board{key}Size"] = (round(FW, 4), 0.0, FH)
    p.sockets[f"Board{key}Aim"] = tuple(round(v, 4) for v in face + n)
    tface = _w(M, 0.0, -0.10, zt)
    p.sockets[f"Board{key}Title"] = tuple(tface)
    p.sockets[f"Board{key}TitleSize"] = (round(TWb, 4), 0.0, TH)
    p.sockets[f"Board{key}TitleAim"] = tuple(round(v, 4) for v in tface + n)
    if PREVIEW:
        LETTERS[key] = LP.mock_board(key, tuple(face), tuple(n), FW, FH, title=None)
        LETTERS[key]["title"] = LP.mock_title(tuple(tface), tuple(n), TWb, TH, TITLES[key], tag=key + "Title")
        LETTERS[key]["face"] = FW
    # collision: the board and its plinth; a wing in axis-aligned pieces along it (boxes carry no turn)
    y_lo, y_hi = T - L["plinth_u"] * U, T + 0.04
    pieces = 1 if side == 0 else 5
    for k in range(pieces):
        x0 = -W / 2 + W * k / pieces
        x1 = x0 + W / pieces
        corners = [_w(M, x, y, 0.0) for x in (x0, x1) for y in (y_lo, y_hi)]
        lo = [max(-7.7, min(c[i] for c in corners)) for i in (0, 1)]
        hi = [min(7.7, max(c[i] for c in corners)) for i in (0, 1)]
        h = ZH1 + 0.7
        p.boxes.append({"name": f"Board{key}{k + 1}" if pieces > 1 else f"Board{key}",
                        "centre": ((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, h / 2), "size": (hi[0] - lo[0], hi[1] - lo[1], h)})
    return {"face": face, "n": n, "back_top": back_top, "front_top": tops[0], "title_top": zt + TH / 2}


# ---------------------------------------------------------------- behind: posts, pedestal, cup
def posts(p, rng):
    """A 2 x 2 brick post behind each joint of the U, with a collar and a studded cap, like the stands' back posts."""
    tops = []
    for s in (-1, 1):
        cx, cy = s * (W_MID / 2 + 0.3), L["y0"] + T + U + 0.06
        z = 0.0
        with p.at(scale(U)):
            for k, h in enumerate(L["posts_u"]):
                dx, dy = rng.uniform(-1, 1) * C.STALL["jitter"], rng.uniform(-1, 1) * C.STALL["jitter"]
                yaw = rng.uniform(-1, 1) * C.STALL["jitter_yaw"]
                hide = {"-z"} | ({"+z"} if k < len(L["posts_u"]) - 1 else set())
                with p.at(move(cx / U + dx, cy / U + dy, 0) @ rot("Z", yaw)):
                    p.brick((-1, -1, z), (2, 2, h), col(rng.choice(("post", "post2", "post3"))), "Frame", studs=False, decals="sides", grain="z", hide=hide)
                z += h
            clw, clh = C.STALL["collar"]
            cw, ch = C.STALL["cap"]
            p.brick((cx / U - clw / 2, cy / U - clw / 2, z - 0.05), (clw, clw, clh), col("post2"), "Frame", studs=False, decals="none", grain="x")
            p.brick((cx / U - cw / 2, cy / U - cw / 2, z - 0.05 + clh), (cw, cw, ch), col("cap"), "Frame", studs=True, decals="sides", grain="x", hide={"-z"})
        top = (z - 0.05 + clh + ch) * U
        tops.append(top)
        p.boxes.append({"name": "Post" + ("L" if s < 0 else "R"), "centre": (cx, cy, top / 2), "size": (2 * U, 2 * U, top)})
    return max(tops)


def pedestal(p, rng):
    """The pedestal behind the middle board: courses of big studded bricks in the ring's plinth browns, each a hair off
    the one below, dug into a mound; the word plate on its back, toward the pit. Returns its top and its middle depth."""
    w, d, courses = L["pedestal_u"]
    y0 = L["y0"] + T  # flush with the middle board's back
    z = 0.0
    with p.at(scale(U)):
        for k, h in enumerate(courses):
            dx, dy = rng.uniform(-1, 1) * 0.05, rng.uniform(-1, 1) * 0.05
            hide = {"-z"} | ({"+z"} if k < len(courses) - 1 else set())
            p.brick((-w / 2 + dx, y0 / U + dy, z), (w, d, h), col(L["pedestal_colours"][k % 2]), "Frame",
                    studs=(k == len(courses) - 1), decals="sides", hide=hide)
            z += h
    top = z * U
    yc = y0 + d * U / 2
    p.boxes.append({"name": "Pedestal", "centre": (0.0, yc, top / 2), "size": (w * U, d * U, top)})
    yb = y0 + d * U + 0.03
    pw, ph, zw = L["panel_word"]
    p.box((0, yb - 0.02, zw), (pw + 0.5, 0.1, ph + 0.5), col("beam"), "Frame", bevel=0.0, hull=False)
    p.box((0, yb + 0.06, zw), (pw, 0.06, ph), col("parchment"), "Frame", bevel=0.0, hull=False)
    p.sockets["PanelWord"] = (0.0, round(yb + 0.09, 4), zw)  # the hub writes the station's label here, toward the pit
    p.sockets["PanelWordSize"] = (pw, 0.0, ph)
    if PREVIEW:
        LP.mock_title((0.0, yb + 0.09, zw), (0, 1, 0), pw, ph, "TOP DIGGERS BOARD", tag="PanelWord")
    # crossed shovels over the label, in bone, so the pit side says "digging" as the cup does
    length, ze, colour = L["pit_emblem"]
    lean, proud = L["shovels"][1], L["shovels"][2]
    ye = y0 + d * U + 0.06 + proud / 2  # in front of the courses' jitter
    for s in (-1, 1):
        a = math.radians(s * lean)
        for part in _shovel_outline(length):
            pts = [(u * math.cos(a) + (v - length / 2) * math.sin(a), ze - u * math.sin(a) + (v - length / 2) * math.cos(a)) for u, v in part]
            p.plate(pts, proud, col(colour), "Frame", bevel=0.0, y=ye + (0.02 if s > 0 else 0.0), hull=False)
    return top, yc


def _shovel_outline(length):
    """A shovel seen flat, standing on the tip of its blade, as (u across, v along) outlines: blade, shaft, grip."""
    bl = 0.36 * length
    blade = [(0.0, 0.0), (0.24 * bl, 0.12 * bl), (0.36 * bl, 0.46 * bl), (0.36 * bl, 0.9 * bl), (0.22 * bl, bl), (-0.22 * bl, bl),
             (-0.36 * bl, 0.9 * bl), (-0.36 * bl, 0.46 * bl), (-0.24 * bl, 0.12 * bl)]
    sw = 0.065 * length
    shaft = [(-sw, bl), (sw, bl), (sw, length - 0.1 * length), (-sw, length - 0.1 * length)]  # meets the blade edge to edge (an overlap would flicker)
    gw, gh = 0.2 * length, 0.07 * length
    grip = [(-gw, length - gh), (gw, length - gh), (gw, length), (-gw, length)]
    return blade, shaft, grip


def cup(p, zb, yc):
    """The Dig Cup: a trophy of studded gold plates, like the Go-Again Ring's: foot, stem with a knot, a full round bowl
    with two crossed shovels on both faces, a rim of studded bricks and two thick round handles; cream bone ribs in the
    stem's joints. No word on it: the hub's floating icon says TOP right above it. Returns the bowl's top and the rim's."""
    K, G = L["cup_colours"], L["cup"]
    t, cls = L["cup_u"] * U, "Cup"

    def studded(outline, thick, colour, bevel):
        faces = p.plate(outline, thick, col(colour), cls, bevel=bevel, y=yc)
        p.stud_map(faces, cls, origin=(0.0, zb), look="y", unit=U)  # painted studs on both faces, like every brick

    fw, fh, ftw = G["foot"]
    z1 = zb + fh
    studded([(-fw / 2, zb), (fw / 2, zb), (fw / 2, zb + 0.28), (ftw / 2, z1), (-ftw / 2, z1), (-fw / 2, zb + 0.28)], t + 0.4, K["dark"], 0.12)
    sw, sh = G["stem"]
    z2 = z1 + sh
    studded([(-sw / 2, z1 - 0.05), (sw / 2, z1 - 0.05), (sw / 2, z2 + 0.05), (-sw / 2, z2 + 0.05)], t - 0.6, K["gold"], 0.1)
    kw, kh = G["knot"]
    zk = (z1 + z2) / 2
    studded([(-kw / 2, zk - kh / 2), (kw / 2, zk - kh / 2), (kw / 2, zk + kh / 2), (-kw / 2, zk + kh / 2)], t - 0.2, K["dark"], 0.1)
    bw, bh, bf = G["bowl"]
    z3 = z2 + bh
    side = []
    for i in range(9):
        f = math.pi / 2 * i / 8
        side.append((bf / 2 + (bw / 2 - bf / 2) * math.cos(f) ** 0.55, z3 - bh * math.sin(f)))
    studded(side + [(-x, z) for x, z in reversed(side)], t, K["gold"], 0.2)
    hr, sx = G["handle"], bw / 7.6  # the handles' path was drawn for a bowl 7.6 wide
    for s in (-1, 1):  # round bars that leave the bowl near its top and come back into it lower down
        path = [(3.2, 0.55), (4.35, 0.6), (5.15, 1.3), (5.2, 2.25), (4.6, 3.05), (3.6, 3.35), (2.6, 3.3)]
        path = [(s * x * sx, z3 - z * bh / 4.2) for x, z in path]
        p.tube([(x, yc, z) for x, z in path], [hr * 0.95, hr, hr, hr, hr, hr * 0.95, hr * 0.9], col(K["gold2"]), cls, n=8, squash=(1.0, 0.85))
    half, rw = L["cup_u"] / 2, G["rim_u"]
    zr, yu = (z3 - 0.05) / U, yc / U  # the rim: studded bricks round the mouth, open on top
    with p.at(scale(U)):
        for y in (yu - half, yu + half - 1):
            p.brick((-rw / 2, y, zr), (rw, 1, 1), col(K["gold2"]), cls, studs=True, decals="sides")
        for x in (-rw / 2, rw / 2 - 1):
            p.brick((x, yu - half + 1, zr), (1, L["cup_u"] - 2, 1), col(K["gold2"]), cls, studs=True, decals="sides", hide={"-y", "+y"})
    rim_top = (zr + 1) * U
    p.box((0, yc, z3 + 0.2), ((rw - 2) * U - 0.06, (L["cup_u"] - 2) * U - 0.04, 0.1), col(K["inside"]), cls, bevel=0.0, hull=False)  # the dark inside
    for w, zc in ((G["stem"][0] + 0.5, z1), (G["stem"][0] + 0.35, z2)):  # bone ribs where the stem meets the foot and the bowl
        p.box((0, yc, zc), (w, t - 0.4, 0.16), col(K["rib"]), cls, bevel=0.0, hull=False)
    # the crossed shovels on both faces of the bowl
    length, lean, proud = L["shovels"]
    zc = z2 + bh * 0.5
    for face in (-1, 1):
        yface = yc + face * (t / 2 + proud / 2)
        for s in (-1, 1):
            a = math.radians(s * lean)
            for part in _shovel_outline(length):
                pts = []
                for u, v in part:
                    v -= length / 2
                    pts.append((u * math.cos(a) + v * math.sin(a), zc - u * math.sin(a) + v * math.cos(a)))
                p.plate(pts, proud, col(K["inlay"]), cls, bevel=0.0, y=yface + (0.02 if s > 0 else 0.0) * face, hull=False)
    return z3, rim_top


# ---------------------------------------------------------------- the ground
def ground(p, rng):
    """The mound the pedestal is dug into, the rope fence round the back with pennants in the three colours, a planted
    shovel and bones behind; the U's floor: a patch of dug light dirt with a bone, and a heap at each wing's foot."""
    (mx, my, mz), size = L["mound"]
    p.mound((mx, my, mz), size, col("#8B5E3C"), "Props", n=12, seed=41, lump=0.07)
    p.mound((-2.6, 5.2, 0.0), (3.2, 2.0, 0.85), col("#B07C4E"), "Props", n=7, seed=42, hull=False)
    sr, sh = L["stake"]
    stakes = [Vector((x, y, 0)) for x, y in L["stakes"]]
    for q in stakes:
        p.tube([(q.x, q.y, 0), (q.x, q.y, sh)], [sr, sr * 0.8], col("handle"), "Props", n=6)
    for A, B in zip(stakes, stakes[1:]):
        sag = [(A.lerp(B, t).x, A.lerp(B, t).y, L["rope_z"] - 0.45 * math.sin(math.pi * t)) for t in (0.0, 0.25, 0.5, 0.75, 1.0)]
        p.tube(sag, 0.11, col("#E0D6C2"), "Props", n=4, hull=False)
    flags = (L["boards"]["Money"][4], L["boards"]["Diggers"][4], L["boards"]["Diggers"][4], L["boards"]["Playtime"][4])
    for q, colour in zip(stakes, flags):
        out = 1 if q.x < 0 else -1
        p.plate([(0, sh - 0.2), (out * 1.3, sh - 0.65), (0, sh - 1.1)], 0.12, col(colour), "Props", bevel=0.0, mat=move(q.x, q.y, 0), hull=False)
    with p.at(placement(-3.5, 5.6, 0.35, yaw=28, size=0.95 * U, tilt=8, roll=-14)):
        PC.shovel(p, "Props", grip="handle_red")
    with p.no_outline():
        for bx, by, bz, yaw in ((2.4, 5.8, 0.55, 35), (-1.0, 6.4, 0.4, -50)):
            with p.at(placement(bx, by, bz, yaw=yaw, size=0.8, roll=12)):
                PC.bone(p, "Props")
    # the U's floor
    cx, cy, rx, ry, seed = L["patch"]
    p.flat(SP._blob(cx, cy, rx, ry, seed, n=16), 0.06, col("dirt_light"), "Props", z=0.03, bevel=0.0, hull=False)
    with p.no_outline():
        with p.at(placement(1.6, -4.6, 0.12, yaw=-25, size=0.85)):
            PC.bone(p, "Props")
    for side, seed in ((-1, 71), (1, 72)):  # a dug-up heap at each wing's foot, by its outer end
        M, n, yaw = frame_of(side)
        foot = _w(M, side * (bw_of(side) / 2 - 1.0), T - L["plinth_u"] * U - 0.55, 0.0)
        p.mound((foot.x, foot.y, 0.0), (1.6, 1.0, 0.5), col("#8B5E3C"), "Props", n=8, seed=seed, lump=0.08)


# ---------------------------------------------------------------- the model
def build(p):
    rng = random.Random(23)
    info = {key: board(p, key, rng) for key in L["boards"]}
    post_top = posts(p, rng)
    top, yc = pedestal(p, rng)
    z3, rim_top = cup(p, top, yc)
    p.sockets["Cup"] = (0.0, round(yc, 4), round(rim_top, 4))  # the hub's icon socket (Hub.stands.kinds.Leaderboards.iconSocket)
    ground(p, rng)
    p.sockets["Attendant"] = (L["attendant"][0], L["attendant"][1], 0.0)
    mid = info["Diggers"]
    print(f"[leaderboard] awning: flap edge {AW_ZAF:.2f}, front tier top {mid['front_top']:.2f}, back tier top {mid['back_top']:.2f}; "
          f"title plate top {mid['title_top']:.2f} (fringe down to {AW_ZAF - L['fringe'][1][1]:.2f}); posts {post_top:.2f}; "
          f"pedestal {top:.2f}; bowl {z3 - L['cup']['bowl'][1]:.2f} to {z3:.2f}; rim {rim_top:.2f}")
    for key, got in LETTERS.items():
        row = got["row"]
        print(f"[leaderboard] {key}: face {got['face']:.2f} x {FH:.2f}, row letter {row:.3f} (14 px at {row * 720 / (1.40 * 14):.1f} studs), "
              f"title letter {got['title']:.3f} (20 px at {got['title'] * 720 / (1.40 * 20):.1f} studs)")
    return {"notes": "The Dig Cup: three boards in a U (sockets Board<Key>, Board<Key>Size, Board<Key>Aim and Board<Key>Title, "
                     "...TitleSize, ...TitleAim for Money, Diggers and Playtime; the wings are turned, so a face's Aim point gives its "
                     "direction), the hub's icon over the cup (socket Cup), the station's label toward the pit (PanelWord), the "
                     "attendant behind the right wing (Attendant). No text is modelled."}


def _eye_shots():
    """Perspective review shots: a player reading the middle board and the money wing from 4 studs, the game camera
    12 studs behind them and 8.5 up."""
    shots = {}
    for key, label in (("Diggers", "read"), ("Money", "readwing")):
        M, n, yaw = frame_of(L["boards"][key][3])
        face = _w(M, 0.0, -0.06, (ZF0 + ZF1) / 2)
        cam = face + n * 16.0
        shots[label] = ((cam.x, cam.y, 8.5), (face.x, face.y, face.z))
    return shots


EYE_SHOTS = _eye_shots()
