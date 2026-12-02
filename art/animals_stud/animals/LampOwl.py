# Lamp Owl (imaginary, Glow Circuit): Traits: navy owl whose eyes are two warm amber lamps, teal circuit lines on chest and wings, ear tufts with teal tips.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('LampOwl', move='waddle', rarity='Rare', title='Lamp Owl')
A.tones('N', '2f3f7a').tones('L', '5a6fb0').pal(OR='ff9a2e', TL='3fe0c8', RM='1b2244').glows(AM='ffb93a')
A.smooth('TL', 'RM')
A.body(0.0, 2.4)
A.loaf(-1.5, 1.6, 1.9, 0.7, 4.2, 'N', front=0)
A.b(-1.75, -1.5, -1.3, 1.3, 1.0, 3.9, 'L1')                                # pale chest
A.b(-1.81, -1.75, -0.06, 0.06, 1.3, 3.6, 'TL')                             # circuit lines
A.s(-1.81, -1.75, 0.06, 0.7, 2.9, 3.02, 'TL'); A.s(-1.81, -1.75, 0.58, 0.82, 2.6, 2.9, 'TL')
A.s(-1.81, -1.75, 0.06, 0.5, 1.9, 2.02, 'TL'); A.s(-1.81, -1.75, 0.4, 0.62, 1.6, 1.9, 'TL')
A.legs('leg.%', 0.8, -0.5, 0.9, w=0.6, d=0.6, key='OR', paw='OR', paw_h=0.25, toes=3, fwd=0.5)
A.bone('head', (0, 0.0, 4.0), (0, 0.0, 5.6))
A.loaf(-2.0, 1.4, 2.2, 3.8, 7.0, 'N', bone='head', front=0, side=0)
A.b(-2.08, -2.0, -1.95, 1.95, 4.2, 6.6, 'L1', 'head')                      # face disc
for sx in (1, -1):                                                         # lamp eyes
    A.b(-2.18, -2.08, 0.18 * sx, 1.78 * sx, 4.75, 6.35, 'RM', 'head')
    A.b(-2.24, -2.18, 0.33 * sx, 1.63 * sx, 4.9, 6.2, 'AM', 'head')
    A.b(-2.28, -2.24, 0.78 * sx, 1.18 * sx, 5.35, 5.75, 'EY', 'head')
A.b(-2.5, -2.08, -0.3, 0.3, 4.3, 4.85, 'OR', 'head')                       # beak
A.ears_tri(1.0, 2.2, -1.0, -0.4, 6.7, 1.3, key='N1', inner=None, tip='TL', steps=3)
A.bone_lr('wing.%', (1.9, -0.2, 3.8), (2.3, 0.6, 1.4))
A.s(-1.0, 1.4, 1.9, 2.3, 1.2, 3.9, 'N3', 'wing.%')
A.s(-0.6, 1.2, 2.3, 2.5, 1.5, 3.3, 'N3', 'wing.%')
A.s(-0.3, 0.9, 2.5, 2.56, 2.35, 2.47, 'TL', 'wing.%'); A.s(0.78, 0.9, 2.5, 2.56, 1.8, 2.35, 'TL', 'wing.%')
A.bone('tail1', (0, 1.6, 1.6), (0, 2.4, 1.2))
A.b(1.6, 2.4, -0.9, 0.9, 0.9, 2.0, 'N3', 'tail1')
globals().update(A.module())
