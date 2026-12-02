"""Dig for Animals: the 24 shovels, tiers 1-12 (bands Grass Roots, Clay Burrows, Stone Caves, Hidden Lake).
Modelled from Max's reference sheets in art/refs/shovels (band1..band4). Sizes in studs; the blade tip is z = 0.
Proportions follow the sheets: the handle between collar and grip is about as long as three quarters of the blade."""
import math

from shovel_kit import Shovel, along, curve2, dish, mirror, move, rot, scaled, smooth

HR = 0.15  # handle radius: thick, toy-like


def clean(half):
    """Keeps a half outline on its own side: only the first and last point may touch the centre line."""
    return [half[0]] + [(max(x, 0.004), z) for x, z in half[1:-1]] + [half[-1]]


def stem(s, z0, col, length=1.0, r=HR, cls="Body"):
    """The handle, from inside the collar at z0 up to z0 + length. Returns the top."""
    s.tube([(0, 0, z0 - 0.2), (0, 0, z0 + length)], r, col, cls, n=10)
    s.grip_z = z0 + length * 0.55
    return z0 + length


def band(s, z, h, col, r=HR + 0.075, cls="Body"):
    s.tube([(0, 0, z - h / 2), (0, 0, z + h / 2)], r, col, cls, n=10)


def socket(s, z0, z1, col, r=0.23, y=-0.1, cls="Body"):
    """The cone that runs from the handle down over the front of the blade."""
    s.tube([(0, -0.02, z0), (0, y, z0 - (z0 - z1) * 0.45), (0, y, z1)], [r, r * 0.7, 0.04], col, cls, n=10)


def grip_t(s, z, bar, cap, sleeve, w=1.0, r=0.165):
    s.tube([(0, 0, z - 0.22), (0, 0, z + 0.2)], 0.19, sleeve, n=10)
    zb = z + 0.24
    s.tube([(-w / 2, 0, zb), (w / 2, 0, zb)], r, bar, n=10)
    for sd in (-1, 1):
        s.tube([(sd * (w / 2 - 0.04), 0, zb), (sd * (w / 2 + 0.13), 0, zb)], r * 1.27, cap, n=10)


def grip_d(s, z, fork, bar, w=0.84, h=0.68, r=0.12, stem_col=None):
    s.tube([(0, 0, z - 0.2), (0, 0, z + 0.06)], 0.19, stem_col or fork, n=10)
    for sd in (-1, 1):
        s.tube(smooth([(0, 0, z - 0.02), (sd * w * 0.32, 0, z + h * 0.22), (sd * w * 0.5, 0, z + h * 0.55), (sd * w * 0.5, 0, z + h)], 3), r, fork, n=8)
    s.tube([(-w / 2 - 0.05, 0, z + h), (w / 2 + 0.05, 0, z + h)], r * 1.35, bar, n=10)


def grip_ring(s, z, col, R=0.37, r=0.125, cls="Body"):
    """Returns the height of the ring's centre."""
    s.tube([(0, 0, z - 0.2), (0, 0, z + 0.05)], 0.18, col, cls, n=10)
    s.ring((0, 0, z + R - 0.02), R, r, col, cls, axis="Y", n=8, m=20)
    return z + R - 0.02


def shield(w, L, flat=0.78, belly=0.52):
    """Round-point spade outline."""
    h = w / 2
    return mirror(clean([(0, L), (h * flat, L)] + curve2([(h, L - 0.1), (h, L * belly), (h * 0.74, L * 0.24), (h * 0.36, L * 0.06), (0, 0)], 3)))


def t01():
    s = Shovel(1, "TwigScoop", "Twig Scoop", "Grass Roots")
    s.symmetric = False
    wood, dark, green, greend = "#B8743C", "#8A4E26", "#7FB24A", "#69993C"
    oval = [(0.54 * math.sin(math.radians(i * 20)), 0.72 + 0.72 * math.cos(math.radians(i * 20))) for i in range(18)]
    s.plate(oval, 0.18, dark, bevel=0.06, fn=lambda co: (co.x, co.y - 0.35 * co.x ** 2 - 0.18 * (co.z - 0.72) ** 2, co.z))
    s.ring((0, -0.13, 0.72), 0.72, 0.125, wood, axis="Y", n=8, m=22, sx=0.54 / 0.72)
    # the handle flows out of the rim: a teardrop that starts as a point inside the bowl
    s.tube([(0, -0.11, 1.4), (0, -0.06, 1.6), (0, 0, 1.86)], [0.27, 0.22, 0.18], wood, squash=(1, 0.75))
    s.tube([(0, 0, 1.8), (0, 0, 3.0)], [0.18, 0.21], wood)
    s.ball((0, 0, 3.0), 0.22, wood)
    for i in range(7):  # string wrapped round the grip, crossing
        t = math.radians(26 if i % 2 else -26)
        z, dx, dz = 2.14 + i * 0.115, math.sin(t) * 0.05, math.cos(t) * 0.05
        s.tube([(-dx, 0, z - dz), (dx, 0, z + dz)], 0.24, green if i % 2 else greend, n=10)
    s.grip_z = 2.0
    return s


