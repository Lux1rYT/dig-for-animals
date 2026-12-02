# Meerkat: stands guard upright. Traits: tall slim body, dark eye patches, pale belly, long dark-tipped tail.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Meerkat', move='waddle', rarity='Common')
A.tones('F', 'd2ab7c').tones('C', 'f3dfc0').pal(DP='4a342a', IR='8a5a2a')
A.body(0.0, 2.6)
A.legs('leg.%', 0.7, 0.0, 1.5, w=0.8, d=1.0, key='F1', paw='DP', paw_h=0.3, toes=2, fwd=0.5)
A.loaf(-1.0, 1.0, 1.25, 1.3, 5.2, 'F', front=0, back=0)
A.b(-1.2, -1.0, -0.85, 0.85, 1.7, 4.8, 'C1')                               # pale belly
for z in (2.4, 3.2, 4.0):
    A.b(1.0, 1.07, -0.9, 0.9, z, z + 0.35, 'F4')                           # back bands
A.bone_lr('arm.%', (1.25, -0.5, 4.5), (1.25, -0.9, 2.9))
A.s(-1.0, -0.4, 1.25, 1.72, 2.9, 4.6, 'F3', 'arm.%')
A.s(-1.35, -0.4, 1.2, 1.77, 2.5, 2.95, 'DP', 'arm.%')
A.bone('head', (0, -0.2, 5.1), (0, -0.2, 6.5))
A.loaf(-1.9, 0.9, 1.5, 4.95, 7.3, 'F', bone='head', front=0, side=0)
A.b(-2.75, -1.9, -0.6, 0.6, 5.2, 6.05, 'C1', 'head')                       # snout
A.b(-2.95, -2.75, -0.3, 0.3, 5.6, 6.05, 'NS', 'head')
A.s(-1.96, -1.9, 0.3, 1.5, 5.95, 7.0, 'DP', 'head')                        # eye patches
A.eyes(-1.9, 0.45, 6.05, w=0.8, h=0.85, proud=0.14, blush=None, iris='IR')
A.s(-0.6, -0.1, 1.5, 1.75, 6.4, 7.0, 'DP', 'head')                         # ears
A.chain('tail', [(0, 1.0, 1.9), (0, 2.6, 1.05), (0, 4.5, 0.6)])
A.limb((0, 0.9, 1.95), (0, 2.6, 1.05), 0.6, 0.6, 'F1', 'tail1')
A.limb((0, 2.5, 1.1), (0, 4.0, 0.72), 0.5, 0.5, 'F1', 'tail2')
A.limb((0, 3.9, 0.75), (0, 4.6, 0.6), 0.52, 0.52, 'DP', 'tail2')
globals().update(A.module())
