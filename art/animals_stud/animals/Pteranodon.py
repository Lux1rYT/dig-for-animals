# Pteranodon: Traits: 1 a long red bony crest sweeping back from a small blue head, about as long as the beak; 2 a long, straight, toothless yellow beak, a little open; 3 huge narrow deep-blue wings held half open while it stands on all fours on its folded wing hands and its feet, a tiny cream body with a blue saddle, a very short tail.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Pteranodon', move='flap', rarity='Rare', title='Pteranodon', note='Late Cretaceous, about 86 to 78 million years ago; a flying reptile, not a dinosaur')
A.tones('F', 'f4efe2').tones('W', '3a4f7a').tones('R', 'f2503a').tones('B', 'f2c84a')
A.pal(IR='e8a23a', CL='f4ecd6', MO='7a2a30')
A.smooth('B1', 'B3')                                                       # Rare: a smooth, horn-like beak
A.body(1.2, 2.4)


def sub(a, b): return tuple(a[i] - b[i] for i in range(3))
def add(a, b): return tuple(a[i] + b[i] for i in range(3))
def mul(a, k): return tuple(x * k for x in a)
def dot(a, b): return sum(a[i] * b[i] for i in range(3))
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def unit(a): return mul(a, 1 / math.sqrt(dot(a, a)))


def plate(o, u, v, s0, s1, v0, v1, d, key, bone):
    """a flat box lying in the plane of u (its length, s0..s1) and v (its width, v0..v1) through o, d thick: a strip of wing membrane"""
    ez = unit(u); ex = unit(sub(v, mul(ez, dot(v, ez)))); ey = cross(ez, ex)
    c = add(o, add(mul(ez, (s0 + s1) / 2), mul(ex, (v0 + v1) / 2)))
    rot = (math.degrees(math.atan2(ey[2], ez[2])), math.degrees(-math.asin(ex[2])), math.degrees(math.atan2(ex[1], ex[0])))
    A.rb(c, (v1 - v0, d, s1 - s0), key, bone, rot=rot)


def membrane(P, Q, R, cuts, bone, d=0.4):
    """fill the triangle P Q R with strips parallel to P->Q, stepping toward R (cuts = distances from the edge PQ)"""
    u = unit(sub(Q, P)); v = unit(cross(cross(sub(Q, P), sub(R, P)), u))
    L = math.dist(P, Q); sR = dot(sub(R, P), u); vR = dot(sub(R, P), v)
    for i in range(len(cuts) - 1):
        mid = (cuts[i] + cuts[i + 1]) / 2
        plate(P, u, v, mid * sR / vR, L - mid * (L - sR) / vR, cuts[i], cuts[i + 1], d, 'W1' if i % 2 == 0 else 'W3', bone)


# ---- tiny cream body, held high at the shoulders ----
A.b(-1.0, 0.55, -0.8, 0.8, 2.35, 3.75, 'F1')                               # chest
A.b(-0.85, 0.75, -0.87, 0.87, 3.2, 3.95, 'W1')                             # blue saddle between the wings
A.b(0.4, 1.6, -0.65, 0.65, 1.95, 3.05, 'F1')                               # hips
A.b(-0.75, 0.3, -0.5, 0.5, 2.15, 2.35, 'F4')                               # undersides
A.b(0.6, 1.4, -0.4, 0.4, 1.75, 1.95, 'F4')
A.chain('tail', [(0, 1.55, 2.6), (0, 2.3, 2.75)])
A.b(1.5, 2.25, -0.2, 0.2, 2.45, 2.85, 'F3', 'tail1')                       # a very short tail

# ---- hind legs, feet flat on the ground ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (0.55 * sx, 1.0, 2.2), (0.8 * sx, 1.55, 0.0))
    A.limb((0.6 * sx, 0.85, 2.3), (0.85 * sx, 1.25, 1.15), 0.6, 0.6, 'F3', b)   # thigh
    A.limb((0.85 * sx, 1.25, 1.2), (0.85 * sx, 1.6, 0.3), 0.45, 0.45, 'F3', b)  # shin
    A.b(0.85, 1.95, 0.55 * sx, 1.15 * sx, 0.0, 0.3, 'F4', b)                    # foot
    for cx in (0.7, 1.0):
        A.b(0.62, 0.9, (cx - 0.1) * sx, (cx + 0.1) * sx, 0.0, 0.22, 'CL', b)