def t02():
    s = Shovel(2, "SproutTrowel", "Sprout Trowel", "Grass Roots")
    tin, tinl, wood, green = "#93A89E", "#AEC0B7", "#C07A3E", "#6DB03A"
    # a leaf-shaped trowel: the top corners stand up like shoulders
    half = [(0, 1.33), (0.3, 1.34), (0.54, 1.4)] + curve2([(0.64, 1.24), (0.6, 0.9), (0.46, 0.5), (0.22, 0.14), (0, 0)], 3)
    s.plate(mirror(clean(half)), 0.18, tin, bevel=0.06, fn=dish(0.42))
    socket(s, 1.56, 0.9, tinl, r=0.27, y=-0.16)
    top = stem(s, 1.5, wood, 0.75)
    s.tube([(0, 0, top + d) for d in (-0.05, 0.06, 0.16, 0.26, 0.36, 0.46, 0.56, 0.65, 0.71)], [0.18, 0.22, 0.2, 0.25, 0.3, 0.31, 0.27, 0.17, 0.0], green, n=12)
    return s


def t03():
    s = Shovel(3, "GardenSpade", "Garden Spade", "Grass Roots")
    iron, irond, wood, green = "#8E9197", "#6D7078", "#C07A3E", "#7FB24A"
    s.plate(mirror([(0, 1.2), (0.52, 1.2), (0.6, 1.12), (0.62, 0.1), (0.54, 0.0), (0, 0)]), 0.2, iron, bevel=0.065, fn=dish(0.2))
    socket(s, 1.52, 0.78, irond, r=0.26, y=-0.15)
    top = stem(s, 1.4, wood, 1.0)
    band(s, top - 0.12, 0.16, green)
    grip_d(s, top, wood, green)
    return s


def t04():
    s = Shovel(4, "CopperSpade", "Copper Spade", "Clay Burrows")
    cop, copl, maroon, cream, orange, oranged = "#E2936A", "#F2B08C", "#7A2E2A", "#F3DFB6", "#E06A3C", "#C4532B"
    s.plate(shield(1.3, 1.42), 0.2, cop, bevel=0.065, fn=dish(0.24))
    socket(s, 1.72, 0.66, copl, r=0.28, y=-0.16)
    s.tube([(0, 0, 1.4), (0, 0, 1.8)], 0.28, maroon)
    top = stem(s, 1.66, cream, 1.0)
    for i in range(3):
        band(s, top - 0.42 + i * 0.13, 0.115, orange if i != 1 else oranged, r=0.2)
    grip_d(s, top, cream, orange)
    return s


def t05():
    s = Shovel(5, "ClayScoop", "Clay Scoop", "Clay Burrows")
    terra, terral, terrad, wood, rope, maroon, orange = "#D9623A", "#E8794C", "#C4532E", "#B8743C", "#F1E3C0", "#7A2E2A", "#E06A3C"
    # a tray: narrow flat back, sides flaring to a wide rounded mouth
    half = [(0, 1.36), (0.4, 1.36)] + curve2([(0.56, 1.26), (0.7, 0.84), (0.78, 0.46), (0.7, 0.16), (0.44, -0.02), (0, -0.1)], 3)
    s.plate(mirror(clean(half)), 0.16, terra, bevel=0.06)
    wall = smooth([(0.74, 0.16), (0.76, 0.42), (0.66, 0.86), (0.54, 1.2), (0.36, 1.3), (0, 1.32), (-0.36, 1.3), (-0.54, 1.2), (-0.66, 0.86), (-0.76, 0.42), (-0.74, 0.16)], 3)
    radii = [0.07 + 0.09 * math.sin(math.pi * i / (len(wall) - 1)) ** 0.5 for i in range(len(wall))]
    s.tube([(p.x, -0.12, p.y) for p in wall], radii, terral, n=8)  # the raised rim: thick at the back, fading out at the mouth
    s.tube([(0, -0.04, 0.86), (0, -0.17, 1.2), (0, -0.04, 1.52)], [0.1, 0.18, 0.22], terral)
    top = stem(s, 1.5, wood, 1.0)
    for z0 in (1.62, 2.14):  # rope coils
        for i in range(3):
            s.ring((0, 0, z0 + i * 0.11), 0.175, 0.07, rope, axis="Z", n=6, m=14)
    c = grip_ring(s, top, orange, R=0.38, r=0.12)
    s.ring((0, 0, c), 0.38, 0.15, maroon, axis="Y", n=8, m=20, arc=(55, 125))
    return s


