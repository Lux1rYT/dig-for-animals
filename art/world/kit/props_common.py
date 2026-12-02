"""Dig for Animals: props both stands use (concept sheets 13 and 14).

Every prop is built in BRICK studs, the unit of the sheets (kit_config.BRICK Roblox studs each), at the origin:
base on z = 0, front toward -Y, upright. A stand places it with `with p.at(placement(...)):`.
Rules of the style: chunky rounded forms, no studs on props, colours by name from kit_config.PALETTE, one outline
per form (small parts get hull=False and the prop gets one hull_box or hull_tube), few triangles.
PROPS at the bottom lists the props for preview_props.py.
"""
import math
import random

from mathutils import Vector

import kit_config as C
from brickkit import K, col, move, rot

THIN = C.OUTLINE["width_small"]


def crate_x(p, cls="Props", w=3.5, d=3.5, h=3.25):
    """A closed crate with a frame and crossed braces on every side."""
    t, proud = 0.42, 0.14
    p.box((0, 0, (h - 0.1) / 2), (w - 2 * proud, d - 2 * proud, h - 0.1), col("crate2"), cls, bevel=0.0, hull=False)
    for z in (t / 2, h - t / 2):  # the frame's rails: one board ring at the foot and one at the top
        p.box((0, 0, z), (w, d, t), col("crate"), cls, bevel=0.0, hull=False)
    for sx in (-1, 1):  # and a post at each corner
        for sy in (-1, 1):
            p.box((sx * (w - t) / 2, sy * (d - t) / 2, h / 2), (t, t, h - 2 * t), col("crate"), cls, bevel=0.0, hull=False)
    for turn in range(4):
        length, dist = (w, d / 2) if turn % 2 == 0 else (d, w / 2)
        with p.at(rot("Z", 90 * turn)):
            diag = math.hypot(length - 2 * t, h - 2 * t)
            ang = math.degrees(math.atan2(h - 2 * t, length - 2 * t))
            for s in (-1, 1):  # the light brace of each cross a nudge thicker on both sides (prouder, and into the crate behind): where they cross, no two faces share a plane
                out = C.COPLANAR["nudge"] if s > 0 else 0.0
                p.box((0, -dist + proud / 2 + 0.02, h / 2), (diag, proud * 0.7 + 2 * out, t * 0.7), col("crate_dark" if s < 0 else "crate"), cls, bevel=0.0,
                      mat=rot("Y", s * ang), hull=False)
    n = 3
    for k in range(n):
        p.box(((k - (n - 1) / 2) * w / n, 0, h + 0.02), (w / n - 0.06, d - 0.06, 0.12), col("crate" if k % 2 else "plank"), cls, bevel=0.0, hull=False)
    p.hull_box((0, 0, h / 2), (w, d, h))
    return h + 0.08


def crate_slat(p, cls="Props", w=4.7, d=3.2, h=2.6, planks=4):
    """An open crate of planks with gaps. Returns the height its load stands on."""
    proud, post = 0.13, 0.42
    fill = h - 0.45
    p.box((0, 0, fill / 2), (w - 2 * proud, d - 2 * proud, fill), col("crate_dark"), cls, bevel=0.0, hull=False)
    gap = 0.12
    ph = (h - gap * (planks - 1)) / planks
    for k in range(planks):
        z = ph / 2 + k * (ph + gap)
        tone = col("crate" if k % 2 == 0 else "crate2")
        if z + ph / 2 <= fill:  # below the load a whole ring of planks is one block
            p.box((0, 0, z), (w - 0.1, d - 0.1, ph), tone, cls, bevel=0.0, hull=False)
        else:  # the top ring is open: four planks, the side ones between the front and back ones (their ends in the posts)
            for turn in range(4):
                length, dist = (w, d / 2) if turn % 2 == 0 else (d - 2 * proud, w / 2)
                with p.at(rot("Z", 90 * turn)):
                    p.box((0, -dist + proud / 2 + 0.05, z), (length - 0.1, proud, ph), tone, cls, bevel=0.0, hull=False)
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.box((sx * (w - post) / 2, sy * (d - post) / 2, h / 2 + 0.03), (post, post, h + 0.06), col("plank2"), cls, bevel=0.0, hull=False)
    p.hull_box((0, 0, h / 2), (w, d, h))
    return fill


