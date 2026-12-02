# Abyss Elder (monster, showpiece, Secret): Traits: a towering hunched deep-sea biped; the head is a squid's mantle, a tall tapering dome swept back with two fins near its tip, and the face is a beard of six thick tentacles hanging to the chest under two amber slit eyes; broad shoulders under shell plates and barnacles, long arms hanging to the ground with webbed hands and bone-white claws, thick legs, two tattered fin-wings on the back, rows of glowing teal spots down the arms and along the mantle.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('AbyssElder', move='waddle', tier='showpiece', rarity='Secret', title='Abyss Elder',
           note='Hunched deep-sea giant: squid-mantle head, a beard of six tentacles, amber slit eyes, shell-plated shoulders, webbed clawed hands, tattered back fins, glowing teal spots.')
A.tones('D', '25453f').tones('B', '8fa998').tones('M', '2e8078').tones('S', '7b755f')
A.pal(BN='d8d2bc', CL='efe9d8').glows(GL='ffa21e', GS='48f2d2')
A.smooth('BN')
A.body(0.6, 5.9)

# ---- thick legs, clawed feet, a fin on each heel
A.legs('leg.%', 2.4, 0.9, 4.9, w=2.7, d=3.0, key='D1', paw='D4', paw_h=0.9, toes=0, grow=0.3, fwd=1.0)
A.s(-0.8, 2.6, 3.75, 4.25, 2.7, 5.3, 'D3', 'leg.%')                        # thighs
A.s(-0.95, -0.6, 1.5, 3.3, 2.3, 3.4, 'D3', 'leg.%')                        # knees
A.s(2.35, 3.2, 2.2, 2.6, 1.5, 3.6, 'M1', 'leg.%')                          # heel fins
A.s(2.35, 2.9, 2.2, 2.6, 3.6, 4.3, 'M3', 'leg.%')
for sx, s in ((1, 'L'), (-1, 'R')):
    for cx in (1.25, 2.4, 3.55):                                           # bone-white claws, two steps
        A.b(-2.3, -1.55, (cx - 0.34) * sx, (cx + 0.34) * sx, 0.0, 0.66, 'CL', 'leg.' + s)
        A.b(-2.75, -2.25, (cx - 0.2) * sx, (cx + 0.2) * sx, 0.0, 0.4, 'CL', 'leg.' + s)

# ---- hunched torso: the chest hangs forward of the hips, the hump rides behind it
A.b(-1.6, 2.9, -4.0, 4.0, 4.3, 6.1, 'D3')                                  # hips
A.b(-1.9, -1.6, -2.1, 2.1, 4.6, 5.95, 'B3')                                # lower belly
A.b(-2.6, 3.1, -3.7, 3.7, 5.9, 8.9, 'D1')                                  # waist
A.b(-2.9, -2.6, -2.7, 2.7, 6.05, 7.0, 'B3')                                # pale belly plates
A.b(-3.05, -2.6, -2.9, 2.9, 7.0, 8.0, 'B1')
A.b(-2.9, -2.6, -2.7, 2.7, 8.0, 8.85, 'B3')
A.s(-1.6, 2.2, 3.7, 4.1, 6.3, 8.5, 'D3')                                   # flank steps
A.b(-4.3, 2.9, -4.8, 4.8, 8.7, 12.0, 'D1')                                 # chest
A.b(-1.2, 4.0, -3.9, 3.9, 11.8, 13.3, 'D1')                                # back hump
A.b(0.3, 3.6, -2.9, 2.9, 13.3, 13.9, 'D2')
A.s(2.85, 3.2, 0.9, 3.5, 9.3, 11.3, 'D3')                                  # back plates beside the spine
A.s(3.05, 3.4, 0.9, 3.1, 6.5, 8.4, 'D3')
A.b(3.95, 5.0, -0.3, 0.3, 11.9, 13.2, 'M1')                                # dorsal fins down the spine
A.b(2.85, 4.1, -0.3, 0.3, 9.4, 11.0, 'M1')
A.b(2.85, 3.7, -0.3, 0.3, 8.8, 9.4, 'M3')
A.b(3.05, 4.1, -0.3, 0.3, 6.6, 8.0, 'M1')
A.b(3.05, 3.7, -0.3, 0.3, 6.0, 6.6, 'M3')

# ---- broad shoulders: shell plates and barnacles
A.s(-3.6, 1.8, 4.6, 7.6, 9.3, 12.6, 'D1')
A.s(-2.9, 1.1, 7.6, 8.0, 9.7, 11.4, 'D3')
A.s(-3.4, 1.6, 4.3, 6.5, 12.5, 13.3, 'S2')                                 # three lames stepping down the outside
A.s(-3.8, 2.0, 6.1, 7.9, 12.0, 13.0, 'S1')
A.s(-3.3, 1.5, 7.5, 8.5, 10.8, 12.3, 'S3')
def barnacle(x, y, z, w, h, bone='body'):
    A.b(y - w / 2, y + w / 2, x - w / 2, x + w / 2, z - 0.05, z + h, 'BN', bone)
    A.b(y - w * 0.22, y + w * 0.22, x - w * 0.22, x + w * 0.22, z + h, z + h + 0.05, 'DK', bone)
