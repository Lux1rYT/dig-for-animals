"""Dig for Animals: the rebirth landmark, "The Go-Again Ring".

The judging panel's pick (research/rebirth_panel_v001.json): a giant "go again" arrow built from ten purple
bricks, standing upright on a plinth that is dug into a mound, with a fat gold up-arrow inside the loop. Go round
once more and come out higher. Each brick carries a gold inlay on its front; the game shows one more per rebirth
(ten Neon meshes GlowStep01 to GlowStep10, hidden until earned), and at ten the loop's arrowhead lights and a star
stands on top (GlowMax). The purple button in front carries the prompt.

Grafted from the other concepts, as the three judges asked: bone ribs in the joints, so the ten steps count and
the ring feels dug up; a roped dig with pennants, an earth bank and a planted shovel, so it is a place and not an
icon; a lilac unlit track instead of a black one; footprints on the pad that go in small and come out big.

Front = -Y (the ring path), 1 unit = 1 stud, origin = middle of the slot on the ground. Numbers: kit_config.REBIRTH.
"""
import math

from mathutils import Vector

import kit_config as C
import props_common as PC
from brickkit import col, move, placement, rot, scale

NAME = "RebirthLandmark"
DEFAULT_STATE = "count10"
R = C.REBIRTH
K = R["colours"]
U = C.BRICK
BUDGET = {"Ring": ("medium", 3000, 4000), "Base": ("medium", 2000, 4000), "total": 6000}


def _clock(cz, r, a):
    """Point (x, z) on a circle round the ring's middle at clock angle a (degrees clockwise from 12 o'clock, seen
    from the front)."""
    rad = math.radians(a)
    return (r * math.sin(rad), cz + r * math.cos(rad))


def _sector(cz, r0, r1, a0, a1, pieces):
    """Outline of a length of ring between two clock angles."""
    pts = [_clock(cz, r1, a0 + (a1 - a0) * i / pieces) for i in range(pieces + 1)]
    pts += [_clock(cz, r0, a0 + (a1 - a0) * i / pieces) for i in range(pieces, -1, -1)]
    return pts


def _round_end(cz, r_mid, rc, a, pieces):
    """The points of a half-round end on a length of ring at clock angle a (degrees), from its inner edge round to its
    outer edge, bulging back against the loop's direction. Added to a _sector outline, the end is part of the brick."""
    t = math.radians(a)
    c = (r_mid * math.sin(t), cz + r_mid * math.cos(t))
    er, et = (math.sin(t), math.cos(t)), (math.cos(t), -math.sin(t))
    pts = []
    for i in range(1, pieces):
        f = math.pi - math.pi * i / pieces
        pts.append((c[0] + rc * (math.cos(f) * er[0] - math.sin(f) * et[0]), c[1] + rc * (math.cos(f) * er[1] - math.sin(f) * et[1])))
    return pts


def _star(cx, cz, r, points=5, inner=0.45):
    return [(cx + (r if k % 2 == 0 else r * inner) * math.sin(math.pi * k / points), cz + (r if k % 2 == 0 else r * inner) * math.cos(math.pi * k / points)) for k in range(2 * points)]


