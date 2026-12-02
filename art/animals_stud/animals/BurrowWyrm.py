# Burrow Wyrm (monster, showpiece, the digging one): a colossal armoured worm that bursts out of a dirt mound, arches across and turns its head to the front. Traits: purple body in segments with gold armour rings and crystal spikes with glowing tips, a round mouth ringed with teeth and four gold mandibles around a glowing throat, glowing eye dots, rocks thrown up round the mound, and its tail tip poking out of a second mound seen through the arch.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('BurrowWyrm', move='slither', tier='showpiece', rarity='Secret', title='Burrow Wyrm')
A.tones('P', '6a45a8').tones('G', 'f2a23a').tones('D', '9a6a3e').pal(RK='8d8a94', RK2='6e6b76', TG='fffaf0', MO='3a1030', X1='c9f6ff').glows(GL='ff4d92', CY='7ff0ff')
A.smooth('X1')
A.body(2.0, 0.6)
def sub(a, b): return tuple(a[i] - b[i] for i in range(3))
def add(a, b, k=1.0): return tuple(a[i] + b[i] * k for i in range(3))
def dot(a, b): return sum(a[i] * b[i] for i in range(3))
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def unit(v):
    L = math.sqrt(dot(v, v)); return tuple(c / L for c in v)
# the body's path: up out of the mound on the right, over, down on the left, head turning to the front
pts = [(8.0, 2.0, 1.3), (7.5, 1.7, 5.0), (5.6, 1.1, 8.9), (2.4, 0.6, 11.5), (-1.3, 0.2, 12.0), (-4.5, -0.6, 10.5), (-6.3, -2.2, 7.8), (-6.6, -4.7, 5.4)]
mid = (0.5, 0.5, 3.0)                                                       # the inside of the arch: spikes point away from it
A.chain('seg', pts)
for i in range(len(pts) - 1):
    a, b = pts[i], pts[i + 1]; d = unit(sub(b, a)); bn = 'seg%d' % (i + 1)
    A.limb(a, b, 4.2, 4.2, 'P1' if i % 2 == 0 else 'P3', bn, extend=0.7)                       # body segment
    if i > 0:
        A.limb(add(a, d, -0.6), add(a, d, 0.6), 5.0, 5.0, 'G1', bn)                             # armour ring at the joint
        r = sub(a, mid); n = unit(sub(r, tuple(c * dot(r, d) for c in d)))
        A.spike(add(a, n, 2.3), n, 2.4, 1.05, 'X1', 'CY', bn)                                   # crystal spike, glowing tip
# the mound it bursts out of, and the rocks it threw up
A.b(-1.4, 5.4, 4.6, 11.4, 0.0, 1.1, 'D1'); A.b(-0.6, 4.6, 5.4, 10.6, 1.1, 1.9, 'D2'); A.b(-2.0, 6.0, 5.9, 10.1, 0.0, 0.6, 'D3')
for (x, y, s, k) in ((4.4, -1.6, 1.3, 'RK'), (11.6, 4.2, 1.0, 'RK2'), (11.8, 0.2, 0.9, 'RK'), (5.0, 5.6, 0.9, 'RK2'), (8.4, -2.3, 0.8, 'RK')):
    A.b(y - s / 2, y + s / 2, x - s / 2, x + s / 2, 0.0, s * 0.8, k)
# head: the last stretch, wider, with the mouth on its end
p, q = pts[-2], pts[-1]; d = unit(sub(q, p)); u = unit(cross(d, (0.0, 0.0, 1.0))); v = cross(d, u)
A.bone('head', q, add(q, d, 2.6), 'seg7')
A.limb(add(q, d, -0.6), add(q, d, 2.6), 5.4, 5.4, 'P1', 'head')
A.limb(add(q, d, 1.9), add(q, d, 2.9), 5.9, 5.9, 'G1', 'head')                                  # gold lip ring
E = add(q, d, 2.9)
A.limb(add(E, d, -0.1), add(E, d, 0.12), 4.4, 4.4, 'MO', 'head')                                # the mouth
A.limb(add(E, d, 0.1), add(E, d, 0.3), 2.0, 2.0, 'GL', 'head')                                  # glowing throat
for j in range(8):                                                                              # ring of teeth
    a = math.tau * j / 8; r = add(tuple(c * math.cos(a) * 1.75 for c in u), v, math.sin(a) * 1.75)
    A.spike(add(E, r), add(d, r, -0.12), 1.2, 0.55, 'TG', 'TG', 'head')
for j, bn in enumerate(('claw.L', 'claw.R', 'claw2.L', 'claw2.R')):                             # four mandibles
    a = math.tau * (j + 0.5) / 4; r = add(tuple(c * math.cos(a) * 2.9 for c in u), v, math.sin(a) * 2.9)
    A.bone(bn, add(E, r), add(add(E, r), d, 2.4), 'head')
    A.spike(add(add(E, r), d, -0.4), add(d, r, -0.16), 3.0, 1.0, 'G1', 'TG', bn)
for sx in (1, -1):                                                                              # eye dots along each side of the head
    for j in range(3):
        c = add(add(add(q, d, 0.1 + 0.8 * j), u, 2.74 * sx), v, -0.9 + 0.2 * j)
        A.rb(c, (0.55, 0.55, 0.55), 'GL', 'head')
# the tail tip pokes out of a second, smaller mound behind, joined by the ridge its tunnel pushed up
A.b(5.0, 8.0, 0.0, 3.0, 0.0, 0.9, 'D1'); A.b(5.6, 7.4, 0.6, 2.4, 0.9, 1.5, 'D2')
A.b(5.1, 6.6, 2.5, 5.2, 0.0, 0.5, 'D3')
A.bone('tail1', (1.5, 6.5, 0.6), (1.2, 6.2, 5.6))
A.limb((1.5, 6.5, 1.3), (1.25, 6.25, 4.3), 2.3, 2.3, 'P3', 'tail1')
A.limb((1.4, 6.4, 2.5), (1.33, 6.33, 3.5), 2.9, 2.9, 'G1', 'tail1')
A.spike((1.25, 6.25, 4.2), (-0.1, -0.1, 1.0), 2.2, 1.3, 'X1', 'CY', 'tail1')
globals().update(A.module())