def t06():
    s = Shovel(6, "ClayCutter", "Clay Cutter", "Clay Burrows")
    s.symmetric = False
    cop, orange, gold, cream, maroon = "#E59C7C", "#E06A3C", "#D9A93A", "#F3DFB6", "#7A2E2A"
    half = [(0, 1.45), (0.4, 1.45)]
    for i in range(5):  # stepped saw teeth down each side
        x, z = 0.84 - i * 0.125, 1.3 - i * 0.215
        half += [(x, z), (x - 0.17, z - 0.11)]
    s.plate(mirror(half + [(0, 0)]), 0.2, cop, bevel=0.045)
    s.plate(mirror([(0, 1.78), (0.22, 1.78), (0.22, 1.1), (0, 0.6)]), 0.3, orange, bevel=0.06, y=-0.04)  # the long socket plate
    s.box((0, -0.21, 1.4), (0.2, 0.12, 0.2), gold, bevel=0.035)
    for sd in (-1, 1):
        s.box((sd * 0.5, -0.12, 1.24), (0.2, 0.12, 0.2), gold, bevel=0.035)
    top = stem(s, 1.7, cream, 0.92)
    s.tube([(0, 0, top - 0.32), (0, 0, top + 0.02)], 0.21, orange)
    s.box((0, -0.21, top - 0.15), (0.14, 0.08, 0.14), gold, bevel=0.025)
    grip_d(s, top, orange, maroon)
    s.ball((0.5, 0, top + 0.66), 0.075, gold, u=8, v=5)  # the pin at the end of the grip bar
    return s


def t07():
    s = Shovel(7, "RivetShovel", "Rivet Shovel", "Stone Caves")
    steel, steeld, slate, slated, rivet, yellow, yellowd = "#8E9BB0", "#6C7890", "#3E4656", "#2E3442", "#7C879C", "#F2C230", "#D7A21E"
    s.plate(mirror([(0, 1.5), (0.58, 1.5), (0.58, 0.44), (0, 0)]), 0.2, steel, bevel=0.065, fn=dish(0.16))
    socket(s, 1.4, 0.86, steeld, r=0.2, y=-0.13)
    s.box((0, -0.03, 1.5), (1.34, 0.42, 0.36), slate, bevel=0.06)
    for x in (-0.42, 0, 0.42):
        s.box((x, -0.25, 1.5), (0.16, 0.1, 0.16), rivet, bevel=0.03)
    top = stem(s, 1.62, slated, 1.2)
    grip_t(s, top, yellow, yellowd, yellow)
    return s


def t08():
    s = Shovel(8, "QuarrySplitter", "Quarry Splitter", "Stone Caves")
    steel, steeld, slate, pick, yellow = "#9AA6BA", "#74809A", "#3E4656", "#5E6A84", "#F2C230"
    s.plate(mirror([(0, 1.45), (0.56, 1.45), (0.56, 0.46), (0, 0)]), 0.2, steel, bevel=0.065, fn=dish(0.16))
    socket(s, 1.5, 0.95, steeld, r=0.2, y=-0.13)
    # the two pick blades: one flat wedge through the head block
    s.plate(mirror([(0, 1.9), (0.34, 1.9), (1.24, 1.56), (1.2, 1.46), (0.34, 1.5), (0, 1.5)]), 0.22, pick, bevel=0.06, y=-0.02)
    s.box((0, -0.03, 1.68), (0.62, 0.46, 0.46), slate, bevel=0.08)
    top = stem(s, 1.8, "#2E3442", 1.05)
    grip_d(s, top, yellow, yellow)
    return s


def t09():
    s = Shovel(9, "GildedMiner", "Gilded Miner", "Stone Caves")
    s.symmetric = False
    steel, steell, gold, yellow = "#B9C4D6", "#D5DEEA", "#E8B93A", "#F2C230"
    half = [(0, 1.5), (0.46, 1.5)] + curve2([(0.6, 1.36), (0.61, 0.85), (0.47, 0.38), (0.18, 0.0)], 3) + [(0, 0.17)]
    full, c = mirror(clean(half)), (0, 0.8)
    s.plate(full, 0.14, steel, bevel=0.04, fn=dish(0.14))
    s.plate(scaled(full, 0.88, c), 0.19, gold, bevel=0.02, fn=dish(0.14))
    s.plate(scaled(full, 0.76, c), 0.24, steell, bevel=0.03, fn=dish(0.14))
    socket(s, 1.6, 0.72, "#8E9BB0", r=0.15, y=-0.15)
    s.box((0, -0.05, 1.5), (1.3, 0.32, 0.18), gold, bevel=0.045)
    s.plate(mirror([(0, 1.76), (0.23, 1.76), (0.23, 1.5), (0, 1.26)]), 0.37, gold, bevel=0.04, y=-0.05)
    top = stem(s, 1.6, "#2E3442", 1.1)
    zb = top - 0.36
    band(s, zb, 0.14, gold)
    s.tube(smooth([(-0.15, 0, zb), (-0.36, 0, zb - 0.05), (-0.45, 0, zb + 0.08), (-0.38, 0, zb + 0.24)], 3), 0.05, gold, n=6)
    grip_d(s, top, yellow, yellow)
    return s


