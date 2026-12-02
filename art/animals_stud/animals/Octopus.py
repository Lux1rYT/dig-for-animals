# Octopus: Traits: big stepped dome head with a small round mouth, eight tentacles that spread on the ground and curl up at their pale tips.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

import math
A = Animal('Octopus', move='float', rarity='Rare')
A.tones('F', 'b06cf0').tones('C', 'f6dcff').pal(IR='3a1f5a')
A.body(0.0, 2.6)
A.b(-1.8, 1.8, -1.8, 1.8, 1.5, 4.6, 'F1')                                  # head dome
A.b(-1.4, 1.4, -1.4, 1.4, 4.6, 5.4, 'F2')
A.b(-0.8, 0.8, -0.8, 0.8, 5.4, 5.8, 'F2')
A.s(-1.3, 1.3, 1.8, 2.1, 2.2, 4.0, 'F3')
A.b(1.8, 2.1, -1.3, 1.3, 2.2, 4.0, 'F3')
A.b(-1.5, 1.5, -1.5, 1.5, 1.1, 1.5, 'F4')
A.eyes(-1.8, 0.35, 2.95, w=0.95, h=1.05, bone='body', bw=0.4)
A.b(-1.86, -1.8, -0.22, 0.22, 2.35, 2.7, 'MO')
for i in range(8):                                                         # tentacles
    a = math.radians(22.5 + 45 * i); dx, dy = math.sin(a), -math.cos(a); t = 'tent%d' % (i + 1)
    A.bone(t, (1.4 * dx, 1.4 * dy, 1.3), (3.8 * dx, 3.8 * dy, 0.4))
    A.limb((1.3 * dx, 1.3 * dy, 1.45), (2.7 * dx, 2.7 * dy, 0.5), 0.8, 0.8, 'F1', t)
    A.limb((2.6 * dx, 2.6 * dy, 0.5), (3.8 * dx, 3.8 * dy, 0.42), 0.62, 0.62, 'F3', t)
    A.limb((3.7 * dx, 3.7 * dy, 0.42), (4.0 * dx, 4.0 * dy, 1.35), 0.5, 0.5, 'C1', t)
globals().update(A.module())
