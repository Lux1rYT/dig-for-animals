"""Dig for Animals: long shovels, batch 2: the other 16 of the 24 (tiers 2, 4, 6, 8 to 11, 13, 15 to 20, 22, 23).

Same kit and rules as batch 1 (designs_1.py, approved by Max on 2026-12-02: "Yes, build all 24"), plus what the
modelling skill's rubric asked for on batch 1: blades and grips vary across the set (square scoop, round face, paw
with claws, paddle, square spade, striped body, feathered wing, chest, beaked, icicle-fanged, scalloped blades; T, D,
O, knob, bone, dipper, crook, oval loop, crescent and zigzag grips), so the shovels do not share an outline at
thumbnail size. Wide flat decals sit only on flat blades: on a dished face a straight decal edge leaves the curve in
its middle. Glow only from Epic up, floating pieces only from Legendary up.
"""
import math

import long_parts as P
import shovel_kit as K
from shovel_kit import curve2, mirror, move, rot, scaled, smooth


def side(top, pts, bottom=None, k=3):
    """A half outline: the top centre, then the right side rounded through pts, then the bottom centre."""
    return [(0, top)] + curve2(pts, k) + ([(0, bottom)] if bottom is not None else [])


def ellipse(c, rx, rz, n=12, tilt=0.0):
    t = math.radians(tilt)
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n
        x, z = rx * math.cos(a), rz * math.sin(a)
        out.append((c[0] + x * math.cos(t) - z * math.sin(t), c[1] + x * math.sin(t) + z * math.cos(t)))
    return out


def on_ball(c, r, x, z, front=True):
    """The y of an ellipsoid's surface at (x, z), front (toward -Y) or back."""
    q = max(1 - ((x - c[0]) / r[0]) ** 2 - ((z - c[2]) / r[2]) ** 2, 0.0)
    return c[1] - r[1] * math.sqrt(q) if front else c[1] + r[1] * math.sqrt(q)


def kite(base, tip, w, inner=None):
    """A four-point tuft from base to tip, w wide at the base; inner is the point behind the base."""
    bx, bz = base
    tx, tz = tip
    dx, dz = tx - bx, tz - bz
    n = math.hypot(dx, dz) or 1.0
    px, pz = -dz / n * w, dx / n * w
    ix, iz = inner if inner else (bx - dx * 0.35, bz - dz * 0.35)
    return [(bx + px, bz + pz), (tx, tz), (bx - px, bz - pz), (ix, iz)]


def coin(s, x, y, z, turn, col):
    """A gold coin that floats round the handle (the game turns Float pieces round the grip)."""
    m = move(x, y, z) @ rot("Z", turn) @ rot("X", 25)
    s.tube([(0, -0.04, 0), (0, 0.04, 0)], 0.17, col, cls="Float", n=8, mat=m)


# ---------------------------------------------------------------------------------------------------------- Common

def t02():
    s = P.new(2, "SandboxScoop", "Sandbox Scoop", "Common", "#3A1410", 1.1, 60)
    red, yellow, yellowd, blue, blued, crab, crabd, eye, star = "#F2473F", "#FFD23F", "#E8B52A", "#3E8EF0", "#2A6CC4", "#FF7A3D", "#E0582A", "#22232B", "#FFC83D"
    # a kid's sandbox scoop grown up: a red square scoop with raised sides, a yellow pole, a blue O grip, and a little
    # crab that came along from the sandbox; a starfish on the back
    dish = P.dished(0.22)
    out = P.outline_of(side(2.25, [(0.6, 2.25), (0.84, 2.16), (0.92, 1.9), (0.92, 0.45), (0.86, 0.1), (0.66, 0.0)], bottom=0.0))
    face = s.blade(out, 0.24, red, bevel=0.08, front=dish, back=dish, centre=(0, 1.1))
    with P.details(s):
        body = s.stud(face, 0, 1.45, (0.26, 0.09, 0.18), crab, u=8, v=5, name="crab")
        cy = face(0, 1.45)
        for sd in (-1, 1):
            s.seat(s.ball((sd * 0.09, on_ball((0, cy, 1.45), (0.26, 0.09, 0.18), sd * 0.09, 1.58), 1.58), 0.055, eye, u=6, v=4), body, "crab eye")
            s.rib(face, [(sd * 0.2, 1.5), (sd * 0.36, 1.62)], 0.045, crabd, n=5, lift=0.02, name="crab arm")
            s.stud(face, sd * 0.42, 1.68, (0.12, 0.07, 0.1), crab, name="crab claw")
            for dz in (0.0, -0.12):
                s.rib(face, [(sd * 0.2, 1.42 + dz), (sd * 0.38, 1.34 + dz)], 0.032, crabd, n=4, name="crab leg")
        star_pts = [((0.34 if i % 2 == 0 else 0.15) * math.cos(math.radians(90 + 36 * i)), 1.25 + (0.34 if i % 2 == 0 else 0.15) * math.sin(math.radians(90 + 36 * i))) for i in range(10)]
        s.decal(star_pts, star, face, proud=0.04, bevel=0.0, back=True, name="starfish")
    P.neck(s, 2.25, yellowd, r=0.4, t=0.24)
    top = P.shaft(s, 2.7, 5.3, yellow)
    P.band(s, 3.05, 0.12, blue)
    P.band(s, 4.9, 0.12, blue)
    P.grip_ring(s, top, blue, bar=blued)
    return s


def grip_bone(s, z, col, cold, w=1.15, r=0.12):
    """A dog bone for a grip: a bar with two knobs at each end. Returns the top."""
    s.tube([(0, 0, z - 0.26), (0, 0, z + 0.2)], P.HR + 0.04, cold, n=P.SIDES)
    zb = z + 0.3
    s.tube([(-w / 2, 0, zb), (w / 2, 0, zb)], r, col, n=P.SIDES)
    for sd in (-1, 1):
        for dz in (-0.09, 0.09):
            s.ball((sd * w / 2, 0, zb + dz), 0.13, col, u=6, v=4)
    return zb + 0.22


def t04():
    s = P.new(4, "BoneDigger", "Bone Digger", "Common", "#2E1A0B", 1.35, 290)
    tan, tand, brown, red, gold, bone, boned, nose, wood, pink, muzzle = "#D9A066", "#B87D45", "#7A4A2A", "#E5383B", "#F4C534", "#F6ECD8", "#DCCBA8", "#2B2118", "#A8693A", "#FF8FA3", "#F3D2A8"
    # a dog: the blade is its face (eyes, a muzzle with a nose and its tongue out), floppy ears hang over the
    # shoulders, a red collar with a gold tag, a dog bone for a grip and a bone drawn on the back
    dish = P.dished(0.12)
    out = P.outline_of(side(2.25, [(0.55, 2.25), (0.82, 2.14), (0.88, 1.75), (0.8, 0.95), (0.56, 0.32), (0.24, 0.04), (0, 0)]))
    face = s.blade(out, 0.24, tan, bevel=0.08, front=dish, back=dish, centre=(0, 1.15))
    for sd in (-1, 1):  # floppy ears hanging over the shoulders
        ear = [(sd * x, z) for x, z in curve2([(0.5, 2.3), (0.86, 2.24), (1.06, 1.94), (1.1, 1.4), (0.96, 1.14), (0.8, 1.42), (0.62, 1.96)], 2)]
        s.seat(s.blade(ear if sd > 0 else ear[::-1], 0.18, brown, bevel=0.07, y=0.08, centre=(sd * 0.86, 1.75)), face, "ear")
    with P.details(s):
        for sd in (-1, 1):
            s.stud(face, sd * 0.32, 1.78, (0.09, 0.05, 0.1), nose, name="eye")
        snout = s.stud(face, 0, 1.3, (0.34, 0.08, 0.24), muzzle, name="muzzle")
        mc = (0, face(0, 1.3), 1.3)
        s.seat(s.ball((0, on_ball(mc, (0.34, 0.08, 0.24), 0, 1.44), 1.44), (0.13, 0.06, 0.09), nose, u=6, v=4), snout, "nose")
        s.seat(s.ball((0, on_ball(mc, (0.34, 0.08, 0.24), 0, 1.1) - 0.01, 1.0), (0.1, 0.05, 0.15), pink, u=6, v=4), snout, "tongue")
        s.rib(face, [(-0.26, 1.2), (0.26, 1.2)], 0.07, bone, back=True, name="back bone")
        for sd in (-1, 1):
            for dz in (-0.07, 0.07):
                s.stud(face, sd * 0.3, 1.2 + dz, (0.08, 0.05, 0.08), bone, u=5, v=3, back=True, name="bone knob")
    P.neck(s, 2.25, tand, r=0.4, t=0.24)
    collar = s.tube([(0, 0, 2.5), (0, 0, 2.66)], 0.47, red, n=10)
    s.seat(s.plate(P.ngon((0, 2.44), 0.12, 10), 0.05, gold, bevel=0.0, y=-0.47), P.Faces(collar), "tag")
    top = P.shaft(s, 2.75, 5.3, wood)
    P.band(s, 4.9, 0.12, red)
    grip_bone(s, top, bone, boned)
    return s


