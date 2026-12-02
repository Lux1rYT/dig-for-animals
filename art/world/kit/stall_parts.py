"""Dig for Animals: the stall both stands share (concept sheets 13 and 14).

A dark brick wall in a U with a band on top and a wooden counter, four brick posts, beams, two back shelves, and a
striped awning of studded bricks that steps up in tiers from a hanging front flap. A look with "pit_counter" also
gets a second counter under the back shelves that serves the pit side. Meshes: Counter, Frame, Roof.

Everything here is built in BRICK studs (kit_config.BRICK Roblox studs each) and scaled once at the end, so the
studs stay on a whole-number grid. Every number is in kit_config.STALL.
"""
import math
import random

from mathutils import Vector

import kit_config as C
from brickkit import col, move, rot, scale

S = C.STALL
U = C.BRICK
NUDGE = C.COPLANAR["nudge"]  # where a part would end flush with another one's face (no two faces in one plane)


def _posts():
    """(x0, y0) corner of each post: front left, front right, back left, back right."""
    w, px = S["post"], S["post_x"]
    return [(sx * px - w / 2, y - w / 2) for y in (S["front_y"], S["back_y"]) for sx in (-1, 1)]


def _wall_top():
    return len(S["wall"]) * S["wall_course"]


def counter(p, look, rng):
    """The wall in a U, its band, the wooden counter and the cloth over it."""
    w, px = S["post"], S["post_x"]
    ch, wd = S["wall_course"], S["wall_depth"]
    yf = S["front_y"] - wd / 2  # front face of the wall
    shades = ("plinth", "plinth2", "plinth3")
    half = sum(S["wall"][0]) / 2
    for c, bond in enumerate(S["wall"]):  # the front wall
        x = -half
        for k, length in enumerate(bond):
            hide = {"-z", "+z"} | ({"-x"} if k else set()) | ({"+x"} if k < len(bond) - 1 else set())
            p.brick((x, yf, c * ch), (length, wd, ch), col(rng.choice(shades)), "Counter", studs=False, decals={"-y", "+y", "-x", "+x"}, hide=hide)
            x += length
    pw, ph, pe, fw, proud = S["panel"]  # two framed panels on the front wall
    zc_wall = len(S["wall"]) * ch / 2
    for sx in (-1, 1):
        cx = sx * (half - pe - pw / 2)
        p.box((cx, yf - 0.02, zc_wall), (pw, 0.06, ph), col("plinth2", "DARK"), "Counter", bevel=0.0, hull=False)
        for dz in (-1, 1):
            p.box((cx, yf - proud / 2, zc_wall + dz * (ph + fw) / 2), (pw + 2 * fw, proud, fw), col("plinth3"), "Counter", bevel=0.0, hull=False)
        for dx in (-1, 1):
            p.box((cx + dx * (pw + fw) / 2, yf - proud / 2, zc_wall), (fw, proud, ph), col("plinth3"), "Counter", bevel=0.0, hull=False)
    sl = S["side_wall"]
    for sx in (-1, 1):  # the side walls, from the front wall back to the back posts
        xs = half - wd if sx > 0 else -half
        for c in range(len(S["wall"])):
            parts = (sl,) if c % 2 == 0 else (sl / 2, sl / 2)
            y = yf + wd
            for length in parts:
                p.brick((xs, y, c * ch), (wd, length, ch), col(rng.choice(shades)), "Counter", studs=False, decals={"-x", "+x", "+y"}, hide={"-z", "+z", "-y"})
                y += length
    top = _wall_top()
    bd = S["band_depth"]
    yb = S["front_y"] - bd / 2
    bl = sum(S["band"])
    x = -bl / 2
    for k, length in enumerate(S["band"]):  # the band on the front wall
        hide = {"-z"} | ({"-x"} if k else set()) | ({"+x"} if k < len(S["band"]) - 1 else set())
        p.brick((x, yb, top), (length, bd, 1), col("plinth3" if k % 2 == 0 else "plinth"), "Counter", studs=False, decals={"-y", "+y", "-x", "+x", "+z"}, hide=hide)
        x += length
    for sx in (-1, 1):  # and on the side walls
        xs = bl / 2 - bd if sx > 0 else -bl / 2
        p.brick((xs, yb + bd, top), (bd, sl, 1), col("plinth"), "Counter", studs=False, decals={"-x", "+x", "+y", "+z"}, hide={"-z", "-y"})
    # the wooden counter between the front posts
    inner = px - w / 2
    zt = top + 1
    t, n = S["counter_top"], S["counter_planks"]
    depth = (bd - 0.2) / n
    for k in range(n):
        p.brick((-inner + 0.05, yb + 0.1 + k * depth, zt), (2 * inner - 0.1, depth - 0.04, t), col("plank" if k % 2 == 0 else "plank2"), "Counter",
                studs=False, decals="none", grain="x", bevel=0.07, hide={"-z"})
    # the cloth: a sheet on the counter and a hanging front that comes down to a point
    cloth = col(look["drape"])
    dx = inner - S["drape_inset"]
    zc = zt + t
    p.box((0, yb + bd / 2 - 0.1, zc + 0.05), (2 * dx, bd - 0.5, 0.1), cloth, "Counter", bevel=0.03, hull=False)
    drop = S["drape_drop"]
    nx, nd = S["drape_notch"]
    side = zc - drop * 0.22  # the cloth's height at the posts
    line = lambda x: zc - drop + (drop * 0.78) * abs(x) / dx  # the hanging edge
    outline = [(-dx, zc + 0.1), (dx, zc + 0.1), (dx, side), (nx + 0.45, line(nx + 0.45)), (nx, line(nx) + nd), (nx - 0.3, line(nx - 0.3)), (0.0, zc - drop), (-dx, side)]
    p.plate(outline, S["drape_thick"], cloth, "Counter", bevel=0.04, y=yb - S["drape_thick"] / 2 - 0.02)
    # collision and the places the props and the game need (Roblox studs)
    zr = (zc) * U
    p.boxes.append({"name": "CounterFront", "centre": (0, S["front_y"] * U, zr / 2), "size": (bl * U, bd * U, zr)})
    for sx in (-1, 1):
        p.boxes.append({"name": "CounterSide" + ("L" if sx < 0 else "R"), "centre": (sx * (bl / 2 - bd / 2) * U, (yb + bd + sl / 2) * U, (top + 1) * U / 2),
                        "size": (bd * U, sl * U, (top + 1) * U)})
    p.sockets["CounterTop"] = (0, S["front_y"] * U, zc * U + 0.07)
    p.sockets["CounterFront"] = (0, yb * U, 0)
    p.sockets["SideWallTop"] = ((bl / 2 - bd / 2) * U, (yb + bd + sl / 2) * U, (top + 1) * U)
    p.sockets["Customer"] = (0, yb * U - 3.0, 0)
    return {"counter_z": zc * U, "counter_y": (yb * U, (yb + bd) * U), "counter_x": inner * U, "wall_x": bl / 2 * U, "wall_front": yb * U,
            "side_wall_y": ((yb + bd) * U, (yb + bd + sl) * U), "side_wall_z": (top + 1) * U, "wall_face_x": half * U}


