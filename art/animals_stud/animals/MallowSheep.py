# Mallow Sheep (imaginary, Wafer Cliffs): Traits: wool made of white, pink and blue marshmallow blocks, cream face, chocolate legs.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('MallowSheep', move='trot', rarity='Common', title='Mallow Sheep')
A.tones('W', 'fffaf4').tones('K', 'ffc9dc').tones('B', 'c4e6ff').tones('F', 'f7dcc0').pal(CH='6a3e28', CH2='8a5638')
A.body(0.0, 2.6)
A.legs('leg.%', 0.9, -1.1, 1.6, w=0.8, d=0.8, key='CH', paw='CH2', paw_h=0.35, toes=2)
A.legs('hind.%', 0.9, 1.3, 1.6, w=0.8, d=0.8, key='CH', paw='CH2', paw_h=0.35, toes=2)
A.b(-1.8, 1.9, -1.6, 1.6, 1.4, 3.8, 'W1')                                  # wool core
for (x, y, z, r, k) in ((-0.9, -1.0, 3.6, 0.75, 'K1'), (0.8, -0.9, 3.7, 0.7, 'W2'), (0.0, 0.2, 3.9, 0.85, 'B1'), (-0.85, 1.15, 3.6, 0.7, 'W2'), (0.9, 1.3, 3.7, 0.75, 'K1')):
    A.b(y - r, y + r, x - r, x + r, z - r * 0.4, z + r * 0.8, k)           # marshmallows on top
for (y, z, r, k) in ((-0.9, 2.6, 0.7, 'B1'), (0.6, 2.4, 0.8, 'K1'), (1.4, 3.0, 0.55, 'W2')):
    A.s(y - r, y + r, 1.6 - 0.3, 1.6 + r * 0.6, z - r, z + r, k)           # marshmallows on the sides
A.b(1.9, 2.5, -0.7, 0.7, 2.2, 3.4, 'W2'); A.b(-2.2, -1.8, -1.0, 1.0, 1.9, 3.3, 'K1')
A.bone('head', (0, -1.8, 3.2), (0, -1.8, 4.6))
A.b(-3.3, -1.8, -1.15, 1.15, 2.4, 4.2, 'F1', 'head')                       # face
A.b(-3.6, -3.3, -0.7, 0.7, 2.5, 3.2, 'F2', 'head')                         # muzzle
A.b(-3.72, -3.6, -0.22, 0.22, 2.95, 3.2, 'NS', 'head')
A.eyes(-3.3, 0.25, 3.25, w=0.7, h=0.75, bw=0.18)
A.b(-3.1, -1.6, -1.35, 1.35, 4.0, 4.8, 'W1', 'head')                       # wool cap
A.b(-2.8, -2.0, -0.6, 0.6, 4.8, 5.3, 'K1', 'head')
A.bone_lr('ear.%', (1.15, -2.4, 3.6), (2.1, -2.4, 3.4), 'head')
A.s(-2.7, -2.2, 1.15, 2.0, 3.3, 3.75, 'F3', 'ear.%')
globals().update(A.module())