# -------------------------------------------------------------------------------------------------------- Uncommon

def t06():
    s = P.new(6, "MoleClaw", "Mole Claw", "Uncommon", "#2A1A14", 1.65, 1400)
    fur, furd, palm, claw, nose, eye, wood = "#8A6F63", "#6B544A", "#F2A7A0", "#F6E9CB", "#FF8FA3", "#22232B", "#B9783E"
    # a mole's digging paw for a blade: a pink palm, five big claws for the cutting edge; the mole itself is the knob
    # on top, its pink paws hugging it
    dish = P.dished(0.1)
    out = P.outline_of(side(2.2, [(0.52, 2.2), (0.86, 2.08), (0.98, 1.72), (0.96, 1.16), (0.84, 0.86), (0.5, 0.68), (0, 0.64)]))
    face = s.blade(out, 0.26, fur, bevel=0.08, front=dish, back=dish, centre=(0, 1.4))
    for x, zt in ((-0.62, 0.22), (-0.31, 0.08), (0.0, 0.0), (0.31, 0.08), (0.62, 0.22)):
        c = s.tube([(x, 0, 0.94), (x * 1.04, -0.04, 0.5), (x * 1.08, -0.1, zt)], [0.15, 0.11, 0.02], claw, n=6)
        s.seat(c, face, "claw")
    with P.details(s):
        s.decal(ellipse((0, 1.36), 0.46, 0.34, 14), palm, face, proud=0.035, bevel=0.0, name="palm")
        for x, z in ((-0.5, 1.92), (-0.17, 2.0), (0.17, 2.0), (0.5, 1.92)):
            s.stud(face, x, z, (0.11, 0.05, 0.1), palm, name="finger pad")
        for x in (-0.45, 0.0, 0.45):  # fur on the back of the paw
            s.rib(face, [(x * 1.18, 1.92), (x, 1.5), (x * 0.9, 1.04)], (0.045, 0.03), furd, back=True, name="fur", k=2)
    P.neck(s, 2.2, furd, r=0.44, t=0.26)
    top = P.shaft(s, 2.7, 5.3, wood)
    P.band(s, 3.05, 0.12, furd)
    s.tube([(0, 0, top - 0.26), (0, 0, top + 0.12)], P.HR + 0.04, furd, n=P.SIDES)
    hc, hr = (0, 0, top + 0.42), (0.38, 0.34, 0.34)
    head = P.Faces(s.ball(hc, hr, fur, u=10, v=6))
    s.seat(s.ball((0, on_ball(hc, hr, 0, top + 0.34) - 0.03, top + 0.34), (0.12, 0.1, 0.1), nose, u=8, v=5), head, "snout")
    with P.details(s):
        for sd in (-1, 1):
            s.seat(s.ball((sd * 0.15, on_ball(hc, hr, sd * 0.15, top + 0.5), top + 0.5), 0.045, eye, u=6, v=4), head, "eye")
            s.seat(s.ball((sd * 0.26, on_ball(hc, hr, sd * 0.26, top + 0.24) - 0.03, top + 0.24), (0.1, 0.06, 0.07), palm, u=6, v=4), head, "paw")
    return s


def t08():
    s = P.new(8, "BeaverPaddle", "Beaver Paddle", "Uncommon", "#24150C", 2, 6800)
    s.symmetric = False  # the twig on the pole
    tail, taild, fur, furd, teeth, eye, nose, log, logd, logl, leaf = "#5E3D2B", "#3F2618", "#C8792F", "#A85F22", "#FFF6E0", "#22232B", "#3A2418", "#9A6B43", "#7A5232", "#D8B07E", "#5DB23A"
    # a beaver: its flat scaly tail is the blade, its head with two buck teeth is the collar, a gnawed log is the pole
    # (a twig still on it) and a log is the T grip
    out = P.outline_of(side(2.3, [(0.46, 2.3), (0.8, 2.12), (0.94, 1.6), (0.92, 0.72), (0.74, 0.18), (0.4, 0.0)], bottom=0.0))
    face = s.blade(out, 0.24, tail, bevel=0.08, centre=(0, 1.15))  # flat: the scales are flat plates
    with P.details(s):
        for row, z in enumerate((0.5, 0.92, 1.34, 1.76)):
            for x in ((-0.5, 0.0, 0.5) if row % 2 == 0 else (-0.25, 0.25)):
                for back in (False, True):
                    s.decal([(x, z + 0.17), (x + 0.2, z), (x, z - 0.17), (x - 0.2, z)], taild, face, proud=0.03, bevel=0.0, back=back, name="scale")
    hc, hr = (0, 0, 2.6), (0.56, 0.5, 0.44)
    head = P.Faces(s.ball(hc, hr, fur, u=10, v=6))
    s.seat(head, face, "head")
    for sd in (-1, 1):
        s.seat(s.ball((sd * 0.34, 0, 2.9), (0.14, 0.09, 0.13), furd, u=6, v=4), head, "ear")
        s.seat(s.box((sd * 0.07, -0.38, 2.24), (0.12, 0.1, 0.24), teeth, bevel=0.025), head, "tooth")
    with P.details(s):
        for sd in (-1, 1):
            s.seat(s.ball((sd * 0.22, on_ball(hc, hr, sd * 0.22, 2.72), 2.72), 0.065, eye, u=6, v=4), head, "eye")
        s.seat(s.ball((0, on_ball(hc, hr, 0, 2.5), 2.5), (0.12, 0.07, 0.08), nose, u=6, v=4), head, "nose")
    top = P.shaft(s, 2.9, 5.3, log)
    P.band(s, 3.12, 0.1, logd, r=P.HR + 0.05)
    P.band(s, 4.75, 0.1, logd, r=P.HR + 0.05)
    twig = smooth([(0.2, 0, 4.55), (0.5, 0, 4.72), (0.72, 0, 4.98)], 2)
    s.tube(twig, P.taper(0.06, 0.03, len(twig)), logd, n=5)
    s.plate(P.outline_of([(0, 0.42), (0.11, 0.3), (0.12, 0.12), (0, 0)]), 0.05, leaf, bevel=0.0, mat=move(0.7, 0, 4.94) @ rot("Y", 35))
    P.grip_t(s, top, log, logl, logd, w=1.3, r=0.2)
    return s


# ------------------------------------------------------------------------------------------------------------ Rare

