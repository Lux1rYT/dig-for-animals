"""Dig for Animals: the gate arch of a dig site, "DigSiteArch" (model lab, brick kit).

A landmark seen from 80 to 400 studs (Landmark band: the smallest shape that matters is 2.4 studs) and walked
through by players. About 26 studs wide, 8 deep, 22 high; the opening is 14 studs wide (12.67 between the plinths and
between the capitals) and 13.5 (6 studs from the middle) to 14 high.

Every shape that matters is at least 2.4 studs (round 2): plinths and capitals 2.67 high, pillar bricks 2.67, 4 and
5.33, the arch ring 2.4 thick in bricks 2.47 long, the keystone 2.6 to 4 wide, the bone's shaft 2.4 to 2.56 thick and
its knobs 3.2 across. Only the outline, the painted studs and the nudges against shared planes are smaller.

Form (playbook, "Size by distance"):
  big mass       two banded brick pillars and the span between them, orange
  medium shapes  1 the plinths, 2 the capitals, 3 the arch ring of six yellow wedge bricks, 4 the keystone
  focal feature  ONE giant bone lying on the keystone, top middle, in the light accent: 14.4 x 5.3 studs from the
                 front
Colours (counted here): hue 1 orange (two brick tones) with the ring's yellow (within 30 degrees: one hue) and the
plinths' earth brown (kit_config.PALETTE "plinth", the dark value group; brown is one hue with orange), hue 2 teal,
light accent cream on the bone. Two hues plus one light accent. The outline is not counted.
Round 3 (review fixes): the teal capital band moved up 3 brick studs, so it splits each orange shaft 12 : 6 (2 : 1,
was 9 : 9) and the arch springs 2 studs higher (13.33); the bone came down 0.51 so its lower knobs rest on the span's
top; the plinths took the kit's own plinth brown (were a deep teal).
No words, no letters, no states, no glow.

Front = -Y, 1 unit = 1 stud, origin = middle of the footprint on the ground. The bricks are built in brick studs
(one brick stud = 2/3 stud, kit_config.BRICK) and scaled once, so their painted studs lie on whole numbers.
Where two parts would end in one plane, one of them stands proud or stops short (no two faces in one plane).
"""
import math

import kit_config as C
from brickkit import col, scale

NAME = "DigSiteArch"
MANIFEST = "arch"
U = C.BRICK
BUDGET = {"Pillars": ("medium", 2000, 4000), "Span": ("medium", 2000, 4000), "Bone": ("medium", 2000, 4000), "total": 6000}

# ---------------------------------------------------------------- colours (Candy: saturated, bright)
ORANGE_A = "#FF8A30"  # hue 1: the pillars' and the span's bricks, two tones in turn
ORANGE_B = "#F4661F"
YELLOW_A = "#FFD23A"  # the arch ring (one hue with the orange), two tones in turn
YELLOW_B = "#FFB627"
TEAL = "#1CCBC4"  # hue 2: capitals and keystone
BROWN = C.PALETTE["plinth"]  # #4A3521, the kit's own plinth brown (the Sell hub's base): the earth anchor and dark value group
CREAM = "#FFF4D8"  # the light accent: the bone

