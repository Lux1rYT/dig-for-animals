# Narwhal: Traits: one long spiral tusk straight ahead from the left of the upper lip (twisted ivory segments in two shades, a gleaming tip), a pale blue-grey body with dark blotches and a darker back over a pale belly, a blunt round head with big kind eyes, small upturned flippers, a flat fluke and only a low ridge on the back.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Narwhal', move='swim', rarity='Epic', title='Narwhal', note='The unicorn of the sea')
A.tones('N', '7fa3d8').tones('P', 'f4f8ff').pal(BT='5f7a9a', TK='fff3d6', TS='e8d2a0').glows(GL='ffd86a')
A.smooth('TK', 'TS')
A.body(0.0, 3.2)

# ---- body: blue-grey flanks, a darker back with a low hump, a pale belly that climbs the flank ----
A.b(-2.9, 2.3, -1.85, 1.85, 2.45, 4.35, 'N1')
A.b(-2.9, 2.3, -1.85, 1.85, 4.35, 4.75, 'BT')
A.b(-2.9, 2.3, -1.85, 1.85, 1.4, 2.45, 'P1')
A.b(-2.45, 1.85, -1.4, 1.4, 4.75, 5.2, 'BT')                               # back
A.b(-1.9, 0.5, -1.0, 1.0, 5.2, 5.42, 'BT')                                 # the hump
A.b(0.3, 1.95, -0.3, 0.3, 5.15, 5.45, 'BT')                                # a low ridge, no back fin
A.b(-2.45, 1.85, -1.4, 1.4, 1.0, 1.4, 'P4')                                # underside
A.s(-2.45, 1.85, 1.85, 2.15, 2.45, 4.3, 'N3')                              # side steps
A.s(-2.45, 1.85, 1.85, 2.15, 1.8, 2.45, 'P3')
A.b(-1.5, -0.95, -0.85, -0.35, 5.42, 5.47, 'N2'); A.b(0.9, 1.4, 0.5, 1.0, 5.2, 5.25, 'N2')    # pale freckles on the dark back
def blot(sx, y0, y1, z0, z1, x=2.12, bone='body'):                         # a dark blotch on a flank (sx = 1 left, -1 right)
    A.b(y0, y1, x * sx, (x + 0.08) * sx, z0, z1, 'BT', bone)
for y0, y1, z0, z1 in ((-2.1, -1.3, 3.7, 4.28), (-1.85, -1.45, 3.4, 3.7), (-0.5, 0.4, 2.75, 3.35), (0.8, 1.6, 3.75, 4.28), (1.0, 1.35, 3.5, 3.75)):
    blot(1, y0, y1, z0, z1)                                                # the dark back breaks up into blotches; not mirrored
for y0, y1, z0, z1 in ((-1.7, -0.95, 2.8, 3.4), (-0.2, 0.7, 3.7, 4.28), (0.1, 0.45, 3.45, 3.7), (1.1, 1.75, 2.6, 3.15)):
    blot(-1, y0, y1, z0, z1)