def t09():
    s = P.new(9, "FieldSpade", "Field Spade", "Rare", "#1E2633", 2.25, 15000)
    s.symmetric = False  # the helmet hangs on one side
    steel, steeld, brass, brassd, leather, leatherd, helmet, helmetd, hatband, dial, needle = "#AEBBCB", "#8796AA", "#D9A441", "#B07E2A", "#8B5A32", "#6B4224", "#E9DDB0", "#CDBE8C", "#6B4224", "#F4F1E6", "#E24B3B"
    # an explorer's border spade, straight out of the dig journal: a square steel blade with a brass step across its
    # top and brass rivets, a brass compass on the collar, a leather-wrapped pole and a pith helmet hung on the D grip
    out = P.outline_of(side(2.3, [(0.58, 2.3), (0.8, 2.24), (0.86, 2.02)], k=2) + [(0.82, 0.24), (0.72, 0.04), (0.58, 0.0), (0, 0)])
    face = s.blade(out, 0.22, steel, bevel=0.08, centre=(0, 1.15))
    with P.details(s):
        for back in (False, True):
            step = s.decal([(-0.7, 2.18), (0.7, 2.18), (0.7, 1.96), (-0.7, 1.96)], brass, face, proud=0.04, bevel=0.0, back=back, name="step")
            for x in (-0.48, 0.0, 0.48):
                s.stud(face, x, 2.07, 0.05, brassd, lift=0.04, back=back, name="rivet", on=step)
            edge = K.decollinear(K.dedupe(P.clip_band(scaled(out, 0.9, about=(0, 1.15)), 0.14, 0.34)))
            s.decal(edge, steeld, face, proud=0.03, bevel=0.0, back=back, name="cutting edge")
    P.neck(s, 2.3, leatherd, r=0.42, t=0.22)
    compass = s.tube([(0, -0.34, 2.62), (0, -0.5, 2.62)], 0.2, brass, n=12)
    with P.details(s, P.Faces(compass), "compass face"):
        s.tube([(0, -0.49, 2.62), (0, -0.53, 2.62)], 0.15, dial, n=12)
        s.tube([(0, -0.545, 2.52), (0, -0.545, 2.72)], [0.035, 0.0], needle, n=4)
    top = P.shaft(s, 2.75, 5.3, leather)
    P.band(s, 3.05, 0.12, brass)
    P.wraps(s, 4.45, 4, (leatherd, leather), step=0.12)
    P.band(s, 5.0, 0.12, brass)
    P.grip_d(s, top, brass, leatherd)
    s.tube([(0.6, 0, top + 0.86), (0.82, 0, top + 0.6)], 0.03, hatband, n=4)  # the strap the helmet hangs by
    m = move(0.96, 0, top + 0.44) @ rot("Y", -22)
    s.ball((0, 0, 0.1), (0.32, 0.29, 0.26), helmet, u=8, v=5, mat=m)
    s.ball((0, 0, 0.0), (0.5, 0.44, 0.05), helmetd, u=10, v=3, mat=m)
    s.ring((0, 0, 0.06), 0.32, 0.035, hatband, axis="Z", n=4, m=12, mat=m)
    return s


def t10():
    s = P.new(10, "BumbleDipper", "Bumble Dipper", "Rare", "#1E1A10", 2.5, 33000)
    yellow, black, wing, honey, honeyd, wood = "#FFD21F", "#2B2B33", "#DDF2FF", "#F5A623", "#D9820F", "#C98B4B"
    # a bee: a striped body for a blade ending in its stinger, two clear wings at its shoulders, honey dripping from
    # the collar, a honey dipper for a grip with two antennae
    out = P.outline_of(side(2.3, [(0.5, 2.3), (0.82, 2.08), (0.92, 1.55), (0.78, 0.84), (0.46, 0.34), (0.18, 0.1), (0, 0)]))
    face = s.blade(out, 0.26, yellow, bevel=0.08, centre=(0, 1.2))  # flat: wide stripes lie on it
    inner = scaled(out, 0.94, about=(0, 1.2))
    with P.details(s):
        for z0, z1 in ((0.0, 0.42), (0.78, 1.08), (1.42, 1.72)):
            strip = K.decollinear(K.dedupe(P.clip_band(inner, z0, z1)))
            for back in (False, True):
                s.decal(strip, black, face, proud=0.03, bevel=0.0, back=back, name="stripe")
    for sd in (-1, 1):
        w = [(sd * 0.6, 2.05), (sd * 0.98, 2.5), (sd * 1.42, 2.78), (sd * 1.62, 2.52), (sd * 1.4, 2.12), (sd * 0.92, 1.86)]
        s.seat(s.blade(w if sd > 0 else w[::-1], 0.08, wing, cls="Clear", bevel=0.03, y=0.06, centre=(sd * 1.1, 2.3)), face, "wing")
    P.neck(s, 2.3, honeyd, r=0.44, t=0.26)
    for x, z1 in ((-0.26, 2.04), (0.0, 1.8), (0.26, 2.04)):  # honey dripping off the collar
        y = -0.3 if abs(x) < 0.2 else -0.26
        s.tube([(x, y + 0.06, 2.5), (x, y, 2.25), (x, y, z1 + 0.08)], [0.09, 0.07, 0.07], honey, n=6)
        s.ball((x, y, z1 + 0.06), 0.1, honey, u=5, v=3)
    top = P.shaft(s, 2.75, 5.3, wood)
    P.band(s, 3.05, 0.12, black)
    P.band(s, 4.9, 0.12, black)
    s.tube([(0, 0, top - 0.26), (0, 0, top + 0.12)], P.HR + 0.04, wood, n=P.SIDES)
    zs = [top + 0.1 + 0.11 * i for i in range(8)]
    s.tube([(0, 0, z) for z in zs], [0.2, 0.34, 0.26, 0.4, 0.3, 0.38, 0.28, 0.16], honey, n=10)  # the dipper
    tz = zs[-1]
    for sd in (-1, 1):
        ant = smooth([(sd * 0.08, 0, tz - 0.05), (sd * 0.22, 0, tz + 0.3), (sd * 0.42, 0, tz + 0.5)], 2)
        s.tube(ant, 0.035, black, n=5)
        s.ball((sd * 0.42, 0, tz + 0.52), 0.07, black, u=6, v=4)
    return s


def t11():
    s = P.new(11, "Flamingo", "Flamingo", "Rare", "#3A1022", 2.75, 72000)
    s.symmetric = False  # the head looks one way
    pink, pinkd, pinkl, black, white, beak, eye = "#FF7FB0", "#E0508A", "#FFB3D1", "#2B2B33", "#FFF4EA", "#FFE6C8", "#22232B"
    # a flamingo: its pink wing is the blade (dark feathers along the lower edge, a black tip), its long neck is the
    # pole and its head and hooked beak make the crook of the grip
    feather = [(0, 2.3), (0.5, 2.3), (0.8, 2.12), (0.92, 1.74), (0.88, 1.32), (0.94, 1.08), (0.8, 0.84), (0.78, 0.58), (0.6, 0.44), (0.5, 0.22), (0.26, 0.12), (0, 0)]
    out = P.outline_of(feather)
    dish = P.dished(0.1)
    face = s.blade(out, 0.24, pink, bevel=0.08, front=dish, back=dish, centre=(0, 1.2))
    with P.details(s):
        tip = K.decollinear(K.dedupe(P.clip_band(scaled(out, 0.92, about=(0, 1.2)), 0.0, 0.4)))
        for back in (False, True):
            s.decal(tip, black, face, proud=0.03, bevel=0.0, back=back, name="black tip")
            s.rib(face, [(0, 2.05), (0, 1.4), (0, 0.8)], [0.07, 0.06, 0.04], pinkl, back=back, name="quill")
            for x, z in ((0.62, 1.12), (0.6, 0.82), (0.44, 0.6)):
                for sd in (-1, 1):
                    s.stud(face, sd * x, z, (0.16, 0.04, 0.11), pinkd, back=back, name="feather")
    P.neck(s, 2.3, pinkd, r=0.4, t=0.24)
    top = P.shaft(s, 2.75, 5.2, pink)
    P.band(s, 3.05, 0.12, white)
    P.band(s, 4.85, 0.12, white)
    crook = smooth([(0, 0, top - 0.05), (0, 0, top + 0.45), (0.12, 0, top + 0.86), (0.44, 0, top + 1.08), (0.76, 0, top + 0.98), (0.88, 0, top + 0.74)], 2)
    s.tube(crook, P.taper(P.HR * 0.94, 0.19, len(crook)), pink, n=10)
    s.ball((0.9, 0, top + 0.6), (0.24, 0.2, 0.22), pink, u=8, v=5)
    s.tube([(1.02, 0, top + 0.56), (1.14, 0, top + 0.42)], [0.12, 0.09], beak, n=6)
    hook = smooth([(1.13, 0, top + 0.45), (1.16, 0, top + 0.3), (1.08, 0, top + 0.16)], 2)
    s.tube(hook, P.taper(0.09, 0.02, len(hook)), black, n=6)
    with P.details(s):
        for y in (-0.18, 0.18):
            s.ball((0.94, y, top + 0.66), 0.045, eye, u=6, v=4)
    return s


