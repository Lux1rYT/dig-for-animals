# Comet Kitten (imaginary, Star Side): Traits: white kitten whose tail is a comet (white to blue to a glowing tip, with star sparkles), a star on its forehead, big blue eyes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CometKitten', move='trot', rarity='Epic', title='Comet Kitten')
A.tones('W', 'fbfbff').tones('B', '9fd0ff').pal(IR='3f8cff', NS='ff9ab8').glows(ST='ffe45a', CG='bff0ff')
A.body(0.0, 2.2)
A.legs('leg.%', 0.8, -1.1, 1.6, w=0.8, d=0.8, key='W1', paw='B1', paw_h=0.4, toes=2)
A.legs('hind.%', 0.8, 1.2, 1.6, w=0.8, d=0.8, key='W1', paw='B1', paw_h=0.4, toes=2)
A.loaf(-1.6, 1.7, 1.3, 1.3, 3.2, 'W')
A.bone('head', (0, -1.5, 3.0), (0, -1.5, 4.5))
A.b(-2.1, -1.4, -1.0, 1.0, 2.5, 3.6, 'W1', 'head')                         # neck
A.loaf(-4.0, -1.5, 1.85, 2.8, 5.3, 'W', bone='head', front=0, side=0)
A.s(-3.8, -2.3, 1.85, 2.1, 3.0, 4.0, 'W3', 'head')                         # cheeks
A.b(-4.3, -4.0, -0.6, 0.6, 3.05, 3.7, 'W2', 'head')                        # muzzle
A.b(-4.42, -4.3, -0.2, 0.2, 3.45, 3.7, 'NS', 'head')
A.eyes(-4.0, 0.4, 3.75, w=0.95, h=1.05, iris='IR', bw=0.4)
A.b(-4.07, -4.0, -0.42, 0.42, 4.85, 5.0, 'ST', 'head')                     # forehead star
A.b(-4.07, -4.0, -0.14, 0.14, 4.6, 5.25, 'ST', 'head')
A.ears_tri(0.55, 1.85, -3.1, -2.5, 5.0, 1.6, key='W1', inner='B1')
A.chain('tail', [(0, 1.7, 2.6), (0, 3.0, 3.4), (0, 4.4, 4.6), (0, 5.4, 6.2), (0, 5.8, 7.8)])
A.limb((0, 1.5, 2.5), (0, 3.1, 3.5), 0.9, 0.9, 'W1', 'tail1')              # comet tail
A.limb((0, 2.9, 3.4), (0, 4.5, 4.7), 1.15, 1.15, 'B2', 'tail2')
A.limb((0, 4.3, 4.5), (0, 5.45, 6.3), 0.95, 0.95, 'B1', 'tail3')
A.limb((0, 5.35, 6.1), (0, 5.85, 7.9), 0.6, 0.6, 'CG', 'tail4')
for (x, y, z, r, bn) in ((0.85, 3.9, 4.2, 0.22, 'tail2'), (-0.75, 4.9, 5.5, 0.18, 'tail3'), (0.6, 5.6, 6.9, 0.16, 'tail4')):
    A.b(y - r, y + r, x - r * 2.2, x + r * 2.2, z - r, z + r, 'ST', bn)    # star sparkles
    A.b(y - r, y + r, x - r, x + r, z - r * 2.2, z + r * 2.2, 'ST', bn)
globals().update(A.module())
