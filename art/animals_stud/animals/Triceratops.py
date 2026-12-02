# Triceratops: Traits: big frill with orange studs along its rim, two long brow horns and a nose horn, parrot beak, stocky body.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Triceratops', move='trot', rarity='Rare')
A.tones('F', 'c08a56').tones('C', 'f1dfb8').pal(AC='f2643a', HN='f4eedc', HT='c9b89a', BK='e9c46a', CL='f4eedc', IR='5a3a22')
A.body(0.3, 2.8)
A.legs('leg.%', 1.2, -1.5, 2.0, w=1.2, d=1.2, key='F1', paw='F3', paw_h=0.4, toes=3, claw='CL')
A.legs('hind.%', 1.2, 2.0, 2.0, w=1.2, d=1.2, key='F1', paw='F3', paw_h=0.4, toes=3, claw='CL')
A.loaf(-2.2, 2.6, 1.8, 1.5, 4.3, 'F', belly_key='C1')
A.chain('tail', [(0, 2.6, 3.0), (0, 4.0, 2.5), (0, 5.2, 2.0)])
A.b(2.6, 4.0, -0.9, 0.9, 2.1, 3.5, 'F1', 'tail1')
A.b(4.0, 5.2, -0.5, 0.5, 1.9, 2.8, 'F3', 'tail2')
A.bone('head', (0, -2.2, 3.2), (0, -2.2, 4.6))
A.b(-2.8, -2.25, -2.6, 2.6, 2.7, 5.6, 'F3', 'head')                        # frill
A.b(-2.8, -2.25, -2.0, 2.0, 5.6, 6.1, 'F3', 'head')
A.s(-2.86, -2.8, 0.5, 1.9, 3.7, 5.1, 'F2', 'head')                         # frill panels
for x in (-1.6, -0.8, 0.0, 0.8, 1.6):
    A.b(-2.7, -2.35, x - 0.22, x + 0.22, 6.1, 6.45, 'AC', 'head')          # rim studs
for z in (3.3, 4.3, 5.3):
    A.s(-2.7, -2.35, 2.6, 2.95, z - 0.22, z + 0.22, 'AC', 'head')
A.b(-4.7, -2.7, -1.3, 1.3, 2.0, 3.9, 'F1', 'head')                         # skull
A.b(-5.7, -4.7, -0.9, 0.9, 2.0, 3.3, 'F1', 'head')                         # snout
A.b(-6.1, -5.7, -0.55, 0.55, 2.0, 2.85, 'BK', 'head')                      # beak
A.spikes((0.8, -4.2, 3.8), (0.3, -1.0, 0.75), 2.3, 0.5, 'HN', 'HT', 'head')   # brow horns
A.spike((0, -5.4, 3.2), (0, -0.45, 1.0), 1.0, 0.45, 'HN', 'HT', 'head')    # nose horn
A.eyes_side(1.3, -4.5, 2.75, d=0.7, h=0.7, iris='IR')
globals().update(A.module())
