# Stegosaurus: Traits: arched back with a double row of orange plates, small low head with a beak, four tail spikes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Stegosaurus', move='trot', rarity='Uncommon')
A.tones('F', '6f9a84').tones('C', 'e2eccb').tones('P', 'f28a2e').pal(CL='f4eedc')
A.body(0.2, 2.8)
A.legs('leg.%', 1.15, -1.6, 1.9, w=1.1, d=1.1, key='F1', paw='F3', paw_h=0.4, toes=3, claw='CL')
A.legs('hind.%', 1.15, 1.9, 2.3, w=1.2, d=1.2, key='F1', paw='F3', paw_h=0.4, toes=3, claw='CL')
A.loaf(-2.4, 2.6, 1.7, 1.6, 4.4, 'F', belly_key='C1', cap2=0.4)
A.bone('head', (0, -2.4, 2.9), (0, -2.4, 4.2))
A.b(-3.5, -2.3, -0.8, 0.8, 2.1, 3.5, 'F1', 'head')                         # neck
A.b(-4.9, -3.5, -0.8, 0.8, 1.9, 3.1, 'F1', 'head')
A.b(-4.7, -3.6, -0.6, 0.6, 3.1, 3.3, 'F2', 'head')
A.b(-5.3, -4.9, -0.5, 0.5, 1.95, 2.6, 'C1', 'head')                        # beak
A.eyes_side(0.8, -4.6, 2.35, d=0.6, h=0.6, style='dot')
A.chain('tail', [(0, 2.6, 3.0), (0, 4.2, 2.6), (0, 5.8, 2.1), (0, 7.2, 1.7)])
A.b(2.6, 4.3, -1.0, 1.0, 2.0, 3.6, 'F1', 'tail1')
A.b(4.3, 5.9, -0.7, 0.7, 1.8, 3.0, 'F1', 'tail2')
A.b(5.9, 7.3, -0.4, 0.4, 1.6, 2.4, 'F3', 'tail3')
for i, (y, h) in enumerate(((-1.9, 1.0), (-1.0, 1.5), (0.0, 1.9), (1.0, 1.9), (2.0, 1.5), (3.2, 1.1), (4.3, 0.8))):   # plates
    x = 0.32 if i % 2 == 0 else -0.32
    z = 4.75 if -1.5 < y < 1.7 else 4.35 if y < 2.6 else 3.55 if y < 4.3 else 2.95
    bn = 'body' if y < 2.6 else 'tail1' if y < 4.3 else 'tail2'
    A.b(y - 0.42, y + 0.42, x - 0.16, x + 0.16, z - 0.1, z + h * 0.6, 'P1', bn)
    A.b(y - 0.24, y + 0.24, x - 0.16, x + 0.16, z + h * 0.6, z + h, 'P2', bn)
for y in (6.2, 6.9):
    for sx in (1, -1):
        A.limb((0.3 * sx, y, 2.1), (1.4 * sx, y + 0.2, 3.0), 0.3, 0.3, 'CL', 'tail3')   # tail spikes
globals().update(A.module())