for (x, y, z, w, h) in ((5.0, -2.2, 13.3, 0.95, 0.7), (5.7, 0.4, 13.3, 0.7, 0.5), (4.8, -0.6, 13.3, 0.55, 0.38), (7.1, -0.2, 13.0, 0.7, 0.5),
                        (-5.4, 0.1, 13.3, 0.95, 0.7), (-4.8, -2.2, 13.3, 0.7, 0.5), (-5.9, -1.3, 13.3, 0.5, 0.36), (-7.0, -2.0, 13.0, 0.7, 0.5),
                        (1.7, 2.3, 13.9, 0.7, 0.45), (-1.8, 1.4, 13.9, 0.6, 0.4)):
    barnacle(x, y, z, w, h)

# ---- head: a jowly face under a squid's mantle that tapers and sweeps back
A.bone('head', (0, -3.4, 11.0), (0, -3.4, 12.8))
A.b(-6.4, -2.8, -2.4, 2.4, 9.4, 12.4, 'D1', 'head')                        # face
A.b(-6.5, -3.6, -3.3, 3.3, 9.6, 11.0, 'D3', 'head')                        # jowls the beard grows from
A.b(-6.8, -3.2, -2.75, 2.75, 12.2, 14.1, 'D1', 'head')                     # heavy forehead
A.eyes_glow(-6.4, 0.6, 11.15, w=1.5, h=0.7, key='GL', bone='head', brow='D3')
A.tilt((0, -4.4, 12.9), -34)                                               # the mantle leans back
A.b(-6.9, -2.1, -2.6, 2.6, 12.6, 14.6, 'D1', 'head')
A.b(-7.05, -1.95, -2.75, 2.75, 12.55, 13.25, 'D3', 'head')                 # its collar rim
A.b(-6.3, -2.5, -2.2, 2.2, 14.6, 16.4, 'D1', 'head')
A.b(-5.8, -3.0, -1.75, 1.75, 16.4, 17.8, 'D1', 'head')
A.b(-5.3, -3.5, -1.25, 1.25, 17.8, 18.8, 'D2', 'head')
A.b(-4.9, -3.9, -0.7, 0.7, 18.8, 19.4, 'D2', 'head')
A.b(-2.15, -2.0, -1.0, 1.0, 13.5, 14.5, 'D3', 'head')                      # a darker ridge down the back of the mantle
A.b(-2.55, -2.4, -0.8, 0.8, 14.8, 16.2, 'D3', 'head')
A.b(-3.05, -2.9, -0.6, 0.6, 16.6, 17.6, 'D3', 'head')
A.s(-4.7, -4.1, 1.6, 2.5, 16.8, 17.4, 'M3', 'head')                        # the mantle's two small fins near its tip
A.s(-4.7, -4.1, 1.4, 3.2, 17.4, 18.2, 'M1', 'head')
A.s(-4.7, -4.1, 1.1, 2.4, 18.2, 18.8, 'M2', 'head')
for (y, z, r) in ((-6.9, 13.95, 0.32), (-6.3, 15.5, 0.28), (-5.8, 17.1, 0.24)):   # glowing spots up the mantle
    A.b(y - 0.06, y, -r, r, z - r, z + r, 'GS', 'head')
A.s(-5.9, -5.4, 2.6, 2.66, 13.9, 14.4, 'GS', 'head')
A.s(-5.5, -5.0, 2.2, 2.26, 15.1, 15.6, 'GS', 'head')
A.s(-5.45, -4.95, 1.75, 1.81, 16.7, 17.15, 'GS', 'head')
A.untilt()

# ---- the beard: six tentacles hanging with their pale undersides turned to the front, tips curling outward
def seg(a, c, w, d, key, bone, fwd=0.0, extend=0.0):
    """box from a to c that keeps its width across the front (limb() turns with the slope); fwd moves it toward the front face"""
    if a[2] < c[2]: a, c = c, a
    L = math.dist(a, c); u = [(a[i] - c[i]) / L for i in range(3)]
    al = -math.asin(u[1]); be = math.atan2(u[0], u[2])
    back = (math.sin(al) * math.sin(be), math.cos(al), math.sin(al) * math.cos(be))
    A.rb(tuple((a[i] + c[i]) / 2 - back[i] * fwd for i in range(3)), (w, d, L + extend), key, bone, rot=(math.degrees(al), math.degrees(be), 0))
def tentacle(n, pts, wd):
    t = 'tent%d' % n
    A.bone(t, pts[0], pts[-1], 'head')
    for j in range(len(pts) - 1):
        a, c, w = pts[j], pts[j + 1], wd[j]
        if j == len(pts) - 2:
            seg(a, c, w, w, 'B2', t, extend=0.2)                           # the curled tip is all underside
        else:
            seg(a, c, w, w, 'D1' if j % 2 == 0 else 'D3', t, extend=0.3)
            if j: seg(a, c, w * 0.56, 0.3, 'B2', t, fwd=w / 2 - 0.08, extend=0.2)
