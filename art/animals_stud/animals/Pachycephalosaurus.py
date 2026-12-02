# Pachycephalosaurus: Traits: 1 a thick, tall, round bone dome on top of a big head, coral-red, curving up in thin steps like a bowl turned over, a lime brow between it and the eyes, the head held a little low; 2 a ring of spaced pale bony knobs on the skull round the back and sides, under the dome and short spikes on the snout; 3 a sturdy two-legged yellow-lime body with olive bands across the back and down the thighs, a cream chest and belly, short arms, a stiff tail held straight out.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Pachycephalosaurus', move='stride', rarity='Uncommon', title='Pachycephalosaurus', note='Late Cretaceous, about 70 to 66 million years ago')
A.tones('F', 'c8cc3a').tones('C', 'fff3c8').tones('D', 'e8503a')
A.pal(BD='5a5a22', KN='f6ecd0', IR='d9822b')
A.body(0.2, 3.2)

# ---- body: cream chest and belly climbing the flanks, three olive bands over the back ----
A.loaf(-1.3, 1.7, 1.35, 2.15, 4.25, 'F', belly_key='C1', front=0)
A.b(-1.6, -1.25, -0.9, 0.9, 2.35, 3.6, 'C1')                               # cream chest
A.b(-1.1, 1.5, -1.72, 1.72, 2.2, 2.8, 'C1')                                # the belly climbs the flanks
for y, w in ((-1.0, 0.45), (0.05, 0.55), (1.0, 0.35)):
    A.b(y, y + w, -1.72, 1.72, 3.3, 4.32, 'BD')                            # olive bands, uneven

# ---- legs: big thighs (a band runs down them), short shins, three-toed feet ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (1.1 * sx, 0.5, 2.9), (1.1 * sx, 0.5, 0.0))
    A.b(-0.4, 1.4, 0.65 * sx, 1.75 * sx, 1.65, 3.35, 'F1', b)              # thigh
    A.b(0.35, 0.8, 1.75 * sx, 1.82 * sx, 2.2, 3.35, 'BD', b)
    A.b(0.15, 0.9, 0.8 * sx, 1.5 * sx, 0.4, 1.7, 'F3', b)                  # shin
    A.b(-0.85, 1.05, 0.7 * sx, 1.6 * sx, 0.0, 0.4, 'F3', b)                # foot
    for cx in (0.85, 1.15, 1.45):
        A.b(-1.12, -0.8, (cx - 0.11) * sx, (cx + 0.11) * sx, 0.0, 0.28, 'CL', b)
    a = 'arm.' + s                                                         # short arms
    A.bone(a, (1.25 * sx, -1.0, 3.2), (1.35 * sx, -1.8, 2.7))
    A.b(-1.8, -0.9, 1.0 * sx, 1.45 * sx, 2.65, 3.15, 'F3', a)
    A.b(-2.05, -1.75, 1.05 * sx, 1.4 * sx, 2.5, 2.9, 'CL', a)

# ---- stiff tail held straight out ----
A.chain('tail', [(0, 1.6, 3.3), (0, 3.0, 3.35), (0, 4.2, 3.45), (0, 5.2, 3.55)])
A.b(1.5, 3.05, -0.85, 0.85, 2.65, 3.9, 'F1', 'tail1')
A.b(1.7, 2.9, -0.6, 0.6, 2.45, 2.65, 'C1', 'tail1')
A.b(3.0, 4.25, -0.58, 0.58, 2.9, 3.8, 'F1', 'tail2')
A.b(4.2, 5.25, -0.35, 0.35, 3.15, 3.75, 'F3', 'tail3')
A.b(2.2, 2.6, -0.92, 0.92, 3.2, 3.97, 'BD', 'tail1')
A.b(3.5, 3.85, -0.65, 0.65, 3.3, 3.87, 'BD', 'tail2')

# ---- short neck and a big head held a little low ----
A.bone('neck1', (0, -1.15, 3.8), (0, -1.9, 4.5))
A.limb((0, -0.9, 3.55), (0, -2.1, 4.65), 1.5, 1.4, 'F1', 'neck1')
A.bone('head', (0, -1.9, 4.5), (0, -1.9, 5.9), 'neck1')
A.tilt((0, -1.9, 4.5), 8)
A.b(-3.5, -1.15, -1.35, 1.35, 3.4, 5.0, 'F1', 'head')                      # skull: a lime brow between the eyes and the dome
A.s(-3.2, -1.5, 1.35, 1.47, 3.5, 4.1, 'F3', 'head')                        # cheeks
A.b(-4.25, -3.5, -0.8, 0.8, 3.45, 4.15, 'F1', 'head')                      # snout
A.b(-4.4, -4.2, -0.6, 0.6, 3.45, 3.95, 'BD', 'head')                       # small dark beak
A.s(-4.2, -3.5, 0.8, 0.85, 3.58, 3.68, 'MO', 'head')                       # mouth line
A.eyes_side(1.35, -3.58, 4.15, d=0.7, h=0.7, iris='IR', shine=False)       # eyes on the sides ...
A.eyes(-3.5, 0.6, 4.15, w=0.75, h=0.7, iris='IR', blush=None)              # ... wrapping round to the front
# the dome: the top of the skull itself, as wide as the head at its base and rising in four steps (a low rounded dome,
# not a block: a block with upright sides read as a hat)
A.b(-3.5, -1.2, -1.25, 1.25, 4.95, 5.45, 'D1', 'head')
A.b(-3.3, -1.45, -1.0, 1.0, 5.4, 5.85, 'D1', 'head')
A.b(-3.05, -1.7, -0.72, 0.72, 5.8, 6.1, 'D2', 'head')
A.b(-2.8, -1.95, -0.42, 0.42, 6.05, 6.22, 'D2', 'head')
A.s(-3.2, -1.5, 1.25, 1.37, 4.98, 5.3, 'D3', 'head')                       # its sides come out to the skull's sides
A.b(-3.6, -3.45, -0.5, 0.5, 4.55, 5.2, 'D1', 'head')                       # the bone comes down the forehead between the eyes
A.b(-4.05, -3.8, -0.14, 0.14, 4.18, 4.6, 'KN', 'head')                     # short spikes on top of the snout
A.s(-3.85, -3.55, 0.45, 0.72, 4.1, 4.38, 'KN', 'head')
for x, w in ((-0.75, 0.22), (0.0, 0.18), (0.75, 0.22)):
    A.b(-1.2, -0.8, x - w, x + w, 4.2, 4.65, 'KN', 'head')                 # knobs on the back of the skull, under the dome ...
A.s(-1.6, -1.15, 1.3, 1.72, 4.25, 4.75, 'KN', 'head')                      # ... at its back corners ...
A.s(-2.45, -2.05, 1.3, 1.62, 4.45, 4.85, 'KN', 'head')                     # ... and along its sides
A.untilt()
globals().update(A.module())