def bone(p, cls="Props", length=1.5, r=0.14):
    """A bone lying along X: a shaft with a knob at each end."""
    k = r * 1.8
    xs = (-length / 2, -length / 2 + 0.12, -length / 2 + 0.3, -length / 2 + 0.52, length / 2 - 0.52, length / 2 - 0.3, length / 2 - 0.12, length / 2)
    rs = (0.0, k * 0.8, k, r, r, k, k * 0.8, 0.0)
    p.tube([(x, 0, k) for x in xs], list(rs), col("bone"), cls, n=6, squash=(1.3, 1.0), hull_w=THIN)


def dirt_pile(p, cls="Props", w=5.0, d=3.2, h=1.75, seed=1, pebbles=3, colour="dirt_light"):
    """A heap of sand with a smaller heap beside it and pale pebbles."""
    rng = random.Random(seed)
    p.mound((0, 0, 0), (w, d, h), col(colour), cls, n=10, seed=seed, lump=0.09)
    p.mound((w * 0.3, -d * 0.12, 0), (w * 0.55, d * 0.6, h * 0.6), col("dirt"), cls, n=7, seed=seed + 1, hull=False)
    for k in range(pebbles):
        a = rng.uniform(0, 2 * math.pi)
        rr = rng.uniform(0.35, 0.7)
        x, y = math.cos(a) * rr * w / 2, math.sin(a) * rr * d / 2
        z = h * (1 - rr) * 0.75
        s = rng.uniform(0.28, 0.42)
        p.mound((x, y, z), (s, s, s * 0.7), col("bone2"), cls, n=5, seed=seed + 10 + k, hull=False, profile=((0.0, 1.0), (0.6, 0.72)))


def grass(p, cls="Props", blades=5, h=1.7, seed=2):
    """A tuft of blocky blades."""
    rng = random.Random(seed)
    for k in range(blades):
        a = 360 * k / blades + rng.uniform(-25, 25)
        hk = h * rng.uniform(0.6, 1.0)
        wk = rng.uniform(0.13, 0.17)
        with p.at(rot("Z", a) @ move(0.22, 0, 0) @ rot("Y", rng.uniform(8, 22))):
            p.plate([(-wk, 0), (wk, 0), (wk, hk * 0.7), (0, hk), (-wk, hk * 0.7)], 0.13, col("grass" if k % 2 else "grass2"), cls, bevel=0.0, hull=False)


def vine(p, cls="Props", cx=0.0, cy=0.0, w=2.0, z0=0.0, z1=9.0, turns=1.4, leaves=8, seed=3, start=200.0):
    """A vine winding up a square post: (cx, cy) the post's middle, w its width."""
    rng = random.Random(seed)
    a = w / 2 + 0.17
    steps = max(6, int(turns * 10))

    def at(t):
        ang = math.radians(start) + turns * 2 * math.pi * t
        c, s = math.cos(ang), math.sin(ang)
        return Vector((cx + a * math.copysign(abs(c) ** 0.5, c), cy + a * math.copysign(abs(s) ** 0.5, s), z0 + (z1 - z0) * t))

    pts = [at(k / steps) for k in range(steps + 1)]
    radii = [0.27 - 0.12 * k / steps for k in range(steps)] + [0.0]
    p.tube(pts, radii, col("vine"), cls, n=5, hull_w=THIN)
    for k in range(leaves):
        t = (k + 0.6) / leaves
        q = at(t)
        out = Vector((q.x - cx, q.y - cy, 0)).normalized()
        side = Vector((-out.y, out.x, 0)) * (1 if k % 2 else -1)
        along = (side * 0.8 + out * 0.25 + Vector((0, 0, rng.uniform(0.15, 0.6)))).normalized()
        p.leaf(q + out * 0.16, along, (out + Vector((0, 0, 0.35))).normalized(), rng.uniform(1.4, 1.85), rng.uniform(0.72, 0.9), col("leaf" if k % 3 else "leaf2"), cls, thick=0.16)


