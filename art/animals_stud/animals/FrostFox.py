# Frost Fox (Christmas sample, Uncommon): Traits: 1 an Arctic fox in its snow-white winter coat with a huge fluffy tail
# (the hero piece) tipped icy blue; 2 a knitted red Christmas scarf (the Uncommon worn thing) wrapped round the neck
# with a green stripe, one end hanging down the chest with two green stripes and a cream fringe; 3 small ears and socks
# in a frosty blue-grey, a cream bib. No glow (Uncommon). Built on Fox.py's body.
# Christmas event animal (Max approved 2026-12-09, through the master chat): on the event list (events.csv), not the
# roster; packed into the kit with event = "Christmas2026".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('FrostFox', move='trot', rarity='Uncommon', title='Frost Fox',
           note="Comes out with the first snow, wearing the scarf somebody knitted for it")
A.tones('F', 'd8e3f4').tones('C', 'fbf6ea').pal(SK='8fa8cf', SK2='6f88b3', IR='2b3f6e', SC='d42a37', SG='2a9a4a', FR='f6e7c8')
A.smooth('FR')
A.body(0.0, 2.4)
A.legs('leg.%', 0.9, -1.35, 1.9, w=0.9, d=0.9, key='SK', paw='SK2')
A.legs('hind.%', 0.9, 1.45, 1.9, w=0.9, d=0.9, key='SK', paw='SK2')
A.loaf(-2.0, 2.0, 1.4, 1.5, 3.5, 'F', front=0, belly_key='C1')
A.s(0.85, 2.05, 1.4, 1.75, 1.85, 3.05, 'F3', 'hind.%')                     # haunch
A.b(-2.3, -2.0, -1.05, 1.05, 1.85, 3.3, 'C1')                              # bib
A.b(-2.55, -2.3, -0.65, 0.65, 2.1, 3.0, 'C2')
# head
A.bone('head', (0, -1.9, 3.4), (0, -1.9, 5.0))
A.b(-2.5, -1.7, -1.1, 1.1, 2.8, 4.0, 'F1', 'head')                          # neck
A.loaf(-4.7, -1.9, 1.9, 3.1, 5.6, 'F', bone='head', front=0, side=0, belly_key='C1')
A.s(-4.5, -2.7, 1.9, 2.2, 3.3, 4.4, 'C1', 'head')                          # cheek ruff
A.s(-4.2, -3.2, 2.2, 2.45, 3.5, 4.1, 'C1', 'head')
A.b(-5.5, -4.7, -0.85, 0.85, 3.4, 4.3, 'C1', 'head')                       # snout
A.b(-5.45, -4.7, -0.55, 0.55, 4.3, 4.5, 'F1', 'head')
A.b(-5.95, -5.5, -0.55, 0.55, 3.5, 4.15, 'C1', 'head')
A.b(-6.1, -5.95, -0.3, 0.3, 3.8, 4.15, 'NS', 'head')
A.bone('jaw', (0, -4.7, 3.45), (0, -5.5, 3.4), 'head')
A.b(-5.4, -4.65, -0.6, 0.6, 3.15, 3.4, 'C3', 'jaw')
A.eyes(-4.7, 0.45, 4.35, w=0.9, h=1.0)
A.ears_tri(0.55, 1.9, -3.7, -3.1, 5.3, 1.7, key='F1', inner='C1', tip='SK')   # an Arctic fox's ears are short
# the scarf: a knitted ring round the neck with a green stripe, a knot on the left, one end down the chest
A.b(-2.75, -1.5, -1.5, 1.5, 2.45, 3.45, 'SC')                              # a thick knitted ring on the shoulders
A.b(-2.78, -1.47, -1.53, 1.53, 2.85, 3.05, 'SG')
A.b(-2.95, -2.55, 0.35, 1.35, 2.6, 3.5, 'SC')                               # knot
A.b(-3.05, -2.65, 0.45, 1.3, 1.05, 2.7, 'SC')                               # the hanging end down the chest ...
A.b(-3.1, -3.02, 0.42, 1.33, 1.45, 1.67, 'SG')                              # ... two green stripes ...
A.b(-3.1, -3.02, 0.42, 1.33, 1.95, 2.17, 'SG')
for x in (0.55, 0.87, 1.19):
    A.b(-2.98, -2.72, x - 0.12, x + 0.12, 0.72, 1.08, 'FR')                # ... and a fringe
A.b(-1.6, -0.3, -1.4, -1.0, 2.5, 3.4, 'SC')                                 # the other end over the right shoulder ...
A.b(-0.4, 0.6, -1.55, -1.2, 2.15, 3.35, 'SC')                                # ... and down the flank
A.b(-0.43, 0.63, -1.6, -1.52, 2.5, 2.7, 'SG')
# tail: the hero piece, fat in the middle, icy blue tip tapering up
A.chain('tail', [(0, 2.0, 2.9), (0, 3.5, 3.3), (0, 4.6, 4.7), (0, 4.6, 6.6)])
A.b(1.9, 3.6, -0.8, 0.8, 2.3, 3.7, 'F1', 'tail1')
A.s(2.2, 3.4, 0.8, 1.05, 2.65, 3.4, 'F3', 'tail1')
A.b(3.3, 5.3, -1.25, 1.25, 2.6, 4.9, 'F1', 'tail2')
A.s(3.6, 5.0, 1.25, 1.5, 3.0, 4.5, 'F3', 'tail2')
A.b(5.3, 5.55, -0.9, 0.9, 3.0, 4.5, 'F3', 'tail2')
A.b(3.6, 5.0, -0.9, 0.9, 2.35, 2.6, 'F4', 'tail2')
A.b(3.75, 5.15, -1.0, 1.0, 4.9, 5.7, 'F2', 'tail3')
A.b(3.95, 4.95, -0.75, 0.75, 5.7, 6.4, 'SK', 'tail3')
A.b(4.15, 4.75, -0.45, 0.45, 6.4, 6.85, 'SK2', 'tail3')
globals().update(A.module())
