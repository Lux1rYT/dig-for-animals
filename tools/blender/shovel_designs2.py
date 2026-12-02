"""Dig for Animals: the 24 shovels, tiers 13-24 (bands Crystal Caverns, Dino Valley, Magma Core, Beyond the Core).
Modelled from Max's reference sheets in art/refs/shovels (band5..band8)."""
import math

from mathutils import Vector

from shovel_designs import HR, band, clean, grip_d, grip_ring, grip_t, socket, stem
from shovel_kit import Shovel, along, curve2, dish, mirror, move, rot, scaled, smooth

VIOLET = ["#9B5DE5", "#8548D6", "#B07CF0", "#7A3FCC", "#A56BEA", "#8E50DD"]
PRISM = ["#F9A8DC", "#9FDDF8", "#FCEB8E", "#BFA8F8", "#A6F2CE", "#FFFFFF"]


def core(s, base, tip, r, col, cls="GlowA", flat=1.0, f=0.52):
    """A smaller glowing crystal inside a crystal."""
    b, t = Vector(base), Vector(tip)
    s.crystal(b.lerp(t, 0.14), b.lerp(t, 0.86), r * f, [col], cls, shoulder=0.6, base_r=0.8, flat=flat)


def t13():
    s = Shovel(13, "AmethystEdge", "Amethyst Edge", "Crystal Caverns")
    steel, steeld, violet, purple, gold, mint = "#9AA6BA", "#74809A", "#A66BEA", "#3A2A52", "#E8B93A", "#5FE3C8"
    s.plate(mirror([(0, 1.5), (0.5, 1.5), (0.68, 1.28), (0.68, 0.86), (0.4, 0.34), (0, 0)]), 0.2, steel, bevel=0.06, fn=dish(0.14))
    socket(s, 1.56, 0.82, "#B4BED0", r=0.2, y=-0.15)
    edge = [(0.6, 1.42), (0.7, 1.24), (0.7, 0.86), (0.42, 0.34), (0.02, -0.02)]
    for sd in (-1, 1):  # a dense frame of square crystals round the cutting edges
        for n, f in enumerate((0.04, 0.24, 0.44, 0.64, 0.84)):
            p, d = along(edge, f)
            s.box((sd * p.x, -0.04, p.y), (0.27, 0.3, 0.27), VIOLET[n % 3], "Body", bevel=0.045, mat=rot("Y", sd * math.degrees(math.atan2(d.x, d.y))))
    s.box((0, -0.04, -0.02), (0.27, 0.3, 0.27), VIOLET[0], "Body", bevel=0.045, mat=rot("Y", 45))
    s.box((0, -0.02, 1.58), (0.54, 0.46, 0.44), purple, bevel=0.06)
    s.box((0, -0.25, 1.58), (0.32, 0.07, 0.32), gold, bevel=0.025)
    s.box((0, -0.3, 1.58), (0.2, 0.07, 0.2), mint, "GlowB", bevel=0.025)
    band(s, 1.88, 0.12, gold)
    top = stem(s, 1.8, purple, 0.95)
    grip_t(s, top, purple, gold, gold, r=0.14)
    return s


def t14():
    s = Shovel(14, "ShardSpade", "Shard Spade", "Crystal Caverns")
    purple, gold, goldd, mint, glow = "#3A2A52", "#E8B93A", "#C9952A", "#5FE3C8", "#C9FFF2"
    s.crystal((0, 0, 1.5), (0, 0, -0.06), 0.66, VIOLET, "Gem", shoulder=0.6, base_r=0.84, flat=0.46)
    s.meta["Gem"]["alpha"] = 0.15
    core(s, (0, 0, 1.5), (0, 0, -0.06), 0.66, glow, flat=0.46)
    # a gold cup with two rounded claws that wrap down the sides of the crystal
    cup = [(0, 1.74), (0.44, 1.74)] + curve2([(0.66, 1.62), (0.78, 1.32), (0.76, 1.02), (0.64, 0.86)], 3) + curve2([(0.56, 1.04), (0.5, 1.26), (0.28, 1.34), (0, 1.22)], 3)
    s.plate(mirror(clean(cup)), 0.6, gold, bevel=0.09)
    s.box((0, -0.315, 1.44), (0.34, 0.06, 0.34), goldd, bevel=0.02, mat=rot("Y", 45))
    s.box((0, -0.35, 1.44), (0.21, 0.07, 0.21), mint, "GlowB", bevel=0.03, mat=rot("Y", 45))
    top = stem(s, 1.66, purple, 1.0)
    band(s, 1.82, 0.12, goldd)
    band(s, top - 0.12, 0.14, gold)
    grip_d(s, top, gold, purple, stem_col=gold)
    return s


