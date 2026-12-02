# Axolotl: Traits: wide smiling head, three feathery gill stalks each side, long tail with a fin ridge, tiny legs.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Axolotl', move='crawl', rarity='Uncommon')
A.tones('F', 'ffb3cf').tones('G', 'f0528c').pal(MO='b03a6a')
A.body(0.8, 1.2)
A.loaf(-1.0, 2.6, 1.15, 0.45, 2.0, 'F', front=0)
A.legs('leg.%', 1.1, -0.5, 0.8, w=0.5, d=0.55, key='F1', paw='F3', paw_h=0.25, toes=2, fwd=0.35)
A.legs('hind.%', 1.1, 1.9, 0.8, w=0.5, d=0.55, key='F1', paw='F3', paw_h=0.25, toes=2, fwd=0.35)
A.b(0.6, 2.6, -0.12, 0.12, 1.95, 2.45, 'G1')                               # fin ridge
A.chain('tail', [(0, 2.6, 1.2), (0, 4.2, 1.2), (0, 5.8, 1.1)])
A.b(2.6, 4.3, -0.45, 0.45, 0.5, 1.9, 'F1', 'tail1')
A.b(4.3, 5.9, -0.3, 0.3, 0.55, 1.7, 'F1', 'tail2')
A.b(2.6, 4.3, -0.12, 0.12, 1.9, 2.45, 'G1', 'tail1')
A.b(4.3, 5.7, -0.1, 0.1, 1.7, 2.2, 'G1', 'tail2')
A.bone('head', (0, -1.0, 1.2), (0, -1.0, 2.5))
A.loaf(-3.3, -1.0, 1.9, 0.4, 2.35, 'F', bone='head', front=0, back=0, side=0)
A.b(-3.36, -3.3, -1.15, 1.15, 0.95, 1.05, 'MO', 'head')                    # smile
A.s(-3.36, -3.3, 1.15, 1.3, 1.05, 1.2, 'MO', 'head')
A.eyes(-3.3, 0.95, 1.35, w=0.5, h=0.55, style='dot', bw=0.3)
A.bone_lr('gill.%', (1.9, -1.8, 1.5), (3.2, -1.4, 2.4), 'head')
for dx, dy, dz in ((1.1, 0.5, 1.5), (1.6, 0.6, 0.5), (1.3, 0.7, -0.45)):   # gill stalks, dark tips
    A.limbs((1.8, -1.8, 1.4), (1.8 + dx, -1.8 + dy, 1.4 + dz), 0.42, 0.42, 'G1', 'gill.%')
    A.limbs((1.8 + dx * 0.72, -1.8 + dy * 0.72, 1.4 + dz * 0.72), (1.8 + dx * 1.12, -1.8 + dy * 1.12, 1.4 + dz * 1.12), 0.47, 0.47, 'G3', 'gill.%')
globals().update(A.module())
