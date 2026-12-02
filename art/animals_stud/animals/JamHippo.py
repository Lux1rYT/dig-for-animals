# Jam Hippo (imaginary, Wafer Cliffs): Traits: chubby mauve hippo with strawberry jam over its back in stepped drips, jam-dipped feet, big square snout with two teeth.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('JamHippo', move='trot', rarity='Rare', title='Jam Hippo')
A.tones('F', 'c9a4d8').tones('J', 'e0284a').pal(SD='ffe9a8', IR='5a3a6a')
A.smooth('J1', 'J2')
A.body(0.1, 2.7)
A.legs('leg.%', 1.15, -1.3, 1.5, w=1.2, d=1.2, key='F1', paw='J1', paw_h=0.45, toes=3)
A.legs('hind.%', 1.15, 1.5, 1.5, w=1.2, d=1.2, key='F1', paw='J1', paw_h=0.45, toes=3)
A.loaf(-2.2, 2.4, 2.0, 1.2, 4.2, 'F', cap=0)
A.b(-2.05, 2.25, -1.85, 1.85, 4.2, 4.6, 'J1')                              # jam
A.b(-1.5, 1.7, -1.3, 1.3, 4.6, 4.8, 'J2')
for y, d in ((-1.6, 1.3), (-0.6, 0.7), (0.5, 1.6), (1.5, 0.9)):
    A.s(y, y + 0.6, 2.3, 2.42, 4.2 - d, 4.25, 'J1')                        # drips down the flanks
for x, yy in ((-0.6, 0.2), (0.5, 1.1), (-1.1, -0.9)):
    A.b(yy, yy + 0.22, x, x + 0.22, 4.8, 4.92, 'SD')                       # seeds
A.bone('head', (0, -2.2, 3.2), (0, -2.2, 4.6))
A.loaf(-4.4, -2.2, 1.8, 1.9, 4.6, 'F', bone='head', front=0, side=0)
A.b(-5.6, -4.4, -1.6, 1.6, 1.9, 3.5, 'F2', 'head')                         # big square snout
A.s(-5.66, -5.6, 0.55, 1.0, 3.0, 3.3, 'DK', 'head')
A.s(-5.5, -5.2, 0.9, 1.25, 1.5, 1.95, 'TG', 'head')
A.eyes(-4.4, 0.55, 3.6, w=0.75, h=0.8, bw=0.3, iris='IR')
A.bone_lr('ear.%', (1.5, -2.7, 4.6), (1.5, -2.7, 5.2), 'head')
A.s(-2.95, -2.5, 1.2, 1.85, 4.5, 5.05, 'F1', 'ear.%')
A.s(-3.0, -2.95, 1.35, 1.7, 4.65, 4.95, 'PK', 'ear.%')
A.bone('tail1', (0, 2.7, 3.2), (0, 3.2, 2.6))
A.b(2.65, 3.0, -0.2, 0.2, 2.4, 3.3, 'F3', 'tail1')
globals().update(A.module())
