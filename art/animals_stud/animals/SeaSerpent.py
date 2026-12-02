# Sea Serpent (monster, showpiece): a jade serpent that breaks the water in three places in a line. Traits: in front a tall S-curved neck with a dragon head (jaws open, forked tongue, glowing yellow eyes, coral frills swept back from the cheeks); in the middle one arched hump; at the back the tail tip with a coral fan fin. Cream belly plates down the throat and under the hump, coral fin spikes down the back (biggest behind the head), a ring of water with white foam where each part comes up.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('SeaSerpent', move='slither', tier='showpiece', rarity='Legendary', title='Sea Serpent',
           note='Rises out of the water in three places: S-curved neck with a dragon head, one arched hump, the tail tip with a fan fin. Water rings and foam are part of the model.')
A.tones('J', '2aa97f').tones('C', 'f7e9bd').tones('O', 'ff6b45').tones('W', '2f9ec6')
A.pal(FM='f4fbff', TN='ff5d7e', MO='7a1f33', TG='fffaf0').glows(GL='ffe23a')
A.smooth('FM', 'TN')
A.body(0.8, 0.6)
def sub(a, b): return tuple(a[i] - b[i] for i in range(3))
def add(a, b, k=1.0): return tuple(a[i] + b[i] * k for i in range(3))
def unit(v):
    L = math.sqrt(sum(c * c for c in v)); return tuple(c / L for c in v)
def back(d): return (0.0, d[2], -d[1])                                      # the back (dorsal) side of a stretch that runs toward the head along d, in the Y-Z plane
def at(a, d, n, t, off=0.0, x=0.0):                                         # t along the stretch, off toward the back, x to the side
    p = add(add(a, d, t), n, off); return (x, p[1], p[2])

def tube(a, b, w, dp, bone, e0=0.45, e1=0.45, belly=2, bw=2.0):
    """one stretch of body from a to b (b is nearer the head): core, light strip down the back, a darker scale row along each flank, cream belly plates"""
    d = unit(sub(b, a)); n = back(d); L = math.dist(a, b)
    A.limb(at(a, d, n, -e0), at(a, d, n, L + e1), w, dp, 'J1', bone)
    A.limb(at(a, d, n, 0.12 * L, dp / 2 + 0.03), at(a, d, n, 0.88 * L, dp / 2 + 0.03), w * 0.6, 0.36, 'J2', bone)
    A.limbs(at(a, d, n, 0.04 * L, 0, w / 2 + 0.04), at(a, d, n, 0.96 * L, 0, w / 2 + 0.04), 0.4, dp * 0.42, 'J3', bone)
    for i in range(belly):
        A.limb(at(a, d, n, (i + 0.08) / belly * L, -dp / 2 - 0.1), at(a, d, n, (i + 0.92) / belly * L, -dp / 2 - 0.1), bw, 0.5, 'C1', bone)
    return d, n, L

def fin(p, d, n, h, ln, bone, sweep=0.2):
    """dorsal fin spike: a thick coral blade standing on the back at p, with a lighter tip set toward the tail"""
    A.limb(add(p, n, -0.25), add(p, n, h * 0.6), 0.62, ln, 'O1', bone)
    q = add(p, d, -sweep * ln)
    A.limb(add(q, n, h * 0.54), add(q, n, h), 0.55, ln * 0.56, 'O2', bone)

def ring(cy, ry, rx):
    """a ring of water: a wide dark slab, a smaller lighter one on it"""
    A.b(cy - ry, cy + ry, -rx * 0.62, rx * 0.62, 0.0, 0.26, 'W3'); A.b(cy - ry * 0.62, cy + ry * 0.62, -rx, rx, 0.0, 0.26, 'W3')
    A.b(cy - ry * 0.72, cy + ry * 0.72, -rx * 0.72, rx * 0.72, 0.0, 0.5, 'W1')

def foam(x, y, s, z=0.42):
    A.b(y - s / 2, y + s / 2, x - s / 2, x + s / 2, z, z + s * 0.75, 'FM')

