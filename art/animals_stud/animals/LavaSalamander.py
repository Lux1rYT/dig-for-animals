# Lava Salamander: Traits: magma-orange body, cooled black rock plates down the back with glowing seams between, wide smiling head.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('LavaSalamander', move='crawl', rarity='Common', title='Lava Salamander', scale=1.15)
A.tones('F', 'f0622a').tones('C', 'ffc44d').pal(RK='3a2e30', RK2='55454a', IR='ffd23a', MO='7a1e10', LG='ffd84a').smooth('LG')   # Common: bright but not Neon
A.body(0.2, 1.2)
A.loaf(-2.0, 2.4, 1.2, 0.5, 2.0, 'F', belly_key='C1', cap=0)
A.b(-1.7, 2.1, -0.45, 0.45, 2.0, 2.12, 'LG')                               # glowing seam under the plates
for i, y in enumerate((-1.8, -0.75, 0.3, 1.35)):
    A.b(y, y + 0.85, -0.9, 0.9, 2.0, 2.4, 'RK')                            # rock plates
    A.b(y + 0.15, y + 0.7, -0.6, 0.6, 2.4, 2.6, 'RK2')
A.bone('head', (0, -2.0, 1.3), (0, -2.0, 2.6))
A.loaf(-4.0, -2.0, 1.55, 0.5, 2.3, 'F', bone='head', front=0, back=0, side=0, belly_key='C1')
A.b(-4.06, -4.0, -1.0, 1.0, 0.95, 1.05, 'MO', 'head')                      # smile
A.s(-4.06, -4.0, 1.0, 1.15, 1.05, 1.2, 'MO', 'head')
A.eyes(-4.0, 0.55, 1.3, w=0.8, h=0.8, iris='IR', bw=0.15)
A.b(-3.3, -2.3, -0.7, 0.7, 2.3, 2.6, 'RK', 'head')                         # head plate
for nm, y in (('leg.%', -1.4), ('hind.%', 1.7)):                           # splayed legs
    A.bone_lr(nm, (1.2, y, 1.1), (2.6, y, 0.0))
    A.s(y - 0.35, y + 0.35, 1.2, 2.3, 0.75, 1.3, 'F1', nm)
    A.s(y - 0.75, y + 0.45, 1.9, 2.7, 0.0, 0.8, 'F3', nm)
    A.s(y - 0.98, y - 0.75, 2.0, 2.6, 0.0, 0.3, 'C1', nm)
A.chain('tail', [(0, 2.4, 1.2), (0, 3.9, 1.1), (0, 5.3, 0.95), (0, 6.6, 0.8)])
A.b(2.4, 3.9, -0.8, 0.8, 0.5, 1.75, 'F1', 'tail1')
A.b(3.9, 5.3, -0.55, 0.55, 0.5, 1.45, 'F1', 'tail2')
A.b(5.3, 6.6, -0.3, 0.3, 0.5, 1.1, 'C1', 'tail3')
A.b(2.6, 3.6, -0.55, 0.55, 1.75, 2.05, 'RK', 'tail1')
A.b(4.1, 5.0, -0.35, 0.35, 1.45, 1.7, 'RK', 'tail2')
globals().update(A.module())
