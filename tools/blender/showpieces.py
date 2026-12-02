"""Dig for Animals: the five showpiece animals (Legendary, Mythic, Secret), authored straight for voxels.

Original designs in the look Max picked on 2026-11-25: big voxel sculptures with layered silhouettes, flat colours
and glowing voxels. Each recipe is a list of parts for lihfolk_creature.Field (written for x >= 0 and mirrored; the
animal faces -Y; +Z is up; the ground is z = 0; 1 unit = 1 stud at in-game size) plus a palette.

Colour rules live on the parts (voxelize.py reads them; the nearest part colours each surface voxel):
  col      palette key of the part
  glow     True: every voxel of the part glows
  ends     (key, from, glow): cones and fins switch to `key` past fraction `from` of their length
  grad     (key, steps): cones and fins blend from col to `key` along their length, in flat steps
  band     (key, period, duty, zmin): stripes across Y, only above zmin
  under    (key, z): everything below z takes `key` (bellies)
  veins    (key, scale, width, glow): thin wandering lines (magma cracks)
Envelope for the burrow hall: at most 11 studs wide and 11 tall; length is free (it stands out of the cliff face).
"""
import math
from critter_parts import E, C, F, L

_count = [0]


def _n(base):
    _count[0] += 1
    return f"{base}{_count[0]}"


def chain(base, pts, radii, col, k=0.14, **kw):
    return [C(_n(base), pts[i], pts[i + 1], (radii[i], radii[i + 1]), k, col=col, **kw) for i in range(len(pts) - 1)]


