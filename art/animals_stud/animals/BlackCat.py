# Black Cat: Traits: big yellow eyes with slit pupils, pink nose and ears, white whiskers, a red collar with a gold bell, tail held up with a hooked tip.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('BlackCat', move='trot', rarity='Uncommon', title='Black Cat')
A.tones('K', '34313c').pal(PK='ff9ab8', NS='ff9ab8', GD='ffcf3a', RD='e8423a', IR='ffd23a')
A.smooth('GD')
A.body(0.0, 2.2)
A.legs('leg.%', 0.8, -1.1, 1.7, w=0.8, d=0.8, key='K1', paw='K2', paw_h=0.4, toes=2)
A.legs('hind.%', 0.8, 1.2, 1.7, w=0.8, d=0.8, key='K1', paw='K2', paw_h=0.4, toes=2)
A.loaf(-1.6, 1.7, 1.3, 1.3, 3.3, 'K')
A.bone('head', (0, -1.5, 3.1), (0, -1.5, 4.6))
A.b(-2.15, -1.4, -1.0, 1.0, 2.6, 3.7, 'K1', 'head')                        # neck
A.b(-2.25, -1.3, -1.12, 1.12, 2.75, 3.05, 'RD', 'head')                    # collar
A.b(-2.5, -2.25, -0.25, 0.25, 2.5, 2.98, 'GD', 'head')                     # bell
A.loaf(-4.0, -1.5, 1.9, 2.9, 5.4, 'K', bone='head', front=0, side=0)
A.s(-3.8, -2.3, 1.9, 2.15, 3.1, 4.1, 'K3', 'head')                         # cheeks
A.b(-4.25, -4.0, -0.55, 0.55, 3.15, 3.75, 'K2', 'head')                    # muzzle
A.b(-4.37, -4.25, -0.2, 0.2, 3.5, 3.75, 'NS', 'head')
for sx in (1, -1):                                                         # cat eyes: yellow, slit pupil, one shine
    A.b(-4.08, -4.0, 0.4 * sx, 1.45 * sx, 3.85, 4.9, 'IR', 'head')
    A.b(-4.12, -4.08, 0.8 * sx, 1.05 * sx, 3.95, 4.8, 'EY', 'head')
    A.b(-4.15, -4.08, 1.08 * sx, 1.3 * sx, 4.5, 4.75, 'WH', 'head')
    A.b(-4.06, -4.0, 1.25 * sx, 2.1 * sx, 3.52, 3.58, 'WH', 'head')        # whiskers
    A.b(-4.06, -4.0, 1.25 * sx, 2.0 * sx, 3.3, 3.36, 'WH', 'head')
A.ears_tri(0.55, 1.9, -3.1, -2.5, 5.1, 1.6, key='K1', inner='PK')
A.chain('tail', [(0, 1.7, 2.6), (0, 2.0, 4.6), (0, 1.6, 6.0)])
A.b(1.7, 2.3, -0.3, 0.3, 2.5, 4.6, 'K1', 'tail1')                          # tail up, hooked tip
A.b(1.7, 2.3, -0.3, 0.3, 4.6, 5.9, 'K1', 'tail2')
A.b(1.1, 2.3, -0.3, 0.3, 5.9, 6.4, 'K2', 'tail2')
globals().update(A.module())
