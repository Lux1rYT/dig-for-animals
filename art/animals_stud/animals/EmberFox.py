# Ember Fox: Traits: fox with a flame for a tail (orange to glowing yellow), a flame forelock, charcoal socks and ear tips, ember cheeks.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('EmberFox', move='trot', rarity='Uncommon', title='Ember Fox')
A.tones('F', 'f2622a').tones('C', 'ffd9a0').tones('O', 'ff9a2e').pal(SK='3a2a2c', SK2='55403e', IR='ffd23a', FG='ffe45a').smooth('FG')   # Uncommon: bright but not Neon
A.body(0.0, 2.4)
A.legs('leg.%', 0.9, -1.35, 1.9, w=0.9, d=0.9, key='SK', paw='SK2')
A.legs('hind.%', 0.9, 1.45, 1.9, w=0.9, d=0.9, key='SK', paw='SK2')
A.loaf(-2.0, 2.0, 1.4, 1.5, 3.5, 'F', front=0, belly_key='C1')
A.s(0.85, 2.05, 1.4, 1.75, 1.85, 3.05, 'F3', 'hind.%')
A.b(-2.3, -2.0, -1.05, 1.05, 1.85, 3.3, 'C1')                              # bib
A.b(-2.55, -2.3, -0.65, 0.65, 2.1, 3.0, 'C2')
A.bone('head', (0, -1.9, 3.4), (0, -1.9, 5.0))
A.b(-2.5, -1.7, -1.1, 1.1, 2.8, 4.0, 'F1', 'head')
A.loaf(-4.7, -1.9, 1.9, 3.1, 5.6, 'F', bone='head', front=0, side=0, belly_key='C1')
A.s(-4.5, -2.7, 1.9, 2.2, 3.3, 4.4, 'O1', 'head')                          # ember cheeks
A.s(-4.2, -3.2, 2.2, 2.45, 3.5, 4.1, 'O2', 'head')
A.b(-5.5, -4.7, -0.85, 0.85, 3.4, 4.3, 'C1', 'head')                       # snout
A.b(-5.45, -4.7, -0.55, 0.55, 4.3, 4.5, 'F1', 'head')
A.b(-5.95, -5.5, -0.55, 0.55, 3.5, 4.15, 'C1', 'head')
A.b(-6.1, -5.95, -0.3, 0.3, 3.8, 4.15, 'NS', 'head')
A.bone('jaw', (0, -4.7, 3.45), (0, -5.5, 3.4), 'head')
A.b(-5.4, -4.65, -0.6, 0.6, 3.15, 3.4, 'C3', 'jaw')
A.eyes(-4.7, 0.45, 4.35, w=0.9, h=1.0, iris='IR')
A.ears_tri(0.55, 1.9, -3.7, -3.1, 5.3, 2.1, key='F1', inner='O2', tip='SK')
A.b(-4.3, -3.6, -0.45, 0.45, 5.6, 6.3, 'O1', 'head')                       # flame forelock
A.b(-4.1, -3.7, -0.25, 0.25, 6.3, 6.9, 'FG', 'head')
for y, h in ((-1.3, 0.9), (-0.4, 1.2), (0.5, 0.9), (1.3, 0.6)):
    A.b(y, y + 0.6, -0.3, 0.3, 3.5, 3.5 + h, 'O1')                         # flame mane
    A.b(y + 0.15, y + 0.45, -0.18, 0.18, 3.5 + h, 3.85 + h, 'FG')
A.chain('tail', [(0, 2.0, 2.9), (0, 3.5, 3.3), (0, 4.6, 4.7), (0, 4.6, 6.9)])
A.b(1.9, 3.6, -0.8, 0.8, 2.3, 3.7, 'F1', 'tail1')                          # flame tail: three tongues
A.b(3.3, 5.3, -1.25, 1.25, 2.6, 4.9, 'F1', 'tail2')
A.s(3.6, 5.0, 1.25, 1.5, 3.0, 4.3, 'F3', 'tail2')
A.b(5.3, 5.6, -0.8, 0.8, 3.2, 5.6, 'O1', 'tail2')
A.b(3.7, 5.2, -1.0, 1.0, 4.9, 6.0, 'O1', 'tail3')
A.s(4.0, 4.9, 1.0, 1.25, 5.0, 6.6, 'O1', 'tail3')
A.b(4.0, 4.9, -0.65, 0.65, 6.0, 7.0, 'O2', 'tail3')
A.b(4.2, 4.7, -0.35, 0.35, 7.0, 7.8, 'FG', 'tail3')
globals().update(A.module())