def pit_counter(p, look, rng):
    """The pit-side counter: a brick wall with a band and a plank top between the back posts, under the shelves and
    as deep as they are, its top as high as the front counter's, a cloth runner in the stall's colour hanging down its
    pit face. Serves players on the hub's pit-side prompt pad. Returns where it is (Roblox studs)."""
    w, px = S["post"], S["post_x"]
    ch = S["pit_wall_course"]
    inner = px - w / 2
    y_out = S["back_y"] + w / 2  # flush with the back posts' back face
    y_in = y_out - S["shelf_depth"]  # flush with the shelves' front edge
    inset = S["pit_wall_inset"]
    shades = ("plinth", "plinth2", "plinth3")
    for c, bond in enumerate(S["pit_wall"]):
        x = -inner
        for k, length in enumerate(bond):
            hide = {"-z", "+z"} | ({"-x"} if k == 0 else set()) | ({"+x"} if k == len(bond) - 1 else set())
            p.brick((x, y_in, c * ch), (length, S["shelf_depth"] - inset, ch), col(rng.choice(shades)), "Counter", studs=False, decals={"-y", "+y"}, hide=hide)
            x += length
    top = len(S["pit_wall"]) * ch
    kh, kd, kc = S["pit_kick"]  # the light strip along its foot
    p.box((0, y_out - inset + kd / 2 - 0.02, kh / 2), (2 * inner - 0.1, kd, kh), col(kc), "Counter", bevel=0.04, hull=False)
    x = -inner
    for k, length in enumerate(S["pit_wall"][0]):  # the band, flush with the posts on the pit side
        hide = {"-z"} | ({"-x"} if k == 0 else set()) | ({"+x"} if k == len(S["pit_wall"][0]) - 1 else set())
        p.brick((x, y_in, top), (length, S["shelf_depth"], 1), col("plinth3" if k % 2 == 0 else "plinth"), "Counter", studs=False, decals={"-y", "+y", "+z"}, hide=hide)
        x += length
    zt = top + 1
    t, n = S["counter_top"], S["counter_planks"]
    ov = S["pit_top_overhang"]  # a light plank top that overhangs the pit side: the line that says "counter"
    depth = (S["shelf_depth"] + ov) / n
    for k in range(n):
        p.brick((-inner + 0.05, y_in + k * depth + 0.02, zt), (2 * inner - 0.1, depth - 0.04, t), col("plank_light" if k % 2 == 0 else "plank_light2"), "Counter",
                studs=False, decals="none", grain="x", bevel=0.07, hide={"-z"})
    zc = zt + t
    edge = y_out + ov
    cloth = col(look["drape"])
    dx = inner - S["drape_inset"]
    lip_h, lip_d = S["pit_lip"]
    # the light lip, its ends a nudge short of the plank top's ends
    p.box((0, edge - lip_d / 2, zc - lip_h / 2 + 0.02), (2 * inner - 0.1 - 2 * NUDGE, lip_d, lip_h), col("plank_light"), "Counter", bevel=0.05, hull=False)
    # the runner on the top, behind the lip; its ends a nudge short of the cloth's, inside the goods' risers where those end at it
    p.box((0, edge - lip_d - 0.5, zc + 0.05), (2 * (dx - NUDGE), 1.0, 0.1), cloth, "Counter", bevel=0.03, hull=False)
    drop = S["pit_drape_drop"]
    zh = zc - lip_h + 0.05  # the cloth hangs from under the lip, down to a point like the front's
    side = zh - drop * 0.22
    hem = [(-dx, zh), (dx, zh), (dx, side), (0.0, zh - drop), (-dx, side)]
    p.plate(hem, S["drape_thick"], cloth, "Counter", bevel=0.04, y=edge + S["drape_thick"] / 2 + 0.02)
    if look.get("back_panel"):  # a plank wall behind the shelves, from the lower shelf up: the pit counter's backdrop
        thick, top_z, colour = S["back_panel"]
        z0 = S["shelf_z"][0]
        yp = y_out + thick  # its pit face: the board stands just outside the shelves, whose ends would otherwise show through it as stripes (council round 14)
        # its top and ends stop a nudge short of the trim band's, so the band's faces stand proud of them
        p.box((0, y_out + thick / 2, (z0 + top_z - NUDGE) / 2), (2 * (inner - NUDGE), thick, top_z - NUDGE - z0), col(colour), "Frame", bevel=0.04)
        trim = S["back_panel_trim"]
        p.box((0, y_out + thick / 2, top_z - trim / 2), (2 * inner, thick + 0.08, trim), col(look["awning"][0]), "Frame", bevel=0.03, hull=False)
        fw, fin, fc = S["back_panel_frame"]  # an inset frame on the pit face: a sign board, not a slab
        fz0, fz1 = z0 + fin, top_z - trim - fin
        ybar = yp + 0.03 - NUDGE / 2  # the bars reach a nudge into the panel, so their backs do not lie in the emblem's
        for x in (-inner + fin + fw / 2, inner - fin - fw / 2):  # the side bars stand between the top and bottom bars, not over their ends
            p.box((x, ybar, (fz0 + fz1) / 2), (fw, 0.06 + NUDGE, fz1 - fz0 - 2 * fw), col(fc), "Frame", bevel=0.0, hull=False)
        for z in (fz0 + fw / 2, fz1 - fw / 2):
            p.box((0, ybar, z), (2 * (inner - fin), 0.06 + NUDGE, fw), col(fc), "Frame", bevel=0.0, hull=False)
        depth, thick_a, tilt, sw = S["pit_awning"]  # a short striped awning over the pit window, in the roof's stripes
        t = math.radians(tilt)
        zh = z0 + S["pit_awning_lift"]
        n = int(round(2 * inner / sw))
        for k in range(n):
            x = -inner + sw * (k + 0.5)
            stripe = look["awning"][0] if k % 2 == 0 else look["white"][0]
            centre = (x, yp + depth / 2 * math.cos(t), zh - depth / 2 * math.sin(t))
            p.box(centre, (sw, depth, thick_a), col(stripe), "Roof", bevel=0.04, mat=rot("X", -tilt))
        # a parchment plate across the frame's lower half, right above the pit window: Studio writes the station's word on
        # it (sockets PanelWord, PanelWordSize), so the pit side says what the stall is (the Studio test's council)
        pw, ph, pc = S["panel_word"]
        gap = S["panel_word_gap"]
        iz0, iz1 = fz0 + fw, fz1 - fw  # the frame's inside
        assert pw / 2 <= inner - fin - fw, "the word plate is wider than the panel's frame"
        wz0 = iz0 + gap
        p.box((0, yp + 0.03, wz0 + ph / 2), (pw, 0.06, ph), col(pc), "Frame", bevel=0.0, hull=False)
        p.sockets["PanelWord"] = (0.0, (yp + 0.06) * U, (wz0 + ph / 2) * U)  # the plate's face, toward the pit
        p.sockets["PanelWordSize"] = (pw * U, 0.0, ph * U)
        if look.get("panel_emblem"):  # the stall's emblem, in what is left of the frame above the plate (council round 12)
            import props_signs as PS
            kind, colour = look["panel_emblem"]
            PS.panel_emblem(p, "Frame", kind, colour, y=yp, zc=(wz0 + ph + gap + iz1) / 2, size=S["panel_emblem_size"])
    p.boxes.append({"name": "CounterPit", "centre": (0, (y_in + y_out) / 2 * U, zc * U / 2), "size": (2 * inner * U, S["shelf_depth"] * U, zc * U)})
    p.sockets["PitCounterTop"] = (0, (y_in + y_out) / 2 * U, zc * U + 0.07)
    p.sockets["PitCounterFront"] = (0, edge * U, 0)
    return {"pit_counter_y": (y_in * U, y_out * U), "pit_counter_z": zc * U}


