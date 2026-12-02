# Gem Tortoise: Traits: stepped dome shell set with five cut gems in different colours, stumpy legs, friendly head on a short neck.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('GemTortoise', move='crawl', rarity='Uncommon', title='Gem Tortoise')
A.tones('F', 'bfd98a').tones('S', '2f9488').pal(RB='ff4d6d', SP='4d8dff', TZ='ffc83a', EM='3ddc84', AM='b06cff', RB2='ffa3b4', SP2='a8c8ff', TZ2='ffe9a0', EM2='a6f2c6', AM2='ddbdff', IR='3a7a4a')
A.smooth('RB', 'SP', 'TZ', 'EM', 'AM', 'RB2', 'SP2', 'TZ2', 'EM2', 'AM2')
A.body(0.2, 1.6)
A.legs('leg.%', 1.6, -1.4, 1.3, w=1.0, d=1.0, key='F1', paw='F3', paw_h=0.35, toes=3)
A.legs('hind.%', 1.6, 1.7, 1.3, w=1.0, d=1.0, key='F1', paw='F3', paw_h=0.35, toes=3)
A.b(-1.85, 2.15, -1.8, 1.8, 0.7, 1.4, 'F4')                                  # plastron
A.b(-2.4, 2.6, -2.5, 2.5, 1.2, 1.65, 'S3')                                 # shell rim
A.b(-2.2, 2.4, -2.3, 2.3, 1.65, 2.7, 'S1')                                 # shell, three steps
A.b(-1.75, 1.95, -1.85, 1.85, 2.7, 3.4, 'S1')
A.b(-1.15, 1.35, -1.25, 1.25, 3.4, 3.9, 'S2')
for key, (x, y, z, r) in dict(AM=(0, 0.1, 3.9, 0.55), RB=(-1.55, 0.1, 3.4, 0.36), SP=(1.55, 0.1, 3.4, 0.36), TZ=(0, -1.45, 3.4, 0.36), EM=(0, 1.65, 3.4, 0.36)).items():
    A.b(y - r, y + r, x - r, x + r, z, z + r * 0.9, key)                   # gems: two-step cut
    A.b(y - r * 0.5, y + r * 0.5, x - r * 0.5, x + r * 0.5, z + r * 0.9, z + r * 1.5, key + '2')
A.bone('head', (0, -2.2, 1.9), (0, -2.2, 3.2))
A.b(-3.0, -2.0, -0.8, 0.8, 1.3, 2.4, 'F1', 'head')                         # neck
A.loaf(-4.6, -2.8, 1.25, 1.5, 3.5, 'F', bone='head', front=0, side=0)
A.b(-4.66, -4.6, -0.7, 0.7, 1.95, 2.05, 'MO', 'head')
A.eyes(-4.6, 0.3, 2.3, w=0.75, h=0.85, bw=0.15)
A.bone('tail1', (0, 2.4, 1.3), (0, 3.2, 1.0))
A.b(2.4, 3.1, -0.3, 0.3, 0.9, 1.5, 'F1', 'tail1')
globals().update(A.module())
