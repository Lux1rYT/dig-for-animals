"""Dig for Animals: the Pit Lantern, a lantern on a staff for the dive into the dark pit (model lab, 2026-12-05).

A held tool that is not a shovel, built with the shovel kit by the playbook's "New tool looks and families" rules:
- butt of the staff at z = 0, 6.9 studs tall, the hand at z 3.75 (nothing over radius 0.3 in z 3.3-4.2)
- pole radius 0.20, a wound grip (long_parts.wound), gold trim bands at least 0.16 tall
- the themed end ornament is the FOOT: an iron pick spike, 0.42 tall (z 0 to 0.42)
- the staff ends in a crook with an upturned hook; a ring 0.2 thick hangs in the hook and the lantern hangs on it
- the lantern is the ONE focal feature: roof, four cage bars 0.165 across, base and a glowing core (cls="Glow")
Hues (count: 3 plus the light accent): wood brown (pole and crook), violet (lantern iron, foot, grip wrap), gold
(trim bands, ring, roof knob); light accent = the core's pale yellow, the lightest colour on the tool.
Epic levers: themed tint (violet), grip wrap, trim on the staff, the glow. No floating pieces.
Mesh names start with Lamp01_, never Long<NN>_.
"""
import math

import long_parts as P
import shovel_kit as K

K.OUTLINE = 0.055

PR = 0.20  # pole radius
LX = 1.10  # the lantern's axis: it hangs this far to the side of the pole


def new(tier, key, name, rarity, outline, luck, price):
    s = P.new(tier, key, name, rarity, outline, luck, price)
    s.id = f"Lamp{tier:02d}"
    s.symmetric = False  # a wound grip and a crook are never mirror-symmetric
    return s


def ring(s, z, h, col, r=PR + 0.05):
    return s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, n=8)


def crook_path(zc, rx=0.46, rz=0.37, cup=0.18):
    """The crook's centre line in the (x, z) plane: straight up, over in half an ellipse, then a small cup that turns
    up again (the hook). Returns (points, the cup's lowest point)."""
    pts = [(0.0, zc - 0.59), (0.0, zc - 0.18)]
    for deg in (180, 157.5, 135, 112.5, 90, 67.5, 45, 22.5, 0):
        a = math.radians(deg)
        pts.append((rx + rx * math.cos(a), zc + rz * math.sin(a)))
    cx = 2 * rx + cup
    for deg in (225, 270, 315, 350):
        a = math.radians(deg)
        pts.append((cx + cup * math.cos(a), zc + cup * math.sin(a)))
    return pts, (cx, zc - cup)


def t01():
    s = new(1, "PitLantern", "Pit Lantern", "Epic", "#22172E", 0, 0)  # luck and price: not set, the game has no row yet
    wood, iron, irond, wrap, gold, light = "#B5763F", "#6E52D6", "#3F2F8C", "#5540B5", "#F0C24A", "#FFEC96"
    # the foot (the themed end ornament): an iron pick spike, 0.42 tall (z 0 to 0.42)
    s.tube([(0, 0, 0), (0, 0, 0.16), (0, 0, 0.24), (0, 0, 0.36), (0, 0, 0.42)], [0.05, 0.15, PR + 0.10, PR + 0.10, PR + 0.04], iron, n=8)
    P.shaft(s, 0.38, 5.80, wood, r=PR)
    ring(s, 1.25, 0.18, gold)  # trim on the staff
    ring(s, 3.06, 0.16, gold)
    with P.details(s):
        P.wound(s, 3.15, 4.35, wrap, pole=PR, turns=4)  # the grip wrap, ridge at 0.256: inside the hand limit of 0.3
    ring(s, 4.44, 0.16, gold)
    # the crook: the staff bends over and ends in an upturned hook
    path, (cx, cz) = crook_path(6.31)
    count = len(path)
    radii = [0.19 - 0.065 * i / (count - 1) for i in range(count)]
    last, before = path[-1], path[-2]
    d = math.hypot(last[0] - before[0], last[1] - before[1])
    path.append((last[0] + (last[0] - before[0]) / d * 0.07, last[1] + (last[1] - before[1]) / d * 0.07))  # a rounded tip
    radii.append(0.07)
    crook = s.tube([(x, 0, z) for x, z in path], radii, wood, n=8)
    ring(s, 5.72, 0.18, gold)  # the collar over the join of pole and crook
    assert abs(cx - LX) < 1e-6, cx
    # the ring in the hook, face on: the hook's cup sits in the top of its hole
    R, r = 0.21, 0.10
    link = s.ring((LX, 0, cz - R), R, r, gold, axis="Y", n=6, m=12)
    s.seat(link, P.Faces(crook), "ring on the hook")
    z = cz - 2 * R  # the middle of the ring's lowest stretch
    knob = s.tube([(LX, 0, z + 0.01), (LX, 0, z - 0.06), (LX, 0, z - 0.16)], [0.08, 0.13, 0.13], gold, n=8)
    s.seat(knob, P.Faces(link), "roof knob on the ring")
    # the lantern: roof, four bars, base and the glowing core
    top = z - 0.12
    roof = s.tube([(LX, 0, top), (LX, 0, top - 0.11), (LX, 0, top - 0.24), (LX, 0, top - 0.30), (LX, 0, top - 0.33)], [0.16, 0.27, 0.56, 0.54, 0.42], iron, n=12)
    s.seat(roof, P.Faces(knob), "roof on its knob")
    under = top - 0.33  # the window's top
    base = s.tube([(LX, 0, 4.50), (LX, 0, 4.47), (LX, 0, 4.37), (LX, 0, 4.30)], [0.44, 0.54, 0.54, 0.36], iron, n=12)
    bars = []
    for sx in (-1, 1):
        for sy in (-1, 1):  # hexagon posts, 0.165 across from the front (2 x 0.095 x cos 30) and 0.19 deep
            bars += s.tube([(LX + sx * 0.311, sy * 0.311, 4.42), (LX + sx * 0.311, sy * 0.311, under + 0.05)], 0.095, irond, n=6)
    s.seat(bars, P.Faces(roof), "bars in the roof")
    s.seat(base, P.Faces(bars), "base on the bars")
    core = s.tube([(LX, 0, 4.45), (LX, 0, 4.58), (LX, 0, under - 0.15), (LX, 0, under + 0.04)], [0.22, 0.29, 0.29, 0.20], light, cls="Glow", n=12)  # 0.055 clear of the bars
    s.seat(core, P.Faces(base), "core on the base")
    return s


DESIGNS = [t01]
