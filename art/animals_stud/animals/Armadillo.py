# Armadillo: Traits: arched terracotta shell (shoulder shield, bands with dark grooves, hip shield), big head with a head shield and clear eyes, tall pink ears, banded tail.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Armadillo', move='trot', rarity='Rare')
A.tones('S', 'dd8648').tones('F', 'f8cdb0').pal(PK='ff9aa8', SD='7c4424')
A.body(0.2, 1.8)
A.legs('leg.%', 0.95, -1.0, 1.1, w=0.8, d=0.8, key='F3', paw='F3', paw_h=0.3, toes=3, claw='CL')
A.legs('hind.%', 0.95, 1.6, 1.1, w=0.8, d=0.8, key='F3', paw='F3', paw_h=0.3, toes=3, claw='CL')
A.b(-1.5, 2.1, -1.4, 1.4, 0.8, 2.0, 'F1')                                  # soft body under the shell
A.b(-1.9, -0.8, -1.9, 1.9, 1.3, 3.6, 'S1'); A.b(-1.75, -0.9, -1.45, 1.45, 3.6, 4.05, 'S2')   # shoulder shield
A.b(-0.8, 1.0, -1.8, 1.8, 1.45, 4.0, 'S1'); A.b(-0.8, 1.0, -1.35, 1.35, 4.0, 4.45, 'S2')     # banded middle, the highest arch
A.b(-0.5, 0.7, -0.8, 0.8, 4.45, 4.7, 'S2')
for y in (-0.35, 0.1, 0.55):                                               # dark grooves between the bands
    A.b(y - 0.07, y + 0.07, -1.85, 1.85, 1.45, 4.05, 'SD'); A.b(y - 0.07, y + 0.07, -1.4, 1.4, 4.0, 4.5, 'SD')
A.b(1.0, 2.4, -1.9, 1.9, 1.3, 3.5, 'S1'); A.b(1.1, 2.25, -1.45, 1.45, 3.5, 3.95, 'S2')       # hip shield
A.bone('head', (0, -1.7, 2.0), (0, -1.7, 3.4))
A.b(-3.6, -1.7, -1.3, 1.3, 0.9, 3.1, 'F1', 'head')                         # bigger head
A.b(-3.45, -1.8, -1.05, 1.05, 3.1, 3.45, 'S1', 'head')                     # head shield
A.b(-4.5, -3.6, -0.6, 0.6, 1.0, 1.9, 'F1', 'head')                         # snout
A.b(-4.9, -4.5, -0.36, 0.36, 1.1, 1.7, 'F3', 'head')
A.b(-5.05, -4.9, -0.25, 0.25, 1.25, 1.65, 'NS', 'head')
A.eyes(-3.6, 0.3, 1.95, w=0.8, h=0.85, iris=None, bw=0.14)
A.bone_lr('ear.%', (0.75, -2.2, 3.3), (0.75, -2.2, 4.6), 'head')
A.s(-2.4, -2.0, 0.45, 1.1, 3.25, 4.3, 'PK', 'ear.%')
A.s(-2.4, -2.0, 0.57, 0.98, 4.3, 4.65, 'PK', 'ear.%')
A.chain('tail', [(0, 2.4, 2.1), (0, 3.6, 1.45), (0, 4.8, 0.85)])
A.limb((0, 2.3, 2.2), (0, 3.6, 1.45), 0.85, 0.85, 'S1', 'tail1')
A.limb((0, 3.5, 1.5), (0, 4.8, 0.85), 0.55, 0.55, 'SD', 'tail2')
globals().update(A.module())
