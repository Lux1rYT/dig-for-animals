# Eudimorphodon: Traits: 1 skin wings stretched on one long finger each: a yellow arm, three small claws at the wrist, a brown wing finger and pale skin hanging back from it in steps to the hind legs; 2 a long thin tail trailing behind, with a very small red tip; 3 short jaws crammed with tiny teeth, two fangs in front, the mouth a little open, on a big head with big eyes that show head-on and from the side; a small yellow body with a pale chest and belly.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Eudimorphodon', move='flap', rarity='Common', title='Eudimorphodon', note='Late Triassic, about 219 to 215 million years ago; an early flying reptile, not a dinosaur')
A.tones('Y', 'e8c23a').tones('M', 'f6ecc0').pal(BR='8a5a2a', RD='e8423a', IR='c8502a', CL='fff6e0', TG='fffaf0', MO='b03a4a')
A.smooth('BR', 'RD', 'Y3', 'Y4')
A.body(0.0, 2.6)

# ---- small body: pale belly and chest ----
A.loaf(-0.8, 0.7, 0.7, 1.95, 3.2, 'Y', front=0, back=0, side=0, inset=0.3, belly=0.25, cap=0.25, belly_key='M1')
A.b(-1.0, -0.75, -0.5, 0.5, 2.0, 2.8, 'M1')                                # pale chest

# ---- hind legs trailing behind, brown feet ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (0.42 * sx, 0.4, 2.2), (0.5 * sx, 0.95, 1.45))
    A.limb((0.42 * sx, 0.35, 2.3), (0.5 * sx, 0.95, 1.5), 0.5, 0.5, 'Y3', b)
    A.b(0.75, 1.35, 0.24 * sx, 0.76 * sx, 1.25, 1.5, 'BR', b)


# ---- wings: a flat frame from the leading edge (u along it) with the skin hanging down and back from it (v) ----
def unit(v):
    L = math.sqrt(sum(a * a for a in v)); return tuple(a / L for a in v)


def frame(p, q, hang):
    """s along the leading edge p -> q, c = the hang direction made square to it, n = s x c"""
    s = unit(tuple(q[i] - p[i] for i in range(3)))
    k = sum(hang[i] * s[i] for i in range(3))
    c = unit(tuple(hang[i] - k * s[i] for i in range(3)))
    return s, c, (s[1] * c[2] - s[2] * c[1], s[2] * c[0] - s[0] * c[2], s[0] * c[1] - s[1] * c[0])


def slab(sx, p, fr, u0, u1, v0, v1, t, key, bone):
    """a flat piece of wing: u0..u1 along the leading edge from p, v0..v1 down the skin, t thick; sx = 1 left, -1 right"""
    s, c, n = fr
    ctr = tuple(p[i] + s[i] * (u0 + u1) / 2 + c[i] * (v0 + v1) / 2 for i in range(3))
    rx = math.degrees(math.atan2(c[2], n[2])); ry = -math.degrees(math.asin(s[2])); rz = math.degrees(math.atan2(s[1], s[0]))
    A.rb((ctr[0] * sx, ctr[1], ctr[2]), (u1 - u0, v1 - v0, t), key, bone, rot=(rx, ry * sx, rz * sx))


HANG = (0, math.cos(math.radians(55)), -math.sin(math.radians(55)))        # the skin hangs back and down
S, K, T = (0.55, -0.45, 3.0), (2.1, -0.75, 3.7), (4.0, 0.4, 4.35)          # shoulder, wrist, wing tip: raised and swept back
J = tuple(K[i] + (T[i] - K[i]) * 0.55 for i in range(3))                   # the joint of the wing tip, part-way along the finger
F1, F2 = frame(S, K, HANG), frame(K, T, HANG)
L1, L2 = math.dist(S, K), math.dist(K, T)
LJ = 0.55 * L2
for sx, s in ((1, 'L'), (-1, 'R')):
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (S[0] * sx, S[1], S[2]), (J[0] * sx, J[1], J[2]))
    A.bone(wo, (J[0] * sx, J[1], J[2]), (T[0] * sx, T[1], T[2]), wi)
    slab(sx, S, F1, -0.5, L1 + 0.12, 0.12, 2.0, 0.4, 'M1', wi)             # skin from the arm back to the hind leg
    slab(sx, S, F1, -0.25, L1 + 0.05, -0.22, 0.22, 0.46, 'Y3', wi)         # arm
    slab(sx, K, F2, -0.05, LJ + 0.02, 0.12, 1.5, 0.4, 'M1', wi)           # skin under the wing finger, stepping in to the tip
    slab(sx, K, F2, -0.1, LJ + 0.02, -0.2, 0.2, 0.46, 'BR', wi)            # the one long wing finger ...
    slab(sx, K, F2, -0.2, 0.22, -0.52, -0.18, 0.3, 'CL', wi)               # three small claws at the wrist
    slab(sx, K, F2, LJ - 0.02, L2 + 0.1, -0.2, 0.2, 0.46, 'BR', wo)        # ... and its tip
    slab(sx, K, F2, LJ - 0.02, L2 - 0.3, 0.12, 0.9, 0.4, 'M1', wo)

# ---- short neck and a big head: short jaws crammed with tiny teeth, two fangs in front, big eyes on the front corners ----
HP = (0, -0.55, 3.3)
A.bone('neck1', (0, -0.3, 2.9), HP)
A.b(-0.75, -0.2, -0.56, 0.56, 2.6, 3.4, 'Y1', 'neck1')
A.bone('head', HP, (0, -0.55, 4.4), 'neck1')
A.b(-1.8, -0.4, -0.95, 0.95, 2.75, 4.2, 'Y1', 'head')                      # skull
A.b(-1.6, -0.6, -0.65, 0.65, 4.2, 4.4, 'Y2', 'head')
A.b(-2.55, -1.8, -0.5, 0.5, 2.95, 3.4, 'Y3', 'head')                       # short upper jaw
A.b(-2.5, -1.8, -0.4, 0.4, 2.89, 2.95, 'MO', 'head')                       # palate
A.s(-2.6, -2.46, 0.12, 0.36, 2.5, 2.97, 'TG', 'head')                      # two fangs in front
for y in (-2.38, -2.16, -1.94):
    A.s(y, y + 0.14, 0.42, 0.54, 2.74, 2.97, 'TG', 'head')                 # tiny teeth
A.eyes(-1.8, 0.3, 3.45, w=0.6, h=0.68, iris='IR', blush=None)
A.eyes_side(0.95, -1.8, 3.45, d=0.6, h=0.68, iris='IR')
A.bone('jaw', (0, -1.75, 2.95), (0, -2.5, 2.8), 'head')
A.tilt((0, -1.75, 2.95), 14)
A.b(-2.48, -1.7, -0.44, 0.44, 2.7, 2.93, 'Y4', 'jaw')                      # lower jaw, a little open
A.untilt()

# ---- long thin tail trailing behind and dipping toward its very small red tip (it stays behind the head in the front view) ----
TP = [(0, 0.6, 2.7), (0, 1.3, 2.62), (0, 1.95, 2.46), (0, 2.55, 2.23)]
A.chain('tail', TP)
for i, (w, key) in enumerate(((0.52, 'Y1'), (0.46, 'Y3'), (0.4, 'Y3'))):
    A.limb(TP[i], TP[i + 1], w, w, key, 'tail%d' % (i + 1), extend=0.12)
A.limb((0, 2.48, 2.26), (0, 2.84, 2.12), 0.7, 0.3, 'RD', 'tail3')           # the tip
globals().update(A.module())