def _post(p, x0, y0, z0, heights, rng):
    """A post of stacked 2 x 2 bricks, each a hair off its neighbour."""
    w = S["post"]
    z = z0
    for k, hgt in enumerate(heights):
        dx, dy = rng.uniform(-1, 1) * S["jitter"], rng.uniform(-1, 1) * S["jitter"]
        yaw = rng.uniform(-1, 1) * S["jitter_yaw"]
        cx, cy = x0 + w / 2, y0 + w / 2
        hide = {"-z"} | ({"+z"} if k < len(heights) - 1 else set())
        with p.at(move(cx + dx, cy + dy, 0) @ rot("Z", yaw) @ move(-cx, -cy, 0)):
            p.brick((x0, y0, z), (w, w, hgt), col(rng.choice(("post", "post2", "post3"))), "Frame", studs=False, decals="sides", grain="z", hide=hide)
        z += hgt
    return z


def frame(p, rng):
    """Posts, beams, braces and the two back shelves."""
    w, px = S["post"], S["post_x"]
    posts = _posts()
    base = _wall_top() + 1
    tops = []
    for k, (x0, y0) in enumerate(posts):
        front = k < 2
        zb = base if front else 0
        tops.append(_post(p, x0, y0, zb, S["front_post"] if front else S["back_post"], rng))
        name = ("Front" if front else "Back") + ("L" if x0 < 0 else "R")
        p.boxes.append({"name": "Post" + name, "centre": ((x0 + w / 2) * U, (y0 + w / 2) * U, (zb + tops[-1]) / 2 * U), "size": (w * U, w * U, (tops[-1] - zb) * U)})
    # side beams on the outer faces of the posts, front to back; a nudge into the posts, so where a beam runs into the
    # awning its outer face lies inside the awning's side, not in it
    bt, bh = S["beam"]
    y0, y1 = S["beam_y"]
    for sx in (-1, 1):
        xb = px + w / 2 - NUDGE if sx > 0 else -px - w / 2 - bt + NUDGE
        p.brick((xb, y0, S["beam_z"]), (bt, round(y1 - y0), bh), col("beam"), "Frame", studs=False, decals={"+x", "-x", "-y", "+y"}, grain="y")
    inner = px - w / 2
    # a beam across the front behind the flap, and one across the back
    p.brick((-inner, S["front_y"] - 0.5, S["front_beam_z"]), (2 * inner, 1, 1), col("beam"), "Frame", studs=False, decals={"-y", "+y"}, grain="x", hide={"-x", "+x"})
    p.brick((-inner, S["back_y"] - 0.5, S["back_beam_z"]), (2 * inner, 1, 1), col("beam"), "Frame", studs=False, decals={"-y", "+y"}, grain="x", hide={"-x", "+x"})
    # slanted braces from the back posts up to the back beam
    t, length = S["brace"]
    for sx in (-1, 1):
        c = (sx * (inner - length * 0.33), S["back_y"], S["back_beam_z"] - length * 0.28)
        p.box(c, (t, t, length), col("post2"), "Frame", bevel=0.06, mat=rot("Y", sx * 48))
    # the two shelves between the back posts
    sd = S["shelf_depth"]
    ys0 = S["back_y"] + w / 2 - sd
    for z in S["shelf_z"]:
        p.brick((-inner, ys0, z - S["shelf_thick"]), (2 * inner, sd, S["shelf_thick"]), col("plank"), "Frame", studs=False, decals="none", grain="x", bevel=0.06, hide={"-x", "+x"})
        for sx in (-1, 1):  # a small bracket under each end
            p.box((sx * (inner - 0.3), ys0 + sd / 2, z - S["shelf_thick"] - 0.35), (0.5, sd - 0.4, 0.7), col("beam"), "Frame", bevel=0.0, hull=False)
    p.boxes.append({"name": "BackShelves", "centre": (0, (ys0 + sd / 2) * U, S["shelf_z"][1] * U / 2), "size": (2 * inner * U, sd * U, S["shelf_z"][1] * U)})
    p.sockets["ShelfLow"] = (0, (ys0 + sd / 2) * U, S["shelf_z"][0] * U)
    p.sockets["ShelfHigh"] = (0, (ys0 + sd / 2) * U, S["shelf_z"][1] * U)
    return tops, {"shelf_y": (ys0 * U, (ys0 + sd) * U), "shelf_x": inner * U, "shelf_z": tuple(z * U for z in S["shelf_z"])}


