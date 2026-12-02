# Parasaurolophus: Traits: 1 a long hollow tube crest growing out of the top of the head and curving up and back over the neck, twice as long as the head, striped coral with glossy yellow rings; 2 a flat yellow duck bill, a little open as if calling; 3 a heavy plum body on four legs (thick hind legs, short front legs, low shoulders), a deep tail held straight out, dark plum bands across the back, cream belly and chest.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Parasaurolophus', move='trot', rarity='Rare', title='Parasaurolophus', note='Late Cretaceous, about 76.5 to 73 million years ago')
A.tones('F', '8a5fc0').tones('C', 'f3ead8').tones('K', 'ff6a5a').tones('Y', 'ffd23a')
A.pal(BD='5c3980', RG='ffd23a', IR='f0b030', CL='f4ecd6', MO='6e2440')
A.smooth('RG')                                                             # Rare: the crest rings are a second, glossy material
A.body(0.4, 3.8)

# ---- heavy body: high hips, lower shoulders (the front legs are shorter), cream belly climbing the flanks ----
A.loaf(-1.4, 2.1, 1.6, 2.4, 5.4, 'F', belly_key='C1', cap2=0.3, front=0)
A.b(-3.0, -1.2, -1.35, 1.35, 1.75, 4.35, 'F1')                             # shoulders
A.b(-2.7, -1.45, -0.95, 0.95, 4.35, 4.6, 'F2')
A.b(-2.75, -1.3, -1.0, 1.0, 1.5, 1.75, 'C1')                               # cream under the chest ...
A.b(-3.1, -3.0, -0.9, 0.9, 1.85, 3.6, 'C1')                                # ... and on its front
A.b(-2.85, -1.3, -1.42, 1.42, 1.7, 2.35, 'C1')                             # the cream climbs the flanks
A.b(-1.1, 1.8, -1.97, 1.97, 2.45, 3.1, 'C1')
for y, w in ((-1.05, 0.55), (0.65, 0.45)):                                 # dark plum bands over the back
    A.b(y, y + w, -1.97, 1.97, 4.0, 5.47, 'BD')
    A.b(y, y + w, -0.77, 0.77, 5.4, 5.77, 'BD')

# ---- legs: thick hind legs with hoofed toes, short front legs ----
for sx, s in ((1, 'L'), (-1, 'R')):
    h = 'hind.' + s
    A.bone(h, (1.6 * sx, 0.95, 4.0), (1.6 * sx, 0.95, 0.0))
    A.b(-0.15, 2.05, 1.15 * sx, 2.1 * sx, 2.2, 4.9, 'F1', h)               # thigh
    A.b(0.15, 1.75, 2.1 * sx, 2.2 * sx, 2.6, 4.5, 'F3', h)
    A.b(0.65, 1.1, 2.2 * sx, 2.27 * sx, 3.4, 4.55, 'BD', h)                # the back band runs on down the thigh
    A.b(0.45, 1.5, 1.3 * sx, 2.0 * sx, 0.45, 2.25, 'F3', h)                # shin
    A.b(0.0, 1.75, 1.2 * sx, 2.1 * sx, 0.0, 0.45, 'F3', h)                 # foot
    for cx in (1.35, 1.65, 1.95):
        A.b(-0.3, 0.05, (cx - 0.12) * sx, (cx + 0.12) * sx, 0.0, 0.3, 'CL', h)
    b = 'leg.' + s
    A.bone(b, (1.15 * sx, -2.0, 3.2), (1.15 * sx, -2.0, 0.0))
    A.b(-2.5, -1.5, 0.75 * sx, 1.55 * sx, 1.55, 3.5, 'F1', b)              # upper arm
    A.b(-2.35, -1.65, 0.85 * sx, 1.45 * sx, 0.35, 1.6, 'F3', b)            # forearm
    A.b(-2.55, -1.45, 0.78 * sx, 1.52 * sx, 0.0, 0.38, 'F3', b)            # hand
    A.b(-2.75, -2.5, 0.92 * sx, 1.38 * sx, 0.0, 0.25, 'CL', b)             # hoof nail

