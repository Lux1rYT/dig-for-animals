# Bee: Traits: 1 three wide black bands round a fat, stepped yellow body, each a full-width band box; 2 two pale wings raised over the back; 3 big eyes, bent antennae with knobs, a small pale stinger. Cute, hovering.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Bee', move='flap', rarity='Common', title='Bee', note='', scale=1.25)   # a small animal, built bigger (guide rule 19)
A.tones('Y', 'ffc83a').tones('K', '2b2430').pal(WG='e6f5ff', AN='2b2430', ST='f2ecdc')
A.smooth('WG', 'AN', 'ST')                                                 # wings, antennae, legs and stinger: no studs
A.body(0.4, 3.6)

# ---- body: a fat yellow block with stepped top and belly, stepping in toward the tail ----
A.b(-0.7, 1.07, -1.3, 1.3, 2.6, 4.6, 'Y1')
A.b(-0.7, 1.07, -0.9, 0.9, 4.6, 4.9, 'Y2')
A.b(-0.7, 1.07, -0.9, 0.9, 2.3, 2.6, 'Y4')
A.b(1.05, 1.55, -1.05, 1.05, 2.85, 4.35, 'Y1')                             # the last yellow band, a step smaller

# ---- the black bands: each one a hoop a little bigger than the body, with its own top and belly step ----
for y0, y1 in ((-0.65, 0.05), (0.5, 1.1)):
    A.b(y0, y1, -1.37, 1.37, 2.53, 4.67, 'K1')
    A.b(y0, y1, -0.97, 0.97, 4.67, 4.97, 'K2')
    A.b(y0, y1, -0.97, 0.97, 2.23, 2.53, 'K4')
A.b(1.5, 1.9, -0.75, 0.75, 3.05, 4.15, 'K1')                              # the third band is the black tail end ...
A.b(1.85, 2.1, -0.2, 0.2, 3.4, 3.8, 'ST')                                   # ... with a small pale stinger
A.b(2.05, 2.3, -0.1, 0.1, 3.5, 3.7, 'ST')
for y in (-0.3, 0.28, 0.8):
    A.s(y - 0.16, y + 0.16, 0.46, 0.78, 2.05, 2.45, 'AN')                  # six little legs

# ---- head: as wide as the body plus fuzzy cheeks; big eyes, blush and a small smile on the flat face ----
F = -1.75
A.bone('head', (0, -0.65, 3.6), (0, -0.65, 5.0))
A.b(F, -0.65, -1.4, 1.4, 2.6, 4.7, 'Y1', 'head')
A.b(-0.9, -0.3, -1.0, 1.0, 2.9, 4.3, 'Y1', 'head')                         # neck box, hidden in the body: no gap when the head moves
A.b(F + .35, -0.65, -1.0, 1.0, 4.7, 5.0, 'Y2', 'head')
A.b(F + .35, -0.65, -1.0, 1.0, 2.3, 2.6, 'Y4', 'head')
A.s(F + .3, -0.7, 1.4, 1.65, 3.0, 4.2, 'Y3', 'head')                       # cheeks
A.eyes(F, 0.28, 3.15, w=0.85, h=0.95, bw=0.2)
A.b(F - .05, F, -0.22, 0.22, 2.82, 2.94, 'MO', 'head')                     # smile
for sx, s in ((1, 'L'), (-1, 'R')):                                        # bent antennae with knobs
    a = 'antenna.' + s
    A.bone(a, (0.55 * sx, -1.25, 4.95), (0.8 * sx, -1.4, 5.7), 'head')
    A.limb((0.55 * sx, -1.25, 4.9), (0.8 * sx, -1.4, 5.7), 0.32, 0.32, 'AN', a)
    A.limb((0.8 * sx, -1.4, 5.65), (0.95 * sx, -1.8, 5.9), 0.32, 0.32, 'AN', a)
    A.b(-2.07, -1.63, 0.73 * sx, 1.17 * sx, 5.7, 6.14, 'AN', a)

# ---- two pale wings raised over the back: a narrow root, a wide blade, a rounded tip ----
A.bone_lr('wing.%', (0.5, -0.3, 4.9), (2.2, 0.4, 5.95))
A.limbs((0.4, -0.35, 4.8), (1.45, 0.1, 5.5), 1.0, 0.4, 'WG', 'wing.%')
A.limbs((1.35, 0.05, 5.42), (2.0, 0.33, 5.85), 1.3, 0.4, 'WG', 'wing.%', extend=0.1)
A.limbs((1.95, 0.31, 5.82), (2.3, 0.46, 6.05), 0.8, 0.4, 'WG', 'wing.%', extend=0.1)
globals().update(A.module())