def _blob(cx, cy, rx, ry, seed, n=14):
    """A ragged closed outline (mud, a puddle of dirt)."""
    rng = random.Random(seed)
    return [(cx + rx * math.cos(2 * math.pi * k / n) * rng.uniform(0.74, 1.08), cy + ry * math.sin(2 * math.pi * k / n) * rng.uniform(0.74, 1.08)) for k in range(n)]


def _inside(pt, poly):
    hit = False
    for i in range(len(poly)):
        (x1, y1), (x2, y2) = poly[i], poly[(i + 1) % len(poly)]
        if (y1 > pt[1]) != (y2 > pt[1]) and pt[0] < x1 + (pt[1] - y1) * (x2 - x1) / (y2 - y1):
            hit = not hit
    return hit


def roof(p, look, rng, tops):
    """The awning: tiers of studded bricks in stripes, two studs thick, stepping up to the back. The front tier's
    face is the hanging flap. Mud, torn cloth under the flap, and the caps of the back posts."""
    width, sw = S["awning_width"], S["stripe"]
    yf, zf = S["awning_front"]
    pitch = math.radians(S["awning_pitch"])
    M = move(0, yf, zf) @ rot("X", S["awning_pitch"])
    w = S["post"]
    posts = _posts()[2:]
    thick = S["tier_thick"]
    cw, ch = S["cap"]
    clw, clh = S["collar"]
    n_stripes, n_tiers = len(S["stripes"]), len(S["tiers"])

    def colour(key):
        return col(look["awning"][0]) if key == "A" else col(look["white"][0])

    muds = [(t, _blob(cx, cy, rx, ry, seed)) for t, cx, cy, rx, ry, seed in S["mud"]]
    y = 0.0
    with p.at(M):
        for t, depth in enumerate(S["tiers"]):
            z = t * S["tier_step"]
            for k, key in enumerate(S["stripes"]):
                lo = (-width / 2 + k * sw, y, z)

                def skip(i, j, lo=lo):  # no stud where a back post (and its collar) comes up through the awning
                    pt = M @ Vector((lo[0] + i + 0.5, lo[1] + j + 0.5, lo[2] + thick))
                    return any(abs(pt.x - (x0 + w / 2)) < clw / 2 + 0.1 and abs(pt.y - (y0 + w / 2)) < clw / 2 + 0.1 for x0, y0 in posts)

                def stud_colour(i, j, lo=lo, t=t, y0=y, base=colour(key)):  # studs under mud are mud
                    for mt, poly in muds:
                        if mt == t and _inside((lo[0] + i + 0.5, lo[1] - y0 + j + 0.5), poly):
                            return col("mud")
                    return base

                decals = {"-z"} | ({"-y"} if t == 0 else set()) | ({"+y"} if t == n_tiers - 1 else set())
                decals |= ({"-x"} if k == 0 else set()) | ({"+x"} if k == n_stripes - 1 else set())
                hide = ({"-x"} if k else set()) | ({"+x"} if k < n_stripes - 1 else set())
                p.brick(lo, (sw, depth, thick), colour(key), "Roof", studs=True, decals=decals, skip=skip, stud_colour=stud_colour, hide=hide,
                        stud_faces=("+z", "-y") if t == 0 else ("+z",))
            for mt, poly in muds:  # the mud lies on the bricks, its own studs showing through
                if mt == t:
                    with p.at(move(0, y, z + thick)):
                        faces = p.flat(poly, S["mud_thick"], col("mud"), "Roof", z=S["mud_thick"] / 2 - 0.02, bevel=0.0, hull=False)
                        p.stud_map(faces, "Roof", origin=(-width / 2, 0.0))
            y += depth
        fx, fz, frx, frz, seed = S["mud_flap"]  # a blob of mud on the flap
        p.plate(_blob(fx, fz, frx, frz, seed), 0.12, col("mud"), "Roof", bevel=0.0, y=-0.04, hull=False)
    length = y
    # torn cloth hanging under some of the flap's stripes
    lo_t, hi_t = S["fringe"]
    step = S["fringe_step"]
    for k in S["fringe_stripes"]:
        x = -width / 2 + k * sw
        m = int(round(sw / step))
        pts = [(x + 0.04, zf + 0.15), (x + sw - 0.04, zf + 0.15)]
        for i in range(m, -1, -1):
            px_ = min(max(x + i * step + rng.uniform(-0.14, 0.14), x + 0.04), x + sw - 0.04)
            pts.append((px_, zf - rng.uniform(lo_t, hi_t) * (0.35 if i in (0, m) else 1.0)))
        key = S["stripes"][k]
        p.plate(pts, 0.1, col(look["fringe"][0] if key == "B" else look["fringe"][1]), "Roof", bevel=0.0, y=yf + 0.12, hull_w=C.OUTLINE["width_small"])
    # caps on the back posts: a wider plate, then a 2 x 2 brick with its studs
    for (x0, y0), top in zip(posts, tops[2:]):
        cx, cy = x0 + w / 2, y0 + w / 2
        p.brick((cx - clw / 2, cy - clw / 2, top - 0.05), (clw, clw, clh), col("post2"), "Roof", studs=False, decals="none", grain="x")
        p.brick((cx - cw / 2, cy - cw / 2, top - 0.05 + clh), (cw, cw, ch), col("cap"), "Roof", studs=True, decals="sides", grain="x", hide={"-z"})
    back = (yf + length * math.cos(pitch), zf + length * math.sin(pitch))
    sign = M @ Vector((0, length - S["sign_in"], (n_tiers - 1) * S["tier_step"] + thick - S["sign_sink"]))  # on the top tier, near its back
    flap = M @ Vector((0, -0.2, thick / 2))
    p.sockets["Sign"] = (0, flap.y * U, flap.z * U)
    p.sockets["RoofTop"] = (0, back[0] * U, (back[1] + thick + (n_tiers - 1) * S["tier_step"]) * U)
    return {"flap_z": (zf * U, (zf + thick * math.cos(pitch)) * U), "flap_y": yf * U, "roof_back": (back[0] * U, back[1] * U),
            "sign_base": (sign.x * U, sign.y * U, sign.z * U)}