# ---- head: blunt and round, big eyes on the front corners, a smiling muzzle ----
A.bone('head', (0, -2.6, 3.2), (0, -4.6, 3.2))
A.b(-5.2, -2.6, -1.75, 1.75, 2.45, 4.65, 'N1', 'head')                     # skull
A.b(-5.2, -2.6, -1.75, 1.75, 1.45, 2.45, 'P1', 'head')                     # pale chin and throat
A.b(-4.85, -2.75, -1.3, 1.3, 4.65, 5.05, 'BT', 'head')                     # the dark back starts on the head
A.b(-4.85, -2.75, -1.3, 1.3, 1.1, 1.45, 'P4', 'head')                      # under the chin
A.b(-5.4, -5.2, -0.88, 0.88, 3.05, 4.4, 'N1', 'head')                      # round forehead between the eyes
A.s(-4.2, -2.75, 1.75, 2.0, 2.45, 4.25, 'N3', 'head')                      # cheek steps behind the eyes
A.s(-4.2, -2.75, 1.75, 2.0, 1.85, 2.45, 'P3', 'head')
A.b(-5.55, -5.2, -1.15, 1.15, 2.45, 3.05, 'N1', 'head')                    # muzzle: upper lip ...
A.b(-5.55, -5.2, -1.15, 1.15, 1.75, 2.45, 'P1', 'head')                    # ... and pale lower jaw
A.eyes(-5.2, 0.9, 3.1, w=0.85, h=1.0, bone='head', blush=None)             # big kind eyes on the front ...
A.eyes_side(1.75, -5.2, 3.1, d=0.85, h=1.0, bone='head')                   # ... wrapped round the corners
A.s(-5.25, -5.18, 1.2, 1.7, 2.6, 2.95, 'BL', 'head')                       # blush beside the muzzle
A.b(-5.6, -5.55, -0.7, 0.7, 2.39, 2.51, 'DK', 'head')                      # smile
A.s(-5.6, -5.55, 0.7, 0.9, 2.51, 2.65, 'DK', 'head')
A.b(-4.1, -3.5, 0.35, 0.9, 5.05, 5.1, 'N2', 'head')
blot(1, -3.8, -3.15, 3.65, 4.22, 2.0, 'head'); blot(-1, -3.65, -3.0, 2.7, 3.2, 2.0, 'head')

# ---- the tusk: from the left of the upper lip, straight ahead; square segments turned a little more each time read as a spiral ----
TX, TZ, Y0, Y1, NSEG = 0.55, 2.74, -5.4, -10.5, 8
for i in range(NSEG):
    ya = Y0 + (Y1 - Y0) * i / NSEG; yb = Y0 + (Y1 - Y0) * (i + 1) / NSEG
    w = 0.66 - 0.3 * i / (NSEG - 1)
    A.rb((TX, (ya + yb) / 2, TZ), (w, abs(yb - ya) + 0.08, w), 'TK' if i % 2 == 0 else 'TS', 'head', rot=(0, 12 + 22 * i, 0))
A.rb((TX, Y1 - 0.1, TZ), (0.3, 0.4, 0.3), 'GL', 'head', rot=(0, 12 + 22 * NSEG, 0))     # a small gleaming tip (Epic)

# ---- small upturned flippers ----
A.bone_lr('fin.%', (1.85, -2.0, 2.1), (2.8, -1.9, 2.45))
A.s(-2.5, -1.5, 1.7, 2.55, 1.75, 2.25, 'N3', 'fin.%')
A.s(-2.4, -1.6, 2.45, 2.85, 2.05, 2.75, 'N3', 'fin.%')

# ---- tail: three parts to a flat fluke ----
A.chain('tail', [(0, 2.0, 3.2), (0, 3.5, 3.25), (0, 4.6, 3.3), (0, 5.8, 3.3)])
A.b(2.0, 3.65, -1.4, 1.4, 2.45, 4.35, 'N1', 'tail1'); A.b(2.0, 3.65, -1.4, 1.4, 1.85, 2.45, 'P1', 'tail1')
A.b(2.1, 3.55, -1.0, 1.0, 4.35, 4.7, 'BT', 'tail1')
A.b(2.1, 3.3, -0.26, 0.26, 4.7, 4.92, 'BT', 'tail1')                       # the ridge runs on
blot(1, 2.35, 2.95, 3.3, 3.85, 1.38, 'tail1')
A.b(3.5, 4.75, -0.95, 0.95, 2.65, 3.95, 'N1', 'tail2')
A.b(3.6, 4.65, -0.65, 0.65, 3.95, 4.2, 'BT', 'tail2')
A.b(3.6, 4.65, -0.65, 0.65, 2.4, 2.65, 'P1', 'tail2')
A.b(4.55, 5.25, -0.7, 0.7, 2.95, 3.6, 'N1', 'tail3')                       # fluke: stem, a flat blade, swept-back lobes with dark tips
A.b(4.95, 5.6, -1.85, 1.85, 3.0, 3.55, 'N3', 'tail3')
A.s(5.2, 5.85, 0.7, 2.45, 3.02, 3.53, 'N3', 'tail3')
A.s(5.6, 6.05, 1.45, 2.5, 3.04, 3.51, 'BT', 'tail3')
globals().update(A.module())
