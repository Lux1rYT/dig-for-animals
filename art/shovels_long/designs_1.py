"""Dig for Animals: long shovels, batch 1. Eight of the 24, spread over the ladder, for Max's look check.

Each shovel takes one animal (or, for the starter, plain rust) and shows it the way the first set shows its themes:
in the shape of the blade and in the grip. Ids, luck and prices are the rows of GameConfig.Shovels.
Rules learned from three blind reviews: a blade about a third of the length, a real D or T grip on top (an ornament
there reads as a sceptre), and something of its own on the back of every blade, because in play the camera is behind
the player. Small things on a blade are placed with decal, stud and rib, which seat them on the blade's real face and
record them, so the build can test each one with the modelling skill's seating check; they get no outline shell.
"""
import math

import long_parts as P
import shovel_kit as K
from shovel_kit import curve2, mirror, move, rot, scaled, smooth


def t01():
    s = P.new(1, "RustySpade", "Rusty Spade", "Common", "#2B1A10", 1, 0)
    s.symmetric = False
    rust, rustd, steel, wood, woodd, cloth, clothd = "#C96A3B", "#9C4A2A", "#8A8D94", "#B9783E", "#8A5229", "#4A86D6", "#3566AE"  # a blue rag: the accent
    dish = P.dished(0.16)
    face = s.blade(P.spade(1.85, 2.3), 0.24, rust, bevel=0.08, front=dish, back=dish)
    P.neck(s, 2.3, steel, r=0.4, t=0.24)  # the ferrule
    P.socket(s, 2.6, 1.3, steel, r=0.3, y=-0.16)
    P.socket(s, 2.6, 1.6, steel, r=0.26, y=0.16)  # the same ridge down the back
    with P.details(s):
        for (x, z), r in (((0.44, 1.2), 0.2), ((-0.38, 0.62), 0.15)):  # rust blotches
            s.decal(P.ngon((x, z), r, 6, start=20), rustd, face, proud=0.025, bevel=0.0, name="blotch")
        s.decal(P.ngon((-0.4, 1.0), 0.2, 6, start=20), rustd, face, proud=0.025, bevel=0.0, back=True, name="back blotch")
    top = P.shaft(s, 2.8, 5.35, wood)
    P.band(s, 3.06, 0.14, woodd)
    P.wraps(s, 4.5, 3, (cloth, clothd))  # a rag tied round the handle
    P.grip_t(s, top, wood, woodd, woodd, w=1.15, r=0.17)
    return s


def t03():
    s = P.new(3, "CarrotDigger", "Carrot Digger", "Common", "#2E1A0B", 1.2, 130)
    s.symmetric = False
    orange, oranged, green, greend, wood, white, pink = "#F28C28", "#D46F17", "#5DB23A", "#3F8F2A", "#D8A86A", "#F7F3EA", "#F5A6B8"
    # the rabbit's shovel: a carrot for a blade, the rabbit's ears on the grip
    half = [(0, 2.35), (0.56, 2.35)] + curve2([(0.86, 2.12), (0.84, 1.45), (0.56, 0.66), (0.22, 0.11), (0, 0)], 3)
    face = s.blade(P.outline_of(half), 0.36, orange, bevel=0.08, front=P.domed(0.07), back=P.dished(0.07), centre=(0, 1.3))  # bevel 0.08: one size for every blade
    with P.details(s):  # the little creases of a carrot, front and back
        for x0, x1, z in ((-0.48, -0.08, 1.75), (0.1, 0.46, 1.25), (-0.28, 0.04, 0.72)):
            s.rib(face, [(x0, z), (x1, z)], 0.05, oranged, name="crease")
        for x0, x1, z in ((0.08, 0.48, 1.75), (-0.46, -0.1, 1.25), (-0.04, 0.28, 0.72)):
            s.rib(face, [(x0, z), (x1, z)], 0.05, oranged, back=True, name="back crease")
    P.neck(s, 2.35, green, r=0.5, t=0.36, h=0.45)  # where the leaves start
    for sd in (-1, 1):
        s.tube(smooth([(sd * 0.24, 0, 2.45), (sd * 0.6, 0, 2.76), (sd * 0.74, 0, 3.18)], 2), [0.16, 0.15, 0.13, 0.09, 0.0], greend, n=6)
    top = P.shaft(s, 2.65, 5.3, wood)
    P.band(s, 3.02, 0.14, greend)
    gtop = P.grip_t(s, top, green, greend, greend, w=1.2)  # a real grip, with the rabbit's ears standing on its bar
    ear = P.outline_of([(0, 1.2), (0.16, 1.0), (0.21, 0.58), (0.15, 0.15), (0, 0)])
    inner = P.outline_of([(0, 1.02), (0.08, 0.88), (0.11, 0.56), (0.07, 0.26), (0, 0.18)])
    for sd in (-1, 1):
        m = move(sd * 0.3, 0, gtop - 0.12) @ rot("Y", sd * 14)
        whole = s.plate(ear, 0.16, white, bevel=0.03, mat=m)
        with P.details(s, P.Faces(whole), "ear lining"):
            s.plate(inner, 0.06, pink, bevel=0.0, y=-0.08, mat=m)
    return s