def sign(p, look, info):
    """The sign board on the roof's back edge, framed in the stall's colour, and the emblem on top of it (when the
    look names one). Its plain face is the socket SignFace (its size: SignSize) for Studio's name or icon."""
    import props_signs as PS
    x, y, z = info["sign_base"]
    with p.at(move(x, y, z) @ scale(U)):
        top, face, back, size = PS.sign_board(p, "Frame", w=S["sign"][0], h=S["sign"][1], colour=look["awning"][0])
        if look.get("emblem"):
            with p.at(move(0, 0, top - 0.05)):
                base = PS.emblem_base(p, "Frame", colour=look["awning"][0])
            with p.at(move(0, 0, top - 0.05 + base)):
                PS.EMBLEMS[look["emblem"]](p, "Frame")
    p.sockets["SignFace"] = (x + face[0] * U, y + face[1] * U, z + face[2] * U)
    p.sockets["SignBack"] = (x + back[0] * U, y + back[1] * U, z + back[2] * U)  # the same plain board seen from the pit side
    p.sockets["SignSize"] = (size[0] * U, 0.0, size[1] * U)


def label_board(p, look):
    """The name board on the middle of the awning's front flap, facing the ring path (game stands, look
    "label_board"): a dark board with a parchment face, hung just in front of the flap, its top at the flap's top edge.
    Studio writes the station's 3-8 word label on the face (sockets LabelPlate, LabelPlateSize), as the back panel's
    plate carries it toward the pit. Built in brick studs (inside the stall's scale); sockets in Roblox studs."""
    fw, fh, fc, border, thick, back_colour, gap = S["label_board"]
    yf, zf = S["awning_front"]
    pitch = math.radians(S["awning_pitch"])
    t = S["tier_thick"]
    y_front = yf - t * math.sin(pitch)  # the flap leans forward up to its top edge
    z_top = zf + t * math.cos(pitch)
    bw, bh = fw + 2 * border, fh + 2 * border
    assert bw <= S["awning_width"], "the name board is wider than the awning"
    zc = z_top - bh / 2
    yb = y_front - gap - thick / 2
    p.box((0, yb, zc), (bw, thick, bh), col(back_colour), "Frame", bevel=0.0)
    yface = yb - thick / 2 - 0.03
    p.box((0, yface, zc), (fw, 0.06, fh), col(fc), "Frame", bevel=0.0, hull=False)
    p.sockets["LabelPlate"] = (0.0, (yface - 0.03) * U, zc * U)  # the face's middle, toward the ring path
    p.sockets["LabelPlateSize"] = (fw * U, 0.0, fh * U)