def t15():
    s = Shovel(15, "GeodeCluster", "Geode Cluster", "Crystal Caverns")
    s.symmetric = False
    purple, gold, mint, glow = "#3A2A52", "#E8B93A", "#5FE3C8", "#C9FFF2"
    s.crystal((0, 0, 1.5), (0, 0, -0.1), 0.6, VIOLET, "Gem", shoulder=0.78, base_r=0.85, flat=0.62)
    s.meta["Gem"]["alpha"] = 0.25
    core(s, (0, 0, 1.5), (0, 0, -0.1), 0.6, glow, flat=0.62)
    shards = [((-0.3, 0.04, 1.32), (-1.16, 0.04, 0.72), 0.26), ((-0.2, -0.04, 1.1), (-0.88, -0.04, 0.04), 0.22),
              ((0.3, 0.04, 1.32), (1.1, 0.04, 0.88), 0.22), ((0.24, -0.04, 1.16), (1.0, -0.04, 0.4), 0.19), ((0.14, 0.05, 1.0), (0.62, 0.05, -0.06), 0.17)]
    for i, (base, tip, r) in enumerate(shards):
        s.crystal(base, tip, r, VIOLET[i:] + VIOLET[:i], "Gem", shoulder=0.74, base_r=0.8, flat=0.78)
        if i in (0, 2):
            core(s, base, tip, r, glow, flat=0.78)

    def hexagon(r):
        return [(r * math.sin(math.radians(a)), 1.58 + r * math.cos(math.radians(a))) for a in range(0, 360, 60)]

    s.plate(hexagon(0.52), 0.34, gold, bevel=0.04)
    s.plate(hexagon(0.42), 0.42, purple, bevel=0.04)
    s.box((0, -0.24, 1.58), (0.19, 0.07, 0.19), mint, "GlowB", bevel=0.025, mat=rot("Y", 45))
    for x, z in ((-0.21, 1.7), (0.21, 1.7), (0, 1.35)):
        s.box((x, -0.22, z), (0.08, 0.06, 0.08), gold, bevel=0.012)
    top = stem(s, 1.7, purple, 0.9)
    band(s, top - 0.12, 0.14, gold)
    s.tube([(0, 0, top - 0.02), (0, 0, top + 0.18)], 0.22, gold)
    s.crystal((0, 0, top + 0.1), (0, 0, top + 0.84), 0.38, VIOLET, "Gem", shoulder=0.48, base_r=0.72)
    return s


