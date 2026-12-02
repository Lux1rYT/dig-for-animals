# Therizinosaurus: Traits: 1 three giant ivory claws on each hand (tan at the base, 4.5 studs, curved a little like scythes), held out and forward and fanned apart so every claw shows on its own 2 a long cream neck and a small cream head with a dark horn beak, open eyes, a russet tuft and a leafy sprig held to one side 3 a wide pot-bellied body on two legs, leaning forward, in a russet feather coat with a cream chest and belly and short dark feather tips poking out between the rows; a short tail ending in a feather fan.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Therizinosaurus', move='stride', rarity='Epic', title='Therizinosaurus',
           note='Late Cretaceous, about 69 to 66 million years ago; a plant eater despite its claws')
A.tones('F', 'c8553a').tones('C', 'f6ecd2')
A.pal(TP='7a2e22', CL='fff3d0', CB='d9b77a', SK='d9b77a', FT='5e3a2a', BK='3a302c', LF='6fbf4a', IR='8a5a2a')
A.smooth('CB', 'BK', 'LF')
A.body(0.3, 5.5)


def norm(v):
    L = math.sqrt(sum(c * c for c in v)); return tuple(c / L for c in v)


def claw(sx, bone, root, out, fwd, lens=(0.8, 2.1, 1.6), widths=((0.58, 0.62), (0.5, 0.54), (0.34, 0.38))):
    """one long claw from the hand: out / fwd = lean from straight down (degrees) toward the side and toward the front;
    three steps (tan base, ivory, ivory point), each bending a little further down like a scythe"""
    d = norm((math.tan(math.radians(out)), -math.tan(math.radians(fwd)), -1.0))
    e = norm((d[0], d[1] + 0.12, d[2] - 0.3))
    dirs = (d, norm(tuple(d[i] + e[i] for i in range(3))), e)
    p = root
    for (L, k), v, (w, t) in zip(zip(lens, ('CB', 'CL', 'CL')), dirs, widths):
        q = tuple(p[i] + v[i] * L for i in range(3))
        A.limb((p[0] * sx, p[1], p[2]), (q[0] * sx, q[1], q[2]), w, t, k, bone, extend=0.12)
        p = q
    return p


# ---- body: a pot belly low between the legs, rows of russet feathers leaning forward up to the shoulders ----
A.b(-2.0, 2.3, -1.95, 1.95, 3.1, 4.9, 'F1')                               # hips and lower belly
A.b(-2.25, 1.8, -2.1, 2.1, 4.7, 6.4, 'F1')                                # the widest row
A.b(-2.2, 0.9, -1.75, 1.75, 6.2, 7.6, 'F1')                               # chest
A.b(-1.95, 0.2, -1.4, 1.4, 7.4, 8.4, 'F1')                                # shoulders
A.b(-1.65, -0.1, -1.05, 1.05, 8.4, 8.65, 'F2')
A.b(-2.07, -0.7, -2.02, 2.02, 3.0, 4.85, 'C1')                            # cream belly, climbing the flanks ...
A.b(-2.32, -1.6, -1.6, 1.6, 4.75, 6.45, 'C1')                             # ... narrowing up the chest to the neck,
A.b(-2.27, -1.6, -1.1, 1.1, 6.25, 7.55, 'C1')                             #     russet on either side
A.b(-2.02, -1.5, -0.8, 0.8, 7.45, 8.35, 'C1')
A.s(-1.55, 1.85, 2.05, 2.32, 4.55, 5.0, 'F3')                             # the rows flare out a little at their lower edges
A.s(-1.9, 0.95, 1.7, 1.95, 6.15, 6.6, 'F3')
for z0, z1, x0, x1, ys in ((4.2, 4.7, 2.12, 2.4, (-1.2, -0.1, 1.0)),        # short dark feather tips hanging from the edge of
                           (6.0, 6.55, 1.72, 2.25, (-1.6, -0.5, 0.4)),      # each row, staggered from row to row
                           (7.25, 7.8, 1.35, 1.9, (-0.9,))):
    for y in ys:
        A.s(y, y + 0.4, x0, x1, z0, z1, 'TP')

# ---- legs: feathered russet thighs, bare tan shins, dark three-toed feet ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (1.1 * sx, 0.7, 4.6), (1.1 * sx, 0.7, 0.0))
    A.b(-0.4, 1.8, 0.4 * sx, 1.85 * sx, 2.6, 4.9, 'F1', b)                 # thigh
    A.b(0.4, 0.95, 1.8 * sx, 1.97 * sx, 2.45, 2.95, 'TP', b)               # a dark feather tip on its side
    A.b(0.25, 1.15, 0.65 * sx, 1.4 * sx, 0.45, 2.7, 'SK', b)               # shin
    A.b(-0.9, 1.25, 0.5 * sx, 1.55 * sx, 0.0, 0.5, 'FT', b)                # foot
    for cx in (0.72, 1.03, 1.34):
        A.b(-1.2, -0.9, (cx - 0.11) * sx, (cx + 0.11) * sx, 0.0, 0.3, 'CL', b)   # three toes with ivory claws

