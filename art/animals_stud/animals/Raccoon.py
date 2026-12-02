# Raccoon: Traits: black mask with white brows, ringed tail, round ears, white muzzle, dark paws.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Raccoon', move='trot', rarity='Uncommon')
A.tones('F', '8d8f9c').tones('W', 'f4f1ea').pal(K1='33313a', K2='4a4852', IR='d79a3a')
A.body(0.0, 2.4)
A.legs('leg.%', 0.9, -1.3, 1.8, w=0.9, d=0.9, key='K1', paw='K2')
A.legs('hind.%', 0.9, 1.4, 1.8, w=0.9, d=0.9, key='K1', paw='K2')
A.loaf(-1.9, 2.0, 1.5, 1.4, 3.6, 'F', belly_key='W1', cap2=0.25)
A.bone('head', (0, -1.8, 3.4), (0, -1.8, 5.0))
A.b(-2.4, -1.6, -1.1, 1.1, 2.8, 4.0, 'F1', 'head')                         # neck
A.loaf(-4.5, -1.9, 1.9, 3.0, 5.5, 'F', bone='head', front=0, side=0, belly_key='W1')
A.s(-4.3, -2.6, 1.9, 2.25, 3.2, 4.3, 'W1', 'head')                         # cheek ruff
A.b(-5.2, -4.5, -0.8, 0.8, 3.3, 4.15, 'W1', 'head')                        # muzzle
A.b(-5.35, -5.2, -0.3, 0.3, 3.8, 4.15, 'NS', 'head')
A.s(-4.58, -4.5, 0.3, 1.9, 4.2, 5.05, 'K1', 'head')                        # mask
A.s(-4.58, -4.5, 0.3, 1.9, 5.05, 5.3, 'W1', 'head')                        # white brows
A.eyes(-4.5, 0.6, 4.28, w=0.8, h=0.7, proud=0.16, iris='IR', blush=None)
A.ears_round(1.3, -3.3, -2.8, 5.25, w=1.0, h=0.9, key='F1', inner='K1')
A.chain('tail', [(0, 2.0, 2.9), (0, 3.4, 3.4), (0, 4.8, 4.4), (0, 5.8, 5.6)])
A.b(1.9, 2.9, -0.7, 0.7, 2.4, 3.6, 'F1', 'tail1')                          # ringed tail
A.b(2.9, 3.5, -0.85, 0.85, 2.6, 4.0, 'K1', 'tail1')
A.b(3.5, 4.3, -0.95, 0.95, 2.95, 4.5, 'F1', 'tail2')
A.b(4.3, 4.9, -0.98, 0.98, 3.4, 5.0, 'K1', 'tail2')
A.b(4.9, 5.6, -0.85, 0.85, 3.9, 5.4, 'F1', 'tail3')
A.b(5.6, 6.1, -0.6, 0.6, 4.4, 5.6, 'K1', 'tail3')
globals().update(A.module())
