# Capybara: Traits: barrel body, big blunt snout, sleepy half-closed eyes, tiny ears, an orange balanced on its head.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Capybara', move='trot', rarity='Rare')
A.tones('F', 'b9844f').tones('C', 'e3c49a').pal(OR='ff9a1e', OR2='ffc04a', LF='4fa84a', NS='4a3226')
A.smooth('OR', 'OR2', 'LF')
A.body(0.2, 2.6)
A.legs('leg.%', 1.0, -1.4, 1.5, w=0.9, d=0.9, key='F3', paw='F4', paw_h=0.35, toes=3)
A.legs('hind.%', 1.0, 1.6, 1.5, w=0.9, d=0.9, key='F3', paw='F4', paw_h=0.35, toes=3)
A.loaf(-2.2, 2.4, 1.7, 1.2, 4.0, 'F', cap2=0.3)
A.bone('head', (0, -2.1, 3.3), (0, -2.1, 4.8))
A.b(-2.8, -1.9, -1.3, 1.3, 2.4, 4.2, 'F1', 'head')                         # neck
A.loaf(-4.4, -2.4, 1.7, 2.6, 5.0, 'F', bone='head', front=0, side=0)
A.b(-5.6, -4.4, -1.3, 1.3, 2.7, 4.2, 'F2', 'head')                         # big blunt snout
A.b(-5.72, -5.6, -0.6, 0.6, 3.55, 4.05, 'NS', 'head')
A.b(-5.66, -5.6, -0.5, 0.5, 3.05, 3.15, 'DK', 'head')
A.eyes(-4.4, 0.7, 4.05, w=0.7, h=0.6, style='dot', bw=0.25)
A.s(-4.52, -4.41, 0.62, 1.48, 4.48, 4.68, 'F3', 'head')                      # sleepy lids
A.bone_lr('ear.%', (1.45, -2.9, 4.9), (1.45, -2.9, 5.5), 'head')
A.s(-3.1, -2.7, 1.15, 1.75, 4.85, 5.4, 'F3', 'ear.%')
A.b(-3.85, -2.95, -0.5, 0.5, 4.95, 5.85, 'OR', 'head')                     # the orange
A.b(-3.7, -3.1, -0.35, 0.35, 5.85, 6.0, 'OR2', 'head')
A.b(-3.5, -3.3, -0.1, 0.1, 6.0, 6.25, 'LF', 'head')
A.b(-3.55, -3.15, 0.05, 0.5, 6.2, 6.3, 'LF', 'head')
A.bone('tail1', (0, 2.7, 3.0), (0, 3.1, 3.0))
A.b(2.65, 3.0, -0.4, 0.4, 2.6, 3.3, 'F3', 'tail1')
globals().update(A.module())
