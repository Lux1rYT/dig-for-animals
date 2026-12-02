# Shiba: Traits: tan dog with cream cheeks, chest and paws, a tail curled over its back, cream brow dots, a smile with its tongue out.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Shiba', move='trot', rarity='Uncommon')
A.tones('F', 'eaa24e').tones('C', 'fff3e0').pal(IR='4a2e1a', TN='ff8fa8')
A.body(0.0, 2.4)
A.legs('leg.%', 0.9, -1.3, 1.9, w=0.9, d=0.9, key='F1', paw='C1')
A.legs('hind.%', 0.9, 1.4, 1.9, w=0.9, d=0.9, key='F1', paw='C1')
A.loaf(-1.9, 1.9, 1.45, 1.5, 3.6, 'F', front=0, belly_key='C1')
A.s(0.8, 2.0, 1.45, 1.8, 1.85, 3.1, 'F3', 'hind.%')
A.b(-2.2, -1.9, -1.05, 1.05, 1.85, 3.3, 'C1')                              # chest
A.bone('head', (0, -1.8, 3.5), (0, -1.8, 5.0))
A.b(-2.45, -1.6, -1.1, 1.1, 2.9, 4.1, 'F1', 'head')                        # neck
A.loaf(-4.5, -1.8, 1.95, 3.2, 5.8, 'F', bone='head', front=0, side=0, belly_key='C1')
A.s(-4.3, -2.6, 1.95, 2.3, 3.4, 4.6, 'C1', 'head')                         # cream cheeks
A.b(-5.2, -4.5, -0.9, 0.9, 3.5, 4.4, 'C1', 'head')                         # muzzle
A.b(-5.35, -5.2, -0.3, 0.3, 4.05, 4.4, 'NS', 'head')
A.b(-5.26, -5.2, -0.5, 0.5, 3.78, 3.88, 'DK', 'head')                      # smile
A.b(-5.32, -5.2, -0.2, 0.2, 3.42, 3.78, 'TN', 'head')                      # tongue
A.s(-4.58, -4.5, 0.7, 1.15, 5.38, 5.62, 'C1', 'head')                      # brow dots
A.eyes(-4.5, 0.5, 4.45, w=0.85, h=0.85, iris='IR')
A.ears_tri(0.75, 1.95, -3.5, -2.9, 5.5, 1.5, key='F1', inner='C1')
A.chain('tail', [(0, 1.9, 3.2), (0, 2.3, 4.3), (0, 1.3, 4.7)])
A.b(1.85, 2.6, -0.5, 0.5, 2.9, 4.3, 'F1', 'tail1')                         # tail curled over the back
A.b(1.2, 2.6, -0.55, 0.55, 4.3, 5.1, 'F1', 'tail2')
A.b(0.9, 1.6, -0.5, 0.5, 3.72, 4.35, 'C1', 'tail2')
globals().update(A.module())
