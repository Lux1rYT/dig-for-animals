# Bat: flies. Traits: big ears, round fuzzy body, stepped membrane wings with finger ribs, tiny fangs, yellow eyes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Bat', move='flap', rarity='Common')
A.tones('F', '5a4a6e').tones('M', 'c98aa8').pal(P1='f2a6b8', IR='ffd23a')
A.body(0.0, 3.6)
A.loaf(-0.9, 1.0, 1.1, 2.6, 4.7, 'F', front=0)
A.b(-1.15, -0.9, -0.7, 0.7, 3.0, 4.3, 'F2')                                # chest fluff
A.bone('head', (0, -0.5, 4.5), (0, -0.5, 6.0))
A.loaf(-2.3, -0.3, 1.6, 4.3, 6.7, 'F', bone='head', front=0, side=0)
A.b(-2.6, -2.3, -0.5, 0.5, 4.75, 5.25, 'P1', 'head')                       # snout
A.s(-2.37, -2.3, 0.15, 0.4, 4.4, 4.72, 'TG', 'head')                       # fangs
A.eyes(-2.3, 0.5, 5.25, w=0.85, h=0.95, iris='IR', bw=0.2)
A.ears_tri(0.45, 1.6, -1.5, -1.0, 6.35, 2.3, key='F1', inner='P1')
A.bone_lr('wing.%', (1.1, 0.1, 4.4), (5.2, 0.1, 4.6))
A.s(-0.25, 0.45, 1.0, 5.2, 4.3, 4.85, 'F1', 'wing.%')                      # arm
A.s(-0.1, 0.3, 1.1, 2.5, 2.5, 4.3, 'M1', 'wing.%')                         # membrane, three scallops
A.s(-0.1, 0.3, 2.5, 3.8, 3.0, 4.3, 'M1', 'wing.%')
A.s(-0.1, 0.3, 3.8, 5.0, 3.6, 4.3, 'M1', 'wing.%')
A.s(-0.18, 0.38, 2.4, 2.6, 2.4, 4.3, 'F1', 'wing.%')                       # finger ribs
A.s(-0.18, 0.38, 3.7, 3.9, 2.9, 4.3, 'F1', 'wing.%')
A.s(-0.15, 0.35, 5.0, 5.25, 4.85, 5.3, 'CL', 'wing.%')                     # thumb claw
A.bone_lr('leg.%', (0.5, 0.3, 2.9), (0.5, 0.3, 2.0))
A.s(0.0, 0.6, 0.25, 0.75, 2.1, 2.95, 'F3', 'leg.%')
A.s(-0.25, 0.0, 0.3, 0.7, 2.1, 2.3, 'CL', 'leg.%')
globals().update(A.module())