def t05():
    s = P.new(5, "DuckBill", "Duck Foot", "Uncommon", "#2E1806", 1.5, 640)
    foot, footd, yellow, yellowd, claw, wood = "#F7941D", "#D9730B", "#FFD84A", "#E8B92E", "#5A2E08", "#C98B4B"
    # a duck's webbed foot for a blade: three toes, the web between them, the middle toe as the point
    dish = P.dished(0.08)
    half = [(0, 2.3), (0.3, 2.3), (0.36, 1.85), (0.56, 1.3), (0.84, 0.8), (0.92, 0.5), (0.8, 0.3), (0.62, 0.34), (0.42, 0.56), (0.26, 0.3), (0.12, 0.08), (0, 0)]
    face = s.blade(P.outline_of(half), 0.22, foot, bevel=0.08, front=dish, back=dish, centre=(0, 1.2))
    with P.details(s):
        for back in (False, True):  # the three toes as ridges from the ankle, on both sides
            for x1, z1 in ((0, 0.14), (0.74, 0.44), (-0.74, 0.44)):
                s.rib(face, [(0, 1.9), (x1 * 0.5, (1.9 + z1) / 2), (x1, z1)], [0.09, 0.075, 0.05], footd, back=back, name="toe")
        for x1, z1 in ((0, 0.1), (0.78, 0.36), (-0.78, 0.36)):
            s.stud(face, x1, z1, (0.07, 0.04, 0.09), claw, name="claw")
    s.ball((0, 0, 2.52), (0.48, 0.44, 0.38), yellow, u=8, v=5)  # the feathers at the top of the leg
    top = P.shaft(s, 2.7, 5.3, wood)
    P.band(s, 3.0, 0.16, yellowd, r=P.HR + 0.09)
    P.band(s, 4.9, 0.12, foot)
    P.grip_d(s, top, foot, yellow)
    return s


def t07():
    s = P.new(7, "TurtleShell", "Turtle Shell", "Uncommon", "#142612", 1.8, 3100)
    green, greenl, greend, tan, tand, wood = "#4FA24A", "#7CC96A", "#357C3A", "#E9D9A6", "#CDB97E", "#B9783E"
    half = [(0, 2.2), (0.5, 2.2)] + curve2([(0.9, 1.9), (1.02, 1.22), (0.82, 0.55), (0.4, 0.12), (0, 0)], 3)
    rim = P.outline_of(half)
    scutes = (((0, 1.18), 0.3), ((0, 1.78), 0.19), ((0, 0.6), 0.19), ((0.48, 1.5), 0.19), ((-0.48, 1.5), 0.19), ((0.48, 0.86), 0.19), ((-0.48, 0.86), 0.19))
    edge = P.Faces(s.plate(rim, 0.22, tan, bevel=0.08))  # the pale edge of the shell
    face = s.blade(scaled(rim, 0.86, about=(0, 1.15)), 0.36, green, bevel=0.08, y=-0.2, front=P.domed(0.2, 0.07, 1.15), centre=(0, 1.15))  # the shell, domed
    with P.details(s):
        for (x, z), r in scutes:
            s.decal(P.ngon((x, z), r, 6), greenl, face, proud=0.035, bevel=0.0, name="scute")
    with P.details(s, edge, "back shell"):  # the back shows the shell too, flat
        shell = P.Faces(s.plate(scaled(rim, 0.84, about=(0, 1.15)), 0.08, green, bevel=0.0, y=0.13))
    with P.details(s):
        for (x, z), r in scutes:
            s.seat(s.plate(P.ngon((x, z), r, 6), 0.05, greenl, bevel=0.0, y=0.18), shell, "back scute")
    for sd in (-1, 1):  # four flippers
        s.seat(s.ball((sd * 0.98, 0.0, 1.82), (0.24, 0.11, 0.19), greenl, u=5, v=3), edge, "flipper")
        s.seat(s.ball((sd * 0.82, 0.0, 0.5), (0.22, 0.11, 0.17), greenl, u=5, v=3), edge, "flipper")
    P.neck(s, 2.2, tand, r=0.44, t=0.3)
    top = P.shaft(s, 2.7, 5.3, wood)
    P.band(s, 3.05, 0.14, greend)
    P.band(s, 4.95, 0.12, greend)
    P.grip_ring(s, top, green, bar=greend)  # an O grip, round like the shell (a T grip made it the starter's twin at 64 px)
    return s


