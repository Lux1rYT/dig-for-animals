# Quartz Lizard: Traits: periwinkle gecko with clusters of pale quartz crystals along its back, splayed legs, long tapering tail.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('QuartzLizard', move='crawl', rarity='Common', title='Quartz Lizard')
A.tones('F', 'a9a4e6').tones('C', 'efeaff').pal(Q1='eafcff', Q2='9fe8ff', IR='5a4fd0', MO='5a4a9a')
A.body(0.2, 1.2)
A.loaf(-2.0, 2.2, 1.2, 0.5, 2.0, 'F', belly_key='C1')
A.bone('head', (0, -2.0, 1.3), (0, -2.0, 2.6))
A.loaf(-4.2, -2.0, 1.75, 0.5, 2.9, 'F', bone='head', front=0, back=0, side=0, belly_key='C1')
A.b(-4.6, -4.2, -1.1, 1.1, 0.7, 1.6, 'F2', 'head')                         # snout
A.b(-4.66, -4.6, -0.8, 0.8, 1.0, 1.1, 'MO', 'head')
A.eyes(-4.2, 0.4, 1.7, w=0.9, h=0.95, bw=0.3)
A.rb((0, -3.0, 3.3), (0.5, 0.5, 1.1), 'Q1', 'head', rot=(-10, 0, 0))       # a crystal on the brow
A.rb((0, -2.92, 3.95), (0.3, 0.3, 0.4), 'Q2', 'head', rot=(-10, 0, 0))
for nm, y in (('leg.%', -1.4), ('hind.%', 1.6)):                           # splayed legs
    A.bone_lr(nm, (1.2, y, 1.1), (2.6, y, 0.0))
    A.s(y - 0.35, y + 0.35, 1.2, 2.35, 0.75, 1.3, 'F1', nm)
    A.s(y - 0.75, y + 0.45, 1.95, 2.75, 0.0, 0.8, 'F3', nm)
    for d in (-0.5, 0.0):
        A.s(y - 0.95 + d * 0, y - 0.75, 2.05 + (d + 0.5) * 0.6, 2.3 + (d + 0.5) * 0.6, 0.0, 0.3, 'C1', nm)
A.chain('tail', [(0, 2.2, 1.2), (0, 3.8, 1.1), (0, 5.2, 0.95), (0, 6.5, 0.8)])
A.b(2.2, 3.8, -0.8, 0.8, 0.5, 1.75, 'F1', 'tail1')
A.b(3.8, 5.2, -0.55, 0.55, 0.5, 1.45, 'F1', 'tail2')
A.b(5.2, 6.5, -0.3, 0.3, 0.5, 1.1, 'F3', 'tail3')
for (x, y, h, r) in ((-0.3, -1.2, 1.9, 10), (0.45, -0.5, 1.3, -14), (0.0, 0.5, 2.4, -6), (-0.5, 1.3, 1.5, 16), (0.3, 1.9, 1.0, -12)):
    A.rb((x, y, 1.9 + h / 2), (0.7, 0.7, h), 'Q1', rot=(-8, r, 0))        # quartz crystals
    A.rb((x + r * 0.006 * h, y + 0.07 * h, 1.9 + h * 1.05), (0.42, 0.42, h * 0.3), 'Q2', rot=(-8, r, 0))
A.b(2.6, 3.3, -0.2, 0.2, 1.7, 2.3, 'Q1', 'tail1')
globals().update(A.module())