# ------------------------------------------------------------------------------------------------------------ Epic

def t13():
    s = P.new(13, "PandaBamboo", "Panda Bamboo", "Epic", "#1A1A1E", 3.4, 350000)
    s.symmetric = False  # the bamboo twig on the pole
    white, black, pink, bamboo, bambood, leaf, glow = "#FAFAF5", "#2A2A30", "#FF9DB5", "#7CC242", "#5DA22E", "#4FA83A", "#B8FF7A"
    # a panda: its round white face is the blade, with black ears that stand out of the outline, black eye patches, a
    # nose and pink cheeks; bamboo makes the pole and the T grip; two bamboo leaves glow on the back
    dish = P.dished(0.08)
    out = P.outline_of(side(2.25, [(0.5, 2.24), (0.84, 2.02), (0.98, 1.5), (0.9, 0.86), (0.6, 0.3), (0.26, 0.05), (0, 0)]))
    face = s.blade(out, 0.26, white, bevel=0.08, front=dish, back=dish, centre=(0, 1.2))
    for sd in (-1, 1):
        s.seat(s.blade(P.ngon((sd * 0.74, 2.2), 0.27, 12), 0.2, black, bevel=0.06, y=0.04, centre=(sd * 0.74, 2.2)), face, "ear")
    with P.details(s):
        for sd in (-1, 1):
            patch = s.decal(ellipse((sd * 0.36, 1.42), 0.2, 0.15, 12, tilt=sd * -35), black, face, proud=0.035, bevel=0.0, name="eye patch")
            eye = s.stud(face, sd * 0.36, 1.46, (0.08, 0.05, 0.08), white, u=8, v=5, lift=0.035, name="eye", on=patch)
            s.stud(face, sd * 0.36, 1.46, (0.045, 0.03, 0.045), black, u=6, v=4, lift=0.08, name="pupil", on=eye)
            s.stud(face, sd * 0.6, 0.98, (0.12, 0.04, 0.08), pink, name="cheek")
        s.stud(face, 0, 1.08, (0.14, 0.06, 0.1), black, u=8, v=5, name="nose")
        s.rib(face, [(-0.16, 0.86), (-0.06, 0.8), (0, 0.86), (0.06, 0.8), (0.16, 0.86)], 0.03, black, name="mouth")
        s.rib(face, [(0, 0.5), (0, 1.2), (0.04, 1.62)], (0.05, 0.035), bambood, back=True, name="stem", k=2)
        shoulders = K.decollinear(K.dedupe(P.clip_band(scaled(out, 0.92, about=(0, 1.2)), 1.72, 2.12)))
        s.decal(shoulders, black, face, proud=0.03, bevel=0.0, back=True, name="black shoulders")
    for sd in (-1, 1):  # two bamboo leaves glowing on the back
        a = math.radians(sd * -38)
        leafp = [(0, 0), (0.13, 0.18), (0.11, 0.44), (0, 0.62), (-0.11, 0.44), (-0.13, 0.18)]
        pts = [(sd * 0.04 + x * math.cos(a) - z * math.sin(a), 1.1 + x * math.sin(a) + z * math.cos(a)) for x, z in leafp]
        s.decal(pts, glow, face, cls="Glow", proud=0.035, bevel=0.0, back=True, name="glow leaf")
    P.neck(s, 2.25, bambood, r=0.42, t=0.26)
    top = P.shaft(s, 2.7, 5.3, bamboo)
    for z in (3.05, 4.5, 5.0):
        P.band(s, z, 0.08, bambood, r=P.HR + 0.03)
    twig = smooth([(-0.2, 0, 4.62), (-0.5, 0, 4.8), (-0.66, 0, 5.08)], 2)
    s.tube(twig, P.taper(0.05, 0.03, len(twig)), bambood, n=5)
    for ang in (-30, 28):
        s.plate(P.outline_of([(0, 0.5), (0.1, 0.36), (0.11, 0.14), (0, 0)]), 0.04, leaf, bevel=0.0, mat=move(-0.66, 0, 5.06) @ rot("Y", ang))
    P.grip_t(s, top, bamboo, bambood, bambood, w=1.25, r=0.19)
    return s


def t15():
    s = P.new(15, "LionsMane", "Lion's Mane", "Epic", "#2A1608", 4.2, 1700000)
    gold, goldd, mane, maned, ruby, brown, nose, muzzle, glow = "#FFC83D", "#E0A21F", "#E2701E", "#C4551A", "#E53950", "#7A4A2A", "#5A2E1A", "#FFE6B0", "#FFB347"
    # a lion: its golden face is the blade inside a mane of flame-shaped tufts, glowing amber eyes, a ruby on its brow;
    # an O grip with two round ears
    dish = P.dished(0.1)
    out = P.outline_of(side(2.2, [(0.5, 2.2), (0.8, 2.02), (0.86, 1.5), (0.72, 0.84), (0.42, 0.28), (0.16, 0.04), (0, 0)]))
    face = s.blade(out, 0.26, gold, bevel=0.08, front=dish, back=dish, centre=(0, 1.15))
    mc = (0, 1.42)
    for i in range(11):
        a = math.radians(-20 + 22 * i)
        ca, sa = math.cos(a), math.sin(a)
        tip = 1.34 if i % 2 == 0 else 1.18
        pts = kite((mc[0] + 0.76 * ca, mc[1] + 0.76 * sa), (mc[0] + tip * ca, mc[1] + tip * sa), 0.18, inner=(mc[0] + 0.52 * ca, mc[1] + 0.52 * sa))
        s.seat(s.plate(pts, 0.16, mane if i % 2 == 0 else maned, bevel=0.03, y=0.1), face, "mane tuft")
    with P.details(s):
        mz = s.stud(face, 0, 0.92, (0.3, 0.07, 0.2), muzzle, u=8, v=5, name="muzzle")
        s.stud(face, 0, 1.08, (0.13, 0.06, 0.09), nose, u=8, v=5, lift=0.05, name="nose", on=mz)
        for k in range(5):  # the mane's strands drawn on the back
            a = math.radians(30 + 30 * k)
            s.rib(face, [(0.22 * math.cos(a), 1.3 + 0.22 * math.sin(a)), (0.62 * math.cos(a), 1.3 + 0.62 * math.sin(a))], (0.06, 0.03), maned, back=True, name="strand", k=1)
    for sd in (-1, 1):
        s.stud(face, sd * 0.32, 1.42, (0.09, 0.05, 0.1), glow, cls="Glow", u=8, v=5, name="eye")
    gy = face(0, 1.78)
    s.seat(s.crystal((0, gy + 0.03, 1.78), (0, gy - 0.18, 1.78), 0.12, [ruby, "#C42A40", "#FF6F7F"], cls="Gem", sides=6, shoulder=0.4, base_r=0.8), face, "ruby")
    P.neck(s, 2.2, goldd, r=0.42, t=0.26)
    top = P.shaft(s, 2.7, 5.3, brown)
    P.band(s, 3.05, 0.12, gold)
    P.band(s, 4.9, 0.12, gold)
    P.grip_ring(s, top, gold, bar=goldd)
    rc = top + 0.44  # the ring's centre (grip_ring: R 0.42)
    for sd in (-1, 1):
        a = math.radians(50 if sd > 0 else 130)
        ex, ez = 0.52 * math.cos(a), rc + 0.52 * math.sin(a)
        s.ball((ex, 0, ez), (0.16, 0.08, 0.15), gold, u=6, v=4)
        s.ball((ex, -0.06, ez), (0.09, 0.04, 0.08), maned, u=6, v=4)
    return s


