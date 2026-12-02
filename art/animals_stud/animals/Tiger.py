# Tiger: Traits: 1 six wide black stripes wrapping the back and flanks, uneven in spacing, width and length, tapering down the flanks; 2 a white cheek ruff, muzzle, chest and belly, round ears with a white spot on the back, a pink nose; 3 a long thin striped tail held in an S with a black tip. Heavy head and paws; Epic: glowing amber eyes.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Tiger', move='trot', rarity='Epic', title='Tiger', note='')
A.tones('T', 'f28a2e').tones('C', 'fff3e0').pal(SP='2b2430', NS='ff8fa8', MO='7a2232', TN='ff8fa8').glows(GI='ffb52e')
A.smooth('SP', 'C3', 'TN')
A.body(0.0, 2.6)

# ---- heavy legs and big paws
A.legs('leg.%', 1.05, -1.95, 2.3, w=1.15, d=1.15, key='T1', paw='T3', paw_h=0.5, toes=3, grow=0.18, fwd=0.3)
A.legs('hind.%', 1.05, 2.15, 2.3, w=1.15, d=1.15, key='T1', paw='T3', paw_h=0.5, toes=3, grow=0.18, fwd=0.3)

# ---- long low torso: white chest and a white belly that shows on the flanks
A.loaf(-2.8, 2.9, 1.45, 1.9, 4.3, 'T', belly_key='C1', front=0)
A.s(-1.35, 1.6, 1.4, 1.78, 1.95, 2.75, 'C1')                               # white belly, seen from the side
A.b(-3.15, -2.75, -1.05, 1.05, 2.3, 3.7, 'C1')                             # white chest
A.s(1.2, 3.05, 1.45, 1.8, 2.0, 3.45, 'T3', 'hind.%')                       # haunch
# stripes: (front edge, width, bottom of the wide part, narrow tip below it or None)
for (y, w, zm, tip) in ((-2.4, 0.5, 3.3, (0.06, 0.4, 2.92)), (-1.35, 0.7, 3.12, (0.2, 0.42, 2.78)), (-0.6, 0.45, 3.45, None),
                        (0.3, 0.62, 3.2, (0.14, 0.42, 2.8)), (1.3, 0.5, 3.36, (0.06, 0.4, 3.0)), (2.25, 0.6, 2.95, None)):
    A.b(y, y + w, -1.83, 1.83, zm, 4.05, 'SP')                             # down both flanks ...
    A.b(y, y + w, -1.05, 1.05, 3.9, 4.35, 'SP')                            # ... and over the back
    if tip: A.b(y + tip[0], y + tip[0] + tip[1], -1.83, 1.83, tip[2], zm + 0.05, 'SP')

# ---- a strong head: broad face, white ruff and muzzle, pink nose, forehead and cheek stripes
A.bone('head', (0, -2.4, 3.9), (0, -2.4, 5.5))
A.b(-2.7, -1.8, -1.2, 1.2, 3.0, 4.6, 'T1', 'head')                         # neck
A.loaf(-5.0, -2.2, 1.8, 3.2, 6.2, 'T', bone='head', front=0, side=0, belly_key='C1')
A.s(-4.75, -2.9, 1.8, 2.1, 3.1, 4.6, 'C1', 'head')                         # white cheek ruff
A.s(-4.45, -2.9, 2.1, 2.35, 3.2, 4.2, 'C1', 'head')
A.s(-3.7, -2.9, 2.35, 2.4, 3.55, 3.95, 'SP', 'head')                       # a stripe entering the ruff from behind
A.s(-3.75, -2.35, 1.8, 1.85, 4.95, 5.4, 'SP', 'head')                      # stripes sweeping back from the eyes
A.s(-3.3, -2.35, 1.8, 1.85, 5.5, 5.8, 'SP', 'head')
A.b(-5.6, -4.95, -0.95, 0.95, 3.7, 4.45, 'C1', 'head')                     # white muzzle
A.b(-5.45, -4.95, -0.38, 0.38, 4.45, 4.85, 'T1', 'head')                   # bridge of the nose
A.b(-5.75, -5.55, -0.4, 0.4, 4.05, 4.42, 'NS', 'head')                     # pink nose
A.b(-5.5, -4.9, -0.7, 0.7, 3.3, 3.72, 'MO', 'head')                        # open mouth ...
A.s(-5.62, -5.42, 0.4, 0.66, 3.38, 3.75, 'TG', 'head')                     # ... two small fangs
A.bone('jaw', (0, -4.75, 3.6), (0, -5.5, 3.35), 'head')
A.tilt((0, -4.75, 3.6), 22)                                                # the jaw hangs open
A.b(-5.5, -4.7, -0.8, 0.8, 3.2, 3.6, 'C3', 'jaw')                          # white chin
A.b(-5.3, -4.85, -0.42, 0.42, 3.6, 3.74, 'TN', 'jaw')                      # tongue
A.untilt()
A.eyes(-5.0, 0.42, 4.5, w=0.95, h=1.0, iris='GI', blush=None)
A.b(-5.04, -4.98, -0.2, 0.2, 5.15, 5.85, 'SP', 'head')                     # forehead marks
A.s(-5.04, -4.98, 0.55, 0.95, 5.58, 5.85, 'SP', 'head')
for sx, s in ((1, 'L'), (-1, 'R')):                                        # round ears: white inside, black back with a white spot
    e = 'ear.' + s
    A.bone(e, (1.3 * sx, -3.3, 5.9), (1.3 * sx, -3.3, 6.9), 'head')
    A.b(-3.6, -3.1, 0.75 * sx, 1.85 * sx, 5.85, 6.5, 'T1', e)
    A.b(-3.6, -3.1, 0.95 * sx, 1.65 * sx, 6.5, 6.85, 'T1', e)
    A.b(-3.65, -3.6, 1.0 * sx, 1.6 * sx, 6.0, 6.5, 'C1', e)
    A.b(-3.15, -2.95, 0.98 * sx, 1.62 * sx, 5.9, 6.8, 'SP', e)
    A.b(-2.95, -2.9, 1.08 * sx, 1.52 * sx, 6.12, 6.55, 'C1', e)

# ---- long thin tail held in an S: back and down, up, forward, up and back; black bands and a black tip
P = [(0, 3.0, 3.7), (0, 4.5, 3.2), (0, 5.4, 4.3), (0, 4.9, 5.4), (0, 5.5, 6.4)]
W = (0.62, 0.58, 0.55, 0.52)
A.chain('tail', P)
def at(i, f): return tuple(P[i][k] + (P[i + 1][k] - P[i][k]) * f for k in range(3))
for i in range(4):
    A.limb(P[i], P[i + 1], W[i], W[i], 'T1', 'tail%d' % (i + 1), extend=0.3)
for (i, f0, f1) in ((0, 0.5, 0.82), (1, 0.32, 0.68), (2, 0.38, 0.78)):
    A.limb(at(i, f0), at(i, f1), W[i] + 0.1, W[i] + 0.1, 'SP', 'tail%d' % (i + 1))
A.limb(at(3, 0.55), P[4], W[3] + 0.1, W[3] + 0.1, 'SP', 'tail4', extend=0.35)
globals().update(A.module())
