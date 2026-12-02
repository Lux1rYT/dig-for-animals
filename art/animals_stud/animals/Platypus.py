# Platypus: Traits: bright orange bill and webbed feet, flat ridged paddle tail, big head with clear eyes, cream belly.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Platypus', move='crawl', rarity='Rare', scale=1.25)
A.tones('F', 'a86c3e').tones('B', 'ff9d2e').tones('T', '74462a').tones('C', 'f4dcb6')
A.body(0.2, 1.5)
A.loaf(-2.0, 2.0, 1.6, 0.4, 2.6, 'F', cap2=0.25, belly_key='C1')
A.legs('leg.%', 1.25, -1.15, 0.8, w=0.7, d=0.7, key='F1', paw='B1', paw_h=0.25, toes=3, grow=0.3, fwd=0.45)
A.legs('hind.%', 1.25, 1.4, 0.8, w=0.7, d=0.7, key='F1', paw='B1', paw_h=0.25, toes=3, grow=0.3, fwd=0.45)
A.bone('head', (0, -1.9, 1.6), (0, -1.9, 3.0))
A.loaf(-3.8, -1.9, 1.55, 0.5, 2.9, 'F', bone='head', front=0, back=0, side=0, belly_key='C1')
A.b(-5.4, -3.8, -1.2, 1.2, 0.95, 1.5, 'B1', 'head')                        # bright bill
A.b(-4.4, -3.8, -0.9, 0.9, 1.5, 1.75, 'B2', 'head')
A.s(-5.25, -5.05, 0.3, 0.5, 1.5, 1.55, 'DK', 'head')
A.bone('jaw', (0, -3.8, 0.95), (0, -5.2, 0.85), 'head')
A.b(-5.2, -3.75, -1.05, 1.05, 0.7, 0.95, 'B3', 'jaw')
A.eyes(-3.8, 0.45, 1.85, w=0.75, h=0.8, iris=None, bw=0.25)
A.chain('tail', [(0, 2.0, 1.1), (0, 3.6, 0.95), (0, 5.3, 0.9)])
A.b(2.0, 3.7, -1.25, 1.25, 0.6, 1.3, 'T1', 'tail1')                        # paddle
A.b(3.7, 5.0, -1.35, 1.35, 0.6, 1.25, 'T1', 'tail2')
A.b(5.0, 5.5, -0.95, 0.95, 0.65, 1.2, 'T1', 'tail2')
for y in (2.6, 3.3, 4.0, 4.7):
    A.b(y, y + 0.14, -1.05, 1.05, 1.25, 1.37, 'T2', 'tail1' if y < 3.7 else 'tail2')
globals().update(A.module())
