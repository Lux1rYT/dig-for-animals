"""Dig for Animals: a rebirth landmark, "The Coilstone" (the second option: the judging panel ranked it third of
eight and picked the Go-Again Ring, landmark_ring.py; this one was built first, as a prototype).

A giant spiral fossil shell, dug up and stood on edge at a roped-off dig. Its outer coil has ten chambers, each
bigger than the last: the animal that built it sealed its old room and built a bigger one, again and again.
That is a rebirth: start again in an empty room, a bigger one, and keep what you built. The game shows one more
gold band per rebirth (ten Neon meshes GlowBand01 to GlowBand10, hidden until earned), and the purple heart in
the middle of the coil carries the prompt.

Front = -Y (the ring path), 1 unit = 1 stud, origin = middle of the slot on the ground. Numbers: kit_config.REBIRTH.
"""
import math

from mathutils import Vector

import kit_config as C
from brickkit import col, move, rot, scale

NAME = "RebirthCoilstone"
DEFAULT_STATE = "count10"
R = C.COILSTONE
K = R["colours"]
U = C.BRICK
BUDGET = {"Shell": ("medium", 2000, 4000), "Base": ("medium", 2000, 4000), "total": 6000}


CENTRE = [0.0, R["centre_y"], 0.0]  # the coil's middle; x and z are set by place() from the coil's own extent


def _spiral(a):
    """Point on the coil's centre line and the bar's radius there. a: degrees anticlockwise seen from the front."""
    cx, cy, cz = CENTRE
    r = R["mouth_radius"] * R["growth"] ** ((a - R["mouth_angle"]) / 360.0)
    rad = math.radians(a)
    return Vector((cx + r * math.cos(rad), cy, cz + r * math.sin(rad))), r * R["bar"]


def place(bed_top):
    """Puts the coil where it belongs, measured, not guessed: its outline centred on x = 0, its lowest point
    R["sink"] under the top of the dirt bed. Returns its extent (x0, x1, z0, z1)."""
    CENTRE[0] = CENTRE[2] = 0.0
    a1 = R["mouth_angle"]
    xs, zs = [], []
    for i in range(0, 361):
        q, rho = _spiral(a1 - i)
        xs += [q.x - rho, q.x + rho]
        zs += [q.z - rho, q.z + rho]
    CENTRE[0] = -(min(xs) + max(xs)) / 2
    CENTRE[2] = bed_top - R["sink"] - min(zs)
    return (min(xs) + CENTRE[0], max(xs) + CENTRE[0], min(zs) + CENTRE[2], max(zs) + CENTRE[2])


def _joints():
    """Angles of the eleven joints that bound the ten chambers, inner first."""
    end = R["mouth_angle"]
    return [end - (R["chambers"] - k) * R["chamber_arc"] for k in range(R["chambers"] + 1)]


def _piece(p, a_from, a_to, colour, pinch=0.0, steps=None, overlap=1.5, point=False):
    """One closed length of the coil's bar from a_from to a_to (degrees). pinch narrows its two ends, so a chamber
    bulges between its joints. The lengths overlap a little: the coil's turns and its chambers are separate shells
    that push into each other (one shell winding through itself would fail the gate)."""
    span = a_to - a_from
    steps = steps or max(2, int(math.ceil(span / (360.0 / R["stations_per_turn"]))))
    pts, radii = [], []
    for i in range(steps + 1):
        t = i / steps
        q, rho = _spiral(a_from - overlap + (span + 2 * overlap) * t)
        pts.append(q)
        radii.append(rho * (1.0 - pinch * (2 * abs(t - 0.5)) ** 2.5))
    if point:
        radii[0] = 0.0
    return p.tube(pts, radii, colour, "Shell", n=R["sides"], squash=(R["flat"], 1.0))


def shell(p):
    """The coil: a round bar along a flat spiral. Its last one and a quarter turns are ten chambers, each a shell
    of its own that bulges between two joints; a rib marks every joint."""
    a1 = R["mouth_angle"]
    a0 = a1 - R["turns"] * 360.0
    joints = _joints()
    a = a0
    first = True
    while a < joints[0] - 1e-6:  # the inner coil, in lengths of less than a full turn
        b = min(a + 240.0, joints[0])
        _piece(p, a, b, col(K["shell"]), point=first)
        a, first = b, False
    for k in range(R["chambers"]):
        _piece(p, joints[k], joints[k + 1], col(K["shell"]), pinch=R["joint_pinch"], steps=4)
    for j in joints[:-1]:  # ribs
        q0, rho = _spiral(j - R["rib_arc"] / 2)
        q1, _ = _spiral(j + R["rib_arc"] / 2)
        p.tube([q0, q1], [rho * R["rib_size"], rho * R["rib_size"]], col(K["shell_joint"]), "Shell", n=R["sides"], squash=(R["flat"], 1.0), hull=False)
    # the mouth: a dark bowl in the bar's end and a gold lip round it
    q, rho = _spiral(a1)
    tangent = (_spiral(a1)[0] - _spiral(a1 - 2)[0]).normalized()
    p.tube([q - tangent * 0.3, q + tangent * 0.5], [rho * 0.84, rho * 0.80], col(K["mouth"]), "Shell", n=R["sides"], squash=(R["flat"], 1.0), hull=False)
    p.tube([q - tangent * 0.45, q + tangent * 0.38], [rho * 1.1, rho * 1.14], col(K["lip"]), "Shell", n=R["sides"], squash=(R["flat"], 1.0))
    p.sockets["Beam"] = (q.x, q.y, q.z + rho)
    p.sockets["Label"] = (0.0, CENTRE[1], q.z + rho + 2.5)
    return q, rho