def stall(p, look):
    """The whole shared stall. look: one entry of kit_config.STANDS. Returns what the props need to know, in
    Roblox studs: where the counter, the shelves, the posts and the walls are."""
    rng = random.Random(S["seed"])
    with p.at(scale(U)):
        info = counter(p, look, rng)
        tops, more = frame(p, rng)
        info.update(more)
        info.update(roof(p, look, rng, tops))
        if look.get("pit_counter"):
            info.update(pit_counter(p, look, rng))
    # where the stall's attendant stands (the hub generator's NpcMarker, tag StationNPC): on the floor, halfway between
    # the front counter's back and the pit counter (or the shelves); the generator's own spot lies inside this counter
    back = info["pit_counter_y"][0] if "pit_counter_y" in info else info["shelf_y"][0]
    p.sockets["Attendant"] = (0.0, round((info["counter_y"][1] + back) / 2, 3), 0.0)
    if look.get("sign"):
        sign(p, look, info)
    if look.get("label_board"):
        with p.at(scale(U)):
            label_board(p, look)
    w = S["post"]
    info["posts"] = [((x0 + w / 2) * U, (y0 + w / 2) * U, (0 if k >= 2 else _wall_top() + 1) * U, top * U) for k, ((x0, y0), top) in enumerate(zip(_posts(), tops))]
    info["post_w"] = w * U
    return info