def base(p):
    """The dig: a mound, a two-brick plinth with the chocks that wedge the ring, a roped fence that is open at the
    front and a planted shovel. The player stands on the hub's own prompt pad. Returns the plinth's top."""
    y0 = R["ring_y"]
    mw, md, mh = R["mound"]
    p.mound((0, R["mound_y"], 0), (mw, md, mh), col(K["mound"]), "Base", n=12, seed=31, lump=0.07)
    p.mound((-4.6, -1.4, 0), (3.2, 2.4, 1.2), col(K["mound2"]), "Base", n=7, seed=32, hull=False)
    z = 0.0
    with p.at(move(0, y0, 0) @ scale(U)):
        for k, (w, d, h) in enumerate(R["plinth"]):
            p.brick((-w / 2, -d / 2, z), (w, d, h), col(K["plinth"]), "Base", studs=True, decals="sides", hide={"-z"})
            z += h
        cw, cd, ch = R["chock"]
        for sx in (-1, 1):
            p.brick((sx * R["chock_x"] / U - cw / 2, -cd / 2, z), (cw, cd, ch), col(K["plinth"]), "Base", studs=True, decals="sides", hide={"-z"})
    top = z * U
    # the fence: four stakes, a rope along the left, the back and the right, a pennant on each front stake
    sr, sh = R["stake"]
    stakes = [Vector((x, y, 0)) for x, y in R["stakes"]]
    for q in stakes:
        p.tube([(q.x, q.y, 0), (q.x, q.y, sh)], [sr, sr * 0.8], col(K["stake"]), "Base", n=6)
    order = (0, 2, 3, 1)
    for a, b in zip(order, order[1:]):
        A, B = stakes[a], stakes[b]
        sag = [(A.lerp(B, t).x, A.lerp(B, t).y, R["rope_z"] - 0.45 * math.sin(math.pi * t)) for t in (0.0, 0.25, 0.5, 0.75, 1.0)]
        p.tube(sag, 0.11, col(K["rope"]), "Base", n=4, hull=False)
    for k in (0, 1):
        q = stakes[k]
        side = 1 if q.x < 0 else -1
        p.plate([(0, sh - 0.2), (side * 1.3, sh - 0.65), (0, sh - 1.1)], 0.12, col(K["ring"]), "Base", bevel=0.0, mat=move(q.x, q.y, 0), hull=False)
    # the shovel stays planted in the mound: gear is what a rebirth keeps
    sx, sy, sz, ss = R["shovel"]
    with p.at(placement(sx, sy, sz, yaw=-15, size=ss * U, tilt=-6, roll=12)):
        PC.shovel(p, "Base", grip="handle")
    with p.no_outline():
        for (bx, by, bz, yaw) in ((-3.9, -2.6, 0.5, 30), (4.4, -3.1, 0.35, -50)):
            with p.at(placement(bx, by, bz, yaw=yaw, size=0.8, roll=12)):
                PC.bone(p, "Base")
    p.sockets["Stand"] = (0, -C.SLOT["prompt_out"], 0)  # the hub's prompt pad
    pw, pd, _ = R["plinth"][0]
    p.boxes.append({"name": "Plinth", "centre": (0, y0, top / 2), "size": (pw * U, pd * U, top)})
    return top


