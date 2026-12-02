# Crystal Deer: Traits: slim lavender deer, long neck and legs, glowing crystal antlers, white spots and tail tuft.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CrystalDeer', move='trot', rarity='Rare', title='Crystal Deer')
A.tones('F', 'b79af2').tones('C', 'f6f0ff').pal(X1='c9f3ff', HF='4a3a7a', IR='5a3fc0').glows(XG='7fe9ff')
A.body(0.1, 3.8)
A.legs('leg.%', 0.75, -1.3, 3.1, w=0.7, d=0.7, key='F1', paw='HF', paw_h=0.45, toes=2, grow=0.05, fwd=0.1)
A.legs('hind.%', 0.75, 1.5, 3.1, w=0.7, d=0.7, key='F1', paw='HF', paw_h=0.45, toes=2, grow=0.05, fwd=0.1)
A.loaf(-1.8, 2.0, 1.2, 2.8, 4.9, 'F', belly_key='C1')
A.s(1.0, 1.9, 1.2, 1.55, 3.3, 4.5, 'F3', 'hind.%')                         # haunch
for x, y in ((-0.5, -0.6), (0.4, 0.1), (-0.3, 0.9), (0.55, 1.4)):
    A.b(y - 0.2, y + 0.2, x - 0.2, x + 0.2, 4.9, 4.96, 'C1')               # fawn spots
A.bone('neck1', (0, -1.5, 4.4), (0, -2.3, 6.3))
A.limb((0, -1.4, 4.1), (0, -2.35, 6.4), 1.15, 1.15, 'F1', 'neck1')
A.limb((0, -1.95, 4.1), (0, -2.85, 6.2), 0.7, 0.4, 'C1', 'neck1')          # pale throat
A.bone('head', (0, -2.3, 6.3), (0, -2.3, 7.8), 'neck1')
A.loaf(-4.0, -1.9, 1.3, 5.9, 7.9, 'F', bone='head', front=0, side=0)
A.b(-4.9, -4.0, -0.75, 0.75, 6.0, 6.9, 'C1', 'head')                       # muzzle
A.b(-5.05, -4.9, -0.3, 0.3, 6.55, 6.9, 'NS', 'head')
A.eyes(-4.0, 0.35, 6.75, w=0.8, h=0.85, bw=0.12)
A.bone_lr('ear.%', (1.3, -2.6, 7.2), (2.4, -2.6, 7.5), 'head')
A.s(-2.9, -2.4, 1.3, 2.3, 6.95, 7.45, 'F1', 'ear.%')
A.s(-2.96, -2.9, 1.45, 2.15, 7.05, 7.35, 'C1', 'ear.%')
for sx, s in ((1, 'L'), (-1, 'R')):                                        # crystal antlers, glowing tips
    A.limb((0.7 * sx, -2.7, 7.6), (1.25 * sx, -2.5, 9.4), 0.42, 0.42, 'X1', 'head')
    A.limb((1.2 * sx, -2.52, 9.2), (1.4 * sx, -2.45, 10.1), 0.34, 0.34, 'XG', 'head')
    A.limb((1.0 * sx, -2.6, 8.4), (2.0 * sx, -2.95, 9.1), 0.34, 0.34, 'X1', 'head')
    A.limb((1.85 * sx, -2.9, 9.0), (2.4 * sx, -3.1, 9.45), 0.3, 0.3, 'XG', 'head')
    A.limb((0.85 * sx, -2.65, 8.0), (0.3 * sx, -3.2, 8.9), 0.3, 0.3, 'X1', 'head')
A.bone('tail1', (0, 2.0, 4.4), (0, 2.8, 4.7))
A.b(2.2, 2.75, -0.4, 0.4, 4.1, 4.9, 'C1', 'tail1')
globals().update(A.module())
