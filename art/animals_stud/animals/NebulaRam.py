# Nebula Ram (imaginary, space, showpiece, Mythic): Traits: 1 four ivory horns with gold rings and glowing aqua tips: the big pair in a full double curl round the ears (the widest part head-on), a smaller pair sweeping up and out from the sides of the brow; 2 a sleek violet coat (a bighorn, not a woolly sheep) with a two-armed spiral galaxy of ivory on each flank that echoes the horns, a white rump and muzzle; 3 navy legs with gold hoof bands, a navy face mask with glowing slit eyes under violet brows, the right foreleg raised to paw the cratered asteroid it stands on (the Mythic base, on the root bone so it bobs with the walk).
# On the roster since 2026-12-07 (Star Side, Mythic, 1 in 25,000,000; Max let the animals chat pick): see the vault note
# "Dig for Animals - Imaginary Animals (sample of three)".
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('NebulaRam', move='trot', tier='showpiece', rarity='Mythic', title='Nebula Ram',
           note="A ram that grazes on stardust under the far side's clouds")
A.tones('V', '9b6cf0').tones('N', '34449e').tones('I', 'f2ead8').tones('R', '8a8fb0')
A.pal(G1='e8a628', HN='f2ead8', GX='f2ead8').glows(GL='33e8ff')
A.smooth('G1', 'HN', 'GX')                                                 # gold, the horns and the small galaxy steps stay smooth
G = 1.2                                                                    # the asteroid's top: the ground the hooves stand on
A.body(0.0, 4.6)

# ---- the asteroid (Mythic base): a floating rock narrowing in steps to a point, on the root bone (it bobs with the
#      walk), its own colour family, listed as ground parts when packed ----
A.b(-0.7, 0.5, -0.45, 0.55, 0.0, 0.2, 'R4', 'root')                        # the point it balances on
A.b(-1.6, 1.3, -1.05, 1.0, 0.2, 0.45, 'R4', 'root')
A.b(-2.4, 2.2, -1.2, 1.15, 0.45, 0.75, 'R3', 'root')                       # each tier is two crossed boxes, so the corners are cut
A.b(-1.9, 1.75, -1.55, 1.5, 0.45, 0.75, 'R3', 'root')
A.b(-2.95, 2.95, -1.5, 1.5, 0.75, 1.05, 'R1', 'root')                      # the wide top slab
A.b(-2.4, 2.4, -1.95, 1.95, 0.75, 1.05, 'R1', 'root')
A.b(-2.6, 2.6, -1.5, 1.5, 1.05, G, 'R2', 'root')                            # flat top the hooves stand on
A.b(-1.9, 0.4, 1.9, 2.15, 0.8, 1.0, 'R3', 'root')                          # lumps round the rim, not mirrored
A.b(0.6, 2.3, -2.15, -1.9, 0.8, 1.0, 'R3', 'root')
A.b(-3.15, -2.9, -0.9, 0.6, 0.8, 1.0, 'R3', 'root')
A.b(2.9, 3.1, -0.4, 1.1, 0.8, 1.0, 'R3', 'root')
for (y, x) in ((0.1, -0.45), (-1.0, 0.95)):                                # craters on the top: a rim and a dark middle
    A.b(y - 0.45, y + 0.45, x - 0.45, x + 0.45, G, G + 0.04, 'R3', 'root')
    A.b(y - 0.25, y + 0.25, x - 0.25, x + 0.25, G + 0.04, G + 0.07, 'R4', 'root')

# ---- legs: navy, a gold band over a dark split hoof; the right foreleg raised to paw the rock (the action) ----
def hoof(bn, x, y, z):
    A.b(y - 0.52, y + 0.44, x - 0.44, x + 0.44, z, z + 0.35, 'N4', bn)                   # hoof
    A.b(y - 0.56, y - 0.52, x - 0.045, x + 0.045, z, z + 0.28, 'DK', bn)                 # the split
    A.b(y - 0.46, y + 0.46, x - 0.46, x + 0.46, z + 0.33, z + 0.6, 'G1', bn)              # gold hoof band


