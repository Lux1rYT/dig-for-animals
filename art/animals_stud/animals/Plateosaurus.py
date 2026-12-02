# Plateosaurus: Traits: 1 a long neck rising steeply from a bulky body to a small head, the animal standing on two strong hind legs with the head raised to browse; 2 short strong arms held in front of the chest with grasping clawed hands, the palms facing each other and a bigger thumb claw on top (it did not walk on its hands), the left hand reaching a little higher; 3 a long heavy tail held straight out; steel blue with darker saddle bands over the back, neck, thighs and tail, a cream throat, chest and belly.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Plateosaurus', move='stride', rarity='Uncommon', title='Plateosaurus', note='Late Triassic, about 214 to 204 million years ago')
A.tones('F', '4f7fc0').tones('C', 'f2ead2').pal(BD='2f4f8a', IR='f2a33a', CL='f6eeda', MO='c8505a')
A.body(0.2, 3.75)

# ---- bulky body: cream chest and belly climbing the flanks, three uneven saddle bands over the back ----
A.loaf(-2.0, 2.0, 1.6, 2.1, 5.2, 'F', belly_key='C1', front=0)
A.b(-2.3, -1.95, -1.2, 1.2, 2.35, 4.15, 'C1')                              # cream chest
A.b(-1.7, 1.7, -1.96, 1.96, 2.25, 3.1, 'C1')                               # the belly climbs the flanks
for y, w in ((-0.95, 0.5), (0.1, 0.7), (1.3, 0.45)):
    A.b(y, y + w, -1.96, 1.96, 3.85, 5.26, 'BD')                           # saddle bands

# ---- two strong hind legs: big thigh (the middle band runs down it), short shin, long three-toed foot ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (1.5 * sx, 0.5, 3.65), (1.5 * sx, 0.5, 0.0))
    A.b(-0.6, 1.6, 1.0 * sx, 2.05 * sx, 1.75, 4.4, 'F1', b)                # thigh
    A.b(-0.3, 1.3, 1.2 * sx, 1.92 * sx, 4.4, 4.6, 'F2', b)
    A.b(0.15, 0.75, 2.05 * sx, 2.12 * sx, 2.45, 4.4, 'BD', b)              # band down the thigh
    A.b(0.25, 1.3, 1.1 * sx, 1.95 * sx, 0.45, 1.8, 'F3', b)                # shin
    A.b(-1.05, 1.4, 0.95 * sx, 2.05 * sx, 0.0, 0.5, 'F3', b)               # foot
    for cx in (1.13, 1.5, 1.87):
        A.b(-1.4, -1.0, (cx - 0.14) * sx, (cx + 0.14) * sx, 0.0, 0.34, 'CL', b)   # toe claws

# ---- short strong arms held in front of the cream chest: each hand is an upright slab (the palms face each other) with
#      two finger claws and a bigger thumb claw on top; the left hand reaches a little higher ----
for sx, s, hand in ((1, 'L', (0.85, -3.3, 3.6)), (-1, 'R', (-0.85, -3.1, 3.15))):
    a = 'arm.' + s
    hx, hy, hz = hand
    A.bone(a, (1.55 * sx, -1.7, 3.65), hand)
    A.limb((1.55 * sx, -1.65, 3.7), hand, 0.62, 0.68, 'F3', a, extend=0.3)
    A.b(hy - 0.55, hy + 0.2, hx - 0.28, hx + 0.28, hz - 0.5, hz + 0.45, 'F1', a)           # hand
    for dz in (-0.42, -0.06):
        A.b(hy - 0.9, hy - 0.5, hx - 0.14, hx + 0.14, hz + dz, hz + dz + 0.26, 'CL', a)    # finger claws
    A.rb((hx - 0.08 * sx, hy - 0.78, hz + 0.62), (0.38, 0.75, 0.36), 'CL', a, rot=(-28, 0, 0))           # the bigger thumb claw, pointing up and forward