# The placeholder Move clip turns seg / tail bones in the order of their numbers, and the review pictures are taken at the end of it.
# Numbered this way the turns of the four neck bones cancel there, so the head faces the front: seg1 the hump, seg2 the foot of the
# neck at the waterline, seg3..seg6 the neck from the water up.
# ---------- middle: one arched hump ----------
H = [(0, 7.3, 1.2), (0, 6.4, 4.5), (0, 2.2, 4.5), (0, 1.3, 1.2)]            # from the tail side over to the head side
A.bone('seg1', (0, 4.3, 0.5), (0, 4.3, 4.5))
A.b(6.1, 8.8, -1.35, 1.35, 0.0, 1.3, 'J1', 'seg1'); A.b(-0.2, 2.5, -1.35, 1.35, 0.0, 1.3, 'J1', 'seg1')
tube(H[0], H[1], 2.7, 2.7, 'seg1', e0=0.6, e1=0.3, belly=1, bw=1.8)
d, n, L = tube(H[1], H[2], 2.7, 2.7, 'seg1', e0=1.1, e1=1.1, belly=2, bw=1.8)
for t, h, ln in ((0.1, 1.4, 1.3), (0.5, 1.8, 1.45), (0.9, 1.4, 1.3)):
    fin(at(H[1], d, n, t * L, 1.35), d, n, h, ln, 'seg1')
tube(H[2], H[3], 2.7, 2.7, 'seg1', e0=0.3, e1=0.6, belly=1, bw=1.8)
ring(4.3, 4.6, 3.6)
for x, y, s, z in ((1.7, 0.6, 0.8, 0.2), (-1.6, 2.4, 0.7, 0.42), (1.5, 6.9, 0.7, 0.42), (-1.8, 8.1, 0.9, 0.2)):   # the two at the ends sit on the lower slab
    foam(x, y, s, z)

# ---------- front: the neck, an S from the water up to the head ----------
N = [(0, -2.9, 1.3), (0, -4.9, 3.9), (0, -5.6, 6.5), (0, -4.6, 9.0), (0, -3.0, 11.0)]
A.bone('seg2', (0, -2.6, 0.3), (0, -2.6, 2.0))
A.b(-3.9, -1.25, -1.6, 1.6, 0.0, 2.0, 'J1', 'seg2')                         # the foot of the neck, in the water
NW = ((3.2, 3.0), (3.1, 2.9), (3.0, 2.8), (2.9, 2.7))
NF = ((0.6, 1.2, 1.4), (0.5, 1.4, 1.5), (0.42, 1.6, 1.6), (0.55, 2.1, 1.7))  # one fin per stretch: where, height, length
for i in range(4):
    bn = 'seg%d' % (i + 3); w, dp = NW[i]
    A.bone(bn, (0, -2.9, 0.4) if i == 0 else N[i], N[i + 1], 'body' if i == 0 else 'seg%d' % (i + 2))
    d, n, L = tube(N[i], N[i + 1], w, dp, bn, e1=0.5)
    t, h, ln = NF[i]
    fin(at(N[i], d, n, t * L, dp / 2), d, n, h, ln, bn)
    if i == 2: fin(at(N[i], d, n, L, dp / 2), d, n, 1.8, 1.6, bn)
ring(-3.4, 3.5, 4.4)
for x, y, s in ((2.0, -3.6, 0.9), (-1.9, -2.2, 0.8), (0.5, -0.9, 0.9), (-1.3, -4.6, 0.7)):
    foam(x, y, s)

# ---------- the head: level, jaws open ----------
A.bone('head', N[4], (0, -3.0, 13.0), 'seg6')
A.b(-7.0, -1.5, -2.4, 2.4, 10.6, 13.9, 'J1', 'head')                        # skull
A.b(-6.5, -2.0, -1.8, 1.8, 13.9, 14.2, 'J2', 'head')
A.b(-1.5, -1.2, -1.9, 1.9, 11.2, 13.3, 'J3', 'head')                        # back of the skull
A.s(-6.3, -2.6, 2.4, 2.7, 11.0, 12.6, 'J3', 'head')                         # cheek plates
A.b(-10.6, -7.0, -1.7, 1.7, 11.3, 12.8, 'J1', 'head')                       # snout
A.b(-10.2, -7.0, -1.15, 1.15, 12.8, 13.05, 'J2', 'head')
A.b(-11.0, -10.6, -1.3, 1.3, 11.4, 12.5, 'J1', 'head')
A.s(-10.9, -10.3, 0.5, 1.2, 12.5, 12.95, 'J3', 'head')                      # nostril bumps
A.s(-10.96, -10.9, 0.62, 1.08, 12.57, 12.88, 'DK', 'head')
A.eyes_glow(-7.0, 0.95, 13.05, w=1.3, h=0.7, key='GL', brow='J4')           # eyes on the front, above the snout ...
A.eyes_glow(-6.8, 0, 13.0, w=1.3, h=0.7, key='GL', side=2.4, brow=None)     # ... and round the corner on the sides
A.s(-7.1, -5.3, 2.4, 2.62, 13.55, 13.95, 'J4', 'head')                       # side brow
A.b(-10.7, -6.2, -1.25, 1.25, 11.18, 11.3, 'MO', 'head')                    # palate
for y in (-10.3, -9.4, -8.5, -7.7):
    A.s(y, y + 0.45, 1.3, 1.7, 10.75, 11.3, 'TG', 'head')                   # upper teeth
