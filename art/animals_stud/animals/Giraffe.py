# Giraffe: Traits: 1 a very long neck, as long as the body is tall, on three neck bones; 2 big brown patches with pale seams between them: raised panels in two sizes on the neck, back, flanks, shoulders and haunches; 3 two knobbed horns, long slender legs with knobby knees and dark hooves, a tufted tail, a cream belly and muzzle, a short dark mane.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Giraffe', move='trot', rarity='Rare', title='Giraffe', note='')
A.tones('F', 'f2d08a').tones('P', 'b8703a').pal(C1='fff3d6', HF='5a3a22', HN='e3bd72', IR='6b4226')
A.smooth('HF', 'HN')
B = 3.8                                                                     # underside of the body: the legs show below it
A.body(0.25, B + 1.2)

# ---- long slender legs: dark hooves, knobby knees
A.legs('leg.%', 0.85, -1.1, B + 0.3, w=0.8, d=0.8, key='F1', paw='HF', paw_h=0.5, toes=0, grow=0.06, fwd=0.1)
A.legs('hind.%', 0.85, 1.6, B + 0.3, w=0.8, d=0.8, key='F1', paw='HF', paw_h=0.5, toes=0, grow=0.06, fwd=0.1)
A.s(-1.55, -0.65, 0.4, 1.3, 1.85, 2.4, 'F3', 'leg.%')
A.s(1.15, 2.05, 0.4, 1.3, 1.85, 2.4, 'F3', 'hind.%')

# ---- short deep body, the back stepping down from the withers to the rump; cream belly climbing the flanks
HW, TOP = 1.3, B + 2.4
A.b(-1.7, 2.2, -HW, HW, B, TOP, 'F1')
A.b(-2.0, -1.7, -0.9, 0.9, B + 0.4, TOP - 0.2, 'F1')                       # chest
A.b(2.2, 2.5, -0.9, 0.9, B + 0.4, TOP - 0.3, 'F1')                         # rump
A.b(-1.45, 1.95, -HW - 0.06, HW + 0.06, B - 0.2, B + 0.55, 'C1')           # cream belly
A.b(-1.75, 0.3, -1.15, 1.15, TOP, TOP + 0.6, 'F1')                         # shoulders
A.b(-1.6, -0.45, -0.85, 0.85, TOP + 0.6, TOP + 1.0, 'F2')                  # withers
def wrap(y0, y1, z0, hw=HW, top=TOP):
    """a patch across the back and down both flanks: one raised panel that shows from the side and from above"""
    A.b(y0, y1, -hw - 0.07, hw + 0.07, z0, top + 0.07, 'P1')
wrap(-1.5, -0.55, B + 1.7); wrap(-0.25, 0.95, B + 1.65); wrap(1.25, 2.05, B + 1.7)
wrap(-1.2, -0.2, TOP + 0.2, hw=1.15, top=TOP + 0.6)                        # on the shoulders
A.b(0.25, 2.25, -0.2, 0.2, TOP - 0.1, TOP + 0.13, 'F2')                    # pale seam down the spine
A.s(-1.6, -0.6, 1.2, 1.5, B + 0.2, B + 1.35, 'P1')                         # shoulder patch, over the top of the leg
A.s(1.1, 2.1, 1.2, 1.5, B + 0.2, B + 1.4, 'P1')                            # haunch patch
A.s(-0.3, 0.8, 1.24, 1.37, B + 0.8, B + 1.4, 'P1')                         # small flank patch between them
A.b(-2.07, -1.95, -0.6, 0.6, B + 1.0, B + 1.9, 'P1')                       # chest patch
A.b(2.45, 2.57, -0.7, 0.7, B + 0.9, B + 1.85, 'P1')                        # rump patch

# ---- neck: three bones leaning forward, as long as the body is tall; big patches down the back half, smaller ones round
#      the front corners, a short dark mane
P = [(0, -1.2, 6.4), (0, -1.7, 8.433), (0, -2.2, 10.467), (0, -2.7, 12.5)]
ND = ((1.4, 1.6), (1.3, 1.5), (1.2, 1.4))                                  # width, depth of each segment
A.chain('neck', P)
SEG = math.dist(P[0], P[1])
def nk(i, s0, s1, w, d, key, off=0.0, dx=0.0, ext=0.0):
    """a box along neck segment i from s0 to s1 (studs along the whole neck), pushed `off` toward the back of the neck and dx sideways"""
    a, c = P[i], P[i + 1]; L = math.dist(a, c); n = (0, (c[2] - a[2]) / L, -(c[1] - a[1]) / L)
    p = lambda s: tuple(a[k] + (c[k] - a[k]) * (s - i * SEG) / L + n[k] * off + (dx if k == 0 else 0) for k in range(3))
    A.limb(p(s0), p(s1), w, d, key, 'neck%d' % (i + 1), ext)