def ring(p, top):
    """The loop: ten bricks of 30 degrees from 3 o'clock clockwise round to 1 o'clock, a bone rib in each joint,
    the arrowhead on its end, and the count track on its front."""
    r1, r0 = R["ring"]
    y0, depth = R["ring_y"], R["ring_depth"]
    cz = top + r1 - R["ring_sink"]
    arc, n = R["step_arc"], R["steps"]
    rib_arc, rib_proud = R["rib"]
    tr, tw, ta, tt, tp = R["track"]
    front = y0 - depth / 2
    names = []
    for k in range(n):
        a0, a1 = 90 + arc * k, 90 + arc * (k + 1)
        outline = _sector(cz, r0, r1, a0 + rib_arc / 2, a1 - rib_arc / 2, R["arc_pieces"])
        if k == 0:  # the loop's open tail ends in a half-round that is part of this brick: one face, its studs and bevel run round the end, no seam
            outline += _round_end(cz, (r0 + r1) / 2, (r1 - r0) / 2, a0 + rib_arc / 2, R["end_pieces"])
        faces = p.plate(outline, depth, col(K["ring"] if k % 2 == 0 else K["ring2"]), "Ring", bevel=R["chamfer"], y=y0)
        p.stud_map(faces, "Ring", origin=(0.0, cz), look="y", unit=U)  # studs on both flat faces, like every brick
        mid = (a0 + a1) / 2
        # its slot in the count track (lilac while unlit) and the gold inlay the game shows when it is earned
        p.plate(_sector(cz, tr - tw / 2, tr + tw / 2, mid - ta / 2, mid + ta / 2, R["arc_pieces"]), tt, col(K["track"]), "Ring", bevel=0.0, y=front - tt / 2 + 0.04, hull=False)
        cls = f"GlowStep{k + 1:02d}"
        inlay = _sector(cz, tr - tw / 2 + 0.06, tr + tw / 2 - 0.06, mid - ta / 2 + 0.6, mid + ta / 2 - 0.6, R["arc_pieces"])
        p.plate(inlay, tt, col(K["inlay"]), cls, bevel=0.0, y=front - tt / 2 - tp, hull=False)
        # the same on the back, which faces the rim walk
        p.plate(_sector(cz, tr - tw / 2, tr + tw / 2, mid - ta / 2, mid + ta / 2, R["arc_pieces"]), tt, col(K["track"]), "Ring", bevel=0.0, y=y0 + depth / 2 + tt / 2 - 0.04, hull=False)
        p.plate(inlay, tt, col(K["inlay"]), cls, bevel=0.0, y=y0 + depth / 2 + tt / 2 + tp, hull=False)
        p.glow[cls] = K["inlay"]
        names.append(cls)
    for k in range(1, n):  # ribs: one in every joint (the two open ends stay purple)
        a = 90 + arc * k
        p.plate(_sector(cz, r0 - rib_proud, r1 + rib_proud, a - rib_arc / 2 - 0.3, a + rib_arc / 2 + 0.3, 1), depth + 2 * rib_proud, col(K["rib"]), "Ring", bevel=0.0, y=y0, hull=False)
    # the arrowhead at 1 o'clock, pointing on round the loop
    hw, hl = R["head"]
    a = math.radians(90 + arc * n)
    mid_r = (r0 + r1) / 2
    px, pz = mid_r * math.sin(a), cz + mid_r * math.cos(a)
    er, et = (math.sin(a), math.cos(a)), (math.cos(a), -math.sin(a))
    tri = [(px + er[0] * hw / 2, pz + er[1] * hw / 2), (px + et[0] * hl, pz + et[1] * hl), (px - er[0] * hw / 2, pz - er[1] * hw / 2)]

    def taper(co):  # thinner toward the tip: a point from every side, not a block
        s = min(max(((co.x - px) * et[0] + (co.z - pz) * et[1]) / hl, 0.0), 1.0)
        return Vector((co.x, y0 + (co.y - y0) * (1.0 - R["head_taper"] * s), co.z))

    p.plate(tri, depth + 0.3, col(K["ring"]), "Ring", bevel=R["chamfer"], y=y0, fn=taper)
    inner = [(px + (x - px) * 0.62 + et[0] * 0.25, pz + (z - pz) * 0.62 + et[1] * 0.25) for x, z in tri]
    for side in (-1, 1):  # the arrowhead's inlay, front and back
        p.plate(inner, tt, col(K["inlay"]), "GlowMax", bevel=0.0, y=y0 + side * ((depth + 0.3) / 2 + tt / 2 + 0.02), fn=taper, hull=False)
    # (the open tail's round end is part of the first brick, above: a separate cap showed a seam, council round 6)
    # the star that stands on top once the loop is closed
    sr, st = R["star"]
    p.plate(_star(0.0, cz + r1 + sr * 0.85, sr), st, col(K["inlay"]), "GlowMax", bevel=0.0, y=y0, hull=False)
    p.glow["GlowMax"] = K["inlay"]
    p.sockets["Label"] = (0.0, y0, cz + r1 + 2 * sr + 1.6)
    p.sockets["Beam"] = (0.0, y0, cz + r1)
    p.boxes.append({"name": "Ring", "centre": (0, y0, cz), "size": (2 * r1, depth, 2 * r1)})
    return cz, names