# ---------------------------------------------------------------- measures
# pillars, in brick studs
OPEN = 10.5  # half of the opening between the shafts (7 studs)
SHAFT_W, SHAFT_D = 8, 9  # 5.33 x 6 studs
PLINTH = (10, 12, 4)  # 6.67 x 8 x 2.67 studs: the model's 26 x 8 footprint
CAPITAL = (10, 11, 4)
LOWER = ((4, 5, ORANGE_A), (9, 4, ORANGE_B))  # (from, height, colour) between plinth and capital: 9 brick studs
CAPITAL_Z = 13  # the capital's top (17) is where the arch springs: 11.33 studs. Round 3 moved it to 16 for a 2 : 1 split of the shaft; that flattened the ring to a 0.67 rise and the gate lost its arch, so it is back at 13 (the 9 : 9 split is an open point for Max)
UPPER = ((17, 5, ORANGE_A), (22, 4, ORANGE_B))  # the pillar ends at 26 = 17.33 studs
# the span and the arch ring, in studs
SPRING = (CAPITAL_Z + CAPITAL[2]) * U  # 11.333: the capital's top
APEX = 21 * U  # 14.0: the ring's underside in the middle
SPAN_TOP = 25 * U  # 16.667: one brick stud under the pillars' tops
SPAN_D = 8 * U  # 5.333 deep: 0.33 back from the shafts' faces
SPAN_HALF = 11 * U  # its ends stand 0.33 inside the pillars
RING_T = 2.4  # the ring's thickness: the Landmark band's smallest shape
RING_D = 5.8  # deeper than the span, less than the shafts (6)
RING_R = ((OPEN * U) ** 2 + (APEX - SPRING) ** 2) / (2 * (APEX - SPRING))  # 10.52: the underside's radius
RING_CZ = APEX - RING_R  # the circle's middle, 23.083 below the ground
RING_END = math.degrees(math.asin(OPEN * U / RING_R)) + 2.0  # about 43.7 degrees from the top: two past the springing (about 41.7), so each end is buried in its capital and shaft
KEY_HALF = math.degrees(math.asin(1.335 / RING_R) - 0.18 / RING_R)  # about 6.3: the ring's bricks start 0.18 studs inside the keystone's flank (1.335 from the middle where it crosses the underside)
WEDGES = 3  # bricks on each side of the keystone, each 2.47 studs along the ring's middle
# the keystone, in studs: (x half-width, z) bottom and top
KEY_LOW = (1.3, APEX - 0.25)
KEY_HIGH = (2.0, 18.75)
KEY_D = 6.3
# the bone, in studs
KNOB_R, KNOB_X, KNOB_UP = 1.6, 5.6, 1.05  # four balls: the bone is 14.4 long and 5.3 high
BONE_Z = SPAN_TOP + KNOB_UP + KNOB_R - C.COPLANAR["nudge"]  # 19.287, its axis: the lower knobs sink 0.03 into the span's top (they hung 0.48 over it) and the shaft 0.66 into the keystone's top
BONE_SHAFT = ((-5.7, 0.6), (-5.0, 1.1), (-3.6, 1.28), (0.0, 1.2), (3.6, 1.28), (5.0, 1.1), (5.7, 0.6))  # (x, radius): each end narrows inside its knobs, so no end cap shows between them


def _arc(r, a0, a1, pieces):
    """Points (x, z) on a circle round the ring's middle, from clock angle a0 to a1 (degrees from 12 o'clock,
    clockwise seen from the front)."""
    out = []
    for i in range(pieces + 1):
        a = math.radians(a0 + (a1 - a0) * i / pieces)
        out.append((r * math.sin(a), RING_CZ + r * math.cos(a)))
    return out


def pillars(p):
    """Two pillars of stacked bricks: a wide brown plinth, two orange bricks, a teal capital where the arch
    springs, one more orange brick."""
    pw, pd, ph = PLINTH
    cw, cd, ch = CAPITAL
    with p.at(scale(U)):
        for side in (-1, 1):
            x0 = OPEN if side > 0 else -OPEN - SHAFT_W  # the shaft's low x corner
            mid = x0 + SHAFT_W / 2
            p.brick((mid - pw / 2, -pd / 2, 0), (pw, pd, ph), col(BROWN), "Pillars", studs=True, decals="sides", hide={"-z"})
            for z, h, colour in LOWER:
                p.brick((x0, -SHAFT_D / 2, z), (SHAFT_W, SHAFT_D, h), col(colour), "Pillars", studs=False, decals="sides", hide={"-z", "+z"})
            p.brick((mid - cw / 2, -cd / 2, CAPITAL_Z), (cw, cd, ch), col(TEAL), "Pillars", studs=True, decals="sides")
            for k, (z, h, colour) in enumerate(UPPER):
                last = k == len(UPPER) - 1
                p.brick((x0, -SHAFT_D / 2, z), (SHAFT_W, SHAFT_D, h), col(colour), "Pillars", studs=last, decals="sides", hide={"-z"} if last else {"-z", "+z"})
    top = (UPPER[-1][0] + UPPER[-1][1]) * U
    for side, name in ((-1, "PillarLeft"), (1, "PillarRight")):
        p.boxes.append({"name": name, "centre": (side * (OPEN + SHAFT_W / 2) * U, 0, top / 2), "size": (pw * U, pd * U, top)})
    return top


