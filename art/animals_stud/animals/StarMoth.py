# Star Moth (imaginary, Void Isles): Traits: fluffy cream moth with wings like a piece of night sky (navy, lavender rim, glowing stars), feathery antennae, big eyes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('StarMoth', move='flap', rarity='Epic', title='Star Moth')
A.tones('C', 'fff1dc').tones('N', '23286e').pal(LV='b9a8ff', IR='7a4fd0').glows(ST='fff0a0')
A.body(0.2, 3.5)
A.loaf(-0.9, 1.4, 0.9, 2.6, 4.35, 'C', front=0)
A.b(1.4, 2.2, -0.6, 0.6, 2.8, 3.9, 'C3')                                   # abdomen tip
A.bone('head', (0, -0.8, 3.6), (0, -0.8, 5.0))
A.loaf(-2.3, -0.7, 1.25, 2.8, 5.0, 'C', bone='head', front=0, side=0)
A.eyes(-2.3, 0.25, 3.55, w=0.8, h=0.9, iris='IR', bw=0.15)
for sx, s in ((1, 'L'), (-1, 'R')):
    a = 'antenna.' + s                                                     # feathery antennae
    A.bone(a, (0.6 * sx, -1.6, 4.9), (1.6 * sx, -2.2, 6.6), 'head')
    A.limb((0.6 * sx, -1.6, 4.85), (1.5 * sx, -2.1, 6.5), 0.22, 0.22, 'C3', a)
    for t in (0.35, 0.65, 0.95):
        A.rb((0.6 * sx + 0.9 * sx * t, -1.6 - 0.5 * t, 4.85 + 1.65 * t), (0.75, 0.16, 0.16), 'C3', a, rot=(0, 0, 0))
    wi, wo = 'wing.' + s, 'wingtip.' + s                                   # upper and lower wings, stepped up toward the tip
    A.bone(wi, (0.8 * sx, -0.3, 4.2), (6.4 * sx, -1.2, 4.9))
    A.bone(wo, (0.8 * sx, 0.9, 4.0), (4.8 * sx, 2.4, 4.3))
    A.b(-1.9, 0.5, 0.8 * sx, 3.4 * sx, 4.05, 4.35, 'N1', wi)
    A.b(-2.3, 0.1, 3.4 * sx, 5.4 * sx, 4.25, 4.55, 'N1', wi)
    A.b(-2.1, -0.7, 5.4 * sx, 6.4 * sx, 4.45, 4.72, 'N3', wi)
    A.b(-2.42, -2.3, 3.5 * sx, 5.3 * sx, 4.28, 4.52, 'LV', wi)             # lavender rim
    A.b(0.5, 2.5, 0.8 * sx, 3.6 * sx, 3.9, 4.18, 'N3', wo)
    A.b(0.9, 2.9, 3.6 * sx, 4.8 * sx, 4.05, 4.3, 'N3', wo)
    A.b(2.5, 2.62, 1.0 * sx, 3.5 * sx, 3.92, 4.16, 'LV', wo)
    for (x, y, z, bn) in ((1.6, -1.2, 4.35, wi), (2.6, -0.3, 4.35, wi), (4.2, -1.5, 4.55, wi), (4.9, -0.7, 4.55, wi), (5.9, -1.4, 4.72, wi), (2.0, 1.6, 4.18, wo), (3.0, 1.0, 4.18, wo), (4.2, 2.0, 4.3, wo)):
        A.b(y - 0.14, y + 0.14, (x - 0.14) * sx, (x + 0.14) * sx, z, z + 0.05, 'ST', bn)   # stars
A.s(-0.3, 0.1, 0.4, 0.6, 1.9, 2.65, 'C3'); A.s(0.6, 1.0, 0.4, 0.6, 1.9, 2.65, 'C3')         # legs
globals().update(A.module())