# ---- thick neck, cream throat that stops short of the jaw ----
A.bone('neck1', (0, -2.4, 3.8), (0, -3.85, 5.85))
A.limb((0, -2.1, 3.4), (0, -4.0, 6.05), 1.8, 1.75, 'F1', 'neck1')
A.limb((0, -2.65, 3.0), (0, -3.79, 4.6), 1.2, 0.5, 'C1', 'neck1')

# ---- head: big skull with eyes on its corners, a narrower snout, a broad flat duck bill ----
A.bone('head', (0, -3.85, 5.85), (0, -3.85, 7.3), 'neck1')
A.b(-5.35, -3.45, -1.3, 1.3, 5.4, 7.2, 'F1', 'head')                       # skull
A.b(-5.1, -3.7, -0.95, 0.95, 7.2, 7.35, 'F2', 'head')
A.b(-6.35, -5.35, -0.7, 0.7, 5.5, 6.6, 'F1', 'head')                       # snout
A.b(-6.9, -6.05, -1.08, 1.08, 5.42, 6.0, 'Y1', 'head')                     # flat yellow duck bill, wider than the snout
A.s(-6.3, -5.8, 0.7, 0.75, 6.12, 6.38, 'DK', 'head')                       # nostrils
A.b(-6.65, -5.2, -0.58, 0.58, 5.18, 5.45, 'MO', 'head')                    # inside of the mouth
A.eyes_side(1.3, -5.43, 6.1, d=0.8, h=0.8, iris='IR', shine=False)         # eyes on the sides ...
A.eyes(-5.35, 0.72, 6.1, w=0.58, h=0.8, iris='IR', blush=None)             # ... wrapping round to the front
A.bone('jaw', (0, -5.0, 5.42), (0, -6.8, 5.2), 'head')
A.tilt((0, -5.0, 5.42), 10)                                                # the bill a little open: calling
A.b(-6.8, -5.0, -0.85, 0.85, 5.0, 5.4, 'Y3', 'jaw')
A.untilt()

# ---- the crest: a tube out of the forehead, up and back over the neck, coral with yellow rings ----
P = [(0, -5.3, 6.85), (0, -4.1, 7.55), (0, -2.6, 8.2), (0, -1.1, 8.6), (0, 0.3, 8.75)]


def at(s):
    """the point at distance s along the crest line"""
    for i in range(len(P) - 1):
        L = math.dist(P[i], P[i + 1])
        if s <= L or i == len(P) - 2:
            return tuple(P[i][k] + (P[i + 1][k] - P[i][k]) * s / L for k in range(3))
        s -= L


cut = (0.0, 1.25, 1.7, 2.5, 2.95, 3.75, 4.2, 5.0, 5.45, 5.95)
for i in range(len(cut) - 1):
    ring = i % 2 == 1
    A.limb(at(cut[i]), at(cut[i + 1]), 1.0 if ring else 0.9, 1.0 if ring else 0.9, 'RG' if ring else 'K1', 'head', extend=0.0 if ring else 0.06)
A.limb(at(5.9), at(6.2), 0.66, 0.66, 'K3', 'head')                         # the closed, rounded end

# ---- deep tail held straight out, cream underneath, two bands ----
A.chain('tail', [(0, 2.2, 4.3), (0, 3.6, 4.15), (0, 4.8, 4.0), (0, 5.8, 3.85)])
A.b(2.0, 3.65, -1.25, 1.25, 3.2, 5.2, 'F1', 'tail1')
A.b(2.3, 3.4, -0.85, 0.85, 5.2, 5.45, 'F2', 'tail1')
A.b(2.2, 3.5, -0.95, 0.95, 2.95, 3.2, 'C1', 'tail1')
A.b(3.6, 4.85, -0.85, 0.85, 3.4, 4.8, 'F1', 'tail2')
A.b(3.8, 4.65, -0.55, 0.55, 3.2, 3.4, 'C1', 'tail2')
A.b(4.8, 5.85, -0.5, 0.5, 3.55, 4.35, 'F3', 'tail3')
A.b(2.7, 3.15, -1.32, 1.32, 4.3, 5.52, 'BD', 'tail1')
A.b(4.1, 4.45, -0.92, 0.92, 4.0, 4.87, 'BD', 'tail2')
globals().update(A.module())
