# Saucer Crab (imaginary, space): Traits: 1 a flying saucer for a shell, wider than its legs, with a pale glass dome on top; 2 eight round lights in two sizes set into a dark groove round the rim (they glow: Rare); 3 coral claws and legs under the rim, two eyes on stalks peeking over the front edge.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('SaucerCrab', move='scuttle', rarity='Rare', title='Saucer Crab', note='A crab that lives under a flying saucer')
A.tones('S', 'aab8d0').tones('D', '7fe0d0').tones('O', 'ff7a5a').pal(HL='effffb', EB='f4f6ff').glows(GL='ffd84a')   # Rare: only the rim lights glow
A.smooth('D1', 'D2', 'HL', 'EB')                                           # glass dome and eyeballs stay smooth
A.body(0.0, 1.4)


def disc(r, z0, z1, key, bone='body', n=3):
    """stepped round disc of radius r: 12 sides from three boxes, 8 from two"""
    a = (0.5 if n == 3 else 0.6) * r
    A.b(-a, a, -r, r, z0, z1, key, bone); A.b(-r, r, -a, a, z0, z1, key, bone)
    if n == 3: A.b(-0.8 * r, 0.8 * r, -0.8 * r, 0.8 * r, z0, z1, key, bone)


disc(2.7, 1.0, 1.35, 'S4', n=2)                                            # the saucer: underside
disc(3.85, 1.35, 1.65, 'S3')                                               # lower lip
disc(3.6, 1.65, 2.25, 'S4')                                                # the groove that holds the lights
disc(4.0, 2.25, 2.6, 'S1')                                                 # rim, the widest edge
disc(3.0, 2.6, 3.0, 'S2')                                                  # light upper hull
A.bone('head', (0, 0, 3.0), (0, 0, 4.5))                                   # the dome is the head (crowns and snow land on it)
disc(1.8, 2.95, 3.8, 'D1', 'head', n=2)
disc(1.3, 3.8, 4.3, 'D1', 'head', n=2)
A.b(-0.75, 0.75, -0.75, 0.75, 4.3, 4.55, 'D2', 'head')
A.b(-1.86, -1.8, 0.4, 0.9, 3.3, 3.58, 'HL', 'head')                        # glass glint
A.b(-1.36, -1.3, 0.35, 0.6, 3.9, 4.12, 'HL', 'head')
for y in (-1, 1):                                                          # big round lights: front, back, left, right
    A.b(3.55 * y, 3.75 * y, -0.6, 0.6, 1.78, 2.12, 'GL'); A.b(3.55 * y, 3.75 * y, -0.4, 0.4, 1.7, 2.2, 'GL')
A.s(-0.6, 0.6, 3.55, 3.75, 1.78, 2.12, 'GL'); A.s(-0.4, 0.4, 3.55, 3.75, 1.7, 2.2, 'GL')
for y in (-1, 1):                                                          # small lights on the four diagonal corners
    A.rbs((2.95, 2.95 * y, 1.95), (0.3, 0.5, 0.36), 'GL', rot=(0, 0, 45 * y))
A.b(-2.4, 2.2, -1.9, 1.9, 0.55, 1.05, 'O1')                                # the crab under the saucer
A.b(-4.0, -2.3, -1.15, 1.15, 0.45, 1.3, 'O1')                              # its front, peeking out under the rim
A.b(-4.06, -4.0, -0.35, 0.35, 0.62, 0.72, 'DK'); A.s(-4.06, -4.0, 0.35, 0.47, 0.72, 0.84, 'DK')   # smile
for sx, s in ((1, 'L'), (-1, 'R')):
    e = 'antenna.' + s                                                     # eye stalks rise in front of the rim and look over it
    A.bone(e, (0.9 * sx, -4.2, 1.0), (0.9 * sx, -4.25, 3.1))
    A.b(-4.4, -3.95, 0.7 * sx, 1.1 * sx, 0.9, 3.05, 'O1', e)
    A.b(-4.6, -3.85, 0.4 * sx, 1.4 * sx, 3.0, 4.05, 'EB', e)               # eyeball
    A._eye(lambda u0, u1, d0, d1, z0, z1, k, sx=sx, e=e: A.b(-4.6 - d1, -4.6 - d0, (0.5 + u0) * sx, (0.5 + u1) * sx, z0, z1, k, e),
           0.8, 0.85, 3.1, 'cute', 'IR', True, None, 0.08)                 # the kit's eye, one per stalk bone
    c = 'claw.' + s                                                        # pincers held up under the front rim, open toward the front
    A.bone(c, (1.2 * sx, -2.6, 0.85), (2.0 * sx, -5.2, 0.9))
    A.limb((1.1 * sx, -2.5, 0.8), (1.9 * sx, -3.3, 0.9), 0.5, 0.5, 'O1', c)
    A.b(-4.3, -3.0, 1.4 * sx, 2.45 * sx, 0.4, 1.33, 'O1', c)               # the claw
    A.b(-5.15, -4.25, 1.55 * sx, 2.3 * sx, 0.93, 1.28, 'O2', c)            # upper finger, a narrower prong
    A.b(-5.4, -5.1, 1.65 * sx, 2.2 * sx, 0.98, 1.23, 'O2', c)
    A.b(-4.9, -4.25, 1.6 * sx, 2.25 * sx, 0.45, 0.7, 'O3', c)               # lower finger
    for i, y in enumerate((-1.3, 0.0, 1.3)):                               # walking legs under the rim
        l = 'leg%d.%s' % (i + 1, s)
        A.bone(l, (1.8 * sx, y, 0.85), (3.35 * sx, y, 0.0))
        A.limb((1.7 * sx, y, 0.8), (2.95 * sx, y, 1.15), 0.45, 0.45, 'O1', l)
        A.limb((2.9 * sx, y, 1.2), (3.3 * sx, y + 0.1, 0.06), 0.4, 0.4, 'O3', l)
globals().update(A.module())