def t16():
    s = Shovel(16, "Jawbone", "Jawbone", "Dino Valley")
    bone, horn, hornd, amber = "#EDE6D0", "#5A4632", "#43331F", "#FF8A1E"
    # a bone blade with big blunt teeth down both edges, uneven like a real jaw
    half = [(0, 1.42), (0.46, 1.42), (0.72, 1.3), (0.8, 1.08), (0.64, 0.98), (0.78, 0.82), (0.72, 0.6), (0.54, 0.56), (0.62, 0.4), (0.52, 0.22),
            (0.36, 0.22), (0.4, 0.06), (0.26, -0.08), (0.14, -0.04), (0.1, -0.24), (0, -0.36)]
    s.plate(mirror(half), 0.22, bone, bevel=0.05)
    s.plate(mirror([(0, 1.56), (0.36, 1.56), (0.5, 1.12), (0.32, 0.4), (0, -0.06)]), 0.32, horn, bevel=0.06)
    s.plate([(0.15 * math.sin(math.radians(a)), 0.98 + 0.33 * math.cos(math.radians(a))) for a in range(0, 360, 30)], 0.4, amber, "GlowA", bevel=0.04)
    s.box((0, -0.15, 0.3), (0.07, 0.08, 0.6), amber, "GlowA", bevel=0.015)
    guard = smooth([(-0.68, -0.02, 1.4), (-0.42, -0.02, 1.68), (0, -0.02, 1.76), (0.42, -0.02, 1.68), (0.68, -0.02, 1.4)], 3)
    s.tube(guard, [0.04, 0.09, 0.13, 0.16, 0.18, 0.19, 0.195, 0.19, 0.18, 0.16, 0.13, 0.09, 0.04], hornd, n=8)
    s.tube([(0, 0, z) for z in (1.62, 1.78, 1.95, 2.45, 2.62, 2.75)], [0.19, 0.17, 0.135, 0.135, 0.17, 0.19], bone)
    s.tube([(x, 0, 2.9) for x in (-0.5, -0.4, -0.22, 0.22, 0.4, 0.5)], [0.15, 0.2, 0.14, 0.14, 0.2, 0.15], bone, n=10)
    for sd in (-1, 1):
        s.ball((sd * 0.52, 0, 2.9), 0.16, bone)
    s.grip_z = 2.2
    return s


def t17():
    s = Shovel(17, "AmberLeaf", "Amber Leaf", "Dino Valley")
    s.symmetric = False
    amber, leaf, vein, green, greenl, greend, brown, bone = "#F5A623", "#C98A1E", "#A26C12", "#46A441", "#5FBE52", "#2E7A2E", "#4A3A2A", "#EDE6D0"
    s.plate(mirror([(0, 1.45), (0.42, 1.45), (0.68, 1.2), (0.68, 0.56), (0, 0)]), 0.36, amber, "Clear", bevel=0.09)
    s.meta["Clear"]["alpha"] = 0.2
    # the fossil leaf, set into the front face so it always shows
    s.plate(mirror([(0, 1.06), (0.19, 0.94), (0.27, 0.72), (0.19, 0.5), (0, 0.36)]), 0.06, leaf, bevel=0.0, y=-0.165)
    s.box((0, -0.2, 0.72), (0.045, 0.03, 0.58), vein, bevel=0.0)
    for sd in (-1, 1):
        for z in (0.58, 0.76, 0.94):
            s.box((sd * 0.1, -0.2, z), (0.18, 0.03, 0.035), vein, bevel=0.0, mat=rot("Y", sd * 35))

    def frond(angle, L, w, col, y):
        half = [(0, L)]
        for f, k in ((0.86, 0.22), (0.72, 0.36), (0.58, 0.46), (0.44, 0.5), (0.3, 0.44), (0.16, 0.3)):
            half += [(w * k, L * f), (w * k * 0.72, L * (f - 0.05))]
        s.plate(mirror(half + [(0.06, 0.02), (0, 0)]), 0.08, col, bevel=0.02, mat=move(0, y, 1.5) @ rot("Y", angle))

    frond(-52, 0.9, 0.6, green, -0.25)
    frond(72, 0.84, 0.58, greenl, -0.34)
    frond(118, 0.64, 0.5, green, -0.43)
    s.tube([(0, 0, 1.4), (0, 0, 1.7)], 0.22, greend)
    top = stem(s, 1.62, brown, 1.0)
    grip_d(s, top, bone, brown)
    return s


