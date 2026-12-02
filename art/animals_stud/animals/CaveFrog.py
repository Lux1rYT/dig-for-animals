# Cave Frog: Traits: squat wide body, eye bumps on top, very wide mouth, folded back legs with long orange-toed feet, dark spots.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('CaveFrog', move='hop', rarity='Common', title='Cave Frog')
A.tones('F', '6cc47a').tones('C', 'eaf5c8').pal(SP='3f9a5a', IR='f2c230', OR='f29a3a')
A.body(0.2, 1.4)
A.loaf(-1.7, 1.8, 2.0, 0.35, 2.6, 'F', front=0, belly_key='C1')
A.b(-1.95, -1.7, -1.6, 1.6, 0.6, 1.55, 'C1')                               # pale chin
A.b(-1.95, -1.7, -1.6, 1.6, 1.65, 2.3, 'F1')                               # upper lip
A.b(-1.9, -1.7, -1.7, 1.7, 1.55, 1.65, 'MO')                               # wide mouth
A.bone('head', (0, -0.9, 2.3), (0, -0.9, 3.6))
A.s(-1.6, -0.5, 0.65, 1.85, 2.45, 3.55, 'F1', 'head')                      # eye bumps
A.s(-1.45, -0.65, 0.8, 1.7, 3.55, 3.75, 'F2', 'head')
A.eyes(-1.6, 0.85, 2.68, w=0.85, h=0.8, blush=None, iris='IR')
A.bone_lr('hind.%', (2.0, 1.0, 1.2), (2.4, -0.4, 0.0))
A.s(0.1, 1.9, 2.0, 2.75, 0.3, 1.75, 'F1', 'hind.%')                        # folded thigh
A.s(0.3, 1.7, 2.0, 2.65, 1.75, 2.06, 'F2', 'hind.%')
A.s(-1.1, 1.2, 2.1, 2.95, 0.0, 0.35, 'F3', 'hind.%')                       # long foot
A.s(-1.4, -1.1, 2.15, 2.9, 0.0, 0.3, 'OR', 'hind.%')
A.legs('leg.%', 1.35, -1.45, 0.9, w=0.65, d=0.65, key='F1', paw='OR', paw_h=0.3, toes=3, fwd=0.45)
for x, y in ((-0.9, 0.2), (0.7, 0.9), (-0.2, 1.25), (0.9, -0.3), (-0.5, -0.7)):
    A.b(y - 0.3, y + 0.3, x - 0.3, x + 0.3, 2.6, 2.66, 'SP')              # back spots
globals().update(A.module())
