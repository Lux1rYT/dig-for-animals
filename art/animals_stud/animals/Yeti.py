# Yeti (monster, showpiece): Traits: huge white furry biped with a blue face, an underbite with two fangs, curved ice horns with glowing tips, enormous arms ending in blue fists that rest on the ground, ice crystals on its shoulders.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Yeti', move='waddle', tier='showpiece', rarity='Legendary')
A.tones('W', 'f2f6fb').tones('B', '6fb6e8').pal(IC='c4f5ff', TG='fffaf0', CL='3f5f86', NS='2a3a5a', MO='7a1e3a').glows(IG='8ff0ff')
A.smooth('IC')
A.body(0.0, 6.0)
A.legs('leg.%', 1.9, 0.2, 3.5, w=2.2, d=2.4, key='W1', paw='B1', paw_h=0.8, toes=3, claw='CL', grow=0.2, fwd=0.7)
A.loaf(-2.2, 2.4, 3.3, 3.0, 9.6, 'W', front=0, cap2=0.4)                  # torso and head are one mass
A.s(-1.9, 2.1, 3.3, 4.25, 7.0, 9.4, 'W1')                                  # shoulders
A.s(-1.4, 1.6, 3.5, 4.4, 9.4, 9.85, 'W2')
A.b(-2.5, -2.2, -2.2, 2.2, 3.4, 5.9, 'B2')                                 # pale belly
A.b(-1.2, 1.0, -1.0, 1.0, 10.0, 10.5, 'W2')                                # crown tuft
A.bone('head', (0, -1.0, 8.4), (0, -1.0, 10.0))
A.b(-2.52, -2.2, -2.1, 2.1, 6.3, 9.0, 'B1', 'head')                        # blue face
A.s(-2.6, -1.4, 2.1, 2.75, 6.5, 8.3, 'W2', 'head')                         # cheek fur
A.eyes(-2.52, 0.55, 7.75, w=1.0, h=0.85, style='white', blush=None, bone='head', brow='B3')
A.b(-2.72, -2.52, -0.4, 0.4, 7.25, 7.65, 'NS', 'head')
A.b(-2.58, -2.52, -1.3, 1.3, 6.78, 6.92, 'MO', 'head')
A.bone('jaw', (0, -2.3, 6.7), (0, -2.9, 6.3), 'head')
A.b(-2.95, -2.3, -1.6, 1.6, 6.0, 6.7, 'B3', 'jaw')                         # underbite
A.s(-2.98, -2.62, 0.9, 1.3, 6.7, 7.45, 'TG', 'jaw')                        # fangs
A.spikes((2.3, -1.2, 9.5), (0.75, -0.15, 0.8), 2.8, 0.95, 'IC', 'IG', 'head')   # ice horns
for sx, s in ((1, 'L'), (-1, 'R')):                                        # enormous arms
    a = 'arm.' + s
    A.bone(a, (4.1 * sx, 0.0, 8.6), (5.3 * sx, -1.2, 1.2))
    A.b(-1.2, 1.2, 4.0 * sx, 5.6 * sx, 5.0, 9.0, 'W1', a)
    A.b(-2.2, 1.0, 4.3 * sx, 6.3 * sx, 2.2, 5.2, 'W3', a)
    A.b(-3.0, 0.4, 4.4 * sx, 6.4 * sx, 0.0, 2.3, 'B1', a)                  # fist
    for cx in (4.75, 5.4, 6.05):
        A.b(-3.4, -3.0, (cx - 0.25) * sx, (cx + 0.25) * sx, 0.3, 1.2, 'CL', a)
    for (x, y, h, r) in ((4.0, 0.8, 1.9, 14), (4.7, -0.4, 1.3, -10), (3.5, -0.9, 1.1, 6)):     # ice crystals on the shoulders
        A.rb((x * sx, y, 9.7 + h / 2), (0.7, 0.7, h), 'IC', rot=(-6, r * sx, 0))
        A.rb((x * sx + r * sx * 0.0085 * h, y + 0.05 * h, 9.7 + h * 1.07), (0.42, 0.42, h * 0.3), 'IG', rot=(-6, r * sx, 0))
A.bone('tail1', (0, 2.4, 4.2), (0, 3.2, 4.2))
A.b(2.4, 3.1, -0.9, 0.9, 3.7, 5.0, 'W3', 'tail1')
globals().update(A.module())
