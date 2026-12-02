# Raptor: biped runner. Traits: big-jawed head on an S-neck, small clawed arms, sickle toe claws, stiff striped tail, orange head quills.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Raptor', move='stride', rarity='Common')
A.tones('F', 'e8a24e').tones('C', 'fff0cf').pal(SP='8a4f22', AC='21b8a8', IR='ffe45a', CL='fff6e6')
A.body(0.2, 4.0)
A.loaf(-1.6, 1.9, 1.2, 3.0, 5.0, 'F', belly_key='C1')
for y in (-1.0, -0.1, 0.8):
    A.b(y, y + 0.45, -0.72, 0.72, 5.0, 5.06, 'SP')                         # back stripes
for sx, s in ((1, 'L'), (-1, 'R')):                                        # legs: thigh, shin, foot, claws
    b = 'leg.' + s
    A.bone(b, (0.95 * sx, 0.5, 3.6), (0.95 * sx, 0.5, 0.0))
    A.b(-0.2, 1.2, 0.55 * sx, 1.6 * sx, 2.2, 3.9, 'F1', b)
    A.b(0.25, 0.95, 0.7 * sx, 1.4 * sx, 0.45, 2.2, 'F3', b)
    A.b(-0.9, 1.05, 0.55 * sx, 1.55 * sx, 0.0, 0.45, 'F3', b)
    for cx in (0.7, 1.05, 1.4):
        A.b(-1.2, -0.9, (cx - 0.12) * sx, (cx + 0.12) * sx, 0.0, 0.32, 'CL', b)
    A.b(-1.0, -0.72, 0.5 * sx, 0.72 * sx, 0.45, 0.95, 'CL', b)             # sickle claw
A.chain('tail', [(0, 1.9, 4.1), (0, 3.9, 4.1), (0, 5.7, 4.05), (0, 7.3, 4.0)])
A.b(1.9, 3.9, -0.8, 0.8, 3.4, 4.75, 'F1', 'tail1')
A.b(3.9, 5.7, -0.55, 0.55, 3.6, 4.5, 'F1', 'tail2')
A.b(5.7, 7.3, -0.3, 0.3, 3.75, 4.3, 'F3', 'tail3')
for y, bn, hw, z in ((2.6, 'tail1', 0.6, 4.75), (3.5, 'tail1', 0.6, 4.75), (4.4, 'tail2', 0.4, 4.5), (5.2, 'tail2', 0.4, 4.5)):
    A.b(y, y + 0.4, -hw, hw, z, z + 0.06, 'SP', bn)
A.bone('neck1', (0, -1.4, 4.5), (0, -2.3, 6.2))
A.limb((0, -1.3, 4.3), (0, -2.4, 6.3), 1.15, 1.2, 'F1', 'neck1')
A.bone('head', (0, -2.3, 6.2), (0, -2.3, 7.6), 'neck1')
A.b(-4.3, -1.9, -1.0, 1.0, 5.95, 7.3, 'F1', 'head')                        # skull
A.b(-4.1, -2.1, -0.75, 0.75, 7.3, 7.5, 'F2', 'head')
A.b(-5.6, -4.3, -0.8, 0.8, 6.05, 6.95, 'F1', 'head')                       # snout
A.s(-5.5, -5.3, 0.3, 0.5, 6.95, 7.0, 'DK', 'head')                         # nostrils
A.bone('jaw', (0, -2.6, 5.95), (0, -5.4, 5.7), 'head')
A.b(-5.4, -2.5, -0.72, 0.72, 5.5, 5.92, 'C1', 'jaw')
for y in (-5.3, -4.7, -4.1):
    A.s(y, y + 0.3, 0.8, 0.9, 5.72, 6.05, 'TG', 'head')                    # teeth
A.eyes_side(1.0, -4.0, 6.5, d=0.75, h=0.7, iris='IR')
for i, (y, z) in enumerate(((-2.4, 7.5), (-1.95, 7.2))):
    A.rb((0, y, z + 0.35), (0.3, 0.3, 1.1 - 0.2 * i), 'AC', 'head', rot=(-35, 0, 0))   # head quills
for sx, s in ((1, 'L'), (-1, 'R')):
    A.bone('arm.' + s, (1.2 * sx, -1.2, 3.9), (1.4 * sx, -2.2, 3.4))
    A.b(-2.1, -1.2, 1.2 * sx, 1.6 * sx, 3.35, 3.85, 'F3', 'arm.' + s)
    A.b(-2.4, -2.1, 1.25 * sx, 1.55 * sx, 3.3, 3.6, 'CL', 'arm.' + s)
globals().update(A.module())