def t16():
    s = P.new(16, "UnicornHorn", "Unicorn Horn", "Epic", "#2A1F3F", 4.6, 3700000)
    s.symmetric = False  # the mane falls to one side
    white, lilac, lilacd, gold, goldd, pink, mint, sky, yellow, horn, pole = "#FFFFFF", "#C8A6FF", "#A27FE0", "#FFD45A", "#E8B23A", "#FF9AD5", "#8FF0C8", "#8ECBFF", "#FFE680", "#FFE89A", "#F4F2FA"
    # a unicorn: a white blade rimmed in lilac with a golden horn down its middle that glows and runs on past the
    # blade to be its tip; a gold horseshoe on the back; an oval loop grip with two ears and a rainbow mane
    rim = P.outline_of(side(2.3, [(0.5, 2.3), (0.8, 2.12), (0.86, 1.6), (0.74, 1.0), (0.46, 0.56), (0, 0.4)]))
    edge = s.blade(rim, 0.22, lilac, bevel=0.08, centre=(0, 1.4), ring=0)
    face = s.blade(scaled(rim, 0.84, about=(0, 1.4)), 0.18, white, bevel=0.05, y=-0.06, centre=(0, 1.4))
    a0, a1 = (0, -0.25, 1.95), (0, -0.12, 0.0)
    h = s.seat(s.tube([a0, a1], [0.17, 0.0], horn, cls="Glow", n=8), face, "horn")
    with P.details(s):
        spiral = []
        for i in range(41):
            t = i / 40
            z = 1.85 - 1.65 * t
            f = (a0[2] - z) / a0[2]
            ax, ay = a0[0] + (a1[0] - a0[0]) * f, a0[1] + (a1[1] - a0[1]) * f
            r = 0.17 * (1 - f) + 0.012
            ang = 2 * math.pi * 4.5 * t
            spiral.append((ax + r * math.cos(ang), ay + r * math.sin(ang), z))
        s.seat(s.tube(spiral, 0.022, goldd, n=4), h, "spiral")
        shoe = [(0.34 * math.cos(math.radians(a)), 1.3 + 0.34 * math.sin(math.radians(a))) for a in range(200, 341, 20)]
        s.rib(edge, shoe, 0.07, gold, back=True, name="horseshoe")
    P.neck(s, 2.3, lilacd, r=0.42, t=0.22)
    top = P.shaft(s, 2.75, 5.3, pole)
    P.band(s, 3.05, 0.12, lilac)
    P.band(s, 4.9, 0.12, gold)
    s.tube([(0, 0, top - 0.26), (0, 0, top + 0.1)], P.HR + 0.04, lilacd, n=P.SIDES)
    R, sx = 0.5, 0.72
    lz = top + 0.58  # the oval loop's centre
    s.ring((0, 0, lz), R, 0.14, white, axis="Y", n=6, m=14, sx=sx)
    for sd in (-1, 1):
        ear = [(sd * 0.08, lz + 0.46), (sd * 0.3, lz + 0.86), (sd * 0.34, lz + 0.4)]
        e = s.plate(ear if sd > 0 else ear[::-1], 0.1, white, bevel=0.03)
        with P.details(s, P.Faces(e), "ear lining"):
            s.plate([(sd * 0.14, lz + 0.5), (sd * 0.28, lz + 0.76), (sd * 0.3, lz + 0.48)], 0.04, pink, bevel=0.0, y=-0.05)
    for col, th in ((pink, 70), (yellow, 40), (mint, 10), (sky, -20)):  # the rainbow mane down one side
        a = math.radians(th)
        bx, bz = R * sx * math.cos(a), lz + R * math.sin(a)
        nx, nz = math.cos(a) / sx, math.sin(a)
        n = math.hypot(nx, nz)
        tip = (bx + 0.36 * nx / n + 0.06, bz + 0.36 * nz / n - 0.14)
        s.plate(kite((bx, bz), tip, 0.1), 0.08, col, bevel=0.03, y=0.02)
    return s


# ------------------------------------------------------------------------------------------------------- Legendary

def t17():
    s = P.new(17, "MammothTusk", "Mammoth Tusk", "Legendary", "#141E2C", 5, 8200000)
    slate, slated, fur, furd, furl, ivory, ivoryd, eyeglow = "#6283A8", "#4A6A8E", "#8B5A3C", "#6E4430", "#A8744E", "#FFF6DF", "#E6D9B8", "#FFC266"
    # a mammoth: a broad square slate blade with its trunk hanging down the middle and glowing amber eyes, big shaggy
    # ears at its sides, two ivory tusks curving down and out in front of it, a shaggy collar, a crescent of tusk for
    # a grip
    half = side(2.3, [(0.6, 2.3), (0.9, 2.2), (0.98, 1.92)], k=2) + curve2([(0.98, 0.5), (0.93, 0.12), (0.74, 0.0)], 2) + [(0, 0)]
    rim = P.outline_of(half)
    edge = s.blade(rim, 0.24, slated, bevel=0.08, centre=(0, 1.15), ring=0)
    face = s.blade(scaled(rim, 0.86, about=(0, 1.15)), 0.18, slate, bevel=0.05, y=-0.07, centre=(0, 1.15))
    fy = face(0, 2.0)
    trunk = smooth([(0, fy + 0.1, 2.2), (0, fy + 0.08, 1.5), (0, fy + 0.02, 0.9), (0, fy - 0.12, 0.6), (0, fy - 0.3, 0.62), (0, fy - 0.36, 0.8)], 2)
    s.seat(s.tube(trunk, P.taper(0.22, 0.09, len(trunk)), slated, n=6), face, "trunk")
    for sd in (-1, 1):
        s.stud(face, sd * 0.44, 1.86, (0.09, 0.05, 0.1), eyeglow, cls="Glow", u=8, v=5, name="eye")
        ear = [(sd * 0.7, 2.3), (sd * 1.12, 2.36), (sd * 1.42, 2.0), (sd * 1.44, 1.42), (sd * 1.2, 1.12), (sd * 0.86, 1.32)]
        s.seat(s.blade(ear if sd > 0 else ear[::-1], 0.14, fur, bevel=0.05, y=0.1, centre=(sd * 1.1, 1.78)), edge, "ear")
        tusk = smooth([(sd * 0.4, -0.1, 2.2), (sd * 0.8, -0.32, 1.76), (sd * 1.0, -0.48, 1.1), (sd * 0.92, -0.62, 0.56), (sd * 0.66, -0.68, 0.38)], 2)
        s.seat(s.tube(tusk, P.taper(0.15, 0.05, len(tusk)), ivory, n=6), edge, "tusk")
    with P.details(s):  # shaggy fur drawn on the back
        for x in (-0.5, -0.17, 0.17, 0.5):
            s.rib(edge, [(x * 1.1, 2.0), (x, 1.4), (x * 0.85, 0.8)], (0.05, 0.03), furd, back=True, name="fur", k=2)
    P.neck(s, 2.3, fur, r=0.5, t=0.24)
    for k in range(8):  # a shaggy collar
        a = math.radians(22.5 + 45 * k)
        ca, sa = math.cos(a), math.sin(a)
        s.tube([(0.42 * ca, 0.42 * sa, 2.64), (0.64 * ca, 0.64 * sa, 2.38)], [0.13, 0.0], furl, n=5)
    top = P.shaft(s, 2.85, 5.3, furd)
    P.band(s, 3.08, 0.12, ivoryd)
    P.band(s, 4.9, 0.12, ivoryd)
    s.tube([(0, 0, top - 0.26), (0, 0, top + 0.2)], P.HR + 0.04, fur, n=P.SIDES)
    bar = smooth([(-0.78, 0, top + 0.78), (-0.66, 0, top + 0.42), (-0.34, 0, top + 0.26), (0, 0, top + 0.24), (0.34, 0, top + 0.26), (0.66, 0, top + 0.42), (0.78, 0, top + 0.78)], 2)
    s.tube(bar, [0.07 + 0.13 * math.sin(math.pi * i / (len(bar) - 1)) for i in range(len(bar))], ivory, n=6)
    return s