for i, (w, d) in enumerate(ND):
    nk(i, i * SEG, (i + 1) * SEG, w, d, 'F1', ext=0.3)
    nk(i, max(i * SEG, 1.0), min((i + 1) * SEG, 5.9), 0.4, 0.33, 'HF', off=d / 2 + 0.135, ext=0.1)      # mane
for s0, s1 in ((0.8, 1.85), (2.15, 3.05), (3.35, 4.35), (4.65, 5.4)):      # back column: big patches
    i = min(2, int((s0 + s1) / 2 / SEG)); w, d = ND[i]
    nk(i, s0, s1, w + 0.14, 0.52 * d, 'P1', off=d / 2 - 0.26 * d + 0.07)
for s0, s1 in ((0.45, 1.2), (1.5, 2.4), (2.7, 3.55)):                      # front corners: smaller ones, staggered, a pale seam down the throat
    i = min(2, int((s0 + s1) / 2 / SEG)); w, d = ND[i]; pw = w / 2 + 0.07 - 0.12
    for sx in (1, -1):
        nk(i, s0, s1, pw, 0.42 * d, 'P1', off=-(d / 2 - 0.21 * d + 0.07), dx=sx * (0.12 + pw / 2))

# ---- head: big eyes, long cream muzzle with a smile, ears out to the sides, two knobbed horns
HY, HZ = P[3][1], P[3][2]                                                   # the head's joint, on top of the neck
FY = HY - 1.9                                                               # the face plane
A.bone('head', P[3], (0, HY, HZ + 1.5), 'neck3')
A.loaf(FY, HY + 0.8, 1.6, HZ - 1.0, HZ + 1.3, 'F', bone='head', front=0, side=0, back=0)
A.b(FY - 1.2, FY + 0.05, -0.9, 0.9, HZ - 0.95, HZ + 0.05, 'C1', 'head')    # muzzle
A.s(FY - 1.26, FY - 1.2, 0.32, 0.64, HZ - 0.32, HZ - 0.1, 'DK', 'head')    # nostrils
A.b(FY - 1.26, FY - 1.2, -0.45, 0.45, HZ - 0.72, HZ - 0.6, 'DK', 'head')   # smile
A.s(FY - 1.26, FY - 1.2, 0.45, 0.6, HZ - 0.64, HZ - 0.48, 'DK', 'head')
A.eyes(FY, 0.4, HZ, w=0.9, h=0.95, bw=0.25, iris='IR')
A.s(HY - 1.05, HY - 0.05, 1.55, 1.67, HZ - 0.55, HZ + 0.15, 'P1', 'head')  # a patch on each cheek
A.bone_lr('ear.%', (1.6, HY - 0.05, HZ + 0.6), (2.7, HY - 0.05, HZ + 0.8), 'head')
A.s(HY - 0.4, HY + 0.25, 1.55, 2.7, HZ + 0.3, HZ + 0.9, 'F1', 'ear.%')
A.s(HY - 0.46, HY - 0.4, 1.8, 2.55, HZ + 0.43, HZ + 0.77, 'C1', 'ear.%')
A.s(HY - 0.45, HY, 0.4, 0.85, HZ + 1.2, HZ + 1.9, 'HN', 'head')            # horns ...
A.s(HY - 0.55, HY + 0.1, 0.3, 0.95, HZ + 1.85, HZ + 2.3, 'HF', 'head')     # ... with dark knobs

# ---- thin tail with a dark tuft
A.chain('tail', [(0, 2.45, B + 1.9), (0, 2.9, B + 0.3), (0, 3.0, B - 0.9)])
A.limb((0, 2.4, B + 1.95), (0, 2.9, B + 0.3), 0.45, 0.45, 'F3', 'tail1')
A.b(2.6, 3.2, -0.3, 0.3, B - 1.0, B + 0.35, 'HF', 'tail2')
globals().update(A.module())