for name, y in (('leg.%', -2.0), ('hind.%', 2.0)):
    for sx, s in ((1, 'L'), (-1, 'R')):
        bn = name.replace('%', s); x = 0.95 * sx
        A.bone(bn, (x, y, 3.5), (x, y, G))
        if bn == 'leg.R':                                                    # raised and bent: knee forward, hoof off the rock
            # Q2 (b), 2026-12-07: both parts one width with a short overlap and a knee box over the joint (the long
            # overlaps stuck out as a jagged shape behind the near leg in the side view)
            k, f = (x, y - 0.6, 2.65), (x, y - 0.3, G + 0.95)
            A.limb((x, y, 3.8), k, 0.78, 0.78, 'N1', bn, extend=0.12)
            A.limb(k, f, 0.78, 0.78, 'N1', bn, extend=0.12)
            A.b(k[1] - 0.42, k[1] + 0.36, x - 0.41, x + 0.41, k[2] - 0.38, k[2] + 0.38, 'N1', bn)   # the knee
            hoof(bn, x, f[1] + 0.05, G + 0.45)
        else:
            A.b(y - 0.4, y + 0.4, x - 0.4, x + 0.4, G + 0.55, 3.85, 'N1', bn)
            hoof(bn, x, y, G)

# ---- body: a sleek violet barrel, deep at the chest with a shoulder hump, a white rump, a galaxy on each flank ----
A.loaf(-2.9, 2.8, 1.45, 3.6, 6.1, 'V', belly=0, back=0)
A.b(-2.6, 0.6, -1.0, 1.0, 3.3, 3.6, 'V4')                                  # belly under the chest only: a tucked waist
A.b(-3.25, -1.5, -1.3, 1.3, 3.45, 5.95, 'V1')                              # deep chest
A.b(-2.7, -1.0, -0.78, 0.78, 6.05, 6.4, 'V2')                              # shoulder hump
A.b(2.55, 3.1, -1.3, 1.3, 3.75, 5.75, 'I1')                                # white rump
A.s(2.35, 2.85, 1.4, 1.5, 3.9, 5.5, 'I1')                                  # wrapping onto the back of the flanks
Y0, Z0 = -0.1, 4.7                                                         # the galaxy: a bright core and two curved arms
for a0 in (0, 180):
    P = [(1.775, Y0 + 1.3 * (0.12 + 0.6 * t) * math.cos(math.radians(a0 + 220 * t)),
          Z0 + 0.9 * (0.12 + 0.6 * t) * math.sin(math.radians(a0 + 220 * t))) for t in (i / 6 for i in range(7))]
    for i in range(6):
        for sx in (1, -1):
            A.limb((P[i][0] * sx, P[i][1], P[i][2]), (P[i + 1][0] * sx, P[i + 1][1], P[i + 1][2]), 0.1, 0.26, 'GX', 'body', extend=0.12)
A.s(Y0 - 0.2, Y0 + 0.2, 1.72, 1.82, Z0 - 0.2, Z0 + 0.2, 'GX')
A.bone('tail1', (0, 3.0, 5.5), (0, 3.6, 4.85))
A.limb((0, 2.95, 5.55), (0, 3.6, 4.85), 0.7, 0.55, 'N1', 'tail1', extend=0.1)    # short dark tuft sticking out back and down
                                                                           # from the white rump (Q2 (b): a flat patch on the rump was
                                                                           # missing from the side silhouette)

# ---- head: violet skull, navy face mask, white muzzle, glowing slit eyes; the top cap stays plain for the crown ----
A.bone('head', (0, -3.0, 6.3), (0, -3.0, 7.8))
A.b(-3.9, -2.55, -0.85, 0.85, 4.6, 7.1, 'V4', 'head')                      # neck, sunk into the chest, in the darkest tone: head-on
                                                                           # its front shows under the muzzle as a notch (Q2 (b))
