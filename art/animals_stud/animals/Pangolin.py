# Pangolin: Traits: rows of overlapping scales like roof tiles in two strong tones (amber and dark brown) from neck to tail tip, cream face with clear eyes, dark claws.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Pangolin', move='trot', rarity='Rare', scale=1.25)
A.tones('S', 'e6a43c').tones('F', 'f6e0bc').pal(SD='8f5722', CL='4a3a30')
A.body(0.0, 1.9)
A.legs('leg.%', 0.95, -1.3, 1.3, w=0.9, d=0.9, key='F3', paw='F3', paw_h=0.3, toes=3, claw='CL')
A.legs('hind.%', 0.95, 1.3, 1.3, w=0.9, d=0.9, key='F3', paw='F3', paw_h=0.3, toes=3, claw='CL')
A.b(-1.9, 1.9, -1.3, 1.3, 0.9, 2.4, 'F1')                                  # soft body under the scales
for i, (y, z) in enumerate([(-1.7, 3.2), (-0.9, 3.6), (-0.1, 3.8), (0.7, 3.7), (1.5, 3.4)]):   # scale rows
    A.rb((0, y, z - 0.8), (3.5 if i % 2 else 3.3, 1.2, 1.6), 'S1' if i % 2 else 'SD', rot=(-14, 0, 0))
A.chain('tail', [(0, 1.9, 2.5), (0, 3.4, 2.1), (0, 4.9, 1.6), (0, 6.6, 1.1)])
for i, (y, z, wd) in enumerate([(2.4, 3.15, 2.9), (3.2, 2.85, 2.5), (4.0, 2.5, 2.1), (4.8, 2.15, 1.7), (5.6, 1.8, 1.3), (6.3, 1.5, 0.9)]):
    A.rb((0, y, z - 0.6), (wd, 1.15, 1.2), 'S1' if i % 2 == 0 else 'SD', 'tail%d' % min(3, 1 + i // 2), rot=(-24, 0, 0))
A.bone('head', (0, -1.9, 2.0), (0, -1.9, 3.4))
A.b(-3.7, -1.8, -1.25, 1.25, 0.9, 3.0, 'F1', 'head')                       # bigger head
A.b(-3.55, -1.9, -1.05, 1.05, 3.0, 3.4, 'S1', 'head')                      # head scales
A.b(-2.7, -1.85, -1.33, 1.33, 2.3, 3.05, 'SD', 'head')
A.b(-4.5, -3.7, -0.6, 0.6, 1.0, 1.9, 'F1', 'head')                         # snout
A.b(-4.95, -4.5, -0.36, 0.36, 1.1, 1.7, 'F3', 'head')
A.b(-5.1, -4.95, -0.24, 0.24, 1.25, 1.65, 'NS', 'head')
A.eyes(-3.7, 0.3, 1.95, w=0.8, h=0.85, iris=None, bw=0.12)
globals().update(A.module())