def t18():
    s = Shovel(18, "Ribclaw", "Ribclaw", "Dino Valley")
    horn, amber, bone, green = "#5A4632", "#FF8A1E", "#EDE6D0", "#3F9A3C"

    def big(pts):
        return scaled(pts, 1.25, (0, 1.3))

    # two broad horn claws whose points curve in toward each other, with a narrow gap between them
    inner = curve2([(0.36, 0.2), (0.44, 0.55), (0.4, 0.85), (0.22, 1.02), (0, 1.06)], 3)
    half = [(0, 1.3), (0.36, 1.3)] + curve2([(0.74, 1.16), (1.0, 0.8), (0.98, 0.4), (0.76, 0.04), (0.5, -0.08)], 3) + inner
    s.plate(big(mirror(clean(half))), 0.28, horn, bevel=0.07)
    R = [(0.5, 0.02), (0.53, 0.25), (0.58, 0.56), (0.52, 0.9), (0.28, 1.12), (0, 1.18)]  # the glowing inner face of the claws
    R2 = [(0.35, 0.22), (0.43, 0.55), (0.39, 0.84), (0.21, 1.0), (0, 1.04)]
    lining = R + [(-x, z) for x, z in reversed(R[:-1])] + [(-x, z) for x, z in R2[:-1]] + list(reversed(R2))
    s.plate(big(lining), 0.35, amber, "GlowA", bevel=0.03)  # thicker than the horn, so it shows on the face
    s.plate([(0.12 * math.sin(math.radians(a)), 1.26 + 0.22 * math.cos(math.radians(a))) for a in range(0, 360, 30)], 0.37, amber, "GlowA", bevel=0.03)
    s.tube([(0, 0, 1.3), (0, 0, 2.2)], 0.17, bone)
    for z in (1.52, 1.7, 1.88, 2.06):  # ribs wrapped round the shaft
        for sd in (-1, 1):
            s.tube(smooth([(sd * 0.1, -0.15, z), (sd * 0.33, -0.19, z - 0.02), (sd * 0.43, -0.05, z - 0.1), (sd * 0.38, 0.12, z - 0.16)], 2), 0.075, bone, n=6)
    top = stem(s, 2.14, green, 0.7)
    grip_ring(s, top, bone)
    return s


def t19():
    s = Shovel(19, "Crackstone", "Crackstone", "Magma Core")
    s.symmetric = False
    obs, red, lava, basalt, basaltd = "#26242A", "#8E2F25", "#FF7A1A", "#5A5358", "#332E35"
    s.plate(mirror([(0, 1.36), (0.34, 1.36), (0.52, 1.3), (0.8, 1.66), (0.82, 1.05), (0.7, 0.56), (0.42, 0.14), (0, -0.1)]), 0.3, obs, bevel=0.08)
    cracks = [[(0, 1.24), (-0.04, 0.95), (0.05, 0.7), (-0.02, 0.42), (0.14, 0.18)], [(-0.04, 0.95), (-0.34, 1.0), (-0.64, 0.9)], [(0.05, 0.7), (0.36, 0.78), (0.66, 0.9)],
              [(-0.02, 0.42), (-0.26, 0.3), (-0.44, 0.42)], [(0.36, 0.78), (0.42, 0.5)], [(-0.34, 1.0), (-0.46, 1.24)], [(-0.26, 0.3), (-0.2, 0.12)]]
    for line in cracks:
        s.tube([(x, -0.15, z) for x, z in line], 0.036, lava, "GlowA", n=4)
    s.box((0, -0.02, 1.52), (0.6, 0.54, 0.5), red, bevel=0.09)
    s.plate(mirror([(0, 1.68), (0.1, 1.58), (0.1, 1.36), (0, 1.26)]), 0.6, lava, "GlowA", bevel=0.02, y=-0.02)
    for i in range(4):  # basalt column handle: four stacked segments
        z0 = 1.76 + i * 0.25
        if i % 2:
            s.tube([(0, 0, z0 - 0.03), (0, 0, z0 + 0.28)], 0.13, basalt, n=8)
        else:
            s.tube([(0, 0, z0), (0, 0, z0 + 0.25)], 0.19, basaltd, n=8)
    s.grip_z = 2.3
    grip_t(s, 2.76, basalt, basaltd, basaltd)
    return s