def t18():
    s = P.new(18, "FrostFang", "Frost Fang", "Legendary", "#13243A", 5.5, 18000000)
    ice, iced, deep, white, whites, blue, blued, glow, eye = "#A6E9FF", "#7FD3F5", "#4FB8F0", "#FFFFFF", "#E2EEF6", "#5B8FD9", "#3E6FB8", "#8FF6FF", "#1E2A44"
    # a yeti: a blade of ice whose edge is three icicle fangs, a glowing snowflake on it; its blue face in a ball of
    # white fur is the collar, ice crystals grow from its shoulders; a furry T grip with two ice horns; ice shards
    # float round the handle
    half = side(2.3, [(0.6, 2.3), (0.9, 2.12), (0.98, 1.62), (0.94, 0.98)], k=2) + [(0.86, 0.58), (0.8, 0.14), (0.5, 0.4), (0.3, 0.46), (0, 0)]  # each fang points away from the centre
    out = P.outline_of(half)
    face = s.blade(out, 0.24, ice, bevel=0.08, centre=(0, 1.3))
    for k in range(3):  # the snowflake, in light
        a = math.radians(90 + 60 * k)
        dx, dz = 0.42 * math.cos(a), 0.42 * math.sin(a)
        s.rib(face, [(-dx, 1.4 - dz), (dx, 1.4 + dz)], 0.045, glow, cls="Glow", n=5, name="snowflake")
    s.stud(face, 0, 1.4, 0.1, glow, cls="Glow", u=8, v=5, name="snowflake heart")
    with P.details(s):
        for k in range(3):  # frost on the back
            a = math.radians(90 + 60 * k)
            dx, dz = 0.36 * math.cos(a), 0.36 * math.sin(a)
            s.rib(face, [(-dx, 1.4 - dz), (dx, 1.4 + dz)], 0.04, white, n=5, back=True, name="frost")
    hc, hr = (0, 0, 2.62), (0.56, 0.5, 0.46)
    head = P.Faces(s.ball(hc, hr, white, u=10, v=6))
    s.seat(head, face, "head")
    fc = (0, on_ball(hc, hr, 0, 2.56) + 0.03, 2.56)
    fr = (0.34, 0.08, 0.26)
    yface = s.seat(s.ball(fc, fr, blue, u=10, v=6), head, "face")
    with P.details(s):
        for sd in (-1, 1):
            s.seat(s.ball((sd * 0.13, on_ball(fc, fr, sd * 0.13, 2.64), 2.64), 0.055, eye, u=6, v=4), yface, "eye")
            s.seat(s.tube([(sd * 0.1, on_ball(fc, fr, sd * 0.1, 2.4), 2.42), (sd * 0.1, on_ball(fc, fr, sd * 0.1, 2.4) - 0.02, 2.26)], [0.045, 0.0], white, n=5), yface, "fang")
        s.seat(s.ball((0, on_ball(fc, fr, 0, 2.52), 2.52), (0.07, 0.04, 0.05), blued, u=6, v=4), yface, "nose")
    for sd in (-1, 1):  # ice growing off its shoulders
        s.crystal((sd * 0.4, 0, 2.7), (sd * 0.98, 0, 3.12), 0.16, [ice, iced, deep], cls="Gem", sides=5, shoulder=0.4, base_r=0.7)
        s.crystal((sd * 0.5, 0.05, 2.5), (sd * 1.02, 0.02, 2.62), 0.11, [iced, ice, deep], cls="Gem", sides=5, shoulder=0.4, base_r=0.7)
    top = P.shaft(s, 2.95, 5.3, whites)
    P.band(s, 3.16, 0.1, iced, r=P.HR + 0.05)
    P.band(s, 4.85, 0.1, iced, r=P.HR + 0.05)
    P.grip_t(s, top, white, whites, whites, w=1.2, r=0.2)
    for sd in (-1, 1):  # ice horns on the grip
        s.crystal((sd * 0.5, 0, top + 0.34), (sd * 0.82, 0, top + 0.96), 0.12, [ice, iced, deep], cls="Gem", sides=5, shoulder=0.35, base_r=0.7)
    for i, (deg, z) in enumerate(((30, 2.5), (150, 2.9), (270, 2.36))):  # ice shards that circle the handle in play,
        x, y = 1.36 * math.cos(math.radians(deg)), 1.36 * math.sin(math.radians(deg))  # wide of the shoulder crystals
        s.crystal((x, y, z + 0.16), (x, y, z - 0.24), 0.12, [ice, iced, deep], cls="FloatGem", sides=4, shoulder=0.4, base_r=0.6, back=0.16)
    return s


def t19():
    s = P.new(19, "TreasureChomper", "Treasure Chomper", "Legendary", "#24130A", 6, 40000000)
    wood, woodd, gold, goldd, teeth, tongue, mouth, eyeglow, ruby, coinc = "#9A5B2E", "#7A4420", "#FFC83D", "#E0A21F", "#FFF8E8", "#FF6F91", "#3A1220", "#FFE03D", "#E53950", "#FFD84A"
    # a treasure chest that bites: the blade is the chest (wooden, gold-banded), its lid line a mouth with teeth and a
    # tongue, glowing eyes above it; the pole is its gold key, a ruby on the key's bow; coins float round it
    half = side(2.3, [(0.5, 2.3), (0.82, 2.18), (0.94, 1.9)], k=2) + curve2([(0.94, 0.5), (0.9, 0.12), (0.74, 0.0)], 2) + [(0, 0)]
    out = P.outline_of(half)
    face = s.blade(out, 0.26, wood, bevel=0.08, centre=(0, 1.15))  # flat
    lens_top = [(x / 10, 1.4 + 0.24 * (1 - (x / 10 / 0.52) ** 2)) for x in range(-5, 6)]
    lens_bot = [(x / 10, 1.4 - 0.2 * (1 - (x / 10 / 0.52) ** 2)) for x in range(5, -6, -1)]
    with P.details(s):
        for back in (False, True):
            for x in (-0.62, 0.62):
                s.decal([(x - 0.09, 2.1), (x + 0.09, 2.1), (x + 0.09, 0.2), (x - 0.09, 0.2)], gold, face, proud=0.04, bevel=0.0, back=back, name="strap")
            s.decal([(-0.72, 1.9), (0.72, 1.9), (0.72, 1.76), (-0.72, 1.76)], goldd, face, proud=0.035, bevel=0.0, back=back, name="lid band")
        for z in (0.55, 0.95):  # planks on the back
            s.rib(face, [(-0.5, z), (0.5, z)], 0.03, woodd, back=True, name="plank")
        for x in (-0.34, 0.34):  # hinges
            s.decal([(x - 0.12, 2.12), (x + 0.12, 2.12), (x + 0.12, 1.92), (x - 0.12, 1.92)], goldd, face, proud=0.05, bevel=0.0, back=True, name="hinge")
        lock = s.decal(P.ngon((0, 1.38), 0.22, 12), gold, face, proud=0.05, bevel=0.0, back=True, name="lock plate")
        s.decal([(-0.04, 1.44), (0.04, 1.44), (0.06, 1.28), (-0.06, 1.28)], mouth, face, proud=0.07, sink=0.0, bevel=0.0, back=True, name="keyhole", on=lock)
        m = s.decal(lens_top + lens_bot, mouth, face, proud=0.03, bevel=0.0, name="mouth")
        for i, x in enumerate((-0.36, -0.18, 0.0, 0.18, 0.36)):
            zt = 1.4 + 0.24 * (1 - (x / 0.52) ** 2)
            s.decal([(x - 0.07, zt + 0.02), (x + 0.07, zt + 0.02), (x, zt - 0.14)], teeth, face, proud=0.06, sink=0.0, bevel=0.0, name="tooth", on=m)
        for x in (-0.27, -0.09, 0.09, 0.27):
            zb = 1.4 - 0.2 * (1 - (x / 0.52) ** 2)
            s.decal([(x - 0.06, zb - 0.02), (x, zb + 0.12), (x + 0.06, zb - 0.02)], teeth, face, proud=0.06, sink=0.0, bevel=0.0, name="tooth", on=m)
        s.stud(face, 0.0, 1.12, (0.16, 0.06, 0.24), tongue, u=8, v=5, lift=0.03, name="tongue", on=m)
    for sd in (-1, 1):
        s.stud(face, sd * 0.34, 2.02, (0.1, 0.05, 0.08), eyeglow, cls="Glow", u=8, v=5, name="eye")
    P.neck(s, 2.3, goldd, r=0.42, t=0.26)
    top = P.shaft(s, 2.75, 5.3, gold)
    P.band(s, 3.05, 0.12, goldd)
    P.band(s, 4.9, 0.12, goldd)
    gt = P.grip_ring(s, top, gold, bar=goldd)
    s.crystal((0, 0, gt - 0.1), (0, 0, gt + 0.34), 0.16, [ruby, "#C42A40", "#FF6F7F"], cls="Gem", sides=6, shoulder=0.4, base_r=0.7)
    for deg, z in ((20, 2.4), (110, 2.85), (200, 2.5), (290, 2.95)):
        coin(s, 1.0 * math.cos(math.radians(deg)), 1.0 * math.sin(math.radians(deg)), z, deg, coinc)
    return s


