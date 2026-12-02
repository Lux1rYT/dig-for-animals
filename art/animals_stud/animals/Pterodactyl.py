# Pterodactyl (Pterodactylus): Traits: 1 long straight pale-yellow jaws with a row of small teeth, the mouth a little open, on a head with big eyes that show head-on and from the side; 2 wings on one long finger each (a blue arm, three small claws at the wrist, a dark wing finger, pale skin hanging back from it in steps to the hind legs) and only a short stub of a tail; 3 a low soft coral crest along the back of the head, ending in a small lobe behind it (no long bony crest: that is Pteranodon); a small grey-blue body with a pale chest, throat and belly.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Pterodactyl', move='flap', rarity='Uncommon', title='Pterodactyl', note='Late Jurassic, about 151 to 148 million years ago (Pterodactylus); a flying reptile, not a dinosaur')
A.tones('F', '7fa0d8').tones('M', 'e6ecf5').pal(JW='f2d9a0', JD='d9b468', CR='ff6a4a', IR='ffc83a', CL='fff6e0', TG='fffaf0', MO='b03a4a')
A.smooth('JW', 'JD', 'CR')
A.body(0.0, 2.6)

# ---- small body: pale belly and chest ----
A.loaf(-0.75, 0.75, 0.7, 1.95, 3.2, 'F', front=0, back=0, side=0, inset=0.3, belly=0.25, cap=0.25, belly_key='M1')
A.b(-0.95, -0.7, -0.5, 0.5, 2.0, 2.85, 'M1')                               # pale chest

# ---- long hind legs trailing behind, a short stub of a tail between them ----
for sx, s in ((1, 'L'), (-1, 'R')):
    b = 'leg.' + s
    A.bone(b, (0.42 * sx, 0.45, 2.2), (0.5 * sx, 1.0, 1.5))
    A.limb((0.42 * sx, 0.4, 2.3), (0.5 * sx, 1.0, 1.55), 0.5, 0.5, 'F3', b)
    A.b(0.8, 1.35, 0.24 * sx, 0.76 * sx, 1.3, 1.55, 'JD', b)
A.bone('tail1', (0, 0.7, 2.75), (0, 1.3, 2.6))
A.limb((0, 0.65, 2.76), (0, 1.3, 2.6), 0.5, 0.45, 'F3', 'tail1')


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
S, K, T = (0.55, -0.4, 3.05), (2.2, -0.75, 3.75), (4.45, 0.55, 4.4)        # shoulder, wrist, wing tip: raised and swept back
J = tuple(K[i] + (T[i] - K[i]) * 0.55 for i in range(3))                   # the joint of the wing tip, part-way along the finger
F1, F2 = frame(S, K, HANG), frame(K, T, HANG)
L1, L2 = math.dist(S, K), math.dist(K, T)
LJ = 0.55 * L2
for sx, s in ((1, 'L'), (-1, 'R')):
    wi, wo = 'wing.' + s, 'wingtip.' + s
    A.bone(wi, (S[0] * sx, S[1], S[2]), (J[0] * sx, J[1], J[2]))
    A.bone(wo, (J[0] * sx, J[1], J[2]), (T[0] * sx, T[1], T[2]), wi)
    slab(sx, S, F1, -0.5, L1 + 0.12, 0.12, 1.55, 0.4, 'M1', wi)            # skin from the arm back to the hind leg
    slab(sx, S, F1, -0.25, L1 + 0.05, -0.22, 0.22, 0.46, 'F3', wi)         # arm
    slab(sx, K, F2, -0.05, LJ + 0.02, 0.12, 1.12, 0.4, 'M1', wi)            # skin under the wing finger, stepping in to the tip
    slab(sx, K, F2, -0.1, LJ + 0.02, -0.2, 0.2, 0.46, 'F4', wi)            # the one long wing finger ...
    slab(sx, K, F2, -0.2, 0.22, -0.52, -0.18, 0.3, 'CL', wi)               # three small claws at the wrist
    slab(sx, K, F2, LJ - 0.02, L2 + 0.1, -0.2, 0.2, 0.46, 'F4', wo)        # ... and its tip
    slab(sx, K, F2, LJ - 0.02, L2 - 0.35, 0.12, 0.66, 0.4, 'M1', wo)

# ---- neck rising forward to the head: pale throat ----
HP = (0, -1.1, 3.75)
A.bone('neck1', (0, -0.5, 2.95), HP)
A.limb((0, -0.4, 2.8), (0, -1.2, 3.88), 0.84, 0.8, 'F1', 'neck1')
A.limb((0, -0.72, 2.7), (0, -1.5, 3.72), 0.56, 0.3, 'M1', 'neck1')         # throat

# ---- head, looking down a little: long straight jaws with a row of small teeth, big eyes on the front corners, low coral crest ----
A.bone('head', HP, (0, -1.1, 4.9), 'neck1')
A.tilt(HP, 6)
A.b(-2.4, -1.0, -0.9, 0.9, 3.35, 4.7, 'F1', 'head')                        # skull
A.b(-2.2, -1.2, -0.6, 0.6, 4.7, 4.82, 'F2', 'head')
A.b(-1.95, -0.9, -0.32, 0.32, 4.76, 5.08, 'CR', 'head')                    # the low soft crest along the back of the head ...
A.b(-2.3, -1.9, -0.25, 0.25, 4.76, 4.93, 'CR', 'head')                     # ... stepping down toward the eyes ...
A.b(-0.95, -0.45, -0.28, 0.28, 4.45, 4.92, 'CR', 'head')                     # ... and ending in a small lobe behind the skull
A.b(-3.6, -2.4, -0.45, 0.45, 3.5, 4.0, 'JW', 'head')                       # long straight upper jaw
A.b(-4.5, -3.6, -0.32, 0.32, 3.5, 3.9, 'JW', 'head')
A.b(-4.34, -2.4, -0.26, 0.26, 3.44, 3.5, 'MO', 'head')                      # palate
for y, x in ((-4.38, 0.2), (-4.08, 0.2), (-3.78, 0.2), (-3.42, 0.33), (-3.1, 0.33)):
    A.s(y, y + 0.14, x, x + 0.16, 3.28, 3.52, 'TG', 'head')                # a row of small teeth
A.eyes(-2.4, 0.3, 4.02, w=0.56, h=0.6, iris='IR', blush=None)
A.eyes_side(0.9, -2.4, 4.02, d=0.6, h=0.6, iris='IR')
A.bone('jaw', A.tp((0, -2.35, 3.5)), A.tp((0, -4.4, 3.35)), 'head')
A.tilt((0, -2.35, 3.5), 12)
A.b(-4.4, -2.25, -0.3, 0.3, 3.22, 3.48, 'JD', 'jaw')                       # lower jaw, a little open
A.untilt(); A.untilt()
globals().update(A.module())
