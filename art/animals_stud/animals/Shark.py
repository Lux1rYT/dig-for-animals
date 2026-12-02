# Shark: Traits: blue back and white belly, a tall stepped dorsal fin, a two-lobed tail fin, a wide toothy grin, gill lines.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Shark', move='swim', rarity='Rare')
A.tones('F', '4f8fc8').tones('W', 'f4f8ff').pal(MO='c8324a', TG='ffffff', IR='20304a')
A.body(0.0, 3.0)
A.loaf(-2.6, 2.4, 1.4, 1.6, 4.4, 'F', belly_key='W1', back=0, front=0)
A.b(-3.8, -2.6, -1.2, 1.2, 2.3, 4.1, 'F1')                                 # snout
A.b(-4.5, -3.8, -0.8, 0.8, 2.9, 3.9, 'F1')
A.bone('jaw', (0, -2.6, 2.3), (0, -3.7, 2.0))
A.b(-3.7, -2.5, -1.1, 1.1, 1.75, 2.15, 'W1', 'jaw')                        # white lower jaw
A.b(-3.78, -2.7, -1.05, 1.05, 2.12, 2.32, 'MO')                            # mouth
for x in (-0.8, -0.4, 0.0, 0.4, 0.8):
    A.b(-3.86, -3.74, x - 0.15, x + 0.15, 1.98, 2.3, 'TG')                 # teeth
A.eyes_side(1.2, -3.6, 3.15, d=0.7, h=0.7, bone='body')
for y in (-2.2, -1.9, -1.6):
    A.s(y, y + 0.1, 1.7, 1.76, 2.7, 3.6, 'F4')                             # gill lines
A.b(-0.6, 0.9, -0.15, 0.15, 4.35, 5.4, 'F3')                               # dorsal fin
A.b(-0.2, 0.9, -0.14, 0.14, 5.4, 6.0, 'F3')
A.b(0.25, 0.9, -0.13, 0.13, 6.0, 6.4, 'F3')
A.bone_lr('fin.%', (1.4, -0.8, 2.1), (2.9, -0.4, 1.9))
A.s(-1.4, -0.2, 1.4, 2.6, 1.9, 2.2, 'F3', 'fin.%')
A.s(-1.0, -0.2, 2.6, 3.2, 1.93, 2.17, 'F3', 'fin.%')
A.chain('tail', [(0, 2.4, 3.0), (0, 3.6, 3.0), (0, 5.2, 3.2)])
A.b(2.4, 3.6, -0.8, 0.8, 2.3, 3.8, 'F1', 'tail1')
A.b(3.6, 4.4, -0.15, 0.15, 1.6, 4.6, 'F3', 'tail2')                        # tail fin
A.b(4.4, 5.2, -0.14, 0.14, 3.8, 5.4, 'F3', 'tail2')
A.b(4.4, 5.0, -0.14, 0.14, 1.2, 2.2, 'F3', 'tail2')
globals().update(A.module())
