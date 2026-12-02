# Prism Dragonfly (imaginary, Crystal Falls): Traits: four thin crystal slab wings with glowing tips, huge eyes, long banded tail, hovers.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('PrismDragonfly', move='flap', rarity='Uncommon', title='Prism Dragonfly')
A.tones('T', '2fb8a6').pal(X1='c9f6ff', X2='f1c8ff', EB='ff7ab0', K1='1f5f6a', XG='9ff3ff').smooth('XG')   # Uncommon: bright but not Neon
A.smooth('X1', 'X2')
A.body(0.0, 3.6)
A.b(-0.9, 0.9, -0.75, 0.75, 3.0, 4.3, 'T1')                                # thorax
A.b(-0.6, 0.6, -0.5, 0.5, 4.3, 4.55, 'T2')
A.bone('head', (0, -0.9, 3.7), (0, -0.9, 5.0))
A.b(-1.9, -0.8, -0.8, 0.8, 3.1, 4.35, 'T1', 'head')
A.s(-2.0, -1.0, 0.45, 1.2, 3.45, 4.5, 'EB', 'head')                        # big eyes
A.s(-2.06, -2.0, 0.6, 0.85, 4.0, 4.3, 'WH', 'head')
A.b(-1.96, -1.9, -0.3, 0.3, 3.3, 3.42, 'DK', 'head')
A.chain('tail', [(0, 0.9, 3.6), (0, 3.2, 3.6), (0, 6.3, 3.6)])
for i, (y0, y1, hw) in enumerate(((0.9, 2.0, 0.45), (2.0, 3.2, 0.4), (3.2, 4.4, 0.36), (4.4, 5.6, 0.3))):
    A.b(y0, y1, -hw, hw, 3.6 - hw, 3.6 + hw, 'T1' if i % 2 == 0 else 'K1', 'tail1' if i < 2 else 'tail2')
A.b(5.6, 6.3, -0.2, 0.2, 3.4, 3.8, 'XG', 'tail2')
A.bone_lr('wing.%', (0.6, -0.3, 4.2), (5.2, -1.1, 5.0))
A.limbs((0.5, -0.3, 4.15), (4.4, -0.95, 4.82), 1.35, 0.14, 'X1', 'wing.%')         # front pair
A.limbs((4.3, -0.93, 4.8), (5.4, -1.12, 5.0), 1.05, 0.16, 'XG', 'wing.%')
A.bone_lr('wingtip.%', (0.6, 0.45, 4.2), (4.8, 1.4, 4.6))
A.limbs((0.5, 0.45, 4.15), (4.0, 1.25, 4.5), 1.25, 0.14, 'X2', 'wingtip.%')        # rear pair
A.limbs((3.9, 1.22, 4.48), (4.9, 1.45, 4.6), 0.95, 0.16, 'XG', 'wingtip.%')
for y in (-0.5, 0.0, 0.5):
    A.s(y - 0.1, y + 0.1, 0.35, 0.55, 2.3, 3.05, 'K1')                     # legs
globals().update(A.module())