def span(p):
    """The span between the pillars: one orange piece with an arched underside, studs on its faces and its top."""
    r = RING_R + 0.5  # its own underside lies inside the ring's bricks, which make the real one
    a = math.degrees(math.asin(SPAN_HALF / r))
    outline = _arc(r, -a, a, 14) + [(SPAN_HALF, SPAN_TOP), (-SPAN_HALF, SPAN_TOP)]
    faces = p.plate(outline, SPAN_D, col(ORANGE_A), "Span", bevel=0.06, y=0.0)
    p.stud_map(faces, "Span", origin=(0.0, 0.0), look="y", unit=U)
    p.stud_map(faces, "Span", origin=(0.0, 0.0), look="+z", unit=U)
    p.boxes.append({"name": "Span", "centre": (0, 0, (SPRING + SPAN_TOP) / 2), "size": (2 * OPEN * U, SPAN_D, SPAN_TOP - SPRING)})


def ring(p):
    """The arch ring: three yellow wedge bricks on each side of the keystone, two tones in turn. It stands proud of
    the span's faces and its underside is the opening's real edge."""
    step = (RING_END - KEY_HALF) / WEDGES
    for side in (-1, 1):
        for k in range(WEDGES):
            a0, a1 = side * (KEY_HALF + step * k), side * (KEY_HALF + step * (k + 1))
            outline = _arc(RING_R + RING_T, a0, a1, 4) + _arc(RING_R, a1, a0, 4)
            p.plate(outline, RING_D, col(YELLOW_A if k % 2 == 0 else YELLOW_B), "Span", bevel=0.06, y=0.0)


def keystone(p):
    """The teal keystone: a wedge from just under the ring's middle up through the span to a seat for the bone."""
    (w0, z0), (w1, z1) = KEY_LOW, KEY_HIGH
    p.plate([(-w0, z0), (w0, z0), (w1, z1), (-w1, z1)], KEY_D, col(TEAL), "Span", bevel=0.08, y=0.0)


def bone(p):
    """The focal feature: a giant cream bone lying across the keystone, a waisted shaft with two knobs on each end."""
    p.tube([(x, 0, BONE_Z) for x, r in BONE_SHAFT], [r for x, r in BONE_SHAFT], col(CREAM), "Bone", n=14)
    for sx in (-1, 1):
        for sz in (-1, 1):
            p.ball((sx * KNOB_X, 0, BONE_Z + sz * KNOB_UP), KNOB_R, col(CREAM), "Bone", u=16, v=9)
    length, height = 2 * (KNOB_X + KNOB_R), 2 * (KNOB_UP + KNOB_R)
    p.boxes.append({"name": "Bone", "centre": (0, 0, BONE_Z), "size": (length, 2 * KNOB_R, height)})
    p.sockets["Top"] = (0.0, 0.0, BONE_Z + height / 2)
    return BONE_Z + height / 2


def build(p):
    pillars(p)
    span(p)
    ring(p)
    keystone(p)
    top = bone(p)
    p.sockets["Opening"] = (0.0, 0.0, 0.0)  # the middle of the walk-through
    clear = RING_CZ + math.sqrt(RING_R ** 2 - 6.0 ** 2)  # the ring's underside 6 studs from the middle: 13.51
    p.sockets["OpeningSize"] = (12.0, 0.0, clear)  # the clear rectangle (12.67 wide between plinths and capitals, 14 between the shafts)
    return {"notes": f"A world landmark, not a hub slot piece: 26 studs wide, 8 deep, {top:.2f} high. No states: every mesh is always shown."}