# ---- long neck: two bones rising steeply, cream throat (seen from the front and the side), saddle bands on the back ----
def nk(a, c, w, d, key, bone, off=0.0, t0=0.0, t1=1.0, ext=0.0):
    L = math.dist(a, c); n = (0, (c[2] - a[2]) / L, -(c[1] - a[1]) / L)    # toward the back of the neck
    p = lambda t: tuple(a[i] + (c[i] - a[i]) * t + n[i] * off for i in range(3))
    A.limb(p(t0), p(t1), w, d, key, bone, ext)

N = [(0, -1.5, 4.25), (0, -2.6, 6.3), (0, -3.2, 8.2)]
A.chain('neck', N)
for i, (w, d, ext, bands) in enumerate(((1.55, 1.65, 0.7, ((0.42, 0.66),)), (1.15, 1.25, 0.5, ((0.3, 0.54),)))):
    bn = 'neck%d' % (i + 1)
    nk(N[i], N[i + 1], w, d, 'F1', bn, ext=ext)
    nk(N[i], N[i + 1], w + 0.1, d * 0.32, 'C1', bn, off=-d * 0.34 - 0.05, ext=ext)       # throat
    for t0, t1 in bands:
        nk(N[i], N[i + 1], w + 0.12, d / 2 + 0.1, 'BD', bn, off=d / 4 + 0.03, t0=t0, t1=t1)

# ---- small head, raised to browse: eyes on bulges at the front corners (seen head-on and from the side), cream lower jaw a little open ----
A.bone('head', N[2], (0, -3.2, 9.3), 'neck2')
A.tilt(N[2], -8)
A.b(-4.7, -2.8, -0.9, 0.9, 7.75, 9.15, 'F1', 'head')                       # skull
A.b(-4.45, -3.05, -0.6, 0.6, 9.15, 9.3, 'F2', 'head')
A.s(-4.76, -3.7, 0.5, 1.2, 8.25, 9.1, 'F1', 'head')                        # eye bulges
A.b(-5.95, -4.7, -0.55, 0.55, 7.75, 8.65, 'F1', 'head')                    # snout
A.s(-5.9, -5.7, 0.2, 0.42, 8.65, 8.7, 'DK', 'head')                        # nostrils
A.eyes_side(1.2, -4.7, 8.35, d=0.8, h=0.65, iris='IR')
A.eyes(-4.76, 0.56, 8.35, w=0.62, h=0.65, iris='IR', blush=None)
A.b(-5.85, -4.55, -0.45, 0.45, 7.69, 7.75, 'MO', 'head')                   # palate
A.bone('jaw', A.tp((0, -4.4, 7.75)), A.tp((0, -5.85, 7.65)), 'head')
A.tilt((0, -4.4, 7.75), 10)
A.b(-5.88, -4.4, -0.5, 0.5, 7.42, 7.75, 'C1', 'jaw')                       # lower jaw
A.untilt(); A.untilt()

# ---- long heavy tail held straight out: cream underside, saddle bands ----
A.chain('tail', [(0, 2.0, 3.85), (0, 3.4, 3.9), (0, 4.6, 3.95), (0, 5.6, 4.03), (0, 6.4, 4.11)])
A.b(1.95, 3.45, -1.15, 1.15, 2.8, 4.8, 'F1', 'tail1')
A.b(2.2, 3.3, -0.8, 0.8, 2.55, 2.8, 'C1', 'tail1')
A.b(3.4, 4.65, -0.82, 0.82, 3.15, 4.63, 'F1', 'tail2')
A.b(3.6, 4.5, -0.5, 0.5, 2.95, 3.15, 'C1', 'tail2')
A.b(4.6, 5.65, -0.56, 0.56, 3.47, 4.49, 'F1', 'tail3')
A.b(5.6, 6.45, -0.33, 0.33, 3.75, 4.35, 'F3', 'tail4')
for bn, y, w, hw, z0, z1 in (('tail1', 2.5, 0.5, 1.15, 3.8, 4.8), ('tail2', 3.8, 0.42, 0.82, 3.9, 4.63), ('tail3', 4.95, 0.4, 0.56, 4.0, 4.49)):
    A.b(y, y + w, -hw - 0.06, hw + 0.06, z0, z1 + 0.06, 'BD', bn)
globals().update(A.module())