# ---- arms: lifted forward and out, elbows away from the body; a fringe of longer feathers; tan hands ----
for sx, s in ((1, 'L'), (-1, 'R')):
    a, c = 'arm.' + s, 'claw.' + s
    A.bone(a, (1.7 * sx, -1.1, 7.6), (3.75 * sx, -3.2, 6.7))
    A.limb((1.55 * sx, -1.0, 7.75), (3.05 * sx, -2.1, 7.1), 0.95, 0.95, 'F1', a, extend=0.3)       # upper arm
    A.limb((3.05 * sx, -2.1, 7.1), (3.75 * sx, -3.2, 6.7), 0.82, 0.82, 'F1', a, extend=0.25)       # forearm
    A.b(-2.75, -1.8, 3.0 * sx, 3.5 * sx, 6.0, 6.75, 'F3', a)                                        # a fringe of longer feathers ...
    A.b(-2.6, -2.0, 3.08 * sx, 3.42 * sx, 5.75, 6.05, 'TP', a)                                      # ... with dark tips
    A.b(-3.6, -2.95, 3.4 * sx, 4.15 * sx, 6.3, 6.95, 'CB', a)                                       # tan hand
    A.bone(c, (3.75 * sx, -3.3, 6.55), (4.25 * sx, -5.65, 2.55), a)
    for root, out, fwd in (((4.05, -3.4, 6.45), 22, 10), ((3.78, -3.5, 6.45), 8, 36), ((3.5, -3.45, 6.5), -10, 60)):
        claw(sx, c, root, out, fwd)                                                                  # three claws fanned apart

# ---- long cream neck ----
A.chain('neck', [(0, -1.0, 8.1), (0, -1.9, 9.5), (0, -2.6, 10.55)])
A.limb((0, -0.85, 7.8), (0, -1.95, 9.65), 1.2, 1.2, 'C1', 'neck1', extend=0.3)
A.limb((0, -1.8, 9.35), (0, -2.65, 10.7), 1.05, 1.05, 'C1', 'neck2', extend=0.3)

# ---- small cream head: open eyes that read head-on, a dark horn beak, a russet tuft, a leafy sprig to one side ----
A.bone('head', (0, -2.6, 10.55), (0, -2.6, 11.55), 'neck2')
A.b(-3.5, -2.1, -1.0, 1.0, 10.05, 11.25, 'C1', 'head')                    # skull
A.b(-3.3, -2.3, -0.7, 0.7, 11.25, 11.45, 'C2', 'head')
A.b(-2.45, -1.85, -0.3, 0.3, 10.9, 11.75, 'F1', 'head')                   # russet tuft on the back of the head
A.b(-2.2, -1.7, -0.24, 0.24, 11.6, 12.0, 'TP', 'head')
A.eyes(-3.5, 0.44, 10.55, w=0.56, h=0.62, iris='IR', blush=None)          # eyes head-on ...
A.eyes_side(1.0, -3.5, 10.55, d=0.6, h=0.62, style='dot')                 # ... and on the sides
A.b(-4.25, -3.45, -0.38, 0.38, 10.25, 10.7, 'BK', 'head')                 # dark horn beak
A.b(-4.5, -4.2, -0.28, 0.28, 10.15, 10.6, 'BK', 'head')
A.bone('jaw', (0, -3.3, 10.2), (0, -4.2, 10.1), 'head')
A.b(-4.2, -3.5, -0.34, 0.34, 10.05, 10.3, 'BK', 'jaw')                    # lower beak
A.b(-4.1, -3.92, 0.3, 1.45, 10.28, 10.43, 'LF', 'head')                   # the sprig: a stem out of the beak's corner, two leaves
A.b(-4.3, -3.7, 1.3, 1.75, 10.24, 10.4, 'LF', 'head')
A.b(-4.15, -3.75, 1.5, 1.95, 10.38, 10.8, 'LF', 'head')

# ---- tail: two segments and a fan of russet feathers with dark tips ----
A.chain('tail', [(0, 1.9, 5.0), (0, 3.4, 5.0), (0, 5.3, 5.0)])
A.b(1.9, 3.5, -0.85, 0.85, 4.4, 5.5, 'F1', 'tail1')
A.b(3.4, 4.5, -0.6, 0.6, 4.55, 5.35, 'F1', 'tail2')
A.b(4.2, 5.2, -1.05, 1.05, 4.6, 5.25, 'F3', 'tail2')                      # the fan
A.s(5.1, 5.5, 0.3, 0.95, 4.62, 5.22, 'TP', 'tail2')                       # its dark tips, a gap between them
A.b(5.1, 5.6, -0.25, 0.25, 4.65, 5.2, 'F1', 'tail2')                      # the middle feather, longest
globals().update(A.module())