def t10():
    s = Shovel(10, "LilyPadSpade", "Lily Pad Spade", "Hidden Lake")
    blue, blued, teal, teall, teald, aqua = "#2E4FA3", "#243C82", "#2E8C8C", "#3BB3A8", "#236E72", "#39E0D8"
    R = 0.75

    def circle(r):
        return [(r * math.sin(math.radians(i * 15)), R + r * math.cos(math.radians(i * 15))) for i in range(24)]

    s.plate(circle(R), 0.13, aqua, "GlowA", bevel=0.04)
    s.plate(circle(R - 0.1), 0.19, blue, bevel=0.04)
    socket(s, 1.66, 0.7, blued, r=0.18, y=-0.13)
    s.tube([(0, 0, 1.46), (0, 0, 1.56), (0, 0, 1.7)], [0.17, 0.34, 0.17], blued)
    top = stem(s, 1.6, teal, 1.05)
    for i in range(6):
        band(s, 1.9 + i * 0.12, 0.075, teall, r=0.18)
    grip_t(s, top, teal, teald, teal)
    return s


def t11():
    s = Shovel(11, "TailFin", "Tail Fin", "Hidden Lake")
    blue, blued, teal, aqua = "#2B4590", "#22387A", "#2FA39A", "#5FE0E6"
    # a fish tail: two long lobes pointing down, a deep notch between them
    half = [(0, 1.45), (0.18, 1.45)] + curve2([(0.36, 1.22), (0.66, 0.98), (0.84, 0.62), (0.86, 0.2), (0.72, -0.12), (0.54, 0.14), (0.36, 0.42), (0.16, 0.6), (0.0, 0.66)], 3)
    s.plate(mirror(clean(half)), 0.2, blue, bevel=0.06)
    for sd in (-1, 1):  # the lighter face of each lobe
        lobe = [(sd * x, z) for x, z in curve2([(0.36, 1.02), (0.6, 0.82), (0.72, 0.52), (0.72, 0.16), (0.58, 0.3), (0.42, 0.56), (0.3, 0.76)], 2)]
        s.plate(lobe, 0.26, teal, bevel=0.03)
    socket(s, 1.66, 0.74, blued, r=0.21, y=-0.14)
    s.ring((0, 0, 1.52), 0.26, 0.075, aqua, "GlowA", axis="Z", n=6, m=14)
    s.ring((0, 0, 1.67), 0.22, 0.065, teal, axis="Z", n=6, m=14)
    top = stem(s, 1.6, "#2E4FA3", 1.0)
    band(s, 2.35, 0.16, teal)
    grip_ring(s, top, blued)
    return s


def t12():
    s = Shovel(12, "StillwaterSpade", "Stillwater Spade", "Hidden Lake")
    s.symmetric = False
    water, stone, stoned, blue, teal, teall, algae = "#62D8D6", "#4A4F58", "#3A3F47", "#2E4FA3", "#2E8C8C", "#3BB3A8", "#4BE38A"
    s.plate(mirror([(0, 1.36), (0.54, 1.36), (0.64, 1.26), (0.64, 0.5), (0, 0)]), 0.52, water, "Clear", bevel=0.09)
    s.meta["Clear"]["alpha"] = 0.4
    for x0, ph in ((-0.24, 0.0), (0.2, 1.8)):  # glowing algae strands, set into the front face so they always show
        s.tube([(x0 + 0.12 * math.sin(ph + i * 0.9), -0.255, 0.36 + i * 0.11) for i in range(8)], 0.05, algae, "GlowA", n=5)
    # a faceted stone cap where the handle enters the block
    s.plate(mirror([(0, 1.74), (0.3, 1.74), (0.46, 1.56), (0.4, 1.3), (0, 1.22)]), 0.6, stone, bevel=0.1)
    s.box((0, 0, 1.78), (0.44, 0.44, 0.2), stoned, bevel=0.07)
    top = stem(s, 1.8, blue, 0.95)
    grip_d(s, top, teal, teall)
    return s



DESIGNS = [t01, t02, t03, t04, t05, t06, t07, t08, t09, t10, t11, t12]