def lantern(p, cls="Props", glow="GlowYellow", hang=0.0):
    """A square lantern: dark frame, glowing glass, a ring on top. hang > 0 adds a strap that long above it."""
    w, h = 1.3, 1.7
    p.box((0, 0, 0.14), (w, w, 0.28), col("lantern"), cls, bevel=0.06, hull=False)
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.box((sx * (w / 2 - 0.1), sy * (w / 2 - 0.1), 0.28 + h / 2), (0.17, 0.17, h), col("lantern"), cls, bevel=0.0, hull=False)
    p.box((0, 0, 0.28 + h / 2), (w - 0.3, w - 0.3, h - 0.04), col("glow_yellow"), glow, bevel=0.0, hull=False)
    z = 0.28 + h
    p.box((0, 0, z + 0.07), (w + 0.16, w + 0.16, 0.14), col("lantern"), cls, bevel=0.04, hull=False)
    p.tube([(0, 0, z + 0.14), (0, 0, z + 0.62)], [0.62, 0.2], col("lantern"), cls, n=4)
    p.ring((0, 0, z + 0.86), 0.26, 0.07, col("lantern"), cls, axis="Y", n=4, m=6, hull=False)
    p.hull_box((0, 0, (z + 0.14) / 2), (w + 0.16, w + 0.16, z + 0.14))  # the body; the roof cone has its own outline
    if hang > 0:
        p.box((0, 0, z + 1.1 + hang / 2), (0.34, 0.1, hang), col("crate_dark"), cls, bevel=0.0, hull=False)
    p.glow[glow] = C.PALETTE["glow_yellow"]
    return z + 1.1


def pickaxe(p, cls="Props", length=5.4):
    """A pickaxe standing on the foot of its handle, head across X."""
    # the handle ends a nudge inside the iron collar's top, not in it
    p.tube([(0, 0, 0), (0, 0, length - C.COPLANAR["nudge"])], [0.15, 0.19], col("handle"), cls, n=6, hull_w=THIN)
    zt = length - 0.3
    pts = [(a * 1.95, 0, zt - 0.6 * a * a) for a in (-1.0, -0.72, -0.4, 0.0, 0.4, 0.72, 1.0)]
    p.tube(pts, [0.0, 0.17, 0.25, 0.3, 0.25, 0.17, 0.0], col("steel"), cls, n=6, squash=(0.72, 1.0), hull_w=THIN)
    p.box((0, 0, zt), (0.62, 0.56, 0.6), col("iron"), cls, bevel=0.07, hull=False)
    return length


def shovel(p, cls="Props", length=7.4, grip="handle_red"):
    """A shovel standing on the tip of its blade, the blade's face toward -Y."""
    blade = [(0, 0.0), (0.55, 0.35), (0.8, 1.1), (0.8, 2.15), (0.5, 2.4), (-0.5, 2.4), (-0.8, 2.15), (-0.8, 1.1), (-0.55, 0.35)]
    p.plate(blade, 0.16, col("steel"), cls, bevel=0.04, fn=K.dish(0.2), hull_w=THIN)
    p.tube([(0, 0.02, 2.15), (0, 0.02, 2.95)], [0.25, 0.17], col("iron"), cls, n=6, hull=False)
    p.tube([(0, 0.02, 2.85), (0, 0.02, length - 0.8)], 0.15, col("handle"), cls, n=6, hull_w=THIN)
    p.ring((0, 0.02, length - 0.45), 0.4, 0.11, col(grip), cls, axis="Y", n=4, m=8, sx=1.15, hull_w=THIN)
    return length


PROPS = {
    "crate_x": (crate_x, {}),
    "crate_slat": (crate_slat, {}),
    "bone": (bone, {}),
    "dirt_pile": (dirt_pile, {}),
    "grass": (grass, {}),
    "vine": (vine, {"z1": 8.0}),
    "lantern": (lantern, {}),
    "pickaxe": (pickaxe, {}),
    "shovel": (shovel, {}),
}