A.b(-5.2, -3.4, -1.05, 1.05, 6.0, 7.7, 'V1', 'head')                       # skull
A.b(-5.0, -3.6, -0.8, 0.8, 7.7, 7.95, 'V2', 'head')                        # top cap (the crown lands here)
A.b(-5.0, -3.6, -0.8, 0.8, 5.45, 6.0, 'V4', 'head')                        # jaw underside, deep enough to show under the muzzle
                                                                           # head-on as a dark notch (Q2 (b): the head merged with the chest)
A.b(-5.45, -5.15, -1.08, 1.08, 5.95, 7.75, 'N1', 'head')                   # navy face mask
A.b(-6.3, -5.25, -0.72, 0.72, 5.75, 6.7, 'I1', 'head')                     # white muzzle
A.b(-6.15, -5.4, -0.5, 0.5, 6.7, 6.85, 'N1', 'head')                     # the mask runs down the nose bridge; the muzzle front stays
                                                                           # plain (nostril dots and a mouth line read as a second face)
A.eyes_glow(-5.45, 0.16, 6.95, w=0.74, h=0.42, key='GL', brow='V1')        # slit eyes on the mask ...
A.eyes_glow(-5.12, 0, 6.95, w=0.5, h=0.4, key='GL', side=1.05, brow=None)  # ... wrapping round to the sides
A.bone_lr('ear.%', (1.0, -3.65, 7.15), (1.8, -3.55, 7.0), 'head')
A.s(-3.85, -3.45, 1.0, 1.8, 6.95, 7.3, 'V3', 'ear.%')                      # small ear inside the big curl
A.s(-3.89, -3.85, 1.15, 1.65, 7.02, 7.23, 'I3', 'ear.%')


# ---- the four horns (feature 1 and the Mythic "many of one"): ivory, gold rings, glowing tips ----
def unit(a, c):
    d = [c[k] - a[k] for k in range(3)]; L = math.sqrt(sum(v * v for v in d)); return [v / L for v in d]


def horn(pts, w0, w1, rings, tip=True):
    """a horn through pts (given for the left side, mirrored): segments tapering w0 to w1, gold rings at the given
    joints, a glowing tip (tip=False: none; the big curl's tip ends inside the spiral, where a glow read as a gem)"""
    n = len(pts) - 1
    for sx in (1, -1):
        P = [(p[0] * sx, p[1], p[2]) for p in pts]
        wd = lambda i: w0 + (w1 - w0) * i / n
        for i in range(n):
            A.limb(P[i], P[i + 1], wd(i), wd(i), 'HN', 'head', extend=0.25)
        for j in rings:
            d = unit(P[j - 1], P[j + 1]); w = wd(j) + 0.16
            A.limb(tuple(P[j][k] - 0.15 * d[k] for k in range(3)), tuple(P[j][k] + 0.15 * d[k] for k in range(3)), w, w, 'G1', 'head')
        if tip:
            d = unit(P[n - 1], P[n])
            A.limb(tuple(P[n][k] - 0.1 * d[k] for k in range(3)), tuple(P[n][k] + 0.4 * d[k] for k in range(3)), w1 * 0.8, w1 * 0.8, 'GL', 'head')


def spiral(cy, cz, a0, a1, r0, r1, x0, x1, n):
    """points of a curl in the side plane round (cy, cz): angle a0 to a1 degrees (90 = up, 0 = back), radius r0 to r1,
    flaring out from x0 to x1 (fast at first)"""
    out = []
    for i in range(n + 1):
        t = i / n; a = math.radians(a0 + (a1 - a0) * t); r = r0 + (r1 - r0) * t
        out.append((x0 + (x1 - x0) * (1 - (1 - t) ** 2), cy + r * math.cos(a), cz + r * math.sin(a)))
    return out


horn(spiral(-3.45, 6.75, 120, -320, 1.15, 0.55, 0.85, 2.4, 11), 0.95, 0.5, (3, 6, 9), tip=False)   # big pair: a double curl round the ear
horn([(1.0, -4.85, 7.55), (1.4, -4.98, 8.05), (1.95, -4.9, 8.4), (2.45, -4.7, 8.55)], 0.62, 0.4, (1,))   # small pair, up and out from the brow
globals().update(A.module())
