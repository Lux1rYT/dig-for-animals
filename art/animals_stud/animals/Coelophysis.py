# Coelophysis: slender early biped hunter. Traits: whip-thin body with a long S-curved neck and a very long stiff tail held straight out (half the length); a long, narrow, low head with a long row of small white teeth along the jaw line, the jaw a little open, big forward-set dark eyes framed by yellow rings, showing on the side and head-on; small three-fingered grasping hands, one reaching forward; long thin hind legs with three-toed feet; slate blue-grey back with dark navy tiger stripes across the back, thighs and tail, cream belly and throat.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Coelophysis', move='stride', rarity='Uncommon', title='Coelophysis', note='Late Triassic, about 215 to 201 million years ago')
A.tones('F', '5f7488').tones('C', 'f1e6cc').pal(SP='2e3a4e', ER='e8c43a', CL='f4ecd6', TG='fffaf0', MO='c8505a')
A.body(0.1, 3.6)

# ---- slim body: slate back, cream belly and chest, navy tiger stripes over the back ----
A.b(-1.3, 1.5, -0.68, 0.68, 2.95, 4.05, 'F1')
A.b(-1.55, 1.25, -0.5, 0.5, 2.7, 3.25, 'C1')                               # cream belly and chest
for y, w in ((-0.65, 0.42), (0.55, 0.34)):
    A.b(y, y + w, -0.74, 0.74, 3.3, 4.11, 'SP')                            # tiger stripes

# ---- long thin legs with three-toed feet ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (0.9 * sx, 0.55, 3.45), (0.9 * sx, 0.55, 0.0))
    A.b(-0.05, 1.15, 0.55 * sx, 1.25 * sx, 2.15, 3.75, 'F1', b)            # thigh
    A.b(0.45, 0.85, 1.25 * sx, 1.3 * sx, 2.45, 3.75, 'SP', b)              # the back stripe runs on down the thigh
    A.b(0.5, 0.95, 0.7 * sx, 1.1 * sx, 0.18, 2.2, 'F3', b)                 # shin
    for x0, x1, y0 in ((0.62, 0.76, -0.25), (0.83, 0.97, -0.5), (1.04, 1.18, -0.3)):
        A.b(y0, 0.95, x0 * sx, x1 * sx, 0.0, 0.2, 'F4', b)                 # three toes ...
        A.b(y0 - 0.17, y0, (x0 + 0.02) * sx, (x1 - 0.02) * sx, 0.0, 0.15, 'CL', b)   # ... with claws

# ---- small arms with three-fingered grasping hands: the left one reaches forward ----
for sx, s, hand in ((1, 'L', (0.84, -2.2, 3.35)), (-1, 'R', (-0.78, -1.95, 2.95))):
    a = 'arm.' + s
    A.bone(a, (0.62 * sx, -1.05, 3.55), hand)
    A.limb((0.7 * sx, -1.0, 3.6), hand, 0.26, 0.3, 'F3', a, extend=0.15)
    for fx in (0.66, 0.76, 0.86):
        A.b(hand[1] - 0.2, hand[1] + 0.02, (fx - 0.035) * sx, (fx + 0.035) * sx, hand[2] - 0.33, hand[2] + 0.02, 'CL', a)

# ---- long thin S-neck: low out of the chest, up, then forward to the head; cream throat ----
N = [(0, -1.1, 3.85), (0, -2.05, 4.25), (0, -2.5, 5.15), (0, -3.1, 5.55)]
A.chain('neck', N)
for i, (w, d) in enumerate(((0.7, 0.75), (0.62, 0.68), (0.56, 0.62))):
    A.limb(N[i], N[i + 1], w, d, 'F1', 'neck%d' % (i + 1), extend=0.45)
A.limb((0, -1.2, 3.55), (0, -2.15, 3.95), 0.5, 0.3, 'C1', 'neck1', extend=0.3)
A.limb((0, -2.25, 4.1), (0, -2.75, 5.05), 0.45, 0.28, 'C1', 'neck2', extend=0.3)

# ---- long, narrow, low head: a row of small teeth, the jaw a little open, big eyes in yellow rings ----
A.bone('head', (0, -3.1, 5.55), (0, -3.1, 6.35), 'neck3')
A.tilt((0, -3.1, 5.55), -5)                                                # head raised a little: alert
A.b(-4.35, -2.95, -0.75, 0.75, 5.3, 6.1, 'F1', 'head')                     # skull, widest at the eyes
A.b(-4.2, -3.1, -0.45, 0.45, 6.1, 6.22, 'F2', 'head')
A.b(-5.95, -4.35, -0.34, 0.34, 5.33, 5.8, 'F1', 'head')                    # long low snout
for y in (-5.8, -5.48, -5.16, -4.84, -4.52):
    A.s(y, y + 0.16, 0.3, 0.38, 5.12, 5.36, 'TG', 'head')                  # a long row of small teeth
A.s(-4.4, -3.2, 0.36, 0.8, 5.31, 6.05, 'ER', 'head')                      # yellow eye rings sunk into the skull's front corners ...
A.eyes_side(0.8, -4.4, 5.44, d=0.95, h=0.5, iris=None)                     # ... big dark eyes on the sides ...
A.eyes(-4.4, 0.48, 5.44, w=0.4, h=0.5, style='dot', blush=None)            # ... wrapping round the corner, so two eyes show head-on
A.bone('jaw', A.tp((0, -3.25, 5.3)), A.tp((0, -5.75, 5.15)), 'head')
A.tilt((0, -3.25, 5.3), 16)                                                # the jaw a little open
A.b(-5.75, -3.25, -0.31, 0.31, 5.07, 5.33, 'C1', 'jaw')                    # cream lower jaw
A.b(-5.6, -3.4, -0.22, 0.22, 5.33, 5.38, 'MO', 'jaw')                      # mouth
A.untilt(); A.untilt()

# ---- very long thin stiff tail held straight out, the tip lifting a little ----
A.chain('tail', [(0, 1.5, 3.7), (0, 3.1, 3.75), (0, 4.7, 3.8), (0, 6.0, 3.92), (0, 7.0, 4.08)])
for bn, y0, y1, hw, z0, z1, k in (('tail1', 1.45, 3.1, 0.52, 3.2, 4.05, 'F1'), ('tail2', 3.1, 4.7, 0.36, 3.38, 3.98, 'F1'),
                                   ('tail3', 4.7, 6.0, 0.24, 3.6, 4.0, 'F3'), ('tail4', 6.0, 7.0, 0.15, 3.82, 4.08, 'F3')):
    A.b(y0, y1, -hw, hw, z0, z1, k, bn)
for bn, y, w, hw, zm, zt in (('tail1', 1.9, 0.36, 0.52, 3.55, 4.05), ('tail1', 2.6, 0.28, 0.52, 3.55, 4.05),
                             ('tail2', 3.6, 0.3, 0.36, 3.62, 3.98), ('tail3', 5.1, 0.26, 0.24, 3.78, 4.0)):
    A.b(y, y + w, -hw - 0.04, hw + 0.04, zm, zt + 0.04, 'SP', bn)          # tiger stripes round the tail
globals().update(A.module())