def lerp(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def along(pts, n):
    """n points spread evenly (by segment) along a polyline."""
    out = []
    segs = len(pts) - 1
    for i in range(n):
        f = i / max(n - 1, 1) * segs
        s = min(int(f), segs - 1)
        out.append(lerp(pts[s], pts[s + 1], f - s))
    return out


def spines(base, pts, length, r, col, lean=(0, 0.3, 1.0), shrink=0.5, **kw):
    """A row of spikes standing on the given points; the last ones are `shrink` times as long."""
    out = []
    ln = math.sqrt(sum(a * a for a in lean))
    d = tuple(a / ln for a in lean)
    for i, p in enumerate(pts):
        s = length * (1 - (1 - shrink) * i / max(len(pts) - 1, 1))
        a = tuple(p[j] - 0.12 * d[j] for j in range(3))
        b = tuple(p[j] + s * d[j] for j in range(3))
        out.append(C(_n(base), a, b, (r * (0.6 + 0.4 * s / length), r * 0.18), 0.03, col=col, **kw))
    return out


def teeth(base, x, y0, y1, z, down, n, col="tooth", size=0.3, r=0.1):
    out = []
    for i in range(n):
        y = y0 + (y1 - y0) * i / max(n - 1, 1)
        out.append(C(_n(base), (x, y, z), (x, y, z - size if down else z + size), (r, r * 0.3), 0.02, col=col))
    return out


def claws(base, foot, spread, reach, col="claw", r=0.15, n=3):
    out = []
    x, y, z = foot
    for i in range(n):
        dx = (i - (n - 1) / 2) * spread
        out.append(C(_n(base), (x + dx, y, z + 0.05), (x + dx * 1.25, y - reach, z - 0.12), (r, r * 0.25), 0.03, col=col))
    return out


# =============================================================================== Core Dragon (Secret)
def core_dragon():
    P = []
    # Wings first: raised and spread in the plane across the body, so they frame the head from the front.
    W = (4.3, 0.55, 8.2)  # wrist
    tips = [(4.7, 0.5, 10.7), (5.45, 0.6, 8.6), (5.0, 0.7, 6.3), (3.6, 0.8, 4.9), (1.6, 0.9, 3.9)]
    for i in range(len(tips) - 1):
        mid = lerp(tips[i], tips[i + 1], 0.5)
        span = math.dist(tips[i], tips[i + 1])
        P.append(F(_n("membrane"), W, lerp(W, mid, 0.78), (0.35, span * 0.5), t=(0.13, 0.1), normal=(0, 1, 0), k=0.05, tag=None,
                   col="wing", grad=("wing_edge", 3)))
    P.append(F(_n("membrane"), (2.5, 0.5, 6.6), (2.0, 0.85, 4.7), (0.9, 1.0), t=(0.13, 0.1), normal=(0, 1, 0), k=0.05, tag=None, col="wing"))
    P += chain("wingarm", [(1.0, -0.2, 4.2), (2.5, 0.4, 6.8), W], [0.5, 0.36, 0.28], "body2", k=0.08)
    for tp in tips[:4]:
        P.append(C(_n("finger"), W, tp, (0.2, 0.07), 0.04, col="body2", ends=("hot", 0.86, True)))
    P.append(C(_n("thumb"), W, (4.0, 0.1, 9.0), (0.18, 0.04), 0.03, col="horn", ends=("hot", 0.6, True)))
    # Body
    P.append(L("torso", [[-1.6, 1.25, 1.35, 3.1], [0.3, 1.5, 1.45, 2.9], [2.0, 1.3, 1.2, 2.6], [3.2, 0.85, 0.85, 2.4]], caps=(0.5, 0.5),
               col="body", veins=("magma", 1.3, 0.17, True)))
    neck = [(0, -1.9, 3.7), (0, -2.9, 5.0), (0, -3.25, 6.3), (0, -3.6, 7.2)]
    P += chain("neck", neck, [1.05, 0.88, 0.74, 0.68], "body", veins=("magma", 1.3, 0.17, True))
    P.append(E("head", (0, -4.1, 7.65), (0.82, 1.1, 0.74), 0.14, col="body"))
    P.append(C("snout", (0, -4.6, 7.6), (0, -6.0, 7.3), (0.6, 0.42), 0.12, col="body"))
    P.append(E("nose", (0.22, -6.2, 7.5), (0.16, 0.2, 0.14), 0.04, col="body2"))
    P.append(C("jaw", (0, -4.3, 7.0), (0, -5.75, 6.5), (0.42, 0.27), 0.1, col="body2"))
    P.append(E("maw", (0, -5.0, 6.98), (0.3, 0.7, 0.2), 0.02, col="hot", glow=True))
    P += teeth("fang", 0.34, -5.0, -6.05, 7.12, True, 5)
    P += teeth("fang", 0.24, -4.9, -5.6, 6.75, False, 4, size=0.26)
    P.append(E("brow", (0.42, -4.55, 8.1), (0.3, 0.5, 0.17), 0.05, col="body2"))
    P.append(E("eye", (0.6, -4.72, 7.88), (0.15, 0.2, 0.13), 0.02, col="eye", glow=True))
    P += chain("horn", [(0.42, -3.7, 8.2), (0.72, -2.7, 9.3), (0.95, -1.6, 10.0)], [0.28, 0.2, 0.05], "horn", k=0.05, ends=("hot", 0.72, True))
    P.append(C("sidehorn", (0.7, -3.9, 7.8), (1.6, -3.1, 8.3), (0.2, 0.05), 0.05, col="horn", ends=("hot", 0.65, True)))
    P.append(C("cheek", (0.62, -3.75, 7.15), (1.35, -3.1, 6.9), (0.17, 0.04), 0.05, col="horn"))
    P.append(C("chin", (0, -4.7, 6.75), (0, -4.3, 6.1), (0.15, 0.04), 0.04, col="horn"))
    # Glowing chest and belly plates
    for i, p in enumerate(along([(0, -2.15, 3.2), (0, -3.0, 4.7), (0, -3.5, 6.1)], 5)):
        P.append(E(_n("plate"), (0, p[1] - 0.55, p[2] - 0.1), (0.62 - i * 0.05, 0.3, 0.34), 0.04, col="magma", glow=True))
    for i in range(6):
        P.append(E(_n("plate"), (0, -1.5 + i * 0.75, 1.52 + 0.05 * i), (0.92 - 0.06 * i, 0.34, 0.26), 0.04, col="magma", glow=True))
    # Legs
    P += chain("foreleg", [(1.25, -1.3, 2.8), (1.8, -1.9, 1.4), (1.7, -2.2, 0.5)], [0.66, 0.48, 0.38], "body")
    P.append(E("forefoot", (1.7, -2.55, 0.33), (0.52, 0.74, 0.33), 0.08, col="body2"))
    P += claws("claw", (1.7, -3.1, 0.3), 0.32, 0.5)
    P.append(E("thigh", (1.4, 2.1, 2.2), (0.88, 1.15, 1.3), 0.14, col="body"))
    P.append(C("shin", (1.65, 2.3, 1.5), (1.8, 1.7, 0.5), (0.52, 0.42), 0.1, col="body"))
    P.append(E("hindfoot", (1.8, 1.25, 0.33), (0.55, 0.82, 0.33), 0.08, col="body2"))
    P += claws("claw", (1.8, 0.62, 0.3), 0.33, 0.5)
    P.append(E("shoulder", (1.3, -0.9, 3.9), (0.62, 0.85, 0.55), 0.08, col="body2"))
    # Tail, curling up at the end
    tail = [(0, 3.2, 2.4), (0, 4.5, 1.6), (0, 5.6, 1.2), (0, 6.5, 1.5), (0, 7.0, 2.3)]
    P += chain("tail", tail, [0.8, 0.62, 0.45, 0.3, 0.18], "body", veins=("magma", 1.3, 0.17, True))
    P.append(F("tailblade", (0, 6.9, 2.2), (0, 7.5, 3.5), (0.3, 0.6), t=(0.14, 0.1), normal=(1, 0, 0), k=0.04, tag=None, col="magma", glow=True))
    # Spines from the crown to the tail
    P += spines("spine", along(neck, 6), 0.75, 0.2, "horn", lean=(0, 0.75, 0.65), shrink=0.9, ends=("hot", 0.55, True))
    P += spines("spine", [(0, y, 4.3 - 0.12 * (y + 1.4)) for y in (-1.3, -0.5, 0.3, 1.1, 1.9, 2.7)], 1.0, 0.24, "horn", lean=(0, 0.3, 1), shrink=0.7,
                ends=("hot", 0.55, True))
    P += spines("spine", [(p[0], p[1], p[2] + 0.5 - 0.07 * i) for i, p in enumerate(along(tail, 6))], 0.6, 0.17, "horn", lean=(0, 0.2, 1), shrink=0.5,
                ends=("hot", 0.55, True))
    pal = {"body": "#3B2A42", "body2": "#574260", "horn": "#6E5266", "magma": "#FF7A1C", "hot": "#FFD23C", "wing": "#7E1B26",
           "wing_edge": "#D8421E", "tooth": "#F2E8D0", "claw": "#E9DDC2", "eye": "#FFE46B"}
    return {"name": "CoreDragon", "parts": P, "palette": pal}


# =============================================================================== Phoenix (Mythic)
def phoenix():
    P = []
    S = (1.0, 0.15, 5.3)
    bone = [S, (2.5, 0.3, 6.6), (4.0, 0.4, 7.5)]
    # Flight feathers: a fan that turns from straight up at the wing tip to down and out at the body.
    n = 9
    for i in range(n):
        f = i / (n - 1)
        base = along(bone, n)[n - 1 - i]
        ang = math.radians(78 - f * 150)  # from the horizontal, in the wing plane
        ln = 3.1 - 1.2 * f
        tip = (base[0] + math.cos(ang) * ln * 0.55, base[1] + 0.12, base[2] + math.sin(ang) * ln)
        P.append(F(_n("flight"), base, tip, (0.36, 0.27), t=(0.13, 0.1), normal=(0, 1, 0), k=0.03, tag=None, col="wing",
                   grad=("flame", 3), ends=("hot", 0.8, True)))
    for i, base in enumerate(along(bone, 6)):  # coverts: a shorter golden layer in front
        tip = (base[0] + 0.25, base[1] - 0.15, base[2] + 1.1 - 0.12 * i)
        P.append(F(_n("covert"), (base[0], base[1] - 0.14, base[2] - 0.1), tip, (0.34, 0.26), t=(0.13, 0.1), normal=(0, 1, 0), k=0.03, tag=None, col="gold"))
    P += chain("wingbone", bone, [0.5, 0.4, 0.3], "body", k=0.08)
    # Tail: long plumes sweeping down and back, each ending in a glowing eye spot.
    for x, y, z, r in ((0.0, 4.6, 0.7, 0.5), (1.0, 4.2, 1.0, 0.45), (1.9, 3.4, 1.5, 0.4), (2.6, 2.4, 2.2, 0.34)):
        P.append(F(_n("plume"), (min(x, 0.5) * 0.5, 0.9, 3.1), (x, y, z), (0.3, r), t=(0.14, 0.11), normal=(0, 0.45, 1), bend=0.25, k=0.04, tag=None,
                   col="wing", grad=("flame", 3), ends=("hot", 0.82, True)))
    # Body
    P.append(E("body", (0, 0.1, 4.2), (1.3, 1.35, 1.8), 0.14, col="body", under=("gold", 3.3)))
    P.append(E("chest", (0, -0.75, 4.0), (1.02, 0.8, 1.25), 0.14, col="gold"))
    P.append(C("neck", (0, -0.35, 5.6), (0, -0.75, 6.9), (0.78, 0.62), 0.14, col="body"))
    P.append(E("head", (0, -0.95, 7.4), (0.74, 0.82, 0.72), 0.12, col="body"))
    P.append(E("cheek", (0.5, -1.25, 7.15), (0.3, 0.34, 0.3), 0.08, col="gold"))
    P.append(C("beak", (0, -1.55, 7.3), (0, -2.4, 7.0), (0.3, 0.07), 0.05, col="beak"))
    P.append(C("beakhook", (0, -2.3, 7.05), (0, -2.42, 6.75), (0.1, 0.03), 0.03, col="beak"))
    P.append(E("eye", (0.52, -1.5, 7.55), (0.14, 0.15, 0.19), 0.02, col="eye", glow=True))
    P.append(E("eyeline", (0.6, -1.25, 7.78), (0.14, 0.4, 0.09), 0.03, col="wing"))
    # Crest: a spray of flame feathers
    P.append(F("crest", (0, -0.7, 8.0), (0, 0.5, 10.3), (0.24, 0.34), t=(0.14, 0.1), normal=(1, 0, 0), k=0.04, tag=None, col="flame", ends=("hot", 0.6, True)))
    P.append(F("crestside", (0.3, -0.6, 7.95), (1.05, 0.55, 9.6), (0.2, 0.28), t=(0.13, 0.1), normal=(1, 0, -0.5), k=0.04, tag=None, col="flame",
               ends=("hot", 0.6, True)))
    P.append(F("crestlow", (0.45, -0.4, 7.8), (1.65, 0.7, 8.6), (0.18, 0.24), t=(0.13, 0.1), normal=(0.5, 0, -1), k=0.04, tag=None, col="wing",
               ends=("hot", 0.65, True)))
    # Legs and feet
    P.append(E("thigh", (0.62, 0.0, 2.9), (0.5, 0.6, 0.8), 0.1, col="gold"))
    P.append(C("leg", (0.62, -0.1, 2.4), (0.68, -0.45, 0.55), (0.25, 0.17), 0.06, col="leg"))
    P.append(E("foot", (0.68, -0.6, 0.3), (0.3, 0.42, 0.28), 0.05, col="leg"))
    P += claws("talon", (0.68, -0.95, 0.3), 0.3, 0.75, col="beak", r=0.14)
    P.append(C("backtalon", (0.68, -0.3, 0.3), (0.68, 0.45, 0.14), (0.14, 0.04), 0.03, col="beak"))
    pal = {"body": "#F0541E", "gold": "#FFC23A", "wing": "#D22E1C", "flame": "#FF8A1E", "hot": "#FFE66B", "beak": "#3B2A30",
           "leg": "#7A4A32", "eye": "#FFFFFF"}
    return {"name": "Phoenix", "parts": P, "palette": pal}


# =============================================================================== T-Rex (Legendary)
def trex():
    P = []
    stripe = ("stripe", 1.25, 0.42, 4.3)
    P.append(L("torso", [[-1.5, 1.2, 1.5, 4.6], [0.3, 1.5, 1.72, 4.4], [2.2, 1.25, 1.42, 4.1], [3.6, 0.85, 0.95, 3.9]], caps=(0.5, 0.5),
               col="body", band=stripe, under=("belly", 3.75)))
    P.append(C("neck", (0, -1.8, 5.2), (0, -2.95, 6.25), (1.08, 0.98), 0.16, col="body", band=("stripe", 1.25, 0.42, 5.9), under=("belly", 5.0)))
    P.append(E("head", (0, -3.6, 6.65), (1.06, 1.36, 1.0), 0.14, col="body"))
    P.append(C("snout", (0, -4.2, 6.7), (0, -5.75, 6.45), (0.82, 0.64), 0.12, col="body"))
    P.append(E("nostril", (0.4, -6.1, 6.85), (0.2, 0.26, 0.18), 0.04, col="dark"))
    P.append(E("brow", (0.62, -3.95, 7.42), (0.32, 0.6, 0.24), 0.05, col="dark"))
    P.append(E("eye", (0.86, -4.1, 7.0), (0.13, 0.22, 0.17), 0.02, col="eye", glow=True))
    P.append(C("jaw", (0, -3.6, 5.8), (0, -5.4, 5.3), (0.66, 0.44), 0.1, col="body", under=("belly", 5.35)))
    P.append(E("maw", (0, -4.5, 5.92), (0.5, 0.95, 0.22), 0.02, col="mouth"))
    P += teeth("tooth", 0.56, -4.3, -5.9, 6.12, True, 7, size=0.36, r=0.11)
    P += teeth("tooth", 0.44, -4.2, -5.3, 5.62, False, 5, size=0.3, r=0.1)
    # Small arms
    P += chain("arm", [(1.0, -1.6, 4.0), (1.15, -2.2, 3.4), (1.05, -2.75, 3.55)], [0.27, 0.2, 0.15], "body", k=0.06)
    P += claws("handclaw", (1.05, -2.85, 3.55), 0.2, 0.3, n=2, r=0.09)
    # Big legs
    P.append(E("thigh", (1.28, 1.2, 3.35), (0.78, 1.22, 1.5), 0.14, col="body", band=("stripe", 1.25, 0.42, 3.6)))
    P += chain("shin", [(1.38, 1.0, 2.3), (1.42, 1.95, 1.05), (1.42, 1.15, 0.4)], [0.56, 0.38, 0.33], "body", k=0.08)
    P.append(E("foot", (1.42, 0.45, 0.32), (0.56, 0.98, 0.32), 0.08, col="dark"))
    P += claws("toe", (1.42, -0.35, 0.3), 0.36, 0.55, r=0.17)
    # Tail
    tail = [(0, 3.4, 3.9), (0, 5.1, 3.5), (0, 6.6, 3.3), (0, 7.9, 3.5)]
    P += chain("tail", tail, [0.98, 0.72, 0.46, 0.2], "body", band=("stripe", 1.25, 0.42, 3.5), under=("belly", 3.1))
    # A ridge of plates from the skull to the tail tip
    P += spines("ridge", [(0, -3.0, 7.55), (0, -2.4, 7.2)], 0.5, 0.22, "ridge", lean=(0, 0.5, 1), shrink=1.0, ends=("ridge_tip", 0.6, False))
    P += spines("ridge", [(0, y, 6.05 - 0.02 * y - 0.045 * y * y) for y in (-1.6, -0.9, -0.2, 0.5, 1.2, 1.9, 2.6, 3.3)], 0.8, 0.26, "ridge", lean=(0, 0.35, 1),
                shrink=0.8, ends=("ridge_tip", 0.6, False))
    P += spines("ridge", [(p[0], p[1], p[2] + 0.75 - 0.1 * i) for i, p in enumerate(along(tail, 7))][1:], 0.6, 0.2, "ridge", lean=(0, 0.3, 1), shrink=0.4,
                ends=("ridge_tip", 0.6, False))
    pal = {"body": "#5E9440", "stripe": "#3C6B2C", "belly": "#E9DFAE", "dark": "#33532A", "mouth": "#8E2B32", "tooth": "#F6EED6", "claw": "#F0E6C8",
           "eye": "#FFB52E", "ridge": "#C8632A", "ridge_tip": "#F2A03C"}
    return {"name": "TRex", "parts": P, "palette": pal}


# =============================================================================== Diamond Rhino (Legendary)
def diamond_rhino():
    P = []
    P.append(L("torso", [[-2.0, 1.7, 1.75, 3.3], [0.0, 2.0, 1.95, 3.3], [2.2, 1.85, 1.8, 3.2], [3.6, 1.25, 1.25, 3.1]], caps=(0.6, 0.7),
               col="body", under=("belly", 2.2)))
    P.append(E("hump", (0, -1.2, 4.7), (1.5, 1.4, 0.95), 0.2, col="body"))
    P.append(C("neck", (0, -2.4, 3.4), (0, -3.8, 3.0), (1.32, 1.12), 0.2, col="body", under=("belly", 2.2)))
    P.append(E("head", (0, -4.3, 2.9), (1.06, 1.4, 1.02), 0.16, col="body"))
    P.append(C("snout", (0, -4.9, 2.7), (0, -6.0, 2.5), (0.86, 0.72), 0.14, col="body"))
    P.append(E("lip", (0, -6.45, 2.2), (0.6, 0.35, 0.36), 0.08, col="plate"))
    P.append(C("horn", (0, -5.7, 3.0), (0, -6.6, 5.9), (0.52, 0.08), 0.05, col="crystal_deep", grad=("crystal", 3), ends=("crystal_hot", 0.7, True)))
    P.append(C("horn2", (0, -4.8, 3.6), (0, -5.25, 4.9), (0.34, 0.06), 0.05, col="crystal_deep", grad=("crystal", 2), ends=("crystal_hot", 0.65, True)))
    P.append(C("ear", (0.75, -3.6, 3.8), (1.15, -3.3, 4.65), (0.27, 0.12), 0.06, col="plate"))
    P.append(E("eye", (0.95, -4.75, 3.2), (0.13, 0.19, 0.16), 0.02, col="eye", glow=True))
    P.append(E("browplate", (0.7, -4.5, 3.65), (0.4, 0.6, 0.2), 0.05, col="plate"))
    # Pillar legs with pale toenails
    for name, x, y in (("fore", 1.15, -1.6), ("hind", 1.2, 2.4)):
        P.append(C(_n(name + "leg"), (x, y, 2.2), (x + 0.05, y - 0.1, 0.5), (0.78, 0.63), 0.14, col="body"))
        P.append(E(_n(name + "foot"), (x + 0.05, y - 0.2, 0.32), (0.74, 0.82, 0.32), 0.08, col="plate"))
        for dx in (-0.4, 0.0, 0.4):
            P.append(E(_n("nail"), (x + 0.05 + dx, y - 0.95, 0.24), (0.17, 0.14, 0.22), 0.03, col="nail"))
    P.append(C("tail", (0, 3.9, 3.4), (0, 4.75, 2.2), (0.3, 0.14), 0.08, col="body"))
    P.append(E("tailgem", (0, 4.85, 1.95), (0.27, 0.27, 0.34), 0.03, col="crystal", glow=True))
    # Armour plates on shoulder, flank and hip
    P.append(E("shoulderplate", (1.62, -1.2, 3.55), (0.5, 1.2, 1.3), 0.06, col="plate"))
    P.append(E("flankplate", (1.9, 0.6, 3.3), (0.4, 0.9, 1.0), 0.06, col="plate"))
    P.append(E("hipplate", (1.68, 2.3, 3.4), (0.46, 1.1, 1.2), 0.06, col="plate"))
    # Crystal clusters growing out of the back: a tall centre shard with a leaning shard each side
    for y, h in ((-1.7, 1.5), (-0.7, 2.2), (0.4, 1.8), (1.5, 2.4), (2.6, 1.5)):
        top = 5.35 if y < 0 else 4.95 - 0.06 * y
        P.append(C(_n("shard"), (0, y, top - 0.5), (0, y + 0.2, top + h), (0.44, 0.06), 0.04, col="crystal_deep", grad=("crystal", 3),
                   ends=("crystal_hot", 0.72, True)))
        P.append(C(_n("shard"), (0.6, y + 0.3, top - 0.6), (1.35, y + 0.5, top + h * 0.55), (0.32, 0.05), 0.04, col="crystal_deep", grad=("crystal", 3),
                   ends=("crystal_hot", 0.72, True)))
    for y in (-2.2, 3.3):  # small shards on the shoulders and rump
        P.append(C(_n("shard"), (1.1, y, 4.0), (1.7, y, 4.9), (0.26, 0.05), 0.04, col="crystal_deep", grad=("crystal", 2), ends=("crystal_hot", 0.7, True)))
    pal = {"body": "#8FA9BE", "plate": "#6A859E", "belly": "#B9CBDA", "crystal": "#59D8F5", "crystal_deep": "#2E8FD0", "crystal_hot": "#E2FCFF",
           "nail": "#EAF4F9", "eye": "#9FF4FF"}
    return {"name": "DiamondRhino", "parts": P, "palette": pal}


# =============================================================================== Albino Crocodile (Legendary)
def albino_crocodile():
    P = []
    P.append(L("torso", [[-2.2, 1.35, 1.0, 1.9], [0.0, 1.7, 1.15, 1.75], [2.4, 1.45, 1.0, 1.6], [4.2, 0.92, 0.76, 1.5]], caps=(0.5, 0.5),
               col="body", under=("belly", 1.2)))
    P.append(C("neck", (0, -2.4, 2.1), (0, -3.6, 3.3), (1.12, 0.96), 0.2, col="body", under=("belly", 1.9)))
    P.append(E("head", (0, -4.2, 3.7), (1.06, 1.12, 0.72), 0.14, col="body"))
    # Jaws wide open
    P.append(C("upperjaw", (0, -4.7, 3.8), (0, -7.2, 4.5), (0.74, 0.52), 0.1, col="body"))
    P.append(E("snouttip", (0, -7.4, 4.72), (0.45, 0.4, 0.3), 0.08, col="body2"))
    P.append(C("lowerjaw", (0, -4.6, 3.1), (0, -7.0, 2.55), (0.62, 0.44), 0.1, col="body", under=("belly", 2.75)))
    P.append(C("tongue", (0, -4.6, 3.38), (0, -6.3, 3.12), (0.42, 0.28), 0.03, col="mouth"))
    for i in range(8):
        f = i / 7
        P.append(C(_n("tooth"), (0.56 - 0.12 * f, -5.0 - 2.1 * f, 3.72 + 0.6 * f), (0.56 - 0.12 * f, -5.05 - 2.1 * f, 3.36 + 0.6 * f), (0.1, 0.03), 0.02, col="tooth"))
        P.append(C(_n("tooth"), (0.46 - 0.1 * f, -4.9 - 2.0 * f, 3.3 - 0.44 * f), (0.46 - 0.1 * f, -4.95 - 2.0 * f, 3.64 - 0.44 * f), (0.09, 0.03), 0.02, col="tooth"))
    P.append(E("eyebump", (0.62, -4.2, 4.35), (0.32, 0.38, 0.28), 0.08, col="body2"))
    P.append(E("eye", (0.76, -4.45, 4.45), (0.13, 0.18, 0.15), 0.02, col="eye", glow=True))
    # Splayed legs
    P += chain("foreleg", [(1.35, -1.6, 1.6), (2.25, -2.0, 0.7)], [0.52, 0.4], "body", k=0.1)
    P.append(E("forefoot", (2.35, -2.4, 0.28), (0.5, 0.66, 0.28), 0.08, col="body2"))
    P += claws("claw", (2.35, -2.9, 0.26), 0.3, 0.42, r=0.12)
    P += chain("hindleg", [(1.4, 2.6, 1.5), (2.35, 2.4, 0.7)], [0.58, 0.42], "body", k=0.1)
    P.append(E("hindfoot", (2.45, 2.0, 0.28), (0.52, 0.72, 0.28), 0.08, col="body2"))
    P += claws("claw", (2.45, 1.45, 0.26), 0.3, 0.42, r=0.12)
    # Tail that curls up and over
    tail = [(0, 4.2, 1.5), (0, 6.0, 1.3), (0, 7.3, 1.9), (0, 8.0, 3.2), (0, 7.9, 4.6), (0, 7.2, 5.5)]
    P += chain("tail", tail, [0.86, 0.66, 0.5, 0.38, 0.26, 0.14], "body", under=("belly", 1.0))
    # Pearl-pink scutes: two rows down the back, one down the tail
    P += spines("scute", [(0.55, y, 2.85 - 0.02 * y * y) for y in (-1.8, -1.0, -0.2, 0.6, 1.4, 2.2, 3.0, 3.8)], 0.62, 0.27, "scute", lean=(0.15, 0.25, 1),
                shrink=0.8, ends=("scute_tip", 0.55, False))
    P += spines("scute", [(p[0], p[1] - 0.05, p[2] + 0.42 - 0.04 * i) for i, p in enumerate(along(tail[:4], 7))], 0.55, 0.22, "scute", lean=(0, 0.2, 1),
                shrink=0.6, ends=("scute_tip", 0.55, False))
    P += spines("scute", [(0, 8.25, 3.3), (0, 8.2, 4.2), (0, 7.75, 5.2)], 0.45, 0.18, "scute", lean=(0, 1, 0.3), shrink=0.7, ends=("scute_tip", 0.55, False))
    # Lake lotus growing on its back: a big bloom and a small one, with glowing hearts
    for cy, cz, s in ((0.3, 2.95, 1.0), (2.5, 2.6, 0.62)):
        for a in (20, 75, 130):
            dx, dy = math.sin(math.radians(a)), -math.cos(math.radians(a))
            P.append(F(_n("petal"), (dx * 0.2 * s, cy + dy * 0.2 * s, cz), (dx * 1.05 * s, cy + dy * 1.05 * s, cz + 0.75 * s), (0.3 * s, 0.38 * s),
                       t=(0.13, 0.1), normal=(-dx * 0.6, -dy * 0.6, 1), k=0.03, tag=None, col="lotus", ends=("lotus_tip", 0.6, False)))
        P.append(E(_n("lotusheart"), (0, cy, cz + 0.35 * s), (0.3 * s, 0.3 * s, 0.3 * s), 0.03, col="lotus_core", glow=True))
        P.append(E(_n("pad"), (0, cy, cz - 0.12), (1.15 * s, 1.15 * s, 0.16), 0.04, col="pad"))
    pal = {"body": "#F3EDE2", "body2": "#E2D6C8", "belly": "#FFFAF0", "mouth": "#E8698F", "tooth": "#FFFFFF", "claw": "#D8C6B6", "scute": "#F2A3BE",
           "scute_tip": "#FFD5E3", "lotus": "#FF86B4", "lotus_tip": "#FFC3D9", "lotus_core": "#FFE27A", "pad": "#69B86A", "eye": "#FF4F8B"}
    return {"name": "AlbinoCrocodile", "parts": P, "palette": pal}


RECIPES = {"CoreDragon": core_dragon, "Phoenix": phoenix, "TRex": trex, "DiamondRhino": diamond_rhino, "AlbinoCrocodile": albino_crocodile}
