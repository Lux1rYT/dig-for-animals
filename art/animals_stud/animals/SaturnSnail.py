# Saturn Snail (imaginary, space): Traits: 1 a flat lavender-white ring through the shell like a planet's ring, 1.7 times the shell's width, tipped 18 degrees (its left side up), with one thin glowing violet stripe and a dark gap between ring and planet; 2 a round shell in three level bands: amber cap, cream middle, orange base; 3 a mint body whose two eye stalks hold the big eyes above the ring.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('SaturnSnail', move='crawl', rarity='Rare', title='Saturn Snail', note='')
A.tones('F', '5fd6a8').tones('S', 'f2c070').tones('C', 'fbe9c0').tones('O', 'e08a4a').pal(RI='e6dcff', GP='3b3170', IR='7a4fe0').glows(GL='7a45ff')   # Rare: only the stripe on the ring glows
A.smooth('RI', 'GP')                                                       # the ring is ice: smooth against the studded shell
CY, CZ = 0.5, 3.0                                                          # the middle of the shell, where the ring runs through
A.body(CY, 1.6)
# ---- mint body: foot, tail tip, head ----
A.b(-2.9, 2.95, -1.4, 1.4, 0.0, 0.45, 'F3')                                # foot skirt
A.b(-2.7, 2.85, -1.15, 1.15, 0.4, 0.9, 'F1')
A.bone('tail1', (0, 2.85, 0.4), (0, 3.75, 0.3))
A.b(2.8, 3.4, -0.8, 0.8, 0.0, 0.6, 'F1', 'tail1')
A.b(3.35, 3.75, -0.45, 0.45, 0.0, 0.4, 'F3', 'tail1')
A.bone('head', (0, -2.3, 0.9), (0, -2.3, 2.2))
A.loaf(-3.7, -2.25, 1.1, 0.45, 2.15, 'F', bone='head', front=0, back=0, side=0.2, belly=0.25, cap=0.25, inset=0.3)
A.b(-3.76, -3.7, -0.35, 0.35, 0.98, 1.1, 'DK', 'head')                     # smile
A.s(-3.76, -3.7, 0.35, 0.5, 1.1, 1.22, 'DK', 'head')
A.s(-3.75, -3.7, 0.55, 1.0, 1.22, 1.57, 'BL', 'head')                      # blush
for sx, s in ((1, 'L'), (-1, 'R')):                                        # eye stalks: they rise in front of the ring and hold the eyes above it
    e = 'antenna.' + s
    A.bone(e, (0.85 * sx, -3.3, 2.0), (0.85 * sx, -3.3, 3.75), 'head')
    A.b(-3.52, -3.08, 0.63 * sx, 1.07 * sx, 1.85, 3.8, 'F3', e)
    A.b(-3.75, -3.0, 0.3 * sx, 1.4 * sx, 3.75, 4.8, 'F1', e)               # eyeball
    A.b(-3.6, -3.15, 0.5 * sx, 1.2 * sx, 4.8, 5.0, 'F2', e)
    A._eye(lambda u0, u1, d0, d1, z0, z1, k, sx=sx, e=e: A.b(-3.75 - d1, -3.75 - d0, (0.42 + u0) * sx, (0.42 + u1) * sx, z0, z1, k, e),
           0.86, 0.9, 3.83, 'cute', 'IR', True, None, 0.08)                # the kit's eye, one per stalk bone: on the front ...
    A._eye(lambda u0, u1, d0, d1, z0, z1, k, sx=sx, e=e: A.b(-3.68 + u0, -3.68 + u1, (1.4 + d0) * sx, (1.4 + d1) * sx, z0, z1, k, e),
           0.58, 0.8, 3.88, 'dot', None, True, None, 0.08)                 # ... and a bead on the outer side, so the side view has an eye
# ---- the shell: a planet in three level bands ----
A.b(CY - 1.1, CY + 1.1, -1.1, 1.1, 0.8, 1.3, 'O4')                         # orange base ...
A.b(CY - 1.45, CY + 1.45, -1.45, 1.45, 1.3, 2.15, 'O1')
A.b(CY - 1.5, CY + 1.5, -1.5, 1.5, 2.15, 3.85, 'C1')                       # ... cream middle, eight-sided ...
A.s(CY - 1.2, CY + 1.2, 1.5, 2.0, 2.3, 3.7, 'C3')
A.b(CY - 2.0, CY - 1.5, -1.2, 1.2, 2.3, 3.7, 'C1'); A.b(CY + 1.5, CY + 2.0, -1.2, 1.2, 2.3, 3.7, 'C1')
A.b(CY - 1.45, CY + 1.45, -1.45, 1.45, 3.85, 4.5, 'S1')                    # ... amber cap
A.b(CY - 1.0, CY + 1.0, -1.0, 1.0, 4.5, 5.0, 'S1')
A.b(CY - 0.55, CY + 0.55, -0.55, 0.55, 5.0, 5.2, 'S2')
# ---- the ring. It has a bone of its own at the middle of the shell: the Idle clip sways tent bones, so the ring rocks a little,
# and a limb bone keeps the ring from being taken for the animal's back when a mutation adds its parts ----
A.bone('tent1', (0, CY, CZ), (0, CY, CZ + 1.5))


def ring(r, t, key):
    """a stepped twelve-sided disc through the middle of the shell, tipped 18 degrees (left side up)"""
    for size in ((2 * r, r, t), (r, 2 * r, t), (1.6 * r, 1.6 * r, t)):
        A.rb((0, CY, CZ), size, key, 'tent1', rot=(0, -18, 0))


ring(3.4, 0.5, 'RI')                                                       # a wide lavender-white band ...
ring(2.85, 0.6, 'GL')                                                      # ... one thin glowing stripe along its inner edge ...
ring(2.45, 0.7, 'GP')                                                      # ... and a dark gap between ring and planet (the disc runs on through the shell)
globals().update(A.module())
