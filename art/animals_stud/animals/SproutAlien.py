# Sprout Alien (imaginary, space): Traits: 1 three eyes in a row across a big round head, the middle one biggest; 2 one antenna on top ending in a little leaf sprout; 3 pear-shaped green body with a pale belly, tiny arms and feet, a small smile (Uncommon: a few pale spots).
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('SproutAlien', move='waddle', rarity='Uncommon', title='Sprout Alien')
A.tones('G', '7fd45a').tones('W', 'd9f5a8').pal(SP='3fae4a', IR='8a5cf0')   # Uncommon: no glow
A.smooth('SP')
A.body(0.0, 1.4)
A.legs('leg.%', 0.75, -0.1, 0.55, w=0.75, d=0.8, key='G1', paw='G3', paw_h=0.3, toes=0, fwd=0.45, grow=0.1)   # tiny feet
A.b(-1.25, 1.25, -1.55, 1.55, 0.45, 1.6, 'G1')                             # pear body: round bottom ...
A.s(-0.8, 0.8, 1.55, 1.8, 0.7, 1.4, 'G3')
A.b(-1.1, 1.1, -1.32, 1.32, 1.55, 2.15, 'G1')                              # ... narrowing up to the head
A.b(-0.95, 0.95, -1.05, 1.05, 2.1, 2.75, 'G1')
A.b(-1.42, -1.2, -1.05, 1.05, 0.6, 1.55, 'W1')                             # pale belly
A.b(-1.27, -1.05, -0.8, 0.8, 1.55, 2.1, 'W1')
A.b(-1.07, -0.85, -0.6, 0.6, 2.1, 2.6, 'W1')
A.bone_lr('arm.%', (1.1, -0.1, 2.3), (1.85, -0.1, 1.6))
A.rbs((1.5, -0.1, 1.95), (0.55, 0.55, 0.95), 'G1', 'arm.%', rot=(0, -38, 0))   # tiny arms, held out
A.rbs((1.882, -0.1, 1.461), (0.6, 0.6, 0.35), 'W1', 'arm.%', rot=(0, -38, 0))   # pale mitten hands
A.bone('head', (0, -0.1, 2.7), (0, -0.1, 4.2))
A.loaf(-1.65, 1.35, 2.0, 2.6, 4.95, 'G', bone='head', front=0, side=0.25, cap2=0.25)   # big round head
A.eyes(-1.65, 0.66, 3.45, w=0.68, h=0.78, bw=0.4)                         # three eyes: the outer pair ...
A._eye(lambda u0, u1, d0, d1, z0, z1, k: A.b(-1.65 - d1, -1.65 - d0, -0.5 + u0, -0.5 + u1, z0, z1, k, 'head'),
       1.0, 1.1, 3.3, 'cute', 'IR', True, None, 0.08)                      # ... and the biggest in the middle (the kit's eye)
A.b(-1.71, -1.65, -0.28, 0.28, 3.0, 3.1, 'DK', 'head'); A.s(-1.71, -1.65, 0.28, 0.4, 3.1, 3.22, 'DK', 'head')   # small smile
for (y0, y1, x0, x1, z0, z1, bn) in ((1.65, 1.71, 0.25, 0.9, 3.55, 4.1, 'head'), (1.65, 1.71, -1.05, -0.55, 3.3, 3.75, 'head'),
                                     (-0.55, 0.1, 2.25, 2.31, 3.6, 4.1, 'head'), (0.0, 0.5, -2.31, -2.25, 3.35, 3.8, 'head'),
                                     (1.25, 1.31, -0.75, 0.0, 0.85, 1.35, 'body'), (1.25, 1.31, 0.45, 0.95, 1.05, 1.45, 'body')):
    A.b(y0, y1, x0, x1, z0, z1, 'W1', bn)                                  # pale spots, uneven
A.bone('antenna.L', (0, -0.15, 5.15), (0.1, -0.75, 5.95), 'head')          # one antenna (the shared name; there is no right one), nodding forward
A.limb((0, -0.15, 5.1), (0.08, -0.7, 5.88), 0.4, 0.4, 'G3', 'antenna.L')
A.rb((0.42, -0.72, 6.06), (0.85, 0.5, 0.4), 'SP', 'antenna.L', rot=(0, -32, 0))   # leaf sprout: a big leaf and a small one
A.rb((-0.33, -0.72, 6.0), (0.65, 0.45, 0.4), 'SP', 'antenna.L', rot=(0, 32, 0))
globals().update(A.module())