# ---- wings: the arm comes down to a hand on the ground; from the wrist the long wing finger rises up, out and back ----
S0, W0, K0, T0, H0 = (0.75, -0.5, 3.45), (3.1, -1.3, 0.75), (3.15, -1.15, 0.95), (8.5, 2.0, 5.8), (1.1, 1.9, 0.9)
for sx, s in ((1, 'L'), (-1, 'R')):
    m = lambda p: (p[0] * sx, p[1], p[2])
    S, Wr, K, T, H = m(S0), m(W0), m(K0), m(T0), m(H0)
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, S, Wr)
    A.bone(wo, K, T, wi)
    A.limb(S, Wr, 0.65, 0.65, 'W2', wi, extend=0.3)                        # arm
    A.b(-1.75, -0.95, 2.75 * sx, 3.55 * sx, 0.0, 0.42, 'F3', wi)          # hand on the ground ...
    for cx in (2.92, 3.38):
        A.b(-2.0, -1.7, (cx - 0.13) * sx, (cx + 0.13) * sx, 0.0, 0.24, 'CL', wi)   # ... with small claws
    membrane(S, Wr, H, (0.1, 0.95, 1.8, 2.5), wi)                          # membrane from the arm back to the leg
    A.limb(K, T, 0.55, 0.55, 'W2', wo, extend=0.2)                         # the long wing finger
    membrane(K, T, H, (0.1, 0.95, 1.8, 2.65, 3.3), wo)                     # long narrow membrane behind the finger

# ---- neck and head: long straight beak, a little open, the crest sweeping back ----
A.bone('neck1', (0, -0.7, 3.4), (0, -1.55, 4.45))
A.limb((0, -0.6, 3.2), (0, -1.65, 4.6), 0.8, 0.8, 'F1', 'neck1')
A.bone('head', (0, -1.55, 4.45), (0, -1.55, 5.5), 'neck1')
A.b(-2.35, -0.9, -0.85, 0.85, 4.05, 5.4, 'W1', 'head')                     # small skull, blue like the wing tops
A.b(-2.15, -1.1, -0.55, 0.55, 5.4, 5.52, 'W2', 'head')
A.b(-2.25, -1.0, -0.6, 0.6, 3.85, 4.1, 'F1', 'head')                       # cream throat
A.b(-3.95, -2.3, -0.42, 0.42, 4.28, 4.85, 'B1', 'head')                    # beak: long, straight and toothless
A.b(-5.85, -3.9, -0.28, 0.28, 4.38, 4.8, 'B1', 'head')
A.b(-5.0, -2.4, -0.22, 0.22, 4.2, 4.28, 'MO', 'head')
A.eyes_side(0.85, -2.43, 4.68, d=0.65, h=0.62, style='white')              # eyes on the sides ...
A.eyes(-2.35, 0.2, 4.88, w=0.65, h=0.5, style='white', blush=None)        # ... and on the front, above the beak
A.limb((0, -1.45, 5.25), (0, 0.4, 5.7), 0.55, 0.95, 'R1', 'head')         # the crest: tall at its base ...
A.limb((0, 0.3, 5.67), (0, 1.5, 5.95), 0.5, 0.7, 'R1', 'head')
A.limb((0, 1.4, 5.93), (0, 2.45, 6.12), 0.44, 0.46, 'R3', 'head')          # ... thinning to the tip, as long as the beak
A.bone('jaw', (0, -2.25, 4.28), (0, -5.55, 4.18), 'head')
A.tilt((0, -2.25, 4.28), 5)                                                # the beak a little open
A.b(-5.55, -2.25, -0.34, 0.34, 4.02, 4.28, 'B3', 'jaw')
A.untilt()
globals().update(A.module())
