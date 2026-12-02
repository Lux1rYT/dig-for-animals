# Bunny: sits upright. Traits: long ears with pink insides, big head, pom tail, big back feet.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Bunny', move='hop', rarity='Common')
A.tones('F', 'f7e4cf').tones('W', 'fffaf2').pal(PK='ffb3c4', NS='ff8fa8', IR='7a4a2a')
A.body(0.2, 1.6)
A.loaf(-1.5, 1.75, 1.6, 0.45, 3.2, 'F', front=0)
A.b(-1.8, -1.5, -1.1, 1.1, 0.9, 2.7, 'W1')                                 # bib
A.b(-2.0, -1.8, -0.7, 0.7, 1.2, 2.4, 'W1')
A.legs('leg.%', 0.7, -1.5, 0.9, w=0.7, d=0.8, key='F1', paw='W1', paw_h=0.35, toes=2)
A.bone_lr('hind.%', (1.5, 0.9, 1.3), (1.5, 0.9, 0.0))
A.s(0.0, 1.9, 1.6, 2.1, 0.5, 2.3, 'F1', 'hind.%')                          # haunch
A.s(0.2, 1.7, 1.6, 2.0, 2.3, 2.5, 'F2', 'hind.%')
A.s(-1.2, 1.6, 1.15, 2.05, 0.0, 0.5, 'F2', 'hind.%')                       # long back foot
A.s(-1.5, -1.2, 1.2, 2.0, 0.0, 0.4, 'W1', 'hind.%')
A.bone('tail1', (0, 1.9, 1.7), (0, 2.9, 1.7))
A.b(1.9, 2.7, -0.75, 0.75, 0.95, 2.4, 'W1', 'tail1')                        # pom
A.b(2.7, 2.95, -0.5, 0.5, 1.25, 2.15, 'W1', 'tail1')
A.b(2.05, 2.55, -0.5, 0.5, 2.4, 2.65, 'W2', 'tail1')
A.bone('head', (0, -1.0, 3.1), (0, -1.0, 4.6))
A.loaf(-3.6, -0.6, 2.0, 2.95, 5.75, 'F', bone='head', front=0, side=0)
A.s(-3.4, -1.3, 2.0, 2.3, 3.2, 4.5, 'F3', 'head')                          # cheeks
A.b(-3.95, -3.6, -0.8, 0.8, 3.3, 4.2, 'W1', 'head')                        # muzzle
A.b(-4.1, -3.95, -0.25, 0.25, 3.9, 4.2, 'NS', 'head')
A.b(-3.99, -3.95, -0.05, 0.05, 3.4, 3.9, 'DK', 'head')
A.eyes(-3.6, 0.6, 4.2, w=0.95, h=1.1, bw=0.38)
A.bone_lr('ear.%', (0.9, -2.0, 5.5), (0.9, -2.0, 8.5), 'head')
A.s(-2.3, -1.7, 0.45, 1.35, 5.45, 8.2, 'F1', 'ear.%')
A.s(-2.3, -1.7, 0.6, 1.2, 8.2, 8.65, 'F2', 'ear.%')
A.s(-2.36, -2.3, 0.65, 1.15, 5.9, 8.0, 'PK', 'ear.%')
globals().update(A.module())