A.s(-11.0, -10.7, 0.5, 0.95, 10.6, 11.4, 'TG', 'head')                      # fangs
for y, h, ln in ((-5.6, 1.4, 1.3), (-3.9, 2.0, 1.6)):                       # the fin row runs on over the head
    fin((0, y, 14.2), (0, -1, 0), (0, 0, 1), h, ln, 'head')
fin((0, -1.75, 13.75), unit((0, -0.7, 0.7)), unit((0, 0.7, 0.7)), 2.4, 1.8, 'head')
A.bone_lr('gill.%', (2.3, -2.6, 12.6), (4.4, -0.9, 13.3), 'head')
A.s(-3.4, -1.9, 2.4, 2.8, 11.9, 13.4, 'J3', 'gill.%')                       # frill root
for r, L, k in (((0.55, 0.55, 0.63), 2.9, 'O1'), ((0.75, 0.62, 0.22), 2.4, 'O3'), ((0.72, 0.60, -0.35), 2.2, 'O1')):   # frills: three coral blades swept back
    r = unit(r)
    for sx, s in ((1, 'L'), (-1, 'R')):
        o = (2.3 * sx, -2.6, 12.6); rr = (r[0] * sx, r[1], r[2])
        A.limb(add(o, rr, 0.1), add(o, rr, L), 0.6 if k == 'O3' else 0.5, 1.25, k, 'gill.' + s)
        A.limb(add(o, rr, L - 0.2), add(o, rr, L + 0.8), 0.45, 0.62, 'O2', 'gill.' + s)
A.bone('jaw', (0, -5.8, 10.9), (0, -10.0, 9.1), 'head')
A.tilt((0, -5.8, 10.9), 24)                                                 # the jaw hangs open
A.b(-10.3, -5.4, -1.5, 1.5, 10.1, 10.9, 'J3', 'jaw')
A.b(-9.9, -5.9, -1.15, 1.15, 9.85, 10.1, 'C1', 'jaw')
A.b(-10.1, -6.0, -1.2, 1.2, 10.9, 11.0, 'MO', 'jaw')
A.b(-10.6, -7.0, -0.5, 0.5, 11.0, 11.28, 'TN', 'jaw')                       # forked tongue
A.s(-11.4, -10.6, 0.1, 0.5, 11.0, 11.26, 'TN', 'jaw')
for y in (-9.9, -9.0, -8.1):
    A.s(y, y + 0.42, 1.08, 1.45, 10.9, 11.45, 'TG', 'jaw')                  # lower teeth
A.s(-10.3, -10.02, 0.35, 0.75, 10.9, 11.55, 'TG', 'jaw')
A.untilt()

# ---------- back: the tail tip with its fan fin ----------
T = [(0, 10.9, 0.6), (0, 11.3, 3.4)]
A.bone('tail1', (0, 10.9, 0.4), T[1]); A.bone('tail2', T[1], (0, 11.8, 6.6), 'tail1')
A.limb(T[0], T[1], 1.9, 1.9, 'J1', 'tail1', extend=0.6)
A.limb((0, 11.2, 2.9), (0, 11.5, 4.4), 1.3, 1.5, 'J3', 'tail2')
A.limb((0, 12.0, 0.95), (0, 12.28, 2.9), 1.2, 0.5, 'C1', 'tail1')              # cream underside, which faces the back on a raised tail
R = (0, 11.45, 3.9)
for i, ang in enumerate((-46, -23, 0, 23, 46)):                             # the fan: five coral blades, pleated in two tones, light rim
    a = math.radians(ang + 3); r = (0.0, math.sin(a), math.cos(a))
    A.limb(add(R, r, 0.1), add(R, r, 2.6), 0.5 if i % 2 else 0.6, 1.5, 'O3' if i % 2 else 'O1', 'tail2')
    A.limb(add(R, r, 2.45), add(R, r, 3.0), 0.45, 1.0, 'O2', 'tail2')
ring(11.0, 2.3, 2.7)
for x, y, s in ((1.2, 10.2, 0.7), (-1.1, 11.8, 0.8)):
    foam(x, y, s)
globals().update(A.module())
