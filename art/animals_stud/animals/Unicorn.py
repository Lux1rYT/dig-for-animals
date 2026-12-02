# Unicorn: Traits: white horse with a gold spiral horn and gold hooves, a rainbow mane down the neck and a rainbow tail, violet eyes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Unicorn', move='trot', rarity='Epic')
A.tones('W', 'fdfbff').pal(GD='ffcf3a', GD2='ffe88a', IR='8a5cf0', R1='ff5a6a', R2='ff9a3a', R3='ffe04a', R4='5ad86a', R5='4aa8ff', R6='a86cf0', NS='f2b8c8')
A.smooth('GD', 'GD2')
RB = ('R1', 'R2', 'R3', 'R4', 'R5', 'R6')
A.body(0.2, 4.0)
A.legs('leg.%', 0.8, -1.4, 3.2, w=0.75, d=0.75, key='W1', paw='GD', paw_h=0.5, toes=0, grow=0.06, fwd=0.1)
A.legs('hind.%', 0.8, 1.6, 3.2, w=0.75, d=0.75, key='W1', paw='GD', paw_h=0.5, toes=0, grow=0.06, fwd=0.1)
A.loaf(-2.0, 2.2, 1.3, 2.9, 5.1, 'W')
A.s(1.1, 2.1, 1.3, 1.62, 3.4, 4.7, 'W3', 'hind.%')                         # haunch
A.bone('neck1', (0, -1.7, 4.6), (0, -2.5, 6.6))
A.limb((0, -1.6, 4.3), (0, -2.55, 6.7), 1.2, 1.3, 'W1', 'neck1')
for i, key in enumerate(RB):                                               # rainbow mane down the back of the neck
    z = 6.75 - i * 0.46; yb = -1.6 - (z - 4.3) * 0.396 + 0.6
    A.b(yb - 0.1, yb + 0.5, -0.32, 0.32, z, z + 0.46, key, 'neck1')
A.bone('head', (0, -2.5, 6.6), (0, -2.5, 8.0), 'neck1')
A.loaf(-4.1, -2.0, 1.2, 6.2, 8.2, 'W', bone='head', front=0, side=0)
A.b(-5.0, -4.1, -0.8, 0.8, 6.3, 7.2, 'W2', 'head')                         # muzzle
A.b(-5.1, -5.0, -0.6, 0.6, 6.4, 6.8, 'NS', 'head')
A.eyes(-4.1, 0.3, 7.15, w=0.8, h=0.85, iris='IR', bw=0.1)
A.b(-3.9, -3.2, -0.35, 0.35, 8.2, 8.6, 'R1', 'head')                       # forelock
A.b(-3.3, -2.6, -0.3, 0.3, 8.2, 8.7, 'R2', 'head')
A.spike((0, -3.55, 8.5), (0, -0.25, 1.0), 2.2, 0.6, 'GD', 'GD2', 'head')   # horn
A.bone_lr('ear.%', (0.95, -2.4, 8.1), (0.95, -2.4, 8.9), 'head')
A.s(-2.6, -2.2, 0.7, 1.2, 8.0, 8.8, 'W1', 'ear.%')
A.s(-2.66, -2.6, 0.82, 1.08, 8.15, 8.65, 'NS', 'ear.%')
A.chain('tail', [(0, 2.2, 4.7), (0, 2.6, 3.3), (0, 3.0, 2.0)])
for i, key in enumerate(RB):                                               # rainbow tail
    A.b(2.2 + 0.13 * i, 2.95 + 0.13 * i, -0.42, 0.42, 4.25 - 0.45 * i, 4.72 - 0.45 * i, key, 'tail1' if i < 3 else 'tail2')
globals().update(A.module())
