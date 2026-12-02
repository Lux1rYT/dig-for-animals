# Elephant: Traits: 1 a long trunk hanging to the ground with a curled tip, on its own chain; 2 two big flat ears wider than the head, flared out about 20 degrees, pink inside; 3 short ivory tusks, pillar legs with pale toenails, a kind face with big eyes.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Elephant', move='trot', rarity='Rare', title='Elephant', note='')
A.tones('F', '9aa0b0').tones('P', 'f2b8c8').pal(TK='fff6e0', CL='fff6e0', IR='6a4a3a')
A.smooth('TK')
A.body(0.4, 5.0)

# ---- pillar legs: a wider foot with three pale toenails, a wrinkle band at the knee
def pillars(name, y):
    A.legs(name, 1.45, y, 3.1, w=1.7, d=1.7, key='F1', paw='F3', paw_h=0.6, toes=0, grow=0.12, fwd=0.12)
    fy = y - 0.85 - 0.12
    for sx, s in ((1, 'L'), (-1, 'R')):
        bn = name.replace('%', s)
        for cx in (0.82, 1.45, 2.08):
            A.b(fy - 0.14, fy + 0.05, (cx - 0.21) * sx, (cx + 0.21) * sx, 0.0, 0.48, 'CL', bn)
        A.b(y - 0.9, y + 0.9, 0.55 * sx, 2.35 * sx, 1.5, 1.9, 'F3', bn)
pillars('leg.%', -1.1)
pillars('hind.%', 1.95)

# ---- chubby body: light top in two steps, darker flanks, a rounded rump, a thin tail with a dark tuft
A.loaf(-2.2, 2.9, 2.35, 2.6, 7.3, 'F', side=0, cap2=0.3)
A.s(-1.5, 2.45, 2.35, 2.65, 3.2, 6.7, 'F3')
A.b(3.2, 3.42, -1.3, 1.3, 3.9, 6.1, 'F3')                                  # rump: a darker middle step
A.bone('tail1', (0, 3.35, 6.0), (0, 3.6, 3.9))
A.limb((0, 3.3, 6.05), (0, 3.55, 4.2), 0.45, 0.45, 'F4', 'tail1')
A.b(3.3, 3.8, -0.32, 0.32, 3.4, 4.35, 'F4', 'tail1')

# ---- head: a high stepped dome, big eyes on both sides of the trunk
FY = -4.8                                                                   # the face plane
A.bone('head', (0, -2.2, 6.2), (0, -2.2, 7.8))
A.b(-2.7, -1.7, -1.9, 1.9, 3.7, 7.0, 'F1', 'head')                         # neck
A.loaf(FY, -1.8, 2.3, 4.3, 8.5, 'F', bone='head', front=0, side=0, back=0, cap2=0.3)
A.eyes(FY, 0.95, 6.05, w=0.95, h=1.05, bw=0.35, iris='IR')
A.b(FY - 0.2, FY + 0.6, -0.7, 0.7, 3.95, 4.55, 'F2', 'head')               # lower lip behind the trunk

# ---- trunk on its own chain: hangs to the ground, wrinkle rings, the tip curls forward and up
A.chain('tent', [(0, FY - 0.3, 6.5), (0, FY - 0.75, 4.6), (0, FY - 0.85, 2.5), (0, FY - 1.6, 0.5)], 'head')
A.b(FY - 0.55, FY + 0.1, -0.75, 0.75, 6.25, 6.75, 'F1', 'tent1')           # root, stepping out of the forehead
A.b(FY - 1.15, FY + 0.1, -0.85, 0.85, 4.5, 6.3, 'F1', 'tent1')
A.b(FY - 1.2, FY + 0.05, -0.9, 0.9, 5.15, 5.55, 'F3', 'tent1')              # wrinkle ring
A.b(FY - 1.3, FY - 0.2, -0.72, 0.72, 2.4, 4.6, 'F1', 'tent2')
A.b(FY - 1.35, FY - 0.15, -0.77, 0.77, 3.3, 3.7, 'F3', 'tent2')
A.b(FY - 1.35, FY - 0.4, -0.6, 0.6, 0.75, 2.5, 'F1', 'tent3')
A.b(FY - 1.4, FY - 0.35, -0.65, 0.65, 1.55, 1.95, 'F3', 'tent3')
A.b(FY - 2.3, FY - 0.5, -0.55, 0.55, 0.3, 1.1, 'F3', 'tent3')              # the curl: forward just above the ground (the idle sways it) ...
A.b(FY - 2.65, FY - 2.0, -0.5, 0.5, 0.85, 1.9, 'F1', 'tent3')              # ... and up
A.b(FY - 2.52, FY - 2.13, -0.32, 0.32, 1.85, 1.97, 'P1', 'tent3')          # pink tip

# ---- short ivory tusks beside the trunk, curving forward and up
A.limbs((1.3, FY + 0.3, 5.2), (1.6, FY - 1.4, 4.5), 0.6, 0.6, 'TK', 'head')
A.limbs((1.6, FY - 1.25, 4.55), (1.72, FY - 2.2, 5.15), 0.45, 0.45, 'TK', 'head')

# ---- ears: big flat slabs 0.5 thick, hinged on the head's sides and flared out; the face that shows from the side and the front is pink
ANG = 24
SN, CS = math.sin(math.radians(ANG)), math.cos(math.radians(ANG))
HX, HY = 2.3, -3.5
def ear(u0, u1, z0, z1, key, t=0.5, out=0.0):
    """a slab from u0 to u1 behind the hinge, in the flared ear plane; out = how far its middle sits toward the outer face"""
    um = (u0 + u1) / 2
    A.rbs((HX + um * SN + out * CS, HY + um * CS - out * SN, (z0 + z1) / 2), (t, u1 - u0, z1 - z0), key, 'ear.%', rot=(0, 0, -ANG))
A.bone_lr('ear.%', (HX, HY, 6.3), (HX + 2.0 * SN, HY + 2.0 * CS, 6.3), 'head')
ear(0.0, 2.5, 3.9, 8.75, 'F1')                                             # taller than the head's shoulders, so they show in the outline
ear(2.45, 3.5, 4.6, 8.15, 'F1')                                            # the rounded rear edge
ear(0.45, 2.3, 4.5, 8.2, 'P1', t=0.12, out=0.26)
ear(2.3, 3.05, 5.15, 7.6, 'P1', t=0.12, out=0.26)
globals().update(A.module())