def t20():
    s = P.new(20, "GriffinWing", "Griffin Wing", "Legendary", "#1A2438", 6.5, 87000000)
    white, whites, sky, skyl, gold, goldd, beak, eyeglow = "#FFFFFF", "#DCE6F2", "#5BB8FF", "#9EDBFF", "#FFC83D", "#E0A21F", "#FFB52E", "#FFE066"
    # a griffin: the white blade is its head, a golden hooked beak is the point, two great feathered wings rise from
    # gold shoulders, glowing eyes; a gold T grip with a crest of three feathers
    half = side(2.3, [(0.5, 2.3), (0.8, 2.1), (0.86, 1.56), (0.66, 0.98), (0.38, 0.66), (0, 0.56)])
    face = s.blade(P.outline_of(half), 0.24, white, bevel=0.08, centre=(0, 1.45))
    s.seat(s.blade(P.outline_of([(0, 1.02), (0.36, 0.86), (0.34, 0.5), (0.16, 0.16), (0, 0)]), 0.34, beak, bevel=0.08, centre=(0, 0.6)), face, "beak")
    for sd in (-1, 1):
        s.stud(face, sd * 0.34, 1.72, (0.1, 0.05, 0.09), eyeglow, cls="Glow", u=8, v=5, name="eye")
        wing = [(sd * 0.62, 2.02), (sd * 0.9, 2.5), (sd * 1.22, 2.92), (sd * 1.5, 3.12), (sd * 1.62, 2.74), (sd * 1.66, 2.3), (sd * 1.56, 1.92), (sd * 1.52, 1.56), (sd * 1.3, 1.36), (sd * 1.1, 1.52), (sd * 0.84, 1.62)]
        w = s.blade(wing if sd > 0 else wing[::-1], 0.14, white, bevel=0.05, y=0.1, centre=(sd * 1.2, 2.2))
        s.seat(w, face, "wing")
        with P.details(s):
            for x, z in ((1.46, 2.62), (1.46, 2.12), (1.34, 1.7)):
                s.stud(w, sd * x, z, (0.17, 0.04, 0.12), sky, u=5, v=3, name="feather")
                s.stud(w, sd * x, z, (0.17, 0.04, 0.12), skyl, u=5, v=3, back=True, name="feather")
        s.seat(s.ball((sd * 0.72, 0, 2.12), (0.22, 0.2, 0.2), gold, u=6, v=4), face, "shoulder")
    with P.details(s):
        for sd in (-1, 1):  # gold brows, and the head's feathers on the back
            s.rib(face, [(sd * 0.16, 1.9), (sd * 0.48, 1.84)], 0.04, goldd, name="brow")
        for x, z in ((-0.36, 1.7), (0.0, 1.95), (0.36, 1.7), (-0.2, 1.3), (0.2, 1.3)):
            s.stud(face, x, z, (0.16, 0.04, 0.13), whites, back=True, name="head feather")
    P.neck(s, 2.3, goldd, r=0.42, t=0.24)
    top = P.shaft(s, 2.75, 5.3, whites)
    P.band(s, 3.05, 0.12, gold)
    P.band(s, 4.9, 0.12, gold)
    gtop = P.grip_t(s, top, gold, goldd, goldd, w=1.2, r=0.19)
    for ang, col in ((-28, skyl), (0, white), (28, skyl)):
        s.plate(P.outline_of([(0, 0.78), (0.14, 0.6), (0.15, 0.25), (0.06, 0.04), (0, 0)]), 0.08, col, bevel=0.03, mat=move(0, 0, gtop - 0.14) @ rot("Y", ang))
    return s


# ---------------------------------------------------------------------------------------------------------- Mythic

def t22():
    s = P.new(22, "Thunderbird", "Thunderbird", "Mythic", "#0E1440", 7.75, 420000000)
    navy, navyd, navyl, bolt, yellow, white, cloud, eyeglow = "#3550C8", "#23379A", "#5470E0", "#FFE83D", "#FFD21F", "#F4F7FF", "#C9D4EE", "#7FF2FF"
    # a storm bird diving: a long navy point edged in lightning, wings swept down behind it with glowing tips, a cloud
    # for a collar, a zigzag lightning grip on a cloud; two bolts float beside it
    out = P.outline_of(side(2.35, [(0.46, 2.35), (0.72, 2.12), (0.76, 1.56), (0.56, 0.84), (0.26, 0.24), (0, 0)]))
    face = s.blade(out, 0.24, navy, bevel=0.08, centre=(0, 1.2))
    zig = [(0.56, 2.05), (0.42, 1.72), (0.62, 1.48), (0.4, 1.08), (0.5, 0.86), (0.24, 0.42)]
    for back in (False, True):
        for sd in (-1, 1):
            s.rib(face, [(sd * x, z) for x, z in zig], 0.05, bolt, cls="Glow", n=5, back=back, name="lightning")
    for sd in (-1, 1):
        s.stud(face, sd * 0.24, 1.98, (0.09, 0.05, 0.08), eyeglow, cls="GlowB", u=8, v=5, name="eye")
        wing = [(sd * 0.5, 2.3), (sd * 0.98, 2.24), (sd * 1.4, 1.96), (sd * 1.66, 1.4), (sd * 1.42, 1.38), (sd * 1.34, 1.06), (sd * 1.12, 1.22), (sd * 0.94, 0.96), (sd * 0.78, 1.34), (sd * 0.6, 1.6)]
        w = s.blade(wing if sd > 0 else wing[::-1], 0.14, navyl, bevel=0.05, y=0.12, centre=(sd * 0.95, 1.75))
        s.seat(w, face, "wing")
        for x, z in ((1.66, 1.4), (1.34, 1.06), (0.94, 0.96)):  # the wing tips glow
            s.seat(s.ball((sd * x, 0.12, z), 0.08, bolt, cls="Glow", u=6, v=4), w, "wing tip")
    P.neck(s, 2.35, navyd, r=0.42, t=0.24)
    for k in range(6):  # a cloud for a collar
        a = math.radians(30 + 60 * k)
        s.ball((0.42 * math.cos(a), 0.42 * math.sin(a), 2.62 + 0.06 * (k % 2)), 0.24, cloud if k % 2 else white, u=6, v=4)
    top = P.shaft(s, 2.85, 5.3, navyd)
    P.band(s, 3.08, 0.12, yellow)
    P.band(s, 4.9, 0.12, yellow)
    s.tube([(0, 0, top - 0.26), (0, 0, top + 0.16)], P.HR + 0.04, white, n=P.SIDES)
    for k, x in enumerate((-0.3, 0.0, 0.3)):  # a little cloud under the bolt
        s.ball((x, 0, top + (0.26 if k == 1 else 0.2)), 0.22, cloud if k == 1 else white, u=6, v=4)
    s.tube([(-0.72, 0, top + 0.72), (-0.42, 0, top + 0.44), (-0.2, 0, top + 0.7), (0.0, 0, top + 0.42), (0.2, 0, top + 0.7), (0.42, 0, top + 0.44), (0.72, 0, top + 0.72)], 0.12, yellow, n=8)
    boltp = [(0.0, 0.5), (0.16, 0.5), (0.06, 0.24), (0.18, 0.24), (-0.06, -0.12), (0.02, 0.14), (-0.1, 0.14)]
    for sd, z in ((-1, 2.72), (1, 2.56)):  # two bolts that circle the handle in play, above the wings
        s.plate([(sd * 1.05 + x, z + zz) for x, zz in boltp], 0.06, bolt, cls="FloatGlow", bevel=0.0)
    return s


