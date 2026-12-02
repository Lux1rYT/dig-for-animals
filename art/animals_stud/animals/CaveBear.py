# Cave Bear: the big one of the normal animals. Traits: bulky body with a shoulder hump, round ears, pale muzzle, chest crescent, claws.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CaveBear', move='trot', rarity='Epic', title='Cave Bear')
A.tones('F', '6f8cb4').tones('C', 'f3e8d2').pal(CL='f6efe0', IR='2f4a6a', MS='f3ead8', MO2='4f8a4a').glows(MC='5ff0d8')
A.body(0.0, 3.2)
A.legs('leg.%', 1.35, -1.9, 2.4, w=1.4, d=1.4, key='F1', paw='F3', paw_h=0.5, toes=3, claw='CL')
A.legs('hind.%', 1.35, 2.0, 2.4, w=1.4, d=1.4, key='F1', paw='F3', paw_h=0.5, toes=3, claw='CL')
A.loaf(-2.9, 2.9, 2.2, 1.9, 5.2, 'F')
A.b(-2.3, -0.3, -1.4, 1.4, 5.2, 5.7, 'F2')                                 # shoulder hump
A.b(0.3, 2.3, -1.3, 1.3, 5.2, 5.38, 'MO2')                                  # moss patch
for (x, y, h, r) in ((-0.6, -1.6, 1.0, 0.5), (0.7, -0.9, 0.7, 0.4), (0.2, 1.2, 0.8, 0.42), (-0.7, 1.7, 0.5, 0.32)):   # cave mushrooms
    z = 5.7 if y < -0.3 else 5.38
    A.b(y - 0.14, y + 0.14, x - 0.14, x + 0.14, z - 0.05, z + h, 'MS')
    A.b(y - r, y + r, x - r, x + r, z + h, z + h + 0.32, 'MC')
A.b(-3.27, -3.2, -1.2, 1.2, 3.25, 3.55, 'C1')                                # chest crescent
A.s(-3.27, -3.2, 1.2, 1.5, 3.55, 3.85, 'C1')
A.bone('head', (0, -2.8, 4.6), (0, -2.8, 6.2))
A.b(-3.4, -2.6, -1.5, 1.5, 3.9, 5.4, 'F1', 'head')                         # neck
A.loaf(-5.6, -3.0, 2.2, 3.9, 6.9, 'F', bone='head', front=0, side=0)
A.s(-5.4, -3.6, 2.2, 2.5, 4.2, 5.4, 'F3', 'head')                          # cheeks
A.b(-6.6, -5.6, -1.1, 1.1, 4.1, 5.3, 'C1', 'head')                         # muzzle
A.b(-6.6, -5.6, -0.75, 0.75, 5.3, 5.5, 'C1', 'head')
A.b(-6.8, -6.6, -0.5, 0.5, 4.85, 5.35, 'NS', 'head')
A.bone('jaw', (0, -5.6, 4.1), (0, -6.5, 4.0), 'head')
A.b(-6.5, -5.55, -0.9, 0.9, 3.8, 4.1, 'C3', 'jaw')
A.eyes(-5.6, 0.9, 5.4, w=0.75, h=0.8, bw=0.4, iris='IR')
A.ears_round(1.6, -4.2, -3.6, 6.55, w=1.2, h=1.0, key='F1', inner='C1')
A.bone('tail1', (0, 2.9, 4.0), (0, 3.9, 4.0))
A.b(3.15, 3.8, -0.6, 0.6, 3.5, 4.5, 'F1', 'tail1')
globals().update(A.module())