def arrow(p, cz):
    """The gold up-arrow inside the loop: a thick cut-out arrow in a darker gold than the earned inlays, so the
    inlays stay the brightest thing and the loop stays the main shape."""
    r1, r0 = R["ring"]
    y0 = R["ring_y"]
    sw, sh, hw, hh, t, gap = R["arrow"]
    zb = cz - r0 + gap
    zs, zt = zb + sh, zb + sh + hh
    outline = [(-sw / 2, zb), (sw / 2, zb), (sw / 2, zs), (hw / 2, zs), (0.0, zt), (-hw / 2, zs), (-sw / 2, zs)]
    p.plate(outline, t, col(K["arrow"]), "Ring", bevel=0.18, y=y0)
    # it stands on a short stem on the ring's inner bottom
    p.box((0, y0, (cz - r0 + zb) / 2 + 0.05), (sw * 0.8, t * 0.8, gap + 0.3), col(K["arrow2"]), "Ring", bevel=0.05, hull=False)
    return zt


def button(p):
    """The button on its post in front of the ring: the thing the player presses."""
    pw, pd, ph = R["post"]
    y = R["post_y"]
    with p.at(move(0, y, 0) @ scale(U)):
        p.brick((-pw / 2, -pd / 2, 0), (pw, pd, ph), col(K["plinth"]), "Base", studs=False, decals="sides", hide={"-z"})
    top = ph * U
    r, h, tilt = R["button"]
    axis = Vector((0, -math.sin(math.radians(tilt)), math.cos(math.radians(tilt))))
    foot = Vector((0, y, top - 0.05))
    p.tube([foot, foot + axis * 0.5], [r * 1.25, r * 1.2], col(K["ring"]), "Ring", n=10)
    pts = [foot + axis * (0.45 + h * t) for t in (0.0, 0.45, 0.8, 1.0)]
    p.tube(pts, [r, r * 0.94, r * 0.62, 0.0], col(K["button"]), "GlowButton", n=10, hull=False)
    p.glow["GlowButton"] = K["button"]
    tip = foot + axis * (0.45 + h)
    p.sockets["Prompt"] = (tip.x, tip.y, tip.z)


def plaque(p):
    """The name plaque on two stakes in front of the base, on the Dig Tower's side: Studio writes the station's 3-8
    word label on its parchment face (sockets LabelPlate, LabelPlateSize), as on the stands' name boards (Max,
    2026-12-01)."""
    x, y, fw, fh, z0, frame, t, sr = R["plaque"]
    bw, bh = fw + 2 * frame, fh + 2 * frame
    zc = z0 + bh / 2
    for sx in (-1, 1):  # the stakes, behind the board's ends, a little higher than it
        qx, qy = x + sx * (bw / 2 - sr * 1.5), y + t / 2 + sr
        p.tube([(qx, qy, 0), (qx, qy, z0 + bh + 0.25)], [sr, sr * 0.85], col(K["stake"]), "Base", n=6)
    p.box((x, y, zc), (bw, t, bh), col(K["plinth"]), "Base", bevel=0.04)
    yface = y - t / 2 - 0.03
    p.box((x, yface, zc), (fw, 0.06, fh), col("parchment"), "Base", bevel=0.0, hull=False)
    p.sockets["LabelPlate"] = (x, yface - 0.03, zc)  # the face's middle, toward the ring path
    p.sockets["LabelPlateSize"] = (fw, 0.0, fh)


def build(p):
    top = base(p)
    cz, names = ring(p, top)
    arrow(p, cz)
    button(p)
    plaque(p)
    always = ["Base", "Ring", "GlowButton"]
    states = {"count0": always, "count3": always + names[:3], "count10": always + names + ["GlowMax"]}
    return {"states": states, "notes": "The game shows GlowStep01..NN for a player with NN rebirths and GlowMax at ten; Base, Ring and GlowButton are always shown."}