def t23():
    s = P.new(23, "DragonsHoard", "Dragon's Hoard", "Mythic", "#0A2418", 8.5, 930000000)
    s.symmetric = False  # the tail's spade tip on the grip
    emerald, emeraldd, emeraldl, gold, horn, eyeglow, membrane, membraned, coinc, dark, ruby = "#1FAE6B", "#0F7A4B", "#7FE3AE", "#FFC83D", "#F5EBD7", "#FFB02E", "#F0643C", "#C8452A", "#FFD84A", "#12301F", "#E53950"
    # a dragon on its hoard, its face filling the blade the way the shark's and the panda's do: a gold blade with soft
    # scalloped cheeks and an emerald face, big glowing eyes under heavy brows, a ruby on its brow, a ridge down its
    # snout to two nostrils and two fangs; two great ivory horns rise from the blade's top; rounded orange bat wings on
    # thick gold bones spread behind; spines down its back; its tail curled into the O grip with a spade tip; round
    # gold coins circling low round the blade
    half = [(0, 2.3)] + curve2([(0.5, 2.3), (0.82, 2.14), (0.92, 1.88), (0.86, 1.7), (0.92, 1.46), (0.84, 1.24), (0.84, 1.0), (0.7, 0.8), (0.64, 0.58), (0.46, 0.4), (0.32, 0.18), (0, 0)], 2)
    rim = P.outline_of(half)
    edge = s.blade(rim, 0.28, gold, centre=(0, 1.2), bevel=0.09)  # flat: its emerald face is an inlay lying on it
    inlay = scaled(P.outline_of([(0, 2.3), (0.5, 2.3), (0.82, 2.14), (0.92, 1.88), (0.86, 1.7), (0.92, 1.46), (0.84, 1.24), (0.84, 1.0), (0.7, 0.8), (0.64, 0.58), (0.46, 0.4), (0.32, 0.18), (0, 0)]), 0.84, about=(0, 1.2))
    lift = 0.05

    def over(x, z):  # the emerald face's front surface
        return edge(x, z) - lift

    over.back = lambda x, z: edge.back(x, z) + lift
    with P.details(s):
        face = s.decal(inlay, emerald, edge, proud=lift, sink=0.02, bevel=0.0, name="emerald face")
        s.decal(inlay, emeraldd, edge, proud=0.03, sink=0.02, bevel=0.0, back=True, name="back scales")
    s.seat(s.tube([(0, over(0, 1.42) - 0.03, 1.42), (0, over(0, 0.95) - 0.04, 0.95), (0, over(0, 0.52) - 0.04, 0.52)], [0.14, 0.13, 0.11], emeraldl, n=8), face, "snout ridge")
    for sd in (-1, 1):
        eye = s.stud(over, sd * 0.36, 1.62, (0.21, 0.08, 0.18), eyeglow, cls="Glow", u=10, v=6, name="eye", on=face)
        ey = over(sd * 0.36, 1.62) - 0.08
        s.seat(s.ball((sd * 0.36, ey - 0.005, 1.62), (0.035, 0.02, 0.12), dark, u=6, v=4), eye, "pupil")
        s.seat(s.tube([(sd * 0.12, over(sd * 0.12, 1.86) - 0.05, 1.86), (sd * 0.62, over(sd * 0.62, 1.95) - 0.06, 1.95)], [0.11, 0.08], emeraldd, n=8), face, "brow")
        s.seat(s.ball((sd * 0.14, over(sd * 0.14, 0.42) - 0.03, 0.42), (0.075, 0.05, 0.065), dark, u=8, v=5), face, "nostril")
        s.seat(s.tube([(sd * 0.24, over(sd * 0.24, 0.42) - 0.07, 0.44), (sd * 0.22, over(sd * 0.22, 0.2) - 0.11, 0.08)], [0.09, 0.0], horn, n=8), face, "fang")
        hornp = smooth([(sd * 0.5, 0.0, 2.16), (sd * 0.72, 0.02, 2.56), (sd * 0.78, 0.06, 2.92), (sd * 0.62, 0.1, 3.22)], 2)
        s.seat(s.tube(hornp, P.taper(0.23, 0.06, len(hornp)), horn, n=8), edge, "horn")
        # a rounded bat wing behind: an arm up to the wrist, three fingers fanning out, the membrane scalloped between
        wing = [(sd * x, z) for x, z in curve2([(0.62, 2.42), (1.26, 3.02), (1.96, 2.83), (1.63, 2.6), (1.8, 2.24), (1.45, 2.33), (1.15, 1.8), (0.86, 1.96), (0.66, 2.16)], 2)]
        w = s.blade(wing if sd > 0 else wing[::-1], 0.24, membrane, bevel=0.1, y=0.22, centre=(sd * 1.33, 2.66))
        s.seat(w, edge, "wing")
        with P.details(s):
            back = scaled(wing if sd > 0 else wing[::-1], 0.8, about=(sd * 1.33, 2.6))
            s.decal(back, membraned, w, proud=0.03, bevel=0.0, back=True, name="wing back")
        s.tube([(sd * 0.66, 0.22, 2.4), (sd * 1.26, 0.22, 3.02)], [0.17, 0.13], gold, n=8)  # the arm
        for x, z in ((1.96, 2.83), (1.8, 2.24), (1.15, 1.8)):  # the fingers
            s.tube([(sd * 1.26, 0.22, 3.02), (sd * x, 0.22, z)], [0.13, 0.06], gold, n=8)
    gy = over(0, 1.98)
    s.seat(s.crystal((0, gy + 0.03, 1.98), (0, gy - 0.22, 1.98), 0.17, [ruby, "#C42A40", "#FF6F7F"], cls="Gem", sides=6, shoulder=0.4, base_r=0.85), face, "ruby")
    for z in (1.9, 1.5, 1.1, 0.72):  # spines down its back
        y = edge.back(0, z)
        s.seat(s.tube([(0, y - 0.04, z - 0.1), (0, y + 0.3, z + 0.06)], [0.13, 0.0], horn, n=6), edge, "back spine")
    P.neck(s, 2.3, emeraldd, r=0.42, t=0.28)
    top = P.shaft(s, 2.8, 5.3, emeraldd)
    P.band(s, 3.05, 0.12, gold)
    P.band(s, 4.9, 0.12, gold)
    s.tube([(0, 0, top - 0.26), (0, 0, top + 0.1)], P.HR + 0.04, emeraldd, n=P.SIDES)
    s.ring((0, 0, top + 0.46), 0.42, 0.17, emerald, axis="Y", n=8, m=16)  # its tail, curled into a ring ...
    tail = smooth([(0.3, 0, top + 0.76), (0.46, 0, top + 0.92), (0.58, 0, top + 1.08)], 2)
    s.tube(tail, P.taper(0.16, 0.11, len(tail)), emerald, n=8)
    spade = [(0.6 + x, top + 0.98 + z) for x, z in P.outline_of([(0, 0.66), (0.33, 0.4), (0.27, 0.1), (0, 0)])]
    s.blade(spade, 0.2, emeraldd, bevel=0.08, centre=(0.6, top + 1.28))  # ... ending in a spade
    for deg, z in ((20, 0.8), (110, 1.2), (200, 0.9), (290, 1.3)):  # round gold coins circling low under the wings
        x, y = 1.2 * math.cos(math.radians(deg)), 1.2 * math.sin(math.radians(deg))
        s.ball((0, 0, 0), (0.25, 0.09, 0.25), coinc, cls="Float", u=12, v=5, mat=move(x, y, z) @ rot("Z", deg) @ rot("X", 25))
    return s


DESIGNS = [t02, t04, t06, t08, t09, t10, t11, t13, t15, t16, t17, t18, t19, t20, t22, t23]