def t12():
    s = P.new(12, "SharkBite", "Shark Bite", "Rare", "#101B30", 3, 160000)
    s.symmetric = False  # the fin on the back leans one way
    blue, blued, white, black, grey, red, steel = "#5C8DBE", "#3F6C9C", "#F2F5F7", "#1B2430", "#AEBBC8", "#E24B3B", "#D3DCE6"
    dish = P.dished(0.12)
    half = [(0, 2.35)] + curve2([(0.5, 2.35), (0.84, 2.27), (0.96, 2.0), (0.97, 1.45), (0.72, 0.7), (0.34, 0.17), (0, 0)], 3)
    rim = P.outline_of(half)
    edge = s.blade(rim, 0.22, steel, bevel=0.08, front=dish, back=dish, centre=(0, 1.25), ring=0)  # a steel edge (its front is covered)
    face = s.blade(scaled(rim, 0.8, about=(0, 1.22)), 0.2, blue, bevel=0.05, y=-0.07, front=dish, back=dish, centre=(0, 1.25))  # the head, snout down
    with P.details(s):
        # the white jaw with a row of teeth along its top edge
        jaw = [(0, 0.9), (0.12, 1.12), (0.24, 0.9), (0.36, 1.12), (0.48, 0.92), (0.6, 1.14), (0.64, 0.82), (0.42, 0.48), (0.22, 0.22), (0, 0.1)]
        s.decal(scaled(mirror(jaw), 0.78, about=(0, 1.22)), white, face, proud=0.045, bevel=0.02, name="jaw")
        for sd in (-1, 1):
            s.stud(face, sd * 0.44, 1.66, (0.15, 0.06, 0.15), black, u=8, v=5, name="eye")
        # on the back: the fin that cuts the water
        s.decal([(-0.36, 0.85), (0.38, 0.85), (0.22, 1.3), (0.32, 1.9), (-0.06, 1.45)], blue, edge, proud=0.045, bevel=0.02, back=True, name="back fin")
    for sd in (-1, 1):  # a side fin each side, chunky and rounded like the blade: the outline is a shark's
        fin = [(sd * 0.78, 1.82), (sd * 1.22, 1.54), (sd * 1.52, 0.94), (sd * 0.8, 1.02)]  # ends in a point
        s.seat(s.blade(fin if sd > 0 else fin[::-1], 0.22, blue, bevel=0.08, centre=(sd * 1.08, 1.26)), edge, "side fin")
    P.neck(s, 2.35, blued, r=0.42, t=0.22)
    top = P.shaft(s, 2.75, 5.3, grey)
    P.band(s, 3.05, 0.14, red)
    P.band(s, 4.9, 0.12, red)
    P.grip_d(s, top, blue, blued)
    return s