def t20():
    s = Shovel(20, "MagmaFin", "Magma Fin", "Magma Core")
    obs, red, redd, lava, tan, basalt = "#26242A", "#8E2F25", "#6E221B", "#FF7A1A", "#9A8068", "#38333A"
    full, c = mirror([(0, 1.5), (0.55, 1.5), (0.88, 1.32), (0.74, 1.12), (0.94, 0.95), (0.76, 0.7), (0.76, 0.48), (0.38, 0.14), (0, -0.06)]), (0, 0.9)
    full = scaled(full, 1.14, (0, 1.5))
    c = (0, 0.82)
    s.plate(full, 0.12, lava, "GlowA", bevel=0.035)
    s.plate(scaled(full, 0.82, c), 0.2, red, bevel=0.035)
    s.plate(scaled(full, 0.62, c), 0.28, obs, bevel=0.035)
    socket(s, 1.7, 0.86, redd, r=0.25, y=-0.2)
    s.tube([(0, 0, 1.48), (0, 0, 1.8)], 0.22, red)
    for sd in (-1, 1):  # horns on the collar
        path = smooth([(sd * 0.18, 0, 1.6), (sd * 0.54, 0, 1.54), (sd * 0.72, 0, 1.74), (sd * 0.64, 0, 2.04)], 3)
        s.tube(path, [0.12, 0.12, 0.12, 0.115, 0.105, 0.095, 0.08, 0.06, 0.04, 0.0], tan, n=8)
    top = stem(s, 1.74, basalt, 0.95)
    band(s, top - 0.16, 0.16, red)
    grip_d(s, top, basalt, "#4A4448")
    return s


def t21():
    s = Shovel(21, "MoltenHeart", "Molten Heart", "Magma Core")
    obs, red, lava, hot, spike, basalt = "#26242A", "#8E2F25", "#FF7A1A", "#FFF2C8", "#9A6E52", "#38333A"

    def big(pts):
        return scaled(pts, 1.15, (0, 1.5))

    # the split rock shell: two broad angular halves that meet in a point, open down the middle
    shell = [(0.14, 1.5), (0.52, 1.5), (0.8, 1.14), (0.78, 0.5), (0.5, 0.0), (0.06, -0.34), (0.2, 0.2), (0.36, 0.48), (0.38, 0.98), (0.26, 1.26)]
    for sd in (-1, 1):
        s.plate(big([(sd * x, z) for x, z in shell]), 0.5, obs, bevel=0.11)
    heart = mirror([(0, 1.36), (0.22, 1.2), (0.35, 0.8), (0.22, 0.4), (0, 0.1)])
    s.plate(big(heart), 0.34, lava, "GlowA", bevel=0.04)
    s.plate(big(scaled(heart, 0.6, (0, 0.76))), 0.38, hot, "GlowB", bevel=0.02)
    s.tube([(0, 0, 1.42), (0, 0, 1.66)], 0.4, red)
    for a in (-80, -40, 0, 40, 80, 130, 180, 230):  # a crown of spikes all the way round
        x, y = 0.4 * math.sin(math.radians(a)), -0.4 * math.cos(math.radians(a))
        s.tube([(x, y, 1.54), (x * 1.55, y * 1.55, 1.98)], [0.2, 0.0], spike, n=6)
    top = stem(s, 1.64, basalt, 1.0)
    band(s, top - 0.2, 0.16, red)
    grip_ring(s, top, basalt)
    return s


def t22():
    s = Shovel(22, "StarMetal", "Star Metal", "Beyond the Core")
    s.symmetric = False
    navy, navyd, cream, creamd, white = "#1E2A5E", "#161F47", "#F0E6CC", "#D8CBA8", "#FFFFFF"
    s.plate(mirror(clean([(0, 1.5), (0.6, 1.5)] + curve2([(0.76, 1.34), (0.76, 0.8), (0.52, 0.3), (0, -0.08)], 3))), 0.22, navy, bevel=0.065, fn=dish(0.1))
    for x, z in ((-0.3, 1.0), (0.12, 0.9), (0.36, 1.05), (-0.08, 0.6), (0.28, 0.62), (-0.36, 0.72), (0.05, 0.3), (-0.18, 0.38), (0.4, 0.8), (-0.5, 0.95), (0.18, 0.46), (-0.2, 0.82), (0.5, 0.56), (-0.02, 0.14)):
        s.box((x, -0.13 - 0.1 * x * x, z), (0.085, 0.04, 0.085), white, "GlowB", bevel=0.0, mat=rot("Y", 45))
    s.plate(mirror([(0, 1.84), (0.2, 1.8), (0.28, 1.6), (0.7, 1.5), (0.86, 1.3), (0.74, 1.14), (0.4, 1.24), (0.19, 0.98), (0, 0.84)]), 0.3, cream, bevel=0.06)
    s.ring((0, -0.15, 1.38), 0.16, 0.05, creamd, axis="Y", n=6, m=14, sx=0.75)
    s.plate([(0.09 * math.sin(math.radians(a)), 1.38 + 0.125 * math.cos(math.radians(a))) for a in range(0, 360, 30)], 0.3, navyd, bevel=0.02)
    top = stem(s, 1.76, navy, 0.95)
    grip_t(s, top, navy, cream, cream)
    for i, (x, z, d, col) in enumerate(((-0.96, 1.06, 0.3, cream), (-1.0, 0.7, 0.24, navy), (-0.78, 0.44, 0.19, navy), (0.9, 0.46, 0.28, cream), (0.84, 0.14, 0.3, navy), (0.56, -0.1, 0.18, navy))):
        s.box((x, 0, z), (d, d, d), col, "Float", bevel=0.03, mat=rot("Y", 20 + i * 31) @ rot("X", 15 + i * 23))
    return s