n = 0
for path, wd in ((((0.55, -6.45, 10.8), (0.6, -7.05, 8.7), (0.85, -7.05, 6.8), (1.6, -7.05, 6.15), (2.2, -7.05, 6.75)), (1.1, 0.95, 0.78, 0.62)),
                 (((1.65, -6.4, 10.8), (1.9, -6.8, 9.1), (2.45, -6.8, 7.7), (3.2, -6.8, 7.45), (3.65, -6.8, 8.1)), (1.05, 0.9, 0.72, 0.58)),
                 (((2.75, -6.3, 10.7), (3.2, -6.5, 9.7), (3.85, -6.5, 8.9), (4.5, -6.5, 9.0), (4.75, -6.5, 9.65)), (1.0, 0.82, 0.66, 0.52))):
    for sx in (1, -1):
        n += 1
        tentacle(n, [(p[0] * sx, p[1], p[2]) for p in path], wd)

# ---- long arms hanging to the ground, webbed hands, bone-white claws
for sx, s in ((1, 'L'), (-1, 'R')):
    a = 'arm.' + s
    A.bone(a, (6.1 * sx, -0.9, 11.3), (7.1 * sx, -2.4, 2.2))
    A.b(-2.3, 0.5, 5.1 * sx, 7.1 * sx, 6.6, 9.7, 'D1', a)                  # upper arm
    A.b(-3.3, 0.2, 5.4 * sx, 8.1 * sx, 3.6, 7.0, 'D1', a)                  # heavy forearm
    A.b(-3.1, 0.0, 5.6 * sx, 7.9 * sx, 7.0, 7.2, 'D2', a)
    A.b(-3.5, 0.4, 5.2 * sx, 8.3 * sx, 3.4, 4.3, 'D3', a)                  # wrist
    A.b(-1.8, -1.4, 8.05 * sx, 8.9 * sx, 4.8, 6.8, 'M1', a)                # ragged forearm fin
    A.b(-1.8, -1.4, 8.9 * sx, 9.3 * sx, 5.4, 6.4, 'M3', a)
    A.b(-1.8, -1.4, 8.25 * sx, 8.9 * sx, 4.3, 4.8, 'M3', a)
    A.b(-4.1, -0.7, 5.4 * sx, 8.6 * sx, 2.2, 3.8, 'D3', a)                 # palm
    for cx in (5.75, 7.0, 8.25):                                           # three fingers
        A.b(-4.2, -2.9, (cx - 0.32) * sx, (cx + 0.32) * sx, 1.2, 2.4, 'D1', a)
        A.spike((cx * sx, -3.65, 1.45), (0, -0.5, -1.0), 1.3, 0.56, 'CL', None, a)
    for cx in (6.375, 7.625):                                              # webbing between them
        A.b(-3.85, -3.35, (cx - 0.305) * sx, (cx + 0.305) * sx, 1.5, 2.3, 'M1', a)
    A.b(-3.8, -2.8, 4.85 * sx, 5.45 * sx, 2.0, 3.1, 'D1', a)               # thumb
    A.b(-4.35, -3.75, 4.95 * sx, 5.35 * sx, 1.7, 2.3, 'CL', a)
    for z in (8.6, 7.4):                                                   # glowing spots down the arm
        A.b(-2.36, -2.3, 5.85 * sx, 6.35 * sx, z, z + 0.5, 'GS', a)
        A.b(-1.15, -0.65, 7.1 * sx, 7.16 * sx, z, z + 0.5, 'GS', a)
    for z in (6.2, 5.3, 4.45):
        A.b(-3.36, -3.3, 6.5 * sx, 7.0 * sx, z, z + 0.5, 'GS', a)

# ---- two tattered fin-wings behind the shoulders: three spines, torn membrane
for sx, s in ((1, 'L'), (-1, 'R')):
    w = 'wing.' + s
    A.bone(w, (3.3 * sx, 4.2, 11.9), (7.6 * sx, 4.2, 15.0))
    A.b(3.6, 4.6, 2.6 * sx, 3.8 * sx, 11.3, 12.6, 'D3', w)                 # root
    for (x, z, t) in ((6.0, 16.0, 0.6), (8.6, 15.1, 0.55), (9.2, 12.9, 0.5)):
        A.limb((3.3 * sx, 4.3, 11.9), (x * sx, 4.3, z), t, t, 'D3', w)
    for i, (x0, x1, z0, z1) in enumerate(((3.7, 4.5, 12.0, 13.4), (4.5, 5.3, 12.1, 14.7), (5.3, 6.1, 12.2, 15.7), (6.1, 6.9, 13.0, 15.0),
                                          (6.9, 7.7, 12.5, 14.6), (7.7, 8.5, 12.6, 14.9), (8.5, 9.1, 13.1, 14.0))):
        A.b(4.15, 4.45, x0 * sx, x1 * sx, z0, z1, 'M1' if i % 2 == 0 else 'M3', w)
globals().update(A.module())