def t14():
    s = P.new(14, "StagAntler", "Stag Antler", "Epic", "#22150D", 3.8, 770000)
    green, bronze, bronzed, bone, boned, wood, glow = "#3FA35C", "#D2A040", "#A87A26", "#EFE2C2", "#CDBB93", "#7A4B2A", "#FFE9A8"
    dish = P.dished(0.11)
    half = [(0, 2.35), (0.52, 2.35)] + curve2([(0.9, 2.05), (0.96, 1.38), (0.68, 0.62), (0.27, 0.14), (0, 0)], 3)
    rim = P.outline_of(half)
    edge = s.blade(rim, 0.2, bronze, bevel=0.08, front=dish, back=dish, centre=(0, 1.25), ring=0)  # a bronze edge (its front is covered)
    face = s.blade(scaled(rim, 0.84, about=(0, 1.25)), 0.16, green, bevel=0.05, y=-0.08, front=dish, back=dish, centre=(0, 1.25))

    def antlers(surface, col, cls, back):  # a pair of antlers drawn on a face of the blade
        for sd in (-1, 1):
            s.rib(surface, [(sd * 0.1, 0.72), (sd * 0.4, 1.05), (sd * 0.54, 1.5), (sd * 0.48, 1.9)], [0.07, 0.065, 0.055, 0.04], col, cls=cls, back=back, name="antler")
            s.rib(surface, [(sd * 0.4, 1.05), (sd * 0.68, 1.22)], [0.055, 0.035], col, cls=cls, n=4, back=back, name="tine")
            s.rib(surface, [(sd * 0.54, 1.5), (sd * 0.28, 1.72)], [0.05, 0.03], col, cls=cls, n=4, back=back, name="tine")
        s.rib(surface, [(-0.1, 0.72), (0, 0.6), (0.1, 0.72)], 0.07, col, cls=cls, back=back, name="antler base")

    with P.details(s):
        antlers(face, glow, "Glow", False)  # in light on the front
        antlers(edge, bone, "Body", True)  # in bone on the back
    P.neck(s, 2.35, bronzed, r=0.42, t=0.2)
    P.socket(s, 2.7, 2.02, bronzed, r=0.24, y=-0.18)
    P.band(s, 2.98, 0.18, bone, r=0.43)  # the ruff
    P.band(s, 3.16, 0.12, boned, r=0.38)
    top = P.shaft(s, 2.8, 5.3, wood)
    P.band(s, 4.9, 0.12, bronze)
    # a D grip of bone, with an antler growing from each corner
    P.grip_d(s, top, bone, bronze, w=1.2, h=0.95, r=0.16)
    for sd in (-1, 1):
        tine = smooth([(sd * 0.6, 0, top + 0.72), (sd * 0.98, 0, top + 0.86), (sd * 1.1, 0, top + 1.38)], 2)
        s.tube(tine, P.taper(0.14, 0.07, len(tine)), bone, n=5)
        low = smooth([(sd * 0.92, 0, top + 0.86), (sd * 1.3, 0, top + 0.9), (sd * 1.42, 0, top + 1.18)], 2)
        s.tube(low, P.taper(0.1, 0.06, len(low)), boned, n=5)
    return s


def t21():
    s = P.new(21, "KrakensGrasp", "Kraken's Grasp", "Mythic", "#1A1033", 7, 190000000)
    sea, sead, purple, purplel, pink, eye, cyan, dark, sand, sandd = "#2A86C8", "#1D5F96", "#9B5DE5", "#B98AF0", "#F7B2E0", "#F6F35A", "#63EFE1", "#1B1430", "#EBDDB5", "#CDBB8E"
    dish = P.dished(0.11)
    # the squid's two fins stand out at the top of the blade
    half = [(0, 2.35), (0.5, 2.35), (1.0, 2.32), (1.22, 2.1)] + curve2([(1.0, 1.72), (0.94, 1.0), (0.56, 0.4), (0, 0)], 3)
    face = s.blade(P.outline_of(half), 0.26, sea, bevel=0.08, front=dish, back=dish, centre=(0, 1.3))
    # the kraken's eye in the middle of the blade, an arm down each side of it
    ball = s.stud(face, 0, 1.5, (0.4, 0.1, 0.29), eye, cls="Glow", u=8, v=5, name="eye")
    y0 = face(0, 1.5)
    path = ((0.34, 2.2), (0.74, 1.72), (0.76, 1.08), (0.5, 0.66), (0.26, 0.74))
    with P.details(s):
        s.seat(s.ball((0, y0 - 0.09, 1.5), (0.075, 0.035, 0.23), dark, u=6, v=4), ball, "pupil")
        with P.details(s, face, "eye lid"):
            s.ring((0, y0 - 0.01, 1.5), 0.32, 0.07, sead, axis="Y", n=5, m=16, sx=1.36)
        for back in (False, True):
            where = face.back if back else face
            for sd in (-1, 1):
                arm = s.rib(face, [(sd * x, z) for x, z in path], (0.14, 0.06), purple, lift=0.05, back=back, k=2, name="arm")
                for x, z, lift in ((0.62, 1.94, 0.17), (0.78, 1.4, 0.17), (0.64, 0.86, 0.16)) + (() if back else ((0.36, 0.7, 0.14),)):
                    at = (sd * x, where(sd * x, z) + (lift if back else -lift), z)
                    # suckers: pink on the back, glowing on the front
                    s.seat(s.ball(at, 0.06, pink if back else cyan, cls="Body" if back else "GlowB", u=5, v=3), arm, "sucker")
    P.neck(s, 2.35, sead, r=0.42, t=0.26)
    top = P.shaft(s, 2.7, 5.3, sand)
    P.band(s, 3.05, 0.14, purple)
    P.band(s, 4.9, 0.12, sandd)
    P.grip_d(s, top, purple, purplel, w=1.25, h=0.95, r=0.17)  # the grip: two arms and a bar
    for sd in (-1, 1):  # each arm ends in a curl past the bar
        curl = smooth([(sd * 0.66, 0, top + 0.95), (sd * 0.98, 0, top + 1.08), (sd * 1.08, 0, top + 0.82), (sd * 0.9, 0, top + 0.68)], 2)
        s.tube(curl, P.taper(0.15, 0.07, len(curl)), purple, n=5)
    with P.details(s):
        for sd in (-1, 1):
            for x, z in ((0.5, top + 0.42), (0.62, top + 0.7)):
                s.ball((sd * x, -0.17, z), 0.06, pink, u=5, v=3)
    return s