def bands(p):
    """Ten sleeves round the outer coil, one per chamber, each its own Neon mesh: the game shows band k from the
    player's k-th rebirth on."""
    joints = _joints()
    names = []
    for k in range(R["chambers"]):
        mid = (joints[k] + joints[k + 1]) / 2
        half = R["band_arc"] / 2
        pts, radii = [], []
        for a in (mid - half, mid, mid + half):
            q, rho = _spiral(a)
            pts.append(q)
            radii.append(rho + R["band_proud"])
        cls = f"GlowBand{k + 1:02d}"
        p.tube(pts, radii, col(K["band"]), cls, n=R["sides"], squash=(R["flat"], 1.0), hull=False)
        p.glow[cls] = K["band"]
        names.append(cls)
    return names


def heart(p):
    """The crystal in the middle of the coil, pointing at the player, and its twin pointing back."""
    cx, cy, cz = CENTRE
    r, length = R["heart"]
    for s in (-1, 1):
        p.crystal((cx, cy + s * 0.2, cz), (cx, cy + s * length, cz), r, [col(K["heart"])], cls="GlowHeart", sides=6, shoulder=0.45, base_r=0.9, hull=False)
    p.glow["GlowHeart"] = K["heart"]
    p.ring((cx, cy - 0.55, cz), r * 1.18, 0.24, col(K["lip"]), "Shell", axis="Y", n=5, m=10, hull=False)
    p.ring((cx, cy + 0.55, cz), r * 1.18, 0.24, col(K["lip"]), "Shell", axis="Y", n=5, m=10, hull=False)
    p.sockets["Prompt"] = (cx, cy - length, cz)


def base(p):
    """The dig: a stepped dais of stud bricks, a dirt bed that holds the shell, two chocks, a rope fence that is
    open at the front, and the round pad the player stands on."""
    y0 = R["dais_y"]
    z = 0.0
    with p.at(move(0, y0, 0) @ scale(U)):
        for step, (w, d, h) in enumerate(R["dais"]):
            for i in (-1, 0):
                for j in (-1, 0):
                    tone = K["dais"] if (i + j + step) % 2 == 0 else K["dais2"]
                    p.brick((i * w, j * d, z), (w, d, h), col(tone), "Base", studs=True, decals="sides", hide={"-z"})
            z += h
    top = z * U
    bw, bd, bh = R["bed"]
    extent = place(top + bh * 0.82)
    p.mound((0, y0, top - 0.15), (bw, bd, bh), col(K["bed"]), "Base", n=12, seed=21, lump=0.08)
    p.mound((bw * 0.3, y0 - bd * 0.33, top - 0.1), (bw * 0.42, bd * 0.5, bh * 0.62), col(K["bed2"]), "Base", n=8, seed=22, hull=False)
    cx = CENTRE[0]
    for sx, edge in ((-1, extent[0]), (1, extent[1])):  # chocks: two rocks under the coil's curve
        p.mound((edge * 0.72, y0, top - 0.1), (2.6, 2.6, 3.0), col(K["chock"]), "Base", n=7, seed=23 + sx, lump=0.12)
    # the fence: four stakes, a rope along the left, the back and the right
    sr, sh = R["stake"]
    stakes = [Vector((x, y, 0)) for x, y in R["stakes"]]
    for q in stakes:
        p.tube([(q.x, q.y, 0), (q.x, q.y, sh)], [sr, sr * 0.8], col(K["stake"]), "Base", n=6)
    order = (0, 2, 3, 1)  # front left, back left, back right, front right
    for a, b in zip(order, order[1:]):
        A, B = stakes[a], stakes[b]
        sag = [(A.lerp(B, t).x, A.lerp(B, t).y, R["rope_z"] - 0.5 * math.sin(math.pi * t)) for t in (0.0, 0.25, 0.5, 0.75, 1.0)]
        p.tube(sag, 0.11, col(K["rope"]), "Base", n=4, hull=False)
    for k in (0, 1):  # a pennant on each front stake
        q = stakes[k]
        side = 1 if q.x < 0 else -1
        p.plate([(0, sh - 0.2), (side * 1.3, sh - 0.65), (0, sh - 1.1)], 0.12, col(K["flag"]), "Base", bevel=0.0, mat=move(q.x, q.y, 0), hull=False)
    # the standing pad, with a purple ring in its rim
    pr, ph, py = R["pad"]
    p.lathe([(pr, 0.0), (pr, ph * 0.7), (pr - 0.15, ph), (0.0, ph)], col(K["pad"]), "Base", n=12, centre=(cx, py))
    p.ring((cx, py, ph * 0.72), pr - 0.05, 0.11, col(K["pad_ring"]), "GlowHeart", axis="Z", n=4, m=12, hull=False)
    p.sockets["Stand"] = (cx, py, ph)
    p.sockets["CoilExtent"] = (extent[0], extent[1], extent[3])
    p.boxes.append({"name": "Dais", "centre": (0, y0, top / 2), "size": (R["dais"][0][0] * 2 * U, R["dais"][0][1] * 2 * U, top)})
    return top, extent


def build(p):
    top, extent = base(p)
    q, rho = shell(p)
    names = bands(p)
    heart(p)
    thick = R["mouth_radius"] * R["bar"] * 2 * R["flat"]
    p.boxes.append({"name": "Shell", "centre": ((extent[0] + extent[1]) / 2, CENTRE[1], (extent[2] + extent[3]) / 2),
                    "size": (extent[1] - extent[0], thick, extent[3] - extent[2])})
    always = ["Base", "Shell", "GlowHeart"]
    states = {"count0": always, "count5": always + names[:5], "count10": always + names}
    return {"states": states, "notes": "The game shows GlowBand01..NN for a player with NN rebirths; everything else is always shown."}
