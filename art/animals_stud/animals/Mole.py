# Mole: the digger. Traits: big head with a pale face and a large pink snout, huge pink digging paws with pale claws, fat round body, pale belly.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Mole', move='crawl', rarity='Uncommon', scale=1.15)
A.tones('F', '74628a').tones('P', 'ffa9b6').tones('C', 'd9cbe6').pal(CL='fff6e6')
A.body(0.5, 1.7)
A.loaf(-1.5, 2.5, 1.8, 0.35, 3.1, 'F', cap2=0.3, belly_key='C1')
A.bone('head', (0, -1.5, 1.8), (0, -1.5, 3.2))
A.loaf(-3.6, -1.5, 1.75, 0.5, 3.3, 'F', bone='head', front=0, back=0, side=0)
A.b(-3.68, -3.6, -1.2, 1.2, 0.6, 1.9, 'C1', 'head')                        # pale face
A.b(-4.4, -3.6, -0.95, 0.95, 0.7, 1.75, 'P1', 'head')                      # big pink snout
A.b(-4.8, -4.4, -0.6, 0.6, 0.85, 1.6, 'P3', 'head')
A.s(-4.85, -4.8, 0.15, 0.38, 1.15, 1.38, 'DK', 'head')
A.eyes(-3.6, 0.55, 2.0, w=0.8, h=0.85, iris=None, bw=0.3)
A.bone_lr('leg.%', (1.7, -2.4, 0.9), (2.8, -2.4, 0.5))
A.s(-3.3, -1.7, 1.6, 3.0, 0.15, 1.0, 'P1', 'leg.%')                        # digging paws
for cx in (1.85, 2.3, 2.75):
    A.s(-4.1, -3.25, cx - 0.16, cx + 0.16, 0.2, 0.8, 'CL', 'leg.%')
A.legs('hind.%', 1.2, 1.8, 0.8, w=0.9, d=0.9, key='F1', paw='P1', paw_h=0.35, toes=2)
A.bone('tail1', (0, 2.5, 1.2), (0, 3.5, 1.2))
A.b(2.5, 3.5, -0.2, 0.2, 1.0, 1.4, 'P1', 'tail1')
globals().update(A.module())