def t23():
    s = Shovel(23, "DawnBlade", "Dawn Blade", "Beyond the Core")
    navy, cream, light = "#1E2A5E", "#F0E6CC", "#FFF3B0"
    s.plate(mirror(clean([(0, 1.26), (0.58, 1.26)] + curve2([(0.68, 1.1), (0.68, 0.7), (0.44, 0.26), (0, -0.04)], 3))), 0.2, light, "GlowA", bevel=0.06)
    # a navy yoke over the top of the blade, its two arms ending in cream clamps on the blade's corners
    s.plate(mirror([(0, 1.74), (0.2, 1.74), (0.66, 1.44), (0.66, 1.2), (0.46, 1.2), (0.3, 1.34), (0, 1.0)]), 0.3, navy, bevel=0.06)
    socket(s, 1.74, 0.72, navy, r=0.23, y=-0.19)
    for sd in (-1, 1):
        s.box((sd * 0.66, 0, 1.22), (0.32, 0.4, 0.46), cream, bevel=0.07)
    s.tube([(0, 0, 1.5), (0, 0, 1.78)], 0.21, navy)
    band(s, 1.82, 0.12, cream)
    top = stem(s, 1.72, navy, 0.95)
    grip_d(s, top, cream, cream, stem_col=cream)
    return s


def t24():
    s = Shovel(24, "PrismCrown", "Prism Crown", "Beyond the Core")
    s.symmetric = False
    navy, cream, creamd = "#1E2A5E", "#F0E6CC", "#D8CBA8"
    s.crystal((0, 0, 1.5), (0, 0, -0.1), 0.72, PRISM, "Gem", shoulder=0.56, base_r=0.84, flat=0.46)
    s.meta["Gem"]["alpha"] = 0.1
    socket(s, 1.78, 0.9, cream, r=0.22, y=-0.35)
    s.box((0, -0.02, 1.5), (1.28, 0.68, 0.2), cream, bevel=0.055)
    s.tube([(0, 0, 1.5), (0, 0, 1.82)], 0.21, creamd)
    s.ring((0, 0, 1.76), 0.5, 0.08, "#F6E7A8", "Float", axis="Z", n=6, m=20, mat=move(0, 0, 1.76) @ rot("X", 14) @ move(0, 0, -1.76))
    shards = [((-0.96, 0, 1.4), (-1.1, 0, 1.0), 0.13), ((-1.0, 0, 0.76), (-0.86, 0, 0.38), 0.12), ((0.96, 0, 0.92), (1.1, 0, 0.52), 0.13), ((0.66, 0, 0.14), (0.96, 0, -0.04), 0.12)]
    for i, (base, tip, r) in enumerate(shards):
        s.crystal(base, tip, r, PRISM[i:] + PRISM[:i], "FloatGem", shoulder=0.5, base_r=0.8, back=0.13)
    top = stem(s, 1.74, navy, 0.95)
    c = grip_ring(s, top, cream)
    s.ring((0, 0, c), 0.36, 0.14, PRISM, "Gem", axis="Y", n=6, m=20, arc=(60, 120))
    return s


DESIGNS = [t13, t14, t15, t16, t17, t18, t19, t20, t21, t22, t23, t24]