def t24():
    s = P.new(24, "WildCrown", "Wild Crown", "Secret", "#1F1230", 10, 2000000000)
    gold, goldd, velvet, velvetd, pearl, paw, jewel = "#F4C534", "#C9951B", "#8A4FD8", "#5B2FA0", "#FFF2DE", "#FFF6DC", "#FF5FC8"
    rainbow = ["#FF7A9E", "#FFE95E", "#6CC4FF"]
    # gold, pearl white and purple: a gold spade with pearl faces; on each face a rainbow arched over a big paw print
    # (neon purple on the front, gold on the back; inside a round badge it read as an eye). The crown is on the grip: on the blade it merged
    # with the gold blade into one shape at thumbnail size, and its band cut into the blade's shoulders.
    rim = P.spade(1.95, 2.35)
    blade = s.blade(rim, 0.24, gold, bevel=0.08, centre=(0, 1.25))  # flat, so the plates on it lie flush
    inner = scaled(rim, 0.86, about=(0, 1.22))  # an inset of the spade crosses itself at the tip
    cz = 1.05
    toes = ((-0.3, cz + 0.2), (-0.11, cz + 0.36), (0.11, cz + 0.36), (0.3, cz + 0.2))
    lift = 0.03  # how far the pearl face stands out of the gold

    def over(x, z):  # the pearl face's front surface
        return blade(x, z) - lift

    over.back = lambda x, z: blade.back(x, z) + lift

    def arch(r0, r1):  # one band of the rainbow: an arc over the paw
        return [(r1 * math.cos(math.radians(a)), cz + r1 * math.sin(math.radians(a))) for a in range(20, 161, 28)] +                [(r0 * math.cos(math.radians(a)), cz + r0 * math.sin(math.radians(a))) for a in range(160, 19, -28)]

    with P.details(s):
        for back in (False, True):
            face = s.decal(inner, pearl, blade, proud=lift, sink=0.02, bevel=0.0, back=back, name="pearl face")
            for i, col in enumerate(rainbow):
                s.decal(arch(0.76 - i * 0.1, 0.86 - i * 0.1), col, over, proud=0.03, sink=0.015, bevel=0.0, back=back, name="rainbow", on=face)
            colour, cls = (gold, "Body") if back else (velvet, "Glow")
            s.stud(over, 0, cz - 0.1, (0.3, 0.06, 0.24), colour, cls=cls, lift=0.01, back=back, name="paw", on=face)
            for x, z in toes:
                s.stud(over, x, z, (0.1, 0.05, 0.12), colour, cls=cls, lift=0.01, back=back, name="toe", on=face)
    P.neck(s, 2.35, gold, r=0.42, t=0.24)
    top = P.shaft(s, 2.75, 5.3, velvet)
    P.band(s, 3.05, 0.12, gold)
    P.band(s, 4.6, 0.12, gold)
    P.band(s, 4.9, 0.12, goldd)
    # the grip wears the crown: three round-tipped points stand on the D grip's bar, a jewel set in the bar
    P.grip_d(s, top, gold, goldd, w=1.25, h=0.95, r=0.16)
    bar = top + 0.95
    for x, h in ((-0.46, 0.46), (0.0, 0.62), (0.46, 0.46)):  # tall enough to read as a crown at thumbnail size
        tip = (x * 1.2, 0, bar + h)
        s.tube([(x, 0, bar + 0.05), tip], [0.17, 0.065], gold, n=6)
        s.ball(tip, 0.095, gold, u=6, v=3)
    for y in (-0.2, 0.2):
        s.ball((0, y, bar), (0.13, 0.07, 0.13), jewel, cls="Glow2", u=8, v=4)
    return s


DESIGNS = [t01, t03, t05, t07, t12, t14, t21, t24]
