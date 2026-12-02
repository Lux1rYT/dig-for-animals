# Golden Hamster: Traits: round upright body, stuffed cream cheeks, tiny paws held up, round ears.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('GoldenHamster', move='hop', rarity='Epic', title='Golden Hamster')
A.tones('F', 'f5b63a').tones('W', 'fff3df').pal(NS='ff8fa8', P1='ffb8c2', IR='7a4a2a', SE='ffe36a', SE2='fff3b0', SE3='d9a520')
A.body(0.2, 1.5)
A.loaf(-1.5, 1.7, 1.75, 0.3, 3.3, 'F', front=0)
A.b(-1.75, -1.5, -1.2, 1.2, 0.7, 2.9, 'W1')                                # belly
A.b(-1.95, -1.75, -0.8, 0.8, 1.0, 2.5, 'W1')
A.bone_lr('hind.%', (1.0, 0.3, 0.6), (1.0, -1.0, 0.0))
A.s(-2.1, 0.2, 0.55, 1.5, 0.0, 0.42, 'P1', 'hind.%')                       # flat pink feet
A.bone_lr('leg.%', (0.9, -1.6, 2.0), (0.9, -2.5, 1.8))
A.s(-2.45, -1.7, 0.85, 1.4, 1.75, 2.3, 'F1', 'leg.%')                      # paws held up
A.s(-2.7, -2.45, 0.9, 1.35, 1.8, 2.25, 'P1', 'leg.%')
A.smooth('SE', 'SE2', 'SE3')
A.b(-2.75, -2.05, -0.75, 0.75, 1.35, 2.75, 'SE')                            # the golden seed it holds
A.b(-2.85, -2.75, -0.45, 0.45, 1.6, 2.5, 'SE2')
A.b(-2.6, -2.2, -0.35, 0.35, 2.75, 3.0, 'SE3')
A.bone('head', (0, -0.8, 3.1), (0, -0.8, 4.5))
A.loaf(-3.3, -0.3, 2.0, 2.9, 5.5, 'F', bone='head', front=0, side=0, cap2=0.25)
A.s(-3.25, -1.7, 2.0, 2.5, 2.95, 4.05, 'W1', 'head')                       # stuffed cheeks
A.b(-3.38, -3.3, -2.0, 2.0, 2.95, 3.95, 'W1', 'head')                      # cream lower face
A.b(-3.7, -3.3, -0.75, 0.75, 3.15, 4.0, 'W1', 'head')                      # muzzle
A.b(-3.85, -3.7, -0.22, 0.22, 3.72, 4.0, 'NS', 'head')
A.b(-3.74, -3.7, -0.05, 0.05, 3.3, 3.72, 'DK', 'head')
A.eyes(-3.3, 0.55, 4.1, w=0.9, h=1.05, bw=0.4, proud=0.1)
A.ears_round(1.25, -1.9, -1.5, 5.25, w=1.0, h=0.75, key='F1', inner='P1')
A.b(-2.2, -1.5, -0.3, 0.3, 5.7, 6.1, 'F2', 'head')                          # crown tuft
A.b(-2.0, -1.6, -0.18, 0.18, 6.1, 6.4, 'F2', 'head')
A.bone('tail1', (0, 1.7, 0.9), (0, 2.3, 0.9))
A.b(1.7, 2.35, -0.35, 0.35, 0.6, 1.2, 'W1', 'tail1')
globals().update(A.module())
